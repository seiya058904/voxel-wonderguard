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
	# Stand diagonally on the shell. Separate the two hocks from the
	# forelegs even at the low angle used in the collection.
	push(Vector3.ZERO,Vector3(0,18,0))
	joint(J.FEET)
	for s:int in [-1,1]:
		var toe:=Vector3(s*2.83,17.11,6.03-s*1.21)
		var heel:=Vector3(s*3.07,17.11,-5.94-s*1.17)
		for hoof in [toe,heel]:
			var p:Vector3=hoof
			taper(p.x,p.y,p.z,Vector2(2.21,3.13),Vector2(1.83,2.07),1.69,ABYSS)
			slab(p.x,18.17,p.z,2.31,.91,2.63,.44,GOLD,BR)
		var knee:=Vector3(s*2.96,24.11,5.41-s*.64)
		var hock:=Vector3(s*3.17,22.41,-8.56-s*.84)
		var thigh:=Vector3(s*3.18,26.71,-5.71-s*.56)
		wedge(toe,knee,Vector2(1.51,1.71),Vector2(1.73,2.17),hide,Finish.PLUSH)
		mask(knee.x,knee.y,knee.z,1.91,2.71,2.11,.53,shade,Finish.PLUSH)
		wedge(knee,Vector3(2.78*s,30.03,5.13),Vector2(1.87,2.43),Vector2(3.56,4.61),hide,Finish.PLUSH)
		plume([heel,hock,thigh,Vector3(2.74*s,31.64,-5.81)],[Vector2(1.71,2.07),Vector2(1.89,2.19),
			Vector2(3.13,3.91),Vector2(3.79,5.74)],[hide,shade,hide],Finish.PLUSH,Vector3.RIGHT)
		wedge(hock,Vector3(hock.x,23.91,hock.z-1.43),Vector2(1.47,1.91),Vector2(.47,.54),rune,Finish.CRYSTAL)
	push(Vector3(0,2.4,0))
	joint(J.BODY)
	plume([Vector3(0,28.36,-9.79),Vector3(0,27.91,-6.63),Vector3(0,28.46,-1.56),
		Vector3(0,28.34,3.01),Vector3(0,28.46,6.07),Vector3(0,29.06,8.73)],
		[Vector2(4.51,5.11),Vector2(8.86,8.06),Vector2(8.11,6.63),Vector2(7.86,7.73),Vector2(8.47,8.73),
			Vector2(5.51,7.11)],[shade,hide,hide,hide,hide],Finish.PLUSH,Vector3.UP)
	slab(0,25.33,1.64,6.76,2.27,12.67,1.61,shade,Finish.PLUSH)
	wedge(Vector3(0,29.51,5.03),Vector3(0,40.23,7.93),Vector2(7.87,8.26),Vector2(4.63,5.46),hide,Finish.PLUSH)
	for i in 5:
		var w := 6.35 - i * 0.51
		box(0, 31.52 + i * 1.74, 5.61 + i * 0.52, w, 2.36, 5.91 - i * 0.32, hide, Finish.PLUSH)
		var notch:=Vector3(0,32.53+i*1.57,8.49+i*.56)
		wedge(notch,notch+Vector3(0,-3.19,1.87),Vector2(w*.89,2.91),Vector2(w*.43,1.04),ice if i%2==0 else hide,Finish.PLUSH)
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
	var p:=Vector3(0,28.61,-8.19)
	joint(J.HART_TAIL,p)
	for i in 3:
		var s:=i-1
		var q:=Vector3(s*1.03,27.03,-12.44)
		var r:=Vector3(s*1.86,30.84-2.37*absf(s),-15.36)
		var high:=r+Vector3(1.33*s,4.53,1.21)
		var end:=high+Vector3(-1.49*s,1.17,3.33)
		plume([p,q,r,high,end],[Vector2(2.39,3.06),Vector2(2.91,3.54),Vector2(2.19,3.03),
			Vector2(1.64,1.96),Vector2(.47,.71)],[hide,ice if i!=1 else rune,rune,horns],Finish.PLUSH,Vector3.RIGHT)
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
		joint(J.WHEEL, Vector3(0,43.61,-12.49))
		ring(0,43.61,-12.49,15.79, 1.32, 1.74, BLUEBELL, Finish.CRYSTAL, 12)
		for i in 6:
			push(Vector3(0,43.61,-12.49), Vector3(0, 0, i * 60))
			box(0,15.79,0,3.83,3.86,2.81,SEAFOAM,Finish.VITREOUS,Vector3(0,0,45))
			wedge(Vector3(0,13.06,.41),Vector3(0,19.49,.17),Vector2(2.06,2.33),Vector2(.46,.47),horns,LIT)
			pop()
	elif path == 2:
		joint(J.COUNTER)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 45 * i, 0))
			var base:=Vector3(0,13.87+(i%2)*2.23,15.46)
			var lip:=base+Vector3(.43,8.41,1.87)
			wedge(base,lip,Vector2(1.43,1.74),Vector2(3.26,3.37),rune,Finish.CRYSTAL)
			wedge(lip,lip+Vector3(.24,3.41,.84),Vector2(3.26,3.37),Vector2(.37,.44),ice,Finish.VITREOUS)
			pop()
	pop()
	pop()

