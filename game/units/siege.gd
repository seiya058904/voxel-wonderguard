extends "res://units/wonder_rig.gd"
## Missile crab, drone tender, rail walker and field howitzer. Each machine
## uses a single indexed surface, including its payload and articulated legs.
const CARBON := Color("171729")
const PLATE := Color("343142")
const GREY := Color("555465")
const LIP := Color("898396")
const STRAW := Color("ffb32b")
const BEACON := Color("ff7414")
const CARMINE := Color("b01826")
const VERMILION_RED := Color("db2227")
const MAROON := Color("6e1630")
const CERAMIC := Color("e9e7ec")
const AUBERGINE := Color("241d3a")
const AMETHYST := Color("51446a")
const ULTRAVIOLET := Color("8a1ed9")
const CITRUS := Color("f5af18")
const FOLIAGE := Color("5e6f2b")
const LODEN := Color("434c22")
const CLOVER := Color("91a343")

func make(kind:String,level:int,branch:int) -> void:
	rank=level
	path=branch
	match kind:
		"mortar": _crab()
		"bolt": _carrier()

func make_armor(kind:String,level:int,branch:int) -> void:
	rank=level
	path=branch
	match kind:
		"bolt": _rail_walker()
		"mortar": _howitzer()

func _cabinet(at:Vector3,w:float,h:float,d:float,c:Color,trim:Color) -> void:
	push(at)
	mask(0,0,0,w,h,d,minf(w,h)*.21,c,ENAMEL)
	mask(0,0,d*.47,w*.83,h*.81,d*.26,minf(w,h)*.17,CARBON,FE)
	for j in 3:
		box(0,(j-1)*h*.21,d*.61,w*.61,h*.117,d*.16,trim,LIT)
	for s in SIDES:
		box(s*w*.47,0,.61,w*.17,h*.51,d*.79,GREY,FE)
		box(s*w*.57,0,.11,.54,h*.31,d*.47,trim,LIT)
		box(0,s*h*.43,.37,w*.53,h*.19,d*.84,GREY,FE)
	pop()

func _bolt_head(p:Vector3,r:float,c:Color) -> void:
	push(p,Vector3(0,0,45))
	box(0,0,0,r,r,.61*r,c,FE)
	box(0,0,.36*r,.61*r,.61*r,.31*r,PLATE,FE)
	pop()

func _knuckle(p:Vector3,s:float,r:float,c:Color) -> void:
	push(p,Vector3(0,90*s,0))
	mask(0,0,0,r*2.17,r*2.17,r*1.87,r*.54,CARBON,FE)
	mask(0,0,r*.89,r*1.81,r*1.81,r*.61,r*.47,c,ENAMEL)
	_bolt_head(Vector3(0,0,r*1.24),r*.94,LIP)
	pop()

func _aerial(p:Vector3,h:float,cap:Color) -> void:
	push(p)
	box(0,0,0,2.61,2.67,2.61,GREY,FE)
	box(0,h*.5,0,.74,h,.76,PLATE,FE)
	box(0,h*.57,0,.81,1.47,.81,STRAW,BR)
	box(0,h,0,.81,1.67,.81,cap,LIT)
	pop()

func _hazard(at:Vector3,w:float) -> void:
	push(at)
	box(0,0,0,w,1.31,.49,CARBON,FE)
	for i in 6: box((i-2.5)*w/6.,0,.31,w*.089,1.31,.23,STRAW,ENAMEL,Vector3(0,0,-27))
	pop()

func _sensor(p:Vector3,r:float,c:Color) -> void:
	push(p)
	mask(0,0,0,r*2.47,r*2.47,r*.91,r*.61,CARBON,FE)
	ring(0,0,r*.41,r*.94,r*.24,r*.47,GREY,FE,8)
	mask(0,0,r*.61,r*1.71,r*1.71,r*.57,r*.41,c,LIT)
	mask(0,0,r*.94,r*1.11,r*1.11,r*.36,.27*r,c.lightened(.31),LIT)
	box(0,0,r*1.14,.61*r,.61*r,.11*r,c.lightened(.71),CORE,Vector3(0,0,45))
	pop()

func _crab() -> void:
	var shell:=_choice(CARMINE,Color("9c1023"),Color("b61331"))
	var lacquer:=_choice(VERMILION_RED,STRAW,CERAMIC)
	joint(J.BODY)
	slab(0,14.91,0,28.41,9.91,24.71,5.61,CARBON,FE)
	slab(0,19.71,-1.41,29.11,4.41,24.41,5.47,PLATE,FE)
	slab(0,22.71,-.61,28.71,3.41,24.31,5.91,shell,ENAMEL)
	slab(0,25.31,-.71,24.31,2.91,20.41,4.71,shell,ENAMEL)
	slab(0,27.11,-.91,21.71,1.41,16.71,4.61,PLATE,ENAMEL)
	for s in SIDES:
		box(9.41*s,23.11,7.11,4.71,3.41,9.11,shell,ENAMEL,Vector3(11,0,-s*17))
		box(s*13.61,21.31,-1.11,3.74,3.71,14.91,shell,ENAMEL)
		box(s*14.61,16.47,-.71,2.61,1.41,9.47,STRAW,BR)
		for j in 4:
			box(s*(5.11+j*2.07),26.11-.31*j*j,7.11-.57*j,2.67,2.41,10.41,
				lacquer if j==1 else shell,ENAMEL,Vector3(21,0,-s*11))
		push(Vector3(s*6.31,15.91,-12.11),Vector3(0,180,0))
		_cabinet(Vector3.ZERO,10.67,9.11,6.41,GREY,BEACON)
		pop()
		strip([Vector3(7.41*s,25.71,-6.41),Vector3(10.91*s,31.11,-7.41),
			Vector3(15.11*s,34.41,-6.11)],3.91,4.71,PLATE,FE)
		_knuckle(Vector3(10.41*s,29.11,-7.41),s,2.61,GREY)
		box(s*11.91,26.41,1.11,3.11,4.47,5.11,GREY,FE)
		box(s*11.91,26.41,3.81,1.87,2.91,1.21,BEACON,LIT)
		for j in 3: _crab_leg(s,j,shell,lacquer)
		_pincer(s,shell)
		_missile_pack(s,shell,lacquer)
		joint(J.BODY)
	_carapace(shell)
	_hatch(shell)
	joint(J.BODY)
	for i in 3:
		var w:=8.11-i*1.71
		slab(0,28.71+i*1.54,-3.61,w,1.81,w,w*.24,PLATE if i!=1 else STRAW,FE if i!=1 else BR)
	joint(J.AIM_UNIT,Vector3(0,31.11,-3.61))
	mask(0,32.61,-3.61,3.71,3.41,3.61,.84,GREY,FE)
	box(0,34.31,-3.61,2.61,1.41,2.61,BEACON,LIT)
	_aerial(Vector3(3.61,30.11,-4.11),10.31+rank,STRAW)
	if rank>=2:
		_aerial(Vector3(1.41,30.11,-4.41),8.11,BEACON)
		_aerial(Vector3(4.91,29.61,-3.91),5.71,STRAW)
	if rank>=3:
		mask(0,34.31,-2.11,6.71,3.41,5.11,.71,CARBON,FE)
		_sensor(Vector3(0,34.41,.61),1.71,BEACON)

func _carapace(shell:Color) -> void:
	push(Vector3(0,25.11,10.11),Vector3(24,0,0))
	mask(0,0,0,12.11,4.71,10.11,1.11,shell,ENAMEL)
	box(0,2.51,-.71,8.11,.71,7.11,shell,ENAMEL)
	for s in SIDES:
		box(4.91*s,1.91,-1.91,2.71,1.43,6.71,MAROON,ENAMEL)
		for i in 3:
			box(4.91*s,2.86,-3.91+i*1.71,2.51,.77,.93,VERMILION_RED,ENAMEL,Vector3(-21,0,0))
	push(Vector3(0,2.91,0),Vector3(-90,0,0))
	motif(["xx.....xx",".xx.x.xx.","..xxxxx..","...xxx..."],Vector3.ZERO,.69,.39,CERAMIC)
	pop()
	for s in SIDES: box(s*5.11,1.31,.61,1.11,1.91,8.41,VERMILION_RED,ENAMEL)
	pop()
	_sensor(Vector3(0,21.91,13.71),3.21,BEACON)

