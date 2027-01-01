extends "res://units/foe_rig.gd"
## A mix of villains escaped from the observatory, the printing press and the patisserie.
const DOUGH := Color("dd792d")
const BISCUIT := Color("f3ab52")
const WAFER := Color("ffd37b")
const CREMA := Color("fff0ca")
const MILK := Color("fff8e9")
const CUSTARD := Color("ffb82e")
const BUTTER := Color("ffda4c")
const CHOCOLATE := Color("52232a")
const COCOA := Color("803725")
const FONDANT := Color("a5482c")
const MAPLE := Color("ab3804")
const CARAMEL := Color("7c2105")
const CANDY := Color("df4803")
const ORANGE := Color("ff7908")
const RIND := Color("ffbb1b")
const RASPBERRY := Color("ce2048")
const JAM := Color("a40637")
const CHERRY := Color("ef1536")
const BERRY := Color("3d2566")
const PLUM := Color("663486")
const MINT := Color("5caa27")
const LEAF := Color("9ed236")
const INK_BLUE := Color("171543")
const INDIGO := Color("292373")
const IRIS := Color("5441a8")
const LILAC := Color("b775eb")
const GRAPE := Color("8c4db4")
const PANSY := Color("be95ff")
const PLATE_BLUE := Color("104f9f")
const SEA := Color("11b6c0")
const GLINT := Color("ffe080")
const SIRUP := Finish.TOFFEE
const SWEET := Finish.JELLY
const PORC := Finish.PORCELAIN
const COSMIC := Finish.NEBULA
const GEM := Finish.CRYSTAL
const YARN := Finish.PLUSH
const STAR := ["..#..", "..#..", "#####", "..#..", "..#.."]
const DAISY := [".##..##.", "#..##..#", "#..##..#", ".##..##.", "#..##..#", "#..##..#", ".##..##."]

func make(kind: String) -> void:
	match kind:
		"mite": _inkling()
		"dash": _beetle()
		"shell": _waffle()
		"wisp": _squid()
		"bloom": _gummy()
		"ward": _knight()
		"boss": _king()

func _king() -> void:
	joint(J.CUSTARD)
	slab(0, 16.41, -1.21, 34.57, 13.74, 34.83, 8.74, BISCUIT)
	slab(0, 10.63, -1.04, 29.89, 9.76, 29.84, 7.76, DOUGH)
	slab(0, 7.11, -0.97, 23.63, 6.37, 23.76, 5.72, BISCUIT)
	slab(0, 5.04, -0.73, 16.93, 4.61, 16.34, 4.61, DOUGH)
	slab(0, 23.94, -0.88, 38.51, 15.47, 38.78, 9.24, CUSTARD)
	slab(0, 35.19, -0.77, 33.43, 10.46, 33.14, 9.18, CUSTARD)
	slab(0, 40.24, -0.71, 33.14, 4.11, 33.62, 8.11, CARAMEL, SIRUP)
	# Tapered fluted sides and a piped buttercream border.
	for i in 32:
		push(Vector3(0, 0, -0.81), Vector3(0, i * 11.25, 0))
		var tone := CUSTARD.lightened(0.026 * (i * 11 % 5))
		box(0, 7.61, 15.66, 3.66, 4.36, 6.17, DOUGH if i % 3 else BISCUIT, 0, Vector3(29, 0, 0))
		box(0, 5.34, 11.74, 3.21, 3.79, 6.37, BISCUIT if i % 2 else DOUGH, 0, Vector3(23, 0, 0))
		box(0, 14.53, 20.49, 4.39, 9.17, 5.38, BISCUIT if i % 3 else DOUGH, 0, Vector3(33, 0, 0))
		box(0, 18.51, 22.81, 4.84, 4.77, 4.63, DOUGH.lightened(0.063 * (i % 4)))
		box(0, 21.49, 23.87, 4.94, 4.11, 3.76, tone)
		box(0, 24.13, 23.74, 4.92, 1.91, 4.03, BUTTER)
		box(0, 26.26, 23.25, 4.83, 3.21, 3.73, tone)
		box(0, 31.61, 21.54, 4.68, 9.43, 3.77, tone, PORC, Vector3(-19, 0, 0))
		box(0, 36.61, 19.78, 4.19, 3.44, 3.48, CUSTARD)
		box(0, 38.46, 19.57, 4.37, 3.61, 4.43, MAPLE if i % 3 else CARAMEL, SIRUP)
		box(0, 40.13, 18.47, 4.29, 3.81, 4.31, CARAMEL, SIRUP)
		box(0, 41.29, 16.48, 3.79, 2.43, 3.79, CARAMEL, SIRUP)
		var h := 2.51 + 2.46 * (i % 5) / 4.0
		if i in [0, 1, 31]: h = 1.87
		if i % 4 == 0 or i % 7 == 3 or i == 29:
			box(0.27, 37.87 - h * 0.54, 21.91, 2.67, h + 1.49, 2.24, MAPLE, SIRUP, Vector3(-16, 0, 0))
			box(0.27, 37.87 - h, 22.71, 2.12, 1.78, 2.13, CANDY, SIRUP)
			box(-0.39, 38.16 - h, 23.68, 0.61, 1.04, 0.37, ORANGE, GEM)
		if i % 5 == 1:
			box(0.89, 39.47, 21.78, 1.97, 0.68, 0.71, CANDY, GEM)
		var rise := 17.71 + 1.43 * cos(i * TAU / 4.0)
		box(0, rise, 24.53, 4.97, 2.43, 2.89, CREMA, 0, Vector3(0, 0, -22.34 * sin(i * TAU / 4.0)))
		box(-0.6, rise + 0.73, 25.08, 2.21, 1.16, 1.88, MILK)
		pop()
	_king_face()
	for s: int in [-1, 1]:
		_legs(s)
		_arm(s)
	_cream_crown()

