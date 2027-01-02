extends "res://units/tower_rig.gd"
## The Court of Bells. Jade glaze, vermilion lacquer, gilt fittings and silk.
const JADE := Color("008778")
const DEEP := Color("104353")
const TEAL := Color("0c6267")
const SEA := Color("28b29b")
const JEWEL := Color("56f6ce")
const STONE := Color("fff1d9")
const IVORY_SHADE := Color("ceafa2")
const INK_WOOD := Color("4c2131")
const CARMINE := Color("a41e2b")
const CINNABAR := Color("df2c2a")
const SCARF := Color("bb1630")
const BRONZE := Color("b95e1b")
const GILT := Color("fac045")
const GLINT := Color("ffe08c")
const SUNSET := Color("ffaf3f")
const WATER := Color("2c8bea")
const JADE_COIL := Color("37cad0")
const PRUSSIAN := Color("2b346f")
const MYRTLE := Color("405184")
const PLUM := Color("92335b")
const WISTERIA := Color("9a69d0")
const CLOUD := ["..###....", ".#..##...", ".#.#.##..", "##.##..##", "#.......#", ".#######."]
const WHEEL := ["...###...", "..#####..", ".##...##.", "##..#..##", "##.###.##", "##..#..##", ".##...##.", "..#####..", "...###..."]

func make(kind: String, level: int, branch: int) -> void:
	rank = clampi(level, 1, 4)
	path = branch if rank == 4 else 0
	match kind:
		"bolt": _sword_house()
		"mortar": _fire_lance()
		"frost": _lotus()
		"arc": _coiling_dragon()
		"sun": _mirror()
		"bloom": _garden()

func _plinth(tint := STONE) -> void:
	joint(J.BASE)
	slab(0, 1.21, 0, 24.76, 2.52, 24.76, 4.11, IVORY_SHADE)
	slab(0, 2.61, 0, 24.62, 1.04, 24.61, 4.15, tint)
	slab(0, 3.76, 0, 21.89, 1.47, 21.89, 3.54, BRONZE, BR)
	slab(0, 4.56, 0, 21.69, 0.71, 21.69, 3.61, GILT, BR)

func _cloud(x: float, y: float, z: float, scale: float, tone := STONE) -> void:
	mask(x, y, z, 11.67 * scale, 3.51 * scale, 3.38 * scale, scale, tone)
	mask(x - 1.51 * scale, y + 1.62 * scale, z + 0.33 * scale, 5.47 * scale, 4.06 * scale, 3.74 * scale, scale, tone)
	mask(x + 2.68 * scale, y + 0.64 * scale, z + 0.32 * scale, 4.11 * scale, 3.44 * scale, 3.34 * scale, scale, tone)
	motif(CLOUD, Vector3(x, y + 0.95 * scale, z + 2.17 * scale), scale * 0.78, scale * 0.67, IVORY_SHADE)

func _bell(x: float, y: float, z: float, fixed: bool = false) -> void:
	push(Vector3(x, y, z))
	joint(J.TEMPLE_BELL if fixed else J.BELL)
	box(0, -0.67, 0, 0.45, 1.72, 0.45, BRONZE, BR)
	taper(0,-1.91,0,Vector2(2.31,2.31),Vector2(1.04,1.04),1.92,GILT,BR)
	box(0,-2.71,0,2.58,.56,2.58,GLINT,BR)
	box(0,-3.43,0,.78,1.27,.78,BRONZE,BR)
	taper(0,-4.64,0,Vector2(1.09,1.09),Vector2(.63,.63),2.11,SCARF,Finish.PLUSH)
	pop()

func _sword_house() -> void:
	var lacquer := CINNABAR if path == 0 else PRUSSIAN if path == 1 else CARMINE
	var tile := TEAL if path == 0 else Color("188ba2") if path == 1 else Color("57223b")
	var trim := GILT if path != 1 else ICE
	push(Vector3.ZERO, Vector3(0, -19, 0))
	_plinth()
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		_cloud(-5.47, 5.22, 10.84, 0.87)
		_cloud(5.03, 4.52, 10.89, 0.88)
		if i == 0:
			for k in 4:
				box(0, 2.19+k*.86, 13.17-k*.93, 6.66, .97, 2.32, lacquer)
				box(0, 2.71+k*.86, 13.54-k*.93, 6.93, .37, 1.21, trim, BR)
		elif i == 2:
			mask(0,10.41,9.61,4.68,4.51,1.22,1.04,trim,BR)
			box(0,10.41,10.42,2.49,2.49,.61,lacquer,0,Vector3(0,0,45))
			box(0,10.41,10.84,1.16,1.16,.41,GLINT,LIT,Vector3(0,0,45))
		pop()
	var levels := mini(4, rank + 1)
	var pitch := 13.61 if rank==1 else 11.91 if rank==2 else 10.61
	var y := 5.12
	for floor_index in levels:
		var radius := 8.53 - floor_index * 0.95
		_storey(y, radius, pitch, floor_index, lacquer, tile, trim)
		y += pitch
	joint(J.BASE)
	# Gilt ridge ornaments and a cut jade cap over the highest roof.
	slab(0, y, 0, 8.46, 1.42, 8.46, 1.39, lacquer)
	box(0, y + 2.42, 0, 5.51, 4.62, 5.51, trim, BR)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(0, y + 2.77, 2.81, 3.61, 3.61, 0.73, JADE if path != 2 else SCARF, Finish.CRYSTAL, Vector3(0, 0, 45))
		box(0, y + 2.77, 3.21, 1.64, 1.65, 0.52, JEWEL if path != 2 else FIRE, LIT, Vector3(0, 0, 45))
		box(4.06, y + 2.33, 0, 3.62, 1.43, 1.54, trim, BR)
		box(5.51, y + 3.1, 0, 0.96, 2.49, 1.54, trim, BR)
		pop()
	box(0, y + 5.55, 0, 4.56, 1.52, 4.56, trim, BR)
	box(0, y + 7.27, 0, 2.21, 2.21, 2.21, trim, BR)
	box(0, y + 9.01, 0, 1.12, 1.57, 1.12, GLINT, LIT)
	# The rear seal carries two sashes outside the eaves, with a central
	# pendant. Keep these on the house, independent of the targeting yaw.
	var back := 8.53-(levels-1)*.95
	push(Vector3(0,y-6.11,-back-1.91),Vector3(0,180,0))
	mask(0,0,0,9.71,5.96,1.74,1.06,INK_WOOD)
	mask(0,0,1.17,8.21,4.63,1.03,.76,trim,BR)
	mask(0,0,1.87,7.61,3.89,.84,.48,lacquer)
	motif(["..x..","xxxxx","..x..",".xxx.",".x.x."],Vector3(0,0,2.38),.69,.31,GLINT,BR)
	_bell(0,-2.71,3.16,true)
	pop()
	for s:int in [-1,1]:
		joint(J.TEMPLE_SASH,Vector3(s*3.11,y-6.26,-back-3.19))
		var points:Array[Vector3]=[]
		var widths:Array[Vector2]=[]
		for i in 11:
			var u := i/10.
			var wave := sin(u*PI*1.38)
			points.append(Vector3(s*(3.11+8.73*u+wave*2.41),lerpf(y-6.26,8.71,u),
				-back-3.19-5.17*u-3.06*sin(2.76*u)))
			widths.append(Vector2(3.26+.72*u,1.03))
		plume(points,widths,[SCARF if path!=1 else COBALT],Finish.PLUSH)
		var end := points[-1]
		box(end.x,end.y+.76,end.z-.63,3.73,.59,.57,trim,BR)
		box(end.x,end.y+2.19,end.z-.53,1.53,1.57,.56,trim,BR,Vector3(0,0,45))
	pop()
	var count := 3 if rank==1 else (8 if path==1 else 4 if path==2 else rank+2)
	var blade_y := (y + 13.66) * 0.5
	for i in count:
		var elevation := blade_y+(4.71 if i%2==0 else -5.11)+(4.39*sin(i*2.43) if rank>=2 else 0.)
		push(Vector3(0, elevation, 0), Vector3(0, i * 360.0 / count, 0))
		joint(J.SWORD)
		var distance := 21.34 if i%2==0 else 22.38
		if rank>=2:
			# Short glints trace a wake behind the pommel at the same angular velocity.
			for j in (5 if path==1 else 3):
				var a := .122*(j+1)
				var b := a+.104
				var width := .49-.056*j
				link(Vector3(-distance*sin(a),1.23,distance*cos(a)),Vector3(-distance*sin(b),1.23,distance*cos(b)),
					width,width,COOL if path==1 else HONEY,Finish.VITREOUS)
		push(Vector3(0,0,distance),Vector3(-12,0,-27 if i%2==0 else 24))
		var scale := .98 if path!=1 else .91
		_sword(scale,ICE if path==1 else GLINT,trim)
		if path!=2:tip(Vector3(0,-9.57*scale,0))
		pop()
		pop()
	if path == 2:
		joint(J.RAM)
		push(Vector3(0,y-5.16,15.16),Vector3(26,0,180))
		_sword(1.69,FIRE,GILT)
		for s in [-1,1]:
			wedge(Vector3(s*2.44,2.81,0),Vector3(s*6.03,-2.17,.51),Vector2(2.36,1.16),Vector2(.41,.77),GOLD,BR)
		tip(Vector3(0,-16.21,0))
		pop()

func _storey(y: float, r: float, h: float, floor_index: int, paint: Color, tile: Color, trim: Color) -> void:
	joint(J.BASE)
	var room := h - 3.04
	box(0, y + room * 0.5, 0, r * 2, room + 0.26, r * 2, STONE)
	box(0, y + 0.57, 0, r * 2 + 0.68, 1.27, r * 2 + 0.68, paint)
	box(0, y + room - 0.63, 0, r * 2 + 0.86, 1.27, r * 2 + 0.86, INK_WOOD)
	for i in 4:
		push(Vector3(0, y, 0), Vector3(0, i * 90, 0))
		box(r - 0.16, room * 0.5, r - 0.16, 1.88, room, 1.88, paint)
		box(r - 0.16, room - 1.14, r - 0.16, 2.37, 0.81, 2.37, trim, BR)
		var pane_width := r*1.32
		box(0, room * 0.5, r + 0.16, pane_width + 1.03, room - 1.51, 0.86, CARMINE)
		box(0, room * 0.5, r + 0.63, pane_width, room-2.65,.61,Color("ffa33b") if path!=1 else COOL,Finish.DISTILLATE)
		box(0,room*.5,r+.99,pane_width,.63,.43,INK_WOOD)
		for side in [-1,1]:box(side*pane_width*.31,room*.5,r+1.04,.66,room-2.17,.71,CARMINE)
		for s in [-1,1]:
			box(s*r*.719,room*.5,r+.73,.84,room-.63,1.63,paint)
			box(s*r*.723,room-1.31,r+1.17,1.67,.86,1.53,trim,BR)
			box(s*r*.723,.86,r+1.16,1.46,.63,1.52,trim,BR)
			box(s*r*.751,room-1.86,r+1.68,2.04,1.03,2.63,INK_WOOD,0,Vector3(0,0,18*s))
		for s in [-1, 1]:
			box(s * pane_width * 0.61, room * 0.5, r + 0.36, 0.41, room - 2.14, 0.38, BRONZE, BR)
		box(0, room * 0.5, r + 1.17, 2.26, 2.26, 0.52, BRONZE, BR, Vector3(0, 0, 45))
		box(0, room * 0.5, r + 1.49, 1.62, 1.62, 0.49, GLINT, LIT, Vector3(0, 0, 45))
		if floor_index == 1:
			box(0, 1.29, r + 1.74, 2.16 * r, 0.87, 0.79, paint)
			for k in 5:
				box((k - 2) * r * 0.47, 0.92, r + 1.74, 0.67, 2.27, 0.62, paint)
		pop()
	_roof(y + room, r + 3.56, tile, trim, true)

