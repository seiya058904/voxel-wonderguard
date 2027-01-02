extends "res://units/foe_rig.gd"
## The winter migration. Surf, flowing banners, a living archipelago and its escort.
const SNOW := Color("fff8f2")
const CLOUD := Color("d1d6f3")
const PERIWINKLE := Color("9fb4ec")
const RIME := Color("80dfff")
const ICE := Color("d4fcff")
const SURF := Color("56c6e9")
const TIDE := Color("218ad1")
const DEEP := Color("144e8b")
const KELP := Color("0b5d70")
const NAVY := Color("232657")
const NIGHT := Color("313274")
const REEF := Color("4245a0")
const RIDGE := Color("605ebd")
const WAVE := Color("7773dc")
const LILAC := Color("d482ff")
const FADE := Color("ae86db")
const AMETHYST := Color("ad38f2")
const PLUM := Color("67198b")
const HAZE := Color("834fc1")
const VELVET := Color("50387f")
const BONE := Color("f9d3a7")
const SAND := Color("e9a877")
const BRICK := Color("b04d3d")
const POMEGRANATE := Color("94244b")
const BERRY := Color("dd2264")
const CORAL := Color("ff6961")
const TANGERINE := Color("ff8136")
const PELT := Finish.PLUSH
const GLASS := Finish.CRYSTAL
const WHORL := [
	"......###.", "....##...#", "...#..##.#", "..#..#.#.#",
	".#...#...#", ".#....###.", "..#.......", "...####...", ".......#..", ".......#.."]
const KNOT := ["...#.....#...", "..#.#...#.#..", ".#...#.#...#.", "#.....#.....#",
	".#...#.#...#.", "..#.#...#.#..", "...#.....#..."]

func make(kind: String) -> void:
	match kind:
		"mite": _puffer()
		"dash": _silversail()
		"shell": _hermit()
		"wisp": _medusa()
		"bloom": _urchin()
		"ward": _walrus()
		"boss": _leviathan()

func _leviathan() -> void:
	joint(J.BODY)
	slab(0, 21.73, -1.22, 45.81, 18.38, 45.84, 10.71, NIGHT)


	slab(0, 11.78, 1.24, 41.31, 11.82, 44.23, 9.22, PERIWINKLE, PELT)
	slab(0, 8.72, 1.36, 35.29, 8.17, 38.42, 8.78, CLOUD, PELT)
	slab(0, 6.53, 1.27, 28.38, 6.47, 31.26, 7.32, SNOW, PELT)
	for i in 20:
		push(Vector3(0, 0, -1.18), Vector3(0, i * 18, 0))
		var y := 21.63 + cos(TAU * i / 10.0) * 0.91 + cos(TAU * i / 20.0) * 3.73
		var c := REEF if i % 2 == 0 else NIGHT
		box(0, 15.64, 22.57, 7.56, 9.21, 4.31, c)
		box(0, 11.66, 21.52, 7.01, 3.61, 5.42, RIDGE)
		box(0, 9.34, 19.69, 6.81, 2.13, 4.73, PERIWINKLE)
		box(0, 7.38, 18.16, 6.71, 2.03, 3.84, CLOUD)
		box(0, 5.86, 15.73, 5.92, 1.77, 4.03, SNOW)
		if i > 1 and i < 19:
			box(0, y + 2.38, 23.12, 8.34, 6.14, 10.8, NAVY, 0, Vector3(26, 0, 0))
			box(0, y + 4.77, 23.63, 8.67, 2.41, 10.77, c, 0, Vector3(26, 0, 0))
			box(0, y + 1.98, 28.27, 8.87, 1.37, 2.16, GOLD, BR, Vector3(26, 0, 0))
			box(0, y + 2.77, 28.29, 8.58, 0.62, 1.24, HONEY, BR, Vector3(26, 0, 0))
			if i % 2 == 0:
				push(Vector3(0, y + 4.99, 25.87), Vector3(-58, 0, 0))
				motif(["..###..", ".#...#.", ".#.##..", ".#...#.", "..####."], Vector3.ZERO, 0.86, 1.17, GOLD, BR)
				pop()
				box(0, y + 1.83, 29.14, 2.54, 1.47, 1.16, COPPER, BR)
		pop()
	for s: int in [-1, 1]:
		_forelimb(s)
		_hindlimb(s)
		_spindrift(s)
	joint(J.TAIL, Vector3(0, 14.14, -19.46))
	strip([Vector3(0, 14.14, -19.46), Vector3(0, 11.74, -25.46), Vector3(0, 10.29, -31.06),
		Vector3(0, 12.29, -34.65), Vector3(0, 15.17, -37.13)], 12.26, 8.74, REEF, PELT, 0.17)
	for i in 4:
		box(0, 14.67 + (2 - i) * 1.61, -22.04 - i * 3.11, 3.36 - i * 0.47, 6.72 - i * 1.07,
			4.24 - i * 0.73, RIDGE, PELT, Vector3(-28, 0, 0))
	_leviathan_head()
	_harbour()

func _forelimb(side: int) -> void:
	joint(J.BODY)
	var root := Vector3(side * 19.97, 18.29, 10.31)
	slab(root.x, root.y, root.z, 11.87, 12.61, 13.78, 3.18, NIGHT)
	slab(root.x + side * 2.27, 20.31, root.z, 10.12, 5.92, 13.84, 3.21, RIDGE)
	joint(J.FLIPPER, root)
	push(root, Vector3(0, -side * 25, side * 9))
	# A broad sickle blade. Profile from the shoulder out, with a gold leading edge.
	var edge := [4.0, 5.5, 7.6, 9.1, 10.0, 10.3, 9.9, 9.1, 7.6, 4.9, 1.9, -2.2]
	var back := [-5.0, -6.0, -7.0, -7.4, -8.0, -8.4, -8.8, -9.0, -9.8, -10.8, -12.8, -14.1]
	for i in 12:
		var x := side * (0.8 + i * 2.61)
		var y := 0.47 - absf(4 - i) * 0.12 + maxf(0, i - 7) * 1.23
		var z := float(edge[i] + back[i]) * 0.5
		var d := float(edge[i] - back[i])
		var h := 8.64 - i * 0.54
		box(x, y - h * 0.26, z, 2.68, h * 0.6, d, BONE if i % 2 == 0 else IVORY, PELT)
		box(x, y + h * 0.01, z - 0.29, 2.76, h * 0.81, d - 0.37, REEF if i % 3 else NIGHT, PELT)
		box(x, y + h * 0.42, z - 1.01, 2.79, h * 0.46, d - 2.27, RIDGE if i % 3 else REEF, PELT)
		if i < 9:
			box(x + side * 0.27, y + h * 0.63, float(edge[i]) - 4.21, 1.71, 1.14, 2.09, WAVE, GLASS)
			box(x - side * 0.33, y + h * 0.52, float(back[i]) + 3.44, 1.81, 1.92, 2.64, REEF if i % 2 else RIDGE)
		if i > 2:
			box(x, y + h * 0.06, float(edge[i]) - 0.82, 2.71, h * 0.52, 1.73, REEF if i % 2 else RIDGE, PELT)
			box(x + 0.38, y - h * 0.33, float(edge[i]) - 0.26, 1.19, h * 0.11, 1.14, BONE, PELT)
		if i > 5:
			box(x - 0.16, y + h * 0.37, float(back[i]) + 1.32, 1.98, 0.93, 1.94, RIDGE, PELT)
	push(Vector3(side * 15.82, 4.24, -0.42), Vector3(-90, -side * 2, side * 90))
	motif(WHORL, Vector3.ZERO, 1.34, 0.85, RIME, LIT)
	pop()
	for i in 3:
		box(side * (21.31 + 2.41 * i), 3.22 + 0.45 * i, -3.12 - i * 0.91, 2.58, 1.17, 1.51, RIME, GLASS)
	pop()

