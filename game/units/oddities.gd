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
const GRASS := Color("64962c")
const MOSS := Color("336636")
const PEAR := Color("abc637")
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
			_garden(GLAZE,1)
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
	slab(0, 3.01, 0, 27.49, 1.61, 27.69, 6.11, GRASS,PLUSH)
	for i in 16:
		push(Vector3.ZERO, Vector3(0, i * 22.5, 0))
		var shade: Color = [GRANITE, SHALE, GRANITE, LICHEN, GRANITE][i % 5]
		var tint: Color = [GRASS, MOSS, PEAR, GRASS, MOSS, GRASS][i % 6]
		box(0, 1.41, 13.43, 6.11, 2.77, 3.63, shade)
		box(0, 2.36, 13.51, 6.04, 1.11, 3.77, GRANITE if i % 2 else LICHEN)
		box(0, 3.34, 13.21, 6.13, 1.31, 4.07, tint,PLUSH)
		var h := 1.26 + 0.77 * (i % 3)
		box(-1.16, 4.21 - 0.54 * h, 15.13, 2.97, h, 0.81, GRASS if i % 3 else PEAR)
		if i % 3 == 1:
			box(0.81, 4.33, 13.51, 1.03, 1.61, 0.97, PEAR, 0, Vector3(-8, 0, -21))
			box(-0.61, 4.63, 13.47, 1.01, 2.09, 1.23, MOSS, 0, Vector3(11, 0, 17))
			box(-1.73, 4.41, 13.31, 0.76, 1.67, 0.77, GRASS)
		if i in [2, 6, 11, 14]:
			box(0, 4.43, 12.73, .71, 2.11, .76, MOSS)
			for s in [-1,1]:
				wedge(Vector3(0,4.04,12.71),Vector3(2.59*s,5.88,13.26),
					Vector2(1.16,.81),Vector2(.26,.47),MOSS if s==1 else GRASS)
			push(Vector3(0, 5.91, 12.93), Vector3(-48, 0, 21))
			for k in 5:
				push(Vector3.ZERO,Vector3(0,0,k*72))
				taper(0,1.39,.14,Vector2(.96,1.31),Vector2(1.74,.68),1.81,
					bloom.lerp(PEARL,.07*(k%3)),0,Vector3(14,0,0))
				pop()
			box(0, 0, .71, 1.72, 1.68, 1.13, HONEY,BR)
			pop()
		if i%3==0:
			box(-1.73,2.83,15.32,.86,2.16,.66,MOSS)
			taper(-1.91,4.96,14.29,Vector2(1.24,1.22),Vector2(.21,.33),2.83,
				JADE,0,Vector3(-8,0,26))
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
	# Round the belly from a rolled foot up to a scalloped collar. The
	# cobalt painting runs over six adjacent facets instead of a flat badge.
	slab(0,4.81,0,15.48,1.63,15.49,3.33,GOLD,BR)
	casing(5.21,6.18,8.69,9.67,1.61,SAPPHIRE,PORC,16)
	casing(6.17,7.57,9.67,11.46,1.41,GLAZE,PORC,16)
	casing(7.56,14.79,11.46,11.46,1.41,GLAZE,PORC,16)
	casing(14.78,16.86,11.46,10.42,1.38,GLAZE,PORC,16)
	casing(16.41,17.27,10.71,10.47,1.21,GOLD,BR,16)
	casing(17.21,19.21,10.47,8.91,1.4,GLAZE,PORC,16)
	casing(18.69,19.39,9.61,9.81,1.38,SAPPHIRE,PORC,16)
	casing(19.37,20.31,9.79,9.62,1.49,GOLD,BR,16)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		box(0,17.76,10.14,1.06,1.08,.77,SAPPHIRE,PORC,Vector3(-27,0,45))
		pop()
	var waves := [
		"..................#######.....",
		"................##.......##...",
		"...............#...######..#..",
		"....####......##..#..#.#..#...",
		"...##...##....###.##....#...#.",
		"..#..##..##....###...#........",
		".....#..#..##....##........##.",
		"###....#....##....####...#####",
		".####..###....###...########..",
		"...######..#....####..###...##",
		"##############################"]
	for side in [0,180]:
		for i in 5:
			push(Vector3.ZERO,Vector3(0,side+(i-2)*22.5,0))
			var strip_rows := []
			for row: String in waves:
				strip_rows.append(row.substr(i*6,6))
			motif(strip_rows,Vector3(0,11.17,11.51),.752,.27,SAPPHIRE,PORC)
			if i==1 or i==3:
				box(0,14.56,11.56,2.11,.52,.37,AZURE,PORC)
				box(-.37,15.16,11.46,1.37,.47,.33,SAPPHIRE,PORC)
			pop()
	# Glazed loop handle on the right and a gold-edged spout opposite it.
	plume([Vector3(8.61,15.97,-.83),Vector3(13.31,17.31,-.83),Vector3(16.46,16.11,-.83),
			Vector3(17.77,12.21,-.83),Vector3(15.44,9.47,-.83),Vector3(10.31,8.61,-.83)],
		[Vector2(3.42,3.61),Vector2(1.86,2.81),Vector2(2.03,2.31),Vector2(2.17,2.43),
			Vector2(1.86,2.33),Vector2(3.3,2.91)],[GLAZE,GLAZE,SAPPHIRE,GLAZE,GLAZE],PORC)
	box(14.23, 9.26, -.83, 1.11, 2.42, 2.84, GOLD, BR, Vector3(0, 0, 21))
	plume([Vector3(-8.81,11.87,.71),Vector3(-13.96,12.76,.71),Vector3(-15.24,15.08,.71),
			Vector3(-16.11,18.67,.71),Vector3(-17.47,20.04,.71)],
		[Vector2(7.49,6.89),Vector2(5.86,5.74),Vector2(4.51,4.61),Vector2(3.44,3.54),Vector2(3.9,3.91)],
		[GLAZE,SAPPHIRE,GLAZE,GLAZE],PORC)
	for s in [-1, 1]:
		push(Vector3(0, 11.61, 0), Vector3(0, 90 * s, 0))
		for j in [-1, 1]:
			push(Vector3.ZERO,Vector3(0,22.5*j,0))
			motif(["..#..", ".#.#.", "#...#", "#####"], Vector3(0, .46, 11.53), .78, .3, SAPPHIRE, PORC)
			box(0, -2.31, 11.51, 4.46, .71, .39, SAPPHIRE, PORC)
			pop()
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
	casing(18.41,21.73,6.77,8.21,1.41,skin)
	casing(21.71,27.88,8.21,8.29,1.51,skin)
	casing(27.86,32.81,8.29,7.38,1.51,skin)
	casing(32.77,34.84,7.38,5.48,1.51,skin)
	slab(0,34.77,0,11.49,1.41,11.49,2.68,MANGO)
	push(Vector3(0,24.17,8.41))
	joint(J.CHEF)
	mask(0,0,0,4.23,4.16,.77,1.04,WINE)
	box(0,.67,.33,4.11,2.16,.47,Color("511425"))
	mask(0,-1.06,.33,3.09,1.94,.59,.51,Color("ff7489"))
	pop()
	for s: int in [-1, 1]:
		joint(J.CHEF)
		push(Vector3.ZERO,Vector3(0,30*s,0))
		box(s*1.76,24.39,8.47,2.42,1.08,.61,ROSE)
		push(Vector3(0, 27.24, 8.43))
		joint(J.CHEF_EYE)
		plume([Vector3(-1.81,-.68,0), Vector3(-1.22,.33,0), Vector3(-.53,.79,0),
			Vector3(.53,.79,0), Vector3(1.22,.33,0), Vector3(1.81,-.68,0)],
			[Vector2(.76,.67),Vector2(1.13,.67),Vector2(1.17,.67),Vector2(1.17,.67),
				Vector2(1.13,.67),Vector2(.76,.67)],[TAR])
		pop()
		pop()
	joint(J.CHEF)
	push(Vector3(0, 31.81, 0), Vector3(-4, 0, 4))
	slab(0, 0, 0, 17.87, 3.04, 16.41, 3.07, GLAZE, PLUSH)
	for i in 3:
		motif(DAISY, Vector3((i - 1) * 3.41, 0, 8.31), 0.56, 0.42, SAPPHIRE)
	for s: int in [-1, 1]:
		box(s * 8.87, 0, 0, 0.47, 1.91, 2.07, SAPPHIRE, PLUSH, Vector3(45, 0, 0))
		motif(DAISY, Vector3(s * 3.41, 0, -8.29), .51, .39, SAPPHIRE, PLUSH)
		push(Vector3(8.61,1.16,4.38), Vector3(0,-s*19, 29+s*28))
		taper(3.19, .41,0,Vector2(3.77,2.64),Vector2(2.83,2.09),4.76,GLAZE,PLUSH,Vector3(0,0,-90))
		box(3.41,.26,1.27,3.13, .81, .57,CLOUD,PLUSH)
		pop()
	mask(9.01,.61,5.16,3.71,3.37,2.31,.84,GLAZE)
	pop()
	pop()
	# Six arms grip the lip or curl out sideways. Save two for the chopsticks.
	for i in 6:
		push(Vector3.ZERO,Vector3(0,[24,79,146,214,281,336][i],0))
		joint(J.TENTACLE,Vector3(0,21.11,5.71))
		var s := 1. if i<3 else -1.
		if i in [1,4]:
			plume([Vector3(0,21.84,5.21),Vector3(-s*1.61,20.89,10.73),Vector3(0,19.46,14.84),
					Vector3(s*2.31,20.04,17.33),Vector3(s*3.27,21.79,19.33),
					Vector3(s*3.16,21.97,21.48),Vector3(s*3.07,20.43,22.74)],
				[Vector2(4.76,4.86),Vector2(4.14,4.01),Vector2(3.53,3.78),Vector2(3.06,3.31),
					Vector2(2.68,2.74),Vector2(1.93,2.19),Vector2(.94,1.24)],
				[skin,skin,PUMPKIN,PUMPKIN,MANGO,PUMPKIN],0,Vector3.RIGHT)
			for j in 4:
				push(Vector3(s*[-1.79,-1.37,.77,2.03][j],[18.91,18.41,19.13,21.39][j],
						13.11+j*1.94),Vector3(0,-s*76,0))
				_sucker(Vector3.ZERO,1.99-.16*j,16)
				pop()
		else:
			plume([Vector3(0,21.97,4.96),Vector3(-s*.67,21.26,9.36),Vector3(s*.01,20.17,12.66),
					Vector3(s*1.01,18.51,14.02),Vector3(s*.43,15.86,14.41),
					Vector3(-s*1.91,15.56,14.49),Vector3(-s*3.17,17.61,14.49)],
				[Vector2(5.37,5.51),Vector2(4.76,4.26),Vector2(4.34,4.27),Vector2(3.16,3.12),
				Vector2(2.77,2.63),Vector2(2.17,2.26),Vector2(1.34,1.31)],
				[skin,PUMPKIN,PUMPKIN,skin,MANGO,PUMPKIN],0,Vector3(.09,.39,1.))
			_sucker(Vector3(s*.19,19.86,14.18),2.14,4)
			_sucker(Vector3(s*1.33,18.16,15.33),1.98,14)
			_sucker(Vector3(s*.47,16.36,15.48),1.69,24)
			_sucker(Vector3(-s*1.79,15.59,15.34),1.41,7)
		pop()

