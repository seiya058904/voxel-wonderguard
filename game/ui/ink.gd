extends Control
## One vector layer, shared by the two battle layouts and by the paused menus.
const DESKTOP_FACE:="res://fonts/NotoSansSC.ttf"
const WEB_FACE:="res://baked/WonderguardUI.ttf"
const HEART = preload("res://ui/heart.svg")
const COIN = preload("res://ui/coin.svg")
const STAR = preload("res://ui/medal.svg")
const COMET = preload("res://ui/meteor.svg")
const SEAL = preload("res://ui/emblem.svg")
const INK := Color("0c2232")
const DEEP := Color("091929")
const BLUE := Color("153448")
const SKY := Color("215371")
const HINT := Color("a9c9d9")
const TEAL := Color("64f4d9")
const MILK := Color("fff8df")
const SUN := Color("ffd267")
const AMBER := Color("f9a933")
const WINE := Color("6e2e38")
const RED := Color("ff8175")
const DUSK := Color("25354b")
const FADE := Color("071426b3")
const ROLES := ["速射","炮击","冰霜","连锁","聚光","腐蚀"]
const SWATCH := [Color("ff925c"),Color("ffbe3e"),Color("72e4fd"),Color("a5a2ff"),Color("ffdf78"),Color("8bf286")]
const NAMES := ["晴日水车谷","云海红叶栈","极光冰港","书页王国","星钟天文台","糖霜小火车","锦鲤灯会","深海螺屋","沙漏工坊","熔龙矿城","鲸落天河","龙环月庭","深渊投递","折叠星港","星鲸邮城","风暴帆船"]
const DIFF := ["轻松","标准","挑战"]
const Cast := preload("res://units/cast.gd")
const Battle := preload("res://sim/battle.gd")
const Archive := preload("res://core/archive.gd")
var fonts:Array[FontVariation]=[]
var cache:Dictionary={}
var tiles:Dictionary={}
var _queued_sheets:Array[int]=[]
var _reading_sheet:=-1
var targets:Array[Dictionary]=[]
var over:=""
var down:=""
var pointer:=Vector2(-400,-400)
var touch:=false
var t:=0.
var h:=900.
var w:=1600.
var mid:=Vector2(800,450)
var game
var sim
var prefs:Dictionary
var cam

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var font:=load(WEB_FACE if OS.has_feature("web") else DESKTOP_FACE) as FontFile
	for weight in [510,680,900]:
		var f:=FontVariation.new()
		f.base_font=font
		f.variation_opentype={"weight":weight}
		fonts.append(f)
# Portrait atlases are built from real turntable renders. The browser
# distribution contains only the smaller set, with the same logical cells.
static func _path(skin:int)->String:
	var file:="res://baked/lite_%d.webp" if OS.has_feature("web") else "res://ui/lineup_%d.png"
	return file%skin

static func portraits(skin:int)->Texture2D:
	return load(_path(skin)) as Texture2D

# Decode the opening shelf while the player is looking at the title. Only one
# outstanding request, and one small upload per frame on single-threaded Web.
func queue_sheets(first:int,count:int)->void:
	for skin in range(first,mini(first+count,Battle.TOWER_COUNT)):
		if not tiles.has(skin*64) and skin!=_reading_sheet and not _queued_sheets.has(skin):
			_queued_sheets.append(skin)

func stream_sheet()->void:
	if _reading_sheet>=0:
		if ResourceLoader.load_threaded_get_status(_path(_reading_sheet))==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
		_sheet(_reading_sheet)
	while not _queued_sheets.is_empty():
		var skin:int=_queued_sheets.pop_front()
		if tiles.has(skin*64):continue
		if OS.has_feature("web"):
			_sheet(skin)
		elif ResourceLoader.load_threaded_request(_path(skin),"Texture2D")==OK:
			_reading_sheet=skin
		break

func _exit_tree()->void:
	if _reading_sheet>=0:
		ResourceLoader.load_threaded_get(_path(_reading_sheet))
		_reading_sheet=-1

func _sheet(skin:int)->void:
	var atlas:Texture2D
	if _reading_sheet==skin:
		_reading_sheet=-1
		atlas=ResourceLoader.load_threaded_get(_path(skin))
	else:
		atlas=portraits(skin)
	var enemies:=skin<Battle.SKIN_COUNT
	var columns:=7 if enemies else 6
	var edge:=float(atlas.get_width())/columns
	for y in (6 if enemies else 5):
		for x in (7 if y==5 else 6):
			var tile:=AtlasTexture.new()
			tile.atlas=atlas
			tile.region=Rect2(x*edge,y*edge,edge,edge)
			tile.filter_clip=true
			tiles[skin*64+y*7+x]=tile

func bind(main)->void:
	game=main
	sim=main.sim
	cam=main.cam
	prefs=main.book.prefs

func advance(dt:float)->void:
	t+=dt
	var next:=at(pointer)
	if next!=over:
		over=next
		var hand:=not over.is_empty() and over!="block"
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hand else Input.CURSOR_ARROW)
	queue_redraw()

