extends "res://units/foe_rig.gd"
## Spirits born from folded paper, lantern light and ink.
const INKSTONE := Color("272133")
const LACQUER := Color("3c3344")
const IRON_SHADE := Color("534756")
const VERMILION_SILK := Color("d52b27")
const MAROON := Color("671c37")
const WINE := Color("92182c")
const PERSIMMON := Color("f55631")
const BRICK := Color("ad2936")
const CLAY := Color("c27444")
const ULTRAMARINE := Color("135ac7")
const JADE := Color("0b8d7c")
const GLASS_GREEN := Color("60f5c3")
const AMETHYST := Color("8748bc")
const LILAC := Color("bd84e7")
const BUTTERFLY := Color("ea567c")
const JADE_GREY := Color("748c99")
const CELADON := Color("b5cfc5")
const STONE := Color("dfccb7")
const CLAW := Color("ffe5bc")
const FOLDS := Color("e7af52")
const PAPER := Color("ffde8b")
const PAPER_LIGHT := Color("ffe8a5")
const ASH := Color("9b5c38")
const GLINT := Color("ffe088")
const INK_BLACK := Color("301830")
const EMBER := Color("ff8b1f")
const SHADE := Color("5c3b67")
const MAGIC := Color("3eb9ff")
const ICE := Color("d3fbff")
const GILT := Color("efa539")
const YARN := Finish.PLUSH
const GEM := Finish.CRYSTAL
const CLOUD := [".....###.....", "....##.##....", "...##...##...", "..###...####.",
	".##....#...##", "#..###..#..##", "#....##..###.", ".####.#......", "......####..."]
const CIRCLE := ["...###...", "..#####..", ".##...##.", "##..#..##", "#..###..#", "##..#..##", ".##...##.", "..#####..", "...###..."]

func make(kind: String) -> void:
	match kind:
		"mite": _paper_imp()
		"dash": _lantern()
		"shell": _stone_lion()
		"wisp": _fox_fire()
		"bloom": _marionettist()
		"ward": _monk()
		"boss": _general()

func _general() -> void:
	joint(J.BODY)
	mask(0, 40.63, 0, 32.73, 24.16, 19.86, 5.51, INKSTONE)
	slab(0, 33.94, 0, 30.44, 11.39, 21.72, 4.37, LACQUER, FE)
	slab(0, 30.84, 0, 32.07, 4.37, 22.97, 4.69, INK_BLACK)
	for h in [28.64, 33.06]:
		slab(0, h, 0, 32.71, 1.09, 23.41, 5.22, GILT, BR)
	for i in 4:
		var y := 35.24 + 3.34 * i
		for k in range(-4, 5):
			var x := 3.29 * k
			var z := 10.36 + cos(k * 0.36) * 1.31 + i * 0.23
			box(x, y, z, 3.21, 3.57, 1.41, LACQUER if (i + k) % 3 else IRON_SHADE, FE, Vector3(11, 0, 0))
			box(x, y + 0.11, -z + 1.21, 3.21, 3.53, 1.49, INKSTONE if (i + k) % 3 else LACQUER, FE)
			if k % 2 == 0:
				_rivet(x, y + 0.71, z + 0.86, 0.67, PLATE)
	for s: int in [-1, 1]:
		_boot(s)
		_armour(s)
		_standard(s)
		_sash(s)
		_shoulder(s)
	_buckle()
	_arm(-1)
	_arm(1)
	# Keep the mask legible at the high angle of the battle camera.
	push(Vector3(0, 51.0, 9.0), Vector3(-9, 0, 0))
	push(Vector3(0, -51.0, -9.0))
	_mask()
	pop()
	pop()

func _boot(s: int) -> void:
	var root := Vector3(s * 9.53, 19.71, 0)
	joint(J.LEFT if s < 0 else J.RIGHT, root)
	push(root, Vector3(0, s * 14, s * 13))
	mask(0, -3.63, 0, 10.32, 14.67, 11.29, 2.31, MAROON)
	mask(0, -8.11, 1.41, 9.31, 11.76, 9.66, 2.29, LACQUER, FE)
	box(0, -8.31, 6.22, 6.31, 9.16, 1.48, GILT, BR)
	box(0, -8.31, 7.13, 3.81, 6.37, 0.71, INKSTONE, FE)
	for h in [-5.46, -11.63]:
		slab(0, h, 0.97, 10.46, 1.57, 11.08, 2.39, GILT, BR)
	pop()
	push(Vector3(s * 15.48, 0, 2.61), Vector3(0, s * 17, 0))
	slab(0, 2.59, 0.67, 11.91, 4.98, 16.51, 2.64, INKSTONE, FE)
	slab(0, 4.61, 0.04, 11.53, 3.67, 14.71, 2.52, LACQUER, FE)
	slab(0, 1.47, 0.81, 12.08, 1.61, 16.88, 2.74, COPPER, BR)
	for i in 5:
		var x := (i - 2) * 1.61
		box(x, 3.19, 8.24, 1.56, 3.81, 2.17, GILT if i == 2 else IRON_SHADE, FE)
		box(x, 5.13, 6.51, 1.56, 1.57, 3.61, GILT if i == 2 else IRON_SHADE, FE)
	pop()

func _armour(s: int) -> void:
	# Individual lames over a flexible cuirass. Centre overlap hides the upper boot joint.
	for k in 4:
		var angle := s * (23 + 45 * k)
		push(Vector3(0, 29.71, 0), Vector3(0, angle, 0))
		joint(J.SKIRT, Vector3(0, 0.0, 10.31))
		var span := 1.0 if k % 3 else 0.86
		for i in 4:
			var w := (11.41 + i * 1.61) * span
			var y := -2.46 - i * 3.71
			var z := 12.36 + i * 2.21
			box(0, y, z, w, 5.66, 3.21, INKSTONE if i % 2 == 1 else LACQUER, FE, Vector3(-24, 0, 0))
			for j in 5:
				var hue := LACQUER if (i + j) % 2 == 0 else IRON_SHADE
				box((j - 2) * w * 0.18, y, z + 1.37, w * 0.17, 4.49, 1.61, hue, FE, Vector3(-23, 0, 0))
			box(0, y - 2.07, z + 2.71, w * 0.96, 0.72, 1.66, GILT if i == 1 else INKSTONE, BR)
			if i == 0 or i == 1:
				box(0, y, z + 2.31, w + 0.13, 0.88, 1.17, COPPER, BR)
				for signum: int in [-1, 1]:
					box(signum * w * 0.47, y, z + 2.34, 0.98, 4.66, 1.03, GILT, BR, Vector3(-23, 0, 0))
		box(0, -15.96, 19.08, 13.63 * span, 2.91, 3.84, MAROON, YARN)
		pop()

