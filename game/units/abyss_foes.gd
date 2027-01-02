extends "res://units/foe_rig.gd"
## Brass harbour hunters and the pastry merchants of the lantern ferry.
## Each creature carries its water, steam, feathers and ornaments in one mesh.
enum A {
	TORPEDO=280, JAW, TAIL, FLUKE, PROP, WAKE,
	LION, FIN, DORSAL, CURRENT, FAN, WHISKER, SPLASH,
	CRAWLER, SPIDER, CLAW, PILOT, SCOPE, CHELA, SIGHT,
	WOLF, MUZZLE, MANE, GAIT, PLUME, BELL, WOLF_EYE,
	STEAMER, PUFFER, DUMPLING, SKIP, LID, SMOKE,
	FERRY, MANTLE, TENTACLE, CAGE, PENNANT, BAZAAR, RIBBON
}
const CERAMIC:= Finish.PORCELAIN
const ENAMEL:= Finish.ARMOUR
const GLASS:= Finish.VITREOUS
const FUR:= Finish.PLUSH
const GLOW:= Finish.EYE
const WATER:= Finish.DISTILLATE
const ABYSS:= Color("161427")
const MARINE:= Color("1d467f")
const LINER:= Color("3b5e8b")
const BRIGHT:= Color("4680cd")
const ONYX:= Color("2c2d4b")
const FOG:= Color("adbfd6")
const MILK:= Color("fff8e8")
const GLINT:= Color("fffdc9")
const TANGERINE:= Color("ff8d20")
const SUN:= Color("ffc047")
const CITRUS:= Color("fff28e")
const OXIDE:= Color("a53341")
const CORAL:= Color("f44d62")
const BLUSH:= Color("ff8992")
const LIGHT:= Color("ffc9af")
const WINE:= Color("661a36")
const FUCHSIA:= Color("ff2966")
const CARNELIAN:= Color("d81e38")
const PEACH:= Color("ffab72")
const JADE:= Color("00edda")
const TIDE:= Color("1ac5d9")
const EMERALD:= Color("008d92")
const TEAL:= Color("076976")
const SNOW:= Color("efe6ff")
const SKY:= Color("bdc6f3")
const AMETHYST:= Color("877ac5")
const BERRY:= Color("5d405e")
const GRAPE:= Color("593086")
const SMOKE:= Color("49395b")
const INFERNO:= Color("ff2b07")

func make(kind:String) -> void:
	match kind:
		"mite": _torpedo()
		"dash": _lionfish()
		"shell": _bathysphere()
		"wisp": _bellwolf()
		"bloom": _dumpling_cart()
		"ward": _festival()
		_: push_error("Unexpected harbour creature " + kind)

func _iris(tint:Color,r:float) -> void:
	mask(.0,.0,.0,r*2.47,r*2.47,r*1.71,r*.61,ABYSS,FE)
	mask(.0,.0,r*.47,r*2.11,r*2.11,r*1.41,r*.51,tint,LIT)
	box(.0,.0,r*1.11,r*.81,r*1.31,r*.41,GLINT,HOT)

func _peg(p:Vector3,w:float,c:Color) -> void:
	box(p.x,p.y,p.z,w,w,w*.67,c,BR,Vector3(.0,.0,45))

func _torpedo() -> void:
	push(Vector3(.0,8.11,.0))
	joint(A.TORPEDO)
	# Five dark, nested hull bands and a hinged painted mouth.
	mask(.0,.0,.0,12.41,11.41,13.11,2.91,IRON,FE)
	mask(.0,.0,-5.71,11.41,10.41,4.31,2.41,GRAPHITE,FE)
	mask(.0,.0,-7.77,9.11,8.41,2.71,1.94,IRON,FE)
	mask(.0,.0,-8.67,8.47,7.11,1.11,1.77,TANGERINE,ENAMEL)
	mask(.0,.0,-3.11,12.91,11.71,2.11,2.71,TANGERINE,ENAMEL)
	mask(.0,.0,2.61,13.11,11.41,1.11,2.71,GRAPHITE,FE)
	mask(.0,-.91,6.11,11.41,9.17,2.71,1.97,WINE)
	mask(.0,-1.14,7.41,9.91,7.11,1.41,1.47,ABYSS)
	mask(.0,2.77,7.11,12.11,5.41,5.47,1.31,TANGERINE,ENAMEL)
	mask(.0,3.41,6.41,10.41,4.41,5.61,1.11,PLATE,FE)
	box(.0,1.11,9.71,9.41,1.31,1.77,SUN,BR)
	for s in [-1.,1.]:
		push(Vector3(s*4.47,2.41,7.47),Vector3(.0,39*s,.0))
		_iris(INFERNO,1.77)
		box(.0,1.67,1.11,5.71,1.47,2.41,PLATE,FE,Vector3(.0,.0,s*19))
		pop()
		push(Vector3(s*6.11,.0,.0),Vector3(.0,90*s,.0))
		_peg(Vector3(.0,.0,.17),1.31,FOG)
		box(-.47,2.41,.11,2.71,.71,.57,STEEL,FE)
		box(-.47,-2.41,.11,2.71,.71,.57,STEEL,FE)
		box(-3.41,-1.11,-.17,2.14,3.41,1.61,TANGERINE,ENAMEL)
		box(-3.41,1.11,.31,2.11,1.77,1.31,IRON,FE)
		for j in range(-1,2):
			box(5.47,j*1.31,-.41,2.11,.71,.71,STEEL if j else AMBER,FE if j else GLOW)
			box(-5.47,j*.91,.17,1.14,.47,.71,AMBER if j else TANGERINE,BR)
		pop()
		link(Vector3(s*3.91,1.11,10.11),Vector3(s*3.71,-.97,10.11),1.31,1.17,MILK,CERAMIC)
		box(s*3.61,-1.41,10.11,.74,1.11,.71,IVORY,CERAMIC)
		joint(A.FLUKE,Vector3(s*4.61,-3.17,-2.11))
		var keel:=Vector3(s*4.11,-3.11,-1.47)
		var tip:=Vector3(s*9.41,-4.71,-8.16)
		var chine:=Vector3(s*8.18,-4.11,-3.72)
		panel(keel,chine,tip,Vector3(s*4.53,-3.94,-6.26),.83,TANGERINE,ENAMEL)
		wedge(keel,chine,Vector2(1.74,1.41),Vector2(1.07,.97),SUN,BR)
		wedge(chine,tip,Vector2(1.06,.97),Vector2(.37,.27),MILK,CERAMIC)
		joint(A.TORPEDO)
	for j in range(-1,2):
		box(j*1.77,.17,10.11,1.41,1.11,1.01,MILK,CERAMIC)
		box(j*1.77,-.47,10.11,.67,.61,.74,IVORY,CERAMIC)
	for i in 3:
		box(.0,5.84,2.01+i*1.41,4.61,.54,.91,STEEL,FE)
	box(.0,6.11,-1.67,2.11,2.67,6.11,TANGERINE,ENAMEL,Vector3(-17,0,0))
	box(.0,7.41,-3.11,1.61,2.11,3.41,SUN,ENAMEL,Vector3(-21,0,0))
	joint(A.JAW,Vector3(.0,-2.41,4.41))
	mask(.0,-3.77,7.47,10.41,2.71,6.11,.67,TANGERINE,ENAMEL)
	box(.0,-2.41,8.41,7.41,.61,4.41,CARNELIAN)
	box(.0,-3.11,10.47,8.11,1.11,1.11,SUN,BR)
	for i in 4:
		box((i-1.5)*1.91,-2.14,10.11,1.27,1.41,1.11,MILK,CERAMIC)
		box((i-1.5)*1.91,-1.37,10.11,.61,.71,.74,IVORY,CERAMIC)
	joint(A.TAIL,Vector3(.0,.0,-7.47))
	mask(.0,.0,-9.11,6.11,6.11,5.41,1.41,ABYSS,FE)
	for s in [-1.,1.]:
		box(.0,s*3.11,-10.71,1.67,5.11,3.11,TANGERINE,ENAMEL,Vector3(-31*s,0,0))
		box(.0,s*5.41,-12.11,1.41,1.71,2.41,SUN,BR)
	joint(A.PROP,Vector3(.0,.0,-10.11))
	ring(.0,.0,-11.41,3.11,1.11,2.11,TANGERINE,BR,8)
	for i in 3:
		push(Vector3.ZERO,Vector3(0,0,i*120))
		box(.0,1.47,-12.11,1.41,2.71,.91,AMBER,BR,Vector3(0,0,24))
		pop()
	box(.0,.0,-12.11,2.41,2.41,1.31,SUN,LIT)
	_bubbles(Vector3(.0,.0,-13.11),4,1.11)
	pop()