func _king_face() -> void:
	joint(J.CUSTARD)
	push(Vector3(0, 28.47, 23.17), Vector3(-14, 0, 0))
	for s: int in [-1, 1]:
		joint(J.CUSTARD)
		push(Vector3(s * 6.62, 0.47, -0.77), Vector3(0, s * 12, s * 12))
		# Cobalt glass, with a cool catchlight separate from the warm icing.
		mask(0, -0.27, 0.24, 8.69, 7.43, 3.17, 1.14, COCOA)
		mask(0, -0.34, 1.48, 7.86, 6.88, 1.66, 1.06, INK_BLUE)
		mask(-s * 0.21, -0.31, 2.37, 6.07, 5.59, 0.97, 0.84, PLATE_BLUE, GEM)
		box(-s * 0.29, -1.96, 2.97, 4.47, 1.44, 0.53, Color("177de0"), Finish.EYE)
		box(-s * 0.61, 0.12, 3.01, 3.67, 3.58, 0.54, INK_BLUE, GEM)
		box(-s * 1.61, 0.36, 3.51, 1.88, 1.96, 0.58, MILK, LIT)
		box(s * 1.31, -1.41, 3.45, 0.97, 0.97, 0.6, CYAN, Finish.EYE)
		joint(J.BROW)
		for i in 5:
			var x := s * (i * 2.16 - 4.26)
			var y := 2.97 + (i - 2.0) * 0.49
			box(x, y, 2.39, 2.31, 2.38, 3.09, CHOCOLATE, 0, Vector3(0, 0, s * 11))
			box(x, y + 0.77, 3.21, 1.94, 1.14, 1.71, COCOA, 0, Vector3(0, 0, s * 11))
		pop()
		joint(J.CUSTARD)
		strip([Vector3(0, -4.11, 2.29), Vector3(s * 3.41, -3.84, 2.49),
			Vector3(s * 6.16, -5.38, 2.36), Vector3(s * 9.36, -6.63, 1.24),
			Vector3(s * 11.71, -6.13, 0.44), Vector3(s * 12.26, -4.61, -0.39),
			Vector3(s * 11.81, -3.67, -0.57)], 2.66, 2.76, CREMA, 0, 0.49)
		for i in 5:
			var w := 1.93 - i * 0.17
			box(s * (2.01 + i * 1.84), -3.44 - i * 0.57, 3.21 - i * 0.28, w, w, w, MILK)
		for i in 4:
			box(s * (0.74 + i * 1.37), -7.01 - i * i * 0.36, 1.83, 1.59, 2.11, 1.31, CHOCOLATE)
		box(s * 3.91, -7.47, 2.31, 2.17, 0.77, 0.51, COCOA)
	box(0, -3.41, 3.04, 2.61, 2.41, 2.31, GLINT)
	pop()

func _legs(s: int) -> void:
	for i in 3:
		var root := Vector3(s * 18.43, 16.38, 11.72 - i * 13.41)
		var hip := Vector3(s * (31.97 + 4.07 * i), 25.19 + i * 1.91, 12.74 - i * 16.37)
		var knee := Vector3(s * (37.72 + 4.39 * i), 17.43 + i * 0.61, 16.83 - i * 17.17)
		var toe := Vector3(s * (41.61 + 4.71 * i), 1.09, 19.13 - i * 18.11)
		joint(J.WAFER, root)
		_choc_stick(root, hip, 5.63)
		_choc_stick(hip, knee, 4.69)
		var shin := toe.lerp(knee, 0.43)
		_choc_stick(knee, shin, 3.86)
		strip([shin, toe.lerp(shin, 0.39), toe], 3.11, 3.19, COCOA, 0, 0.48)
		along(shin, knee)
		mask(0, 0, -3.11, 4.29, 4.31, 1.76, 0.96, WAFER)
		pop()
		_frosting(root, 6.92)
		_frosting(hip, 5.73)
		_frosting(knee, 4.73)

func _choc_stick(a: Vector3, b: Vector3, width: float) -> void:
	var length := a.distance_to(b)
	along(a, b)
	mask(0, 0, 0, width, width, length, width * 0.22, CHOCOLATE)
	for k in 4:
		push(Vector3.ZERO, Vector3(0, 0, k * 90))
		box(0, width * 0.49, 0, width * 0.29, width * 0.19, length, BISCUIT)
		box(width * 0.26, width * 0.39, 0, width * 0.21, width * 0.24, length, COCOA)
		pop()
	pop()

func _frosting(p: Vector3, w: float) -> void:
	push(p, Vector3(27, 22, 0))
	slab(0, 0, 0, w, w * 0.79, w, w * 0.2, CREMA)
	slab(0, w * 0.33, 0, w * 0.73, w * 0.41, w * 0.71, w * 0.18, MILK)
	for s in [-1, 1]:
		box(s * w * 0.44, 0, w * 0.17, w * 0.28, w * 0.47, w * 0.43, IVORY)
		box(s * w * 0.16, 0, -w * 0.43, w * 0.32, w * 0.59, w * 0.33, MILK)
	pop()