func _sucker(p: Vector3, d: float, pitch: float) -> void:
	push(p,Vector3(pitch,0,0))
	mask(0,0,0,d,d,d*.56,d*.22,ROSE)
	box(0,0,d*.29,d*.51,d*.5,.34,VELVET)
	pop()

func _chefs_tools() -> void:
	for s: int in [-1, 1]:
		var pivot := Vector3(s * 6.47, 22.61, 2.39)
		joint(J.CHOP, pivot)
		plume([pivot, Vector3(s*10.31,22.31,3.11), Vector3(s*12.34,24.39,3.71),
				Vector3(s*12.87,27.36,4.07),Vector3(s*14.61,29.11,4.62),
				Vector3(s*16.46,27.24,5.03),Vector3(s*15.49,24.97,5.41)],
			[Vector2(4.79,4.93),Vector2(4.49,4.21),Vector2(3.71,3.69),Vector2(2.93,3.04),
				Vector2(2.51,2.46),Vector2(2.11,2.11),Vector2(1.19,1.28)],
			[PUMPKIN,PUMPKIN,PUMPKIN,MANGO,PUMPKIN,PUMPKIN])
		for k in 3:
			_sucker(Vector3(s*(11.47+.51*k),23.39+k*1.64,5.21+.23*k),2.04-.21*k,0)
		push(Vector3(s * 14.06, 27.11, 5.06), Vector3(-49, s * 42, -s * 32))
		for j in [-1, 1]:
			push(Vector3(j * .48, 0, j * .11), Vector3(0, j * 6.51, 0))
			wedge(Vector3(0,0,-6.84), Vector3(0,0,10.99),Vector2(1.52,1.52),Vector2(.76,.79),COCOA)
			box(0, 0, 10.54, .88, .89, 1.69, HONEY, BR)
			for k in 3:
				box(0, 0, -5.91 + k * .96, 1.57, 1.57, .53,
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
			push(Vector3(offset * 12.43, 41.69 + (rank - 2) * 3.73 - absf(offset) * 2.86,
				-1.61), Vector3(-14, offset * 17, 0))
			joint(J.SUSHI)
			_sushi_star(PUMPKIN if path == 0 else [DRAGON, JADE, MANGO][i])
			if path == 1:
				tip(Vector3(0,0,2.56), i==0)
			pop()
	if rank >= 3:
		for s: int in [-1, 1]:
			var tint := LAGOON if path == 1 else RED if path == 2 else SAPPHIRE
			push(Vector3(s * 9.81, 13.71, -6.71), Vector3(-12, 0, -s * 11))
			joint(J.BODY)
			box(0, 10.04, 0, 1.13, 26.31, 1.16, WOOD)
			box(0,.41,0,1.66,4.26,1.66,COPPER,BR)
			link(Vector3(0,.71,0), Vector3(-s*3.07,1.34,2.73), 1.57,1.81,GOLD,BR)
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
	var nori := Color("203032")
	for i in 5:
		push(Vector3.ZERO, Vector3(0, 0, i * 72))
		taper(0,3.16*size,0,Vector2(4.91,3.11)*size,Vector2(.67,2.51)*size,5.91*size,nori)
		taper(0,2.83*size,0,Vector2(4.06,3.69)*size,Vector2(.39,3.07)*size,4.61*size,GLAZE)
		box(.06,2.56*size,1.83*size,1.11*size,1.07*size,.57*size,PEACH)
		pop()
	mask(0, 0, 0, 4.27 * size, 4.31 * size, 4.02 * size, 1.16 * size, filling)
	for i in 4:
		box((i%2-.5)*1.59*size,(floorf(i*.5)-.5)*1.51*size,0,
			1.61*size,1.57*size,4.58*size,[ROSE,JADE,filling,PUMPKIN][i],PORC)

func _astromancer() -> void:
	var silk := WINE if path == 1 else SAPPHIRE if path == 2 else Color("41256d")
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
	# Let the mantle fall around the shoulders and open into two coat tails.
	for side in [-1,1]:
		joint(J.SASH,Vector3(side*5.67,18.41,.19))
		plume([Vector3(side*5.67,18.41,.19),Vector3(side*7.13,15.07,-.46),
				Vector3(side*8.47,11.03,-1.23),Vector3(side*11.61,7.67,-3.73),
				Vector3(side*12.27,6.61,-4.06)],
			[Vector2(2.93,6.49),Vector2(3.19,7.09),Vector2(3.84,8.49),
				Vector2(3.48,9.91),Vector2(3.11,10.61)],[silk,silk,silk,GOLD],COSMIC)
		strip([Vector3(side*5.46,18.34,3.39),Vector3(side*6.41,14.71,3.11),
			Vector3(side*7.33,10.78,2.61),Vector3(side*11.27,7.21,.64)],.91,.93,GOLD,BR)
		push(Vector3(side*9.37,10.41,1.67), Vector3(0,side*38,side*26))
		motif(STAR,Vector3.ZERO,.47,1.61,HONEY,BR)
		pop()
	# The flaring cloak silhouettes the tail from both sides. The hem and
	# embroidery ride the very same cloth as the broad folds.
	for k in range(-3, 4):
		var s := float(k)
		var reach := 3.27 + .21*rank
		var hip := Vector3(s*2.39,16.81,-5.13)
		var fringe := Vector3(s*reach,6.47+absf(s)*.87,-11.87+absf(s)*.96)
		var bend := Vector3(s*2.86,11.81,-8.11)
		joint(J.SASH, Vector3(s*1.93,18.77,-3.03))
		plume([Vector3(s*1.93,18.77,-3.03),hip,bend,fringe,fringe+Vector3(.31*s,-.83,-1.14)],
			[Vector2(2.61,1.89),Vector2(2.76,2.31),Vector2(3.54,2.41),
				Vector2(reach+.63,2.41),Vector2(reach+.54,2.37)],
			[silk,silk if k%2 else lining,silk,GOLD],COSMIC if k%2 else PLUSH)
		if k%2==0:
			push(bend+Vector3(0,0,-1.47), Vector3(-28,-s*8,0))
			motif(STAR,Vector3.ZERO,.67 if k==0 else .47,.94,HONEY,BR)
			box(0,0,-.54,1.13,1.13,.67,WHEAT,LIT,Vector3(0,0,45))
			pop()
		else:
			for j in 3:
				var dot := bend.lerp(fringe,j*.37)
				box(dot.x+.69*sin(4.*j),dot.y,dot.z-1.37,.83,.83,.87,SKY,GEM,Vector3(0,0,45))
		if absi(k)==3:
			link(hip,bend,.92,3.16,GOLD,BR)
			link(bend,fringe,1.06,3.04,GOLD,BR)
	joint(J.BODY)
	for s in [-1,1]:
		cable([Vector3(s*4.76,18.61,7.01), Vector3(s*2.11,15.13,7.31),
			Vector3(1.66,13.76,7.34)],.61,GOLD,HONEY)
	joint(J.WHEEL, Vector3(1.66, 11.69, 7.43))
	push(Vector3(1.66, 11.69, 7.43), Vector3(-13, 0, 0))
	ring(0, 0, 0, 3.39, 0.67, 0.89, GOLD, BR, 12)
	_world(Vector3.ZERO,4.91,Color("214499"))
	for a in [33,106]:
		push(Vector3.ZERO,Vector3(-11,a,18))
		ring(0,0,0,2.99,.47,.57,GOLD,BR,12)
		pop()
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 0, i * 90))
		box(0, 1.81, 2.31, 0.61, 3.44, 0.81, GOLD, BR)
		box(0, 3.36, 1.17, 0.73, 0.87, 2.91, HONEY, BR)
		pop()
	_rivet(0, 0, 2.77, 1.74, GOLD)
	pop()
	joint(J.CAT_TAIL, Vector3(-4.43, 9.77, -4.04))
	plume([Vector3(-4.43,9.77,-4.04), Vector3(-10.46,10.01,-4.63),
			Vector3(-13.61,12.46,-4.16), Vector3(-14.03,17.81,-2.91),
			Vector3(-15.81,20.79,-1.94),Vector3(-19.49,21.13,-1.44),
			Vector3(-21.31,19.34,-1.03),Vector3(-21.56,16.76,-.46)],
		[Vector2(3.74,3.67),Vector2(3.91,3.81),Vector2(4.11,4.39),
			Vector2(3.87,3.91),Vector2(3.42,3.41),Vector2(3.24,3.03),
			Vector2(2.79,2.79),Vector2(1.43,1.61)],
		[INDIGO,INDIGO,INDIGO,Color("332859"),INDIGO,INDIGO,LAPIS], PLUSH)
	for k in 3:
		box(-13.81,13.37+.86*k,-3.87+.19*k,4.16,.44,4.41,ROYAL if k%2 else GOLD,BR,Vector3(12,-7,4))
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
	var fur := Color("302446")
	joint(J.BODY)
	slab(0, 20.36, 0, 13.71, 3.79, 13.47, 2.94, INDIGO, PLUSH)
	casing(18.43,19.84,8.74,9.77,2.91,ROYAL,COSMIC)
	casing(19.81,20.81,9.83,9.71,2.83,GOLD,BR)
	box(0, 18.83, 7.71, 3.97, 3.94, 1.54, GOLD, BR, Vector3(0, 0, 45))
	_rivet(0, 18.86, 8.49, 2.97, DRAGON if path != 2 else COOL)
	push(Vector3(0, 26.93, 0), Vector3(-16, 0, -3))
	joint(J.CAT)
	slab(0, 0, 0, 16.91, 10.31, 13.21, 2.76, INDIGO, PLUSH)
	slab(0, 0.44, 0.66, 16.03, 8.76, 12.43, 2.41, fur, PLUSH)
	slab(0, 5.03, -0.61, 13.56, 2.51, 9.81, 2.11, INDIGO, PLUSH)
	for s: int in [-1, 1]:
		push(Vector3(s*5.63,4.63,2.67),Vector3(11,s*17,-s*12))
		taper(0,2.51,0,Vector2(6.69,5.61),Vector2(1.09,2.87),7.17,INDIGO,PLUSH)
		taper(0,2.21,2.41,Vector2(4.43,.93),Vector2(.36,.53),5.14,
			Color("ed7798"),PLUSH,Vector3(-11,0,0))
		taper(0,1.09,2.97,Vector2(2.69,.64),Vector2(.51,.34),2.17,FUCHSIA,PLUSH,Vector3(-12,0,0))
		pop()
		for i in 2:
			box(s * (6.81 + i * 0.51), -1.34 - i * 1.09, 5.89, 2.47, 0.57,
				0.67, ROYAL, PLUSH, Vector3(0, 0, s * (i * -17 + 6)))
		box(s * 0.73, 0.07, 7.01, 1.33, 0.81, 0.69, FLAX, PLUSH, Vector3(0, 0, s * 21))
		mask(s*.91,-.49,7.19,1.96,1.43,.99,.41,Color("bfa4c1"),PLUSH)
	_grin(Vector3(0, -1.73, 7.11), .73, false)
	mask(0,-2.31,7.66,1.54,2.13,.84,.54,ROSE)
	taper(0,.07,7.71,Vector2(.63,.77),Vector2(1.94,.81),.91,ROSE)
	for s: int in [-1, 1]:
		push(Vector3(s * 4.04, 0.86, 6.97), Vector3(0, 0, 12))
		joint(J.CAT_EYE)
		mask(0,0,0,4.17,4.26,.48,1.07,TAR,EYE)
		for k in 4:
			push(Vector3.ZERO,Vector3(0,0,k*90))
			taper(0,1.21,.37,Vector2(2.61,.61),Vector2(.23,.4),2.64,HONEY,LIT)
			pop()
		box(0, 0, .69, 1.54, 1.54, .53, LEMON, CORE, Vector3(0, 0, 45))
		pop()
	joint(J.CAT)
	for s: int in [-1,1]:
		for j in 2:
			wedge(Vector3(s*5.21,-1.41-j*.71,6.37),Vector3(s*(8.71+.24*rank),-1.09-j*1.39,4.89),
				Vector2(.53,.49),Vector2(.17,.24),INDIGO,PLUSH)
		mask(s*5.71,-1.44,6.94,1.91,1.01,.74,.26,ROSE,PLUSH)
	# A swept shell behind the ears terminates in two slim glint arcs.
	for i in range(-7,8):
		push(Vector3.ZERO, Vector3(0,0,-i*15))
		taper(0,10.79,.63,Vector2(3.16,4.77),Vector2(3.21,3.31),.77,SKY,GEM)
		wedge(Vector3(0,10.81,-1.11),Vector3(0,9.13,-5.54),
				Vector2(3.09,.94),Vector2(2.71,1.24),Color("6389d8"),GEM)
		wedge(Vector3(0,9.16,-5.43),Vector3(0,6.21,-7.94),
				Vector2(2.68,1.21),Vector2(1.94,1.06),SAPPHIRE,GEM)
		if i in [-5,-4,-3,1,4,5]:
			wedge(Vector3(0,10.88,2.18),Vector3(0,9.46,5.73),
					Vector2(2.89,.54),Vector2(2.61,.61),CLOUD,PORC)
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
		motif(STAR, Vector3(s * 8.91, 3.41 - s * 3.11, 4.04), 0.49, 0.57, WHEAT, LIT)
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
	plume([Vector3(6.37,16.44,.61),Vector3(10.81,15.87,.74),Vector3(14.77,17.79,.97),
			Vector3(16.34,19.33,1.14)],[Vector2(4.13,5.01),Vector2(5.17,5.67),
			Vector2(6.17,6.44),Vector2(6.11,6.71)],[silk,silk,GOLD],PLUSH)
	mask(17.79,20.21,1.13,5.84,5.07,5.26,1.29,INDIGO,PLUSH)
	for i in 3:
		var x := 16.06+1.67*i
		mask(x,22.13,3.27,1.69,3.44,2.07,.39,INDIGO,PLUSH)
		box(x,22.49,4.34,.91,1.17,.48,ROSE,PLUSH)
	mask(14.88,20.61,2.51,2.23,3.31,2.54,.61,INDIGO,PLUSH)
	var staff_top := 40.81 + (rank-1)*3.37
	var centre := Vector3(21.91,staff_top,-.47)
	var hub := centre - Vector3.UP*(6.93+rank*.88)
	var bottom := Vector3(17.44,15.71,1.31)
	box(17.81,19.06,1.16,8.11,.83,1.24,GOLD,BR)
	wedge(bottom,hub,Vector2(1.94,1.91),Vector2(1.56,1.51),GOLD,BR)
	link(hub,centre,1.83,1.9,GOLD,BR)
	for i in 5:
		var p := bottom.lerp(hub,.04+.23*i)
		var w := 2.74 + (i%2)*.94
		slab(p.x,p.y,p.z,w,1.37,w,.57,HONEY if i%2 else COPPER,BR)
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
			taper(0,y,0,Vector2(2.61,3.31),Vector2(1.72,1.93),4.12,GOLD,BR)
			box(0, y + 1.47, 0, 1.81, 1.27, 2.47, YELLOW, LIT)
			if path == 1:
				plume([Vector3(0,y+1.18,0),Vector3(1.41,y+3.91,0),Vector3(1.79,y+6.23,0)],
					[Vector2(2.46,2.41),Vector2(1.51,1.93),Vector2(.37,.48)],[FIRE,VERMILION],LIT)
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
	joint(J.SATURN, hub)
	push(hub, Vector3.ZERO)
	push(Vector3.ZERO, Vector3(-90, 0, 0))
	var radius := 7.31 + rank * .53
	ring(0, 0, 0, radius, 0.59, 0.71, GOLD, BR, 16)
	if rank >= 3:
		ring(0, 0, -0.11, radius + 1.67, 0.49, 0.51, SKY if path == 2 else WHEAT, LIT, 16)
	pop()
	var count := 3 if rank < 3 else 4
	for i in count:
		push(Vector3.ZERO, Vector3(0, i * 360.0 / count + 9, 0))
		var h := 4.87 if i % 2 == 0 else 2.39
		box(0, 0, radius * 0.5, 0.73, 0.71, radius, GOLD, BR)
		box(0, h * 0.49, radius, 0.69, h, 0.67, GOLD, BR)
		var p := Vector3(0, h, radius)
		var tint: Color = [AZURE, DRAGON, PLUM, VERDIGRIS][i]
		_world(p, 5.37 if i == 0 else 4.14, tint)
		slab(0, .13, radius, 1.61, 1.29, 1.67, .36, COPPER, BR)
		if i==2:
			push(p,Vector3(-67,0,-32))
			ring(0,0,0,2.84,.51,.49,HONEY,BR,12)
			pop()
		if i == 0:
			for j in [0,90,180,270]:
				push(p, Vector3(0,j,0))
				box(.69,.57,2.57,1.77,1.59,.67,MOSS)
				box(-.13,-.04,2.71,1.12,1.43,.57,LIME)
				box(-.87,-1.36,2.19,1.13,1.31,.93,JADE)
				pop()
			box(-.46,h+2.39,radius+.61,1.91,1.11,2.77,GRASS)
		elif i == 1:
			box(.46, h - .41, radius + 1.49, 2.03, .71, .57, WINE, GEM)
			box(-.74, h + .49, radius - 1.51, 1.06, .89, .61, PERSIMMON, GEM)
		pop()
	pop()
	if rank >= 3:
		joint(J.CAT)
		push(Vector3(-1.63, 36.91, -2.74), Vector3(-13, 0, 22 if path == 2 else 13))
		slab(0, 0, 0, 15.71, 1.63, 12.29, 3.41, GOLD, BR)
		slab(0, 0.96, 0, 13.87, 1.71, 10.81, 2.74, silk, PLUSH)
		plume([Vector3(0,1.36,0),Vector3(-.09,3.76,0),Vector3(-.87,6.49,0),
				Vector3(-2.71,8.77,.09),Vector3(-5.01,10.11,.07)],
			[Vector2(9.07,8.79),Vector2(7.63,7.67),Vector2(5.06,5.86),
				Vector2(2.69,3.23),Vector2(1.31,1.77)],[silk,GOLD,silk,LAPIS],COSMIC)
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
		taper(0,-2.13,0,Vector2(3.41,3.67),Vector2(4.61,4.37),5.69,INDIGO,PLUSH)
		joint(J.BOOK_BOOT,Vector3(0,-4.08,0))
		slab(0, -4.69, 0, 4.63, 3.57, 5.07, 1.07, WOOD)
		slab(0, -3.51, 0, 4.96, 1.41, 5.53, 1.21, GOLD, BR)
		mask(0, -5.91, 1.43, 4.97, 3.11, 8.43, 0.97, WOOD)
		slab(0, -6.87, 1.37, 5.09, 1.34, 8.47, 1.21, SHADOW)
		taper(0,-5.57,4.97,Vector2(5.07,2.07),Vector2(4.16,1.41),2.57,GOLD,BR,Vector3(-17,0,0))
		for j in 2:
			box(0,-4.51-j*.79,2.21+j*.54,3.61,.41,1.21,HONEY,BR,Vector3(0,0,s*(j*27-13)))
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
		for j in range(mini(rank,3)):
			push(Vector3(s*8.11,17.31+j*2.17,-4.11),Vector3(-14,0,s*(7+j*11)))
			joint(J.PAGE)
			inlay([Vector3(-3.41,0,3.41), Vector3(-3.29,4.19,3.37), Vector3(-3.26,6.09,1.91)],
				0,.41,PEARL,PLUSH)
			for i in 3:
				box(-.47,1.79+1.17*i,.26,4.29-i*.61,.37,.27,cover)
			pop()
	joint(J.SCHOLAR)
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
	# A velvet hood swept back around the open book. The lower edge
	# follows the diagonal of the book rather than a level headband.
	for s in [-1,1]:
		plume([Vector3(s*5.67,39.41,.67),Vector3(s*8.67,35.81,-.31),
				Vector3(s*9.41,31.83,-1.41),Vector3(s*8.61,27.61,-2.76)],
			[Vector2(4.14,9.79),Vector2(3.21,10.67),Vector2(3.03,10.84),Vector2(2.44,10.7)],
			[ROYAL,ROYAL,LAPIS],PLUSH)
		strip([Vector3(s*5.66,39.63,6.17),Vector3(s*8.69,35.89,5.18),
			Vector3(s*9.44,31.66,4.11),Vector3(s*8.69,27.56,2.84)],.84,1.09,GOLD,BR)
		box(s*8.76,28.04,3.16,1.79,1.81,1.37,HONEY,BR,Vector3(0,0,45))
	for j in range(-2,3):
		var x := 3.54*j
		plume([Vector3(x,37.71,-3.41),Vector3(x,33.71,-7.63+absf(x)*.27),
				Vector3(x,26.34,-8.41+absf(x)*.27)],
			[Vector2(3.86,4.01),Vector2(3.67,3.11),Vector2(3.94,2.79)],
			[ROYAL if j%2 else LAPIS],PLUSH)
	# Tuck the left thumb over the fore edge to hold the book open.
	plume([Vector3(-6.56,26.11,.43),Vector3(-9.53,25.66,3.04),Vector3(-8.84,25.46,6.26)],
		[Vector2(4.71,4.69),Vector2(4.41,4.34),Vector2(4.11,3.76)],[LAPIS,ROYAL],PLUSH,Vector3.UP)
	box(-8.74,25.77,6.31,4.03,3.8,1.4,GOLD,BR,Vector3(0,23,0))
	mask(-8.61,26.27,7.53,3.53,3.73,3.71,.83,PEACH,PLUSH)
	box(-8.96,28.66,7.23,1.46,2.91,2.33,PEACH,PLUSH,Vector3(-19,0,-27))
	for j in 3:
		box(-8.74,25.23+j*1.04,9.81,2.71,1.03,1.41,PEACH,PLUSH,Vector3(0,7,-13))
	joint(J.BOOK_HAND,Vector3(6.66,26.76,1.71))
	plume([Vector3(5.41,26.63,1.31),Vector3(9.04,26.96,2.16),
			Vector3(11.14,29.81,4.07)],[Vector2(3.97,4.03),Vector2(4.71,4.98),Vector2(5.01,5.61)],[ROYAL,LAPIS],PLUSH)
	wedge(Vector3(10.09,28.61,3.27),Vector3(11.17,29.96,4.11),Vector2(5.31,5.83),Vector2(5.27,5.64),GOLD,BR)
	mask(11.89,31.11,5.11,3.73,3.74,3.69,.74,PEACH,PLUSH)
	for i in 3:
		box(11.17+i*.94,30.96,6.71,1.13,1.77,1.16,PEACH,PLUSH,Vector3(11,0,-21))
	wedge(Vector3(12.14,31.17,5.77),Vector3(14.14,34.23,7.17),Vector2(1.91,1.92),Vector2(1.31,1.21),PEACH,PLUSH)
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
	joint(J.SCHOLAR)
	push(Vector3(0, 33.54, 0.44), Vector3(-13, 5, 3))
	slab(0, 0, -1.01, 14.41, 8.44, 12.67, 3.11, COCOA, PLUSH)
	mask(0, -0.47, 3.61, 12.56, 8.37, 5.96, 2.19, PEACH, PLUSH)
	mask(0, -0.97, 5.11, 10.71, 7.11, 3.41, 1.73, PEACH, PLUSH)
	_grin(Vector3(0, -2.83, 7.21), .88)
	mask(0,-.94,7.06,1.91,1.31,1.43,.37,PEACH)
	for s: int in [-1, 1]:
		for k in 3:
			taper(s*(5.91+.39*k),1.61-1.36*k,4.41-k*1.31,Vector2(1.41,2.19),Vector2(3.01,3.61),
				5.61,FLAX if k%2==0 else LICHEN,PLUSH,Vector3(-9,0,s*16))
		for k in 3:
			box(s * (0.89 + 1.91 * k), 3.21 - k * 0.13, 5.81,
				2.31, 3.44 - (k % 2) * 0.63, 2.37, BONE if k % 2 else FLAX,
				PLUSH, Vector3(-24, 0, -s * 19))
		push(Vector3(s * 3.42, 0.83, 7.11))
		mask(0,0,0,5.46,5.39,1.41,1.21,GLAZE,PORC)
		joint(J.BOOK_EYE)
		mask(.21,.13,.82,4.43,4.33,.77,1.23,LAGOON,GEM)
		mask(.21,-.13,1.21,3.79,3.84,.66,.97,AZURE,GEM)
		mask(.31,.47,1.54,3.27,3.37,.69,.76,TAR,PLUSH)
		box(-.64,1.23,1.91,1.31,1.37,.51,GLAZE,EYE)
		box(1.23,-.39,1.94,.63,.77,.34,SKY,LIT)
		joint(J.SCHOLAR)
		ring(0,0,.74,2.93,.84,2.11,GOLD,BR,12)
		ring(0,0,1.74,2.91,.56,.6,HONEY,BR,12)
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
	_folio(Vector3(0, 39.47, -1.31), 12.39, 16.71, 16, cover)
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
	_paper_dragon(Vector3(-18.47, 34.11, 2.84), 0, AZURE if path == 1 else DRAGON)
	if rank >= 2:
		_paper_dragon(Vector3(18.92, 43.77, -1.94), 1, FUCHSIA if path == 2 else AZURE)
		push(Vector3(-5.73, 41.01, 4.41), Vector3(-7, 0, 34))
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
		_paper_dragon(Vector3(-17.41, 53.84, 2.61), 2, COOL)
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
		_paper_dragon(Vector3(-18.96, 19.31, 2.14), 2, YELLOW)
		joint(J.SCHOLAR)
		# Fracture. Three obsidian nibs split the sky into jagged ink strokes.
		for i in range(-1, 2):
			push(Vector3(i * 4.17, 46.41, -8.17), Vector3(-14, 0, -i * 28))
			var h := 10.46 - absf(i) * 2.43
			inlay([Vector3(-1.44,-.73,1.44),Vector3(-2.31,h*.43,2.31),
				Vector3(-1.94,h*.69,1.94),Vector3(-.21,h+3.4,.21)],0,2.49,PLUM,GEM)
			inlay([Vector3(-1.63,h*.49,1.63),Vector3(-.21,h+3.31,.21)],1.29,.56,HONEY,BR)
			box(0,h*.87,1.63,.39,h*.72,.41,VELVET)
			box(0,h*.63,1.74,1.11,1.14,.47,FUCHSIA,LIT,Vector3(0,0,45))
			for s in [-1,1]:
				box(0,h*(.09+.24*s),0,3.99,1.04,3.49,COPPER,BR)
			pop()

