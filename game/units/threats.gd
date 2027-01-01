extends "res://units/foe_rig.gd"
## Industrial invaders. Their moving subassemblies share one draw per archetype.

func make(kind: String) -> void:
	match kind:
		"dash": _wasp()
		"shell": _tread()
		"wisp": _drone()
		"bloom": _hive()
		"ward": _warden()
		"boss": _crab()
		"mite": _scout()

func _wheel(x: float, z: float) -> void:
	push(Vector3(x, 4.23, z), Vector3(0, signf(x) * 90, 0))
	joint(J.WHEEL)
	mask(0, 0, 0, 7.39, 7.39, 3.93, 1.84, TAR)
	for i in 10:
		var a := i * TAU / 10.0
		box(3.68 * sin(a), 3.68 * cos(a), 0, 2.17, 0.96, 4.21, GRAPHITE, FE, Vector3(0, 0, -i * 36))
	mask(0, 0, 2.16, 5.52, 5.52, 0.88, 1.13, IRON, FE)
	mask(0, 0, 2.64, 4.36, 4.36, 0.57, 1.14, RED)
	box(0, 0, 3.03, 2.78, 2.78, 0.73, TAR, FE, Vector3(0, 0, 45))
	box(0, 0, 3.46, 1.49, 1.49, 0.51, SCARLET)
	pop()

func _scout() -> void:
	joint(J.BODY)
	slab(0, 4.83, 0, 8.19, 3.15, 17.76, 1.31, TAR)
	mask(0, 7.42, 0.27, 10.21, 5.66, 16.96, 1.35, IRON, FE)
	slab(0, 9.87, 0, 10.43, 2.33, 15.63, 1.62, GRAPHITE, FE)
	slab(0, 11.2, 0.43, 6.42, 1.44, 12.35, 0.91, PLATE, FE)
	box(0, 11.98, 0.81, 2, 0.52, 9.65, GRAPHITE, FE)
	for s in [-1, 1]:
		box(s * 1.42, 12.34, 2.42, 1.19, .46, 4.91, SCARLET, 0, Vector3(0, -s * 31, 0))
		box(s * 1.42, 12.34, -1.47, 1.19, .46, 3.99, HONEY, BR, Vector3(0, -s * 31, 0))
	box(0, 7.41, 8.4, 7.34, 6.8, 1.73, TAR)
	mask(0, 7.61, 9.47, 5.72, 5.68, 1.48, 1.48, RED)
	mask(0, 7.63, 10.24, 4.02, 4.02, 0.79, 0.94, VERMILION, LIT)
	box(0, 7.62, 10.75, 2.2, 2.22, 0.51, COAL_FIRE, HOT)
	box(0, 4.37, 9.53, 4.76, 1.03, 1.42, GRAPHITE, FE)
	box(0, 7.61, -8.37, 7.31, 3.04, 1, TAR)
	for i in 3:
		box(0, 6.6 + i * 1.01, -8.99, 5.83, 0.42, 0.49, LAVA, LIT)
	for s in [-1, 1]:
		joint(J.BODY)
		box(s * 4.27, 10.51, 6.31, 2.73, 1.91, 6.19, PLATE, FE, Vector3(-14, 0, -s * 23))
		box(s * 4.07, 9.98, -4.52, 3.02, 1.83, 7.36, GRAPHITE, FE)
		box(s * 4.68, 7.96, -0.76, 2.09, 3.13, 7.78, MAHOGANY)
		for i in 4:
			box(s * 5.76, 8.26, -3.04 + i * 1.62, 0.53, 2.21, 0.94, LAVA, LIT)
		for a in [-1, 1]:
			joint(J.BODY)
			box(s * 5.33, 4.39, a * 5.7, 5.48, 2.86, 2.86, GRAPHITE, FE)
			_wheel(s * 6.36, a * 5.7)
		joint(J.SHAKE, Vector3(s * 3.4, 10.76, -4.36))
		box(s * 3.45, 12.01, -6.22, 2.11, 2.26, 5.62, RED, 0, Vector3(32, 0, 0))
		box(s * 3.45, 13.75, -9.19, 1.52, 1.36, 3.03, SCARLET, 0, Vector3(19, 0, 0))
		box(s * 3.45, 14.41, -10.41, 1.72, 1.48, 1.58, YELLOW, Finish.EYE, Vector3(19, 0, 0))

