extends "res://units/wonder_rig.gd"
## Counterweighted machinery of the red canyon. The drill turns inside
## its fixed saddle, while only the upper assembly follows the gunner.
const PETROL := Color("13666a")
const IRON := Color("414059")
const PATINA := Color("3ba6a0")
const ZINC := Color("acbad0")
const COPPER_RED := Color("cb5121")
const WARNING := Color("ffbd16")
const SMOKE := Color("252638")
const TEAL := Color("0ed4cf")

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt": _auger()
		"mortar": _hammer()
		"frost": _crusher()
		"arc": _crane()
		"sun": _smelter()
		"bloom": _still()

func _warning(at: Vector3, w: float, h: float) -> void:
	push(at)
	box(0,0,0,w,h,.86,SMOKE,FE)
	for i in 3:
		box((i-1)*w*.29,0,.53,w*.173,h*.97,.47,WARNING,ENAMEL,Vector3(0,0,23))
	pop()

func _strut(a: Vector3, b: Vector3, r: float, tint: Color) -> void:
	along(a,b)
	var d := a.distance_to(b)
	box(0,0,0,r*1.41,r*1.41,d,ZINC,FE)
	mask(0,0,-.15*d,2*r,2*r,.62*d,r*.46,tint,ENAMEL)
	for s in SIDES: mask(0,0,s*.34*d,r*2.17,r*2.17,1.56,r*.48,SMOKE,FE)
	pop()

func _hinge(x: float, y: float, z: float, r: float, rim: Color) -> void:
	push(Vector3(x,y,z),Vector3(0,signf(x)*90,0))
	mask(0,0,0,r*2.24,r*2.24,2.74,.67*r,SMOKE,FE)
	ring(0,0,1.61,r*.77,r*.45,1.74,rim,BR)
	_stud(0,0,2.71,r*1.11,ZINC)
	pop()

# Open axles have a dark recess behind the spokes, pins on the rim and a
# stepped brass hub. Only the wheel moves, not the yoke that supports it.
func _wheel(at: Vector3, radius: float, tint: Color, side: float, spinning := false) -> void:
	push(at, Vector3(0, side*90., 0))
	joint(J.FOUNDRY_WHEEL if spinning else J.BODY)
	var r := radius
	ring(0,0,0,r,.22*r,.51*r,SMOKE,FE,12)
	ring(0,0,r*.24,r*.94,.13*r,.13*r,tint,BR,12)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45.))
		box(0,r*.57,0,r*.21,r*.79,.24*r,tint,ENAMEL)
		if radius>4.:
			box(0,r*.79,.12*r,r*.15,r*.26,.08*r,BUTTER,BR)
			box(0,r*1.06,0,r*.29,r*.29,r*.37,STEEL,FE)
		pop()
	mask(0,0,0,.88*r,.88*r,.71*r,r*.2,IRON,FE)
	_stud(0,0,.39*r,.47*r)
	pop()
	joint(J.BODY)

func _hose(points: Array[Vector3], r: float, tint: Color) -> void:
	for i in range(1,points.size()):
		var a := points[i-1]
		var b := points[i]
		along(a,b)
		var length := a.distance_to(b)
		mask(0,0,0,2.*r,2.*r,length+r,.42*r,tint,BR)
		if length>3.3:
			for s in SIDES:
				mask(0,0,s*(length*.5-.6),r*2.56,r*2.56,.94,r*.56,GOLD,BR)
		pop()

func _radiator(at: Vector3, turn: float, enamel: Color, light: Color) -> void:
	push(at,Vector3(0,turn,0))
	mask(0,0,0,9.,5.,2.1,1.,enamel,ENAMEL)
	mask(0,0,1.15,8.,4.,.81,.7,SOOT,FE)
	for i in 4:
		box(i*1.67-2.5,0,1.63,.98,2.64,.23,light,LIT)
		box(i*1.67-2.5,1.48,1.73,1.27,.36,.35,ZINC,FE)
	pop()

func _dial(at: Vector3, turn := 0.) -> void:
	push(at,Vector3(0,turn,0))
	mask(0,0,0,6.7,6.7,2.81,1.47,SMOKE,FE)
	ring(0,0,1.43,3.24,.91,1.27,GOLD,BR,12)
	mask(0,0,1.49,5.78,5.78,.87,1.4,IVORY,GLAZE)
	for i in 7:
		push(Vector3.ZERO,Vector3(0,0,32.*(i-3)))
		box(0,2.27,2.02,.32,.67,.27,RUBY if i<2 else SMOKE)
		pop()
	joint(J.MANOMETER)
	box(.36,.86,2.28,.47,3.41,.31,VERMILION,ENAMEL,Vector3(0,0,-24))
	box(0,0,2.44,1.,1.,.44,SOOT,FE)
	pop()
	joint(J.BODY)

