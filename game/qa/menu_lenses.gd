extends SceneTree
## Pull the same game menu at several moments and aspect ratios.
const Main=preload("res://main.tscn")
var app=Main.instantiate()
var args:=OS.get_cmdline_user_args()
var folder:String

func _initialize()->void:
	call_deferred("run")

func picture(label:String)->void:
	app.fade=0.
	app.hud.pointer=Vector2(7,93)
	app.hud.update_battle(.03,false)
	for i in 5:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join(label+".png"))

func run()->void:
	if root.size.x==1920 and root.size.y!=1080:
		root.borderless=true
		root.size=Vector2i(1920,1080)
		await process_frame
	folder=ProjectSettings.globalize_path("res://../evidence/"+args[0])
	DirAccess.make_dir_recursive_absolute(folder)
	app.qa=true
	root.add_child(app)
	current_scene=app
	for i in 6:await RenderingServer.frame_post_draw
	app.set_process(false)
	app.book.prefs.quality=3
	app._apply_options()
	print("Menu ",root.size," canvas ",app.hud.size)
	for j in 3:
		var initial:float=[.97,9.47,27.56][j]
		app.cam._moment=initial
		app._seconds=initial
		for i in 14:app._process(.034)
		await picture("title-%d"%j)
	if args.has("only"):
		app._quit_game()
		return
	for id in app.OPEN_MAPS:
		app._maps(id)
		for i in 60:
			app._process(.016)
			await RenderingServer.frame_post_draw
			if app._map==id:break
		if app._map!=id:
			push_error("Timed out loading %d"%id)
			quit(1)
			return
		await picture("map-%d"%id)
	app._maps(0)
	app._enter()
	while app._launch>=0:
		app._process(.016)
		await RenderingServer.frame_post_draw
	await picture("intro")
	app.book.prefs.rightbar=true
	app._home(true)
	await picture("right")
	app._quit_game()