func _wasp() -> void:
	joint(J.BODY)
	# Armoured thorax and segmented, downturned abdomen.
	mask(0, 17.39, 0.56, 7.61, 7.57, 9.61, 1.54, GRAPHITE, FE)
	slab(0, 20.43, -0.2, 6.99, 2.19, 8.49, 1.03, AMBER, BR)
	box(0, 21.72, 0.19, 3.56, 0.78, 5.67, YELLOW)
	for i in 3:
		box(0, 22.11, -1.81 + i * 1.61, 3.63, .69, .73, TAR, FE)
	push(Vector3(0, 17.15, -3.46), Vector3(-39, 0, 0))
	joint(J.TAIL)
	for i in 5:
		var r: float = [5.07, 7.29, 7.06, 5.54, 3.32][i]
		mask(0, 0, -1.58 - 2.22 * i, r, r, 2.31, r * 0.22, IRON if i != 1 else BLACK_GOLD, FE)
		if i != 0:
			mask(0, 0, -0.89 - 2.22 * i, r + 0.19, r + 0.19, 0.77, r * 0.23, LAVA, LIT)
	box(0, 0, -12.49, 2.13, 2.13, 3.87, TAR, FE, Vector3(0, 0, 45))
	box(0, 0, -14.72, 1.05, 1.05, 2.65, IRON, FE)
	pop()
	joint(J.BODY)
	mask(0, 17.91, 5.44, 6.91, 6.38, 5.27, 1.29, TAR)
	box(0, 19.61, 7.36, 2.12, 3.34, 2.49, YELLOW)
	box(0, 16.96, 8.06, 2.74, 2.46, 2.28, GRAPHITE, FE)
	for s in [-1, 1]:
		joint(J.BODY)
		mask(s * 2.37, 18.72, 7.73, 3.34, 4.01, 2.02, 0.73, RED)
		box(s * 2.42, 18.87, 8.78, 1.65, 2.4, 0.74, VERMILION, HOT, Vector3(0, 0, -s * 27))
		box(s * 2.55, 19.22, 9.16, 0.7, 0.92, 0.27, COAL_FIRE, HOT)
		box(s * 1.44, 15.46, 8.25, 1.02, 2.61, 1.27, TAR, FE, Vector3(-15, 0, -s * 29))
		joint(J.PLUME, Vector3(s * 2.11, 20.11, 6.62))
		link(Vector3(s * 2.11, 20.11, 6.62), Vector3(s * 4.64, 22.94, 8.07), 0.74, 0.71, TAR)
		link(Vector3(s * 4.64, 22.94, 8.07), Vector3(s * 6.0, 22.1, 10.08), 0.68, 0.71, GRAPHITE, FE)
		box(s * 6.0, 22.1, 10.08, 1.73, 1.73, 1.69, RED)
		box(s * 6.0, 22.27, 10.89, 1.28, 1.19, .83, HONEY, LIT)
		joint(J.BODY)
		box(s * 3.98, 19.11, -0.58, 2.21, 3.89, 4.42, BLACK_GOLD, BR)
		for i in 3:
			var z := 4.75 - i * 3.17
			var p := Vector3(s * 3, 16.35, z)
			var bend := Vector3(s * (5.64 + i * 0.3), 13.86 - i * 0.76, z + 1.55)
			var toe := Vector3(s * (5.53 + i * 0.22), 11.33 - i * 0.68, z + 3.36)
			joint(J.HAND_L if (s < 0) != (i == 1) else J.HAND_R, p)
			link(p, bend, 1.17, 1.22, GRAPHITE, FE)
			link(bend, toe, 0.79, 0.82, TAR)
			box(bend.x, bend.y, bend.z, 1.56, 1.55, 1.51, AMBER, BR)
			box(toe.x, toe.y - 0.59, toe.z, 0.62, 1.65, 0.79, TAR)
		for i in 2:
			push(Vector3(s * 3.32, 19.96, 0.32 - i * 2.25), Vector3(0, s * (7 + i * 32), s * (33 - i * 34)))
			joint(J.FOREWING if i == 0 else J.HINDWING)
			var length := 12.62 - i * 3.59
			box(s * length * 0.5, 0, 1.57, length, 0.86, 0.91, AMBER, BR)
			box(s * length * 0.56, 0, 2.12, length * 0.86, 0.74, 0.61, IRON, FE)
			for k in 5:
				var w: float = [2.41, 3.9, 4.98, 4.29, 2.73][k]
				var u: float = s * length * (k + 1.42) * 0.168
				box(u, 0.03, 1.69 - w * 0.5, length * 0.173, 0.69, w, YELLOW, LIT)
				box(u, 0.04, 1.6 - w * 0.5, length * 0.137, 0.74, w * 0.71, LEMON, LIT)
			box(s * length, 0.03, 1.33, 1.17, 0.81, 2.02, BLACK_GOLD, BR)
			pop()

