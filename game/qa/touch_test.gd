extends "res://qa/review_player.gd"
## No profile writes. Feed real touch events at the live HUD targets in
## logical coordinates, independent of the window's backing resolution.
## Pass -- full after generating the full portrait set.

func _finger(id:int,p:Vector2,down:bool,canceled:bool=false)->void:
	var event:=InputEventScreenTouch.new()
	event.index=id
	event.position=p
	event.pressed=down
	event.canceled=canceled
	root.push_input(event,true)

func _move_finger(id:int,p:Vector2)->void:
	var event:=InputEventScreenDrag.new()
	event.index=id
	event.position=p
	root.push_input(event,true)

func _touch(p:Vector2)->void:
	_finger(4,p,true)
	_finger(4,p,false)
	await _wait(3)

func _choose(key:String)->void:
	var box:Rect2=app.hud.bounds(key)
	_assert(box.has_area() and app.hud.tap(box.get_center())==key,"touch target "+key,true)
	if not retired:await _touch(box.get_center())

func _pinch(p:Vector2)->void:
	var q:=p+Vector2(88.,0.)
	_finger(4,p,true)
	_finger(9,q,true)
	_move_finger(9,q+Vector2(55.,38.))
	_finger(9,q+Vector2(55.,38.),false)
	_finger(4,p,false)
	await _wait(3)