func _stag_wing(s: int, ice: Color, rune: Color) -> void:
	# Glacial mantle opens into an array of glass feathers on the shoulder.
	push(Vector3(s*3.17,28.11,-2.73))
	joint(J.MIRROR_WING)
	var wrist:=Vector3(s*6.61,4.28,-5.83)
	var tip_fin:=Vector3(s*9.91,8.67,-9.31)
	plume([Vector3.ZERO,wrist,tip_fin],[Vector2(3.67,4.13),Vector2(3.91,4.14),Vector2(1.51,2.83)],[rune,ice],Finish.CRYSTAL)
	var count:=5 if rank==2 else 7
	for i in count:
		var u:=i/float(count-1)
		var p:=Vector3.ZERO.lerp(wrist,.29+.59*u)+Vector3(0,3.67*u-1.97,-.66)
		var height:=(-2.77+u*(13.97 if rank==2 else 17.09))
		var end:=Vector3(s*(10.06+5.71*sin(u*2.37)+1.33*(i%2)),height,-14.33+u*3.36)
		var mid:=p.lerp(end,.54)+Vector3(s*1.31,1.21,-.21)
		var tint:=rune.lerp(ice,.46) if i%2==0 else ice
		plume([p,mid,end],[Vector2(2.04,2.87),Vector2(3.24,2.86),Vector2(.66,.81)],
			[rune,tint],Finish.CRYSTAL,Vector3.UP)
		wedge(mid+Vector3(s*.26,.21,1.24),end,Vector2(1.24,.93),Vector2(.39,.57),ice,Finish.PORCELAIN)
		if rank>=3 and i%2==0:
			wedge(p+Vector3(0,0,1.22),mid+Vector3(s*2.01,1.79,1.61),
				Vector2(1.91,2.71),Vector2(.46,.81),rune,Finish.VITREOUS)
	strip([Vector3.ZERO,wrist+Vector3(0,.34,2.21),tip_fin+Vector3(0,.47,1.06)],1.26,1.31,GOLD,BR,.49)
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
	slab(0,41.47,8.37,8.21,6.31,9.41,1.76,hide,Finish.PLUSH)
	slab(0,43.71,7.29,6.63,2.91,6.81,1.31,hide,Finish.PLUSH)
	var snoot:=Vector3(0,42.17,16.04)
	wedge(Vector3(0,40.71,10.66),snoot,Vector2(6.31,4.97),Vector2(3.81,3.33),hide,Finish.PLUSH)
	mask(0,42.86,16.24,3.47,1.79,1.54,.46,ABYSS)
	box(0,43.36,17.07,1.51,.47,.33,INDIGO)
	box(0,41.46,16.27,2.46,.47,.41,DEEP)
	box(0,44.17,10.71,2.73,2.73,1.67,GOLD,BR,Vector3(-21,0,45))
	box(0,44.54,11.61,1.81,1.81,.91,rune,LIT,Vector3(-21,0,45))
	for s:int in [-1,1]:
		joint(J.STAG,center)
		for i in 4:
			var p:=Vector3(s*2.69,41.06-i*1.78,5.73)
			var mid:=p+Vector3(s*1.76,-1.11,-3.61)
			var end:=mid+Vector3(s*.89,.43-i*.67,-4.23)
			plume([p,mid,end],[Vector2(2.76,3.21),Vector2(2.54,2.81),Vector2(.51,.73)],
				[hide,ice if i%2==0 else rune.lightened(.43)],Finish.PLUSH,Vector3.UP)
		var ear:=Vector3(s*3.14,42.36,6.03)
		joint(J.HART_EAR,ear)
		var mid_ear:=Vector3(s*6.01,43.13,3.97)
		var tip_ear:=Vector3(s*9.23,44.47,2.31)
		plume([ear,mid_ear,tip_ear],[Vector2(2.33,2.17),Vector2(3.04,2.83),Vector2(.56,.79)],
			[hide,hide],Finish.PLUSH)
		wedge(ear+Vector3(0,0,.96),tip_ear+Vector3(-.34*s,.03,.66),Vector2(2.31,1.37),Vector2(.43,.56),rune,Finish.PLUSH)
		joint(J.HART_EYE,Vector3(s*3.61,42.01,11.44))
		push(Vector3(s*3.61,42.01,11.44),Vector3(0,s*49,s*6))
		mask(0,0,.21,3.26,2.83,1.31,.81,DEEP)
		box(0,1.13,.47,3.67,.54,.94,ABYSS,0,Vector3(0,0,6*s))
		box(s*1.73,1.41,.61,1.07,.47,.63,ABYSS,0,Vector3(0,0,21*s))
		box(-s*.09,-.04,.91,2.43,1.87,.73,rune,Finish.CRYSTAL)
		box(-s*.31,-.21,1.29,1.29,1.66,.44,ABYSS)
		box(s*.53,-.44,1.56,1.13,.79,.46,horns,Finish.EYE)
		box(-s*.61,.46,1.71,.83,.84,.39,FROST,Finish.EYE)
		pop()
		joint(J.STAG,center)
		var branch: Array[Vector3]=[Vector3(s*1.94,43.86,7.23),Vector3(s*6.97,46.71,5.41),
			Vector3(s*12.37,47.51,3.13),Vector3(s*16.76,49.36,-.03),
			Vector3(s*19.76,53.21,-2.71),Vector3(s*18.63,57.27,-5.33),Vector3(s*17.69,60.06,-4.73)]
		var root:=SURF if path==0 else VELVET if path==1 else COPPER
		plume(branch,[Vector2(3.17,2.91),Vector2(2.83,2.64),Vector2(2.41,2.56),Vector2(2.11,2.44),
			Vector2(1.87,1.97),Vector2(1.31,1.47),Vector2(.46,.57)],[root,root,rune if path!=2 else GOLD,horns,horns,ice],Finish.CRYSTAL)
		for i in 4:
			var p:=branch[1+i]
			var q:=p+Vector3(s*(-.19-i*.36),2.31,-1.36)
			var r:=q+Vector3(s*(-1.24+i*.21),2.31+i*.31,1.29)
			var end:=r+Vector3(s*(1.36 if i%2==0 else -1.83),1.57+.97*i,-1.87-i*.27)
			plume([p,q,r,end],[Vector2(2.23,2.21),Vector2(1.97,2.17),Vector2(1.37,1.54),Vector2(.37,.51)],
				[root,horns,ice],Finish.VITREOUS)
			wedge(q,q+Vector3(s*1.73,2.37,.83),Vector2(1.23,1.37),Vector2(.37,.47),ice,Finish.CRYSTAL)
			wedge(p+Vector3(0,.11,.74),branch[2+i]+Vector3(0,.13,.91),Vector2(.91,.86),Vector2(.73,.84),horns,LIT)
			if rank>=2:
				wedge(r,r+Vector3(s*1.47,2.63,2.14),Vector2(1.36,1.47),Vector2(.37,.46),horns,Finish.VITREOUS)
			if rank>=3:
				box(end.x,end.y+.43,end.z,1.61,1.61,1.53,ice,Finish.VITREOUS,Vector3(0,0,45))
		box(s*3.41,44.61,6.67,2.91,2.77,3.71,GOLD,BR,Vector3(0,s*17,-s*46))
	var star := Vector3(0, 57.67, 6.51)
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
	var stripe := SNOW if path != 1 else Color("ffdf8b")
	var energy := BEACON if path != 2 else WAVE
	_islet(false, false)
	# Wind the taper continuously through the painted courses.
	casing(6.25, 9.21, 9.36, 8.81, 2.41, ABYSS, FE)
	casing(8.53, 9.37, 9.11, 8.98, 1.36, COPPER, BR)
	for i in 5:
		var h := 9.25 + i * 3.58
		var r := 8.56 - i * .69
		casing(h, h + 3.58, r, r - .69, 1.87, stripe if i % 2 == 0 else paint)
		if i % 2 == 0:
			continue
		for k in 4:
			if k == 2 or (k == 0 and i == 1):
				continue
			push(Vector3(0,h+1.74,0), Vector3(0,k*90,0))
			mask(0, 0, r-.17, 2.79, 3.37, 1.4, .47, WINE)
			mask(0, 0, r+.61, 1.57, 2.46, .44, .38, energy, LIT)
			box(0, -.1, r+.93, .26, 2.59, .33, COPPER, BR)
			box(0, -1.65, r+.27, 3.13, .46, 1.84, HONEY, BR)
			pop()
	# Three steps up to a covered wicket. The winch lives to one side of the landing.
	for i in 3:
		box(0, 7.57+i*.58, 12.61-i*1.52, 5.57, .81, 1.77, WOOD)
		box(0, 8.+i*.58, 12.64-i*1.52, 5.64, .33, 1.75, OAK)
	box(0, 12.05, 7.92, 5.12, 6.21, 2.02, WINE)
	for i in range(-1,2):
		box(i*1.18, 12.13, 8.96, 1.18, 5.44, .53, WOOD)
	box(0, 13.53, 9.33, 2.58, 1.48, .42, energy, LIT)
	box(0, 13.53, 9.61, .34, 1.75, .27, COPPER, BR)
	box(-1.32, 11.63, 9.41, .57, .66, .52, GOLD, BR)
	for s in [-1,1]:
		box(s*1.42, 15.52, 8.7, 3.54, .88, 3.18, paint, 0, Vector3(0,0,-s*22))
		box(s*1.42, 15.43, 10.31, 3.61, .63, .51, GOLD, BR, Vector3(0,0,-s*22))
	# Piers joined by slack rope, with a gap at the stair and at the mooring.
	_hawser(Vector3(7.57, 9.23, 9.81), 37, GOLD)
	var prev := Vector3.ZERO
	for i in [63, 94, 125, 155, 205, 237, 269, 301, 335]:
		var p := Vector3(0,9.88,11.72).rotated(Vector3.UP, deg_to_rad(i))
		box(p.x, 8.42, p.z, 1.33, 4.51, 1.3, WOOD, 0, Vector3(0,i,0))
		box(p.x, 10.64, p.z, 1.68, .71, 1.73, GOLD, BR, Vector3(0,i,0))
		if not prev.is_zero_approx() and i != 205:
			strip([prev,prev.lerp(p,.5)-Vector3.UP*.89,p],.55,.56,BONE,Finish.PLUSH)
		if i in [63,237,335]:
			_lantern(p+Vector3.UP*2.94,.65)
		prev = p
	# The ladder ends at a break in the balustrade, clear of the turning head.
	for s in [-1, 1]:
		box(s * 2.36, 19.48, -9.83, .87, 25.73, .93, WOOD)
		for y in [10.47, 22.84, 31.42]:
			box(s * 2.36, y, -9.83, 1.07, 1.1, 1.27, GOLD, BR)
		link(Vector3(s*2.36,18.21,-9.83),Vector3(s*2.36,19.41,-5.08),.84,.96,COPPER,BR)
	for i in 9:
		box(0, 9.49 + 2.43 * i, -9.83, 4.84, .68, .79, GOLD if i % 3 == 1 else OAK, BR)
	for angle in [-45,165]:
		push(Vector3.ZERO, Vector3(0, angle, 0))
		strip([Vector3(0,9.78,11.71),Vector3(0,9.13,14.37),Vector3(0,7.64,14.57)],.59,.61,COPPER,BR)
		ring(0, 7.41, 14.77, 1.05, .54, .73, GOLD, BR)
		box(0, 4.47, 14.86, .76, 4.51, .84, GOLD, BR)
		box(0, 5.87, 14.89, 2.58, .61, .87, GOLD, BR)
		for s in [-1, 1]:
			link(Vector3(0, 2.32, 14.86), Vector3(s * 2.47, 4.33, 14.86), .74, .89, GOLD, BR)
			box(s * 2.2, 4.49, 14.86, 1.2, 1.21, .97, HONEY, BR, Vector3(0, 0, 45))
		pop()
	casing(25.1,27.74,5.57,8.48,1.65,ABYSS,FE)
	casing(27.01,28.03,8.43,9.44,1.38,GOLD,BR)
	slab(0, 28.31, 0, 17.7, 1.66, 17.7, 4.09, SNOW)
	casing(27.81,29.37,9.86,9.86,1.41,SNOW)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 30 * i, 0))
		box(2.43, 30.31, 9.04, .8, 3.33, .74, COPPER, BR)
		if i != 6:
			box(0, 31.83, 9.04, 5.11, .66, .71, GOLD, BR)
		if i % 3 == 1:
			link(Vector3(0, 23.71, 5.03), Vector3(0, 27.07, 8.34), 1.19, 1.46, COPPER, BR)
		pop()
	if rank == 1:
		for s in [-1, 1]:
			joint(J.BODY)
			box(s * 9.61, 28.34, 0, 4.11, 1.14, 1.4, GOLD, BR)
			joint(J.BELL, Vector3(s * 11.23, 28.34, 0))
			box(s * 11.23, 26.31, 0, .47, 4.33, .51, COPPER, BR)
			_lantern(Vector3(s * 11.23, 22.31, 0), .84)
			joint(J.BASE)
	joint(J.BODY)
	slab(0, 30.64, 0, 11.86, 3.76, 11.86, 2.51, WINE)
	slab(0, 36.19, 0, 9.71, 7.92, 9.71, 2.64, energy, Finish.CRYSTAL)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, i * 45, 0))
		box(2.2, 35.89, 5.18, 1.19, 8.71, 1.31, ABYSS, FE)
		box(2.2, 36.17, 5.83, .68, 6.94, .57, COPPER, BR)
		box(0, 36.17, 4.96, 3.76, 6.32, .84, DEEP if path==2 else WOOD)
		mask(0, 36.17, 5.49, 2.36, 4.99, .56, .6, energy, LIT)
		box(0, 37.21, 5.82, 2.61, .32, .47, GOLD, BR)
		pop()
	for h in [32.54, 39.78]:
		casing(h-.55,h+.55,6.18,6.14,1.76,GOLD,BR,8)
	slab(0, 40.57, 0, 15.41, 1.08, 15.42, 3.11, ABYSS)
	for i in 4:
		var span := 14.97 - 2.96 * i
		var y := 41.72 + i * 1.28
		slab(0, y, 0, span, 1.36, span, span*.18, paint.lightened(.037*i))
		for j in 4:
			push(Vector3(0,y,0),Vector3(0,j*90,0))
			box(0,-.47,span*.5,span*.65,.42,.36,WINE if path!=2 else DEEP)
			for k in range(-2+(i>>1), 3-(i>>1)):
				box(k*span*.14,.47,span*.46,.36,.59,span*.12,paint.lightened(.084))
			pop()
	casing(46.09,48.47,2.31,1.58,.97,COPPER,BR,8)
	box(0, 49.3, 0, 1.15, 3.94, 1.17, HONEY, BR)
	box(0, 51.29, 0, 1.87, 1.86, 1.85, GOLD, BR)
	if rank >= 2:
		_harbour_gallery(paint, stripe, energy)
		joint(J.BODY)
	push(Vector3(0, 36.04, 5.39), Vector3(-22, 0, 0))
	mask(0, 0, 0, 9.21, 9.21, 5.17, 2.14, ABYSS, FE)
	ring(0, 0, 2.14, 4.09, 1.29, 2.16, COPPER, BR)
	ring(0, 0, 3.43, 4.09, 1.03, 1.03, GOLD, BR)
	if path != 1:
		_fresnel(energy,3.37,1.)
	for i in range(-1, 2):
		push(Vector3.ZERO, Vector3(0, 0, 45 * i))
		box(0, 4.46, 3.47, 3.68, .73, 3.69, paint)
		box(0, 4.49, 5.31, 3.67, .97, .67, HONEY, BR)
		pop()
	if rank >= 2:
		joint(J.CLOCK)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, 45 * i))
			box(0, 5.28, 1.77, 1.92, 2.36, 1.77, COPPER, BR)
			box(0, 6.47, 1.83, 1.52, 1.36, 1.63, energy, LIT)
			pop()
	if path == 1:
		joint(J.RAM)
		ring(0, 0, 7.26, 3.46, 1.31, 7.37, ABYSS, FE)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, 45*i))
			box(0,4.13,8.28,1.68,.84,4.41,COPPER,BR)
			box(0,4.54,8.28,.88,.36,3.93,FIRE,LIT)
			wedge(Vector3(0,4.11,9.61),Vector3(0,6.91,13.57),
					Vector2(2.93,1.51),Vector2(.49,.73),GOLD,BR)
			pop()
		ring(0, 0, 10.46, 4.51, 1.56, 1.91, GOLD, BR)
		_fresnel(FIRE,10.64,1.14)
	elif path == 2:
		# The moving dichroic triplet follows the same shaft as the drive wheel.
		joint(J.CLOCK)
		ring(0,0,6.42,3.69,.88,.93,COPPER,BR,12)
		for k in 3:
			push(Vector3.ZERO, Vector3(0,0,k*120+60))
			box(0,3.54,4.79,.83,.61,3.64,ABYSS,FE)
			pop()
		for i in 3:
			push(Vector3.ZERO, Vector3(0, 0, 120*i))
			var prism: Color = [HONEY, Color("fa5086"), Color("28b8ff")][i]
			box(0,4.61,6.51,1.77,2.11,.96,ABYSS,FE)
			mask(0,5.59,7.01,4.58,4.61,2.48,1.26,GOLD,BR)
			mask(0,5.59,8.35,3.81,3.77,1.91,1.13,prism,Finish.CRYSTAL)
			taper(0,5.59,9.58,Vector2(2.89,2.89),Vector2(1.13,1.13),1.28,prism,LIT,Vector3(90,0,0))
			tip(Vector3(0,5.59,10.24),i==0)
			pop()
	pop()
	if rank >= 3:
		for s: int in [-1, 1]:
			joint(J.FIN, Vector3(s * 5.27, 33.13, -1.97))
			push(Vector3(s * 5.27, 33.13, -1.97), Vector3(0, s*14, -s * 24))
			var tips := [Vector3(s*.97,12.89,0),Vector3(s*4.61,10.71,0),Vector3(s*7.14,7.86,0)]
			for k in 3:
				var a := Vector3(s*k*.86,.17,0)
				var b: Vector3 = tips[k]
				var c := a.lerp(b,.81)
				wedge(a,c,Vector2(1.19,2.91),Vector2(1.67,3.13),stripe,Finish.PORCELAIN,Vector3.BACK)
				wedge(c,b,Vector2(1.69,3.19),Vector2(.61,.71),GOLD,BR,Vector3.BACK)
			box(0,1.66,0,4.11,2.8,3.37,COPPER,BR)
			pop()