func _roof(y: float, r: float, tile: Color, trim: Color, fixed: bool) -> void:
	joint(J.BASE if fixed else J.BODY)
	slab(0, y - 0.37, 0, 2 * r - 2.51, 1.04, 2 * r - 2.51, 1.08, INK_WOOD)
	box(0, y + 0.39, 0, 2 * r, 1.12, 2 * r, tile.darkened(0.24))
	for k in 3:
		var span := r * 2.0 - 2.07 * (k + 1)
		box(0, y + 1.06 + k * 0.77, 0, span, 0.91, span, tile.lightened(k * 0.042))
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		joint(J.BASE if fixed else J.BODY)
		wedge(Vector3(r-4.14,y+.98,r-4.14),Vector3(r+.14,y+2.42,r+.14),
			Vector2(2.26,1.67),Vector2(1.31,2.02),tile.lightened(.19))
		box(r,y+1.41,r,1.65,1.72,1.65,trim,BR)
		box(r+.54,y+2.57,r+.54,1.05,1.71,1.05,trim,BR)
		box(r-.11,y+3.46,r+.36,1.69,.78,.93,trim,BR)
		for k in 9:
			var u := (k-4)*r*.209
			var rise := .73*pow(absf(u/r),3.)
			var tint := tile.lightened(.021+.02*(k%3))
			box(u,y+.51+rise,r-.26,1.41,1.23,1.36,tint)
			wedge(Vector3(u*.73,y+2.61+rise*.41,r-3.54),Vector3(u,y+.69+rise,r+.17),
				Vector2(.89,.83),Vector2(1.13,.96),tint)
			box(u,y+.64+rise,r+.53,.91,.84,.69,tile.darkened(.31))
			box(u,y+.71+rise,r+.91,.54,.53,.28,tile.lightened(.21))
		# Ridged flying eaves, rising an additional step on the upper tiers.
		strip([Vector3(r-3.11,y+1.71,r-3.11), Vector3(r+.47,y+2.21,r+.47),
			Vector3(r+1.71,y+3.31+rank*.34,r+1.71)], 1.34, 1.47, trim, BR, .61)
		box(r-1.41,y-.17,r+.11,3.41,.71,.71,INK_WOOD)
		_bell(r - 0.13, y + 0.06, r - 0.13, fixed)
		pop()

func _sword(size: float, edge: Color, handle: Color) -> void:
	var blade := Color("82cdd9") if path==1 else Color("d49b58")
	taper(0,-2.37*size,0,Vector2(1.57,.93)*size,Vector2(2.51,1.24)*size,8.53*size,edge,Finish.VITREOUS)
	taper(0,-8.06*size,0,Vector2(.14,.23)*size,Vector2(1.57,.93)*size,2.92*size,edge,Finish.CRYSTAL)
	for side in [-1,1]:
		wedge(Vector3(0,1.53,side*.53)*size,Vector3(0,-8.14,side*.34)*size,
			Vector2(.81,.64)*size,Vector2(.31,.24)*size,blade,BR)
	box(0, 2.4 * size, 0, 5.26 * size, 1.23 * size, 1.44 * size, handle, BR)
	for s in [-1, 1]:
		box(0,-1.69*size,s*.83*size,.26*size,5.83*size,.31*size,IVORY,LIT)
		box(s * 2.44 * size, 1.86 * size, 0, 1.29 * size, 2.41 * size, 1.18 * size, handle, BR,
			Vector3(0, 0, s * 32))
	box(0, 4.64 * size, 0, 1.08 * size, 3.69 * size, 1.21 * size, BRONZE, BR)
	box(0, 6.61 * size, 0, 1.71 * size, 1.06 * size, 1.73 * size, handle, BR)
	var cord := SCARF if path != 1 else COBALT
	strip([Vector3(0,6.92,0)*size,Vector3(2.36,7.17,0)*size,Vector3(3.14,5.73,.26)*size],
		.49,.51,cord,Finish.PLUSH,.12)
	box(3.16*size,5.68*size,.28,1.,.89,.93,handle,BR)
	for i in 3:box((3.29+.39*i)*size,(4.88-i*.27)*size,.23, .49,1.72,.77,cord,Finish.PLUSH,Vector3(0,0,19))
	box(0, 2.46 * size, 0.64 * size, 1.56 * size, 1.53 * size, 0.78 * size, handle, BR, Vector3(0, 0, 45))
	for i in 3:
		box(0, (3.63 + i * 1.02) * size, 0, 1.27 * size, 0.41 * size, 1.47 * size, handle, BR)
		box((1.27 + i * 0.31) * size, (1.81 - i * 2.11) * size, 0, 0.38 * size, 0.41 * size, 0.41 * size, edge, CORE)

func _coiling_dragon() -> void:
	var scale_color := JADE if path == 0 else COBALT if path == 1 else Color("5e41a0")
	var accent := SEA if path == 0 else JADE_COIL if path == 1 else Color("926deb")
	var energy := COOL if path == 0 else JEWEL if path == 1 else Color("d468ff")
	_plinth()
	joint(J.BODY)
	slab(0, 6.32, 0, 16.13, 3.11, 16.13, 3.14, STONE)
	slab(0, 8.45, 0, 14.51, 2.17, 14.51, 2.72, GILT, BR)
	slab(0, 17.39, 0, 10.24, 16.27, 10.24, 2.44, STONE)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i, 0))
		box(0, 16.93, 5.41, 1.33, 15.66, 0.74, IVORY_SHADE)
		box(0, 17.04, 5.57, 0.79, 15.94, 0.94, PEARL)
		box(0, 9.33, 6.34, 3.37, 2.27, 1.22, BRONZE, BR)
		box(0, 9.33, 7.02, 2.07, 1.01, 0.57, GILT, BR)
		pop()
	# Two banks of auspicious cloud and the lotus collar of the pillar.
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45.*i,0))
		mask(0,7.41,7.41,4.2,4.12,1.33,1.07,PEARL,Finish.PORCELAIN)
		box(0,8.72,7.43,2.42,2.4,1.23,STONE,Finish.PORCELAIN,Vector3(0,0,45))
		pop()
	for side in [-1,1]:
		push(Vector3(side*13.41,17.92-side*6.26,-3.67*side),Vector3(0,side*26,0))
		joint(J.FLOAT)
		_cloud(0,0,0,.85)
		_cloud(side*3.94,.86,-2.17,.54)
		box(0,.37,-1.87,5.73,1.72,2.64,STONE)
		pop()
	joint(J.BODY)
	mask(0, 22.04, 5.98, 7.27, 7.31, 1.65, 1.57, GILT, BR)
	mask(0, 22.04, 6.89, 5.86, 5.91, 0.86, 1.16, scale_color)
	motif(CLOUD, Vector3(0, 22.05, 7.39), 0.51, 0.39, STONE)
	slab(0, 26.12, 0, 12.81, 1.88, 12.81, 2.33, GILT, BR)
	slab(0, 27.66, 0, 10.23, 1.59, 10.23, 2.09, BRONZE, BR)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i, 0))
		joint(J.PETAL, Vector3(0, 27.67, 4.37))
		box(0, 29.23, 5.12, 3.23, 3.39, 1.64, GILT, BR, Vector3(36, 0, 0))
		box(0, 30.92, 6.24, 1.75, 2.11, 1.53, GLINT, BR, Vector3(31, 0, 0))
		pop()
	var points: Array[Vector3] = []
	for i in 47:
		var u := i/46.
		var a := -.71+11.19*u
		var radius := 8.69+1.63*sin(PI*u)+4.17*pow(1.-u,12.)
		points.append(Vector3(sin(a)*radius,6.81+23.77*u+1.51*pow(1.-u,8.),cos(a)*radius))
	points.append_array([Vector3(-9.87, 32.73, -5.03), Vector3(-10.61, 35.64, -6.19),
		Vector3(-10.51, 38.22, -7.89), Vector3(-9.42, 40.92, -9.46),
		Vector3(-7.41, 43.11, -10.31), Vector3(-4.63, 44.72, -10.11),
		Vector3(-1.51, 45.41, -8.23), Vector3(0.0, 45.64, -4.07)])
	joint(J.BODY)
	for i in range(1, points.size()):
		var a := points[i - 1]
		var b := points[i]
		var size := clampf(i/17.+.18,.21,1.)
		var width := 6.43*size
		var d := a.distance_to(b) + 0.43
		along(a, b)
		joint(J.SPINE)
		mask(0, 0, 0, width, width * 0.94, d, width * 0.21, scale_color)
		box(0, -width * 0.41, 0, width * 0.66, width * 0.29, d + 0.09, STONE)
		for s: int in [-1, 1]:
			var glint := (i + s * 2) % 5
			var hue := accent.darkened(0.055 * absf(glint)) if glint != 0 else scale_color.darkened(0.13)
			box(s * width * 0.46, -0.36, 0, width * 0.19, width * 0.39, d * 0.91, hue, 0, Vector3(-18, 0, 0))
			box(s * width * 0.32, width * 0.34, 0.21, width * 0.29, width * 0.27, d * 0.89, accent.darkened(0.066 * absf(glint)), 0, Vector3(-11, 0, s * 18))
			if i % 2 == 0:
				box(s * width * 0.51, width * 0.13, -0.25, width * 0.2, width * 0.26, d * 0.78, accent, 0, Vector3(40, 0, 0))
		var h := (2.37 if i%3==0 else 1.52)*size
		wedge(Vector3(0,width*.34,.68),Vector3(0,width*.51+h,-.86),
			Vector2(width*.32,1.68),Vector2(width*.17,.53),GILT,BR)
		if i%3==0 and i>9:
			for side in [-1,1]:
				box(side*width*.455,.26,.31,width*.17,1.71,1.68,GILT,BR,Vector3(45,0,0))
		pop()
	for i in 3:
		push(Vector3.ZERO, Vector3(0, i * 120, 0))
		joint(J.BODY)
		_cloud(0, 6.61, 9.71, 0.76, STONE)
		pop()
	# The front claws grow from the upper coil, fingers curled around the
	# lightning pearl. Their tips close as the gem rises.
	for s:int in [-1,1]:
		var p := Vector3(s*4.44,26.23,-.31)
		joint(J.LEFT if s<0 else J.RIGHT,p)
		var elbow := Vector3(s*8.81,31.34,.68)
		var wrist := Vector3(s*5.57,32.16,7.41)
		wedge(p,elbow,Vector2(3.06,3.47),Vector2(2.79,2.83),scale_color)
		wedge(elbow,wrist,Vector2(3.04,2.97),Vector2(2.43,2.61),accent)
		mask(wrist.x,wrist.y,wrist.z,3.59,3.66,4.31,.76,GILT,BR)
		for k in 3:
			var hook := wrist + Vector3(s*(.76-k*.67),1.26+k*.82,.56+k*1.17)
			wedge(wrist+Vector3(0,0,k*.65),hook,Vector2(1.54,1.57),Vector2(1.36,1.26),GOLD,BR)
			wedge(hook,hook+Vector3(-s*1.74,.96,.41),Vector2(1.59,1.47),Vector2(.37,.31),PEARL,Finish.PORCELAIN)
	_dragon_face(scale_color, accent, energy)
	_dragon_pearl(energy)
	if rank >= 2:
		for s: int in [-1, 1]:
			_thunder_drum(s,27.57,17.23,accent,energy)
			if rank>=3:
				_thunder_drum(s,38.41,19.73,scale_color,energy)
			var p := Vector3(s * 8.04, 20.14, -1.46)
			var elbow := Vector3(s * 13.91, 20.26, 2.89)
			var paw := Vector3(s * 13.04, 18.74, 7.43)
			joint(J.FIN, p)
			link(p, elbow, 2.62, 2.67, scale_color)
			link(elbow, paw, 2.04, 2.04, accent)
			box(paw.x, paw.y, paw.z, 4.31, 3.07, 2.84, GILT, BR)
			for k in 3:
				box(paw.x + (k - 1) * 1.44, paw.y - 0.22, paw.z + 1.61, 1.01, 1.54, 2.41, GLINT, BR)
			_cloud(paw.x, paw.y - 2.51, paw.z - 1.21, 0.79)
	if rank >= 3:
		joint(J.COUNTER)
		for i in 4:
			push(Vector3.ZERO, Vector3(0, i * 90, 0))
			_cloud(0, 11.44 + i * 4.42, 12.19, 0.54)
			pop()
	if path == 1:
		# Alternate drums are joined by a pair of high lightning forks.
		for s:int in [-1,1]:
			push(Vector3(s*20.03,38.66,-3.87))
			joint(J.SHUTTLE)
			wedge(Vector3(0,.37,0),Vector3(s*1.42,10.86,0),Vector2(2.17,2.23),Vector2(1.14,1.37),GILT,BR)
			push(Vector3(s*1.43,11.34,0))
			mask(0,0,0,5.31,5.36,4.53,1.33,scale_color,Finish.CRYSTAL)
			box(0,0,2.16,2.31,2.31,.76,energy,LIT,Vector3(0,0,45))
			for k in [-1,1]:
				wedge(Vector3(k*1.11,1.37,0),Vector3(k*3.86,6.21,0),Vector2(1.66,1.61),Vector2(.87,.94),GILT,BR)
			pop()
			joint(J.DISCHARGE)
			strip([Vector3(s*1.43,11.34,0),Vector3(-s*2.14,13.87,-1.31),Vector3(-s*1.77,15.41,-2.93),
				Vector3(-s*7.31,14.69,-3.61),Vector3(-s*9.81,17.47,-4.11)],.47,.56,energy,CORE)
			pop()
	elif path==2:
		push(Vector3(0,41.67,-14.87))
		joint(J.WHEEL)
		ring(0,0,0,18.77,1.67,2.63,GILT,BR,16)
		ring(0,0,.83,17.98,.79,1.76,energy,Finish.VITREOUS,16)
		for i in 8:
			push(Vector3.ZERO,Vector3(0,0,i*45))
			wedge(Vector3(0,16.37,.51),Vector3(0,23.31,.24),Vector2(6.17,2.96),Vector2(.66,1.17),WISTERIA,Finish.CRYSTAL)
			box(0,19.23,2.13,2.37,2.39,1.13,energy,LIT,Vector3(0,0,45))
			pop()
		pop()

