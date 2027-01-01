extends "res://qa/review_player.gd"
## Measure click -> draw through the actual GUI and record legal placement
## coordinates for the external browser replay. Never read the user's archive.
var measures:={}
var start:int

func begin()->void:
	await RenderingServer.frame_post_draw
	start=Time.get_ticks_usec()

func finish(key:String)->void:
	await RenderingServer.frame_post_draw
	measures[key]=snappedf((Time.get_ticks_usec()-start)*.001,.001)

func click(key:String)->void:
	var p:Vector2=app.hud.bounds(key).get_center()
	_assert(app.hud.at(p)==key,"no button "+key,true)
	_motion(p)
	_button(p,MOUSE_BUTTON_LEFT,true)
	_button(p,MOUSE_BUTTON_LEFT,false)

func _run()->void:
	Engine.max_fps=60
	await _launch()
	await _wait(48)
	for key in ["options","cancel","guide","show_foes","shelf4","view_6_7","demo","demo_next","cancel","cancel","maps"]:
		await begin()
		click(key)
		await finish(key if key!="cancel" else "close_"+app.page)
		await _wait(10)
	await begin()
	click("new")
	await finish("enter")
	await _wait(40)
	var origin:=_spot(0)
	await begin()
	click("pick0")
	await finish("first_pick")
	await begin()
	_button(origin,MOUSE_BUTTON_LEFT,true)
	_button(origin,MOUSE_BUTTON_LEFT,false)
	await finish("first_build")
	await _wait(8)
	await _tap(origin)
	await begin()
	app._key(KEY_U)
	await finish("upgrade")
	await _key(KEY_ESCAPE)
	await begin()
	app._key(KEY_SPACE)
	await finish("start")
	if not app.sim.enemies.is_empty():measures.spawn=measures.start
	var prev:=Time.get_ticks_usec()
	while app.sim.enemies.is_empty():
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		measures.spawn=(now-prev)*.001
		prev=now
	await _wait(8)
	await _key(KEY_F)
	var target:Vector2=app.cam.project(app.sim.enemies[0].pos)
	await begin()
	_button(target,MOUSE_BUTTON_LEFT,true)
	_button(target,MOUSE_BUTTON_LEFT,false)
	await finish("meteor")
	_assert(app.sim.skill_cd>0. and app.sim.towers[0].level==2,"combat actions",true)
	await _wait(24)
	await _key(KEY_P)
	await _press("menu")
	await begin()
	click("continue")
	await finish("restore")
	_assert(app.page=="pause" and app.sim.towers[0].level==2,"restore active slot",true)
	print("INTERACTIONS ",measures)
	var routes:=[]
	for id in app.OPEN_MAPS:
		app.map_choice=id
		app._enter()
		await _wait(39)
		var seats:=[]
		app.sim.gold=10000
		for i in ORDER.size():
			var at:=_spot(i,5.)
			var slot:int=ORDER[i]
			var kind:String=app.Cast.TOWERS[slot]
			var prices:=[]
			var branch:=1 if kind in ["sun","arc","mortar"] else 2
			for grade in range(1,5):
				prices.append(app.sim.info(kind,grade,branch if grade==4 else 0,app.skins[slot]).price)
			var built:int=app.sim.build(kind,app.cam.terrain(at),app.skins[slot])
			_assert(built!=0,"no legal spot",true)
			seats.append({"x":at.x,"y":at.y,"key":slot+1,"kind":kind,"branch":branch,"prices":prices})
		routes.append(seats)
	var out:=FileAccess.open("res://../evidence/v11/controls.json",FileAccess.WRITE)
	out.store_string(JSON.stringify({"times":measures,"routes":routes},"\t"))
	out.close()
	print("INTERACTION RESULT ",errors)
	app._quit_game()