func _volume(at: Vector3, yaw: float, dims: Vector3, tone: Color) -> void:
	push(at, Vector3(0, yaw, 0))
	var w := dims.x
	var h := dims.y
	var d := dims.z
	for i in 5:
		box(0,(i-2)*(h-.77)/5.,0,w-1.01+.21*(i%2),(h-.77)/5.,d-.79+.23*(i%2),
			FLAX if i%2 else BONE,PLUSH)
	for s: int in [-1, 1]:
		box(0, s * (h * 0.5 - 0.41), 0, w, 0.87, d, tone)
		for k in [-1,1]:
			box(k*(w*.5-1.07),s*(h*.5-.41),-d*.5+1.13,2.33,1.04,2.43,GOLD,BR)
			box(k*(w*.5-.61),s*(h*.5-.41),-d*.5+2.64,1.61,1.07,1.11,COPPER,BR)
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

	if width>10.:
		joint(J.FOLIO_LEAF,at+Vector3.UP*2.93)
		push(at+Vector3.UP*2.93,Vector3(-6,0,0))
		box(width*.37,.19,0,width*.74,.34,depth*.87,PEARL,PLUSH)
		for k in 4:
			box(width*.37,.21,(k-1.5)*2.11,width*(.41-k*.034),.47,.49,tone if k==0 else FLAX)
		pop()