func _fresnel(energy: Color, z: float, scale: float) -> void:
	mask(0,0,z,7.43*scale,7.43*scale,2.04,1.99,energy,Finish.VITREOUS)
	ring(0,0,z+1.17,3.17*scale,.62,.81,energy,LIT,12)
	ring(0,0,z+1.39,2.64*scale,.48,.89,HONEY,BR)
	mask(0,0,z+1.54,4.64*scale,4.64*scale,1.07,1.11,energy,LIT)
	box(0,0,z+2.07,2.36*scale,2.36*scale,.82,LEMON,CORE,Vector3(0,0,45))
	tip(Vector3(0,0,z+2.59))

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
	var flank := Color("414788") if path != 1 else SEA
	var cloth := CRIMSON if path == 0 else Color("158887") if path == 1 else Color("523095")
	var glint := WAVE if path == 0 else SEAFOAM if path == 1 else BEACON
	_islet(true, false)
	_breaker(Vector3(-8.73, 6.58, 3.49), -147, .93)
	_breaker(Vector3(7.93, 6.73, 2.71), 21, .85)
	_breaker(Vector3(4.11, 6.51, -8.53), 30, .94)
	_breaker(Vector3(-2.88, 6.45, 8.36), 161, .74)
	_breaker(Vector3(-3.41,6.94,-9.79),-138,.77)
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
			joint(J.BODY)
			wedge(Vector3(s*4.73,23.46,-1.43),Vector3(s*12.06,27.49,6.93),Vector2(4.36,4.73),Vector2(3.07,3.17),WOOD)
			slab(s*12.06,27.97,7.83,6.61,2.07,9.63,1.23,CEDAR)
			slab(s*12.06,28.97,7.83,6.87,.83,9.93,1.27,GOLD,BR)
			_bow(Vector3(s*12.06,30.11,10.43),.73,glint)
	elif path == 2:
		joint(J.BODY)
		joint(J.WHALE)
		push(Vector3(0,26.84,20.83),Vector3(-12,0,0))
		mask(0,0,0,7.36,5.73,5.31,1.56,GOLD,BR)
		ring(0,0,2.73,2.59,1.33,1.67,COPPER,BR)
		wedge(Vector3(0,0,1.87),Vector3(0,0,15.69),Vector2(4.46,4.53),Vector2(.34,.43),GOLD,BR)
		for k in 8:
			var radius:=2.27-.26*k
			push(Vector3(0,0,3.04+1.43*k),Vector3(0,0,k*37))
			box(0,0,0,radius*2.14,radius*2.14,1.03,HONEY,BR)
			pop()
		wedge(Vector3(0,0,13.31),Vector3(0,0,16.49),Vector2(1.29,1.36),Vector2(.27,.31),glint,LIT)
		pop()
		joint(J.BODY)
		for s: int in [-1, 1]:
			box(s * 7.43, 29.91, 3.89, 3.91, 4.67, 12.21, COPPER, BR)
			box(s * 7.43, 30.82, 5.46, 2.66, 4.41, 8.41, GOLD, BR)
			for i in 3: box(s * 7.43, 33.07, 3.02 + 2.33 * i, 2.03, 0.49, 1.31, glint, LIT)

func _whale_face(hide: Color, flank: Color, bright: Color) -> void:
	joint(J.WHALE)
	push(Vector3(0,20.74,12.41),Vector3(-23,0,0))
	# A rounded back ends in a broad rostrum. Lower the centres of the
	# cheek panels and turn the sides in, leaving a white ventral stripe.
	plume([Vector3(0,.91,-12.31),Vector3(0,.74,-6.27),Vector3(0,1.04,1.47),
		Vector3(0,1.16,7.17),Vector3(0,.76,11.83),Vector3(0,.17,13.26)],
		[Vector2(9.72,8.16),Vector2(13.34,9.14),Vector2(14.21,9.39),Vector2(13.71,8.07),
			Vector2(11.87,4.11),Vector2(8.37,1.31)],[hide,hide,hide,hide,flank],Finish.PLUSH,Vector3.UP)
	plume([Vector3(0,4.26,-7.41),Vector3(0,4.81,-.81),Vector3(0,4.59,6.47),Vector3(0,2.23,11.87)],
		[Vector2(8.36,2.84),Vector2(10.27,3.57),Vector2(9.67,2.77),Vector2(7.31,1.37)],
		[hide,hide,hide],Finish.PLUSH,Vector3.UP)
	plume([Vector3(0,-4.41,-9.57),Vector3(0,-4.43,-1.03),Vector3(0,-3.87,5.01),
		Vector3(0,-2.71,10.61),Vector3(0,-1.99,12.76)],
		[Vector2(7.96,5.41),Vector2(11.87,7.41),Vector2(12.46,6.44),Vector2(10.43,3.94),
			Vector2(8.76,2.01)],[RIME,SNOW,SNOW,SNOW],Finish.PLUSH,Vector3.UP)
	box(0,-.76,12.74,8.74,.56,1.14,ABYSS)
	for s:int in [-1,1]:
		joint(J.WHALE)
		for j in 3:
			var x:=s*(.91+j*1.49)
			plume([Vector3(x,-2.86,12.11),Vector3(x,-3.69,11.67),
				Vector3(x*1.17,-5.11,9.74),Vector3(x*1.29,-7.16,5.49),Vector3(x*1.16,-8.09,-.91)],
				[Vector2(.56,.54),Vector2(.63,.71),Vector2(.69,.71),Vector2(.73,.63),Vector2(.46,.39)],
				[RIME,RIME,RIME,PEARL_BLUE],Finish.PLUSH,Vector3.UP)
		for k in 5:
			var z:=k*2.43-4.37
			box(s*(4.61-.33*absf(k-2)),5.11+.47*sin(k*.81),z,2.61,1.71,2.94,
				hide.lerp(flank,.43+.21*(k%2)),Finish.PLUSH,Vector3(7*(k-2),0,-s*12))
			if k!=3:
				box(s*(6.61-.24*(k%3)),3.09+sin(k*2.89),z,1.31,1.27,1.16,flank.lightened(.19),Finish.PLUSH,Vector3(15,0,22))
		strip([Vector3(s*1.01,6.37,4.14),Vector3(s*1.81,6.71,1.61),Vector3(s*3.11,6.66,-1.31)],
			1.11,.76,flank,Finish.PLUSH,.37)
		var lip:=Vector3(s*4.03,-.76,12.81)
		var grin:=Vector3(s*5.99,-.97,11.61)
		var crease:=Vector3(s*6.64,.01,8.64)
		strip([lip,grin,crease],.61,.73,ABYSS,0,.67)
		plume([Vector3(s*5.39,-2.31,-6.79),Vector3(s*6.41,-1.53,.31),Vector3(s*6.44,-1.26,5.46),
			Vector3(s*6.23,-1.53,10.41),Vector3(s*5.29,-1.63,12.06)],
			[Vector2(2.41,4.71),Vector2(2.14,4.16),Vector2(1.69,3.63),Vector2(.99,2.89),Vector2(.74,1.61)],
			[RIME,SNOW,SNOW,SNOW],Finish.PLUSH,Vector3.UP)
		push(Vector3(s*7.23,1.91,.89),Vector3(0,s*90,0))
		inlay([Vector3(-3.48,-1.26,1.07),Vector3(-3.96,.19,3.17),Vector3(-.97,1.76,4.11),
			Vector3(1.47,2.14,3.11)],.09,.83,SNOW,Finish.PLUSH)
		pop()
		push(Vector3(s*6.37,1.51,7.96),Vector3(0,s*54,0))
		joint(J.WHALE_EYE)
		mask(0,0,.11,4.17,4.21,2.14,.93,ABYSS)
		mask(0,.01,1.23,2.81,2.89,1.23,.58,SEA,Finish.CRYSTAL)
		box(0,-.16,1.84,1.83,1.91,.41,ABYSS,Finish.PLUSH)
		box(-s*.53,.63,2.06,1.26,1.27,.51,FROST,Finish.EYE)
		box(s*.61,-.74,2.06,1.34,.78,.49,bright,LIT)
		pop()
		var shoulder:=Vector3(s*5.41,-2.91,-3.31)
		joint(J.WHALE_FIN,shoulder)
		var joint1:=Vector3(s*10.63,-5.17,-3.77)
		var joint2:=Vector3(s*14.31,-7.86,-6.13)
		var tip_fin:=Vector3(s*17.66,-8.23,-10.23)
		plume([shoulder,joint1,joint2,tip_fin],[Vector2(6.37,3.47),Vector2(8.61,2.79),
			Vector2(6.13,1.77),Vector2(.94,.63)],[hide,hide,flank],Finish.PLUSH,Vector3.UP)
		for i in 3:
			var p:=joint1.lerp(joint2,.23+i*.26)+Vector3(.44*s,.64,1.37-i*1.31)
			wedge(p,p+Vector3(s*3.36,-1.01,-1.94),Vector2(.97,.74),Vector2(.39,.47),PEARL_BLUE if i==0 else flank,Finish.PLUSH)
		var pale:=Vector3(0,-1.07,.49)
		plume([shoulder+pale,joint1+pale,joint2+pale*.77,tip_fin+Vector3(0,-.24,.31)],
			[Vector2(5.78,2.21),Vector2(8.01,1.87),Vector2(6.11,1.37),Vector2(.91,.59)],
			[RIME,SNOW,SNOW],Finish.PLUSH,Vector3.UP)
		if rank>=2:
			wedge(joint1+Vector3(0,.83,2.71),joint1+Vector3(0,1.01,-3.47),Vector2(1.87,1.63),Vector2(2.11,1.29),GOLD,BR)
			box(joint1.x,joint1.y+1.94,joint1.z,1.73,1.61,1.89,bright,LIT,Vector3(0,45,0))
	if rank >= 3:
		joint(J.WHALE)
		for s: int in [-1, 1]:
			strip([Vector3(s * 6.82, 0.89, 0.6), Vector3(s * 5.63, 5.38, 1.82),
				Vector3(s * 2.73, 6.57, 3.64), Vector3(0, 6.41, 6.7)], 1.73, 1.44, GOLD, BR)
			box(s * 6.44, 0.81, -1.61, 1.09, 4.77, 5.23, COPPER, BR)
			box(s * 7.02, 1.19, -1.63, 1.11, 2.31, 2.27, bright, LIT, Vector3(45, 0, 0))
		box(0, 6.47, 6.31, 2.93, 1.13, 2.92, bright, Finish.CRYSTAL, Vector3(0, 45, 0))
	pop()
	joint(J.WHALE_TAIL,Vector3(0,14.43,-6.12))
	var root:=Vector3(0,17.71,-21.66)
	plume([Vector3(0,15.33,-4.21),Vector3(.27,13.97,-11.53),Vector3(.51,14.46,-17.19),root],
		[Vector2(12.73,8.47),Vector2(8.21,6.39),Vector2(5.94,4.47),Vector2(3.73,3.59)],
		[hide,hide,flank],Finish.PLUSH,Vector3.UP)
	for s:int in [-1,1]:
		var mid:=root+Vector3(s*5.73,1.09,-1.69)
		var high:=root+Vector3(s*10.46,2.39,-.97)
		var end:=root+Vector3(s*13.44,3.36,2.14)
		plume([root,mid,high,end],[Vector2(4.89,4.36),Vector2(8.51,3.11),Vector2(4.37,1.93),Vector2(.96,.64)],
			[hide,flank,hide],Finish.PLUSH,Vector3.UP)
		strip([root+Vector3(0,1.03,-2.16),mid+Vector3(0,.73,-3.73),high+Vector3(0,.66,-2.09),end],1.36,1.24,PEARL_BLUE,Finish.PLUSH,.49)
		wedge(mid+Vector3(0,1.47,2.61),high+Vector3(0,.87,-1.61),Vector2(1.43,.74),Vector2(.47,.73),bright,Finish.CRYSTAL)