func _bubbles(start:Vector3,n:int,d:float) -> void:
	for i in n:
		var p:=start+Vector3(sin(6.77*i)*d,cos(7.41*i)*d,-i*1.11)
		joint(A.WAKE,p)
		var a:=d*(.71+.24*(i%3))
		box(p.x,p.y,p.z,a,a,a,TIDE,GLASS,Vector3(21*i,14*i,17*i))
		box(p.x-.17*a,p.y+.41*a,p.z-.37*a,.41*a,.31*a,.31*a,CYAN,LIT)


func _lionfish() -> void:
	push(Vector3(.0,16.41,.0))
	joint(A.LION)
	# The descending dark rings follow the taper all the way down to the tail.
	for i in 11:
		var shade:=MILK if i%2==0 else ONYX
		var radius:=6.71-.37*i-.041*i*i if i<7 else 2.34-.17*(i-7)
		mask(.0,.0,6.11-i*2.11,1.71*radius,1.97*radius,2.41,.41*radius,
			shade,ENAMEL if i%2==0 else FE)
		if i<6:
			for s in [-1.,1.]:
				box(.69*s*radius,.57*radius,6.11-i*2.11,.47*radius,.47*radius,2.17,
					FOG if i%2==0 else GRAPHITE,ENAMEL,Vector3(0,0,39*s))
				box(.831*s*radius,.11*radius,6.11-i*2.11,.27,.21*radius,1.11,
					GRAPHITE if i%2==0 else SILVER,FE)
	mask(.0,.0,7.91,10.67,11.11,4.41,2.41,ONYX,FE)
	mask(.0,-.91,9.11,8.71,7.41,3.77,1.71,MILK,ENAMEL)
	mask(.0,-2.41,10.91,6.11,3.11,1.41,.77,WINE)
	box(.0,-2.41,11.67,4.71,1.61,.71,ABYSS)
	box(.0,-1.11,11.41,6.77,1.31,1.47,SILVER,FE)
	box(.0,-3.77,11.11,5.71,1.11,1.47,IVORY,ENAMEL)
	for i in 4:
		box((i-1.5)*1.37,-1.77,11.71,.71,1.31,.81,IVORY,CERAMIC)
	for s in [-1.,1.]:
		joint(A.LION)
		push(Vector3(s*3.71,1.47,9.11),Vector3(0,41*s,0))
		_iris(INFERNO,1.71)
		box(.0,.0,2.11,.57,1.71,.51,OXIDE,GLOW)
		box(.0,1.67,.91,5.41,1.17,2.41,SILVER,ENAMEL,Vector3(0,0,21*s))
		box(.0,2.47,.67,5.61,1.14,2.14,ONYX,FE,Vector3(0,0,21*s))
		pop()
		push(Vector3(5.31*s,.0,3.47),Vector3(0,s*90.,0))
		ring(.0,.0,.0,2.77,1.11,2.11,GRAPHITE,FE)
		mask(.0,.0,.91,3.71,3.71,1.71,.91,SILVER,FE)
		_peg(Vector3(.0,.0,1.91),1.41,COPPER)
		pop()
		joint(A.WHISKER,Vector3(2.67*s,.0,9.71))
		strip([Vector3(2.11*s,-2.41,11.41),Vector3(2.77*s,-3.11,13.41),
			Vector3(3.71*s,-4.71,14.41),Vector3(4.17*s,-7.41,15.41)],.91,.91,CORAL,GLASS,.61)
		strip([Vector3(2.11*s,3.71,8.47),Vector3(2.71*s,6.41,9.11),
			Vector3(3.41*s,8.71,8.71),Vector3(4.11*s,10.71,7.11)],.81,.81,MILK,CERAMIC,.47)
		box(4.11*s,10.71,7.11,.84,1.41,.84,CORAL,LIT,Vector3(-21,0,0))
		_swept_fin(s)
	_dorsal()
	_fan()
	_bubbles(Vector3(.0,.0,-19.11),4,.81)
	pop()

func _swept_fin(s:float) -> void:
	# A scalloped membrane joins adjacent ribs without closing the fin tips.
	var shoulder:=Vector3(5.91*s,-.61,3.11)
	joint(A.FIN,shoulder)
	var inner:=shoulder
	var outer:=shoulder
	for i in 6:
		var a:=deg_to_rad(-16.+i*16.41)
		var r:=9.11+sin(i*PI/5.)*1.91
		var line:=Vector3(cos(a)*s,-sin(a),-.71)
		var p:=shoulder+line*3.41
		var q:=shoulder+line*r*.77+Vector3(.0,.91,-1.11)
		var end:=shoulder+line*r+Vector3(.0,1.31,-3.71)
		link(shoulder,p,1.04,1.04,IVORY,CERAMIC)
		link(p,q,1.41,1.41,CARNELIAN,GLASS)
		wedge(q,end+Vector3(.61*s,.31,-1.41),Vector2(1.38,1.04),Vector2(.19,.21),LIGHT,CERAMIC)
		var edge:=q.lerp(end,.47 if i%2 else .86)
		if i:
			panel(inner,p,edge,outer,.39,CARNELIAN if i%2 else OXIDE,GLASS)
			wedge(outer,edge,Vector2(.57,.48),Vector2(.34,.41),CORAL,GLOW)
		inner=p
		outer=edge
		link(p+Vector3(.0,.0,.71),q+Vector3(.0,.0,.74),.61,.61,PEACH,GLASS)
		link(q+Vector3(.0,.0,.74),end+Vector3(.0,.0,.41),.41,.41,BLUSH,GLASS)

