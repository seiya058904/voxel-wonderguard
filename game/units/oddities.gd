extends "res://units/tower_rig.gd"
## Travelling curiosities. The family keeps the same gameplay and hardpoint
## contract, but their craft, silhouettes and gestures are individual.

const SAPPHIRE := Color("19469a")
const AZURE := Color("138acf")
const ROYAL := Color("4d3c91")
const LAPIS := Color("352559")
const INDIGO := Color("251c42")
const GLAZE := Color("fffaed")
const CLOUD := Color("c6d8ff")
const SKY := Color("73c8f2")
const VELVET := Color("762948")
const PLUM := Color("a842a0")
const FUCHSIA := Color("fc55a9")
const ROSE := Color("ff9c99")
const PEACH := Color("ffdbb1")
const MANGO := Color("ff9841")
const PUMPKIN := Color("ec6316")
const PERSIMMON := Color("cd4413")
const WINE := Color("80282e")
const COCOA := Color("7a361f")
const TEA := Color("e4b04d")
const WHEAT := Color("ffe691")
const GRASS := Color("82ac21")
const MOSS := Color("508232")
const PEAR := Color("c7d827")
const LAGOON := Color("016864")
const JADE := Color("13944f")
const BERYL := Color("17dd98")
const AQUA := Color("62ffc2")
const CITRON := Color("d9ff63")
const DRAGON := Color("ea3d34")
const FLAX := Color("e5ccb2")
const GRANITE := Color("80716b")
const SHALE := Color("594553")
const LICHEN := Color("a99c85")
const GEM := Finish.CRYSTAL
const PORC := Finish.PORCELAIN
const COSMIC := Finish.NEBULA
const PLUSH := Finish.PLUSH
const EYE := Finish.EYE
const STAR := ["...#...", "..###..", "..###..", "#######", "..###..", "..###..", "...#..."]
const SMILE := [".###.", "##.##", "#...#"]
const DAISY := ["..#..", ".###.", "##.##", ".###.", "..#.."]

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt":
			_garden(ROSE)
			_sushi()
		"mortar":
			_garden(FUCHSIA, 2)
			_astromancer()
		"frost":
			_garden(VIOLET, 1)
			_scholar()
		"arc":
			_garden(GLAZE)
			_cloud_ram()
		"sun":
			_garden(RED, 2)
			_sunbird()
		"bloom":
			_garden(CITRON, 1)
			_panda()

func _garden(bloom: Color, stones := 0) -> void:
	joint(J.BASE)
	slab(0, 1.46, 0, 28.31, 2.91, 27.76, 6.34, SHALE)
	slab(0, 3.01, 0, 27.49, 1.61, 27.69, 6.11, GRASS)
	for i in 16:
		push(Vector3.ZERO, Vector3(0, i * 22.5, 0))
		var shade: Color = [GRANITE, SHALE, GRANITE, LICHEN, GRANITE][i % 5]
		var tint: Color = [GRASS, MOSS, PEAR, GRASS, MOSS, GRASS][i % 6]
		box(0, 1.41, 13.43, 6.11, 2.77, 3.63, shade)
		box(0, 2.36, 13.51, 6.04, 1.11, 3.77, GRANITE if i % 2 else LICHEN)
		box(0, 3.34, 13.21, 6.13, 1.31, 4.07, tint)
		var h := 1.26 + 0.77 * (i % 3)
		box(-1.16, 4.21 - 0.54 * h, 15.13, 2.97, h, 0.81, GRASS if i % 3 else PEAR)
		if i % 3 == 1:
			box(0.81, 4.33, 13.51, 1.03, 1.61, 0.97, PEAR, 0, Vector3(-8, 0, -21))
			box(-0.61, 4.63, 13.47, 1.01, 2.09, 1.23, MOSS, 0, Vector3(11, 0, 17))
			box(-1.73, 4.41, 13.31, 0.76, 1.67, 0.77, GRASS)
		if i in [2, 6, 11, 14]:
			box(0, 4.43, 12.73, 0.81, 2.11, 0.89, MOSS)
			push(Vector3(0, 5.54, 12.93), Vector3(-54, 0, 21))
			box(0, 0, 0, 3.76, 1.43, 1.33, bloom)
			box(0, 0, 0.11, 1.37, 3.69, 1.27, bloom)
			box(0, 0, 0.73, 1.07, 1.11, 1.07, HONEY)
			pop()
		if (i == 5 and stones > 0) or (i == 11 and stones > 1):
			var h2 := 4.51 if i == 11 else 7.29
			box(0, 3.91 + 0.41 * h2, 11.71, 4.34, h2 * 0.91, 4.13, GRANITE)
			box(0.39, 3.94 + 0.74 * h2, 11.81, 3.77, h2 * 0.56, 3.77, LICHEN)
			box(0.59, 4.14 + h2, 11.86, 3.73, 0.73, 3.29, MOSS)
			box(-1.41, 3.83 + 0.74 * h2, 12.31, 1.33, 0.57 * h2, 2.44, GRASS)
		pop()

func _grin(center: Vector3, size: float, cheeks := true) -> void:
	push(center)
	motif(["#######", "#######", ".#####.", ".#####.", "..###.."], Vector3.ZERO,
		size * 0.71, 0.69 * size, Color("4a1227"), PLUSH)
	motif([".###.", "#####", ".###."], Vector3(0, -0.61, 0.37) * size, size * 0.61,
		0.34 * size, Color("fa5970"))
	if cheeks:
		for s in [-1, 1]:
			box(5.81 * s * size, -0.16, -0.39, 2.01 * size, size, size, ROSE)
	pop()

func _sushi() -> void:
	joint(J.BODY)
	slab(0, 4.81, 0, 15.71, 1.53, 15.44, 3.67, GOLD, BR)
	slab(0, 5.63, 0, 16.77, 1.61, 16.31, 3.81, SAPPHIRE, PORC)
	slab(0, 8.31, 0, 20.26, 4.77, 18.73, 4.33, GLAZE, PORC)
	slab(0, 12.26, 0, 22.04, 7.13, 20.86, 4.07, GLAZE, PORC)
	slab(0, 16.34, 0, 20.71, 2.18, 19.43, 3.91, GLAZE, PORC)
	for i in 16:
		push(Vector3.ZERO, Vector3(0, i * 22.5, 0))
		box(0, 6.83, 8.57, 3.81, 2.39, 2.11, SAPPHIRE, PORC, Vector3(17, 0, 0))
		box(0, 8.44, 9.34, 4.11, 1.77, 2.01, GLAZE, PORC, Vector3(16, 0, 0))
		box(0, 16.69, 9.47, 4.13, 1.84, 1.77, GLAZE, PORC, Vector3(-13, 0, 0))
		box(0, 16.21, 10.03, 4.23, 0.51, 1.21, GOLD, BR)
		box(0, 17.42, 9.44, 3.81, 0.71, 1.17, SAPPHIRE, PORC)
		box(0, 18.26, 8.83, 3.73, 1.57, 1.44, CLOUD, PORC)
		if i % 2 == 0:
			box(0, 18.31, 9.49, 1.23, 1.24, 0.39, SAPPHIRE, PORC, Vector3(0, 0, 45))
		box(0, 19.61, 8.26, 3.61, 1.39, 1.74, GOLD, BR)
		pop()
	for s: int in [-1, 1]:
		push(Vector3(0, 11.71, 0), Vector3(0, 0 if s == 1 else 180, 0))
		motif(["...........#####..", ".........##.....#.", "........#...####.#", "........#..#..##..",
			"..###...##..#.....", ".#...#...##.......", "##.##.#...###....#", "..##..###..#######",
			"#..#####...##..###", "##################"], Vector3(0, -0.61, 10.44),
			0.71, 0.41, SAPPHIRE, PORC)
		motif([".....##", "...###.", "..####.", "###..##"], Vector3(3.27, -2.49, 10.61), 0.64, 0.41, AZURE)
		box(-3.46, 2.17, 10.49, 2.76, 0.67, 0.51, SAPPHIRE, PORC)
		box(-2.26, 2.76, 10.54, 1.53, 0.54, 0.53, SAPPHIRE, PORC)
		pop()
	# Glazed loop handle on the right and a gold-edged spout opposite it.
	strip([Vector3(8.61, 15.97, -0.83), Vector3(13.84, 17.31, -0.83),
		Vector3(16.46, 16.11, -0.83), Vector3(17.34, 12.21, -0.83),
		Vector3(15.44, 9.47, -0.83), Vector3(9.11, 8.61, -0.83)], 2.23, 2.17, GLAZE, PORC)
	box(15.41, 17.03, -0.83, 1.21, 2.51, 2.54, SAPPHIRE, PORC, Vector3(0, 0, -24))
	box(14.23, 9.53, -0.83, 1.11, 2.41, 2.67, GOLD, BR, Vector3(0, 0, 28))
	strip([Vector3(-8.16, 11.21, 0.73), Vector3(-12.41, 11.63, 0.73),
		Vector3(-14.41, 14.76, 0.73), Vector3(-15.83, 18.27, 0.73),
		Vector3(-17.47, 20.04, 0.73)], 6.09, 5.87, GLAZE, PORC, 0.46)
	box(-13.53, 13.43, 0.79, 4.67, 1.43, 5.24, SAPPHIRE, PORC, Vector3(0, 0, 34))
	for s in [-1, 1]:
		push(Vector3(10.97 * s, 11.61, 0), Vector3(0, 90 * s, 0))
		for j in [-1, 1]:
			motif(["..#..", ".#.#.", "#...#", "#####"], Vector3(j * 3.16, 1.83, .11), .67, .52, SAPPHIRE, PORC)
			box(j * 3.11, -2.31, .24, 5.76, .71, .61, SAPPHIRE, PORC)
		pop()
	push(Vector3(-17.44, 20.07, 0.67), Vector3(-47, -90, 0))
	ring(0, 0, 0, 1.74, 0.83, 1.16, GOLD, BR)
	box(0, 0, 0.17, 2.43, 2.47, 0.49, INDIGO)
	pop()
	slab(0, 19.69, 0, 15.41, 2.43, 15.41, 3.19, SAPPHIRE, PORC)
	box(-10.37, 16.44, 5.67, 4.11, .77, 1.26, GOLD, BR, Vector3(0, 21, 0))
	push(Vector3(-12.16, 16.46, 6.31))
	joint(J.BELL)
	ring(0, -1.29, 0, 1.14, .54, .73, GOLD, BR)
	box(0, -2.86, 0, .49, 2.63, .61, WOOD)
	box(0, -3.89, 0, 1.91, 1.84, 1.86, GOLD, BR)
	for i in [-1, 0, 1]:
		box(.73 * i, -6.55, .1, .84, 4.11, 1.67, WINE if i == 0 else DRAGON,
			PLUSH, Vector3(0, 0, 8 * i))
	pop()
	_chef()
	_chefs_tools()

func _chef() -> void:
	joint(J.CHEF)
	var skin := PERSIMMON if path == 2 else PUMPKIN
	push(Vector3(0, -0.09, 7.63), Vector3(-16, 0, 0))
	slab(0, 24.83, 0, 16.34, 10.67, 15.47, 2.79, skin)
	slab(0, 24.47, 0.41, 15.63, 8.31, 15.11, 2.39, PUMPKIN)
	slab(0, 28.83, 0, 16.63, 7.67, 14.71, 2.87, skin)
	slab(0, 32.61, 0, 14.11, 4.04, 13.43, 3.21, skin)
	slab(0, 34.81, 0, 10.61, 1.71, 10.61, 2.44, MANGO)
	_grin(Vector3(0, 24.17, 8.16), 1.11)
	for s: int in [-1, 1]:
		push(Vector3(s * 4.49, 27.09, 8.21))
		joint(J.CHEF_EYE)
		motif(SMILE, Vector3.ZERO, 0.91, 0.84, TAR)
		pop()
	joint(J.CHEF)
	push(Vector3(0, 31.81, 0), Vector3(-4, 0, 7))
	slab(0, 0, 0, 17.87, 3.04, 16.41, 3.07, GLAZE, PLUSH)
	for i in 3:
		motif(DAISY, Vector3((i - 1) * 3.41, 0, 8.31), 0.56, 0.42, SAPPHIRE)
	for s: int in [-1, 1]:
		box(s * 8.87, 0, 0, 0.47, 1.91, 2.07, SAPPHIRE, PLUSH, Vector3(45, 0, 0))
		motif(DAISY, Vector3(s * 3.41, 0, -8.29), .51, .39, SAPPHIRE, PLUSH)
		mask(9.21 + s * 1.91, 1.67, 3.71, 4.09, 3.31, 3.46, 0.83, GLAZE, PLUSH)
		box(9.41 + s * 2.19, 2.53, 4.69, 4.39, 2.11, 1.51, CLOUD, PLUSH, Vector3(0, 0, 33))
	for j in range(2+mini(rank,3)):
		box(9.71+1.41*j, 1.71+j*.74, 3.91-j, 2.71, 1.71, 4.11, CLOUD, PLUSH, Vector3(0,0,21))
		box(10.41+1.41*j, 2.41+j*.74, 5.91-j, 1.41, 1.37, .87, SAPPHIRE)
	mask(9.01, 0.61, 5.16, 3.71, 3.37, 2.31, 0.84, GLAZE)
	pop()
	pop()
	for i in 6:
		var a := i * 60.0 + 30.0
		push(Vector3.ZERO, Vector3(0, a, 0))
		joint(J.TENTACLE, Vector3(0, 21.11, 5.91))
		var shift := (2.14 + .21*rank) * (1 if i % 2 else -1)
		strip([Vector3(0, 21.11, 5.91), Vector3(0, 21.64, 8.13), Vector3(0.27, 20.87, 10.53),
			Vector3(shift * 0.46, 18.61, 11.03), Vector3(shift, 17.54, 12.08),
			Vector3(shift * 1.56, 18.13, 13.16), Vector3(shift * 1.73, 19.44, 13.61)],
			4.33, 4.41, skin, 0, 0.34)
		for k in 3:
			var r := 1.96 - k * 0.37
			var x := shift * (0.37 + k * 0.39)
			var y := 19.21 - sin(0.51 + k * 0.96) * 2.61
			box(x, y, 12.19 + k * 0.51, r, r, 1.31, ROSE)
			box(x, y, 12.91 + k * 0.51, r * 0.46, r * 0.44, 0.44, WINE)
		pop()

