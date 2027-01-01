extends RefCounted
## Own the whole contact sequence. Once a second finger arrives, neither
## release can count as a tap, including the last finger left on the screen.
const SLOP:=19.
const OFFSCREEN:=Vector2(-400.,-400.)
const INSPECT_MS:=400
var fingers:Dictionary={}
var target:=Vector2.INF
var _origin:=Vector2.ZERO
var _moved:=false
var _multi:=false
var _pair:=false
var _pressed_at:=0
var _slider_key:=""
var _slider_before:=0

func _revert_slider(game)->void:
	if _slider_key=="":return
	game.book.prefs[_slider_key]=_slider_before
	game.sound.apply(game.book.prefs)
	_slider_key=""

func reset(game)->void:
	_revert_slider(game)
	fingers.clear()
	target=Vector2.INF
	game.hud.down=""
	if game.hud.touch:game.hud.pointer=OFFSCREEN

func input(game,event:InputEvent)->void:
	if event is InputEventScreenTouch:
		if event.canceled:
			reset(game)
		elif event.pressed:
			_press(game,event.index,event.position)
		elif fingers.has(event.index):
			_release(game,event.index,event.position)
	elif event is InputEventScreenDrag and fingers.has(event.index):
		_move(game,event.index,event.position)

func _press(game,id:int,p:Vector2)->void:
	var hud=game.hud
	hud.touch=true
	game._drag=0
	fingers[id]=p
	var code:String=hud.tap(p)
	if fingers.size()==1:
		_origin=p
		_pressed_at=Time.get_ticks_msec()
		_moved=false
		_multi=false
		hud.pointer=p
		hud.down=code
		if code.begins_with("slide_"):
			_slider_key=code.trim_prefix("slide_")
			_slider_before=game.book.prefs[_slider_key]
			game._slider(code,p)
		return
	# A pinch beginning on a button must neither pan the scene nor buy anything.
	_revert_slider(game)
	var area:="" if game.page=="battle" else "orbit"
	_pair=not _multi and game.page in ["battle","guide"] and hud.down==area and code==area
	_multi=true
	hud.down=""
	hud.pointer=OFFSCREEN
	target=Vector2.INF

func _move(game,id:int,p:Vector2)->void:
	var before:Vector2=fingers[id]
	fingers[id]=p
	if _multi:
		if not _pair or fingers.size()!=2:return
		for other in fingers:
			if other==id:continue
			var pivot:Vector2=fingers[other]
			var a:=before-pivot
			var b:=p-pivot
			if minf(a.length(),b.length())<58.:return
			if game.page=="battle":game.cam.pinch(pivot,a,b)
			elif game.page=="guide":game.display.magnify(log(a.length()/b.length())/log(1.14))
		return
	var hud=game.hud
	var action:String=hud.down
	if action.begins_with("slide_"):
		game._slider(action,p)
		return
	if not _moved:
		if p.distance_squared_to(_origin)<SLOP*SLOP:return
		_moved=true
		before=_origin
	if game.page=="shop" and action.begins_with("shop_"):
		hud.pointer=p
		return
	hud.pointer=OFFSCREEN
	if game.page=="guide" and action=="orbit":game.display.drag(p-before)
	elif game.page=="battle" and action=="":
		target=Vector2.INF
		game.cam.pan(p-before)

func _release(game,id:int,p:Vector2)->void:
	fingers.erase(id)
	if _multi:return
	var hud=game.hud
	var action:String=hud.down
	hud.down=""
	# Keep the last card's details visible so a finger need not cover its art.
	if game.page=="shop" and action.begins_with("shop_") and (_moved or Time.get_ticks_msec()-_pressed_at>=INSPECT_MS):
		hud.pointer=p
		return
	hud.pointer=OFFSCREEN
	if action.begins_with("slide_"):
		_slider_key=""
		game._slider(action,p,true)
		return
	if _moved or p.distance_squared_to(_origin)>SLOP*SLOP or hud.tap(p)!=action:return
	if action=="place":
		_confirm(game)
	elif not action.is_empty():
		game._click(action)
	elif game.page=="battle" and hud.screen_shown:
		if game.tool=="" or hud.preview_open:
			game._ground(p,false)
		elif target.is_finite() and game.allowed and p.distance_to(game.cam.project(target))<54.:
			_confirm(game)
		else:
			game._aim(p)
			if game.on_ground:target=game.aim_site

func _confirm(game)->void:
	if not target.is_finite() or game.tool=="":return
	# Revalidate ground, gold and cooldown through the same path as a click.
	game._ground(game.cam.project(target),false)