func _whale_sail(cloth: Color) -> void:
	joint(J.BODY)
	taper(0,43.19,-6.24,Vector2(3.31,3.26),Vector2(1.47,1.46),32.19,WOOD)
	for h in [31.58,35.21,55.11,58.39]:
		box(0,h,-6.24,3.23,.94,2.84,GOLD,BR)
	box(0,57.11,-6.24,1.76,6.77,1.89,CEDAR)
	box(0,60.33,-6.24,4.43,1.17,3.27,GOLD,BR)
	const LOW:=36.21
	const HIGH:=54.47
	for s:int in [-1,1]:
		link(Vector3(s*6.46,31.41,-7.53),Vector3(s*1.12,54.31,-6.24),.43,.46,ROPE)
		link(Vector3(s*6.41,31.61,4.76),Vector3(s*10.79,LOW,-3.17),.46,.46,ROPE)
		link(Vector3(s*1.09,58.33,-6.21),Vector3(s*10.81,HIGH,-6.11),.54,.54,ROPE)
		for k in 4:
			var y:=32.98+k*1.61
			link(Vector3(s*5.74,y,-7.64),Vector3(s*2.07,y,-6.39),.56,.57,OAK)
		for k in [2.07,5.74]:
			link(Vector3(s*k,31.12,-6.13-k*.18),Vector3(s*k,39.34,-6.13-k*.18),.46,.57,ROPE)
	for h in [LOW,HIGH]:
		var z:=-6.11 if h>40 else -3.17
		box(0,h,z,25.84,1.37,1.42,OAK)
		for s in [-1,1]:
			box(s*12.41,h,z,1.79,1.84,1.96,GOLD,BR)
			box(s*10.94,h,z,1.14,1.61,1.71,COPPER,BR)
	# Sewn stripes meet along the same barrel-shaped surface. Pin its sail
	# to the two yards and follow the cloth with the woven golden compass.
	joint(J.SQUARE_SAIL,Vector3(0,LOW,0))
	const ROSE:=["....#....","...###...","..#.#.#..",".#..#..#.","#########",
		".#..#..#.","..#.#.#..","...###...",".##.#.##.","...###...","....#...."]
	for i in 13:
		var t:=i/13.
		var u:=(i+1)/13.
		var a:=Vector3(0,lerpf(LOW,HIGH,t),-3.17-2.94*t+5.46*sin(PI*t))
		var b:=Vector3(0,lerpf(LOW,HIGH,u),-3.17-2.94*u+5.46*sin(PI*u))
		var width1:=1.+sin(PI*t)*.089
		var width2:=1.+sin(PI*u)*.089
		for k in 7:
			var x:float=[-10.41,-8.71,-6.36,0.,6.36,8.71,10.41][k]
			var w:float=[.43,2.97,2.19,10.53,2.19,2.97,.43][k]
			var band:=HONEY if k in [0,6] else SNOW if k in [2,4] else cloth
			var edge:=-.51*x*x*.01
			var start:=a+Vector3(x*width1,0,edge)
			var stop:=b+Vector3(x*width2,0,edge)
			_cut(_frame*start,_frame*stop,Vector2(w*width1,1.32),Vector2(w*width2,1.32),
				_frame.basis,_frame.basis,band,BR if k in [0,6] else Finish.PLUSH)
		if i==0 or i==12:continue
		for k in 9:
			if ROSE[11-i][k]!=".":
				box((k-4)*1.14,(a.y+b.y)*.5,(a.z+b.z)*.5+.83,1.21,1.51,.93,GOLD,BR,Vector3(rad_to_deg(atan2(b.z-a.z,b.y-a.y)),0,0))
	if rank>=2:
		for s:int in [-1,1]:
			joint(J.FLAG,Vector3(s*12.21,HIGH,-6.11))
			strip([Vector3(s*12.21,HIGH,-6.11),Vector3(s*12.19,51.71,-8.34),
				Vector3(s*11.96,49.35,-11.31),Vector3(s*12.83,49.08,-16.79)],1.14,2.55,cloth,Finish.PLUSH,.52)
	if rank>=3:
		joint(J.FLAG,Vector3(0,58.14,-6.14))
		strip([Vector3(0,58.14,-6.14),Vector3(1.52,57.91,-10.74),Vector3(1.03,58.09,-15.53),
			Vector3(-.67,58.54,-19.93)],.73,3.27,cloth,Finish.PLUSH,.31)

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
	var reach := 21.93 * size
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
		wedge(Vector3(0,2.84,14.36)*size,Vector3(0,2.84,18.91)*size,Vector2(2.77,1.94)*size,
		Vector2(4.21,3.46)*size,glint,Finish.CRYSTAL)
	wedge(Vector3(0,2.84,18.86)*size,Vector3(0,2.84*size,reach),
		Vector2(4.21,3.46)*size,Vector2(.27,.71)*size,glint,Finish.VITREOUS)
	wedge(Vector3(0,3.86,14.01)*size,Vector3(0,2.84*size,reach+.06),Vector2(1.06,1.96)*size,Vector2(.31,.46)*size,FROST,CORE)
	tip(Vector3(0,2.84*size,reach))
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
			mask(r.x,r.y,r.z,4.16,3.31,3.41,.77,ridge,BR)
			box(r.x+s*1.91,r.y,r.z,1.17,2.03,2.01,ore,FE,Vector3(45,0,0))
			wedge(q,r,Vector2(4.53,5.21),Vector2(2.77,3.33),shell,Finish.ARMOUR)
	joint(J.BODY)
	slab(0, 18.79, 0, 21.27, 9.66, 17.21, 4.08, shell)
	slab(0, 22.69, -0.43, 20.39, 5.24, 16.91, 4.02, crust)
	slab(0,16.87,1.41,18.62,5.23,15.47,3.91,BLUE_STEEL,FE)
	# Three plates carried between the mouth grille and the undertray.
	for i in 3:
		var w:=10.63-1.71*i
		box(0,17.34-1.29*i,9.77-i*.34,w,1.34,1.37,IVORY if i==0 else BONE,Finish.ARMOUR,Vector3(11,0,0))
		for s in [-1,1]:
			box(s*(w*.5-.76),17.44-1.29*i,10.46-i*.34,.67,.57,.47,ore,FE,Vector3(0,0,45))
	for s in [-1,1]:
		wedge(Vector3(s*5.71,15.23,7.66),Vector3(s*5.87,21.83,9.09),Vector2(2.73,2.67),Vector2(2.11,1.77),shell,Finish.ARMOUR)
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
		# Asymmetric pose like the painted model. The second pincer guards
		# the fuse, the near one closes low over the edge of the dais.
		var base:=Vector3(s*8.41,20.11,1.63)
		var elbow:=Vector3(s*14.89,20.13+1.79*s,3.38)
		var claw:=Vector3(s*15.51,23.04+3.47*s,10.46)
		joint(J.CRAB_ARM,base)
		wedge(base,elbow,Vector2(5.71,4.67),Vector2(4.17,4.31),WINE,Finish.ARMOUR)
		wedge(elbow,claw,Vector2(4.99,5.86),Vector2(4.83,5.31),shell,Finish.ARMOUR)
		push(elbow,Vector3(0,s*90,0))
		mask(0,0,.04,7.46,7.44,4.04,1.44,ore,FE)
		ring(0,0,2.04,2.77,1.06,1.76,ridge,BR)
		box(0,0,2.34,3.08,3.12,1.27,crust,Finish.ARMOUR,Vector3(0,0,45))
		box(0,0,3.07,1.66,1.61,.77,lava,LIT,Vector3(0,0,45))
		pop()
		push(claw,Vector3(-12-s*14,s*4,-s*21))
		mask(0,0,-.21,8.67,9.57,8.14,1.93,shell,Finish.ARMOUR)
		mask(0,0,-3.24,8.89,8.34,2.39,1.86,ridge,BR)
		mask(0,0,1.67,7.43,8.24,6.17,1.39,crust,Finish.ARMOUR)
		for j in [-1,1]:
			push(Vector3(j*4.13,.07,-.11),Vector3(0,j*90,0))
			mask(0,0,0,6.03,6.33,1.51,1.33,shell,Finish.ARMOUR)
			mask(0,0,.91,4.36,4.47,1.57,.83,ridge,BR)
			box(0,0,1.79,2.74,2.76,.89,ore,FE,Vector3(0,0,45))
			box(0,0,2.36,1.37,1.31,.47,ridge,BR,Vector3(0,0,45))
			pop()
		# The dark gap remains open until the crushing stroke.
		plume([Vector3(0,-1.23,1.07),Vector3(0,-3.73,4.51),Vector3(0,-4.63,8.81),
			Vector3(0,-3.69,11.94),Vector3(0,-1.91,13.53)],
			[Vector2(7.66,6.17),Vector2(6.66,5.41),Vector2(5.17,4.26),Vector2(3.41,2.93),Vector2(.97,.82)],
			[shell,shell,BONE,SNOW],Finish.ARMOUR,Vector3.UP)
		for k in 2:
			wedge(Vector3(0,-3.94,5.89+k*2.71),Vector3(0,-1.09,6.41+k*2.71),
				Vector2(3.31,2.63),Vector2(1.86,1.07),BONE,Finish.PORCELAIN)
		joint(J.NIPPER,Vector3(0,1.37,1.61))
		plume([Vector3(0,1.27,1.61),Vector3(0,4.17,4.44),Vector3(0,5.21,8.04),
			Vector3(0,4.64,10.66),Vector3(0,3.09,12.91),Vector3(0,1.13,13.69)],
			[Vector2(7.41,5.11),Vector2(6.44,5.19),Vector2(5.56,4.43),Vector2(4.89,3.91),
				Vector2(3.14,2.59),Vector2(.93,1.03)],[shell,crust,shell,BONE,SNOW],Finish.ARMOUR,Vector3.UP)
		wedge(Vector3(0,4.51,7.21),Vector3(0,1.86,7.43),Vector2(3.71,2.83),Vector2(1.84,1.39),BONE,Finish.PORCELAIN)
		if rank>=2:
			wedge(Vector3(0,5.93,3.81),Vector3(0,7.31,9.91),Vector2(4.26,1.71),Vector2(2.86,.91),ridge,BR)
			box(0,7.61,6.64,2.83,1.61,2.74,lava,Finish.VITREOUS,Vector3(-11,45,0))
		if path==2:
			for j in [-1,1]:
				wedge(Vector3(s*2.41,5.61,6.03+j*1.43),Vector3(s*4.61,10.94+j*1.07,4.77+j*2.54),
					Vector2(3.16,2.97),Vector2(.34,.66),lava,Finish.CRYSTAL)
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
	push(Vector3(0, 29.54, -2.67), Vector3(-48, 0, 0))
	var length := 12.91+rank*2.16
	var radius:=6.71+(1.19 if path==2 else 0.)
	mask(0,0,length*.19,radius*1.91,radius*1.91,length*.72,radius*.41,ore,FE)
	ring(0,0,2.87,radius+.23,1.76,2.51,ridge,BR,12)
	ring(0,0,length*.61,radius-.93,2.17,length*.74,GUN,FE,12)
	ring(0,0,length*.67,radius+.23,1.07,2.03,ridge,BR,12)
	ring(0,0,length*.74,radius+.39,.83,.77,lava,LIT,12)
	ring(0,0,length-.51,radius+.13,2.19,2.71,ridge,BR,12)
	ring(0,0,length-1.49,radius-1.17,1.14,4.47,ore,FE,12)
	ring(0,0,length-3.21,radius-1.94,1.01,3.56,COPPER,BR,12)
	ring(0,0,length-4.31,radius-2.41,.84,1.71,lava,LIT,12)
	mask(0,0,length-5.11,radius*1.41,radius*1.41,1.61,1.37,lava,Finish.VITREOUS)
	mask(0,0,length-4.41,radius*.77,radius*.77,1.31,.89,LEMON if path!=2 else RIME,CORE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45))
		box(0,radius,.37*length,2.06,1.79,length*.46,ore,FE)
		box(0,radius+1.03,.48*length,1.19,1.26,length*.19,ridge,BR)
		box(0,radius+.27,length-.23,1.67,2.39,3.16,GUN,FE)
		box(0,radius+.23,length+1.39,1.21,1.21,.56,ridge,BR,Vector3(0,0,45))
		pop()
	# A live fuse follows the barrel through the entire recoil stroke.
	var wick:=Vector3(-4.71,radius+.47,length-5.91)
	var ember:=wick+Vector3(-1.87,7.97,4.56)
	box(wick.x, wick.y, wick.z, 2.58, 2.69, 2.84, ridge, BR, Vector3(0, 0, 26))
	cable([wick, wick + Vector3(-.93, 2.58, .43), wick + Vector3(-1.67, 4.83, 1.76), ember], .64, BONE, ROPE)
	for i in 6:
		joint(J.FUSE_SPARK,ember)
		push(ember,Vector3(0,i*60,i*53))
		wedge(Vector3(0,.41,0),Vector3(.56,3.31+.49*(i%3),1.36),Vector2(1.26,1.17),Vector2(.27,.34),lava,LIT)
		box(.77,4.16+(i%3)*.41,1.51,.74,.71,.73,LEMON,CORE,Vector3(0,0,45))
		pop()
	joint(J.CANNON)
	mask(ember.x,ember.y,ember.z,2.66,2.71,2.79,.66,LEMON,CORE)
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
			if path!=1:
				_spire(0,h,0,3.24,4.84,lava)
			else:
				plume([Vector3(0,-.23+h,0),Vector3(.73,h+3.21,0),Vector3(-.86,h+6.07,0),Vector3(1.16,h+9.11,0)],
					[Vector2(4.34,4.51),Vector2(4.07,3.86),Vector2(2.84,2.31),Vector2(.43,.59)],
					[CRIMSON,FIRE,ORANGE],Finish.VITREOUS)
				wedge(Vector3(-.23,h,1.61),Vector3(-1.31,h+5.87,1.13),Vector2(2.91,2.29),Vector2(.47,.56),lava,LIT)
			pop()
	if path == 1:
		for s in [-1,1]:
			for i in 4:
				var base:=Vector3(s*(12.36+i*.27),39.34+i*.71,-5.26-i*.39)
				joint(J.LAVA_FAN,base)
				push(base)
				mask(s*.91,2.06,.47,2.36,2.81,2.43,.67,CRIMSON if i%2==0 else ORANGE,Finish.VITREOUS)
				wedge(Vector3(s*1.09,2.07,.67),Vector3(-s*.41,-1.07,-.41),Vector2(1.86,2.19),Vector2(.27,.39),FIRE,LIT)
				box(s*1.23,2.37,1.64,1.13,1.09,.81,LEMON,CORE,Vector3(0,0,45))
				pop()
	elif path==2:
		for s in [-1,1]:
			push(Vector3(s*13.71,33.73,-5.86),Vector3(-21,s*19,-s*24))
			joint(J.WHEEL)
			ring(0,0,0,7.11,1.67,3.47,ore,FE,12)
			ring(0,0,1.44,6.73,1.41,1.41,ridge,BR,12)
			for k in 6:
				push(Vector3.ZERO,Vector3(0,0,k*60))
				wedge(Vector3(1.34,1.06,.94),Vector3(.47,6.77,.86),Vector2(3.16,2.46),Vector2(2.03,1.73),crust,Finish.ARMOUR)
				box(0,7.16,2.34,1.79,1.83,1.14,lava,LIT,Vector3(0,0,45))
				pop()
			mask(0,0,1.63,7.03,7.06,3.87,1.63,ore,FE)
			box(0,0,3.41,4.43,4.43,1.33,ridge,BR,Vector3(0,0,45))
			box(0,0,4.43,2.77,2.77,1.16,lava,LIT,Vector3(0,0,45))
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
	# Dark rising current, a broken outer spiral of foam and clear water
	# between them. Keep the upper mouth wider than the dark waist.
	joint(J.ORBIT)
	for i in 5:
		var line:Array[Vector3]=[]
		var cuts:Array[Vector2]=[]
		var tones:Array[Color]=[]
		for k in 14:
			var u:=k/13.
			var a:=i*TAU/5.+3.71*u
			var radius:=3.86+14.76*pow(u-.41,2.)
			var p:=Vector3(sin(a)*radius,7.76+21.83*u,cos(a)*radius)
			line.append(p)
			cuts.append(Vector2(radius*.94+1.71,3.41+.81*cos(u*TAU)))
			tones.append(Color("0c547e").lerp(Color("37d6cd"),.16+.49*u+.19*(i%2)))
		plume(line,cuts,tones,Finish.LACQUER,Vector3.UP)
		for k in range(1,14):
			var p:=line[k-1]
			var q:=line[k]
			var a:=p+Vector3(p.x,0,p.z).normalized()*2.41
			var b:=q+Vector3(q.x,0,q.z).normalized()*2.41
			wedge(a,b,Vector2(1.36,1.21),Vector2(1.43,1.49),SURF if k<5 else LIGHTSURF,Finish.CRYSTAL)
			if (k+i)%4==0:
				box(b.x,b.y+.41,b.z,1.74,2.17,1.86,WAVE,Finish.PORCELAIN,Vector3(0,29*k,16*i))
	for i in 2:
		var line:Array[Vector3]=[]
		var cuts:Array[Vector2]=[]
		var tones:Array[Color]=[]
		for k in 24:
			var t:=k/23.
			var a:=i*PI+t*5.91
			var d:=6.67+14.91*pow(t-.41,2.)
			line.append(Vector3(sin(a)*d,7.33+22.71*t,cos(a)*d))
			cuts.append(Vector2(1.53+.53*cos(21.*t),1.71+.57*sin(21.*t)))
			tones.append(FROST if k%3 else WAVE)
		plume(line,cuts,tones,Finish.PORCELAIN,Vector3.UP)
		for k in 6:
			var p:=line[k*4+2]+Vector3(0,1.73,.61)
			box(p.x,p.y,p.z,1.53,1.37,1.66,SNOW,Finish.PORCELAIN,Vector3(0,k*17,0))
	for i in 14:
		push(Vector3.ZERO,Vector3(0,i*360./14.,0))
		joint(J.RAY_GUST,Vector3(0,12.81+(i%5)*3.13,10.34+(i%3)*1.33))
		var d:=.93+.31*(i%4)
		box(0,12.81+(i%5)*3.13,10.34+(i%3)*1.33,d,d*1.27,d,FROST if i%3 else flash,Finish.CRYSTAL,Vector3(i*13,11,i*17))
		pop()
	joint(J.MANTA)
	slab(0,33.29,.76,13.96,6.24,19.27,3.71,cloak,Finish.PLUSH)
	slab(0,31.36,1.16,13.83,4.49,18.33,3.61,RIME,Finish.PLUSH)
	slab(0,30.62,2.66,11.56,3.28,16.28,2.87,SNOW,Finish.PLUSH)
	slab(0,35.97,-.21,11.73,3.49,15.66,2.71,vein)
	mask(0,33.21,8.23,15.64,6.77,6.07,1.43,cloak)
	mask(0,32.09,10.47,10.46,3.69,4.71,.91,SNOW)
	mask(0,32.17,12.74,4.56,1.72,.94,.53,ABYSS)
	box(0,31.79,13.19,2.56,.51,.37,vein)
	for i in 4:
		box(0,37.52-i*.39,1.54-i*2.83,2.31,1.61,2.67,flash,LIT,Vector3(0,45,0))
	for s:int in [-1,1]:
		joint(J.MANTA)
		plume([Vector3(s*5.23,31.79,8.43),Vector3(s*6.51,31.46,12.13),Vector3(s*6.81,31.67,14.31),
			Vector3(s*7.53,32.41,15.21)],[Vector2(3.04,3.41),Vector2(2.67,2.61),Vector2(1.91,2.14),
				Vector2(1.03,1.16)],[cloak,cloak,tips],Finish.PLUSH,Vector3.UP)
		box(s*6.43,31.77,12.81,2.84,2.71,1.33,enamel,BR,Vector3(-12,-s*9,0))
		box(s*7.54,32.43,15.26,1.33,1.47,1.54,flash,Finish.VITREOUS)
		push(Vector3(s*5.04,34.83,11.34),Vector3(0,s*26,s*6))
		joint(J.RAY_EYE)
		mask(0,0,.36,4.76,4.06,2.14,.84,ABYSS)
		box(0,1.81,.41,5.13,.77,1.94,vein)
		mask(0,.13,1.61,3.07,2.89,1.16,.69,flash,Finish.CRYSTAL)
		box(-s*.24,.13,2.11,1.27,2.14,.63,DEEP)
		box(-s*.57,.56,2.51,1.11,1.16,.41,SNOW,Finish.EYE)
		box(s*.61,-.77,2.43,1.47,.66,.41,flash,LIT)
		pop()
		_thunder_fin(s,cloak,tips,vein,enamel,flash)
	# The forked tail is itself the arrester. Both electrodes and the arc ride
	# one continuous undulating joint, so the bolt cannot drift off their tips.
	joint(J.RAY_TAIL, Vector3(0, 34.46, -6.27))
	for s in [-1, 1]:
		var knee:=Vector3(s*8.64,41.43,-17.04)
		var terminal:=Vector3(s*7.67,52.11,-9.81)
		plume([Vector3(s*1.51,34.46,-5.91),Vector3(s*5.67,33.77,-12.04),Vector3(s*8.77,36.13,-16.04),
			knee,Vector3(s*10.06,46.83,-16.14),Vector3(s*9.86,50.36,-13.54),terminal],
			[Vector2(4.31,4.71),Vector2(4.21,4.31),Vector2(4.03,3.76),Vector2(3.36,3.76),Vector2(2.86,3.37),
				Vector2(2.23,2.66),Vector2(1.87,2.03)],[cloak,vein,cloak,cloak,vein,tips],Finish.PLUSH,Vector3.RIGHT)
		box(knee.x,knee.y,knee.z,3.69,1.43,4.17,GOLD,BR,Vector3(11,0,-s*14))
		push(terminal,Vector3(-21,-s*43,0))
		box(0,0,0,3.21,3.26,1.86,enamel,BR,Vector3(0,0,45))
		wedge(Vector3(0,0,.47),Vector3(0,0,3.16),Vector2(2.53,2.56),Vector2(4.21,4.16),tips,Finish.CRYSTAL)
		if s==1:
			wedge(Vector3(0,0,3.13),Vector3(0,0,9.97),Vector2(4.21,4.16),Vector2(.37,.41),flash,Finish.VITREOUS)
			wedge(Vector3(.86,.89,2.81),Vector3(0,0,9.91),Vector2(1.76,2.03),Vector2(.37,.41),ICE,LIT)
		else:
			wedge(Vector3(0,0,3.13),Vector3(0,0,5.07),Vector2(4.21,4.16),Vector2(.61,.71),flash,Finish.VITREOUS)
		box(0,1.94,3.26,1.79,.79,2.11,ICE,LIT,Vector3(17,0,0))
		pop()
	joint(J.RAY_ARC,Vector3(0,34.46,-6.27))
	strip([Vector3(-4.86,53.46,-7.41),Vector3(-3.24,55.14,-7.27),Vector3(-2.14,53.97,-7.34),
		Vector3(-.44,56.21,-7.11),Vector3(1.07,53.37,-7.26),Vector3(2.21,54.43,-7.12),
		Vector3(4.61,53.46,-7.18)],.57,.61,flash,LIT)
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
	var orb:=Vector3(0,42.16,5.41)
	joint(J.STORM_STONE,orb)
	push(orb)
	slab(0,-.53,0,6.37,4.26,6.46,1.51,flash,Finish.CRYSTAL)
	taper(0,3.36,0,Vector2(4.54,4.54),Vector2(.51,.47),4.76,flash,Finish.VITREOUS,Vector3(0,45,0))
	for k in 4:
		push(Vector3.ZERO,Vector3(0,90*k,0))
		box(0,-.61,3.31,2.44,2.44,.56,ICE,LIT,Vector3(0,0,45))
		pop()
	tip(Vector3(0,3.77,0))
	pop()
	if path==1:
		joint(J.ORBIT)
		for i in 7:
			push(Vector3.ZERO,Vector3(0,360.*i/7.,0))
			var y:=23.11+2.73*(i%2)
			wedge(Vector3(.41,y-4.77,14.43),Vector3(-.77,y+.31,16.21),Vector2(.66,.97),Vector2(2.79,2.87),tips,Finish.CRYSTAL)
			wedge(Vector3(-.77,y+.31,16.21),Vector3(-1.11,y+3.91,16.33),Vector2(2.79,2.87),Vector2(.37,.47),flash,LIT)
			pop()
	elif path==2:
		push(Vector3(0,43.07,-22.41))
		joint(J.WHEEL)
		ring(0,0,0,17.43,1.11,1.83,GOLD,BR,16)
		for i in 8:
			push(Vector3.ZERO,Vector3(0,0,i*45))
			var start:=Vector3(-1.31,14.46,1.11)
			var mid:=Vector3(1.47,18.47,1.17)
			var stop:=Vector3(-2.31,22.81,.31)
			plume([start,mid,stop],[Vector2(1.37,1.44),Vector2(3.56,2.24),Vector2(.56,.81)],
				[enamel,flash],Finish.VITREOUS)
			pop()
		pop()