func _arm(s: int) -> void:
	var root := Vector3(s * 18.0, 21.0, 9.0)
	var elbow := Vector3(s * 28.91, 23.47, 16.61)
	var wrist := Vector3(s * 35.03, 24.94, 25.69)
	joint(J.CARAMEL, root)
	_choc_stick(root, elbow, 7.41)
	_choc_stick(elbow, wrist, 6.39)
	_frosting(root, 8.04)
	_frosting(wrist, 9.07)
	push(Vector3(s * 35.21, 24.91, 28.81), Vector3(0, -s * 41, 0))
	mask(0, 0.36, 1.91, 12.42, 14.67, 11.78, 3.46, CARAMEL, SIRUP)
	mask(0, -2.31, 2.67, 13.21, 10.48, 11.31, 2.31, MAPLE, SIRUP)
	mask(0, -3.76, 5.61, 11.16, 9.76, 9.18, 2.06, CANDY, SIRUP)
	for j in [-1, 1]:
		for k in 4:
			box(j * 6.21, -1.67 + k * 0.69, -1.33 + k * 2.61, 2.17, 5.41, 2.69,
				CANDY if k % 2 else MAPLE, SIRUP, Vector3(0, 0, -j * 13))
			box(j * 7.11, -0.51 + k * 0.34, -1.19 + k * 2.63, 0.91, 2.12 + k * 0.37,
				2.06, ORANGE if k % 3 == 0 else CANDY, SIRUP)
	for i in 6:
		var z := 5.71 + i * 2.71
		var y := -4.23 - 0.91 * i + maxf(0, i - 3) * 0.26
		var w := 11.31 - i * 1.71
		var h := 8.33 - i * 1.14
		mask(0, y, z, w, h, 3.76, h * 0.19, MAPLE if i < 3 else CANDY, SIRUP)
		box(0, y + h * 0.46, z + 0.06, w * 0.73, h * 0.49, 3.07, ORANGE, SIRUP)
		for j in [-1, 1]:
			box(j * w * 0.49, y, z, 1.14, h * 0.61, 2.73, CANDY if i % 3 else ORANGE, SIRUP)
		if i % 2 == 0:
			box(0, y + h * 0.81, z + 0.23, w * 0.62, 2.03, 2.36, RIND, SIRUP, Vector3(24, 0, 0))
	# Lemon wedges follow the jaws. Their white pith remains legible during a slam.
	for i in 4:
		var r := 4.18 - 0.86 * i
		box(0, -7.34 - 0.51 * i, 15.86 + i * 1.63, r, r, 1.91, RIND, LIT)
		box(0, -5.42 - 0.94 * i, 16.08 + i * 1.63, r * 0.48, 0.83, 1.98, MILK, GEM)
	tip(Vector3(0, -9.46, 21.31))
	pop()
	joint(J.PINCH, root)
	push(Vector3(s * 35.21, 24.91, 28.81), Vector3(0, -s * 41, 0))
	for i in 8:
		var f := i / 7.0
		var z := 2.19 + i * 2.71
		var y := 5.29 + 5.01 * sin(f * PI) - f * 1.66
		var w := 12.31 - i * 1.41
		var h := 10.21 - i * 1.13
		mask(0, y, z, w, h, 4.13, h * 0.22, MAPLE if i < 5 else CANDY, SIRUP)
		box(0, y - h * 0.39, z, w * 0.74, h * 0.47, 3.26, ORANGE, SIRUP)
		for j in [-1, 1]:
			box(j * w * 0.43, y + 0.43, z, 2.01, h * 0.57, 2.86, CARAMEL if i % 3 else CANDY, SIRUP)
			box(j * w * 0.32, y + h * 0.41, z + 0.41, w * 0.29, h * 0.34, 2.88, CANDY, SIRUP)
		if i % 2 == 1:
			box(0, y - h * 0.68, z, w * 0.56, 2.19, 2.63, RIND, SIRUP, Vector3(-21, 0, 0))
		if i in [2, 3, 6]:
			box(-1.71, y + h * 0.47, z + 0.73, 1.33, 1.51, 1.79, HONEY, GEM)
	for i in 5:
		var r := 5.07 - 0.78 * i
		var y := 7.14 - 1.19 * i
		box(0, y, 16.89 + i * 1.68, r, r, 2.14, RIND, LIT)
		box(0, y + r * 0.45, 16.99 + i * 1.68, r * 0.49, 0.91, 2.19, MILK, GEM)
		for j in [-1, 1]:
			box(j * r * 0.49, y, 16.94 + i * 1.68, 0.62, 0.69, 2.21, HONEY, GEM, Vector3(33, 0, 0))
	pop()

