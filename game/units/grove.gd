extends "res://units/tower_rig.gd"
## The woodland court. Art coordinates are hand-placed in 5 cm steps, with
## sliding petals, limbs and scales authored in their own local frames.
const OBSIDIAN := Color("192139")
const HEMATITE := Color("30314c")
const FLINT := Color("4c4f68")
const GRANITE := Color("747a93")
const LAGOON := Color("075659")
const TEAL := Color("098880")
const JADE := Color("13a676")
const TURQUOISE := Color("23d4a1")
const SEAFOAM := Color("84f6c4")
const AQUA := Color("3afffb")
const SKY := Color("3bcde8")
const INDIGO := Color("452395")
const IRIS := Color("8259e3")
const LILAC := Color("c383ed")
const MOON := Color("dcfaff")
const SNOW := Color("fffce9")
const LINEN := Color("eddbb2")
const SAND := Color("bf8a5a")
const PETAL := Color("ff9da8")
const BLUSH := Color("ffc1b5")
const ROSE := Color("ef546d")
const CARMIN := Color("c52748")
const VELVET := Color("791b36")
const SILK := Color("f13435")
const GOLD_LEAF := Color("ffbf39")
const SUN_GOLD := Color("f08a12")
const UMBER := Color("774021")
const BARK := Color("4d3028")
const SPRUCE := Color("14523c")
const FOREST := Color("16733e")
const HERB := Color("46a634")
const APPLE := Color("8bc837")
const MEADOW := Color("c2df4e")
const GEM := Finish.CRYSTAL
const PELT := Finish.PLUSH

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt": _egret()
		"mortar": _oak()
		"frost": _nixie()
		"arc": _xuanwu()
		"sun": _sunflower()
		"bloom": _herbalist()

func _plaque(at: Vector3, width: float, jewel: Color, edge := GOLD_LEAF, ceramic := false) -> void:
	push(at, Vector3(0, 0, 45))
	mask(0, 0, 0, width, width, width * .31, width * .12, UMBER, BR)
	box(0, 0, width * .16, width * .93, width * .93, width * .15, edge, BR)
	box(0, 0, width * .257, width * .61, width * .61, width * .18, jewel, GEM if ceramic else LIT)
	box(-width * .13, width * .13, width * .368, width * .16, width * .14, width * .061, IVORY)
	pop()

func _leaf(start: Vector3, end: Vector3, width: float, paint: Color, tip_color: Color, depth := .85) -> void:
	along(start, end)
	var n := start.distance_to(end)
	box(0, .0, -.12 * n, width, depth, n * .6, paint)
	box(0, .17 * depth, .22 * n, width * .72, depth, n * .44, tip_color)
	box(.0, depth * .21, .46 * n, width * .33, depth * .76, n * .18, tip_color)
	pop()

func _petal(base: Vector3, outer: Vector3, width: float, root: Color, body: Color, point: Color, depth := 1.3) -> void:
	along(base, outer)
	var h := base.distance_to(outer)
	box(0, 0, -h * .28, width * .69, depth, .52 * h, root)
	box(0, depth * .18, -h * .01, width, depth, .43 * h, body)
	box(0, depth * .31, h * .24, width * .82, depth * .96, .28 * h, body)
	box(0, depth * .23, h * .39, width * .55, depth * .88, .18 * h, point)
	box(0, depth * .07, h * .50, width * .29, depth * .74, .13 * h, point)
	box(-.12 * width, depth * .68, -.01 * h, width * .223, .27 * depth, .59 * h, point)
	pop()

func _chime(x: float, y: float, z: float, paint: Color, length := 4.3) -> void:
	joint(J.CHIME, Vector3(x, y, z))
	box(x, y - .87, z, .66, 1.84, .71, UMBER)
	box(x, y - 1.81, z, 1.41, 1.49, 1.51, GOLD_LEAF, BR, Vector3(0, 0, 45))
	box(x, y - 2.87, z, .94, .83, .96, paint, GEM)
	box(x, y - 3.57, z, 1.77, .72, 1.71, HONEY, BR)
	for i in 3:
		var h := length - .41 * (i % 2)
		box(x + .67 * (i - 1), y - 3.57 - .5 * h, z + (i % 2) * .32, .68, h, 1.47, paint.darkened(.11 * i), PELT)

func _rosette(x: float, y: float, z: float, size: float, paint: Color, heart: Color) -> void:
	for i in 4:
		var a := i * PI * .5
		box(x + cos(a) * size, y + sin(a) * size, z, size * 1.26, size * 1.26, size * .87, paint)
	box(x, y, z + size * .43, size * 1.19, size * 1.16, size * 1.21, heart, BR)

func _knot(center: Vector3, w: float, paint: Color) -> void:
	var loop: Array[Vector3] = [Vector3(-1, -1, 0), Vector3(-1, 1, 0), Vector3(1, 1, 0),
		Vector3(1, -.75, 0), Vector3(-.25, -.75, 0), Vector3(-.25, .24, 0), Vector3(.27, .24, 0)]
	for i in range(1, loop.size()):
		var a := center + loop[i-1] * w
		var b := center + loop[i] * w
		var move := a.direction_to(b) * .157 * w
		link(a - move, b + move, w * .361, w * .373, paint, BR)

func _xuanwu() -> void:
	var under := LAGOON if path != 2 else Color("32275b")
	var plate := TEAL if path != 2 else INDIGO
	var face := JADE if path == 0 else Color("12abb8") if path == 1 else IRIS
	var edge := GOLD_LEAF if path != 1 else Color("ffe294")
	var gem := AQUA if path != 2 else Color("e985ff")
	for s: int in [-1, 1]:
		for i in 3 + mini(rank, 3):
			var z := 9.16 - i * 4.11
			var x := s * (12.23 + sin(i * 1.82) * 1.83)
			var h := 1.87 + (i % 2) * 1.57
			joint(J.TIDE, Vector3(x, .66, z))
			var stem:=Vector3(x,.34,z+.93)
			var curl:=Vector3(x+s*4.11,1.03+h,z-.61)
			plume([stem,Vector3(x+s*2.73,1.27,z+.13),curl,curl+Vector3(-s*1.47,1.11,-.94)],
				[Vector2(.81,3.91),Vector2(1.13,3.67),Vector2(.81,2.21),Vector2(.41,.41)],
				[LAGOON,SKY,ICE],GEM,Vector3.BACK)
			if rank >= 2:
				box(x + s * 2.69, h + 1.21, z + 1.04, .83, 1.09, .91, AQUA, GEM, Vector3(0, 24, 31))
		joint(J.LOCK)
		for i in 3:
			slab(s * (8.41 + i * .36), .36 + .26 * i, 10.37 + i * 1.13, 8.19 - i * 1.81, .63,
				10.77 - i * 2.83, 1.43, [LAGOON, TEAL, SKY][i], GEM)
		for f: int in [-1, 1]: _stone_leg(s, f, edge, gem)
		for i in 3:
			var p:=Vector3(s*(7.71+1.74*i),1.43,13.71-i*.54)
			joint(J.TIDE,p)
			wedge(p,p+Vector3(-s*(3.31-.61*i),.77,1.47),Vector2(1.47,.91),Vector2(.31,.37),SEAFOAM,GEM)
	joint(J.BODY)
	for i in 5:
		var width := 17.41 + 1.47 * i
		slab(0, 6.31 + i * 1.73, -2.1, width, 2.61, 18.94 + i * 1.75, 3.91, [SAND, LINEN, IVORY, LINEN, OBSIDIAN][i])
	strip([Vector3(0, 9.43, -9.61), Vector3(0, 7.31, -15.24), Vector3(-3.21, 6.11, -19.33),
		Vector3(-5.71, 6.87, -19.23)], 5.11, 4.07, HEMATITE, FE, .37)
	_shell(under, plate, face, edge, gem)
	_tortoise(edge, gem)
	_serpent(edge, gem)
	var core := Vector3(4.34, 38.24 + (rank - 1) * 1.71, 19.11)
	joint(J.THUNDERBALL, core)
	var radius := 2.53 + .27 * rank
	push(core)
	for i in 5:
		var v := (i - 2) * .37
		var w := 2. * radius * sqrt(1. - v * v)
		var glow:Color = [INDIGO, IRIS, gem, LILAC, MOON][i] if path == 2 else [BLUE, COOL, gem, ICE, SNOW][i]
		slab(0., radius * v, 0., w, radius * .39, w, w * .21, glow, LIT if i == 2 else GEM)
	for i in 3:
		push(Vector3.ZERO,Vector3(36*i,i*60,16*i))
		var band:=radius*1.19
		var arc:Array[Vector3]=[]
		for k in 7:
			var t:=k*.74
			arc.append(Vector3(band*cos(t),band*sin(t),.56 if k%2 else -.56))
		strip(arc,.37,.34,gem if i%2 else MOON,CORE,.31)
		pop()
	tip(Vector3.ZERO)
	pop()
	push(core)
	var n := 3 if rank == 1 else 4 if path != 1 else 5
	for i in n:
		push(Vector3.ZERO, Vector3(0, 0, i * 360. / n))
		var r := radius + 1.63
		strip([Vector3(-3.03, r, -1.41), Vector3(-.46, r + 1.39, -.29), Vector3(.71, r - .19, .13),
			Vector3(3.14, r - .27, 1.16)], .53, .61, gem, CORE, .63)
		strip([Vector3(.71,r-.19,.13), Vector3(1.54,r+.57,1.41),
			Vector3(2.19,r+.31,2.83)], .31,.44,MOON,LIT,.41)
		pop()
	pop()

func _stone_leg(s: int, f: int, trim: Color, spark: Color) -> void:
	var side := s * (10.47 if f == 1 else 9.13)
	push(Vector3(side, 0, 6.11 if f == 1 else -9.6), Vector3(0, s * 19 if f == 1 else s * 131, .0))
	joint(J.LOCK)
	slab(.0, 3.81, 1.91, 8.11, 6.46, 8.93, 1.31, OBSIDIAN, FE)
	mask(.0, 8.41, .11, 8.61, 8.24, 8.33, 1.76, HEMATITE, FE)
	push(Vector3(s*3.97,7.41,1.87),Vector3(0,s*87,-9*s))
	inlay([Vector3(-1.37,-3.11,1.47),Vector3(-3.97,.21,3.81),Vector3(-3.17,4.94,2.67),
		Vector3(-1.13,5.91,1.11)],.0,1.89,FLINT,FE)
	_plaque(Vector3(.0,.0,1.17),3.57,TEAL if path!=2 else INDIGO,trim,true)
	for i in 3:
		wedge(Vector3(-3.13+i*2.41,.11,1.67),Vector3(-5.11+i*2.71,5.37+(i%2)*.84,.41),
			Vector2(1.41,1.11),Vector2(.53,.41),HEMATITE if i!=1 else GRANITE,FE,Vector3.BACK)
	pop()
	for i in 3:
		var x := 2.38 * (i - 1)
		var z := 6.11 if i % 2 else 5.58
		box(x, 2.31, z, 2.16, 3.73, 3.34, FLINT)
		plume([Vector3(x,2.11,z+.33),Vector3(x,1.77,z+2.11),Vector3(x,.61,z+3.51)],
			[Vector2(2.16,2.36),Vector2(2.03,2.61),Vector2(1.07,.86)],[LINEN,IVORY],Finish.PORCELAIN,Vector3.UP)
		box(x, 4.88, z - .69, 2.34, 1.94, 1.77, GRANITE if i == 1 else FLINT, FE)
	push(Vector3(0, 9.43, 1.57), Vector3(-19, 0, -s * 21))
	mask(.0, 0., .79, 8.42, 7.76, 5.61, 1.33, FLINT, FE)
	mask(.0, 0., 2.43, 7.41, 6.89, 3.23, 1.23, HEMATITE)
	_knot(Vector3(0, .16, 4.16), 2.44, spark if rank >= 2 and f == 1 else trim)
	for i in 3:
		var heel:=Vector3(s*(i-1)*1.84,2.03+i*.54,3.37)
		var tongue:=heel+Vector3(s*4.71,5.01-i*.61,-3.17)
		plume([heel,heel+Vector3(s*2.37,3.71-i*.71,-.11),tongue],
			[Vector2(2.36,1.86),Vector2(1.73,1.47),Vector2(.17,.14)],
			[GRANITE if i!=1 else trim,FLINT if i!=1 else spark],Finish.ARMOUR)
	pop()
	if rank >= 2:
		box(4.03, 5.53, 1.48, .91, 2.41, 5.88, trim, BR)
		slab(.0, 5.84, .77, 8.63, 1.37, 8.11, 1.34, trim, BR)
		_plaque(Vector3(.0, 5.67, 5.11), 2.21, JADE, trim, true)
	pop()

func _shell(under: Color, plate: Color, face: Color, edge: Color, gem: Color) -> void:
	push(Vector3(0, 14.27, -2.34))
	slab(0, .57, 0, 28.63, 4.64, 29.41, 5.67, under)
	slab(0, 4.92, 0, 26.81, 7.68, 26.77, 6.21, under)
	slab(0, 9.17, 0, 20.31, 6.88, 20.97, 4.96, plate)
	slab(0, 12.33, 0, 13.92, 3.33, 13.84, 3.27, face)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 15 + i * 30, 0))
		# Each emerald shield has a raised centre, a dark bevel and
		# a gold saddle joining the upper and lower carapace rails.
		if i%3==1:
			plume([Vector3(0,-1.36,17.07),Vector3(0,5.46,16.11),Vector3(0,11.47,11.73),Vector3(0,14.23,4.61)],
				[Vector2(1.31,1.17),Vector2(1.66,1.71),Vector2(1.41,1.73),Vector2(.87,1.11)],
				[edge],BR,Vector3.RIGHT)
		box(0., -.83, 14.96, 8.16, 1.76, 2.74, UMBER, BR)
		box(0., 0., 15.21, 8.84, 1.81, 2.59, edge, BR)
		box(.0, .67, 16.44, 7.44, .53, .61, IVORY, BR)
		push(Vector3(.0, 4.1, 13.36), Vector3(-24, 0, .0))
		var pts:Array[Vector3]=[Vector3(-2.11,-4.11,2.11),Vector3(-3.81,-2.67,3.81),
			Vector3(-3.54,2.23,3.54),Vector3(-.13,4.67,.13)]
		inlay(pts,.81,2.86,under,Finish.ARMOUR)
		for s in [-1,1]:
			var u:=Vector3(0,-3.34,2.31)
			var v:=Vector3(s*3.41,-2.44,2.23)
			var q:=Vector3(s*3.04,2.01,2.43)
			var r:=Vector3(0,4.07,2.17)
			var mid:=Vector3(0,.06,3.73)
			panel(u,v,mid,mid,.67,plate,GEM)
			panel(v,q,mid,mid,.67,face if s==1 else face.darkened(.17),GEM)
			panel(q,r,mid,mid,.67,face if s==-1 else face.lightened(.19),GEM)
			if rank>=2 or i%3==1:
				link(v,q,.57,.67,edge,BR)
				link(q,r,.56,.64,edge,BR)
		if rank>=3:
			_plaque(Vector3(.0,0,3.63),2.49,gem,edge,true)
		pop()
		if i % 2 == 1:
			_plaque(Vector3(0., .11, 16.46), 3.57, under, edge, true)
		pop()
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 22.5 + i * 45, 0))
		push(Vector3(0, 10.21, 8.74), Vector3(-53, 0, 0))
		mask(.0, .0, .0, 7.2, 8.17, 3.19, 1.54, under)
		mask(.0, .0, 1.43, 6.63, 7.68, 2.11, 1.32, face)
		mask(.0, .0, 2.35, 5.48, 5.65, 1.13, 1.16, plate, GEM)
		if rank >= 2:
			_knot(Vector3(.0,.0,3.16), 1.89, edge)
		elif i % 2 == 0:
			box(.0, .0, 3.07, 2.34, 2.34, .64, edge, BR, Vector3(0, 0, 45))
			box(.0, .0, 3.45, 1.46, 1.46, .41, under, GEM, Vector3(0, 0, 45))
		pop()
		pop()
	for s: int in [-1, 1]:
		for j: int in [-1, 1]:
			push(Vector3.ZERO, Vector3(0, 45 * s + (90 * s if j < 0 else 0), .0))
			strip([Vector3(.0, -1.43, 16.62), Vector3(.0, 7.41, 13.89), Vector3(.0, 12.61, 9.83),
				Vector3(.0, 14.21, 2.16)], 1.23, 1.03, edge, BR)
			if rank >= 2: _plaque(Vector3(.0, 5.67, 15.31), 3.23, gem, edge)
			pop()
	pop()