func _thunder_fin(s:int,cloak:Color,tips:Color,vein:Color,enamel:Color,flash:Color)->void:
	joint(J.RAY_FIN,Vector3(s*4.31,33.31,1.51))
	# Adjacent sections meet edge to edge like a sail. Gold only follows
	# the front lip. The lower white band runs out just short of the tip.
	var frame:=_frame.basis*Basis(Vector3.BACK,-s*PI*.5)
	var end:=Vector3.ZERO
	var cut:=Vector2.ZERO
	for i in 12:
		var u:=i/11.
		var p:=Vector3(s*(4.31+21.77*u),33.33-.76*sin(PI*u)+(7.51+.57*rank)*pow(u,2.67),.83-5.21*u)
		var size:=Vector2(4.17-3.19*u,19.23-17.81*pow(u,1.76))
		if i>0:
			var color:=cloak.lerp(vein,.16+.57*(i%3)/2.)
			_cut(_frame*end,_frame*p,cut,size,frame,frame,color,Finish.PLUSH)
			var below_a:=end-Vector3(0,cut.x*.5+.11,0)
			var below_b:=p-Vector3(0,size.x*.5+.11,0)
			_cut(_frame*below_a,_frame*below_b,Vector2(1.04,cut.y*.97),Vector2(.91,size.y*.97),frame,frame,
				SNOW if i%3 else RIME,Finish.PLUSH)
			var heel:=end+Vector3(0,-.31,.5*cut.y)
			var toe:=p+Vector3(0,-.31,.5*size.y)
			_cut(_frame*heel,_frame*toe,Vector2(cut.x+.37,1.87),Vector2(size.x+.37,1.87),frame,frame,
				enamel if i%3!=0 else tips,BR)
			if i in [2,4,5,7,9]:
				box(p.x,p.y+size.x*.5,p.z+.91*sin(i*3.71),1.71,.87,1.86,flash,Finish.VITREOUS,Vector3(0,45,s*i*4))
			if rank>=2 and i in [4,7,9]:
				var spur:=p-Vector3(0,.06,size.y*.34)
				wedge(spur,spur+Vector3(s*1.43,5.71*u,-4.31),Vector2(2.41,2.61),Vector2(.37,.53),enamel,BR)
		end=p
		cut=size
	if rank>=2:
		# The forks and their enclosed spark share the fin's bending frame.
		push(Vector3(s*13.36,31.97,-.17),Vector3(-11,s*11,s*13))
		for j in [-1,1]:
			wedge(Vector3(j*2.03,.61,0),Vector3(j*2.21,-7.89,.26),Vector2(1.43,1.83),Vector2(1.06,1.17),enamel,BR)
			mask(j*2.21,-8.14,.26,2.27,2.61,2.13,.63,cloak)
			box(j*2.21,-9.36,.31,1.24,1.86,1.39,flash,LIT)
		mask(0,-.41,0,6.37,2.73,3.06,.63,enamel,BR)
		strip([Vector3(0,-1.34,.17),Vector3(-.87,-4.61,.43),Vector3(.91,-4.23,.51),
			Vector3(-.71,-7.77,.71)],.81,.91,flash,LIT,.49)
		pop()
	if rank>=3:
		push(Vector3(s*16.77,39.06,-3.89),Vector3(-18,s*17,s*7))
		ring(0,0,.11,4.01,1.57,2.13,enamel,BR,12)
		ring(0,0,.33,2.94,.89,1.77,flash,Finish.CRYSTAL,12)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,0,i*90))
			wedge(Vector3(0,2.21,.19),Vector3(0,6.73,-.36),Vector2(2.51,2.49),Vector2(.39,.81),tips,Finish.CRYSTAL)
			pop()
		box(0,0,.13,2.84,2.91,2.93,flash,LIT,Vector3(0,0,45))
		pop()

