extends "res://units/tower_rig.gd"
## Guardians of the aurora coast. Carved ice, warm harbour windows, brass and iridescent shells.
const SNOW := Color("fff8f4")
const RIME := Color("cddafb")
const PEARL_BLUE := Color("aad2ef")
const BLUEBELL := Color("8d90d5")
const INDIGO := Color("444886")
const LAPIS := Color("303670")
const ABYSS := Color("202649")
const DEEP := Color("1c4c81")
const SEA := Color("216dad")
const SURF := Color("2db5cb")
const LIGHTSURF := Color("55e5e3")
const WAVE := Color("75eaff")
const FROST := Color("e4fdff")
const SEAFOAM := Color("68e8bd")
const CRIMSON := Color("c02136")
const WINE := Color("7a1535")
const ROPE := Color("b46935")
const BEACON := Color("ffac35")
const CORAL := Color("fd575d")
const VELVET := Color("793a96")
const SNOWFLAKE := ["...#...", "#..#..#", ".#.#.#.", "..###..", "#######", "..###..", ".#.#.#.", "#..#..#", "...#..."]
const SWIRL := ["....###.", "..##...#", ".#..##.#", "#..#.#.#", "#..#...#", "#...###.", ".#......"]

func make(kind: String, level: int, branch: int) -> void:
	rank = clampi(level, 1, 4)
	path = branch if rank == 4 else 0
	match kind:
		"bolt": _whale()
		"mortar": _vent_crab()
		"frost": _stag()
		"arc": _ray()
		"sun": _lighthouse()
		"bloom": _coral()

func _islet(lamps: bool, crystals := true) -> void:
	joint(J.BASE)
	slab(0, 1.56, 0, 25.57, 3.25, 25.57, 5.65, LAPIS)
	slab(0, 4.21, 0, 23.52, 3.44, 23.52, 4.66, INDIGO)
	slab(0, 6.43, 0, 23.86, 1.66, 23.86, 4.71, SNOW)
	for i in 16:
		push(Vector3.ZERO, Vector3(0, i * 22.5, 0))
		var h := 4.58 + ((i * 7) % 5) * 0.51
		var z := 11.89 - i % 3 * 0.37
		var shade: Color = [INDIGO, LAPIS, INDIGO.lightened(0.081), LAPIS.lightened(0.1)][i % 4]
		box(0, h * 0.5, z, 4.92, h, 4.07, shade)
		box(0, h + 0.22, z, 5.03, 1.04, 4.32, RIME)
		box(0, h + 0.88, z - 0.21, 4.67, 0.68, 4.08, SNOW)
		if i % 2 == 1:
			box(-1.22, h - 0.81, z + 2.11, 1.31, 2.83, 0.96, RIME)
			box(-1.22, h - 2.61, z + 2.07, 0.72, 1.31, 0.78, PEARL_BLUE)
		if i % 3 == 2:
			box(1.01, 1.02, z + 2.12, 2.61, 2.03, 2.59, BLUEBELL)
			box(1.11, 2.28, z + 2.16, 2.81, 0.74, 2.64, SNOW)
		if crystals and i in [3, 6, 11, 13]:
			_spire(0, h + 1.21, z, 1.84, 5.61 + i % 4, SURF)
			_spire(1.47, h + 1.01, z + 0.77, 1.43, 3.42, WAVE)
		pop()
	if lamps:
		for s: int in [-1, 1]:
			_lantern(Vector3(s * 9.31, 10.39, 8.37), 0.78)
			box(s * 9.31, 8.26, 8.37, 1.41, 4.11, 1.41, WOOD)
			box(s * 4.81, 8.46, 11.73, 1.16, 4.79, 1.19, CEDAR)
			box(s * 4.81, 10.88, 11.73, 1.54, 0.67, 1.54, GOLD, BR)
			strip([Vector3(s * 9.31, 9.51, 8.37), Vector3(s * 6.14, 8.83, 10.11),
				Vector3(s * 4.81, 10.15, 11.73)], 0.47, 0.5, ROPE)
		box(0, 5.21, 13.06, 7.31, 3.83, 1.38, ROPE)
		box(0, 5.29, 13.86, 6.91, 3.22, 0.71, GOLD, BR)
		for s in [-1, 1]:
			box(s * 1.36, 5.53, 14.33, 2.35, 2.41, 0.45, WOOD, 0, Vector3(0, 0, 45))
			box(s * 1.36, 5.53, 14.63, 1.26, 1.26, 0.36, HONEY, BR, Vector3(0, 0, 45))

func _spire(x: float, y: float, z: float, width: float, height: float, color: Color) -> void:
	box(x, y + height * 0.33, z, width, height * 0.68, width, color, Finish.CRYSTAL, Vector3(0, 45, 0))
	box(x, y + height * 0.76, z, width * 0.71, height * 0.27, width * 0.71, color.lightened(0.23), Finish.CRYSTAL, Vector3(0, 45, 0))
	box(x, y + height * 0.94, z, width * 0.37, height * 0.14, width * 0.37, FROST, LIT)

func _lantern(origin: Vector3, size: float) -> void:
	push(origin)
	box(0, 0, 0, 3.12 * size, 4.33 * size, 3.12 * size, BEACON, LIT)
	box(0, 0, 0, 1.34 * size, 3.97 * size, 3.35 * size, LEMON, CORE)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(1.51 * size, 0, 1.51 * size, 0.62 * size, 4.53 * size, 0.59 * size, WOOD, BR)
		pop()
	for s in [-1, 1]:
		box(0, s * 2.45 * size, 0, 4.39 * size, 0.97 * size, 4.35 * size, COPPER, BR)
	box(0, 3.4 * size, 0, 2.53 * size, 1.33 * size, 2.53 * size, GOLD, BR)
	pop()

func _conch(accent: Color) -> void:
	joint(J.BASE)
	slab(0, 7.96, 0, 12.77, 3.32, 12.47, 2.48, COPPER, BR)
	slab(0, 9.97, 0, 14.02, 1.22, 13.65, 3.51, GOLD, BR)
	slab(0, 12.35, 0, 16.94, 3.36, 15.62, 4.14, RIME)
	slab(0, 14.91, 0, 19.36, 2.23, 17.67, 4.65, SNOW)
	slab(0, 15.97, 0, 18.76, 0.76, 17.08, 4.37, accent, Finish.CRYSTAL)
	for i in 14:
		push(Vector3.ZERO, Vector3(0, i * 360.0 / 14.0, 0))
		var c: Color = [RIME, Color("efcae4"), PEARL_BLUE, Color("efdbef")][i % 4]
		box(0, 12.53, 7.94, 4.41, 7.91, 3.73, c, Finish.CRYSTAL, Vector3(47, 0, 0))
		box(0, 12.31, 9.21, 1.07, 7.79, 2.64, SNOW, 0, Vector3(47, 0, 0))
		var h := 15.26 + (0.58 if i % 2 == 1 else 0.0)
		box(0, h, 11.21, 5.11, 1.13, 1.41, GOLD, BR)
		box(0, h + 0.49, 11.51, 4.68, 0.52, 0.81, HONEY, BR)
		if i % 3 == 0:
			box(0, 8.81, 6.92, 3.09, 3.34, 2.12, DEEP)
			box(0, 8.81, 8.05, 1.09, 2.34, 0.85, WAVE, LIT)
		pop()
	for s: int in [-1, 1]:
		joint(J.BELL, Vector3(s * 10.72, 15.71, 0))
		box(s * 12.31, 15.49, 0, 4.31, 0.87, 1.13, GOLD, BR)
		box(s * 14.08, 14.02, 0, 0.56, 3.24, 0.51, COPPER, BR)
		slab(s * 14.08, 12.04, 0, 3.05, 2.78, 3.05, 0.57, GOLD, BR)
		box(s * 14.08, 10.63, 0, 3.74, 0.68, 3.65, HONEY, BR)
		box(s * 14.08, 9.92, 0, 0.96, 1.13, 0.96, COPPER, BR)
	joint(J.BASE)
	for i in 5:
		box((i - 2) * 1.06, 10.62, 8.71, 1.27, 3.17 + (2 - absi(i - 2)) * 0.72, 2.63, SNOW, 0, Vector3(0, 0, (2 - i) * 17))

func _stag() -> void:
	var hide := SNOW if path == 0 else INDIGO if path == 1 else FROST
	var shade := RIME if path == 0 else LAPIS if path == 1 else PEARL_BLUE
	var horns := WAVE if path == 0 else Color("ba9dff") if path == 1 else HONEY
	var rune := SURF if path == 0 else Color("b080ed") if path == 1 else COBALT
	var ice := FROST if path != 1 else SEAFOAM
	_islet(false)
	_breaker(Vector3(-7.24, 6.37, -8.01), 145, .76)
	_breaker(Vector3(7.43, 6.37, -7.58), -9, .63)
	_conch(rune)
	# The front shins are straight. The rear pair articulate at the hock.
	joint(J.FEET)
	for s: int in [-1, 1]:
		var reach := 5.63 + s * 0.63
		var z := -5.12 - s * 0.57
		box(s * 2.61, 17.08, reach, 2.14, 1.62, 2.58, ABYSS)
		box(s * 2.61, 18.11, reach, 2.26, 0.78, 2.52, GOLD, BR)
		link(Vector3(s * 2.61, 18.39, reach), Vector3(s * 2.71, 23.13, 4.75), 1.42, 1.49, hide)
		box(s * 2.75, 23.98, 4.78, 2.45, 5.49, 2.39, hide, Finish.PLUSH, Vector3(-7, 0, 0))
		box(s * 2.83, 17.08, z, 2.12, 1.53, 2.64, ABYSS)
		box(s * 2.83, 18.07, z, 2.21, 0.78, 2.39, GOLD, BR)
		link(Vector3(s * 2.83, 18.3, z), Vector3(s * 2.94, 21.99, z - 1.77), 1.61, 1.73, shade)
		link(Vector3(s * 2.94, 21.84, z - 1.78), Vector3(s * 2.79, 24.71, z + 0.64), 1.92, 2.31, hide)
		box(s * 2.66, 25.91, z, 3.53, 6.07, 4.12, hide, Finish.PLUSH)
	joint(J.BODY)
	slab(0, 27.97, -0.32, 8.28, 6.57, 16.91, 1.88, hide, Finish.PLUSH)
	slab(0, 30.68, -0.62, 7.14, 2.59, 15.38, 1.67, hide, Finish.PLUSH)
	slab(0, 25.33, 1.64, 6.73, 3.01, 11.71, 1.61, shade, Finish.PLUSH)
	mask(0, 29.51, 5.74, 8.46, 8.97, 6.45, 1.23, hide, Finish.PLUSH)
	box(0, 34.93, 5.82, 5.64, 10.09, 5.31, shade, Finish.PLUSH, Vector3(16, 0, 0))
	for i in 5:
		var w := 6.35 - i * 0.51
		box(0, 31.52 + i * 1.74, 5.61 + i * 0.52, w, 2.36, 5.91 - i * 0.32, hide, Finish.PLUSH)
		box(0, 31.28 + i * 1.74, 8.24 + i * 0.44, w * 0.73, 1.78, 2.41, ice, Finish.PLUSH, Vector3(19, 0, 0))
		box(0, 31.57 + i * 1.68, 2.29 + i * 0.57, 2.42, 1.84, 3.16, rune, Finish.CRYSTAL, Vector3(-16, 0, 0))
	for s: int in [-1, 1]:
		# Tufts of rime overlap the shoulders. Two loose locks stream aft of the neck.
		for i in 3:
			box(s * (2.82 - .21 * i), 32.11 + 1.72 * i, 7.2 + .71 * i, 1.83, 3.82, 3.29,
				ice if i > 0 else rune, Finish.PLUSH, Vector3(-27, s * 14, s * 18))
		var root := Vector3(s * 1.69, 39.82, 4.66)
		joint(J.HAIR, root)
		strip([root, root + Vector3(.63 * s, -2.37, -2.76), root + Vector3(.87 * s, -2.71, -5.41),
			root + Vector3(1.87 * s, -4.16, -7.71), root + Vector3(1.71 * s, -3.46, -9.26)],
			1.97, 1.67, rune, Finish.CRYSTAL, .28)
		strip([root, root + Vector3(1.06 * s, -2.13, -2.56), root + Vector3(1.27 * s, -2.14, -5.31),
			root + Vector3(2.11 * s, -3.81, -7.77)], 1.14, 1.26, ice, Finish.PLUSH, .47)
		joint(J.BODY)
		push(Vector3(s * 4.18, 28.35, -3.43), Vector3(0, s * 90, 0))
		motif(SWIRL, Vector3(0, 0, 0.14), 0.64, 0.46, rune, Finish.CRYSTAL)
		box(-s * 4.54, -0.45, 0.22, 1.78, 5.19, 0.69, GOLD, BR, Vector3(0, 0, -s * 11))
		box(-s * 4.36, 0.59, 0.73, 1.77, 1.77, 0.83, rune, LIT, Vector3(0, 0, 45))
		pop()
		link(Vector3(s * 3.65, 30.03, 3.24), Vector3(s * 3.86, 27.81, 8.93), 1.07, 1.33, GOLD, BR)
		link(Vector3(s * 3.96, 27.81, 8.93), Vector3(0, 27.01, 9.61), 0.92, 1.16, GOLD, BR)
		link(Vector3(s * 3.77, 31.27, 3.21), Vector3(s * 4.06, 29.11, 8.74), 1.31, 1.73, rune, Finish.CRYSTAL)
		box(s * 4.09, 29.12, 8.84, 1.82, 1.82, 1.82, GOLD, BR, Vector3(0, s * 30, 45))
		joint(J.BELL, Vector3(s * 3.97, 27.73, 7.62))
		box(s * 3.97, 26.56, 7.62, 0.43, 2.48, 0.52, COPPER, BR)
		box(s * 3.97, 25.26, 7.62, 1.52, 1.29, 1.57, GOLD, BR)
		joint(J.BODY)
	box(0, 26.64, 9.57, 2.74, 2.75, 1.61, HONEY, BR, Vector3(0, 0, 45))
	box(0, 26.6, 10.48, 1.61, 1.61, 0.71, rune, LIT, Vector3(0, 0, 45))
	joint(J.BELL, Vector3(0, 25.77, 9.87))
	box(0, 24.99, 9.87, .6, 2.17, .59, COPPER, BR)
	slab(0, 23.57, 9.87, 2.51, 2.21, 2.49, .45, GOLD, BR)
	slab(0, 22.48, 9.87, 3.41, .82, 3.46, .61, HONEY, BR)
	box(0, 21.76, 9.87, 1.06, 1.13, 1.09, COPPER, BR)
	joint(J.FLAG, Vector3(0, 28.61, -7.82))
	strip([Vector3(0, 28.61, -7.62), Vector3(0, 28.43, -10.58), Vector3(0, 30.43, -13.42),
		Vector3(0, 33.21, -13.29), Vector3(0, 34.61, -11.41), Vector3(0, 34.02, -9.79)], 3.67, 3.1, rune, Finish.CRYSTAL, 0.38)
	strip([Vector3(0, 27.82, -8.21), Vector3(0, 26.33, -11.23), Vector3(0, 26.94, -14.13),
		Vector3(0, 28.87, -15.16)], 2.59, 2.27, RIME, Finish.PLUSH, 0.4)
	_stag_face(hide, horns, ice, rune)
	if rank >= 2:
		for s: int in [-1, 1]:
			_stag_wing(s, ice, rune)
			joint(J.FLAG, Vector3(s * 2.53, 32.18, 3.01))
			strip([Vector3(s * 2.53, 32.18, 3.01), Vector3(s * 4.79, 30.97, -0.27),
				Vector3(s * 5.83, 31.49, -5.07), Vector3(s * 7.36, 29.13, -9.63),
				Vector3(s * 6.13, 30.76, -12.62)], 1.84, 1.36, rune, Finish.CRYSTAL, 0.34)
			if rank >= 3:
				push(Vector3(s * 4.62, 28.69, -2.97), Vector3(0, s * 90, 0))
				mask(0, 0, 0, 9.11, 8.76, 1.11, 0.96, GOLD, BR)
				mask(0, 0, 0.46, 8.01, 7.83, 0.76, 0.87, rune)
				motif(SNOWFLAKE, Vector3(0, 0, 0.91), 0.69, 0.41, SNOW)
				pop()
	if path == 1:
		joint(J.WHEEL, Vector3(0, 42.61, -5.47))
		ring(0, 42.61, -5.47, 14.63, 1.32, 1.74, BLUEBELL, Finish.CRYSTAL, 12)
		for i in 6:
			push(Vector3(0, 42.61, -5.47), Vector3(0, 0, i * 60))
			box(0, 14.63, 0, 3.83, 3.86, 2.81, SEAFOAM, LIT, Vector3(0, 0, 45))
			pop()
	elif path == 2:
		joint(J.COUNTER)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 45 * i, 0))
			_spire(0, 23.3 + (i % 2) * 4.13, 12.23, 2.32, 9.43, SURF)
			pop()