func _hatch(shell:Color) -> void:
	joint(J.BODY)
	mask(0,13.11,12.11,15.11,10.41,3.71,1.67,CARBON,FE)
	for s in SIDES:
		box(s*7.41,12.41,13.41,1.91,8.41,4.31,PLATE,FE)
		box(s*6.61,13.11,15.11,.81,7.41,.61,BEACON,LIT)
		box(s*6.61,17.41,15.41,4.31,1.11,1.31,GOLD,BR,Vector3(0,0,-s*39))
		box(s*5.61,8.61,15.71,2.51,1.47,2.47,shell,ENAMEL)
	box(0,18.71,15.41,10.41,1.11,1.47,STRAW,BR)
	for i in 2:
		box(0,10.31+i*3.47,14.41,11.61,.71,2.11,GREY,FE)
		for j in 3: _rocket(Vector3(-3.41+j*3.41,11.91+3.41*i,14.41),.91)
	push(Vector3(0,9.41,15.11),Vector3(19,0,0))
	joint(J.FLING)
	box(0,0,4.41,13.41,1.11,8.91,PLATE,FE)
	for j in 4: box((j-1.5)*3.17,.57,4.11,2.97,.57,7.67,GREY,FE)
	for s in SIDES: box(6.41*s,.31,4.11,.67,1.47,8.41,STRAW,BR)
	_hazard(Vector3(0,0,8.97),13.41)
	pop()

func _rocket(p:Vector3,u:float) -> void:
	push(p)
	mask(0,0,0,2.67*u,2.67*u,3.67*u,.67*u,CERAMIC,GLAZE)
	mask(0,0,1.97*u,2.17*u,2.17*u,1.47*u,.54*u,VERMILION_RED,ENAMEL)
	box(0,0,2.94*u,1.31*u,1.31*u,.91*u,CARMINE,ENAMEL)
	box(0,0,3.51*u,.67*u,.67*u,.41*u,VERMILION_RED,ENAMEL)
	pop()

func _missile_pack(s:float,shell:Color,trim:Color) -> void:
	var cols:=2 if path==1 else 3 if rank<3 else 4
	var rows:=2 if rank==1 or path==1 else 4 if path==2 else 3
	var scale:=1.91 if path==1 else 1.09 if rank<3 else 1.
	var w:=cols*3.61*scale+2.69
	var h:=rows*3.61*scale+2.41
	var depth:=17.71+rank*.81
	push(Vector3(15.41*s,36.71+.51*rank,-4.71),Vector3(-16,0,0))
	joint(J.MECH_RACK)
	mask(0,0,0,w,h,depth,1.91,PLATE,FE)
	mask(0,0,depth*.5,w-.67,h-.67,1.21,1.61,CARBON,FE)
	for k in SIDES:
		box(0,k*h*.49,.11,w-3.61,1.31,depth+.61,PLATE,FE)
		for j in SIDES:
			box(j*(w*.5-2.41),k*h*.53,-.81,2.61,1.14,depth-2.11,shell,ENAMEL)
			box(j*(w*.5-1.77),k*h*.53,depth*.44,2.61,1.27,2.61,GREY,FE,Vector3(0,0,-j*k*27))
		box(0,k*h*.51,depth*.37,4.11,1.31,2.71,STRAW,BR)
		box(0,k*h*.56,depth*.37,2.71,.71,1.71,BEACON,LIT)
		box(k*w*.49,0,0,1.91,h-3.71,depth-.67,shell,ENAMEL)
		for j in 3:
			box(k*w*.54,0,(j-1)*5.47,.81,h-4.71,5.11,shell if j!=1 else trim,ENAMEL)
			box(k*w*.57,0,(j-1)*5.47,.67,h-7.11,5.47,MAROON,ENAMEL)
			box(k*w*.59,0,(j-1)*5.47,.71,h-8.41,4.11,shell,ENAMEL)
		for t in SIDES:
			box(k*w*.51,t*(h*.5-1.57),.11,1.91,1.91,depth-.61,shell,ENAMEL)
			box(k*w*.49,0,t*(depth*.5-.61),1.97,5.71,2.41,GOLD,BR)
		box(k*w*.54,0,-depth*.34,1.71,4.11,4.17,STRAW,BR)
		box(k*w*.6,0,-depth*.34,.71,2.71,2.71,BEACON,LIT)
	push(Vector3(0,0,-depth*.5),Vector3(0,180,0))
	_cabinet(Vector3.ZERO,w*.61,h*.57,3.41,PLATE,BEACON)
	pop()
	box(0,h*.51,-1.71,5.31,1.71,8.41,PLATE,FE)
	for k in SIDES:
		box(w*.61*k,0,-depth*.28,1.47,4.94,5.84,GREY,FE)
		box((w*.61+.83)*k,0,-depth*.28,.48,3.71,3.91,STRAW,BR)
		box((w*.61+1.14)*k,0,-depth*.28,.36,2.14,2.31,BEACON,LIT)
		if path==1:
			box(w*.41*k,h*.61,-3,2.54,5.42,15.63,trim,ENAMEL,Vector3(16,0,-k*13))
			box(w*.46*k,h*.75,-3.11,1.01,2.63,12.75,CARBON,FE,Vector3(16,0,-k*13))
		elif path==2:
			for j in 3:
				box(w*.48*k,h*.63,-6.+j*5.1,2.44,3.95,3.21,CERAMIC,ENAMEL,Vector3(21,0,0))
	for i in 3: box(0,h*.57,-3.71+i*2.11,3.71,.74,1.31,CARBON,FE)
	if rank>=2:
		box(0,h*.61,-3.41,6.31,1.61,3.61,GREY,FE)
		box(0,h*.67,-3.41,4.61,.61,1.61,BEACON,LIT)
	if rank>=3:
		for k in SIDES:
			box(w*.51*k,h*.5,1.61,1.61,5.41,11.71,trim,ENAMEL,Vector3(11,0,0))
	for i in cols:
		for j in rows:
			var x:=(i-(cols-1)*.5)*3.61*scale
			var y:=(j-(rows-1)*.5)*3.61*scale
			box(x,y,depth*.5+.91,3.41*scale,3.41*scale,.87,PLATE,FE)
			box(x,y,depth*.5+1.41,2.87*scale,2.87*scale,.41,Color("070510"))
	joint(J.MECH_ROUND)
	# Even rows and columns leave empty space around the centre line.
	# Track the nose of the nearest upper inboard round during reload.
	var x_tip:float=-s*1.805*scale if cols%2==0 else 0.
	var y_tip:=1.805*scale if rows%2==0 else 0.
	tip(Vector3(x_tip,y_tip,depth*.5+1.47+3.71*scale))
	for i in cols:
		for j in rows:
			_rocket(Vector3((i-(cols-1)*.5)*3.61*scale,(j-(rows-1)*.5)*3.61*scale,depth*.5+1.47),scale)
	pop()