func _chefs_tools() -> void:
	for s: int in [-1, 1]:
		var pivot := Vector3(s * 6.47, 22.61, 2.39)
		joint(J.CHOP, pivot)
		strip([pivot, Vector3(s * 10.31, 22.31, 3.11), Vector3(s * 12.34, 24.39, 3.71),
			Vector3(s * 12.87, 27.36, 4.07), Vector3(s * 14.26, 28.26, 4.62),
			Vector3(s * 15.71, 27.04, 5.03), Vector3(s * 15.41, 25.61, 5.17)],
			3.87, 3.93, PUMPKIN, 0, 0.46)
		for k in 3:
			box(s * 13.06, 23.83 + k * 1.41, 5.31, 1.83, 1.24, 1.33, ROSE)
			box(s * 13.17, 23.81 + k * 1.41, 5.97, 0.94, 0.71, 0.41, WINE)
		push(Vector3(s * 14.06, 27.11, 5.06), Vector3(-61, s * 21, -s * 19))
		for j in [-1, 1]:
			push(Vector3(j * .31, 0, j * .11), Vector3(0, j * 7.71, 0))
			box(0, 0, .63, 1.13, 1.14, 14.66, COCOA)
			box(0, 0, 5.87, .97, .97, 6.27, WOOD)
			box(0, 0, 9.49, .84, .84, 1.87, HONEY, BR)
			for k in 3:
				box(0, 0, -5.91 + k * .96, 1.37, 1.37, .51,
					[GLAZE, RED, GOLD][k], BR)
			pop()
		if path == 2:
			mask(0, 0, 8.71, 3.34, 4.31, 11.44, 0.93, TAR, FE)
			mask(0, 0, 9.21, 3.49, 3.66, 10.73, 1.06, GLAZE)
			box(0, 1.71, 9.29, 4.01, 1.44, 10.23, DRAGON)
			for k in 4:
				box(0, 2.44, 6.23 + 2.11 * k, 4.09, 0.56, 0.77, ROSE, 0, Vector3(0, 14, 0))
			for z in [7.47, 11.31]:
				mask(0, 0.17, z, 4.39, 5.56, 1.17, 1.09, INDIGO)
			mask(0, 0, 15.14, 3.16, 3.33, 2.39, 0.71, GOLD, BR)
			box(0, 0, 16.81, 1.77, 1.74, 2.09, WHEAT, LIT)
			for k in [-1, 1]:
				box(k * 1.97, .67, 14.61, 1.33, 1.13, 4.21, ROSE, 0, Vector3(-23, 15 * k, 0))
			tip(Vector3(0, 0, 17.76))
		elif s == -1:
			# One bite ready in the left pair from the start. Use the hand's
			# joint, so the roll and both chopsticks follow the launch socket.
			push(Vector3(0, 0, 9.76), Vector3(61, -15, 14))
			_sushi_star(DRAGON, .62)
			pop()
			tip(Vector3(0, 0, 11.07))
		else:
			# A jewel of roe held between the tips.
			box(0, 0, 9.47, 2.31, 2.34, 2.36, DRAGON if s > 0 else PUMPKIN, GEM, Vector3(0, 0, 45))
			box(-.61, .21, 10.71, .87, .91, .67, WHEAT, Finish.EYE, Vector3(0, 0, 45))
			tip(Vector3(0, 0, 11.07))
		pop()
	if rank >= 2:
		var n := 3 if path == 1 else 2 if rank == 3 else 1
		for i in n:
			var offset := i - 0.5 * (n - 1)
			push(Vector3(offset * 9.47, 40.34 + (rank - 2) * 3.73 - absf(offset) * 2.16,
				-1.61), Vector3(-14, offset * 17, 0))
			joint(J.SUSHI)
			_sushi_star(PUMPKIN if path == 0 else [DRAGON, JADE, MANGO][i])
			pop()
	if rank >= 3:
		for s: int in [-1, 1]:
			var tint := LAGOON if path == 1 else RED if path == 2 else SAPPHIRE
			push(Vector3(s * 9.81, 13.71, -6.71), Vector3(-12, 0, -s * 11))
			joint(J.BODY)
			box(0, 10.04, 0, 1.13, 26.31, 1.16, WOOD)
			box(0, 22.41, 0, 8.23, 0.97, 1.17, GOLD, BR)
			box(0, 24.03, 0, 1.69, 1.74, 1.61, HONEY, BR, Vector3(0, 0, 45))
			joint(J.SASH, Vector3(0, 22.41, 0))
			box(0, 15.76, 1.01, 6.61, 12.69, 0.66, tint, PLUSH)
			box(0, 10.23, 1.03, 6.74, 0.61, 0.83, WHEAT)
			box(0, 20.76, 1.03, 6.74, 0.61, 0.83, WHEAT)
			motif(["...#...", "..###..", ".#.#.#.", "#..#..#", "..###..", "...#..."],
				Vector3(0, 16.01, 1.43), 0.81, 0.44, PEARL)
			pop()
	if path != 0:
		joint(J.CHEF)
		slab(0, 34.11, -1.41, 14.87, 2.94, 12.81, 2.87, LAGOON if path == 1 else WINE)
		slab(0, 35.66, -1.41, 12.64, 0.83, 10.49, 2.41, GOLD, BR)
		if path == 2:
			# A giant salmon nigiri, turned across the crest and tied in kelp.
			push(Vector3(0, 37.91, -1.41), Vector3(0, -9, 0))
			mask(0, 0, 0, 10.94, 3.26, 6.29, 1.17, GLAZE)
			box(0, 1.86, 0, 11.91, 1.46, 6.87, VERMILION)
			for k in 4:
				box(-4.37 + k * 2.91, 2.59, 0, 0.91, 0.37, 6.91, ROSE, 0, Vector3(0, 11, 0))
			mask(0, 0.41, 0, 3.67, 5.11, 7.34, 0.73, INDIGO)
			pop()
		for s: int in [-1, 1]:
			strip([Vector3(0, 32.77, 7.31), Vector3(s * 3.89, 33.79, 7.61),
				Vector3(s * 7.09, 35.54, 6.84), Vector3(s * 9.03, 39.37, 5.61)],
				2.66, 2.77, GOLD, BR, 0.46)
		box(0, 33.71, 8.01, 3.79, 3.84, 1.43, HONEY, BR, Vector3(0, 0, 45))
		box(0, 33.73, 8.86, 2.36, 2.33, 1.13, BERYL if path == 1 else RED, GEM, Vector3(0, 0, 45))

func _sushi_star(filling: Color, size := 1.) -> void:
	for i in 5:
		push(Vector3.ZERO, Vector3(0, 0, i * 72))
		box(0, 2.23 * size, 0, 3.87 * size, 4.11 * size, 2.09 * size, TAR)
		box(0, 4.19 * size, 0, 2.41 * size, 2.66 * size, 1.86 * size, TAR)
		box(0, 2.31 * size, 0, 2.89 * size, 3.84 * size, 2.47 * size, GLAZE)
		box(0, 4.16 * size, 0, 1.49 * size, 1.91 * size, 2.16 * size, GLAZE)
		box(0, 5.81 * size, 0, 1.06 * size, 1.63 * size, 1.21 * size, GOLD, BR)
		pop()
	mask(0, 0, 0, 4.43 * size, 4.54 * size, 3.41 * size, 1.16 * size, filling)
	for s in [-1, 1]:
		box(s * 0.97 * size, 0, 0, 1.41 * size, 2.49 * size, 4.06 * size, ROSE if s == 1 else PEAR, PORC,
			Vector3(0, 0, s * 22))

func _astromancer() -> void:
	var silk := WINE if path == 1 else SAPPHIRE if path == 2 else ROYAL
	var lining := DRAGON if path == 1 else AZURE if path == 2 else LAPIS
	joint(J.BODY)
	for s: int in [-1, 1]:
		push(Vector3(s * 3.44, 6.17, 1.54), Vector3(0, s * 13, 0))
		slab(0, 0, 0, 5.34, 4.51, 7.16, 1.31, INDIGO, PLUSH)
		for k in 3:
			box((k - 1.0) * 1.56, -0.63, 3.27, 1.39, 2.26, 1.73, TAR, PLUSH)
		box(0, 1.71, 0, 4.86, 1.11, 5.76, HONEY, BR)
		pop()
	slab(0, 10.46, 0, 14.71, 6.36, 11.89, 2.73, GLAZE)
	slab(0, 15.47, 0, 12.66, 6.83, 10.88, 2.33, FLAX)
	slab(0, 17.96, 0, 13.21, 3.37, 11.71, 2.43, GLAZE)
	slab(0, 12.46, 0, 14.66, 1.67, 12.39, 2.66, COCOA)
	slab(0, 13.21, 0, 14.69, 0.49, 12.49, 2.73, GOLD, BR)
	for s: int in [-1, 1]:
		box(s * 3.43, 15.77, 5.76, 1.67, 7.03, 0.63, GOLD, BR, Vector3(0, 0, -s * 36))
		box(s * 2.96, 16.16, 5.84, 1.09, 6.84, 0.87, silk, PLUSH, Vector3(0, 0, -s * 36))
		box(s * 1.27, 9.57, 6.01, 1.49, 4.81, 0.91, silk, PLUSH, Vector3(0, 0, s * 9))
		box(s * 5.71, 9.26, 3.74, 2.17, 5.04, 2.71, lining, PLUSH)
		for i in 3:
			_rivet(s * 3.39, 8.14 + i * 1.49, 6.09, 0.79, GOLD)
	# Star-embroidered mantle held down by a working armillary pendant.
	for k in range(-3, 4):
		var s := k * 1.0
		var w := 2.77 + (4 - rank) * 0.06
		var reach := 2.94 + (rank - 1) * 0.41
		joint(J.SASH, Vector3(s * 1.91, 18.46, -2.93))
		strip([Vector3(s * 1.91, 18.46, -2.93), Vector3(s * 2.57, 15.87, -6.34),
			Vector3(s * reach, 11.14, -7.86), Vector3(s * reach * 1.17, 6.83 + 0.36 * absf(s), -10.11)],
			w, 1.79, silk if k % 2 == 0 else lining, PLUSH, 1.56)
		box(s * reach * 1.16, 6.74 + 0.41 * absf(s), -10.08, reach * 1.21, 1.61, 2.91, GOLD, BR)
		if k == 0:
			push(Vector3(0, 11.86, -9.51), Vector3(-23, 180, 0))
			motif(STAR, Vector3.ZERO, .93, .81, HONEY, BR)
			box(0, 0, .56, 1.86, 1.87, .81, WHEAT, LIT, Vector3(0, 0, 45))
			pop()
		elif k % 2 == 0:
			box(s * reach, 11.63, -8.91, 1.66, 1.66, 1.31, HONEY, BR, Vector3(0, 0, 45))
			box(s * reach + 1.27, 13.47, -8.17, .86, .84, .82, SKY, GEM)
			box(s * reach - .61, 9.84, -9.86, .78, .81, .94, CLOUD, GEM)
	joint(J.WHEEL, Vector3(1.66, 11.69, 7.43))
	push(Vector3(1.66, 11.69, 7.43), Vector3(-13, 0, 0))
	ring(0, 0, 0, 3.39, 0.67, 0.89, GOLD, BR, 12)
	mask(0, 0, 0, 5.03, 5.03, 4.47, 1.43, SAPPHIRE, COSMIC)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, i * 90))
		box(0, 1.81, 2.31, 0.61, 3.44, 0.81, GOLD, BR)
		box(0, 3.36, 1.17, 0.73, 0.87, 2.91, HONEY, BR)
		pop()
	_rivet(0, 0, 2.77, 1.74, GOLD)
	pop()
	joint(J.CAT_TAIL, Vector3(-4.43, 9.77, -4.04))
	strip([Vector3(-4.43, 9.77, -4.04), Vector3(-10.46, 10.01, -5.19),
		Vector3(-13.11, 12.37, -4.16), Vector3(-12.86, 16.13, -2.09),
		Vector3(-13.77, 18.77, -1.61), Vector3(-16.91, 19.16, -1.13),
		Vector3(-18.11, 17.44, -1.03), Vector3(-18.37, 15.93, -0.46)],
		3.11, 3.14, INDIGO, PLUSH, 0.73)
	for k in 3:
		box(-13.17, 13.36 + 0.86 * k, -3.91 + 0.43 * k, 3.29, 0.44, 3.34,
			ROYAL if k % 2 else GOLD, BR, Vector3(26, -7, 0))
	_cat_head()
	_spyglass(silk)
	_planetarium(silk)
	if rank >= 2:
		_starchart(silk)