func _stag_wing(s: int, ice: Color, rune: Color) -> void:
	# Glacial mantle opens into an array of glass feathers on the shoulder.
	push(Vector3(s * 3.86, 27.84, -3.61), Vector3(-17, s * 14, -s * 23))
	joint(J.MIRROR_WING)
	for i in 4:
		var x := i * 2.26 + 1.13
		var h := 10.73 - i * 1.31
		var y := 4.73 - i * 1.73
		box(s * x, y, -i * 0.13, 2.41, h, 2.71, rune, Finish.CRYSTAL)
		box(s * x, y + 1.34, 1.17 - i * 0.13, 1.71, h - 1.14, 1.77, ice, Finish.CRYSTAL)
		box(s * x, y + h * 0.57, -i * 0.13, 1.73, 2.34, 2.44, SNOW)
		box(s * x, y + h * 0.71 + 0.43, -i * 0.13, 0.93, 1.56, 1.23, LIGHTSURF, LIT)
	strip([Vector3.ZERO, Vector3(s * 3.17, 0.71, 1.97), Vector3(s * 6.37, -0.14, 1.91),
		Vector3(s * 8.61, -1.03, 1.47)], 1.07, 1.16, GOLD, BR, 0.71)
	if rank >= 3:
		push(Vector3(s * 6.91, 5.31, -1.03), Vector3(0, 0, -s * 19))
		_spire(0, 0, 0, 2.54, 9.29, rune)
		_spire(s * 3.09, -2.39, 0, 2.13, 8.46, ice)
		_spire(s * 5.67, -4.67, 0, 1.81, 7.49, rune)
		pop()
	pop()
	if rank >= 3:
		push(Vector3(s * 8.91, 26.91, -3.13), Vector3(0, s * 13, 0))
		joint(J.BELL)
		box(0, -2.71, 0, 0.51, 5.56, 0.53, GOLD, BR)
		_lantern(Vector3(0, -6.73, 0), 0.71)
		pop()

func _stag_face(hide: Color, horns: Color, ice: Color, rune: Color) -> void:
	var center := Vector3(0, 37.74, 7.32)
	joint(J.STAG, center)
	# An ice mane grows out of the nape. The locks are bound to the head.
	for s: int in [-1,1]:
		for j in range(2+mini(rank,3)):
			var p := Vector3(s*2.61, 40.74-j*1.71, 5.11)
			var q := p+Vector3(s*(3.11+j*.41),-.91,-3.71)
			strip([p,q,q+Vector3(s*.71,1.71,-3.11)], 2.31, 1.91, hide, Finish.PLUSH,.41)
			link(q, q+Vector3(s*.77,1.74,-3.14), 1.24,1.11,ice,Finish.CRYSTAL)
	slab(0, 40.82, 8.09, 7.71, 5.02, 8.77, 1.42, hide, Finish.PLUSH)
	slab(0, 42.98, 7.29, 6.21, 2.32, 5.83, 1.11, hide, Finish.PLUSH)
	push(Vector3(0, 40.41, 11.42), Vector3(-12, 0, 0))
	mask(0, 0, .91, 4.56, 3.42, 6.61, .83, hide, Finish.PLUSH)
	box(0, .81, 4.31, 2.36, 1.31, 1.21, ABYSS)
	box(0, -.6, 4.24, 2.47, .41, .39, INDIGO)
	pop()
	box(0, 43.62, 9.83, 2.64, 2.61, 1.52, GOLD, BR, Vector3(0, 0, 45))
	box(0, 43.62, 10.74, 1.63, 1.61, 0.67, rune, LIT, Vector3(0, 0, 45))
	for s: int in [-1, 1]:
		joint(J.STAG, center)
		box(s * 4.82, 41.07, 5.65, 4.31, 1.88, 2.53, hide, Finish.PLUSH, Vector3(0, s * 32, s * 21))
		box(s * 6.33, 41.69, 4.61, 2.33, 1.13, 1.64, RIME, Finish.PLUSH, Vector3(0, s * 32, s * 31))
		box(s * 3.17, 41.62, 11.4, 2.84, 2.77, 2.11, ABYSS, 0, Vector3(0, s * 29, 0))
		box(s * 3.51, 41.68, 12.13, 1.71, 1.81, 1.07, WAVE, Finish.CRYSTAL, Vector3(0, s * 29, 0))
		box(s * 3.74, 41.99, 12.46, 0.74, 0.77, 0.67, FROST, CORE)
		box(s*3.41,43.04,11.41,2.91,.87,1.44,horns,BR,Vector3(0,19*s,s*13))
		var points: Array[Vector3] = [Vector3(s * 1.86, 42.91, 6.91), Vector3(s * 5.87, 45.71, 5.12),
			Vector3(s * 11.07, 46.31, 3.98), Vector3(s * 14.89, 47.87, 2.84),
			Vector3(s * 17.23, 50.96, 2.54), Vector3(s * 16.73, 54.07, 1.84)]
		strip(points, 1.52, 1.57, SURF if path != 2 else COPPER, Finish.CRYSTAL, 0.52)
		strip([points[1] + Vector3(0, .65, .41), points[2] + Vector3(0, .67, .41),
			points[3] + Vector3(0, .55, .41), points[4] + Vector3(0, .44, .33),
			points[5] + Vector3(0, 1.11, .21)], .81, .78, ice, LIT, .52)
		for i in 3:
			var p := points[1 + i]
			var q := p + Vector3(s * (-0.25 - i * 0.38), 2.31, -1.16)
			var r := q + Vector3(s * (-1.12 + i * .31), 2.04 + i * 0.71, 0.63)
			var tip_point := r + Vector3(s * 0.6, 2.14 + 0.37 * i, -1.37)
			strip([p, q, r, tip_point], 1.16, 1.12, horns, LIT, 0.46)
			strip([q, q + Vector3(s * 1.16, 1.15, 0.33), q + Vector3(s * 1.37, 2.24, 0.21)], 0.76, 0.74, ice, LIT, 0.5)
			if rank >= 2:
				link(r, r + Vector3(s * 1.23, 2.66, 1.71), 0.82, 0.87, horns, LIT)
			if rank >= 3:
				box(tip_point.x, tip_point.y + 0.77, tip_point.z, 1.47, 1.46, 1.51, ice, LIT, Vector3(0, 0, 45))
		box(s * 2.9, 44.07, 6.32, 2.11, 2.21, 2.43, GOLD, BR, Vector3(0, 0, -s * 41))
	var star := Vector3(0, 56.31, 4.98)
	joint(J.CRYSTAL, star)
	for i in 6:
		push(star, Vector3(-14, 0, i * 60))
		box(0, 2.82, 0, .96, 5.77, .87, ice, CORE)
		box(0, 5.62, 0, 1.41, 1.44, 1.36, horns, Finish.CRYSTAL, Vector3(0, 0, 45))
		for s in [-1, 1]:
			box(s * .86, 3.47, 0, .67, 2.36, .71, horns, LIT, Vector3(0, 0, -s * 42))
		pop()
	ring(star.x, star.y, star.z, 2.21, .71, 1.51, rune, Finish.CRYSTAL, 6)
	box(star.x, star.y, star.z + .61, 2.54, 2.57, 1.73, horns, LIT, Vector3(0, 0, 45))
	tip(star + Vector3(0, 0, 1.57))

func _hawser(at: Vector3, yaw: float, trim: Color) -> void:
	# Roller, pressure cheeks and the slack return loop on its outboard face.
	push(at, Vector3(0, yaw, 0))
	box(0, -1.96, 0, 7.92, .91, 4.82, WOOD)
	box(0, 0, 0, 8.31, 1.84, 1.84, ABYSS, FE)
	for s in [-1, 1]:
		mask(s * 2.97, .11, 0, 1.43, 4.87, 4.12, .46, COPPER, BR)
		box(s * 3.78, .11, 0, .67, 2.44, 2.44, trim, BR, Vector3(45, 0, 0))
	for i in range(-2, 3):
		box(i * .92, .07, 0, .98, 3.41, 3.41, BONE if i % 2 == 0 else OAK, Finish.PLUSH,
			Vector3(33 + i * 19, 0, 0))
	strip([Vector3(-1.94, .31, 1.51), Vector3(-2.34, -.51, 2.76), Vector3(-1.53, -2.71, 3.34),
		Vector3(1.46, -3.44, 3.41), Vector3(3.71, -2.56, 2.84), Vector3(3.83, .11, .41)],
		.58, .64, OAK, Finish.PLUSH)
	pop()