func _crab_leg(s:float,i:int,shell:Color,trim:Color) -> void:
	var z:=(1-i)*9.31
	var hip:=Vector3(s*11.61,15.71,z)
	var knee:=Vector3(s*(20.11+1.61*(i%2)),19.61,z*1.39)
	var shin:=Vector3(s*(24.47+1.37*(i%2)),11.11,z*1.57)
	var toe:=Vector3(s*(26.41+1.47*(i%2)),.91,z*1.71)
	joint(J.MECH_STRUT,hip)
	strip([hip,knee,shin,toe],4.41,4.17,PLATE,FE,.67)
	_knuckle(knee,s,2.47,CARMINE)
	_knuckle(shin,s,1.97,GREY)
	along(hip,knee)
	box(0,1.91,.41,5.91,2.11,6.61,shell,ENAMEL)
	box(0,3.11,.41,3.11,.81,4.11,trim,ENAMEL)
	pop()
	along(knee,shin)
	box(0,1.67,0,5.91,2.91,7.61,shell,ENAMEL)
	box(0,3.41,-1.41,3.61,.81,1.94,CERAMIC,ENAMEL)
	box(0,3.97,-1.41,1.67,.41,1.27,GREY,FE)
	box(0,3.41,1.11,2.61,.71,2.41,trim,ENAMEL)
	for t in SIDES: box(t*2.74,.74,0,1.31,2.61,5.41,shell,ENAMEL)
	pop()
	along(shin,toe)
	box(0,1.11,.31,3.61,2.31,6.41,shell,ENAMEL)
	box(0,2.31,-.47,1.57,.74,3.61,trim,ENAMEL)
	pop()
	box(toe.x,1.31,toe.z,2.81,2.61,2.71,GOLD,BR)
	box(toe.x,3.11,toe.z,3.01,1.27,2.91,CARMINE,ENAMEL)

func _pincer(s:float,shell:Color) -> void:
	push(Vector3(12.41*s,16.11,10.11))
	joint(J.MECH_PINCER)
	var hub:=Vector3(s*2.81,-2.21,7.41)
	link(Vector3.ZERO,hub,5.31,4.41,PLATE,FE)
	_knuckle(hub,s,3.31,GREY)
	push(hub)
	strip([Vector3.ZERO,Vector3(1.41*s,-4.91,3.61),Vector3(.21*s,-7.71,6.11),
		Vector3(-3.91*s,-10.61,8.41),Vector3(-8.71*s,-12.31,9.61)],5.47,5.41,shell,ENAMEL,.36)
	for i in 7:
		var u:=i/6.
		var x:=s*(.71-8.71*u*u)
		var y:=-3.61-8.61*u
		var z:=3.61+6.41*u
		box(x,y,z,4.91-2.91*u,3.11-1.11*u,3.61-1.41*u,shell,ENAMEL,Vector3(0,0,-s*31))
		box(x-s*1.41,y+.71,z+1.31,2.47+.41*(i%2),2.61,2.11,CERAMIC,GLAZE)
		box(x+s*.41,y-.21,z+1.11,2.61,2.47,2.11,CARMINE,ENAMEL)
	_knuckle(Vector3(1.71*s,-4.41,2.61),s,2.61,CARMINE)
	strip([Vector3(s*2.41,-.61,.11),Vector3(s*4.11,-3.71,1.31),Vector3(s*3.61,-6.41,4.71)],1.91,1.94,shell,ENAMEL)
	for j in mini(rank+1,4):
		box(s*(4.11-.21*j),-3.41-j*.91,1.41+j*.84,1.97,.71,1.11,PLATE,FE)
	box(3.31*s,-6.41,4.71,1.71,2.61,2.31,BEACON,LIT)
	pop()
	joint(J.MECH_TOOTH)
	push(hub)
	strip([Vector3(0,-1.91,1.31),Vector3(0,-.91,5.31),Vector3(-3.61*s,-1.61,8.41),
		Vector3(-6.71*s,-3.41,9.61)],4.91,4.11,shell,ENAMEL,.49)
	box(-3.41*s,-1.47,8.91,2.01,1.67,1.71,CARBON,FE)
	# The upper jaw follows the moving hinge. Keep the tooth tips clear of the lower cutter.
	for i in 4:
		box(-s*(3.41+1.22*i),-2.57-.59*i,9.17+.31*i,1.51,2.11+.71*(i%2),2.57,CERAMIC,GLAZE)
		box(-s*(2.61+1.21*i),-1.11-.59*i,9.11+.21*i,2.11,2.31,2.67,shell,ENAMEL)
	box(-2.11*s,-.41,8.11,3.11,2.71,3.41,VERMILION_RED,ENAMEL)
	_bolt_head(Vector3(-2.91*s,-1.41,10.67),1.54,CARBON)
	pop()
	pop()