func _starchart(silk: Color) -> void:
	# Broad compass rose on a pair of celestial navigation vanes.
	joint(J.BODY)
	strip([Vector3(-4.81, 15.76, -3.77), Vector3(-8.11, 22.31, -5.13),
		Vector3(-12.11, 29.21, -4.66)], 1.41, 1.46, GOLD, BR)
	push(Vector3(-12.17, 29.26, -4.71), Vector3(-11, -9, 21))
	joint(J.FLAG)
	for s: int in [-1, 1]:
		box(s * 1.64, 3.43, 0, 3.23, 12.27, 1.34, silk, COSMIC)
		box(s * 3.31, 3.41, 0, 0.81, 12.71, 1.71, GOLD, BR)
		box(s * 1.34, 9.11, 0, 2.51, 3.14, 1.37, HONEY, BR)
		box(s * 1.41, 10.81, 0, 1.27, 2.77, 1.26, WHEAT, GEM)
	ring(0, 3.47, 0.93, 2.93, 0.71, 1.19, HONEY, BR)
	motif(STAR, Vector3(0, 3.53, 1.61), 0.91, 0.77, COOL if path == 2 else YELLOW, LIT)
	box(0, -1.29, 0, 8.46, 0.86, 1.71, GOLD, BR)
	pop()

func _cat_head() -> void:
	var fur := Color("493467")
	joint(J.BODY)
	slab(0, 19.19, 0, 16.31, 2.41, 15.47, 3.31, SAPPHIRE, BR)
	slab(0, 20.33, 0, 16.64, 1.19, 15.76, 3.61, HONEY, BR)
	box(0, 18.83, 7.71, 3.97, 3.94, 1.54, GOLD, BR, Vector3(0, 0, 45))
	_rivet(0, 18.86, 8.49, 2.97, DRAGON if path != 2 else COOL)
	push(Vector3(0, 26.93, 0), Vector3(-19, 0, -4))
	joint(J.CAT)
	slab(0, 0, 0, 16.91, 10.31, 13.21, 2.76, INDIGO, PLUSH)
	slab(0, 0.44, 0.66, 16.03, 8.76, 12.43, 2.41, fur, PLUSH)
	slab(0, 5.03, -0.61, 13.56, 2.51, 9.81, 2.11, INDIGO, PLUSH)
	for s: int in [-1, 1]:
		push(Vector3(s * 5.67, 5.11, 3.46), Vector3(7, s * 14, -s * 16))
		box(0, 0.81, 0, 5.39, 4.06, 4.53, TAR, PLUSH)
		box(0, 2.74, 0, 3.44, 3.36, 3.87, INDIGO, PLUSH)
		box(0, 4.61, 0, 2.11, 3.07, 3.31, INDIGO, PLUSH)
		box(0, 5.71, .41, 1.91, 1.37, 2.71, HONEY, BR)
		box(0, 4.31, 1.71, 1.44, 1.47, 1.11, ROSE, PLUSH)
		box(0, 0.91, 2.29, 3.61, 3.41, 0.83, Color("bd485f"), PLUSH)
		box(0, 2.23, 2.07, 1.94, 3.36, 0.81, ROSE, PLUSH)
		pop()
		for i in 2:
			box(s * (6.81 + i * 0.51), -1.34 - i * 1.09, 5.89, 2.47, 0.57,
				0.67, ROYAL, PLUSH, Vector3(0, 0, s * (i * -17 + 6)))
		box(s * 0.73, 0.07, 7.01, 1.33, 0.81, 0.69, FLAX, PLUSH, Vector3(0, 0, s * 21))
		mask(s*2.14,-1.71,6.54,4.64,3.71,1.71,.91,Color("e7cece"),PLUSH)
	_grin(Vector3(0, -1.46, 7.51), 0.71, false)
	box(0, .14, 7.51, 1.41, .97, .77, ROSE)
	for s: int in [-1, 1]:
		push(Vector3(s * 4.04, 0.86, 6.97), Vector3(0, 0, 12))
		joint(J.CAT_EYE)
		motif(STAR, Vector3.ZERO, 0.77, 0.67, YELLOW, LIT)
		box(0, 0, 0.39, 1.64, 1.63, 0.54, LEMON, CORE, Vector3(0, 0, 45))
		pop()
	joint(J.CAT)
	for s: int in [-1,1]:
		for j in 3:
			strip([Vector3(s*4.61,-1.11-j*.47,6.71),Vector3(s*7.71,-.91-j*.91,5.91),
				Vector3(s*(10.11+rank*.41),.41-j*1.71,4.47)], .61, .61, HONEY, BR, .54)
		box(s*5.71,-1.44,6.94,2.61,1.41,.91,ROSE,PLUSH)
	# The visor has an open centre, with a refracting rim and glints on the dome.
	for i in range(-6, 7):
		var alpha := i * 16.0
		push(Vector3.ZERO, Vector3(0, 0, -alpha))
		box(0, 11.29, -0.71, 3.39, 0.86, 3.54, SKY if i % 3 != 0 else CLOUD, GEM)
		box(0, 11.07, 1.61, 3.29, 0.63, 2.11, CLOUD, PORC)
		if i in [-5, -1, 0, 4]:
			box(0, 10.61, 3.44, 3.11, 0.71, 2.79, ICE, GEM, Vector3(-24, 0, 0))
		if i % 2 == 0:
			box(0, 10.76, -3.13, 2.91, 0.61, 2.03, AZURE, GEM, Vector3(24, 0, 0))
		box(0, 9.07, -5.07, 2.93, .73, 3.29, SKY if i % 2 else CLOUD, GEM, Vector3(42, 0, 0))
		pop()
	# A constellation engraved across the back of the helmet, under the visor seal.
	strip([Vector3(-5.36, .71, -6.63), Vector3(-2.71, 2.06, -6.77), Vector3(-.79, .03, -6.79),
		Vector3(2.91, -.69, -6.79), Vector3(4.81, 1.54, -6.66)], .47, .43, GOLD, BR)
	for p in [Vector2(-5.36, .71), Vector2(-2.71, 2.06), Vector2(-.79, .03), Vector2(2.91, -.69), Vector2(4.81, 1.54)]:
		box(p.x, p.y, -6.88, 1.14, 1.14, .77, WHEAT, LIT, Vector3(0, 0, 45))
	ring(0, -1.01, -7.07, 6.23, .67, .87, AZURE, GEM, 12)
	for s: int in [-1, 1]:
		strip([Vector3(s * 10.87, -2.51, 0), Vector3(s * 9.36, -5.03, 0),
			Vector3(s * 6.71, -6.41, 0)], 1.37, 2.04, GOLD, BR)
		mask(s * 10.66, -2.24, 0, 2.19, 5.71, 6.13, 0.83, GOLD, BR)
		box(s * 11.71, -2.11, 0, 1.11, 3.81, 4.66, SAPPHIRE, PORC)
		box(s * 12.41, -2.11, 0, .65, 2.71, 2.69, GOLD, BR, Vector3(45, 0, 0))
		box(s * 12.83, -2.11, 0, .43, 1.47, 1.46, SKY, LIT, Vector3(45, 0, 0))
		motif(STAR, Vector3(s * 8.74, 3.44 - s * 3.16, 3.39), 0.56, 0.61, WHEAT, LIT)
	pop()

func _spyglass(silk: Color) -> void:
	push(Vector3(-5.71, 16.91, 0.61), Vector3(-13, -27, 14))
	joint(J.PAW)
	mask(0, 0, 0, 5.86, 5.84, 6.03, 1.23, silk, PLUSH)
	motif(STAR, Vector3(-2.11, 1.23, 2.93), 0.49, 0.47, HONEY)
	box(0, -2.47, 3.87, 4.37, 4.69, 4.64, GLAZE)
	mask(0, -3.04, 6.21, 4.79, 4.66, 1.11, 1.24, HONEY, BR)
	mask(0, -2.98, 7.66, 4.63, 4.57, 3.41, 1.21, INDIGO)
	push(Vector3(0.66, -2.04, 8.13), Vector3(21, 11, 0))
	mask(0, 0, 1.06, 2.17, 2.11, 7.97, 0.69, WOOD)
	mask(0, 0, 4.86, 2.81, 2.77, 4.34, 0.74, COPPER, BR)
	for k in 3:
		var w := 2.61 + k * 0.61
		mask(0, 0, -2.66 + k * 4.89, w, w, 1.16, w * 0.23, GOLD, BR)
	mask(0, 0, 7.67, 2.79, 2.71, 0.67, 0.61, SAPPHIRE, COSMIC)
	box(-0.61, 0.57, 8.04, 0.84, 0.71, 0.39, SKY, GEM)
	pop()
	pop()

func _planetarium(silk: Color) -> void:
	joint(J.ORRERY)
	mask(6.44, 17.09, 0, 6.71, 6.03, 6.83, 1.37, silk, PLUSH)
	strip([Vector3(6.37, 16.44, 0.61), Vector3(9.71, 16.76, 1.71), Vector3(11.63, 18.91, 2.36)],
		4.11, 4.43, PLUM if path == 2 else INDIGO, PLUSH)
	box(9.09, 16.69, 1.71, 1.31, 4.93, 4.91, GOLD, BR, Vector3(0, 0, 24))
	mask(12.47, 19.44, 2.23, 5.39, 5.17, 4.94, 1.11, INDIGO)
	for i in 3:
		box(10.96 + i * 1.31, 21.43, 2.54, 1.26, 2.61, 1.81, INDIGO, PLUSH)
		box(11.07 + i * 1.37, 21.91, 3.41, 0.91, 1.09, 0.61, ROSE)
	var staff_top := 32.71 + (rank - 1) * 4.49
	var centre := Vector3(13.66, staff_top, 3.11)
	box(13.66, 19.03, 2.93, 8.11, 0.91, 1.21, GOLD, BR)
	box(13.66, staff_top * 0.5 + 8.29, 3.11, 1.36, staff_top - 16.57, 1.39, GOLD, BR)
	for i in 5:
		var y := lerpf(17.13, staff_top - 5.37, i * 0.25)
		var w := 2.27 + (i % 2) * 0.94
		slab(13.66, y, 3.11, w, 1.37, w, 0.57, HONEY if i % 2 else COPPER, BR)
	push(centre, Vector3(-13, -7, 0))
	var width := 7.61 if rank == 4 else 5.41
	_world(Vector3.ZERO, width, VIOLET if path == 2 else YELLOW)
	if path == 2:
		push(Vector3.ZERO, Vector3(-77, 0, -24))
		ring(0, 0, 0, 5.73, 1.16, 1.03, FUCHSIA, GEM, 14)
		ring(0, 0, 0, 7.44, 1.09, 1.03, WHEAT, LIT, 14)
		pop()
	else:
		mask(0, 0, 0, width * 0.81, width * 0.81, width * 1.11, width * 0.23, YELLOW, LIT)
		mask(0, 0, 0, width * 0.49, width * 0.49, width * 1.16, width * 0.14, WHEAT, CORE)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, 45 * i))
			var y := width * 0.71
			box(0, y, 0, 1.97, 3.44, 2.46, GOLD, BR)
			box(0, y + 1.47, 0, 1.21, 1.39, 1.86, YELLOW, LIT)
			if path == 1:
				strip([Vector3(0, y + 1.14, 0), Vector3(1.73, y + 3.39, 0),
					Vector3(1.81, y + 5.71, 0)], 2.06, 2.11, VERMILION, LIT, 0.43)
			pop()
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, 90 * i))
		box(0, .29 * width, .57 * width, .87, width * .37, 1.36, GOLD, BR)
		box(0, .47 * width, .63 * width, 1.03, .97, .89, WHEAT, LIT, Vector3(0, 0, 45))
		pop()
	box(0, 0, .59 * width, width * .33, width * .33, 1.37, INDIGO, GEM, Vector3(0, 0, 45))
	box(0, 0, .67 * width, width * .23, width * .23, 1.34, WHEAT, CORE, Vector3(0, 0, 45))
	tip(Vector3(0, 0, .67 * width + .71))
	pop()
	var hub := centre - Vector3.UP * (7.31 + rank * 0.87)
	joint(J.SATURN, hub)
	push(hub, Vector3.ZERO)
	push(Vector3.ZERO, Vector3(-90, 0, 0))
	var radius := 5.31 + rank * 1.13
	ring(0, 0, 0, radius, 0.59, 0.71, GOLD, BR, 16)
	if rank >= 3:
		ring(0, 0, -0.11, radius + 1.67, 0.49, 0.51, SKY if path == 2 else WHEAT, LIT, 16)
	pop()
	var count := 2 if rank == 1 else 3 if rank == 2 else 4
	for i in count:
		push(Vector3.ZERO, Vector3(0, i * 360.0 / count + 9, 0))
		var h := 4.11 if i % 2 == 0 else 2.09
		box(0, 0, radius * 0.5, 0.73, 0.71, radius, GOLD, BR)
		box(0, h * 0.49, radius, 0.69, h, 0.67, GOLD, BR)
		var p := Vector3(0, h, radius)
		var tint: Color = [AZURE, DRAGON, PLUM, VERDIGRIS][i]
		_world(p, 4.91 if i == 0 else 3.37, tint)
		if i == 0:
			mask(1.13, h + 0.66, radius + 2.39, 1.97, 2.11, 0.61, 0.37, LIME)
			box(-1.17, h - 1.09, radius - 2.34, 2.27, 1.33, 0.94, BERYL)
			box(-0.46, h + 2.04, radius + 0.61, 1.91, 1.11, 2.77, GRASS)
		elif i == 1:
			box(.46, h - .41, radius + 1.49, 2.03, .71, .57, WINE, GEM)
			box(-.74, h + .49, radius - 1.51, 1.06, .89, .61, PERSIMMON, GEM)
		pop()
	pop()
	if rank >= 3:
		joint(J.CAT)
		push(Vector3(0, 36.21, -2.74), Vector3(-13, 0, 22 if path == 2 else 13))
		slab(0, 0, 0, 15.71, 1.63, 12.29, 3.41, GOLD, BR)
		slab(0, 0.96, 0, 13.87, 1.71, 10.81, 2.74, silk, PLUSH)
		for i in 5:
			var size := 9.26 - i * 1.69
			slab(-i * 0.91, 2.51 + 1.64 * i, 0, size, 2.34, size, size * 0.24,
				[INDIGO, GOLD, silk, silk, GOLD][i], PLUSH)
		motif(STAR, Vector3(-5.03, 10.41, 0.47), 0.91, 1.27, YELLOW, LIT)
		pop()