func _lighthouse() -> void:
	var paint := CRIMSON if path == 0 else Color("bc2538") if path == 1 else Color("175583")
	var stripe := SNOW if path != 1 else HONEY
	var energy := BEACON if path != 2 else SEAFOAM
	_islet(true, false)
	joint(J.BASE)
	slab(0, 8.04, 0, 18.91, 2.07, 18.91, 4.18, ABYSS, FE)
	for i in 5:
		var span := 15.56 - i * 1.53
		var y := 10.89 + i * 3.62
		slab(0, y, 0, span, 3.73, span, span * 0.21, stripe if i % 2 == 0 else paint)
		if i % 2 == 1:
			for k in 4:
				push(Vector3.ZERO, Vector3(0, k * 90, 0))
				box(0, y, span * 0.5, 2.52, 3.11, 0.82, ABYSS)
				box(0, y + 0.1, span * 0.5 + 0.47, 1.34, 1.99, 0.57, energy, LIT)
				box(0, y + 1.83, span * 0.5 + 0.32, 3.31, 0.54, 1.46, COPPER, BR)
				pop()
	# A service stair winds around the tapered tower towards the lantern room.
	for i in range(5+mini(rank,3)*2):
		push(Vector3.ZERO,Vector3(0,-61.-i*17,0))
		var h := 10.41+1.41*i
		var r := 9.71-.24*i
		box(0,h,r,3.41,.91,4.61,WOOD)
		box(0,h+.47,r+1.91,3.47,.71,.84,COPPER,BR)
		box(0,h+2.41,r+1.91,.61,4.17,.61,GOLD,BR)
		box(0,h+4.41,r+1.91,3.91,.61,.71,ROPE,0,Vector3(0,0,-21))
		pop()
	box(0, 11.66, 7.61, 5.31, 6.12, 1.73, WINE)
	box(0, 11.77, 8.37, 3.89, 5.74, 0.79, WOOD)
	box(0, 13.02, 8.86, 2.22, 1.87, 0.42, energy, LIT)
	box(-1.36, 11.28, 8.96, .54, .64, .49, GOLD, BR)
	box(0, 15.06, 8.44, 5.87, .84, 2.73, COPPER, BR, Vector3(13, 0, 0))
	_hawser(Vector3(0, 8.31, 12.27), 0, GOLD)
	# The fixed ladder finishes at the gallery. Keep its top clear of the rotating lantern.
	for s in [-1, 1]:
		box(s * 2.36, 19.48, -9.63, .91, 23.69, .93, WOOD)
		for y in [10.47, 22.84, 31.42]:
			box(s * 2.36, y, -9.66, 1.07, 1.1, 1.27, GOLD, BR)
	for i in 8:
		box(0, 10.63 + 2.53 * i, -9.63, 4.84, .73, .81, GOLD if i % 3 == 1 else OAK, BR)
	push(Vector3.ZERO, Vector3(0, -44, 0))
	ring(0, 7.41, 13.92, 1.05, .54, .73, GOLD, BR)
	box(0, 4.47, 14.36, .69, 4.51, .81, GOLD, BR)
	for s in [-1, 1]:
		link(Vector3(0, 2.32, 14.36), Vector3(s * 2.47, 4.33, 14.36), .74, .89, GOLD, BR)
		box(s * 2.2, 4.49, 14.36, 1.2, 1.21, .97, HONEY, BR, Vector3(0, 0, 45))
	pop()
	slab(0, 26.58, 0, 14.32, 1.74, 14.32, 3.3, ABYSS)
	slab(0, 27.78, 0, 18.72, 1.31, 18.72, 4.31, GOLD, BR)
	slab(0, 28.82, 0, 19.31, 1.07, 19.31, 4.24, SNOW)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 30 * i, 0))
		box(0, 30.31, 9.09, 0.71, 3.33, 0.71, COPPER, BR)
		box(0, 31.91, 9.04, 5.11, 0.62, 0.62, GOLD, BR)
		if i % 3 == 1:
			link(Vector3(0, 23.71, 5.03), Vector3(0, 27.07, 8.34), 1.19, 1.46, COPPER, BR)
		pop()
	if rank == 1:
		for s in [-1, 1]:
			box(s * 9.61, 28.34, 0, 4.11, 1.14, 1.4, GOLD, BR)
			box(s * 11.23, 26.31, 0, .47, 4.33, .51, COPPER, BR)
			_lantern(Vector3(s * 11.23, 22.31, 0), .84)
	joint(J.BODY)
	slab(0, 30.64, 0, 11.86, 3.76, 11.86, 2.51, WINE)
	slab(0, 36.19, 0, 10.27, 7.92, 10.27, 2.91, energy, Finish.CRYSTAL)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, i * 45 + 22.5, 0))
		box(0, 35.89, 5.58, 1.02, 8.71, 1.31, ABYSS, FE)
		box(0, 36.17, 6.16, .51, 6.94, .57, COPPER, BR)
		pop()
	for angle in [90, 180, 270]:
		push(Vector3.ZERO, Vector3(0, angle, 0))
		box(0, 36.17, 5.16, 3.27, 5.99, .91, WOOD)
		box(0, 36.17, 5.66, 1.87, 4.88, .56, energy, LIT)
		box(0, 36.17, 5.99, .67, 3.66, .3, LEMON, CORE)
		pop()
	for h in [32.54, 39.78]:
		slab(0, h, 0, 12.41, 1.17, 12.41, 2.71, GOLD, BR)
	slab(0, 40.57, 0, 15.41, 1.08, 15.42, 3.11, ABYSS)
	for i in 4:
		var span := 13.99 - 2.64 * i
		slab(0, 41.72 + i * 1.26, 0, span, 1.29, span, span * 0.22, paint)
	box(0, 47.34, 0, 2.21, 3.27, 2.18, GOLD, BR)
	box(0, 49.57, 0, 1.15, 2.74, 1.17, HONEY, BR)
	box(0, 51.29, 0, 1.87, 1.86, 1.85, energy, LIT)
	if rank >= 2:
		_harbour_gallery(paint, stripe, energy)
		joint(J.BODY)
	push(Vector3(0, 36.04, 5.39), Vector3(-22, 0, 0))
	mask(0, 0, 0, 9.21, 9.21, 5.17, 2.14, ABYSS, FE)
	ring(0, 0, 2.61, 4.13, 1.33, 2.61, GOLD, BR)
	# A stepped Fresnel lens and a projecting storm hood.
	mask(0, 0, 3.59, 6.76, 6.76, 1.89, 1.43, energy, Finish.VITREOUS)
	ring(0, 0, 4.57, 2.84, .71, .91, GOLD, BR)
	box(0, 0, 4.91, 3.41, 3.42, 1.11, LEMON, CORE, Vector3(0, 0, 45))
	for i in range(-1, 2):
		push(Vector3.ZERO, Vector3(0, 0, 45 * i))
		box(0, 4.06, 4.37, 3.43, .91, 3.42, paint)
		box(0, 4.07, 6.11, 3.51, 1.17, .73, GOLD, BR)
		pop()
	tip(Vector3(0, 0, 5.61))
	if rank >= 2:
		joint(J.CLOCK)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, 45 * i))
			box(0, 5.28, 3.11, 2.39, 2.36, 2.22, COPPER, BR)
			box(0, 6.77, 3.21, 1.52, 2.26, 1.63, energy, LIT)
			pop()
	if path == 1:
		joint(J.RAM)
		ring(0, 0, 7.31, 3.81, 1.61, 6.73, ABYSS, FE)
		ring(0, 0, 10.26, 4.11, 1.55, 1.46, GOLD, BR)
		mask(0, 0, 10.79, 5.87, 5.88, 0.84, 1.52, energy, CORE)
		tip(Vector3(0, 0, 11.36), true)
	pop()
	if rank >= 3:
		for s: int in [-1, 1]:
			joint(J.FIN, Vector3(s * 5.27, 33.13, -1.97))
			push(Vector3(s * 6.21, 34.66, -2.06), Vector3(0, 0, -s * 28))
			for k in 3:
				box(s * 1.92 * k, 4.17 - k * 0.97, 0, 1.94, 11.43 - k * 1.91, 3.01, stripe)
				box(s * 1.92 * k, 9.41 - k * 1.91, 0, 1.94, 2.44, 3.05, GOLD, BR)
			pop()
	if path == 2:
		joint(J.ORBIT)
		for i in 3:
			push(Vector3.ZERO, Vector3(0, i * 120, 0))
			var prism: Color = [Color("ff6596"), LIGHTSURF, Color("f9ef59")][i]
			slab(0, 38.21, 12.19, 4.36, 4.78, 4.36, 0.97, prism, LIT)
			for h in [35.62, 40.79]:
				box(0, h, 12.21, 3.88, 0.97, 3.85, GOLD, BR)
			pop()

func _harbour_gallery(paint: Color, stripe: Color, energy: Color) -> void:
	# Suspended harbour lamps and their braces outboard of the gallery.
	for s: int in [-1, 1]:
		joint(J.BODY)
		push(Vector3(s * 7.31, 28.63, 0), Vector3(0, s * 13, 0))
		box(s * 3.86, 0.21, 0, 9.66, 2.07, 3.27, COPPER, BR)
		strip([Vector3(-s * 2.16, -8.61, 0), Vector3(s * 1.81, -3.41, 0), Vector3(s * 6.14, 0, 0)],
			1.83, 1.84, GOLD, BR)
		mask(s * 6.71, 0.04, 0, 4.94, 3.39, 5.49, 0.83, paint)
		box(s * 6.71, 2.19, 0, 3.31, 1.07, 3.57, stripe)
		joint(J.BELL, Vector3(s * 6.71, 0, 0))
		box(s * 6.71, -2.73, 0, 0.81, 5.61, 0.81, ROPE)
		_lantern(Vector3(s * 6.71, -8.14, 0), 1.23)
		pop()
	if rank >= 3:
		joint(J.BEARING)
		box(0, 49.77, 0, 16.91, 0.77, 0.74, GOLD, BR)
		for s: int in [-1, 1]:
			box(s * 7.81, 49.84, 0, 2.17, 2.23, 1.98, energy, LIT, Vector3(0, 0, 45))
		box(-4.19, 51.81, 0, 6.83, 3.34, 0.69, paint)
		box(-4.41, 51.74, 0, 3.67, 1.11, 0.86, stripe)
		box(5.41, 51.17, 0, 2.44, 2.89, 0.61, GOLD, BR, Vector3(0, 0, 45))

func _breaker(at: Vector3, angle: float, size: float) -> void:
	# Stay on the rock as the weapon turns. Each crest curls and recoils with a shot.
	joint(J.TIDAL_FOAM)
	push(at, Vector3(0, angle, 0))
	var shape := [Vector2(0, 0), Vector2(2, 3), Vector2(3, 6), Vector2(3, 8),
		Vector2(2, 10), Vector2(0, 11), Vector2(-2, 11), Vector2(-3, 10), Vector2(-4, 9)]
	for i in 8:
		var p: Vector2 = shape[i] * size
		var q: Vector2 = shape[i + 1] * size
		var tint := SEA.lerp(LIGHTSURF, minf(1., (i + 1.) / 5.))
		var w := (4.57 - i * 0.41) * size
		var a := Vector3(p.x, p.y, 0)
		var b := Vector3(q.x, q.y, 0)
		link(a, b, w, w * 0.83, tint, Finish.CRYSTAL)
		var skin := Vector3((0.67 if i < 4 else 0.12) * w, 0 if i < 4 else w * 0.4, 0.08)
		link(a + skin, b + skin, w * 0.53, w * 0.47, SNOW if i > 3 else WAVE, Finish.CRYSTAL)
		if i < 4:
			for s: int in [-1, 1]:
				var edge := Vector3(-.17 * w, .09, s * w * .36)
				link(a + edge, b + edge, w * .33, w * .34, LIGHTSURF if i % 2 else SURF)
		else:
			box(q.x, q.y + 0.46, 0, 1.67 * size, 1.41 * size, 2.96 * size, SNOW)
	if size > .8:
		for i in 3:
			box((-4.39 + i * 1.9) * size, (11.34 + i * 1.36) * size, .76 - i * .65,
				size * .87, size * 1.22, size * .91, FROST, LIT, Vector3(-17, 0, -22 + i * 31))
	pop()
	joint(J.BASE)