func _hindlimb(s: int) -> void:
	var anchor := Vector3(s * 15.21, 12.27, -15.96)
	joint(J.FLIPPER, anchor)
	push(anchor, Vector3(0, s * 37, -s * 12))
	for i in 7:
		var x := s * (0.97 + 2.79 * i)
		var y := -i * 0.42
		var z := -i * 1.01
		var d := 10.87 - maxf(i - 3, 0) * 2.05
		box(x, y - 1.21, z, 2.87, 5.21 - 0.49 * i, d, BONE, PELT)
		box(x, y + 1.15, z - 0.33, 2.92, 5.83 - 0.59 * i, d - 1.25, REEF if i % 2 else RIDGE, PELT)
		box(x, y + 4.04 - i * 0.29, z + 0.42, 2.17, 1.22, 1.83, RIME, GLASS)
	pop()

func _spindrift(s: int) -> void:
	joint(J.BODY)
	slab(s * 8.81, 1.33, 0, 21.71, 2.57, 38.69, 5.73, DEEP, GLASS)
	slab(s * 13.11, 2.31, -2.16, 15.65, 3.53, 38.16, 4.89, TIDE, GLASS)
	for i in 9:
		var x := s * (1.12 + i * 2.31)
		var z := 19.58 + 1.69 * sin(i * 0.84)
		var h := 3.05 + 1.84 * sin(i * 1.68)
		joint(J.SURF, Vector3(x, 0, z))
		box(x, 1.29, z, 3.61, 2.53, 8.11, TIDE, GLASS)
		box(x, 1.61 + 0.36 * h, z + 1.51, 3.58, 1.17 + 0.33 * h, 4.13, SURF, GLASS)
		box(x + 0.63, 1.68 + 0.67 * h, z + 2.32, 2.53, 1.16, 2.32, RIME, GLASS)
		box(x + 0.38, 2.39 + 0.68 * h, z + 2.21, 2.36, 0.86, 1.73, ICE, GLASS)
		box(x - 0.79, 1.41 + 0.36 * h, z + 3.22, 1.77, 1.46, 1.48, RIME, GLASS)
		if i % 2 == 0:
			box(x + 0.86, 0.86, z + 4.57, 1.83, 1.41, 1.91, SURF, GLASS)
			box(x + 0.73, 1.71, z + 4.49, 1.42, 0.51, 1.41, ICE, GLASS)
	for i in 13:
		var x := s * (20.41 + 2.33 * cos(i * 2.64) + 2.71 * sin(i * 0.77))
		var z := -22.12 + i * 3.44
		var height := 3.71 + sin(i * 2.38) * 1.92 + maxf(4 - i, 0) * 1.41
		joint(J.SURF, Vector3(x, 0, z))
		box(x, 1.64, z, 5.83, 3.24, 4.19, TIDE, GLASS)
		box(x + 1.16 * s, height * 0.57, z, 4.03, height * 0.97, 4.21, SURF, GLASS)
		box(x + 1.16 * s, height + 0.56, z - 0.64, 3.77, 2.22, 3.95, RIME, GLASS)
		box(x + 1.66 * s, height + 1.47, z - 1.03, 3.29, 1.39, 3.23, SNOW, GLASS)
		box(x + s * 2.51, height * 0.68, z - 1.32, 2.16, height * 0.52, 2.47, SURF, GLASS)
		box(x + s * 2.88, height * 0.85, z - 1.54, 2.03, 1.41, 2.37, RIME, GLASS)
		box(x + s * 3.37, height + 0.42, z - 1.16, 1.54, 1.14, 1.33, SNOW, GLASS)
		if i % 3 == 0:
			joint(J.FOAM, Vector3(x, 1.62, z))
			box(x + s * 1.91, height + 4.76, z - 2.57, 1.42, 1.59, 1.33, ICE, GLASS)
			box(x + s * 3.14, height + 3.87, z - 1.18, 0.97, 1.07, 0.81, SNOW, GLASS)

func _leviathan_head() -> void:
	joint(J.BODY)
	push(Vector3(0, 21.71, 22.83), Vector3(-6, 0, 0))
	# Neck plates, temples and the stepped beak.
	for i in 4:
		var z := -5.48 + i * 2.53
		var width := 25.22 - i * 0.71
		mask(0, 0.62, z, width, 19.71 - i * 0.49, 4.21, 4.12, NIGHT if i % 2 else REEF)
		mask(0, -5.63, z, width - 1.48, 10.79, 4.13, 3.28, PERIWINKLE if i % 2 else CLOUD)
	mask(0, 1.26, 3.68, 22.98, 18.24, 11.91, 3.73, REEF, PELT)
	mask(0, 1.72, 5.77, 21.17, 16.86, 11.73, 3.43, RIDGE, PELT)
	mask(0, -4.76, 5.57, 21.63, 11.82, 10.61, 3.62, CLOUD, PELT)
	mask(0, -3.17, 9.24, 18.74, 9.91, 8.11, 2.78, PERIWINKLE, PELT)
	mask(0, -2.73, 12.39, 15.14, 6.62, 6.11, 1.94, NAVY)
	mask(0, -0.96, 13.86, 12.46, 4.72, 5.03, 1.34, CLOUD, PELT)
	mask(0, 0.39, 14.71, 6.27, 4.09, 3.39, 0.99, PERIWINKLE)
	mask(0, 1.47, 15.86, 4.51, 2.58, 2.81, 0.67, RIDGE)
	box(0, -2.97, 16.15, 7.48, 1.31, 1.23, NAVY)
	for i in 4:
		var y := 3.96 + 2.34 * i
		var z := 13.74 - i * 2.13
		box(0, y, z, 4.81 + i * 1.34, 3.81, 4.44, REEF if i % 2 == 0 else RIDGE, PELT)
		box(0, y + 0.46, z + 1.52, 2.49 + i * 1.11, 2.59, 1.41, RIDGE, PELT)
	# A dark bezel separates the ice compass from the snow shelf above it.
	push(Vector3(0, 8.84, 12.18), Vector3(-34, 0, 45))
	mask(0, 0, 0, 8.69, 8.69, 2.63, 1.22, NAVY)
	box(0, 0, 1.38, 6.93, 6.92, 1.26, GOLD, BR)
	box(0, 0, 2.17, 5.61, 5.61, 1.01, DEEP, GLASS)
	box(0, 0, 2.84, 1.29, 4.84, .85, RIME, LIT)
	box(0, 0, 2.83, 4.84, 1.29, .91, ICE, Finish.EYE)
	pop()
	box(0, 11.94, 0.52, 8.63, 3.91, 9.57, NAVY)
	box(0, 13.51, 0.11, 7.22, 2.16, 8.73, GOLD, BR)
	mask(0, 13.94, 4.01, 7.21, 5.73, 3.21, 1.14, NIGHT)
	motif([".####.", "#....#", "#.##..", "#..##.", ".####."], Vector3(0, 13.97, 5.73), 0.88, 0.71, HONEY, BR)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 1.68, 1.32, 17.22, 1.07, 0.97, 0.81, NAVY, 0, Vector3(0, 0, -s * 19))
		for i in 4:
			var x := s * (8.19 + i * 1.31)
			var z := 9.14 - i * 3.62
			box(x, -0.13, z, 4.23, 6.81, 4.89, REEF if i % 2 == 0 else NIGHT, PELT, Vector3(0, 0, -s * 14))
			box(x, 3.28, z - 0.34, 3.84, 4.87, 4.53, RIDGE if i % 2 else REEF, PELT)
			box(x - s * 0.31, -3.97, z, 3.57, 3.37, 4.01, PERIWINKLE if i % 2 else CLOUD)
		push(Vector3(s * 6.34, 4.68, 11.09), Vector3(0, s * 23, s * 12))
		mask(0, 0, 0.51, 9.13, 6.39, 4.76, 1.76, NIGHT, PELT)
		mask(0, 0, 2.48, 7.11, 4.93, 2.17, 1.39, NAVY)
		joint(J.GIANT_EYE, Vector3(0, -0.18, 3.47))
		mask(0, -0.13, 3.46, 5.45, 3.43, 0.96, 0.72, PLUM, GLASS)
		mask(-s * 0.16, 0.17, 3.98, 3.56, 3.54, 0.61, 0.68, AMETHYST, LIT)
		box(-s * 0.71, 0.27, 4.31, 1.28, 2.52, 0.44, LILAC, HOT)
		box(-s * 0.21, 0.71, 4.57, 0.82, 0.82, 0.41, SNOW, HOT)
		joint(J.BODY)
		for i in 4:
			var x := s * (-3.54 + i * 2.38)
			var y := 0.75 + i * 0.91
			box(x, y, 2.98 - i * 0.17, 2.61, 2.29, 4.24, REEF if i % 2 else RIDGE)
			box(x, y + 1.31, 3.63 - i * 0.17, 2.62, 0.84, 2.74, RIME if i == 1 or i == 2 else WAVE, GLASS)
			box(x, y + 1.59, 1.49 - i * 0.24, 2.58, 2.27, 3.07, RIDGE)
		pop()
		box(s * 5.27, -1.33, 14.17, 4.48, 3.14, 4.03, CLOUD, PELT)
		for k in 4:
			box(s * (6.52 + k * 1.23), -2.06 + k * 0.72, 13.08 - k * 1.63,
				2.43, 1.93, 2.67, PERIWINKLE if k % 2 == 1 else CLOUD, PELT)
		_tusk(s)
		for j in 3:
			var p:=Vector3(s*(5.71+j*.77),-.61-j*1.67,15.14)
			joint(J.RUFF,p)
			plume([p,p+Vector3(s*6.71,-.84,1.47),p+Vector3(s*11.17,-3.81+j,0),p+Vector3(s*14.71,-2.11,-5.71)],
				[Vector2(1.74,1.61),Vector2(1.47,1.41),Vector2(1.01,.81),Vector2(.21,.31)],
				[CLOUD,SNOW,RIME],PELT)
	joint(J.JAW, Vector3(0, -4.62, 6.31))
	mask(0, -6.34, 11.79, 13.81, 6.07, 7.62, 1.79, CLOUD, PELT)
	mask(0, -5.39, 14.97, 7.36, 3.89, 3.87, 1.07, PERIWINKLE, PELT)
	for i in 5:
		var x := (i - 2.0) * 1.89
		var h := 9.86 - absf(i - 2.0) * 1.73
		joint(J.BEARD, Vector3(x, -5.44, 14.08))
		var tint := SNOW if i % 2 == 0 else CLOUD
		box(x, -5.41 - h * 0.22, 15.28, 2.14, h * 0.47, 3.04, tint, PELT)
		box(x * 0.87, -5.41 - h * 0.64, 14.91, 1.71, h * 0.44, 2.55, tint, PELT)
		box(x * 0.73, -5.41 - h * 0.91, 14.16, 1.12, h * 0.23, 1.71, CLOUD, PELT)
	pop()

