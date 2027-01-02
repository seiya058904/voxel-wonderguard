extends Node
## Application owner. Menus use the same live islands and actor renderer as play.
const Orbit=preload("res://core/orbit.gd")
const Lighting=preload("res://core/lighting.gd")
const Retirement=preload("res://core/retirement.gd")
const Mixer=preload("res://core/mixer.gd")
const Archive=preload("res://core/archive.gd")
const Battle=preload("res://sim/battle.gd")
const Island=preload("res://world/island.gd")
const Cast=preload("res://units/cast.gd")
const FX=preload("res://fx/spectacle.gd")
const Interface=preload("res://ui/interface.gd")
const Display=preload("res://ui/turntable.gd")
const VIEWS=[Vector2i(1280,720),Vector2i(1440,810),Vector2i(1600,900),Vector2i(1920,1080)]
const ACTION_GAP:=2.0
const OPEN_MAPS:=Battle.MAP_COUNT
var light:=Lighting.new()
var cam:=Orbit.new()
var sound:=Mixer.new()
var sim:=Battle.new()
var island:=Island.new()
var actors:=Cast.new()
var fx:=FX.new()
var hud:=Interface.new()
var display:=Display.new()
var book:Archive
var ghost:Node3D
var stock:=[]
var skins:=[]
var map_choice:=0
var difficulty:=0
var in_game:=false
var page:="loading"
var speed:=1
var auto_wait:=ACTION_GAP
var tool:=""
var offer:Dictionary={}
var on_ground:=false
var aim_site:=Vector2.ZERO
var _last_site:=Vector2.INF
var _snap_site:=Vector2.ZERO
var _snap_count:=-1
var allowed:=false
var why:=""
var boss:Dictionary={}
var next_wave:Dictionary={}
var selected:=0
var selling:=false
var near_tower:=0
var focus_slot:=0
var stars:=0
var fade:=0.
var guest:=false
var qa:=false
var qa_folder:=""
var _map:=-1
# Keep the active scene and two previous dioramas (one on Web). A threaded load
# may finish after another selection. Never attach a stale request.
var _recent_islands:Dictionary={}
var _in_flight:Dictionary={} # id -> file path
var _failed_ids:={}
var _prepared:PackedScene
var _prepared_id:=-1
var _launch:=-1
var _hover_id:=-1
var _hover_time:=0.
var _map_wait:=0.
var _warm:SubViewport
var _closing:=false
var _reader:Thread

static func _open_book(legacy:String)->Archive:
	return Archive.new("user://",true,legacy)

var _saved:=0.
var _close_return:="title"
var _idle_group:=[]
var _drag:=0
var _touch:=preload("res://core/touch.gd").new()
var _web_callback:JavaScriptObject
var _origin:=Vector2.ZERO
var _slid:=false
var _first:=true
var _win_left:=0.
var _boss_music:=false
var _parade:=preload("res://ui/parade.gd").new()
var _seconds:=0.
var planning:=false
var show_paused:=false
var show_slow:=false

func _ready()->void:
	Input.emulate_mouse_from_touch=false
	if OS.has_feature("editor") and OS.get_cmdline_user_args().has("studio"):
		qa=true
	get_tree().auto_accept_quit=false
	get_window().title="体素奇境塔防 · Voxel Wonderguard"
	var light_guest:=OS.get_cmdline_user_args().has("--light-guest")
	guest=light_guest or OS.get_cmdline_user_args().has("--guest")
	# Finish populating the shared stat cache before the archive reader starts.
	for i in Cast.TOWERS.size():
		var family:=[]
		for skin in Battle.TOWER_COUNT:
			family.append(sim.info(Cast.TOWERS[i],1,0,skin))
		stock.append(family)
	if guest:book=Archive.new("user://",false)
	elif OS.has_feature("web"):
		book=Archive.new("user://VoxelWonderguard",OS.is_userfs_persistent())
		if not book.persisted:book._finish("browser","浏览器未启用本地存储，本次进度仅在当前页面保留")
	elif not qa:
		var legacy:=OS.get_user_data_dir().get_base_dir().path_join("Chimeward") if OS.has_feature("windows") else ""
		_reader=Thread.new()
		if _reader.start(_open_book.bind(legacy))==OK:
			book=Archive.new("user://",false)
		else:book=_open_book(legacy)
	elif not qa_folder.is_empty():book=Archive.new(qa_folder,true)
	else:book=Archive.new("user://qa",false)
	if OS.has_feature("web"):
		# A shared browser profile can move between very different displays.
		# Higher settings are an opt-in for this page only.
		book.prefs.quality=0
		hud.touch=DisplayServer.is_touchscreen_available()
		_web_callback=JavaScriptBridge.create_callback(_web_event)
		JavaScriptBridge.get_interface("window").wonderSignal=_web_callback
	if light_guest:
		# Accessible even when a laptop cannot sustain a saved desktop preset.
		book.prefs.quality=0
		book.prefs.res=0
		book.prefs.limit=0
		book.prefs.fullscreen=false
		book.prefs.flashes=false
		book.prefs.motion=false
	for i in Cast.TOWERS.size():
		skins.append(clampi(book.prefs["slot%d"%i],0,Battle.TOWER_COUNT-1))
	var canvas:=CanvasLayer.new()
	for part in [light,cam,island,actors,fx,sound,display,canvas]:add_child(part)
	fx.actors=actors
	fx.camera=cam
	fx.audio=sound
	canvas.add_child(hud)
	hud.bind(self)
	if _reader and _reader.is_started():
		while _reader.is_alive():
			await get_tree().process_frame
		# Close may already have joined the reader while we yielded.
		if _reader.is_started():book=_reader.wait_to_finish()
		if _closing:return
		for i in skins.size():skins[i]=book.prefs["slot%d"%i]
		hud.bind(self)
	hud.pointer=get_viewport().get_mouse_position()
	if not qa and Engine.get_write_movie_path().is_empty():
		_apply_window()
	_apply_options()
	if RenderingServer.get_current_rendering_method()=="forward_plus" and DisplayServer.get_name()!="headless":
		_warm=preload("res://world/warmup.gd").new()
		add_child(_warm)
		_warm.prepare(light)
	print("VoxelWonderguard | ",RenderingServer.get_video_adapter_name()," | ",RenderingServer.get_current_rendering_method())
	await get_tree().process_frame
	await get_tree().process_frame
	if _closing:return
	_title()
	if OS.has_feature("web"):
		await RenderingServer.frame_post_draw
		JavaScriptBridge.get_interface("window").wonderReady=true
	if guest:hud.message("轻量访客，本次游玩不保存" if light_guest else "访客模式，本次游玩不保存",2.7,hud.SUN)
	elif book.incomplete or not book.fault.is_empty():
		hud.message(book.fault if book.fault!="" else "有存档无法读取，已保留原文件",4.,hud.RED)
	elif book.recovered:hud.message("已使用前一次保存的进度",4.,hud.SUN)

