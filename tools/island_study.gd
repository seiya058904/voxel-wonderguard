extends SceneTree
## Repeatable captures through the actual battle scene. No profile writes.
## -- OUT_DIR [0,1,...|all] [home,reverse,detail,...] [quality]
## For comparison across tags, run the same script against both projects.
## Append "reel FPS SECONDS_PER_SHOT" for a single map. Encodes consecutive
## real renders as a reusable MJPEG scratch stream for offline transcoding.
const Main := preload("res://main.tscn")
const Ink := preload("res://ui/ink.gd")
var app = Main.instantiate()
var args := OS.get_cmdline_user_args()
var output: String
var failed := false
var film:FileAccess
var fps:=30
var frames:=165

func _initialize() -> void:
	call_deferred("_run")

func _frame(id: int, view: String, moment: float) -> void:
	app._home(true)
	app.hud.visible = view == "hud"
	app.hud.queue_redraw()
	match view:
		"atlas": app.cam.atlas(id)
		"reverse": app.cam.focus(Vector3(0,-.72,.3),161.,35.,24.9,true)
		"aerial": app.cam.focus(Vector3(0,0,.3),-7.,53.,24.,true)
		"edge": app.cam.focus(Vector3(0,-1.32,6.),-9.,26.,10.1,true)
		"west": app.cam.focus(Vector3(-9.54,1.46,-4.63),22.,28.,9.71,true)
		"east": app.cam.focus(Vector3(10.,1.33,-4.52),-23.,28.,9.59,true)
		"centre": app.cam.focus(Vector3(0.,1.39,-5.43),-9.,28.,9.94,true)
		"face": app.cam.focus(Vector3(12.,-2.28,5.28),23.,16.,9.94,true)
		"home","hud","later": pass
		_:
			var settings := view.split_floats("_")
			if settings.size()!=6:
				push_error("Invalid study viewpoint: " + view)
				failed=true
				return
			app.cam.focus(Vector3(settings[0],settings[1],settings[2]),settings[3],settings[4],settings[5],true)
	app.island.advance(moment-app.island.clock)
	app.light.advance(moment-app.light.sky_clock)
	for j in 5: await RenderingServer.frame_post_draw
	if film:
		for j in frames:
			if j>0:
				app.island.advance(1./fps)
				app.light.advance(1./fps)
				await RenderingServer.frame_post_draw
			var shot:=root.get_texture().get_image()
			var bytes:=shot.save_jpg_to_buffer(.965)
			if bytes.is_empty() or shot.get_size()!=root.size or not film.store_buffer(bytes):
				push_error("Frame write failed at %d of %s" % [j,view])
				failed=true
				return
		print("REEL ",id," ",view," ",frames," frames @ ",fps," last t=",app.island.clock)
		return
	var frame := root.get_texture().get_image()
	var path := output.path_join("%02d-%s.jpg" % [id,view])
	if frame.get_size()!=root.size or frame.save_jpg(path,.957)!=OK:
		push_error("Cannot capture %s" % path)
		failed = true
	print("STILL ",id," ",Ink.NAMES[id]," ",view," t=",app.island.clock,
		" ",frame.get_size()," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		" triangles=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func _run() -> void:
	if args.is_empty() or DisplayServer.get_name()=="headless":
		push_error("Specify an output directory and a graphics renderer.")
		quit(2)
		return
	if root.size.x==1920 and root.size.y!=1080:
		root.borderless=true
		root.size=Vector2i(1920,1080)
		await process_frame
	output = args[0]
	DirAccess.make_dir_recursive_absolute(output)
	app.qa = true
	root.add_child(app)
	current_scene = app
	for j in 6: await RenderingServer.frame_post_draw
	app.set_process(false)
	app.book.prefs.tutorial = false
	app.book.prefs.quality = int(args[3]) if args.size()>3 else 2
	app.book.prefs.rightbar = false
	app._apply_options()
	if app.book.prefs.quality==0: app.light.sun.shadow_enabled=false
	app.hud.pointer = Vector2(4.,150.)
	var maps := range(Ink.NAMES.size())
	if args.size()>1 and args[1]!="all":
		maps.clear()
		for key in args[1].split(","): maps.append(int(key))
	if args.size()>4 and args[4]=="reel":
		if maps.size()!=1 or args.size()!=7:
			push_error("Reel mode requires one map, camera list, FPS and shot duration")
			quit(2)
			return
		fps=clampi(int(args[5]),1,120)
		frames=maxi(1,roundi(float(args[6])*fps))
		film=FileAccess.open(output.path_join("island.mjpg"),FileAccess.WRITE)
		if not film:
			push_error("Cannot create reel in "+output)
			quit(2)
			return
	for id in maps:
		app.map_choice=id
		app._enter()
		if app.page!="battle" or app.island.layout.map_id!=id or app.sim.map_id!=id:
			push_error("Wrong battle in study")
			quit(1)
			return
		app.fade=0.
		var shot_time:=.794
		for view in (args[2] if args.size()>2 else "home").split(","):
			await _frame(id,view,shot_time if film else (6.15 if view=="later" else 1.84))
			shot_time+=float(frames)/fps
			if failed:break
	if film:film.close()
	if failed:
		quit(1)
	else:
		app._quit_game()