func _coral() -> void:
	var skin := Color("ffd2a9")
	var hair := Color("0f9a88") if path == 0 else Color("23624b") if path == 1 else Color("b34265")
	var shade := Color("126378") if path == 0 else Color("153e3f") if path == 1 else Color("692259")
	var shell := CORAL if path == 0 else Color("83e36b") if path == 1 else GOLD
	var flame := SEAFOAM if path == 0 else LIME if path == 1 else HONEY
	var pearl := SNOW if path != 1 else Color("ffe1ee")
	_islet(false,false)
	# A tide pool rather than the high plinth under the stag. Leave room
	# below the waist for the wide dress, the scallops and their gold hem.
	joint(J.BASE)
	slab(0,8.74,0,21.87,3.34,21.87,5.17,SEA)
	slab(0,10.21,0,23.81,1.16,23.81,5.19,SURF,Finish.CRYSTAL)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		box(0,9.72,12.24,4.94,1.13,1.78,GOLD,BR)
		box(0,10.61,12.11,4.81,1.16,1.39,pearl,Finish.PORCELAIN)
		if i%4==0:
			box(0,9.97,13.34,2.07,2.07,1.67,GOLD,BR,Vector3(0,0,45))
			box(0,9.97,14.17,1.14,1.14,.67,flame,LIT,Vector3(0,0,45))
		elif i%2==0:
			_branch(Vector3(0,4.03,13.17),shell,.74,-1 if i<8 else 1)
		else:
			_spire(0,4.16,13.74,1.67,3.46+(i%5),SURF)
		pop()
	joint(J.BODY)
	slab(0,14.27,0,13.27,7.44,12.86,2.93,shade,Finish.PLUSH)
	taper(0,20.47,0,Vector2(10.96,10.77),Vector2(6.98,6.84),11.49,shade,Finish.PLUSH)
	for tier in 3:
		var hi:=18.46+4.11*tier
		var lo:=11.37+4.67*tier
		var r:=10.77-1.39*tier
		for i in 12:
			push(Vector3.ZERO,Vector3(0,30*i+15*(tier%2),0))
			var p:=Vector3(0,hi,r-4.97)
			var q:=Vector3(.83,(hi+lo)*.5,r-1.97)
			var lip:=Vector3(1.07,lo+(i%2)*.31,r)
			joint(J.CORAL_SKIRT,p)
			var tone:=hair.lerp(shade,.47-.12*tier+.067*(i%2))
			var hem:=Vector2(5.73-.53*tier,2.06)
			plume([p,q,lip],[Vector2(3.37,2.77),hem+Vector2(.43,.27),hem],
				[tone,tone.lightened(.09)],Finish.PLUSH)
			wedge(lip,lip+Vector3(.06,-1.07,.42),hem+Vector2(.03,.11),hem*.79,GOLD if tier!=1 else pearl,BR if tier!=1 else Finish.PORCELAIN)
			wedge(q+Vector3(.14,.41,1.03),lip+Vector3(.16,.27,1.09),Vector2(1.46,.56),Vector2(.44,.57),hair.lightened(.17),Finish.PLUSH)
			pop()
	joint(J.BODY)
	taper(0,28.83,0,Vector2(7.67,6.03),Vector2(10.11,7.13),6.26,pearl,Finish.PORCELAIN)
	slab(0,33.06,.03,10.93,4.84,8.53,2.14,hair,Finish.PLUSH)
	slab(0,35.93,.14,10.16,2.29,6.31,1.37,pearl,Finish.PORCELAIN)
	mask(0,37.21,.17,5.71,4.66,5.63,1.27,skin,Finish.PLUSH)
	slab(0,26.38,0,10.66,2.06,8.93,1.91,GOLD,BR)
	slab(0,26.33,0,11.06,.77,9.24,2.29,hair)
	for s:int in [-1,1]:
		# Overlaid shell collar, broad shoulder ribbons and a low waist clasp.
		wedge(Vector3(s*4.07,36.41,2.26),Vector3(s*.47,32.17,4.49),Vector2(4.11,2.45),Vector2(3.01,1.77),pearl,Finish.PORCELAIN)
		wedge(Vector3(s*3.71,37.21,3.04),Vector3(0,32.61,5.81),Vector2(1.21,1.33),Vector2(.81,1.06),GOLD,BR)
		wedge(Vector3(s*4.03,34.42,4.31),Vector3(s*2.91,26.47,3.66),Vector2(1.53,1.17),Vector2(.71,.86),GOLD,BR)
		for k in 4:
			box(s*(3.36+.39*k),33.14-k*1.21,4.33-k*.49,.91,.92,.96,pearl,Finish.PORCELAIN,Vector3(0,0,45))
		wedge(Vector3(s*1.47,26.11,4.36),Vector3(s*4.31,18.71,9.33),Vector2(2.37,1.39),Vector2(2.29,1.51),pearl,Finish.PORCELAIN)
		box(s*4.31,18.86,9.94,1.47,1.49,.76,GOLD,BR,Vector3(0,0,45))
	for h in [26.26,32.76]:
		mask(0,h,5.04,4.06,4.26,2.46,.89,GOLD,BR)
		box(0,h,6.26,2.31,2.31,.83,flame,Finish.CRYSTAL,Vector3(0,0,45))
		box(-.24,h+.37,6.74,.94,.89,.54,pearl,LIT,Vector3(0,0,45))
	# A scallop brooch over the rear bow.
	push(Vector3(0,23.44,-7.09),Vector3(-27,180,0))
	for i in 7:
		var x:=i-3
		wedge(Vector3(x*.53,-2.19,.13),Vector3(x*1.49,3.49-.27*x*x,1.33),
			Vector2(.79,1.64),Vector2(1.83,2.27),pearl if i%2==0 else BONE,Finish.PORCELAIN)
	box(0,-2.21,1.41,2.11,2.13,1.67,GOLD,BR,Vector3(0,0,45))
	pop()
	_tide_face(skin,hair,shade,pearl,shell)
	_tide_arms(skin,hair,shade,pearl,flame,shell)
	if rank>=2:
		for s:int in [-1,1]:
			var root:=Vector3(s*5.81,22.49,-6.26)
			joint(J.MIRROR_WING,root)
			var elbow:=Vector3(s*13.36,29.81,-11.34)
			var high:=Vector3(s*16.06,38.67,-12.83)
			plume([root,elbow,high],[Vector2(4.31,4.47),Vector2(3.71,3.54),Vector2(1.87,2.27)],[shade,hair])
			_branch(high-Vector3(0,1.46,0),shell,1.11,s)
			_branch(elbow,shell,.74,s)
			for j in 4:
				var heel:=root.lerp(elbow,j*.24)
				var mid:=heel+Vector3(s*5.8,3.16,-1.47)
				var edge:=mid+Vector3(s*(2.84+j*.67),3.74+j*1.87,-1.86)
				plume([heel,mid,edge],[Vector2(3.41,3.67),Vector2(4.33,2.61),Vector2(.61,.79)],[hair,flame],Finish.CRYSTAL)
	if rank>=3:
		for s:int in [-1,1]:
			joint(J.CORAL_HEAD)
			push(Vector3(s*5.17,54.39,-.93),Vector3(-14,0,-s*7))
			_branch(Vector3.ZERO,GOLD,.94,s)
			_spire(.27*s,2.43,.49,2.91,6.77,flame)
			pop()
		for i in 3:
			joint(J.CHARM)
			push(Vector3.ZERO,Vector3(0,i*120,0))
			var y:=15.47+i*2.81
			mask(0,y,16.23,5.66,3.39,2.61,.97,shell)
			box(1.81,y+.36,17.61,.86,.81,.69,ABYSS)
			box(-.73,y,17.51,1.19,2.53,.66,SNOW)
			for s in [-1,1]:
				wedge(Vector3(-2.41,y,16.23),Vector3(-5.31,y+s*1.61,16.46),Vector2(1.16,1.51),Vector2(.51,2.33),GOLD,BR)
			pop()
	if path==1:
		for s:int in [-1,1]:
			for i in 2:
				var p:=Vector3(s*7.97,9.71,2.64-i*7.81)
				joint(J.VINE,p)
				var q:=Vector3(s*(16.77+i*1.46),17.71-i*1.76,6.67-i*7.11)
				var r:=Vector3(s*(21.36+3.86*i),22.64+3.69*i,6.97-i*8.86)
				var hook:=r+Vector3(-s*3.39,4.61,1.71)
				var end:=hook+Vector3(-s*2.63,-2.39,.27)
				plume([p,q,r,hook,end],[Vector2(4.36,4.83),Vector2(4.71,4.67),Vector2(3.76,3.21),Vector2(2.71,2.43),Vector2(.71,.71)],
					[shade,hair,hair,flame])
				for k in 4:
					var sucker:=q.lerp(r,k*.31)
					mask(sucker.x,sucker.y,sucker.z+1.97,1.87,1.87,.91,.51,flame,Finish.VITREOUS)
	elif path==2:
		push(Vector3(0,42.08,-16.71))
		joint(J.WHEEL)
		ring(0,0,0,19.37,1.67,2.71,GOLD,BR,16)
		for i in 12:
			push(Vector3.ZERO,Vector3(0,0,i*30))
			for k in [-1,1]:
				wedge(Vector3(0,17.76,.41),Vector3(k*2.81,22.73,.16),Vector2(1.96,2.71),Vector2(2.07,1.94),HONEY,BR)
			mask(0,21.67,1.06,3.61,3.63,3.61,.96,pearl,Finish.PORCELAIN)
			mask(0,21.67,1.06,2.51,4.51,2.64,.73,pearl,Finish.PORCELAIN)
			pop()
		pop()