func _crab() -> void:
	joint(J.BODY)
	slab(0, 17.1, 0, 32.72, 14.91, 43.17, 5.64, TAR, FE)
	slab(0, 22.62, -0.68, 37.91, 14.74, 43.77, 4.27, GRAPHITE, FE)
	slab(0, 31.69, -1.06, 36.66, 10.61, 39.74, 3.89, IRON, FE)
	slab(0, 37.41, -1.96, 29.53, 6.61, 32.17, 4.01, GRAPHITE, FE)
	# The arched carapace has separate top and flank segments.
	for i in 4:
		var z := 11.93 - 8.99 * i
		var h: float = [38.56, 41.37, 40.67, 37.84][i]
		for s in [-1, 1]:
			box(s * 9.46, h - 1.36, z, 10.85, 5.73, 8.57, RED if i != 2 else SCARLET, 0, Vector3(0, 0, -s * 9))
			box(s * 11.75, h + 1.4, z + 0.35, 4.45, 1.65, 7.49, MAHOGANY, 0, Vector3(0, 0, -s * 13))
			box(s * 12.68, h + 1.67, z - 0.36, 3.2, 1.28, 6.12, SCARLET, 0, Vector3(0, 0, -s * 13))
			box(s * 15.77, h - 5.38, z, 6.63, 8.92, 8.69, RED if i != 0 else SCARLET, 0, Vector3(0, 0, s * 24))
			box(s * 18.59, h - 10.45, z, 4.81, 7.12, 8.61, RED if i != 3 else MAHOGANY)
			box(s * 18.64, h - 14.37, z, 5.17, 1.96, 8.79, BLACK_GOLD, BR)
			box(s * 13.13, h + 0.74, z + 2.94, 1.21, 1.46, 1.14, BLACK_GOLD, BR)
			box(s * 20.69, h - 10.61, z + 3.06, 1.19, 1.31, 1.17, GOLD, BR)
			box(s * 17.51, h - 2.22, z + 3.39, 1.61, 2.29, 1.49, GRAPHITE, FE, Vector3(0, 0, s * 23))
			box(s * 18.19, h - 2.32, z + 3.41, 1.21, 1.44, 1.07, COPPER, BR)
	# Furnace face, plated brow, warm intake slits.
	mask(0, 23.81, 20.4, 29.56, 20.86, 9.85, 4.25, GRAPHITE, FE)
	mask(0, 23.63, 24.34, 22.19, 15.97, 5.95, 3.13, IRON, FE)
	mask(0, 21.84, 27.51, 17.18, 11.2, 2.71, 1.88, MAHOGANY)
	box(0, 21.72, 28.52, 14.66, 8.62, 2.34, TAR)
	for i in 5:
		box((i - 2) * 2.75, 21.79, 29.71, 1.55, 7.55, 0.95, LAVA, LIT)
		box((i - 2) * 2.75, 21.51, 30.2, 0.89, 5.32, 0.49, COAL_FIRE, HOT)
	mask(0, 28.36, 25.81, 22.89, 4.45, 8.69, 1.08, RED)
	box(0, 30.57, 23.57, 11.37, 3.69, 11.19, GRAPHITE, FE, Vector3(17, 0, 0))
	box(0, 34.73, 18.84, 15.55, 4.03, 9.62, PLATE, FE, Vector3(9, 0, 0))
	for i in 4:
		box((i - 1.5) * 3.27, 36.71, 18.88, 2.14, 0.82, 8.31, GRAPHITE, FE, Vector3(9, 0, 0))
	for s in [-1, 1]:
		joint(J.BODY)
		cable([Vector3(s * 5.52, 31.01, 27.81), Vector3(s * 6.84, 33.61, 23.41),
			Vector3(s * 8.41, 36.21, 18.57), Vector3(s * 6.61, 38.1, 14.54)], 1.63, GRAPHITE)
		# Cant the lamps upwards so the brow will not eclipse them in play.
		push(Vector3(s * 9.83, 31.23, 29.17), Vector3(-21, s * 7, s * 16))
		mask(0, 0, -1.37, 9.46, 7.14, 5.78, 1.23, TAR, FE)
		mask(0, 0, 1.39, 7.97, 5.88, 1.28, 0.98, BLACK_GOLD, BR)
		mask(0, 0, 2.03, 6.92, 4.96, 0.94, 0.93, TAR)
		joint(J.EYE)
		mask(0, 0, 2.51, 5.92, 3.66, 0.77, 0.76, LAVA, LIT)
		box(-s * 0.57, 0, 3.04, 3.74, 2.14, 0.42, COAL_FIRE, HOT)
		joint(J.BODY)
		box(0, 3.36, -0.64, 10.76, 2.43, 6.65, RED)
		box(0, 2.37, 2.48, 10.91, 0.64, 1.32, MAHOGANY)
		_rivet(s * 3.78, 3.43, 2.71, 1.1, GOLD)
		pop()
		for a in [6.41, 9.41]:
			_rivet(s * a, 28.88, 30.23, 1.19)
		box(s * 9.28, 19.97, 26.93, 4.19, 8.62, 4.88, IRON, FE)
		box(s * 14.4, 24, 22.32, 4.17, 8.64, 6.67, PLATE, FE)
		_rivet(s * 14.4, 23.99, 25.89, 3.32, BLACK_GOLD)
		_crab_flank(s)
		_crab_pincer(s)
		for i in 4:
			_crab_leg(s, i)
	joint(J.BODY)
	for i in 3:
		_chimney(i)
	for s in [-1, 1]:
		# Twin steam lines bridge the separate spine and shell plates.
		cable([Vector3(s * 7.32, 39.21, 13.68), Vector3(s * 7.32, 42.16, 13.68),
			Vector3(s * 7.32, 45.19, 8.37), Vector3(s * 7.32, 45.19, -9.77),
			Vector3(s * 7.32, 41.0, -14.56), Vector3(s * 7.32, 38.2, -14.57)], 1.71, BLACK_GOLD, IRON)
		for z in [-6.01, -2.72, 2.72, 6.01]:
			box(s * 7.32, 45.19, z, 2.22, 2.21, 1.07, COPPER, BR)
		box(s * 9.33, 43.42, 0.47, 1.25, 2.02, 10.78, GRAPHITE, FE)
		cable([Vector3(s * 4.15, 46.21, -1.19), Vector3(s * 7.17, 46.21, -1.19),
			Vector3(s * 9.69, 44.72, -1.19), Vector3(s * 9.69, 43.11, -1.19)], 1.11, COPPER, PLATE)
	# The trailing furnace can also be seen from the direction of the entrance.
	mask(0, 26.08, -21.62, 29.12, 15.53, 6.05, 2.34, MAHOGANY)
	mask(0, 25.77, -23.97, 25.56, 13.6, 3.85, 2.42, GRAPHITE, FE)
	for i in 7:
		box((i - 3) * 3.04, 25.71, -26.1, 1.65, 8.91, 0.92, LAVA, LIT)
	for i in 3:
		box(0, 22.73 + i * 3.3, -26.63, 22.54, 0.92, 0.92, TAR, FE)