func _world(p: Vector3, width: float, pigment: Color) -> void:
	push(p)
	var w := width
	slab(0, 0, 0, w, w * 0.67, w, w * 0.21, pigment, GEM)
	slab(0, 0, 0, w * 0.71, w * 0.97, w * 0.71, w * 0.16, pigment, GEM)
	box(-0.23 * w, w * 0.29, w * 0.46, w * 0.27, w * 0.24, w * 0.21,
		pigment.lightened(0.46), GEM)
	pop()

func _scholar() -> void:
	var cover := SAPPHIRE if path == 1 else PLUM if path == 2 else RUBY
	var lining := AZURE if path == 1 else RED if path == 2 else WINE
	for s: int in [-1, 1]:
		push(Vector3(s * 5.04, 11.47, 0), Vector3(0, s * 11, s * 11))
		joint(J.BOOK)
		box(0, -2.13, 0, 3.39, 5.11, 3.61, INDIGO, PLUSH)
		slab(0, -4.69, 0, 4.63, 3.57, 5.07, 1.07, WOOD)
		slab(0, -3.51, 0, 4.96, 1.41, 5.53, 1.21, GOLD, BR)
		mask(0, -5.91, 1.43, 4.97, 3.11, 8.43, 0.97, WOOD)
		slab(0, -6.87, 1.37, 5.09, 1.34, 8.47, 1.21, SHADOW)
		box(0, -5.41, 4.31, 5.08, 1.96, 1.31, GOLD, BR, Vector3(-23, 0, 0))
		pop()
	joint(J.SCHOLAR)
	_volume(Vector3(0, 13.36, -0.31), 11.0, Vector3(21.84, 5.39, 16.29), cover)
	_volume(Vector3(0.71, 18.23, 0.04), -9.7, Vector3(20.41, 4.47, 14.67), SAPPHIRE)
	_volume(Vector3(-0.56, 22.04, 0.21), 3.3, Vector3(18.37, 3.66, 14.31), lining)
	# Field notes in a brass carrier. The forked bookmark hangs clear of the boots.
	push(Vector3(1.61, 17.74, -8.97), Vector3(6, 180, -9))
	mask(0, 0, 0, 7.76, 8.14, 1.66, 1.14, cover)
	for s in [-1, 1]:
		box(s * 2.63, .27, .66, .91, 8.93, 1.41, GOLD, BR)
		box(0, s * 3.47, .33, 7.61, 1.03, 1.66, COCOA)
		box(0, s * 3.47, 1.31, 6.36, .64, .71, HONEY, BR)
	motif(["..#..", ".#.#.", "#.#.#", ".#.#.", "..#.."], Vector3(0, .09, 1.04), 1.03, .63, WHEAT, BR)
	joint(J.FLAG, Vector3(0, -3.51, 0))
	box(0, -5.34, 0, 3.47, 4.16, .87, DRAGON, PLUSH)
	for s in [-1, 1]:
		box(s * 1.19, -7.54, 0, 1.43, 1.77, .86, DRAGON, PLUSH, Vector3(0, 0, s * 29))
	pop()
	joint(J.SCHOLAR)
	# Folded pages escaping the binding on either side of the stack.
	for s: int in [-1,1]:
		for j in range(1+mini(rank,3)):
			push(Vector3(s*9.71,17.11+j*2.17,-4.11),Vector3(-14,0,s*(7+j*11)))
			box(s*2.71,0,0,6.71,.77,7.11,PEARL)
			box(s*5.71,.21,0,.71,.54,7.34,cover)
			box(s*4.11,.41,0,1.71,.37,3.71,WHEAT,BR)
			pop()
	push(Vector3(-7.49, 17.14, 8.61), Vector3(-11, -13, -14))
	for i in 4:
		ring(0.67 * i, 3.01 + 1.26 * i, 0.67 * cos(i), 0.73, 0.49, 0.71, GOLD, BR, 6)
	mask(0, 0, 0, 6.13, 6.11, 1.41, 1.33, COPPER, BR)
	ring(0, 0, 0.71, 2.97, 0.77, 0.96, HONEY, BR, 10)
	mask(0, 0, 0.83, 5.39, 5.26, 0.46, 1.36, PEARL)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 0, i * 45))
		box(0, 2.21, 1.13, 0.31, 0.77, 0.37, WINE)
		pop()
	box(0, 0, 1.34, 0.53, 3.67, 0.47, RED, 0, Vector3(0, 0, -17))
	_rivet(0, 0, 1.56, 0.81, GOLD)
	pop()
	_folio(Vector3(0, 24.26, 5.87), 8.77, 8.19, 17, cover)
	joint(J.SCHOLAR)
	slab(0, 26.51, -0.47, 11.89, 5.77, 9.31, 2.31, ROYAL, PLUSH)
	slab(0, 28.01, 0.41, 10.41, 3.47, 10.04, 2.31, DRAGON, PLUSH)
	strip([Vector3(3.21, 28.36, 2.41), Vector3(6.76, 28.19, 0),
		Vector3(9.61, 27.47, -1.03), Vector3(12.89, 28.37, -4.43)],
		2.21, 2.41, DRAGON, PLUSH, 0.61)
	# A pointing mitten and a book in place of a wizard's hat.
	strip([Vector3(4.44, 26.44, 0.61), Vector3(8.33, 26.84, 1.87),
		Vector3(10.76, 29.81, 4.11)], 4.39, 4.39, ROYAL, PLUSH, 0.81)
	box(10.71, 29.74, 4.01, 4.04, 1.31, 4.51, GOLD, BR, Vector3(31, 0, -37))
	mask(11.89, 31.11, 5.11, 3.73, 3.74, 3.69, 0.74, PEACH, PLUSH)
	box(13.04, 32.41, 6.47, 1.59, 3.94, 1.61, PEACH, PLUSH, Vector3(26, 0, -31))
	# A tiny illuminated initial rises from the reader's fingertip.
	push(Vector3(14.74, 36.19, 8.14), Vector3(-17, 19, 11))
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, i * 90))
		box(0, 1.69, 0, 1.37, 3.01 if i % 2 == 0 else 2.07, 1.21, AZURE, GEM)
		pop()
	box(0, 0, .73, 2.44, 2.46, 1.37, GOLD, BR, Vector3(0, 0, 45))
	box(0, 0, 1.41, 1.71, 1.73, 1.11, ICE, LIT, Vector3(0, 0, 45))
	tip(Vector3(0, 0, 2.04))
	pop()
	push(Vector3(0, 33.54, 0.44), Vector3(-13, 5, 3))
	slab(0, 0, -1.01, 14.41, 8.44, 12.67, 3.11, COCOA, PLUSH)
	mask(0, -0.47, 3.61, 12.56, 8.37, 5.96, 2.19, PEACH, PLUSH)
	mask(0, -0.97, 5.11, 10.71, 7.11, 3.41, 1.73, PEACH, PLUSH)
	_grin(Vector3(0, -2.47, 6.91), 0.66)
	for s: int in [-1, 1]:
		for k in 3:
			box(s * (5.91 + 0.39 * k), 1.61 - 1.36 * k, 4.41 - k * 1.31,
				2.44, 4.81, 3.11, WOOD if k % 2 == 0 else COCOA, PLUSH, Vector3(-9, 0, s * 16))
		for k in 3:
			box(s * (0.89 + 1.91 * k), 3.21 - k * 0.13, 5.81,
				1.97, 3.26 - (k % 2) * 0.63, 2.37, WOOD if k % 2 else COCOA,
				PLUSH, Vector3(-24, 0, -s * 19))
		push(Vector3(s * 3.37, 0.83, 7.11))
		mask(0, 0, 0, 5.36, 5.41, 1.17, 1.29, LAGOON, GEM)
		mask(0, 0, 0.76, 3.44, 3.97, 0.94, 0.86, COOL, GEM)
		mask(0, 0.21, 1.29, 2.54, 3.03, 0.83, 0.67, TAR, PLUSH)
		box(-0.56, 1.03, 1.73, 0.93, 1.11, 0.39, GLAZE, EYE)
		ring(0, 0, 1.19, 2.93, 0.83, 1.41, GOLD, BR, 10)
		pop()
	box(0, 1.31, 8.39, 1.53, 0.67, 0.91, GOLD, BR)
	for i in range(-3, 4):
		var x := i * 1.94
		box(x, .51, -7.09 + .37 * absf(i), 2.24, 8.57 + (i % 2) * .93, 2.77,
			WOOD if i % 2 else COCOA, PLUSH, Vector3(-6, 0, 8))
		box(x + .49, -3.31, -6.41 + .36 * absf(i), 1.99, 2.21, 2.34, COCOA, PLUSH, Vector3(-21, 0, -17))
	slab(0, 4.97, -0.89, 17.49, 3.11, 14.26, 3.26, ROYAL, PLUSH)
	slab(0, 6.21, -0.91, 17.77, 1.03, 14.64, 3.61, GOLD, BR)
	box(0, 4.47, -8.11, 3.23, 3.17, 1.37, GOLD, BR, Vector3(0, 0, 45))
	box(0, 4.47, -8.96, 2.09, 2.03, .91, lining, GEM, Vector3(0, 0, 45))
	pop()
	_folio(Vector3(0, 39.47, -2.31), 11.63, 14.31, 19, cover)
	if rank >= 3:
		joint(J.SCHOLAR)
		push(Vector3(0, 33.11, -9.51), Vector3(-13, 0, 0))
		ring(0, 0, 0, 14.74, 0.89, 1.26, GOLD, BR, 18)
		ring(0, 0, 0, 15.91, 0.63, 1.14, AQUA if path == 1 else WHEAT, GEM, 18)
		for i in 12:
			push(Vector3.ZERO, Vector3(0, 0, i * 30))
			box(0, 15.64, 0, 1.53, 3.83, 1.31, GOLD, BR)
			box(0, 16.64, 0.61, 1.61, 1.63, 1.16, AZURE if path == 1 else ROSE, GEM,
				Vector3(0, 0, 45))
			pop()
		pop()
	_paper_dragon(Vector3(-16.47, 34.81, 2.31), 0, AZURE if path == 1 else DRAGON)
	if rank >= 2:
		_paper_dragon(Vector3(14.47, 44.71, -0.61), 1, FUCHSIA if path == 2 else AZURE)
		push(Vector3(-5.73, 41.01, 0.13), Vector3(-7, 0, 34))
		joint(J.PAGE)
		# Ribbon bookmark becomes a feather quill in the second volume.
		box(0, 5.41, 0, 0.93, 13.56, 0.97, GOLD, BR)
		for i in 6:
			var w := 4.61 - i * 0.43
			box(-0.53, 4.81 + 1.33 * i, -0.37, w, 1.67, 1.17,
				AZURE if i % 2 else SKY, 0, Vector3(0, 0, 19))
		box(0, 12.54, 0, 1.67, 2.06, 1.31, ICE, GEM)
		pop()
	if path == 1:
		_paper_dragon(Vector3(-7.81, 51.04, -4.26), 2, COOL)
		# Polar night. A six-branched snowflake rises behind the illustrated page.
		push(Vector3(0, 43.71, -8.31), Vector3(-11, 0, 0))
		joint(J.WHEEL)
		for i in 6:
			push(Vector3.ZERO, Vector3(0, 0, i * 60))
			box(0, 6.86, 0, 1.83, 14.09, 1.63, AZURE, GEM)
			box(0, 6.91, 0.69, 0.87, 14.77, 1.17, ICE, LIT)
			for s: int in [-1, 1]:
				box(s * 1.74, 9.11, 0, 1.51, 5.43, 1.61, COOL, GEM, Vector3(0, 0, -s * 41))
			pop()
		pop()
	elif path == 2:
		_paper_dragon(Vector3(-15.06, 20.81, 1.53), 2, YELLOW)
		joint(J.SCHOLAR)
		# Fracture. Three obsidian nibs split the sky into jagged ink strokes.
		for i in range(-1, 2):
			push(Vector3(i * 4.17, 46.41, -8.17), Vector3(-14, 0, -i * 28))
			var h := 10.46 - absf(i) * 2.43
			box(0, h * 0.43, 0, 4.27, h, 2.47, PLUM, GEM)
			box(0, h, 0, 3.11, 2.77, 1.94, FUCHSIA, GEM)
			box(0, h + 1.71, 0, 1.68, 2.71, 1.35, HONEY, LIT)
			box(-1.94, h * 0.39, 1.17, 0.84, h, 1.01, GOLD, BR)
			pop()