func _tortoise(edge: Color, gem: Color) -> void:
	joint(J.BODY)
	var spine: Array[Vector3] = [Vector3(.0,10.56,6.88),Vector3(.27,14.91,12.74),
		Vector3(.61,19.37,15.36),Vector3(.71,23.63,17.73)]
	plume(spine,[Vector2(10.61,10.11),Vector2(10.81,9.47),Vector2(9.03,9.11),Vector2(8.23,8.61)],
		[HEMATITE,FLINT,HEMATITE],FE,Vector3.RIGHT)
	for i in 6:
		var p:=Vector3(.17+i*.11,10.49+i*2.11,13.89+sin(i*.34)*4.77)
		slab(p.x,p.y,p.z,7.63-i*.41,2.47,5.13,1.21,LINEN if i%2 else IVORY)
	for s: int in [-1, 1]:
		strip([Vector3(.0, 10.13, 17.17), Vector3(s * 5.46, 12.27, 14.44), Vector3(s * 8.31, 15.71, 9.77)],
			2.0, 1.77, edge, BR)
		_plaque(Vector3(s * 4.93, 12.39, 15.32), 2.33, JADE, edge, true)
	_plaque(Vector3(.0, 10.21, 17.86), 3.86, JADE, edge, true)
	_chime(.0, 8.73, 18.07, TEAL, 3.19)
	push(Vector3(.73, 24.69, 17.97), Vector3(-13, 17, .0))
	joint(J.TORTOISE)
	mask(0, .0, .0, 12.91, 10.71, 11.14, 2.06, OBSIDIAN, FE)
	slab(0, 3.11, 1.71, 11.44, 4.36, 10.91, 2.12, HEMATITE, FE)
	slab(0, 4.61, 1.61, 8.33, 2.43, 8.34, 1.64, FLINT, FE)
	mask(0, .61, 5.64, 11.81, 5.77, 6.44, 1.34, FLINT)
	slab(0, .28, 7.84, 10.12, 3.84, 4.67, 1.03, HEMATITE)
	box(.0, 1.52, 9.67, 4.32, 2.61, 1.85, FLINT)
	box(.0, -1.79, 7.23, 10.11, 1.31, 5.23, OBSIDIAN)
	joint(J.TOR_JAW,Vector3(0,-2,1))
	slab(0., -3.62, 5.23, 10.83, 3.01, 8.71, 1.31, LINEN)
	slab(.0, -2.66, 6.07, 10.31, 1.54, 7.17, 1.41, IVORY)
	for s: int in [-1, 1]:
		joint(J.TORTOISE)
		box(s * 2.71, 1.07, 9.94, 1.17, .81, .84, OBSIDIAN)
		# The thin lower canine and three hanging beard tufts read against the dark jaw.
		wedge(Vector3(s*4.17,-1.06,9.31),Vector3(s*4.31,-4.91,10.61),Vector2(1.67,1.57),Vector2(.19,.27),
			PEARL,Finish.PORCELAIN,Vector3.BACK)
		for i in 3:
			var x := s * (i * 1.37 + .72)
			var p := Vector3(x, -4.28, 7.71 - i * .74)
			joint(J.WATTLE, p)
			plume([p,p+Vector3(s*.47,-2.81,.41),p+Vector3(-s*.16,-6.77+i*1.21,-1.41)],
				[Vector2(2.31,2.14),Vector2(1.97,1.86),Vector2(.24,.33)],[LINEN,SNOW if i%2 else IVORY],PELT)
		push(Vector3(s*4.74,2.17,5.39),Vector3(0,s*43,s*13))
		joint(J.TORTOISE)
		mask(.0, .0, .0, 6.17, 4.36, 3.23, .84, OBSIDIAN)
		mask(-s * .67, .0, 1.44, 4.63, 3.77, 1.57, .76, INK)
		joint(J.TORTOISE_EYE)
		box(-s * .65, .0, 2., 2.61, 2.73, 1.16, TEAL, GEM)
		box(-s * .49, -.12, 2.57, 2.59, 2.53, .63, gem, Finish.EYE)
		box(-s * .67, -.09, 2.93, .71, 1.77, .39, OBSIDIAN)
		box(-s * .08, .29, 3.12, .64, .67, .19, MOON, CORE)
		joint(J.TORTOISE)
		plume([Vector3(-s*2.34,1.57,2.31),Vector3(s*1.94,2.69,2.37),
			Vector3(s*4.71,2.21,1.69),Vector3(s*7.34,3.31,-.61),Vector3(s*8.21,5.61,-1.33)],
			[Vector2(1.54,1.86),Vector2(2.41,2.81),Vector2(2.27,2.13),Vector2(1.77,1.66),Vector2(.17,.24)],
			[IVORY,PEARL,IVORY,SNOW],PELT)
		plume([Vector3(-s*1.77,2.03,1.37),Vector3(s*.93,4.57,1.67),Vector3(s*4.41,5.16,-.61)],
			[Vector2(1.91,1.83),Vector2(2.03,1.94),Vector2(.23,.33)],[SNOW,PEARL],PELT)
		pop()
		push(Vector3(s * 6.14, -.67, -1.17), Vector3(0, s * 93, .0))
		joint(J.TORTOISE)
		mask(.0, .0, .0, 7.41, 5.41, 2.43, 1.26, FLINT, FE)
		_knot(Vector3(.0, .0, 1.47), 1.81, edge)
		pop()
		if rank >= 2:
			var horn := 2.3 * (rank - 2) + (2.41 if path == 2 else .0)
			var v := Vector3(s * 3.66, 4.51, -1.12)
			strip([v, v + Vector3(s * 1.73, 1.37, -2.74), v + Vector3(s * 3.86, 3.61 + horn * .63, -4.73),
				v + Vector3(s * 4.11, 4.36 + horn, -6.65)], 2.37, 2.43, edge, BR, .36)
			if rank >= 3:
				strip([v, v + Vector3(s * 1.37, 1.37, -3.71), v + Vector3(s * 1.41, 1.74, -6.76 - horn * .27)],
					1.74, 1.37, HONEY, BR, .46)
	if rank >= 2:
		_plaque(Vector3(0, 4.19, 6.37), 3.14, gem, edge)
	pop()

func _serpent(edge: Color, gem: Color) -> void:
	var dark := Color("124837") if path != 2 else Color("251551")
	var body := Color("168756") if path == 0 else Color("0d9f87") if path == 1 else Color("5831a0")
	var glint := Color("3db669") if path != 2 else IRIS
	var lift := (rank - 1) * 1.91
	var cable_points: Array[Vector3] = [
		Vector3(-2.72, 11.44, -15.53), Vector3(-7.49, 14.77, -14.31),
		Vector3(-12.66, 17.13, -10.3), Vector3(-14.36, 20.11, -6.46),
		Vector3(-13.73, 22.27, -2.01), Vector3(-11.4, 24.33, 1.83),
		Vector3(-8.07, 26.34, 5.49), Vector3(-4.31, 28.07, 7.36),
		Vector3(-.39, 29.53, 7.74), Vector3(3.09, 30.61, 6.37),
		Vector3(5.29, 31.57, 3.54), Vector3(5.94, 32.63, .16),
		Vector3(5.16, 33.17 + .21 * lift, -3.), Vector3(3.34, 34.14 + .29 * lift, -5.57),
		Vector3(.67, 35.17 + .36 * lift, -7.41), Vector3(-2.63, 37.71 + .47 * lift, -8.54),
		Vector3(-6.44, 40.67 + .57*lift, -8.14),Vector3(-8.17,44.01+.69*lift,-6.64),
		Vector3(-8.24,46.93+.79*lift,-4.13),Vector3(-7.41,48.51+.91*lift,-.83),
		Vector3(-5.74,49.31+lift,2.21),Vector3(-3.37,49.37+lift,5.37)
	]
	# A continuous ivory belly faces inwards around the curve.
	for i in range(1, cable_points.size()):
		var a := cable_points[i - 1]
		var b := cable_points[i]
		var d := a.direction_to(b)
		var normal := d.cross(Vector3.RIGHT).normalized()
		along(a, b, normal)
		joint(J.SCALE)
		var w := minf(1.0, .64 + i * .14) * (1.02 if i < 14 else .97)
		var h := a.distance_to(b) + (1.54 if i < 10 else 1.08)
		mask(.0, .0, .0, 5.91 * w, 5.11 * w, h, 1.31 * w, dark)
		# Overlapping scutes follow the tangent. Keep a dark seam beside
		# the belly so the emerald coil reads against the jade shell.
		box(.0, 2.14 * w, .14, 3.56 * w, 1.24 * w, h, glint if i % 3 else body, GEM)
		box(.0, -2.07 * w, .23, 4.19 * w, 1.73 * w, h - .43, IVORY if i % 2 else LINEN)
		for s: int in [-1, 1]:
			var start:=Vector3(s*2.34*w,1.06*w,-h*.43)
			var fin:=Vector3(s*2.94*w,1.14*w,h*.51)
			plume([start,Vector3(s*2.89*w,1.07*w,.31),fin],
				[Vector2(2.33*w,1.31*w),Vector2(3.47*w,1.44*w),Vector2(.41,.63)],
				[body if i%3 else glint,glint if i%3 else body],GEM,Vector3.RIGHT)
			box(s * 2.76 * w, -.59 * w, .17, 1.04 * w, 1.67 * w, h - .61, dark if i % 3 else body,
				GEM, Vector3(0, 0, -s * 21))
		if i % 3 == 1 or rank >= 3:
			box(.0, 2.94 * w, -.09, 1.27, .87, h * .77, edge, BR, Vector3(9, 0, 0))
		if i % 3 == 1:
			for s: int in [-1, 1]:
				box(s * 1.73 * w, 2.5 * w, .7, 2.74, .77, 1.04, edge, BR, Vector3(0, s * -27, -s * 22))
		if rank >= 2 and i % 4 == 1 and i > 4:
			for s: int in [-1, 1]:
				box(s * 2.33 * w, 2.41 * w, .0, 1.18, 2.33, 1.16, edge, BR, Vector3(-24, .0, -s * 31))
		pop()
	_viper_head(cable_points[-1], dark, body, glint, edge, gem)
	if rank >= 3: _crest_waves(edge, gem)

func _viper_head(p: Vector3, deep: Color, body: Color, glint: Color, edge: Color, gem: Color) -> void:
	push(p, Vector3(9, 28, .0))
	joint(J.VIPER)
	mask(.0, -.21, 1.43, 9.57, 7.16, 8.83, 1.93, deep)
	mask(.0, .33, 4.56, 8.46, 5.04, 8.26, 1.33, body, GEM)
	slab(.0, 1.93, 2.33, 8.88, 2.85, 8.47, 1.74, body, GEM)
	slab(.0, 2.56, 1.53, 6.53, 2.34, 8.87, 1.16, glint, GEM)
	wedge(Vector3(0,-.33,5.04),Vector3(0,-.63,12.31),Vector2(8.31,4.21),Vector2(5.41,2.14),body)
	wedge(Vector3(0,-1.83,4.93),Vector3(0,-1.86,12.27),Vector2(8.43,.94),Vector2(5.37,.41),OBSIDIAN)
	joint(J.VIPER_JAW,Vector3(0,-1.67,2.14))
	wedge(Vector3(0,-2.37,1.27),Vector3(0,-2.31,12.06),Vector2(8.93,3.71),Vector2(5.16,1.37),LINEN)
	slab(.0,-3.43,4.31,6.31,1.16,8.37,1.43,IVORY)
	for s: int in [-1, 1]:
		joint(J.VIPER)
		box(s * 1.81, -.34, 12.31, .73, .66, .43, INK)
		wedge(Vector3(s*2.61,-1.31,10.14),Vector3(s*2.41,-3.63,9.31),Vector2(1.21,1.19),Vector2(.19,.14),PEARL)
		push(Vector3(s * 3.51, .69, 5.49), Vector3(.0, s * 39, s * 11))
		mask(.0, .0, .0, 5.13, 3.87, 2.14, 1.21, OBSIDIAN)
		joint(J.VIPER_EYE)
		box(-s * .24, .0, 1.07, 2.33, 2.41, .69, gem, LIT)
		box(-s * .24, -.03, 1.46, .67, 1.83, .47, INK)
		box(-s * .71, .51, 1.71, .51, .59, .17, PEARL, CORE)
		joint(J.VIPER)
		strip([Vector3(-s * 2.73, 1.11, 1.04), Vector3(s * 1.73, 1.72, .84),
			Vector3(s * 3.44, 2.84, -.69)], 1.41, 1.61, edge, BR, .77)
		pop()
		push(Vector3(s * 4.86, .27, .24), Vector3(0, s * 88, .0))
		_knot(Vector3(.0,.0,.0), 1.71, edge)
		pop()
		if rank >= 2:
			var height := rank * .75 + (1.88 if path == 2 else .0)
			strip([Vector3(s * 2.41, 2.73, .33), Vector3(s * 4.11, 3.93, -1.51),
				Vector3(s * 5.36, 3.64 + height * .6, -4.11), Vector3(s * 5.47, 3.79 + height, -6.71)],
				1.77, 1.72, edge, BR, .54)
			if path == 2:
				strip([Vector3(s * 5.36, 3.64 + height * .61, -4.11), Vector3(s * 7.44, 4.66 + height, -3.26)],
					1.13, 1.18, HONEY, BR)
	if rank >= 3:
		joint(J.VIPER)
		_plaque(Vector3(.0, 2.67, 6.04), 3.23, gem, edge)
	var fork := Vector3(.0, -1.96, 11.91)
	joint(J.TONGUE, fork)
	strip([fork, fork + Vector3(.18, -.41, 1.73), fork + Vector3(.0, -1.26, 3.67)], .59, .54, SILK, 0, .77)
	for s: int in [-1, 1]:
		link(fork + Vector3(.0, -1.26, 3.67), fork + Vector3(s * 1.31, -1.31, 5.44), .47, .41, SUN_GOLD, BR)
	pop()

func _crest_waves(edge: Color, spark: Color) -> void:
	for s: int in [-1, 1]:
		push(Vector3(s * 10.11, 15.47, -11.33), Vector3(-16, s * 24, -s * 7))
		joint(J.BODY)
		for i in (4 if rank >= 4 else 2):
			var h := 12.41 + (3.16 if path != 2 else 4.87) * i
			var base := Vector3(s * 3.31, .1, 4.11 - 3.17 * i)
			var end := base + Vector3(s * (4.41 + .37 * i), h, -4.3)
			_petal(base, end, 4.36, LAGOON if path != 2 else INDIGO, TEAL if path != 2 else IRIS,
				SEAFOAM if path != 2 else LILAC)
			link(end, end + Vector3(.0, 1.94, -.49), .79, .87, edge, BR)
		if path == 1:
			var pivot := Vector3(s * 8.31, 19.37, 5.43)
			joint(J.DRUM_HALO,pivot)
			push(pivot,Vector3(-11,-s*31,0))
			ring(.0,.0,.0,5.31,1.06,1.41,edge,BR,12)
			ring(.0,.0,.0,3.97,.53,1.13,TEAL,GEM,12)
			for k in 6:
				push(Vector3.ZERO,Vector3(0,0,k*60))
				box(0,5.27,0,1.94,1.94,2.37,edge,BR,Vector3(0,0,45))
				box(0,5.27,1.3,1.07,1.07,.67,spark,LIT,Vector3(0,0,45))
				wedge(Vector3(0,3.61,0),Vector3(.61,1.31,.0),Vector2(.67,.71),Vector2(.33,.63),SEAFOAM,GEM,Vector3.BACK)
				pop()
			_dewdrop(Vector3.ZERO,1.71,spark,SNOW)
			pop()
			_chime(pivot.x, pivot.y - 4.33, pivot.z, SKY, 3.41)
		if path == 2:
			var seal := Vector3(s * 8.41, 14.87, 2.91)
			joint(J.CHIME, seal + Vector3.UP * 7.46)
			push(seal, Vector3(3, -s*16, 0))
			box(.0, .0, .0, 8.39, 14.07, 2.11, UMBER, BR)
			box(.0, .0, .47, 8.01, 13.06, 1.92, edge, BR)
			box(.0, .0, 1.24, 7.27, 12.53, 1.09, INDIGO, GEM)
			box(0, 6.89, 1.21, 10.07, 1.27, 1.73, edge, BR)
			box(0, -6.41, 1.46, 9.38, 1.19, 1.42, edge, BR)
			var signet := ["...#...","#######","..#....",".#..#..","####...","..#.#..",".#...#.","#######"]
			if s > 0: signet = ["....#.#","###.#..","#######","....#..",".##.#..",".#..#..","##...#.","......#"]
			motif(signet, Vector3(.0, .13, 1.99), .87, .67, HONEY, BR)
			_plaque(Vector3(.0, -4.97, 1.94), 1.46, spark, edge)
			pop()
		pop()

func _egret() -> void:
	var sash := SILK if path == 0 else Color("0594a3") if path == 1 else CARMIN
	var lining := VELVET if path != 1 else LAGOON
	var fletch := PEARL if path == 0 else ICE if path == 1 else HONEY
	var jade := LAGOON if path == 0 else COBALT if path == 1 else Color("9d2930")
	var ink := Color("21233a")
	_lotus_root()
	joint(J.LOCK)
	# The supporting toe remains on the stamens while the other foot curls.
	for s: int in [-1, 1]:
		link(Vector3(-1.91, 5.76, .19), Vector3(-1.91 + s * 2.37, 5.21, 3.87), .87, .96, ink, FE)
	box(-1.91, 12.87, .19, 1.49, 15.17, 1.44, ink, FE)
	box(-1.91, 12.63, .19, 2.11, 1.81, 2.03, HEMATITE)
	box(-1.91, 7.64, .19, 1.81, 1.11, 1.81, GOLD_LEAF, BR)
	joint(J.EGRET_PINION, Vector3(1.77, 19.63, -.37))
	strip([Vector3(1.77, 21.4, -.61), Vector3(2.7, 14.26, -2.63), Vector3(3.14, 14.69, 4.36),
		Vector3(3.16, 13.66, 7.31)], 1.29, 1.31, ink, FE, .84)
	box(3.16, 14.31, 5.13, 1.47, 1.71, 1.13, GOLD_LEAF, BR)
	for s: int in [-1, 1]:
		strip([Vector3(3.16, 13.66, 7.31), Vector3(3.14 + s * .77, 12.41, 8.1),
			Vector3(3.14 + s * .94, 11.49, 7.41)], .81, .81, ink, FE, .63)
	joint(J.BODY)
	push(Vector3(-.37, 24.41, -1.73), Vector3(-14, 17, .0))
	slab(.0, .0, .0, 10.61, 7.43, 14.88, 2.43, LINEN, PELT)
	slab(.0, .61, 1.37, 11.87, 7.08, 12.74, 2.43, PEARL, PELT)
	slab(.0, 2.93, 1.11, 10.37, 5.72, 13.67, 2.09, SNOW, PELT)
	slab(0, -3.17, 2.07, 8.63, 3.67, 9.41, 1.36, IVORY, PELT)
	# Splayed coverts feed into long plumes with gilded curled tips.
	for i in range(-2, 3):
		var root := Vector3(i * 1.68, 1.61, -4.8)
		var d := absf(i)
		var end := Vector3(i * 3.4 - 3.7, -11.6 + d * 1.23, -22.7 + d * 1.31)
		joint(J.EGRET_TAIL, root)
		var bend := Vector3(i * 2.61 - 2.81, .21, -14.73)
		plume([root,bend,end+Vector3(.4,4.1,.4),end,end+Vector3(.0,-1.42,1.69)],
			[Vector2(3.77,2.71),Vector2(3.3,2.63),Vector2(2.47,1.76),Vector2(1.52,1.32),Vector2(.87,.84)],
			[LINEN if i%2 else IVORY,PEARL if i%2 else SNOW,fletch],PELT,Vector3.RIGHT)
		wedge(root+Vector3.UP,end.lerp(bend,.66)+Vector3.UP,Vector2(2.57,2.1),Vector2(.46,.8),SNOW,PELT)
		if i%2==0 or rank>=3:
			plume([end+Vector3(.0,-1.1,1.4),end+Vector3(.0,-1.51,3.12),end+Vector3(.0,.24,4.23)],
				[Vector2(1.12,1.22),Vector2(1.03,1.21),Vector2(.17,.39)],[GOLD_LEAF,HONEY],BR,Vector3.RIGHT)
	pop()
	# Connect the scarf to the nodding skull with a curved continuous throat.
	var rise := (rank - 1) * 1.43
	joint(J.EGRET,Vector3(0,29,2))
	var throat: Array[Vector3] = [Vector3(.57,26,2.14),Vector3(.82,31.48,3.57),
		Vector3(-.47,35.14,1.56),Vector3(-.61,38.83+rise*.47,-.9),Vector3(.13,41.71+rise,1.73)]
	plume(throat,[Vector2(5.61,5.87),Vector2(5.1,5.41),Vector2(4.06,4.31),Vector2(3.97,4.21),
		Vector2(4.89,4.31)],[LINEN,IVORY,SNOW],PELT,Vector3.RIGHT)
	for i in range(1,4):
		var a:=throat[i]
		for s in [-1,1]:
			wedge(a+Vector3(s*1.77,.93,-1.27),a+Vector3(s*2.11,-1.46,-3.78),
				Vector2(1.49,1.41),Vector2(.23,.19),IVORY if i%2 else PEARL,PELT)
	_bird_head(rise, fletch, jade)
	_scarf(sash, lining)
	_egret_wings(fletch, jade)
	_recurve(jade, sash)