func _tusk(s: int) -> void:
	joint(J.BODY)
	var a := Vector3(s * 5.26, -1.43, 14.68)
	var b := Vector3(s * 6.28, -6.47, 16.07)
	var c := Vector3(s * 6.78, -11.76, 16.53)
	var d := Vector3(s * 6.31, -15.43, 17.36)
	var e := Vector3(s * 5.74, -17.97, 18.49)
	plume([a,b,c,d,e,e+Vector3(-s*1.44,-1.61,2.14)],
		[Vector2(4.71,4.41),Vector2(3.67,3.84),Vector2(3.17,3.11),Vector2(2.61,2.71),Vector2(1.71,1.74),Vector2(.19,.23)],
		[IVORY,IVORY,SNOW],0)
	strip([a + Vector3(0, 0.23, 1.07), b + Vector3(0, 0, 1.42), c + Vector3(0, 0, 0.83),
		d + Vector3(0, 0, 0.47)], 1.13, 0.77, SNOW, 0, 0.29)
	push(b, Vector3(-84, -s * 5, 0))
	ring(0, 0, 0, 1.88, 0.93, 3.29, COPPER, BR)
	for k in [-1, 1]:
		ring(0, 0, k * 1.36, 2.26, 0.68, 0.71, GOLD, BR)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 0, 45 * i))
		box(0, 2.34, 0, 1.23, 0.69, 1.21, HONEY, BR, Vector3(0, 45, 0))
		pop()
	pop()

func _harbour() -> void:
	joint(J.BODY)
	# A windward, stepped settlement. Vary the shelf radii so the houses retain negative space.
	slab(0, 28.77, -1.27, 48.66, 8.96, 49.34, 9.64, NAVY)
	slab(0, 33.63, -1.27, 43.37, 4.81, 43.57, 8.92, NIGHT)
	slab(0, 38.24, -1.81, 32.94, 6.11, 35.49, 8.13, REEF)
	for i in 20:
		var theta := TAU * i / 20.0
		var radius := 21.37 + cos(i * 4.9) * 1.44
		var y := 35.12 + sin(i * 2.4) * 2.13 - 2.14 * cos(2.62 * theta)
		var color: Color = [NIGHT, REEF, INDIGO_ROCK, NIGHT, REEF.lightened(0.09)][i % 5]
		push(Vector3(0, 0, -1.79), Vector3(0, i * 18, 0))
		box(0, (y + 23.03) * 0.5, radius, 7.21, y - 23.03, 6.82, color)
		for j in 3:
			var h := y - 2.63 + sin(j * 5.78 + i) * 1.21
			var run := radius + 2.71 + cos(i + j * 4.6) * 1.52
			var x := (j - 1) * 2.27
			box(x, (h + 22.07) * 0.5, run, 2.29, h - 22.07, 2.88, color.lightened(0.024 * j))
			box(x, h, run, 2.47, 1.23, 3.12, CLOUD)
			if (i + j) % 3 == 1:
				box(x, h - 1.28, run + 1.69, 1.17, 3.57, 0.94, PERIWINKLE, GLASS)
				box(x, h - 3.63, run + 1.71, 0.64, 1.67, 0.68, RIME, GLASS)
		box(0, y, radius, 7.49, 1.52, 7.02, CLOUD)
		box(0, y + 0.84, radius - 0.33, 7.32, 0.69, 6.99, SNOW)
		pop()
	for pos in [Vector3(0, 48.77, -5.41), Vector3(-9.63, 43.04, -2.97),
			Vector3(8.34, 43.27, -3.88), Vector3(0.49, 43.79, 3.16)]:
		_ice_shelf(pos)
	_ice_shelf(Vector3(0.12, 39.32, 13.29))
	_ice_shelf(Vector3(-1.16, 38.12, -15.44))
	_berg(Vector3(0, 45.57, -13.92), 5.51, 26.21, true)
	_berg(Vector3(-14.31, 36.73, -9.72), 4.68, 19.73, true)
	_berg(Vector3(13.72, 36.94, -12.87), 4.63, 22.73, true)
	_berg(Vector3(6.27, 36.13, 14.73), 3.37, 12.53, false)
	_berg(Vector3(-5.18, 36.22, 14.11), 3.26, 10.02, false)
	_berg(Vector3(23.39, 29.97, -5.66), 3.63, 13.73, false)
	_berg(Vector3(-20.62, 28.08, 7.33), 3.24, 15.09, false)
	_berg(Vector3(-4.86, 33.46, -20.76), 3.95, 12.65, false)
	_cascade(Vector3(-2.77, 40.11, 20.43), 2)
	_cascade(Vector3(21.27, 37.62, 11.41), 54)
	_cascade(Vector3(1.88, 38.12, -22.97), 182)
	_cascade(Vector3(-24.12, 35.88, -3.74), -90)
	_hall(Vector3(0.48, 49.22, -3.87), -9, 1.16, true)
	_hall(Vector3(13.86, 37.63, 8.13), 42, 0.91, false)
	_hall(Vector3(-13.23, 37.41, 8.67), -46, 0.86, false)
	_hall(Vector3(12.87, 36.51, -15.94), 137, 0.79, false)
	_hall(Vector3(-12.92, 35.03, -15.47), -139, 0.71, false)
	_jetty(Vector3(20.71, 36.84, 4.14), 71)
	_jetty(Vector3(-16.38, 36.28, 11.32), -51)
	_jetty(Vector3(-2.22, 35.11, -21.08), -177)
	for i in 8:
		var at: Vector3 = [Vector3(9.39, 42.23, -5.14), Vector3(-9.74, 43.21, -7.12),
			Vector3(-13.64, 36.52, 13.88), Vector3(19.63, 37.41, -7.78),
			Vector3(-21.83, 34.22, 0.73), Vector3(-18.03, 38.08, 4.61),
			Vector3(2.44, 34.52, -19.07), Vector3(16.02, 36.62, 14.04)][i]
		_fir(at, 0.63 + 0.21 * (i % 3))
	_banner(Vector3(8.71, 43.41, -6.23), 27, 1.0)
	_banner(Vector3(11.86, 36.06, 13.74), -73, 0.48)