func _crab_flank(s: int) -> void:
	joint(J.BODY)
	push(Vector3(s * 19.26, 22.21, -1.17), Vector3(0, 90 * s, 0))
	box(0, -2.86, 0, 37.13, 9.78, 4.62, IRON, FE)
	box(-s * 10.71, 2.61, 1.08, 14.68, 8.89, 3.53, TAR)
	for k in 5:
		box(-s * 10.71 + (k - 2) * 2.44, 2.61, 2.93, 1.32, 6.29, 0.93, LAVA, LIT)
		box(-s * 10.71 + (k - 2) * 2.44, 2.61, 3.46, 0.66, 4.21, 0.42, COAL_FIRE, HOT)
	for k in 3:
		box(-s * 10.73, 7.47 + k * 2.47, 2.81 - k * 0.74, 12.9, 1.76, 1.72, PLATE, FE)
	box(s * 5.63, 7.04, 0.96, 15.09, 10.65, 3.25, RED)
	for angle in [0, 45, 90, 135]:
		box(s * 5.63, 7.15, 2.74, 2.04, 11.1, 0.44, SILVER, 0, Vector3(0, 0, angle))
	box(s * 5.63, 7.15, 2.93, 7.09, 7.09, 0.42, SILVER, 0, Vector3(0, 0, 45))
	box(s * 5.63, 7.15, 3.26, 4.01, 4.01, 0.54, MAHOGANY, 0, Vector3(0, 0, 45))
	box(s * 5.63, 0.81, 2.51, 18.97, 1.9, 1.71, GRAPHITE, FE)
	for k in 4:
		_rivet(s * 5.63 + (k - 1.5) * 5.03, 0.85, 3.43, 0.95)
	pop()