func _apply_window()->void:
	if qa or OS.has_feature("web") or DisplayServer.get_name()=="headless":return
	var win:=get_window()
	var i:int=book.prefs.res
	if book.prefs.fullscreen:
		win.mode=Window.MODE_FULLSCREEN
	else:
		win.mode=Window.MODE_WINDOWED
		var space:=DisplayServer.screen_get_usable_rect(win.current_screen)
		var scale_factor:=minf(1.,minf((space.size.y-66.)/VIEWS[i].y,(space.size.x-20.)/VIEWS[i].x))
		win.size=Vector2i(Vector2(VIEWS[i])*scale_factor)
		win.min_size=Vector2i(800,450)
		win.position=space.position+(space.size-win.size)/2

func _apply_options()->void:
	var p:=book.prefs
	var q:int=p.quality
	if not qa:
		Engine.max_fps=[30,60,120,0][p.limit]
		if not OS.has_feature("web"):DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if p.limit==1 else DisplayServer.VSYNC_DISABLED)
	light.set_quality(q,not p.flashes)
	island.set_quality(q)
	actors.set_quality(q)
	display.set_quality(q)
	actors.set_flash(p.flashes)
	fx.configure(q,p.flashes,p.motion)
	cam.calm=not p.motion
	display.quiet=not p.motion
	sound.apply(p)
	if not p.coins:hud.floaters.clear()

func _show(id:String)->void:
	_drag=0
	_touch.reset(self)
	hud.targets.clear()
	hud.over=""
	hud.preview_open=false
	page=id
	if id in ["guide","shop"]:hud.queue_sheets(0,Battle.TOWER_COUNT)
	if OS.has_feature("web"):
		# The guide uses its own world and camera. Do not draw the island behind it.
		get_viewport().disable_3d=id=="guide"
	hud.page_entered=hud.t
	hud.star_cues=0
	if id!="battle":hud.toast_left=0.
	if id!="guide":display.hide_model()
	if id!="battle" and ghost:ghost.hide()
	hud.queue_redraw()

func _request(id:int,urgent:bool=false)->void:
	if _failed_ids.has(id) or id==_map or _recent_islands.has(id) or id==_prepared_id or _in_flight.has(id):return
	if not urgent and not _in_flight.is_empty():return
	if _in_flight.size()>=2:return
	if OS.has_feature("web") or not ResourceLoader.exists(Island.file(id)):return
	var file:=Island.file(id)
	if ResourceLoader.load_threaded_request(file,"PackedScene")==OK:_in_flight[id]=file

func _pump_maps(dt:float)->void:
	if not _in_flight.is_empty():
		for id:int in _in_flight.keys():
			var file:String=_in_flight[id]
			var status:=ResourceLoader.load_threaded_get_status(file)
			if status!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				_in_flight.erase(id)
				var loaded:=ResourceLoader.load_threaded_get(file) as PackedScene
				if not loaded:
					_failed_ids[id]=true
				elif id==map_choice or _prepared_id!=map_choice:
					_prepared=loaded
					_prepared_id=id
	if page=="maps" and _map!=map_choice:
		_map_wait+=dt
		if _prepared_id!=map_choice and not _recent_islands.has(map_choice):
			_request(map_choice,true)
			if _in_flight.has(map_choice):return
			if not _in_flight.is_empty() and not _failed_ids.has(map_choice):return
		_reveal()
	elif page=="maps" and hud.over.begins_with("map"):
		var pick:=int(hud.over.substr(3))
		if _hover_id!=pick:_hover_time=0.
		_hover_id=pick
		_hover_time+=dt
		if _hover_time>.045:_request(pick)
	elif page=="title" and _seconds>.28 and _prepared_id<0:
		_request(floori(book.last/3.) if book.last>=3 else 1)