func reset()->void:
	h=size.y
	w=size.x
	mid=size*.5
	targets.clear()

func at(pos:Vector2)->String:
	if pos.x<0. or pos.y<0.:return ""
	for i in range(targets.size()-1,-1,-1):
		if targets[i].rect.has_point(pos):return targets[i].act
	return ""

func tap(pos:Vector2)->String:
	# Keep exact neighbouring cells and slider endpoints unambiguous. In a
	# gutter, give the nearest small control up to an 84-unit touch target.
	var candidate:=""
	var best:=INF
	for i in range(targets.size()-1,-1,-1):
		var target:=targets[i]
		var r:Rect2=target.rect
		var action:String=target.act
		if action in ["block","orbit"] or (action=="cancel" and r.size==size):
			if r.has_point(pos):return action if candidate=="" else candidate
			continue
		if r.has_point(pos):return action
		var margin:=(Vector2(84.,84.)-r.size).max(Vector2.ZERO)*.5
		if not Rect2(r.position-margin,r.size+margin*2.).has_point(pos):continue
		var distance:=pos.distance_squared_to(pos.clamp(r.position,r.end))
		if distance<best:
			best=distance
			candidate=action
	return candidate

func hit(act:String,r:Rect2)->void:
	targets.append({"act":act,"rect":r})

func bounds(act:String)->Rect2:
	for i in range(targets.size()-1,-1,-1):
		if targets[i].act==act:return targets[i].rect
	return Rect2()

func frame(p:Vector2,wide:float,tall:float=-1)->Rect2:
	var s:=Vector2(wide,tall if tall>0 else wide)
	return Rect2(p-s*.5,s)

func img(tex:Texture2D,p:Vector2,edge:float,tint:Color=Color.WHITE)->void:
	draw_texture_rect(tex,frame(p,edge),false,tint)

func model(skin:int,n:int,row:int,p:Vector2,edge:float,tint:Color=Color.WHITE,shadow:=true)->void:
	var key:=skin*64+row*7+n
	if not tiles.has(key):_sheet(skin)
	var tile:Texture2D=tiles[key]
	if shadow:img(tile,p+Vector2(0,3.5),edge,Color(.01,.035,.09,.55*tint.a))
	img(tile,p,edge,tint)

func rect(r:Rect2,color:Color,corner:int=0,border:Color=Color.TRANSPARENT,stroke:int=0)->void:
	if r.size.x<=0. or r.size.y<=0.:return
	if corner==0 and stroke==0:
		draw_rect(r,color)
		return
	var key:=Vector4i(color.to_rgba32(),corner,border.to_rgba32(),stroke)
	var sb:StyleBoxFlat=cache.get(key)
	if sb==null:
		sb=StyleBoxFlat.new()
		sb.bg_color=color
		sb.border_color=border
		sb.set_corner_radius_all(corner)
		sb.set_border_width_all(stroke)
		sb.corner_detail=7
		if cache.size()<320:cache[key]=sb
	draw_style_box(sb,r)

func shade(r:Rect2,left:Color,right:Color,vert:bool=false)->void:
	var a:=r.position
	var b:=r.end
	var pts:=PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)])
	draw_polygon(pts,PackedColorArray([left,left if vert else right,right,right if vert else left]))

func line(a:Vector2,b:Vector2,c:Color,thick:float=1.5)->void:
	draw_line(a,b,c,thick,true)