func _standard(s: int) -> void:
	joint(J.BODY)
	push(Vector3(s * 11.07, 35.73, -8.21), Vector3(-8, -s * 11, -s * 22))
	box(0, 15.04, 0, 1.36, 36.11, 1.46, WOOD)
	for h in [5.67, 16.48, 26.51, 31.84, 33.89]:
		box(0, h, 0, 1.92, 1.16, 2.06, GILT, BR)
	box(0, 35.29, 0, 1.07, 2.31, 1.06, HONEY, BR)
	box(s * 7.41, 31.36, 0, 16.46, 1.64, 1.58, COPPER, BR)
	for k in 8:
		box(s * (1.09 + k * 1.81), 31.66, 0, 1.58, 1.42, 1.71, GILT, BR)
	box(s * 15.47, 32.04, 0, 1.39, 3.41, 1.86, GILT, BR)
	box(s * 16.34, 33.36, 0, 2.21, 1.07, 1.51, HONEY, BR)
	joint(J.ENSIGN, Vector3(0, 30.31, 0))
	box(s * 7.37, 19.36, 0, 13.24, 22.76, 0.87, WINE, YARN)
	for i in 6:
		box(s * (1.97 + i * 2.16), 18.44, 0.13, 2.09, 23.88 + 1.34 * (i % 2), 0.91, BRICK if i % 3 else WINE, YARN)
	for face: int in [-1, 1]:
		motif(CLOUD, Vector3(s * 7.37, 23.54, face * 0.86), 0.86, 0.56, GLINT, BR)
		box(s * 7.37, 11.04, face * 0.67, 12.98, 0.91, 0.34, GILT, BR)
	for i in 3:
		var y := 29.96 - i * 6.36
		joint(J.BANNER, Vector3(s * 13.63, y, 0))
		strip([Vector3(s * 13.63, y, 0), Vector3(s * 16.37, y - 3.81, -1.51),
			Vector3(s * 17.61, y - 8.36, -4.37), Vector3(s * 20.91, y - 11.31, -5.91),
			Vector3(s * 22.81, y - 14.46, -8.71), Vector3(s * 23.17, y - 17.94, -11.33)],
			1.84, 3.08, VERMILION_SILK if i % 2 else BRICK, YARN, 0.48)
	pop()

func _sash(s: int) -> void:
	joint(J.BODY)
	strip([Vector3(s * 12.44, 48.67, -5.57), Vector3(s * 13.41, 47.49, 6.21),
		Vector3(s * 11.42, 40.81, 11.31), Vector3(s * 9.71, 31.11, 10.27)], 3.04, 3.14, BRICK, YARN)
	strip([Vector3(s * 10.47, 50.33, -2.41), Vector3(s * 9.63, 44.67, 8.74),
		Vector3(s * 8.19, 33.71, 11.28)], 1.68, 1.79, WINE, YARN)
	joint(J.BANNER, Vector3(s * 9.71, 31.11, 10.27))
	for k in 8:
		var f := k / 7.0
		var x := s * (9.51 + 15.34 * f)
		var y := 30.29 - 11.81 * sqrt(f + 0.026)
		var z := 11.17 + 7.64 * sin(f * 2.41)
		var color := VERMILION_SILK if k % 3 == 0 else BRICK
		var tilt := Vector3(0, -s * (24 - 4 * k), s * (39 - 2 * k))
		box(x, y, z, 3.71, 5.24, 2.14, color, YARN, tilt)
		box(x + s * 1.59, y - 1.73, z + 0.11, 3.11, 0.98, 2.43, GILT, BR, tilt)
	for i in 4:
		var x := s * (16.33 + i * 1.47)
		var y := 22.74 - 0.69 * i
		box(x, y, 19.87, 1.26, 1.26, 0.57, GLINT, BR, Vector3(0, 0, 45))
	strip([Vector3(s * 3.57, 30.46, 11.61), Vector3(s * 5.41, 23.26, 18.28),
		Vector3(s * 8.61, 13.19, 22.11)], 4.86, 1.66, WINE, YARN, 0.76)
	box(s * 8.41, 13.76, 22.19, 4.11, 1.41, 1.99, GILT, BR, Vector3(0, 0, s * 13))
	for i in 2:
		var x := s * (2.17 + i * 3.41)
		strip([Vector3(x, 34.46, -9.78), Vector3(s * 6.11 + x, 27.47, -15.18),
			Vector3(s * 10.17 + x, 20.81, -18.93), Vector3(s * 18.47 + x, 15.21, -24.66),
			Vector3(s * 23.16 + x, 10.82, -24.23)], 5.77, 3.21, BRICK if i % 2 else WINE, YARN, 0.73)

func _shoulder(s: int) -> void:
	joint(J.BODY)
	push(Vector3(s * 15.21, 46.89, 1.36), Vector3(0, s * 11, -s * 21))
	mask(0, -2.71, 0, 14.51, 13.96, 16.81, 3.47, INKSTONE, FE)
	for i in 4:
		var x := s * (i * 3.19 - 3.41)
		var y := 3.61 - i * 0.61
		var z := 8.71 + i * 0.36
		box(x, y, 0, 3.41, 5.94, 13.22, IRON_SHADE if i % 2 else LACQUER, FE)
		box(x, y + 2.48, 0, 3.39, 2.71, 8.04, PLATE if i % 3 else IRON_SHADE, FE)
		for front: int in [-1, 1]:
			box(x, y + 1.17, front * 5.61, 3.39, 2.86, 4.63, IRON_SHADE if i % 2 else LACQUER, FE)
			box(x, y - 0.94, front * 7.47, 3.39, 4.12, 3.77, LACQUER, FE)
			box(x, y - 2.77, front * z, 3.42, 1.19, 1.87, GILT, BR)
		_rivet(x, y - 0.69, 9.36, 1.56, COPPER)
	for i in 3:
		box(s * 7.68, -0.46 - i * 2.64, 0, 2.36, 3.69, 13.11, BRICK if i % 2 else WINE, YARN)
		box(s * 8.76, -1.63 - i * 2.64, 0, 0.74, 0.84, 12.54, GILT, BR)
	pop()

func _buckle() -> void:
	joint(J.BODY)
	mask(0, 34.52, 12.44, 15.91, 12.67, 2.84, 3.11, COPPER, BR)
	mask(0, 34.41, 13.87, 13.84, 9.16, 1.64, 2.01, WINE)
	mask(0, 31.44, 14.37, 10.48, 8.69, 3.26, 1.84, GILT, BR)
	for s: int in [-1, 1]:
		box(s * 3.47, 32.93, 16.16, 3.16, 1.44, 1.73, HONEY, BR, Vector3(0, 0, s * 26))
		box(s * 2.61, 32.26, 16.73, 2.24, 1.43, 0.96, COPPER, BR, Vector3(0, 0, s * 11))
		box(s * 2.46, 31.91, 17.19, 1.12, 0.83, 0.66, GLINT, LIT)
		box(s * 2.01, 29.97, 16.43, 2.76, 2.62, 1.91, HONEY, BR)
	box(0, 31.13, 17.34, 2.51, 1.92, 1.87, COPPER, BR)
	box(0, 29.31, 16.84, 3.82, 1.13, 1.39, INKSTONE)
	joint(J.TASSEL, Vector3(0, 28.24, 16.47))
	ring(0, 26.17, 17.48, 1.79, 0.97, 1.27, JADE, GEM)
	box(0, 23.68, 18.06, 1.44, 2.41, 1.71, GILT, BR)
	for i in 5:
		box((i - 2) * 0.68, 20.71, 19.14, 0.74, 5.27, 0.98, BRICK if i % 2 else VERMILION_SILK,
			YARN, Vector3(-21, 0, (i - 2) * 3.4))