func _swap_island(id:int)->void:
	if _map>=0:
		island.hide()
		_recent_islands[_map]=island
	if _recent_islands.has(id):
		island=_recent_islands[id]
		_recent_islands.erase(id)
		island.set_quality(book.prefs.quality)
		island.clock=0.
		island.advance(0.)
		island.show()
	else:
		if _map>=0:
			island=Island.new()
			add_child(island)
		var scene:PackedScene
		if _prepared_id==id:
			scene=_prepared
			_prepared=null
			_prepared_id=-1
		elif not _failed_ids.has(id) and ResourceLoader.exists(Island.file(id)):scene=load(Island.file(id))
		if scene:island.mount(scene,book.prefs.quality)
		else:island.build(id,book.prefs.quality)
	while _recent_islands.size()>(1 if OS.has_feature("web") else 2):
		var oldest:int=_recent_islands.keys()[0]
		_recent_islands[oldest].queue_free()
		_recent_islands.erase(oldest)

func _load_map(id:int)->void:
	var prev:=_map
	fx.clear()
	actors.clear()
	if light.contacts:light.contacts.visible_instance_count=0
	actors.trim_gallery(40)
	actors.set_theme(Battle.default_skin(id))
	if id!=prev:
		light.theme(id)
		_swap_island(id)
		_map=id
		if OS.has_feature("web"):JavaScriptBridge.get_interface("window").wonderIsland=island.layout.map_id
		sound.location(id)
	else:sound.play_song(id)
	_boss_music=false
	boss={}
	cam.recoil=0.

func _title()->void:
	_launch=-1
	in_game=false
	planning=false
	_cancel_build()
	_load_map(0)
	_parade.prepare(island.path,_idle_group)
	for skin in skins:hud.queue_sheets(skin,1)
	hud.queue_sheets(0,5 if OS.has_feature("web") else 8)
	for i in skins.size():actors.prepare_guard(Cast.TOWERS[i],1,0,skins[i])
	_show("title")
	display.actors.prepare_guard(Cast.TOWERS[0],1,0,0)
	cam.title()
	cam.snap()
	_seconds=0.
	fade=1. if _first else .4
	_first=false

func _title_live(dt:float)->void:
	_seconds+=dt
	_parade.advance(self,_seconds,dt)

func _maps(id:int=-1)->void:
	if in_game:
		_store_game()
		in_game=false
	planning=false
	_cancel_build()
	map_choice=clampi(map_choice if id==-1 else id,0,OPEN_MAPS-1)
	_launch=-1
	_map_wait=0.
	_show("maps")
	if _map==map_choice or _recent_islands.has(map_choice) or _prepared_id==map_choice:
		_reveal()
	else:
		_request(map_choice,true)

func _reveal()->void:
	_load_map(map_choice)
	cam.atlas(map_choice)
	cam.settle()
	fade=.17 if book.prefs.motion else 0.
	if _launch>=0:
		var resume_saved:=_launch==1
		_launch=-1
		_enter(resume_saved)

func _home(snap:bool=false)->void:
	cam.home()
	if _map>=8:
		var i:=_map-8
		cam.goal_yaw=[-5.,1.5,14.,-3.,6.,11.,13.,7.][i]
		cam.goal_pitch=[26.,28.,27.,28.,23.5,26.,27.,26.][i]
		cam.goal_centre=Vector3(1.65 if book.prefs.rightbar else (-.44 if i==0 else 0.),[.194,-.30,-1.23,.411,-.137,-.07,-1.48,-.36][i],0.)
		cam.goal_span=[22.468,23.446,25.05,23.76,24.128,24.08,25.05,23.62][i]+(1.3 if book.prefs.rightbar else 0.)
	elif _map==7:
		cam.goal_yaw=5.4
		cam.goal_pitch=29.5
		cam.goal_centre=Vector3(2.21 if book.prefs.rightbar else .024,-.221,.033)
		cam.goal_span=22.176 if book.prefs.rightbar else 20.743
	elif _map==6:
		cam.goal_yaw=-27.25
		cam.goal_pitch=23.45
		cam.goal_centre=Vector3(2.71 if book.prefs.rightbar else .575,-1.598,.0)
		cam.goal_span=25.831 if book.prefs.rightbar else 24.628
	elif _map==5:
		cam.goal_yaw=-9.5
		cam.goal_pitch=27.5
		cam.goal_centre=Vector3(1.87 if book.prefs.rightbar else -.086,.179,.0)
		cam.goal_span=22.875 if book.prefs.rightbar else 21.32
	elif _map==4:
		cam.goal_yaw=-3.
		cam.goal_pitch=38.7
		cam.goal_centre=Vector3(1.803 if book.prefs.rightbar else .531,.067,-.116)
		cam.goal_span=24.131 if book.prefs.rightbar else 22.519
	elif _map==3:
		cam.goal_yaw=3.
		cam.goal_pitch=32.
		cam.goal_centre=Vector3(1.644 if book.prefs.rightbar else .0,.243,.236)
		cam.goal_span=22.681 if book.prefs.rightbar else 21.367
	elif _map==2:
		cam.goal_yaw=-3.7
		cam.goal_pitch=32.
		cam.goal_centre=Vector3(1.973 if book.prefs.rightbar else .057,.748,.0)
		cam.goal_span=24.582 if book.prefs.rightbar else 23.146
	elif _map==1:
		cam.goal_yaw=4.
		cam.goal_pitch=30.5
		cam.goal_centre=Vector3(2.276 if book.prefs.rightbar else .177,.537,.0)
		cam.goal_span=24.714 if book.prefs.rightbar else 23.296
	elif _map==0:
		# Leave headroom for the western lookout tree and the drifting balloon.
		cam.goal_yaw=4.5
		cam.goal_pitch=36.7
		cam.goal_centre=Vector3(1.429,.279,.19) if book.prefs.rightbar else Vector3(.081,.279,.19)
		cam.goal_span=21.47 if book.prefs.rightbar else 20.483
	elif book.prefs.rightbar:
		cam.goal_centre=Vector3(1.33,0.,.21)
		cam.goal_span=21.5
	if snap:cam.snap()