func words(text:String,p:Vector2,px:int=22,color:Color=MILK,weight:int=1,align:int=0,limit:float=0.,shadow:float=0.)->void:
	if text.is_empty():return
	if touch and px>=16:px=maxi(21,px+2)
	var f:=fonts[weight]
	var wide:=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	if limit>0. and wide>limit:
		px=maxi(11,floori(px*limit/wide))
		wide=f.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
	var a:=p+Vector2((align-1)*.5*wide,(f.get_ascent(px)-f.get_descent(px))*.5-1.)
	a=a.round()
	if shadow>0.:
		draw_string(f,a+Vector2(0,shadow),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color(.01,.04,.09,.74*color.a))
	draw_string(f,a,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func left(text:String,p:Vector2,px:int=22,color:Color=MILK,weight:int=1,limit:float=0.,shadow:float=0.)->void:
	words(text,p,px,color,weight,1,limit,shadow)

func endtext(text:String,p:Vector2,px:int=22,color:Color=MILK,weight:int=1,limit:float=0.)->void:
	words(text,p,px,color,weight,-1,limit)

func gem(p:Vector2,sz:float,c:Color)->void:
	# A diamond is a rotated square. At the tail of a victory sparkle
	# absolute screen coordinates can lose precision during triangulation.
	if sz<=0.:return
	var half:=sz*sqrt(.5)
	draw_set_transform(p,PI*.25)
	draw_rect(Rect2(-half,-half,2.*half,2.*half),c)
	draw_set_transform(Vector2.ZERO)

func rivet(p:Vector2,sz:float=3.)->void:
	draw_circle(p,sz+1.4,DEEP,true,-1,true)
	draw_circle(p,sz,AMBER,true,-1,true)
	draw_circle(p+Vector2(-.4,-.9),sz*.6,MILK,true,-1,true)

func plate(r:Rect2,col:Color=BLUE,edge:Color=Color("c49b56"),corn:int=15,depth:int=4)->void:
	if depth>0:
		rect(Rect2(r.position+Vector2(0,depth),r.size).grow(1.0),Color("04112088"),corn+1)
		rect(Rect2(r.position+Vector2(0,depth*.58),r.size),DEEP,corn)
	rect(r,col,corn,edge,2)
	rect(r.grow(-3.),Color.TRANSPARENT,maxi(2,corn-3),Color("f0fffb23"),1)
	var a:=r.position
	var length:=r.size.x-2.*corn
	if length>=2:line(a+Vector2(corn,1),a+Vector2(corn+length,1),Color("ffffd954"),1.)

func placard(r:Rect2,edge:Color=Color("c6954a"),col:Color=Color("0c2232f5"),corn:int=22)->void:
	hit("block",r)
	plate(r,col,edge,corn,8)

func mark(act:String,r:Rect2,active:=false,radius:=12,mode:String="")->Rect2:
	hit(act,r)
	var hot:=act==over
	var a:=r
	if hot:
		a.position.y+=1.5 if down==act else -2.
	if mode=="gold":
		plate(a,Color("ffcc4e") if hot else Color("f6ac2a"),Color("ffe5a4"),radius,6)
		var top:=Rect2(a.position+Vector2(3.,3.),a.size-Vector2(6.,a.size.y*.52))
		rect(top,Color("fff5b84c"),maxi(3,radius-4))
		line(Vector2(a.position.x+radius,a.end.y-3),a.end-Vector2(radius,3),Color("cf6f188a"),3.)
	elif mode=="red":plate(a,Color("a94347") if hot else WINE,Color("ffb1a0") if hot else Color("db6d60"),radius)
	elif mode=="off":plate(a,BLUE,Color("537287"),radius,2)
	elif mode=="teal":plate(a,Color("118e84") if hot else Color("106964"),TEAL,radius)
	else:
		var color:=Color("277378") if active else (SKY if hot else Color("19394e"))
		var edge:=SUN if hot else (TEAL if active else Color("5a7d8f"))
		plate(a,color,edge,radius)
	return a

func btn(act:String,r:Rect2,text:String,mode:String="",font_size:int=22,active:=false)->void:
	var a:=mark(act,r,active,mini(14,roundi(r.size.y*.27)),mode)
	var color:=Color("4b2916") if mode=="gold" else (HINT if mode=="off" else MILK)
	words(text,a.get_center(),font_size,color,2 if mode=="gold" else 1,0,r.size.x-16.,0. if mode=="gold" else 1.)

func triangle(p:Vector2,s:float,c:Color,dir:float=1.)->void:
	var points:=PackedVector2Array([p+Vector2(-s*.62*dir,-s),p+Vector2(s*.95*dir,0),p+Vector2(-s*.62*dir,s)])
	draw_colored_polygon(points,c)
	draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[0]]),c,2.5,true)

func cross(act:String,p:Vector2,sz:float=42.)->void:
	if touch:sz=maxf(sz,50.)
	var a:=mark(act,frame(p,sz),false,roundi(sz*.36))
	for u in [-1,1]:
		var d:=Vector2(sz*.18,u*sz*.18)
		line(a.get_center()-d,a.get_center()+d,MILK,3.2)

func strokes(p:Vector2,side:float,arrows:bool=true,ink:Color=SUN)->void:
	for i in 2:
		var a:=p+Vector2((-5.+i*9.)*side,0)
		line(a-Vector2(4.*side,8),a+Vector2(3.*side,0),ink,3.2)
		line(a-Vector2(4.*side,-8),a+Vector2(3.*side,0),ink,3.2)
		if not arrows:break

func cost(amount:int,p:Vector2,sz:int=22,okay:=true,outline:=true)->void:
	var label:=str(amount)
	var width:=fonts[2].get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	img(COIN,p-Vector2(width*.5+3.,0),sz)
	words(label,p+Vector2(sz*.5+3,0),sz,MILK if okay else RED,2,0,0,1.8 if outline else 0.)

func stars(total:int,p:Vector2,sz:float)->void:
	for i in 3:
		var mult:=1.14 if i==1 else 1.
		img(STAR,p+Vector2((i-1)*sz,-sz*.1 if i==1 else 0.),sz*mult,Color.WHITE if i<total else Color(.3,.44,.58,.63))

func bar(r:Rect2,portion:float,ink:Color,background:Color=DEEP)->void:
	var ratio:=clampf(portion,0.,1.)
	rect(r,background,roundi(r.size.y*.5))
	var a:=r.grow(-1.3)
	a.size.x*=ratio
	if a.size.x>=1.:rect(a,ink,roundi(a.size.y*.5))