func _arm(s: int) -> void:
	var root := Vector3(s * 15.51, 44.34, 2.18)
	var elbow := Vector3(s * 19.67, 36.14, 5.04)
	var hand := Vector3(s * 24.06, 33.23 if s < 0 else 36.92, 14.47)
	joint(J.MACE if s < 0 else J.FIST, root)
	link(root, elbow, 10.39, 9.76, MAROON)
	link(elbow, hand, 8.21, 8.62, INKSTONE, FE)
	along(elbow, hand)
	for i in 3:
		var z := i * 2.73 - 2.11
		var r := 4.81 - i * 0.31
		ring(0, 0, z, r, 1.56, 2.73, IRON_SHADE if i % 2 else LACQUER, FE)
		ring(0, 0, z + 1.17, r + 0.46, 0.79, 0.91, GILT if i != 1 else INKSTONE, BR)
	pop()
	push(hand, Vector3(-11, s * 18, -s * 24))
	mask(0, 0, 0, 8.71, 8.63, 8.47, 1.87, WINE)
	for k in 4:
		var x := 1.93 * (k - 1.5)
		box(x, 1.94, 3.19, 1.89, 4.97, 4.99, BRICK, YARN)
		box(x, 3.43, 2.23, 1.76, 2.76, 4.44, VERMILION_SILK, YARN)
		box(x, -1.08, 4.13, 1.89, 2.51, 3.78, WINE, YARN, Vector3(-18, 0, 0))
	box(-s * 3.41, 0.69, 4.64, 2.72, 4.16, 3.03, VERMILION_SILK, YARN, Vector3(0, 0, -s * 27))
	pop()
	if s < 0:
		_club(hand)
	else:
		joint(J.GHOSTFIRE, root)
		for i in 10:
			var a := i * TAU / 10
			var p := hand + Vector3(cos(a) * 5.77, -1.48, sin(a) * 5.61)
			if p.z > hand.z + 4.06:
				continue
			var h := 5.12 + (i * 7 % 9) * 1.01
			var dx := 1.44 + cos(i * 1.64)
			var pts: Array[Vector3] = [p + Vector3(0, -1.44, 0), p + Vector3(0.49, 3.21, -1.06),
				p + Vector3(dx, h * 0.61 + 2.16, -1.86), p + Vector3(0.57, h + 2.47, -2.41),
				p + Vector3(dx, h + 4.01, -3.82)]
			strip(pts, 3.11, 3.26, ULTRAMARINE, GEM, 0.28)
			strip([p, p + Vector3(0.13, 3.16, 0.24),
				p + Vector3(dx, h * 0.61 + 2.01, -0.63), p + Vector3(1.17, h + 0.86, -1.84)],
				2.23, 2.14, MAGIC, LIT, 0.33)
			box(p.x, p.y - 2.17, p.z, 2.47, 3.81, 2.61, CYAN, LIT)
		for i in 5:
			box(hand.x + (i - 2) * 2.11, hand.y - 4.11 - (i % 2), hand.z + 1.44, 2.29, 2.39, 4.01, MAGIC, LIT)
		tip(hand + Vector3(0, 7.11, -1.49))

func _club(hand: Vector3) -> void:
	var axis := Vector3(-0.81, -0.48, 0.51).normalized()
	along(hand - axis, hand + axis)
	box(0, 0, 2.63, 3.73, 3.74, 23.68, INKSTONE, FE)
	for i in 9:
		mask(0, 0, -8.42 + i * 2.33, 4.37, 4.38, 1.04, 1.03, COPPER if i % 3 == 0 else LACQUER, BR)
	mask(0, 0, -8.73, 5.27, 5.21, 3.51, 1.11, GILT, BR)
	for i in 7:
		var z := 11.33 + 3.04 * i
		var w := 10.38 + i * 0.89
		mask(0, 0, z, w, w, 3.13, w * 0.27, INKSTONE if i % 2 else LACQUER, FE)
		if i in [0, 1, 6]:
			ring(0, 0, z, w * 0.53, 1.76, 1.63, GILT if i == 0 or i == 6 else COPPER, BR)
		if i in [2, 3, 4, 5]:
			for k in 4:
				push(Vector3(0, 0, z), Vector3(0, 0, k * 90 + (i % 2) * 45))
				box(0, w * 0.5 + 0.08, 0, 3.04, 2.29, 3.01, COPPER, BR, Vector3(0, 45, 0))
				box(0, w * 0.5 + 1.44, 0, 2.42, 1.83, 2.44, GILT, BR, Vector3(0, 45, 0))
				box(0, w * 0.5 + 2.91, 0, 1.39, 1.49, 1.41, HONEY, BR, Vector3(0, 45, 0))
				pop()
	mask(0, 0, 31.78, 14.09, 14.13, 3.73, 3.53, INKSTONE, FE)
	ring(0, 0, 33.78, 5.89, 0.96, 1.47, COPPER, BR)
	# The jade seal is readable from the path when the general raises his mace.
	mask(0, 0, 34.17, 9.67, 9.67, 2.26, 2.11, INKSTONE, FE)
	mask(0, 0, 35.07, 7.91, 7.91, 1.51, 1.76, JADE, GEM)
	motif(["..#..", ".#.#.", "#.#.#", ".#.#.", "..#.."], Vector3(0, 0, 36.04), 1.44, .98, GLASS_GREEN, LIT)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, i * 90))
		box(0, 6.44, 34.03, 2.18, 3.91, 3.76, GILT, BR)
		box(0, 6.24, 36.18, 1.16, 1.34, 1.08, GLINT, BR)
		pop()
	pop()

