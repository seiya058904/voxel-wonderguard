extends SceneTree
const Main=preload("res://main.tscn")
const Haze=preload("res://core/shafts.gdshader")
var game:=Main.instantiate()
var args:=OS.get_cmdline_user_args()
var cloud:=FogVolume.new()
var mat:=ShaderMaterial.new()

func _initialize()->void:
	call_deferred("run")

func save(folder:String,label:String)->void:
	for i in 12:await RenderingServer.frame_post_draw
	var p:=root.get_texture().get_image()
	p.save_png(folder.path_join(label+".png"))

func run()->void:
	game.qa=true
	root.add_child(game)
	for j in 6:await RenderingServer.frame_post_draw
	game.set_process(false)
	game.book.prefs.quality=3
	game._apply_options()
	game.map_choice=int(args[1])
	game._enter()
	game.fade=0.
	game.hud.visible=false
	var folder:=ProjectSettings.globalize_path("res://../evidence/"+args[0])
	DirAccess.make_dir_recursive_absolute(folder)
	var l=game.light
	var e:Environment=l.env
	var camera=game.cam
	if args.has("close"):camera.focus(Vector3(6.96,1.85,-4.),-34.,24.,8.75,true)
	if game.map_choice==0:game.actors.sync(game._idle_group,[],.3)
	game.island.advance(3.9)
	await save(folder,"original")
	l.sun.light_angular_distance=.4
	l.sun.shadow_blur=1.42
	l.sun.light_energy=1.86
	l.sun.light_color=Color("ffe8be")
	l.sun.rotation_degrees=Vector3(-43,-119,0)
	l.rim.rotation_degrees=Vector3(-24,38,0)
	l.rim.light_color=Color("fff1db")
	l.rim.light_energy=.35
	e.ambient_light_color=Color("b1d1ff")
	e.ambient_light_energy=.45
	e.tonemap_exposure=.95
	e.adjustment_saturation=1.13
	e.adjustment_contrast=1.12
	await save(folder,"angle")
	l.sun.light_angular_distance=0.
	e.volumetric_fog_enabled=true
	e.volumetric_fog_density=.0
	e.volumetric_fog_sky_affect=.0
	e.volumetric_fog_ambient_inject=1.4
	e.volumetric_fog_anisotropy=.21
	e.volumetric_fog_length=75.
	e.volumetric_fog_detail_spread=.35
	e.volumetric_fog_temporal_reprojection_enabled=false
	l.sun.light_volumetric_fog_energy=2.33
	game.add_child(cloud)
	cloud.size=Vector3(50.,18.,39.)
	cloud.position.y=6.5
	mat.shader=Haze
	cloud.material=mat
	mat.set_shader_parameter("sun_vector",l.sun.global_transform.basis.z)
	await save(folder,"shafts")
	mat.set_shader_parameter("density",.074)
	await save(folder,"heat")
	e.glow_intensity=1.12
	e.glow_hdr_threshold=1.1
	e.glow_bloom=.078
	e.adjustment_saturation=1.22
	e.ambient_light_energy=.34
	l.sun.light_energy=1.89
	l.rim.light_energy=.30
	mat.set_shader_parameter("density",.026)
	await save(folder,"bloom")
	l.sun.rotation_degrees=Vector3(-45,-62,0)
	l.rim.rotation_degrees=Vector3(-28,135,0)
	mat.set_shader_parameter("sun_vector",l.sun.global_transform.basis.z)
	await save(folder,"side")
	l.sun.rotation_degrees=Vector3(-40,-132,0)
	l.rim.rotation_degrees=Vector3(-28,25,0)
	mat.set_shader_parameter("sun_vector",l.sun.global_transform.basis.z)
	e.glow_bloom=.044
	e.glow_intensity=.94
	e.adjustment_saturation=1.16
	e.ambient_light_energy=.41
	e.tonemap_mode=Environment.TONE_MAPPER_AGX
	await save(folder,"agx")
	e.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	await save(folder,"filmic")
	game._quit_game()
