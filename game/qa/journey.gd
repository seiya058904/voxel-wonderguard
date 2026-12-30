extends SceneTree
## Repeatable input-level play test. No writes to the player's profile.
const Main=preload("res://main.tscn")
var app=Main.instantiate()
var folder:=""
var bad:=false
var quick:=false
var cmds:=OS.get_cmdline_user_args()
var user_folder:=""

func _initialize()->void:
	call_deferred("run")

func frames(n:=1)->void:
	for j in n:
		if is_instance_valid(app) and app.is_node_ready() and not app.is_processing() and not app.is_queued_for_deletion():
			app._process(0.)
		await RenderingServer.frame_post_draw

func snap(tag:String,count:int=3)->void:
	await frames(count)
	if quick:return
	var path:=folder.path_join(tag+".png")
	root.get_texture().get_image().save_png(path)
	print(tag," ",app.page," | ",app.sim.wave,"  ",app.sim.gold,"  ",app.sim.lives)

func check(condition:bool,key:String)->void:
	if condition:return
	print("FAIL ",key," | ",app.page," | ",app.hud.toast)
	bad=true

func cursor(p:Vector2)->void:
	var ev:=InputEventMouseMotion.new()
	ev.position=p
	ev.global_position=p
	root.push_input(ev,true)

func click(p:Vector2,mb:MouseButton=MOUSE_BUTTON_LEFT)->void:
	cursor(p)
	for press in [true,false]:
		var ev:=InputEventMouseButton.new()
		ev.position=p
		ev.global_position=p
		ev.button_index=mb
		ev.pressed=press
		root.push_input(ev,true)
	await frames(2)

func tap(act:String)->void:
	await frames(1)
	var box:Rect2=app.hud.bounds(act)
	check(box.has_area(),"button "+act)
	if box.has_area():
		check(app.hud.at(box.get_center())==act,"overlap "+act)
		await click(box.get_center())
	cursor(Vector2(3.,112.))

func key(code:Key)->void:
	for press in [true,false]:
		var ev:=InputEventKey.new()
		ev.keycode=code
		ev.pressed=press
		root.push_input(ev,true)
	await frames(2)

func time(secs:float)->void:
	# Advance fixed real input intervals for deterministic UI state regardless of test GPU.
	for i in roundi(secs*60):app._process(1./60.)
	await frames(2)

func setup()->void:
	app.qa=true
	app.qa_folder=user_folder
	root.add_child(app)
	current_scene=app
	await frames(6)
	app.set_process(false)
	await time(1.2)

func run()->void:
	user_folder=ProjectSettings.globalize_path("res://../scratch/drive_%s"%Time.get_ticks_usec())+"_"+str(OS.get_process_id())
	quick=cmds.has("fast")
	folder=ProjectSettings.globalize_path("res://../evidence/%s"%("journey" if cmds.is_empty() else cmds[0]))
	DirAccess.make_dir_recursive_absolute(folder)
	await setup()
	await snap("01-title")
	await tap("guide")
	await snap("02-guide")
	await tap("show_foes")
	await tap("view_6_2")
	await time(.4)
	await snap("03-boss")
	await key(KEY_ESCAPE)
	await tap("options")
	await snap("04-settings")
	await tap("section1")
	await snap("05-sound")
	await tap("section2")
	await snap("06-access")
	await tap("cancel")
	await tap("help")
	await snap("07-help")
	await tap("cancel")
	await tap("maps")
	await time(.66)
	await snap("08-world")
	await tap("map1")
	await time(.48)
	await snap("09-autumn")
	await tap("map2")
	await tap("difficulty1")
	check(app.difficulty==1,"change difficulty")
	await time(.5)
	await snap("10-port")
	await tap("difficulty0")
	await tap("map0")
	await tap("new")
	await time(.8)
	await snap("11-field")
	check(app.sim.wave==0 and app.sim.gold==445,"starting money")
	await tap("start")
	check(app.sim.phase=="ready","no empty first wave")
	await tap("shop")
	await time(2.)
	await snap("12-shop")
	await tap("shop_0_0")
	await click(app.cam.project(Vector2(-15,9)))
	check(app.sim.towers.is_empty(),"reject invalid site")
	var point:Vector2=app.cam.project(Vector2(-4.5,-1))
	cursor(point)
	await time(2.)
	await snap("13-drop")
	await click(point)
	check(app.sim.towers.size()==1 and app.sim.gold==335,"placed bolt")
	await click(point-Vector2(0,28))
	await snap("14-select")
	await tap("upgrade0")
	check(app.sim.gold==220,"upgrade price")
	await tap("aim1")
	await tap("sell")
	await snap("15-sell")
	await tap("confirm_sell")
	check(app.sim.towers.is_empty() and app.sim.gold==445,"full refund")
	await key(KEY_1)
	await click(point)
	await key(KEY_4)
	await click(app.cam.project(Vector2(1.5,2.5)))
	await tap("forecast")
	await snap("16-forecast")
	await tap("forecast")
	await tap("start")
	check(app.sim.phase=="active","start wave")
	await time(3.1)
	await snap("17-combat")
	await tap("speed")
	check(app.speed==2,"speed")
	await tap("meteor")
	check(app.tool=="meteor","select skill")
	if not app.sim.enemies.is_empty():
		await click(app.cam.project(app.sim.enemies[0].pos))
	await time(.29)
	await snap("18-skill")
	await key(KEY_ESCAPE)
	check(app.page=="pause","pause")
	await snap("19-pause")
	await tap("options")
	await tap("section0")
	await tap("set_rightbar_1")
	await tap("cancel")
	await tap("cancel")
	await time(.3)
	await snap("20-rack")
	check(app.book.prefs.rightbar and app.sim.wave==1,"layout switch")
	await key(KEY_P)
	await tap("menu")
	await time(.6)
	await snap("21-continue")
	check(app.book.last==0,"resume slot 0")
	var gold:int=app.sim.gold
	var data:Dictionary=app.sim.snapshot()
	app.sound.silence()
	await frames(12)
	app.queue_free()
	await frames(3)
	app=Main.instantiate()
	await setup()
	await tap("continue")
	check(app.in_game and app.page=="pause","resumed paused")
	check(app.book.prefs.rightbar and app.sim.gold==gold and app.sim.wave==1,"persistent load")
	var result:Dictionary=app.sim.snapshot()
	for k in data.keys():
		if result[k]!=data[k]:print("mismatch ",k," ",str(result[k]).left(95)," vs ",str(data[k]).left(95))
	check(result==data,"exact snapshot")
	await tap("cancel")
	await time(3.)
	await snap("22-resumed")
	await time(18.)
	check(app.sim.wave==1 and app.sim.phase=="ready","wave done")
	await tap("auto")
	await time(3.)
	check(app.sim.wave==2 and app.sim.phase=="active","auto advance")
	await key(KEY_P)
	await tap("restart")
	await snap("23-restart")
	await tap("confirm")
	check(app.sim.towers.is_empty() and app.sim.wave==0,"restart")
	await key(KEY_ESCAPE)
	await tap("menu")
	await tap("quit")
	await snap("24-quit")
	print("JOURNEY ", "FAILED" if bad else "PASSED"," | ",user_folder)
	if bad:
		app.sound.silence()
		await frames(25)
		quit(1)
		return
	await tap("confirm")