func _crab_pincer(s: int) -> void:
	joint(J.CLAW_L if s < 0 else J.CLAW_R, Vector3(s * 11.1, 16.33, 22.24))
	var root := Vector3(s * 11.1, 17.63, 21.24)
	var hinge := Vector3(s * 13.27, 13.66, 32.77)
	link(root, hinge, 6.46, 6.44, GRAPHITE, FE)
	link(root + Vector3.UP * 2.41, hinge + Vector3.UP * 2.41, 6.93, 3.61, RED)
	link(root + Vector3(s * 3.37, 0, 0), hinge + Vector3(s * 2.89, 0, 0), 1.42, 1.49, COPPER, BR)
	# Each segment has a pale cutting edge and a darker, stepped spine.
	for i in 9:
		var u := i / 8.0
		var x := s * (13.17 - 1.42 * u - 7.51 * u * u)
		var y := 13.13 - 7.52 * u + 1.14 * u * u
		var z := 34.12 + 2.21 * i
		var w := 5.88 - 3.56 * u
		var h := 6.31 - 3.75 * u
		box(x, y, z, w, h, 2.63, KNIFE if i < 5 else SILVER, FE)
		box(x - s * 0.36, y + h * 0.47, z + 0.19, w * 0.77, 0.95, 2.43, IVORY, FE)
		if i % 2 == 0 and i < 8:
			box(x - s * w * 0.54, y + 0.35, z + 0.21, 2.41, h * 0.69, 1.87, SILVER, FE)
			box(x - s * (w * 0.54 + 1.22), y + 0.25, z + 0.44, 1.07, h * 0.42, 1.21, IVORY, FE)
		if i < 5:
			box(x + s * w * 0.49, y, z, 0.91, h * 0.55, 1.73, PLATE, FE)
	box(hinge.x, hinge.y, hinge.z, 6.17, 5.94, 4.32, PLATE, FE)
	box(hinge.x + s * 3.06, hinge.y, hinge.z, 1.52, 3.14, 3.19, COPPER, BR, Vector3(45, 0, 0))

func _crab_leg(s: int, index: int) -> void:
	var z := 15.74 - index * 10.71
	var bend := (1.5 - index) * 4.32
	var hip := Vector3(s * 17.45, 13.76, z)
	var knee := Vector3(s * (28.7 - absf(index - 1.5)), 20.24, z + bend)
	var ankle := Vector3(s * (34.73 - absf(index - 1.5)), 8.03, z + bend * 1.72)
	var toe := Vector3(s * (36.0 - absf(index - 1.5)), 0.84, z + bend * 2.07)
	joint(J.LEFT if (s < 0) != (index % 2 == 1) else J.RIGHT, hip)
	link(hip, knee, 6.69, 6.37, GRAPHITE, FE)
	link(hip + Vector3.UP * 2.37, knee + Vector3.UP * 2.67, 5.58, 1.73, RED)
	link(knee, ankle, 6.81, 5.33, IRON, FE)
	link(ankle + Vector3.UP * 1.16, toe, 4.28, 3.49, GRAPHITE, FE)
	link(ankle.lerp(toe, 0.62), toe - Vector3.UP * 0.69, 3.45, 2.56, TAR, FE)
	for i in 3:
		var a := knee.lerp(ankle, i * 0.28 + 0.095) + Vector3(s * 2.23, 1.36, 0)
		var b := knee.lerp(ankle, i * 0.28 + 0.35) + Vector3(s * 2.37, 1.15, 0)
		link(a, b, 7.21 - i * 0.36, 3.1, RED if i != 1 else SCARLET)
		box(a.x + s * 1.63, a.y + 0.26, a.z, 0.96, 1.01, 1.09, BLACK_GOLD, BR)
	link(ankle + Vector3(s * 1.26, 1.37, 0), ankle.lerp(toe, 0.57) + Vector3(s * 0.72, 0, 0), 5.23, 3.73, MAHOGANY)
	for p: Vector3 in [knee, hip]:
		push(p)
		mask(0, 0, 0, 8.37, 7.93, 7.73, 1.65, GRAPHITE, FE)
		for dir in [-1, 1]:
			var exposed := p == knee
			mask(0, 0, dir * 3.93, 6.55, 6.55, 1.77, 1.41, COPPER if exposed else PLATE, BR)
			_rivet(0, 0, dir * 5.02, 3.36, GOLD if exposed else BLACK_GOLD)
			if exposed:
				box(0, 0, dir * 5.91, 2.34, 2.33, 0.79, HONEY, BR)
		pop()

