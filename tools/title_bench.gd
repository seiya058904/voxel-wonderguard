extends SceneTree
## Pass this same external script to both projects. Elapsed time starts at
## engine initialization. The driver and OS caches are intentionally left alone.
const Main = preload("res://main.tscn")

func _initialize() -> void:
	call_deferred("_measure")

func _measure() -> void:
	var app := Main.instantiate()
	app.qa = true
	root.add_child(app)
	current_scene = app
	for frame in 300:
		await RenderingServer.frame_post_draw
		if app.page=="title":
			print("TITLE_US ",Time.get_ticks_usec())
			app._quit_game()
			return
	push_error("The game did not reach the title")
	quit(1)
