extends SceneTree
## Compare the directional-shadow bias on all six terrain palettes.
const Lighting=preload("res://core/lighting.gd")
const Orbit=preload("res://core/orbit.gd")
const Land=preload("res://world/island.gd")
var lights:=Lighting.new()
var camera:=Orbit.new()
var world:=Land.new()
var opts:=OS.get_cmdline_user_args()

func _initialize()->void:
	call_deferred("run")

func run()->void:
	for n in [lights,camera,world]:root.add_child(n)
	camera.home()
	camera.snap()
	var folder:=ProjectSettings.globalize_path("res://../evidence/"+opts[0])
	DirAccess.make_dir_recursive_absolute(folder)
	for id in 6:
		lights.theme(id)
		world.build(id,0)
		world.advance(3.12)
		for key in (["before","strong","soft","mid"] if opts.has("compare") else ["low","mid","high","ultra"]):
			var quality:=maxi(0,["low","mid","high","ultra"].find(key))
			lights.set_quality(quality)
			world.set_quality(quality)
			if key=="strong" or key=="soft":
				lights.sun.shadow_normal_bias=.76
				lights.sun.shadow_bias=.09
				if key=="soft":RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW)
			elif key=="before":
				lights.sun.shadow_normal_bias=.38
				lights.sun.shadow_bias=.024
			for i in 6:await RenderingServer.frame_post_draw
			print("Terrain ",id," ",key," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," triangles=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
			root.get_texture().get_image().save_png(folder.path_join("%d-%s.png"%[id,key]))
	quit()