func _whale() -> void:
	var hide := LAPIS if path == 0 else DEEP if path == 1 else ABYSS
	var flank := INDIGO if path != 1 else SEA
	var cloth := CRIMSON if path == 0 else Color("158887") if path == 1 else Color("523095")
	var glint := WAVE if path == 0 else SEAFOAM if path == 1 else BEACON
	_islet(true, false)
	_breaker(Vector3(-8.47, 6.58, 3.49), -147, 1.13)
	_breaker(Vector3(7.93, 6.73, 2.71), 21, .85)
	_breaker(Vector3(4.11, 6.51, -8.53), 30, .94)
	_breaker(Vector3(-2.88, 6.45, 8.36), 161, .67)
	# Harbour stilt house with timber mullions, warm lantern windows and a raised gunwale.
	joint(J.BODY)
	slab(0, 16.52, -1.64, 11.31, 19.35, 12.89, 1.64, WOOD)
	for h in [11.4, 20.7, 24.6]:
		slab(0, h, -1.64, 12.38, 1.21, 13.62, 1.76, CEDAR)
	for s: int in [-1, 1]:
		push(Vector3(s * 5.49, 16.51, -2.41), Vector3(0, s * 90, 0))
		for h in [-4.22, 4.22]:
			box(h, 0, 0, 1.36, 18.17, 1.44, SHADOW)
			for y in [-4.24, 4.01, 8.07]:
				box(h, y, 0.21, 1.74, 1.27, 1.71, GOLD, BR)
		mask(0, 0, 0.32, 6.48, 6.85, 0.83, 0.87, SHADOW)
		for k in [-1, 1]:
			mask(k * 1.43, 0, 0.94, 2.31, 5.76, 0.57, 0.45, BEACON, LIT)
			box(k * 1.41, -0.51, 1.16, 1.63, 4.34, 0.31, HONEY, CORE)
			box(k * 1.41, 0.66, 1.42, 2.71, 0.46, 0.41, WOOD)
		box(0, -3.28, 1.01, 7.49, 0.83, 1.62, CEDAR)
		box(0, 6.71, 1.44, 9.31, 0.71, 1.71, GOLD, BR)
		pop()
	slab(0, 26.27, -1.43, 14.96, 1.97, 15.64, 2.48, SHADOW)
	slab(0, 27.31, -1.43, 15.83, 1.17, 16.15, 2.49, CEDAR)
	slab(0, 28.1, -1.43, 14.99, 0.77, 15.76, 2.34, OAK)
	# Stern cabin and hinged hatch behind the mast, above the flukes.
	mask(0, 21.44, -8.27, 8.21, 7.34, 1.1, .95, SHADOW)
	mask(0, 21.56, -8.93, 6.72, 5.01, .88, .87, BEACON, LIT)
	box(0, 21.54, -9.46, 7.1, .52, .51, WOOD)
	box(0, 18.81, -8.94, 8.61, .76, 1.56, OAK)
	box(0, 24.44, -9.19, 8.97, 1.03, 2.53, cloth, 0, Vector3(-11, 0, 0))
	for k in [-1, 1]:
		box(k * 1.33, 21.56, -9.44, .53, 5.32, .52, CEDAR)
		box(k * 4.71, 29.4, -8.71, 1.14, 3.17, 1.24, WOOD)
		box(k * 4.71, 31.01, -8.71, 1.47, 1.12, 1.55, GOLD, BR)
	box(0, 30.19, -8.71, 10.28, .76, .93, OAK)
	for s: int in [-1, 1]:
		for z in [-7.47, -2.14, 4.84]:
			box(s * 6.41, 29.63, z, 1.07, 3.81, 1.23, WOOD)
			box(s * 6.41, 31.59, z, 1.29, 0.94, 1.62, GOLD, BR)
		box(s * 6.41, 30.72, -1.31, 0.99, 0.83, 13.64, OAK)
		box(s * 6.6, 25.97, -9.59, 1.28, 1.33, 7.23, WOOD)
		box(s * 6.6, 26.07, -13.19, 1.56, 1.67, 1.38, GOLD, BR)
		joint(J.BELL, Vector3(s * 6.6, 25.96, -12.66))
		box(s * 6.6, 24.32, -12.66, 0.53, 3.12, 0.54, COPPER, BR)
		_lantern(Vector3(s * 6.6, 21.97, -12.66), 0.54)
		joint(J.SASH, Vector3(s * 6.63, 25.71, -9.09))
		push(Vector3(s * 6.63, 22.22, -9.09), Vector3(0, s * 90, 0))
		box(0, 0, 0, 3.93, 7.21, 0.71, cloth, Finish.PLUSH)
		box(0, -3.36, 0, 2.61, 2.61, 0.68, cloth, Finish.PLUSH, Vector3(0, 0, 45))
		motif([".#.", "#.#", ".#.", ".#.", "#.#"], Vector3(0, 0, 0.42), 0.88, 0.41, HONEY, BR)
		pop()
		joint(J.BODY)
	_whale_face(hide, flank, glint)
	_whale_sail(cloth)
	if rank >= 2:
		for s: int in [-1, 1]:
			_jib(s, cloth)
	_bow(Vector3(0, 31.39, 5.87), 1.13 if path == 2 else 1.0, glint)
	if path == 1:
		for s: int in [-1, 1]:
			_bow(Vector3(s * 7.22, 28.37, 3.68), 0.71, glint)
	elif path == 2:
		joint(J.BODY)
		push(Vector3(0, 24.07, 10.71), Vector3(-12, 0, 0))
		mask(0, 0, 0, 9.34, 5.91, 6.16, 1.54, GOLD, BR)
		for k in 5:
			var w := 3.86 - k * 0.71
			box(0, 0, k * 2.93 + 3.57, w, w, 3.14, GOLD if k % 2 else HONEY, BR, Vector3(0, 0, k * 27))
		box(0, 0, 18.03, 0.79, 0.79, 3.06, BEACON, LIT)
		pop()
		for s: int in [-1, 1]:
			box(s * 7.43, 29.91, 3.89, 3.91, 4.67, 12.21, COPPER, BR)
			box(s * 7.43, 30.82, 5.46, 2.66, 4.41, 8.41, GOLD, BR)
			for i in 3: box(s * 7.43, 33.07, 3.02 + 2.33 * i, 2.03, 0.49, 1.31, glint, LIT)

func _whale_face(hide: Color, flank: Color, bright: Color) -> void:
	joint(J.WHALE)
	push(Vector3(0, 20.74, 10.11), Vector3(-27, 0, 0))
	slab(0, 0.64, -0.11, 12.34, 6.69, 19.04, 2.21, hide, Finish.PLUSH)
	slab(0, 3.38, 1.11, 11.49, 3.68, 15.62, 1.83, flank, Finish.PLUSH)
	slab(0, 5.24, 0.92, 9.43, 1.48, 13.42, 2.17, hide)
	slab(0, -1.79, 0.58, 11.81, 3.81, 18.84, 1.89, SNOW, Finish.PLUSH)
	slab(0, -3.72, 0.22, 9.92, 2.91, 16.74, 1.98, RIME, Finish.PLUSH)
	slab(0, -5.48, -0.16, 7.74, 2.43, 14.47, 1.52, SNOW, Finish.PLUSH)
	slab(0, -6.91, -1.2, 5.17, 1.86, 12.56, 1.29, RIME)
	mask(0, 0.78, 9.02, 9.34, 5.87, 2.63, 1.62, hide)
	mask(0, -2.48, 9.96, 7.94, 3.56, 1.68, 0.87, SNOW)
	box(0, -0.76, 10.48, 6.74, 0.61, 0.63, ABYSS)
	for s: int in [-1, 1]:
		joint(J.WHALE)
		for j in 3:
			var p := Vector3(s*(1.11+j*1.41), -2.11, 10.71-j*.27)
			strip([p,p+Vector3(.0,-2.41,-2.41),p+Vector3(.0,-3.71,-5.41)],
				.61,.74,RIME,Finish.PLUSH)
		var cheek := Vector3(s*5.41, -.47, 3.74)
		strip([cheek, Vector3(s*6.21, -.41, 6.11), Vector3(s*5.11, .41, 8.41)],
			1.14,1.41,bright,Finish.CRYSTAL,.54)
		box(s * 3.62, -0.43, 10.19, 1.11, 0.66, 0.81, ABYSS, 0, Vector3(0, 0, s * 19))
		push(Vector3(s * 6.01, 1.57, 0.57), Vector3(0, s * 90, 0))
		box(s * 0.46, -2.21, 0.11, 7.87, 2.34, 0.67, hide)
		box(s * 0.47, 0.72, 0.21, 5.27, 2.43, 0.73, SNOW, Finish.PLUSH, Vector3(0, 0, -s * 17))
		box(s * 3.37, 0.02, -0.07, 2.51, 1.51, 0.82, RIME, Finish.PLUSH, Vector3(0, 0, -s * 17))
		pop()
		push(Vector3(s * 5.54, 1.36, 6.81), Vector3(0, s * 57, 0))
		joint(J.WHALE_EYE)
		mask(0, 0, 0.03, 4.17, 4.21, 2.77, .91, ABYSS)
		box(0, 0.03, 1.26, 2.41, 2.31, 0.86, bright, Finish.CRYSTAL)
		box(-s * 0.42, 0.47, 1.69, 1.11, 1.17, 0.41, FROST, CORE)
		pop()
		joint(J.WHALE_FIN, Vector3(s * 5.27, -2.48, -2.26))
		push(Vector3(s * 5.27, -2.48, -2.26), Vector3(-7, -s * 20, -s * 41))
		for k in 4:
			box(s * (1.32 + k * 2.03), -0.57, -k * 1.34, 2.31, 2.11, 7.92 - k * 1.39, RIME)
			box(s * (1.32 + k * 2.03), 0.43, -k * 1.34, 2.34, 1.92, 7.13 - k * 1.43, flank)
		if rank >= 2:
			box(s * 3.19, 0.27, -1.32, 1.54, 3.08, 6.44, GOLD, BR)
			box(s * 3.17, 1.93, -1.31, 1.64, 1.21, 1.61, bright, LIT, Vector3(0, 45, 0))
		pop()
	if rank >= 3:
		joint(J.WHALE)
		for s: int in [-1, 1]:
			strip([Vector3(s * 6.82, 0.89, 0.6), Vector3(s * 5.63, 5.38, 1.82),
				Vector3(s * 2.73, 6.57, 3.64), Vector3(0, 6.41, 6.7)], 1.73, 1.44, GOLD, BR)
			box(s * 6.44, 0.81, -1.61, 1.09, 4.77, 5.23, COPPER, BR)
			box(s * 7.02, 1.19, -1.63, 1.11, 2.31, 2.27, bright, LIT, Vector3(45, 0, 0))
		box(0, 6.47, 6.31, 2.93, 1.13, 2.92, bright, Finish.CRYSTAL, Vector3(0, 45, 0))
	pop()
	joint(J.WHALE_TAIL, Vector3(0, 14.43, -6.12))
	strip([Vector3(0, 15.61, -5.82), Vector3(0, 14.03, -11.97), Vector3(0, 15.41, -16.11)], 6.31, 4.02, hide, Finish.PLUSH, 0.54)
	for s in [-1, 1]:
		for i in 4:
			box(s * (0.91 + i * 2.13), 15.74 + i * 0.64, -15.81 - i * 1.17, 2.21, 2.02 - i * 0.33,
				5.74 - i * 1.04, hide if i % 2 == 0 else flank, Finish.PLUSH, Vector3(5, s * 22, s * 14))
		strip([Vector3(s * .71, 14.92, -17.73), Vector3(s * 3.23, 15.89, -18.73),
			Vector3(s * 6.38, 16.92, -20.23), Vector3(s * 8.14, 18.63, -20.11)],
			1.56, 1.27, PEARL_BLUE, Finish.PLUSH, .42)
		box(s * 5.27, 17.61, -18.37, 1.19, .64, 1.44, bright, Finish.CRYSTAL, Vector3(0, 47, s * 23))