func _mask() -> void:
	joint(J.BODY)
	slab(0, 54.51, 1.16, 23.43, 15.73, 22.37, 5.44, INKSTONE)
	slab(0, 60.69, 0.11, 20.46, 9.92, 18.27, 4.12, LACQUER)
	slab(0, 63.81, -0.61, 18.67, 6.23, 14.69, 3.29, WINE)
	for i in 7:
		var x := (i - 3.0) * 2.38
		var y := 68.04 - absf(x) * 0.29
		box(x, y - 1.82, 1.16, 2.79, 4.27, 11.71, BRICK if i % 2 else WINE, YARN, Vector3(19, 0, -x * 2.31))
		box(x, y - 2.36, 6.71, 2.49, 1.41, 2.43, VERMILION_SILK, YARN, Vector3(21, 0, -x * 2.31))
		box(x, y - 3.43, 8.04, 2.57, 2.23, 1.86, COPPER, BR, Vector3(17, 0, -x * 2.31))
	slab(0, 50.86, 1.77, 22.94, 8.34, 19.77, 4.81, MAROON)
	mask(0, 54.87, 10.06, 19.24, 17.27, 8.67, 3.67, MAROON)
	mask(0, 54.03, 12.47, 17.69, 14.93, 6.64, 2.84, PERSIMMON)
	mask(0, 53.37, 14.57, 16.13, 11.89, 4.04, 2.67, BRICK)
	mask(0, 50.64, 15.61, 12.14, 7.03, 3.28, 1.57, CLAW)
	mask(0, 49.14, 16.97, 10.03, 4.53, 1.81, 1.06, INKSTONE)
	box(0, 47.81, 17.63, 6.17, 1.63, 1.41, RED)
	for i in 5:
		box((i - 2) * 1.37, 50.91, 17.94, 1.21, 1.26 + (i % 2) * 0.52, 1.37, IVORY)
	joint(J.JAW, Vector3(0, 49.17, 14.32))
	mask(0, 46.83, 15.44, 10.64, 3.13, 4.49, 0.84, COPPER, BR)
	mask(0, 46.97, 17.49, 9.42, 2.41, 2.21, 0.68, GILT, BR)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 5.41, 60.89, 12.44, 8.77, 5.53, 5.91, COPPER, BR, Vector3(0, 0, s * 22))
		box(s * 7.12, 61.97, 11.37, 6.61, 5.39, 5.62, GILT, BR, Vector3(0, 0, s * 21))
		box(s * 7.81, 54.24, 14.19, 3.87, 4.76, 4.14, CLAW, 0, Vector3(0, 0, -s * 21))
		strip([Vector3(s * 3.91, 52.66, 17.68), Vector3(s * 6.59, 53.91, 16.34),
			Vector3(s * 7.66, 52.23, 16.31), Vector3(s * 6.46, 50.83, 16.73)], 1.34, 1.01, PERSIMMON, 0, 0.73)
		strip([Vector3(s * 4.69, 50.12, 17.31), Vector3(s * 5.81, 47.73, 17.73),
			Vector3(s * 7.47, 47.31, 18.11), Vector3(s * 8.76, 48.87, 18.63),
			Vector3(s * 8.74, 51.22, 18.91)], 2.24, 2.16, IVORY, 0, 0.38)
		box(s * 2.11, 51.93, 17.31, 2.84, 2.03, 2.83, VERMILION_SILK)
		box(s * 2.21, 52.14, 18.68, 1.34, 0.84, 0.77, INKSTONE)
		push(Vector3(s * 4.47, 56.14, 15.91), Vector3(0, s * 14, s * 18))
		mask(0, 0, 0, 7.11, 4.93, 3.01, 1.04, INKSTONE)
		joint(J.GIANT_EYE)
		mask(0, -0.43, 1.37, 4.76, 3.37, 1.07, 0.84, EMBER, LIT)
		box(0, -0.48, 2.04, 2.77, 2.87, 0.73, YELLOW, HOT)
		box(-s * 0.56, -0.39, 2.53, 1.14, 2.11, 0.47, INKSTONE)
		joint(J.BODY)
		for i in 4:
			var x := s * (-2.83 + i * 2.11)
			box(x, 1.21 + i * 0.67, 2.03 - i * 0.42, 2.47, 2.08, 2.63, CLAW)
			box(x, 2.37 + i * 0.67, 2.11 - i * 0.49, 2.31, 1.54, 2.06, GILT, BR)
		pop()
		# Gilt spiral ear discs and crescent horns.
		push(Vector3(s * 10.39, 55.47, 7.81), Vector3(0, s * 36, 0))
		ring(0, 0, 0, 3.47, 1.39, 2.21, GILT, BR)
		motif([".###.", "#...#", "#.###", "#.#..", ".##.."], Vector3(0, 0, 1.23), 0.89, 0.91, COPPER, BR)
		pop()
		var antler: Array[Vector3] = [Vector3(s * 6.77, 60.47, 9.73), Vector3(s * 11.49, 62.63, 10.47),
			Vector3(s * 14.41, 66.71, 11.66), Vector3(s * 14.14, 70.77, 12.37),
			Vector3(s * 11.47, 73.01, 12.84)]
		plume(antler,[Vector2(5.87,5.74),Vector2(5.01,4.87),Vector2(3.91,3.84),Vector2(2.47,2.11),Vector2(.24,.43)],
			[COPPER,GILT,GILT,HONEY],BR)
		wedge(antler[1],antler[2]+Vector3(4.61*s,-2.47,-3.11),Vector2(2.41,3.01),Vector2(.21,.47),GILT,BR)
		for i in 4:
			var p := antler[i]
			var w := 5.42 - 1.17 * i
			box(p.x, p.y, p.z, w, w, w, COPPER if i == 0 else GILT, BR, Vector3(0, 13, s * 26))
			box(p.x, p.y + 0.38, p.z + w * 0.46, w * 0.63, w * 0.57, w * 0.39, HONEY, BR, Vector3(0, 0, 21))
		tip(antler[-1])
	mask(0, 53.66, 17.29, 3.31, 4.36, 3.02, 1.01, PERSIMMON)
	box(0, 55.64, 18.74, 1.57, 1.58, 1.03, GILT, BR, Vector3(0, 0, 45))
	mask(0, 61.94, 13.84, 8.11, 9.23, 3.56, 2.33, GILT, BR)
	ring(0, 62.11, 15.47, 3.27, 1.14, 1.87, HONEY, BR)
	mask(0, 62.13, 16.07, 4.74, 4.91, 2.77, 1.07, JADE, GEM)
	box(-0.91, 62.89, 17.56, 1.38, 1.44, 0.63, GLASS_GREEN, LIT)
	for i in 9:
		var a := (i - 4.0) / 4.0
		var anchor := Vector3(a * 8.43, 63.57 - 3.66 * absf(a), 2.34 - 0.61 * i)
		var h := 9.37 - absf(a) * 1.67 + (i % 2) * 2.31
		joint(J.MANE, anchor)
		var pts: Array[Vector3] = [anchor, anchor + Vector3(a * 1.61, h * 0.49, -3.47),
			anchor + Vector3(a * 3.31, h, -9.37), anchor + Vector3(a * 6.84, h * 0.93, -15.24),
			anchor + Vector3(a * 8.17, h * 0.61, -19.74), anchor + Vector3(a * 8.11, h * 0.34, -22.56)]
		for j in range(1,pts.size()):
			var ratio:=float(j)/float(pts.size()-1)
			wedge(pts[j-1],pts[j],Vector2(5.41,5.14)*(1.31-ratio),Vector2(5.11,4.17)*(1.07-ratio),
				BRICK if i%2==0 else WINE,YARN)
		if i % 3 == 0:
			strip([pts[1], pts[2] + Vector3(0, 1.57, 0), pts[3] + Vector3(0, 1.22, 0)],
				1.29, 1.31, VERMILION_SILK, YARN, 0.67)
		for j in 4:
			var p: Vector3 = pts[j + 1].lerp(pts[j + 2], 0.43)
			var w := 3.47 - j * 0.61
			box(p.x - 0.71, p.y + 1.06, p.z, w, w, w * 1.23, WINE if i % 2 == 0 else BRICK, YARN, Vector3(17, 0, 0))
	for s in [-1, 1]:
		for i in 3:
			var y := 57.21 - i * 4.73
			var p := Vector3(s * 8.61, y, -3.19)
			joint(J.MANE, p)
			strip([p, Vector3(s * 11.36, y + 0.54, -8.52), Vector3(s * 14.42, y + 3.62, -14.01),
				Vector3(s * 16.17, y + 1.71, -18.71), Vector3(s * 19.64, y - 1.38, -21.94)],
				4.12, 4.89, BRICK if i % 2 else WINE, YARN, 0.34)

