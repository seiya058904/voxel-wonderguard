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
	box(0, -1.68, 0, 1.42, 1.49, 1.42, GILT, BR)
	box(0, -2.54, 0, 2.06, 0.54, 2.06, GLINT, BR)
	box(0, -3.73, 0, 0.68, 2.14, 0.68, SCARF)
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
	var pitch := 12.43 if rank == 1 else 11.34 if rank == 2 else 10.13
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
	for s: int in [-1, 1]:
		joint(J.TEMPLE_SASH, Vector3(s * 6.82, y - 6.41, -3.61))
		var strand: Array[Vector3] = []
		for i in 18:
			var u := i / 17.0
			var a := sin(u * 10.47)
			strand.append(Vector3(s * (8.47 + u * 4.76 + a * 3.68), lerpf(y - 6.31, 5.31, u), -3.11 + cos(u * 8.72) * 7.94))
		strip(strand, 2.87, 1.92, SCARF if path != 1 else COBALT, Finish.PLUSH, 0.74)
		var end := strand[-1]
		for d in [-1,1]:
			box(end.x,end.y+.41,end.z+d*.88,2.96,.46,.41,trim,BR)
			box(end.x,end.y+1.58,end.z+d*.96,1.21,1.21,.36,trim,BR,Vector3(0,0,45))
	pop()
	var count := rank + 1
	if path == 1: count = 7
	var blade_y := (y + 13.66) * 0.5
	for i in count:
		var elevation := blade_y + (5.17 if i % 2 == 0 else -5.17)
		push(Vector3(0, elevation, 0), Vector3(0, i * 360.0 / count, 0))
		joint(J.SWORD)
		push(Vector3(0, 0, 16.81), Vector3(-21, 0, -24 if i % 2 == 0 else 24))
		_sword(1.21 if path == 2 else 1.01, ICE if path == 1 else GLINT, trim)
		if path != 2: tip(Vector3(0, -8.43, 0))
		pop()
		pop()
	if path == 2:
		joint(J.RAM)
		push(Vector3(0, y - 5.16, 11.14), Vector3(26, 0, 180))
		_sword(1.43, FIRE, GILT)
		tip(Vector3(0, -11.94, 0))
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
		var pane_width := r * 1.04
		box(0, room * 0.5, r + 0.16, pane_width + 1.03, room - 1.51, 0.86, CARMINE)
		box(0, room * 0.5, r + 0.63, pane_width, room - 2.65, 0.61, SUNSET if path != 1 else COOL, LIT)
		box(0, room * 0.5, r + 0.99, pane_width, 0.46, 0.31, BRONZE, BR)
		for s in [-1, 1]:
			box(s * pane_width * 0.29, room * 0.5, r + 1.01, 0.47, room - 2.31, 0.28, BRONZE, BR)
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
		box(r - 1.39, y + 1.67, r - 1.39, 1.33, 1.42, 5.09, tile.lightened(0.18), 0, Vector3(15, 45, 0))
		box(r, y + 1.41, r, 1.65, 1.72, 1.65, trim, BR)
		box(r + 0.54, y + 2.57, r + 0.54, 1.05, 1.71, 1.05, trim, BR)
		box(r - 0.11, y + 3.46, r + 0.36, 1.69, 0.78, 0.93, trim, BR)
		for k in 7:
			var u := (k - 3) * r * 0.244
			box(u, y + 0.44, r, 0.82, 1.23, 0.48, tile)
			box(u * 0.9, y + 1.96, r - 1.71, 0.56, 0.78, 3.89, tile.lightened(0.07), 0, Vector3(34, 0, 0))
		# Ridged flying eaves, rising an additional step on the upper tiers.
		strip([Vector3(r-3.11,y+1.71,r-3.11), Vector3(r+.47,y+2.21,r+.47),
			Vector3(r+1.71,y+3.31+rank*.34,r+1.71)], 1.34, 1.47, trim, BR, .61)
		box(r-1.41,y-.17,r+.11,3.41,.71,.71,INK_WOOD)
		_bell(r - 0.13, y + 0.06, r - 0.13, fixed)
		pop()