func _volume(at: Vector3, yaw: float, dims: Vector3, tone: Color) -> void:
	push(at, Vector3(0, yaw, 0))
	var w := dims.x
	var h := dims.y
	var d := dims.z
	box(0, 0, 0, w - 1.03, h - 0.71, d - 1.07, BONE)
	for s: int in [-1, 1]:
		box(0, s * (h * 0.5 - 0.41), 0, w, 0.87, d, tone)
		box(0, s * 0.39, 0, w - 0.91, 0.29, d - 0.89, FLAX)
		box(s * (w * 0.5 - 1.24), 0, d * 0.5, 1.31, h, 1.06, GOLD, BR)
		box(s * (w * 0.5 - 2.79), 0, d * 0.5, 1.11, h, 0.97, tone)
	box(0, 0, d * 0.5 - 0.43, w, h - 0.61, 1.26, tone)
	mask(0, 0, d * 0.5 + 0.51, 5.96, h, 1.16, 0.84, GOLD, BR)
	mask(0, 0, d * 0.5 + 1.04, 4.64, h - 1.11, 0.67, 0.41, COCOA)
	box(0, 0, d * 0.5 + 1.41, 1.64, 1.74, 0.83, HONEY, BR, Vector3(0, 0, 45))
	box(w * 0.5 + 1.41, 0, -0.66, 4.47, 0.71, 2.74, DRAGON)
	box(w * 0.5 + 4.03, -1.07, -0.66, 3.29, 0.71, 2.74, RED, 0, Vector3(0, 0, -41))
	pop()

func _folio(at: Vector3, width: float, depth: float, opening: float, tone: Color) -> void:
	for s: int in [-1, 1]:
		push(at + Vector3(s * 0.17, 0, 0), Vector3(-6, 0, s * opening))
		joint(J.PAGE)
		box(s * width * 0.5, 0, 0, width, 1.11, depth, tone)
		box(s * (width - 0.93), 0, 0, 0.84, 1.23, depth + 0.21, GOLD, BR)
		for i in 4:
			var w := width - 0.83 - i * 0.44
			box(s * w * 0.5, 0.74 + i * 0.63, 0, w, 0.66, depth - 0.84,
				FLAX if i % 2 == 0 else PEARL, PLUSH, Vector3(0, 0, i * s * 1.21))
		for i in 4:
			box(s * width * 0.43, 3.1, (i - 1.5) * depth * 0.17,
				width * (.31 + .17 * (i % 2)), .23, .53, OAK if i else tone, 0, Vector3(0, 0, s * 4))
		if width > 10.:
			box(s * 1.14, 2.89, -1.61, .66, .41, 10.11, GOLD, BR)
			box(s * (width - 3.57), 3.34, 4.37, 1.93, .34, 1.96, tone, 0, Vector3(0, 45, s * 4))
			box(s * (width - 3.57), 3.54, 4.37, .97, .31, .94, WHEAT, BR, Vector3(0, 45, s * 4))
		pop()

func _paper_dragon(at: Vector3, species: int, tone: Color) -> void:
	push(at, Vector3(-11, -19 if species == 1 else 19, species * 11 - 11))
	joint(J.KITE)
	var belly := COOL if path == 1 else HONEY
	mask(0, 0, 0, 2.66, 2.67, 5.39, 0.73, tone)
	strip([Vector3(0, 0, -1.51), Vector3(0.71, -1.34, -3.41), Vector3(1.91, -2.31, -5.41),
		Vector3(1.24, -1.64, -7.66)], 1.79, 1.63, tone, 0, 0.39)
	box(1.29, -1.53, -7.73, 1.19, 1.19, 1.61, belly, GEM, Vector3(0, 0, 45))
	for i in 3:
		box(1.26 - .76 * i, -1.31 + i * .63, -9.51 - i * 1.61, .94, .64, 1.37, belly,
			LIT, Vector3(21, 23, i * 43))
		box(0, 1.36, 1.11 - i * 1.19, .89, 1.33, .87, tone.lightened(.21), 0, Vector3(-23, 0, 0))
	box(0, 1.06, 2.51, 1.94, 3.47, 2.39, tone, 0, Vector3(26, 0, 0))
	mask(0, 2.54, 3.34, 3.21, 2.56, 3.64, 0.64, tone)
	box(0, 2.04, 5.33, 2.49, 1.46, 2.31, tone)
	box(0, 1.31, 5.11, 2.39, 0.66, 2.21, PEARL)
	for s: int in [-1, 1]:
		joint(J.KITE)
		box(s * 1.03, 3.76, 2.54, 0.94, 2.19, 1.07, tone, 0, Vector3(-31, 0, -s * 27))
		box(s * 1.59, 4.74, 1.89, .81, .96, .86, belly, GEM)
		box(s * 1.09, -1.21, .91, .91, 1.67, 1.11, tone, 0, Vector3(27, 0, s * 13))
		box(s * 1.51, 2.93, 4.23, 0.71, 0.71, 0.83, INK)
		joint(J.KITE_WING)
		for i in 4:
			var x := (1.87 + 1.47 * i) * s
			var y := i * 1.37 + .69
			var d := 6.14 - i * .69
			box(x, y, -.81 + .36 * i, 1.93, .69, d, PEARL if i % 2 else WHEAT,
				0, Vector3(-16, 0, s * 39))
			box(x, y + .71, 1.97, 1.93, .83, .77, tone, 0, Vector3(0, 0, s * 39))
			box(x, y - .51, -.59 + .36 * i - d * .5, 1.96, .74, .66, tone, 0, Vector3(0, 0, s * 39))
	pop()

func _cloud_ram() -> void:
	var wool := Color("3b346c") if path == 0 else Color("324686") if path == 1 else Color("523565")
	joint(J.SHEEP)
	slab(0, 19.11, 0, 19.64, 10.94, 21.11, 4.74, wool, PLUSH)
	slab(0, 23.73, -1.31, 16.71, 8.13, 18.26, 3.71, wool, PLUSH)
	for i in 14:
		var a := TAU * i / 14.0
		var shade := wool.lightened((i % 3) * 0.056)
		var x := sin(a) * 9.49
		var z := cos(a) * 9.47 - 0.81
		_tuft(Vector3(x, 18.46 + 1.13 * cos(3.44 * i), z), 6.87 + i % 3, shade)
		if i > 1 and i < 13:
			_tuft(Vector3(x * 0.81, 23.71 + 0.57 * cos(2.77 * i), z * 0.91), 7.16,
				shade.lightened(0.059))
	for i in 6:
		var a := TAU * i / 6
		_tuft(Vector3(sin(a) * 4.76, 26.71 - 1.16 * cos(a), cos(a) * 4.77 - 2.47),
			6.84, wool.lightened(0.11))
	_tuft(Vector3(0, 26.87, -3.64), 7.43, wool.lightened(0.16))
	_tuft(Vector3(-2.31, 21.66, -12.91), 5.97, GLAZE)
	for s: int in [-1, 1]:
		# A brass thunder clasp on each flank breaks up the mass of dark fleece.
		push(Vector3(s * 12.97, 20.31, -.47), Vector3(0, s * 90, 0))
		box(0, .31, 0, 4.41, 4.46, 1.69, INDIGO, PLUSH, Vector3(0, 0, 45))
		motif(["..##", ".##.", "####", ".##.", ".#.."], Vector3(0, .42, 1.06), .94, .86, GOLD, BR)
		pop()
		box(s * 5.17, 23.71, -12.01, 1.23, 1.27, 1.09, WHEAT, BR, Vector3(0, 0, 45))
		box(s * 6.74, 20.66, -11.29, 1.06, 1.09, .91, SKY, GEM, Vector3(0, 0, 45))
	for s: int in [-1, 1]:
		for j in [-1, 1]:
			push(Vector3(s * 6.49, 16.96, j * 5.77), Vector3(0, 0, s * 13))
			joint(J.HOOF)
			_tuft(Vector3(0, -1.46, 0), 6.06, FLAX)
			_tuft(Vector3(0, -3.74, 0), 4.91, GLAZE)
			slab(0, -6.01, 0, 3.76, 1.41, 4.09, 0.89, GOLD, BR)
			for k in [-1, 1]:
				box(k * 0.89, -7.91, 0.29, 1.71, 2.69, 3.97, INDIGO,
					PLUSH, Vector3(11, k * 4, 0))
			pop()
	joint(J.SHEEP)
	for i in range(-6, 7):
		var x := i * 1.67
		var y := 16.31 + 0.11 * i * i
		var z := 12.84 - i * i * 0.177
		box(x, y, z, 2.21, 1.34, 1.54, GOLD, BR, Vector3(0, 0, i * 8))
		box(x, y + 0.31, z + 0.43, 1.26, 0.96, 1.31,
			HONEY if i % 2 == 0 else COPPER, BR)
	mask(0, 15.41, 13.34, 5.43, 5.16, 4.71, 1.31, GOLD, BR)
	slab(0, 14.21, 13.37, 6.61, 1.41, 5.81, 1.19, HONEY, BR)
	slab(0, 13.54, 13.37, 5.91, .83, 5.14, 1.41, WINE)
	box(0, 12.44, 13.66, 2.07, 2.13, 1.97, COPPER, BR, Vector3(0, 0, 45))
	_rivet(0, 15.77, 16.06, 2.73, INDIGO)
	box(0, 15.77, 16.91, 1.97, 1.96, 1.07, COOL if path == 1 else YELLOW, LIT, Vector3(0, 0, 45))
	tip(Vector3(0, 15.77, 17.51))
	_ram_face()
	_storm_clouds(wool)

func _tuft(p: Vector3, width: float, tint: Color) -> void:
	var w := width
	push(p)
	slab(0, 0, 0, w, w * 0.61, w, w * 0.21, tint, PLUSH)
	slab(0, w * 0.34, 0, w * 0.74, w * 0.34, w * 0.73, w * 0.16, tint.lightened(0.047), PLUSH)
	box(0, -w * 0.33, 0, w * 0.63, w * 0.29, w * 0.71, tint.darkened(0.067), PLUSH)
	pop()

