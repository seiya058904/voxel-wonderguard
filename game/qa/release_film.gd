extends SceneTree
## Capture actual waves in the normal Main scene. Use --write-movie + --fixed-fps 48.
## Only camera choreography and input timing are controlled here. The bot uses the
## same prices and path legality as human play and receives no extra income.
const Main:=preload("res://main.tscn")
const Strategy:=preload("res://sim/strategy.gd")
const RATE:=48
const ROSTER:=["002131","111111","222222","444444","555555","333333","666666","777777"]
const NAMES:=["Mill","Maple","Harbor","Book","Stars","Candy","Kites","Reef"]
var app=Main.instantiate()
var sim=app.sim
var bot
var dir:String
var snaps:=false

func _initialize()->void:
	call_deferred("run")

func _launch(id:int,target:int,seek:float,ui:bool)->bool:
	var deck:String=ROSTER[id] if ui or id==7 else "002131"
	app.map_choice=id
	app.book.prefs.rightbar=id%2==1
	app.book.prefs.coins=ui
	app.book.prefs.bars=ui
	app._enter()
	app.fade=0.
	app.cam.lens(not ui)
	for slot in 6:app.skins[slot]=int(deck[slot])
	bot=Strategy.new(app.island,"panorama")
	bot.use_lineup(deck)
	while sim.wave<target:
		match sim.phase:
			"ready":
				if not bot.begin(sim):return false
			"active":
				bot.fight(sim)
				sim.step(.1)
			_:return false
		sim.take_events()
	app.island.advance(seek)
	app.light.advance(seek)
	for i in roundi(seek*60):
		bot.fight(sim)
		sim.step(1./60.)
		sim.take_events()
	app._preview()
	app.hud.begin_battle()
	app.hud.screen_shown=ui
	app.hud.pointer=Vector2(2.,160.)
	return sim.phase=="active"

func _step(dt:float)->void:
	bot.fight(sim)
	app._process(dt)

func _capture(label:String)->void:
	var picture:=root.get_texture().get_image()
	picture.save_png(dir.path_join(label+".png"))
	print("FRAME ",label," ",picture.get_size()," ",Engine.get_frames_drawn()," t=",sim._clock," lives=",sim.lives," units=",sim.enemies.size())

func run()->void:
	var args:=OS.get_cmdline_user_args()
	dir=ProjectSettings.globalize_path("res://../evidence/"+args[0])
	DirAccess.make_dir_recursive_absolute(dir)
	snaps=args.has("test")
	app.qa=true
	root.add_child(app)
	current_scene=app
	for i in 7:await RenderingServer.frame_post_draw
	app.set_process(false)
	app.book.prefs.tutorial=false
	app.book.prefs.quality=3
	app.book.prefs.auto=false
	app._apply_options()
	app.hud.pointer=Vector2(1.,117.)
	for i in 4*RATE:
		app._process(1./RATE)
		if snaps and i!=2*RATE:continue
		await RenderingServer.frame_post_draw
		if i==2*RATE:_capture("00-Title")
	for id in app.OPEN_MAPS:
		if not _launch(id,19,29.08,true):
			push_error("Cannot reach wave 19 on map "+str(id))
			app._quit_game()
			return
		for j in 5*RATE:
			_step(1./RATE)
			if snaps and j!=3*RATE:continue
			await RenderingServer.frame_post_draw
			if j==3*RATE:_capture("%02d-%s-Play"%[id+1,NAMES[id]])
		# Film the 2nd rally on the storybook map, when the king has wounded allies.
		var start:=22.17 if id==3 else 13.994
		if not _launch(id,20,start,false):
			push_error("Cannot reach wave 20 on map "+str(id))
			app._quit_game()
			return
		var angle:=.0
		var pivot:=Vector3.ZERO
		var skin:int=app.Battle.default_skin(id)
		for j in 7*RATE:
			var elapsed:=float(j)/RATE
			var speed:=1.-.53*smoothstep(1.33,2.11,elapsed)+.53*smoothstep(3.84,5.31,elapsed)
			_step(speed/RATE)
			if app.boss.is_empty():
				push_error("Leader absent on "+str(id))
				app._quit_game()
				return
			var e:Dictionary=app.boss
			var eye:Vector2=e.pos+e.dir*.55
			var yaw:=atan2(e.dir.x,e.dir.y)
			var target:=Vector3(eye.x,[1.42,1.76,1.59,1.45,1.67,1.95,1.994,1.955][skin],eye.y)
			pivot=target if j==0 else pivot.lerp(target,.088)
			angle=yaw if j==0 else lerp_angle(angle,yaw,.031)
			var opening:=1.-smoothstep(.0,2.91,elapsed)
			var pull:=smoothstep(3.57,7.28,elapsed)
			var span:float=[6.57,7.46,7.86,7.282,7.55,7.91,8.19,8.37][skin]
			app.cam.focus(pivot.lerp(Vector3.ZERO,.588*pull),rad_to_deg(angle)-45.+elapsed*2.63,25.+6.*opening+18.*pull,span+opening*3.7+9.*pull,true)
			if snaps and j not in [136,164,235]:continue
			await RenderingServer.frame_post_draw
			if j in [136,164,235]:_capture("%02d-%s-%d"%[id+1,NAMES[id],j])
		app.hud.screen_shown=true
	app._title()
	for i in 3*RATE:
		app._process(1./RATE)
		if not snaps:await RenderingServer.frame_post_draw
	print("FILM COMPLETE ",Engine.get_frames_drawn())
	app._quit_game()