func _paper_imp() -> void:
	joint(J.BODY)
	slab(0, 8.17, -0.29, 6.61, 6.31, 5.24, 1.28, FOLDS)
	box(0, 8.43, -2.91, 5.47, 6.34, 2.14, ASH, YARN)
	for s: int in [-1, 1]:
		joint(J.LEFT if s < 0 else J.RIGHT, Vector3(s * 1.49, 6.57, -0.67))
		push(Vector3(s * 1.49, 6.57, -0.67), Vector3(0, s * 8, s * 17))
		box(0, -1.44, 0, 3.28, 3.36, 4.06, FOLDS, YARN, Vector3(-19, 0, 0))
		box(0, -3.67, 0, 2.16, 3.41, 2.21, PAPER, YARN, Vector3(14, 0, 0))
		box(0, -5.49, 0.69, 2.76, 1.66, 3.53, FOLDS, YARN)
		box(0, -4.96, 2.19, 2.79, 1.73, 1.51, PAPER_LIGHT, YARN, Vector3(27, 0, 0))
		pop()
		joint(J.HAND_L if s > 0 else J.HAND_R, Vector3(s * 2.64, 10.31, 0.31))
		var p := Vector3(s * 2.71, 10.77, 0.61)
		strip([p, p + Vector3(s * 2.43, -0.74, 0), p + Vector3(s * 4.41, 0.71, 0.71),
			p + Vector3(s * 6.17, -0.26, 0.94)], 2.47, 2.28, PAPER, YARN, 0.64)
		box(s * 8.41, 10.48, 1.57, 2.71, 1.67, 2.54, FOLDS, YARN, Vector3(0, 0, -s * 17))
		box(s * 9.72, 9.47, 2.14, 2.49, 1.13, 1.79, PAPER_LIGHT, YARN, Vector3(0, 0, -s * 41))
		box(s * 8.41, 9.33, 2.61, 0.93, 1.89, 1.06, FOLDS, YARN)
		joint(J.STREAMER, Vector3(s * 2.71, 11.41, -2.07))
		strip([Vector3(s * 2.71, 11.41, -2.07), Vector3(s * 3.68, 10.41, -5.87),
			Vector3(s * 4.17, 12.31, -8.09), Vector3(s * 6.06, 11.91, -10.76),
			Vector3(s * 7.16, 10.36, -12.86)], 0.69, 1.41, BRICK, YARN, 0.67)
	joint(J.TALISMAN, Vector3(0, 11.41, 1.27))
	push(Vector3(0, 13.14, -1.43), Vector3(41, 0, 0))
	box(0, 0, 0, 8.66, 7.31, 0.83, FOLDS, YARN)
	box(0, -0.69, -0.74, 7.21, 2.11, 0.88, PAPER, YARN)
	for s in [-1,1]:
		panel(Vector3(4.31*s,-2.71,-.31),Vector3(4.31*s,2.71,-.31),
			Vector3(7.74*s,-1.41,-3.41),Vector3(7.74*s,-1.41,-3.41),.41,PAPER_LIGHT,YARN)
		wedge(Vector3(3.61*s,1.71,0),Vector3(6.17*s,5.11,-.87),Vector2(2.14,.91),Vector2(.14,.17),BRICK,YARN)
	pop()
	push(Vector3(0, 11.83, 2.83), Vector3(-21, 0, 0))
	box(0, 0, 0, 8.76, 11.21, 0.97, PAPER, YARN)
	for s: int in [-1, 1]:
		box(s * 3.81, 0, 0.54, 0.24, 10.21, 0.22, BRICK)
		box(0, s * 5.01, 0.57, 7.87, 0.24, 0.23, BRICK)
		box(s * 1.69, -0.23, 0.73, 3.57, 1.91, 0.67, INK_BLACK, 0, Vector3(0, 0, s * 19))
		box(s * 1.69, -0.47, 1.07, 1.77, 1.04, 0.46, YELLOW, HOT, Vector3(0, 0, s * 14))
	motif(["...#...", "..#.#..", ".###.#.", "##...##", "#.##..#", ".#.###.", "..##..."],
		Vector3(0, 2.71, 0.64), 0.56, 0.26, VERMILION_SILK)
	motif(["...#.....", "..#####..", ".##...##.", "#..###..#", "...#...#."],
		Vector3(0, -3.19, 0.64), 0.54, 0.26, RED)
	push(Vector3(0, -5.47, 0.11), Vector3(-34, 0, 0))
	box(0, -1.26, 0, 8.84, 2.69, 0.71, PAPER_LIGHT, YARN)
	box(0, -2.03, 0.41, 7.61, 0.31, 0.27, BRICK)
	pop()
	pop()
	joint(J.PLUME, Vector3(0, 15.26, 0.46))
	box(0, 16.63, 0.11, 0.74, 3.29, 0.76, RED)
	box(0, 18.77, 0.11, 1.87, 1.89, 1.71, VERMILION_SILK, 0, Vector3(0, 0, 45))
	box(0, 20.33, 0.11, 1.37, 1.54, 1.31, GILT, BR)
	for s in [-1, 1]:
		ring(s * 1.73, 19.06, 0, 0.97, 0.52, 0.76, BRICK, YARN, 6)
		box(s * 1.21, 17.83, 0, 0.58, 1.91, 0.74, VERMILION_SILK, YARN, Vector3(0, 0, s * 36))

