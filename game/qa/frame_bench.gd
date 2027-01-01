extends SceneTree
## Measure uncapped wall time on a physical GPU. The simulation advances by
## exactly 1/60 s of game time per frame for comparable runs, even at 180 fps.
## godot --path game --disable-vsync --audio-driver Dummy --resolution 1920x1080
##       --script res://qa/frame_bench.gd -- tag map wave skip quality frames [stress] [triple] [frontier] [metrics] [dense]
const Main=preload("res://main.tscn")
const Strategy=preload("res://sim/strategy.gd")
const Battle=preload("res://sim/battle.gd")
const Cast=preload("res://units/cast.gd")
var app=Main.instantiate()
var sim=app.sim
var bot
var args:=OS.get_cmdline_user_args()
var map_id:=0
var wave:=18
var skip:=17.
var sample_size:=420
var stresses:=false
var warm:=120
var members:=Battle.SKIN_COUNT
var report:Dictionary={}
var dt:=1./60.

func _initialize()->void:
	call_deferred("run")

func _fail(note:String)->void:
	push_error(note)
	if app.is_inside_tree():app.sound.silence()
	quit(1)

func _prepare()->bool:
	app.map_choice=map_id
	app._enter()
	app.fade=0.
	app.hud.pointer=Vector2(9,99)
	bot=Strategy.new(app.island,"tactical" if wave>20 else "panorama")
	bot.use_lineup(Battle.RECOMMENDED_LINEUP)
	if stresses:
		sim.endless=true
		sim.wave=wave-1
		sim.gold=2_000_000
		# Keep the legacy lattice for paired samples. Dense visits every legal
		# cell in row order and still enforces the actual spacing and terrain.
		var dense:=args.has("dense")
		var land:=preload("res://world/layout.gd")
		for z in (range(-land.EXTENT.y,land.EXTENT.y) if dense else range(-7,8,2)):
			for x in (range(-land.EXTENT.x,land.EXTENT.x) if dense else range(-13,14,2)):
				var spot:=land.centre(x,z) if dense else Vector2(x,z)
				if not app.island.can_build(spot) or not sim.can_place(spot):continue
				var n:int=sim.towers.size()
				var role:String=Cast.TOWERS[n%6]
				var style:=posmod(n+floori(n/6.),members)
				if not Battle.Arsenal.TRAITS[style].has(role):style-=1
				var who:int=sim.build(role,spot,style)
				for branch in [0,0,1+n%2]:
					if not sim.upgrade(who,branch):return false
				if sim.towers.size()==48:break
			if sim.towers.size()==48:break
		if not sim.start_wave():return false
		for i in 262:
			var role:String="boss" if i%45==0 else Cast.ENEMIES[i%6]
			sim._spawn(role,(i+.5)/262.*sim.path_length*.53,false,i)
			sim.enemies.back().skin=posmod(i+floori(i/6.),Battle.SKIN_COUNT)
	else:
		while sim.wave<wave:
			match sim.phase:
				"ready":
					if not bot.begin(sim):return false
				"victory":sim.continue_endless()
				"active":
					bot.fight(sim)
					sim.step(.1)
				_:return false
			sim.take_events()
		for j in roundi(skip*10.):
			bot.fight(sim)
			sim.step(.1)
			sim.take_events()
	if sim.phase!="active":return false
	sim.take_events()
	app.hud.begin_battle()
	app._preview()
	app.actors.prewarm(sim.preview(sim.wave).variants)
	return true

func _frame()->void:
	if not stresses:bot.fight(sim)
	app._process(dt)

func _summary(measurements:Array)->Dictionary:
	var numbers:=measurements.duplicate()
	numbers.sort()
	var sum:=0.
	for n in numbers:sum+=n
	var n:=numbers.size()
	return {"mean":snappedf(sum/n,.001),"p50":numbers[roundi(.5*(n-1))],
		"p95":numbers[ceili(.95*n)-1],"p99":numbers[ceili(.99*n)-1],"max":numbers[-1]}