func _carrier() -> void:
	var violet:=_choice(ULTRAVIOLET,Color("c331ea"),Color("1862cd"))
	var frame:=_choice(AUBERGINE,Color("34203c"),Color("132d51"))
	var edge:=_choice(AMETHYST,Color("692b65"),Color("4673ac"))
	var trim:=_choice(STRAW,Color("fb9827"),CHROME)
	_warp_pad(violet,frame)
	push(Vector3(0,31,0))
	joint(J.FLIGHT_DECK)
	slab(0,-1.67,-1.41,32.41,9.71,27.71,6.91,frame,ENAMEL)
	slab(0,-5.41,-1.41,28.71,5.31,25.11,6.11,CARBON,FE)
	slab(0,-8.11,-.71,19.67,2.41,21.41,4.61,frame,FE)
	for s in SIDES:
		push(Vector3(0,0,-.71))
		_swept_wing(s,frame,edge,violet,trim)
		pop()
	# Ribbed catapult channels on both sides of the bridge.
	for s in SIDES:
		for i in 4:
			box(s*(8.8+i*1.81),6.34-i*.35,8.41-i*1.51,1.41,.84,4.31,edge,FE,Vector3(0,31*s,-9*s))
			box(s*(8.8+i*1.81),6.79-i*.35,8.41-i*1.51,.64,.39,2.41,violet,LIT,Vector3(0,31*s,-9*s))
	# Stepped prow. The chevron is mounted on the sloped spine, above the hangar.
	for i in 10:
		var w:=17.91-i*1.37
		var y:=5.61-i*.31
		var z:=1.71+i*2.11
		box(0,y,z,w,3.11,2.71,frame,FE,Vector3(7,0,0))
		box(0,y+1.47,z,w*.71,.67,2.61,frame.lightened(.056),FE,Vector3(7,0,0))
		for s in SIDES:
			box(w*.51*s,y-.71,z,1.47,1.91,2.61,trim if i>6 else edge,BR,Vector3(7,-13*s,0))
	push(Vector3(0,6.11,13.61),Vector3(-83,0,0))
	motif(["xx.....xx",".xx...xx.","..xx.xx..","...xxx...","...xxx...","....x...."],Vector3.ZERO,.81,.57,CERAMIC)
	pop()
	box(0,2.31,21.61,6.41,1.67,1.31,trim,BR)
	box(0,1.31,21.81,4.17,1.11,1.17,violet,LIT)
	push(Vector3(0,-.91,-14.61),Vector3(0,180,0))
	_engine(15.31,8.71,frame,edge,violet)
	for s in SIDES:
		push(Vector3(14.61*s,-.41,1.41))
		_engine(8.11,5.31,frame,edge,violet)
		pop()
	pop()
	# Embedded lighting at the back of the bay continues onto the moving ramp.
	mask(0,-2.41,11.11,18.61,9.91,4.41,2.11,PLATE,FE)
	mask(0,-2.74,13.41,14.91,7.71,1.81,1.71,CARBON,FE)
	box(0,-3.11,14.41,10.91,5.11,.47,Color("672415"),EYE)
	box(0,-3.61,14.71,8.11,3.74,.41,Color("ae3709"),LIT)
	box(0,-3.11,14.97,4.31,3.71,.41,Color("451920"),FE)
	box(0,-2.11,15.34,2.11,1.47,.81,BEACON,CORE)
	box(0,-5.11,14.91,10.41,1.11,2.17,Color("ce4e0c"),LIT)
	for s in SIDES:
		box(s*9.11,-2.47,11.61,4.11,7.61,6.11,frame,ENAMEL)
		box(s*9.11,-4.71,14.71,2.41,1.71,1.41,violet,LIT)
		box(s*9.11,-1.11,14.71,1.41,1.71,1.11,BEACON,LIT)
		box(s*6.31,-2.61,14.61,1.11,5.71,1.31,COPPER,BR)
		box(s*5.91,-2.61,15.37,.57,5.71,.71,BEACON,LIT)
		for j in 3:
			box(s*(10.41+j*1.61),-4.11,8.81-j*1.61,2.11,4.41,5.11,edge if j%2 else frame,FE)
			box(s*(10.41+j*1.61),-6.41,8.81-j*1.61,1.67,.91,4.11,frame,FE)
		box(s*4.11,-1.74,15.11,2.17,2.11,1.31,BEACON,LIT)
		box(s*4.11,-1.74,15.91,1.17,1.31,.47,HONEY,CORE)
		box(s*2.91,-4.61,15.41,.91,.71,3.11,STRAW,LIT)
	tip(Vector3(0,-2.47,15.31))
	push(Vector3(0,-6.41,13.41),Vector3(14,0,0))
	joint(J.DECK_DOOR)
	for i in 5:
		box(2.17*(i-2),0,6.11,2.11,1.31,12.41,trim if i==0 or i==4 else edge,ENAMEL)
		box(2.17*(i-2),.61,5.11,1.41,.41,9.61,frame,FE)
	for i in 4:
		var z:=1.61+i*3.11
		var floor_tint:Color=[Color("df620a"),Color("984023"),edge,frame.lightened(.11)][i]
		for j in range(-1,2):
			box(j*2.17,.84,z,1.97,.41,2.91,floor_tint,EYE if i<2 else FE)
		for s in SIDES:
			box(3.87*s,.87,z,.71,.41,2.91,HONEY if i<2 else trim,LIT if i<2 else BR)
	box(0,1.11,2.11,1.31,.37,2.41,STRAW,LIT)
	box(0,1.11,5.11,.71,.31,1.71,HONEY,LIT)
	pop()
	joint(J.FLIGHT_DECK)
	slab(0,6.21,-3.41,21.41,4.71,16.91,4.31,frame,ENAMEL)
	slab(0,8.41,-3.71,17.41,2.41,14.71,3.41,edge,ENAMEL)
	slab(0,9.71,-3.71,14.91,2.41,12.41,3.11,frame,FE)
	slab(0,10.71,-3.11,10.47,1.11,10.91,2.17,violet,LIT)
	_geode(Vector3(-.61,10.41,1.11),3.11,6.11+rank,violet)
	for s in SIDES:
		box(6.61*s,11.41,-.61,1.71,5.61,2.71,trim,BR,Vector3(0,0,-s*11))
		_aerial(Vector3(8.61*s,8.31,-9.11),3.61+.71*rank,violet)
		_geode(Vector3(4.47*s,10.41,-4.47),3.11,6.47+rank+s*.77,violet)
		if rank>=2:
			_geode(Vector3(2.61*s,10.41,-.31),2.47,3.91+rank,violet)
		if rank>=3:
			_geode(Vector3(4.11*s,10.11,-.61),3.11,5.47+rank,violet)
	if rank>=2:
		for s in SIDES:
			box(22.31*s,3.91,-8.71,2.11,2.47,6.41,frame,ENAMEL)
			box(22.31*s,5.17,-8.71,1.21,.81,4.71,violet,LIT)
	if rank>=3:
		for s in SIDES:
			box(21.41*s,6.11,-9.11,2.61,8.41,5.41,frame,ENAMEL,Vector3(-21,0,-s*21))
			box(22.61*s,8.61,-7.71,1.41,4.11,1.41,trim,BR,Vector3(-21,0,-s*21))
	if path==1:
		for s in SIDES:
			push(Vector3(0,9.61,-3.61),Vector3(0,0,-s*27))
			_geode(Vector3(1.71*s,0,0),5.91,15.61,violet)
			pop()
	else:
		_geode(Vector3(0,10.41,-3.61),4.71+.67*rank,11.11+rank*1.47,violet)
		if path==2:
			push(Vector3(0,17.47,-3.61),Vector3(-31,0,0))
			ring(0,0,0,12.61,1.11,1.11,trim,BR,20)
			ring(0,0,0,11.61,.61,.71,violet,LIT,20)
			pop()
	pop()
	var count:=5 if path==1 else mini(3,rank+1)
	for i in count:
		var phase:float=TAU*i/count-1.41 if count==5 else [-1.41,.84,3.11][i]
		var r:=31.1+rank*.51
		var altitude:=18.41+cos(phase*2.11)*2.21
		if i==0: altitude=19.91
		if i==2: altitude=46.41
		var p:=Vector3(sin(phase)*r,altitude,cos(phase)*r)
		_skiff(p,phase,frame,violet,trim)

func _warp_pad(violet:Color,frame:Color) -> void:
	joint(J.BASE)
	push(Vector3(0,1.31,0),Vector3(-90,0,0))
	mask(0,0,0,29.71,29.71,2.61,7.41,frame,FE)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,0,i*22.5))
		box(0,14.67,.37,5.71,5.11,2.97,GREY if i%2 else frame,FE)
		if i%2==0:
			box(0,15.31,.61,3.91,5.67,3.11,frame,ENAMEL)
			box(0,15.17,2.17,3.21,2.61,.71,BEACON,LIT)
			box(0,17.97,.11,3.61,.67,1.31,violet,LIT)
			for s in SIDES: box(s*2.61,15.31,.61,1.11,6.11,3.71,GREY,FE)
		pop()
	ring(0,0,1.41,11.61,1.47,.91,PLATE,FE,20)
	ring(0,0,1.47,9.71,.71,1.11,violet,CORE,20)
	ring(0,0,1.67,7.71,.47,.74,violet,LIT,20)
	mask(0,0,1.67,10.41,10.41,1.41,2.61,violet,Finish.NEBULA)
	pop()
	for i in 26:
		var p:=Vector3((3.71+i%4)*sin(i*2.4),5.41,(3.71+i%4)*cos(i*2.4))
		joint(J.WARP_BEAM,p)
		box(p.x,p.y,p.z,.47,1.71+(i%3)*1.67,.47,violet.lightened(.23*(i%2)),LIT)

func _swept_wing(s:float,frame:Color,edge:Color,violet:Color,trim:Color) -> void:
	var span:=mini(12,8+2*rank)
	for i in span:
		var x:=s*(9.11+1.91*i)
		var y:=4.41-.37*i
		var d:=30.71-2.41*i
		var z:=-1.41-i*.51
		box(x,y,z,2.14,3.71,d,frame,FE,Vector3(0,0,-s*11))
		box(x,y+1.61,z,2.17,1.11,d*.84,frame.lightened(.061),FE,Vector3(0,0,-s*11))
		box(x,y+1.67,z+d*.39,2.31,1.27,d*.19+1.11,edge,FE,Vector3(0,0,-s*11))
		box(x,y+.11,z+d*.5,2.27,1.71,1.31,trim if i in [4,5,10,11] else edge,BR)
		box(x,y-1.71,z-.71,2.31,1.61,d*.79,frame,FE)
	var wingtip:=31.41-1.91*(12-span)
	box(s*wingtip,.21,-6.41,3.11,2.47,5.11,trim,BR)
	box(s*wingtip,.21,-3.71,1.81,.91,.61,violet,LIT)
	strip([Vector3(s*13.11,5.21,13.41),Vector3(s*21.61,3.71,5.91),
		Vector3(s*(wingtip-1.51),1.41,1.61 if rank==1 else -1.41)],1.91,1.11,edge.lightened(.19),FE)
	strip([Vector3(s*11.11,4.91,-14.31),Vector3(s*19.11,3.71,-12.71),
		Vector3(s*(wingtip-1.51),1.41,-8.11)],1.71,1.11,edge,FE)
	if rank>=2:
		var sweep:=-31. if path==1 else -12. if path==2 else -24.
		push(Vector3(s*(wingtip-4.31),1.14,-5.11),Vector3(0,s*21,s*sweep))
		var fin:=11. if path==1 else 7. if rank>=3 else 4.
		box(0,fin*.47,-1.4,2.17,fin,6.47,frame,ENAMEL,Vector3(-23,0,0))
		box(0,fin*.55,1.61,1.91,fin*.96,1.14,trim,BR,Vector3(-23,0,0))
		box(0,fin*.91,-1.4-fin*.17,2.24,1.31,5.41,violet,LIT,Vector3(-23,0,0))
		pop()

	for i in 3:
		var p:=Vector3(s*(20.61+1.77*i),4.11-.39*i,-4.61)
		box(p.x,p.y,p.z,1.04,.53,5.71-i*.71,frame,FE,Vector3(0,27*s,0))
	strip([Vector3(s*8.11,5.61,11.91),Vector3(s*15.31,4.41,8.11),
		Vector3(s*23.41,2.61,.91)],1.11,1.07,trim,BR)
	box(s*15.11,5.11,-3.61,11.71,3.31,5.31,edge,ENAMEL,Vector3(0,0,-s*11))
	box(s*15.11,5.61,-.71,9.41,1.17,.71,violet,LIT,Vector3(0,0,-s*11))
	box(s*15.11,6.81,-4.71,7.71,1.11,1.61,trim,BR,Vector3(0,0,-s*11))
	mask(s*20.41,-1.67,-2.11,8.91,5.71,10.11,1.41,frame,FE)
	for j in 3:
		box(s*(18.31+j*2.11),-3.71,1.31,1.41,2.71,3.81,violet,LIT)
		box(s*(18.31+j*2.11),-4.91,1.61,1.11,.71,2.41,violet.lightened(.51),CORE)