func _thunder_drum(s: int, y: float, x: float, lacquer: Color, energy: Color) -> void:
	joint(J.BODY)
	strip([Vector3(s * 6.61, y - 7.31, -6.43), Vector3(s * (x - 2.83), y - 4.91, -4.61),
		Vector3(s * x, y, -3.61)], 1.67, 1.69, GILT, BR)
	push(Vector3(s * x, y, -3.47), Vector3(-17, s * 19, s * 7))
	joint(J.SHUTTLE)
	mask(0, 0, 0, 8.46, 8.31, 4.71, 1.79, lacquer)
	mask(0, 0, 1.69, 7.61, 7.43, 2.67, 1.41, PRUSSIAN)
	ring(0, 0, 2.53, 4.11, 1.04, 1.67, GILT, BR)
	ring(0, 0, -1.84, 3.89, 1.14, 1.51, BRONZE, BR)
	motif(["...#.", "..##.", ".##..", "#####", "..##.", ".##..", ".#..."],
		Vector3(0, 0, 3.19), 0.83, 0.63, energy, LIT)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, i * 90))
		box(0, 4.06, 3.51, 0.83, 0.79, 0.57, GLINT, BR, Vector3(0, 0, 45))
		pop()
	joint(J.STREAMER, Vector3(0, -4.61, 0))
	strip([Vector3(0, -4.61, 0), Vector3(s * 1.91, -6.37, 0.63),
		Vector3(s * 2.13, -8.73, 0.14), Vector3(s * 0.61, -11.17, 0.01)],
		1.61, 1.46, CINNABAR, Finish.PLUSH, 0.57)
	pop()

func _dragon_pearl(energy: Color) -> void:
	var center := Vector3(0,35.36,6.43)
	joint(J.JEWEL, center)
	push(center)
	slab(0,0,0,7.86,3.14,7.86,2.14,WATER if path==0 else energy,Finish.CRYSTAL)
	for s in [-1,1]:
		wedge(Vector3(0,s*1.33,0),Vector3(0,s*3.76,0),Vector2.ONE*6.84,Vector2.ONE*4.61,energy,Finish.CRYSTAL)
		box(0,s*3.77,0,3.71,.91,3.69,ICE,LIT)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		box(0,0,3.94,2.83,2.83,.56,energy,LIT,Vector3(0,0,45))
		box(.32,.69,4.28,1.29,1.29,.41,ICE,CORE,Vector3(0,0,45))
		pop()
	pop()
	tip(center)
	joint(J.DISCHARGE)
	for s: int in [-1, 1]:
		strip([Vector3(0, 38.09, 2.63), Vector3(s * 3.31, 39.12, 3.28),
			Vector3(s * 4.61, 37.26, 2.16), Vector3(s * 6.73, 37.88, 2.01),
			Vector3(s * 5.41, 34.14, 3.02), Vector3(s * 3.11, 33.67, 3.27)], 0.47, 0.46, energy, CORE)
		strip([Vector3(0,35.46,7.41), Vector3(s*1.64,37.81,9.57),
			Vector3(s*5.61,38.11,9.86),Vector3(s*7.59,40.21,9.13)], 0.33, 0.35, ICE, CORE, 0.57)

func _dragon_face(hide: Color, scales: Color, energy: Color) -> void:
	push(Vector3(0, 48.26, -3.08), Vector3(-5, 0, 0))
	joint(J.DRAGON_HEAD)
	slab(0, 0.12, 1.02, 12.81, 7.71, 12.13, 2.16, hide)
	slab(0, 3.68, -0.51, 11.42, 3.01, 10.74, 1.77, scales)
	slab(0, -1.15, 8.37, 8.57, 3.34, 9.57, 1.31, hide)
	slab(0, -2.48, 8.32, 8.38, 1.27, 10.03, 1.33, STONE)
	slab(0, 0.15, 11.38, 7.73, 2.97, 4.84, 0.86, scales)
	mask(0, -0.21, 13.74, 7.71, 3.68, 3.96, 0.93, scales)
	mask(0, -1.92, 13.94, 7.66, 1.71, 4.18, 0.51, STONE)
	box(0, -3.37, 6.87, 6.11, 1.62, 9.03, CARMINE)
	for i in 5:
		box(0, 5.11 + i * 0.24, 2.83 - i * 2.22, 4.12 - i * 0.47, 1.68, 2.68, STONE, Finish.PLUSH, Vector3(-23, 0, 0))
	for s: int in [-1, 1]:
		joint(J.DRAGON_HEAD)
		# Swept locks turn behind the horns. Stagger the roots to expose a
		# triangular blue ear and give the back of the head a soft ridge.
		wedge(Vector3(s*5.31,3.26,2.43),Vector3(s*9.73,6.31,-2.67),Vector2(3.22,3.72),Vector2(.47,.76),hide)
		wedge(Vector3(s*5.91,3.67,3.19),Vector3(s*9.46,6.27,-2.23),Vector2(1.86,1.78),Vector2(.56,.33),energy,Finish.CRYSTAL)
		box(s * 2.42, 0.87, 15.69, 1.63, 1.03, 0.66, DEEP)
		box(s * 2.44, 1.39, 14.27, 1.89, 1.03, 2.71, scales)
		box(s * 4.55, 1.29, 6.61, 4.02, 2.74, 2.57, DEEP, 0, Vector3(0, s * 34, s * 18))
		box(s * 4.82, 1.41, 7.58, 2.51, 1.77, 1.37, SUNSET, LIT)
		box(s * 4.84, 1.42, 8.34, 0.66, 1.49, 0.47, INK_WOOD)
		box(s * 4.91, 1.72, 8.63, 0.46, 0.56, 0.29, PEARL, LIT)
		box(s * 4.05, 3.13, 6.1, 6.58, 1.84, 3.71, STONE, 0, Vector3(-7, s * 29, s * 21))
		box(s * 6.18, 1.36, 4.34, 1.14, 1.43, 2.94, SUNSET, LIT)
		box(s * 6.1, 3.17, 2.14, 2.26, 2.07, 7.83, STONE, 0, Vector3(12, 0, 0))
		for k in 3:
			box(s * (5.81 + k * 0.76), 4.24 + k * 0.41, 3.14 - k * 1.81, 1.93, 1.01, 3.23, PEARL, Finish.PLUSH, Vector3(-12, -s * 23, 0))
		# Swept forked horns, ivory cheek fins and a tiered, windblown mane.
		plume([Vector3(s*3.27,4.27,-.85),Vector3(s*5.89,6.65,-3.29),Vector3(s*8.11,10.29,-7.65),Vector3(s*8.57,14.84,-13.07)],
			[Vector2(3.27,2.89),Vector2(2.74,2.43),Vector2(2.31,2.17),Vector2(.79,.71)],[BRONZE,GOLD,GILT],BR)
		wedge(Vector3(s*6.11,6.89,-3.29),Vector3(s*5.31,12.47,-5.91),Vector2(1.81,1.73),Vector2(.49,.63),GLINT,BR)
		wedge(Vector3(s*7.93,9.71,-6.67),Vector3(s*13.43,12.74,-9.03),Vector2(1.73,1.56),Vector2(.43,.56),GILT,BR)
		if rank >= 2:
			strip([Vector3(s * 5.88, 6.74, -3.47), Vector3(s * 9.15, 7.04, -4.64),
				Vector3(s * 11.21, 9.36, -5.93), Vector3(s * 11.34, 11.33, -6.65)], 1.71, 1.77, GILT, BR, 0.43)
			box(s * 7.88, 7.17, -4.23, 1.92, 2.18, 1.79, energy, LIT)
		if rank >= 3:
			push(Vector3(s * 2.77, 6.11, -2.54), Vector3(-19, 0, -s * 13))
			box(0, 2.34, 0, 1.79, 4.68, 1.79, GILT, BR)
			box(0, 5.15, 0, 1.33, 2.45, 1.43, energy, LIT)
			pop()
		wedge(Vector3(s*3.13,-2.67,13.41),Vector3(s*2.77,-6.31,12.63),Vector2(1.58,1.47),Vector2(.33,.43),PEARL,Finish.PORCELAIN)
		for j in 3:
			box(s * 3.19, -3.46, 6.41 + 1.51 * j, 0.76, 1.18, 0.79, PEARL)
		joint(J.WHISKER, Vector3(s * 3.17, 0, 10.19))
		strip([Vector3(s * 3.17, 0, 10.19), Vector3(s * 6.61, 0.54, 11.63),
			Vector3(s * 9.47, 2.06, 11.24), Vector3(s * 11.96, 1.17, 10.67),
			Vector3(s * 12.83, -1.73, 10.24), Vector3(s * 11.76, -3.74, 9.86),
			Vector3(s * 9.52, -3.14, 9.31)], 0.88, 0.86, scales, 0, 0.5)
		for i in 6:
			var y := 4.41-i*1.55
			var curl := sin(i*1.83+.37*s)
			var p := Vector3(s*5.51,y,3.03-i*.51)
			var q := Vector3(s*(7.16+.83*curl),y+1.34-.67*i,-1.63)
			var r := Vector3(s*(8.81+1.39*curl),y+1.74-1.12*i,-6.19-i*.44)
			var w := r+Vector3(s*(.16+1.61*curl),-2.83+.53*curl,-4.71)
			var v := w+Vector3(s*(1.73-.79*curl),-.61+1.27*curl,-3.11-i*.74)
			var flick := v+Vector3(s*(1.77+curl*.93),.81+2.16*curl,-4.62)
			joint(J.WHISKER,p)
			plume([p,q,r,w,v,flick],[Vector2(2.36,2.43),Vector2(3.03,3.26),Vector2(2.71,2.39),Vector2(1.76,1.84),Vector2(1.33,1.49),Vector2(.64,.71)],
				[STONE,PEARL,IVORY if i%2==0 else STONE,PEARL,STONE],Finish.PLUSH,Vector3.UP)
		for k in 3:
			var p := Vector3(s*(1.43+1.56*k),3.87,-2.69)
			joint(J.WHISKER,p)
			wedge(p,p+Vector3(s*(.71+k),1.57+k*.71,-8.31),Vector2(3.94,2.87),Vector2(1.19,1.37),STONE,Finish.PLUSH)
	joint(J.DRAGON_JAW, Vector3(0, -3.66, 3.31))
	box(0, -5.97, 7.41, 6.55, 1.64, 9.32, STONE)
	box(0, -5.16, 8.06, 4.51, 0.81, 7.39, CINNABAR)
	for s in [-1, 1]:
		box(s * 2.43, -4.97, 10.89, 0.87, 1.71, 0.83, PEARL)
		box(s * 2.21, -6.94, 8.73, 1.49, 2.17, 3.11, STONE)
	joint(J.DRAGON_HEAD)
	box(0, 4.33, 3.61, 3.81, 3.84, 2.44, GILT, BR, Vector3(-29, 0, 45))
	box(0, 4.81, 4.61, 1.81, 1.81, 0.92, energy, LIT, Vector3(-29, 0, 45))
	pop()