func _chimney(index: int) -> void:
	push(Vector3(0, 39.0, 9.85 - index * 10.81))
	mask(0, 1.04, 0, 13.72, 5.35, 10.51, 1.42, TAR, FE)
	slab(0, 3.89, 0, 12.66, 2.03, 10.38, 1.36, PLATE, FE)
	for s in [-1, 1]:
		box(s * 5.1, 4.93, 0, 1.43, 0.95, 6.14, BLACK_GOLD, BR)
	var cap := 14.02 - index * 0.84
	slab(0, (cap + 3.43) * 0.5, 0, 7.17, cap - 4.74, 7.36, 1.55, IRON, FE)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		for s in [-1, 1]:
			box(s * 1.15, 8.54, 3.69, 1.41, 5.79, 0.88, LAVA, LIT)
		pop()
	slab(0, cap - 2.54, 0, 8.91, 1.97, 8.84, 1.29, BLACK_GOLD, BR)
	slab(0, cap - 1.05, 0, 7.19, 1.64, 7.2, 1.35, VERMILION, HOT)
	slab(0, cap, 0, 9.26, 1.21, 9.26, 1.72, GOLD, BR)
	slab(0, cap + 0.58, 0, 5.93, 0.47, 5.93, 1.31, LAVA, LIT)
	tip(Vector3(0, cap + 0.78, 0))
	pop()


func _tread() -> void:
	joint(J.BODY)
	slab(0, 5.77, 0, 15.11, 7.42, 21.89, 2.71, IRON, FE)
	slab(0, 8.82, -0.28, 19.6, 5.69, 18.86, 3.71, GRAPHITE, FE)
	for s: int in [-1, 1]:
		push(Vector3(s * 9.03, 4.01, 0), Vector3(0, s * 90, 0))
		joint(J.TRACK)
		mask(0, 0, 0, 22.16, 7.48, 5.43, 1.82, TAR)
		for k in 7:
			box((k - 3.0) * 2.77, -3.41, 0, 2.59, 1.13, 5.97, IRON, FE)
			box((k - 3.0) * 2.77, 3.44, 0, 2.59, 1.15, 5.97, GRAPHITE, FE)
		for k in 4:
			var x := (k - 1.5) * 5.03
			joint(J.WHEEL, Vector3(x, 0, 0))
			mask(x, 0, 2.72, 4.71, 4.71, 0.93, 1.05, PLATE, FE)
			box(x, 0, 3.32, 2.88, 2.88, 1.15, MAHOGANY)
			box(x, 0, 4.07, 1.56, 1.56, 0.52, AMBER, BR)
		joint(J.BODY)
		for a in [-1, 1]:
			box(a * 10.86, 0, 0, 1.55, 4.37, 5.96, GRAPHITE, FE)
		mask(0, 5.27, -0.64, 20.49, 3.07, 6.63, 0.74, RED)
		for i in 5:
			box(i * 3.91 - 7.82, 5.19, 2.84, 3.12, 2.27, 1.04, BLACK_GOLD, BR)
		pop()
	joint(J.BODY)
	mask(0, 11.5, -1.71, 16.01, 7.91, 15.52, 1.82, RED)
	slab(0, 15.26, -1.11, 14.54, 3.26, 16.88, 3.16, PLATE, FE)
	slab(0, 17.47, -2.1, 12.13, 1.45, 13.73, 2.57, GRAPHITE, FE)
	box(0, 18.33, -1.38, 4.95, 0.86, 5.02, AMBER, BR, Vector3(0, 45, 0))
	box(0, 18.81, -1.38, 2.55, 0.45, 2.56, IRON, FE, Vector3(0, 45, 0))
	box(0, 9.91, 8.67, 13.24, 5.91, 4.13, IRON, FE)
	box(0, 10.41, 10.79, 11.16, 2.84, 1.43, MAHOGANY)
	box(0, 10.42, 11.65, 8.46, 1.43, 0.43, VERMILION, HOT)
	for s in [-1, 1]:
		box(s * 4.65, 11.96, 11.18, 7.21, 1.88, 2.53, TAR, FE, Vector3(0, 0, s * 12))
		box(s * 6.41, 13.13, 9.04, 3.89, 5.46, 1.13, IRON, FE, Vector3(17, 0, 0))
		box(s * 6.41, 13.31, 9.71, 2.04, 2.33, 1.12, COAL_FIRE, LIT, Vector3(17, 0, 0))
	box(0, 6.01, 11.61, 15.77, 4.62, 2.32, GRAPHITE, FE)
	for i in 5:
		box((i - 2) * 2.98, 5.37, 13.03, 1.92, 6.63, 1.76, KNIFE, FE, Vector3(-24, 0, 0))
	for s: int in [-1, 1]:
		box(s * 6.33, 13.02, 6.12, 4.48, 6.84, 5.89, PLATE, FE, Vector3(17, 0, 0))
		box(s * 6.87, 13.4, -6.85, 4.71, 6.11, 6.04, IRON, FE)
		box(s * 6.93, 16.63, -6.85, 3.11, 1.84, 4.03, AMBER, BR)
		for k in 3:
			box(s * 9.11, 12.86, -4.03 + k * 2.41, 0.72, 3.71, 1.48, LAVA, LIT)