func _auger() -> void:
	var armor := _choice(WARNING,Color("f24e14"),NIGHT)
	var glow := _choice(TEAL,LEMON,Color("55bcff"))
	# Twin continuous caterpillar treads. The toothed drive and the two
	# idlers remain visible from the side between the tread pads.
	joint(J.BASE)
	slab(0,5.8,0,20.,5.,20.,4.,IRON,FE)
	for s in SIDES:
		var x: float = s*10.7
		box(x,4.61,0,7.32,7.91,21.,SMOKE,FE)
		for i in range(-5,6):
			for h in [.88,8.33]:
				box(x,h,i*2.26,8.24,1.38,1.98,EDGE if i%2 else SLATE,FE)
		for u in SIDES:
			for i in 5:
				var a := float(i-2)*.56
				box(x,4.6+sin(a)*3.8,(10.84+cos(a)*3.8)*u,8.24,1.84,1.64,SLATE,FE,Vector3(-u*rad_to_deg(a),0,0))
			push(Vector3(14.31*s,4.59,u*8.52),Vector3(0,90*s,0))
			mask(0,0,0,6.39,6.39,1.43,1.47,IRON,FE)
			ring(0,0,.81,2.44,.81,.94,armor,ENAMEL)
			_stud(0,0,1.36,2.41)
			pop()
		for i in 3:
			push(Vector3(s*14.38,4.28,(i-1)*4.91),Vector3(0,90*s,0))
			mask(0,0,0,4.43,4.43,1.31,1.,STEEL,FE)
			_stud(0,0,.96,1.9,IRON)
			pop()
	_scoop(armor)
	joint(J.BODY)
	var y := 20.2 + rank*.86
	slab(0,10.52,0,23.,4.36,21.,4.,SMOKE,FE)
	slab(0,12.64,-1.,21.,1.74,20.,3.,armor,ENAMEL)
	mask(0,y,-6.,18.,15.7,13.81,3.74,PETROL,ENAMEL)
	mask(0,y,-11.,19.1,17.,3.,4.,armor,ENAMEL)
	_radiator(Vector3(0,y,-13.),180,IRON,glow)
	push(Vector3(0,y,-13.),Vector3(0,180,0))
	_warning(Vector3(0,-5.41,0),9.35,2.33)
	for s in SIDES:
		box(s*6.47,0.,.43,2.16,12.11,1.93,SMOKE,FE)
		box(s*6.47,1.,1.46,1.21,6.16,.84,COPPER,BR)
		box(s*6.47,3.51,1.96,1.43,1.21,.74,glow,LIT)
		for n in [-4.68,5.32]: _stud(s*6.47,n,1.53,1.21,ZINC)
	pop()
	for s in SIDES:
		var x: float = s*10.55
		_strut(Vector3(x,10.,10.1),Vector3(x*1.12,y+1.,-1.),2.21,armor)
		# Extend a second pair of hydraulic jacks above the crawler.
		var collar:=Vector3(s*10.3,y+3.,-.64)
		var ram:=Vector3(s*(13.1+rank),11.2,8.14)
		_strut(ram,collar,1.37+.24*rank,STEEL)
		box(ram.x,ram.y,ram.z,4.11,5.31,5.71,armor,ENAMEL)
		box(ram.x,ram.y,ram.z+2.94,2.61,2.87,.61,SMOKE,FE)
		if rank>=2:
			_hose([collar,Vector3(s*12.,y+9.,.31),Vector3(s*12.,y+9.,-8.71),
				Vector3(s*10.,y+3.,-10.)],1.37,armor)
		if rank>=3:
			for j in 3:
				box(s*(11.7+j),y+5.,-5.71,1.17,6.71,9.11,IRON,FE,Vector3(0,0,-s*19))
				box(s*(12.7+j),y+8.41,-5.71,1.04,.94,9.11,glow,LIT)
		_hinge(x*1.08,y,0.,3.78,armor)
		box(x,y,-7.4,4.11,8.,9.,IRON,FE)
		_radiator(Vector3(12.24*s,y,-7.4),90.*s,armor,glow)
		_hose([Vector3(s*10.,y+3.,-10.),Vector3(s*10.,y+8.,-10.),Vector3(s*6.,y+10.,-10.),Vector3(s*6.,y+10.,-4.),Vector3(s*6.,y+5.,-3.)],1.03,COPPER_RED)
		if rank>=2:
			box(s*9.,y+6.,-6.,4.,5.11,6.,armor,ENAMEL)
			for i in 3:
				box(s*9.,y+8.67,-8.+2.*i,3.3,.53,1.,SMOKE,FE)
		if rank>=3:
			_strut(Vector3(s*7.,y+6.,-8.),Vector3(s*7.,y+14.,-10.),1.8,SMOKE)
			box(s*7.,y+14.,-10.,2.73,2.73,2.73,glow,LIT)
	# The cartridge is visible between two open hoop bearings.
	for i in 2:
		var z := -.5+5.3*i
		ring(0,y,z,9.5,2.,2.44,SMOKE,FE,16)
		ring(0,y,z+.46,9.9,1.96,1.37,armor,ENAMEL,16)
	for i in 12:
		push(Vector3(0,y,2.),Vector3(0,0,i*30))
		box(0,7.39,0,3.46,2.,6.74,glow,LIT)
		box(0,8.64,0,1.27,1.77,6.72,STEEL,FE)
		if i%3==0:
			box(0,10.24,0,3.31,2.,7.,armor,ENAMEL)
			box(0,11.29,0,1.58,.42,1.8,BUTTER,BR)
		pop()
	for x in ([-5.16,5.16] if path==1 else [0.]):
		push(Vector3(x,y,5.))
		joint(J.AUGER)
		var r := 4.38 if path==1 else 7.95 if path==2 else 6.97
		mask(0,0,.91,r*1.91,r*1.91,3.51,r*.49,IRON,FE)
		ring(0,0,2.63,r*.85,r*.24,1.87,GILT,BR,12)
		var n := 7+rank
		var pitch := 2.11 if path!=1 else 1.93
		for i in n:
			var radius := r*(1.-.88*i/n)
			push(Vector3(0,0,3.43+pitch*i),Vector3(0,0,28.*i))
			mask(0,0,0,1.68*radius,1.68*radius,pitch+.19,.41*radius,IRON if i%2 else STEEL,FE)
			ring(0,0,.46,radius*.83,.26*radius,1.17,ZINC if i%2 else CHROME,FE)
			for side in SIDES:
				box(radius*.87*side,0,0,.47*radius,.86*radius,2.41,PEARL if path!=2 else glow,FE if path!=2 else CUT,Vector3(24,0,0))
				box(radius*.85*side,0,1.31,.33*radius,.73*radius,.66,GOLD if i%3==1 else ZINC,BR)
			pop()
		box(0,0,4.1+pitch*n,1.67,1.67,3.11,glow,LIT,Vector3(0,0,45))
		tip(Vector3(0,0,5.7+pitch*n))
		pop()

func _scoop(tint: Color) -> void:
	push(Vector3(0,6.,12.),Vector3(-17,0,0))
	mask(0,0,0,15.,6.4,3.,1.37,tint,ENAMEL)
	for i in 5:
		box((i-2)*2.9,-1.,1.81,2.44,5.,1.33,IRON,FE)
		box((i-2)*2.9,-3.,2.4,2.28,1.42,1.74,ZINC,FE)
	_warning(Vector3(0,1.64,2.),10.,1.87)
	pop()