const INDIGO_ROCK := Color("463973")

func _ice_shelf(at: Vector3) -> void:
	joint(J.BODY)
	push(at)
	slab(0, -6.01, 0, 15.87, 11.22, 14.63, 3.47, INDIGO_ROCK)
	slab(0, -0.41, 0, 16.22, 1.61, 15.26, 3.63, CLOUD)
	slab(0, 0.46, 0, 15.82, 0.87, 15.14, 3.27, SNOW)
	for i in 10:
		push(Vector3.ZERO, Vector3(0, i * 36, 0))
		var down := 7.51 + cos(i * 6.43) * 2.42
		var z := 7.06 + sin(i * 2.68)
		box(0, -down * 0.49, z, 4.69, down, 2.28, NIGHT if i % 3 == 0 else REEF)
		box(0, -0.44, z + 0.16, 4.94, 1.51, 2.59, SNOW)
		for j in 2:
			var h := 1.61 + 0.78 * ((j * 11 + i * 7) % 5)
			box(j * 1.63 - 0.81, -h * 0.5 - 0.52, z + 1.45, 0.98, h, 0.72, RIME, GLASS)
			box(j * 1.63 - 0.81, -h - 0.93, z + 1.46, 0.47, 1.31, 0.55, ICE, GLASS)
		pop()
	pop()

func _berg(at: Vector3, w: float, h: float, sparkle: bool) -> void:
	joint(J.BODY)
	push(at, Vector3(0, 45, -signf(at.x) * 6.5))
	box(0, h * 0.17, 0, w, h * 0.52, w, TIDE, GLASS)
	box(0, h * 0.55, 0, w * 0.89, h * 0.34, w * 0.89, SURF, GLASS)
	box(0, h * 0.78, 0, w * 0.71, h * 0.21, w * 0.71, RIME, GLASS)
	box(0, h * 0.92, 0, w * 0.44, h * 0.088, w * 0.44, RIME, LIT)
	box(0, h * 0.98, 0, w * 0.22, h * 0.062, w * 0.22, ICE, LIT)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(w * 0.39, h * 0.49, w * 0.45, w * 0.11, h * 0.48, w * 0.09, RIME, LIT)
		box(w * 0.26, h * 0.8, w * 0.37, w * 0.12, h * 0.19, w * 0.08, ICE, LIT)
		pop()
	if sparkle:
		tip(Vector3(0, h, 0))
	pop()

func _cascade(at: Vector3, angle: float) -> void:
	push(at, Vector3(0, angle, 0))
	for i in 4:
		var x := 1.11 * (i - 1.5)
		var z := 1.57 + sin(i * 2.57) * 0.47
		joint(J.BODY)
		box(x, 0.16, 0.34, 1.19, 0.97, 3.28, RIME, GLASS)
		box(x, -5.02, z, 1.14, 10.86, 1.44, SURF if i > 0 and i < 3 else TIDE, GLASS)
		joint(J.CASCADE, Vector3(x, 0.12, z))
		box(x - 0.21, -0.72, z + 0.71, 0.47, 3.14, 0.42, ICE, LIT)
		joint(J.FOAM, Vector3(x, -10, z))
		box(x, -10.12, z, 1.33, 1.47, 2.23, CLOUD, GLASS)
	pop()

func _hall(at: Vector3, angle: float, size: float, horns: bool) -> void:
	joint(J.BODY)
	push(at, Vector3(0, angle, 0))
	box(0, 1.72 * size, 0, 10.09 * size, 7.89 * size, 9.36 * size, WOOD)
	box(0, -0.14 * size, 0, 11.27 * size, 1.19 * size, 10.82 * size, CEDAR)
	for s: int in [-1, 1]:
		for side: int in [-1, 1]:
			box(s * 4.73 * size, 2.71 * size, side * 4.47 * size, 1.13 * size, 5.62 * size, 1.13 * size, SHADOW)
			box(s * 2.47 * size, 2.66 * size, side * 4.69 * size, 3.09 * size, 3.58 * size, 0.46 * size, AMBER, LIT)
			box(s * 2.47 * size, 2.71 * size, side * 4.95 * size, 2.46 * size, 2.96 * size, 0.33 * size, YELLOW, LIT)
			box(s * 2.43 * size, 2.52 * size, side * 5.17 * size, 0.29 * size, 3.11 * size, 0.24 * size, CEDAR)
			box(s * 2.43 * size, 2.65 * size, side * 5.17 * size, 2.51 * size, 0.28 * size, 0.22 * size, CEDAR)
			box(side * 5.09 * size, 2.64 * size, s * 1.93 * size, 0.41 * size, 2.81 * size, 2.41 * size, YELLOW, LIT)
		for i in 5:
			var x := s * (i * 1.32 + 0.57) * size
			var y := (10.35 - 1.13 * i) * size
			box(x, y - 0.59 * size, 0, 1.37 * size, 1.86 * size, 11.83 * size, NAVY)
			box(x, y + 0.39 * size, -0.19 * size, 1.63 * size, 1.14 * size, 11.19 * size, SNOW)
			box(x, y - 0.63 * size, 5.92 * size, 1.64 * size, 1.61 * size, 1.23 * size, CEDAR)
		if horns:
			strip([Vector3(0, 10.48, 5.61) * size, Vector3(s * 2.17, 11.31, 5.64) * size,
				Vector3(s * 3.71, 12.49, 5.73) * size, Vector3(s * 3.96, 14.41, 5.66) * size],
				0.96 * size, 0.94 * size, GOLD, BR, 0.49)
	for k in 3:
		box(0, (6.11 + k * 1.19) * size, 0, (8.19 - 2.32 * k) * size, 1.44 * size, 9.46 * size, CEDAR if k % 2 == 0 else WOOD)
	box(0, 6.78 * size, 4.83 * size, 2.78 * size, 1.87 * size, 0.47 * size, YELLOW, HOT)
	box(0, 10.37 * size, 6.11 * size, 2.29 * size, 2.43 * size, 1.51 * size, GOLD, BR, Vector3(0, 0, 45))
	box(0, 10.37 * size, 7.01 * size, 1.09 * size, 1.13 * size, 0.68 * size, WOOD, 0, Vector3(0, 0, 45))
	box(3.04 * size, 8.18 * size, -1.82 * size, 1.74 * size, 6.17 * size, 1.67 * size, BRICK)
	box(3.04 * size, 11.36 * size, -1.82 * size, 2.16 * size, 0.73 * size, 2.13 * size, CLOUD)
	pop()