func _ram_face() -> void:
	push(Vector3(0, 23.81, 9.27), Vector3(-18, 0, 0))
	joint(J.SHEEP_FACE)
	slab(0, 0, 0, 15.67, 10.04, 11.13, 2.61, FLAX, PLUSH)
	mask(0, -0.21, 4.04, 13.96, 9.61, 4.17, 2.37, PEACH, PLUSH)
	mask(0, -0.67, 5.11, 12.71, 8.31, 2.37, 1.91, BONE, PLUSH)
	mask(0, -2.01, 6.44, 5.41, 3.37, 0.71, 0.84, WINE)
	mask(0, -1.81, 6.81, 4.74, 2.41, 0.66, 0.69, GLAZE)
	box(0, -1.84, 7.16, 4.69, 0.17, 0.23, FLAX)
	for s: int in [-1, 1]:
		box(s * 0.89, -1.71, 7.23, 0.17, 2.31, 0.21, FLAX)
		motif(SMILE, Vector3(s * 3.91, 1.04, 6.51), 0.73, 0.63, TAR)
		box(s * 0.54, 0.16, 6.79, 1.21, 0.61, 0.67, WINE, 0, Vector3(0, 0, s * 23))
		box(s * 5.51, -1.09, 6.33, 1.89, 1.11, 0.61, ROSE)
		push(Vector3(s * 8.11, 1.61, 0.76), Vector3(0, s * 19, -s * 21))
		mask(s * 1.17, -0.91, 0, 6.31, 4.93, 3.41, 1.11, GLAZE, PLUSH)
		mask(s * 1.37, -1.13, 1.41, 4.93, 3.06, 1.49, 0.83, ROSE, PLUSH)
		pop()
	for i in 5:
		_tuft(Vector3((i - 2) * 2.79, 4.56 + 0.84 * (i % 2), 2.97 - absf(i - 2.0) * 0.57),
			4.63 if i % 2 else 4.07, GLAZE)
	pop()
	for s: int in [-1, 1]:
		push(Vector3(s * 5.37, 28.38, 8.34), Vector3(-14, s * 16, 0))
		joint(J.HORN)
		var colours := [YELLOW, ORANGE, VERMILION, FUCHSIA, VIOLET, COBALT, AZURE, BERYL, CITRON]
		var p := Vector3.ZERO
		for i in 18:
			var a := (i * 22.41 - 14.0) * PI / 180.0
			var r := 6.43 - 0.29 * i
			var q := Vector3(s * (5.06 - r * cos(a)), 2.29 + r * sin(a), 0.41 + i * 0.19)
			var w := 4.39 - i * 0.169
			var c: Color = colours[i % colours.size()]
			if path == 1: c = c.lerp(COOL, 0.27)
			if path == 2: c = c.lerp(GOLD, 0.45)
			if i > 0:
				link(p, q, w, w, c, GEM)
			box(q.x, q.y, q.z, w * 0.91, w * 0.92, w * 1.09, c, GEM,
				Vector3(0, 0, -s * rad_to_deg(a)))
			p = q
		pop()

func _storm_clouds(wool: Color) -> void:
	# Low trailing condensate and detached droplets are present in every form.
	joint(J.FLOAT, Vector3(0, 16, -9.21))
	for s: int in [-1, 1]:
		for j in range(1+mini(rank,3)):
			var p := Vector3(s*(13.11+j*1.61),21.71+j*1.31,-6.71+j*1.47)
			box(p.x,p.y,p.z,5.11-j*.61,4.41,5.31,wool.lightened(.04*j),PLUSH,Vector3(0,0,21*s))
			box(p.x+s*1.41,p.y-.71,p.z+2.41,1.21,1.71,1.31,COOL,GEM)
		_tuft(Vector3(s * 12.31, 19.74, -7.43), 6.41, wool)
		_tuft(Vector3(s * 15.26, 17.81, -7.31), 4.47, wool.lightened(0.09))
		_droplet(Vector3(s * 15.61, 14.51, -7.44))
		_droplet(Vector3(s * 12.63, 13.84, -7.04))
		_droplet(Vector3(s * 7.79, 13.66, -11.47))
		if rank == 1:
			_arc_flash(Vector3(s * 14.53, 18.81 + s * 1.11, -3.21), s, .67)
		joint(J.FLOAT, Vector3(0, 16, -9.21))
	if rank >= 2:
		var h := 34.43 + (rank - 2) * 3.91
		for i in range(-4, 5):
			var p := Vector3(i * 4.03, h + 4.53 * cos(i * 0.56), -7.14 + 0.16 * i * i)
			var w := 8.43 - absf(i) * 0.99
			joint(J.FLOAT, Vector3(0, h, -7.11))
			_tuft(p, w, wool.lightened(0.076 * (i % 3 + 1)))
			_tuft(p + Vector3(-0.41, w * 0.49, 0.06), w * 0.76, wool.lightened(0.21))
			if abs(i) >= 3:
				_droplet(p - Vector3.UP * 4.07)
			if abs(i) == 4:
				_arc_flash(p + Vector3(signf(i) * 1.41, -1.31, 1.71), signf(i), 1.07)
	if rank >= 3:
		for s: int in [-1, 1]:
			_arc_flash(Vector3(s * 14.71, 16.83, 2.41), s, 0.73)
			joint(J.FLOAT, Vector3(s * 15.19, 28.81, 0))
			_tuft(Vector3(s * 15.79, 28.81, -2.16), 5.94, wool.lightened(0.16))
			_droplet(Vector3(s * 16.07, 25.61, -2.16))
		joint(J.THUNDER, Vector3(0, 40.31, -3.91))
		motif(["...#.", "..##.", ".##..", "#####", "..##.", ".##..", ".#..."],
			Vector3(0, 40.47, -3.61), 1.44, 1.49, YELLOW, LIT)
	if path == 1:
		push(Vector3(0, 36.74, 2.71), Vector3(-14, 0, 0))
		joint(J.FLOAT)
		for k in 4:
			var palette := [VIOLET, COOL, BERYL, CITRON]
			for i in range(-10, 11):
				push(Vector3.ZERO, Vector3(0, 0, i * 9))
				box(0, 13.07 + k * 1.26, 0, 2.97, 1.37, 1.21, palette[k], GEM)
				pop()
		pop()
	elif path == 2:
		for s: int in [-1, 1]:
			push(Vector3(s * 7.04, 45.77, -6.61), Vector3(0, 0, -s * 22))
			joint(J.THUNDER)
			box(0, 1.71, 0, 3.71, 10.76, 3.01, GOLD, BR)
			box(0, 7.67, 0, 2.41, 4.67, 2.44, YELLOW, LIT)
			box(0, 10.46, 0, 1.34, 3.71, 1.37, WHEAT, CORE)
			for i in 3:
				mask(0, -1.11 + 2.14 * i, 0, 5.77 - i * 0.47, 1.36, 5.43, 0.46,
					VIOLET if i % 2 else YELLOW, GEM)
			pop()

func _droplet(p: Vector3) -> void:
	joint(J.RAIN, p)
	box(p.x, p.y, p.z, 0.96, 1.86, 0.94, SAPPHIRE, GEM)
	box(p.x, p.y - 0.89, p.z, 1.51, 1.57, 1.49, AZURE, GEM, Vector3(0, 0, 45))
	box(p.x - 0.21, p.y - 0.66, p.z + 0.74, 0.54, 0.74, 0.39, ICE, LIT)

func _arc_flash(p: Vector3, s: float, strength: float) -> void:
	push(p)
	joint(J.THUNDER)
	var points: Array[Vector3] = [Vector3.ZERO, Vector3(s * 3.24, -4.49, 0.13) * strength,
		Vector3(s * 0.46, -4.01, 0.23) * strength, Vector3(s * 4.34, -9.43, 0.34) * strength,
		Vector3(s * 1.31, -8.89, 0.39) * strength, Vector3(s * 4.73, -14.71, 0.67) * strength]
	var pigment := COOL if path == 1 else YELLOW
	strip(points, 1.64, 1.66, pigment, LIT, 0.39)
	for i in points.size():
		points[i].z += 0.76
	strip(points, 0.73, 0.73, ICE if path == 1 else LEMON, LIT, 0.36)
	pop()

func _sunbird() -> void:
	# Flowering ruins underneath the hovering bird frame its wings from below.
	joint(J.BASE)
	for s: int in [-1, 1]:
		push(Vector3(s * 8.41, 3.81, -7.31), Vector3(0, s * 17, 0))
		for i in (2 if s == -1 else 3):
			box((i % 2) * 0.29, i * 2.19 + 1.17, 0.13, 4.71, 2.06, 5.17,
				GRANITE if i % 2 else LICHEN)
			if i == 1:
				box(-1.21, 3.61, 2.69, 1.43, 3.67, 0.94, MOSS)
				box(-1.71, 2.31, 2.91, 0.77, 1.41, 0.66, GRASS)
		box(0, 4.63 if s == -1 else 6.86, 0.29, 5.41, 0.91, 5.73, MOSS)
		for k in 2:
			box((1.47 - k * 2.96), 1.94, -2.41, 1.27, 3.41 + k * 1.27, .77, MOSS)
			box((1.47 - k * 2.96), 3.41, -2.81, 1.34, 1.4, .87, GRASS)
		pop()
		push(Vector3(s * 7.04, 5.31, 9.84), Vector3(-53, s * 13, 9))
		for i in 5:
			push(Vector3.ZERO, Vector3(0, 0, 72 * i))
			box(0, 1.36, 0, 1.96, 2.51, 1.36, DRAGON if i % 2 else RED, PLUSH, Vector3(21, 0, 0))
			pop()
		box(0, 0, .77, 1.81, 1.81, 1.21, HONEY, GEM, Vector3(0, 0, 45))
		pop()
	joint(J.HUM)
	var back := LAGOON if path == 0 else WINE if path == 1 else SAPPHIRE
	var throat := JADE if path == 0 else RED if path == 1 else AZURE
	push(Vector3(0, 21.83, 0), Vector3(26, 0, 0))
	slab(0, 0, 0, 11.71, 10.76, 16.47, 3.13, back)
	slab(0, 0.71, 2.41, 12.17, 10.11, 12.44, 2.71, throat)
	slab(0, -2.29, 3.77, 10.11, 7.67, 10.19, 2.31, BONE, PLUSH)
	for s: int in [-1, 1]:
		for k in 4:
			box(s * (4.66 - k * 0.26), -2.87 + k * 0.46, 4.73 - k * 2.56,
				2.47, 4.39, 3.69, [throat, EMERALD, back, BERYL][k], 0, Vector3(-24, 0, s * 13))
	# Overlapping coverts close the space between the two independently hinged wing pairs.
	for i in range(-2, 3):
		var x := i * 1.72
		box(x, 2.17, -8.01, 1.87, 6.11 - absf(i), 2.46, throat if i % 2 else back,
			PLUSH, Vector3(-19, 0, i * 9))
		box(x, .17 + .49 * absf(i), -9.63, 1.81, 1.21, 1.67, GOLD, BR, Vector3(-19, 0, i * 9))
	pop()
	joint(J.HUM)
	strip([Vector3(0, 22.61, -8.41), Vector3(0, 27.37, -6.36), Vector3(0, 32.11, -5.41)],
		2.31, 2.11, GOLD, BR)
	box(0, 25.19, -8.83, 3.91, 3.91, 2.41, GOLD, BR, Vector3(-21, 0, 45))
	box(0, 24.96, -10.04, 2.37, 2.39, 1.54, COOL if path == 2 else DRAGON, GEM, Vector3(-21, 0, 45))
	slab(0, 25.14, 3.37, 13.87, 2.73, 11.49, 3.21, GOLD, BR)
	slab(0, 25.31, 3.27, 14.09, 1.17, 11.89, 3.11, HONEY, BR)
	mask(0, 24.81, 9.71, 4.37, 4.27, 1.61, 0.94, GOLD, BR)
	mask(0, 24.91, 10.59, 3.16, 3.06, 1.36, 0.91, DRAGON, GEM)
	box(-0.61, 25.61, 11.24, 1.03, 0.91, 0.41, PEACH, EYE)
	for s: int in [-1, 1]:
		box(s * 3.73, 23.81, 8.67, 1.17, 3.74, 1.36, HONEY, BR, Vector3(0, 0, s * 16))
		box(s * 5.04, 24.31, 7.61, 1.21, 3.13, 1.26, GOLD, BR, Vector3(0, 0, s * 23))
	_ribbon(Vector3(0, 23.39, 9.61), 1.04, SAPPHIRE)
	joint(J.HUM)
	push(Vector3(0, 30.01, 5.29), Vector3(-11, 0, 0))
	slab(0, -0.49, 0, 11.24, 8.11, 10.94, 2.67, back)
	slab(0, 1.29, 0.71, 11.81, 6.01, 10.71, 2.41, throat)
	slab(0, 4.27, 0.71, 8.57, 2.11, 8.16, 1.83, throat.lightened(0.16))
	mask(0, -1.76, 4.97, 8.39, 6.23, 3.69, 1.61, BONE, PLUSH)
	mask(0, -2.89, 5.66, 5.77, 4.81, 3.47, 1.19, GLAZE, PLUSH)
	for s: int in [-1, 1]:
		push(Vector3(s * 4.31, 1.06, 4.93), Vector3(0, s * 31, 0))
		mask(0, 0, 0, 4.21, 4.11, 1.41, 1.17, back)
		mask(0, 0.04, 0.83, 3.39, 3.41, 1.36, 0.84, TAR, PORC)
		box(-0.69, 0.63, 1.59, 1.14, 1.09, 0.56, GLAZE, EYE)
		box(0.69, -0.73, 1.57, 0.66, 0.71, 0.51, BERYL, GEM)
		box(0, 2.34, 0.46, 4.69, 1.11, 1.26, CITRON if path == 0 else HONEY,
			0, Vector3(0, 0, -s * 13))
		pop()
		for i in 3:
			box(s * (3.81 - 0.39 * i), 2.74 + i * 0.29, -2.61 - i * 1.81, 2.37, 2.43,
				4.31, [LIME, BERYL, back][i], 0, Vector3(19, s * 6, s * 14))
	joint(J.BEAK, Vector3(0, 0, 5.41))
	var reach := 4.06 if path == 1 else 0.0
	mask(0, 0.47, 7.81, 3.69, 3.43, 5.74, 0.91, WINE)
	mask(0, 0.97, 10.87, 2.67, 2.41, 6.11, 0.61, PERSIMMON)
	box(0, 1.31, 14.71 + reach * .5, 1.84, 1.81, 5.59 + reach, RED)
	box(0, 2.17, 14.71 + reach * .5, .91, .61, 5.51 + reach, GOLD, BR)
	box(0, 1.43, 18.41 + reach, 1.31, 1.27, 3.04, DRAGON, GEM)
	box(0, 1.41, 19.91 + reach, .91, .93, 1.37, LEMON, LIT)
	for s in [-1, 1]:
		box(s * 1.27, 1.57, 9.27, 1.34, 1.16, 3.11, WINE, 0, Vector3(11, -s * 14, 0))
	box(0, -1.11, 8.71, 2.29, 1.24, 4.76, GOLD, BR, Vector3(19, 0, 0))
	tip(Vector3(0, 1.41, 20.39 + reach))
	if path == 1:
		for i in 3:
			ring(0, 1.31, 11.51 + i * 2.01, 2.31 - 0.39 * i, 0.67, 0.84, GOLD, BR)
	pop()
	_sun_feathers(back, throat)
	_sun_disk()