func _paper_dragon(at: Vector3, species: int, tone: Color) -> void:
	push(at, Vector3(-11, -42 if species == 1 else 42, species*11-11))
	joint(J.KITE)
	var belly := ICE if path == 1 else WHEAT
	plume([Vector3(-.81,.23,-10.07),Vector3(1.89,-1.64,-7.24),
			Vector3(1.59,-1.61,-4.61),Vector3(0,0,-1.36),
			Vector3(0,.63,1.63),Vector3(0,2.97,3.46)],
		[Vector2(.33,.34),Vector2(.91,1.07),Vector2(1.34,1.61),
			Vector2(3.07,3.21),Vector2(2.73,2.41),Vector2(1.77,1.93)],
		[tone,tone,tone,tone,tone],0,Vector3.UP)
	for i in 3:
		box(-1.81-i*1.73,.49+i*.57,-11.13-1.13*i,.83,.74,1.39,belly,LIT,Vector3(16,54,i*41))
		taper(0,1.69-i*.39,.37-i*1.83,Vector2(.91,1.21),Vector2(.36,.29),1.76,
			tone.lightened(.21),0,Vector3(-23,0,0))
	mask(0,3.29,3.86,3.89,2.94,4.36,.68,tone)
	mask(0,2.89,5.94,3.29,1.69,3.06,.41,tone)
	box(0,1.91,5.91,2.89,.76,2.77,belly)
	for s: int in [-1,1]:
		joint(J.KITE)
		wedge(Vector3(s*1.16,4.27,3.41),Vector3(s*2.31,6.31,1.63),
			Vector2(1.47,1.56),Vector2(.23,.36),belly)
		wedge(Vector3(s*1.27,.31,.91),Vector3(s*2.13,-1.81,1.19),
			Vector2(1.59,1.47),Vector2(.94,.83),tone)
		box(s*1.91,3.71,4.96,.77,.99,1.14,INK)
		box(s*2.08,3.86,5.33,.61,.47,.61,GLAZE,EYE)
		box(s*1.19,3.59,7.01,.47,.61,.86,tone.darkened(.48))
		joint(J.KITE_WING if s==1 else J.KITE_LEFT)
		var heel := Vector3(s*.83,.13,.49)
		var knuckle := Vector3(s*4.41,5.61,1.17)
		var point := Vector3(s*8.47,6.49,-4.41)
		plume([heel,knuckle,point],[Vector2(1.24,1.41),Vector2(.94,1.16),Vector2(.26,.54)],[tone])
		var spur := Vector3(s*5.87,1.49,-5.61)
		var trailing := Vector3(s*.86,-.43,-2.89)
		panel(heel,knuckle,spur,trailing,.46,belly)
		panel(knuckle,point,spur,spur,.51,PEARL)
		wedge(knuckle,spur,Vector2(.76,.73),Vector2(.34,.39),tone)
		wedge(trailing,spur,Vector2(.64,.83),Vector2(.39,.59),tone)
	pop()