func _drone() -> void:
	joint(J.BODY)
	slab(0, 17.96, 0, 13.55, 7.12, 13.55, 3.45, GRAPHITE, FE)
	slab(0, 21.32, 0, 11.21, 3.54, 11.21, 2.44, BLUE)
	slab(0, 23.45, 0, 8.62, 1.57, 8.62, 2.08, IRON, FE)
	slab(0, 24.75, 0, 4.21, 1.68, 4.21, 0.84, CYAN, LIT)
	mask(0, 18.24, 6.52, 9.61, 5.74, 2.93, 1.16, TAR)
	box(0, 18.24, 8.06, 7.65, 1.74, 0.86, CYAN, LIT)
	box(0, 18.24, 8.58, 2.93, 2.93, 1.06, VERMILION, LIT, Vector3(0, 0, 45))
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 6.07, 18.98, 0, 4.97, 5.45, 8.13, MAHOGANY)
		box(s * 6.32, 20.26, -1, 5.01, 4.37, 7.32, RED)
		box(s * 6.21, 22.66, -.84, 3.44, .87, 5.19, MAHOGANY)
		for i in 3:
			box(s * 6.21, 23.19, -2.68 + i * 1.75, 3.21, .84, .97, COPPER, BR)
		box(s * 8.98, 18.11, 0, 2.05, 3.37, 4.62, GRAPHITE, FE)
		joint(J.SHAKE, Vector3(s * 8.01, 15.29, 0))
		slab(s * 8.35, 14.82, 0, 6.26, 5.53, 7.05, 1.08, IRON, FE)
		slab(s * 8.35, 11.86, 0, 6.42, 1.15, 6.72, 1.12, PLATE, FE)
		slab(s * 8.35, 10.28, 0, 4.43, 2.65, 4.96, 1.02, CYAN, LIT)
		slab(s * 8.35, 8.09, 0, 2.58, 2.37, 2.69, 0.61, BLUE, Finish.CRYSTAL)
	joint(J.RING, Vector3(0, 15.77, 0))
	push(Vector3(0, 15.77, 0), Vector3(90, 0, 0))
	ring(0, 0, 0, 12.53, 0.61, 0.67, CYAN, LIT, 12)
	for i in 3:
		push(Vector3.ZERO, Vector3(0, 0, i * 120))
		box(0, 12.46, 0, 7.48, 1.36, 4.75, BLUE)
		box(0, 12.88, 0, 5.46, 1.23, 2.59, CYAN, LIT)
		pop()
	pop()
	joint(J.COUNTER)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(0, 8.17, 4.87, 3.73, 1.41, 1.48, CYAN, LIT)
		pop()

func _hive() -> void:
	joint(J.BODY)
	slab(0, 5.01, 0, 16.42, 6.23, 23.74, 3.04, TAR)
	slab(0, 8.56, 0, 18.21, 3.61, 23.72, 3.11, RED)
	slab(0, 10.55, -0.42, 17.86, 2.06, 22.41, 2.91, GRAPHITE, FE)
	mask(0, 9.41, 9.92, 13.42, 8.59, 6.12, 2.15, IRON, FE)
	box(0, 9.27, 13.02, 8.56, 4.01, 1.41, MAHOGANY)
	for i in 3:
		box((i - 1) * 2.48, 9.52, 13.91, 1.71, 2.37, 0.62, PINK, HOT)
	for s: int in [-1, 1]:
		_wheel(s * 8.57, 6.56)
		_wheel(s * 8.57, -6.56)
		joint(J.BODY)
		box(s * 8.71, 11.71, -0.91, 4.96, 6.44, 16.24, VIOLET)
		box(s * 8.77, 14.51, -0.46, 3.51, 2.98, 13.08, GRAPHITE, FE)
		for k in 4:
			box(s * 11.11, 11.83, -5.46 + k * 3.22, 0.88, 3.26, 1.93, PINK, LIT)
		push(Vector3(s * 6.99, 16.14, -4.82), Vector3(-15, 0, -s * 13))
		joint(J.VENT)
		slab(0, 2.41, 0, 5.67, 6.18, 5.51, 1.31, IRON, FE)
		slab(0, 5.58, 0, 5.77, 1.28, 5.64, 1.25, PINK, LIT)
		slab(0, 6.98, 0, 4.21, 1.31, 4.88, 1.02, RED)
		box(0, 7.81, 0, 3.14, 1.07, 3.14, TAR, FE)
		box(0, 8.45, 0, 1.79, 1.14, 1.79, PINK, LIT)
		pop()
	joint(J.BODY)
	slab(0, 14.21, -0.88, 15.44, 4.41, 15.44, 3.21, IRON, FE)
	slab(0, 18.49, -0.88, 12.78, 5.49, 12.48, 2.64, VIOLET, Finish.CRYSTAL)
	slab(0, 21.48, -0.88, 10.82, 2.26, 10.78, 2.32, PINK, Finish.CRYSTAL)
	slab(0, 23.62, -0.88, 6.68, 2.31, 6.43, 1.37, PINK, LIT)
	joint(J.RING)
	for i in 5:
		push(Vector3.ZERO, Vector3(0, i * 72, 0))
		box(0, 18.72, 6.42, 2.75, 7.23, 2.61, GRAPHITE, FE, Vector3(-12, 0, 0))
		box(0, 22.27, 4.93, 2.51, 2.53, 3.82, IRON, FE, Vector3(-24, 0, 0))
		box(0, 22.91, 6.54, 1.51, 1.61, 1.48, HONEY, BR, Vector3(0, 0, 45))
		pop()