func _jetty(at: Vector3, angle: float) -> void:
	joint(J.BODY)
	push(at, Vector3(0, angle, 0))
	for i in 5:
		box(0, 0, i * 1.44, 6.12, 0.71, 1.39, CEDAR if i % 2 else OAK)
	for s: int in [-1, 1]:
		box(s * 2.69, -0.43, 2.94, 0.87, 0.88, 7.27, WOOD)
		for z in [1.29, 6.23]:
			box(s * 2.74, -2.55, z, 0.72, 9.74, 0.78, WOOD)
			box(s * 2.74, 2.48, z, 0.94, 0.68, 1.03, GOLD, BR)
		box(s * 2.74, 1.88, 3.88, 0.54, 0.61, 5.41, OAK)
		link(Vector3(s * 2.69, -6.72, 1.11), Vector3(s * 2.69, 0.11, 6.23), 0.58, 0.67, CEDAR)
	box(2.73, 1.87, 7.69, 0.64, 0.71, 4.98, WOOD)
	joint(J.PLUME, Vector3(2.73, 1.88, 9.37))
	box(2.73, 0.62, 9.37, 0.31, 2.62, 0.28, GOLD, BR)
	box(2.73, -1.56, 9.37, 1.46, 2.14, 1.49, YELLOW, HOT)
	for y in [-2.82, -0.29]:
		box(2.73, y, 9.37, 1.94, 0.57, 1.88, WOOD)
	pop()

func _fir(at: Vector3, size: float) -> void:
	joint(J.BODY)
	push(at)
	box(0, 0, 0, size * 1.26, size * 6.29, size * 1.29, WOOD)
	for i in 4:
		var w := (6.69 - 1.53 * i) * size
		var y := (2.79 + i * 2.27) * size
		slab(0, y, 0, w, 2.21 * size, w, w * 0.21, KELP)
		slab(0, y + 1.09 * size, 0, w * 0.84, 1.24 * size, w * 0.81, w * 0.18, SNOW)
	pop()

func _banner(at: Vector3, angle: float, size: float) -> void:
	push(at, Vector3(0, angle, 0))
	joint(J.BODY)
	box(0, 11.57 * size, 0, 1.17 * size, 26.38 * size, 1.11 * size, WOOD)
	for y in [15.31, 23.51, 25.12]:
		box(0, y * size, 0, 1.99 * size, 0.97 * size, 2.04 * size, GOLD, BR)
	joint(J.ENSIGN, Vector3(0, 19.57 * size, 0))
	box(6.04 * size, 19.42 * size, 0, 11.74 * size, 7.39 * size, 0.82 * size, PLUM)
	for s: int in [-1, 1]:
		motif(KNOT, Vector3(6.04, 19.39, s * 0.47) * size, 0.71 * size, 0.41 * size, HONEY, BR)
		box(6.04 * size, (19.42 + 3.61 * s) * size, 0, 11.74 * size, 0.66 * size, 0.92 * size, HAZE)
		strip([Vector3(11.61, 19.39 + s * 2.36, 0) * size, Vector3(14.31, 18.31 + s * 2.47, 0.51) * size,
			Vector3(18.01, 17.81 + s * 3.11, -0.83) * size, Vector3(21.41, 19.01 + s * 3.56, 0.13) * size,
			Vector3(24.96, 18.25 + s * 3.83, 1.17) * size], 0.88 * size, 2.18 * size, PLUM, PELT, 0.27)
	pop()

func _puffer() -> void:
	for s: int in [-1, 1]:
		joint(J.LEFT if s < 0 else J.RIGHT, Vector3(s * 4.12, 2.91, 0))
		box(s * 4.12, 1.77, 0.46, 1.93, 2.53, 2.54, POMEGRANATE)
		box(s * 4.12, 0.81, 1.01, 3.24, 1.37, 3.29, BRICK)
		for i in 3: box(s * 4.12 + i - 1, 0.66, 2.49, 0.87, 1.23, 1.74, TANGERINE)
	joint(J.PUFF)
	slab(0, 9.57, 0, 16.66, 8.31, 14.93, 3.63, POMEGRANATE, PELT)
	slab(0, 10.39, 0.47, 16.23, 7.23, 15.76, 3.84, BERRY, PELT)
	slab(0, 13.91, 0.07, 14.83, 3.57, 13.68, 3.11, Color("c71958"), PELT)
	slab(0, 15.88, -0.34, 11.52, 2.51, 10.89, 2.77, BERRY, PELT)
	slab(0, 16.91, -0.31, 6.64, 1.69, 5.72, 1.31, PINK)
	slab(0, 6.63, 0.53, 14.07, 4.78, 13.76, 2.95, CORAL, PELT)
	slab(0, 5.71, 1.17, 12.01, 4.39, 13.94, 2.77, BONE, PELT)
	slab(0, 4.09, 1.14, 9.47, 3.17, 10.63, 2.11, IVORY, PELT)
	mask(0, 7.63, 7.61, 9.77, 4.31, 2.44, 1.17, IVORY, PELT)
	mask(0, 5.74, 7.79, 5.74, 2.31, 1.57, 0.68, BONE, PELT)
	mask(0, 10.26, 8.69, 4.13, 3.82, 2.21, 0.84, CORAL, PELT)
	mask(0, 10.26, 9.77, 2.41, 2.43, 0.78, 0.44, TAR)
	for s: int in [-1, 1]:
		box(s * 8.12, 10.32, 0.31, 1.66, 5.28, 6.79, BERRY, PELT)
		for j in 3:
			box(s * 6.48, 10.71 - 1.45 * j, -6.03, 1.46, 0.97, 1.54, CORAL)
		push(Vector3(s * 3.52, 12.29, 8.31), Vector3(-13, s * 18, s * 12))
		joint(J.PUFF)
		box(0, 0, 0.26, 4.29, 3.76, 2.06, POMEGRANATE)
		joint(J.PUFF_EYE)
		box(0, -0.27, 1.23, 2.93, 2.42, 0.57, YELLOW, LIT)
		box(-0.44 * s, -0.16, 1.52, 1.28, 2.13, 0.34, MAHOGANY)
		box(-0.78 * s, -0.01, 1.77, 0.64, 0.69, 0.21, SNOW, LIT)
		joint(J.PUFF)
		box(0, 1.49, 1.19, 4.58, 1.31, 1.58, POMEGRANATE, PELT, Vector3(0, 0, 8 * s))
		pop()
		box(s * 5.42, 8.53, 6.87, 1.17, 1.01, 1.61, BONE)
		box(s * 6.46, 9.57, 5.87, 0.99, 0.94, 1.23, BONE)
		joint(J.FIN, Vector3(s * 7.87, 10.71, 0.41))
		for i in 3:
			var x := s * (8.57 + i * 1.27)
			var h := 2.67 + 1.34 * i
			box(x, 10.63, -i * 0.48, 1.41, h, 1.38, CORAL, PELT)
			box(x, 10.63, -i * 0.48 + 0.61, 1.41, h * 0.67, 0.51, BONE, PELT)
			box(x, 10.63, -i * 0.48 + 0.88, 1.41, 0.44, 0.29, PINK, PELT)
	joint(J.TAIL, Vector3(0, 9.34, -6.48))
	for k in 3:
		box(0, 9.51, -8.02 - k * 1.44, 1.61, 2.37 + 1.78 * k, 1.69, CORAL if k % 2 == 0 else IVORY)
	for i in 10:
		var theta := (i + 0.5) * TAU / 10.0
		for belt in 2:
			if cos(theta) > 0.66 and belt == 0:
				continue
			var d := Vector3(sin(theta), 0.32 if belt else -0.28, cos(theta)).normalized()
			var origin := Vector3(0, 9.88, 0) + d * 7.61
			if belt == 1:
				origin.y += 1.84
				if origin.z > 5.38: continue
			_spike(origin, d, 3.37, 1.38, BONE, IVORY, J.PUFF_SPIKE)
	for i in 6:
		var theta := (i + 0.67) * TAU / 6.0
		var d := Vector3(sin(theta) * 0.51, 0.85, cos(theta) * 0.57)
		_spike(Vector3(0, 9.49, 0) + d * 7.51, d, 3.57, 1.46, BONE, IVORY, J.PUFF_SPIKE)
	_spike(Vector3(0, 17.12, -0.64), Vector3.UP, 2.37, 1.36, BONE, IVORY, J.PUFF_SPIKE)