func _sword(size: float, edge: Color, handle: Color) -> void:
	box(0, -2.36 * size, 0, 2.11 * size, 8.51 * size, 1.09 * size, edge, Finish.VITREOUS)
	box(0, -7.21 * size, 0, 1.13 * size, 2.14 * size, .88 * size, IVORY, CORE)
	box(0, 2.4 * size, 0, 5.26 * size, 1.23 * size, 1.44 * size, handle, BR)
	for s in [-1, 1]:
		box(0, -2.63 * size, s * .57 * size, .64 * size, 7.63 * size, .39 * size, IVORY, LIT)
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
		push(Vector3.ZERO,Vector3(0,side*71.,0))
		joint(J.FLOAT,Vector3(0,19.-5.*side,10.67))
		_cloud(0,19.-5.*side,10.67,.73)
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
	for i in 42:
		var u := i / 41.0
		var a := 0.59 + 9.89 * u
		var radius := 8.61 + 0.8 * sin(PI * u)
		points.append(Vector3(sin(a) * radius, 5.77 + 24.66 * u, cos(a) * radius))
	points.append_array([Vector3(-9.87, 32.73, -5.03), Vector3(-10.61, 35.64, -6.19),
		Vector3(-10.51, 38.22, -7.89), Vector3(-9.42, 40.92, -9.46),
		Vector3(-7.41, 43.11, -10.31), Vector3(-4.63, 44.72, -10.11),
		Vector3(-1.51, 45.41, -8.23), Vector3(0.0, 45.64, -4.07)])
	joint(J.BODY)
	for i in range(1, points.size()):
		var a := points[i - 1]
		var b := points[i]
		var size := clampf(i / 15.0 + 0.32, 0.34, 1.0)
		var width := 6.26 * size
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
		box(0, width * 0.5, 0, width * 0.25, size * (2.27 if i % 2 == 1 else 1.14), d * 0.74, GILT, BR, Vector3(-34, 0, 0))
		pop()
	for i in 3:
		push(Vector3.ZERO, Vector3(0, i * 120, 0))
		joint(J.BODY)
		_cloud(0, 6.61, 9.71, 0.76, STONE)
		pop()
	_dragon_face(scale_color, accent, energy)
	_dragon_pearl(energy)
	if rank >= 2:
		for s: int in [-1, 1]:
			_thunder_drum(s, 31.57, 14.47, accent, energy)
			if rank >= 3:
				_thunder_drum(s, 41.07, 16.54, scale_color, energy)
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
		joint(J.ORBIT)
		for i in 5:
			push(Vector3.ZERO, Vector3(0, i * 72, 0))
			mask(0, 36.55, 13.25, 3.21, 3.24, 2.97, 0.76, energy, LIT)
			box(0, 34.71, 13.25, 2.63, 0.76, 2.88, GILT, BR)
			box(0, 32.86, 13.25, 0.89, 3.13, 0.93, SCARF)
			pop()
	elif path == 2:
		joint(J.WHEEL, Vector3(0, 42.23, -9.49))
		ring(0, 42.23, -9.49, 13.92, 1.37, 1.93, GILT, BR, 12)
		for i in 8:
			push(Vector3(0, 42.23, -9.49), Vector3(0, 0, i * 45))
			box(0, 14.22, 0, 3.35, 3.38, 2.42, WISTERIA, 0, Vector3(0, 0, 45))
			box(0, 15.16, 1.41, 1.81, 1.79, 0.74, energy, LIT, Vector3(0, 0, 45))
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
	var center := Vector3(0, 35.27, 3.33)
	joint(J.JEWEL, center)
	push(center)
	slab(0, 0, 0, 7.94, 4.29, 7.94, 1.67, WATER, Finish.CRYSTAL)
	for s in [-1, 1]:
		slab(0, s * 2.84, 0, 6.27, 1.59, 6.27, 1.63, energy, Finish.CRYSTAL)
		box(0, s * 3.81, 0, 3.81, 0.82, 3.91, ICE, LIT)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(0, 0, 3.93, 3.84, 3.41, .68, DEEP, Finish.CRYSTAL, Vector3(0, 0, 45))
		box(0, 0, 4.39, 2.94, 2.94, .53, energy, LIT, Vector3(0, 0, 45))
		box(0, 0, 4.78, 1.56, 1.56, .47, ICE, CORE, Vector3(0, 0, 45))
		link(Vector3(1.93, -1.84, 3.71), Vector3(3.91, 2.34, 2.04), 1.27, .93, GILT, BR)
		pop()
	pop()
	tip(center)
	joint(J.DISCHARGE)
	for s: int in [-1, 1]:
		strip([Vector3(0, 38.09, 2.63), Vector3(s * 3.31, 39.12, 3.28),
			Vector3(s * 4.61, 37.26, 2.16), Vector3(s * 6.73, 37.88, 2.01),
			Vector3(s * 5.41, 34.14, 3.02), Vector3(s * 3.11, 33.67, 3.27)], 0.47, 0.46, energy, CORE)
		strip([Vector3(0, 35.46, 5.51), Vector3(s * 1.64, 37.81, 6.16),
			Vector3(s * 5.61, 38.11, 6.44), Vector3(s * 7.59, 40.21, 6.71)], 0.33, 0.35, ICE, CORE, 0.57)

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
		# An asymmetrically swept fringe separates the head from the lightning drums.
		for j in range(2+mini(rank,3)):
			var p := Vector3(s*5.41,3.41-j*1.47,1.31)
			var q := p+Vector3(s*(5.11+j*.91),1.37-j*.67,-6.41)
			strip([p,q,q+Vector3(s*2.41,2.41,-4.11)],2.11,1.74,STONE,Finish.PLUSH,.37)
			link(p+Vector3.UP*.91,q+Vector3.UP*.71,.77,.84,scales)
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
		strip([Vector3(s * 3.27, 4.27, -0.85), Vector3(s * 5.89, 6.65, -3.29),
			Vector3(s * 7.47, 8.47, -7.65), Vector3(s * 8.26, 11.78, -10.36)], 2.16, 2.11, GILT, BR, 0.45)
		box(s * 6.27, 8.76, -5.03, 1.18, 4.11, 1.17, GLINT, BR, Vector3(-12, 0, s * 21))
		box(s * 8.61, 9.22, -7.31, 1.03, 3.76, 1.15, GILT, BR, Vector3(-21, 0, -s * 38))
		if rank >= 2:
			strip([Vector3(s * 5.88, 6.74, -3.47), Vector3(s * 9.15, 7.04, -4.64),
				Vector3(s * 11.21, 9.36, -5.93), Vector3(s * 11.34, 11.33, -6.65)], 1.71, 1.77, GILT, BR, 0.43)
			box(s * 7.88, 7.17, -4.23, 1.92, 2.18, 1.79, energy, LIT)
		if rank >= 3:
			push(Vector3(s * 2.77, 6.11, -2.54), Vector3(-19, 0, -s * 13))
			box(0, 2.34, 0, 1.79, 4.68, 1.79, GILT, BR)
			box(0, 5.15, 0, 1.33, 2.45, 1.43, energy, LIT)
			pop()
		box(s * 3.24, -3.89, 13.34, 1.09, 2.61, 1.08, PEARL)
		box(s * 3.09, -5.11, 13.11, 0.62, 1.31, 0.71, PEARL)
		for j in 3:
			box(s * 3.19, -3.46, 6.41 + 1.51 * j, 0.76, 1.18, 0.79, PEARL)
		joint(J.WHISKER, Vector3(s * 3.17, 0, 10.19))
		strip([Vector3(s * 3.17, 0, 10.19), Vector3(s * 6.61, 0.54, 11.63),
			Vector3(s * 9.47, 2.06, 11.24), Vector3(s * 11.96, 1.17, 10.67),
			Vector3(s * 12.83, -1.73, 10.24), Vector3(s * 11.76, -3.74, 9.86),
			Vector3(s * 9.52, -3.14, 9.31)], 0.88, 0.86, scales, 0, 0.5)
		for i in 5:
			var y := 4.83 - i * 1.93
			var sweep := sin(1.82 * i + s * 0.5)
			joint(J.WHISKER, Vector3(s * 5.65, y, 2.78))
			strip([Vector3(s * 5.65, y, 2.78), Vector3(s * (7.52 + sweep), y + 0.84, -0.47),
				Vector3(s * (9.47 + i * 0.21), y + 1.37 + sweep * 1.44, -4.39),
				Vector3(s * (10.53 + i * 0.52), y + 0.65 * sweep, -7.32),
				Vector3(s * (12.17 + sweep), y + 1.33 * sweep, -10.12 + i * 0.33),
				Vector3(s * (12.09 + sweep * 2.51), y + 2.9 * sweep, -13.21 + i * 1.04)], 2.47, 2.15, STONE if i != 2 else IVORY, Finish.PLUSH, 0.29)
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
	for i in 7:
		push(Vector3.ZERO, Vector3(0, 360.0 * i / 7.0, 0))
		joint(J.PETAL, Vector3(0, 24.01, 5.42))
		box(0, 25.43, 7.66, 4.96, 5.92, 2.21, sap, 0, Vector3(64, 0, 0))
		box(0, 27.31, 10.52, 3.93, 5.48, 2.04, leaves, 0, Vector3(44, 0, 0))
		box(0, 29.71, 12.13, 2.34, 3.16, 1.76, leaves, 0, Vector3(32, 0, 0))
		box(0, 28.71, 10.42, 0.79, 4.71, 1.15, Color("c4e75f"), 0, Vector3(44, 0, 0))
		pop()
	# A small seed spirit watches through a flower hood.
	var h := 32.08 + rank * 1.29
	joint(J.FLOAT, Vector3(0, h, 0))
	slab(0, h, 0, 10.41, 8.82, 10.41, 2.12, sap)
	mask(0, h + 0.26, 4.21, 9.92, 7.23, 3.96, 1.67, DEEP)
	for i in 5:
		var px := float(i-2)*1.67
		box(px,h+2.68,6.08,1.81,1.74+absf(px)*.26,1.13,sap,Finish.PORCELAIN)
	box(0,h-1.43,6.26,1.37,.48,.44,petals,Finish.EYE)
	for s in [-1, 1]:
		joint(J.SEED_EYE, Vector3(0, h + 0.27, 0))
		box(s * 2.28, h + .27, 6.35, 1.93, 3.09, .73, spark, Finish.EYE)
		box(s * 2.28 - .47, h + .97, 6.83, .78, .81, .46, PEARL, Finish.EYE)
		joint(J.FLOAT, Vector3(0, h, 0))
		box(s * 3.71, h - 1.33, 6.23, 1.16, 0.74, 0.54, petals, LIT)
		box(s * 5.36, h - 2.17, 1.88, 3.42, 2.81, 4.31, leaves, 0, Vector3(-24, 0, -s * 31))
		box(s * 6.63, h - 1.03, 3.41, 2.61, 4.31, 2.47, sap, 0, Vector3(22, 0, -s * 46))
		box(s * 7.71, h + .07, 4.27, 1.71, 2.16, 1.71, petals, Finish.CRYSTAL, Vector3(0, 0, 45))
	_flower(Vector3(0, h - 2.36, 6.71), .63, GILT, spark)
	tip(Vector3(0, h - 2.36, 7.81))
	for i in 6:
		push(Vector3(0, h + 2.91, 0), Vector3(0, i * 60 + 30, 0))
		joint(J.PETAL, Vector3(0, 0.2, 3.41))
		mask(0, 0.63, 4.82, 5.89, 5.17, 2.52, 1.17, petals)
		box(0, 3.31, 6.27, 4.73, 3.45, 2.47, petals.lightened(0.13), 0, Vector3(41, 0, 0))
		box(0, 4.86, 7.69, 2.52, 2.17, 1.81, petals.lightened(0.32), 0, Vector3(23, 0, 0))
		pop()
	joint(J.FLOAT, Vector3(0, h, 0))
	slab(0, h + 5.63, 0, 7.23, 3.47, 7.23, 1.27, GILT, BR)
	slab(0, h + 7.32, 0, 4.37, 2.89, 4.37, 0.87, spark, LIT)
	if rank >= 2:
		for s: int in [-1, 1]:
			var p := Vector3(s * 7.61, 24.46, -2.73)
			joint(J.VINE, p)
			strip([p, Vector3(s * 10.04, 27.91, -2.39), Vector3(s * 13.47, 30.44, -3.37),
				Vector3(s * 14.36, 34.81, -3.04), Vector3(s * 12.47, 37.97, -2.59)],
				2.47, 2.44, sap, 0, 0.61)
			box(s * 15.36, 31.19, -2.77, 5.11, 1.79, 2.87, leaves, 0, Vector3(0, 0, s * 27))
			box(s * 11.07, 34.06, -3.71, 4.66, 2.01, 2.47, leaves, 0, Vector3(0, 0, -s * 19))
			push(Vector3(s * 12.67, 37.84, -2.04), Vector3(-29, s * 11, 0))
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
			_flower(Vector3(0, h + (i % 2) * 2.61, 12.26), 0.78, petals, spark)
			pop()
	if path == 1:
		for s in [-1, 1]:
			joint(J.WHISKER, Vector3(s * 5.82, 24.02, -5.03))
			for i in 10:
				var x: float = s * (8.27 + 3.26 * sin(i * 0.57))
				var y := 25.44 + i * 2.67
				box(x, y, -6.44, 2.38, 3.65, 2.05, sap, 0, Vector3(0, 0, -s * 36 * cos(i * 0.57)))
				if i % 2 == 0: box(x + s * 1.87, y + 0.44, -6.44, 2.67, 1.67, 1.39, SCARF, 0, Vector3(0, 0, s * 32))
	elif path == 2:
		joint(J.WHEEL, Vector3(0, h + 1.5, -6.67))
		ring(0, h + 1.5, -6.67, 13.23, 2.21, 2.26, GILT, BR, 12)
		for i in 12:
			push(Vector3(0, h + 1.5, -6.67), Vector3(0, 0, 30 * i))
			box(0, 13.16, 1.31, 2.41, 2.36, 0.82, spark, LIT, Vector3(0, 0, 45))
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
		for k in 3:
			box(0, 6.26, 13.27 + k * 0.64, 7.91 - k * 0.83, 2.18, 1.31, paint)
			box(0, 6.34, 13.84 + k * 0.64, 3.61, 1.26, 0.53, trim, BR)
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
	slab(0, 13.56, 0, 20.41, 1.04, 20.34, 3.27, trim, BR)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 7.93, 16.37, -0.51, 3.91, 9.74, 19.66, CARMINE, 0, Vector3(-6, 0, 0))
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
		_bell(s * 7.97, 16.31, -10.93)
	joint(J.CANNON, Vector3(0, 20.01, 0))
	push(Vector3(0, 22.79, 0.93), Vector3(-38, 0, 0))
	var bore := 6.73 + (1.57 if path == 2 else 0.0)
	var end := 15.41 + (2.21 if rank >= 3 else 0.0)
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
		strip([Vector3(side*5.,1.47,-11.),Vector3(side*6.7,.17,-12.),
			Vector3(side*7.71,-4.,-11.7),Vector3(side*6.37,-7.,-9.54)],.84,1.01,SCARF,Finish.PLUSH,.21)
		box(side*6.37,-7.31,-9.54,1.79,1.49,1.72,trim,BR)
		box(side*6.37,-9.74,-9.54,1.19,3.74,1.31,SCARF,Finish.PLUSH)
	for i in 4:
		var z := -9.63 + i * 5.96
		ring(0, 0, z, bore - 0.06, 1.37, 1.38, trim, BR)
		if i != 3:
			ring(0, 0, z + 2.71, bore - 0.08, 0.87, 3.74, paint)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 0, i * 45))
		box(0, bore, -0.13, 1.34, 1.03, 16.71, trim, BR)
		for z in [-6.71, -0.71, 5.31]:
			box(0, bore + 0.59, z, 1.47, 0.77, 1.46, energy, LIT, Vector3(0, 45, 0))
		pop()
	ring(0, 0, end - 3.07, bore, 3.46, 8.81, GILT, BR, 12)
	ring(0, 0, end, bore, 2.14, 2.19, trim, BR, 12)
	ring(0, 0, end + 0.09, bore - 1.84, 1.58, 2.31, ore, FE, 12)
	ring(0, 0, end + 0.04, bore - 2.91, 0.77, 1.44, energy, LIT)
	mask(0, 0, 11.64, 9.31, 9.37, 1.11, 1.97, RED if path != 2 else JADE)
	mask(0, 0, 12.02, 6.74, 6.71, 1.16, 1.39, energy, LIT)
	mask(0, 0, 12.61, 3.46, 3.48, 0.87, 0.77, LEMON, CORE)
	tip(Vector3(0, 0, end + 1.61))
	# The cast bronze muzzle is an open-mouthed guardian lion.
	for s: int in [-1, 1]:
		for i in range(2+mini(rank,3)):
			var p := Vector3(s*(bore-.41), 4.31-i*1.71, end-1.71)
			var q := p+Vector3(s*(3.11+i*.57),1.71-i*.77,-4.71)
			strip([p,q,q+Vector3(s*.71,2.11,-3.41)], 2.41, 2.14, trim, BR, .41)
			box(p.x,p.y,p.z+.41,2.71,1.91,2.84,paint,Finish.ARMOUR,Vector3(0,0,s*21))
		mask(s * 3.23, bore + 1.41, end - 3.14, 6.18, 5.09, 5.41, 1.31, BRONZE, BR)
		box(s * 3.58, bore + 1.24, end - 0.61, 4.81, 2.31, 1.56, ore, FE, Vector3(0, 0, s * 23))
		box(s * 3.57, bore + 1.27, end + 1.21, 3.11, 1.57, .91, JEWEL if path==0 else energy, LIT, Vector3(0, 0, s * 17))
		box(s * 3.29, bore + 1.43, end + 1.84, .96, 1.51, .61, INK_WOOD, FE)
		box(s * 3.04, bore + 1.77, end + 2.17, .56, .59, .39, IVORY, Finish.EYE)
		box(s * 3.44, bore + 2.61, end - 0.21, 5.29, 1.37, 1.99, trim, BR, Vector3(0, 0, s * 23))
		strip([Vector3(s * 4.61, bore + 2.04, end - 2.44), Vector3(s * 6.18, bore + 3.57, end - 5.87),
			Vector3(s * 7.61, bore + 4.51, end - 8.61), Vector3(s * 6.71, bore + 6.18, end - 11.71)],
			1.87, 1.93, trim, BR, 0.47)
		strip([Vector3(s * 5.26, -1.31, end + .39), Vector3(s * 5.74, -3.71, end + 2.71),
			Vector3(s * 4.38, -5.41, end + 4.61), Vector3(s * 3.41, -4.91, end + 5.84)],
			2.31, 2.27, PEARL, Finish.PORCELAIN, .48)
		for i in 4:
			strip([Vector3(s * (bore + 0.37), 4.28 - 2.43 * i, end - 2.46),
				Vector3(s * (bore + 2.46), 4.61 - 2.31 * i, end - 6.24),
				Vector3(s * (bore + 3.61), 6.23 - 2.11 * i, end - 9.81 - i * 0.89)],
				2.41, 2.61, mane if i % 2 else paint, Finish.PLUSH, 0.38)
	box(0, bore + 3.71, end - 3.63, 3.76, 3.71, 3.23, trim, BR, Vector3(0, 0, 45))
	box(0, bore + 3.71, end - 1.87, 2.24, 2.21, 1.34, energy, LIT, Vector3(0, 0, 45))
	if rank >= 3:
		for i in 12:
			push(Vector3.ZERO, Vector3(0, 0, i * 30))
			box(0, bore + 1.76, end - 5.69, 2.44, 4.37, 3.69, trim, BR, Vector3(-16, 0, 0))
			box(0, bore + 4.36, end - 6.61, 1.46, 2.66, 1.44, energy, LIT, Vector3(-29, 0, 0))
			if i % 3 != 0:
				box(0, bore + 4.44, end - 9.41, 4.73, 5.31, 2.17, mane, 0, Vector3(-29, 0, 0))
				box(0, bore + 6.76, end - 10.93, 3.11, 3.66, 1.93, trim, BR, Vector3(-31, 0, 0))
				box(0, bore + 8.31, end - 11.84, 1.81, 2.76, 1.61, energy, Finish.CRYSTAL, Vector3(-34, 0, 0))
			pop()
	pop()
	if rank >= 2:
		for s: int in [-1, 1]:
			joint(J.BODY)
			push(Vector3(s * 7.61, 15.06, -7.11), Vector3(-8, -s * 27, -s * 17))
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
			push(p, Vector3(52 - 24 * ring_index, 0, 0))
			var shade := petal if ring_index == 1 else root
			mask(0, 3.37, 0, 6.11, 8.61, 2.79, 1.64, shade, Finish.CRYSTAL)
			mask(0, 7.11, 0.28, 5.11, 4.91, 2.39, 1.34, petal, Finish.CRYSTAL)
			box(0, 9.74, 0.41, 2.78, 2.91, 2.06, ICE, Finish.CRYSTAL, Vector3(0, 0, 45))
			box(0, 5.26, 1.62, 0.76, 6.39, 0.61, tips, LIT)
			box(0, 8.49, 1.69, 1.61, 1.59, 0.87, ICE, LIT, Vector3(0, 0, 45))
			pop()
			pop()
	joint(J.BODY)
	slab(0, 21.56, 0, 12.54, 3.44, 12.71, 2.67, trim, BR)
	slab(0, 23.17, 0, 13.21, 1.57, 13.21, 2.94, ICE, Finish.CRYSTAL)
	# A snowy vulpine spirit. It gains one, three, five, then nine articulated tails.
	var count: int = [1, 3, 5, 9][rank - 1]
	for i in count:
		var f := (i - (count - 1) * 0.5) / maxf(1.0, (count - 1.0) * 0.5)
		var a := absf(f)
		var p := Vector3(f * 3.86, 26.31, -3.71)
		var q := Vector3(f * (13.61 + rank * 0.96), 43.13 + rank * 3.41 - a * 8.71, -8.13 - a * 1.73)
		joint(J.FOX_TAIL, p)
		var path_points: Array[Vector3] = [p, p + Vector3(f * 3.41, 0.97, -5.41),
			Vector3(q.x * 0.74, q.y * 0.48 + 13.47, -11.63),
			q + Vector3(-f * 0.34, -7.31, -2.71), q + Vector3(1.76, -3.91, -1.41), q]
		strip(path_points, 5.24, 5.21, fur.lerp(petal,.36), Finish.PLUSH, 0.67)
		link(path_points[2]+Vector3.BACK*1.91,path_points[3]+Vector3.BACK*1.67,1.67,1.37,petal,Finish.CRYSTAL)
		strip([path_points[3], path_points[4], q, q + Vector3(-1.47, 2.61, 1.91)], 4.36, 4.57, tips, Finish.CRYSTAL, 0.39)
		box(q.x - 1.47, q.y + 2.61, q.z + 1.91, 1.79, 1.87, 1.74, ICE, LIT, Vector3(0, 0, 45))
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
	mask(0, 39.11, 1.06, 14.68, 11.37, 13.72, 2.91, fur, Finish.PLUSH)
	slab(0, 39.09, 4.39, 14.99, 6.73, 8.74, 2.23, fur, Finish.PLUSH)
	slab(0, 43.11, 1.24, 11.26, 4.27, 10.67, 2.17, fur, Finish.PLUSH)
	mask(0, 37.21, 8.43, 7.56, 4.26, 5.41, 1.21, STONE, Finish.PLUSH)
	box(0, 38.41, 10.91, 2.82, 1.48, 1.29, PRUSSIAN)
	box(0, 36.31, 11.19, 0.56, 0.61, 0.36, INK_WOOD)
	for s: int in [-1, 1]:
		joint(J.BODY)
		for j in 3:
			strip([Vector3(s*5.41,38.11-j,6.11),Vector3(s*8.41,37.11-j,6.71),
				Vector3(s*(10.71-j*.47),38.71-1.71*j,5.11)],1.67,1.91,fur,Finish.PLUSH,.54)
		box(6.31*s,36.71,8.11,2.41,1.14,1.31,collar,Finish.PLUSH,Vector3(0,0,17*s))
		mask(s * 3.68, 26.27, -0.07, 6.64, 5.93, 8.87, 1.29, fur, Finish.PLUSH)
		mask(s * 2.93, 27.14, 4.83, 3.38, 7.13, 3.89, 0.67, fur, Finish.PLUSH)
		box(s * 2.94, 25.23, 5.04, 3.71, 1.14, 4.29, trim, BR)
		mask(s * 2.78, 24.27, 5.94, 3.77, 2.19, 5.13, 0.61, fur, Finish.PLUSH)
		box(s * 0.71, 36.44, 11.16, 1.03, 0.41, 0.39, INK_WOOD, 0, Vector3(0, 0, s * 18))
		box(s * 4.19, 42.13, 8.21, 2.57, 0.84, 1.27, collar, 0, Vector3(0, 0, s * 18))
		for k in 3:
			box(s * (7.34 + k * 0.41), 39.01 - k * 1.61, 5.91 - k * 0.47, 4.31, 1.71, 3.67, fur, Finish.PLUSH,
				Vector3(0, s * 27, s * 16))
			box(s * (6.86 + k * 0.36), 38.36 - k * 1.29, 7.14 - k * 0.44, 2.44, 0.77, 1.26,
				collar if k != 1 else tips, 0, Vector3(0, s * 26, s * 16))
		joint(J.BLINK, Vector3(s * 4.41, 39.84, 8.49))
		mask(s * 4.41, 39.84, 8.49, 3.77, 3.87, 1.47, .74, PRUSSIAN, Finish.EYE)
		box(s * 4.28, 39.61, 9.21, 2.11, 2.14, 0.83, petal, Finish.CRYSTAL)
		box(s * 3.81, 40.06, 9.69, 0.91, 0.77, 0.39, WHITE, CORE)
		joint(J.FOX_EAR, Vector3(s * 5.04, 42.76, 0.41))
		push(Vector3(s * 5.04, 42.76, 0.41), Vector3(-7, s * 14, -s * 23))
		for k in 4:
			var w := 6.47 - 1.41 * k
			box(0, k * 2.31, 0, w, 3.23, 3.47 - k * 0.51, fur, Finish.PLUSH)
			box(0, 0.34 + k * 2.11, 1.81 - k * 0.24, w * 0.67, 2.47, .97, petal, Finish.CRYSTAL)
		box(0, 8.14, 0, 1.61, 2.41, 1.31, tips, Finish.CRYSTAL)
		pop()
	joint(J.BODY)
	box(0, 43.24, 7.04, 3.64, 3.63, 1.71, trim, BR, Vector3(0, 0, 45))
	box(0, 43.24, 7.91, 2.31, 2.31, 0.91, tips, LIT, Vector3(0, 0, 45))
	for side in [-1,1]:
		_bell(side*1.21,33.11,6.23)
		joint(J.SASH, Vector3(side*2.61,32.41,-5.2))
		strip([Vector3(side*2.61,32.41,-5.2), Vector3(side*5.46,28.,-9.76),
			Vector3(side*4.61,23.,-13.15),Vector3(side*6.34,17.,-13.96)],1.93,1.17,collar,Finish.PLUSH,.42)
		box(side*6.34,17.27,-13.96,2.12,.83,1.47,trim,BR)
		_bell(side*6.34,17.,-13.96)
	joint(J.BODY)
	for i in 6:
		push(Vector3(0,43.82,8.61),Vector3(0,0,i*60))
		box(0,1.94,0,1.47,2.29,.74,tips,Finish.VITREOUS,Vector3(0,0,11))
		pop()
	_flower(Vector3(0,43.82,8.96),.64,ICE,JEWEL)
	var star := Vector3(0, 48.41, 7.47)
	joint(J.CRYSTAL, star)
	for i in 6:
		push(star, Vector3(0, 0, 60 * i))
		box(0, 2.44, 0, .97, 5.11, .93, ICE, LIT)
		box(0, 4.47, 0, 1.74, 1.76, 1.41, tips, CORE, Vector3(0, 0, 45))
		for s in [-1, 1]:
			box(s * .91, 2.98, 0, .73, 2.24, .8, WATER, Finish.CRYSTAL, Vector3(0, 0, -s * 43))
		pop()
	box(0, star.y, star.z + .81, 2.96, 2.96, 1.37, DEEP, 0, Vector3(0, 0, 45))
	box(0, star.y, star.z + 1.62, 1.88, 1.88, .91, ICE, LIT, Vector3(0, 0, 45))
	tip(star + Vector3(0, 0, 2.11))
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
	var height := 31.93 + rank * 1.31
	var origin := Vector3(0, height, 0)
	_plinth()
	joint(J.BASE)
	slab(0, 6.54, 0, 21.51, 3.26, 21.51, 4.79, CARMINE if path != 2 else PRUSSIAN)
	slab(0, 8.09, 0, 22.13, 1.21, 22.13, 5.04, trim, BR)
	slab(0, 10.47, 0, 16.27, 4.29, 16.24, 3.49, enamel)
	slab(0, 12.81, 0, 17.71, 1.26, 17.71, 3.67, trim, BR)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i, 0))
		box(0, 10.39, 8.46, 4.88, 2.71, 0.83, inset)
		for j in 3:
			box((j - 1) * 1.34, 10.39, 8.94, 0.77, 1.93, 0.46, GLINT, BR)
		if i % 2 == 1:
			_cloud(0, 7.18, 11.23, 0.67)
		pop()
	joint(J.BODY)
	slab(0, 14.61, 0, 13.29, 2.73, 13.29, 3.13, enamel)
	slab(0, 16.01, 0, 16.91, 1.61, 16.91, 3.47, trim, BR)
	for s: int in [-1, 1]:
		joint(J.BODY)
		strip([Vector3(s * 4.71, 16.31, -0.57), Vector3(s * 9.27, 20.36, 0.13),
			Vector3(s * 12.84, 25.73, 0.81), Vector3(s * 13.81, height, -0.27)], 3.63, 4.27, enamel, 0, 0.57)
		strip([Vector3(s * 4.73, 16.81, 1.57), Vector3(s * 9.21, 20.08, 1.94),
			Vector3(s * 12.84, 25.73, 2.31), Vector3(s * 13.84, height, 0.69)], 1.37, 1.76, trim, BR, 0.61)
		box(s * 13.84, height, 0.69, 3.47, 3.44, 4.91, trim, BR, Vector3(0, 0, 45))
		_bell(s * 12.34, 24.03, 1.09)
		joint(J.SASH, Vector3(s * 11.73, 24.56, -1.21))
		strip([Vector3(s * 11.73, 24.56, -1.21), Vector3(s * 11.61, 20.61, -3.17),
			Vector3(s * 9.78, 17.54, -6.23), Vector3(s * 8.41, 13.38, -10.43),
			Vector3(s * 10.97, 9.31, -12.49)], 2.46, 1.61, inset, Finish.PLUSH, 0.49)
	push(origin, Vector3(-22, 0, 0))
	joint(J.BODY)
	mask(0, 0, -0.74, 23.37, 23.37, 3.41, 5.77, enamel)
	ring(0, 0, -2.14, 10.96, 1.33, 1.36, trim, BR, 12)
	ring(0, 0, -2.87, 8.37, 0.91, 0.86, trim, BR, 12)
	# Relief seal and four pairs of scrolls on the reverse.
	mask(0,0,-2.74,15.84,15.84,1.21,3.79,inset)
	box(0,0,-3.48,8.71,8.71,.69,trim,BR)
	box(0,0,-3.87,7.38,7.38,.32,BRONZE,BR)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,0,i*90))
		motif(["####","#...","#.#.","#.#."],Vector3(-1.84,1.38,-4.21),.84,.77,GLINT,BR)
		for d in [-1,1]:
			box(d*4.61,7.43,-3.32,2.1,2.13,1.61,trim,BR,Vector3(0,0,45))
			box(d*4.61,7.43,-4.21,1.01,.97,.44,enamel,Finish.CRYSTAL,Vector3(0,0,45))
		pop()
	ring(0, 0, 0.33, 11.91, 1.72, 3.53, trim, BR, 12)
	ring(0, 0, 1.79, 9.19, 4.21, 1.93, inset, 0)
	ring(0, 0, 2.17, 7.26, 0.83, 1.76, trim, BR)
	joint(J.CLOCK)
	# Broken and unbroken strokes of the eight trigrams rotate on one rim.
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 0, 45 * i))
		if i%2==0 or rank>=2:
			box(0,12.71,.41,3.71,4.11,2.41,trim,BR,Vector3(0,0,45))
			box(0,12.71,1.77,2.41,2.41,1.37,enamel,Finish.PORCELAIN,Vector3(0,0,45))
			if rank>=3:
				for s in [-1,1]:
					link(Vector3(0,12.71,1.41),Vector3(s*3.11,15.11,.31),1.31,1.71,trim,BR)
		for j in 3:
			var y := 8.19 + j * 1.29
			if i & (1 << j):
				box(0, y, 2.99, 4.76, 0.71, 0.76, GLINT, BR)
			else:
				for s in [-1, 1]:
					box(s * 1.36, y, 2.99, 1.91, 0.71, 0.76, GLINT, BR)
		box(0, 12.27, 2.09, 2.63, 2.67, 1.76, trim, BR, Vector3(0, 0, 45))
		box(0, 12.27, 3.06, 1.63, 1.61, 0.74, light, LIT, Vector3(0, 0, 45))
		pop()
	joint(J.CLOCK_BACK)
	mask(0, 0, 2.18, 13.79, 13.76, 1.54, 3.28, enamel, Finish.CRYSTAL)
	# Interlocked day and night droplets drawn in real steps, on a counter-rotating disc.
	var day := ["....####.....", "..#######....", ".#########...", ".#########...", "##########...",
		"#########....", "######.......", "####.........", "###..........", ".##..........",
		".##..........", "..##.........", "....#........"]
	motif(day, Vector3(0, 0, 3.04), 1.01, 0.43, GLINT if path != 2 else ICE, LIT)
	for s in [-1, 1]:
		box(0, s * 3.43, 3.44, 2.53, 2.53, 1.07, DEEP if s > 0 else GLINT, BR, Vector3(0, 0, 45))
		box(0, s * 3.43, 4.09, 1.47, 1.47, .71, enamel if s > 0 else light, LIT, Vector3(0, 0, 45))
		link(Vector3(s * 5.61, .0, 3.31), Vector3(s * 4.41, s * 3.11, 3.31), .91, 1.17, trim, BR)
	joint(J.RAM)
	box(0, 0, 3.76, 2.46, 2.44, 1.43, light, LIT, Vector3(0, 0, 45))
	box(0, 0, 4.69, 1.24, 1.31, 1.11, LEMON, CORE)
	tip(Vector3(0, 0, 5.41))
	if path == 1:
		ring(0, 0, 7.84, 4.41, 1.73, 1.47, trim, BR)
		for i in 4:
			push(Vector3.ZERO, Vector3(0, 0, i * 90))
			link(Vector3(0, 6.81, 3.33), Vector3(0, 4.51, 7.83), 1.19, 1.37, trim, BR)
			pop()
		mask(0, 0, 7.91, 6.89, 6.91, 2.14, 1.31, light, LIT)
		box(0, 0, 9.23, 3.44, 3.41, 0.94, LEMON, CORE, Vector3(0, 0, 45))
		tip(Vector3(0, 0, 9.96), true)
	if rank >= 3:
		joint(J.CLOCK_BACK)
		ring(0, 0, -3.47, 14.39, 0.91, 1.09, trim, BR, 16)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, i * 45))
			box(0, 14.73, -3.48, 3.26, 3.27, 1.29, trim, BR, Vector3(0, 0, 45))
			box(0, 16.93, -3.48, 1.17, 3.81, 1.27, light, LIT)
			pop()
	pop()
	if rank >= 2:
		for s: int in [-1, 1]:
			joint(J.MIRROR_WING, Vector3(s * 10.37, height - 4.61, -0.27))
			for i in 4:
				var p := Vector3(s * (10.51 + i * 0.56), height - 4.97 - i * 1.67, -0.63)
				strip([p, p + Vector3(s * (4.97 - i * 0.47), 2.79 - 0.91 * i, -2.97),
					p + Vector3(s * (7.64 - i * 0.94), 10.46 - 2.09 * i, -6.53)],
					2.46, 2.57, inset if i % 2 else trim, BR, 0.54)
				box(s * (18.14 - i * 0.38), height + 5.46 - 3.76 * i, -7.13,
					1.53, 3.84, 1.54, light, LIT, Vector3(-26, 0, -s * 13))
	if path == 2:
		joint(J.ORBIT)
		for i in 3:
			push(Vector3.ZERO, Vector3(0, i * 120, 0))
			var color: Color = [Color("ff7393"), JEWEL, GLINT][i]
			ring(0, height, 13.61, 3.42, 0.91, 1.47, trim, BR)
			mask(0, height, 13.61, 6.03, 6.09, 2.36, 1.29, color, LIT)
			box(0, height, 15.21, 2.27, 2.34, 1.17, ICE, CORE, Vector3(0, 0, 45))
			pop()