func _dorsal() -> void:
	for i in 5:
		var near:=Vector3(.0,5.11-i*.47,5.41-i*3.61)
		var scale:=1.-i*.114
		var mid:=near+Vector3(.0,5.41,-1.91)*scale
		var crest:=near+Vector3(.0,9.77,-5.11)*scale
		var end:=near+Vector3(.0,11.41,-9.11)*scale
		joint(A.DORSAL,near)
		plume([near,mid,crest,end],[Vector2(2.84,2.11),Vector2(3.01,1.66),Vector2(2.16,1.23),Vector2(.31,.29)],[OXIDE,CARNELIAN,CORAL],GLASS,Vector3.RIGHT)
		link(near,mid,1.67,1.61,IVORY,ENAMEL)
		link(mid,crest,1.11,1.11,CORAL,GLASS)
		link(crest,end,1.11,.97,BLUSH,LIT)
		link(end,end+Vector3(.0,.11,-1.47),.71,.71,IVORY,CERAMIC)
		for s in [-1.,1.]:
			strip([mid+Vector3(.57*s,.0,.0),crest+Vector3(.51*s,.0,.0),
				end+Vector3(.47*s,.0,.0)],.41,.47,PEACH,GLASS,.51)
		if i==4: continue
		var broad:=Vector3(.0,-.71,-1.47)
		link(near+broad,mid+broad,1.07,3.91,WINE,GLASS)
		link(mid+broad,crest+broad,.91,3.11,CARNELIAN,GLASS)
		link(crest+broad,end+broad,.81,2.67,FUCHSIA,GLOW)
		for k in range(1,4):
			var p:=mid.lerp(crest,k*.27)+broad
			box(p.x,p.y,p.z,1.11,.44,2.67,CORAL,GLOW,Vector3(27,0,0))
	for s in [-1.,1.]:
		joint(A.CURRENT,Vector3(1.67*s,-2.41,-6.71))
		strip([Vector3(.0,-2.41,-6.71),Vector3(s,-4.71,-7.47),
			Vector3(2.47*s,-6.71,-10.41),Vector3(3.47*s,-7.47,-13.41)],1.41,1.41,CORAL,GLASS,.57)

func _fan() -> void:
	var base:=Vector3(.0,.0,-13.41)
	joint(A.FAN,base)
	for i in range(-3,4):
		var a:=i*.24
		var p:=base+Vector3(.0,sin(a)*3.17,-cos(a)*3.17)
		var q:=base+Vector3(.0,sin(a)*8.14,-cos(a)*8.14)
		link(base,p,1.11,1.31,MILK,CERAMIC)
		link(p,q,1.41,1.81,CARNELIAN,GLASS)
		link(p,q+Vector3(.0,.21,-.11),1.61,.67,BLUSH,GLOW)
		box(q.x,q.y,q.z,1.21,1.74,1.41,CORAL,GLOW,Vector3(13*i,0,0))
		box(q.x,q.y,q.z-.81,.91,1.37,.71,PEACH,CERAMIC,Vector3(13*i,0,0))


func _bathysphere() -> void:
	# The front viewport is a real recess. A tiny shrimp helmsman runs both
	# control sticks, visible beneath the sun visor even from a high camera.
	push(Vector3(.0,14.11,.0))
	joint(A.CRAWLER)
	mask(.0,-6.77,-.91,13.41,6.11,13.47,1.47,ABYSS,FE)
	mask(.0,-5.41,-.47,16.11,6.71,15.11,1.71,GRAPHITE,FE)
	for i in 7:
		var z:=i*2.41-8.14
		var r:=sqrt(104.-z*z)
		var tint:=MARINE if i%2 else Color("2758a2")
		mask(.0,.0,z,r*2.11,r*1.87,2.61,r*.47,tint,ENAMEL)
		if i==0 or i==5:
			ring(.0,.0,z,r*.91,1.71,1.41,AMBER,BR,12)
	ring(.0,.0,5.41,7.41,2.91,4.77,BLUE,ENAMEL,12)
	mask(.0,-.31,7.77,14.41,14.11,2.31,3.41,ABYSS,FE)
	ring(.0,.0,8.31,7.47,1.71,2.41,AMBER,BR,12)
	ring(.0,.0,9.41,7.41,1.14,1.47,SUN,BR,12)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45))
		mask(.0,7.47,9.47,2.41,2.71,1.71,.57,YELLOW,BR)
		_peg(Vector3(.0,7.61,10.31),.87,COPPER)
		pop()
	for s in [-1.,1.]:
		push(Vector3(9.41*s,.0,-1.47),Vector3(0,90*s,0))
		ring(.0,.0,.0,4.71,1.41,3.71,AMBER,BR,10)
		ring(.0,.0,1.61,4.41,1.41,1.61,SUN,BR,10)
		mask(.0,.0,1.11,7.71,7.71,1.41,1.71,LINER,GLASS)
		mask(.0,-.47,1.41,5.41,5.41,1.47,1.41,MARINE,WATER)
		box(-1.77,1.41,2.31,1.11,2.41,.47,SNOW,GLOW,Vector3(0,0,-37))
		_peg(Vector3(-.71,2.47,2.41),.61,MILK)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,0,90*i))
			_peg(Vector3(.0,4.67,2.41),.77,COPPER)
			pop()
		pop()
		push(Vector3(5.11*s,-4.71,9.11),Vector3(-11,17*s,0))
		mask(.0,.0,.0,5.41,5.41,4.41,1.21,AMBER,BR)
		mask(.0,.0,1.41,5.11,5.11,2.71,1.21,SUN,BR)
		mask(.0,.0,2.41,4.11,4.11,1.41,.91,ABYSS,FE)
		mask(.0,.0,3.11,3.77,3.77,1.41,.81,YELLOW,LIT)
		box(.0,.0,3.81,1.74,1.74,.71,GLINT,LIT)
		pop()
		box(5.11*s,7.41,-.47,3.41,2.41,6.41,YELLOW,ENAMEL)
		_peg(Vector3(5.11*s,7.67,2.84),.91,ABYSS)
	box(.0,-5.41,9.47,11.11,2.41,3.41,AMBER,BR)
	box(.0,-4.61,10.67,7.11,1.31,2.41,GRAPHITE,FE)
	for i in range(-1,2):
		box(i*1.67,-3.91,11.41,1.11,.61,1.31,CORAL if i==0 else JADE,GLOW)
	push(Vector3(.0,.0,-8.71),Vector3(0,180,0))
	ring(.0,.0,.0,4.41,1.71,3.71,AMBER,BR,10)
	mask(.0,.0,.47,8.11,8.11,1.47,1.71,GRAPHITE,FE)
	for i in range(-2,3):
		box(.0,1.31*i,1.31,6.71-absf(i),.67,1.41,STEEL,FE)
		box(.0,1.31*i,1.91,5.11-absf(i),.41,.41,TIDE,GLOW)
	pop()
	slab(.0,9.41,.0,8.41,1.41,8.41,1.91,YELLOW,ENAMEL)
	slab(.0,10.17,.0,6.11,1.31,6.11,1.41,AMBER,BR)
	slab(.0,11.11,.0,4.11,1.37,4.11,1.11,GRAPHITE,FE)
	_periscope()
	push(Vector3(.0,.37,.74))
	_helmsman()
	pop()
	pop()
	for s in [-1.,1.]:
		for i in range(-1,2):
			_crawler_foot(s,i)