func _tide_face(skin:Color, hair:Color, shade:Color, pearl:Color, shell:Color) -> void:
	joint(J.CORAL_HEAD)
	slab(0,46.47,-1.37,16.33,12.13,16.07,3.67,shade,Finish.PLUSH)
	slab(0,50.67,-.77,17.69,7.13,15.84,3.72,hair,Finish.PLUSH)
	slab(0,53.41,-1.41,13.91,4.37,13.43,3.54,hair,Finish.PLUSH)
	mask(0,45.14,4.26,14.73,11.71,8.16,2.49,skin,Finish.PLUSH)
	taper(0,41.81,4.66,Vector2(8.77,7.94),Vector2(14.17,8.19),6.89,skin.lightened(.12),Finish.PLUSH)
	# Six overlaid locks cross the crown from the nape to the forehead.
	for i in 6:
		var k:=i-2.5
		var x:=k*2.66
		var y:=55.84-absf(k)*.86
		var tint:=hair.lightened(.05*(i%3))
		plume([Vector3(x*.94,47.61,-8.16),Vector3(x*.91,y-1.31,-5.41),Vector3(x,y,.66),
			Vector3(x*1.06+1.31,y-2.31,6.41),Vector3(x*1.09+.81,49.69-(i%2)*1.23,8.36),
			Vector3(x*1.01-.53,48.67-(i%2)*1.43,9.33)],
			[Vector2(3.49,3.71),Vector2(3.61,3.37),Vector2(3.26,2.94),Vector2(3.36,3.29),
				Vector2(3.03,2.93),Vector2(1.64,1.73)],[hair,tint,tint,hair,tint],Finish.PLUSH,Vector3.RIGHT)
	# Only the scalloped ends trail behind the head as she turns.
	for i in 7:
		var k:=i-3
		var x:=k*2.36
		var p:=Vector3(x,47.47,-7.36)
		joint(J.CORAL_LOCK,p)
		var end:=Vector3(x*1.36+1.51,23.37+absf(k)*1.68,-7.86)
		plume([p,Vector3(x,40.13,-8.31),Vector3(x*1.09,32.24,-9.14),end+Vector3(-.47,2.13,-.96),end],
			[Vector2(3.66,4.72),Vector2(3.47,3.84),Vector2(3.86,3.23),Vector2(3.14,2.77),Vector2(.73,1.29)],
			[hair,hair.lerp(shade,.33),hair.lerp(shade,.69 if i%2 else .31),hair],Finish.PLUSH)
	for s:int in [-1,1]:
		joint(J.CORAL_HEAD)
		var x:=s*3.51
		# The lid, iris, tiny catch and reflected sea line all close together.
		box(x,47.07,8.81,3.66,.61,.66,shade,Finish.PLUSH,Vector3(0,0,4*s))
		joint(J.CORAL_EYE,Vector3(x,44.38,8.81))
		mask(x,44.38,8.81,3.21,4.31,1.09,.61,ABYSS)
		box(x+s*.14,46.11,9.14,3.83,.94,.79,ABYSS)
		box(x+s*1.94,46.41,9.16,.86,1.04,.77,ABYSS,0,Vector3(0,0,s*-27))
		box(x,44.04,9.31,2.36,2.77,.61,hair,Finish.CRYSTAL)
		box(x,44.43,9.69,1.04,2.76,.49,shade)
		box(x-s*.53,45.11,10.01,1.16,1.19,.36,pearl,Finish.EYE)
		box(x+s*.54,43.14,10.06,1.14,.71,.33,LIGHTSURF,Finish.EYE)
		joint(J.CORAL_HEAD)
		box(s*5.49,41.87,8.79,2.01,.91,.57,Color("ff827c"),Finish.PLUSH)
		box(s*.86,41.61,8.87,1.21,.53,.37,WINE,0,Vector3(0,0,s*21))
		box(0,41.27,8.89,1.24,.53,.41,Color("e35e60"))
		for i in 4:
			var p:=Vector3((6.14-i*.33)*s,51.77+i*.51,4.41-i*2.87)
			var peak:=Vector3((9.21+.61*sin(1.73*i))*s,47.61,-3.47*i+4.41)
			var end:=Vector3(s*(8.67+.74*i),36.87-.71*i,3.94-i*2.87)
			joint(J.CORAL_LOCK,p)
			plume([p,peak,peak+Vector3(s*.44,-5.41,-1.21),end,end+Vector3(-s*1.41,-3.73+.17*i,-1.07)],
				[Vector2(3.66,3.61),Vector2(4.41,4.66),Vector2(4.17,4.36),Vector2(2.91,3.33),Vector2(.67,1.16)],
				[hair,hair.lerp(shade,.23*i),hair.lerp(shade,.21*i),shade],Finish.PLUSH,Vector3.RIGHT)
			if i==1:
				push(Vector3(s*11.03,41.91,1.34),Vector3(0,s*90,0))
				for k in 5:
					push(Vector3.ZERO,Vector3(0,0,k*72))
					wedge(Vector3(0,.21,0),Vector3(.37,2.97,.19),Vector2(1.83,1.96),Vector2(.47,.73),shell,Finish.PLUSH)
					pop()
				box(0,0,.86,1.57,1.56,1.29,HONEY,BR,Vector3(0,0,45))
				pop()
		var part:=Vector3(s*7.31,50.43,5.73)
		joint(J.CORAL_LOCK,part)
		plume([part,Vector3(s*8.21,46.81,6.92),Vector3(s*7.66,41.01,7.79),Vector3(s*8.86,38.67,6.28)],
			[Vector2(3.93,4.21),Vector2(3.79,3.89),Vector2(2.94,2.81),Vector2(1.14,1.71)],[hair,hair,shade],Finish.PLUSH)
		push(Vector3(s*8.16,45.11,8.47),Vector3(0,23*s,0))
		if s<0:
			for j in 5:
				push(Vector3.ZERO,Vector3(0,0,j*72))
				box(0,1.41,0,1.83,2.31,2.07,shell,Finish.PLUSH)
				pop()
			mask(0,0,1.01,2.11,2.09,1.67,.46,GOLD,BR)
		else:
			box(0,0,.36,2.76,2.74,1.56,GOLD,BR,Vector3(0,0,45))
		for j in 3:
			var d:=2.01-.21*j
			mask(.41*j,-2.71-j*2.17,.54-.37*j,d,d,d,.43,pearl if j!=1 else GOLD,Finish.PORCELAIN if j!=1 else BR)
		pop()
		joint(J.CORAL_HEAD)
		push(Vector3(s*6.84,53.44,-1.46),Vector3(-11,-s*16,0))
		mask(0,0,0,5.11,2.36,4.91,1.16,GOLD,BR)
		_branch(Vector3.ZERO,shell,.83+rank*.037,s)
		pop()
	# Carved nautilus comb at the temple and a larger one on the back.
	for back in [false,true]:
		joint(J.CORAL_HEAD)
		if back:
			push(Vector3(0,46.91,-10.07),Vector3(0,180,0))
		else:
			push(Vector3(4.23,52.21,7.63),Vector3(-9,24,9))
		mask(0,0,0,8.31,8.26,2.27,1.71,GOLD,BR)
		for i in 14:
			var r:=4.24-i*.28
			push(Vector3.ZERO,Vector3(0,0,-36*i))
			box(0,r,1.21+.136*i,1.21+.47*r,1.51+.37*r,2.73,pearl if i%2==0 else BONE,Finish.PORCELAIN)
			box(0,r-.86,2.49+.13*i,1.03+.38*r,.81,1.11,Color("e4ae72"),BR)
			pop()
		mask(0,0,4.03,2.51,2.47,1.76,.73,pearl,Finish.PORCELAIN)
		pop()
	# The pearl festoons drape over the hair rather than disappearing into it.
	for s:int in [-1,1]:
		joint(J.CORAL_LOCK,Vector3(s*7.13,45.91,-8.63))
		for i in 9:
			var x:=(i+.5)*1.13
			var y:=36.78+.108*x*x
			box(s*x,y,-11.61+x*.17,1.43,1.47,1.41,pearl if i%4 else HONEY,Finish.PORCELAIN,Vector3(0,0,i*16))
		wedge(Vector3(s*1.11,42.69,-11.47),Vector3(s*1.63,33.16,-11.77),Vector2(1.93,1.37),Vector2(1.46,1.17),pearl,Finish.PLUSH)
		wedge(Vector3(s*1.63,33.16,-11.77),Vector3(s*.77-1.09,27.24,-11.06),Vector2(1.54,1.37),Vector2(2.34,1.31),pearl,Finish.PLUSH)