func _engine(w:float,h:float,frame:Color,edge:Color,violet:Color) -> void:
	mask(0,0,0,w,h,5.31,h*.22,edge,ENAMEL)
	mask(0,0,2.71,w*.87,h*.81,1.47,h*.19,frame,FE)
	for i in 5:
		box(w*.141*(i-2),0,3.61,w*.083,h*.51,1.11,violet,LIT,Vector3(11,0,0))
		box(w*.141*(i-2),-h*.13,4.11,w*.061,h*.27,.47,violet.lightened(.41),CORE)
	box(0,h*.51,1.11,w*.51,.91,2.11,GOLD,BR)

func _geode(p:Vector3,w:float,h:float,c:Color) -> void:
	push(p,Vector3(0,9,0))
	var glint:=c.lightened(.57)
	box(0,h*.34,0,w,h*.71,w,c.darkened(.41),Finish.CRYSTAL)
	# Alternate cut faces and light the roots from within, leaving a dark
	# side and a sharp ridge even when the cluster is seen in profile.
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		box(0,h*.41,w*.5,w*.97,h*.57,w*.057,c if i%2 else c.darkened(.33),CUT)
		box(0,h*.21,w*.54,w*.83,h*.31,w*.051,c,LIT)
		box(-w*.11,h*.23,w*.57,w*.31,h*.31,w*.041,c.lightened(.21),LIT)
		box(-w*.19,h*.19,w*.61,w*.11,h*.21,w*.031,glint,LIT)
		box(-w*.47,h*.41,w*.51,w*.077,h*.57,w*.087,glint,LIT)
		pop()
	for i in 5:
		var width:=w*(1.-i*.21)
		box(0,h*(.71+i*.067),0,width,h*.071,width,c.lightened(.081*i),CUT)
		box(-width*.47,h*(.71+i*.067),width*.47,w*.11,h*.071,w*.11,glint,LIT)
	pop()

func _skiff(p:Vector3,a:float,frame:Color,violet:Color,trim:Color) -> void:
	push(p,Vector3(9,rad_to_deg(a)+90,0))
	joint(J.DRONE)
	mask(0,0,0,3.61,2.61,7.11,.71,frame,FE)
	box(0,.91,1.61,2.11,1.61,4.41,GREY,ENAMEL)
	for s in SIDES:
		box(s*1.34,.71,-1.47,1.24,1.41,4.17,frame,FE,Vector3(0,-s*17,-s*11))
		box(s*1.84,.91,-3.41,.71,1.11,1.11,violet,CORE)
		box(s*2.81,.71,-2.34,.41,1.11,3.71,trim,BR,Vector3(0,-s*23,0))
	box(0,1.74,2.71,1.41,.47,1.47,trim,BR)
	box(0,0,3.71,1.31,1.41,4.41,violet,LIT)
	for i in 4:
		box(0,0,5.71+i*.81,1.54-.31*i,1.41-.27*i,1.11,CERAMIC,ENAMEL)
	for s in SIDES:
		strip([Vector3(s*1.31,0,1.71),Vector3(s*2.61,.11,-2.41),
			Vector3(s*4.41,.81,-4.41)],1.41,1.31,frame.lightened(.19),ENAMEL,.47)
		box(s*1.71,-.71,.61,.91,1.11,5.61,trim,BR)
		box(s*1.31,0,-4.91,.91,.91,4.11,violet,LIT)
		link(Vector3(s*1.61,.71,.31),Vector3(s*3.61,1.61,-5.31),.87,.81,CERAMIC,FE)
	var trail:Array[Vector3]=[Vector3(0,0,-3.41),Vector3(0,0,-7.11),
		Vector3(1.11,.41,-11.71),Vector3(2.71,1.31,-15.11),Vector3(5.71,2.91,-18.61)]
	strip(trail,.91,.81,violet,LIT,.24)
	pop()