func _lotus_root() -> void:
	joint(J.BASE)
	slab(0., .47, 0., 23.37, .94, 23.33, 5.24, SPRUCE)
	for i in 7:
		push(Vector3.ZERO, Vector3(.0, i * 360. / 7., .0))
		slab(.0, .94, 8.81, 9.01, 1.31, 12.16, 2.44, TEAL if i % 2 else FOREST)
		box(.0, 1.67, 10.43, .71, .41, 7.21, JADE)
		pop()
	var count := 8 if rank < 3 else 10
	for ring_id in 2:
		for i in count:
			var a := (i + ring_id * .5) * 360. / count
			push(Vector3.ZERO, Vector3(0, a, 0))
			var h := 5.47 + 4.07 * ring_id + (1.23 if i % 2 else .0)
			var end := Vector3(0, h, 14.36 - 4.23 * ring_id)
			var start := Vector3(0, 2.11, 3.34 - 2.31 * ring_id)
			var tip_color := PETAL if path == 0 else MOON if path == 1 else HONEY
			joint(J.LOTUS, start)
			var bend:=start.lerp(end,.53)-Vector3.UP*(1.31-ring_id*.33)
			var width:=8.17-ring_id*1.37
			plume([start,bend,end.lerp(bend,.41),end+Vector3.UP],
				[Vector2(1.73,3.73),Vector2(2.41,width),Vector2(1.97,width*.73),Vector2(.51,.63)],
				[ROSE if path!=1 else TEAL,PETAL if path!=1 else SKY,BLUSH if ring_id==0 else tip_color],Finish.PORCELAIN,Vector3.RIGHT)
			wedge(bend+Vector3(0,.89,-.71),end+Vector3(0,.77,-.51),Vector2(.67,.73),Vector2(.17,.13),
				BLUSH if path!=1 else AQUA)
			if rank >= 2:
				box(0, h + .46, end.z + .59, 1.47, 1.16, 1.57, HONEY, BR, Vector3(0, 0, 45))
			pop()
	joint(J.BODY)
	slab(.0, 3.27, .0, 9.43, 3.67, 9.38, 1.71, GOLD_LEAF, BR)
	for i in 11:
		var a := i * TAU / 11
		box(cos(a) * 3.63, 5.06, sin(a) * 3.63, 1.74, 2.27, 1.77, LEMON, Finish.EYE)

func _bird_head(rise: float, plumage: Color, bow: Color) -> void:
	push(Vector3(.26, 42.21 + rise, 2.12), Vector3(-7, 22, .0))
	joint(J.EGRET)
	mask(.0, .0, .0, 8.17, 6.23, 10.61, 1.59, IVORY)
	slab(.0, .57, .73, 8.61, 5.17, 9.76, 1.87, SNOW, PELT)
	slab(.0, 2.47, .0, 6.23, 2.33, 9.41, 1.61, PEARL, PELT)
	# Upper and lower mandibles, with the dark seam extended into the lore.
	wedge(Vector3(0,-.19,4.7),Vector3(0,-.63,17.73),Vector2(4.34,2.14),Vector2(.17,.19),GOLD_LEAF)
	wedge(Vector3(0,-1.62,4.61),Vector3(0,-.77,17.48),Vector2(3.9,1.33),Vector2(.13,.12),SUN_GOLD)
	wedge(Vector3(0,-1.07,4.96),Vector3(0,-.78,16.33),Vector2(4.34,.46),Vector2(.64,.13),UMBER)
	# The returning topknot is separate from the two long cheek plumes.
	joint(J.EGRET_TAIL,Vector3(0,2,0))
	plume([Vector3(0,2,1),Vector3(0,5,-3.3),Vector3(-.7,8.1,-5.2),Vector3(-.7,10.3,-3.7),
		Vector3(-.8,10.2,-1.44),Vector3(-.8,8.6,-1.13)],
		[Vector2(2.11,2.33),Vector2(1.43,1.66),Vector2(1.11,1.24),Vector2(.91,1.03),Vector2(.98,.89),Vector2(.38,.54)],
		[SNOW,PEARL,plumage,GOLD_LEAF],PELT,Vector3.RIGHT)
	for s: int in [-1,1]:
		joint(J.EGRET)
		box(s * 1.34, .16, 7.36, .31, .41, 1.21, COPPER)
		push(Vector3(s * 3.46, .16, 3.69), Vector3(0, s*55, s * 7))
		inlay([Vector3(-.66,-1.48,.91),Vector3(-2.73,-.18,2.71),Vector3(-2.59,1.07,2.98)],.27,1.48,INK,PELT)
		joint(J.EGRET_EYE)
		box(-s * .47, .0, .89, 2.73, 2.51, 1.09, bow, GEM)
		box(-s * .36, -.03, 1.33, 2.13, 1.93, .46, TURQUOISE, Finish.EYE)
		box(-s * .61, .0, 1.77, .94, 1.81, .43, OBSIDIAN)
		box(-s * .07, .32, 1.94, .61, .59, .31, SNOW, LIT)
		joint(J.EGRET)
		strip([Vector3(-s * 2.63, 1.46, 1.31), Vector3(s * .46, 1.76, 1.23), Vector3(s * 4.91, 2.13, -.44)],
			1.51, 1.87, plumage, PELT, .67)
		pop()
		for i in 3:
			var base := Vector3(s * 3.47, 1.61 - i * .88, 1.03)
			_leaf(base, Vector3(s * (5.41 + i), 2.47 - i * 2.26, -5.21 - i * .94), 2.27, PEARL, plumage, 1.43)
		var n := 2 if rank >= 2 else 1
		for k in n:
			var flow := 1.0 + .17 * k + .067 * (rank - 1)
			var start := Vector3(s * (1.11 + k * 1.37), 1.91 - k, -2.11)
			joint(J.EGRET_TAIL, start)
			var crest: Array[Vector3] = [start]
			for i in 9:
				var a := i * .33 - .74
				crest.append(start + Vector3(s * (1.11 + i * .61), (cos(a) - .77) * 8.43 + 1.63 - i * .24 - k * 1.44,
					(-sin(a) - .83) * 6.71 * flow))
			var widths:Array[Vector2]=[]
			for i in crest.size():
				widths.append(Vector2(1.83-.39*k-i*.091,1.58-i*.068))
			plume(crest,widths,[PEARL,plumage],PELT,Vector3.RIGHT)
			var v := crest[-1]
			strip([v, v + Vector3(s * .36, -.88, -1.01), v + Vector3(s * .61, -.47, -2.27)], 1.16, 1.07, GOLD_LEAF, BR, .61)
	if rank >= 2:
		joint(J.EGRET)
		_plaque(Vector3(.0, 3.47, 3.71), 2.27, bow, GOLD_LEAF)
		for s: int in [-1,1]:
			strip([Vector3(.0, 3.57, 3.73), Vector3(s * 3.29, 3.71, 1.49), Vector3(s * 4.33, 4.17, -2.31)],
				1.32, 1.21, GOLD_LEAF, BR, .73)
	if rank >= 3:
		for i in 3 if path != 2 else 5:
			var x := (i - (2 if path == 2 else 1)) * 1.41
			var p := Vector3(x, 3.17, -.41)
			var h := 10.11 + (3.53 if path == 2 else .0) - .44 * absf(x)
			joint(J.EGRET_TAIL, p)
			_petal(p, Vector3(x * 2.73, h, -7.74), 2.17, bow, GOLD_LEAF, HONEY, 1.34)
	pop()

func _scar_fall(v: Vector3, s: int, dye: Color, border: Color) -> void:
	joint(J.RIBBON, v)
	var count := 12
	var prev := v
	for i in range(1, count + 1):
		var u := i / float(count)
		var a := TAU*u*(1.17+.17*s) + 1.07*s
		var next := v + Vector3(-u * 9.77 + s * u * 4.31, sin(a) * 2.31 + u * s * 2.4, -u * (20.14 + rank * .92))
		var span := 4.51 + 1.76 * sin(u * PI)
		var q := Vector3(.0, span * .48, .0)
		var axis := prev.direction_to(next)
		panel(prev - q,prev+q,next+q,next-q,1.36,dye,PELT)
		link(prev + q - .26 * axis, next + q + .26 * axis, 1.47, .49,
			GOLD_LEAF if rank >= 2 else border, BR)
		if i >= 4 and i <= 10:
			# Leave a moving gilt wave on both faces of the silk.
			var seam := Vector3(.0, .63 * sin(u * 22.41), .0)
			var back := Vector3(.0, .63 * sin((u - 1. / count) * 22.41), .0)
			link(prev + back - .16 * axis, next + seam + .16 * axis, 1.75, .56, HONEY, BR)
		prev = next
	for i in 3:
		box(prev.x + i * .27, prev.y + (i - 1) * .93, prev.z - 1.47, 1.18, .73, 2.76, GOLD_LEAF, BR, Vector3(-7 + 14 * i, .0, .0))

func _scarf(dye: Color, border: Color) -> void:
	joint(J.BODY)
	slab(.53, 30.61, 2.21, 7.81, 3.41, 7.46, 1.64, dye, PELT)
	slab(.53, 29.81, 2.21, 7.73, 1.31, 7.68, 1.48, border, PELT)
	box(-3.91, 30.73, 1.31, 3.43, 3.36, 3.44, dye, PELT, Vector3(0, -24, 21))
	_plaque(Vector3(.37, 30.41, 5.94), 2.36, JADE, GOLD_LEAF, true)
	for s: int in [-1, 1]:
		_scar_fall(Vector3(-4.47, 31.14 + .41 * s, .47), s, dye, border)

func _egret_wings(plumage: Color, jade: Color) -> void:
	var span := 8.81 + rank * 1.53 + (4.43 if path == 1 else 0.)
	for s: int in [-1, 1]:
		var shoulder := Vector3(s * 4.41, 26.17, 1.61)
		var elbow := Vector3(s * span, 25.81 + .68 * rank, s * 1.41 + 4.1)
		var palm := Vector3(7.27, 26.83, 23.47) if s > 0 else Vector3(-.73, 27.77, 5.42)
		joint(J.EGRET_PINION, shoulder)
		var crest := elbow+Vector3(s*2.71,2.47,.0)
		for i in range(2+mini(rank,3)):
			var q := crest+Vector3(s*(3.71+i), 2.71-i*1.71, -4.71-i*.71)
			_petal(elbow,q,2.41,plumage,PEARL,jade)
			link(elbow+Vector3.UP*.71,q,.71,.74,GOLD_LEAF,BR)
		link(shoulder, elbow, 4.63, 4.73, PEARL, PELT)
		for j in 2:
			var n := 7 if j == 0 else 5
			for i in n:
				var u := (i + .39) / n
				var root := shoulder.lerp(elbow, u) + Vector3(.0, .39 + j * 1.42, j * 1.37)
				var length := 6.21 + u * 5.21 + rank * 1.11 - j * 5.21
				var point := root + Vector3(s * (1.68 + u * span * .51), -length * (.63 + .17 * sin(u * PI)),
					-2.11 - (1.-u) * 4.23 - u * (2.44 if s < 0 else -5.17))
				var feather_end:=point+Vector3(s*u*1.77,-2.23+j,-1.97)
				var bend:=root.lerp(feather_end,.52)+Vector3(.0,.17,1.67)
				plume([root,bend,feather_end.lerp(bend,.29),feather_end],
					[Vector2(3.57,2.01),Vector2(3.93,1.86),Vector2(2.3,1.36),Vector2(.37,.38)],
					[LINEN if j==0 else IVORY,SNOW if i%2 else PEARL,plumage],PELT)
				if rank>=2 and j==0:
					wedge(feather_end.lerp(bend,.42),feather_end+root.direction_to(point),
						Vector2(2.43,1.72),Vector2(.16,.44),GOLD_LEAF,BR,Vector3.BACK)
		if rank >= 3:
			for i in 3 if path != 1 else 5:
				var p := elbow + Vector3(.0, .49, -1.33 * i)
				var end := p + Vector3(s * 6.41, 5.21 - 1.57 * i, -5.77 - 1.33 * i)
				_petal(p, end, 2.47, jade, plumage, HONEY if path != 1 else AQUA)
		joint(J.DRAW if s < 0 else J.LIMBOW, elbow)
		along(elbow, palm)
		var forearm := elbow.distance_to(palm)
		wedge(Vector3(0,0,-forearm*.5),Vector3(0,0,forearm*.5),
			Vector2(4.78,4.41),Vector2(3.47,3.13),PEARL,PELT)
		for i in 5:
			var quill:=Vector3(.0,-.63,forearm*(.17*i-.37))
			var tip_feather:=quill+Vector3(s*2.11,-8.73+i*.94,-3.17+i*.67)
			var cover:=quill+Vector3(s*2.11,.73,.0)
			plume([quill,quill.lerp(tip_feather,.61)+Vector3(.57*s,0,0),tip_feather],
				[Vector2(2.24,4.31),Vector2(1.83,3.11),Vector2(.38,.51)],[IVORY,SNOW if i%2==0 else PEARL],PELT,
				Vector3.BACK)
			wedge(cover,cover+Vector3(s*.63,-5.67+i*.41,-1.96),Vector2(1.73,3.31),Vector2(.43,.31),SNOW,PELT,Vector3.BACK)
		var band := .5 * forearm - 2.17
		mask(.0, .0, band, 5.14, 5.11, 3.57, 1.03, GOLD_LEAF, BR)
		mask(.0, .0, band, 5.29, 5.26, 1.83, 1.17, jade, GEM)
		for k in 4:
			push(Vector3(0, 0, band), Vector3(.0,.0,k*90))
			box(.0, 2.44, .0, 1.21, 1.01, 1.24, HONEY, BR, Vector3(0,45,.0))
			pop()
		pop()
		mask(palm.x, palm.y, palm.z, 3.47, 3.94, 3.61, .83, IVORY, PELT)
		for i in 3:
			box(palm.x - s * .53, palm.y + (i - 1) * 1.21, palm.z + 1.24, 2.87, 1.11, 1.71, SNOW, PELT)
		box(palm.x - s * 1.17, palm.y + .77, palm.z + .71, 1.47, 2.31, 1.86, PEARL, PELT, Vector3(-14, .0, 17 * s))
		if s < 0:
			var pin := elbow.move_toward(palm, forearm - 2.17)
			_chime(pin.x, pin.y - 1.92, pin.z + 1.24, SILK if path != 1 else AQUA, 2.71)