func _preview()->void:
	next_wave=sim.preview()
	if not next_wave.is_empty():actors.prewarm(next_wave.variants)

func _enter(load_saved:bool=false)->void:
	if page in ["maps","replace","resume"] and _map!=map_choice:
		if page!="maps":_show("maps")
		_launch=int(load_saved)
		return
	_cancel_build()
	_load_map(map_choice)
	var key:=Archive.key(map_choice,difficulty)
	if load_saved:
		if not book.resume(sim,island,key):
			_maps()
			_no("存档无法读取，原文件已保留")
			return
	else:sim.setup(island.path,difficulty,map_choice)
	in_game=true
	planning=false
	speed=1
	auto_wait=ACTION_GAP if not load_saved else 4.5
	_win_left=0.
	_saved=0.
	stars=0
	hud.begin_battle()
	hud.toast=""
	_home(true)
	cam.settle()
	_show("battle")
	_preview()
	if sim.phase=="active":
		actors.prewarm(sim.preview(sim.wave).variants)
		if load_saved:_pause()
	elif sim.phase=="victory":
		stars=book.milestone(sim)
		_show("victory")
	actors.sync(sim.towers,sim.enemies,0.,true)
	if light.contacts and light.chosen<2:light.ground_figures(sim.towers,sim.enemies)
	fade=.22 if book.prefs.motion else 0.
	if not load_saved:_store_game()

func _store_game()->void:
	if not in_game:return
	_saved=0.
	book.checkpoint(sim,page=="battle" and sim.phase=="active" and not _closing)

func _prefs()->void:
	book.save_profile()

func _toggle_plan()->void:
	if page!="battle" or sim.phase!="active" or _win_left>0.:return
	planning=not planning
	hud.preview_open=false
	hud.toast_left=0.
	if planning:
		_store_game()
		sound.play("pick",.69)
	else:
		sound.play("pick",1.14)

func _pause()->void:
	if not in_game or page!="battle" or _win_left>0.:return
	hud.screen_shown=true
	_show("pause")
	_store_game()

func _resume()->void:
	_show("battle")
	if sim.phase=="ready":auto_wait=maxf(auto_wait,1.25)
	_aim(hud.pointer)

func _start()->void:
	if sim.towers.is_empty() and sim.wave==0:
		_no("先放置一个防御单位")
		return
	if not sim.start_wave():return
	hud.preview_open=false
	if next_wave.get("boss",false):hud.message("第 %d 波    首领来袭" % sim.wave,1.9,hud.SUN)
	else:hud.message("第 %d 波    %s" % [sim.wave,next_wave.get("title","")],1.35)
	_preview()
	_store_game()

func _events(events:Array)->void:
	fx.consume(events)
	for e in events:
		match e.type:
			"death","leak","pulse":hud.feedback(e)
			"spawn":
				if e.kind=="boss":
					hud.message(sim.enemy_name(e.kind,e.skin)+"  出现了",1.6,hud.RED)
			"clear","defeat":
				stars=book.milestone(sim)
				_store_game()
				if sim.phase=="ready":
					if tool=="meteor":_cancel_build()
					hud.message("第 %d 波完成    +%d 金币" % [sim.wave,e.gold],1.85,hud.SUN)
					auto_wait=ACTION_GAP
				else:
					_win_left=1.58 if sim.phase=="victory" else .72
					_cancel_build()
					hud.screen_shown=true
					hud.toast_left=0.