func _cream_crown() -> void:
	joint(J.CUSTARD)
	for i in 3:
		var w := 30.88 - i * 6.19
		slab(-1.51, 43.13 + i * 2.17, 0.57, w, 3.26, w * 0.86, w * 0.23, CREMA)
	for i in 4:
		var w := 14.63 - 2.67 * i
		slab(-5.47, 48.67 + i * 1.09, 0, w, 3.37, w, w * 0.24, CREMA)
	strip([Vector3(-7.61, 50.41, 0), Vector3(-7.31, 53.44, 0.37),
		Vector3(-6.67, 54.84, 0.91), Vector3(-7.04, 56.71, 1.61)], 3.61, 3.44, MILK, 0, 0.33)
	for i in 46:
		var f := i / 45.0
		var angle := i * 0.44
		var r := 13.37 * (1.0 - f)
		var w := 6.16 - 3.73 * f
		var y := 43.37 + f * 10.37 + sin(2.11 * angle) * 0.46
		var x := cos(angle) * r - 0.63 - f * 6.67
		var z := sin(angle) * r * 0.91
		push(Vector3(x, y, z), Vector3(0, -rad_to_deg(angle), 0))
		box(0, 0, 0, w, w * 0.81, w * 1.11, CREMA)
		box(w * 0.24, w * 0.31, -0.37, w * 0.67, w * 0.41, w * 0.98, MILK)
		pop()
	for i in 6:
		push(Vector3(6.17, 47.53, 10.71), Vector3(0, i * 60, 0))
		var rise := 1.81 + 1.77 * (i % 2)
		strip([Vector3.ZERO, Vector3(0, 1.78, 2.16), Vector3(0, rise, 4.61)],
			2.56, 1.19, MINT if i % 2 else LEAF, 0, 0.37)
		pop()
	# A little pastry pennant marks the opposite side of the tilted crown.
	push(Vector3(-11.71, 44.26, 0.73), Vector3(0, 12, 18))
	joint(J.CROWN)
	box(0, 7.76, 0, 1.19, 18.97, 1.19, BISCUIT)
	box(0, 17.13, 0, 2.31, 2.31, 2.31, GOLD, BR, Vector3(0, 0, 45))
	box(-5.47, 11.84, 0, 10.61, 7.61, 0.87, JAM)
	box(-6.43, 11.72, 0.37, 8.66, 7.22, 0.63, CHERRY)
	motif(["#.#.#", "#####", ".###."], Vector3(-5.84, 11.81, 0.84), 1.14, 0.56, MILK)
	pop()
	push(Vector3(7.44, 49.17, -1.31), Vector3(-14, -13, -14))
	joint(J.CROWN)
	push(Vector3.ZERO, Vector3(-90, 0, 0))
	for h in [0.47, 3.18]:
		ring(0, 0, h, 7.41, 1.41, 1.56, GOLD, BR, 12)
	ring(0, 0, 1.72, 7.27, 1.27, 1.49, CHERRY, SWEET, 12)
	pop()
	for i in 8:
		push(Vector3.ZERO, Vector3(0, i * 45, 0))
		var h := 10.34 if i % 2 == 0 else 7.71
		box(0, 4.76, 7.61, 5.63, 3.67, 1.46, GOLD, BR, Vector3(14, 0, 0))
		box(0, h * 0.66, 8.36, 3.81, h * 0.44, 1.33, HONEY, BR, Vector3(17, 0, 0))
		box(0, h * 0.89, 8.91, 1.96, h * 0.42, 1.33, GOLD, BR, Vector3(19, 0, 0))
		box(0, h + 1.06, 9.27, 2.47, 2.33, 2.34, HONEY, BR, Vector3(0, 0, 45))
		if i % 2 == 0:
			box(0, 6.17, 9.04, 3.63, 3.67, 1.71, JAM, SWEET, Vector3(0, 0, 45))
			box(0, 6.16, 9.94, 2.37, 2.36, 1.12, CHERRY, SWEET, Vector3(0, 0, 45))
			box(-0.61, 6.61, 10.54, 0.73, 0.74, 0.76, MILK)
		pop()
	slab(0, 6.33, 0, 7.64, 6.19, 7.27, 1.81, CHERRY, SWEET)
	slab(0, 9.46, 0, 5.93, 2.16, 5.89, 1.39, RASPBERRY, SWEET)
	strip([Vector3(0, 10.43, 0), Vector3(0.71, 13.71, -0.47), Vector3(2.63, 16.11, 0.13)],
		0.91, 0.94, MINT, 0, 0.57)
	box(3.51, 14.69, 0.61, 4.73, 1.44, 2.87, LEAF, 0, Vector3(0, 0, -13))
	tip(Vector3(0, 13.31, 0))
	pop()

func _glare(x: float, y: float, z: float, size: float, paint: Color) -> void:
	for s: int in [-1, 1]:
		push(Vector3(s * x, y, z), Vector3(0, 0, s * 19))
		box(0, 0.49 * size, 0, size * 1.31, size * 0.39, size * 0.28, paint, LIT)
		box(0.083 * s * size, 0, -0.027, size, size * 0.81, size * 0.26, paint, LIT)
		box(-0.091 * s * size, -size * 0.48, -0.017, size * 0.66, size * 0.27, size * 0.27, paint, LIT)
		pop()

func _inkling() -> void:
	for s: int in [-1, 1]:
		push(Vector3(s * 3.66, 4.41, 0.81))
		joint(J.LEFT if s < 0 else J.RIGHT)
		box(0, -1.17, 0, 2.66, 3.34, 2.91, INK_BLUE)
		mask(0, -3.07, 0.91, 3.71, 2.59, 4.89, 0.66, INDIGO, PORC)
		box(0, -2.81, 3.11, 2.87, 1.74, 1.33, IRIS, PORC)
		pop()
	joint(J.INKWELL, Vector3(0, 9, 0))
	slab(0, 8.81, 0, 14.81, 9.47, 12.53, 1.57, INK_BLUE, PORC)
	slab(0, 4.54, 0, 13.67, 1.39, 12.66, 1.79, INDIGO, PORC)
	for s: int in [-1, 1]:
		box(s * 6.54, 11.73, 4.53, 1.83, 4.51, 2.43, INDIGO, PORC)
		box(s * 5.41, 13.66, 5.34, 2.19, 1.39, 2.33, IRIS, PORC)
		box(s * 6.94, 9.81, -2.11, 2.16, 7.67, 2.97, INDIGO, PORC)
		box(s * 6.14, 5.77, -3.94, 2.41, 2.41, 2.98, INDIGO)
		box(s * 4.83, 5.03, 6.09, 2.68, 1.41, 1.31, IRIS)
		box(s * 7.37, 8.38, -2.19, 1.94, 2.01, 1.73, IRIS, PORC)
		box(s * 7.86, 8.94, -1.93, 1.61, 1.46, 1.48, INDIGO, PORC)
		# A broken ink meniscus pooling around the silver nib.
		for i in 3:
			box(s * 2.41 * (i - 1), 13.26, s * 5.19, 2.57, 1.69 + 0.29 * ((s + i + 2) % 3),
				2.89, INDIGO if i % 2 else IRIS, PORC)
			box(s * 5.57, 13.32, (i - 1) * 2.87, 3.61, 1.47 + 0.73 * (i % 2), 3.14,
				INDIGO if i != 2 else IRIS, PORC)
	box(4.31, 12.21, 6.34, 1.43, 2.64, 0.86, INDIGO, PORC)
	_glare(2.76, 8.63, 6.39, 2.43, Color("ecd9ff"))
	push(Vector3(-0.63, 13.21, 0.63), Vector3(-14, 19, 29))
	joint(J.NIB)
	slab(0, 0.51, 0, 3.71, 3.44, 3.47, 0.91, TAR, FE)
	slab(0, 1.81, 0, 4.97, 1.11, 4.27, 1.13, GOLD, BR)
	slab(0, 2.24, 0, 4.56, 0.59, 4.26, 1.07, HONEY, BR)
	mask(0, 4.79, 0, 6.41, 4.07, 1.66, 1.33, TAR, FE)
	mask(0, 5.68, 0, 5.74, 3.67, 1.83, 1.21, IVORY, BR)
	for s: int in [-1, 1]:
		strip([Vector3(1.63 * s, 2.41, 0), Vector3(3.33 * s, 5.31, 0),
			Vector3(1.33 * s, 7.44, 0), Vector3(0.36 * s, 9.11, 0)], 0.64, 1.44, GOLD, BR, 0.76)
		box(s * 0.61, 7.39, 0, 1.09, 2.87, 1.23, PEARL, BR, Vector3(0, 0, s * 16))
	box(0, 5.31, 0, 1.24, 1.33, 2.11, TAR, FE, Vector3(0, 0, 45))
	box(0, 7.17, 0, 0.34, 3.73, 2.14, INK_BLUE)
	box(0, 9.23, 0, 1.07, 1.26, 1.31, INK_BLUE, PORC)
	pop()
	for i in 8:
		var a := TAU * i / 8
		var pos := Vector3(cos(a) * 8.87, 11.84 + sin(a * 3) * 5.77, sin(a) * 4.86 - 4.41)
		var w := 1.21 + (i % 3) * 0.61
		joint(J.INKDROP, pos)
		box(pos.x, pos.y, pos.z, w, w, w, IRIS if i % 2 else LILAC, PORC, Vector3(i * 17, i * 21, 0))

