extends SceneTree
## Developer-only scenery review. Captures the chosen rendering backend.
## --script res://world/preview.gd -- NAME MAP QUALITY SIZE YAW PITCH X Z Y TIME
## --rendering-method gl_compatibility and --no-shadow approximate Web Q0
## colour and silhouettes, not browser frame timings or mobile fill rates.
const Island := preload("res://world/island.gd")
const Lighting := preload("res://core/lighting.gd")
const Orbit := preload("res://core/orbit.gd")
var cam := Orbit.new()
var stage := Node3D.new()
var world := Island.new()
var args := OS.get_cmdline_user_args()

func arg(i: int, fallback: float) -> float:
	return args[i].to_float() if args.size() > i else fallback

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	root.add_child(stage)
	stage.add_child(world)
	stage.add_child(cam)
	var map_id := int(arg(1, 0.0))
	var level := int(arg(2, 3.0))
	var lights := Lighting.new()
	stage.add_child(lights)
	# An optional reference rig can light a prototype before its own sky is ready.
	var light_override := args.find("--lighting")
	var lighting_id := int(arg(light_override+1,map_id)) if light_override>=0 else map_id
	lights.theme(lighting_id)
	lights.set_quality(level)
	if "--no-shadow" in args:
		lights.sun.shadow_enabled = false
	var centre := Vector3(arg(6, 0), arg(8, 0), arg(7, 0.45))
	if "--atlas" in args:
		cam.atlas(map_id)
	else:
		cam.focus(centre,arg(4,7),arg(5,43),arg(3,20.15),true)
	var start := Time.get_ticks_usec()
	world.build(map_id, level)
	print("Build %.2f ms" % ((Time.get_ticks_usec() - start) / 1000.0))
	world.advance(arg(9, 1.84))
	lights.advance(arg(9, 1.84))
	if "--parts" in args:
		for n in world.find_children("*","MultiMeshInstance3D",true,false):
			if n.is_visible_in_tree() and n.multimesh.instance_count>=250:
				print(n.name,": ",n.multimesh.instance_count)
	if DisplayServer.get_name() == "headless":
		quit()
		return
	for j in 8:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var label := args[0].validate_filename() if not args.is_empty() else "preview"
	var jpeg := "--jpg" in args
	var target := ProjectSettings.globalize_path("res://../evidence/landscape/" + label + (".jpg" if jpeg else ".png"))
	var err := image.save_jpg(target, .94) if jpeg else image.save_png(target)
	print("Frame %s: %s. %d draw calls, %d primitives." % [target, error_string(err),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	await preload("res://core/retirement.gd").drain(self)
	quit(0 if err == OK else 1)