func _periscope() -> void:
	push(Vector3(.0,11.41,.0))
	joint(A.SCOPE)
	box(.0,2.11,.0,2.71,5.41,2.71,CARNELIAN,ENAMEL)
	mask(.0,4.61,.71,4.74,4.71,6.71,1.11,OXIDE,ENAMEL)
	mask(.0,4.61,3.11,5.11,5.11,2.41,1.27,SCARLET,ENAMEL)
	push(Vector3(0,4.61,4.19),Vector3(90.,0.,0.))
	casing(0.,3.63,1.94,2.81,.41,WINE,FE,10)
	pop()
	ring(0,4.61,7.54,2.57,.55,.96,SUN,BR,12)
	mask(0,4.61,7.11,4.29,4.29,.69,.96,BRIGHT,GLASS)
	mask(0,4.61,7.56,2.91,2.91,.63,.71,TIDE,GLOW)
	box(-.63,5.21,7.92,1.16,.71,.41,GLINT,LIT)
	pop()

func _helmsman() -> void:
	var p:=Vector3(.0,-1.11,8.61)
	joint(A.PILOT,p)
	mask(.0,-1.71,8.71,4.71,4.11,3.41,.91,CORAL)
	mask(.0,.91,8.71,6.74,5.47,4.11,1.17,VERMILION)
	mask(.0,.41,9.91,6.47,4.71,2.41,1.11,PEACH)
	box(.0,-.67,11.17,2.71,.77,.47,WINE,Finish.PLUSH)
	box(.0,-.37,11.47,1.67,.31,.34,MILK,CERAMIC)
	for s in [-1.,1.]:
		strip([Vector3(1.41*s,2.71,9.41),Vector3(1.71*s,4.11,10.11),
			Vector3(3.41*s,5.41,10.74),Vector3(4.61*s,5.11,11.11)],.44,.47,CORAL,GLASS,.67)
		joint(A.SIGHT,Vector3(.0,.91,9.11))
		box(1.61*s,1.11,11.11,2.31,2.11,.91,MILK,CERAMIC)
		box(1.11*s,.91,11.61,1.11,1.31,.57,ABYSS)
		box(1.27*s,1.41,11.91,.37,.41,.37,MILK,GLOW)
		box(1.67*s,2.17,11.71,3.14,.71,.81,OXIDE,ENAMEL,Vector3(0,0,s*23))
		joint(A.CHELA,Vector3(3.11*s,-2.71,9.11))
		link(Vector3(1.77*s,-1.91,9.41),Vector3(3.47*s,-2.47,11.47),1.11,1.11,CORAL)
		box(3.47*s,-2.91,11.47,.67,2.71,.71,STEEL,FE)
		mask(3.47*s,-1.47,11.71,1.81,2.11,1.71,.47,SCARLET)
		box(3.47*s,-1.47,12.41,.71,1.41,.61,PEACH)
		joint(A.PILOT,p)

func _crawler_foot(s:float,index:int) -> void:
	var hip:=Vector3(s*5.41,8.11,index*4.41)
	push(hip,Vector3(.0,-s*index*34.,.0))
	joint(A.SPIDER)
	var knee:=Vector3(s*5.11,2.71,.0)
	var shin:=Vector3(s*8.11,-.47,.0)
	var toe:=Vector3(s*9.11,-8.07,.0)
	link(Vector3.ZERO,knee,2.71,2.71,GRAPHITE,FE)
	mask(knee.x,knee.y,.0,4.11,4.11,3.41,.97,IRON,FE)
	_peg(knee+Vector3(.0,.0,1.71),1.77,STEEL)
	link(knee,shin,2.67,2.71,AMBER,BR)
	link(knee+Vector3(1.11*s,.0,.0),shin+Vector3(.81*s,.11,.0),2.11,2.11,SUN,ENAMEL)
	mask(shin.x,shin.y,.0,3.77,3.71,3.11,.91,IRON,FE)
	_peg(shin+Vector3(.0,.0,1.61),1.41,COPPER)
	joint(A.CLAW,shin)
	strip([shin,shin+Vector3(2.11*s,-3.11,.0),toe],1.97,2.11,GRAPHITE,FE,.61)
	link(shin+Vector3(2.11*s,-3.11,.0),shin+Vector3(1.67*s,-5.11,.0),1.71,1.61,STEEL,FE)
	link(shin+Vector3(.91*s,-1.31,.0),shin+Vector3(1.67*s,-3.47,.0),2.11,2.11,FOG,FE)
	pop()


func _bellwolf() -> void:
	joint(A.WOLF)
	mask(.0,11.17,.0,11.41,10.11,14.41,2.47,ONYX,FUR)
	mask(.0,12.47,4.11,12.71,11.11,8.71,2.61,SMOKE,FUR)
	mask(.0,11.31,-6.11,11.71,10.41,7.11,2.51,ONYX,FUR)
	mask(.0,9.41,5.11,8.71,7.41,8.71,1.71,SKY,FUR)
	for s in [-1.,1.]:
		_chest_tuft(s)
		for k in [-1.,1.]:
			_wolf_leg(s,k)
	_bell_cord()
	_wolf_tail()
	_lunar_mask()

func _lock(points:Array[Vector3],r:float,tint:Color,edge:Color) -> void:
	plume(points,[Vector2(1.87,1.64)*r,Vector2(2.14,1.79)*r,Vector2(1.46,1.31)*r,Vector2(.21,.24)*r],[tint,tint,edge],FUR,Vector3.RIGHT)
	var crest:Array[Vector3]=[]
	for i in points.size(): crest.append(points[i]+Vector3.UP*r*[.71,.94,.73,.06][i])
	plume(crest,[Vector2(.42,.94)*r,Vector2(.51,1.11)*r,Vector2(.41,.79)*r,Vector2(.21,.18)*r],[edge],FUR,Vector3.RIGHT)