func _rail_walker() -> void:
	var frame:=_choice(PLATE,Color("282338"),Color("252c47"))
	var trim:=_choice(CERAMIC,STRAW,ICE)
	var rails:=_choice(CARMINE,VERMILION_RED,Color("ab1d46"))
	for s in SIDES:
		if rank>=3: _spider_leg(s*90.,frame,trim,rails)
		_spider_leg(s*43.,frame,trim,rails)
		_spider_leg(s*137.,frame,trim,rails)
	joint(J.BODY)
	slab(0,9.31,0,25.41,7.31,25.71,6.41,CARBON,FE)
	slab(0,11.61,0,28.61,4.31,28.61,7.11,frame,FE)
	slab(0,14.14,0,25.41,2.61,25.41,6.11,frame,FE)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,i*30,0))
		box(0,13.71,12.61,6.91,2.91,3.41,frame,FE,Vector3(-21,0,0))
		if i%3==0:
			for s in SIDES: box(s*1.41,14.31,12.41,1.67,2.41,4.47,trim,ENAMEL,Vector3(-21,0,0))
			box(0,9.61,13.71,5.41,2.61,1.31,CARBON,FE)
			box(0,9.61,14.41,3.71,1.11,.67,rails,LIT)
			box(0,9.61,14.81,2.41,.41,.34,BEACON,CORE)
		if i%3==1:
			box(0,7.61,11.41,5.61,1.61,1.91,rails,ENAMEL)
			box(0,7.61,12.61,3.61,.91,.47,VERMILION_RED,LIT)
		pop()
	slab(0,16.41,0,16.71,3.71,16.71,4.11,CARBON,FE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		box(0,16.41,8.11,5.41,2.61,1.41,frame,FE)
		box(0,16.41,8.91,3.61,1.41,.41,rails,LIT)
		pop()
	# Twin white racing stripes run over the mantle and down both cheeks.
	slab(0,20.61,0,23.41,5.11,25.71,4.61,frame,FE)
	slab(0,24.71,0,24.11,7.61,24.11,4.67,CARBON,FE)
	slab(0,28.41,-1.31,21.41,3.71,18.41,4.11,frame,FE)
	for s in SIDES:
		push(Vector3(s*11.47,23.67,-2.41),Vector3(0,s*90,0))
		mask(0,0,0,21.41,10.91,5.71,2.41,frame,FE)
		for k in range(-1,2):
			var colour:=rails if k==0 else trim
			var x:=k*2.91
			box(x,0,2.91,2.71,8.61,.71,colour,ENAMEL)
			box(x,4.81,1.91,2.71,1.41,2.71,colour,ENAMEL,Vector3(21,0,0))
			box(x,5.41,.11,2.71,.81,2.11,colour,ENAMEL)
			box(x,-4.61,1.61,2.71,1.17,3.31,colour,ENAMEL,Vector3(-21,0,0))
		for j in 3:
			box(s*8.17,(j-1)*1.61,2.91,2.67,1.17,.81,rails,ENAMEL)
		box(-s*7.61,0,2.91,2.67,1.67,.81,STRAW,BR)
		pop()
		mask(s*7.41,19.61,9.71,5.67,3.71,4.61,.91,STRAW,BR)
		box(s*7.41,19.61,12.11,2.71,.71,.41,WOOD,FE)
		box(s*7.91,24.41,10.71,4.61,8.11,3.61,PLATE,FE)
		for j in 4:
			box(7.91*s,21.67+j*1.71,12.71,3.47,1.11,.71,GREY,FE)
		mask(s*9.41,23.61,-10.41,6.11,7.91,8.71,1.41,frame,FE)
		box(s*11.61,23.61,-13.11,1.41,3.91,2.11,VERMILION_RED,ENAMEL)
		strip([Vector3(s*7.71,27.41,-8.11),Vector3(s*8.71,31.41,-10.41),
			Vector3(s*9.11,34.71,-13.61)],2.71,1.91,frame,FE,.74)
		link(Vector3(s*8.71,30.41,-10.31),Vector3(s*9.11,35.11,-13.41),2.11,1.31,rails,ENAMEL)
		if rank>=2:
			var mount:=Vector3(s*(11.41+mini(3,rank)*1.14),26.77,-8.31)
			box(mount.x,mount.y,mount.z,8.47,2.44,6.47,frame,FE)
			box(mount.x+s*3.71,mount.y,mount.z,1.71,2.61,4.41,rails,ENAMEL)
			for i in range(mini(rank,3)):
				push(Vector3(s*(12.91+2.61*i),27.41,-6.41-i*1.74),Vector3(-24,0,-21*s))
				var h:=7.71+rank-i*1.64
				box(0,h*.37,0,2.11,h,5.81,frame,FE)
				box(0,h*.47,2.8,1.67,h*.76,1.17,rails,ENAMEL)
				box(0,h*.9,-.21,2.11,1.11,4.24,trim,ENAMEL)
				pop()
			push(Vector3(s*11.11,26.41,5.11),Vector3(0,s*90,0))
			for i in 3:
				box(1.81*(i-1),0,1.91,1.41,5.71,3.31,GREY,FE,Vector3(0,0,11))
				box(1.81*(i-1),1.71,3.71,.71,2.41,.41,VERMILION_RED,LIT)
			pop()
	push(Vector3(0,24.61,-13.11),Vector3(0,180,0))
	mask(0,0,0,15.71,10.71,4.11,2.41,GREY,FE)
	mask(0,0,1.41,13.61,8.61,2.71,1.91,CARBON,FE)
	for i in 4:
		box((i-1.5)*2.71,0,2.91,1.97,7.41,1.91,LIP,FE)
		box((i-1.5)*2.71,0,3.91,1.31,5.41,1.11,rails,ENAMEL)
		box((i-1.5)*2.71,.71,4.51,.61,2.47,.47,VERMILION_RED,LIT)
	pop()
	_sight(frame,trim)
	if path==1:
		for x:float in [-5.71,5.71]: _rail_pair(x,4.41,rails,trim)
	else:
		_rail_pair(0.,6.11 if path==2 else 5.14,rails,trim)

func _spider_leg(turn:float,frame:Color,trim:Color,red:Color) -> void:
	push(Vector3.ZERO,Vector3(0,turn,0))
	var hip:=Vector3(0,9.61,11.31)
	var shoulder:=Vector3(0,14.71,19.41)
	var shin:=Vector3(0,7.31,25.11)
	var foot:=Vector3(0,2.11,26.41)
	joint(J.MECH_STRUT,hip)
	strip([hip,shoulder,shin,foot],6.41,5.67,CARBON,FE,.83)
	mask(0,10.11,12.61,8.11,7.11,5.47,1.67,frame,FE)
	box(0,12.61,13.41,5.71,2.11,3.61,GREY,FE)
	for i in 3: box((i-1)*1.31,13.71,13.41,.87,.51,2.61,CARBON,FE)
	for s in SIDES:
		_knuckle(shoulder+Vector3(s*1.51,0,0),s,2.71,frame)
		box(s*3.41,11.41,16.41,1.41,2.41,6.41,GREY,FE,Vector3(-39,0,0))
		box(s*4.17,11.41,16.71,.71,1.67,2.11,GOLD,BR,Vector3(-41,0,0))
		strip([Vector3(3.11*s,12.31,21.41),Vector3(s*3.11,6.61,25.41),
			Vector3(s*3.11,2.61,26.11)],1.47,2.51,trim,ENAMEL)
	along(shoulder,shin)
	box(0,1.41,0,6.71,3.71,11.11,frame,FE)
	box(0,3.31,-2.91,6.81,1.41,4.41,red,ENAMEL)
	box(0,4.11,-2.91,5.11,.41,.61,MAROON,FE)
	box(0,4.19,-3.81,5.87,.37,.47,Color("fe654f"),LIT)
	for s in SIDES: box(1.71*s,2.41,-5.61,2.61,1.67,4.71,trim,ENAMEL,Vector3(-14,0,0))
	box(0,3.31,2.41,5.41,.81,4.41,GREY,FE)
	for t in SIDES: box(1.71*t,3.81,3.71,.91,.41,.91,PLATE,FE)
	pop()
	mask(0,4.11,26.61,6.41,6.61,4.41,1.41,frame,FE)
	box(0,4.31,28.91,2.11,4.71,1.11,red,LIT)
	box(0,4.31,29.47,.86,3.71,.61,Color("ff8876"),CORE)
	for side in SIDES:
		box(2.16*side,4.38,28.94,1.04,4.13,.84,trim,ENAMEL)
		box(2.16*side,6.43,28.94,1.15,.56,.891,GREY,FE)
	slab(0,1.11,26.61,7.41,2.21,7.71,1.71,PLATE,FE)
	box(0,1.11,30.31,4.67,1.91,.61,GREY,FE)
	pop()

func _sight(frame:Color,trim:Color) -> void:
	slab(0,30.31,-.71,13.41,3.11,12.41,2.71,frame,FE)
	for s in SIDES:
		box(s*1.91,31.71,1.91,2.47,.91,7.11,trim,ENAMEL)
		box(s*1.91,30.31,5.41,2.47,2.41,.91,trim,ENAMEL)
	box(0,32.41,-1.71,6.41,2.41,6.71,CARMINE,ENAMEL)
	box(0,34.31,-1.71,3.71,3.91,4.11,CARBON,FE)
	push(Vector3(0,36.71,-1.71))
	joint(J.AIM_UNIT)
	mask(0,0,-1.41,4.47,4.71,12.31,1.11,frame,FE)
	mask(0,0,4.11,6.11,6.41,6.71,1.41,GREY,FE)
	_sensor(Vector3(0,0,7.61),2.47,CARMINE)
	box(0,3.21,4.11,2.61,.67,4.71,trim,ENAMEL)
	for k in SIDES:
		box(k*3.11,0,3.61,.81,3.11,5.71,frame,FE)
		box(k*3.61,0,3.61,.47,1.61,.71,BEACON,LIT)
	box(0,0,-6.41,6.41,4.11,3.71,frame,FE)
	_aerial(Vector3(-1.31,1.41,-6.11),7.47,CARMINE)
	if rank>=3:
		for s in SIDES:
			mask(s*3.91,-.31,1.41,3.47,3.71,7.61,.91,SLATE,FE)
			_sensor(Vector3(s*3.91,-.31,5.41),1.61,VERMILION_RED)
	pop()

func _rail_pair(x:float,r:float,red:Color,trim:Color) -> void:
	push(Vector3(x,24.47,10.31))
	joint(J.RAIL_CLUSTER)
	var d:=24.71+rank*1.61
	mask(0,0,0,r*2.41,r*2.34,7.41,r*.57,PLATE,FE)
	ring(0,0,1.61,r*1.11,r*.37,2.91,red,ENAMEL,8)
	ring(0,0,4.11,r*.84,r*.34,3.41,CARBON,FE,8)
	mask(0,0,5.71,r*1.44,r*1.41,2.61,r*.31,PLATE,FE)
	_sensor(Vector3(0,0,7.11),r*.47,VERMILION_RED)
	box(0,0,(d+6.)*.5,.81,.81,d-4.11,Color("fa1031"),CORE)
	box(0,0,(d+6.)*.5,.37,.37,d-3.91,Color("ffc9c7"),CORE)
	for i in range(2+mini(rank,3)):
		ring(0,0,10.11+i*3.51,1.28+.17*i,.41,.74,VERMILION_RED,LIT,6)
	tip(Vector3(0,0,d+.11))
	joint(J.RAIL_FIELD)
	for s in SIDES:
		var y:float=s*r*1.01
		box(0,y,d*.54,r*1.11,2.21,d,PLATE,FE)
		for t in SIDES:
			for i in range(mini(4,1+rank)):
				var z:=11.41+i*3.73
				box(t*r*.69,y,z,1.11,3.11,2.71,red,ENAMEL,Vector3(s*17,0,0))
				box(t*(r*.69+.67),y,z,.39,1.11,1.43,VERMILION_RED,LIT)
		box(0,y+s*1.41,d*.57,r*.91,1.41,d-.61,red,ENAMEL)
		for t in SIDES:
			box(r*.61*t,y,d*.61,.81,1.61,d*.81,LIP,FE)
			box(r*.61*t,y,7.91,1.21,4.31,4.31,trim,FE,Vector3(s*14,0,0))
		box(0,y,d+1.11,r*1.24,3.11,3.41,red,ENAMEL,Vector3(-s*31,0,0))
		for i in 8:
			box(0,y-s*1.47,8.41+i*2.41,r*.91,1.31,1.41,MAROON,FE)
			box(0,y-s*1.97,8.41+i*2.41,r*.77,.71,.91,VERMILION_RED,LIT)
			box(0,y+s*2.11,8.41+i*2.41,r*.74,.41,1.71,red,ENAMEL)
		box(0,y+s*1.11,7.91,r*1.44,2.41,4.71,trim,FE,Vector3(s*11,0,0))
		box(0,y+s*2.31,7.91,1.41,.71,1.91,GREY,FE)
		if path==2:
			box(0,y+s*2.61,d*.71,4.41,2.41,d*.71,trim,BR)
			for i in 5: box(0,y+s*4.11,11.11+i*3.11,4.71,1.31,1.47,red,ENAMEL)
	pop()

func _howitzer() -> void:
	var green:=_choice(FOLIAGE,Color("59631e"),Color("3c7047"))
	var coat:=_choice(CLOVER,Color("ad903a"),Color("82ab46"))
	var trim:=_choice(CITRUS,ORANGE,Color("e9b849"))
	for s in SIDES:
		_stabilizer(s*41.,green,coat,trim)
		_stabilizer(s*139.,green,coat,trim)
	joint(J.BODY)
	slab(0,10.31,0,23.71,5.17,26.31,5.41,PLATE,FE)
	slab(0,13.41,0,25.11,4.71,27.61,5.71,CARBON,FE)
	slab(0,16.41,0,22.61,3.71,25.41,4.71,green,ENAMEL)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90*i,0))
		box(0,11.61,12.41,14.11,4.31,2.31,green,ENAMEL)
		box(0,10.61,13.61,6.41,3.41,1.71,CARBON,FE)
		for j in 3: box((j-1)*1.71,10.61,14.41,1.11,2.71,.91,GREY,FE)
		for s in SIDES:
			box(s*5.71,12.11,13.31,3.61,4.41,2.61,green,FE)
			_bolt_head(Vector3(s*5.71,12.11,14.71),1.17,trim)
		pop()
	# A separate, sprung mantlet transfers the recoil to the chassis.
	slab(0,18.71,-.61,23.11,4.61,25.61,4.41,PLATE,FE)
	slab(0,23.91,-4.61,21.71,11.61,21.41,4.41,LODEN,ENAMEL)
	slab(0,28.61,-4.61,19.41,6.41,18.71,4.11,green,ENAMEL)
	slab(0,31.71,-5.11,17.67,2.11,15.61,3.71,trim,BR)
	slab(0,32.91,-5.11,15.11,2.61,13.61,3.11,green,ENAMEL)
	slab(0,34.31,-5.61,11.41,1.71,10.11,2.41,coat,ENAMEL)
	box(0,35.31,-5.41,8.41,1.11,6.41,PLATE,FE)
	box(0,35.91,-5.41,6.71,.71,4.61,green,ENAMEL)
	for k in SIDES:
		box(k*8.61,31.61,-5.71,1.14,1.61,9.61,LODEN,FE)
		box(k*7.31,32.47,-5.71,.71,.74,6.31,trim,BR)
	_cabinet(Vector3(0,19.11,12.11),10.11,5.71,4.11,green,BEACON)
	push(Vector3(0,23.71,-15.11),Vector3(0,180,0))
	_cabinet(Vector3.ZERO,11.71,10.11,4.71,PLATE,BEACON)
	for s in SIDES:
		box(7.71*s,1.11,0,4.41,9.11,3.71,green,ENAMEL)
		box(7.71*s,-.71,2.41,2.71,2.67,1.91,CARBON,FE)
		box(7.71*s,-.71,3.41,1.91,1.67,.61,BEACON,LIT)
	pop()
	for s in SIDES:
		joint(J.BODY)
		# The ram is framed by a split mantlet. The top armour opens over
		# the ammunition racks while the barrel has room to pitch.
		push(Vector3(s*10.67,26.41,7.41),Vector3(-24,0,-s*7))
		box(0,0,0,3.97,9.31,7.41,green,ENAMEL)
		box(0,.71,3.71,3.31,5.91,1.11,LODEN,FE)
		for i in 3:
			box(0,2.61-i*1.71,4.4,2.41,.91,.61,trim if i==0 else coat,BR)
		pop()
		if rank>=2:
			push(Vector3(s*14.11,31.81,-6.41),Vector3(0,0,17*s if rank==2 else 41*s))
			box(s*2.61,0,0,8.31,2.61,17.71,LODEN,FE)
			for i in 3:
				box(s*2.81,1.31,5.41*(i-1),7.71,1.47,4.91,coat,ENAMEL)
				box(s*5.41,2.11,5.41*(i-1),.97,.47,4.31,trim,BR)
			pop()
		_shell_case(s,green,coat,trim)
		mask(s*8.41,19.67,9.71,6.71,5.47,5.31,1.41,green,ENAMEL)
		box(s*10.41,18.41,7.61,3.61,4.41,5.67,trim,BR)
		box(s*12.41,18.41,7.61,.67,2.41,3.41,LODEN,ENAMEL)
		box(s*12.71,18.71,7.61,.71,1.47,2.31,trim,BR)
		strip([Vector3(s*7.61,21.41,3.11),Vector3(s*7.61,30.71,5.41),
			Vector3(s*7.61,33.41,11.71)],3.41,3.61,PLATE,FE)
		_knuckle(Vector3(s*7.61,30.41,6.71),s,2.61,green)
		push(Vector3(s*7.41,20.71,13.41),Vector3(-21,0,0))
		joint(J.CHARGE_RAM)
		mask(0,0,0,5.11,3.61,4.61,1.11,PLATE,FE)
		box(0,6.61,0,2.41,12.71,2.41,CHROME,FE)
		for z:float in [2.11,6.11,9.41,12.61]:
			box(0,z,0,3.41,1.11,3.41,GREY,FE)
		box(0,3.91,0,3.14,4.61,3.11,ORANGE,BR)
		box(0,13.61,0,4.31,2.61,4.41,trim,BR)
		_bolt_head(Vector3(.0,13.61,2.31),1.11,GREY)
		pop()
	joint(J.BODY)
	_aerial(Vector3(-9.61,29.71,-11.11),8.41+rank,BEACON)
	if rank>=2:
		_aerial(Vector3(9.61,29.71,-11.11),6.41,BEACON)
		for s in SIDES:
			box(s*7.41,33.41,-9.11,3.91,3.41,6.71,coat,ENAMEL)
			box(s*7.41,35.11,-9.11,1.81,.67,4.61,LODEN,FE)
	if rank>=3:
		push(Vector3(0,36.61,-5.41))
		joint(J.AIM_UNIT)
		mask(0,.71,0,10.41,4.71,6.71,1.41,green,ENAMEL)
		_sensor(Vector3(0,.71,3.41),1.91,BEACON)
		for s in SIDES: box(s*3.11,.61,3.41,1.31,1.47,1.21,trim,BR)
		pop()
	if path==2:
		for x:float in [-4.67,4.67]: _gun_tube(x,3.47,green,coat,trim)
	else:
		_gun_tube(0,6.41 if path==1 else 5.14,green,coat,trim)