func _lantern() -> void:
	joint(J.LANTERN, Vector3(0, 17.18, 0))
	for i in 8:
		var a:=PI*(.11+i*.0975)
		var b:=a+PI*.0975
		var r:=8.21*sin(a)
		var end:=8.21*sin(b)
		var y:=17.11-8.17*cos(a)
		casing(y,17.11-8.17*cos(b),r,end,1.41,BRICK if i%2==0 else VERMILION_SILK,YARN,10)
		if i>0:casing(y-.17,y+.17,r+.14,r+.14,.71,MAROON,YARN,10)
	for j in 8:
		push(Vector3.ZERO,Vector3(0,22.5+45.*j,0))
		strip([Vector3(0,10.47,4.61),Vector3(0,13.41,7.61),Vector3(0,17.11,8.51),
			Vector3(0,21.11,7.41),Vector3(0,24.11,4.41)],.41,.54,GILT,BR)
		pop()
	for s: int in [-1, 1]:
		push(Vector3(s * 3.63, 17.34, 7.24), Vector3(0, s * 16, s * 17))
		box(0, 0, 0.41, 4.91, 3.61, 1.61, WINE)
		box(0, 0, 1.21, 3.71, 2.69, 0.91, EMBER, LIT)
		box(0, 0, 1.71, 2.74, 1.91, 0.41, LEMON, HOT)
		for i in 3:
			box(s * (i * 1.93 - 1.63), 1.56 + 0.72 * i, 1.71, 2.11, 2.01, 1.41, INK_BLACK)
		pop()
		push(Vector3(s * 8.07, 18.11, 0), Vector3(0, s * 90, 0))
		motif(CLOUD, Vector3.ZERO, 0.57, 1.47, HONEY, BR)
		pop()
	push(Vector3(0, 21.74, 6.39), Vector3(-29, 0, 0))
	motif(CLOUD, Vector3.ZERO, 0.44, 0.73, GILT, BR)
	pop()
	mask(0, 14.02, 7.43, 6.44, 3.02, 1.43, 0.73, MAROON)
	motif(["#######", "#######", "##...##"], Vector3(0, 14.01, 8.34), 0.73, 0.63, YELLOW, HOT)
	for h in [9.47, 24.97]:
		slab(0, h, 0, 8.19, 1.57, 8.19, 1.64, GILT, BR)
		slab(0, h + 1.07, 0, 8.46, 0.54, 8.46, 1.99, HONEY, BR)
		slab(0, h - 1.03, 0, 7.46, 0.68, 7.46, 1.51, COPPER, BR)
	ring(0, 27.67, 0, 2.11, 0.97, 1.24, GILT, BR)
	box(0, 27.03, -1.41, 1.54, 1.17, 3.47, WINE)
	joint(J.TASSEL, Vector3(0, 10.36, 0))
	box(0, 7.47, 0, 2.86, 3.09, 2.84, WINE)
	box(0, 6.19, 0, 3.27, 1.31, 3.14, GILT, BR)
	for i in 5:
		var x := (i - 2) * 0.67
		strip([Vector3(x, 6.44, 0), Vector3(x * 1.29, 3.86, -0.71),
			Vector3(x * 1.69, 2.53, -2.31), Vector3(x * 1.81, 2.29 + (i % 2), -3.71)],
			0.78, 1.11, RED if i % 2 == 0 else VERMILION_SILK, YARN, 0.73)
	for s: int in [-1, 1]:
		joint(J.STREAMER, Vector3(s * 0.49, 26.89, -1.47))
		strip([Vector3(s * 0.49, 26.89, -1.47), Vector3(s * 1.83, 26.63, -7.36),
			Vector3(s * 3.87, 23.46, -10.11), Vector3(s * 5.76, 21.76, -12.81),
			Vector3(s * 5.31, 22.31, -16.61), Vector3(s * 6.84, 19.47, -22.13)],
			1.86, 2.11, BRICK, YARN, 0.61)
		joint(J.HAND_L if s > 0 else J.HAND_R, Vector3(s * 7.03, 15.31, 1.38))
		strip([Vector3(s * 7.03, 15.31, 1.38), Vector3(s * 10.13, 14.69, 2.38),
			Vector3(s * 11.11, 14.82, 5.64)], 1.02, 1.13, INK_BLACK)
		mask(s * 11.14, 14.91, 5.93, 2.91, 3.41, 2.47, 0.71, MAROON)
		for i in 3:
			var p := Vector3(s * (10.21 + 1.06 * i), 15.56, 6.31)
			strip([p, p + Vector3(s * 0.37, 0.69, 1.71), p + Vector3(s * 0.16, -0.73, 3.14),
				p + Vector3(s * 0.07, -2.27, 2.94)], 0.78, 0.93, MAROON, 0, 0.54)

func _stone_lion() -> void:
	var mane := Color("396779")
	joint(J.BODY)
	slab(0, 9.04, -0.74, 14.41, 9.83, 17.34, 3.47, JADE_GREY)
	slab(0, 12.91, -1.06, 12.31, 4.67, 16.29, 2.84, CELADON)
	for i in 3:
		var z := -1.46 - i * 3.15
		box(0, 13.71, z, 13.09, 2.81, 3.17, mane if i % 2 == 0 else LACQUER, FE)
		box(0, 15.04, z + 1.17, 13.18, 0.77, 1.09, GILT, BR)
		box(0, 15.42, z, 2.19, 1.26, 1.92, JADE, GEM)
		for s in [-1, 1]:
			box(s * 6.46, 11.73, z, 2.19, 4.31, 3.17, mane, FE, Vector3(0, 0, s * 21))
			box(s * 7.31, 10.11, z, 1.37, 1.27, 3.21, GILT, BR)
	joint(J.TAIL, Vector3(0, 10.27, -7.46))
	strip([Vector3(0, 10.27, -7.46), Vector3(0, 10.74, -11.61), Vector3(0, 13.83, -13.61),
		Vector3(0, 17.29, -12.47), Vector3(0, 17.63, -9.31), Vector3(0, 15.74, -8.94)],
		3.27, 3.36, mane, 0, 0.49)
	box(0, 10.73, -10.91, 3.63, 3.71, 1.48, GILT, BR)
	for s: int in [-1, 1]:
		for k: int in [-1, 1]:
			var p := Vector3(s * 5.34, 7.81, k * 5.41)
			joint(J.LEFT if s == k else J.RIGHT, p)
			mask(p.x, 5.91, p.z, 5.37, 7.36, 5.11, 1.09, JADE_GREY)
			slab(p.x, 3.81, p.z, 5.47, 1.37, 5.28, 0.86, mane)
			slab(p.x, 1.67, p.z + 0.56, 5.84, 3.01, 6.94, 0.91, CELADON)
			for j in 3:
				box(p.x + (j - 1) * 1.36, 1.32, p.z + 3.48, 1.19, 1.43, 1.98, IVORY)
	joint(J.TALISMAN, Vector3(0, 11.71, 4.87))
	mask(0, 13.21, 7.81, 16.17, 13.13, 10.36, 2.94, mane)
	mask(0, 13.39, 11.12, 13.17, 10.33, 8.27, 2.21, JADE_GREY)
	mask(0, 16.71, 10.83, 11.81, 6.09, 8.69, 1.44, CELADON)
	mask(0, 12.24, 14.41, 11.71, 4.89, 4.87, 1.32, CELADON)
	mask(0, 13.34, 16.51, 4.71, 2.71, 2.59, 0.74, mane)
	for i in 5:
		var a := (i - 2.0) * 0.64
		var p := Vector3(sin(a) * 9.03, 12.71 + cos(a) * 7.44, 8.24)
		mask(p.x, p.y, p.z, 5.13, 5.11, 6.46, 1.24, mane)
		motif([".###.", "#...#", "#.###", "#.#..", ".##.."], p + Vector3(0, 0, 3.29),
			0.71, 0.71, GILT, BR)
	box(0, 18.73, 14.17, 3.61, 3.61, 2.41, GILT, BR, Vector3(0, 0, 45))
	box(0, 18.74, 15.41, 2.26, 2.26, 1.11, JADE, GEM, Vector3(0, 0, 45))
	for s: int in [-1, 1]:
		box(s * 3.91, 15.13, 15.92, 4.37, 3.83, 2.67, INKSTONE)
		box(s * 3.83, 15.12, 17.39, 2.59, 2.29, 1.03, GLASS_GREEN, Finish.EYE)
		box(s * 3.61, 15.23, 17.99, 1.1, 1.74, .66, JADE)
		box(s * 4.19, 16.91, 16.77, 5.14, 1.44, 2.53, CELADON, 0, Vector3(0, 0, s * 19))
		box(s * 4.11, 9.66, 15.01, 1.61, 3.21, 1.77, IVORY, 0, Vector3(0, 0, -s * 11))
	for s in [-1,1]:
		var ear:=Vector3(s*7.61,17.11,8.41)
		joint(J.RUFF,ear)
		wedge(ear,ear+Vector3(s*4.41,6.11,-4.41),Vector2(5.17,5.11),Vector2(.41,.64),CELADON,0)
		for k in 3:
			var p:=ear+Vector3(s*1.17,-3.11*k,-1.17)
			plume([p,p+Vector3(s*2.71,.11,-3.41),p+Vector3(s*1.41,2.11,-8.71)],
				[Vector2(3.71,4.11),Vector2(3.41,4.31),Vector2(.34,.41)],[JADE_GREY,CELADON],0,Vector3.UP)
	joint(J.JAW, Vector3(0, 10.36, 8.92))
	mask(0, 9.51, 13.77, 10.07, 3.47, 5.81, 0.91, INKSTONE)
	mask(0, 8.47, 14.43, 8.27, 2.91, 5.11, 0.76, CELADON)
	joint(J.TASSEL, Vector3(0, 7.36, 11.26))
	box(0, 6.14, 11.26, 2.91, 3.41, 3.07, GILT, BR)
	box(0, 4.73, 11.26, 3.47, 0.96, 3.66, GLINT, BR)
	box(0, 3.94, 11.26, 1.19, 0.94, 1.22, COPPER, BR)