func _chest_tuft(s:float) -> void:
	var p:=Vector3(s*4.11,14.11,5.71)
	push(p)
	joint(A.MANE)
	_lock([Vector3(.0,.0,.0),Vector3(1.41*s,-1.41,-3.71),
		Vector3(1.81*s,-.61,-6.71),Vector3(1.61*s,.67,-8.11)],2.14,GRAPE,AMETHYST)
	_lock([Vector3(.0,-2.11,.0),Vector3(1.71*s,-2.77,-1.71),
		Vector3(1.84*s,-2.47,-4.71),Vector3(1.61*s,-1.91,-6.11)],1.71,AMETHYST,SKY)
	_lock([Vector3(.0,.0,-3.41),Vector3(1.11*s,1.41,-6.31),
		Vector3(1.11*s,1.47,-9.41),Vector3(.67*s,.0,-11.71)],2.11,ONYX,Color("475389"))
	pop()

func _wolf_leg(s:float,fore:float) -> void:
	var hip:=Vector3(s*4.41,11.41,5.11*fore)
	push(hip)
	joint(A.GAIT)
	var knee:=Vector3(.0,-4.11,-fore*1.71)
	var ankle:=Vector3(.0,-8.47,.0)
	link(Vector3.ZERO,knee,4.41 if fore<0 else 3.67,4.71,ONYX,FUR)
	box(.0,.11,.0,3.41,4.11,4.11,ONYX,FUR)
	link(knee,ankle,2.71,2.71,SMOKE,FUR)
	link(knee+Vector3(.11,-2.11,.91),ankle+Vector3(.11,.0,.91),2.41,1.97,SKY,FUR)
	mask(.0,-8.41,.0,3.41,3.77,3.41,.77,SKY,FUR)
	mask(.0,-9.91,.71,3.84,2.91,5.11,.71,ONYX,FUR)
	for j in range(-1,2):
		box(1.14*j,-9.71,2.74,1.11,1.97,1.61,ABYSS,FUR)
		box(1.14*j,-10.11,3.47,.54,.71,1.11,FOG,CERAMIC,Vector3(17,0,0))
	joint(A.SPLASH,Vector3(.0,-10.81,.0))
	for j in 4:
		var p:=Vector3((.74+j)*s*.91,-10.77+.94*sin(j*2.41),-j*1.41)
		box(p.x,p.y,p.z,1.11,.91,2.41,JADE if j%2 else TIDE,GLASS,Vector3(-27+7*j,0,17*j))
		box(p.x+.31*s,p.y+.71,p.z-.41,.61,.61,.61,CYAN,LIT,Vector3(17*j,31*j,0))
	pop()

func _bell_cord() -> void:
	joint(A.WOLF)
	for s in [-1.,1.]:
		var course:Array[Vector3]=[Vector3(.0,10.71,11.41),Vector3(5.11*s,11.77,9.17),
			Vector3(7.17*s,13.41,5.11),Vector3(5.77*s,15.11,1.11),
			Vector3(7.11*s,13.41,-3.41),Vector3(6.47*s,11.61,-7.11)]
		strip(course,1.74,1.74,OXIDE,FUR,.71)
		for i in range(1,course.size()):
			var p:Vector3=course[i-1]
			var q:Vector3=course[i]
			for k in 3:
				var h:=p.lerp(q,(k+.41)/3.)
				box(h.x,h.y,h.z,1.61,1.61,1.61,CARNELIAN,FUR,Vector3(k*21,s*19,37))
		push(Vector3(7.11*s,12.41,4.11),Vector3(.0,41*s,.0))
		joint(A.BELL)
		box(.0,-.67,.0,1.67,2.41,1.81,SUN,BR)
		mask(.0,-2.41,.0,2.67,2.41,2.41,.47,CARNELIAN)
		for i in range(-1,2):
			box(i*.97,-4.11,.0,.91,3.61,.91,CORAL if i==0 else OXIDE,FUR,Vector3(0,0,14*i))
		pop()
		_bell(Vector3(6.61*s,11.41,-7.11),1.67)
		joint(A.WOLF)
	_bell(Vector3(.0,10.91,10.77),3.47)

func _bell(p:Vector3,r:float) -> void:
	push(p)
	joint(A.BELL)
	ring(.0,.0,.0,r*.41,r*.21,r*.34,AMBER,BR,8)
	slab(.0,-r,.0,r*1.91,r*1.24,r*1.91,r*.44,SUN,BR)
	slab(.0,-r*1.11,.0,r*2.11,r*.27,r*2.11,r*.47,AMBER,BR)
	slab(.0,-r*1.61,.0,r*1.41,r*.71,r*1.47,r*.37,YELLOW,BR)
	box(.0,-r*1.34,r*.94,r*.41,r*.41,r*.24,ABYSS)
	box(.0,-r*1.67,r*.81,r*.16,r*.47,r*.41,ABYSS)
	box(-r*.31,-r*.71,r*.97,r*.47,r*.19,r*.24,CITRUS,GLOW)
	pop()

func _wolf_tail() -> void:
	push(Vector3(.0,12.91,-7.47))
	joint(A.PLUME)
	_lock([Vector3.ZERO,Vector3(.0,.91,-4.71),Vector3(.0,3.41,-8.41),
		Vector3(.0,6.41,-11.41)],3.41,ONYX,AMETHYST)
	_lock([Vector3(.0,3.41,-7.41),Vector3(.0,6.71,-9.71),
		Vector3(.0,7.11,-13.41),Vector3(.0,5.41,-16.47)],3.11,AMETHYST,SNOW)
	for s in [-1.,1.]:
		_lock([Vector3(1.61*s,.0,-4.11),Vector3(1.81*s,1.41,-7.41),
			Vector3(2.41*s,4.71,-11.41),Vector3(2.11*s,3.41,-14.11)],1.91,GRAPE,SKY)
	pop()