func _beetle() -> void:
	joint(J.BODY)
	slab(0, 14.51, -0.91, 11.09, 5.66, 14.71, 2.57, BLACK_GOLD, BR)
	slab(0, 16.83, -1.14, 13.49, 5.73, 14.83, 2.94, RED, BR)
	slab(0, 19.43, -1.14, 11.63, 3.83, 12.87, 2.71, SCARLET)
	slab(0, 21.04, -1.04, 9.76, 2.74, 10.74, 2.11, RED)
	mask(0, 14.63, 5.66, 9.46, 6.19, 5.77, 1.33, CHOCOLATE, FE)
	mask(0, 17.46, 5.46, 10.76, 4.81, 5.66, 1.13, RED, BR)
	_glare(2.47, 14.34, 8.59, 1.98, COAL_FIRE)
	_rivet(0, 18.13, 8.39, 1.98, HONEY)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 1.14, 11.66, 8.46, 1.27, 1.83, 1.31, GOLD, BR, Vector3(14, 0, s * 9))
		strip([Vector3(0, 15.41, 8.87), Vector3(s * 3.96, 17.26, 8.74),
			Vector3(s * 5.06, 16.44, 8.46), Vector3(s * 5.24, 14.89, 7.56),
			Vector3(s * 4.54, 13.71, 7.74)], 0.77, 0.93, GOLD, BR, 0.69)
		push(Vector3(s * 3.39, 20.96, -0.53), Vector3(0, 0, -s * 27))
		mask(0, 0.46, 0, 5.33, 1.48, 10.03, 0.54, GOLD, BR)
		slab(0, 1.08, 0, 4.43, 0.83, 9.03, 0.84, MILK, PORC)
		push(Vector3(0, 1.49, 1.03), Vector3(-90, 0, 0))
		motif(DAISY, Vector3.ZERO, 0.48, 0.39, PLATE_BLUE, PORC)
		box(0, -2.11, 0, 0.54, 1.41, 0.41, PLATE_BLUE, PORC)
		pop()
		pop()
		push(Vector3(s * 4.27, 20.86, -4.61), Vector3(-14, 0, -s * 29))
		slab(0, 0, 0, 2.26, 1.87, 2.29, 0.51, COPPER, BR)
		joint(J.KEY)
		box(0, 1.67, 0, 1.31, 3.14, 1.36, GOLD, BR)
		for j in [-1, 1]:
			ring(j * 1.56, 3.71, 0, 1.38, 0.83, 1.17, HONEY, BR)
		pop()
		for i in 3:
			var shift := (1 - i) * 4.34
			var toe := Vector3(s * (8.97 + i * 0.77), 10.47, shift * 1.41)
			var hinge := Vector3(s * (7.43 + i * 0.73), 13.73, shift * 1.19)
			var root := Vector3(s * 4.21, 14.91, shift)
			joint(J.SHUFFLE, root)
			strip([root, hinge, toe.lerp(hinge, 0.42), toe], 1.26, 1.44, GOLD, BR, 0.56)
			box(hinge.x, hinge.y, hinge.z, 1.69, 1.71, 1.63, BLACK_GOLD, BR)
		joint(J.BODY)
		box(s * 6.43, 17.49, -0.21, 2.03, 2.47, 2.87, HONEY, BR)
		push(Vector3(s * 6.39, 17.46, -0.31), Vector3(0, s * 9, s * 11))
		joint(J.WING)
		for k in 6:
			var w := 1.73 + k * 0.67 - maxf(0.0, k - 3.0) * 1.31
			var x := s * (k * 1.36 + 0.59)
			box(x, 0.53 * k, 0, 1.51, w, 0.83, RIND if k < 3 else GLINT, SIRUP)
			box(x, 0.53 * k + w * 0.5, 0.09, 1.63, 0.77, 1.06, CANDY, SIRUP)
			box(x, 0.53 * k - w * 0.5, 0.09, 1.61, 0.66, 1.01, ORANGE, SIRUP)
			box(x, 0.69 * k - 0.43, 0.46, 1.52, 0.49, 0.36, CUSTARD)
		pop()

func _blueberry(p: Vector3, size := 2.39) -> void:
	push(p)
	slab(0, 0, 0, size, size * 0.77, size, size * 0.24, BERRY, PORC)
	slab(0, size * 0.33, 0, size * 0.71, size * 0.41, size * 0.71, size * 0.17, IRIS, PORC)
	for i in 2:
		box(0, size * 0.57, 0, size * 0.43, size * 0.16, size * 0.17, INK_BLUE, 0,
			Vector3(0, i * 90 + 12, 0))
	pop()