func _recurve(jade: Color, sash: Color) -> void:
	var gold := GOLD_LEAF if path != 1 else HONEY
	var height := 11.7 + rank * .78
	var grip := Vector3(6.84, 27.36, 23.67)
	var pull := Vector3(.31, 27.36, 5.83)
	joint(J.LIMBOW, grip)
	box(grip.x, grip.y, grip.z, 1.49, 6.73, 1.83, WOOD)
	for s: int in [-1, 1]:
		joint(J.LIMBOW, grip)
		var curve: Array[Vector3] = [grip + Vector3(.0, s * 2.11, .0), grip + Vector3(-.13, s * height * .48, -.94),
			grip + Vector3(-.37, s * height * .74, -2.87), grip + Vector3(-.47, s * height * .93, -6.21),
			grip + Vector3(-.51, s * height, -7.41)]
		strip(curve, 1.97 + (1.04 if path == 2 else 0.), 2.19, gold, BR, .67)
		for i in range(1, curve.size() - 1):
			var a := curve[i-1]
			var b := curve[i]
			var edge := Vector3(-1.04, .0, .0)
			for side in [-1,1]:
				link(a+edge*side,b+edge*side,.93,1.73,jade,GEM)
			box(a.x, a.y, a.z, 2.39, 1.31, 2.47, gold, BR)
			if rank >= 3:
				_plaque(a + Vector3(.0,.0,1.08), 1.69, jade, gold, true)
		var tip_point := curve[-1]
		push(tip_point, Vector3(0, 90, .0))
		ring(.0, .0, .0, 1.13, .67, 1.36, gold, BR)
		pop()
		if rank >= 2:
			var x := 3.74 if path != 2 else 6.43
			var p := curve[1]
			strip([p, p + Vector3(.0, s * 2.11, x * .53), p + Vector3(.0, s * 4.76, x * .44),
				p + Vector3(.0, s * 6.73, -.51)], 1.16, 1.19, jade, GEM, .57)
			box(p.x, p.y + s * 4.73, p.z + x * .47, 1.48, 1.67, 1.71, gold, BR, Vector3(0,0,45))
		joint(J.STRING, tip_point)
		link(tip_point, pull, .41, .44, HONEY, Finish.EYE)
		if s < 0:
			_chime(tip_point.x, tip_point.y - 1.11, tip_point.z, sash, 2.34)
	var arrows := 3 if path == 1 else 1
	for i in arrows:
		var offset := float([0,1,-1][i])
		joint(J.ARROW, grip)
		push(pull, Vector3(-offset * 11, 19 + offset * 4, 0))
		var n := 25.24 + rank * .91
		var w := 1.77 if path == 2 else 1.
		box(.0, .0, n * .5, 1.07 * w, 1.09 * w, n, gold, Finish.EYE)
		wedge(Vector3(0,0,n-3.17*w),Vector3(0,0,n+1.81),Vector2(1.61*w,3.77*w),Vector2(.23,.23),jade,GEM)
		wedge(Vector3(0,0,n-2.03*w),Vector3(0,0,n+1.81),Vector2(2.17*w,1.71*w),Vector2(.24,.23),HONEY,LIT)
		for s: int in [-1,1]:
			link(Vector3(.0, .0, n + 1.37), Vector3(.0, s * 2.43 * w, n - 3.31 * w), 1.14, 1.11, GOLD_LEAF, LIT)
			box(.0, s * 1.31 * w, 1.91, .94, 1.37 * w, 3.67, SILK if path != 1 else SKY, 0, Vector3(s * 27,0,0))
			box(.0, s * .97 * w, 4.11, .96, .91 * w, 2.39, SNOW, 0, Vector3(s * 31,0,0))
		tip(Vector3(.0, .0, n + 1.81))
		pop()

# Old orchard. A forked hand stretches a living sling across the body.
func _oak() -> void:
	var rise := (rank - 1) * 1.58
	var heartwood := UMBER if path != 2 else Color("3c3155")
	var rind := Color("a86031") if path != 2 else Color("51486d")
	var vein := Color("d78a3c") if path != 2 else Color("998aba")
	var bark := BARK if path != 2 else Color("28253b")
	var sap := GOLD_LEAF if path != 2 else AQUA
	var colors := [Color('293e28'),Color('4c6f20'),Color('759b26'),Color('9db831'),Color('c2dc42')]
	if path == 1: colors = [VELVET, CARMIN, VERMILION, ORANGE, GOLD_LEAF]
	if path == 2: colors = [LAGOON, TEAL, JADE, TURQUOISE, SEAFOAM]
	_earth(bark, rind, vein, colors)
	joint(J.BASE)
	slab(.0, 13.41, .0, 14.74, 15.76, 13.37, 2.74, bark)
	slab(-.91, 23.76 + rise * .41, -.47, 12.27, 17.33 + rise, 12.11, 2.54, heartwood)
	for i in 14:
		var a := i * 360. / 14.
		push(Vector3(.0, 0, 0), Vector3(.0,a,0))
		var spread := 3.77 + 1.16 * cos(i * 1.84)
		var vine: Array[Vector3] = [Vector3(-spread, 7.34, 9.94),
			Vector3(1.61 - spread, 14.16 + sin(i) * 1.91, 7.17),
			Vector3(.67, 19.16, 6.14), Vector3(1.41, 26.11 + rise, 6.63), Vector3(2.74, 31 + rise, 6.16)]
		strip(vine, 3.31, 3.37, heartwood if i % 3 == 0 else rind, 0, .83)
		var start := 1 + i % 2
		var end := mini(4, start + 1 + i % 3)
		var ridge: Array[Vector3] = []
		for k in range(start, end + 1):
			ridge.append(vine[k] + Vector3(-.71, .31, 1.44))
		strip(ridge, .87, .81, vein if i % 3 else heartwood)
		if rank >= 2 and i % 2:
			strip([vine[1] + Vector3(-1.47,.0,1.74), vine[2] + Vector3(-1.41,.0,1.57),
				vine[2] + Vector3(-2.41, 2.,1.34)], .59, .57, sap, LIT, .66)
		pop()
	# The tree's sap feeds its ammunition. A hollow on the reverse shows
	# the same colour as the loaded acorn, framed by two forked roots.
	push(Vector3(0,16.27,-8.74),Vector3(0,180,0))
	mask(0,.0,.0,8.2,10.41,2.41,1.91,bark)
	for s: int in [-1,1]:
		strip([Vector3(.0,4.67,1.27),Vector3(s*3.77,2.37,1.61),
			Vector3(s*4.34,-3.77,2.19),Vector3(s*2.11,-7.41,4.67)],1.94,2.06,rind,0,.71)
		_leaf(Vector3(s*2.17,3.71,1.67),Vector3(s*5.87,5.31,1.04),2.67,colors[1],colors[3])
	_honeywell(.0,1.44,vein,sap,bark)
	pop()
	push(Vector3(2.91,13.03,10.14),Vector3(0,9,-7))
	_honeywell(.0,1.31,vein,sap,bark)
	pop()
	_canopy(heartwood, rind, vein, colors, rise)
	_ancient_face(heartwood, rind, vein, sap, rise)
	_sling_arms(heartwood, rind, vein, colors, sap)
	_burning_seed(sap, colors)

func _honeywell(x:float,z:float,vein:Color,sap:Color,bark:Color)->void:
	joint(J.BASE)
	mask(x,-1.47,z,8.96,9.34,4.23,1.87,bark)
	var rim := COPPER if path!=2 else TEAL
	for s in [-1,1]:
		var cheek:=Vector3(x+s*4.37,.0,z+2.47)
		plume([Vector3(x,3.34,z+1.86),cheek,Vector3(x+s*4.11,-4.24,z+3.47),Vector3(x+s*6.13,-6.4,z+4.27)],
			[Vector2(2.27,2.36),Vector2(2.13,2.41),Vector2(2.67,2.53),Vector2(.71,1.1)],[vein,rim,vein])
	for i in 3:
		var u := x+(i-1)*1.61
		var h := .71 if i==1 else -.81
		ring(u,h,z+2.31,1.36,.51,1.17,rim,BR,6,PI/6.)
		box(u,h,z+2.44,1.97,1.89,.51,sap,LIT)
		var p:=Vector3(u,h-.81,z+2.91)
		joint(J.SAP_RILL,p)
		taper(p.x,p.y,p.z,Vector2(.81,.91),Vector2(.47,.46),1.44,HONEY if path!=2 else AQUA,LIT)
		joint(J.BASE)
		wedge(p,p+Vector3(0,-4.67-h,1.46),Vector2(.87,.71),Vector2(.44,.33),sap,GEM,Vector3.BACK)
	slab(x,-5.51,z+3.36,9.61,1.67,6.21,1.41,vein)
	slab(x,-4.51,z+3.51,8.17,.61,5.74,1.21,sap,GEM)

func _earth(bark: Color, rind: Color, vein: Color, colors: Array) -> void:
	joint(J.BASE)
	slab(.0, .84, .0, 29.71, 1.68, 29.71, 6.96, bark)
	slab(.0, 3.17, .0, 29.09, 4.34, 29.09, 7.41, UMBER)
	slab(.0, 5.31, .0, 28.42, .91, 28.39, 7.13, GOLD, BR)
	slab(.0, 6.34, .0, 27.06, 1.47, 27.06, 6.74, colors[0])
	for i in 8:
		push(Vector3.ZERO, Vector3(0, i * 45, 0))
		box(0, 3.37, 14.54, 9.41, 4.67, .97, GOLD, BR)
		box(0, 3.37, 15.11, 8.53, 3.99, .71, bark)
		_knot(Vector3(.0,3.34,15.64), 1.57, HONEY)
		box(2.99, 3.44, 15.61, .81, 2.17, .59, GOLD, BR)
		box(-2.99, 3.44, 15.61, .81, 2.17, .59, GOLD, BR)
		var root: Array[Vector3] = [Vector3(-3.61, 14.03 + i % 3, 4.91), Vector3(-2.39, 10.63, 9.34),
			Vector3(2.41, 8.03, 12.44), Vector3(5.81, 6.23, 14.39), Vector3(6.37, 2.39, 15.93),
			Vector3(7.47, .81, 16.77)]
		strip(root, 4.51, 4.67, bark, 0, .26)
		var trace: Array[Vector3] = []
		for k in root.size(): trace.append(root[k] + Vector3(.0, 1.36 - k * .11, .96))
		strip(trace, 2.63, 2.84, rind, 0, .36)
		link(trace[2]+Vector3(.0,1.11,.63),trace[3]+Vector3(.0,.67,.86),.91,1.14,vein)
		if i % 2 == 1:
			strip([root[2], Vector3(1.11, 7.,14.14), Vector3(1.34,4.23,16.33)],1.41,1.54,rind,0,.39)
		for k in 3:
			box(-1.77 + k * 1.91, 7.36 + .31 * (k%2), 11.37 - k * .84, 4.17, 2.71, 3.13, colors[1 + (i+k) % 3])
		if i % 2 == 0:
			_rosette(-.47, 9.21, 13.01, 1.11, SNOW, GOLD_LEAF)
		else:
			box(-.67, 9.81, 12.47, 1.67, 1.74, 1.61, colors[4], 0, Vector3(0,0,41))
		pop()

func _canopy(heartwood: Color, rind: Color, vein: Color, colors: Array, rise: float) -> void:
	var tufts := [Vector3(-17.74,36.63,-2.13), Vector3(16.61,41.71,-2.37),
		Vector3(-5.47,37.23,-10.16), Vector3(5.61,39.74,-9.61), Vector3(-8.37,43.17,1.33), Vector3(4.31,47.36,2.17)]
	if rank >= 2: tufts.append_array([Vector3(-15.71,40.21,-7.66), Vector3(14.16,42.17,-8.71), Vector3(1.87,46.61,-3.71)])
	if rank >= 3: tufts.append_array([Vector3(21.21,43.61,2.44), Vector3(-15.41,44.61,3.14), Vector3(-2.77,50.11,1.71)])
	if path == 1: tufts.append_array([Vector3(9.47,48.77,.27),Vector3(-9.47,49.21,-3.41)])
	if path == 2: tufts.append_array([Vector3(-19.56,39.61,-3.67),Vector3(19.41,38.77,-6.41)])
	for i in tufts.size():
		var p: Vector3 = tufts[i] + Vector3.UP * rise
		var start := Vector3(p.x * .16, 26.44 + rise, p.z * .21)
		var branch: Array[Vector3] = [start,start.lerp(p,.37)+Vector3(-2.73 * signf(p.x),.13,-1.77),
			start.lerp(p,.65)+Vector3(.41,-1.44,.73), p + Vector3(.31,-3.41,.0),p]
		joint(J.BOUGH,start)
		var knee:=start.lerp(p,.5)+Vector3(-signf(p.x)*2.19,-.41,1.17)
		plume([start,knee,p+Vector3(.0,-1.77,.0)],
			[Vector2(5.11,5.47),Vector2(4.53,4.67),Vector2(2.31,2.67)],[heartwood,rind])
		if i<2 or i==5:
			var tip_branch := Vector3(p.x*1.73,p.y+.71,p.z-2.15)
			var turn:=p.lerp(tip_branch,.61) - Vector3.UP*3.7
			plume([knee,turn,tip_branch],[Vector2(3.41,3.54),Vector2(2.17,2.57),Vector2(.71,.87)],[rind,heartwood])
			for k in 3:
				var leaf:=tip_branch + Vector3((k-1)*2,.0,(k-1)*.7)
				slab(leaf.x,leaf.y+k*.57,leaf.z,5.61,2.56+k*.61,5.23,1.09,colors[k+1])
				wedge(leaf,leaf+Vector3(-signf(p.x)*4.71,3.11,k*1.41),Vector2(3.11,1.93),Vector2(1.31,1.14),colors[mini(4,k+2)])
				_leaf(leaf,leaf+Vector3(signf(p.x)*(3.31+k),k+1.1,k-1.),1.87,colors[k+1],colors[4])

		strip([branch[1]+Vector3(.0,.0,.94), branch[2]+Vector3(.0,.0,1.11),branch[3]+Vector3(.0,.0,.93)], 1.64,1.47,rind,0,.71)
		if i < 4:
			var root := branch[2]
			var shoot := p + Vector3(signf(p.x)*(5.41+rank),-2.11,3.11)
			strip([root,shoot+Vector3(.0,-1.47,.0),shoot],1.71,1.41,rind,0,.57)
			for j in 3:
				var end := shoot+Vector3(signf(p.x)*(3.41-j*.61),1.11+j,1.91-j*1.77)
				_leaf(shoot,end,2.47,colors[0],colors[1])
			box(shoot.x,shoot.y-1.31,shoot.z,1.71,2.71,1.87,ORANGE)
			var tip_wood := p + Vector3(signf(p.x)*5.41,-.31,1.01)
			strip([root,root.lerp(tip_wood,.61)+Vector3(.41,-2.37,.37),tip_wood],1.91,2.,vein,0,.61)
		joint(J.BOUGH, branch[2])
		var f := (.97 if i < 6 else .81)+.041*rank
		var w := (9.97 + 2.47 * sin(i * 3.77)) * f
		var d := (10.63 + 1.37 * cos(i * 4.37)) * f
		push(p, Vector3(.0, 7. * (i % 4), .0))
		taper(0,.07,0,Vector2(.94*w,.83*d),Vector2(1.24*w,d),4.91,colors[0])
		slab(-.41,1.77,.4,w*1.26,4.83,d*1.16,2.67,colors[1])
		slab(.77,3.41,.13,w*.87,3.47,d*.74,1.31,colors[2])
		# Successive tiers follow the sun-facing side of the crown.
		for j in 5:
			var a:=TAU*(j*.2+i*.113)
			var reach:=Vector3(cos(a)*w*.36,4.54+1.11*cos(a-.61),sin(a)*d*.33)
			var leaf:=reach+Vector3(cos(a)*4.27,-2.17,sin(a)*4.27)
			wedge(reach-Vector3.UP*.27,leaf,Vector2(4.24,3.41),Vector2(3.07,2.37),
				colors[3 if j%2 else 2])
			box(reach.x,reach.y,reach.z,3.47,1.61+j%2,3.71,colors[4 if j%3==0 else 3])
		for k in 12:
			var a := TAU * k / 12.
			var y := sin(k * 4.67 + i * 3.47) * 2.33 + 1.11
			var c := clampi(int((y + 2.37) * .57) + k % 2, 1, 4)
			var x := cos(a) * .49 * w
			var z := sin(a) * .51 * d
			box(x, y, z, 2.77 + k % 2, 2.94 + i % 2, 2.81, colors[c])
			if k % 3 == 0:
				box(x + cos(a) * 1.97, y+.34, z + sin(a) * 1.81, 1.63,1.81,1.79,colors[mini(4,c+1)])
			if k % 5 == 0:
				box(x * .61, minf(y + 3.67, 5.11), z * .47, 2.44, 2.17, 2.47, colors[4 if k==0 else 3])
			if k % 4 == 2:
				var wisp := Vector3(x * .93, y - 1.31, z * .94)
				var end := wisp + Vector3(.61,-2.74-(i+k)%3,1.04)
				strip([wisp, wisp.lerp(end,.43)+Vector3(-.6,.0,.31), end],1.41,1.47,colors[1],0,.47)
				box(end.x,end.y+.43,end.z,1.36,1.13,1.44,colors[2])
		if i in [0,1,4,5,8,10,11]:
			push(Vector3(-.31,3.71,d*.65),Vector3(-31,5*i-27,16*i))
			_rosette(.0,.0,.0,1.67,PEARL,GOLD_LEAF)
			pop()
			_leaf(Vector3(1.17,1.61,d*.51), Vector3(4.63,3.61,d*.71),2.41, colors[2],colors[4])
		if i in [0,2,3,7,12,13]:
			push(Vector3(.14,2.31,-d*.59),Vector3(-24,180,21))
			_rosette(.0,.0,.0,1.31,PEARL,AQUA if path == 2 else GOLD_LEAF)
			pop()
		if path==1 and i in [1,4,6,8,9,11,13]:
			for k in 3:
				plume([Vector3(k*2-3,2,.0),Vector3(k*2+.3,7.77,1),Vector3(k*3-4,12.4-abs(k-1)*3.1,0)],
					[Vector2(3.81,3.63),Vector2(2.61,2.57),Vector2(.21,.31)],[VERMILION,ORANGE if k%2 else GOLD_LEAF],
					Finish.HOT)
		if path==2 and i in [0,1,3,4,6,8,9,11,13]:
			for k in 3:
				var a:=Vector3(2.23*(k-1),2.14,3.16)
				var spire:=Vector3(4.51*(k-1),9.3+3.19*(k%2),5.84)
				plume([a,spire.lerp(a,.36),spire],[Vector2(3.83,3.47),Vector2(3.17,2.91),Vector2(.16,.19)],
					[TEAL if k%2 else SKY,SEAFOAM if k%2 else AQUA],GEM)
		if rank >= 2 and (i < 3 or i == 5):
			_chime(1.11, -1.11, d * .29, SUN_GOLD if path != 2 else AQUA, 2.31)
		pop()