func _whale_sail(cloth: Color) -> void:
	joint(J.BODY)
	box(0, 39.07, -5.67, 2.34, 24.63, 2.29, WOOD)
	for h in [31.58, 35.21, 49.33, 51.77]:
		box(0, h, -5.67, 3.12, 0.94, 2.82, GOLD, BR)
	box(0, 51.47, -5.67, 1.33, 4.11, 1.47, CEDAR)
	box(0, 53.73, -5.67, 3.71, 1.08, 2.93, GOLD, BR)
	for s: int in [-1, 1]:
		link(Vector3(s * 6.46, 31.41, -7.53), Vector3(s * 1.12, 48.54, -5.67), 0.39, 0.46, ROPE)
		link(Vector3(s * 6.41, 31.61, 4.76), Vector3(s * 9.02, 35.79, -3.74), 0.46, 0.46, ROPE)
		link(Vector3(s * 1.09, 51.3, -5.61), Vector3(s * 9.81, 48, -5.62), 0.48, 0.48, ROPE)
	for h in [35.71, 48.27]:
		var z := -5.73 if h > 40 else -3.78
		box(0, h, z, 21.98, 1.13, 1.26, OAK)
		for s in [-1, 1]:
			box(s * 10.42, h, z, 1.29, 1.56, 1.73, GOLD, BR)
	joint(J.SAIL, Vector3(0, 47.72, -5.34))
	for i in 7:
		var rise := 3.42 - pow(i - 3.27, 2) * 0.26
		var z := -4.64 + rise
		var y := 36.75 + i * 1.75
		box(0, y, z, 9.39, 1.87, 1.53, cloth)
		for s: int in [-1, 1]:
			box(s * 5.67, y, z - 0.12, 2.07, 1.87, 1.51, SNOW)
			box(s * 7.98, y, z - 0.34, 2.63, 1.87, 1.53, cloth)
			box(s * 9.26, y, z - 0.86, 0.39, 1.87, 1.03, GOLD, BR)
	motif(["...#...", "..###..", ".#.#.#.", "#..#..#", ".#.#.#.", "..###..", "#..#..#", ".##.##.", "...#..."],
		Vector3(0, 42.09, -0.49), 1.07, 0.81, HONEY, BR)
	if rank >= 2:
		for s: int in [-1, 1]:
			joint(J.FLAG, Vector3(s * 9.96, 48.23, -5.78))
			strip([Vector3(s * 9.96, 48.23, -5.78), Vector3(s * 10.79, 45.71, -8.34),
				Vector3(s * 11.96, 42.35, -10.31), Vector3(s * 12.83, 42.08, -14.79)], 1.14, 2.55, cloth, Finish.PLUSH, 0.52)
	if rank >= 3:
		joint(J.FLAG, Vector3(0, 52, -5.66))
		strip([Vector3(0, 52, -5.66), Vector3(1.52, 51.61, -9.74),
			Vector3(1.03, 52.09, -14.53), Vector3(-0.67, 52.54, -18.93)], 0.73, 3.27, cloth, Finish.PLUSH, 0.31)

func _jib(s: int, cloth: Color) -> void:
	push(Vector3(s * 8.67, 27.91, -1.03), Vector3(0, -s * 7, -s * 17))
	joint(J.BODY)
	box(0, 8.11, 0, 1.03, 19.47, 1.17, CEDAR)
	box(0, 17.97, 0, 1.83, 1.81, 1.91, HONEY, BR)
	box(s * 3.71, 4.19, 0, 9.61, 0.94, 1.11, GOLD, BR)
	link(Vector3(0, 16.91, 0), Vector3(s * 7.41, 4.47, 0), 0.47, 0.42, ROPE)
	joint(J.SAIL, Vector3(0, 14.77, 0))
	for i in 6:
		var w := 7.89 - i * 1.11
		var rise := sin(i * 0.67) * 1.07
		box(s * w * 0.5, 5.61 + i * 1.87, rise, w, 1.93, 1.14,
			SNOW if i % 3 != 0 else cloth, Finish.PLUSH)
		box(s * w, 5.61 + i * 1.87, rise, 0.57, 1.93, 1.22, HONEY, BR)
	if rank >= 3:
		joint(J.BODY)
		mask(0, 14.41, 0, 4.11, 2.73, 4.49, 0.71, GOLD, BR)
		mask(0, 15.49, 0, 5.44, 1.36, 5.97, 0.36, WOOD)
		_lantern(Vector3(0, 18.56, 0), 0.91)
		joint(J.FLAG, Vector3(0, 21.57, 0))
		box(0, 22.76, 0, 0.53, 4.43, 0.56, GOLD, BR)
		box(s * 2.71, 23.51, 0, 5.66, 2.69, 0.74, cloth, Finish.PLUSH)
		box(s * 5.67, 23.51, 0, 1.11, 1.43, 0.76, SNOW)
	pop()

func _bow(origin: Vector3, size: float, glint: Color) -> void:
	push(origin, Vector3(-17, 0, 0))
	joint(J.BODY)
	mask(0, -0.82, 0, 5.66 * size, 5.51 * size, 6.76 * size, size, WOOD)
	box(0, 0.44, 3.64 * size, 2.92 * size, 2.17 * size, 16.87 * size, COPPER, BR)
	box(0, 1.64 * size, 4.31 * size, 3.25 * size, 0.83 * size, 16.46 * size, GOLD, BR)
	# A pair of axle-mounted brass ratchets sit below the flexible bow arms.
	if size >= 1.:
		for s: int in [-1, 1]:
			push(Vector3(s * 3.08, -.43, .56) * size, Vector3(0, s * 90, 0))
			mask(0, 0, 0, 4.54, 4.57, 1.07, .82, SHADOW)
			ring(0, 0, .67, 2.11, .92, .81, GOLD, BR)
			box(0, 0, 1.22, 1.84, 1.84, 1.31, HONEY, BR, Vector3(0, 0, 45))
			box(0, 0, 1.97, 1.11, 1.11, .49, glint, LIT)
			pop()
	var nock := Vector3(0, 2.84, -2.41) * size
	joint(J.BALLISTA, nock)
	for s: int in [-1, 1]:
		strip([Vector3(0, 0.77, 8.73) * size, Vector3(s * 4.31, 1.02, 8.91) * size,
			Vector3(s * 7.61, 1.38, 7.15) * size, Vector3(s * 9.81, 1.57, 4.13) * size],
			size * 1.32, size * 1.48, WOOD, 0, 0.67)
		box(s * 4.31 * size, 1.31 * size, 8.63 * size, 1.58 * size, 2.04 * size, 2.25 * size, GOLD, BR)
		box(s * 9.69 * size, 1.5 * size, 4.21 * size, 1.59 * size, 1.69 * size, 1.94 * size,
			GOLD, BR, Vector3(0, -s * 33, 0))
		link(Vector3(s * 9.68, 2.19, 4.17) * size, Vector3(s * 7.51, 2.01, 7.19) * size,
			size * .64, size * .68, glint, Finish.CRYSTAL)
		link(Vector3(s * 9.81, 1.57, 4.13) * size, nock, .48 * size, .47 * size, IVORY)
		if rank >= 3:
			strip([Vector3(s * 4.12, 1.83, 8.6) * size, Vector3(s * 7.61, 2.92, 6.72) * size,
				Vector3(s * 9.57, 3.81, 2.08) * size], size, 1.14 * size, GOLD, BR, 0.64)
	joint(J.BARB)
	var reach := 17.48 * size
	var w := 1.45 if path == 2 else 0.98
	box(0, 2.84 * size, 6.28 * size, size * w, size * w, 20.81 * size, glint, LIT)
	box(0, 2.87 * size, 13.9 * size, size * 1.72 * w, size * 1.72 * w, 1.98 * size, GOLD, BR)
	for s: int in [-1, 1]:
		var hook := Vector3(s * 2.97 * w, 2.84, 14.37) * size
		link(Vector3(0, 2.84, 18.61) * size, hook, 1.17 * size * w, size * w, glint, LIT)
		link(hook, Vector3(s * 2.44 * w, 2.84, 16.67) * size, 1.23 * size, 1.34 * size, GOLD, BR)
		box(s * 1.21 * size, 2.84 * size, -1.81 * size, 1.12 * size, 1.36 * size, 4.41 * size,
			glint, Finish.CRYSTAL, Vector3(0, -s * 31, 0))
		if path == 2:
			link(Vector3(0, 2.84, 18.61) * size, Vector3(0, 2.84 + s * 2.39, 14.1) * size, 1.5, 1.36, BEACON, LIT)
	box(0, 2.84 * size, reach + .77 * size, 1.47 * size * w, 1.46 * size * w, 3.21 * size, FROST, CORE)
	tip(Vector3(0, 2.84, 19.91) * size)
	pop()