func _waffle() -> void:
	joint(J.BODY)
	slab(0, 9.24, 0, 13.37, 5.66, 11.47, 2.93, DOUGH)
	slab(0, 13.81, 0, 13.61, 6.26, 13.43, 3.16, CHOCOLATE)
	_glare(2.77, 13.41, 6.81, 2.06, COAL_FIRE)
	for i in 2:
		var y := 10.31 + i * 6.83
		slab(0, y, 0, 14.67, 2.66, 13.39, 3.11, WAFER)
		slab(0, y + 0.67, 0, 13.04, 2.19, 13.93, 3.23, CREMA)
		for k in 12:
			push(Vector3(0, y, 0), Vector3(0, k * 30 + 15, 0))
			box(0, 0, 6.44, 2.81, 2.36, 1.34, MILK, 0, Vector3(-7, 0, 6))
			pop()
	mask(0, 10.39, 7.26, 4.39, 4.11, 1.63, 1.09, BISCUIT)
	mask(0, 10.39, 8.03, 3.79, 3.77, 1.41, 0.79, WAFER)
	push(Vector3(0, 10.41, 8.84), Vector3(84, 0, 0))
	_blueberry(Vector3.ZERO)
	pop()
	slab(0, 18.57, 0, 9.29, 1.94, 9.43, 2.11, WAFER)
	slab(0, 19.39, 0, 8.91, 1.13, 9.11, 2.21, MILK)
	box(0, 20.76, 0.17, 5.73, 1.77, 5.44, BUTTER, SIRUP, Vector3(0, 17, 0))
	for s: int in [-1, 1]:
		push(Vector3(s * 4.11, 7.94, -0.31), Vector3(0, s * 11, -s * 12))
		joint(J.LEFT if s < 0 else J.RIGHT)
		mask(0, -2.06, -0.69, 4.14, 5.31, 4.63, 0.91, COCOA)
		slab(0, -3.69, 0, 5.39, 1.43, 5.76, 1.33, BISCUIT)
		mask(0, -5.84, 0.56, 5.11, 3.83, 6.17, 0.87, CHOCOLATE)
		for i in 3:
			box(1.61 * (i - 1), -6.24, 3.47, 1.44, 2.41, 1.67, COCOA)
		pop()
		# The shields have individual square recesses and a raised rim.
		joint(J.BODY)
		box(s * 7.69, 11.84, 0.51, 4.64, 4.47, 4.77, COCOA)
		push(Vector3(s * 8.77, 12.21, 0.37), Vector3(-9, s * 21, s * 13))
		joint(J.SHIELD)
		mask(0, 0, 0, 8.77, 14.71, 5.67, 1.36, DOUGH)
		mask(0, 0, 2.89, 8.14, 14.07, 0.51, 0.97, FONDANT)
		for j in 3:
			var x := (j - 1) * 3.54
			box(x, 0, 3.71, 1.01, 13.78, 1.83, BISCUIT)
			box(x, 0, 4.64, 0.71, 13.21, 0.37, WAFER)
			box(x, 0, -2.89, 0.94, 13.38, 1.18, BISCUIT)
		for j in 5:
			var y := (j - 2) * 3.19
			box(0, y, 3.77, 7.83, 1.11, 1.91, BISCUIT)
			box(0, y, 4.73, 7.23, 0.73, 0.39, WAFER)
			box(0, y, -2.94, 7.11, 0.87, 1.31, BISCUIT)
		for j in 2:
			var x := s * (1.86 + 2.11 * j)
			var h := 4.36 + j * 3.41
			box(x, 6.39, 0.34, 3.43, 2.43, 8.87, MAPLE, SIRUP)
			box(x, 6.61 - h * 0.5, 4.84, 1.44, h, 1.06, MAPLE, SIRUP)
			box(x, 6.61 - h, 4.87, 1.83, 1.71, 1.41, CANDY, SIRUP)
			box(x - 0.34, 6.87 - h, 5.56, 0.54, 0.69, 0.39, HONEY)
		for j in 3:
			_blueberry(Vector3(s * (2.41 + 0.61 * (j % 2)), 8.39, (j - 1) * 2.67), 2.81)
		joint(J.DRIP, Vector3(2.31 * s, 6.44, -3.23))
		box(2.31 * s, 1.39, -3.29, 1.21, 10.93, 1.36, MAPLE, SIRUP)
		box(2.31 * s, -4.17, -3.41, 1.81, 2.41, 1.61, CANDY, SIRUP)
		pop()

