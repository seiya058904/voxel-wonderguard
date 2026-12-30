extends SceneTree
const Lighting = preload("res://core/lighting.gd")
const Orbit = preload("res://core/orbit.gd")
const Landscape = preload("res://world/island.gd")

func _initialize():
	call_deferred("run")

func run():
	var scene = Node3D.new()
	root.add_child(scene)
	var lights = Lighting.new()
	scene.add_child(lights)
	var cam = Orbit.new()
	scene.add_child(cam)
	var world = Landscape.new()
	scene.add_child(world)
	var args=OS.get_cmdline_user_args()
	var id=int(args[1]) if args.size()>1 else 0
	var q=int(args[2]) if args.size()>2 else 3
	lights.theme(id)
	lights.set_quality(q)
	world.build(id,q)
	if args.size()>3: cam.title()
	cam.snap()
	world.advance(1.32)
	for i in 9: await RenderingServer.frame_post_draw
	var im = root.get_texture().get_image()
	im.save_png(ProjectSettings.globalize_path("res://../evidence/"+args[0]+".png"))
	print("Draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " Tris ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	quit()