func _run()->void:
	app=Main.instantiate()
	if not app.get_script() or not app.get_script().can_instantiate():
		app.free()
		push_error("Touch test cannot load the main scene")
		quit(2)
		return
	app.qa=true
	root.add_child(app)
	await _wait(8)
	_assert(not app.book.persisted and app.page=="title","isolated launch",true)
	await _choose("options")
	await _choose("section1")
	var track:Rect2=app.hud.bounds("slide_music").grow(-13.)
	var previous:int=app.book.prefs.music
	var start:=track.get_center()-Vector2(track.size.x*.35,0.)
	var finish:=track.get_center()+Vector2(track.size.x*.35,0.)
	await _pinch(start)
	_assert(previous==app.book.prefs.music,"multi-touch cancels volume change")
	_finger(4,start,true)
	_move_finger(4,finish)
	_finger(4,finish,false,true)
	_assert(previous==app.book.prefs.music,"cancel restores volume")
	_finger(4,start,true)
	_move_finger(4,finish)
	_finger(4,finish,false)
	_assert(app.book.prefs.music==85,"audio slider release")
	await _choose("section0")
	await _choose("set_rightbar_1")
	_assert(app.book.prefs.rightbar,"right-side layout")
	await _choose("cancel")
	await _choose("guide")
	if retired:return
	var center:Vector2=app.hud.bounds("orbit").get_center()
	var angle:float=app.display.spin
	_finger(4,center,true)
	_move_finger(4,center+Vector2.RIGHT*99.)
	_finger(4,center+Vector2.RIGHT*99.,false)
	await _pinch(center)
	_assert(angle!=app.display.spin and app.display.zoom<1.,"guide rotate and zoom")
	if args.has("full"):
		await _choose("shelf12")
		await _choose("view_0_15")
		await _choose("evolve4")
		await _choose("demo")
		_assert(app.display.showcase and app.display.skin==15 and app.display.row==4,"last guide shelf")
		await _choose("cancel")
		await _choose("show_foes")
		_assert(app.display.foe and app.display.skin==7,"switching rosters clamps gallery index")
	await _choose("cancel")
	await _choose("maps")
	await _choose("isles2")
	await _choose("map15")
	_assert(app.map_choice==15,"last island in the third group")
	await _choose("isles1")
	_assert(app.map_choice==6,"second map group")
	await _choose("map8")
	_assert(app.map_choice==8,"select new island")
	await _choose("isles0")
	await _choose("new")
	await _wait(12)
	if retired:return
	_assert(app.page=="battle","touch entry",true)
	var opening:Dictionary=app.next_wave
	for n in [2,20,35]:
		app.next_wave=app.sim.preview(n)
		await _choose("forecast")
		_assert(app.hud.preview_open and app.next_wave.wave==n,"crowded wave forecast %d"%n)
		if args.has("photos"):await _photo("forecast%d"%n)
		await _choose("forecast")
		_assert(not app.hud.preview_open,"dismiss crowded forecast")
	app.next_wave=opening
	await _choose("shop")
	var card1:Vector2=app.hud.bounds("shop_0_0").get_center()
	var card2:Vector2=app.hud.bounds("shop_0_1").get_center()
	_finger(4,card1,true)
	_move_finger(4,card2)
	_finger(4,card2,false)
	await _wait(3)
	_assert(app.page=="shop" and app.hud.over=="shop_0_1" and app.skins[0]==0,"slide to inspect")
	var skin:=15 if args.has("full") else 1
	if skin==15:await _choose("rack3")
	await _choose("shop_0_%d"%skin)
	_assert(app.tool=="bolt" and app.skins[0]==skin,"roster pick")
	center=app.hud.mid
	var initial:Vector3=app.cam.goal_centre
	var span:float=app.cam.goal_span
	angle=app.cam.goal_yaw
	_finger(4,center,true)
	_move_finger(4,center+Vector2(86.,57.))
	_finger(4,center,false)
	_assert(app.cam.goal_centre!=initial and not app._touch.target.is_finite(),"drag without placement")
	app.cam.snap()
	var anchor:Vector2=app.cam.terrain(center+Vector2(44.,0.))
	await _pinch(center)
	_assert(app.cam.goal_yaw!=angle and app.cam.goal_span<span,"pinch twist and zoom")
	app.cam.snap()
	_assert(app.cam.project(anchor).distance_to(center+Vector2(71.5,19.))<.5,"pinch stays on tile")
	_assert(app.sim.towers.is_empty() and not app._touch.target.is_finite(),"pinch cannot place")
	await _choose("recenter")
	_assert(app.cam.goal_centre==initial,"camera reset")
	app.cam.snap()
	var seat:=_spot(0)
	_finger(4,seat,true)
	_finger(4,seat,false,true)
	_assert(not app._touch.target.is_finite(),"cancelled touch")
	await _touch(seat)
	_assert(app.allowed and app.sim.towers.is_empty(),"first tap shows range")
	for pressed in [true,false]:
		var duplicate:=InputEventMouseButton.new()
		duplicate.button_index=MOUSE_BUTTON_LEFT
		duplicate.device=InputEvent.DEVICE_ID_EMULATION
		duplicate.position=seat
		duplicate.pressed=pressed
		root.push_input(duplicate,true)
	_assert(app.hud.touch and app.sim.towers.is_empty(),"emulated mouse cannot confirm placement")
	await _choose("place")
	_assert(app.sim.towers.size()==1 and app.tool=="","confirmed build",true)
	if retired:return
	await _touch(seat)
	await _choose("upgrade0")
	_assert(app.sim.towers[0].level==2,"select and upgrade")
	await _choose("sell")
	var sell:Vector2=app.hud.bounds("confirm_sell").get_center()
	await _pinch(sell)
	_assert(app.sim.towers.size()==1,"multi-touch on sale confirmation ignored")
	await _choose("confirm_sell")
	_assert(app.sim.towers.is_empty(),"confirmed sale")
	await _choose("pick0")
	await _touch(seat)
	await _touch(seat)
	_assert(app.sim.towers.size()==1,"double tap builds once")
	if not app.light.contacts:app.light._contact_layer()
	app.light.ground_figures(app.sim.towers,[{"kind":"boss","pos":Vector2.ONE}])
	_assert(app.light.contacts.visible_instance_count==2,"one contact per figure")
	app.light.ground_figures([],[])
	_assert(app.light.contacts.visible_instance_count==0,"empty contact layer")
	await _choose("start")
	await _choose("speed")
	await _choose("speed")
	_assert(app.speed==3 and app.sim.phase=="active","three times speed")
	_finger(4,center,true)
	app._web_event(["hidden"])
	_finger(4,center,false)
	await _wait(3)
	_assert(app.page=="pause" and app._touch.fingers.is_empty(),"background checkpoint")
	await _choose("menu")
	await _choose("continue")
	_assert(app.page=="pause" and app.sim.towers.size()==1,"resume from memory")
	await _choose("cancel")
	app.book.prefs.unfocus=false
	app._web_event(["hidden"])
	_assert(app.page=="battle","optional background pause")
	app._web_event(["portrait"])
	_assert(app.page=="pause","portrait reliably pauses")
	print("TOUCH RESULT ",checks," checks, ",errors," failures")
	if errors:quit(1)
	else:app._quit_game()