func _cloud_ram() -> void:
	var wool := Color("282554") if path == 0 else Color("273e77") if path == 1 else Color("3f2253")
	joint(J.SHEEP)
	slab(0, 19.11, 0, 19.64, 10.94, 21.11, 4.74, wool, PLUSH)
	slab(0, 23.73, -1.31, 16.71, 8.13, 18.26, 3.71, wool, PLUSH)
	for i in 14:
		var a := TAU * i / 14.0
		var shade := wool.lightened((i % 3) * 0.056)
		var x := sin(a) * 8.61
		var z := cos(a) * 10.29 - 1.91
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
			push(Vector3(s * 6.97, 16.84, j * 6.66), Vector3(0, s * 9, s * 17))
			joint(J.HOOF)
			_tuft(Vector3(0, -1.46, 0), 6.06, FLAX)
			_tuft(Vector3(0, -3.74, 0), 4.91, GLAZE)
			slab(0, -6.01, 0, 3.76, 1.41, 4.09, 0.89, GOLD, BR)
			for k in [-1, 1]:
				box(k * 0.89, -7.91, 0.29, 1.71, 2.69, 3.97, INDIGO,
					PLUSH, Vector3(11, k * 4, 0))
			pop()
	joint(J.SHEEP)
	for i in range(-5,6):
		var a := float(i)*.231
		var x := 12.19*sin(a)
		var y := 16.44 + .164*i*i
		var z := 13.49*cos(a)
		push(Vector3(x,y,z),Vector3(0,rad_to_deg(a),i*6))
		if i%2==0:
			push(Vector3.ZERO,Vector3(0,0,90))
			ring(0,0,0,1.26,.56,.71,GOLD,BR,8)
			box(0,1.16,.39,.86,.47,.36,HONEY,BR)
			pop()
		else:
			box(0,0,0,3.37,.71,.91,GOLD,BR)
		pop()
	for s in [-1,1]:
		link(Vector3(s*11.04,20.51,5.37),Vector3(s*12.11,20.63,.71),1.46,1.17,GOLD,BR)
		box(s*11.48,20.54,4.11,1.93,2.03,1.74,COPPER,BR)
		_tuft(Vector3(s*4.89,20.39,7.83),6.24,wool)
	# A cleft bell suspended from a single ring. The spark follows the striker.
	joint(J.RAM_BELL,Vector3(0,16.63,13.46))
	taper(0,14.66,13.74,Vector2(5.44,4.33),Vector2(3.77,3.11),3.87,GOLD,BR)
	slab(0,13.07,13.71,6.57,1.16,5.04,1.11,HONEY,BR)
	box(0,13.66,15.97,.51,2.31,.87,COCOA)
	slab(0,12.37,13.67,5.66,.61,4.31,1.21,WINE)
	box(0,11.74,13.79,2.13,2.23,2.26,COPPER,BR,Vector3(0,0,45))
	_rivet(0,15.07,15.81,2.33,INDIGO)
	box(0,15.07,16.26,1.47,1.47,.87,COOL if path==1 else YELLOW,LIT,Vector3(0,0,45))
	tip(Vector3(0,15.07,16.91))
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
	push(Vector3(0,24.62,10.21),Vector3(-13,0,0))
	joint(J.SHEEP_FACE)
	slab(0,0,0,15.91,10.11,11.61,2.69,FLAX,PLUSH)
	mask(0,-.19,4.04,14.49,9.93,4.27,2.21,PEACH,PLUSH)
	mask(0,-.67,5.07,13.33,8.76,2.61,1.94,Color("ffe2c7"),PLUSH)
	inlay([Vector3(-1.63,-3.54,1.63),Vector3(-2.61,-2.93,2.61),
		Vector3(-3.09,-.89,3.09),Vector3(-2.67,-.41,2.67)],6.44,.71,Color("491728"),0)
	inlay([Vector3(-1.53,-3.11,1.53),Vector3(-2.21,-2.71,2.21),
		Vector3(-2.56,-.87,2.56)],6.88,.41,GLAZE,0)
	box(0,-1.81,7.11,4.77,.17,.21,FLAX)
	for s: int in [-1,1]:
		joint(J.SHEEP_FACE)
		box(s*.86,-1.97,7.17,.19,2.19,.21,FLAX)
		box(s*.59,.29,6.79,1.33,.71,.67,WINE,0,Vector3(0,0,s*21))
		mask(s*5.29,-1.06,6.58,2.19,1.21,.77,.33,ROSE)
		joint(J.RAM_EYE,Vector3(s*3.83,1.24,6.53))
		plume([Vector3(3.83*s-1.81,.91,6.62),Vector3(3.83*s-1.04,1.86,6.61),
				Vector3(3.83*s,2.17,6.61),Vector3(3.83*s+1.04,1.86,6.61),Vector3(3.83*s+1.81,.91,6.62)],
			[Vector2(.71,.54),Vector2(1.09,.63),Vector2(1.17,.66),Vector2(1.06,.61),Vector2(.71,.54)],[TAR])
		push(Vector3(s*6.81,1.61,1.61),Vector3(-3,s*11,-s*18))
		joint(J.RAM_EAR)
		plume([Vector3.ZERO,Vector3(s*3.41,-.51,.89),Vector3(s*6.54,-2.16,1.91)],
			[Vector2(2.61,3.46),Vector2(5.17,3.91),Vector2(3.16,2.84)],[GLAZE,BONE],PLUSH)
		wedge(Vector3(s*1.61,-.37,2.11),Vector3(s*5.81,-2.17,3.03),
			Vector2(1.31,2.18),Vector2(1.24,1.43),ROSE,PLUSH)
		_tuft(Vector3(s*6.04,-1.69,2.09),2.97,GLAZE)
		_tuft(Vector3(s*3.67,.97,.67),3.36,GLAZE)
		pop()
	joint(J.SHEEP_FACE)
	for i in 5:
		_tuft(Vector3((i - 2) * 2.79, 4.56 + 0.84 * (i % 2), 2.97 - absf(i - 2.0) * 0.57),
			4.63 if i % 2 else 4.07, GLAZE)
	pop()
	for s: int in [-1, 1]:
		push(Vector3(s*5.37,29.57,9.21), Vector3(-13,s*12,0))
		joint(J.HORN)
		var colours := [YELLOW, ORANGE, VERMILION, FUCHSIA, VIOLET, COBALT, AZURE, BERYL, CITRON]
		var bones: Array[Vector3]=[]
		var sections: Array[Vector2]=[]
		var hues: Array[Color]=[]
		for i in 20:
			var a := deg_to_rad(i*21.-19.)
			var r := 6.51-.274*i
			var q := Vector3(s*(5.59-r*cos(a)),2.07+r*sin(a), .36+i*.24)
			var w := 4.19-i*.159
			bones.append(q)
			sections.append(Vector2(w,w*1.19))
			var c: Color=colours[(i>>1)%colours.size()]
			if path==1: c=c.lerp(COOL,.23)
			if path==2: c=c.lerp(FIRE,.21)
			hues.append(c.lerp(GLAZE,.067*(i%2)))
		plume(bones,sections,hues,Finish.VITREOUS)
		for i in range(2,17,3):
			var p:=bones[i]
			var width:=sections[i].y
			box(p.x,p.y,p.z+width*.52,.64,.67,.34,GLAZE,PORC,Vector3(0,0,45))
		pop()