func _shell_case(s:float,green:Color,coat:Color,trim:Color) -> void:
	push(Vector3(11.31*s,24.41,-5.91),Vector3(0,90*s,0))
	mask(0,0,0,17.11,13.71,6.11,3.11,green,ENAMEL)
	mask(0,0,2.41,15.41,11.71,3.71,2.41,LODEN,ENAMEL)
	box(0,0,4.11,13.71,9.71,1.41,PLATE,FE)
	box(0,5.41,4.41,14.71,1.61,2.41,coat,ENAMEL)
	for i in 3:
		box((i-1)*3.67,5.47,4.61,2.71,1.91,2.61,green,ENAMEL)
		box((i-1)*3.67,5.47,6.11,.81,.81,.47,LODEN,FE)
	box(0,-5.41,4.41,14.71,1.67,3.71,green,ENAMEL)
	for k in SIDES:
		box(7.41*k,0,3.91,1.67,10.41,1.91,green,ENAMEL)
		_bolt_head(Vector3(7.41*k,3.91,5.11),1.17,PLATE)
	var n:=2 if rank==1 else 3
	for i in n:
		push(Vector3(4.11*(i-(n-1)*.5),0,5.41))
		for j in 4:
			var w:float=[3.67,3.41,3.71,3.11][j]
			var h:float=[2.11,4.11,1.11,1.17][j]
			var y:float=[-3.41,-.47,1.91,2.91][j]
			slab(0,y,0,w,h,w,w*.24,PLATE if j%2==0 else trim,FE if j%2==0 else BR)
		slab(0,3.71,0,2.17,.91,2.11,.47,trim,BR)
		box(0,4.41,0,1.31,.61,1.31,GREY,FE)
		box(-.71,-.47,1.71,.41,3.71,.31,HONEY,BR)
		_bolt_head(Vector3(0,-3.41,1.91),.71,GREY)
		pop()
	pop()