func _tide_arms(skin:Color,hair:Color,shade:Color,pearl:Color,flame:Color,shell:Color) -> void:
	for s: int in [-1,1]:
		var shoulder:=Vector3(s*4.22,35.02,.72)
		var elbow:=Vector3(s*9.81,33.06,1.84)
		var wrist:=Vector3(-15.67,34.63,4.03) if s<0 else Vector3(13.37,34.91,5.83)
		joint(J.CORAL_PALM if s<0 else J.BODY,shoulder)
		wedge(shoulder,elbow,Vector2(4.51,3.87),Vector2(3.16,3.11),skin,Finish.PLUSH)
		wedge(elbow,wrist,Vector2(3.26,3.17),Vector2(2.61,2.54),skin,Finish.PLUSH)
		# The silk hangs below the outstretched forearm.
		along(elbow,wrist)
		var d:=elbow.distance_to(wrist)
		mask(0,.09,0,5.43,5.27,d,.94,hair,Finish.PLUSH)
		for k in [-1,1]:
			mask(0,0,k*d*.41,5.93,5.84,.96,1.27,GOLD,BR)
			mask(0,0,k*d*.26,5.62,5.63,.67,1.27,pearl,Finish.PORCELAIN)
		pop()
		var hem:=wrist+Vector3(-s*1.86,-9.61,-1.83)
		var p:=elbow.lerp(wrist,.41)
		wedge(p,hem,Vector2(5.39,5.31),Vector2(6.11,2.79),hair,Finish.PLUSH)
		wedge(p+Vector3(0,-1.61,2.31),hem+Vector3(0,.21,1.49),Vector2(3.07,1.94),Vector2(4.36,1.19),shade,Finish.PLUSH)
		wedge(hem+Vector3(0,.31,0),hem+Vector3(-s*.51,-1.31,-.33),Vector2(6.64,3.66),Vector2(5.11,3.14),GOLD,BR)
		mask(hem.x,hem.y-1.44,hem.z,3.06,2.21,2.97,.67,pearl,Finish.PORCELAIN)
	joint(J.CORAL_PALM,Vector3(-4.22,35.02,.72))
	slab(-17.41,35.17,4.54,5.29,1.64,3.94,.71,skin,Finish.PLUSH)
	for k in 4:
		var p:=Vector3(-18.64,35.21,3.37+k*.94)
		var end:=p+Vector3(-2.99+absf(1.-k)*.39,.91-.06*k,.44*k)
		wedge(p,end,Vector2(.97,1.17),Vector2(.73,.83),skin,Finish.PLUSH)
	wedge(Vector3(-16.57,35.27,5.92),Vector3(-18.16,36.83,7.61),Vector2(1.39,1.46),Vector2(1.07,1.11),skin,Finish.PLUSH)
	for i in 3:
		var p:=Vector3(-18.74-(i%2)*3.73,40.13+i*3.66,5.43-.47*i)
		var d:=3.46-i*.81
		joint(J.CORAL_PEARL,p)
		slab(p.x,p.y,p.z,d,d*.69,d,d*.23,flame,Finish.CRYSTAL)
		slab(p.x,p.y,p.z,d*.71,d,d*.71,d*.19,flame,Finish.CRYSTAL)
		box(p.x-.17*d,p.y+.17*d,p.z+.43*d,.41*d,.41*d,.39*d,pearl,LIT,Vector3(0,0,45))
	# Close the right hand around the staff. The fingers follow the shaft.
	push(Vector3(15.31,35.36,6.84),Vector3(-4,0,-6))
	joint(J.STAFF)
	mask(-.71,.06,-.81,3.91,3.91,3.14,.74,skin,Finish.PLUSH)
	for k in 3:
		box(.27,(k-1)*1.11,1.01,2.93,1.01,1.56,skin,Finish.PLUSH)
	box(-1.41,.31,1.21,1.09,2.13,1.16,skin,Finish.PLUSH,Vector3(0,0,-26))
	box(0,-4.71,0,1.71,31.89,1.69,GOLD,BR)
	for h in [-19.43,-4.06,4.26,9.67,11.94]:
		slab(0,h,0,3.16,1.27,3.11,.71,GOLD,BR)
		slab(0,h+.34,0,3.21,.41,3.17,.71,HONEY,BR)
	mask(0,-21.06,0,2.87,3.07,2.87,.71,shell,Finish.CRYSTAL)
	taper(0,11.86,0,Vector2(2.11,2.11),Vector2(4.17,4.17),4.11,GOLD,BR)
	slab(0,16.84,0,6.06,4.21,6.11,1.77,pearl,Finish.PORCELAIN)
	slab(0,16.84,0,4.16,6.13,4.27,1.11,pearl,Finish.PORCELAIN)
	mask(0,16.84,2.79,3.36,3.39,1.31,.81,flame,LIT)
	box(-.36,17.43,3.51,1.61,1.59,.71,pearl,CORE,Vector3(0,0,45))
	for s in [-1,1]:
		plume([Vector3(0,12.09,0),Vector3(s*4.46,13.44,0),Vector3(s*6.03,16.76,0),Vector3(s*5.43,20.73,0),Vector3(s*4.37,23.24,0)],
			[Vector2(2.31,2.67),Vector2(2.03,2.19),Vector2(1.87,1.93),Vector2(1.54,1.66),Vector2(.41,.63)],[GOLD,GOLD,GOLD,HONEY],BR)
		strip([Vector3(s*1.41,12.41,1.18),Vector3(s*4.41,13.68,1.13),Vector3(s*5.96,16.71,.98),
			Vector3(s*5.37,20.87,.74)],1.17,1.04,pearl,Finish.PORCELAIN,.71)
		box(s*5.71,19.26,0,2.61,2.56,2.73,GOLD,BR,Vector3(0,0,45))
	if rank>=2:
		wedge(Vector3(0,18.31,0),Vector3(0,24.46,0),Vector2(2.76,2.84),Vector2(.73,.81),flame,Finish.VITREOUS)
	tip(Vector3(0,16.84,3.96))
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