func _spike(base: Vector3, axis: Vector3, height: float, width: float, root: Color, point: Color, part: int) -> void:
	joint(part, base)
	var tip_at:=base+axis.normalized()*height
	var shoulder:=base.lerp(tip_at,.43)
	wedge(base.lerp(tip_at,-.17),shoulder,Vector2.ONE*width*1.31,Vector2.ONE*width*.81,root)
	wedge(shoulder,tip_at,Vector2.ONE*width*.83,Vector2.ONE*width*.11,point)

func _hermit() -> void:
	joint(J.BODY)
	slab(0, 6.73, 1.26, 15.71, 6.32, 16.16, 3.26, POMEGRANATE, PELT)
	mask(0, 7.46, 6.81, 12.67, 7.25, 8.47, 2.23, RED, PELT)
	mask(0, 6.19, 10.93, 7.74, 3.79, 1.97, 0.98, BONE, PELT)
	box(0, 5.88, 12.04, 2.46, 0.52, 0.52, MAHOGANY)
	# Curved spiral shell, stepped into the rear chamber.
	joint(J.CREST, Vector3(0, 9.56, 0))
	for i in 4:
		var h := 16.04 - i * 2.01
		var r := 10.16 - i * 1.22
		var y := 11.07 - i * 0.76
		var z := 4.36 - i * 4.76
		mask(0, y, z, r * 2.0, h, 5.84, h * 0.22, VELVET if i % 2 == 0 else NIGHT)
		if i > 0:
			mask(0, y, z + 2.79, r * 2.11, h + 2.13, 1.31, h * 0.21, HAZE)
	push(Vector3(0, 8.71, -12.87), Vector3(0, 180, 0))
	mask(0, 0, 0, 10.24, 9.42, 1.79, 1.91, VELVET)
	motif(["..#####..", ".#.....#.", "#..###..#", "#.#...#.#", "#.#.#.#.#", "#.#.##..#", ".#.....#.", "..#####.."],
		Vector3(0, 0, 0.91), 0.94, 0.43, HONEY, BR)
	pop()
	mask(0, 10.31, 7.42, 18.24, 11.22, 2.66, 3.08, NAVY)
	for i in range(-4, 5):
		var theta := deg_to_rad(i * 21)
		var x := sin(theta) * 9.41
		var y := cos(theta) * 8.43
		box(x, y + 8.28, 8.76, 3.67, 2.79, 4.93, RIDGE if i % 2 else HAZE, 0, Vector3(0, 0, -21 * i))
		box(x, y + 8.31, 11.03, 3.47, 1.47, 0.93, FADE, GLASS, Vector3(0, 0, -21 * i))
		box(x * 1.13, y + 11.46, 5.39, 4.48, 1.12, 2.14, GOLD, BR, Vector3(0, 0, -21 * i))
		if i % 2 == 0:
			box(x * 1.11, y + 11.14, 6.41, 1.93, 1.88, 2.16, HONEY, BR, Vector3(0, 0, 45))
	for band in 2:
		for k in range(-2, 3):
			var axis := Vector3(k * 0.78, 1.05 - 0.2 * absf(k), -0.32 - 0.23 * band).normalized()
			var p := Vector3(0, 9.42, 2.79 - 5.73 * band) + axis * (7.72 - band)
			var h := 8.49 - absf(k) * 1.18 - band * 0.84
			var w := 4.37 - band * 0.79
			var mid:=p+axis*h*.61
			wedge(p-axis*h*.17,mid,Vector2.ONE*w*.84,Vector2.ONE*w,PLUM,GLASS)
			wedge(mid,p+axis*h*1.14,Vector2.ONE*w,Vector2.ONE*w*.071,AMETHYST,GLASS)
			link(p+Vector3.UP*.41,mid+Vector3.UP*w*.51,.61,.41,LILAC,LIT)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 3.02, 9.21, 11.38, 1.07, 5.62, 1.31, CORAL, PELT, Vector3(0, 0, -s * 9))
		mask(s * 3.31, 11.46, 11.91, 3.07, 3.41, 2.89, 0.57, CORAL, PELT)
		joint(J.EYE, Vector3(s * 3.31, 11.51, 13.42))
		box(s * 3.31, 11.47, 13.43, 1.93, 2.17, 0.53, MAHOGANY)
		box(s * 3.18, 11.47, 13.74, 0.76, 1.53, 0.46, YELLOW, LIT)
		box(s * 2.98, 11.93, 13.93, 0.57, 0.57, 0.34, SNOW)
		joint(J.CLAW_L if s < 0 else J.CLAW_R, Vector3(s * 6.63, 7.41, 6.04))
		strip([Vector3(s * 6.01, 6.21, 4.94), Vector3(s * 8.73, 7.04, 9.11),
			Vector3(s * 8.01, 6.71, 12.32)], 3.19, 3.32, RED)
		mask(s * 7.27, 6.74, 13.21, 4.66, 5.17, 5.41, 1.21, SCARLET)
		mask(s * 7.06, 7.42, 15.28, 4.69, 4.37, 3.19, 1.11, CORAL)
		strip([Vector3(s * 8.52, 7.52, 15.36), Vector3(s * 8.33, 7.01, 17.94),
			Vector3(s * 7.62, 5.69, 19.81), Vector3(s * 6.23, 5.11, 20.33)], 2.32, 2.94, SCARLET, 0, 0.44)
		strip([Vector3(s * 5.48, 7.23, 14.89), Vector3(s * 4.64, 6.42, 16.63),
			Vector3(s * 4.96, 5.91, 17.84)], 1.61, 2.07, CORAL, 0, 0.47)
		for i in 3:
			var p := Vector3(s * 6.83, 6.25, 3.32 - i * 4.21)
			joint(J.SHUFFLE, p)
			strip([p, p + Vector3(s * 3.92, 0.72, 1.97 - i * 1.37),
				p + Vector3(s * 6.37, -2.03, 2.39 - i * 2.01),
				p + Vector3(s * 7.23, -5.83, 3.18 - i * 2.01)], 2.27, 2.17, SCARLET, 0, 0.41)
			box(s * 10.69, 7.06, p.z + 1.97 - i * 1.37, 2.42, 2.26, 2.56, CORAL)