func _run(dt:float)->void:
	if _win_left>0.:
		_win_left-=dt
		if _win_left<=0.:
			_show(sim.phase)
			return
	if sim.phase=="ready" and book.prefs.auto and sim.wave>0 and not sim.towers.is_empty():
		if tool=="":auto_wait-=dt
		if auto_wait<=0.:_start()
	var tick:=0. if planning else dt*(speed if sim.phase=="active" else 1)
	if fx.freeze>0.:
		fx.freeze-=dt
		tick*=.18
	var input_axis:=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
	if not input_axis.is_zero_approx() and not qa:cam.pan(-input_axis*dt*585.)
	var spin_step:=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
	if spin_step!=0. and not qa:cam.orbit(Vector2(-spin_step*dt*307.,0))
	cam.advance(dt)
	island.advance(dt)
	light.advance(dt)
	if not planning:sim.step(tick)
	var events:=sim.take_events()
	fx.retire(events)
	actors.sync(sim.towers,sim.enemies,tick,true)
	if light.contacts and light.chosen<2:light.ground_figures(sim.towers,sim.enemies)
	fx.advance(tick,sim.enemies)
	_events(events)
	boss={}
	for enemy in sim.enemies:
		if enemy.kind=="boss":
			boss=enemy
			break
	if (not boss.is_empty())!=_boss_music:
		_boss_music=not boss.is_empty()
		sound.play_song(Mixer.THEMES[boss.skin] if _boss_music else _map)
	if hud.screen_shown:
		if hud.touch and _touch.target.is_finite():_aim(cam.project(_touch.target))
		else:_aim(hud.pointer)
	if sim.phase=="active" and not planning:
		_saved+=dt
		if _saved>=5.:_store_game()

func _process(delta:float)->void:
	if _closing or page=="loading":return
	var dt:=minf(delta,.125)
	book.poll()
	_pump_maps(dt)
	if page in ["title","maps","guide","shop"] and _seconds>.12:hud.stream_sheet()
	if is_instance_valid(_warm) and page=="title" and _seconds>.15 and _in_flight.is_empty():
		_warm.step()
	fade=move_toward(fade,0.,dt*2.2)
	var playing:=page=="battle"
	if in_game:
		if playing:_run(dt)
	else:
		if page!="guide" or not OS.has_feature("web"):
			cam.advance(dt)
			island.advance(dt)
			light.advance(dt)
		if page=="guide":
			if display.showcase:display.update(0. if show_paused else (.5*dt if show_slow else dt))
			else:display.update(dt)
		elif _map==0 and page in ["title","help","options","quit"]:_title_live(dt)
	hud.update_battle(dt,playing)
	sound.advance(dt,in_game and (not playing or planning))

func _no(msg:String)->void:
	sound.play("no")
	hud.message(msg,1.75,hud.RED)

func _cancel_build()->void:
	_last_site=Vector2.INF
	_touch.target=Vector2.INF
	if tool!="":hud.toast_left=0.
	tool=""
	selling=false
	selected=0
	near_tower=0
	on_ground=false
	offer={}
	if is_instance_valid(ghost):
		ghost.queue_free()
		ghost=null
	hud.preview_open=false

func _pick(slot:int)->void:
	if _win_left>0.:return
	var again:bool=tool==Cast.TOWERS[slot] and focus_slot==slot
	_cancel_build()
	focus_slot=slot
	if again:return
	var skin:int=skins[slot]
	offer=stock[slot][skin]
	if sim.gold<offer.price:
		_no("还差 %d 金币" % (offer.price-sim.gold))
		return
	tool=Cast.TOWERS[slot]
	actors.prepare_guard(tool,2,0,skin)
	ghost=actors.preview(tool,1,0,skin)
	add_child(ghost)
	ghost.rotation_degrees.y=15.
	ghost.hide()
	sound.play("pick")
	_aim(hud.pointer)

func _spell()->void:
	if _win_left>0.:return
	if tool=="meteor":
		_cancel_build()
		return
	if sim.phase!="active" or sim.enemies.is_empty():
		_no("等敌人出现再释放")
		return
	if sim.skill_cd>0.:
		_no("陨星还需 %d 秒" % ceili(sim.skill_cd))
		return
	_cancel_build()
	tool="meteor"
	sound.play("pick",.84)
	_aim(hud.pointer)

# A fractional CSS coordinate can round onto the road after projection.
# Only nudge a borderline placement. Preview, payment and save all use this point.
func _build_site(p:Vector2)->Vector2:
	if _last_site.is_equal_approx(p) and _snap_count==sim.towers.size():return _snap_site
	_last_site=p
	_snap_count=sim.towers.size()
	_snap_site=p
	if island.can_build(p) and sim.can_place(p):return p
	var distance:=minf(.28 if hud.touch else .13,cam.size*(12. if hud.touch else 5.)/maxf(1.,hud.size.y))
	for n in 8:
		var candidate:=p+Vector2.from_angle(TAU*n/8.)*distance
		if island.can_build(candidate) and sim.can_place(candidate):
			_snap_site=candidate
			break
	return _snap_site