func _measure(q:int)->Dictionary:
	app.book.prefs.quality=q
	app._apply_options()
	if not _prepare():return {}
	app.speed=3 if args.has("triple") else 1
	var handle:=root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(handle,true)
	for i in warm:
		_frame()
		await RenderingServer.frame_post_draw
	var frames:=[]
	var work:=[]
	var gpu:=[]
	var cpu:=[]
	var draws:=[]
	var tris:=[]
	var population:=[]
	var over_budget:=0
	var slow:=[]
	var builds:=[]
	var compilation_before:=_pipelines()
	var nodes:=0
	var gpu_mem:=0.
	var rss:=0.
	var first:int=sim.kills
	var start:=Time.get_ticks_usec()
	var prev:=start
	var live:float=sim._clock
	for i in sample_size:
		var a:=Time.get_ticks_usec()
		_frame()
		work.append((Time.get_ticks_usec()-a)*.001)
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		var delay:=now-prev
		prev=now
		frames.append(delay*.001)
		if delay>16667:
			over_budget+=1
			slow.append([i,delay*.001,work.back(),sim.enemies.size()])
		var pipelines:=_pipelines()
		if compilation_before!=pipelines:builds.append([i,delay*.001,pipelines])
		compilation_before=pipelines
		gpu.append(snappedf(RenderingServer.viewport_get_measured_render_time_gpu(handle),.001))
		cpu.append(snappedf(RenderingServer.viewport_get_measured_render_time_cpu(handle),.001))
		draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		tris.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		population.append(sim.enemies.size())
		if i%10==0:
			nodes=maxi(nodes,int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
			rss=maxf(rss,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.)
			gpu_mem=maxf(gpu_mem,Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.)
		if sim.phase!="active":
			push_error("Capture ended outside combat, reduce skip time")
			return {}
	var ms:=(prev-start)*.001
	var data:={"quality":q,"start_sim":snappedf(live,.001),"end_sim":snappedf(sim._clock,.001),
		"fps":snappedf(1000.*sample_size/ms,.1),"frames":sample_size,"wall_ms":ms,
		"frame_ms":_summary(frames),"simulation_work_ms":_summary(work),"gpu_reported_ms":_summary(gpu),
		"render_cpu_ms":_summary(cpu),"draws":_summary(draws),"triangles":_summary(tris),
		"enemies":_summary(population),"memory_static_mib":snappedf(rss,.01),"gpu_allocated_mib":snappedf(gpu_mem,.01),
		"towers":sim.towers.size(),"kills":sim.kills-first,"frames_over_16_67ms":over_budget,"max_nodes":nodes,
		"frame_spikes":slow,"compilations":builds}
	RenderingServer.viewport_set_measure_render_time(handle,false)
	if not args.has("metrics"):
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../evidence/%s-q%d.png"%[args[0],q]))
	return data

func _pipelines()->Array:
	return [Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW),
		Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH),
		Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_CANVAS),
		Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION)]

func run()->void:
	if DisplayServer.get_name()=="headless" or args.size()<6 or not Engine.get_write_movie_path().is_empty():
		_fail("Use the native render backend with benchmark arguments")
		return
	map_id=int(args[1])
	wave=int(args[2])
	skip=float(args[3])
	sample_size=maxi(90,int(args[5]))
	stresses=args.has("stress")
	if args.has("frontier"):members=Cast.TOWER_STYLES.size()
	Engine.max_fps=0
	if root.size.x==1920 and root.size.y!=1080:
		root.borderless=true
		root.size=Vector2i(1920,1080)
		await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	app.qa=true
	root.add_child(app)
	current_scene=app
	for i in 10:await RenderingServer.frame_post_draw
	app.set_process(false)
	app.book.prefs.tutorial=false
	report={"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_current_rendering_method(),
		"build":"debug" if OS.is_debug_build() else "release","gpu":RenderingServer.get_video_adapter_name(),
		"cpu":OS.get_processor_name(),"os":OS.get_name()+" "+OS.get_version(),"resolution":[root.size.x,root.size.y],
		"wave":wave,"map":map_id,"members":members,"speed":3 if args.has("triple") else 1,"synthetic":stresses,"dense":args.has("dense"),"warm":warm,"results":[]}
	for q in ([0,1,2,3] if args[4]=="all" else [int(args[4])]):
		var sample:=await _measure(q)
		if sample.is_empty():
			_fail("Unable to collect active battle frames")
			return
		report.results.append(sample)
		print("Bench Q",q," FPS ",sample.fps," frame ",sample.frame_ms," GPU ",sample.gpu_reported_ms," enemies ",sample.enemies.max," draws ",sample.draws.max)
	var out:=FileAccess.open(ProjectSettings.globalize_path("res://../evidence/"+args[0]+".json"),FileAccess.WRITE)
	out.store_string(JSON.stringify(report,"\t",true))
	out.close()
	app._quit_game()