# The smith drops the hammer into a brass die. The glowing projectile
# launches from the die while the hammer recoils.
func _hammer() -> void:
	var paint := _choice(Color("cf351c"),Color("b32914"),NIGHT)
	var core := _choice(FIRE,Color("ff380b"),COOL)
	joint(J.BASE)
	for s in SIDES:
		for i in 4:
			box(s*8.,2.,-11.+7.35*i,11.56,3.4,6.78,SLATE if i%2 else IRON,FE)
		box(s*11.,4.29,0,2.74,1.14,26.,STEEL,FE)
		slab(s*10.,4.,-9.,7.41,5.,10.,1.81,paint,ENAMEL)
		for z in [-11.,-6.,-1.,5.,10.]:
			box(s*11.,5.,z,1.13,.72,1.14,GOLD,BR)
	slab(0,4.,0,19.,5.,28.,3.,SMOKE,FE)
	joint(J.BODY)
	# Furnace and the anvil's forked beak.
	mask(0,10.,-8.,19.,12.,12.,2.54,IRON,FE)
	_radiator(Vector3(0,11.,-14.),180,STEEL,core)
	for s in SIDES:
		_radiator(Vector3(s*9.5,10.,-8.),90*s,SMOKE,core)
		box(s*7.41,8.,10.1,3.,6.,9.,paint,ENAMEL,Vector3(0,0,-14*s))
	_warning(Vector3(0,7.1,14.15),12.,1.84)
	slab(0,7.,10.,14.,3.,8.61,1.76,STEEL,FE)
	slab(0,9.22,10.,8.,4.,7.,1.7,IRON,FE)
	slab(0,11.6,10.,12.61,2.79,10.41,1.73,ZINC,FE)
	box(0,13.37,10.,7.21,1.31,6.3,core,LIT)
	box(0,14.16,10.,4.73,.41,4.96,LEMON,CORE)
	tip(Vector3(0,14.36,10.))
	# The through-shaft and the upper mounting boss sit behind both wheels.
	box(0,23.,-7.,20.,3.11,3.11,ZINC,FE)
	for side in SIDES:
		box(side*5.1,22.,-10.,2.21,13.47,1.62,paint,ENAMEL,Vector3(19.,0,0))
		box(side*4.9,17.04,-11.86,2.51,2.46,1.69,COPPER,BR)
	slab(0,17.47,-10.26,7.,3.71,5.51,1.51,SMOKE,FE)
	for i in 3: box(0,16.62+i,-13.11,4.83,.61,.47,core,LIT)
	# Bifurcated frame and an exposed, wound compression spring.
	for s in SIDES:
		_strut(Vector3(s*7.,9.,-11.5),Vector3(s*6.,27.,-6.),3.12,paint)
		_strut(Vector3(s*7.,7.,3.),Vector3(s*6.,27.,-6.),2.57,IRON)
		_wheel(Vector3(s*8.64,23.,-7.),7.31 if rank==1 else 8.41 if rank==2 else 9.71,paint,s,true)
		_wheel(Vector3(s*10.56,15.,1.),4.18,GOLD,s,true)
		_hinge(s*11.58,23.,-7.,2.24,GILT)
		if rank>=2:
			_hose([Vector3(s*9.,8.,4.),Vector3(s*12.57,11.,5.),Vector3(s*12.57,16.,4.),Vector3(s*10.6,17.,2.)],.84,COPPER)
		if path==1:
			_chimney(Vector3(s*6.,14.,-12.02),24.,3.,core)
		elif path==2:
			push(Vector3(s*11.4,16.,4.),Vector3(-22.,0,0))
			joint(J.PUMP_ROD)
			slab(0,8.,0,5.91,19.,6.,1.48,paint,ENAMEL)
			for i in 7: slab(0,5.+1.8*i,0,6.17,1.,6.33,1.48,core if i%2 else ZINC,LIT if i%2 else FE)
			_gem(Vector3(0,18.,0),3.21,core)
			pop()
	push(Vector3(0,7.,.44),Vector3(15,0,0))
	joint(J.PUMP_ROD)
	slab(0,7.,0,4.2,14.,4.2,1.,SMOKE,FE)
	slab(0,17.,0,3.,13.,3.,.7,ZINC,FE)
	for i in 7: slab(0,i*2.1,0,7.17,1.33,7.17,1.82,GILT if i%2 else COPPER,BR)
	pop()
	joint(J.TRIP_HAMMER,Vector3(0,27.,-6.))
	push(Vector3(0,27.,-6.))
	link(Vector3(0,0,0),Vector3(0,7.,17.),7.87,6.8,SMOKE,FE)
	for s in SIDES:
		link(Vector3(s*3.83,0,0),Vector3(s*3.83,7.,17.),2.71,5.4,paint,ENAMEL)
		link(Vector3(s*5.31,0,0),Vector3(s*5.31,7.,17.),.71,.97,GILT,BR)
		_hinge(s*5.06,0,0,4.4,GOLD)
		link(Vector3(s*4.71,3.91,.71),Vector3(s*4.71,10.74,16.),1.61,2.41,paint,ENAMEL)
		if rank>=2:
			_strut(Vector3(s*4.71,4.,-4.),Vector3(s*4.71,10.61,14.11),1.41,GOLD)
		_hinge(s*5.94,6.4,15.,3.27,GOLD)
	push(Vector3(0,5.,17.),Vector3(14.,0,0))
	slab(0,0,0,11.47,14.,9.,1.81,IRON,FE)
	for s in SIDES:
		box(s*5.74,.24,-.41,.71,8.81,4.81,SMOKE,FE)
		for j in 3: box(s*6.21,2.33-j*2.12,-.33,.41,1.19,4.18,core,LIT)
	for s in SIDES:
		slab(0,s*4.42,0,14.,3.,11.,1.82,paint,ENAMEL)
		slab(0,s*7.17,0,12.43,2.47,10.,1.92,GOLD if s<0 else STEEL,BR)
		for x in SIDES:
			box(x*4.63,0,4.71,1.67,10.,1.1,GILT,BR)
			_stud(x*4.63,s*4.42,5.72,1.51,ZINC)
	for s in SIDES:
		box(s*4.61,8.71,0,2.11,1.41,8.41,paint,ENAMEL)
		if rank>=2:
			slab(s*4.61,9.91,0,3.71,1.41,7.41,.87,IRON,FE)
			box(s*4.61,10.71,0,1.71,.47,5.31,core,LIT)
		if rank>=3:
			_hinge(s*8.11,4.1,0.,2.61,GOLD)
			if path==0 and s>0.:
				for j in 3:
					box(0,8.71+j*1.71,0,5.31-j,2.21,6.71-j,paint,ENAMEL)
	_warning(Vector3(0,0,4.6),8.,4.32)
	if rank>=3:
		for s in SIDES:
			box(7.*s,0,0,2.2,12.2,6.39,paint,ENAMEL)
			for i in 3:
				box(7.93*s,i*2.8-2.8,0,.92,1.4,5.21,core,LIT)
	if path==1:
		for i in 3: _flame(Vector3(3.4*(i-1),8.29,0),2.,7.-absf(i-1)*3.,core)
	pop()
	pop()