func _ancient_face(heartwood: Color, rind: Color, vein: Color, sap: Color, rise: float) -> void:
	push(Vector3(-.87, 31.31 + rise, 4.11), Vector3(-9,1,0))
	joint(J.OAK_HEAD)
	slab(.0,.0,.0,14.14,10.63,12.11,2.67,heartwood)
	mask(.0,.36,5.11,12.01,9.71,3.47,2.4,rind)
	for s: int in [-1,1]:
		joint(J.OAK_HEAD)
		push(Vector3(s*3.94, .87,6.11), Vector3(0,s*22,s*12))
		mask(.0,.0,.0,5.61,4.41,2.74,1.13,BARK)
		joint(J.OAK_EYE)
		box(-s*.31,.0,1.39,3.37,2.66,.71, TEAL, GEM)
		box(-s*.39,.01,1.74,2.63,2.33,.71, AQUA,LIT)
		box(-s*.67,.21,2.12,1.31,1.44,.54,IVORY,CORE)
		joint(J.OAK_HEAD)
		strip([Vector3(-s*2.57,1.34,1.73),Vector3(s*1.11,2.33,2.31),
			Vector3(s*3.14,2.47,1.61),Vector3(s*4.36,4.07,.67)], 1.93,2.21,SNOW,PELT,.43)
		pop()
		strip([Vector3(s*5.31, .0, 3.47), Vector3(s*9.37,.67,2.81),Vector3(s*12.54,1.57,.27),
			Vector3(s*13.61,3.27,-.41)],2.44,3.01,vein,0,.43)
		strip([Vector3(s*5.37,-.43,4.31),Vector3(s*8.74,.21,3.91),Vector3(s*11.41,.61,2.74)],.87,.81,sap,LIT,.39)
		# Each curl is attached to the lip, so the tips can flutter on release.
		var p := Vector3(s*.67,-1.87,8.11)
		joint(J.OAK_BEARD,p)
		plume([p,Vector3(s*3.17,-2.21,9.43),Vector3(s*6.17,-4.11,10.11),Vector3(s*8.77,-4.53,9.67),
			Vector3(s*10.61,-2.91,8.41),Vector3(s*9.77,-1.87,8.74)],
			[Vector2(1.94,1.81),Vector2(3.41,3.37),Vector2(2.73,2.81),Vector2(1.94,2.41),
			Vector2(1.11,1.41),Vector2(.16,.27)],[IVORY,PEARL,SNOW,LINEN,IVORY],PELT)
		plume([p,Vector3(s*3.14,-3.16,10.61),Vector3(s*5.44,-4.91,11.31),Vector3(s*8.73,-5.01,10.81)],
			[Vector2(1.71,1.41),Vector2(1.93,1.36),Vector2(1.56,1.61),Vector2(.11,.17)],[SNOW],PELT)
	joint(J.OAK_HEAD)
	box(.0,-.16,7.17,2.31,3.31,2.13,vein)
	mask(.0,-.91,8.61,3.01,2.81,2.33,.79,OAK)
	box(.0,-3.47,7.34,4.01,1.93,1.33,BARK)
	box(.0,-4.31,7.74,2.84,.73,1.11,vein)
	for i in range(-2,3):
		var p := Vector3(i*1.33,-4.37,6.34)
		var end := p + Vector3(i*.67 + .83, -7.81 + absf(i)*1.73 - rank*.61, 2.44)
		joint(J.OAK_BEARD,p)
		plume([p,p.lerp(end,.54)+Vector3(-1.17,.31,1.17),end+Vector3(.61,-.73,1.87),end+Vector3(2.21,.31,2.81)],
			[Vector2(2.51,3.57),Vector2(3.17,2.83),Vector2(1.47,1.81),Vector2(.29,.33)],
			[LINEN if i%2 else PEARL,IVORY if i%2 else SNOW,IVORY],PELT)
	if rank >= 2:
		joint(J.OAK_HEAD)
		_plaque(Vector3(.0,4.14,6.73), 2.74, sap, HONEY)
		for s: int in [-1,1]:
			link(Vector3(.0,4.01,6.73),Vector3(s*6.31,4.93,4.61),1.03,1.26,GOLD_LEAF,BR)
	if rank >= 3:
		for s: int in [-1,1]:
			strip([Vector3(s*5.47,3.66,4.97),Vector3(s*7.47,5.73,6.47),Vector3(s*8.61,9.73,6.44),
				Vector3(s*7.74,11.76,6.41)], 1.76,2.03,GOLD_LEAF,BR,.31)
	pop()

func _sling_arms(heartwood: Color, rind: Color, vein: Color, colors: Array, sap: Color) -> void:
	for s: int in [-1,1]:
		var shoulder := Vector3(s*7.01, 23.11, .3)
		var elbow := Vector3(s*20.71, 18.23 if s>0 else 21.73, 9.71)
		var finger := Vector3(20.23,25.31,22.11) if s>0 else Vector3(-9.14,20.61,14.91)
		var wrist := finger.lerp(elbow,.21)
		joint(J.SLING if s>0 else J.THUMB,shoulder)
		strip([shoulder,shoulder.lerp(elbow,.49)+Vector3(s*.81,.77,-.61),elbow,elbow.lerp(wrist,.5)+Vector3(.41,-1.16,.31),wrist],
			5.7,6.21,heartwood,0,.81)
		for k in 5:
			var a := k*TAU/5
			var offset := Vector3(s*cos(a),sin(a),.0)*2.43
			strip([shoulder+offset,elbow+offset,wrist+offset],2.46,2.71,rind if k%2 else vein,0,.88)
			if rank >= 2:
				link(elbow+offset*1.43,wrist+offset*1.31,.71,.73,sap,Finish.EYE)
		for k in 4:
			var cuff:=Vector3(-.61,(k-1.5)*1.67,3.03 if k in [1,2] else 2.21)
			var hilt:=elbow.lerp(wrist,.46)+cuff+Vector3(-.23,-1.03,.57)
			plume([elbow+cuff,hilt,wrist+cuff*.83],
				[Vector2(1.43,1.17),Vector2(1.33,1.31),Vector2(.67,.97)],
				[heartwood if k%2==0 else vein,rind if k%2==0 else vein],Finish.LACQUER,Vector3.UP)
		for p: Vector3 in [shoulder,elbow]:
			for i in 5:
				var a:=PI*(i*.21+.07)
				var v:=p+Vector3(s*cos(a)*4.13,sin(a)*3.31,.14)
				box(v.x,v.y,v.z,3.47,2.44,4.14,colors[1+(i%3)])
				if i<2 or i==4:
					var down:=Vector3(s*1.11,-5.31-i%2,1.87)
					plume([v,v+Vector3(s*1.33,-2.47,1.11),v+down,v+down+Vector3(-s*1.21,-2.11,.73)],
						[Vector2(2.41,2.17),Vector2(2.31,2.11),Vector2(1.57,1.83),Vector2(.61,.64)],[colors[2],colors[3],colors[2]])
					_leaf(v+down*.61,v+down+Vector3(s*2.13,-1.31,2.16),1.94,colors[2],colors[4])
		if rank >= 3:
			push(elbow,Vector3(-21,s*39,s*-11))
			for i in 3:
				var b := Vector3(s*1.41,i*1.87,-2.17+i*.43)
				var v := b + Vector3(s*(8.21-i*.81),3.74+i*1.36,-3.61)
				_petal(b,v,2.77,colors[0],colors[2],colors[4],1.89)
			_plaque(Vector3(s*2.17,.31,3.81), 3.66, sap, GOLD_LEAF)
			pop()
		slab(finger.x,finger.y,finger.z,5.36,5.33,5.73,1.37,rind)
		if s < 0:
			for i in 3:
				var knuckle := finger + Vector3(1.73,1.74*(i-1),1.47)
				strip([knuckle+Vector3(-1.47,.0,.0),knuckle+Vector3(1.01,.0,1.73),knuckle+Vector3(2.77,.0,1.18)],
					1.63,1.61,vein if i%2 else rind,0,.84)
			link(finger+Vector3(-1.11,2.44,1.11),finger+Vector3(2.06,2.81,2.17),1.81,2.11,SAND)
		else:
			for i in 3:
				var v := finger + Vector3(1.47*(i-1),1.11,1.96)
				strip([v, v+Vector3(.21,2.07,1.41),v+Vector3(-.77,3.14,.71)],1.67,1.79,rind,0,.73)
			for sign_x: int in [-1,1]:
				var peak := Vector3(20.04+sign_x*5.81,32.51,22.41)
				strip([finger, finger.lerp(peak,.51)+Vector3(sign_x*1.61,.0,.77),peak,peak+Vector3(sign_x*.27,2.47,-.64)],
					2.17,2.34,vein,0,.73)
				box(peak.x,peak.y,peak.z,2.61,2.44,2.67,colors[2])
				_leaf(peak, peak+Vector3(sign_x*3.47,1.31,.73),2.17,colors[1],colors[4],1.14)
	for s: int in [-1,1]:
		var tip_point := Vector3(20.04+s*5.81,32.51,22.41)
		var pull := Vector3(-6.47,20.61+s*.6,17.11)
		joint(J.CORD,tip_point)
		link(tip_point,pull,.97,1.03,colors[0])
		for i in 9:
			var pos := tip_point.lerp(pull, (i+.37)/9.)
			box(pos.x,pos.y+.34,pos.z+.37,.81,.56,.77,colors[3],0,Vector3(0,16,-28))

func _burning_seed(sap: Color, colors: Array) -> void:
	var seed := Vector3(20.04,32.51,22.41)
	joint(J.ACORN,seed)
	tip(seed)
	push(seed, Vector3(-4,7,-14))
	var f := 1.19+.11*(rank-1)
	slab(.0,.0,.0,5.81*f,4.51*f,5.81*f,1.34*f,ORANGE if path!=2 else TEAL,GEM)
	slab(.0,-1.73*f,.0,4.81*f,3.84*f,4.81*f,1.13*f,sap, LIT)
	box(.0,-3.71*f,.0,2.41*f,1.31*f,2.41*f,LEMON if path!=2 else AQUA,CORE)
	slab(.0,1.81*f,.0,6.73*f,1.74*f,6.73*f,1.83*f,COPPER,BR)
	slab(.0,2.94*f,.0,5.73*f,1.33*f,5.73*f,1.37*f,OAK)
	box(.0,3.47*f,.0,3.77*f,1.34*f,3.81*f,GOLD)
	var root := Vector3(.0,3.67*f,.0)
	var stem := root + Vector3(-.47,1.83,.0)
	strip([root, stem,stem+Vector3(-1.11,.67,.41)],.89,.96,BARK)
	_leaf(stem,stem+Vector3(5.76,2.71,.36),3.11,colors[2],colors[4],1.24)
	_leaf(stem,stem+Vector3(-3.91,3.54,-.71),2.67,colors[1],colors[3],1.14)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		box(.0,1.81*f,3.37*f,1.33*f,1.31*f,.79,[HONEY, GOLD][i%2],BR,Vector3(.0,.0,45))
		taper(.0,-.61*f,2.53*f,Vector2(1.11*f,1.07),Vector2(2.14*f,1.27),3.81*f,GOLD_LEAF if path!=2 else SKY,LIT,Vector3(19,0,0))
		if i%2==0:
			box(.0,-.71*f,3.31*f,1.11*f,1.17*f,.86,LEMON,CORE,Vector3(0,0,45))
		if path == 2:
			_petal(Vector3(0,.81*f,2.81*f),Vector3(0,6.43*f,4.36*f),2.31,TEAL,SKY,AQUA)
		pop()
	pop()
	for i in (3+rank*2):
		var a := TAU*i/(3.+rank*2.)
		var p := seed + Vector3(cos(a)*3.67*f, 1.21 + (i%3)*1.77, sin(a)*2.57*f-1.31)
		joint(J.WATER,seed)
		box(p.x,p.y,p.z,.41+.21*f,1.21+(i%2)*1.39,.73,LEMON if i%2 else sap,LIT,Vector3(0,0,-19))
		if path == 1:
			box(p.x,p.y+2.47,p.z,.8,1.3,.87,FIRE,LIT)
		if rank >= 2:
			var v := Vector3(cos(a)*17.41,40.01+i*.57,sin(a)*14.11)
			joint(J.POLLEN,v)
			_leaf(v,v+Vector3(3.17,-.73,1.43),1.47,colors[2],colors[4])

# The winter spirit leaves a gap between her feet and the chalice.
# Her wings, crystal, hair and open hand all share a moving flight centre.
func _nixie() -> void:
	var palette := [Color("222962"),Color("176489"),Color("514abc"),Color("8589f9"),Color("46d4ff"),ICE,MOON]
	if path == 1: palette = [Color("3a427d"),Color("146698"),Color("2388de"),Color("3acdfa"),AQUA,SEAFOAM,MOON]
	if path == 2: palette = [Color("651f79"),Color("6752a7"),Color("9455cf"),Color("f985ef"),Color("ffadf2"),Color("ffe3fc"),SNOW]
	var lift := (rank-1)*1.41
	_winter_vines(palette,lift)
	var heart := Vector3(.0,38.43+lift,.21)
	joint(J.NIXIE,heart)
	push(heart)
	var shell := Color("f6e6f8")
	var pearl: Color = palette[6]
	var lace: Color = palette[5]
	for s: int in [-1, 1]:
		var hip:=Vector3(s*1.27,-1.41,.0)
		var knee:=hip+Vector3(-.64-s*.77,-3.81+s*.47,1.34-s*1.63)
		var foot:=knee+Vector3(-.94+s*.87,-4.17+s*.87,-3.36-s*1.06)
		joint(J.NIXIE_BOOT,hip)
		plume([hip,knee,foot,foot+Vector3(.0,-1.86,1.17)],
			[Vector2(2.31,2.01),Vector2(1.59,1.66),Vector2(1.11,1.06),Vector2(.71,.73)],
			[lace,palette[3],palette[4]],GEM,Vector3.RIGHT)
		wedge(foot,foot+Vector3(s*.36,2.87,-2.61),Vector2(1.33,1.47),Vector2(.23,.21),lace,GEM)
	joint(J.NIXIE)
	taper(0,-1.11,.0,Vector2(5.47,4.33),Vector2(4.71,3.77),3.74,palette[2])
	taper(0,1.47,.0,Vector2(4.41,3.84),Vector2(6.37,4.37),3.17,palette[3])
	slab(.0,3.07,.0,5.87,1.11,4.21,.87,lace)
	slab(.0,4.17,.0,2.71,3.13,2.81,.47,shell)
	for i in 7:
		push(Vector3.ZERO,Vector3(0,(i+.5)*360./7.,0))
		var p := Vector3(.0,.61,1.54)
		joint(J.NIXIE_HAIR,p)
		var hem:=Vector3(.77,-5.21-i%2,4.69+1.27*(i%2))
		plume([p,Vector3(.0,-2.71,2.97),hem,hem+Vector3(.0,.57,1.81)],
			[Vector2(1.93,.83),Vector2(3.76,1.71),Vector2(1.84,1.07),Vector2(.19,.31)],
			[palette[2],palette[3] if i%2 else palette[4],pearl],GEM,Vector3.RIGHT)
		pop()
	joint(J.NIXIE)
	slab(.0,.37,.0,5.86,1.01,4.43,.84,CHROME,BR)
	_plaque(Vector3(0,.37,2.49),1.57,AQUA,ICE)
	# A fan of folded glass blades with one travelling wave across each wing.
	for s: int in [-1,1]:
		var n := 4 if rank==1 else 5 if rank==2 else 6
		for i in n:
			var u:=float(i)/(n-1)
			var root:=Vector3(s*1.37,1.61+u*2.17,-1.73)
			var reach:=15.31+rank*1.03+u*3.11-4.31*(1.-u)*(1.-u)
			var tip_y:=-6.73+u*(17.11+rank*.66)
			if path==1: reach+=4.87*sin(u*PI)+2.31
			if path==2: tip_y+=1.61*(i%2)
			var end:=Vector3(s*reach,tip_y,-5.31-u*1.37)
			var rib:=root.lerp(end,.47) + Vector3(.03*s,-.37,.71)
			var broad:=end.lerp(rib,.51)+Vector3(.03*s,.67,.81)
			var point:=end+Vector3(s*1.81,.73+u*1.21,-.17)
			joint(J.NIXIE_WING,root)
			var width:=5.11+1.23*sin(PI*u)
			plume([root,rib,broad,point],
				[Vector2(1.91,1.54),Vector2(width,2.11),Vector2(width*.83,1.93),Vector2(.21,.27)],
				[palette[2],palette[3] if i%2==0 else palette[4],lace if i%2 else palette[4]],GEM)
			plume([root+Vector3.BACK*.77,rib+Vector3.BACK*1.17,broad+Vector3.BACK*.91,point],
				[Vector2(.14,.21),Vector2(.46,.61),Vector2(.37,.57),Vector2(.11,.17)],
				[palette[4],lace,pearl],Finish.EYE)
			var lobe:=broad+Vector3(-s*width*.27,width*.34,.0)
			wedge(rib+Vector3(0,.0,.41),lobe,Vector2(.46,.41),Vector2(.54,.61),palette[5],GEM)
			if rank>=3:
				_dewdrop(broad+Vector3.BACK,1.03,palette[2],lace)
			if i==n-1 or (path==1 and i==0):
				var curl:= -1. if i==0 else 1.
				plume([broad,point,point+Vector3(s*.47,curl*2.46,-1.11),point+Vector3(-s*2.41,curl*2.77,-1.31)],
					[Vector2(1.13,1.21),Vector2(.89,1.11),Vector2(.71,.83),Vector2(.21,.27)],[lace,pearl],GEM)
			if path==2 and i%2:
				_dewdrop(point+Vector3(s*2.47,1.81,-1.73),1.91,palette[2],palette[5])
		var shoulder := Vector3(s*2.17,2.11,.21)
		var wrist := Vector3(s*10.14, 4.91 if s>0 else -.36, 7.11 if s>0 else 4.67)
		var elbow := shoulder.lerp(wrist,.51)+Vector3(s*1.03,-.83,.0)
		joint(J.NIXIE_HAND, shoulder)
		strip([shoulder, elbow, wrist],1.77,1.83,shell,0,.77)
		along(shoulder,elbow)
		mask(.0,.0,-.41,3.33,3.17,2.43,.81,palette[4],GEM)
		mask(.0,.0,.63,3.44,3.37,.84,.81,pearl)
		pop()
		along(elbow,wrist)
		mask(.0,.0,.41,2.44,2.47,2.44,.57,palette[3])
		mask(.0,.0,1.36,2.71,2.74,.67,.54,lace,Finish.EYE)
		pop()
		slab(wrist.x, wrist.y,wrist.z,2.31,1.11,2.67,.49,shell)
		for i in 3:
			var p := wrist+Vector3((i-1)*.69,.16,.41)
			link(p,p+Vector3(s*.39,.67,1.51-.19*absi(i-1)),.59,.57,pearl)
		if s>0:
			joint(J.NIXIE_GEM,shoulder)
			var crystal := wrist + Vector3(.0,4.46,1.41)
			_dewdrop(crystal,2.16+rank*.23,palette[4],pearl)
			tip(crystal)
			for j in 4:
				var a := j*PI*.5
				var p := crystal + Vector3(cos(a)*4.11, sin(a)*1.67,sin(a)*4.11)
				box(p.x,p.y,p.z,1.31,1.67,1.24,pearl,CORE,Vector3(0,0,45))
				link(p,crystal+Vector3(cos(a)*1.71,-2.61,sin(a)*1.71),.92,.91,palette[2],GEM)
	_nixie_head(palette,shell)
	pop()