func _silversail() -> void:
	joint(J.BODY)
	var azure := Color("078694")
	var lagoon := Color("09bba8")
	mask(0, 16.91, -1.36, 7.54, 7.43, 15.33, 1.72, DEEP, GLASS)
	mask(0, 18.13, 1.74, 8.03, 5.51, 12.29, 1.63, azure, GLASS)
	slab(0, 20.11, 1.27, 6.31, 2.56, 12.74, 1.51, lagoon, GLASS)
	for i in 3:
		for s in [-1, 1]:
			box(s * 1.11, 21.42, 5.56 - i * 1.94, 2.51, 0.51, 0.81, HONEY, BR, Vector3(0, s * 25, 0))
	slab(0, 15.02, 1.49, 6.42, 4.19, 14.57, 1.61, CLOUD, PELT)
	slab(0, 14.14, 2.04, 4.04, 3.47, 12.36, 0.88, SNOW, PELT)
	mask(0, 17.24, 7.99, 5.96, 4.53, 4.96, 1.29, lagoon, GLASS)
	mask(0, 15.46, 9.31, 4.38, 2.26, 3.49, 0.57, SNOW)
	box(0, 16.28, 10.92, 2.68, 0.71, 1.08, NAVY)
	_spike(Vector3(0, 17.37, 10.23), Vector3.BACK, 6.17, 1.35, GOLD, HONEY, J.BODY)
	for k in 4:
		box(0, 20.64 + k * 0.66, -1.74 - k * 1.59, 1.71, 4.09 + k * 1.26, 1.92,
			TANGERINE if k % 2 == 0 else YELLOW, GLASS, Vector3(-31, 0, 0))
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 3.78, 16.84, 1.13, 0.93, 1.04, 13.88, HONEY, BR)
		for i in 3:
			box(s * 3.97, 18.82, 2.56 - 1.56 * i, 0.87, 2.11, 0.62, RIME, LIT, Vector3(-28, 0, 0))
		push(Vector3(s * 3.16, 18.56, 7.11), Vector3(0, s * 53, s * 7))
		joint(J.EYE)
		box(0, 0, 0.13, 2.86, 2.84, 1.59, NAVY)
		box(0.11 * s, -0.08, 1.06, 1.19, 1.63, 0.47, YELLOW, LIT)
		box(-0.43 * s, 0.47, 1.12, 0.51, 0.58, 0.43, SNOW)
		pop()
		joint(J.SAILFISH, Vector3(s * 3.73, 17.14, 2.33))
		push(Vector3(s * 3.63, 17.21, 2.84), Vector3(0, s * 34, s * 18))
		var a:=Vector3(0,0,2.71)
		var b:=Vector3(0,0,-5.44)
		for i in 5:
			var edge:=Vector3(s*(i+1)*2.41,i*.27,2.74-.11*i*i)
			var end:=Vector3(s*((i+1)*2.41+.71),i*.27,-5.91+.91*i)
			panel(a,b,end,edge,.84,lagoon if i<3 else SURF,GLASS)
			link(a,edge,.87,1.21,GOLD,BR)
			link(b,end,.67,.67,RIME,LIT)
			link(edge,end,.37,1.01,ICE,GLASS)
			a=edge
			b=end
		pop()
	joint(J.TAIL, Vector3(0, 16.47, -6.51))
	strip([Vector3(0, 16.47, -6.51), Vector3(0, 16.83, -10.27), Vector3(0, 17.61, -13.59)], 4.89, 5.16, azure, GLASS, 0.47)
	for s: int in [-1, 1]:
		plume([Vector3(0,17.41,-12.04),Vector3(0,17.91+s*2.97,-15.53),Vector3(0,17.91+s*7.11,-18.74)],
			[Vector2(3.14,2.31),Vector2(4.11,1.61),Vector2(.21,.34)],[TANGERINE,YELLOW],GLASS,Vector3.RIGHT)

func _medusa() -> void:
	var lagoon := Color("20c7cc")
	var violet := Color("7855f4")
	var rose := Color("ff72c5")
	joint(J.MEDUSA, Vector3(0, 18.17, 0))
	casing(16.,19.61,8.17,7.51,2.17,violet,GLASS)
	casing(19.61,22.51,7.51,6.61,2.74,SURF,GLASS)
	casing(22.51,25.11,6.61,4.31,3.17,lagoon,GLASS)
	casing(25.11,26.51,4.31,1.77,2.11,RIME,GLASS)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 30 * i, 0))
		var petal := HAZE if i % 2 == 0 else violet
		box(0, 17.46, 7.48, 4.56, 3.16, 2.19, petal, GLASS)
		box(0, 16.18, 7.69, 4.19, 1.28, 2.34, LILAC, LIT)
		box(0, 20.88, 7.31, 0.86, 4.54, 0.93, RIME, GLASS, Vector3(-21, 0, 0))
		box(0, 23.45, 5.82, 0.83, 2.87, 0.87, ICE, GLASS, Vector3(-37, 0, 0))
		if i % 2 == 0 and i > 0:
			box(0, 18.61, 8.51, 1.68, 1.68, 0.92, rose, LIT, Vector3(0, 0, 45))
		pop()
	joint(J.BODY)
	slab(0, 14.97, 0, 12.69, 4.87, 12.71, 2.61, NIGHT)
	mask(0, 18.67, 8.47, 8.97, 5.77, 2.31, 1.27, NIGHT)
	for s: int in [-1, 1]:
		joint(J.EYE, Vector3(s * 1.82, 19.16, 9.56))
		box(s * 1.82, 19.16, 9.56, 1.33, 2.57, 1.03, ICE, HOT)
		box(s * 3.14, 17.73, 9.47, 1.39, 0.62, 1.59, rose, LIT)
	joint(J.SIGIL, Vector3(0, 26.47, 0))
	box(0, 26.63, 0, 3.43, 1.22, 3.46, rose, LIT, Vector3(0, 45, 0))
	box(0, 27.69, 0, 1.38, 1.59, 1.32, SNOW, LIT)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, i * 45, 0))
		var x := 0.57 if i % 2 == 0 else -0.61
		var h := 7.74 + 3.81 * (i % 2)
		joint(J.TENTACLE, Vector3(0, 14.26, 4.07))
		strip([Vector3(0, 14.31, 4.09), Vector3(-x, 14.31 - h * 0.32, 4.67),
			Vector3(x, 14.31 - h * 0.67, 5.58), Vector3(x * 2.18, 14.31 - h, 5.37)],
			1.46, 1.57, SURF if i % 2 == 0 else violet, GLASS, 0.49)
		box(x * 2.18, 14.31 - h, 5.37, 1.27, 1.36, 1.23, ICE if i % 2 == 0 else rose, LIT)
		pop()
	joint(J.RING, Vector3(0, 18.14, 0))
	for i in 3:
		push(Vector3.ZERO, Vector3(0, i * 120, 0))
		strip([Vector3(-3.31, 15.52, 9.52), Vector3(0, 17.23, 10.23), Vector3(3.61, 19.21, 9.22)], 0.57, 0.61, RIME, LIT, 0.43)
		box(3.61, 19.21, 9.22, 1.16, 1.17, 1.16, ICE, HOT, Vector3(0, 0, 45))
		pop()