func _squid() -> void:
	joint(J.BODY)
	slab(0, 17.27, 0, 13.87, 9.17, 12.41, 2.43, INK_BLUE, COSMIC)
	slab(0, 21.81, 0, 12.57, 4.67, 11.76, 2.63, INDIGO, COSMIC)
	slab(0, 24.44, 0, 9.16, 2.11, 9.79, 2.21, IRIS, COSMIC)
	slab(0, 25.64, 0, 5.11, 1.26, 5.73, 1.21, GRAPE, COSMIC)
	slab(0, 12.76, 0, 13.91, 1.94, 12.76, 2.53, GOLD, BR)
	mask(0, 12.74, 6.71, 3.67, 3.67, 1.71, 0.97, HONEY, BR)
	box(0, 12.76, 7.64, 2.07, 2.19, 0.73, SEA, GEM, Vector3(0, 0, 45))
	box(-0.43, 13.23, 8.01, 0.61, 0.67, 0.43, CYAN, LIT)
	_glare(2.72, 16.33, 6.36, 2.39, CYAN)
	for s: int in [-1, 1]:
		box(s * 5.97, 17.29, 4.66, 1.21, 8.11, 1.47, GRAPE, COSMIC)
		box(s * 5.71, 21.47, 4.46, 1.11, 2.77, 1.41, PANSY, GEM)
		motif(STAR, Vector3(s * 3.19, 21.74 + s, 5.93), 0.54, 0.34, MILK, Finish.EYE)
		motif(STAR, Vector3(s * 2.39, 19.77, -6.27), 0.49, 0.37, PANSY, LIT)
		push(Vector3(s * 6.76, 15.81, 0), Vector3(0, s * 90, 0))
		mask(0, 0, 0, 5.39, 5.27, 2.61, 1.17, GOLD, BR)
		mask(0, 0, 1.56, 4.63, 4.53, 1.41, 0.89, HONEY, BR)
		box(0, 0, 2.61, 2.21, 2.21, 1.06, SEA, GEM, Vector3(0, 0, 45))
		pop()
	for i in 8:
		push(Vector3(0, 11.84, 0), Vector3(0, i * 45 + 22, 0))
		joint(J.TENTACLE, Vector3(0, 0, 3.61))
		var rise := 1.69 * sin(1.7 * i)
		strip([Vector3(0, 0, 3.61), Vector3(0, -2.94, 3.93), Vector3(0.39, -4.78, 5.76),
			Vector3(1.87, -5.77 + rise, 7.16)], 2.73, 2.61, PLUM, 0, 0.77)
		strip([Vector3(1.67, -5.67 + rise, 6.88), Vector3(3.07, -6.33 + rise, 7.61),
			Vector3(3.91, -7.57 + rise, 7.93), Vector3(3.61, -8.49 + rise, 7.83)],
			2.19, 2.19, LILAC, PORC, 0.49)
		box(0.47, -4.06, 6.21, 1.31, 1.27, 1.21, GRAPE)
		pop()
	for i in 2:
		joint(J.STORM, Vector3(0, 12, 0))
		push(Vector3(0, 14.31 - 8.41 * i, 0), Vector3(81 - 5 * i, 0, i * 23))
		var radius := 12.31 - i * 1.36
		ring(0, 0, 0, radius, 0.49, 0.51, GOLD, BR, 20)
		for j in 10:
			var angle := TAU * j / 10
			box(radius * sin(angle), radius * cos(angle), 0, 1.29, 1.21, 1.09, SEA, GEM,
				Vector3(0, 0, -36 * j))
		pop()

func _jamlet(size: float, baby := false) -> void:
	var candy := Color("ee1460")
	var raspberry := Color("960439")
	var blush := Color("ff9fb9")
	var frost := Color("ffe3ee")
	var p := size
	slab(0, 2.07 * p, 0, 15.86 * p, 3.83 * p, 15.09 * p, 3.51 * p, raspberry, SWEET)
	slab(0, 6.38 * p, 0, 13.84 * p, 7.36 * p, 14.33 * p, 2.76 * p, raspberry, SWEET)
	slab(0, 10.41 * p, 0, 12.91 * p, 3.56 * p, 12.61 * p, 2.17 * p, JAM, SWEET)
	slab(0, 13.14 * p, 0, 9.91 * p, 2.71 * p, 10.06 * p, 2.01 * p, candy, SWEET)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 15 + 30 * i, 0))
		box(0, 1.11 * p, 7.76 * p, 4.36 * p, 2.23 * p, 2.13 * p, candy, SWEET)
		box(0, 3.04 * p, 7.47 * p, 4.23 * p, 2.26 * p, 2.17 * p, RASPBERRY, SWEET, Vector3(-14, 0, 0))
		if i != 0 and i != 11:
			box(0, 7.11 * p, 6.46 * p, 3.93 * p, 6.99 * p, 2.56 * p,
				JAM if i % 2 else raspberry, SWEET, Vector3(-12, 0, 0))
			if not baby:
				box(-1.27 * p, 7.19 * p, 7.44 * p, 0.71 * p, 6.43 * p, 1.44 * p, candy,
					SWEET, Vector3(-12, 0, 0))
		box(0, 10.74 * p, 5.21 * p, 3.43 * p, 2.71 * p, 2.63 * p, RASPBERRY, SWEET)
		if not baby:
			box(0, 12.53 * p, 4.53 * p, 2.87 * p, 2.73 * p, 2.09 * p, RASPBERRY, SWEET)
			box(0.71, 1.31, 8.91, 1.16, 1.03, 0.61, PINK, SWEET)
			if i % 3 == 0:
				box(0, 11.97, 6.06, 1.07, 1.07, 1.09, blush, PORC, Vector3(i * 24, 0, i * 17))
		pop()
	_glare(3.14 * p, 7.54 * p, 7.41 * p, p * 2.34, frost)
	motif(["##..##", "######", "##..##"], Vector3(0, 5.21, 7.31) * p, 0.48 * p,
		0.53 * p, blush, LIT)
	for i in (5 if baby else 17):
		var a := i * 2.4
		var r := sqrt(float(i)) * 1.19 * p
		var w := p * (0.71 + 0.24 * (i % 4))
		box(r * cos(a), p * 14.43, r * sin(a), w, w, w, blush if i % 3 == 0 else frost, PORC,
			Vector3(i * 17, i * 34, i * 14))

func _gummy() -> void:
	joint(J.BLOB)
	_jamlet(1.0)
	for s: int in [-1, 1]:
		push(Vector3(s * 9.91, 0.31, 4.21), Vector3(0, s * 11, 0))
		joint(J.JAMLET)
		_jamlet(0.47, true)
		pop()
		for i in 3:
			var point := Vector3(s * (9.31 + i * 1.01), 11.31 - i * 1.27, -1.06 + i * 1.17)
			joint(J.INKDROP, point)
			var w := 1.66 - i * 0.37
			box(point.x, point.y, point.z, w, w, w, RASPBERRY, SWEET, Vector3(17 * i, 33, 51))

