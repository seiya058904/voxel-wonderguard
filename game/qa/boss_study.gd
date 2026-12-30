extends SceneTree
## Pose and VFX reel for animation review. Isolates each rally from crowd occlusion.
const Main=preload("res://main.tscn")
var app=Main.instantiate()
var opts:=OS.get_cmdline_user_args()
var folder:String

func _initialize()->void:
	call_deferred("run")

func run()->void:
	folder=ProjectSettings.globalize_path("res://../evidence/"+opts[0])
	DirAccess.make_dir_recursive_absolute(folder)
	app.qa=true
	root.add_child(app)
	current_scene=app
	for i in 6:await RenderingServer.frame_post_draw
	app.set_process(false)
	app.book.prefs.quality=3
	app.book.prefs.tutorial=false
	app._apply_options()
	for s in preload("res://units/cast.gd").FOE_STYLES.size():
		if opts.size()>1 and int(opts[1])!=s:continue
		app.map_choice=mini([0,1,2,5,3,4,6,7][s],app.OPEN_MAPS-1)
		app._enter()
		app.hud.visible=false
		var e:={"id":43,"kind":"boss","dir":Vector2(.24,1.).normalized(),"calls":0,"pos":Vector2(0.,0.),"dist":13.,"hp":200.,"max_hp":200.,"burn":0.,"poison":0.,"stun":0.,"shield":0.,"skin":s,"slow":0.,"pulse":1.}
		var spot:=Vector2(-5.73,.19) if s==4 else Vector2(2.29,.53) if s==5 else Vector2.ZERO
		var elevation:=2.12 if s>=5 else (1.59 if s==4 else 1.27)
		app.cam.focus(Vector3(spot.x,elevation,spot.y+.42),-19.,21.,6.99 if s>=5 else (6.33 if s==4 else 5.17),true)
		app.cam.lens(true)
		var cast:=[e]
		for i in range(-60,98):
			e.dist+=.014
			e.pos=spot+e.dir*i*.014
			e.pulse=-i/60. if i<0 else 7.6-i/60.
			if i==0:e.calls=1
			if i==31:e.rage=true
			if i==50:
				cast=[]
				var death:Dictionary=e.duplicate()
				death.type="death"
				death.source="bolt"
				app.fx.retire([death])
				app.fx.consume([death])
			app.actors.sync([],cast,1./60.)
			app.fx.advance(1./60.,cast)
			if i==0:
				app.fx.consume([{"type":"pulse","pos":e.pos,"kind":"boss","radius":2.45,"id":43,"skin":s}])
			if i==15:
				for j in 3:print("Skin ",s," port ",j," contact ",app.actors.boss_stack(43,j))
			app.light.advance(1./60.)
			app.cam.advance(1./60.)
			app.island.advance(1./60.)
			if i in [-29,0,11,15,19,22,29,37,53,61,70,84,96]:
				for k in 2:await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(folder.path_join("%d-%03d.png"%[s,30+i]))
	app._quit_game()