func _flame(at: Vector3, r: float, h: float, tint: Color) -> void:
	push(at)
	joint(J.BRAZIER)
	box(0,.28*h,0,r*1.75,h*.56,r*1.58,tint,LIT)
	box(.2*r,.65*h,0,r*1.16,h*.46,r*.98,tint,LIT)
	box(.44*r,.89*h,0,r*.57,h*.28,r*.54,LEMON,CORE)
	box(0,.23*h,r*.77,r*.84,h*.46,.34,LEMON,CORE)
	pop()
	joint(J.BODY)

func _chimney(at: Vector3, h: float, r: float, tint: Color) -> void:
	push(at)
	joint(J.BODY)
	slab(0,h*.5,0,r*1.77,h,r*1.77,.42*r,IRON,FE)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,float(i)*60.,0))
		box(0,h-r, .89*r,r*.55,2.38*r,.63,tint,LIT)
		pop()
	for y in [h*.19,h*.61,h-2.22*r,h]:
		slab(0,y,0,r*2.33,1.73,r*2.33,.59*r,COPPER if y<h else STEEL,BR)
	slab(0,h+.96,0,r*1.66,.53,r*1.66,.42*r,TAR,FE)
	for i in 3:
		_sparkle(Vector3(-1.+i,h+2.+i*1.43,.1),tint,.66)
	pop()
	joint(J.BODY)

func _shard(base: Vector3, h: float, width: float, tilt: Vector3, gem: Color) -> void:
	push(base,tilt)
	for i in 5:
		var w := width*(1.-.16*i)
		var y := h*(.28+i*.45) if i==0 else h*(.48+.116*i)
		var l := h*(.56 if i==0 else .121)
		slab(0,y,0,w,l,w,w*.22,gem.lerp(ICE,.16*i),CUT)
		box(-w*.18,y,w*.501,w*.19,l,.12,ICE,EYE)
	pop()

func _crusher() -> void:
	var plate := _choice(Color("b3dbf5"),IRIS_BLUE,Color("2688a2"))
	var crystal := _choice(COOL,Color("b785ff"),MINT)
	# Walkers leave the entire area between the feet open for the impact.
	joint(J.BASE)
	for i in 9:
		var a := TAU*i/9
		var p := Vector3(sin(a)*4.54,.11,7.4+cos(a)*4.54)
		_shard(p,4.+(i*7)%5+rank*.57,2.74,Vector3(23.+i%3*9.,rad_to_deg(a),0),crystal)
		slab(p.x,1.03,p.z,4.36,2.,4.62,1.,ICE,GLAZE)
	for s in SIDES:
		for end in SIDES:
			var foot := Vector3(11.23*s,2.7,10.81*end)
			var knee := Vector3(8.*s,14.,6.7*end)
			slab(foot.x,1.42,foot.z,8.,2.7,7.2,1.64,IRON,FE)
			slab(foot.x,3.33,foot.z,6.31,2.1,5.55,1.21,plate,ENAMEL)
			_strut(foot,knee,2.1,BLUE)
			along(foot,knee)
			for i in 5:
				mask(0,0,i*1.48-2.96,4.59,4.59,.76,1.14,crystal,CUT)
			pop()
			_hinge(knee.x,knee.y,knee.z,3.21,GOLD)
		box(8.*s,14.,0,5.1,4.,16.,plate,ENAMEL)
	slab(0,13.,-5.,17.47,4.,11.,2.51,IRON,FE)
	joint(J.BODY)
	# A bent spine takes the cutting load. Frost coolant travels from the
	# paired tanks to the head along a thinner line above it.
	var top := 31.+rank
	var spine: Array[Vector3] = [Vector3(0,14.,-7.),Vector3(0,top-4.,-7.),Vector3(0,top,-2.),Vector3(0,top,4.),Vector3(0,top-5.,9.)]
	strip(spine,8.4,6.71,IRON,FE)
	for s in SIDES:
		var col: Array[Vector3]=[]
		var rail: Array[Vector3]=[]
		for p in spine:
			col.append(p+Vector3(s*4.23,0,0))
			rail.append(p+Vector3(s*2.2,3.5,0))
		strip(col,2.87,7.81,plate,ENAMEL)
		strip(rail,1.81,1.53,crystal,LIT)
		slab(s*7.37,15.81,-8.,7.6,5.62,7.6,1.91,NIGHT,ENAMEL)
		box(s*7.37,23.,-8.,4.,12.,4.,TEAL,LIT)
		box(s*7.37,23.,-11.41,1.08,8.47,.39,ICE,EYE)
		for j in 3:
			box(s*10.86,21.5+1.01*j,-8.22,.41,.61,1.36+j*.34,ICE,EYE)
		for j in 3:
			box(s*5.78,top-2.61,1.41+1.48*j,.92,4.17,.84,COBALT,ENAMEL,Vector3(-26,0,0))
		# Visible coolant return wraps the outside of the tank and splits over the chisel.
		_hose([Vector3(s*9.4,18.,-7.),Vector3(s*12.,20.,-7.),Vector3(s*12.,top-3.,-7.),
			Vector3(s*8.6,top+1.,-3.),Vector3(s*6.71,top,5.11)],1.47,COBALT)
		box(s*8.11,top-1.,-4.11,3.51,2.41,5.71,SMOKE,FE)
		if rank>=2:
			_shard(Vector3(s*10.41,28.,-6.),8.+rank*1.94,3.71,Vector3(-12.,0,-37*s),crystal)
		_hinge(s*5.63,top-2.68,-3.,2.44,STEEL)
		slab(s*7.37,23.,-8.,6.71,13.,6.71,1.34,crystal,Finish.DISTILLATE)
		for i in 4:
			slab(s*7.37,16.+i*4.31,-8.,7.78,1.47,7.78,1.91,STEEL if i%3 else SMOKE,FE)
		for i in 3:
			box(s*(6.13+i),22.+i,-4.6,1.04,1.,.33,ICE,EYE)
		_hose([Vector3(s*7.4,29.,-8.),Vector3(s*7.4,top+3.,-8.),Vector3(s*4.3,top+5.,-6.),Vector3(s*4.3,top+4.,4.),Vector3(s*4.,top,6.)],1.1,COBALT)
		if rank>=2:
			_shard(Vector3(s*7.41,27.,-7.),6.+rank*1.71,4.,Vector3(-12.,0,-21*s),crystal)
		if rank>=3:
			_hinge(6.3*s,top,-2.,2.71,ZINC)
			for i in 4:
				box(s*(8.4-i*.41),top-i*1.47,3.8,7.41,1.02,5.72,plate,ENAMEL)
		if path==1:
			_shard(Vector3(s*9.,15.,3.),15.,5.,Vector3(-15.,0,-19*s),crystal)
		if path==2:
			_strut(Vector3(s*7.,14.,0),Vector3(s*11.,24.,8.),2.,IRON)
			slab(s*11.,24.,8.,6.21,6.,6.11,1.48,plate,ENAMEL)
			joint(J.ICE_CHISEL)
			_shard(Vector3(s*11.,22.,8.),11.,4.74,Vector3(180,0,0),crystal)
			joint(J.BODY)
	push(Vector3(0,top-6.,9.))
	slab(0,0,0,11.,7.47,10.,2.17,plate,ENAMEL)
	for s in SIDES:
		box(s*3.67,3.81,.31,1.41,1.11,6.87,COBALT,ENAMEL)
		box(s*5.51,.47,.41,.71,4.61,5.81,ZINC,FE)
		for k in mini(rank+1,4):
			box(s*5.91,1.91-k*.91,.41,.71,.47,4.61,crystal,LIT)
	for k in 3:
		box(0,3.91,2.41-k*1.61,4.31,.87,1.17,SMOKE,FE,Vector3(-21,0,0))
	slab(0,-3.,0,10.,2.,9.81,2.11,IRON,FE)
	slab(0,-4.13,0,8.86,1.17,8.33,2.,GOLD,BR)
	mask(0,0,5.,7.,6.,1.37,1.4,COBALT,ENAMEL)
	motif(["x.x.x",".xxx.","xxxxx",".xxx.","x.x.x"],Vector3(0,0,5.72),.87,.4,ICE,EYE)
	joint(J.ICE_CHISEL)
	slab(0,-6.,0,5.,10.1,5.,1.23,ZINC,FE)
	_shard(Vector3(0,-9.6,0),top-23.6,5.41,Vector3(180,0,0),crystal)
	tip(Vector3(0,14.-top,0))
	pop()