func _lunar_mask() -> void:
	push(Vector3(.0,16.47,8.77))
	joint(A.MUZZLE)
	mask(.0,.0,.0,13.61,11.41,10.41,2.91,ONYX,FUR)
	mask(.0,-1.41,2.47,11.71,9.41,8.41,2.31,Color("393964"),FUR)
	mask(.0,-2.41,4.71,11.41,6.11,5.41,1.47,SKY,FUR)
	mask(.0,-3.71,7.41,7.71,4.41,5.47,1.11,SNOW,FUR)
	mask(.0,-4.47,8.77,6.11,2.41,5.11,.57,ONYX,FUR)
	mask(.0,-5.17,8.71,5.47,1.61,5.11,.37,SNOW,FUR)
	box(.0,-1.47,6.77,4.61,3.11,5.71,ONYX,FUR,Vector3(21,0,0))
	mask(.0,-2.91,10.11,4.41,2.41,2.71,.61,ABYSS)
	box(.0,-2.14,11.47,2.71,.44,.47,GRAPHITE)
	box(.0,-4.11,10.11,.51,1.71,.47,ABYSS)
	for s in [-1.,1.]:
		joint(A.MUZZLE)
		push(Vector3(s*4.91,5.31,-.11),Vector3(-11,0,-s*14))
		for i in 4:
			var w:=5.67-i*1.37
			box(.0,i*1.91,.0,w,2.41,3.71-i*.41,ONYX,FUR)
			if i<3: box(.0,i*1.91,1.91-i*.21,w-.97,2.11,.71,OXIDE if i==0 else WINE,FUR)
		box(2.11*s,.44,1.99,1.11,3.07,.47,SKY,FUR,Vector3(0,0,24*s))
		pop()
		push(Vector3(3.71*s,.41,6.11),Vector3(.0,19*s,s*21))
		joint(A.WOLF_EYE)
		mask(.0,.0,.0,5.11,3.41,2.41,.81,ABYSS,FUR)
		mask(.0,.0,.81,3.97,2.11,1.61,.47,JADE,LIT)
		box(-.21*s,.0,1.71,.71,1.77,.61,TEAL)
		box(.31*s,.41,2.11,.61,.61,.41,GLINT,HOT)
		joint(A.MUZZLE,Vector3(.0,.0,-2.41))
		box(.0,1.47,.91,6.41,1.61,2.11,ONYX,FUR)
		pop()
		push(Vector3(.0,.0,-.41))
		joint(A.MANE)
		for k in 3:
			var y:=2.41-k*2.61
			_lock([Vector3(5.11*s,y,4.11),Vector3(7.11*s,y+.41,.0),
				Vector3(8.17*s,y+1.14,-3.41),Vector3(9.11*s,y+.91,-7.41)],
				2.11,AMETHYST if k>0 else ONYX,SKY if k>0 else Color("5b5788"))
			_lock([Vector3(5.71*s,y-.71,3.71),Vector3(8.47*s,y-.21,1.47),
				Vector3(9.41*s,y+.91,-.77),Vector3(10.11*s,y+1.11,-2.41)],
				1.11,SKY if k else GRAPE,SNOW if k else AMETHYST)
		_lock([Vector3(3.11*s,4.11,.0),Vector3(4.41*s,6.71,-5.11),
			Vector3(5.41*s,6.11,-10.71),Vector3(4.41*s,3.41,-14.11)],2.41,AMETHYST,SNOW)
		pop()
	joint(A.MUZZLE)
	motif(["#.....#",".#...#.","..###.."],Vector3(.0,3.71,6.41),.87,.71,GOLD,GLOW)
	_peg(Vector3(.0,4.41,6.41),1.31,GLINT)
	_lock([Vector3(.0,4.71,.0),Vector3(.0,7.41,-4.41),
		Vector3(.0,7.47,-8.71),Vector3(.0,6.41,-12.11)],2.41,SKY,SNOW)
	pop()


func _dumpling_cart() -> void:
	# A hinged bamboo steamer run by a pufferfish with a very short temper.
	for s in [-1.,1.]:
		push(Vector3(4.41*s,6.71,.0))
		joint(A.SKIP)
		link(Vector3.ZERO,Vector3(s,-2.71,1.41),1.61,1.61,SHADOW,FE)
		link(Vector3(s,-2.71,1.41),Vector3(2.11*s,-5.11,.0),1.61,1.61,WOOD)
		box(s,-2.71,1.41,2.11,2.14,2.11,COPPER,BR,Vector3(0,0,27))
		mask(s*2.11,-5.41,.81,4.11,2.41,5.41,.61,GOLD,ENAMEL)
		box(s*2.11,-6.41,.81,3.91,.77,5.14,WOOD)
		box(s*2.11,-4.91,2.71,4.11,1.81,2.11,HONEY,ENAMEL,Vector3(-17,0,0))
		pop()
	joint(A.STEAMER)
	slab(.0,6.41,.0,19.11,2.41,19.11,4.41,WOOD)
	slab(.0,10.11,.0,19.41,1.41,19.41,4.61,Color("465528"))
	for i in 12:
		push(Vector3.ZERO,Vector3(.0,i*30,.0))
		box(.0,8.91,9.47,5.41,5.41,1.71,OAK if i%3 else Color("cf804a"))
		box(.0,6.41,9.71,5.47,1.11,1.91,CEDAR)
		box(.0,11.41,9.71,5.47,1.31,2.11,HONEY)
		box(.0,8.71,10.11,5.71,.57,.71,COPPER,BR)
		if i%2:
			box(.0,8.91,10.41,1.14,5.91,.97,GOLD,BR)
			_peg(Vector3(.0,10.41,10.91),.47,COPPER)
		pop()
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,22.5+i*45,.0))
		_bun(Vector3(.0,12.31,8.14))
		pop()
	_ribbon_knot()
	_steamer_lid()
	_puffer()

func _bun(p:Vector3) -> void:
	push(p)
	slab(.0,.0,.0,3.71,2.41,3.71,.77,IVORY,CERAMIC)
	slab(.0,1.11,.0,2.91,1.41,2.91,.67,MILK,CERAMIC)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,60.*i,0))
		wedge(Vector3(0,.53,1.41),Vector3(.31,2.47,.19),Vector2(1.62,1.07),Vector2(.37,.64),MILK if i%2 else IVORY,CERAMIC,Vector3.BACK)
		pop()
	box(.0,2.41,.0,.87,.77,1.31,Color("5f9634"))
	box(1.11,-.91,1.41,2.14,1.71,1.41,Color("659431"),FUR,Vector3(0,0,27))
	pop()

func _ribbon_knot() -> void:
	joint(A.STEAMER)
	push(Vector3(.0,9.41,10.91))
	for s in [-1.,1.]:
		strip([Vector3.ZERO,Vector3(3.41*s,-.47,.0),Vector3(6.41*s,.0,-1.47),
			Vector3(8.41*s,.0,-3.11)],1.11,1.31,CARNELIAN,FUR)
		strip([Vector3.ZERO,Vector3(1.67*s,1.11,.71),Vector3(3.47*s,.31,.71),
			Vector3(2.71*s,-1.11,.71),Vector3.ZERO],1.04,.97,CARNELIAN,FUR)
		link(Vector3(.0,.0,.71),Vector3(3.41*s,-3.11,.47),1.27,1.17,OXIDE,FUR)
	mask(.0,.0,1.11,3.47,3.47,1.41,.81,GOLD,BR)
	box(.0,.0,1.97,1.31,1.31,.71,CARNELIAN,ENAMEL,Vector3(0,0,45))
	box(.0,-2.11,1.11,.87,2.47,.87,RED,FUR)
	box(.0,-3.11,1.11,1.31,1.14,1.31,SUN,BR)
	for i in range(-1,2):
		box(.81*i,-4.47,1.11,.77,2.41,.71,CARNELIAN,FUR,Vector3(0,0,11*i))
	pop()