func _ribbon(p: Vector3, size: float, tone: Color) -> void:
	push(p)
	joint(J.PENNANT)
	var w := size
	box(0, -2.16 * w, 0, 2.93 * w, 5.03 * w, 1.43 * w, GOLD, BR)
	box(0, -2.14 * w, 0.61 * w, 1.74 * w, 3.63 * w, 0.81 * w, tone, GEM)
	box(0, -4.81 * w, 0, 3.61 * w, 0.94 * w, 1.63 * w, HONEY, BR)
	for s: int in [-1, 0, 1]:
		box(s * w, -6.94 * w, 0, 0.87 * w, 3.87 * w, w, RED if s != 0 else WINE,
			0, Vector3(0, 0, s * 9))
	pop()

func _sun_feathers(back: Color, throat: Color) -> void:
	var palette := [SAPPHIRE, AZURE, VERDIGRIS, BERYL, AQUA]
	if path == 1: palette = [WINE, RUBY, RED, ORANGE, YELLOW]
	if path == 2: palette = [PLUM, VIOLET, COBALT, AZURE, ICE]
	for i in range(-3, 4):
		joint(J.PENNANT, Vector3(i, 19.91, -3.11))
		var length := 14.41+rank*1.11 - 1.86 * absf(i)
		var root := Vector3(i * 1.04, 19.91, -3.11)
		var target := root + Vector3(i * 1.97, -length * 0.61, -length)
		along(root, target)
		mask(0, 0, 0, 2.43, 2.26, root.distance_to(target), 0.64, back if i % 2 else throat)
		box(0, 0.63, 0, 0.61, 1.17, root.distance_to(target), palette[3] if i % 2 else palette[4])
		box(0, .16, root.distance_to(target) * .41, 2.57, 2.21, 1.91, palette[2], GEM)
		box(0, 0, root.distance_to(target) * 0.5, 1.61, 1.61, 2.56, GOLD, BR)
		pop()
	for s: int in [-1, 1]:
		joint(J.HUM)
		push(Vector3(s * 5.66, 24.17, -0.69), Vector3(0, s * 39, 0))
		mask(0, 0, 0, 6.63, 6.74, 5.41, 1.66, GOLD, BR)
		mask(0, 0, 2.73, 5.39, 5.31, 1.39, 1.31, SAPPHIRE, GEM)
		box(0, 0, 3.77, 2.94, 2.94, 1.14, DRAGON, GEM, Vector3(0, 0, 45))
		box(0, 0, 4.39, 1.41, 1.43, 0.71, HONEY, BR, Vector3(0, 0, 45))
		pop()
		_ribbon(Vector3(s * 6.47, 21.91, 0.03), 0.61, back)
		for j in 2:
			var root := Vector3(s * 4.37, 23.61 - j * 1.37, -1.97 * (1 - j))
			joint(J.PRIMARY if j == 0 else J.SECONDARY, root)
			for i in 6:
				var a := deg_to_rad(49.0 - 6.67 * i if j == 0 else 8.0 - 7.33 * i)
				var length := (18.31 if j == 0 else 13.71) - i * .91 + 1.34 * rank
				var delta := Vector3(s * cos(a), sin(a), -0.21 + 0.046 * i)
				var pos := root + Vector3(0, (2.63 - i) * 0.64, i * 0.46 - 0.81)
				var end := pos + delta * length
				along(pos, end)
				var w := 2.67 - j * 0.46
				box(0, 0, -length * 0.29, w, w, length * 0.47, palette[0])
				for k in 3:
					var c: Color = palette[mini(4, k + 1 + i % 2)]
					box(0, 0, length * (k * 0.189 + 0.061), w * 1.09, w * 1.14,
						length * 0.193, c, GEM if k >= 2 else 0)
				box(0, 0, length * 0.53, w * 0.96, w, 1.19, GOLD, BR)
				if i == 0 or (rank >= 3 and i == 5):
					box(0, w * 0.53 * (1 if i == 0 else -1), 0,
						w * 1.04, 0.71, length, HONEY, BR)
				pop()
			if j == 1 and path == 2:
				var end := root + Vector3(s * 13.41, 0.13, 1.66)
				mask(end.x, end.y, end.z, 4.54, 4.61, 3.41, 1.19, GOLD, BR)
				box(end.x, end.y, end.z + 1.87, 2.83, 2.87, 1.63, COOL, LIT, Vector3(0, 0, 45))

func _sun_disk() -> void:
	var rad := 4.94 + (rank - 1) * 1.31
	var p := Vector3(0, 36.41 + (rank - 1) * 2.16, -5.47)
	joint(J.HUM)
	push(p, Vector3(-11, 0, 0))
	ring(0, 0, 0, rad, 1.23, 1.63, GOLD, BR, 12)
	ring(0, 0, 0.51, rad - 1.07, 0.77, 1.39, WHEAT, LIT, 12)
	motif([".##...##.", "####.####", "#########", ".#######.", "..#####..", "...###...", "....#...."],
		Vector3(0, 0, .47), rad * .171, 2.03, COOL if path == 2 else DRAGON, GEM)
	box(-rad * .34, rad * .26, 1.51, 1.51, .89, .77, GLAZE, EYE)
	for s in [-1, 1]:
		box(s * rad * .41, rad * .13, 1.47, rad * .14, rad * .31, .43,
			AQUA if path == 2 else ROSE, GEM, Vector3(0, 0, -s * 29))
	pop()
	joint(J.AUREOLE, p)
	var rays := 8 if rank == 1 else 12
	for i in rays:
		push(p, Vector3(0, 0, i * 360. / rays))
		var length := 1.93 + .94 * (i % 2) if rank == 1 else 3.11 + (i % 2) * 1.41 + rank * .36
		box(0, rad + length * .54, 0, 1.94, length, 1.71, GOLD, BR)
		box(0, rad + length * .69, .61, .91, length * .67, 1.24, HONEY, BR)
		if rank >= 3:
			box(0, rad + length, 0, 1.56, 2.09, 1.46, COOL if path == 2 else YELLOW,
				GEM, Vector3(0, 0, 45))
		pop()
	if rank >= 3:
		# A second pair of solar collectors opens above the flight feathers.
		for s: int in [-1, 1]:
			push(p + Vector3(s * (rad + 2.74), -0.71, -1.07), Vector3(-17, s * 11, -s * 41))
			joint(J.PRIMARY)
			box(0, 0.11, 0, 1.11, 10.73, 1.71, GOLD, BR)
			for i in 3:
				var tint := AZURE if path == 2 else DRAGON if path == 1 else JADE
				box(s * 2.31, 4.21 - i * 2.77, -0.46, 6.71, 2.61, 1.91,
					tint, GEM, Vector3(0, 0, s * 24))
				box(s * 5.47, 5.63 - i * 2.77, -0.47, 1.21, 2.61, 2.21,
					HONEY, BR, Vector3(0, 0, s * 24))
			pop()
	if path == 2:
		for s: int in [-1, 1]:
			push(p + Vector3(s * 13.67, -4.16, 0.57), Vector3(-17, s * 11, 0))
			joint(J.HUM)
			ring(0, 0, 0, 3.67, 0.93, 1.44, GOLD, BR, 10)
			box(0, 0, 0, 3.94, 3.93, 3.71, FUCHSIA if s < 0 else AQUA, GEM, Vector3(0, 0, 45))
			pop()

func _panda() -> void:
	var silk := LAGOON if path == 0 else EMERALD if path == 1 else WINE
	var trim := VERDIGRIS if path == 0 else BERYL if path == 1 else GOLD
	# One planted paw, one high kick and a large striped tail as counterweight.
	joint(J.PANDA)
	push(Vector3(-3.16, 9.31, 0.13), Vector3(0, 16, 0))
	slab(0, -2.71, 0.71, 3.81, 4.07, 5.47, 0.91, COCOA, PLUSH)
	slab(0, -1.33, 0, 4.47, 1.31, 4.81, 0.97, GOLD, BR)
	slab(0, 2.06, 0, 6.91, 5.73, 7.17, 1.63, TAR, PLUSH)
	slab(0, 4.97, 0, 7.49, 3.36, 7.34, 1.69, INDIGO, PLUSH)
	for i in 3:
		box((i - 1) * 1.21, -3.79, 3.31, 1.11, 1.77, 1.41, WOOD, PLUSH)
	pop()
	joint(J.KICK, Vector3(2.61, 15.51, 0.03))
	var knee := Vector3(6.93, 17.97, 5.91)
	var foot := Vector3(7.41, 16.74, 11.86)
	strip([Vector3(2.61, 15.51, 0.03), knee, knee.lerp(foot, 0.63)], 5.89, 6.31, TAR, PLUSH, 0.79)
	along(knee, foot)
	mask(0, 0, 0.47, 5.43, 5.17, 2.23, 1.16, GOLD, BR)
	mask(0, 0, 0.29, 5.61, 5.31, 0.61, 1.11, WHEAT, BR)
	mask(0, 0, 2.31, 4.86, 4.67, 2.51, 1.11, COCOA, PLUSH)
	mask(0, 0.21, 3.91, 4.94, 5.37, 1.84, 1.09, SHADOW, PLUSH)
	mask(0, -0.41, 4.83, 2.86, 2.57, 0.57, 0.61, WOOD, PLUSH)
	for k in 3:
		box((k - 1) * 1.34, 1.43, 4.81, 1.11, 1.21, 0.71, CEDAR, PLUSH)
	pop()
	joint(J.RINGTAIL, Vector3(-1.37, 16.43, -3.09))
	for i in 9:
		var f := i / 8.0
		var p := Vector3(-2.83 - 17.21 * f, 15.71 - 4.06 * sin(f * PI) + 1.67 * f, -4.91 - 2.41 * f)
		var w := 4.43 + 3.97 * sin(f * PI)
		push(p, Vector3(0, -9, -27 + f * 69))
		slab(0, 0, 0, 3.16, w, w, 0.96, COCOA if i == 8 else CEDAR if i % 4 < 2 else BONE, PLUSH)
		box(0, w * 0.47, 0, 2.93, 1.67, w * 0.61,
			WOOD if i == 8 else PUMPKIN if i % 4 < 2 else IVORY, PLUSH)
		pop()
	joint(J.PANDA)
	slab(0, 18.91, 0, 13.73, 9.61, 10.66, 2.91, silk, PLUSH)
	slab(0, 21.47, 0, 14.16, 5.34, 10.97, 2.66, trim, PLUSH)
	box(0, 21.11, -5.61, 5.31, 5.32, .73, silk, PLUSH, Vector3(0, 0, 45))
	motif(DAISY, Vector3(0, 21.11, -6.03), 1.09, .44, WHEAT, BR)
	for s: int in [-1, 1]:
		var angle := -s * 42
		box(s * 2.54, 20.93, 5.63, 2.23, 10.07, 1.41, GOLD, BR, Vector3(0, 0, angle))
		box(s * 2.53, 20.91, 6.17, 1.17, 10.73, 1.09, silk, PLUSH, Vector3(0, 0, angle))
		joint(J.POSE, Vector3(s * 5.47, 21.63, 0))
		push(Vector3(s * 5.47, 21.63, 0), Vector3(0, s * 16, s * 17))
		box(s * 2.11, 0, 0, 6.49, 5.53, 6.43, silk, PLUSH)
		box(s * 4.31, 0, 0, 2.41, 6.31, 7.01, trim, PLUSH)
		box(s * 5.61, 0, 0, 1.31, 6.61, 7.16, GOLD, BR)
		box(s * 6.49, 0, 0, 0.63, 6.21, 6.77, WHEAT)
		for t in [-1, 1]:
			box(s * 3.31, 0, t * 3.56, 1.54, 1.53, .41, HONEY, BR, Vector3(0, 0, 45))
			box(s * 1.41, 0, t * 3.29, 1.07, 1.06, .52, WHEAT, BR, Vector3(0, 0, 45))
		mask(s * 7.71, 0, 0, 3.77, 4.29, 4.53, 0.91, COCOA, PLUSH)
		for k in 3:
			box(s * (9.84 - 0.46 * absf(k - 1)), (k - 1) * 1.37, 0.53, 2.44, 1.21, 1.77,
				WOOD, PLUSH, Vector3(0, 0, s * (k - 1) * 17))
		box(s * 7.71, 1.74, 1.43, 1.44, 2.31, 1.41, WOOD, PLUSH, Vector3(0, 0, -s * 21))
		if path == 2:
			ring(s * 9.84, 0, 3.47, 2.39, 1.21, 0.97, GOLD, BR)
			ring(s * 9.84, 0, 3.41, 1.37, 0.93, 1.26, HONEY, BR)
		pop()
		joint(J.PANDA)
	slab(0, 17.47, 0, 14.49, 1.73, 11.81, 2.77, GOLD, BR)
	slab(0, 17.38, 0, 14.61, 0.74, 12.11, 2.87, WHEAT, BR)
	box(-0.53, 17.61, 6.47, 2.49, 2.53, 1.61, GOLD, BR, Vector3(0, 0, 45))
	for s: int in [-1, 1]:
		box(s * 1.41 - 0.61, 17.61, 6.57, 2.39, 1.71, 1.47, HONEY, BR, Vector3(0, 0, s * 21))
		box(s * 1.03 - 0.59, 15.31, 6.41, 0.89, 4.11, 0.91, GOLD, BR, Vector3(0, 0, s * 17))
	joint(J.SCARF, Vector3(-4.71, 17.39, 0.26))
	push(Vector3(-4.71, 17.39, 0.26), Vector3(0, -19, -39))
	box(0, -4.64, 0, 6.43, 9.01, 6.21, silk, PLUSH)
	box(0, -9.27, 0, 7.51, 1.21, 6.47, GOLD, BR)
	motif(DAISY, Vector3(0, -5.87, 3.24), 0.91, 0.46, HONEY, BR)
	pop()
	_panda_face(silk, trim)
	_bamboo_swords()