func _crane() -> void:
	var paint := _choice(Color("ec6816"),RED,Color("079eaa"))
	var power := _choice(SKY,MINT,BLUSH)
	# A tapered four-legged lattice has no floor. Cross-braces are visible
	# through its centre and the rotary bearing sits above the operator.
	joint(J.BASE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		slab(10.,1.1,10.,7.7,2.2,7.7,1.43,IRON,FE)
		box(10.,2.64,10.,5.71,1.33,6.,GOLD,BR)
		link(Vector3(10.,3.,10.),Vector3(5.,23.,5.),3.22,3.84,PETROL,ENAMEL)
		for j in 2:
			var d := 9.56-2.27*j
			var b := d-2.27
			var y := 4.+9.*j
			box(0,y,d,d*2.12,1.81,2.36,STEEL,FE)
			link(Vector3(-d,y,d),Vector3(b,y+9.,b),1.41,1.47,paint,ENAMEL)
			link(Vector3(d,y,d),Vector3(-b,y+9.,b),1.31,1.32,paint,ENAMEL)
			box(d,y,d,4.,2.48,4.,IRON,FE)
			_stud(d,y,d+2.,1.24)
		_strut(Vector3(-5.43,2.,13.),Vector3(-6.83,9.,8.4),1.84,IRON)
		pop()
	slab(0,12.,0,18.,2.,18.,3.,paint,ENAMEL)
	slab(0,17.,0,9.,9.,9.,1.42,SMOKE,FE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.,0))
		for j in 3: box((j-1)*2.27,16.81,4.68,1.65,5.21,.43,FIRE,LIT)
		pop()
	slab(0,22.,0,15.,3.1,15.,3.17,IRON,FE)
	joint(J.BEARING)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,30*i,0))
		box(0,23.36,6.71,2.7,1.48,1.51,GILT,BR)
		pop()
	joint(J.BODY)
	mask(0,26.,-3.,13.,5.,11.,1.4,PETROL,ENAMEL)
	var base := Vector3(0,30.,-9.)
	var hook := Vector3(0,40.+rank,18.5)
	# A glass cab and winding drum remain visible beside the magnet.
	push(Vector3(-7.63,25.86,-1.91))
	mask(0,0,0,7.56,7.32,9.91,1.34,PETROL,ENAMEL)
	slab(0,3.67,0,8.71,1.17,10.34,1.18,paint,ENAMEL)
	for i in 3:
		box(-3.86,.47,2.82*(i-1),.44,3.98,2.18,BUTTER,LIT)
		box(2.07*(i-1),.48,5.01,1.67,3.81,.43,SKY,CUT)
	pop()
	for s in SIDES:
		var a := base + Vector3(s*3.4,0,0)
		var b := hook + Vector3(s*3.4,0,0)
		_strut(Vector3(s*5.,24.,3.),a,2.28,SLATE)
		_strut(Vector3(s*4.,24.,-6.),a.lerp(b,.46),2.04,PETROL)
		for j in 2:
			var shift := Vector3(0,6.26*j-3.13,0)
			link(a+shift,b+shift,2.28,1.61,paint,ENAMEL)
		for i in 6:
			var rise := Vector3(0,2.55 if i%2==0 else -2.55,0)
			var p := a.lerp(b,i/6.)+rise
			link(p,a.lerp(b,(i+1)/6.)-rise,1.57,1.34,paint,ENAMEL)
			box(s*4.37,p.y,p.z,1.1,.89,.89,BUTTER,BR)
		# The tension cable returns to the counterweight behind the boom.
		var pulley:=a+Vector3(0,5.41+rank*2.74,1.37)
		_strut(a,pulley,1.31,paint)
		link(pulley,b+Vector3.UP*3.11,.74,.74,SMOKE,FE)
		_hinge(pulley.x,pulley.y,pulley.z,1.91,WARNING)
		if rank>=2:
			link(pulley,pulley+Vector3(0,-1.71,-7.71),2.41,1.41,paint,ENAMEL)
			box(s*3.41,pulley.y-4.91,pulley.z-7.41,3.41,7.71,4.11,IRON,FE)
			for i in 3:
				box(s*5.17,pulley.y-3.31-i*1.97,pulley.z-7.41,.71,1.31,4.11,WARNING,ENAMEL)
		_hinge(s*4.,hook.y,hook.z,2.7,GOLD)
		_hinge(s*5.,30.,-9.,4.73,paint)
		box(s*4.,30.,-12.,2.11,9.,1.27,paint,ENAMEL)
		if rank>=2:
			box(s*5.21,34.,-7.,2.37,4.41,3.,IRON,FE)
			box(s*5.21,36.4,-7.,1.91,2.37,2.46,WARNING,LIT)
			link(Vector3(s*4.,35.,-7.),b+Vector3(0,3.,0),.57,.54,ZINC,FE)
		if rank>=3:
			push(Vector3(s*8.,25.,-4.))
			mask(0,0,0,6.,9.,7.,1.,IRON,FE)
			for j in 4: box(0,1.77*j-2.84,0,6.37,.88,7.52,paint,ENAMEL)
			_gem(Vector3(0,4.7,0),2.46,power)
			pop()
		if path==2:
			_strut(Vector3(s*8.,24.,-4.),Vector3(s*11.,40.,-9.),1.76,PETROL)
			for i in 5: slab(s*11.,36.+i*1.4,-9.,5.77,.9,5.77,1.33,GILT,BR)
			_gem(Vector3(s*11.,43.,-9.),2.54,power)
	box(0,hook.y,hook.z,6.97,5.13,4.73,SLATE,FE)
	for i in 7:
		box(0,30.,float(i)-12.,7.,6.64,1.,ZINC if i%2 else STEEL,FE)
		var p:=hook.lerp(base,float(i)/6.)
		box(0,p.y-2.77,p.z,7.,1.17,1.37,IRON,FE)
	for i in 2:
		var x := 1.51 if i else -1.51
		link(Vector3(x,33.31,-9.),Vector3(x,hook.y+2.83,hook.z),.54,.48,SMOKE,FE)
	_warning(hook+Vector3(0,0,2.5),8.,3.41)
	joint(J.COUNTERWEIGHT,Vector3(0,31.,-13.))
	for s in SIDES:
		link(Vector3(s*2.4,31.,-12.),Vector3(s*4.4,22.,-14.),.87,.87,ZINC,FE)
	mask(0,20.,-14.,14.,7.,6.,1.31,IRON,FE)
	push(Vector3(0,20.,-17.),Vector3(0,180.,0))
	_warning(Vector3.ZERO,12.,5.)
	pop()
	joint(J.GANTRY,hook)
	var y := hook.y-14.
	for i in 4:
		push(Vector3(0,hook.y-2.5-1.67*i,hook.z),Vector3(0,i*90,0))
		ring(0,0,0,1.21,.63,.68,ZINC if i%2 else STEEL,FE)
		pop()
	push(Vector3(0,y,hook.z))
	mask(0,5.,0,12.,4.81,6.,1.26,RED,ENAMEL)
	_stud(0,5.,3.18,2.84)
	for s in SIDES:
		link(Vector3(s*4.4,4.7,0),Vector3(s*7.,1.4,0),4.64,5.91,RED,ENAMEL)
		box(s*7.,.1,0,4.63,5.84,6.,RED,ENAMEL)
		box(s*7.,2.11,3.01,3.61,1.61,.71,SMOKE,FE)
		box(s*7.,2.11,3.47,2.41,.71,.54,power,LIT)
		for j in mini(rank+1,4):
			box(s*7.,.61-j*1.21,0,5.41,.81,6.71,COPPER,BR)
		strip([Vector3(s*3.61,6.31,-.47),Vector3(s*7.41,5.41,-.61),
			Vector3(s*8.41,2.41,-.11)],1.71,2.11,ZINC,FE,.74)
		box(s*7.,-4.31,0,4.62,3.51,5.98,ZINC,FE)
		box(s*7.,-5.42,0,4.83,1.33,6.14,power,LIT)
		for i in 3:
			box(s*(7.-i*.94),-6.37-i*1.36,0,.69,1.76,.73,power,LIT,Vector3(0,0,(-s if i%2 else s)*33.))
	if path==1: ring(0,-2.,0,11.67,1.41,1.7,GOLD,BR,14)
	tip(Vector3(0,-6.5,1.4))
	pop()
	for i in range(3+rank):
		var v := Vector3(5.71*cos(2.3*i),y-15.21+i%3,hook.z+sin(i*2.3)*3.4)
		joint(J.LIVE_ORE,v)
		if i==1:
			push(v)
			ring(0,0,0,2.07,1.24,1.28,IRON,FE)
			for j in 4:
				box(0,0,0,1.,6.63,1.46,STEEL,FE,Vector3(0,0,j*45.))
			box(0,0,.86,1.69,1.69,.71,GILT,BR)
			pop()
		else:
			box(v.x,v.y,v.z,2.61,1.72,2.83,STEEL if i%2 else GOLD,FE,Vector3(0,0,39.*i))