func _steamer_lid() -> void:
	push(Vector3(.0,11.71,-9.81),Vector3(-77,0,0))
	joint(A.LID)
	slab(.0,.0,9.47,19.41,1.61,19.41,4.41,WOOD)
	for k in range(-4,5):
		var w:=sqrt(97.-k*k*4.)*2.
		box(k*2.01,.91,9.47,1.91,1.11,w,OAK if k%2 else CEDAR)
		box(.0,-.81,9.47+k*2.01,w,.67,.77,WOOD)
	for i in 12:
		push(Vector3(.0,.14,9.47),Vector3(0,30*i,0))
		box(.0,.0,9.77,5.71,3.47,1.41,OAK if i%2==0 else Color("d38b52"))
		box(.0,1.41,9.77,5.61,.87,1.61,HONEY)
		if i%3==0: box(.0,.0,10.41,.74,3.41,.61,GOLD,BR)
		pop()
	strip([Vector3(-2.11,1.41,9.47),Vector3(-2.11,3.74,9.47),
		Vector3(2.11,3.74,9.47),Vector3(2.11,1.41,9.47)],1.21,1.21,HONEY,BR)
	pop()

func _puffer() -> void:
	push(Vector3(.0,18.77,1.31))
	joint(A.PUFFER)
	for i in range(-4,5):
		var r:=sqrt(60.-i*i*2.61)
		var col:=PEARL if i<0 else Color("f3ac62") if i==0 else Color("ed9243")
		slab(.0,i*1.61,.0,r*2.11,1.87,r*1.97,r*.47,col,CERAMIC if i<0 else FUR)
		for k in 4:
			push(Vector3.ZERO,Vector3(0,45.+k*90.,0))
			box(.0,i*1.61,r*.84,r*.84,1.81,r*.31,col,CERAMIC if i<0 else FUR)
			pop()
	slab(.0,7.11,.0,6.11,1.41,6.71,1.27,OAK)
	for i in 10:
		push(Vector3.ZERO,Vector3(0,36*i,0))
		var h:=1.41+(i%3)*1.41
		box(.0,h,6.61,1.47,1.47,1.47,PEACH,FUR,Vector3(-31,0,0))
		box(.0,h+.74,7.41,1.11,1.31,1.11,IVORY,CERAMIC,Vector3(-31,0,0))
		box(.0,6.14,4.11,1.31,1.61,1.41,PEACH,FUR,Vector3(-47,0,0))
		box(.0,6.77,4.71,.77,1.11,.71,IVORY,CERAMIC,Vector3(-47,0,0))
		pop()
	for s in [-1.,1.]:
		joint(A.PUFFER)
		mask(s*5.11,-.47,6.41,3.11,1.97,2.11,.47,BLUSH,FUR)
		push(Vector3(3.71*s,2.71,6.41),Vector3(0,23*s,0))
		joint(A.DUMPLING)
		mask(.0,.0,.0,5.47,4.77,3.74,1.17,WOOD,FUR)
		mask(.0,-.14,.67,4.97,4.41,3.31,1.11,MILK,CERAMIC)
		mask(-.31*s,.17,2.11,2.41,2.41,1.41,.61,ABYSS)
		box(-.67*s,.41,2.81,.71,.71,.47,MILK,GLOW)
		mask(.0,1.41,1.41,5.41,2.41,2.47,.61,OAK,FUR)
		box(.0,1.11,2.71,5.11,.81,.87,CEDAR,FUR,Vector3(0,0,7*s))
		pop()
		push(Vector3(s*7.11,-.41,-.47))
		joint(A.DUMPLING)
		for k in range(-2,3):
			link(Vector3.ZERO,Vector3(4.71*s,k*1.27,-2.41),.91,1.31,
				CORAL if k%2 else PEACH,CERAMIC)
		pop()
	joint(A.PUFFER)
	mask(.0,.0,8.17,4.11,3.81,2.41,.91,OXIDE)
	mask(.0,.0,9.11,3.74,3.41,2.11,.81,CORAL)
	ring(.0,.0,10.11,1.74,.91,1.21,BLUSH,CERAMIC,8)
	box(.0,.0,10.11,2.11,2.11,.71,WINE)
	for i in 2:
		var p:=Vector3(.0,.0,11.41+2.11*i)
		joint(A.SMOKE,p)
		ring(p.x,p.y,p.z,1.47,.47,.67,SNOW,CERAMIC,8)
	pop()


func _festival() -> void:
	# The shops are real miniature kiosks inside the bell. Open bays between
	# glass ribs leave an unobstructed view of the stalls from every angle.
	joint(A.FERRY)
	slab(.0,16.47,.0,23.67,1.41,23.67,5.91,TEAL,GLASS)
	slab(.0,17.41,.0,22.47,1.31,22.47,5.41,WOOD)
	slab(.0,18.11,.0,21.41,.77,21.41,5.41,OAK)
	push(Vector3(.0,16.11,.0),Vector3(-90,0,0))
	ring(.0,.0,.0,11.41,1.67,1.47,TIDE,GLASS,16)
	ring(.0,.0,-.61,10.67,1.11,.81,JADE,LIT,16)
	pop()
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		_festival_tentacle(i)
		pop()
	_mini_market()
	_mantle()
	_pagoda()

func _lantern(p:Vector3,r:float,glow:Color) -> void:
	push(p)
	box(.0,r*1.47,.0,r*.71,r*.77,r*.71,EMERALD,GLASS,Vector3(0,0,45))
	box(.0,r,.0,r*1.41,r*.44,r*1.41,GOLD,BR)
	for j in [-1,1]:
		taper(0,j*.46*r,0,Vector2.ONE*r*(2.07 if j>0 else 1.32),Vector2.ONE*r*(1.32 if j>0 else 2.07),.93*r,glow,Finish.TOFFEE,Vector3(0,45,0))
	for i in 4:
		push(Vector3.ZERO,Vector3(.0,90*i,.0))
		plume([Vector3(0,-.94,.91)*r,Vector3(0,0,1.46)*r,Vector3(0,.94,.91)*r],[Vector2(.25,.27)*r,Vector2(.36,.32)*r,Vector2(.24,.27)*r],[GOLD],BR)
		box(.0,.0,1.66*r,.41*r,.42*r,.31*r,YELLOW,HOT,Vector3(0,0,45))
		pop()
	box(.0,-r,.0,r*1.41,r*.41,r*1.41,GOLD,BR)
	box(.0,-r*1.67,.0,r*.31,r*1.04,r*.31,JADE,GLOW)
	pop()

