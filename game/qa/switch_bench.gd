extends SceneTree
## Measure a first selection in a new process and its first revisit. No shader
## cache reset. Start at a completed frame, include the click and every frame.
const Main=preload("res://main.tscn")
var app=Main.instantiate()
var args:=OS.get_cmdline_user_args()
var viewport:RID

func _initialize()->void:
	call_deferred("run")

func memory()->Array:
	return [Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.]

func pipelines()->Array:
	return [Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW),
		Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH),
		Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS),
		Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)]

func measure(id:int)->Dictionary:
	var before:=memory()
	var init:=pipelines()
	var times:=[]
	var render:=[]
	var gpu:=[]
	var load_ms:=-1.
	var peak:=before.duplicate()
	var begin:=Time.get_ticks_usec()
	var prev:=begin
	app._click("map%d"%id)
	var handler:=(Time.get_ticks_usec()-begin)*.001
	for n in 120:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		times.append((now-prev)*.001)
		prev=now
		if load_ms<0 and app._map==id and app.island.layout.map_id==id:
			load_ms=(now-begin)*.001
		var m:=memory()
		for k in 2:peak[k]=maxf(peak[k],m[k])
		render.append(RenderingServer.viewport_get_measured_render_time_cpu(viewport))
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(viewport))
	var after:=memory()
	var ordered:=times.duplicate()
	ordered.sort()
	return {"load_ms":load_ms,"handler":handler,"p95":ordered[113],"p99":ordered[118],"max":ordered[-1],
		"mem_before":before,"mem_after":after,"mem_peak":peak,"start_pipelines":init,"end_pipelines":pipelines(),
		"render_cpu_max":render.max(),"render_gpu_max":gpu.max(),"frames_ms":times}

func run()->void:
	Engine.max_fps=60
	app.qa=true
	# Use the same maps screen on both sides, including the valley which is
	# normally already resident at title. Suppress only the automatic title.
	app._closing=true
	root.add_child(app)
	current_scene=app
	for i in 4:await RenderingServer.frame_post_draw
	app._closing=false
	viewport=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport,true)
	var id:=int(args[1])
	var other:=1 if id==0 else 0
	app._maps(other)
	for i in 60:await RenderingServer.frame_post_draw
	if app._map!=other:
		push_error("Initial island unavailable")
		quit(1)
		return
	var report:={"map":id,"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_current_rendering_method(),
		"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"resolution":str(root.size),
		"quality":app.book.prefs.quality,"cold":await measure(id)}
	app._click("map%d"%other)
	for i in 60:await RenderingServer.frame_post_draw
	report.hot=await measure(id)
	var out:=FileAccess.open("res://../evidence/v11/%s-%d.json"%[args[0],id],FileAccess.WRITE)
	out.store_string(JSON.stringify(report,"",true))
	out.close()
	print("SWITCH ",id," cold ",report.cold.load_ms," hot ",report.hot.load_ms," max ",report.cold.max," GPU ",report.cold.render_gpu_max)
	if report.cold.load_ms<0 or report.hot.load_ms<0:push_error("Switch timed out")
	app._quit_game()