func _fox_fire() -> void:
	var dusk := Color("323477")
	var pearl := Color("fff9e1")
	joint(J.BODY)
	slab(0, 15.46, 0, 10.63, 10.71, 10.08, 2.27, dusk, GEM)
	slab(0, 19.47, 0.34, 9.61, 5.39, 9.37, 2.11, ULTRAMARINE, GEM)
	slab(0, 11.21, -0.57, 7.23, 5.87, 7.36, 1.83, AMETHYST, GEM)
	mask(0, 17.74, 4.78, 11.74, 8.19, 4.67, 2.18, pearl)
	mask(0, 14.53, 5.41, 6.46, 4.83, 5.61, 1.42, pearl)
	box(0, 14.37, 8.08, 1.61, 1.17, 0.77, RED)
	box(0, 20.98, 6.81, 1.87, 1.91, 1.09, RED, 0, Vector3(0, 0, 45))
	for s: int in [-1, 1]:
		joint(J.BODY)
		push(Vector3(s * 4.81, 21.14, 4.51), Vector3(-19, 0, -s * 24))
		taper(0,1.71,0,Vector2(4.71,4.11),Vector2(.31,.41),7.31,pearl,0)
		box(0, 1.81, 1.22, 1.94, 4.42, 1.31, BUTTERFLY)
		pop()
		box(s * 2.94, 17.46, 7.14, 3.51, 1.71, 0.68, dusk, 0, Vector3(0, 0, s * 26))
		box(s * 3.19, 19.54, 7.13, 1.91, 0.64, 0.74, BRICK, 0, Vector3(0, 0, s * 21))
		box(s * 4.41, 16.23, 6.87, 1.97, 0.76, 0.61, RED, 0, Vector3(0, 0, s * 29))
		for i in 3:
			var p := Vector3(s * (2.11 + i * 1.31), 16.37 - 2.71 * i, -0.51 - i * 0.63)
			joint(J.STREAMER, p)
			var h := 9.37 - 2.01 * i
			strip([p, p + Vector3(s * 3.47, 1.14, -2.44), p + Vector3(s * 4.94, h * 0.46, -4.87),
				p + Vector3(s * 3.87, h, -6.44), p + Vector3(s * 5.64, h + 2.96, -8.11)],
				3.39, 3.41, ULTRAMARINE if i % 2 else AMETHYST, GEM, 0.26)
			strip([p + Vector3(s * 1.04, 0.38, 0.71), p + Vector3(s * 5.36, h * 0.44, -3.83),
				p + Vector3(s * 4.61, h * 0.91, -5.71)], 1.61, 1.93, MAGIC, LIT, 0.37)
		joint(J.EYE, Vector3(s * 2.81, 17.49, 7.51))
		box(s * 2.81, 17.49, 7.51, 2.14, 0.86, 0.63, CYAN, HOT, Vector3(0, 0, s * 23))
	joint(J.TASSEL, Vector3(0, 10.49, 0.47))
	strip([Vector3(0, 11.67, 0), Vector3(1.13, 7.61, -1.94), Vector3(-0.81, 4.22, -3.01),
		Vector3(0.51, 2.31, -6.74)], 3.97, 4.76, MAGIC, LIT, 0.25)
	joint(J.RING)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		mask(0, 11.51 + i % 2 * 2.51, 7.24, 2.21, 2.63, 2.31, 0.47, CYAN, LIT)
		box(0, 13.36 + i % 2 * 2.51, 7.21, 1.14, 2.36, 1.07, ICE, LIT, Vector3(0, 0, -19))
		pop()

