extends SceneTree
## Exercise eviction, rapid navigation and entering while a map is in flight.
const Main=preload("res://main.tscn")
var app=Main.instantiate()

func _initialize()->void:
	call_deferred("run")

func run()->void:
	app.qa=true
	root.add_child(app)
	current_scene=app
	for i in 45:await RenderingServer.frame_post_draw
	if app.page!="title":
		push_error("Title unavailable")
		quit(1)
		return
	for turn in 12:
		for j in app.OPEN_MAPS:
			var id:int=(j+1)%app.OPEN_MAPS
			if turn%3==0:
				app._maps((id+4)%app.OPEN_MAPS)
				app._maps((id+5)%app.OPEN_MAPS)
			app._maps(id)
			for tick in 180:
				await RenderingServer.frame_post_draw
				if app._map==id:break
			await RenderingServer.frame_post_draw
			if app._map!=id or app.island.layout.map_id!=id or app._recent_islands.size()>2 or not app.island.visible:
				push_error("Invalid island or cache at %d/%d"%[turn,id])
				quit(1)
				return
		print("PASS ",turn+1," nodes ",get_node_count()," CPU MiB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,
			" GPU MiB ",Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)
	app._maps(1)
	app._maps(4)
	app.difficulty=2
	app._enter()
	for tick in 180:
		await RenderingServer.frame_post_draw
		if app.page=="battle":break
	if app.page!="battle" or app.sim.map_id!=4 or app.sim.difficulty!=2:
		push_error("Latest request lost when starting a battle")
		quit(1)
		return
	print("CACHE PASS")
	app._quit_game()