func _vent_crab() -> void:
	var shell := Color("e1362f") if path == 0 else Color("a21f33") if path == 1 else Color("3f3f75")
	var crust := Color("ff643c") if path == 0 else ORANGE if path == 1 else Color("7562b8")
	var lava := FIRE if path == 0 else YELLOW if path == 1 else Color("bd67fd")
	var ore := ABYSS if path != 2 else Color("291f4c")
	var ridge := GOLD if path != 2 else Color("aa97da")
	_islet(false, false)
	joint(J.BASE)
	slab(0, 7.52, 0, 20.91, 2.54, 20.92, 4.01, ore)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 30 * i, 0))
		var h := 3.96 + 0.47 * (i % 3)
		box(0, h * 0.5 + 5.83, 10.63, 5.01, h, 4.68, BLUE_STEEL)
		box(0, h + 5.61, 10.68, 4.91, 0.66, 3.26, lava, LIT)
		box(0, h + 5.97, 9.22, 4.77, 1.43, 2.41, ore)
		pop()
	joint(J.FEET)
	for s: int in [-1, 1]:
		for i in 3:
			var p := Vector3(s * 6.79, 17.91, 4.27 - i * 4.89)
			var q := Vector3(s * (11.76 + 2.46 * (i % 2)), 16.36 - i * 0.63, 6.71 - i * 6.91)
			var r := Vector3(s * (10.46 + 2.03 * (i % 2)), 10.17, 7.32 - i * 7.64)
			box(q.x, q.y+.91, q.z, 5.31, 3.71, 5.11, ore, FE, Vector3(0,0,-s*14))
			box(q.x, q.y+2.71, q.z, 3.14, 1.11, 3.11, shell, Finish.ARMOUR)
			box(q.x+s*2.61, q.y+.47, q.z, 1.14, 1.71, 1.71, lava, LIT)
			if rank>=2:
				link(q+Vector3(s*1.71,.31,0),r+Vector3(s*2.41,.31,0),1.47,1.34,shell)
			link(p, q, 3.67, 4.34, shell)
			link(q, r, 2.26, 2.66, WINE)
			box(q.x, q.y, q.z, 3.41, 4.18, 3.89, crust, 0, Vector3(0, 0, s * 13))
			box(r.x, r.y, r.z, 2.61, 2.23, 2.97, ridge, BR)
	joint(J.BODY)
	slab(0, 18.79, 0, 21.27, 9.66, 17.21, 4.08, shell)
	slab(0, 22.69, -0.43, 20.39, 5.24, 16.91, 4.02, crust)
	slab(0, 16.87, 1.41, 18.62, 5.23, 16.47, 3.91, BONE)
	mask(0, 20.47, 8.39, 13.29, 5.11, 4.01, 1.14, shell)
	mask(0, 19.47, 10.26, 9.98, 3.71, 2.49, 1.06, ore)
	for i in 4:
		box((i - 1.5) * 1.76, 19.46, 11.59, 0.92, 2.43, 0.73, lava, LIT)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 4.36, 24.81, 7.68, 2.23, 7.06, 2.27, WINE, 0, Vector3(0, 0, -s * 14))
		mask(s * 4.86, 27.61, 7.98, 5.08, 5.66, 4.86, 1.04, crust)
		mask(s * 4.86, 27.61, 9.79, 4.21, 4.53, 1.94, 0.87, ABYSS)
		box(s * 4.91, 30.02, 9.42, 5.06, 1.19, 2.19, shell, 0, Vector3(0, 0, s * 14))
		joint(J.BLINK, Vector3(s * 4.86, 27.54, 10.78))
		box(s * 4.86, 27.54, 10.78, 2.19, 2.67, 0.86, lava, LIT)
		box(s * 4.51, 28.01, 11.21, 0.92, 0.93, 0.46, SNOW, CORE)
		joint(J.CLAW, Vector3(s * 8.41, 20.11, 1.63))
		strip([Vector3(s * 8.41, 20.11, 1.63), Vector3(s * 12.48, 21.03, 4.17),
			Vector3(s * 12.61, 20.23, 9.69)], 3.81, 3.73, WINE)
		push(Vector3(s * 11.93, 20.71, 10.21), Vector3(-15 - s * 4, s * 6, -s * 14))
		mask(0, 0, 0, 6.87, 7.64, 7.31, 1.49, shell)
		box(0, 0.29, -2.74, 7.13, 5.83, 2.17, ridge, BR)
		box(s * 2.36, 1.46, 2.33, 2.61, 4.58, 4.23, crust)
		box(0, -1.17, 5.96, 4.69, 3.62, 6.91, shell, 0, Vector3(9, 0, 0))
		box(0, -2.66, 9.84, 3.47, 1.86, 3.62, IVORY, 0, Vector3(-22, 0, 0))
		box(0, -1.98, 11.43, 2.19, 1.42, 1.46, SNOW, 0, Vector3(-31, 0, 0))
		box(s * 3.4, .16, -.43, 1.04, 3.43, 3.53, ridge, BR, Vector3(45, 0, 0))
		box(s * 4.04, .16, -.43, .57, 1.81, 1.84, ore, FE, Vector3(45, 0, 0))
		joint(J.NIPPER, Vector3(0, 1.37, 1.61))
		mask(0, 3.52, 3.93, 5.37, 4.09, 7.04, 0.96, crust)
		box(0, 4.43, 7.68, 4.37, 3.41, 3.16, shell, 0, Vector3(16, 0, 0))
		box(0, 3.88, 10.01, 3.24, 2.11, 3.24, IVORY, 0, Vector3(24, 0, 0))
		box(0, 3.17, 11.67, 1.92, 1.37, 1.44, SNOW, 0, Vector3(29, 0, 0))
		if rank >= 2:
			box(0, 5.21, 3.81, 4.18, 1.84, 4.62, ridge, BR)
			box(0, 6.31, 3.88, 2.86, 1.32, 2.64, lava, LIT, Vector3(0, 45, 0))
		pop()
	# Obsidian caldera doubles as a recoiling mortar.
	joint(J.BODY)
	slab(0, 26.29, -1.87, 17.14, 6.38, 15.38, 3.42, ore)
	_hawser(Vector3(4.27, 17.47, -9.84), 162, ridge)
	push(Vector3(-3.28, 19.03, -9.11), Vector3(5, 192, 0))
	mask(0, 0, 0, 8.11, 9.51, 2.14, 1.12, ore, FE)
	box(0, 0, 1.19, 6.8, 7.56, .79, shell)
	for s in [-1, 1]:
		box(s * 3.49, .23, 1.23, 1.12, 8.94, 1.56, ridge, BR)
		box(0, s * 3.94, 1.24, 6.78, .73, 1.14, ridge, BR)
	motif(["#...#", ".###.", "##.##", ".###.", "#.#.#"], Vector3(0, 0, 1.74), .99, .54, ridge, BR)
	pop()
	for s in [-1, 1]:
		strip([Vector3(s * 9.21, 20.56, -4.19), Vector3(s * 7.87, 25.13, -9.24),
			Vector3(s * 5.23, 29.61, -9.11)], 1.26, 1.46, ridge, BR)
		box(s * 7.87, 25.13, -9.24, 2.43, 2.49, 2.47, ridge, BR)
		box(s * 7.87, 25.13, -10.54, 1.06, 1.07, .64, ore, FE)
	for i in 12:
		push(Vector3(0, 0, -1.89), Vector3(0, 30 * i, 0))
		var h := 29.16 + 1.27 * (i % 3)
		box(0, h - 2.61, 7.34, 4.13, 8.47, 3.87, GUN if i % 2 else ore, FE, Vector3(-14, 0, 0))
		box(0, h - 0.07, 8.87, 0.86, 5.66, 0.96, lava, LIT, Vector3(-14, 0, 0))
		box(0, h + 1.31, 7.08, 3.44, 0.93, 2.78, crust)
		pop()
	joint(J.CANNON, Vector3(0, 29.54, -2.67))
	push(Vector3(0, 29.54, -2.67), Vector3(-56, 0, 0))
	var length := 11.06 + rank * 1.81
	var radius := 5.67 + (1.38 if path == 2 else 0.00)
	mask(0, 0, length * 0.32, radius * 1.98, radius * 1.98, length * 0.92, radius * 0.42, ore, FE)
	ring(0, 0, 3.64, radius + 0.32, 1.84, 2.43, COPPER, BR)
	ring(0, 0, length - 1.92, radius, 1.86, 5.21, GUN, FE)
	ring(0, 0, length - 3.24, radius + 0.77, 0.81, 1.54, lava, LIT)
	ring(0, 0, length + 0.26, radius + 0.07, 2.19, 1.72, ridge, BR)
	ring(0, 0, length - 0.21, radius - 1.66, 1.39, 1.81, ore, FE)
	ring(0, 0, length - 0.54, radius - 2.69, 0.77, 1.38, lava, LIT)
	mask(0, 0, length - 2.11, radius * 1.31, radius * 1.31, .67, 1.37, lava, Finish.VITREOUS)
	mask(0, 0, length - 1.66, radius * .67, radius * .67, .81, .69, LEMON, CORE)
	# A live fuse follows the barrel through the entire recoil stroke.
	var wick := Vector3(-3.34, radius + .14, length - 5.51)
	var ember := wick + Vector3(-1.44, 6.39, 3.86)
	box(wick.x, wick.y, wick.z, 2.58, 2.69, 2.84, ridge, BR, Vector3(0, 0, 26))
	cable([wick, wick + Vector3(-.93, 2.58, .43), wick + Vector3(-1.67, 4.83, 1.76), ember], .64, BONE, ROPE)
	for i in 3:
		box(ember.x, ember.y, ember.z, 1.04, 4.37, 1.06, lava, LIT, Vector3(37 * i, 0, 60 * i))
	box(ember.x, ember.y, ember.z, 2.27, 2.38, 2.21, LEMON, CORE, Vector3(0, 0, 45))
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, 45 + i * 90))
		box(0, radius - .78, length + 1.31, 2.81, 2.71, 2.46, ore, FE, Vector3(-21, 0, 0))
		box(0, radius - 1.11, length + 2.66, 1.37, 1.97, .91, lava, LIT, Vector3(-21, 0, 0))
		pop()
	tip(Vector3(0, 0, length + 1.63))
	if rank >= 3:
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, i * 45))
			box(0, radius + 1.38, length - 2.49, 2.36, 2.23, 8.76, shell)
			box(0, radius + 2.44, length - 1.87, 1.26, 0.78, 4.62, lava, LIT)
			box(0, radius + 1.63, length + 2.61, 1.43, 1.98, 2.47, ridge, BR)
			pop()
	pop()
	if rank >= 2:
		for s: int in [-1, 1]:
			push(Vector3(s * 8.21, 24.73, -5.51), Vector3(0, 0, -s * 21))
			joint(J.VENT)
			var h := 10.73 + rank * 1.41
			slab(0, h * 0.54, 0, 5.57, h, 5.51, 1.23, ore)
			for k in 3:
				slab(0, h - 3.73 * k, 0, 6.43, 1.71, 6.43, 1.53, ridge if k % 2 == 0 else shell, BR)
			joint(J.BOIL, Vector3(0, h, 0))
			_spire(0, h, 0, 3.24, 7.92 if path == 1 else 4.84, lava)
			pop()
	if path == 1:
		for i in 7:
			push(Vector3.ZERO, Vector3(0, i * 360.0 / 7.0, 0))
			joint(J.BOIL, Vector3(0, 41.63, 11.31))
			var h := 43.08 + 2.83 * (i % 3)
			box(0, h, 11.31, 3.06, 3.11, 3.02, shell, 0, Vector3(0, 25, 45))
			box(0, h + 0.71, 11.51, 2.77, 3.31, 2.79, lava, LIT, Vector3(0, 45, 0))
			box(0, h + 3.81, 11.53, 1.27, 2.93, 1.26, LEMON, LIT)
			pop()
	elif path == 2:
		joint(J.COUNTER)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, i * 45, 0))
			box(0, 31.83, 14.53, 5.67, 7.91, 3.32, ore, FE)
			box(0, 31.83, 16.31, 3.76, 3.76, 1.21, ridge, BR, Vector3(0, 0, 45))
			box(0, 31.83, 17.01, 2.36, 2.36, 1.04, lava, LIT, Vector3(0, 0, 45))
			pop()