func _panda_face(silk: Color, trim: Color) -> void:
	push(Vector3(-0.39, 28.11, 0.61), Vector3(-14, -4, 6))
	joint(J.PANDA)
	slab(0, 0.21, 0, 17.16, 10.76, 14.04, 3.19, CEDAR, PLUSH)
	slab(0, 1.27, 0.44, 16.37, 8.11, 13.87, 2.87, PUMPKIN, PLUSH)
	mask(0, -1.84, 5.07, 9.49, 7.13, 7.11, 1.77, GLAZE, PLUSH)
	for s: int in [-1, 1]:
		strip([Vector3(s * 8.13, 1.11, .76), Vector3(s * 7.43, .14, -3.61),
			Vector3(s * 4.21, -.61, -6.17), Vector3(s * 1.39, -1.71, -6.71)],
			1.93, 1.74, BONE, PLUSH, .61)
		push(Vector3(s * 7.41, 4.23, 0), Vector3(-13, s * 9, -s * 26))
		mask(0, 0, 0, 5.71, 6.91, 4.31, 1.49, BONE, PLUSH)
		mask(0, 0.06, 1.49, 4.81, 5.34, 2.19, 1.23, COCOA, PLUSH)
		box(0, -0.31, 2.71, 2.41, 2.71, 0.97, ROSE, PLUSH)
		pop()
		for j in 3:
			var cheek := Vector3(s*6.11,-.11-j*1.34,4.47)
			var tip_at := cheek+Vector3(s*(4.11-j*.61),.71-j*.77,1.71)
			strip([cheek,tip_at,tip_at+Vector3(s*1.41,.91,-1.11)],2.41,2.11,
				BONE if j!=1 else CEDAR, PLUSH,.41)
		mask(s * 5.34, -1.74, 3.89, 7.31, 6.47, 6.61, 1.87, BONE, PLUSH)
		box(s * 4.81, -1.81, 7.13, 2.29, 4.47, 1.73, CEDAR, PLUSH, Vector3(0, 0, s * 21))
		box(s * 5.36, -0.71, 7.77, 2.26, 1.19, 1.06, ROSE, PLUSH)
		motif(SMILE, Vector3(s * 4.01, 1.39, 7.66), 0.87, 0.81, TAR)
		box(s * 3.87, 3.37, 7.19, 2.29, 1.21, 0.96, BONE, PLUSH, Vector3(0, 0, -s * 23))
	_grin(Vector3(0, -2.76, 8.73), 0.84, false)
	box(0, -0.31, 8.87, 1.81, 0.91, 0.71, SHADOW)
	box(0, -0.96, 8.86, 0.51, 0.67, 0.51, SHADOW)
	# A stepped, ribbed rice hat with a fabric crown.
	for k in 16:
		push(Vector3(0, 6.01, -0.57), Vector3(0, k * 22.5, 0))
		box(0, 0.11, 11.16, 4.81, 1.14, 2.11, COCOA)
		box(0, 0.77, 11.07, 4.87, 0.87, 2.16, TEA)
		box(0, 1.81, 8.44, 4.19, 1.16, 5.17, OAK if k % 2 else TEA, 0, Vector3(21, 0, 0))
		box(0, 3.34, 4.71, 2.79, 1.23, 4.17, TEA if k % 2 else WHEAT, 0, Vector3(24, 0, 0))
		box(0, 2.74, 7.49, 0.43, 0.71, 9.43, CEDAR, 0, Vector3(23, 0, 0))
		pop()
	slab(0, 10.41, -0.51, 7.41, 1.71, 7.37, 1.74, TEA)
	slab(0, 11.51, -0.51, 4.73, 1.43, 4.61, 1.11, silk)
	box(0, 12.44, -0.47, 2.11, 1.37, 2.17, HONEY, BR)
	joint(J.SCARF, Vector3(-2.87, 9.91, -0.61))
	for s: int in [-1, 1]:
		strip([Vector3(-2.87, 9.91, -0.61), Vector3(-6.37, 10.31, -2.74 + s),
			Vector3(-10.11, 8.87, -4.37 + s * 2.61), Vector3(-12.71, 7.41, -6.11 + s * 3.04),
			Vector3(-15.47, 8.11, -7.41 + s * 2.97)], 2.39, 1.43, silk if s == 1 else trim, PLUSH, 0.69)
	pop()

func _bamboo_swords() -> void:
	var tone := EMERALD if path == 0 else LAGOON if path == 1 else WOOD
	for k in (3 if rank >= 2 else 2):
		var p := Vector3(-16.13, 29.87, 5.31) if k == 0 else Vector3(16.11, 29.46, 5.03)
		if k == 2:
			p = Vector3(0, 46.87, -0.61)
		push(p, Vector3(-21, 0, -18 if k == 0 else -31 if k == 1 else -83))
		joint(J.BAMBOO)
		box(0, -5.91, 0, 1.37, 5.41, 1.41, tone)
		for i in 3:
			box(0, -7.71 + i * 1.36, 0, 1.63, 0.66, 1.63, GOLD, BR)
		slab(0, -3.83, 0, 4.71, 1.17, 4.67, 1.17, HONEY, BR)
		slab(0, -3.29, 0, 4.01, 0.84, 3.91, 0.94, GOLD, BR)
		box(0, 2.21, 0, 2.71, 10.93, 1.93, tone)
		for i in 3:
			box(0, -1.76 + i * 3.81, 0, 3.06, 0.69, 2.11, JADE if path != 2 else GOLD)
			box(-0.89, 0.16 + i * 3.01, 0.97, 0.67, 2.77, 0.51, LIME if path != 2 else WHEAT)
		box(1.36, 2.23, 0, .69, 11.01, 1.34, CITRON if path != 2 else GOLD, GEM)
		box(-1.36, 2.23, 0, .57, 11.01, 1.34, AQUA if path != 2 else HONEY, GEM)
		box(0, -3.41, 1.94, 1.42, 1.44, .61, LAGOON if path != 2 else DRAGON, GEM, Vector3(0, 0, 45))
		box(0, 8.31, 0, 1.96, 2.39, 1.51, LIME if path != 2 else YELLOW, GEM)
		box(0, 9.97, 0, 1.13, 1.69, 1.04, WHEAT, LIT)
		for side in [-1, 1]:
			box(side * .94, 8.31, 0, .66, 4.63, 1.11, CITRON if path != 2 else HONEY,
				GEM, Vector3(0, 0, 19 * side))
			box(side * 1.83, -9.49, 0, 1.69, 3.11, 1.16, JADE if path != 2 else HONEY,
				0, Vector3(0, 0, side * 47))
			box(side * 2.97, -10.41, 0, 1.07, 2.31, .97, LIME if path != 2 else WHEAT,
				GEM, Vector3(0, 0, side * 66))
		for s: int in [-1, 1]:
			box(s * 1.23, -8.61, 0, 1.31, 3.27, 0.71, JADE if s < 0 else GRASS, 0,
				Vector3(0, 0, s * 41))
		if k < 2:
			tip(Vector3(0, 10.71, 0))
		pop()
	for i in (3 if rank >= 3 else 1):
		push(Vector3(-2.71, 5.17 + i * 1.44, 0.17), Vector3(-90, 0, 0))
		joint(J.ORBIT)
		ring(0, 0, 0, 6.61 + i * 1.63, 0.66, 0.74, AQUA if path != 2 else GOLD, GEM, 16)
		pop()
	joint(J.ORBIT)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 45 * i, 0))
		box(0, 6.24 + i % 3, 10.34, 5.63, .69, 1.21, BERYL if path != 2 else HONEY, GEM,
			Vector3(0, 0, 11))
		box(2.67, 7.13 + i % 3, 10.61, 1.93, .47, 1.31, CITRON if path != 2 else GOLD, GEM,
			Vector3(-7, 0, 24))
		pop()
	if rank >= 3:
		# A long pair of brocade pennants makes the advanced stance legible.
		for s: int in [-1, 1]:
			push(Vector3(s * 6.31, 23.43, -4.44), Vector3(-26, 0, -s * 26))
			joint(J.SCARF)
			var cloth := LAGOON if path == 0 else JADE if path == 1 else WINE
			strip([Vector3.ZERO, Vector3(s * 0.61, 6.04, 0), Vector3(s * 2.91, 9.81, -1.63),
				Vector3(s * 2.19, 14.73, -2.87), Vector3(s * 4.11, 17.94, -3.61)], 4.03, 1.39, cloth, PLUSH)
			box(s * 3.64, 16.91, -3.43, 4.39, 1.24, 1.73, HONEY, BR, Vector3(0, 0, -s * 29))
			box(s * 2.66, 12.21, -1.44, 2.03, 2.03, 0.71, HONEY, BR, Vector3(0, 0, 45))
			pop()
		for i in 9:
			var a := TAU * i / 9
			push(Vector3(0, 11.41 + i * 2.41, 0), Vector3(0, rad_to_deg(a), 0))
			joint(J.ORBIT)
			if path == 2:
				ring(0, 0, 15.73, 1.67, 1.01, 0.84, GOLD, BR)
				box(-0.61, 1.41, 16.21, 1.14, 0.66, 0.47, WHEAT)
			else:
				box(0, 0, 15.73, 3.43, 1.53, 0.79, JADE, 0, Vector3(0, 0, 33))
				box(1.06, 0.61, 15.74, 2.49, 1.27, 0.83, GRASS, 0, Vector3(0, 0, 24))
			pop()
	if path == 1:
		for s: int in [-1, 1]:
			push(Vector3(s * 7.31, 34.34, -6.81), Vector3(-11, 0, -s * 19))
			joint(J.PANDA)
			for i in 6:
				box(0, 3.71 * i, 0, 2.01, 3.76, 2.39, JADE)
				box(0, 3.71 * i + 1.69, 0, 2.37, 0.71, 2.64, LAGOON)
				if i % 2 == 1:
					box(s * 1.94, 3.71 * i + 2.71, 0, 5.61, 1.49, 1.41, GRASS,
						0, Vector3(0, 0, s * 21))
					for j in 3:
						box(s * (2.66 + j * 0.84), 3.71 * i + 3.44 - j * 0.91, j * 0.51,
							3.16 - 0.53 * j, 1.14, 1.07, JADE if j % 2 else LIME,
							0, Vector3(0, s * j * 14, s * (59 - 46 * j)))
					box(-s * 1.43, 3.71 * i + 2.74, -0.73, 4.74, 1.36, 1.11, GRASS,
						0, Vector3(0, 0, -s * 37))
			pop()