func _dewdrop(center:Vector3, r:float, color:Color, top:Color) -> void:
	push(center, Vector3(0,32,0))
	var low:=Vector3(0,-1.63*r,0)
	var high:=Vector3(0,1.91*r,0)
	for i in 6:
		var a:=i*TAU/6.
		var b:=a+PI/3.
		var p:=Vector3(cos(a)*r,-.11*r,sin(a)*r)
		var q:=Vector3(cos(b)*r,-.11*r,sin(b)*r)
		panel(p,q,high,high,.11*r,color.lerp(top,.13 if i%2 else .53),GEM)
		panel(p,q,low,low,.11*r,color.lerp(top,.27 if i%2 else .0),GEM)
	wedge(Vector3(-.36*r,-.1*r,.86*r),Vector3(-.11*r,r,.47*r),
		Vector2(.27*r,.17*r),Vector2(.13*r,.14*r),top,LIT)
	pop()

func _winter_vines(palette:Array,lift:float) -> void:
	joint(J.BASE)
	slab(.0,.67,.0,21.71,1.34,21.71,4.47,palette[0])
	slab(.0,2.01,.0,19.37,1.47,19.37,4.16,palette[1])
	var h := 17.11 + lift
	slab(.0,h*.53,0.,8.33,h-1.74,8.33,2.1,palette[0])
	for i in 5:
		var strand:Array[Vector3] = []
		for k in 10:
			var u := k/9.
			var r := 4.61 + sin((u+.25)*TAU)*1.11
			var a := i*TAU/5. + 3.41*u
			strand.append(Vector3(sin(a)*r,2.41+(h-3.11)*u,cos(a)*r))
		var cuts:Array[Vector2]=[]
		for k in strand.size(): cuts.append(Vector2(3.51+sin(k*.87)*.61,3.41))
		plume(strand,cuts,[palette[5] if i%2 else palette[1]],GEM,Vector3.UP)
		var thread:Array[Vector3]=[]
		for p in strand: thread.append(Vector3(p.x*1.34,p.y,p.z*1.34))
		strip(thread,.66,.73,palette[4] if i%2 else palette[6],GEM,.74)
	for i in 6:
		push(Vector3.ZERO,Vector3(.0,i*60.,.0))
		joint(J.BASE)
		_leaf(Vector3(.0,2.04,4.67),Vector3(1.81,1.61,14.37),5.37,palette[1],palette[3],1.63)
		for k in 3:
			var p := Vector3(.0,1.83,9.63)
			_petal(p,p+Vector3((k-1)*3.27,4.31+2.11*(k%2),1.61),3.46,palette[2],palette[3],palette[5],2.41)
		if i%2: _rosette(2.31,2.64,12.37,.91,PEARL,palette[4])
		var vine := Vector3(.0,h-1.03,7.11)
		strip([Vector3(.0,h-6.73,3.41),Vector3(.0,h-2.27,5.87),vine,
			vine+Vector3(.0,.0,4.61),vine+Vector3(.0,-1.11,6.81),vine+Vector3(.0,-2.81,6.74)],
			1.83,1.97,palette[1],0,.39)
		joint(J.CHIME,vine+Vector3(.0,-1.33,6.83))
		_dewdrop(vine+Vector3(.0,-4.31,6.74),1.41,palette[4],palette[6])
		pop()
	joint(J.BODY)
	slab(.0,h-.4,.0,15.31,3.37,15.33,3.17,palette[1])
	slab(.0,h+1.21,.0,13.61,2.11,13.47,3.13,palette[4], LIT)
	for i in 9:
		push(Vector3.ZERO,Vector3(.0,i*40.,.0))
		var p := Vector3(.0,h-.34,3.11)
		joint(J.NIXIE_PETAL,p)
		var end := Vector3(.0,h+9.81+(i%2)*1.21,14.43)
		var keel:=Vector3(.0,h+2.47,11.31)
		var peak:=end.lerp(keel,.47)+Vector3(0,.0,1.69)
		var width:=5.11 if path!=1 else 5.77
		for sign_x in [-1,1]:
			var mid:=keel+Vector3(width*sign_x,1.17,-1.81)
			var shoulder:=peak+Vector3(sign_x*width*.67,.83,-1.33)
			panel(p,keel,mid,mid,1.21,palette[0],GEM)
			panel(keel,mid,shoulder,peak,1.13,palette[2] if sign_x>0 else palette[3],GEM)
			panel(peak,shoulder,end,end,1.06,palette[3],GEM)
			plume([mid,shoulder,end],[Vector2(.71,.71),Vector2(.81,.81),Vector2(.24,.31)],
				[palette[5],palette[6]],Finish.EYE)
			wedge(keel,shoulder,Vector2(.67,.56),Vector2(.21,.29),palette[4],GEM)
		plume([p,keel,peak,end],[Vector2(.84,1.14),Vector2(.73,1.51),Vector2(.41,1.69),Vector2(.13,.31)],
			[palette[1],palette[4],palette[5]],GEM,Vector3.RIGHT)
		if rank>=2:
			var root:=p+Vector3(0,.71,.71)
			plume([root,root+Vector3(.0,4.03,2.81),root+Vector3(.0,7.74+float(i%2),5.87)],
				[Vector2(1.74,3.37),Vector2(2.44,5.17),Vector2(.11,.21)],[palette[3],palette[4]],GEM,Vector3.RIGHT)
		pop()
	# A tilted orbit passes behind the wings and across the open chalice.
	# The compact shards keep the caster's silhouette clear during a cast.
	var count := 7 if path == 1 else 5 if path == 2 else 2 + rank
	for i in count:
		var a := TAU * i / count + .73
		var anchor := Vector3(cos(a)*19.3, h+18.81, sin(a)*19.3)
		if _portable:
			joint(J.MAGIC_ORBIT,Vector3(.0,anchor.y,.0))
		else:
			joint(J.NIXIE_PETAL,anchor)
		push(anchor,Vector3(21, -rad_to_deg(a), 24))
		_dewdrop(Vector3.ZERO,1.77 if path!=2 else 2.21,palette[2],palette[4])
		plume([Vector3(.0,.0,.0),Vector3(.0,.3,2.74),Vector3(.0,.71,5.71),Vector3(.0,1.37,7.87)],
			[Vector2(.43,.67),Vector2(.63,.91),Vector2(.47,.53),Vector2(.07,.11)],
			[palette[3],palette[4],palette[5]],GEM,Vector3.UP)
		pop()

func _nixie_head(palette:Array,skin:Color) -> void:
	push(Vector3(.0,9.31,.0),Vector3(-7,7,-5))
	joint(J.NIXIE)
	for s: int in [-1,1]:
		for i in range(1+mini(rank,3)):
			var p := Vector3(s*4.11,3.41-i*1.41,.31)
			var end := p+Vector3(s*(4.11+i*.74),3.41-i*.61,-3.71)
			_petal(p,end,2.31,palette[3],palette[5],ICE)
			box(end.x,end.y,end.z,1.17,1.17,1.17,ICE,GEM,Vector3(0,0,45))
	slab(.0,.0,.0,10.83,8.67,9.47,1.93,skin)
	mask(.0,-.31,3.74,10.13,8.67,3.51,1.53,skin)
	slab(.0,1.73,-1.31,12.23,8.31,9.77,2.31,palette[3])
	slab(.0,4.94,.0,10.67,3.33,9.67,1.83,palette[5])
	for i in range(-2,3):
		var p := Vector3(i*1.71,4.23,-1.97)
		joint(J.NIXIE_HAIR,p)
		var end := Vector3(i*2.11,-5.37-1.43*(i%2),-9.17)
		plume([p,p.lerp(end,.45)+Vector3(.17*i,1.36,-1.73),end,
			end+Vector3(.61,-2.61,-3.31),end+Vector3(1.31,-1.61,-5.41)],
			[Vector2(3.13,2.47),Vector2(3.17,2.64),Vector2(2.84,2.31),Vector2(1.71,1.43),Vector2(.17,.23)],
			[palette[3 if i%2 else 5],palette[3 if i%2 else 4],palette[5]],Finish.PORCELAIN,Vector3.RIGHT)
	joint(J.NIXIE)
	box(.17,-2.44,5.54,1.71,.61,.39,INDIGO)
	box(.34,-2.71,5.56,1.17,.37,.37,ROSE)
	for s: int in [-1,1]:
		joint(J.NIXIE)
		strip([Vector3(s*4.63,-.49,.49),Vector3(s*7.31,.11,.51),Vector3(s*9.61,2.44,-.87)],
			2.31,2.61,skin,0,.39)
		box(s*6.71,.13,1.71,1.77,.83,.61,PETAL,0,Vector3(0.,0.,s*19))
		box(s*5.11,-1.66,3.63,1.91,.63,.61,PETAL)
		var eye := Vector3(s*2.71,-.16,5.41)
		joint(J.NIXIE_EYE,eye)
		box(eye.x,.0,eye.z,2.36,3.11,.84,NAVY)
		box(eye.x-s*.19,-.37,5.91,1.81,2.19,.54,INDIGO,GEM)
		box(eye.x,-.96,6.21,1.73,.77,.41,COOL,LIT)
		box(eye.x-s*.26,.49,6.21,.83,.94,.42,MOON,LIT)
		box(eye.x+s*.31,1.44,5.96,3.21,.73,.67,INDIGO,0,Vector3(0.,0.,s*21))
		joint(J.NIXIE)
		plume([Vector3(s*.41,5.73,3.44),Vector3(s*2.61,4.49,5.41),Vector3(s*5.21,2.47,4.63),
			Vector3(s*5.68,-1.81,4.71),Vector3(s*4.73,-3.77,5.41)],
			[Vector2(3.31,3.17),Vector2(2.87,3.04),Vector2(2.04,2.37),Vector2(1.61,1.91),Vector2(.31,.44)],
			[palette[5],palette[4],palette[5]],Finish.PORCELAIN)
		for i in 3:
			var p := Vector3(s*(4.87-.73*i),2.31-i*1.06,1.31-2.87*i)
			joint(J.NIXIE_HAIR,p)
			strip([p,p+Vector3(s*1.91,-2.84,-1.03),p+Vector3(s*2.73,-4.83,-5.81),
				p+Vector3(s*1.44,-6.77,-9.44),p+Vector3(s*.47,-6.41,-11.61)],2.36,2.24,palette[3+i],Finish.PORCELAIN,.44)
		joint(J.NIXIE)
		_rosette(s*5.17,3.34,2.77,.91,palette[4],SNOW)
		var n := 3 if rank >= 3 else 2
		for i in n:
			var p := Vector3(s*(.86+i*1.67),3.97,3.37-i)
			var end := p+Vector3(s*(1.41+i*1.81),2.73+rank*1.01,-3.14-i*1.41)
			_petal(p,end,2.41,palette[2],palette[4],palette[6])
	_plaque(Vector3(.0,3.76,5.37),2.11,palette[4],palette[6])
	pop()

func _sunflower() -> void:
	var y := 32.71+rank*1.61
	var bark := Color("9d5428")
	var amber := Color("ffb509")
	var sun := Color("ffe22e")
	var tip_color := Color("fff5a3")
	var deep := Color("cd6307")
	if path == 1:
		deep = VELVET
		amber = VERMILION
		sun = GOLD_LEAF
	if path == 2:
		deep = Color("942d4e")
		amber = ROSE
		sun = PETAL
		tip_color = PEARL
	_hive()
	joint(J.BODY)
	var stem:Array[Vector3] = [Vector3(.0,6.14,.0), Vector3(-1.76,12.83,1.21),Vector3(.0,18.44,.0),
		Vector3(2.47,24.13,-2.41),Vector3(.0,y,-2.16)]
	plume(stem,[Vector2(5.21,4.77),Vector2(4.67,4.51),Vector2(4.36,4.44),Vector2(3.97,4.17),Vector2(3.41,3.91)],[SPRUCE,FOREST,HERB])
	var ridge:Array[Vector3]=[]
	for p in stem: ridge.append(p+Vector3(.74,.11,1.71))
	strip(ridge,.87,1.13,APPLE)
	strip([Vector3(1.47,8.91,-1.97),Vector3(.47,15.54,-1.67),
		Vector3(2.54,22.11,-4.47),Vector3(.77,y-3.71,-9.41)],1.13,1.24,BARK,0,.53)
	push(Vector3(.0,9.16,.0),Vector3(90,0,0))
	ring(.0,.0,.0,3.71,1.37,1.77,GOLD_LEAF,BR)
	pop()
	for s: int in [-1,1]:
		for i in 2:
			var start := Vector3(.0,10.67+i*4.14,.41)
			var end := start + Vector3(s*(14.21+i*3.11),2.13+i*1.73,6.41-i*12.31)
			joint(J.SUN_LEAF,start)
			strip([start,start.lerp(end,.41)+Vector3(.0,-.93,.0),end],2.63,2.74,HERB,0,.34)
			var f := start.lerp(end,.37)
			var bud := f.lerp(end,.71)
			for j in mini(rank,2):
				var flower:=bud+Vector3(s*(.67+j*2.41),2.47+j*.21,1.41-j*2.37)
				link(bud,flower,1.06,1.11,FOREST)
				push(flower,Vector3(-47-13*j,9,23*j))
				_rosette(0,0,0,1.01,PEARL if j==0 else amber,amber if j==0 else PEARL)
				pop()
			var point:=end+Vector3(s*4.67,-1.47,.77)
			var mid:=f.lerp(point,.43)+Vector3.UP*1.96
			plume([f,mid,end,point],[Vector2(2.74,1.61),Vector2(9.31,2.23),Vector2(6.11,1.83),Vector2(.31,.44)],
				[FOREST,HERB,APPLE],Finish.LACQUER,Vector3.UP)
			plume([f+Vector3.UP,mid+Vector3.UP,end+Vector3.UP,point],
				[Vector2(.93,.67),Vector2(.73,.61),Vector2(.54,.51),Vector2(.21,.21)],[APPLE,MEADOW],Finish.LACQUER,Vector3.UP)
			for j in 3:
				var v := f.lerp(end,.23*j+.11)
				for k: int in [-1,1]:
					link(v+Vector3(.0,.79,.0),v+Vector3(s*1.71,.07,k*2.54),.47,.53,MEADOW)
			if i == 0:
				push(f.lerp(end,.63)+Vector3(.0,1.84,.0),Vector3(-71,0,s*17))
				_rosette(0,0,0,1.21,PEARL,amber)
				pop()
	push(Vector3(0,y,.0), Vector3(-12,0,-4))
	joint(J.SUN_HEAD)
	mask(.0,.0,-2.34,16.21,16.14,6.37,3.74,FOREST)
	for i in 9:
		push(Vector3(0,0,-5.41),Vector3(0,0,i*40.))
		_petal(Vector3(.0,1.37,-.27),Vector3(.0,13.67,2.41),4.31,SPRUCE,HERB,APPLE)
		pop()
	push(Vector3(0,0,-6.13),Vector3(0,180,0))
	# Spring-loaded focusing barrel, driven by a wheel on the back.
	mask(.0,.0,.0,13.71,13.71,3.21,3.63,BARK)
	ring(.0,.0,1.11,6.83,1.34,3.23,GOLD_LEAF,BR,12)
	for i in 6:
		push(Vector3.ZERO,Vector3(.0,.0,i*60+17))
		box(.0,6.67,2.33,2.34,2.31,1.67,UMBER,BR)
		box(.0,6.67,3.21,1.33,1.57,.74,HONEY,BR)
		box(.0,6.67,3.83,.48,.77,.71,FLINT,FE)
		pop()
	joint(J.SUN_GLASS)
	push(Vector3.ZERO,Vector3(90,0,0))
	casing(1.14,3.77,5.11,4.81,1.31,HEMATITE,FE)
	casing(3.31,4.39,4.81,4.81,1.31,amber,BR)
	casing(4.11,7.57,4.17,3.43,1.44,AQUA if path!=2 else LILAC,GEM)
	casing(7.11,8.47,3.67,3.36,1.14,GOLD_LEAF,BR)
	casing(8.01,10.36,2.91,2.91,1.14,HEMATITE,FE)
	pop()
	for i in 6:
		push(Vector3.ZERO,Vector3(.0,.0,i*60))
		box(.0,4.14,5.41,1.36,1.87,3.77,GOLD,BR,Vector3(11,0,0))
		pop()
	ring(0,0,10.36,2.84,.96,1.36,amber,BR,10)
	_dewdrop(Vector3(.0,.0,10.33),1.46,COOL if path!=2 else ROSE,HONEY)
	pop()
	joint(J.SUN_HEAD)
	var r := 10.21 + .34*rank
	mask(.0,.0,-.61,r*2,r*2,5.31,r*.29,deep)
	mask(.0,.0,1.37,r*1.77,r*1.77,5.33,r*.24,bark)
	mask(.0,.0,3.67,r*1.56,r*1.56,2.67,r*.27,Color("c57432"))
	# Tiny, darker kernels follow two angled rows around the face.
	for n in 2:
		for i in 18:
			var a := (i+n*.42)*TAU/18.
			var d := r*(.69+n*.14)
			box(cos(a)*d,sin(a)*d,5.11-n,1.39,1.47,1.21,OAK if i%3 else bark,0,Vector3(.0,.0,45))
	for s: int in [-1,1]:
		mask(s*5.47,-1.97,5.77,2.77,1.31,.66,.31,ROSE)
		box(s*5.91,-1.31,6.14,1.07,.63,.36,PETAL)
		var eye := Vector3(s*3.61,1.13,5.61)
		joint(J.SUN_HEAD,eye)
		mask(eye.x,eye.y,eye.z,3.71,5.77,1.94,1.03,TAR)
		box(eye.x-.19,eye.y-.87,6.6,2.36,2.31,.34,HEMATITE,GEM)
		box(eye.x-.47,eye.y+1.04,6.73,1.54,1.61,.43,SNOW,Finish.EYE)
		box(eye.x+.71,eye.y-1.33,6.81,.74,.74,.33,SKY,Finish.EYE)
	joint(J.SUN_HEAD)
	inlay([Vector3(-.69,-4.17,.71),Vector3(-1.61,-3.37,1.77),Vector3(-2.44,-1.83,2.43),
		Vector3(-2.47,-1.46,2.49)],5.41,1.17,BARK,PELT)
	inlay([Vector3(-.63,-3.94,.67),Vector3(-1.19,-3.31,1.43),Vector3(-.87,-2.83,1.03)],6.03,.46,ROSE,PELT)
	var layers := 2 if rank<3 else 3
	for ring_id in layers:
		for i in 12:
			var a := (i+.5*(ring_id%2))*30.
			push(Vector3.ZERO,Vector3(0,0,a))
			var z := 2.61-ring_id*2.21
			var base := Vector3(.0,r*.77,z)
			var w:=5.71+.11*rank+.57*ring_id
			var length:=6.67+ring_id*2.17+rank*.47+(i%2)*1.07
			if path==2: length-=1.41*ring_id
			joint(J.SUN_RAY,base)
			var middle:=base+Vector3(.31,length*.47,1.17)
			var peak:=base+Vector3(-.11,length*.83,1.71+.31*sin(i))
			var end:=base+Vector3(.0,length*1.14,1.97+.47*sin(i*.47))
			var warm:=amber if ring_id else sun
			var lip:=end.lerp(peak,.47)
			plume([base,middle,peak,lip,end],
				[Vector2(w*.53,2.37),Vector2(w*.91,2.91),Vector2(w*.86,2.57),Vector2(w*.59,2.34),Vector2(w*.34,1.13)],
				[deep if ring_id else amber,warm,sun if not path else warm,tip_color])
			plume([base+Vector3(0,1.31,1.11),middle+Vector3(0,0,1.47),peak+Vector3(0,0,1.27),lip+Vector3(0,0,1.13)],
				[Vector2(.47,.44),Vector2(1.31,.67),Vector2(.87,.61),Vector2(.37,.23)],
				[warm,sun,tip_color])
			pop()
	# Brass loupe with a secondary ring, tiny gears and a suspended prism.
	var aim := Vector3(6.83,1.64,9.71)
	_loupe(aim,4.83+.29*rank,amber,true)
	if path==1:
		joint(J.SUN_HEAD)
		for i in 8:
			push(aim,Vector3(.0,.0,i*45))
			_petal(Vector3(.0,5.13,.13),Vector3(.0,8.61,1.61),3.14,RED,ORANGE,GLOW)
			pop()
	if rank>=2:
		var pair := Vector3(-10.71,-7.77,6.87)
		_loupe(pair,2.37,amber,false)
		if path==2:
			_loupe(Vector3(-6.41,9.84,6.47),3.14,PETAL,false)
	if rank>=3:
		joint(J.SUN_HEAD)
		for i in range(-2,3):
			var a := i*.23
			var end := Vector3(sin(a)*14.61, cos(a)*(15.41+.53*(i%2)),5.63)
			link(Vector3(i*2.54,7.11,3.71),end,1.07,1.21,GOLD_LEAF,BR)
			_plaque(end,2.11,sun if path!=2 else PETAL)
	pop()
	for i in (1 if rank==1 else 2 if rank==2 else 3 if path!=2 else 5):
		var pos:Vector3=[Vector3(-23.36,y+13.14,4.97),Vector3(20.47,y-5.37,7.37),
			Vector3(-2.47,13.67,10.91),Vector3(17.43,y+14.16,4.91),Vector3(-19.81,y-11.17,9.93)][i]
		_apiarist(pos,1 if i%2==0 else -1,amber)