func _garden() -> void:
	var sap := JADE if path == 0 else Color("276448") if path == 1 else Color("9b7930")
	var leaves := Color("4eaa43") if path == 0 else JADE if path == 1 else Color("b5b82c")
	var petals := Color("fd7396") if path == 0 else Color("b549ab") if path == 1 else GOLD
	var spark := Color("ffdab0") if path == 0 else Color("ff74d9") if path == 1 else Color("ffea63")
	_plinth(Color("e5cfac"))
	joint(J.BODY)
	slab(0, 5.13, 0, 21.23, 1.69, 21.23, 4.08, INK_WOOD)
	slab(0, 6.82, 0, 17.42, 2.32, 17.42, 3.52, sap)
	slab(0, 9.09, 0, 15.74, 2.52, 15.74, 3.13, WOOD)
	box(0, 14.67, 0, 12.71, 10.58, 12.71, INK_WOOD)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 90 * i, 0))
		box(0, 14.76, 6.53, 10.13, 9.46, 1.09, STONE)
		mask(0, 14.67, 7.21, 7.89, 7.72, 0.61, 1.59, GILT, BR)
		mask(0, 14.67, 7.6, 6.65, 6.61, 0.58, 1.37, sap)
		for s in [-1,1]:
			var p := Vector3(5.11*s,11.11,7.11)
			var q := Vector3(7.11*s,14.41+rank,6.11)
			strip([p, q, q+Vector3(s*2.74,1.11,.31)], 1.34,1.11,leaves,0,.61)
			box(q.x+s*1.71,q.y+.71,q.z+.41,2.21,1.91,1.71,petals,Finish.PLUSH,Vector3(0,0,31*s))
		if i == 2: _flower(Vector3(0,14.79,8.14),1.24,GLINT,petals)
		else: motif(CLOUD, Vector3(0, 14.79, 8.03), 0.61, 0.43, spark, LIT)
		for side in [-1,1]:
			push(Vector3(7.12*side,9.16,8.21),Vector3(0,side*29,side*12))
			_flower(Vector3.ZERO,.7,petals,GLINT)
			box(.42,1.74,-.13,1.76,2.97,1.42,leaves,0,Vector3(0,0,-34))
			box(-1.01,-1.81,-.41,1.93,3.21,1.22,sap,0,Vector3(0,0,-51))
			pop()
		box(7.01, 14.31, 7.01, 2.41, 12.39, 2.41, CINNABAR if path == 0 else INK_WOOD)
		for h in [10.53, 18.51]:
			box(7.01, h, 7.01, 2.86, 1.31, 2.86, GILT, BR)
		box(0, 9.71, 8.07, 17.62, 1.03, 2.51, BRONZE, BR)
		box(0, 19.97, 7.03, 17.21, 1.56, 2.88, WOOD)
		# Wrapped roots, buds and the short veranda rail.
		strip([Vector3(4.17, 3.28, 10.84), Vector3(8.57, 6.41, 8.96),
			Vector3(9.31, 10.22, 6.69), Vector3(8.56, 13.83, 5.71),
			Vector3(6.29, 17.44, 8.27), Vector3(4.32, 20.75, 9.74)], 1.87, 1.82, sap, 0, 0.57)
		box(8.76, 11.57, 8.13, 4.82, 1.51, 2.27, leaves, 0, Vector3(0, 27, 26))
		box(5.17, 16.03, 8.49, 3.41, 1.17, 2.29, leaves, 0, Vector3(0, 0, -34))
		box(0, 11.17, 9.06, 15.13, 0.68, 0.76, WOOD)
		for k in 4:
			box((k - 1.5) * 4.33, 10.54, 9.06, 0.77, 2.47, 0.76, CINNABAR)
		_flower(Vector3(7.03, 7.43, 9.58), 0.83, petals, spark)
		if rank >= 2:
			_flower(Vector3(8.69, 15.47, 7.67), 0.71, petals, spark)
			box(-7.82, 16.74, 9.13, 0.54, 6.81, 0.47, BRONZE, BR)
			mask(-7.82, 13.62, 9.13, 3.53, 4.86, 3.41, 0.87, petals, LIT)
			box(-7.82, 10.67, 9.13, 2.53, 1.09, 2.47, GILT, BR)
		pop()
	_roof(21.04, 11.27, sap, GILT, false)
	joint(J.BODY)
	slab(0, 24.27, 0, 13.15, 2.36, 13.15, 2.91, BRONZE, BR)
	slab(0, 26.01, 0, 11.45, 1.38, 11.45, 2.06, GILT, BR)
	for i in 9:
		push(Vector3.ZERO,Vector3(0,40*i,0))
		joint(J.PETAL,Vector3(0,24.01,5.42))
		var lip := (26.17 if i==0 else 29.62 if i%2==1 else 31.86)
		var bend := Vector3(0,26.07,9.41)
		var end := Vector3(.74,lip,13.88)
		wedge(Vector3(0,24.29,3.91),bend,Vector2(2.86,1.32),Vector2(6.41,2.31),sap)
		wedge(bend,end,Vector2(6.66,2.47),Vector2(1.09,.91),leaves)
		wedge(bend+Vector3.UP,Vector3(.74,lip+.31,13.98),Vector2(.93,.91),Vector2(.24,.51),leaves.lightened(.34))
		pop()
	# A seed spirit resting both hands on the veranda. Cheeks and eyes
	# stay clear of the leaf rosette, even from the arena camera.
	var h := 33.09+rank*1.17
	var skin := Color("ffdbb2")
	var fringe := Color("078671") if path!=2 else Color("408542")
	joint(J.FLOAT,Vector3(0,h,0))
	slab(0,h-4.91,.16,9.33,6.38,8.47,2.16,leaves)
	slab(0,h+.23,0,13.71,9.87,12.63,2.76,fringe,Finish.PLUSH)
	mask(0,h-.21,4.92,11.48,8.83,5.67,2.06,skin,Finish.PLUSH)
	mask(0,h-2.49,5.03,8.09,5.27,5.91,1.38,Color("ffebd5"),Finish.PLUSH)
	for k in 5:
		var u := k-2
		var height := 8.89-absf(u)*.76
		var pivot := Vector3(2.51*u,h+3.91,-5.11+absf(u)*.84)
		var bend := pivot+Vector3(.27*u,-4.26,-1.86)
		var curl := pivot+Vector3(u*.58,-height,-.49)
		wedge(pivot,bend,Vector2(3.69,3.13),Vector2(3.04,3.77),fringe.lightened(.037*(k%3)),Finish.PLUSH)
		wedge(bend,curl,Vector2(3.33,3.87),Vector2(1.13,1.69),fringe.darkened(.08*(k%2)),Finish.PLUSH)
	push(Vector3(0,h-.14,-8.29),Vector3(0,180,0))
	for s in [-1,1]:
		wedge(Vector3(0,0,0),Vector3(s*3.87,.94,-.31),Vector2(1.87,1.57),Vector2(3.86,2.67),petals,Finish.PLUSH)
		wedge(Vector3(s*.56,-.57,0),Vector3(s*3.21,-4.06,-.12),Vector2(1.59,.76),Vector2(2.07,.96),petals,Finish.PLUSH)
	box(0,0,1.16,2.36,2.36,1.37,GILT,BR,Vector3(0,0,45))
	pop()
	for k in 5:
		var x := (k-2)*2.17
		var y := h+3.84-.59*absf(k-2)
		wedge(Vector3(x,h+5.42,7.14),Vector3(x-.91,y-1.31,8.29),Vector2(2.97,2.43),Vector2(1.36,1.46),fringe.lightened(.04*(k%2)),Finish.PLUSH)
	box(0,h-2.43,8.11,1.64,.47,.62,SCARF)
	box(0,h-2.86,8.11,.93,.46,.61,Color("fe8698"))
	for s:int in [-1,1]:
		joint(J.SEED_EYE,Vector3(0,h,0))
		mask(s*2.76,h,7.91,2.37,3.43,.86,.54,DEEP)
		box(s*2.71,h-.71,8.33,1.72,1.19,.66,JADE,Finish.CRYSTAL)
		box(s*2.71-.31,h+.54,8.37,.77,.83,.59,PEARL,Finish.EYE)
		joint(J.FLOAT,Vector3(0,h,0))
		box(s*4.36,h-1.86,7.83,1.61,.86,.43,Color("fa7b80"),Finish.PLUSH)
		plume([Vector3(s*5.81,h+3.46,5.33),Vector3(s*6.39,h+.04,6.06),Vector3(s*5.31,h-3.19,6.84)],
			[Vector2(3.81,3.93),Vector2(3.19,3.86),Vector2(1.11,1.73)],[fringe,fringe.lightened(.07)],Finish.PLUSH)
		_flower(Vector3(s*6.89,h+.48,7.64),.71,petals,GLINT)
		box(s*6.57,h-1.83,6.73,1.77,2.47,1.85,petals.lightened(.23),Finish.PLUSH,Vector3(0,0,s*16))
		# Bend at the elbow; the fingertips wrap over the leaf rim.
		wedge(Vector3(s*3.79,h-4.31,3.77),Vector3(s*5.41,h-5.73,7.36),Vector2(3.27,3.27),Vector2(2.39,2.56),petals,Finish.PLUSH)
		wedge(Vector3(s*5.41,h-5.73,7.36),Vector3(s*3.61,h-5.83,9.86),Vector2(2.84,2.57),Vector2(2.08,2.24),skin,Finish.PLUSH)
		mask(s*3.43,h-5.66,10.07,3.58,2.51,2.77,.73,skin,Finish.PLUSH)
		for k in 3:
			box(s*3.49+(k-1)*.84,h-5.99,11.29,.73,1.36,.78,skin,Finish.PLUSH)
	_flower(Vector3(0,h-5.72,8.66),.82,GILT,spark)
	tip(Vector3(0,h-5.72,10.24))
	for layer in 2:
		for i in (9 if layer==0 else 6):
			push(Vector3(0,h+3.69+layer*1.31,.31),Vector3(0,40*i+15 if layer==0 else 60*i,0))
			joint(J.COROLLA_HOOD,Vector3(0,0,3.17))
			var cup := Vector3(0,1.36+layer*2.07,7.31-1.48*layer)
			var end := Vector3(.31,4.31+layer*2.31,11.64-5.21*layer)
			wedge(Vector3(0,.41,1.03),cup,Vector2(3.94,2.16),Vector2(6.09,3.98),petals.darkened(.17 if layer==0 else .08),Finish.PLUSH)
			wedge(cup,end,Vector2(6.03,4.21),Vector2(4.53,2.17),petals.lightened(.09+layer*.17),Finish.PLUSH)
			wedge(cup+Vector3(0,.56,1.83),end+Vector3(0,0,.73),Vector2(1.16,.79),Vector2(.54,.48),petals.lightened(.41),Finish.PLUSH)
			pop()
	joint(J.FLOAT,Vector3(0,h,0))
	slab(0,h+8.74,0,8.21,3.61,8.26,1.83,GOLD,BR)
	slab(0,h+10.59,0,6.87,1.43,6.84,1.77,HONEY,Finish.CRYSTAL)
	for k in 7:
		var t := k*TAU/7.
		box(sin(t)*2.61,h+11.43,cos(t)*2.61,1.39,1.47,1.43,GLINT,BR)
	box(0,h+11.48,0,2.43,2.27,2.36,spark,LIT,Vector3(0,45,0))
	if rank >= 2:
		for s: int in [-1, 1]:
			var p := Vector3(s * 7.61, 24.46, -2.73)
			joint(J.VINE, p)
			strip([p, Vector3(s * 10.04, 27.91, -2.39), Vector3(s * 13.47, 30.44, -3.37),
				Vector3(s * 14.36, 34.81, -3.04), Vector3(s*14.11,37.97,-2.59)],
				2.47, 2.44, sap, 0, 0.61)
			box(s * 15.36, 31.19, -2.77, 5.11, 1.79, 2.87, leaves, 0, Vector3(0, 0, s * 27))
			box(s * 11.07, 34.06, -3.71, 4.66, 2.01, 2.47, leaves, 0, Vector3(0, 0, -s * 19))
			push(Vector3(s*14.19,37.84,-2.04), Vector3(-29, s * 11, 0))
			_flower(Vector3.ZERO, 1.79, petals, spark)
			_flower(Vector3(0, 0, 1.31), 1.01, petals.lightened(0.29), GILT)
			pop()
			if rank >= 3:
				strip([Vector3(s * 12.36, 36.27, -3.11), Vector3(s * 12.71, 43.19, -4.67),
					Vector3(s * 8.57, 47.24, -6.71), Vector3(s * 4.31, 48.51, -6.67)],
					1.94, 1.97, sap, 0, 0.71)
				_flower(Vector3(s * 9.13, 46.74, -5.04), 1.19, spark, GILT)
				box(s * 7.31, 48.69, -5.87, 4.77, 1.86, 3.01, leaves, 0, Vector3(0, 0, -s * 31))
	if rank >= 3:
		joint(J.ORBIT)
		for i in 5:
			push(Vector3.ZERO, Vector3(0, i * 72, 0))
			_flower(Vector3(0,h-7.31+(i%2)*1.13,14.46),.59,petals,spark)
			pop()
	if path == 1:
		for s: int in [-1, 1]:
			# Unfurl two climbing roses outside the crown. The open curl has
			# a distinct silhouette in profile and a dark thorn on each knuckle.
			var base := Vector3(s*6.43,22.96,-7.13)
			joint(J.VINE,base)
			var prev := base
			for i in 15:
				var a := i*.49
				var x := s*(9.71+3.31*sin(a)+.63*i)
				var y := 24.41 + i*2.27
				var q := Vector3(x,y,-7.14+2.03*cos(a))
				wedge(prev,q,Vector2(2.61,2.54),Vector2(2.36,2.24),sap,Finish.PLUSH)
				if i%2==0:
					wedge(q,q+Vector3(3.69*s,2.19,.97),Vector2(2.84,2.81),Vector2(.39,.61),petals,Finish.PLUSH)
				prev = q
			var curl := prev+Vector3(-s*5.37,3.19,1.36)
			strip([prev,prev+Vector3(-s*2.61,3.31,0),curl,curl+Vector3(-s*2.77,-1.69,.31)],
				2.27,2.31,sap,0,.71)
			_flower(curl+Vector3(-s*3.12,-2.37,.99),1.12,petals,HONEY)
	elif path == 2:
		push(Vector3(0,h+4.37,-8.71))
		joint(J.WHEEL)
		ring(0,0,0,17.07,1.31,2.14,GILT,BR,16)
		for i in 16:
			push(Vector3.ZERO,Vector3(0,0,i*22.5))
			wedge(Vector3(0,16.41,.17),Vector3(1.66,20.84,-.49),Vector2(1.81,1.84),Vector2(2.87,1.17),HONEY if i%2==0 else GOLD,BR)
			box(0,17.06,1.26,1.84,1.83,.91,spark,Finish.VITREOUS,Vector3(0,0,45))
			pop()
		pop()