func _urchin() -> void:
	var violet := Color("6631a6")
	var poison := Color("84ed63")
	joint(J.BODY)
	slab(0, 11.76, -0.89, 18.54, 9.11, 17.22, 4.13, NAVY, PELT)
	slab(0, 15.02, -0.58, 17.36, 7.06, 16.72, 3.72, VELVET, PELT)
	slab(0, 18.47, -0.64, 13.38, 3.42, 13.23, 2.63, violet, PELT)
	slab(0, 7.23, -0.41, 14.09, 6.28, 13.84, 3.27, NIGHT, PELT)
	mask(0, 12.47, 7.29, 14.33, 8.61, 4.24, 2.32, violet, PELT)
	mask(0, 12.52, 8.76, 12.44, 7.13, 3.12, 1.64, NAVY)
	joint(J.JAW, Vector3(0, 9.14, 6.22))
	mask(0, 8.37, 8.27, 9.38, 2.83, 3.17, 0.87, VELVET)
	for i in 4:
		box((i - 1.5) * 1.48, 9.36, 10.07, 1.08, 1.97 - i % 2 * 0.61, 0.93, IVORY)
	for i in 3:
		var x := (i - 1) * 3.13
		var y := 12.49 + (i % 2) * 2.01
		joint(J.PUPIL, Vector3(x, y, 10.22))
		mask(x, y, 10.21, 2.58, 3.21, 0.97, 0.61, poison, LIT)
		box(x, y, 10.79, 0.93, 2.27, 0.46, PLUM)
		box(x - 0.49, y + 0.69, 11.06, 0.51, 0.57, 0.33, ICE)
	for i in 13:
		var theta := i * TAU / 13.0
		for j in 2:
			if j == 0 and cos(theta) > 0.61: continue
			var yaw := theta + 0.21 * j
			var d := Vector3(sin(yaw), 0.01 + j * 0.9, cos(yaw)).normalized()
			var p := Vector3(0, 12.63, -0.64) + d * 8.83
			var length := 4.83 + 2.71 * ((i + j) % 2)
			joint(J.QUILL, p)
			var tip_at:=p+d*length
			wedge(p-d,tip_at,Vector2(3.41,3.41),Vector2(.87,.91),violet,GLASS)
			wedge(tip_at-d*1.41,tip_at+d*.91,Vector2(1.61,1.61),Vector2(.11,.11),poison if i%3==0 else LILAC,LIT)
	for i in 3:
		var p := Vector3((i - 1) * 3.96, 19.81, 1.86 - i * 1.87)
		joint(J.CREST, p)
		var h := p.y + 0.84 + (i % 2) * 2.26
		box(p.x, p.y, p.z, 1.71, 5.18, 1.74, VELVET)
		slab(p.x, h, p.z, 4.23, 3.94, 4.31, 0.94, PINK, GLASS)
		box(p.x - 0.57, h + 0.57, p.z + 1.93, 1.26, 1.31, 0.76, BONE)
	for s: int in [-1, 1]:
		for i in 3:
			var p := Vector3(s * 5.27, 7.47, 3.57 - i * 4.16)
			joint(J.SHUFFLE, p)
			strip([p, p + Vector3(s * 3.51, 0.14, 0.61), p + Vector3(s * 5.11, -3.76, 1.14),
				p + Vector3(s * 4.77, -6.93, 2.04)], 2.76, 2.84, PLUM, PELT, 0.54)
			box(s * 10.34, 2.14, p.z + 1.42, 2.09, 1.11, 2.19, poison, GLASS)

func _walrus() -> void:
	var hide := Color("6778a3")
	var scarf := Color("be4141")
	joint(J.BODY)
	slab(0, 13.21, -0.43, 16.73, 15.81, 15.14, 3.53, NAVY, PELT)
	slab(0, 11.14, 0.29, 16.91, 8.83, 15.14, 3.14, hide, PELT)
	mask(0, 11.61, 6.47, 10.36, 8.71, 3.53, 1.94, PERIWINKLE, PELT)
	slab(0, 16.24, 0.21, 18.31, 3.17, 16.13, 3.74, scarf, PELT)
	slab(0, 17.79, 0.56, 17.23, 1.31, 15.89, 3.52, RED, PELT)
	mask(0, 21.64, 1.77, 16.32, 11.11, 13.44, 2.44, hide, PELT)
	slab(0, 26.18, 1.16, 16.96, 1.72, 15.46, 3.86, GOLD, BR)
	slab(0, 27.51, 1.11, 15.62, 2.19, 14.64, 3.42, DEEP)
	slab(0, 28.97, 0.81, 11.43, 2.12, 10.47, 2.67, TIDE)
	box(0, 28.34, 1.82, 1.51, 3.87, 11.22, GOLD, BR)
	box(0, 27.22, 8.17, 3.69, 3.71, 1.81, HONEY, BR, Vector3(0, 0, 45))
	box(0, 27.23, 9.16, 2.31, 2.33, 1.23, RIME, LIT, Vector3(0, 0, 45))
	mask(0, 22.11, 10.71, 4.57, 2.83, 3.16, 0.66, NAVY)
	joint(J.BANNER, Vector3(-4.37, 16.47, -5.35))
	strip([Vector3(-4.37, 16.47, -5.35), Vector3(-6.81, 15.09, -9.57),
		Vector3(-5.61, 13.36, -14.48), Vector3(-2.57, 14.48, -17.27)], 1.11, 3.91, scarf, PELT, 0.53)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 4.86, 25.13, 9.17, 4.33, 1.09, 1.42, SNOW, PELT, Vector3(0, 0, s * 21))
		joint(J.EYE, Vector3(s * 4.84, 23.47, 8.62))
		box(s * 4.84, 23.47, 8.62, 2.31, 2.23, 1.56, NAVY)
		box(s * 4.48, 23.52, 9.46, 1.17, 1.47, 0.63, CYAN, LIT)
		joint(J.BODY)
		mask(s * 2.79, 20.46, 9.41, 6.06, 4.39, 4.68, 1.18, CLOUD, PELT)
		for i in 3:
			box(s * (4.62 + i * 0.43), 20.47 - i * 1.11, 11.79, 4.17 + i * 0.53, 0.46, 0.61, SNOW,
				PELT, Vector3(0, 0, s * (13 - i * 11)))
		plume([Vector3(s*3.52,19.82,10.81),Vector3(s*4.11,15.24,11.51),Vector3(s*4.11,11.21,12.14),Vector3(s*2.86,8.47,13.61)],
			[Vector2(2.87,2.74),Vector2(2.31,2.17),Vector2(1.61,1.74),Vector2(.11,.21)],[IVORY,SNOW])
		box(s * 3.92, 15.17, 11.52, 2.47, 1.09, 2.61, GOLD, BR)
		joint(J.LEFT if s < 0 else J.RIGHT, Vector3(s * 4.63, 7.28, 0))
		mask(s * 4.32, 4.03, 0.11, 6.01, 7.27, 6.23, 1.11, NIGHT)
		slab(s * 4.31, 1.71, 1.06, 6.87, 2.96, 8.64, 1.36, hide, PELT)
		for i in 3: box(s * 4.31 + (i - 1) * 1.71, 1.49, 5.12, 1.39, 1.31, 1.69, IVORY)
		joint(J.SHIELD, Vector3(s * 7.71, 16.47, -0.48))
		strip([Vector3(s * 7.71, 16.47, -0.48), Vector3(s * 10.16, 11.96, 1.67),
			Vector3(s * 9.67, 12.63, 5.49)], 4.19, 4.37, hide, PELT)
		push(Vector3(s * 10.73, 12.81, 4.66), Vector3(0, s * 41, 0))
		mask(0, 0, 0, 11.07, 13.27, 2.66, 2.77, GOLD, BR)
		mask(0, 0, 1.16, 9.71, 11.69, 1.63, 2.43, DEEP)
		box(0, 0, 2.26, 8.94, 1.22, 0.77, GOLD, BR)
		box(0, 0, 2.28, 1.17, 10.74, 0.74, GOLD, BR)
		box(0, 0, 2.64, 4.56, 4.58, 1.26, HONEY, BR, Vector3(0, 0, 45))
		box(0, 0, 3.21, 3.01, 3.03, 1.19, RIME, LIT, Vector3(0, 0, 45))
		pop()