func _storm_clouds(wool: Color) -> void:
	# Low trailing condensate and detached droplets are present in every form.
	joint(J.FLOAT, Vector3(0, 16, -9.21))
	for s: int in [-1, 1]:
		for j in range(1+mini(rank,3)):
			var p := Vector3(s*(12.63+j*1.56),21.41+j*1.37,-6.71+j*1.47)
			joint(J.RAM_FLOCK,p)
			_tuft(p,6.89-j*.67,wool.lightened(.039*j))
		joint(J.FLOAT,Vector3(0,16,-9.21))
		_tuft(Vector3(s * 12.31, 19.74, -7.43), 6.41, wool)
		_tuft(Vector3(s * 15.26, 17.81, -7.31), 4.47, wool.lightened(0.09))
		_droplet(Vector3(s * 15.61, 14.51, -7.44))
		_droplet(Vector3(s * 12.63, 13.84, -7.04))
		_droplet(Vector3(s * 7.79, 13.66, -11.47))
		if rank == 1:
			_arc_flash(Vector3(s*14.73,19.91+s*1.11,-2.41),s,.86)
		joint(J.FLOAT, Vector3(0, 16, -9.21))
	var h := 32.89+3.83*(rank-1)
	for i in range(-4,5):
		var p := Vector3(i*4.17,h+4.34*cos(i*.53)+1.81*sin(i*2.27),-8.74+.11*i*i)
		var w := 8.79-absf(i)*.56
		joint(J.RAM_FLOCK,p)
		_tuft(p,w,wool.lightened(.03*(absi(i)%3+1)))
		if rank>=2 or i in [-3,-2,1]:
			_tuft(p+Vector3(-.47,w*.46,-.61),w*.81,wool.lightened(.18))
		if rank>=2:
			_tuft(p+Vector3(.47,-w*.16,-4.13),w*.79,wool.lightened(.09))
		if absi(i)>=3:
			_droplet(p-Vector3.UP*3.56)
		if absi(i)==4:
			_arc_flash(p+Vector3(signf(i)*2.73,-1.24,2.94),signf(i),.93 if rank<3 else 1.21)
	# Break up the far side of the storm and draw it down into the lower bank.
	for i in [-1,1]:
		var edge:=Vector3(i*17.93,h-3.84,-8.31)
		joint(J.RAM_FLOCK,edge)
		_tuft(edge,6.83,wool)
		_tuft(edge+Vector3(i*2.97,-1.94,1.53),4.63,wool.lightened(.11))
		_droplet(edge+Vector3(i*3.14,-3.97,1.91))
		if rank>=2:
			var crest:=edge+Vector3(i*1.36,7.07,2.01)
			joint(J.RAM_FLOCK,crest)
			_tuft(crest,6.13,wool.lightened(.16))
			_tuft(crest+Vector3(-1.53*i,3.16,0),4.39,wool.lightened(.23))
			for j in 3:
				box(crest.x+(j-1)*2.17,crest.y-.21+sin(j*2.1),crest.z+3.06,
					.81,1.31,.84,SKY,GEM,Vector3(0,0,45))
			if rank==2:
				_arc_flash(Vector3(i*13.96,20.79,3.36),i,.86)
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
			taper(0,2.83,0,Vector2(4.91,4.53),Vector2(2.11,2.01),11.34,GOLD,BR)
			mask(0,8.49,0,4.41,4.39,3.79,1.14,WHEAT,LIT)
			taper(0,11.27,0,Vector2(2.77,2.74),Vector2(.42,.44),4.91,LEMON,CORE)
			for k in [-1,1]:
				wedge(Vector3(s,3.87,0),Vector3(s*2.71,8.97,3.66*k),
					Vector2(1.59,1.67),Vector2(.41,.63),YELLOW,LIT)
			for i in 3:
				mask(0, -1.11 + 2.14 * i, 0, 5.77 - i * 0.47, 1.36, 5.43, 0.46,
					VIOLET if i % 2 else YELLOW, GEM)
			pop()

func _droplet(p: Vector3) -> void:
	joint(J.RAIN, p)
	taper(p.x,p.y+.16,p.z,Vector2(1.59,1.61),Vector2(.27,.26),2.17,AZURE,GEM)
	taper(p.x,p.y-1.24,p.z,Vector2(.94,.91),Vector2(1.59,1.61),.77,COOL,GEM)
	box(p.x - 0.21, p.y - 0.66, p.z + 0.74, 0.54, 0.74, 0.39, ICE, LIT)

func _arc_flash(p: Vector3, s: float, strength: float) -> void:
	push(p)
	joint(J.THUNDER)
	var points: Array[Vector3] = [Vector3.ZERO, Vector3(s * 3.24, -4.49, 0.13) * strength,
		Vector3(s * 0.46, -4.01, 0.23) * strength, Vector3(s * 4.34, -9.43, 0.34) * strength,
		Vector3(s * 1.31, -8.89, 0.39) * strength, Vector3(s * 4.73, -14.71, 0.67) * strength]
	var pigment := COOL if path == 1 else YELLOW
	for i in range(1,points.size()):
		var width:=1.89-i*.147
		var a:=points[i-1]
		var b:=points[i]
		var gleam:=Vector3.BACK*.64
		wedge(a,b,Vector2(1.21,width),Vector2(1.17,.51),pigment,LIT,Vector3.BACK)
		wedge(a+gleam,b+gleam,Vector2(.74,width*.61),Vector2(.19,.34),
			ICE if path==1 else LEMON,LIT,Vector3.BACK)
		if i<points.size()-1:
			box(b.x,b.y,b.z,.96,.91,1.11,pigment,LIT,Vector3(0,0,45))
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
	# Keep the keel below the wing hinge and draw the rump back in
	# line with the two long steering feathers.
	plume([Vector3(0,17.11,-8.11),Vector3(0,18.34,-4.21),
			Vector3(0,20.81,1.74),Vector3(0,24.46,4.11),Vector3(0,27.63,5.54)],
		[Vector2(5.71,5.17),Vector2(9.84,8.74),Vector2(11.79,9.97),
			Vector2(12.13,10.29),Vector2(9.31,7.36)],[back,throat,back,throat],0,Vector3.UP)
	plume([Vector3(0,15.81,-4.11),Vector3(0,16.17,2.11),Vector3(0,19.47,6.89),
			Vector3(0,23.83,8.64)],[Vector2(3.16,1.89),Vector2(5.61,2.74),
			Vector2(6.76,2.16),Vector2(7.07,2.56)],[FLAX,BONE,GLAZE],PLUSH,Vector3.UP)
	for s in [-1,1]:
		for k in 4:
			var p := Vector3(4.86*s,24.04-k*1.11,5.21-k*2.56)
			wedge(p,p+Vector3(-.69*s,-7.41+k*.53,-3.87),
				Vector2(2.91,3.49),Vector2(.71,.97),
				throat if k%2 else back,0,Vector3.RIGHT)
		for j in 6:
			var a := Vector3((6.61-.44*j)*s,23.44-.99*j,.57-1.33*j)
			box(a.x,a.y,a.z,1.44,1.47,1.49,HONEY if j%2==0 else GOLD,BR,Vector3(0,45,34))
	# The mantle braces the sun wheel without filling the space inside it.
	strip([Vector3(0,20.11,-5.76),Vector3(0,24.97,-8.16),Vector3(0,27.37,-6.36),
		Vector3(0,32.77+(rank-1)*.83,-4.41)],2.31,2.11,GOLD,BR)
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
	push(Vector3(0,30.07,6.43),Vector3(-8,0,0))
	casing(-4.71,-2.04,4.11,5.71,2.49,back)
	casing(-2.04,2.87,5.71,5.93,2.49,throat)
	casing(2.87,4.84,5.93,4.13,2.26,throat.lightened(.037))
	slab(0,4.76,0,8.19,1.33,8.19,1.81,throat.lightened(.13))
	mask(0,-1.87,4.97,8.78,6.11,3.46,1.66,BONE,PLUSH)
	mask(0,-2.69,5.66,5.77,4.81,3.39,1.19,GLAZE,PLUSH)
	for s: int in [-1, 1]:
		push(Vector3(s * 4.47, 1.11, 4.57), Vector3(0, s * 43, 0))
		mask(0, 0, 0, 4.21, 4.11, 1.41, 1.17, back)
		joint(J.DAWN_EYE)
		mask(0, .04, .84, 3.74, 3.86, 1.36, .96, TAR, EYE)
		box(-0.69, 0.63, 1.59, 1.14, 1.09, 0.56, GLAZE, EYE)
		box(0.69, -0.73, 1.57, 0.66, 0.71, 0.51, BERYL, GEM)
		joint(J.HUM)
		box(0, 2.71, 0.46, 4.69, .86, 1.26, CITRON if path == 0 else HONEY,
			0, Vector3(0, 0, -s * 13))
		pop()
		for i in 3:
			var base := Vector3(s*(4.71-1.71*i),1.46+i,-1.37)
			wedge(base,base+Vector3(s*.91,1.17+i*.51,-6.61),
				Vector2(3.47,2.76),Vector2(.39,.93),[throat,back,throat][i])
	# The two parts of the bill form a narrow V as the first beam escapes.
	joint(J.BEAK, Vector3(0,0,5.41))
	var reach := 4.06 if path==1 else .0
	var point := Vector3(0,2.91,21.91+reach)
	wedge(Vector3(0,.67,5.71),point,Vector2(3.41,2.91),Vector2(.34,.44),WINE)
	wedge(Vector3(0,1.87,6.71),point+Vector3.UP*.26,Vector2(2.41,.77),Vector2(.16,.27),DRAGON)
	wedge(Vector3(0,2.21,6.89),point+Vector3.UP*.43,Vector2(.81,.41),Vector2(.16,.21),ROSE,GEM)
	if path==1:
		for i in 3:
			ring(0,1.41+i*.21,10.31+i*2.07,2.19-.31*i,.71,.94,GOLD,BR)
	tip(point)
	joint(J.DAWN_MOUTH, Vector3(0,-.77,5.71))
	wedge(Vector3(0,-.69,5.77),Vector3(0,2.47,21.19+reach),Vector2(2.96,1.14),
		Vector2(.33,.41),PERSIMMON)
	wedge(Vector3(0,-.83,6.31),Vector3(0,-.44,10.66),Vector2(2.79,1.01),Vector2(1.71,.63),GOLD,BR)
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
	for i in range(-3,4):
		var root := Vector3(i*1.01,18.11,-5.63)
		joint(J.DAWN_TAIL,root)
		var length := 12.61+rank*1.38-2.11*absf(i)
		var a := root+Vector3(i*.83,-.34*length,-.56*length)
		var b := root+Vector3(i*1.34,-.57*length,-length)
		plume([root,a,b,b+Vector3(i*.06,-.68,-1.79)],
			[Vector2(2.13,1.84),Vector2(3.21,2.11),Vector2(1.81,1.41),Vector2(.51,.51)],
			[back,throat if i%2 else palette[2],GOLD],0,Vector3.UP)
		wedge(root+Vector3.UP*.76,a+Vector3.UP,Vector2(1.34,.81),Vector2(.33,.63),palette[4],GEM)
	for s: int in [-1, 1]:
		joint(J.HUM)
		push(Vector3(s * 5.66, 24.17, -0.69), Vector3(0, s * 39, 0))
		mask(0, 0, 0, 6.63, 6.74, 5.41, 1.66, GOLD, BR)
		mask(0, 0, 2.73, 5.39, 5.31, 1.39, 1.31, SAPPHIRE, GEM)
		box(0, 0, 3.77, 2.94, 2.94, 1.14, DRAGON, GEM, Vector3(0, 0, 45))
		box(0, 0, 4.39, 1.41, 1.43, 0.71, HONEY, BR, Vector3(0, 0, 45))
		pop()
		_ribbon(Vector3(s * 6.47, 21.91, 0.03), 0.61, back)
		var spread := .951+.041*rank
		var primaries := [Vector3(24.91,13.41,-6.89),Vector3(24.37,10.51,-5.61),Vector3(22.87,7.46,-3.87),
			Vector3(20.96,4.89,-2.39),Vector3(18.34,2.51,-1.36),Vector3(15.09,1.39,-.17)]
		var trailing := [Vector3(24.37,3.11,-.31),Vector3(23.01,.16,.49),Vector3(20.33,-2.44,1.41),
			Vector3(16.97,-4.21,1.91),Vector3(13.81,-5.83,2.71)]
		for j in 2:
			var root := Vector3(s * 4.37, 23.61 - j * 1.37, -1.97 * (1 - j))
			joint(J.PRIMARY if j == 0 else J.SECONDARY, root)
			# Swept primaries, shorter trailing feathers and an articulated
			# row of small coverts hide the fold as the wing reverses.
			for i in (6 if j==0 else 5):
				var delta:Vector3 = (primaries if j==0 else trailing)[i]
				var start := root+Vector3(s*1.14,1.41-i*.51,-.84+.37*i)
				var end := root + delta*Vector3(s*spread,1.,1.)
				var a := atan2(end.y-start.y,absf(end.x-start.x))
				var crest := start.lerp(end,.54)+Vector3(0,1.27 if j==0 else -2.31,.63)
				var shoulder := start.lerp(crest,.56)
				var cuff := crest.lerp(end,.87)
				var w := (3.43 if j==0 else 3.27)
				var tint: Color=palette[mini(4,3+i%2)]
				plume([start,shoulder,crest,cuff,end],
					[Vector2(1.63,1.54),Vector2(w*.76,1.64),Vector2(w,1.69),
						Vector2(w*.93,1.47),Vector2(w*.67,1.11)],
					[palette[0],palette[1+i%2],tint,GOLD])
				var lift := Vector3(0,0,.88)
				wedge(shoulder+lift,crest+lift,Vector2(.51,.51),Vector2(.42,.81),
					palette[2],0,Vector3.BACK)
				wedge(crest+lift,cuff+lift,Vector2(.37,.67),Vector2(.43,.54),
					palette[1 if i%2==0 else 2],0,Vector3.BACK)
				var slash := crest.lerp(cuff,.41)
				slash.z += .91
				box(slash.x,slash.y,slash.z,.49,2.74,.42,palette[2],0,Vector3(0,0,rad_to_deg(a)*s))
				if i==0 or (rank>=3 and i==4):
					var ridge := Vector3(-s*sin(a),cos(a),0)*(1.37 if i==0 else -1.36)
					wedge(start,crest+ridge,Vector2(1.56,1.71),Vector2(.79,1.51),GOLD,BR)
					wedge(crest+ridge,end+ridge*.63,Vector2(.79,1.51),Vector2(.61,1.16),HONEY,BR)
				wedge(start+lift,shoulder+Vector3.BACK*1.41,Vector2(1.84,1.69),
					Vector2(1.37,1.08),palette[i%2],0,Vector3.BACK)
			if j == 1 and path == 2:
				var end := root + Vector3(s * 13.41, 0.13, 1.66)
				mask(end.x, end.y, end.z, 4.54, 4.61, 3.41, 1.19, GOLD, BR)
				box(end.x, end.y, end.z + 1.87, 2.83, 2.87, 1.63, COOL, LIT, Vector3(0, 0, 45))