func _hive() -> void:
	joint(J.BASE)
	casing(.0,1.67,13.41,13.67,2.44,WOOD,0,16)
	casing(1.41,2.67,13.61,13.37,1.94,COPPER,BR,16)
	casing(2.11,6.77,12.74,12.81,2.17,BARK,0,16)
	casing(6.41,7.97,13.34,13.67,2.77,GOLD,BR,16)
	slab(.0,7.67,.0,21.87,1.84,21.61,5.33,HERB)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45.,0))
		mask(.0,4.44,12.51,7.74,4.13,1.83,.91,UMBER,BR)
		mask(.0,4.44,13.21,6.84,3.23,1.13,.61,SUN_GOLD,GEM)
		mask(.0,4.44,13.71,5.31,2.21,.61,.49,ORANGE,LIT)
		for k in 3:
			box(-1.47+k*1.47,4.41,14.03,.79,.94,.37,HONEY,Finish.EYE,Vector3(.0,0,45))
		push(Vector3.ZERO,Vector3(0,22.5,0))
		box(0,4.31,12.87,2.17,5.64,1.93,GOLD,BR)
		box(0,4.31,14.03,1.3,1.47,.93,HONEY,BR,Vector3(0,0,45))
		pop()
		var p := Vector3(.0,7.84,8.03)
		_leaf(p,p+Vector3(4.14,3.77,5.67),4.37,FOREST,APPLE,1.31)
		if i%2: _rosette(-2.73,9.21,11.41,1.37,WHITE,GLOW)
		pop()

func _loupe(p:Vector3,r:float,frame:Color,primary:bool) -> void:
	joint(J.SUN_GLASS,p)
	push(p)
	var n := 12 if primary else 8
	ring(.0,.0,-1.47,r,1.83,3.11,BARK,0,n)
	ring(.0,.0,-.11,r,1.47,2.14,frame,BR,n)
	ring(.0,.0,1.41,r,1.27,1.23,HONEY,BR,n)
	ring(.0,.0,1.67,r*.8,.91,1.23,UMBER,BR,n)
	for i in 3:
		var w:=r*(1.47-i*.23)
		mask(.0,.0,1.11+i*.43,w,w,1.41,w*.19,
			[LAGOON,TEAL,SKY][i] if path!=2 else [VELVET,CARMIN,ROSE][i],GEM)
	if primary or path==2:
		tip(Vector3(.0,.0,3.84))
	joint(J.SUN_HUB)
	if primary:
		for s: int in [-1,1]:
			mask(s*.87,.47,3.37,1.89,1.93,1.24,.41,ORANGE if path!=2 else PETAL,Finish.EYE)
		taper(.0,-.87,3.42,Vector2(.23,.74),Vector2(3.61,1.17),1.94,
			GOLD_LEAF if path!=2 else PETAL,Finish.EYE)
		box(-.73,.83,4.04,.86,.47,.36,HONEY,LIT)
	else:
		box(0,0,3.17,1.73,1.73,1.17,HONEY if path!=2 else BLUSH,LIT,Vector3(0,0,45))
	box(-r*.41,r*.37,2.94,r*.47,r*.19,.81,SNOW,Finish.EYE,Vector3(0,0,39))
	if primary:
		joint(J.SUN_GLASS)
		for i in 4:
			push(Vector3.ZERO, Vector3(0,0,i*90))
			box(.0,r+.36,.0,2.77,1.96,3.24,UMBER,BR)
			box(.0,r+.41,1.67,2.21,2.07,1.74,HONEY,BR)
			box(.0,r+.61,2.71,1.13,1.14,1.03,ROSE if path==2 else COPPER,BR,Vector3(0,0,45))
			box(.0,r*.87,2.49,.77,r*.24,.93,UMBER,BR)
			pop()
		joint(J.SUN_HUB)
		strip([Vector3(r,-1.13,.0),Vector3(r+2.,-1.47,-2.74),Vector3(r+1.61,-1.73,-6.77)],
			1.81,2.33,GOLD_LEAF,BR)
	pop()

func _apiarist(p:Vector3,s:int,trim:Color) -> void:
	push(p,Vector3(-3,s*41,s*-9))
	joint(J.BEE)
	for i in 5:
		var w := 3.51-.93*absi(i-2)
		mask(.0,.0,-.44-i*1.13,w,w,1.31,.63,OBSIDIAN if i%2==0 else YELLOW, PELT)
	box(.0,.0,-5.61,.77,.77,1.67,BARK)
	mask(.0,.31,1.04,4.67,4.61,3.71,1.27,trim,PELT)
	for k: int in [-1,1]:
		box(k*1.17,.41,2.87,1.26,1.84,.87,TAR)
		box(k*1.17,.86,3.34,.54,.66,.37,SNOW,Finish.EYE)
		link(Vector3(k*.73,1.83,1.01),Vector3(k*1.57,3.61,.87),.47,.49,OBSIDIAN)
		box(k*1.57,3.67,.87,.86,.91,.84,GLOW)
		link(Vector3(k*.61,-.61,-1.31),Vector3(k*1.97,-2.33,-1.71),.53,.57,OBSIDIAN)
	for k: int in [-1,1]:
		joint(J.BEE_WING)
		_petal(Vector3(k*.87,1.21,-1.61),Vector3(k*4.41,3.61,-3.34),3.17,SKY,MOON,SNOW,.67)
	pop()

func _herbalist() -> void:
	var cap := Color("d72718")
	var body := Color("ff610e")
	var crown := GOLD_LEAF
	var robe := TEAL
	var brew := Color('87db19')
	if path==1:
		cap = INDIGO
		body = IRIS
		crown = LILAC
		robe = NAVY
		brew = AQUA
	if path==2:
		cap = Color("c34616")
		body = GOLD
		crown = HONEY
		robe = CARMIN
		brew = LEMON
	var rise := 1.44*(rank-1)
	_cookfire(brew,cap)
	_apothecary_robe(robe,cap,body,rise)
	_cap_and_spectacles(cap,body,crown,rise)
	_stir(brew,robe,cap,rise)

func _cookfire(brew:Color, cap:Color) -> void:
	joint(J.BASE)
	slab(.0,.91,.0,28.33,1.82,28.26,6.27,BARK)
	slab(.0,1.97,.0,28.67,1.31,28.43,6.23,CEDAR)
	slab(0.,2.84,0.,28.47,.91,28.31,6.14,SAND)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,45*i,.0))
		box(.0,2.33,13.81,9.44,1.93,1.97,UMBER)
		box(-2.97,2.33,14.77,1.21,1.17,.71,GOLD,BR,Vector3(0,0,45))
		box(2.97,2.33,14.77,1.21,1.17,.71,GOLD,BR,Vector3(0,0,45))
		if i!=0:
			for k in 3:
				_leaf(Vector3(.0,2.84,12.14), Vector3((k-1)*4.61,4.61+2.31*(k%2),15.31),
					2.94,FOREST if k%2 else JADE,APPLE)
		pop()
	push(Vector3(-1.41,.11,10.21))
	joint(J.BODY)
	for i in 3:
		box(.0,4.11,.0,13.74,2.11,2.03,UMBER,0,Vector3(.0,i*60,.0))
		box(.0,4.91,.0,12.41,1.21,.91,ORANGE,LIT,Vector3(.0,i*60,.0))
	for i in 9:
		var p:=Vector3(sin(i*TAU/9.)*5.11,5.01,cos(i*TAU/9.)*5.11)
		joint(J.EMBER,p)
		box(p.x,p.y+1.47,p.z,1.21,2.91,1.37,ORANGE,LIT,Vector3(.0,.0,17))
		box(p.x+.41,p.y+.91,p.z+.44,.91,2.13,.89,GLOW,CORE,Vector3(.0,.0,-13))
	joint(J.POT,Vector3(.0,7.17,.0))
	for s: int in [-1,1]:
		box(s*5.11,5.67,2.37,2.31,4.83,2.43,OBSIDIAN,FE,Vector3(.0,.0,-s*19))
		ring(s*8.73,11.01,.11,2.61,1.31,1.61,GOLD_LEAF,BR,8)
		box(s*7.41,11.31,.0,2.47,2.11,3.34,COPPER,BR)
	# The soup sits below a rolled brass lip. The cutaway is also visible at battle pitch.
	casing(6.14,8.77,5.31,8.17,1.31,OBSIDIAN,FE,14)
	casing(8.77,11.36,8.17,8.31,1.41,HEMATITE,FE,14)
	casing(11.36,13.84,8.31,6.96,1.27,OBSIDIAN,FE,14)
	casing(13.67,14.67,6.91,7.41,1.41,COPPER,BR,14)
	casing(14.61,15.19,7.41,7.77,1.14,GOLD_LEAF,BR,14)
	casing(15.17,15.67,7.77,7.47,.94,BARK,FE,14)
	for s in [-1,1]:
		var base:=Vector3(.0,8.36,8.51)
		var top:=Vector3(s*3.01,11.03,8.31)
		plume([base,top.lerp(base,.41)+Vector3(0,.41,.0),top],
			[Vector2(.61,.57),Vector2(1.36,.91),Vector2(.31,.23)],[GOLD_LEAF,HONEY],BR)
	taper(.0,10.97,8.64,Vector2(.41,.54),Vector2(1.71,.71),3.27,GOLD_LEAF,BR)
	slab(.0,13.81,.0,12.91,1.41,12.91,3.46,brew,Finish.TOFFEE)
	joint(J.BREW,Vector3(0,14.31,0))
	for i in 3:
		push(Vector3(0,14.31,0),Vector3(0,120*i,0))
		plume([Vector3(1.61,.17,.0),Vector3(3.63,.27,.81),Vector3(4.14,.33,2.04),Vector3(3.67,.23,3.64)],
			[Vector2(.27,.37),Vector2(.71,.51),Vector2(.47,.61),Vector2(.21,.17)],[LEMON,SNOW],LIT,Vector3.UP)
		pop()
	for i in 7+rank:
		var a:= TAU * i/(7.+rank)
		var p:=Vector3(cos(a)*(3.67+i%2),14.73,sin(a)*(3.67+i%2))
		joint(J.SPORE_CLOUD,p)
		var w:=.84+(i%3)*.67
		mask(p.x,p.y,p.z,w,w,w,.23*w,brew if i%2 else LEMON,LIT if i%3 else GEM)
		box(p.x-.14*w,p.y+.17*w,p.z+.49*w,w*.31,w*.31,.19*w,SNOW,LIT)
	if rank>=2:
		for s: int in [-1,1]:
			joint(J.POT,Vector3(.0,7.17,.0))
			push(Vector3(s*5.31,10.61,5.74),Vector3(.0,s*38,0))
			_plaque(Vector3(0,0,1.13),2.47,brew)
			if rank>=3:
				_petal(Vector3(.0,-.74,.41),Vector3(s*4.71,3.61,1.67),2.17,cap,GOLD,HONEY)
			pop()
	pop()