func _aim(p:Vector2)->void:
	on_ground=page=="battle" and get_viewport().get_visible_rect().has_point(p) and hud.at(p)==""
	near_tower=0
	allowed=false
	if ghost:ghost.visible=on_ground
	if not on_ground:return
	aim_site=cam.terrain(p)
	if tool=="meteor":
		allowed=absf(aim_site.x)<16.2 and absf(aim_site.y)<10.
		why="请瞄准战场内"
		return
	if tool!="":
		aim_site=_build_site(aim_site)
		if not island.can_build(aim_site):why="换一块平地"
		elif not sim.can_place(aim_site):why="离其他单位太近"
		elif sim.gold<offer.price:why="金币不足"
		else:allowed=true
		ghost.position=Vector3(aim_site.x,.07,aim_site.y)
		if not OS.has_feature("web"):ghost.transparency=.13 if allowed else .57
		return
	var dist:=INF
	var ray:Vector2=cam.project(Vector2.ZERO,0.)-cam.project(Vector2.ZERO,1.)
	var room:=clampf(ray.length()/maxf(.16,cos(deg_to_rad(cam.pitch)))*.77,48. if hud.touch else 24.,170.)
	for tower in sim.towers:
		var base:=cam.project(tower.pos,.13)
		var head:=base-ray*(1.6 if tower.level<=2 else 2.1)
		var nearest:=Geometry2D.get_closest_point_to_segment(p,head,base)
		var d:=p.distance_to(nearest)+p.distance_to(base)*.075
		if d<room and d<dist:
			near_tower=tower.id
			dist=d

func _ground(p:Vector2,chain:bool)->void:
	if not in_game or _win_left>0.:return
	if hud.preview_open:
		hud.preview_open=false
		return
	_aim(p)
	if not on_ground:return
	if tool!="":
		if not allowed:
			_no(why)
			return
		if tool=="meteor":
			if sim.cast(aim_site):
				_cancel_build()
				_store_game()
			else:_no("等待敌人出现")
			return
		var built:=sim.build(tool,aim_site,skins[focus_slot])
		if built==0:
			_no("这次没能放下，换一处试试")
			return
		if not chain or sim.gold<offer.price:_cancel_build()
		_store_game()
		return
	selected=0 if selected==near_tower else near_tower
	selling=false
	if selected:sound.play("pick",1.13)

func _improve(branch:int)->void:
	var unit:=sim.tower(selected)
	if unit.is_empty():return
	selling=false
	if sim.upgrade(selected,branch):
		if unit.level==2:actors.prepare_guard(unit.kind,3,0,unit.skin)
		elif unit.level==3:
			for side in [1,2]:actors.prepare_guard(unit.kind,4,side,unit.skin)
		_store_game()
	elif unit.level<4:
		var cost:=sim.info(unit.kind,unit.level+1,branch,unit.skin)
		if cost.is_empty():return
		_no("还差 %d 金币" % maxi(0,cost.price-sim.gold))

func _exit_page()->void:
	match page:
		"battle":
			if not hud.screen_shown:hud.screen_shown=true
			elif hud.preview_open:hud.preview_open=false
			elif selling:selling=false
			elif selected or tool!="":_cancel_build()
			else:_pause()
		"pause","shop":_resume()
		"help","options":
			if page=="options":_prefs()
			_show("pause" if in_game else "title")
		"guide":
			if display.showcase:_demo(false)
			else:_show("title")
		"quit":
			_show(_close_return)
			_close_return="title"
		"maps":_title()
		"replace","resume":_show("maps")
		"restart":_show("pause")
		"title":
			if not OS.has_feature("web"):_show("quit")
		"victory","defeat":_store_game(); _title()

func _option(key:String,value:Variant)->void:
	var p:=book.prefs
	if not p.has(key):return
	p[key]=value
	if key in ["res","fullscreen"]:
		if key=="res":p.fullscreen=false
		_apply_window()
	elif key in ["music","effects","ambience","volume"]:sound.apply(p)
	else:
		_apply_options()
		if key=="rightbar" and in_game:_home(true)
	if key=="auto":auto_wait=ACTION_GAP
	_prefs()

func _slider(id:String,pos:Vector2,finished:bool=false)->void:
	var key:=id.trim_prefix("slide_")
	var r:=hud.bounds(id).grow(-13.)
	if r.size.x<1. or not book.prefs.has(key):return
	book.prefs[key]=clampi(roundi((pos.x-r.position.x)/r.size.x*100.),0,100)
	sound.apply(book.prefs)
	if finished:
		sound.play("tap")
		_prefs()

func _demo(on:bool)->void:
	show_paused=false
	if not on:show_slow=false
	hud.targets.clear()
	hud.over=""
	display.set_showcase(on,sound,book.prefs.quality,book.prefs.flashes)
	hud.queue_redraw()

func _browse(n:int,who:int,form:int)->void:
	var playing:=display.showcase
	display.choose(display.foe,n,who,form)
	if playing:_demo(true)

func _cycle(step:int)->void:
	var length:=Cast.ENEMIES.size() if display.foe else Cast.TOWERS.size()
	var n:=posmod(display.skin*length+display.index+step,Battle.SKIN_COUNT*length if display.foe else Battle.Arsenal.UNIT_COUNT)
	_browse(n%length,floori(float(n)/length),display.row)