func _flower(pos: Vector3, size: float, petal: Color, center: Color) -> void:
	var step := size * 1.63
	for i in 5:
		var a := i * TAU / 5
		box(pos.x + sin(a) * step, pos.y + cos(a) * step, pos.z, size * 1.92, size * 1.89, size * 1.46, petal, 0, Vector3(0, 0, -rad_to_deg(a)))
	box(pos.x, pos.y, pos.z + size * 0.35, size * 1.79, size * 1.79, size * 1.44, center, LIT)

func _fire_lance() -> void:
	var paint := CINNABAR if path == 0 else CARMINE if path == 1 else DEEP
	var ore := INK_WOOD if path != 2 else PRUSSIAN
	var trim := GILT if path != 2 else IVORY
	var energy := FIRE if path != 2 else JEWEL
	var mane := SCARF if path == 0 else Color("f06319") if path == 1 else JADE
	_plinth()
	joint(J.BASE)
	slab(0, 5.93, 0, 25.47, 2.19, 25.47, 4.91, WOOD)
	slab(0, 7.37, 0, 23.63, 1.03, 23.63, 4.51, GILT, BR)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 90 * i, 0))
		box(0,6.11,12.77,11.73,4.93,1.81,INK_WOOD)
		for k in 4:
			box((k-1.5)*2.54,6.16,13.87,1.84,2.89,.64,CARMINE)
			box((k-1.5)*2.54,6.17,14.23,1.03,1.91,.39,energy,LIT)
		for side in [-1,1]:
			box(0,6.14+side*2.29,13.41,14.11,.83,1.83,GILT,BR)
			box(side*7.36,6.11,12.11,3.73,5.16,3.76,STONE,Finish.PORCELAIN)
		_cloud(8.73, 6.54, 10.37, 0.61)
		pop()
	joint(J.BEARING)
	slab(0, 9.06, 0, 18.39, 2.23, 18.36, 4.42, ore)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, i * 30, 0))
		box(0, 9.16, 9.36, 3.93, 1.84, 1.47, trim, BR)
		pop()
	joint(J.BODY)
	slab(0, 11.51, 0, 19.99, 3.61, 19.74, 3.16, paint)
	slab(0,13.56,0,20.41,1.04,20.34,3.27,trim,BR)
	push(Vector3(0,14.28,10.35),Vector3(-24,0,0))
	mask(0,0,0,11.61,6.08,1.86,.97,paint)
	mask(0,0,.96,9.72,4.89,1.25,.86,trim,BR)
	mask(0,0,1.78,8.81,4.04,.64,.72,BRONZE,BR)
	motif(["....xx.....","...x..x.xxx","..x..x.x..x",".x.xx.....x","xx...xxxxx."],Vector3(0,.06,2.14),.56,.28,GLINT,BR)
	pop()
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s*7.93,16.37,-.51,3.91,9.74,19.66,paint,0,Vector3(-6,0,0))
		box(s * 8.53, 21.24, -0.47, 3.11, 1.27, 17.23, trim, BR, Vector3(-6, 0, 0))
		push(Vector3(s * 10.53, 16.92, 0.61), Vector3(0, s * 90, 0))
		joint(J.DRUM)
		ring(0, 0, 0, 6.84, 1.64, 3.37, ore, FE, 12)
		ring(0, 0, 1.58, 6.67, 0.78, 0.96, trim, BR, 12)
		for k in 8:
			push(Vector3.ZERO, Vector3(0, 0, k * 45))
			box(0, 3.72, 0, 1.17, 5.57, 1.79, CEDAR)
			box(0, 6.67, 1.94, 0.87, 0.86, 0.63, GILT, BR, Vector3(0, 0, 45))
			pop()
		mask(0, 0, 0, 5.93, 5.91, 4.33, 1.29, paint)
		box(0, 0, 2.11, 3.56, 3.57, 1.34, trim, BR, Vector3(0, 0, 45))
		box(0, 0, 2.89, 1.81, 1.81, 1.01, energy, LIT, Vector3(0, 0, 45))
		pop()
		joint(J.BODY)
		box(s * 7.97, 17.11, -9.31, 2.19, 3.16, 4.14, ore)
		_bell(s*7.97,16.31,-10.93)
		push(Vector3(8.46*s,20.87,7.91))
		joint(J.BELL)
		mask(0,0,0,3.31,3.61,3.09,.77,trim,BR)
		box(0,-1.79,0,2.64,1.54,2.69,SCARF,Finish.PLUSH)
		taper(0,-5.36,0,Vector2(2.81,2.49),Vector2(1.31,1.38),6.42,SCARF,Finish.PLUSH)
		box(0,-2.36,0,2.34,.63,2.31,trim,BR)
		pop()
	joint(J.CANNON, Vector3(0, 20.01, 0))
	push(Vector3(0,23.14,.93),Vector3(-21,0,0))
	var bore := 6.73 + (1.57 if path == 2 else 0.0)
	var end := 17.61+(2.03 if rank>=3 else 0.)
	mask(0, 0, -0.84, bore * 1.92, bore * 1.94, 24.91, bore * 0.44, ore, FE)
	mask(0, 0, -11.61, bore * 1.54, bore * 1.57, 4.61, bore * 0.29, BRONZE, BR)
	# Read the loaded breech from the rear, including during recoil.
	ring(0,0,-14.11,4.36,1.81,2.87,paint,0,12)
	ring(0,0,-15.43,3.27,.81,1.23,trim,BR,12)
	mask(0,0,-15.19,6.21,6.21,1.12,1.64,energy,LIT)
	for i in 4:
		box(0,0,-15.93,.49,6.16,.49,BRONZE,BR,Vector3(0,0,45*i))
	box(0,0,-16.04,1.89,1.89,.74,GLINT,CORE,Vector3(0,0,45))
	for side in [-1,1]:
		var knot := Vector3(side*8.94,-2.91,-16.72)
		strip([Vector3(side*5.,3.47,-9.71),Vector3(side*8.42,2.17,-13.75),
			Vector3(side*8.93,-1.21,-16.26),knot],.94,1.04,SCARF,Finish.PLUSH,.79)
		push(knot,Vector3(21,0,0))
		joint(J.POWDER_CORD)
		box(0,0,0,1.99,1.89,1.97,trim,BR)
		taper(0,-3.01,0,Vector2(2.23,2.14),Vector2(1.13,1.17),4.87,SCARF,Finish.PLUSH)
		box(0,-1.01,0,1.74,.39,1.77,GOLD,BR)
		pop()
		joint(J.CANNON,Vector3(0,-3.13,-.93).rotated(Vector3.RIGHT,deg_to_rad(21)))
	for i in 4:
		var z := -10.51 + i * 6.62
		ring(0, 0, z, bore - 0.06, 1.37, 1.38, trim, BR)
		if i != 3:
			ring(0, 0, z + 2.71, bore - 0.08, 0.87, 3.74, paint)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 0, i * 45))
		box(0,bore-.24,-.13,5.39,1.21,20.71,paint,Finish.ARMOUR)
		if i%2==0:
			box(0,bore+.66,-.67,1.97,1.33,12.49,trim,BR)
			box(0,bore+1.42,-.67,1.07,.61,8.81,paint)
		pop()
	ring(0,0,7.37,bore+.27,1.49,2.71,trim,BR,12)
	ring(0,0,-9.17,bore+.14,1.34,1.83,trim,BR,12)
	ring(0,0,end-5.07,bore,2.13,8.91,paint,Finish.ARMOUR,12)
	ring(0,0,end-3.21,bore-1.29,1.04,5.46,ore,FE,12)
	ring(0,0,end-2.88,bore-1.91,.53,4.16,CARMINE if path!=2 else TEAL,0,12)
	mask(0,0,end-5.64,10.33,10.33,1.13,1.98,energy,Finish.CRYSTAL)
	mask(0,0,end-5.03,7.72,7.74,1.43,1.81,energy,LIT)
	mask(0,0,end-4.41,4.29,4.31,1.52,1.11,LEMON,CORE)
	tip(Vector3(0,0,end+4.56))
	# Hammered upper lip and two nostrils. Keep the rim broken below
	# the cheeks so that the muzzle really opens on the return stroke.
	push(Vector3(0,0,end))
	var radius := bore-.39
	mask(0,radius+.17,.81,13.54,3.52,6.42,1.19,trim,BR)
	mask(0,radius+.97,3.47,8.67,3.21,3.44,.96,GOLD,BR)
	box(0,radius+.23,4.89,7.64,1.13,1.41,GLINT,BR)
	for s:int in [-1,1]:
		box(s*2.47,radius+1.51,5.24,1.87,1.06,.66,BRONZE,BR,Vector3(0,0,s*21))
		box(s*2.38,radius+1.62,5.62,1.08,.61,.41,ore,FE,Vector3(0,0,s*21))
		wedge(Vector3(s*4.36,radius-.71,3.14),Vector3(s*3.81,radius-4.53,4.26),
			Vector2(2.04,1.97),Vector2(.41,.57),PEARL,Finish.PORCELAIN)
		wedge(Vector3(s*2.53,radius-1.21,2.76),Vector3(s*2.33,radius-2.84,3.06),
			Vector2(1.52,1.41),Vector2(.41,.53),STONE,Finish.PORCELAIN)
		mask(s*4.79,radius+2.02,-2.38,7.33,7.13,7.71,1.63,paint,Finish.ARMOUR)
		box(s*4.59,radius+2.51,1.37,6.34,3.69,1.31,ore,FE,Vector3(0,0,s*17))
		box(s*4.55,radius+2.39,2.21,4.41,2.36,1.42,JEWEL if path==0 else energy,LIT,Vector3(0,0,s*17))
		box(s*4.13,radius+2.24,2.91,1.24,1.93,.71,DEEP,FE)
		box(s*3.81,radius+2.74,3.38,.69,.71,.28,PEARL,Finish.EYE)
		wedge(Vector3(s*1.41,radius+3.61,2.57),Vector3(s*7.93,radius+5.73,-.61),
			Vector2(3.79,2.69),Vector2(2.07,1.53),trim,BR)
		var base := Vector3(s*5.87,radius+4.11,-3.92)
		var fork := Vector3(s*8.64,radius+7.81,-9.43)
		var horn := Vector3(s*(10.31+rank*.63),radius+8.21+rank*.89,-15.26)
		wedge(base,fork,Vector2(3.07,3.17),Vector2(2.33,2.71),trim,BR)
		wedge(fork,horn,Vector2(2.69,2.81),Vector2(1.12,1.03),trim,BR)
		wedge(horn,horn+Vector3(s*.71,2.41,-1.83),Vector2(1.16,1.12),Vector2(.31,.33),GLINT,BR)
		wedge(fork,fork+Vector3(-s*.81,3.38,-2.11),Vector2(2.21,1.92),Vector2(.53,.64),trim,BR)
		wedge(Vector3(s*(radius-.77),4.88,.11),Vector3(s*(radius+.53),.26,-1.13),Vector2(3.76,4.31),Vector2(2.31,3.41),trim,BR)
		wedge(Vector3(s*(radius+.53),.51,-1.11),Vector3(s*(radius-.94),-4.46,-.54),Vector2(2.81,3.58),Vector2(2.09,4.16),GOLD,BR)
		for k in 3:
			var a := Vector3(s*(radius+.91),3.61-k*2.59,-1.71)
			wedge(a,a+Vector3(s*(2.61-.54*k),1.19-k*.77,-3.66),Vector2(2.36,3.03),Vector2(1.27,2.17),paint,Finish.ARMOUR)
		wedge(Vector3(s*(radius+.51),1.67,.61),Vector3(s*(radius+.81),-.86,1.11),Vector2(1.91,1.43),Vector2(.81,1.33),trim,BR)
		wedge(Vector3(s*5.26,2.17,1.41),Vector3(s*8.49,4.91,-1.73),Vector2(2.33,1.76),Vector2(2.92,2.64),GOLD,BR)
		var p := Vector3(s*6.04,radius-.39,2.63)
		strip([p,p+Vector3(s*2.49,-1.61,.19),p+Vector3(s*4.52,-1.52,-2.56),
			p+Vector3(s*5.06,.24,-5.88)],1.69,1.57,PEARL,Finish.PORCELAIN,.48)
		for k in (2 if rank<=2 else 4):
			var neck := Vector3(s*(bore+.37),4.49-2.66*k,-1.88)
			var flare := Vector3(s*(bore+3.48+k*.78),5.72-2.79*k,-7.61)
			var tuft := Vector3(s*(bore+5.97+k*.97),7.71-3.23*k,-12.11-k*.71)
			wedge(neck,flare,Vector2(3.06,3.42),Vector2(2.63,3.93),mane,Finish.ARMOUR)
			wedge(flare,tuft,Vector2(2.81,3.73),Vector2(.51,.92),trim if k%2==0 else paint,BR)
		if rank>=3:
			for k in 3:
				var q := Vector3(s*8.25,4.72-k*3.72,-7.97)
				var v := q+Vector3(s*(5.86+k*1.12),3.14-k*3.71,-2.14)
				var w := v+Vector3(s*(1.66+k*.8),5.16-k*3.54,-3.81)
				wedge(q,v,Vector2(3.23,4.11),Vector2(2.47,3.34),trim,BR)
				wedge(v,w,Vector2(2.71,3.76),Vector2(.83,1.12),mane if path!=0 else SCARF,Finish.ARMOUR)
				if path==1:
					wedge(w,w+Vector3(s*2.06,5.83-k*3.47,-4.62),Vector2(2.11,2.38),Vector2(.31,.47),FIRE,Finish.VITREOUS)
		if path==2:
			push(Vector3(s*10.37,-3.02,-5.17),Vector3(0,s*28,0))
			ring(0,0,0,4.81,1.68,3.14,trim,BR)
			mask(0,0,-.14,7.67,7.68,2.77,1.79,TEAL)
			motif(CLOUD,Vector3(0,0,1.46),.65,.47,energy,LIT)
			pop()
	joint(J.POWDER_JAW,Vector3(0,-radius+.86,-4.73))
	mask(0,-radius+.11,.53,12.44,3.37,9.71,.86,trim,BR)
	box(0,-radius+1.68,1.11,9.28,.73,7.76,CARMINE)
	box(0,-radius+.59,5.36,8.63,1.37,1.39,GOLD,BR)
	for s in [-1,1]:
		wedge(Vector3(s*4.36,-radius+.51,2.03),Vector3(s*6.39,-2.37,-3.13),Vector2(3.37,2.51),Vector2(3.13,3.62),trim,BR)
		wedge(Vector3(s*3.91,-radius+1.08,3.79),Vector3(s*3.52,-radius+3.29,4.37),Vector2(1.83,1.44),Vector2(.59,.36),IVORY,Finish.PORCELAIN)
	pop()
	pop()
	if rank >= 2:
		for s: int in [-1, 1]:
			joint(J.BODY)
			push(Vector3(s*7.96,15.06,-10.61),Vector3(-15,-s*24,-s*24))
			box(0, 10.81, 0, 1.19, 23.46, 1.21, WOOD)
			box(0, 22.83, 0, 2.27, 1.67, 2.31, GILT, BR)
			box(0, 24.74, 0, 1.27, 2.81, 1.24, trim, BR)
			joint(J.SAIL, Vector3(0, 17.93, 0))
			box(s * 3.26, 17.94, 0, 6.62, 8.71, 0.69, paint, Finish.PLUSH)
			box(s * 3.26, 21.89, 0, 6.69, 0.73, 0.86, trim, BR)
			box(s * 3.26, 13.94, 0, 6.69, 0.73, 0.86, trim, BR)
			motif(CLOUD, Vector3(s * 3.27, 17.97, 0.47), 0.58, 0.36, trim, BR)
			for i in 2:
				strip([Vector3(s * 6.26, 20.71 - i * 5.31, 0), Vector3(s * 8.31, 19.21 - i * 6.11, -1.57),
					Vector3(s * 10.37, 20.31 - i * 7.21, -4.21)], 0.83, 1.44, paint, Finish.PLUSH, 0.47)
			pop()
	if path == 1:
		for i in 6:
			push(Vector3.ZERO, Vector3(0, i * 60, 0))
			joint(J.BOIL, Vector3(0, 21.18, 12.63))
			strip([Vector3(0, 21.18, 12.63), Vector3(2.73, 26.43, 13.31),
				Vector3(0.16, 30.37, 12.11), Vector3(1.77, 34.36, 11.43)], 3.91, 4.03, FIRE, Finish.CRYSTAL, 0.23)
			box(1.06, 25.11, 14.21, 2.11, 6.93, 2.37, YELLOW, LIT, Vector3(0, 0, 21))
			pop()
	elif path == 2:
		joint(J.COUNTER)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, i * 45, 0))
			box(0, 13.17, 13.42, 5.67, 7.84, 2.71, TEAL)
			box(0, 13.17, 14.71, 4.18, 4.19, 1.86, trim, BR, Vector3(0, 0, 45))
			box(0, 13.17, 15.67, 2.47, 2.46, 1.12, energy, LIT, Vector3(0, 0, 45))
			pop()