func _sun_disk() -> void:
	var rad := 6.01 + (rank-1)*1.04
	var p := Vector3(0,38.67+(rank-1)*1.87,-5.47)
	joint(J.HUM)
	push(p, Vector3(-11, 0, 0))
	ring(0, 0, 0, rad, 1.23, 1.63, GOLD, BR, 12)
	ring(0, 0, 0.51, rad - 1.07, 0.77, 1.39, WHEAT, LIT, 12)
	# Two bevelled hearts share the same crown and keel, so the jewel
	# reads as cut stone from behind as well as through the disk.
	var crown:=Vector3(0,.17,0)*rad
	var apex:=Vector3(.26,.47,0)*rad
	var bridge:=Vector3(.61,.33,0)*rad
	var side:=Vector3(.64,.04,0)*rad
	var keel:=Vector3(0,-.66,0)*rad
	var hue:=Color("159ce4") if path==2 else Color("db0d32")
	for s in [-1,1]:
		var edge: Array[Vector3]=[crown,apex,bridge,side,keel]
		for k in edge.size():
			edge[k].x*=s
		for d in [-1,1]:
			var table:=Vector3(s*.29,.13,d*.28)*rad
			var point:=Vector3(0,-.26,d*.17)*rad
			panel(edge[0],edge[1],table,table,.46,hue.lightened(.21),GEM)
			panel(edge[1],edge[2],table,table,.49,hue.lightened(.41),GEM)
			panel(edge[2],edge[3],table,table,.51,hue.lightened(.1),GEM)
			panel(edge[3],keel,point,table,.49,hue.darkened(.16),GEM)
			panel(crown,table,point,point,.49,hue,LIT)
			if s==1:
				panel(crown,point,keel,keel,.61,hue.darkened(.07),GEM)
		for k in 4:
			link(edge[k],edge[k+1],.71,.81,hue.lerp(HONEY,.37),GEM)
			if k==1 or k==3:
				wedge(edge[k],edge[k].normalized()*rad,Vector2(.56,.74),Vector2(.49,.43),GOLD,BR)
	box(-rad*.36,rad*.29,rad*.24,1.49,.67,.84,GLAZE,EYE,Vector3(0,0,31))
	pop()
	joint(J.AUREOLE, p)
	var rays := 8 if rank == 1 else 12
	for i in rays:
		push(p, Vector3(0, 0, i * 360. / rays))
		var length := 1.93 + .94 * (i % 2) if rank == 1 else 3.11 + (i % 2) * 1.41 + rank * .36
		taper(0,rad+length*.51,0,Vector2(2.91,2.37),Vector2(1.97,1.77),length,GOLD,BR)
		box(0,rad+length*.69,.66,1.06,length*.67,1.31,HONEY,BR)
		if rank >= 3:
			box(0, rad + length, 0, 1.56, 2.09, 1.46, COOL if path == 2 else YELLOW,
				GEM, Vector3(0, 0, 45))
		pop()
	if rank >= 3:
		# A second pair of solar collectors above the flight feathers.
		joint(J.HUM)
		for s: int in [-1, 1]:
			link(p+Vector3(s*rad,-.71,-.61),p+Vector3(s*(rad+3.19),-.71,-1.07),1.61,1.71,COPPER,BR)
			push(p + Vector3(s * (rad + 2.74), -0.71, -1.07), Vector3(-17, s * 11, -s * 41))
			joint(J.HUM)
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
			box(0,0,0,4.31,4.34,3.71,COOL if s<0 else HONEY,GEM,Vector3(0,0,45))
			taper(0,0,2.23,Vector2(2.77,2.71),Vector2(1.41,1.41),2.61,
				COOL if s<0 else YELLOW,LIT,Vector3(90,0,0))
			tip(Vector3(0,0,3.57))
			pop()

func _panda() -> void:
	var silk := LAGOON if path == 0 else EMERALD if path == 1 else WINE
	var trim := VERDIGRIS if path == 0 else BERYL if path == 1 else GOLD
	# One planted paw, one high kick and a large striped tail as counterweight.
	joint(J.PANDA)
	push(Vector3(-3.16, 9.31, 0.13), Vector3(0, 16, 0))
	slab(0,-3.11,.71,3.97,4.84,5.61,.91,COCOA,PLUSH)
	slab(0,-4.97,.81,4.26,1.03,5.69,1.13,SHADOW,PLUSH)
	slab(0, -1.33, 0, 4.47, 1.31, 4.81, 0.97, GOLD, BR)
	slab(0, 2.06, 0, 6.91, 5.73, 7.17, 1.63, TAR, PLUSH)
	slab(0, 4.97, 0, 7.49, 3.36, 7.34, 1.69, INDIGO, PLUSH)
	for i in 3:
		box((i - 1) * 1.21, -3.79, 3.31, 1.11, 1.77, 1.41, WOOD, PLUSH)
	pop()
	joint(J.KICK, Vector3(2.61, 15.51, 0.03))
	var knee := Vector3(7.51,19.17,4.71)
	var foot := Vector3(9.91,17.33,11.54)
	plume([Vector3(2.61,15.51,.03),knee,knee.lerp(foot,.67)],
		[Vector2(7.11,6.91),Vector2(6.43,6.34),Vector2(4.94,5.61)],[TAR,INDIGO],PLUSH,Vector3.UP)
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
	var tail: Array[Vector3]=[]
	var widths: Array[Vector2]=[]
	var bands: Array[Color]=[]
	for i in 13:
		var f := i/12.
		var p := Vector3(-2.83-18.81*f,15.76-2.71*sin(f*PI)+3.91*f,-4.91-3.73*f)
		var w := 3.61+5.01*sin(.84*f*PI)
		if i==12: w=3.31
		tail.append(p)
		widths.append(Vector2(w,w*.97))
		bands.append([COCOA,CEDAR,IVORY,BONE,CEDAR,COCOA][i%6] if i<10 else WOOD)
	plume(tail,widths,bands,PLUSH)
	for i in range(1,12):
		var r:=widths[i].x*.5
		var p:=tail[i]
		for s in [-1,1]:
			box(p.x,p.y+s*r*.91,p.z,2.31,1.87,r*1.39,bands[i],PLUSH,Vector3(0,-6,i*3-11))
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
		push(Vector3(s*5.47,21.63,0),Vector3(0,-s*11,s*18))
		wedge(Vector3(-s*.97,0,0),Vector3(s*6.11,0,0),Vector2(4.84,5.07),
			Vector2(6.31,6.74),silk,PLUSH)
		box(s*4.31,0,0,1.97,6.34,6.67,trim,PLUSH)
		box(s*5.97,0,0,1.41,6.77,7.09,GOLD,BR)
		box(s*6.61,0,0,.63,5.69,6.19,LAGOON,PLUSH)
		for t in [-1, 1]:
			box(s * 3.31, 0, t * 3.56, 1.54, 1.53, .41, HONEY, BR, Vector3(0, 0, 45))
			box(s * 1.41, 0, t * 3.29, 1.07, 1.06, .52, WHEAT, BR, Vector3(0, 0, 45))
		mask(s*8.17,0,0,4.53,4.76,4.56,1.11,COCOA,PLUSH)
		mask(s*8.63,0,2.31,2.14,2.33,.67,.64,WOOD,PLUSH)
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
	for s in [-1,1]:
		var x:float = s*1.71-.77
		push(Vector3(x,17.61,6.54),Vector3(0,0,s*27))
		ring(0,0,0,1.29,.71,1.09,GOLD,BR)
		pop()
		plume([Vector3(-.81,17.63,6.51),Vector3(x,15.31,6.67),Vector3(x+.81*s,12.53,7.09)],
			[Vector2(.93,.91),Vector2(1.01,.89),Vector2(1.04,.83)],[HONEY,GOLD],BR)
		box(x+.81*s,12.21,7.13,1.74,1.29,1.43,GOLD,BR)
	box(-.73,17.61,7.21,2.49,2.53,1.67,GOLD,BR,Vector3(0,0,45))
	# Hem pulled outward by the turning torso. Extend behind the planted
	# leg to leave space for the kick.
	for j in 4:
		var root := Vector3(-5.71+j*2.47,17.26,3.21-j*2.51)
		var hem := Vector3(-12.61+j*3.51,10.74-j*.76,5.01-j*4.73)
		joint(J.SCARF,root)
		var mid := root.lerp(hem,.53)+Vector3(.61,-.41,-.51)
		var end := hem+Vector3(-1.01,-.93,0)
		plume([root,mid,hem,end],[Vector2(3.76,1.81),Vector2(4.86,1.99),Vector2(6.26,2.14),
			Vector2(6.43,2.19)],[silk,trim if j%2 else silk,GOLD],PLUSH,Vector3(.84,-.71,.0))
		if j==0:
			panel(Vector3(-6.04,17.43,5.09),Vector3(-.91,16.86,5.66),
				Vector3(-6.23,7.67,6.89),Vector3(-14.47,11.37,6.81),.96,silk,PLUSH)
			link(Vector3(-6.23,7.67,6.89),Vector3(-14.47,11.37,6.81),.94,1.31,GOLD,BR)
			push(Vector3(-8.66,11.61,7.34),Vector3(0,0,-23))
			motif([".###.","#...#","#.#.#","#..##",".##.."],Vector3.ZERO,.74,.77,HONEY,BR)
			pop()
	_panda_face(silk, trim)
	_bamboo_swords()