# Facing the player, split masonry and inner bricks expose the hot channel.
func _kiln(width: float, depth: float, h: int, tint: Color) -> void:
	for i in h:
		var y := 1.56+2.91*i
		var split := 3.+1.7*(i%2)
		var count := 4 if i%2 else 5
		var w := width/count
		for j in count:
			var x := -width*.5+w*(j+.5)
			var tone := IRON.lightened(.061*((i*5+j*7)%4))
			if i<3 and absf(x)<4.36: continue
			box(x,y,depth*.5-1.86,w-.17,2.79,3.73,tone,FE)
		var back := (width-8.)/3.
		for j in 3:
			box((j-1)*back,y,-depth*.5+1.69,back-.16,2.79,3.41,IRON.lightened(.083*((j+i)%3)),FE)
		for s in SIDES:
			var d := (depth-4.-split)/3.
			for j in 3:
				box(s*(width*.5-2.),y,depth*.5-4.-d*(j+.5),3.86,2.74,d-.14,SLATE.lightened(.072*((i+j)%4)),FE)
			box(s*(width*.5-2.),y,-depth*.5+split*.51,3.85,2.81,split-.23,IRON,FE)
	push(Vector3(0,4.67,-depth*.5),Vector3(0,180,0))
	mask(0,0,0,9.73,6.37,1.49,1.13,SMOKE,FE)
	for i in 4:box(0,-1.73+i*1.11,.79,7.83,.66,.41,tint if i!=3 else STEEL,LIT if i!=3 else FE)
	for s in SIDES: _stud(4.44*s,0,.82,1.34,GOLD)
	pop()
	slab(0,h*2.91,0,width+.96,1.46,depth+.74,2.8,SMOKE,FE)
	for i in 5:
		var x := (i-2)*1.83
		var height := 7.31-.84*absf(i-2)
		box(x,height*.5,depth*.5-.62,1.61,height,1.84,tint,LIT)
		box(x-.91,height*.5,depth*.5+.26,.54,height,.94,SMOKE,FE)
	for i in 7:
		var a := PI*(i-3.)/6.
		box(5.83*sin(a),3.71+5.01*cos(a),depth*.5,2.37,2.57,2.1,STEEL if i==3 else EDGE,FE,Vector3(0,0,-rad_to_deg(a)))