func _lotus() -> void:
	var fur := Color("f9f8ff") if path != 1 else MYRTLE
	var tips := COOL if path == 0 else WISTERIA if path == 1 else JEWEL
	var petal := Color("4a9aea") if path == 0 else Color("9171d9") if path == 1 else Color("139fa7")
	var root := WATER if path == 0 else PRUSSIAN if path == 1 else TEAL
	var trim := GILT if path != 1 else GLINT
	var collar := SCARF if path == 0 else WISTERIA if path == 1 else JADE
	_plinth(ICE)
	joint(J.BASE)
	slab(0, 6.53, 0, 19.68, 3.39, 19.68, 4.37, DEEP)
	slab(0, 8.53, 0, 17.07, 1.17, 17.07, 4.11, trim, BR)
	slab(0, 12.21, 0, 14.54, 6.71, 14.54, 3.27, STONE)
	slab(0, 15.71, 0, 17.78, 1.71, 17.78, 3.67, trim, BR)
	slab(0, 17.36, 0, 19.38, 1.81, 19.38, 4.41, root)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i, 0))
		box(0, 11.87, 7.03, 4.67, 6.16, 1.81, petal, Finish.CRYSTAL)
		box(0, 11.87, 8.01, 2.86, 2.87, 0.67, root, 0, Vector3(0, 0, 45))
		box(0, 11.88, 8.57, 1.42, 1.41, 0.67, ICE, LIT, Vector3(0, 0, 45))
		box(0, 6.69, 9.76, 4.11, 0.86, 0.61, trim, BR)
		if i % 2:
			_cloud(0, 6.11, 10.46, 0.71, ICE)
		pop()
	for ring_index in 2:
		for i in 9:
			push(Vector3.ZERO, Vector3(0, 40 * i + ring_index * 20, 0))
			var p := Vector3(0, 16.81 + ring_index * 2.11, 4.67)
			joint(J.PETAL, p)
			push(p,Vector3(64-21*ring_index,0,0))
			var shade := petal if ring_index==1 else root
			var heel := Vector3(0,-1.11,-.11)
			var cup := Vector3(0,6.56,.81)
			var end := Vector3(0,12.36-ring_index*1.28,-.54)
			wedge(heel,cup,Vector2(2.27,1.53),Vector2(7.13,3.48),shade,Finish.CRYSTAL)
			wedge(cup,end,Vector2(7.19,3.55),Vector2(.44,1.16),petal.lerp(ICE,.43),Finish.CRYSTAL)
			for s in [-1,1]:
				wedge(cup+Vector3(s*3.31,.04,.33),end,Vector2(.62,.97),Vector2(.58,1.24),ICE,Finish.PORCELAIN)
			wedge(Vector3(0,3.62,2.13),Vector3(0,10.46,.41),Vector2(.71,.53),Vector2(.36,.47),tips,Finish.VITREOUS)
			pop()
			pop()
	joint(J.BODY)
	slab(0, 21.56, 0, 12.54, 3.44, 12.71, 2.67, trim, BR)
	slab(0, 23.17, 0, 13.21, 1.57, 13.21, 2.94, ICE, Finish.CRYSTAL)
	# Stack in two rows, so a low view reads individual crescent tails,
	# never a solid fence behind the face.
	var count := 2*rank+1
	for i in count:
		var f := (i-rank)/float(rank)
		var a := absf(f)
		var outer := (i%2==0 or rank==1)
		var width := 7.24 if rank==1 else (5.97 if rank==2 else (5.17 if rank==3 else 4.46))
		var p := Vector3(f*3.83,25.83,-4.46)
		var x := (13.27+rank*2.71)*f
		var height := 35.68+rank*5.77-14.1*a*a-(.0 if outer else 4.31)
		if rank==1:
			height=39.11-4.71*a
			if i==1:x=-7.91
		var depth := -12.53+11.35*a-(0. if outer else 4.62)
		var side := signf(x) if x!=0 else 1.
		var joint1 := Vector3(x*.54,26.84+(height-26.)*.17,-9.34+3.11*a)
		var joint2 := Vector3(x*.86,26.81+(height-26.)*.51,depth-1.17)
		var joint3 := Vector3(x, height-.72,depth)
		var turn := joint3+Vector3(.13*side,4.17,1.31)
		var end := turn+Vector3(-1.53*side,2.71,1.43)
		var flick := end+Vector3(-1.79*side,1.58,1.31)
		joint(J.FOX_TAIL,p)
		var snow := fur.lerp(petal,.26 if outer else .41)
		var full := Vector2(1.,1.03)*width
		plume([p,joint1,joint2,joint3,turn,end,flick],
			[full*.49,full*.87,full*1.19,full,full*.66,full*.37,Vector2(.57,.72)],
			[snow,snow,fur.lerp(petal,.13),fur.lerp(petal,.26),tips,ICE if path!=1 else petal],
			Finish.PLUSH,Vector3.RIGHT if a<.33 else Vector3.BACK)
		# The lighter outer locks turn in towards the tip of each plume.
		for k in [-1,1]:
			var offset := Vector3(0,0,width*.36*k)
			var start := joint1+offset
			var waist := joint2+offset
			var crest := joint3+offset
			var tone := fur if k==1 else snow
			wedge(start,waist,full*.61,full*.74,tone,Finish.PLUSH)
			wedge(waist,crest+Vector3(side*2.09,.46,0),full*.77,full*.24,tone,Finish.PLUSH)
		wedge(joint3,turn+Vector3(0,.19,.27),full*.98,full*.61,tips,Finish.CRYSTAL)
		wedge(turn,flick,full*.64,Vector2(.71,.69),tips.lerp(ICE,.61),Finish.VITREOUS)
	if rank >= 2:
		for s: int in [-1, 1]:
			push(Vector3(s * 9.11, 28.04, 0), Vector3(-19, s * 11, -s * 19))
			joint(J.FLOAT)
			mask(0, 1.21, 0, 4.57, 5.26, 4.31, 1.17, petal, Finish.CRYSTAL)
			for k in 4:
				push(Vector3.ZERO, Vector3(0, k * 90, 0))
				box(0, 3.07, 2.11, 2.67, 4.17, 1.74, ICE, Finish.CRYSTAL, Vector3(37, 0, 0))
				box(0, 4.69, 3.29, 1.39, 2.67, 1.34, tips, LIT, Vector3(34, 0, 0))
				pop()
			box(0, 4.47, 0, 2.23, 2.33, 2.61, trim, BR, Vector3(0, 0, 45))
			pop()
	joint(J.BODY)
	slab(0, 28.49, -0.76, 10.17, 9.97, 10.98, 2.46, fur, Finish.PLUSH)
	mask(0, 30.71, 2.87, 11.12, 7.47, 5.81, 1.33, fur, Finish.PLUSH)
	slab(0, 32.41, 0, 12.21, 2.66, 11.04, 2.57, collar, Finish.PLUSH)
	slab(0, 33.71, 0, 12.97, 0.83, 11.14, 2.51, trim, BR)
	for s:int in [-1,1]:
		mask(s*3.77,26.91,-.44,6.61,6.81,8.91,1.42,fur,Finish.PLUSH)
		wedge(Vector3(s*2.43,31.63,4.39),Vector3(s*2.83,24.27,6.13),Vector2(4.27,4.71),Vector2(3.17,3.52),fur,Finish.PLUSH)
		mask(s*2.87,24.39,6.53,3.98,2.46,5.47,.67,fur,Finish.PLUSH)
		box(s*2.84,25.96,6.14,3.73,.91,4.23,collar,Finish.PLUSH)
		for k in 3:
			box(s*2.84+(k-1)*1.07,24.43,9.12,.93,1.09,.96,ICE if path!=1 else petal,Finish.PORCELAIN)
	# The fox surveys the lane from the neck. Eyes, ear twitches and the
	# floating cut on her forehead inherit the same turn.
	joint(J.VULPINE)
	mask(0,39.66,1.06,15.42,11.97,13.72,2.83,fur,Finish.PLUSH)
	slab(0,39.41,4.37,15.41,6.93,8.63,2.21,fur,Finish.PLUSH)
	slab(0,43.68,1.63,11.64,4.72,10.89,2.37,fur,Finish.PLUSH)
	wedge(Vector3(0,37.19,6.79),Vector3(0,36.91,12.63),Vector2(9.73,4.47),Vector2(4.36,3.09),STONE,Finish.PLUSH)
	mask(0,38.16,12.46,3.19,1.87,1.61,.43,COAL)
	box(0,38.54,13.31,1.37,.48,.36,BLUE_STEEL,FE)
	for s:int in [-1,1]:
		joint(J.VULPINE)
		box(s*.81,36.44,12.72,1.42,.44,.36,INK_WOOD,0,Vector3(0,0,s*14))
		for k in 3:
			var cheek := Vector3(5.37*s,39.06-k*1.81,5.47-k*.53)
			var tuft := Vector3((10.67-k*.84)*s,39.73-k*2.83,3.73-k*.51)
			wedge(cheek,tuft,Vector2(5.83,3.16),Vector2(1.44,1.03),fur if k!=1 else fur.lerp(petal,.21),Finish.PLUSH)
		box(s*5.61,37.91,8.64,2.37,.58,.59,collar,Finish.PLUSH,Vector3(0,0,s*12))
		box(s*6.43,37.04,8.34,1.93,.53,.61,petal,0,Vector3(0,0,s*12))
		# Ruby brow above a navy lid; no bright halo around the iris.
		box(s*4.37,41.96,8.66,4.67,.61,.92,collar,Finish.PLUSH,Vector3(0,0,s*8))
		joint(J.VULPINE_EYE,Vector3(s*4.39,40.38,8.77))
		push(Vector3(s*4.39,40.38,8.77),Vector3(0,s*7,s*7))
		mask(0,0,0,4.21,2.79,1.23,.61,COAL)
		box(0,1.26,.08,4.81,.63,1.13,PRUSSIAN)
		box(0,-.19,.59,2.56,2.07,.67,petal,Finish.CRYSTAL)
		box(-s*.15,.06,.86,.98,1.97,.43,DEEP)
		box(s*.44,-.81,.96,1.31,.71,.37,tips,Finish.EYE)
		box(-s*.61,.51,1.13,.84,.86,.37,WHITE,Finish.EYE)
		pop()
		var ear := Vector3(s*5.76,43.17,-.31)
		joint(J.FOX_EAR,ear)
		push(ear,Vector3(-4,s*13,-s*18))
		taper(0,3.19,0,Vector2(7.17,4.67),Vector2(3.23,3.37),8.16,fur,Finish.PLUSH)
		taper(0,8.11,0,Vector2(3.57,3.47),Vector2(.91,1.32),3.57,fur,Finish.PLUSH)
		wedge(Vector3(0,.94,2.09),Vector3(0,8.63,1.33),Vector2(4.53,1.43),Vector2(.63,.93),petal,Finish.CRYSTAL)
		box(0,2.56,2.64,1.34,2.37,.54,tips,Finish.VITREOUS)
		pop()
	for side in [-1,1]:
		push(Vector3(side*1.72,33.09,6.23),Vector3(0,0,side*13))
		joint(J.BELL)
		box(0,-.74,0,.59,1.68,.54,collar)
		taper(0,-2.19,0,Vector2(2.54,2.29),Vector2(1.29,1.26),2.41,trim,BR)
		box(0,-3.26,0,3.11,.63,2.77,HONEY,BR)
		box(0,-3.69,0,.87,.93,.92,BRONZE,BR)
		pop()
		joint(J.SASH, Vector3(side*2.61,32.41,-5.2))
		strip([Vector3(side*2.61,32.41,-5.2),Vector3(side*5.46,27.,-10.71),
			Vector3(side*3.76,22.,-15.21),Vector3(side*4.74,13.11,-15.96)],2.83,1.06,collar,Finish.PLUSH,1.)
		box(side*4.74,13.71,-16.42,2.82,.69,1.04,trim,BR)
		box(side*4.74,15.21,-16.51,1.73,1.73,.74,trim,BR,Vector3(0,0,45))
		_bell(side*4.74,13.11,-15.96)
	var star := Vector3(0,45.26,8.07)
	joint(J.VULPINE_CRYSTAL,star)
	for i in 6:
		push(star,Vector3(0,0,60*i))
		wedge(Vector3(0,.39,0),Vector3(0,2.36,.34),Vector2(.86,1.27),Vector2(2.26,1.91),root,Finish.CRYSTAL)
		wedge(Vector3(0,2.33,.34),Vector3(0,4.64,1.41),Vector2(2.31,2.06),Vector2(.26,.31),tips,Finish.CRYSTAL)
		pop()
	box(0,star.y,star.z+.87,2.36,2.36,1.44,trim,BR,Vector3(0,0,45))
	box(0,star.y,star.z+1.73,1.62,1.62,.94,ICE,LIT,Vector3(0,0,45))
	tip(star+Vector3(0,0,2.24))
	if path == 1:
		joint(J.WHEEL, Vector3(0, 41.17, -6.17))
		ring(0, 41.17, -6.17, 14.57, 1.16, 1.23, GILT, BR, 12)
		for i in 8:
			push(Vector3(0, 41.17, -6.17), Vector3(0, 0, 45 * i))
			mask(0, 14.57, 0, 3.27, 3.26, 2.97, 0.76, WISTERIA, LIT)
			pop()
	elif path == 2:
		joint(J.ORBIT)
		for i in 6:
			push(Vector3.ZERO, Vector3(0, i * 60, 0))
			_spark_spear(0, 29.91 + i % 2 * 2.37, 13.81, tips)
			pop()