func _marionettist() -> void:
	joint(J.BODY)
	slab(0, 11.46, 0, 10.19, 11.33, 9.84, 2.41, WINE, YARN)
	slab(0, 8.29, 0, 12.61, 7.92, 11.94, 2.49, BRICK, YARN)
	slab(0, 5.41, 0, 13.61, 2.11, 12.17, 2.74, GILT, BR)
	slab(0, 11.81, 0, 11.96, 2.42, 10.94, 2.48, MAROON)
	mask(0, 17.97, 0.38, 12.44, 10.62, 11.93, 2.46, INK_BLACK)
	mask(0, 17.61, 5.24, 8.71, 8.01, 3.47, 1.86, CLAW)
	mask(0, 15.51, 6.87, 4.27, 1.61, 0.96, 0.47, WINE)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 2.31, 18.31, 7.11, 2.87, 1.71, 0.83, INK_BLACK)
		box(s * 4.36, 17.16, 6.31, 1.69, 1.63, 0.81, PERSIMMON, 0, Vector3(0, 0, 45))
		joint(J.EYE, Vector3(s * 2.31, 18.24, 7.53))
		box(s * 2.31, 18.24, 7.53, 1.37, 1.11, 0.57, YELLOW, LIT)
		joint(J.LEFT if s < 0 else J.RIGHT, Vector3(s * 3.27, 6.34, 0))
		box(s * 3.27, 3.21, 0, 2.81, 4.63, 2.93, MAROON)
		box(s * 3.27, 1.16, 0.63, 3.19, 2.16, 5.16, WOOD)
		joint(J.TASSEL, Vector3(s * 4.11, 21.53, -4.61))
		strip([Vector3(s * 4.11, 21.53, -4.61), Vector3(s * 4.74, 17.73, -6.94),
			Vector3(s * 4.17, 10.41, -9.47), Vector3(s * 5.67, 7.54, -10.38)],
			2.23, 1.81, VERMILION_SILK, YARN, 0.47)
		joint(J.CHANT, Vector3(s * 4.01, 13.71, 0))
		strip([Vector3(s * 4.01, 13.71, 0), Vector3(s * 6.61, 14.38, 2.43),
			Vector3(s * 9.28, 16.81, 4.87)], 4.34, 4.07, WINE, YARN, 0.71)
		box(s * 9.41, 16.86, 4.87, 1.98, 2.11, 2.17, CLAW)
		box(s * 9.61, 18.07, 5.06, 6.91, 0.61, 0.58, GILT, BR)
		box(s * 9.61, 18.07, 5.06, 0.61, 0.59, 5.61, COPPER, BR)
		for k in [-1, 1]:
			link(Vector3(s * 9.61 + 2.93 * k, 18.07, 5.06), Vector3(s * 9.61 + k * 1.84, 8.38, 6.47),
				0.16, 0.16, GLINT, LIT)
		var hue := JADE if s > 0 else AMETHYST
		mask(s * 9.61, 9.17, 6.16, 3.91, 3.67, 3.56, 0.77, hue)
		box(s * 9.61, 6.31, 6.11, 2.84, 2.31, 2.46, hue)
		for k in [-1, 1]:
			box(s * 9.61 + 0.86 * k, 9.41, 7.98, 0.49, 1.17, 0.49, IVORY, LIT)
			box(s * 9.61 + 0.91 * k, 4.29, 6.38, 0.89, 2.37, 1.11, WOOD, 0, Vector3(0, 0, k * 11))
			box(s * 9.61 + 1.69 * k, 7.07, 5.97, 0.93, 2.07, 1.18, WOOD, 0, Vector3(0, 0, -k * 17))
	joint(J.CREST, Vector3(0, 20.61, 0))
	casing(20.71,21.67,10.71,10.21,1.77,WINE,YARN)
	casing(21.61,24.71,10.41,5.71,1.41,OAK,0)
	casing(24.61,27.11,5.91,1.31,1.17,CEDAR,0)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 30 * i, 0))
		box(0, 24.39, 6.29, 0.56, 0.71, 9.31, GILT, BR, Vector3(33, 0, 0))
		pop()
	slab(0, 26.93, 0, 5.81, 2.73, 5.73, 1.36, WINE, YARN)
	box(0, 28.31, 0, 2.67, 2.89, 2.69, GILT, BR)

func _monk() -> void:
	var robe := Color("5b397b")
	var goldcloth := Color("e48124")
	joint(J.BODY)
	slab(0, 10.06, 0, 13.78, 12.09, 12.69, 3.33, robe, YARN)
	slab(0, 6.69, 0, 15.29, 5.64, 14.47, 3.57, SHADE, YARN)
	slab(0, 5.11, 0, 15.57, 1.26, 14.86, 3.38, goldcloth, YARN)
	slab(0, 16.41, 0, 13.41, 5.02, 12.14, 3.11, goldcloth, YARN)
	box(-0.62, 13.47, 5.43, 5.26, 14.47, 2.81, goldcloth, YARN, Vector3(0, 0, -31))
	box(-2.41, 12.17, 6.93, 0.63, 13.39, 0.73, GILT, BR, Vector3(0, 0, -31))
	slab(0, 23.74, 0.53, 15.11, 12.43, 14.34, 3.34, JADE_GREY)
	slab(0, 29.66, 0.31, 12.46, 2.41, 11.92, 2.81, CELADON)
	mask(0, 22.73, 6.54, 11.37, 8.81, 4.36, 2.27, CELADON)
	box(0, 27.44, 8.11, 1.79, 1.83, 1.43, GILT, BR, Vector3(0, 0, 45))
	box(0, 20.18, 8.91, 2.39, 0.69, 0.66, INKSTONE)
	for i in 7:
		var a := i * 0.47 - 1.41
		box(sin(a) * 7.19, 13.44 + absf(sin(a)) * 3.61, cos(a) * 7.17, 2.69, 2.76, 2.66, WOOD if i != 3 else GILT, BR)
	for s: int in [-1, 1]:
		joint(J.BODY)
		mask(s * 7.71, 22.54, 2.89, 3.21, 5.83, 3.38, 0.86, CELADON)
		ring(s * 8.01, 20.03, 4.36, 1.21, 0.61, 0.87, GILT, BR, 6)
		box(s * 2.98, 23.69, 8.97, 3.06, 0.73, 0.73, INKSTONE, 0, Vector3(0, 0, s * 13))
		box(s * 2.91, 25.01, 8.51, 3.61, 1.21, 1.12, PEARL, 0, Vector3(0, 0, s * 11))
		joint(J.LEFT if s < 0 else J.RIGHT, Vector3(s * 3.61, 5.71, 0))
		box(s * 3.61, 3.34, 0, 3.66, 5.33, 4.47, JADE_GREY)
		slab(s * 3.61, 1.41, 0.51, 5.06, 2.46, 7.14, 1.09, CELADON)
		joint(J.CHANT, Vector3(s * 5.46, 15.17, 1.04))
		var p := Vector3(9.21 if s > 0 else -2.81, 14.27 if s > 0 else 16.71, 7.61)
		strip([Vector3(s * 5.46, 15.17, 1.04), Vector3(s * 7.43, 12.89, 4.47), p], 4.26, 4.61, robe, YARN, 0.76)
		box(p.x, p.y + 0.63, p.z, 2.67, 4.13, 2.81, CELADON)
		if s > 0:
			box(9.44, 15.91, 7.77, 1.16, 24.36, 1.16, CEDAR)
			ring(9.44, 29.34, 7.77, 3.11, 0.87, 1.19, GILT, BR)
			box(9.44, 29.31, 7.77, 2.41, 2.41, 1.67, CYAN, LIT, Vector3(0, 0, 45))
			for k in [-1, 1]:
				ring(9.44 + k * 2.93, 26.73, 7.77, 1.14, 0.47, 0.78, GILT, BR, 6)
	for s in [-1,1]:
		var collar:=Vector3(4.91*s,18.61,3.41)
		joint(J.HEM,collar)
		plume([collar,Vector3(6.71*s,12.41,4.71),Vector3(9.41*s,7.31,2.71),Vector3(11.14*s,5.11,-4.11)],
			[Vector2(2.71,2.31),Vector2(2.41,3.41),Vector2(2.21,3.87),Vector2(1.17,3.67)],
			[goldcloth,robe,goldcloth],YARN,Vector3.RIGHT)
	joint(J.SIGIL, Vector3(0, 22.94, -5.31))
	ring(0, 22.94, -5.31, 10.77, 1.06, 1.38, GILT, BR, 12)
	for i in 8:
		push(Vector3(0, 22.94, -5.31), Vector3(0, 0, i * 45))
		box(0, 10.77, 0, 3.21, 3.11, 1.94, GILT, BR, Vector3(0, 0, 45))
		box(0, 10.77, 1.11, 1.63, 1.67, 0.81, CYAN, LIT, Vector3(0, 0, 45))
		pop()