func _knight() -> void:
	var steel := Color("f2e7dc")
	var shade := Color("9c93a4")
	joint(J.BODY)
	slab(0, 10.04, 0, 7.89, 6.69, 7.41, 1.91, RED)
	slab(0, 9.43, 0, 8.14, 1.31, 7.77, 1.47, HONEY, BR)
	box(0, 9.33, 4.19, 2.96, 2.47, 0.77, GOLD, BR)
	box(0, 9.41, 4.47, 1.73, 1.31, 0.69, MAHOGANY, BR)
	for i in 10:
		push(Vector3(0, 7.83, 0), Vector3(0, i * 36, 0))
		box(0, -0.49, 3.84, 2.74, 2.87, 1.37, GOLD, BR, Vector3(-17, 0, 0))
		box(0, -0.34, 4.14, 2.29, 2.31, 1.31, RED if i % 5 == 0 else steel, FE, Vector3(-17, 0, 0))
		pop()
	# The helmet is also a fork. Leave daylight between all four tines.
	slab(0, 16.87, -0.59, 11.93, 7.14, 10.61, 2.47, shade, FE)
	slab(0, 19.67, -0.79, 10.03, 3.67, 9.67, 2.33, steel, FE)
	slab(0, 21.39, -0.93, 6.81, 1.63, 7.61, 1.61, steel, FE)
	mask(0, 15.89, 4.21, 9.31, 5.71, 3.64, 1.17, TAR)
	mask(0, 13.31, 4.63, 8.26, 2.04, 3.44, 0.71, steel, FE)
	_glare(2.26, 15.94, 6.17, 1.91, COAL_FIRE)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 2.49, 18.64, 5.43, 5.77, 2.66, 2.31, steel, FE, Vector3(0, 0, s * 11))
		box(s * 4.87, 16.41, 4.31, 1.74, 5.74, 3.38, steel, FE)
		for i in 2:
			var x := s * (1.46 + i * 2.91)
			box(x, 21.64, 5.21, 1.47, 6.21, 1.64, steel, FE, Vector3(-4, 0, 0))
			box(x, 25.43, 4.99, 1.23, 2.71, 1.26, steel, FE, Vector3(3, 0, 0))
			box(x - 0.36, 24.81, 5.83, 0.43, 3.06, 0.33, MILK, PORC)
		for i in 5:
			var z := 4.17 - i * 1.49
			var y := 18.41 - i * 0.74
			box(s * 5.79, y, z, 1.21, 2.81, 1.14, HONEY if i % 2 else GOLD, BR,
				Vector3(31, 0, -s * 17))
		push(Vector3(s * 2.39, 6.73, 0))
		joint(J.LEFT if s < 0 else J.RIGHT)
		box(0, -2.11, 0, 2.94, 4.49, 3.14, MAHOGANY)
		slab(0, -3.26, 0, 3.34, 2.81, 3.86, 0.71, steel, FE)
		slab(0, -2.41, 0, 3.49, 1.11, 4.01, 0.81, HONEY, BR)
		mask(0, -5.47, 0.63, 3.71, 2.47, 5.54, 0.77, steel, FE)
		box(0, -5.31, 3.29, 3.07, 1.67, 1.03, GOLD, BR)
		pop()
		push(Vector3(s * 4.39, 12.41, 0))
		joint(J.HAND_L if s < 0 else J.SPOON)
		mask(s * 0.77, 0, 0.21, 4.13, 3.43, 5.69, 0.87, GOLD, BR)
		mask(s * 0.79, 0.44, 0.07, 4.43, 2.84, 5.57, 0.71, steel, FE)
		var hand := Vector3(s * 2.47, -3.01, 2.91)
		strip([Vector3(s * 0.44, 0.11, 0), Vector3(s * 2.11, -2.57, 0.17), hand], 2.64, 2.61, steel, FE)
		box(hand.x, hand.y, hand.z, 2.61, 2.94, 2.51, HONEY, BR)
		if s > 0:
			push(hand + Vector3(1.61, 1.07, 2.97), Vector3(-14, 33, 7))
			_spoon()
			pop()
		pop()
	joint(J.BANNER, Vector3(0, 12.74, -2.71))
	for i in 5:
		var x := i - 2
		var length := 4.21 + 0.77 * (i % 3)
		strip([Vector3(x * 1.61, 12.74, -2.71), Vector3(x * 2.21, 11.61, -6.41),
			Vector3(x * 2.71, 7.46 + 0.69 * x, -8.41), Vector3(x * 3.03, length, -9.46)],
			2.84, 1.73, SCARLET if i % 2 == 0 else RED)
	joint(J.PANACHE, Vector3(0, 21.81, -0.61))
	for i in 10:
		var angle := 26 - i * 15
		push(Vector3(0, 18.66, -0.17), Vector3(angle, 0, 0))
		box(0, 4.17, 0, 2.43, 1.41, 1.47, HONEY, BR)
		box(0, 6.66, 0, 2.64, 4.16, 2.09, RED)
		box(0, 8.66, 0, 3.14, 2.07, 2.54, SCARLET)
		pop()

func _spoon() -> void:
	box(0, -5.13, -0.81, 1.76, 10.84, 1.21, HONEY, BR)
	for i in 11:
		var h := i - 5.0
		var d := 0.89 * cos(h * 0.26)
		var w := 4.49 + 6.31 * d
		box(0, h * 1.21, -d, w, 1.29, 1.41, MILK, PORC)
		for s: int in [-1, 1]:
			box(s * w * 0.41, h * 1.21, 0.34, 1.87, 1.26, 1.21, MILK, PORC)
			box(s * w * 0.51, h * 1.21, 0.93, 1.13, 1.34, 1.46, HONEY, BR)
	for s: int in [-1, 1]:
		box(0, s * 6.66, 0.76, 6.46, 0.97, 1.43, GOLD, BR)
		for i in 6:
			var x := s * (1.26 + i * 0.49)
			var y := i * 1.47 - 4.33
			box(x, y, 1.21, 1.07, 1.89, 0.61, PLATE_BLUE, PORC, Vector3(0, 0, -s * 33))
			box(x - s * 0.79, y + 0.51, 1.11, 0.77, 1.33, 0.57, SEA, PORC, Vector3(0, 0, s * 44))
	_rivet(0, -4.07, 1.47, 1.36, GOLD)