func _festival_tentacle(i:int) -> void:
	var anchor:=Vector3(.0,15.77,7.11)
	var out:=5.41 if i%2 else 2.11
	var p:=Vector3(-.91,12.91,8.47+out*.17)
	var q:=Vector3(.71,10.41,8.11+out*.74)
	var end:=Vector3(1.47,7.67+(i%3)*.81,8.31+out)
	joint(A.TENTACLE,anchor)
	plume([anchor,p,q,end],[Vector2(3.15,3.33),Vector2(2.76,2.91),Vector2(2.19,2.11),Vector2(1.39,1.21)],[GRAPE,AMETHYST,SKY],GLASS,Vector3.RIGHT)
	strip([anchor+Vector3(1.11,.0,.41),p+Vector3(.91,.0,.47),
		q+Vector3(.71,.0,.41),end+Vector3(.41,.0,.31)],.74,.91,TIDE,GLASS,.51)
	strip([anchor+Vector3(-.91,.0,.91),p+Vector3(-.74,.0,.61),
		q+Vector3(-.57,.0,.61),end+Vector3(-.47,.0,.41)],.71,.67,SKY,GLOW,.47)
	joint(A.CAGE,anchor)
	_lantern(end-Vector3(.0,2.11,.0),1.61 if i%2 else 1.27,TANGERINE if i%3 else CORAL)

func _mini_market() -> void:
	joint(A.BAZAAR)
	slab(.0,22.11,.0,7.77,8.67,7.77,1.94,OXIDE,ENAMEL)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90*i,0))
		joint(A.BAZAAR)
		# Stall, awning and shopkeeper under the glowing string lights.
		box(.0,19.11,6.77,9.41,2.11,4.11,WOOD)
		box(.0,20.47,7.41,9.71,.81,4.11,GOLD,BR)
		box(.0,19.47,8.91,7.71,1.27,.61,OXIDE)
		for s in [-1.,1.]:
			box(4.47*s,21.41,5.71,.77,6.41,.91,CEDAR)
			box(4.47*s,23.47,6.11,1.11,1.31,1.47,AMBER,BR)
		box(.0,25.11,6.11,10.77,1.11,4.71,OXIDE,ENAMEL,Vector3(17,0,0))
		for j in range(-3,4):
			var hue:=TANGERINE if j%2==0 else CITRUS
			box(1.47*j,24.61,7.41,1.44,1.11,3.44,hue,GLOW,Vector3(17,0,0))
			box(1.47*j,23.97,9.17,1.41,.74,.77,hue,ENAMEL)
		box(.0,21.97,6.41,2.41,2.41,2.11,LIGHT)
		box(.0,23.11,6.41,3.11,.71,2.41,ONYX)
		for s in [-1.,1.]:
			box(.61*s,22.11,7.61,.37,.57,.37,ABYSS)
		for j in 3:
			var x:=(j-1)*2.91
			box(x,21.11,8.41,2.11,.61,1.74,PEARL,CERAMIC)
			box(x,21.51,8.47,1.51,.67,1.41,[CARNELIAN,EMERALD,OAK][(j+i)%3])
		joint(A.PENNANT,Vector3(6.17,24.41,6.17))
		link(Vector3(4.11,24.41,6.11),Vector3(6.77,24.41,6.77),.41,.41,WOOD)
		box(6.67,23.31,6.67,1.41,2.14,1.41,SUN,LIT)
		box(6.67,22.17,6.67,.87,.61,.87,CARNELIAN)
		pop()

func _mantle() -> void:
	joint(A.MANTLE,Vector3(.0,16.11,.0))
	slab(.0,26.47,.0,14.71,2.71,14.71,3.61,TEAL,GLASS)
	slab(.0,25.61,.0,17.41,1.41,17.41,4.47,TIDE,WATER)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,22.5+45*i,.0))
		strip([Vector3(.0,16.71,12.11),Vector3(.0,20.41,11.71),
			Vector3(.0,24.47,9.71),Vector3(.0,26.71,6.41)],1.47,1.27,TIDE,WATER,.71)
		strip([Vector3(.0,16.71,12.91),Vector3(.0,20.41,12.41),
			Vector3(.0,24.47,10.41),Vector3(.0,26.71,7.11)],.61,.61,JADE,GLOW,.71)
		pop()
	for i in 12:
		push(Vector3.ZERO,Vector3(.0,30*i,.0))
		box(.0,25.41,8.77,4.91,1.41,1.77,EMERALD,WATER,Vector3(-34,0,0))
		box(.0,17.67,11.77,6.47,1.31,1.14,TIDE,GLASS)
		pop()

func _pagoda() -> void:
	joint(A.FERRY)
	slab(.0,29.47,.0,15.41,6.11,15.41,3.71,ABYSS)
	slab(.0,26.91,.0,17.11,1.11,17.11,4.11,TEAL,GLASS)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90*i,0))
		for s in [-1.,1.]:
			box(2.77*s,29.07,7.77,3.11,1.47,.71,AMBER,GLOW,Vector3(0,0,17*s))
			box(2.71*s,29.01,8.11,2.41,1.11,.61,GLINT,LIT,Vector3(0,0,17*s))
		pop()
	push(Vector3(.0,1.31,.0))
	joint(A.RIBBON,Vector3(.0,30.41,.0))
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90*i,0))
		box(.0,30.91,6.11,16.41,1.11,5.41,WOOD,ENAMEL)
		for k in range(-4,5):
			var h:=k*k*.111
			var x:=k*2.01
			var z:=9.11+.094*k*k
			var a:=Vector3(x,35.11-.33*absf(x),absf(x))
			var b:=Vector3(x,31.71+h,z)
			link(a,b,2.01,1.17,EMERALD if k%2 else TEAL,GLASS)
			link(a+Vector3(.0,.47,.0),b+Vector3(.0,.47,.0),.61,.47,TIDE,GLASS)
			box(x,31.11+h,z,2.14,.71,1.41,GOLD,BR)
		var beam:Array[Vector3]=[Vector3(.0,35.41,.0),Vector3(5.41,33.11,5.41),
			Vector3(8.41,33.41,8.41),Vector3(10.11,35.11,10.11)]
		strip(beam,1.47,1.41,TIDE,GLASS,.74)
		box(10.11,35.41,10.11,1.11,1.47,1.11,GOLD,BR)
		box(9.47,31.41,9.47,.47,4.41,.47,GOLD,BR)
		box(9.47,29.11,9.47,1.47,2.11,1.47,CORAL,LIT)
		box(9.47,27.91,9.47,1.11,.61,1.11,SUN,BR)
		pop()
	slab(.0,35.11,.0,7.41,1.74,7.41,1.61,EMERALD,GLASS)
	slab(.0,36.41,.0,5.71,1.41,5.71,1.17,GOLD,BR)
	slab(.0,37.71,.0,3.41,1.61,3.41,.71,TANGERINE,BR)
	box(.0,39.41,.0,1.47,2.41,1.47,SUN,LIT,Vector3(0,45,0))
	pop()