func _stabilizer(turn:float,green:Color,coat:Color,trim:Color) -> void:
	push(Vector3.ZERO,Vector3(0,turn,0))
	var hip:=Vector3(0,13.31,11.11)
	var knee:=Vector3(0,16.11,18.71)
	var ankle:=Vector3(0,4.71,25.11)
	joint(J.MECH_STRUT,hip)
	strip([hip,knee,ankle],6.71,6.11,PLATE,FE,.74)
	for s in SIDES:
		_knuckle(knee+Vector3(s*2.41,0,0),s,2.11,trim)
		var top:=knee+Vector3(3.61*s,0,0)
		var toe:=ankle+Vector3(3.61*s,0,0)
		along(top,toe)
		var d:=top.distance_to(toe)
		box(0,0,0,2.67,2.41,d,CHROME,FE)
		box(0,0,-d*.31,3.47,3.41,d*.31,trim,BR)
		box(0,0,-d*.11,3.41,3.41,1.31,PLATE,FE)
		box(0,0,d*.24,3.11,3.11,.81,GREY,FE)
		box(s*1.17,1.11,d*.11,.61,.61,d*.41,CERAMIC,FE)
		box(0,0,d*.34,3.11,3.11,1.71,GREY,FE)
		pop()
	push(knee,Vector3(37,0,0))
	box(0,1.41,0,7.41,3.41,8.11,green,ENAMEL)
	box(0,2.67,0,6.81,2.41,7.67,coat,ENAMEL)
	box(0,3.91,.41,3.71,.67,3.41,LODEN,FE)
	box(0,4.31,.41,2.11,.41,1.91,green,ENAMEL)
	pop()
	slab(0,1.31,24.11,11.41,2.61,11.41,1.41,PLATE,FE)
	box(0,3.41,23.71,10.61,2.91,6.71,green,ENAMEL)
	for s in SIDES:
		box(4.41*s,2.41,23.41,2.11,3.71,5.11,PLATE,FE)
		box(5.61*s,3.41,23.61,1.11,1.31,1.41,trim,BR)
		box(3.71*s,5.67,25.91,2.61,2.11,3.41,trim,BR)
	push(Vector3(0,4.11,28.11),Vector3(-29,0,0))
	for s in SIDES:
		box(4.71*s,0,0,1.61,6.71,2.67,trim,BR)
		box(4.71*s,-.41,-2.11,1.41,1.41,3.71,PLATE,FE)
	box(0,2.71,0,10.41,1.61,2.61,trim,BR)
	box(0,0,0,8.11,4.91,1.41,GREY,FE)
	for i in 3: box((i-1)*2.81,-.47,.81,2.61,4.67,1.31,LIP,FE)
	pop()
	for i in 3: box((i-1)*3.31,.91,30.61,3.11,1.41,4.11,LIP,FE,Vector3(7,0,0))
	pop()

func _gun_tube(x:float,r:float,green:Color,coat:Color,trim:Color) -> void:
	push(Vector3(x,27.11,4.91),Vector3(-34,0,0))
	joint(J.HOWITZER_TUBE)
	var d:=20.11+rank*1.31
	mask(0,0,1.71,r*2.41,r*2.41,10.41,r*.61,PLATE,FE)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,i*30))
		box(0,r*.71,d*.51,r*.47,r*.37,d,PLATE,FE)
		box(0,r*.91,d*.31,r*.57,r*.34,d*.57,green,ENAMEL)
		box(0,r*.97,d*.21,r*.54,r*.21,d*.47,coat if i%2 else green,ENAMEL)
		if path==1:
			box(0,r*1.11,d*.47,r*.47,r*.27,d*.71,LODEN,ENAMEL)
			box(0,r*1.24,d*.47,r*.21,.67,d*.54,trim,BR)
		pop()
	ring(0,0,d*.47,r,.47*r,3.71,coat,ENAMEL,12)
	ring(0,0,d*.77,r*.81,.34*r,d*.47,PLATE,FE,12)
	ring(0,0,d,r*.87,.27*r,2.81,LODEN,ENAMEL,12)
	mask(0,0,d-.41,1.57*r,1.57*r,1.41,r*.31,CARBON,FE)
	# Two broad brass bands wrap a hollow, nearly cylindrical muzzle.
	# The dark insert sits behind its lip so the bore reads from the side.
	joint(J.CHARGE_RAM)
	ring(0,0,d+2.67,r*.73,r*.31,2.67,trim,BR,12)
	ring(0,0,d+5.57,r*.71,r*.31,3.21,PLATE,FE,12)
	ring(0,0,d+8.51,r*.67,r*.27,2.81,trim,BR,12)
	ring(0,0,d+9.97,r*.67,r*.24,.37,trim.lightened(.23),BR,12)
	ring(0,0,d+8.21,r*.54,r*.077,3.41,CARBON,FE,12)
	mask(0,0,d+6.41,r*1.23,r*1.23,.61,r*.24,Color("080914"))
	tip(Vector3(0,0,d+10.18))
	pop()