func _spark_spear(x: float, y: float, z: float, hue: Color) -> void:
	push(Vector3(x, y, z), Vector3(0, 45, 0))
	box(0, 0, 0, 1.91, 6.14, 1.89, hue, Finish.CRYSTAL)
	box(0, 3.77, 0, 1.29, 2.47, 1.31, ICE, LIT)
	box(0, 5.36, 0, 0.79, 1.48, 0.76, WHITE, LIT)
	box(0, -3.43, 0, 1.33, 1.51, 1.33, GILT, BR)
	pop()

func _mirror() -> void:
	var trim := GILT if path != 2 else Color("e9ceb1")
	var inset := CINNABAR if path == 0 else SCARF if path == 1 else Color("6c3d9c")
	var enamel := TEAL if path == 0 else INK_WOOD if path == 1 else PRUSSIAN
	var light := SUNSET if path != 2 else Color("6fdbf7")
	var height := 34.46+rank*1.49+(1.61 if path==1 else 1.07 if path==2 else 0.)
	var origin := Vector3(0, height, 0)
	_plinth()
	joint(J.BASE)
	slab(0, 6.54, 0, 21.51, 3.26, 21.51, 4.79, CARMINE if path != 2 else PRUSSIAN)
	slab(0, 8.09, 0, 22.13, 1.21, 22.13, 5.04, trim, BR)
	slab(0, 10.47, 0, 16.27, 4.29, 16.24, 3.49, enamel)
	slab(0, 12.81, 0, 17.71, 1.26, 17.71, 3.67, trim, BR)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i, 0))
		box(0,10.39,8.46,5.57,3.16,.89,inset)
		if i%2==1:
			_cloud(0,6.99,11.23,.83)
			box(0,10.41,9.11,2.11,2.11,.81,trim,BR,Vector3(0,0,45))
			box(0,10.41,9.59,1.19,1.19,.41,JEWEL,LIT,Vector3(0,0,45))
		else:
			motif(["###.#.#","#.#.#.#","#.#.###"],Vector3(0,10.36,9.09),.81,.57,GLINT,BR)
		for s in [-1,1]:
			box(s*3.13,10.47,8.76,.93,4.21,1.36,trim,BR)
		pop()
	joint(J.BODY)
	slab(0,14.41,0,13.29,2.71,13.29,3.14,enamel)
	slab(0,15.94,0,14.03,1.34,14.03,3.27,trim,BR)
	push(Vector3(0,15.51,6.71),Vector3(-26,0,0))
	box(0,0,0,6.13,3.93,1.57,trim,BR)
	motif(["#####","#...#","#.#.#","..###"],Vector3(0,0,.88),.77,.61,BRONZE,BR)
	pop()
	# The brass cradle remains fixed while the discs turn between its two bearings.
	for s: int in [-1,1]:
		joint(J.BODY)
		var curve: Array[Vector3]=[Vector3(3.11*s,16.31,.11),Vector3(10.47*s,18.76,.21),
			Vector3(15.33*s,24.16,0),Vector3(17.14*s,height-5.67,0),Vector3(17.11*s,height,0)]
		plume(curve,[Vector2(6.73,4.94),Vector2(5.77,4.77),Vector2(5.41,4.31),Vector2(5.09,3.53),Vector2(5.76,3.41)],
			[trim,trim,trim,trim],BR)
		for back in [-1,1]:
			var arr: Array[Vector3] = []
			for j in curve.size():
				arr.append(curve[j]+Vector3(0,0,back*(2.91-j*.13)))
			strip(arr,.91,1.33,BRONZE,BR,.87)
			for k in [1,2,3]:
				var n: Vector3=arr[k]
				box(n.x,n.y,n.z+.34*back,1.46,1.46,.71,GLINT,BR,Vector3(0,0,45))
		push(Vector3(s*16.81,height,0),Vector3(0,s*90,0))
		mask(0,0,-1.37,6.21,6.19,6.71,1.52,enamel)
		ring(0,0,1.02,3.31,1.44,3.21,trim,BR)
		mask(0,0,2.87,5.66,5.61,1.84,1.43,BRONZE,BR)
		mask(0,0,3.81,4.27,4.31,1.67,.94,trim,BR)
		mask(0,0,4.64,3.09,3.16,1.24,.94,enamel,Finish.CRYSTAL)
		pop()
		var knot := Vector3(19.43*s,height-2.57,.16)
		joint(J.SASH,knot)
		push(knot)
		box(0,-2.46,0,.87,5.49,.91,inset,Finish.PLUSH)
		for k in 2:
			mask(0,-4.23-1.69*k,0,2.73,1.46,2.76,.61,trim,BR)
		for side in [-1,1]:
			var bend := Vector3(s*(1.21+side*1.36),-10.31,side*1.49)
			var end := Vector3(s*(4.19+side*2.76),-17.81+side*1.77,side*4.44-2.67)
			plume([Vector3(0,-5.33,0),bend,bend.lerp(end,.71)+Vector3(s*1.13,-.23,1.31),end],
				[Vector2(.91,.94),Vector2(1.47,.97),Vector2(1.93,1.16),Vector2(2.31,1.29)],
				[inset,inset.darkened(.1),inset],Finish.PLUSH,Vector3.RIGHT)
		pop()
	push(origin,Vector3(-22,0,0))
	joint(J.BODY)
	mask(0,0,-.59,27.02,27.01,3.74,7.61,enamel)
	ring(0,0,-1.97,13.87,1.73,2.77,trim,BR,16)
	ring(0,0,-2.86,11.29,1.34,1.33,trim,BR,16)
	mask(0,0,-2.93,21.67,21.67,1.23,6.06,SCARF if path!=2 else inset)
	# Negative space around the square seal keeps it readable while the
	# outer bronze disk moves. Scrolls in the cut corners echo the base.
	box(0,0,-3.53,10.37,10.37,1.01,trim,BR)
	box(0,0,-4.04,9.16,9.16,.68,INK_WOOD)
	motif(["####.####","#..#.#..#","##.#.#.##","...#.#...","#########",
		"....#....","###.#.###","#.#.#.#.#","###.#.###"],Vector3(0,0,-4.58),.92,.76,trim,BR)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,0,i*90))
		for side in [-1,1]:
			motif(CLOUD,Vector3(side*4.11,7.54,-3.94),.67,.91,GILT,BR)
		box(0,11.81,-3.44,2.97,2.97,1.17,trim,BR,Vector3(0,0,45))
		box(0,11.81,-4.23,1.61,1.61,.66,enamel,Finish.CRYSTAL,Vector3(0,0,45))
		pop()
	ring(0,0,0,14.18,1.57,4.06,trim,BR,16)
	# Each trigram belongs to its own red lacquer facet and turns with it.
	joint(J.CLOCK)
	ring(0,0,1.97,11.48,4.91,2.66,inset,0)
	ring(0,0,2.46,9.04,.93,2.81,trim,BR,16)
	ring(0,0,2.24,14.06,1.19,2.76,trim,BR)
	for i in 8:
		push(Vector3.ZERO, Vector3(0,0,i*45))
		for j in 3:
			var y:=9.89+j*1.43
			if i & (1 << j):
				box(0,y,3.59,5.71,.88,.96,GLINT,BR)
			else:
				for side in [-1,1]:
					box(side*1.74,y,3.59,2.23,.88,.96,GLINT,BR)
		box(4.53,10.96,3.47,.81,4.68,.93,CARMINE if path!=2 else PRUSSIAN,0,Vector3(0,0,-22.5))
		push(Vector3.ZERO,Vector3(0,0,22.5))
		box(0,14.53,.09,3.37,3.37,4.33,trim,BR,Vector3(0,0,45))
		box(0,14.17,3.09,2.61,2.57,1.21,trim,BR,Vector3(0,0,45))
		box(0,14.17,3.94,1.29,1.29,.73,light,LIT,Vector3(0,0,45))
		pop()
		pop()
	joint(J.CLOCK_BACK)
	mask(0,0,2.29,17.46,17.46,2.36,4.54,TEAL if path!=2 else enamel)
	# Sweep horizontal inlays up to the S boundary. Each half has the
	# same silhouette reversed and an inset eye of its opposite colour.
	for k in 2:
		push(Vector3.ZERO,Vector3(0,0,k*180))
		var tone:=STONE if k==0 else (TEAL if path!=2 else PRUSSIAN)
		var eye:=(TEAL if path!=2 else PRUSSIAN) if k==0 else STONE
		var cuts:Array[Vector3]=[]
		for i in 25:
			var y:=(i-12)*.705
			var extent:=sqrt(8.53*8.53-y*y)
			var curve:=signf(y)*sqrt(maxf(0.,4.23*4.23-pow(absf(y)-4.23,2.)))
			cuts.append(Vector3(-extent,y,curve))
		inlay(cuts,3.73,1.33,tone,Finish.PORCELAIN if k==0 else Finish.LACQUER)
		inlay([Vector3(-.77,2.47,.77),Vector3(-1.84,3.53,1.84),Vector3(-1.84,5.04,1.84),
			Vector3(-.77,6.11,.77)],4.52,1.01,eye,Finish.LACQUER if k==0 else Finish.PORCELAIN)
		box(.44,4.67,5.11,.83,.83,.42,JADE if k==0 else light,Finish.CRYSTAL,Vector3(0,0,45))
		pop()
	# Focus through the cut stone at the junction, leaving both eyes open.
	joint(J.RAM)
	box(0,0,4.67,1.76,1.79,2.43,trim,BR,Vector3(0,0,45))
	box(0,0,5.69,1.27,1.29,1.13,light,CORE,Vector3(0,0,45))
	tip(Vector3(0,0,6.41))
	pop()
	if rank>=3:
		# A separate vertical plane keeps the rotating rays clear of the
		# tilted main mirror and its fixed supports at the bottom of a turn.
		push(origin+Vector3(0,-.63,-8.64))
		joint(J.REVERSE)
		var r:=16.93 if path!=2 else 20.34
		ring(0,0,0,r,1.23,1.77,trim,BR,24)
		for i in 12:
			push(Vector3.ZERO,Vector3(0,0,i*30))
			box(0,r,.19,2.97,2.91,2.67,trim,BR,Vector3(0,0,45))
			box(0,r,1.71,1.69,1.67,.97,light,LIT,Vector3(0,0,45))
			if path==1:
				var root:=Vector3(0,r,-.09)
				var curl:=root+Vector3(2.41,5.67,-1.14)
				var flare:=root+Vector3(-.49,7.89 if i%2==0 else 6.34,.91)
				plume([root,curl,flare],[Vector2(3.41,2.87),Vector2(4.51,2.97),Vector2(.41,.87)],
					[SCARF,Color("f46021")],Finish.VITREOUS)
				wedge(root+Vector3(0,0,1.14),curl+Vector3(-1.83,1.71,2.17),Vector2(3.23,1.84),Vector2(.57,.97),SUNSET,LIT)
			if path==2 and i%4==0:
				var color: Color=[Color("ff7393"),JEWEL,GLINT][i/4]
				mask(0,r,.21,9.43,9.46,3.47,2.37,enamel)
				ring(0,r,-1.47,3.83,1.06,.94,trim,BR)
				box(0,r,-1.84,3.67,3.71,.93,color,Finish.CRYSTAL,Vector3(0,0,45))
				ring(0,r,1.9,4.17,1.14,1.93,trim,BR)
				mask(0,r,2.34,7.29,7.31,2.03,1.66,color,Finish.CRYSTAL)
				box(0,r,3.68,3.71,3.76,1.57,color,LIT,Vector3(0,0,45))
				box(0,r,4.48,1.76,1.79,.74,ICE,CORE,Vector3(0,0,45))
			pop()
		pop()
	if rank>=2:
		for s:int in [-1,1]:
			var root:=Vector3(s*10.63,height-11.71,-2.16)
			joint(J.MIRROR_WING,root)
			for i in (3 if rank==2 else 4):
				var heel:=root+Vector3(s*.71*i,-i*1.43,.57*i)
				var mid:=heel+Vector3(s*(7.41-.51*i),1.71-i*.51,-1.31)
				var tip_point:=mid+Vector3(s*(5.79-.91*i),9.69-i*2.91+(3.81 if path==2 else 0.),-1.41)
				plume([heel,mid,tip_point],[Vector2(3.23,3.31),Vector2(3.29,2.73),Vector2(.51,.86)],
					[inset,light if i%2==1 else trim],Finish.VITREOUS if path==2 else BR)
				wedge(mid+Vector3(0,0,1.24),tip_point,Vector2(1.21,1.29),Vector2(.47,.59),light,LIT)