func _smelter() -> void:
	var armor := _choice(COPPER_RED,RED,SOOT)
	var beam := _choice(FIRE,LEMON,Color("ba7fff"))
	joint(J.BASE)
	_kiln(26.,23.,4,beam)
	for s in SIDES:
		_hose([Vector3(s*9.,2.,12.),Vector3(s*9.,8.,12.),Vector3(s*14.,8.,7.),Vector3(s*14.,8.,-7.),Vector3(s*11.,13.,-7.)],1.16,COPPER)
	joint(J.BODY)
	var high := 34.+1.4*rank
	for s in SIDES:
		# Heat exchangers trace the stepped jacket around the river of molten metal.
		var vent:=Vector3(s*5.41,high-3.,-1.)
		var low:=Vector3(s*(12.11+rank),18.41,2.41)
		_hose([low,Vector3(low.x,27.41,2.41),Vector3(vent.x,vent.y,2.41),vent],1.61,COPPER)
		_strut(Vector3(s*10.,14.,-1.),low,2.11,IRON)
		if rank>=2:
			for i in 3:
				box(low.x,19.71+3.11*i,low.z,4.11,1.61,6.71,armor,ENAMEL)
				box(low.x,20.61+3.11*i,low.z,2.71,.61,5.41,beam,LIT)
		_chimney(Vector3(s*10.,12.,-7.),high-13.+s*2.41,3.13,beam)
		_hose([Vector3(s*10.,15.,-7.),Vector3(s*12.,17.,1.),Vector3(s*12.,24.,1.),Vector3(s*6.,29.,-3.)],1.23,COPPER)
		for i in 7:
			var r := 7.54-i*.36
			box(s*r,14.4+2.74*i,-.1,r*.69,2.58,13.-.72*i,IRON.lightened((i%3)*.068),FE)
			box(s*(r-.8),14.4+2.74*i,6.17-.36*i,3.91,2.57,2.,armor if i%2 else SLATE,ENAMEL)
		if rank>=2:
			for i in 3:
				box(s*12.11,14.4+i*2.12,5.,1.31,1.31,10.61,armor,ENAMEL)
				box(s*10.,14.4+i*2.12,5.,4.6,1.1,9.61,COPPER,BR)
		if rank>=3:
			_chimney(Vector3(s*6.,14.,-10.),high-6.,2.46,beam)
		if path==2:
			joint(J.COWL,Vector3(s*9.4,21.,4.))
			mask(s*9.4,21.,10.,6.,9.,9.,1.32,SMOKE,FE)
			ring(s*9.4,21.,15.,2.93,1.13,2.,GOLD,BR)
			box(s*9.4,21.,15.41,3.,3.,1.51,beam,LIT,Vector3(0,0,45))
			joint(J.BODY)
	box(0,22.,-3.,10.,21.,6.,SOOT,FE)
	# A split furnace jacket leaves two rivers of moving molten metal
	# visible beside the front lens and a coal hopper at the rear.
	for side in SIDES:
		for i in 7:
			var y := 14.44+i*2.74
			var x: float = side*(7.12-i*.41)
			box(x,y,6.87-i*.34,2.86,2.62,1.47,beam,LIT)
			box(x+side*1.76,y,7.31-i*.34,.96,2.68,2.,SMOKE,FE)
			box(x,y+.54,7.88-i*.34,1.94,1.13,.91,LEMON if i%3==0 else TANGERINE,CORE if i%3==0 else LIT)
		_hose([Vector3(side*3.,14.,-6.),Vector3(side*4.6,18.,-8.),Vector3(side*4.6,27.,-8.),Vector3(side*2.63,31.,-5.)],1.21,COPPER)
	mask(0,21.73,-6.26,6.83,12.,2.37,1.54,SLATE,FE)
	for i in 5:box(0,18.24+i*1.68,-7.51,4.74,1.06,.63,beam,LIT)
	slab(0,28.02,-7.,8.42,1.7,5.48,1.01,COPPER,BR)
	for i in 6:box(-3.+i*1.16,29.21+sin(i*2.),-7.,2.,2.,2.,TAR,FE,Vector3(0,i*17,i*41))
	for i in 5:
		box(0,14.1+4.11*i,6.-1.57*i,10.37-i,1.37,4.57,beam,LIT)
		box(sin(i*2.)*1.36,15.8+4.11*i,6.-1.57*i,2.24,4.,2.7,beam,LIT)
		_flame(Vector3(-3.4+i*1.5,12.71,7.7),1.,5.43+2.*cos(i*3.),beam)
	slab(0,33.,-2.,14.,5.,13.,3.26,SLATE,FE)
	slab(0,high-1.,-2.,11.,high-32.,11.,2.47,beam,LIT)
	for i in 10:
		var a:=TAU*i/10.
		box(6.*sin(a),high-1.36,6.*cos(a)-2.,3.43,4.21,3.47,STEEL if i%2 else IRON,FE,Vector3(0,rad_to_deg(a),0))
	for i in 5: _flame(Vector3(sin(i*2.)*2.6,high-1.,-2.+cos(i*2.)*2.6),1.13,3.4+rank+(i%3),beam)
	push(Vector3(0,21.1,3.6))
	joint(J.BODY)
	mask(0,0,1.,12.4,11.7,7.,2.72,armor,ENAMEL)
	ring(0,0,4.72,5.6,1.64,2.31,STEEL,FE,12)
	joint(J.PRISM_LENS)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,45*i))
		box(0,4.34,7.61,2.91,2.52,6.6,COPPER,BR)
		box(0,4.39,10.83,1.31,1.74,1.32,beam,LIT)
		if rank>=3: box(0,5.56,7.24,2.16,1.74,6.7,armor,ENAMEL)
		pop()
	mask(0,0,9.11,7.,7.,7.,1.73,beam,Finish.DISTILLATE)
	ring(0,0,12.,3.42,1.17,2.4,GOLD,BR)
	if path==1:
		ring(0,0,14.63,4.74,.87,1.47,beam,LIT,12)
		ring(0,0,17.47,3.46,1.1,1.27,GILT,BR,12)
	mask(0,0,12.61,4.41,4.41,2.31,1.09,beam,LIT)
	box(0,0,13.94,2.,2.,.47,IVORY,CORE,Vector3(0,0,45))
	tip(Vector3(0,0,14.17))
	pop()