func _click(cmd:String)->void:
	if cmd in ["block","","orbit"] or (page=="battle" and _win_left>0.):return
	if not cmd.begins_with("pick") and not cmd.begins_with("upgrade"):sound.play("tap")
	match cmd:
		"cancel":_exit_page()
		"continue":
			if book.last<0:return
			map_choice=floori(book.last/3.)
			difficulty=book.last%3
			if _map!=map_choice:_maps(map_choice)
			_enter(true)
		"new":
			if book.runs.has(Archive.key(map_choice,difficulty)):_show("replace")
			else:_enter()
		"next":_maps((map_choice+1)%OPEN_MAPS)
		"resume":_enter(true)
		"retry":_enter()
		"maps":_maps()
		"options","help","restart","quit":_show(cmd)
		"guide":
			show_paused=false
			show_slow=false
			display.choose(display.foe,display.index,display.skin,display.row)
			_show("guide")
		"demo":_demo(true)
		"demo_play":show_paused=not show_paused
		"demo_slow":show_slow=not show_slow
		"demo_prev":_cycle(-1)
		"demo_next":_cycle(1)
		"show_allies","show_foes":display.choose(cmd=="show_foes",0,mini(display.skin,Battle.SKIN_COUNT-1) if cmd=="show_foes" else display.skin)
		"menu":
			_store_game()
			_title()
		"confirm":
			if page=="quit":_quit_game(true)
			elif page=="replace" or page=="restart":_enter()
			elif page=="resume":_enter(true)
		"pause":_pause()
		"pause_battle":_toggle_plan()
		"recenter":_home()
		"start":_start()
		"shop":
			_cancel_build()
			_show("shop")
		"speed":speed=speed%3+1
		"meteor":_spell()
		"auto":_option("auto",not book.prefs.auto)
		"dismiss_tip":_option("tutorial",false)
		"forecast":hud.preview_open=not hud.preview_open
		"sell":selling=true
		"keep":selling=false
		"confirm_sell":
			if selling and sim.sell(selected):
				_cancel_build()
				_store_game()
		"endless":
			if sim.continue_endless():
				_preview()
				_resume()
				auto_wait=ACTION_GAP
				_store_game()
		_:
			var parts:=cmd.split("_")
			if cmd.begins_with("isles"):_maps(int(cmd.substr(5))*6)
			elif cmd.begins_with("shelf"):_browse(display.index,int(cmd.substr(5)),display.row)
			elif cmd.begins_with("rack"):hud.rack=int(cmd.substr(4))
			elif cmd.begins_with("map"):_maps(int(cmd.substr(3)))
			elif cmd.begins_with("difficulty"):
				_launch=-1
				difficulty=int(cmd.substr(10))
			elif cmd.begins_with("pick"):_pick(int(cmd.substr(4)))
			elif cmd.begins_with("upgrade"):_improve(int(cmd.substr(7)))
			elif cmd.begins_with("aim"):
				if sim.set_priority(selected,int(cmd.substr(3))):_store_game()
			elif cmd.begins_with("shop_"):
				var n:=int(parts[1])
				if stock[n][int(parts[2])].is_empty():return
				skins[n]=int(parts[2])
				book.prefs["slot%d"%n]=skins[n]
				_prefs()
				_resume()
				_pick(n)
			elif cmd.begins_with("view_"):_browse(int(parts[1]),int(parts[2]),0)
			elif cmd.begins_with("evolve"):_browse(display.index,display.skin,int(cmd.substr(6)))
			elif cmd.begins_with("section"):hud.section=int(cmd.substr(7))
			elif parts[0]=="toggle":_option(parts[1],not book.prefs[parts[1]])
			elif parts[0]=="set":
				if parts[1]=="rightbar":_option(parts[1],bool(int(parts[2])))
				else:_option(parts[1],int(parts[2]))
			elif parts[0] in ["plus","minus"]:
				_option(parts[1],clampi(book.prefs[parts[1]]+(5 if parts[0]=="plus" else -5),0,100))

func _input(evt:InputEvent)->void:
	if not is_node_ready() or _closing or page=="loading":return
	if evt is InputEventScreenTouch or evt is InputEventScreenDrag:
		_touch.input(self,evt)
		return
	if evt is InputEventMouse:
		if evt.device==InputEvent.DEVICE_ID_EMULATION or not _touch.fingers.is_empty():return
		if hud.touch and evt is InputEventMouseButton and evt.pressed:
			hud.touch=false
			_touch.target=Vector2.INF
	if evt is InputEventKey:
		if evt.pressed and not evt.echo:_key(evt.keycode)
		return
	if evt is InputEventMouseMotion:
		hud.pointer=evt.position
		if _drag!=0:
			if evt.position.distance_squared_to(_origin)>25.:_slid=true
			if _drag==MOUSE_BUTTON_LEFT and hud.down.begins_with("slide_"):_slider(hud.down,evt.position)
			elif hud.down=="orbit" and page=="guide":display.drag(evt.relative)
			elif page=="battle" and _slid:
				if _drag==MOUSE_BUTTON_RIGHT:cam.orbit(evt.relative)
				elif _drag==MOUSE_BUTTON_MIDDLE or (_drag==MOUSE_BUTTON_LEFT and hud.down=="" and tool==""):
					cam.pan(evt.relative)
		return
	if evt is not InputEventMouseButton:return
	hud.pointer=evt.position
	var code:=hud.at(evt.position)
	if evt.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if evt.pressed:
			var amt:float=(-1. if evt.button_index==MOUSE_BUTTON_WHEEL_UP else 1.)*maxf(.25,absf(evt.factor))
			if page=="battle" and code=="":cam.zoom(amt,evt.position)
			elif page=="guide" and code=="orbit":display.magnify(amt)
		return
	if evt.pressed:
		_origin=evt.position
		hud.down=code
		_drag=evt.button_index
		_slid=false
		if _drag==MOUSE_BUTTON_LEFT and code.begins_with("slide_"):_slider(code,evt.position)
	elif _drag==evt.button_index:
		_drag=0
		var prev:=hud.down
		hud.down=""
		if prev.begins_with("slide_"):
			if evt.button_index==MOUSE_BUTTON_LEFT:_slider(prev,evt.position,true)
			return
		if _slid:return
		if evt.button_index==MOUSE_BUTTON_RIGHT:
			if page!="battle":_exit_page()
			else:_cancel_build()
			return
		if evt.button_index!=MOUSE_BUTTON_LEFT or prev!=code:return
		if not code.is_empty():_click(code)
		elif page=="battle" and hud.screen_shown:_ground(evt.position,evt.shift_pressed)