func _warden() -> void:
	for s: int in [-1, 1]:
		push(Vector3(s * 4.46, 9.24, 0))
		joint(J.LEFT if s < 0 else J.RIGHT)
		box(0, -1.01, 0, 4.65, 8.41, 5.13, GRAPHITE, FE)
		box(0, -3.38, 2.16, 5.34, 4.39, 3.42, RED)
		slab(0, -7.42, 1.09, 6.11, 3.53, 8.56, 1.47, IRON, FE)
		box(0, -6.48, 4.59, 4.51, 1.49, 1.17, PLATE, FE)
		pop()
	joint(J.BODY)
	slab(0, 10.53, 0, 13.02, 4.03, 9.43, 1.84, IRON, FE)
	slab(0, 15.51, -0.49, 15.45, 7.68, 11.98, 2.27, GRAPHITE, FE)
	slab(0, 19.16, -0.76, 17.81, 4.18, 12.53, 2.94, RED)
	box(0, 16.68, 6.07, 5.38, 5.38, 1.67, BLACK_GOLD, BR, Vector3(0, 0, 45))
	box(0, 16.68, 7.01, 3.28, 3.28, 0.91, LAVA, LIT, Vector3(0, 0, 45))
	mask(0, 23.23, 0, 10.51, 8.63, 9.86, 1.97, IRON, FE)
	box(0, 23.37, 5.17, 8.11, 1.92, 1.21, VERMILION, HOT)
	box(0, 25.49, 3.44, 11.21, 2.11, 5.81, RED)
	box(0, 28.17, 0.29, 2.47, 3.12, 9.76, AMBER, BR)
	for k in 4:
		box(0, 29.74 + .43 * k, 3.47 - k * 2.28, 2.23, 2.95, 1.83, SCARLET, 0, Vector3(-14, 0, 0))
	for s: int in [-1, 1]:
		joint(J.BODY)
		mask(s * 9.13, 19.07, -0.95, 7.54, 8.09, 10.49, 1.53, RED)
		box(s * 10.08, 21.71, -0.91, 5.04, 3.17, 8.52, SCARLET)
		_rivet(s * 9.21, 19.23, 4.42, 2.13, GOLD)
		joint(J.HAND_L if s < 0 else J.HAND_R, Vector3(s * 9.17, 18.73, 0.32))
		box(s * 9.18, 13.61, 1.32, 5.17, 8.93, 5.21, TAR, FE)
		mask(s * 9.69, 10.71, 4.52, 6.44, 6.69, 7.21, 1.29, GRAPHITE, FE)
		box(s * 9.61, 10.31, 8.55, 4.38, 3.61, 2.15, IRON, FE)
		mask(s * 10.46, 13.81, 8.31, 8.54, 14.11, 3.37, 2.06, BLACK_GOLD, BR)
		mask(s * 10.46, 13.81, 10.1, 7.17, 12.41, 1.66, 1.37, GRAPHITE, FE)
		box(s * 10.46, 13.96, 11.1, 4.09, 4.09, 0.87, YELLOW, LIT, Vector3(0, 0, 45))
		box(s * 10.46, 13.96, 11.68, 2.03, 2.03, 0.67, MAHOGANY, 0, Vector3(0, 0, 45))
		for k in [-1, 1]:
			box(s * 10.46, 13.96 + 4.12 * k, 11.23, 4.81, .79, .81, GOLD, BR)