func _still() -> void:
	var liquid := _choice(Color("93ef18"),MINT,BLUSH)
	var metal := _choice(Color("cf6234"),SEA,PLUM)
	joint(J.BASE)
	push(Vector3(-3.,0,-1.))
	_kiln(18.,17.,3,FIRE)
	pop()
	slab(10.67,1.74,-1.,8.77,3.38,14.,2.61,IRON,FE)
	for z in SIDES:
		_strut(Vector3(12.,2.,4.*z),Vector3(9.,10.,2.*z),1.71,PETROL)
	joint(J.BODY)
	# Fluted copper alembic. The seams follow its pear-shaped silhouette.
	push(Vector3(-3.,0,-1.))
	var tiers := [7.1,8.8,9.6,9.3,7.8,7.1,8.4,8.9,8.4,6.3,4.3,3.1]
	for i in tiers.size():
		var r: float = tiers[i]
		var y := 10.46+i*2.
		slab(0,y,0,1.87*r,2.06,1.87*r,.48*r,metal.darkened(.24),BR)
		for j in 14:
			push(Vector3.ZERO,Vector3(0,j*360./14.,0))
			var shade := metal.lightened(.049*((7*i+3*j)%4))
			box(0,y,r-.57,r*.442,2.,1.34,shade,BR)
			if i in [0,4,6]:
				box(0,y,r+.24,.467*r,1.31,1.16,GOLD if i==4 else SMOKE,BR)
				if j%2==0: _stud(0,y,r+.91,1.02,ZINC)
			pop()
	slab(0,33.93,0,7.34,1.57,7.34,1.76,SMOKE,FE)
	slab(0,35.,0,6.7,1.41,6.7,1.61,GOLD,BR)
	_dial(Vector3(-2.,25.,8.73))
	pop()
	# Pump, rising vapour duct and spiral condenser.
	_hose([Vector3(-3.,34.,-1.),Vector3(-3.,37.71,-1.),Vector3(0,40.,-1.),Vector3(8.,40.,-1.),Vector3(11.,37.,-1.),Vector3(11.,32.,-1.)],1.48,metal)
	_chimney(Vector3(-11.,5.,-6.2),25.,2.41,FIRE)
	slab(11.,12.6,-1.,7.83,15.,7.83,1.74,liquid,Finish.DISTILLATE)
	for s in SIDES:
		for j in SIDES:
			box(11.+s*3.28,13.,-1.+3.28*j,.79,14.,.79,SMOKE,FE)
	for h in [6.,19.,21.41,36.]:
		slab(11.,h,-1.,9.41,1.63,9.41,2.11,metal if h==19. else GILT,BR)
	slab(11.,29.,-1.,2.71,16.,2.71,.61,STEEL,FE)
	var coil: Array[Vector3] = []
	for i in 37:
		var a:=TAU*i/10.
		coil.append(Vector3(11.+3.31*sin(a),21.+.42*i,-1.+3.31*cos(a)))
	strip(coil,1.23,1.23,liquid.darkened(.23),Finish.DISTILLATE)
	for i in range(1,36,5):
		var turn := coil[i]
		box(turn.x,turn.y,turn.z,1.63,1.61,1.58,GOLD,BR)
	# Glass column rising beside the condenser. Its level grows with the reaction vessel.
	for i in 3:
		box(11.+1.31*(i-1),10.1+i*2.81,3.11,1.04,1.41,.83,BUTTER,EYE)
	if rank>=2:
		var h:=35.+rank*3.71
		_hose([Vector3(-6.,31.,2.),Vector3(-11.,33.,1.),Vector3(-11.,h,1.),
			Vector3(-5.,h,1.),Vector3(-3.,35.,1.)],1.31,GOLD)
		for i in 3:
			slab(-11.,h-2.91-i*2.11,1.,4.11,1.41,4.11,.91,metal,BR)
	if rank>=3:
		_dial(Vector3(-10.61,38.41,3.11),-21.)
	# Return pipe and pressure relief on the back of the still.
	_hose([Vector3(-3.,27.,-8.12),Vector3(-3.,27.,-12.),Vector3(-3.,13.,-12.),Vector3(8.,13.,-8.),Vector3(11.,12.,-4.)],1.21,COPPER)
	_dial(Vector3(-3.,21.,-12.1),180.)
	for i in 3:
		box(11.,11.41+i*1.68,-5.,3.67-i*.62,.63,.43,LEMON,EYE)
	for i in 8:
		var v := Vector3(11.+sin(i*4.)*2.,8.+i%3,2.91)
		joint(J.LIVE_ORE,v)
		box(v.x,v.y,v.z,1.1,1.27,.63,LEMON if i%2 else TEAL,EYE,Vector3(0,0,i*27))
	joint(J.BODY)
	_hose([Vector3(11.,7.,2.),Vector3(11.,7.,7.),Vector3(11.,5.7,9.)],1.,GOLD)
	_gem(Vector3(11.,4.,9.),.96,liquid)
	_wheel(Vector3(-11.87,16.,-1.),4.13,COPPER_RED,-1.,true)
	if rank>=2:
		_hose([Vector3(-8.,9.,6.),Vector3(-13.,14.,7.),Vector3(-13.,27.,7.),Vector3(-8.,29.,2.)],1.11,GOLD)
		for i in 4:
			slab(-13.,17.+2.6*i,7.,4.,1.34,4.,1.,STEEL,FE)
	if rank>=3:
		_chimney(Vector3(-6.,19.,-8.),22.,2.81,liquid)
		_dial(Vector3(11.,19.,3.1),12.)
	if path==2:
		for s in SIDES:
			_shard(Vector3(s*7.,31.,.3),12.,4.6,Vector3(0,0,-27*s),liquid)
		_gem(Vector3(2.,39.91,0),4.71,liquid)
	for x in ([-5.,3.] if path==1 else [-2.]):
		push(Vector3(x,14.5,7.),Vector3(-19.,0,0))
		joint(J.LANCER)
		_tube(8.36,3.46 if path==1 else 4.36,metal,GILT,liquid)
		for i in 3:
			ring(0,0,2.17+i*1.4,3.08 if path==1 else 3.97,.87,.71,IRON,FE)
		pop()