func _ray() -> void:
	var cloak := INDIGO if path == 0 else Color("285aa3") if path == 1 else Color("322452")
	var tips := BLUEBELL if path == 0 else SURF if path == 1 else Color("9d53d9")
	var flash := WAVE if path == 0 else SEAFOAM if path == 1 else Color("ffe96a")
	var vein := Color("725ad6") if path == 0 else SEA if path == 1 else Color("7238b5")
	var enamel := HONEY if path != 1 else ICE
	_islet(false)
	_breaker(Vector3(7.37, 7.1, -4.26), -37, .88)
	_breaker(Vector3(-7.74, 7.1, -2.44), 166, .77)
	_breaker(Vector3(1.78, 6.73, 8.04), 15, .49)
	# Twisted ribbons of scud around the dark eye, traced by two continuous white caps.
	joint(J.ORBIT)
	for i in 5:
		for k in 9:
			push(Vector3(0, 7.8 + k * 2.33, 0), Vector3(0, i * 72 + k * 20, 0))
			var d := 5.18 - sin(k * .42) * 2.39
			var shade := DEEP.lerp(LIGHTSURF, .33 + k * .061 + (i % 2) * .093)
			box(0, 0, d, d * 1.53, 3.51, 3.44, shade, Finish.CRYSTAL, Vector3(0, 0, -28))
			box(d * .38, -.17, d + 1.28, 1.34, 3.66, 1.31, SURF, Finish.CRYSTAL, Vector3(0, 0, -31))
			pop()
	for i in 2:
		for k in 15:
			var y := 7.54 + k * 1.37
			var d := 7.57 - sin(k * .25) * 2.48
			push(Vector3(0, y, 0), Vector3(0, i * 180 + k * 29, 0))
			box(0, 0, d, .54 * d + .36, 1.29, 1.47, FROST if k % 4 == 0 else WAVE,
				Finish.CRYSTAL, Vector3(0, 0, 24))
			pop()
	joint(J.COUNTER)
	for i in 5:
		push(Vector3.ZERO, Vector3(0, 72 * i, 0))
		_spire(0, 17.62 + i % 2 * 3.21, 8.12, 1.66, 4.12, flash)
		pop()
	joint(J.MANTA)
	slab(0, 33.29, 0.76, 13.02, 6.24, 17.27, 3.43, cloak, Finish.PLUSH)
	slab(0, 31.36, 1.16, 12.57, 4.49, 17.33, 3.32, RIME, Finish.PLUSH)
	slab(0, 30.62, 2.66, 10.56, 3.28, 15.28, 2.87, SNOW, Finish.PLUSH)
	slab(0, 35.97, -0.21, 10.23, 3.49, 13.66, 2.71, vein, Finish.CRYSTAL)
	mask(0, 33.21, 7.23, 14.04, 6.77, 5.07, 1.43, cloak)
	mask(0, 32.09, 9.48, 9.46, 3.69, 3.72, 0.91, SNOW)
	mask(0, 32.17, 11.61, 5.42, 1.36, 0.66, 0.38, ABYSS)
	for i in 4:
		box(0, 37.52 - i * 0.46, 2.47 - i * 2.97, 2.11, 1.43, 2.21, flash, LIT, Vector3(0, 45, 0))
	for s: int in [-1, 1]:
		joint(J.MANTA)
		strip([Vector3(s * 4.93, 32.54, 8.26), Vector3(s * 5.87, 32.19, 12.07),
			Vector3(s * 5.31, 33.44, 14.56), Vector3(s * 3.72, 34.59, 15.39)], 2.14, 2.34, cloak, Finish.PLUSH, 0.47)
		box(s * 5.74, 32.41, 12.13, 2.09, 2.41, 1.53, GOLD, BR)
		box(s * 3.69, 34.53, 15.33, 1.37, 1.52, 1.49, flash, LIT)
		push(Vector3(s * 4.81, 35.23, 9.97), Vector3(0, s * 26, s * 6))
		joint(J.RAY_EYE)
		mask(0, 0, 0.46, 4.03, 3.72, 2.14, 0.76, ABYSS)
		box(0, 0, 1.56, 2.67, 2.27, 1.04, flash, LIT)
		box(-s * 0.47, 0.31, 2.14, 0.93, 0.93, 0.37, SNOW, CORE)
		pop()
		joint(J.RAY_FIN, Vector3(s * 4.31, 33.31, 1.51))
		for i in 7:
			var x := s * (5.41 + i * 2.18)
			var y := 33.47 + pow(i / 6.0, 2.0) * (6.23 + 0.66 * rank)
			var z := 0.84 - i * 1.01
			var run := 17.73 - i * 2.32
			var tilt := Vector3(0, s * 4, s * (i * 8))
			box(x, y - 0.59, z, 2.34, 2.36, run, RIME, Finish.PLUSH, tilt)
			box(x, y + 0.63, z, 2.39, 2.11, run, cloak if i % 2 else vein, Finish.PLUSH, tilt)
			box(x, y + 0.46, z + run * 0.48, 2.78, 2.43, 1.73, enamel, BR, tilt)
			box(x, y + 0.79, z - run * 0.48, 2.32, 1.97, 1.61, tips, Finish.CRYSTAL, tilt)
			box(x, y + 1.76, z + sin(i * 1.83) * 1.33, 1.52, 0.96, 1.67, flash, LIT, tilt)
			if i>=4:
				var vane := Vector3(x,y,z-1.71)
				strip([vane,vane+Vector3(s*2.71,.74,-3.71),vane+Vector3(s*(2.71+rank),2.41,-6.41)],
					2.14,1.81,cloak,Finish.PLUSH,.41)
				box(x+s*2.71,y+1.71,z-5.41,1.41,.84,1.11,enamel,BR,tilt)
			if rank >= 2 and i in [2, 4, 6]:
				strip([Vector3(x, y, z - run * 0.42), Vector3(x + s * 1.63, y + 3.17, z - run * 0.53 - 1.74),
					Vector3(x + s * 0.67, y + 6.31, z - run * 0.58 - 3.83)], 1.83, 2.39, enamel, BR, 0.38)
		if rank >= 3:
			push(Vector3(s * 11.61, 43.61, -3.87), Vector3(-16, s * 18, s * 21))
			ring(0, 0, 0, 4.11, 1.21, 1.69, GOLD, BR)
			ring(0, 0, 0, 3.17, 0.87, 1.73, flash, Finish.CRYSTAL)
			box(0, 0, 0, 3.87, 3.87, 3.21, flash, LIT, Vector3(0, 0, 45))
			box(0, 5.07, 0, 1.61, 4.71, 1.74, enamel, BR)
			box(0, 7.77, 0, 0.91, 2.11, 0.94, flash, LIT)
			pop()
	if rank >= 2:
		# Two humming tuning forks hang from the wing roots. Their internal
		# arc responds to charge separately from the gliding wing membranes.
		for s: int in [-1, 1]:
			push(Vector3(s * 11.61, 33.46, 0.87), Vector3(-11, s * 11, s * 13))
			joint(J.PENNANT)
			for j in [-1, 1]:
				box(j * 2.47, -5.41, 0, 1.44, 11.07, 2.16, enamel, BR)
				box(j * 2.47, -10.74, 0, 2.43, 2.54, 2.39, cloak)
				box(j * 2.47, -11.84, 0, 1.41, 1.74, 1.53, flash, LIT)
			mask(0, -1.11, 0, 7.43, 3.21, 3.71, 0.73, enamel, BR)
			joint(J.DISCHARGE)
			strip([Vector3(0, -2.11, 0), Vector3(-1.04, -5.61, 0.37),
				Vector3(1.03, -5.11, 0.47), Vector3(-1.04, -9.46, 0.71)],
				1.31, 1.33, flash, LIT, 0.49)
			pop()
	# The forked tail is itself the arrester. Both electrodes and the arc ride
	# one continuous undulating joint, so the bolt cannot drift off their tips.
	joint(J.RAY_TAIL, Vector3(0, 34.46, -6.27))
	for s in [-1, 1]:
		var knee := Vector3(s * 8.64, 38.88, -15.51)
		var terminal := Vector3(s * 6.64, 47.41, -9.81)
		strip([Vector3(s * 1.51, 34.46, -5.91), Vector3(s * 5.57, 33.91, -11.64),
			Vector3(s * 8.11, 35.18, -14.79), knee, Vector3(s * 9.47, 43.73, -14.37),
			Vector3(s * 8.61, 46.37, -12.03), terminal], 3.37, 3.17, cloak, Finish.PLUSH, .44)
		strip([Vector3(s * 2.11, 35.81, -6.17), Vector3(s * 5.71, 35.32, -11.71),
			Vector3(s * 8.19, 36.16, -14.74), knee + Vector3(0, 0, .97)],
			1.31, 1.13, vein, Finish.CRYSTAL, .68)
		box(knee.x, knee.y, knee.z, 2.92, 1.37, 2.94, GOLD, BR, Vector3(13, 0, -s * 14))
		push(terminal, Vector3(17, -s * 41, 0))
		box(0, 0, 0, 3.11, 3.12, 1.39, GOLD, BR, Vector3(0, 0, 45))
		box(0, 0, 1.84, 2.87, 2.87, 2.66, tips, Finish.CRYSTAL, Vector3(0, 0, 45))
		box(0, 0, 2.16, 1.89, 1.89, 3.21, flash, LIT, Vector3(0, 0, 45))
		if s == 1:
			box(0, 0, 2.43, 3.26, 3.27, 1.78, flash, LIT, Vector3(0, 0, 45))
			box(0, 0, 3.67, 2.34, 2.32, 1.5, ICE, LIT, Vector3(0, 0, 45))
			box(0, 0, 4.93, 1.16, 1.22, 2.11, ICE, CORE)
		pop()
	strip([Vector3(-5.21, 46.98, -7.41), Vector3(-3.24, 49.34, -7.28), Vector3(-2.12, 48.67, -7.34),
		Vector3(-.44, 50.56, -7.11), Vector3(1.37, 47.11, -7.26), Vector3(2.21, 47.89, -7.12),
		Vector3(4.13, 46.57, -7.18)], .55, .59, flash, LIT)
	joint(J.MANTA)
	push(Vector3(0, 37.54, 4.56), Vector3(90, 0, 0))
	ring(0, 0, 0, 4.53, 1.04, 2.21, GOLD, BR)
	ring(0, 0, -.86, 3.41, .82, 1.17, flash, LIT)
	pop()
	for s: int in [-1, 1]:
		strip([Vector3(s * 3.54, 35.49, 5.17), Vector3(s * 4.76, 38.89, 3.83),
			Vector3(s * 4.37, 41.47, 4.36), Vector3(s * 2.94, 44.36, 5.31)], 1.74, 1.91, GOLD, BR, 0.51)
		box(s * 2.93, 44.38, 5.34, 1.97, 1.87, 1.93, enamel, LIT)
		link(Vector3(s * 4.18, 41.37, 4.51), Vector3(s * 6.77, 45.81, 3.41), 1.64, 1.74, GOLD, BR)
		box(s * 6.83, 46.36, 3.47, 1.77, 2.71, 1.77, flash, Finish.CRYSTAL, Vector3(0, 0, -s * 31))
	var orb := Vector3(0, 43.07, 6.01)
	joint(J.JEWEL, orb)
	slab(0, 43.07, 6.01, 4.39, 4.69, 4.39, 0.91, flash, LIT)
	box(0, 43.07, 6.03, 2.59, 5.21, 2.61, ICE, CORE, Vector3(0, 0, 45))
	for s in [-1, 1]:
		box(0, 43.07 + s * 2.87, 6.01, 2.67, 1.27, 2.61, enamel, Finish.CRYSTAL)
		box(0, 43.07 + s * 3.97, 6.01, 1.31, 1.97, 1.31, flash, LIT)
	tip(orb)
	if path == 1:
		joint(J.ORBIT)
		for i in 6:
			push(Vector3.ZERO, Vector3(0, 60 * i, 0))
			var y := 44.91 + 1.37 * (i % 2)
			box(0, y, 11.43, 3.11, 3.12, 3.11, flash, LIT, Vector3(0, 0, 45))
			ring(0, y, 11.43, 2.81, 0.79, 0.94, GOLD, BR)
			pop()
	elif path == 2:
		joint(J.WHEEL, Vector3(0, 42.61, -5.61))
		ring(0, 42.61, -5.61, 10.12, 1.26, 1.78, GOLD, BR, 12)
		for i in 8:
			push(Vector3(0, 42.61, -5.61), Vector3(0, 0, i * 45))
			_spire(0, 10.17, 0, 2.47, 6.29, flash)
			pop()

