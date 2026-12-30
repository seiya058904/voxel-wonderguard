extends SceneTree
## Standard campaign lens test. Run a legal public strategy to the target wave,
## then drive the real game at fixed steps. Write only requested supersampled stills.
const Main=preload("res://main.tscn")
const Strategy=preload("res://sim/strategy.gd")
var app=Main.instantiate()
var sim=app.sim
var opts:=OS.get_cmdline_user_args()
var route:String
var folder:String
var bot
var segment:=0

func _initialize()->void:
	call_deferred("run")

func shoot(label:String)->void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	image.save_png(folder.path_join(label+".png"))
	print(label," | t=",snappedf(sim._clock,.01)," living=",sim.enemies.size()," kills=",sim.kills," boss=",app.boss.get("skin",-1)," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func pose(target:Vector2)->void:
	app.cam.focus(Vector3(target.x,.85,target.y),-25.,30.,7.38,true)

func run()->void:
	if root.size.x==1920 and root.size.y!=1080:
		root.borderless=true
		root.size=Vector2i(1920,1080)
		await process_frame
	var name_tag:=opts[0]
	var id:=int(opts[1])
	var target:=int(opts[2])
	var skip:=float(opts[3])
	var count:=int(opts[4])
	var dur:=float(opts[5])
	var lineup:=opts[6]
	folder=ProjectSettings.globalize_path("res://../evidence/"+name_tag)
	DirAccess.make_dir_recursive_absolute(folder)
	app.qa=true
	root.add_child(app)
	current_scene=app
	for j in 5:await RenderingServer.frame_post_draw
	app.set_process(false)
	app.map_choice=id
	app.book.prefs.quality=3 if not opts.has("high") else 2
	app.book.prefs.coins=not opts.has("clean")
	app.book.prefs.bars=not opts.has("clean")
	app.book.prefs.rightbar=opts.has("right")
	app.book.prefs.tutorial=false
	app._apply_options()
	app._enter()
	app.fade=0.
	app.hud.pointer=Vector2(5,150)
	for i in 6:app.skins[i]=int(lineup[i])
	bot=Strategy.new(app.island,"showcase" if opts.has("showcase") else "panorama")
	bot.use_lineup(lineup)
	while sim.wave<target:
		if sim.phase=="ready":
			if not bot.begin(sim):
				quit(2)
				return
		elif sim.phase=="victory":sim.continue_endless()
		elif sim.phase=="defeat":
			print("Target after defeat")
			quit(2)
			return
		else:
			bot.fight(sim)
			sim.step(.1)
		sim.take_events()
	app.island.advance(skip)
	for j in roundi(maxf(0.,skip-1.5)*60.):
		bot.fight(sim)
		sim.step(1./60.)
		sim.take_events()
	app.hud.begin_battle()
	app._preview()
	app.hud.screen_shown=not opts.has("nohud")
	for i in count:
		var remaining:=minf(1.5,skip) if i==0 else dur
		for j in roundi(remaining*60.):
			bot.fight(sim)
			app._process(1./60.)
		if opts.has("close"):
			if not app.boss.is_empty():pose(app.boss.pos)
			elif opts.has("center"):pose(Vector2.ZERO)
			elif not sim.enemies.is_empty():pose(sim.enemies[floori(sim.enemies.size()/2.)].pos)
		if opts.has("face") and not app.boss.is_empty():
			var foe:Dictionary=app.boss
			app.cam.focus(Vector3(foe.pos.x,1.32,foe.pos.y),rad_to_deg(atan2(foe.dir.x,foe.dir.y))-29.,27.,6.42,true)
		if opts.has("feature") and not app.boss.is_empty():
			var foe:Dictionary=app.boss
			var skin:int=foe.skin
			var angle:float=37. if opts.has("port") else -39.
			var lead:float=.749 if skin in [1,2,4,7] else .416
			var target_pos:Vector2=foe.pos+foe.dir*lead
			var y:float=[1.42,1.76,1.59,1.45,1.67,1.95,1.994,1.955][skin]
			var span:float=[5.904,6.995,6.801,6.515,6.929,7.26,7.374,7.649][skin]
			app.cam.focus(Vector3(target_pos.x,y,target_pos.y),rad_to_deg(atan2(foe.dir.x,foe.dir.y))+angle,24.,span,true)
		if opts.has("tower"):
			pose(sim.towers[i%sim.towers.size()].pos)
		if opts.has("lens"):app.cam.lens(true)
		await shoot("%02d-%03d"%[target,i])
		if sim.phase!="active":break
	app._quit_game()