func _key(code:Key)->void:
	if code==KEY_F11 and not OS.has_feature("web"):
		_option("fullscreen",not book.prefs.fullscreen)
		return
	if code==KEY_ESCAPE:
		_exit_page()
		return
	if page=="title" and code in [KEY_ENTER,KEY_KP_ENTER]:
		_click("continue" if book.last>=0 else "maps")
		return
	if page=="guide":
		match code:
			KEY_LEFT:_click("demo_prev")
			KEY_RIGHT:_click("demo_next")
			KEY_ENTER,KEY_KP_ENTER:_click("demo")
			KEY_SPACE:_click("demo_play" if display.showcase else "demo")
		return
	if page=="maps":
		if code==KEY_LEFT:_maps((map_choice+OPEN_MAPS-1)%OPEN_MAPS)
		elif code==KEY_RIGHT:_maps((map_choice+1)%OPEN_MAPS)
		elif code in [KEY_ENTER,KEY_KP_ENTER]:_click("resume" if book.runs.has(Archive.key(map_choice,difficulty)) else "new")
	if page=="shop":
		if code==KEY_TAB:_resume()
		elif code in [KEY_LEFT,KEY_RIGHT]:
			hud.rack=posmod(hud.rack+(-1 if code==KEY_LEFT else 1),ceili(float(Battle.TOWER_COUNT)/hud.PAGE_ROWS))
	elif page=="pause" and code==KEY_SPACE:_resume()
	elif page=="battle":
		if _win_left>0.:return
		if code==KEY_H:
			_cancel_build()
			hud.screen_shown=not hud.screen_shown
		elif code==KEY_R or code==KEY_HOME:_home()
		elif code==KEY_SPACE:
			if sim.phase=="ready":_start()
			else:_toggle_plan()
		elif code==KEY_P:_pause()
		elif code==KEY_X:_click("speed")
		elif hud.screen_shown and _win_left<=0.:
			if code>=KEY_1 and code<=KEY_6:_pick(code-KEY_1)
			elif code==KEY_TAB:_click("shop")
			elif code==KEY_F:_spell()
			elif code==KEY_U and selected:_improve(0)
			elif code==KEY_DELETE and selected:selling=true

func _web_event(args:Array)->void:
	if args.is_empty() or _closing:return
	if args[0] in ["save_failed","save_ok"]:
		if book and book.persisted:
			book._finish("browser","浏览器未能保存，请检查站点的存储空间" if args[0]=="save_failed" else "")
		return
	if page=="loading":return
	_drag=0
	_touch.reset(self)
	if args[0]=="cancel":return
	if page=="battle":
		if book.prefs.unfocus or args[0]!="hidden":_pause()
		else:_store_game()
	elif page=="options":_prefs()

func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():_quit_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not qa and not _closing:
		_drag=0
		_touch.reset(self)
		if page=="battle":
			if book.prefs.unfocus:_pause()
			elif in_game:_store_game()

func _quit_game(confirmed:=false)->void:
	if _closing:return
	_closing=true
	if _reader and _reader.is_started():
		book=_reader.wait_to_finish()
	var warned:=book.has_save_warning()
	_store_game()
	book.prepare_close()
	# A close event can be the first time the disk is unavailable. Never
	# dismiss the window on a newly failed write before showing the reason.
	if book.has_save_warning() and not (confirmed and warned):
		_closing=false
		if page!="quit":
			_close_return=page if page not in ["loading","guide"] else "title"
			hud.screen_shown=true
			_show("quit")
		return
	sound.silence()
	# Rendering stalls and fixed-step capture must not consume the sound driver drain interval.
	var stop_time:=Time.get_ticks_msec()+320
	while Time.get_ticks_msec()<stop_time:
		await get_tree().process_frame
	actors.set_process(false)
	await Retirement.drain(get_tree())
	get_tree().quit()

func _exit_tree()->void:
	if _web_callback:JavaScriptBridge.get_interface("window").wonderSignal=null
	if _reader and _reader.is_started():_reader.wait_to_finish()
	for id:int in _in_flight.keys():
		ResourceLoader.load_threaded_get(_in_flight[id])
	_in_flight.clear()
	if book:book.flush()