func _apothecary_robe(robe:Color, cap:Color, body:Color, rise:float) -> void:
	for s: int in [-1,1]:
		joint(J.BODY)
		slab(s*5.61,5.37,-2.71,7.41,4.31,10.41,1.71,UMBER)
		slab(s*5.61,6.61,-1.47,7.16,3.67,9.33,1.71,CEDAR)
		box(s*5.61,7.36,3.21,3.13,2.11,1.37,GOLD_LEAF,BR)
	# Split the robe at the ankles, with a row of folded pleats and a hem.
	var top:=20.91+rise
	slab(0,10.11,-4.41,17.61,4.17,17.67,3.67,robe)
	for i in 12:
		push(Vector3(.0,.0,-4.41),Vector3(0,30*i,0))
		var neck:=Vector3(.0,top,6.21)
		var knee:=Vector3(.0,10.31,9.23)
		var hem:=Vector3(.0,7.07+(i%2)*.71,10.31)
		plume([neck,knee,hem],[Vector2(4.11,1.84),Vector2(5.37,2.14),Vector2(5.87,2.11)],
			[robe.darkened(.21 if i%2 else .1),robe],PELT)
		wedge(hem+Vector3(.0,.91,1.11),hem+Vector3(.0,.11,1.14),Vector2(5.77,.61),Vector2(5.83,.51),GOLD_LEAF,BR,Vector3.BACK)
		pop()
	slab(.0,13.21,-5.17,18.61,2.03,16.87,3.41,BARK)
	for s in [-1,1]:
		push(Vector3(s*8.77,15.41+rise*.41,-2.41),Vector3(0,s*71,s*9))
		inlay([Vector3(-5.41,-6.17,4.33),Vector3(-4.71,-1.31,4.81),Vector3(-3.31,6.71,3.37)],1.73,2.41,robe,PELT)
		for j in [-1,1]:
			link(Vector3(j*3.04,6.74,2.74),Vector3(j*4.63,-6.01,2.74),.51,.71,HONEY,BR)
		link(Vector3(-5.47,-6.11,2.91),Vector3(4.71,-6.11,2.91),.71,.71,GOLD_LEAF,BR)
		for j in [-1,1]:
			wedge(Vector3(.0,-3.27,3.11),Vector3(2.47*j,.47,3.11),Vector2(1.87,.51),Vector2(.16,.17),
				JADE if path!=2 else GOLD,Finish.PORCELAIN,Vector3.BACK)
		pop()
	# A woven pannier with spotted fungi and cut herbs on the back.
	slab(.0,17.67,-13.41,16.71,10.11,7.74,1.81,UMBER)
	for i in 5:
		slab(.0,13.81+1.97*i,-13.47,17.11,1.31,8.07,1.83,OAK if i%2 else CEDAR)
	for k in 7:
		box((k-3)*2.36,17.71,-17.47,.86,10.91,1.07,SAND)
		var p:=Vector3((k-3)*2.36,21.41,-13.73)
		_leaf(p,p+Vector3((k-3)*1.91,5.41+2.71*(k%2),-3.41),3.61,FOREST,HERB)
	for s in [-1,1]:
		var hook:=Vector3(s*8.27,23.34,-13.47)
		joint(J.CHIME,hook)
		for k in 3:
			var end:=hook+Vector3(s*(3.21+.44*k),-6.47+1.34*k,-1.23*k)
			plume([hook,hook+Vector3(s*(2.07+.77*k),1.14,-k*1.03),end],
				[Vector2(.89,.76),Vector2(.77,.81),Vector2(.41,.21)],[FOREST,APPLE])
			for i in 5:
				var q:=end+Vector3(sin(i*2.61)*.67,-i*.87,cos(i*2.61)*.63)
				taper(q.x,q.y,q.z,Vector2(.77,.87),Vector2(1.31,1.47),1.54,IRIS if i%2 else LILAC,GEM)
	joint(J.BODY)
	push(Vector3(.0,17.61,-17.41),Vector3(0,180,0))
	box(.0,-.61,1.21,6.06,9.71,1.11,robe,PELT)
	box(.0,4.07,1.47,6.14,1.21,1.87,GOLD_LEAF,BR)
	box(.0,-4.87,1.61,6.17,.66,.77,GOLD_LEAF,BR)
	box(.0,-1.11,1.97,.64,3.77,.51,MEADOW)
	for s: int in [-1,1]:
		box(s*.96,.71,2.04,1.06,3.01,.64,PEARL,0,Vector3(0,0,-s*37))
		box(s*.84,-1.17,2.01,1.11,2.41,.61,APPLE,0,Vector3(0,0,-s*51))
		var herb:=Vector3(s*2.47,4.11,-1.63)
		var end:=herb+Vector3(s*1.81,8.61+(s+1)*.87,3.47)
		link(herb,end,.71,.71,FOREST)
		for i in 4:
			var pos:=end.lerp(herb,.136*i)
			box(pos.x+.33*(1-i%2*2),pos.y,pos.z,1.14+i*.31,1.86,1.76,LILAC if i%2 else IRIS,GEM)
	box(.0,-7.61,-.16,10.93,3.07,3.23,LINEN,PELT)
	box(.0,-7.61,-.16,12.17,2.27,2.07,IVORY,PELT)
	box(.0,-7.61,-.16,1.17,3.31,3.41,cap)
	for s: int in [-1,1]:
		var hook:=Vector3(s*6.44,4.37,.44)
		joint(J.CHIME,hook)
		box(hook.x,2.81,.97,.57,3.61,.63,HONEY,BR)
		_vial(Vector3(hook.x,-2.41,1.24),SKY if s>0 else ORANGE)
	pop()
	for s: int in [-1,1]:
		joint(J.BODY)
		_vial(Vector3(s*11.47,3.41,7.97),TEAL if s<0 else SKY)
		push(Vector3(s*8.61,18.11,-9.71), Vector3(0,s*89,0))
		strip([Vector3(4.41,-5.47,1.37), Vector3(3.61,3.41,2.47), Vector3(-1.21,5.41,1.41),
			Vector3(-3.41,3.67,1.33),Vector3(-4.11,-2.71,1.47)], 1.43,1.44,SAND)
		pop()
		joint(J.BODY)
		var specimen:=Vector3(s*6.11,22.47,-15.67)
		_button_cap(specimen,.86,cap,body)
	joint(J.BODY)
	slab(.0,20.61+rise,-4.61,17.61,3.74,16.37,3.33,FOREST)
	for i in 12:
		push(Vector3(.0,21.01+rise,-4.61),Vector3(.0,30*i,.0))
		_petal(Vector3(.0,.31,4.11),Vector3(.0,-3.74,11.14),4.61,
			FOREST,HERB if i%2 else JADE,MEADOW,1.61)
		pop()
	_plaque(Vector3(.0,19.14+rise,5.76),3.44,GOLD_LEAF,HONEY)
	if rank>=2:
		var friend:=Vector3(-11.81,21.11+rise,-.17)
		joint(J.CHIME,friend)
		_button_cap(friend,.94,cap,body)
		for s: int in [-1,1]:
			box(friend.x+s*.87,friend.y+2.36,friend.z+2.11,.79,1.41,.47,OBSIDIAN)
		_rosette(friend.x-3.14,friend.y+6.51,friend.z+2.47,.87,PEARL,HONEY)

func _vial(base:Vector3,dye:Color) -> void:
	push(base)
	box(.0,1.34,.0,2.81,2.61,2.91,dye,GEM)
	box(.0,2.74,.0,2.26,.64,2.27,dye.lightened(.46),GEM)
	box(.0,3.36,.0,1.81,.81,1.71,IVORY)
	box(.0,3.93,.0,2.21,.71,2.27,GOLD,BR)
	box(-.81,1.74,1.47,.59,1.37,.37,MOON,GEM)
	pop()

func _button_cap(p:Vector3,scale:float,cap:Color,surface:Color) -> void:
	push(p)
	slab(.0,2.31*scale,.0,4.31*scale,5.23*scale,4.33*scale,.77*scale,IVORY)
	slab(.0,5.17*scale,.0,8.41*scale,1.67*scale,8.33*scale,2.11*scale,LINEN)
	slab(.0,6.27*scale,.0,8.73*scale,2.17*scale,8.63*scale,2.11*scale,cap)
	slab(.0,7.77*scale,.0,6.14*scale,1.71*scale,6.31*scale,1.41*scale,surface)
	box(-.47*scale,8.71*scale,1.61*scale,2.44*scale,.93*scale,1.73*scale,SNOW)
	pop()

func _cap_and_spectacles(cap:Color,body:Color,crown:Color,rise:float) -> void:
	push(Vector3(.0,27.61+rise,-3.67),Vector3(-4,1,0))
	joint(J.HERBALIST)
	slab(.0,.0,.0,15.67,10.31,15.71,3.11,LINEN)
	slab(.0,-.51,1.01,16.33,8.11,15.71,3.37,PEARL,PELT)
	slab(.0,2.14,.0,15.14,7.91,15.14,3.11,IVORY,PELT)
	for s: int in [-1,1]:
		joint(J.HERBALIST)
		box(s*6.17,-1.91,7.71,2.81,1.47,1.87,PETAL)
		box(s*6.37,-1.81,8.73,1.11,.51,.31,BLUSH)
		ring(s*3.87,.44,9.11,3.54,1.13,1.57,UMBER,BR,12)
		ring(s*3.87,.44,9.77,3.49,.64,.89,HONEY,BR,12)
		box(s*7.37,.74,9.31,1.11,1.37,1.97,GOLD,BR)
		strip([Vector3(s*7.41,.61,9.33),Vector3(s*8.36,1.41,6.61),Vector3(s*8.41,1.47,1.37)],
			.81,.91,BARK)
		joint(J.HERBALIST,Vector3(s*3.77,.41,9.11))
		mask(s*3.71,.51,9.16,3.11,4.11,1.27,.67,INK)
		box(s*3.71,-.46,9.74,2.36,1.33,.47,TEAL,GEM)
		box(s*3.27,1.31,9.94,1.21,1.37,.43,SNOW,Finish.EYE)
		box(s*4.11,-.57,10.07,.61,.56,.33,COOL,Finish.EYE)
	joint(J.HERBALIST)
	box(0,.67,9.54,2.14,.91,1.01,GOLD_LEAF,BR)
	box(0,-.43,9.61,1.27,.71,.67,SAND)
	inlay([Vector3(-.33,-3.67,.61),Vector3(-1.03,-3.11,1.14),Vector3(-1.54,-1.84,1.61)],9.17,.61,BARK,PELT)
	box(.0,-3.04,9.51,1.47,.54,.32,ROSE)
	push(Vector3(.0,6.01,.0),Vector3(-8,0,7))
	joint(J.MUSHROOM)
	var width:=29.41+rank*1.21
	var radius:=width*.53
	slab(.0,.24,.0,width*.91,2.41,width*.91,width*.21,LINEN)
	casing(-1.31,.11,radius*.71,radius*.93,2.31,LINEN,Finish.PORCELAIN,16)
	casing(.04,2.41,radius*.93,radius,2.13,cap,0,16)
	casing(2.41,5.17,radius,radius*.93,2.11,cap,0,16)
	casing(5.17,6.91,radius*.93,radius*.79,2.61,body,0,16)
	casing(6.91,8.67,radius*.79,radius*.64,2.36,body,0,16)
	casing(8.67,9.73,radius*.64,radius*.47,2.11,crown,0,16)
	slab(.0,9.03,.0,width*.51,2.41,width*.51,width*.11,crown)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		wedge(Vector3(0,-1.14,6.11),Vector3(.0,-.67,radius*.91),Vector2(.87,1.83),Vector2(1.47,1.47),BONE)
		if i%3==0:
			push(Vector3(.0,4.31,radius*.967),Vector3(-13,0,11))
			ring(0,0,0,1.54,.68,1.27,PEARL,Finish.PORCELAIN,4,PI/4.)
			box(0,.0,.21,1.04,.91,.67,HONEY,BR)
			pop()
		elif i%2==1:
			box(.0,4.83,radius*.93,2.13,1.87,1.44,SNOW,Finish.PORCELAIN,Vector3(-19,0,0))
		if i%4==1:
			slab(0,8.14,radius*.69,4.31,1.37,2.71,.86,PEARL)
		pop()
	# A leather binding runs over the back of the cap to the flower basket.
	var strap:Array[Vector3]=[Vector3(0,10.53,1.14),Vector3(0,10.47,-radius*.39),
		Vector3(0,9.07,-radius*.66),Vector3(0,5.44,-radius*.96),Vector3(0,2.61,-radius*1.01),Vector3(0,.0,-radius*.94)]
	plume(strap,[Vector2(.67,1.97),Vector2(.74,2.14),Vector2(.74,2.17),Vector2(.84,2.31),Vector2(.91,2.47),Vector2(.93,2.21)],
		[CEDAR,UMBER],Finish.LACQUER,Vector3.RIGHT)
	for i in range(1,5):
		var stud:=strap[i]+Vector3(.0,.43 if i<3 else .0,-.1 if i<3 else -.41)
		box(stud.x,stud.y,stud.z,.83,.77,.91,GOLD_LEAF,BR)
	for i in 3+rank:
		var p:=Vector3((i-1.41)*1.06,9.33,-1.03)
		var end:=p+Vector3((i-1.41)*2.63,5.37+2.04*(i%2),-2.17)
		plume([p,p.lerp(end,.53)+Vector3.UP*.63,end],
			[Vector2(1.17,1.1),Vector2(3.87,2.17),Vector2(.29,.31)],[HERB,APPLE])
		link(p,end,.46,.71,MEADOW)
	for s: int in [-1,1]:
		var p := Vector3(s*width*.43,2.41,-1.41)
		var anchor:=p+Vector3(s*3.41,.41,.31)
		var root:=anchor+Vector3(s*1.71,-4.37,.31)
		plume([p,anchor,root],[Vector2(1.14,1.37),Vector2(1.16,1.14),Vector2(.63,.71)],[FOREST,HERB])
		_leaf(anchor,anchor+Vector3(s*4.54,.91,.73),2.31,FOREST,APPLE)
		_dewdrop(root,1.73,cap,crown)
		if path==1:
			var hub:=root+Vector3(s*1.11,-3.77,-1.67)
			var point:=anchor+Vector3(s*5.61,-2.77,-3.27)
			for bridge in [[anchor,root],[root,hub],[anchor,point],[hub,point],[root,point]]:
				link(bridge[0],bridge[1],.41,.49,AQUA,Finish.EYE)
			_dewdrop(hub,1.41,SKY,AQUA)
			_dewdrop(point,1.31,IRIS,MOON)
	_rosette(-3.41,8.91,4.11,1.43,PEARL,ORANGE)
	if rank>=2:
		for i in 2 if rank==2 else 4:
			var a:=i*2.11-.67
			push(Vector3(sin(a)*width*.43,1.83,cos(a)*width*.41),Vector3(0,rad_to_deg(a),0))
			slab(.0,.0,1.87,10.67,1.21,6.87,2.01,PEARL)
			slab(.0,.87,1.61,10.33,1.07,6.61,1.91,crown)
			slab(.0,1.71,1.13,8.47,1.37,5.43,1.71,cap)
			slab(.0,2.43,.84,6.66,1.17,3.67,1.31,body)
			pop()
	if rank>=3:
		for s: int in [-1,1]:
			var p:=Vector3(s*6.67,7.61,-1.67)
			if path!=2:
				_button_cap(p,.94,cap,crown)
			else:
				var sprout:=p+Vector3(s*3.77,9.11,-2.41)
				plume([p,p.lerp(sprout,.57)+Vector3(2.37*s,1.41,.0),sprout],
					[Vector2(1.67,1.83),Vector2(1.11,1.41),Vector2(.87,.91)],[UMBER,GOLD_LEAF],BR)
				push(sprout,Vector3(0,7,-s*19))
				for k in 5:
					push(Vector3.ZERO,Vector3(0,0,k*72))
					taper(0,2.41,0,Vector2(3.71,2.31),Vector2(.29,.57),4.31,HONEY,BR)
					pop()
				box(.0,.0,.0,4.63,4.63,2.47,GOLD,BR,Vector3(0,0,45))
				box(.0,.0,1.44,2.97,2.97,.91,LEMON,LIT,Vector3(0,0,45))
				pop()
			if path==1:
				_petal(p,p+Vector3(s*7.11,12.47,-1.61),5.71,TEAL,SKY,AQUA)
		_plaque(Vector3(.0,2.44,width*.47),3.11,JADE,HONEY)
	pop()
	pop()

func _stir(brew:Color,robe:Color,cap:Color,rise:float) -> void:
	for s: int in [-1,1]:
		var shoulder:=Vector3(s*7.01,17.47+rise,-1.31)
		var elbow:=Vector3(s*10.94,14.31+rise,.84)
		var palm:=Vector3(-9.91,18.61+rise*.34,7.71) if s<0 else Vector3(13.41,19.53+rise*.47,8.77)
		joint(J.LADLE if s>0 else J.PESTLE,shoulder)
		plume([shoulder,elbow,palm.lerp(elbow,.21),palm],
			[Vector2(5.76,5.61),Vector2(5.74,5.54),Vector2(6.83,6.61),Vector2(3.67,3.71)],
			[robe.darkened(.11),robe,HONEY],PELT,Vector3.RIGHT)
		along(elbow,palm)
		var hem:=(palm-elbow).length()*.31
		mask(.0,.0,hem,6.87,6.61,1.06,1.37,GOLD_LEAF,BR)
		mask(.0,.0,hem+.41,6.37,6.13,1.01,1.36,robe)
		pop()
		mask(palm.x,palm.y,palm.z,4.87,4.71,4.81,1.14,PEARL,PELT)
		for i in 3:
			box(palm.x+(i-1)*1.17,palm.y+.77,palm.z+2.21,1.03,1.87,1.43,LINEN,PELT)
		if s<0:
			# The shaft and the stirring hand share the same shoulder pivot.
			var spoon:=Vector3(-2.17,13.03,11.37)
			var grip:=palm+Vector3(0,1.11,1.71)
			var bend:=grip.lerp(spoon,.63)+Vector3(0,1.77,.11)
			plume([grip+(grip-bend)*.47,grip,bend,spoon],
				[Vector2(1.41,1.67),Vector2(1.17,1.44),Vector2(1.07,1.33),Vector2(.91,1.14)],[GOLD_LEAF,OAK,HONEY],BR)
			slab(spoon.x,spoon.y,spoon.z,3.11,1.21,3.27,.81,OAK)
			continue
		var cup:=palm+Vector3(1.31,1.87,.47)
		push(cup)
		slab(0,.0,.0,7.36,2.01,7.31,1.31,COPPER,BR)
		casing(.41,1.41,3.67,4.17,1.17,HONEY,BR,10)
		slab(0,1.21,0,6.31,.63,6.31,1.31,brew,GEM)
		var dye:=Color("ff333d") if path==0 else brew
		casing(1.47,3.11,2.63,3.14,.81,BLUSH if path==0 else HONEY,GEM,10)
		casing(3.11,5.74,3.14,3.17,1.17,dye,GEM,10)
		casing(5.74,7.31,3.14,1.87,1.41,dye.lightened(.36),GEM,10)
		casing(7.11,7.91,2.11,2.17,1.14,HONEY,BR,10)
		box(.0,4.41,2.91,2.17,2.17,.81,dye.lightened(.39),LIT,Vector3(0,0,45))
		box(-2.11,4.93,2.43,.69,1.71,.44,ICE,Finish.EYE)
		var spore:=Vector3(.0,7.71,.0)
		tip(spore+Vector3.UP*.67)
		joint(J.SPORE,shoulder-cup)
		slab(.0,7.94,.0,3.77,1.27,3.77,.79,CEDAR)
		slab(.0,8.77,.0,4.21,.74,4.21,1.11,cap)
		if rank>=2:
			wedge(Vector3(.0,8.8,0),Vector3(1.47,10.84,-.73),Vector2(1.63,1.74),Vector2(.41,.46),HERB)
		pop()
