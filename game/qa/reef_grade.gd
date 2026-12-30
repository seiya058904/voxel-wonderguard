extends SceneTree
## Compare color keys on the deployed reef. Keep camera and fauna at exactly the same time.
const Main=preload("res://main.tscn")
var app=Main.instantiate()
var opts:=OS.get_cmdline_user_args()
var directory:String
var q:=3

func _initialize()->void:
	call_deferred("run")

func capture(i:int)->void:
	for f in 8:await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png(directory.path_join("grade%d.png"%i))

func run()->void:
	directory=ProjectSettings.globalize_path("res://../evidence/"+opts[0])
	DirAccess.make_dir_recursive_absolute(directory)
	app.qa=true
	root.add_child(app)
	current_scene=app
	for j in 4:await RenderingServer.frame_post_draw
	app.set_process(false)
	if opts.size()>1:q=clampi(int(opts[1]),0,3)
	app.book.prefs.quality=q
	app.book.prefs.tutorial=false
	app.book.prefs.auto=false
	app._apply_options()
	app.map_choice=7
	app._enter()
	app.hud.visible=false
	app._home(true)
	if opts.has("front"):app.cam.focus(Vector3(8.0,1.72,-4.2),-32.,23.,7.42,true)
	app.island.advance(1.84)
	app.light.advance(1.84)
	await capture(0)
	var s=app.light
	var e:Environment=s.env
	var presets:=[
		["ffc58d",2.04,-48,-132,"bdeaff",.34,"abe1ff",.43,1.126,.947,1.16,.017],
		["ffe8d0",1.84,-51,-69,"899dea",.405,"ffcc8b",.425,1.146,.978,1.165,.019],
		["ffe3ab",1.84,-46,-127,"95bbff",.422,"8fe7ff",.32,1.162,.937,1.215,.016],
		["ffc78d",2.16,-46,-62,"92b7ff",.379,"63edff",.38,1.122,1.,1.115,.02],
		["ffecd4",1.87,-59,-137,"b6c4ff",.34,"ffe2ca",.487,1.146,.971,1.165,.016]]
	for j in presets.size():
		var p:Array=presets[j]
		s.sun.light_color=Color(p[0])
		s.sun.light_energy=p[1]
		s.sun.rotation_degrees=Vector3(p[2],p[3],0.)
		s.rays.set_shader_parameter("sun_vector",s.sun.global_transform.basis.z)
		s.rays.set_shader_parameter("density",p[11])
		e.ambient_light_color=Color(p[4])
		e.ambient_light_energy=p[5]
		s.rim.light_color=Color(p[6])
		s.rim.light_energy=p[7]
		s.rim.rotation_degrees=Vector3(-19.,39. if p[3] < -90 else 134.,0.)
		e.adjustment_contrast=p[8]
		e.tonemap_exposure=p[9]
		e.adjustment_saturation=p[10]
		await capture(j+1)
	app._quit_game()