func _coral() -> void:
	var skin := Color("ffd2a9")
	var hair := Color("0f9a88") if path == 0 else Color("23624b") if path == 1 else Color("b34265")
	var shade := Color("126378") if path == 0 else Color("153e3f") if path == 1 else Color("692259")
	var shell := CORAL if path == 0 else Color("83e36b") if path == 1 else GOLD
	var flame := SEAFOAM if path == 0 else LIME if path == 1 else HONEY
	var pearl := SNOW if path != 1 else Color("ffe1ee")
	_islet(false, false)
	_conch(SEA)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i + 22, 0))
		joint(J.HAIR, Vector3(0, 8.11, 10.12))
		_branch(Vector3(0, 7.16, 10.14), CORAL if i % 2 else VELVET, 0.49 + (i % 3) * 0.12)
		pop()
	# A curved fish tail wraps back around the pearl throne.
	joint(J.BODY)
	slab(0, 19.58, -0.93, 10.61, 6.72, 11.89, 2.71, shade, Finish.CRYSTAL)
	slab(0, 21.21, -0.51, 11.09, 4.29, 10.57, 2.17, hair, Finish.CRYSTAL)
	slab(0, 23.49, -0.51, 10.47, 3.19, 9.34, 2.08, SURF if path == 0 else hair, Finish.CRYSTAL)
	for y in 3:
		for i in 3:
			var x := 2.67 * (i - 1) + (0.97 if y == 1 else 0.0)
			var z := 5.38 - absf(x) * 0.31
			box(x, 18.17 + 1.73 * y, z, 1.97, 1.97, 0.76, hair if y != 1 else flame,
				Finish.CRYSTAL, Vector3(0, x * 6.2, 45))
	strip([Vector3(0, 18.49, -2.34), Vector3(-3.77, 18.51, -6.78), Vector3(-7.43, 19.79, -8.11),
		Vector3(-10.31, 22.59, -6.67)], 5.79, 5.23, hair, Finish.CRYSTAL, 0.53)
	joint(J.FIN, Vector3(-9.61, 21.79, -6.91))
	for s in [-1, 1]:
		strip([Vector3(-9.61, 21.79, -6.91), Vector3(-11.24 + 1.73 * s, 24.93, -6.89),
			Vector3(-12.47 + 3.37 * s, 27.91, -6.11)], 3.66, 3.37, shell, Finish.CRYSTAL, 0.58)
		box(-12.47 + 2.23 * s, 25.93, -6.39, 2.36, 4.66, 2.19, CORAL,
			Finish.CRYSTAL, Vector3(0, 0, -s * 26))
	joint(J.BODY)
	slab(0, 27.41, 0.11, 9.93, 7.41, 7.36, 1.49, pearl)
	slab(0, 25.01, 0, 11.54, 1.79, 8.81, 2.21, GOLD, BR)
	slab(0, 24.39, 0, 11.94, 1.21, 9.07, 2.27, shell)
	slab(0, 31.09, 0, 11.21, 1.71, 8.98, 2.28, shell)
	# The scalloped mantle stays open at the sweep of the tail.
	for i in range(-4, 6):
		push(Vector3.ZERO, Vector3(0, i * 31 + 7, 0))
		box(0, 21.39, 5.88, 3.52, 7.01, 1.59, hair if i % 2 else shade,
			Finish.CRYSTAL, Vector3(-22, 0, 0))
		box(0, 18.34, 7.19, 3.57, .83, 1.61, GOLD, BR, Vector3(-22, 0, 0))
		box(0, 22.53, 6.51, 3.66, 4.23, 1.38, hair.lightened(.11), Finish.CRYSTAL, Vector3(-36, 0, 0))
		box(0, 20.83, 7.74, 3.69, .73, 1.4, pearl, Finish.PORCELAIN, Vector3(-36, 0, 0))
		pop()
	box(0, 28.87, 3.89, 3.24, 3.14, 1.52, GOLD, BR, Vector3(0, 0, 45))
	box(0, 28.87, 4.91, 2.04, 2.06, 1.11, flame, LIT, Vector3(0, 0, 45))
	slab(0, 37.01, -0.26, 14.02, 11.61, 12.86, 2.56, skin, Finish.PLUSH)
	slab(0, 36.03, 1.22, 13.54, 7.78, 11.91, 2.61, skin, Finish.PLUSH)
	slab(0, 39.51, -2.17, 15.96, 9.83, 11.91, 3.06, shade, Finish.PLUSH)
	slab(0, 42.69, 0, 16.37, 6.41, 14.63, 3.83, hair, Finish.PLUSH)
	slab(0, 45.03, 0, 13.96, 3.44, 11.61, 2.71, hair, Finish.PLUSH)
	slab(0, 46.81, -0.47, 10.71, 1.71, 8.89, 2.71, hair.lightened(0.08), Finish.PLUSH)
	for i in 6:
		var x := (i - 2.5) * 1.89
		var z := 1.09 - sin(i * 0.78) * 0.98
		var y := 47.78 - absf(x) * 0.19
		box(x, y, z, 1.87, 1.13, 6.74, hair if i % 2 == 0 else hair.lightened(0.11),
			Finish.PLUSH, Vector3(7, 14, 0))
		box(x * 0.93, y - 1.73, z - 5.16, 1.84, 3.96, 4.27, hair, Finish.PLUSH, Vector3(-24, 0, 0))
		box(x * 1.09, y - 6.47, z - 8.34, 1.88, 6.43, 2.74, hair if i % 2 else shade,
			Finish.PLUSH, Vector3(11, 0, 0))
	for i in 5:
		var x := (i - 2) * 2.23
		var origin := Vector3(x, 40.33, -7.14)
		joint(J.HAIR, origin)
		strip([origin, Vector3(x * 1.04, 35.56, -7.41), Vector3(x * 1.09, 31.14, -7.71),
			Vector3(x * 1.21, 26.36 + absf(x) * .26, -6.57), Vector3(x * 1.34, 25.21 + absf(x) * .24, -4.13)],
			2.79, 2.83, hair if i % 2 else shade, Finish.PLUSH, .77)
	joint(J.BODY)
	for i in 7:
		var x := (i - 3.0) * 1.46
		var y := 46.96 + (3.0 - absf(i - 3.0)) * 0.72
		box(x, y, 5.76, 1.78, 2.93 + (3.0 - absf(i - 3.0)) * 1.21, 1.69,
			Color("ffc3c7") if i % 2 == 0 else pearl, Finish.CRYSTAL, Vector3(0, 0, (3 - i) * 11))
		box(x, y + 1.54 + (3.0 - absf(i - 3.0)) * 0.6, 5.76, 1.29, 1.14, 1.36, GOLD, BR)
	for i in 5:
		var h := 2.93 + (i % 2) * 1.24
		box((i - 2) * 2.56, 41.79 - h * 0.42, 6.18 - absf(i - 2) * 0.37, 2.76, h, 3.31, hair, Finish.PLUSH, Vector3(0, 0, 14))
	for s: int in [-1,1]:
		for j in range(2+mini(rank,3)):
			var p := Vector3(s*(6.71+j*.41),42.41-j*2.41,3.11)
			var q := p+Vector3(s*2.11,-2.41,-1.21)
			link(p,q,2.41,2.11,hair.lightened(.07*j),Finish.PLUSH)
			box(q.x,q.y,q.z+1.11,1.77,1.71,1.61,pearl,Finish.PORCELAIN,Vector3(0,0,45))
	# A ridged nautilus comb and pearl festoons visible from the player's rear camera.
	push(Vector3(0, 42.27, -9.31), Vector3(0, 180, 0))
	mask(0, 0, 0, 7.97, 7.71, 2.57, 1.91, GOLD, BR)
	for i in 11:
		push(Vector3.ZERO, Vector3(0, 0, i * 45))
		var r := 3.52 - i * .29
		box(0, r, 1.37 + i * .14, 1.43 + .54 * r, 1.84, 2.57, pearl if i % 2 else BONE, Finish.PORCELAIN)
		pop()
	box(0, 0, 3.31, 1.84, 1.84, 1.16, pearl, Finish.CRYSTAL, Vector3(0, 0, 45))
	pop()
	joint(J.SASH, Vector3(0, 39.23, -9.17))
	strip([Vector3(0, 39.23, -9.17), Vector3(.41, 33.41, -9.84), Vector3(-.77, 29.81, -10.68),
		Vector3(-2.09, 27.51, -10.17)], 1.52, 1.61, pearl, Finish.PLUSH, .66)
	for s: int in [-1, 1]:
		joint(J.HAIR, Vector3(s * 6.11, 39.23, -8.57))
		for i in 7:
			var x := .51 + 1.04 * i
			box(x * s, 34.54 + .116 * x * x, -10.22 + x * .082, 1.33, 1.31, 1.29,
				pearl if i % 3 else HONEY, Finish.CRYSTAL, Vector3(i * 11, 0, 45))
		joint(J.BODY)
		box(s * 5.43, 44.37, 5.57, 3.76, 1.09, 1.34, GOLD, BR, Vector3(0, s * 26, s * 4))
		box(s * 4.66, 44.31, 6.28, 1.46, 1.39, 1.44, pearl, Finish.CRYSTAL)
		box(s * 4.36, 34.78, 6.44, 2.01, 0.91, 0.93, Color("f08a78"), Finish.PLUSH)
		push(Vector3(s * 7.36, 36.21, -0.64), Vector3(0, -s * 19, -s * 21))
		for i in 3:
			box(s * (0.83 + i), 0, -i * 0.39, 1.31, 5.16 - 1.31 * i, 1.77, shell)
		pop()
		joint(J.BLINK, Vector3(s * 2.87, 36.66, 7.11))
		box(s * 2.87, 36.66, 7.11, 1.94, 2.81, 0.78, ABYSS, Finish.EYE)
		box(s * 2.89, 36.01, 7.44, 1.36, 0.86, 0.48, hair, Finish.CRYSTAL)
		box(s * 2.55, 37.24, 7.62, 0.73, 0.81, 0.39, SNOW, LIT)
		joint(J.HAIR, Vector3(s * 5.01, 41.11, 4.07))
		strip([Vector3(s * 4.47, 42.87, 3.76), Vector3(s * 6.77, 40.26, 4.83),
			Vector3(s * 6.81, 35.61, 4.34), Vector3(s * 7.89, 32.01, 3.13), Vector3(s * 8.67, 31.13, 0.69)],
			3.17, 3.26, hair, Finish.PLUSH, 0.58)
		box(s * 7.11, 34.11, 4.41, 3.24, 1.31, 3.18, GOLD, BR)
		box(s * 7.13, 33.36, 5.41, 1.67, 1.82, 1.71, pearl)
		joint(J.HAIR, Vector3(s * 5.21, 43.31, -2.81))
		strip([Vector3(s * 5.21, 43.31, -2.81), Vector3(s * 6.04, 39.32, -5.61),
			Vector3(s * 7.32, 32.78, -7.39), Vector3(s * 7.57, 28.44, -5.77),
			Vector3(s * 6.36, 27.56, -3.67)], 4.47, 4.58, hair, Finish.PLUSH, 0.44)
		joint(J.BODY)
		strip([Vector3(s * 4.01, 29.51, 1.13), Vector3(s * 6.91, 27.61, 1.79),
			Vector3(s * 8.21, 29.14, 5.16)], 2.62, 2.77, pearl, 0, 0.87)
		box(s * 8.43, 29.27, 5.67, 2.54, 2.67, 2.71, skin)
		box(s * 7.87, 28.83, 4.14, 2.89, 3.07, 1.17, GOLD, BR, Vector3(-26, 0, 0))
		box(s * 7.01, 26.39, 2.29, 3.03, 5.97, 3.84, hair, Finish.PLUSH, Vector3(14, 0, s * 12))
		box(s * 7.76, 24.11, 1.91, 3.26, 1.12, 3.99, GOLD, BR, Vector3(14, 0, s * 12))
		_branch(Vector3(s * 4.89, 43.96, -1.13), shell, 0.81, s)
	box(0, 34.61, 7.31, 1.41, 0.37, 0.43, WINE)
	box(-0.83, 34.89, 7.31, 0.41, 0.42, 0.46, WINE)
	box(0.83, 34.89, 7.31, 0.41, 0.42, 0.46, WINE)
	slab(0, 44.69, 0, 16.68, 1.31, 14.28, 3.31, GOLD, BR)
	box(0, 45.02, 6.61, 4.43, 4.44, 1.93, GOLD, BR, Vector3(0, 0, 45))
	box(0, 45.02, 7.61, 2.63, 2.61, 1.26, flame, LIT, Vector3(0, 0, 45))
	joint(J.STAFF, Vector3(9.17, 28.96, 6.37))
	box(9.44, 29.87, 6.32, 1.84, 22.81, 1.81, GOLD, BR)
	box(9.44, 20.04, 6.32, 2.31, 2.03, 2.38, shell)
	for y in [24.31, 32.57, 36.39]:
		slab(9.44, y, 6.32, 2.94, 1.09, 2.89, .47, HONEY, BR)
	mask(9.44, 41.71, 6.38, 5.02, 5.04, 4.89, 1.13, pearl, Finish.PORCELAIN)
	mask(9.44, 41.71, 6.38, 4.31, 4.42, 5.14, .94, flame, LIT)
	box(8.67, 42.33, 8.99, 1.63, 1.63, 0.68, SNOW, CORE)
	for s in [-1, 1]:
		strip([Vector3(9.44, 36.41, 6.32), Vector3(9.44 + 4.21 * s, 38.67, 6.32),
			Vector3(9.44 + 5.44 * s, 41.31, 6.32), Vector3(9.44 + 5.36 * s, 44.61, 6.32)],
			1.87, 1.76, GOLD, BR, .57)
		strip([Vector3(9.44, 37.09, 7.06), Vector3(9.44 + 4.11 * s, 39.04, 7.06),
			Vector3(9.44 + 5.14 * s, 42.48, 7.06)], .96, .91, pearl, Finish.PORCELAIN, .72)
		box(9.44 + 5.36 * s, 44.74, 6.32, 1.63, 1.67, 1.71, pearl, LIT, Vector3(0, 0, 45))
	box(9.44, 46.41, 6.32, 2.71, 2.76, 2.47, GOLD, BR, Vector3(0, 0, 45))
	box(9.44, 46.91, 7.44, 1.93, 1.87, 1.31, flame, LIT, Vector3(0, 0, 45))
	tip(Vector3(9.44, 41.71, 9.26))
	joint(J.FLOAT, Vector3(-8.61, 33.06, 6.21))
	mask(-8.61, 33.06, 6.21, 3.81, 4.06, 3.63, 0.91, pearl, Finish.CRYSTAL)
	box(-8.66, 33.06, 8.01, 2.81, 2.67, 0.73, flame, LIT, Vector3(0, 0, 45))
	for s in [-1, 1]:
		box(-8.66 + s * 0.87, 33.06, 8.47, 0.46, 0.93, 0.36, ABYSS)
	if rank >= 2:
		joint(J.BODY)
		for s: int in [-1, 1]:
			push(Vector3(s * 6.97, 28.31, -6.39), Vector3(-16, 0, -s * 23))
			joint(J.MIRROR_WING)
			for i in 4:
				box(s * (i * 1.96 + 0.82), 6.61 - i * 0.78, -0.24 * i, 2.01, 18.17 - 1.81 * i, 2.09, flame, Finish.CRYSTAL)
				box(s * (i * 1.96 + 0.82), 16.11 - i * 1.66, -0.24 * i, 2.11, 2.67, 2.14, shell, BR)
			_branch(Vector3(1.71 * s, 9.21, -1.47), shell, 1.03, s)
			pop()
	if rank >= 3:
		joint(J.BODY)
		for s: int in [-1, 1]:
			push(Vector3(s * 4.47, 44.14, 0.51), Vector3(-9, s * 11, -s * 21))
			_branch(Vector3.ZERO, GOLD, 0.96, s)
			_spire(s * 0.47, 3.91, 0.39, 2.71, 7.41, flame)
			pop()
		for i in 3:
			joint(J.CHARM)
			push(Vector3.ZERO, Vector3(0, i * 120, 0))
			var y := 24.54 + i * 1.33
			mask(0, y, 14.07, 6.27, 4.07, 3.17, 1.04, shell)
			box(2.06, y + 0.36, 15.61, 0.97, 0.97, 0.79, ABYSS)
			box(-4.09, y, 14.07, 2.61, 3.63, 1.19, GOLD, BR, Vector3(0, 0, 45))
			box(-0.69, y, 15.63, 1.19, 2.91, 0.66, SNOW)
			box(-1.34, y + 2.04, 14.07, 2.44, 1.49, 1.29, GOLD, BR, Vector3(0, 0, -21))
			pop()
	if path == 1:
		joint(J.COUNTER)
		for i in 6:
			push(Vector3.ZERO, Vector3(0, i * 60, 0))
			strip([Vector3(0, 8.21, 11.4), Vector3(3.21, 14.13, 13.91), Vector3(2.39, 20.67, 15.61),
				Vector3(-1.21, 25.64, 14.91), Vector3(-3.64, 27.51, 13.77)], 2.06, 2.43, hair, 0, 0.43)
			box(-3.64, 27.51, 13.77, 1.96, 2.14, 1.89, flame, LIT)
			pop()
	elif path == 2:
		joint(J.WHEEL, Vector3(0, 39.63, -8.37))
		ring(0, 39.63, -8.37, 16.61, 1.31, 1.82, GOLD, BR, 16)
		for i in 8:
			push(Vector3(0, 39.63, -8.37), Vector3(0, 0, i * 45))
			mask(0, 16.63, 0, 4.71, 4.69, 2.61, 1.17, GOLD, BR)
			box(0, 16.63, 1.46, 2.31, 2.31, 0.91, HONEY, LIT, Vector3(0, 0, 45))
			pop()

func _branch(at: Vector3, color: Color, size: float, side: int = 1) -> void:
	push(at, Vector3(0, 0, -side * 16))
	var line: Array[Vector3] = [Vector3.ZERO, Vector3(0, 3.61 * size, 0), Vector3(side * size * 2.17, 5.41 * size, 0),
		Vector3(side * size * 2.17, 10.67 * size, 0)]
	strip(line, 2.03 * size, 2.11 * size, color, 0, 0.66)
	for s: int in [-1, 1]:
		var p := line[2] + Vector3(0, s * 0.71 * size, 0)
		var q := p + Vector3(3.17 * s, 4.64 + s * 1.11, 0.34) * size
		strip([p, p + Vector3(s * 3.17, 1.39, 0) * size, q], 1.48 * size, 1.52 * size, color, 0, 0.69)
		box(q.x, q.y, q.z, 1.37 * size, 1.43 * size, 1.37 * size, color.lightened(0.23))
	pop()