func _panda_face(silk: Color, trim: Color) -> void:
	push(Vector3(-0.39, 28.11, 0.61), Vector3(-14, -4, 6))
	joint(J.PANDA)
	slab(0, 0.21, 0, 17.16, 10.76, 14.04, 3.19, CEDAR, PLUSH)
	slab(0, 1.27, 0.44, 16.37, 8.11, 13.87, 2.87, PUMPKIN, PLUSH)
	mask(0,-1.91,5.07,9.36,7.11,7.11,1.81,BONE,PLUSH)
	mask(0,-2.21,8.17,7.51,6.44,1.31,1.47,GLAZE,PLUSH)
	for s: int in [-1, 1]:
		strip([Vector3(s * 8.13, 1.11, .76), Vector3(s * 7.43, .14, -3.61),
			Vector3(s * 4.21, -.61, -6.17), Vector3(s * 1.39, -1.71, -6.71)],
			1.93, 1.74, BONE, PLUSH, .61)
		push(Vector3(s*7.41,3.51,-.31),Vector3(-11,s*11,-s*37))
		taper(0,0,0,Vector2(6.37,4.34),Vector2(2.63,2.41),6.74,BONE,PLUSH)
		taper(0,.09,1.61,Vector2(4.41,1.71),Vector2(1.14,1.01),4.77,COCOA,PLUSH)
		pop()
		for j in 3:
			var base:=Vector3(s*6.03,.17-j*1.54,4.19)
			wedge(base,base+Vector3((4.21-j*.71)*s,.97-j*.77,1.37),
				Vector2(2.66,3.09),Vector2(.74,.87),BONE,PLUSH,Vector3.BACK)
		mask(s*5.51,-1.74,3.89,7.77,6.47,6.61,1.81,BONE,PLUSH)
		wedge(Vector3(s*5.31,-.03,7.53),Vector3(s*3.87,-4.33,7.61),
			Vector2(1.74,1.13),Vector2(2.91,1.49),CEDAR,PLUSH,Vector3.BACK)
		mask(s*5.66,-.94,7.84,2.67,1.21,.94,.31,ROSE,PLUSH)
		box(s*3.91,3.47,7.13,2.33,1.17,.97,BONE,PLUSH,Vector3(0,0,-s*23))
		joint(J.PANDA_EYE,Vector3(s*3.97,1.26,7.77))
		var x:=s*3.97
		plume([Vector3(x-1.99,.63,7.93),Vector3(x-1.07,1.74,7.93),Vector3(x,2.07,7.93),
				Vector3(x+1.07,1.74,7.93),Vector3(x+1.99,.63,7.93)],
			[Vector2(.64,.91),Vector2(1.24,.84),Vector2(1.19,.81),Vector2(1.21,.84),Vector2(.64,.91)],[TAR])
		joint(J.PANDA)
	joint(J.PANDA_GRIN,Vector3(0,-1.33,8.84))
	inlay([Vector3(-1.17,-4.46,1.17),Vector3(-1.97,-3.61,1.97),
		Vector3(-2.27,-1.19,2.27)],8.86,.77,WINE,PLUSH)
	mask(0,-3.43,9.33,2.87,1.89,.41,.63,Color("fa7786"))
	joint(J.PANDA)
	mask(0,-.06,8.89,2.06,1.13,1.27,.41,SHADOW,PLUSH)
	box(0,-.82,9.03,.54,.77,.66,SHADOW)
	for s in [-1,1]:
		box(.93*s,-.91,9.36,2.21,.43,.53,COCOA,PLUSH,Vector3(0,0,s*17))
	push(Vector3(0,0,-.67))
	casing(5.41,6.41,12.61,12.71,2.37,COCOA,0,16)
	casing(6.41,8.46,12.71,7.83,1.31,TEA,0,16)
	casing(8.44,10.67,7.91,2.93,1.71,OAK,0,16)
	for k in 16:
		push(Vector3.ZERO,Vector3(0,22.5*k,0))
		link(Vector3(0,10.71,2.41),Vector3(0,6.41,12.66),.43,.51,
			WHEAT if k%2 else CEDAR)
		box(0,5.66,12.49,.81,.94,.81,TEA)
		pop()
	pop()
	slab(0, 10.41, -0.51, 7.41, 1.71, 7.37, 1.74, TEA)
	slab(0, 11.51, -0.51, 4.73, 1.43, 4.61, 1.11, silk)
	box(0, 12.44, -0.47, 2.11, 1.37, 2.17, HONEY, BR)
	joint(J.PANDA_RIBBON,Vector3(-2.87,10.96,-.61))
	for s: int in [-1, 1]:
		plume([Vector3(-1.61,11.47,-.61),Vector3(-6.37,11.51,-2.74+s),
				Vector3(-10.21,9.69,-3.87+s*2.41),Vector3(-14.31,8.11,-4.27+s*2.96),
				Vector3(-17.61,9.53,-4.41+s*3.11)],
			[Vector2(2.17,1.71),Vector2(2.76,1.36),Vector2(2.93,.96),Vector2(2.61,1.19),Vector2(.31,.69)],
			[silk if s==1 else trim],PLUSH,Vector3.UP)
	pop()

func _bamboo_swords() -> void:
	var tone := EMERALD if path == 0 else LAGOON if path == 1 else WOOD
	for k in (3 if rank >= 2 else 2):
		var p := Vector3(-20.16,30.41,5.11) if k==0 else Vector3(19.36,30.16,4.99)
		if k == 2:
			p = Vector3(.71,48.27,2.01)
		push(p,Vector3(-14,0,-13 if k==0 else -27 if k==1 else -83))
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
		taper(0,9.04,0,Vector2(3.11,2.09),Vector2(.22,.41),3.84,CITRON if path!=2 else HONEY,GEM)
		taper(0,8.89,1.11,Vector2(1.84,.57),Vector2(.23,.21),3.91,LIME if path!=2 else YELLOW,GEM)
		for s: int in [-1,1]:
			plume([Vector3(0,-8.13,0),Vector3(s*1.77,-9.47,.33),Vector3(s*3.91,-9.79,.51)],
				[Vector2(.57,.41),Vector2(1.66,.93),Vector2(.19,.24)],[JADE if path!=2 else GOLD,GRASS if path!=2 else HONEY])
		tip(Vector3(0,10.91,.41))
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
					for k in [-1,1]:
						var v:=Vector3(0,3.71*i+1.61,0)
						var tip_at:=v+Vector3(4.21*k,2.77+k,.71)
						wedge(v,tip_at,Vector2(.77,.81),Vector2(.47,.43),GRASS)
						for j in 3:
							var end:=tip_at+Vector3(k*(3.31-absf(j-1)),2.43-j*2.43,j*.51)
							plume([tip_at,tip_at.lerp(end,.47)+Vector3.UP*.77,end],
								[Vector2(.41,.59),Vector2(1.74,.91),Vector2(.16,.23)],
								[JADE,LIME if j==1 else GRASS])
			pop()
	elif path==2:
		# The harvest stance carries two bowed ears of rice above the red silk.
		for s: int in [-1,1]:
			push(Vector3(s*4.87,24.07,-8.09),Vector3(0,0,-s*23))
			joint(J.SCARF)
			var stalk: Array[Vector3]=[Vector3.ZERO,Vector3(s*.77,11.71,-1.06),
				Vector3(s*2.19,17.29,-.71),Vector3(s*5.71,19.69,0),
				Vector3(s*10.34,17.63,.74)]
			strip(stalk,.91,.87,OAK)
			for i in range(2,5):
				for j in 4:
					var p:=stalk[i-1].lerp(stalk[i],j*.25)
					wedge(p,p+Vector3(s*(1.01+j%2),-2.89,1.39 if j%2 else -1.09),
						Vector2(1.89,1.71),Vector2(.59,.71),GOLD if j%2 else HONEY,BR)
			pop()
