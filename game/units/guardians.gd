extends "res://units/tower_rig.gd"
## Heavy tools of the Foundry. Each assembly is authored once per upgrade.

func make(kind: String, level: int, branch: int) -> void:
	rank = clampi(level, 1, 4)
	path = branch if rank == 4 else 0
	match kind:
		"bolt":
			_bolt()
		"arc":
			_arc()
		"mortar":
			_mortar()
		"frost":
			_frost()
		"sun":
			_sun()
		"bloom":
			_bloom()

func _hazard(x: float, y: float, z: float, w: float, h: float, count: int, paint := YELLOW) -> void:
	box(x, y, z, w, h, 0.53, paint)
	var step := w / (count + 0.25)
	for i in count:
		var px := x + step * (i - (count - 1) * 0.5)
		box(px, y, z + 0.278, step * 0.391, h * 0.99, 0.115, BLACK, 0, Vector3(0, 0, -28))

func _cog_stamp(x: float, y: float, z: float, diameter: float, paint: Color) -> void:
	for angle in [0, 45, 90, 135]:
		box(x, y, z, diameter * 0.23, diameter, 0.19, paint, 0, Vector3(0, 0, angle))
	box(x, y, z + 0.05, diameter * 0.61, diameter * 0.61, 0.19, paint)
	box(x, y, z + 0.19, diameter * 0.35, diameter * 0.35, 0.22, MUSTARD)

func _indicator(x: float, y: float, z: float, color: Color) -> void:
	box(x, y, z, 4.92, 3.15, 1.35, BLACK, FE)
	box(x, y, z + 0.65, 3.96, 2.3, 0.58, RUBY)
	for i in 3:
		for j in 2:
			box(x + (i - 1) * 1.13, y + (j - 0.5) * 0.92, z + 1.02, 0.82, 0.63, 0.24, color, LIT)

func _antenna(x: float, y: float, z: float, h: float, light: Color) -> void:
	joint(J.MAST, Vector3(x, y, z))
	box(x, y, z, 2.46, 3.38, 2.46, GUN, FE)
	box(x, y + h * 0.5, z, 0.76, h, 0.76, COPPER, BR)
	for i in 3:
		box(x, y + 2.1 + i * 1.68, z, 1.02, 0.51, 1.02, TAR, FE)
	box(x, y + h, z, 1.87, 2.26, 1.87, RED)
	box(x, y + h, z, 2, 1.29, 2, light, LIT)
	joint(J.BODY)

# Brass-shrouded binocular rangefinder, mounted on the aiming carriage.
func _finder(at: Vector3, housing: Color) -> void:
	push(at)
	joint(J.SCOPE)
	mask(0, 0, 0, 6.47, 3.27, 4.76, .62, housing, BR)
	mask(0, 0, 2.48, 5.86, 2.87, .92, .52, BLACK, FE)
	for s in [-1, 1]:
		mask(1.31*s, 0, 2.94, 2.17, 2.06, .61, .38, COOL, Finish.VITREOUS)
		box(1.31*s-.33, .21, 3.28, .74, .97, .24, ICE, LIT)
		box(s*3.23, -.43, -.36, .71, 1.19, 2.27, GUN, FE)
	pop()
	joint(J.BODY)

func _landing_gear(paint: Color, dark: Color, reinforced := false) -> void:
	joint(J.BASE)
	slab(0, 7.3, 0, 14.65, 4.32, 14.65, 2.1, BLACK, FE)
	slab(0, 9.1, 0, 15.44, 1.28, 15.44, 2.25, dark)
	slab(0, 11.5, 0, 13.66, 4.15, 13.66, 2.52, GUN, FE)
	slab(0, 13.74, 0, 17.83, 1.38, 17.83, 3.3, EDGE, FE)
	slab(0, 14.76, 0, 18.57, 1.22, 18.57, 3.5, BLACK, FE)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 90 * i, 0))
		box(0, 7.46, 7.74, 7.33, 3.0, 1.43, SLATE, FE)
		_hazard(0, 7.45, 8.56, 6.25, 2.35, 2, paint)
		box(0, 11.64, 7.0, 6.9, 3.91, 1.48, BLACK, FE)
		for k in 3:
			box(0, 10.78 + k * 0.93, 7.91, 5.17, 0.57, 0.84, EDGE if k == 2 else SLATE, FE)
		pop()
		push(Vector3.ZERO, Vector3(0, 45 + 90 * i, 0))
		# The four landing pads stay aligned with the island grid during aiming.
		push(Vector3(0, 0, 14.12), Vector3(0, 45, 0))
		slab(0, 1.06, 0, 6.92, 2.23, 6.92, 1.2, GUN, FE)
		box(0, 2.42, 0, 4.59, 1.58, 4.59, BLACK, FE)
		for j in [-1, 1]:
			box(2.45 * j, 1, 0, 1.08, 2.07, 6.1, EDGE, FE)
			box(0, 1, 2.45 * j, 6.1, 2.07, 1.08, EDGE, FE)
		pop()
		box(0, 6.65, 11.6, 5.43, 9.66, 4.3, GUN, FE, Vector3(-34, 0, 0))
		box(0, 4.39, 14.1, 5.2, 3.03, 4.05, SLATE, FE)
		for s in [-1, 1]:
			box(s * 2.99, 6.52, 12.29, 1.68, 3.45, 3.45, BLACK, FE, Vector3(45, 0, 0))
			box(s * 3.85, 6.52, 12.29, 0.61, 1.98, 1.98, TITAN, FE)
			var start := Vector3(s * 1.35, 13.52, 7.73)
			var end := Vector3(s * 1.35, 8.25, 13.5)
			link(start, end, 1.39, 1.39, TITAN, FE)
			link(start.lerp(end, 0.02), start.lerp(end, 0.52), 1.72, 1.72, ORANGE_STEEL, BR)
			link(start.lerp(end, 0.54), start.lerp(end, 0.65), 1.91, 1.91, BLACK, FE)
		push(Vector3(0, 6.93, 14.34), Vector3(-31, 0, 0))
		box(0, 0, 0, 6.91, 6.98, 2.19, dark)
		box(0, 0.43, 0.68, 6.68, 5.91, 1.59, paint, Finish.ARMOUR)
		_hazard(0, -1.81, 1.53, 6.52, 2.63, 2, paint)
		for s in [-1, 1]:
			_rivet(s * 2.09, 2.15, 1.61)
		if reinforced:
			box(0, 1.01, 1.73, 3.64, 1.69, 0.76, BLACK, FE)
			box(0, 1.1, 2.1, 2.83, 0.71, 0.29, LEMON, LIT)
		pop()
		pop()
	joint(J.FEET)
	slab(0, 15.58, 0, 20, 1.66, 19, 4, GUN, FE)
	slab(0, 16.6, 0, 21, 1.12, 20, 4, dark)

func _mortar() -> void:
	var paint := YELLOW if path == 0 else VERMILION if path == 1 else BONE
	var shaded := MUSTARD if path == 0 else RUBY if path == 1 else SLATE
	_landing_gear(paint, shaded, rank >= 3)
	joint(J.BEARING)
	slab(0, 17.58, 0, 17.5, 1.52, 17.5, 3.9, SLATE, FE)
	slab(0, 18.19, 0, 17.86, 0.73, 17.86, 3.9, BLACK, FE)
	push(Vector3(0, 2.14, 0))
	joint(J.BODY)
	slab(0, 18.26, -0.25, 23.74, 3.94, 21.55, 3.23, BLACK, FE)
	slab(0, 20.11, -0.18, 24.16, 2.97, 21.94, 2.82, paint, Finish.ARMOUR)
	box(0, 18.69, 10.88, 20.45, 3.13, 1.81, shaded)
	_hazard(0, 18.81, 12, 18.76, 2.52, 5, paint)
	box(0, 20.54, 11.32, 19.55, 1.01, 1.33, GLOW)
	box(0, 26.46, -1.85, 20.42, 13.28, 17.78, BLACK, FE)
	box(0, 26.75, 6.88, 13.76, 14.71, 3.54, GUN, FE)
	box(0, 28.3, 8.83, 10.94, 15.38, 1.55, TAR)
	box(0, 32.68, -2.34, 18.79, 6.43, 17.24, shaded)
	slab(0, 35.62, -1.03, 20.65, 3.16, 18.82, 2.47, paint, Finish.ARMOUR)
	slab(0, 37.39, -1.87, 17.3, 1.32, 15.81, 2.11, GLOW if path == 0 else paint)
	box(0, 36.28, 8.55, 15.21, 2.51, 3.25, paint)
	box(0, 37.51, 8.32, 13.12, 0.43, 2.75, GLOW)
	mask(0, 38.79, 0.74, 10.1, 3.6, 9.76, 0.9, paint)
	box(0, 38.88, 5.88, 7.49, 2.76, 0.86, BLACK)
	for i in 3:
		box(0, 38.06 + i * 0.81, 6.37, 6.45, 0.43, 0.46, EDGE, FE)
	# Bleed-off slot. A polished loading cam slides under the rear hood.
	box(0, 38.08, -6.94, 8.49, .83, 5.76, BLACK, FE)
	for s in [-1, 1]:
		box(s * 3.96, 38.63, -6.94, .76, 1.02, 6.01, TITAN, FE)
		box(s * 6.81, 38.17, -6.73, 3.13, .73, 3.73, shaded, Finish.ARMOUR)
		box(s * 7.68, 36.88, -4.34, .72, 1.22, 7.04, TITAN, FE)
	joint(J.BREECH)
	box(0, 38.74, -5.35, 6.91, 1.07, 3.71, SLATE, FE)
	for s in [-1, 1]:
		box(s * 1.77, 39.28, -5.51, 1.27, .53, 2.92, GOLD, BR)
	if rank == 1:
		box(0, 40.64, .68, 7.43, .62, 6.04, GUN, FE)
		for j in 3:
			box(0, 41.02, -1.06 + j * 1.69, 6.43, .68, 1.03, paint, Finish.ARMOUR, Vector3(-11, 0, 0))
	for s in [-1, 1]:
		_mortar_side(s, paint, shaded)
	_antenna(-7.42, 36.16, -6.12, 7.66, SPARK)
	# Rear radiator and coolant line visible when a gun fires up the route.
	joint(J.BODY)
	mask(0, 26.97, -10.73, 17.51, 11.44, 3.21, 1.72, GUN, FE)
	box(0, 27.01, -12.36, 12.98, 8.11, 0.58, TAR)
	for i in 6:
		box(0, 23.59 + i * 1.33, -12.77, 11.66, 0.66, 1.03, EDGE if i == 5 else SLATE, FE)
	cable([Vector3(-8.5, 31, -11.2), Vector3(-9.4, 30.5, -13.1),
		Vector3(-9.4, 24.2, -13.1), Vector3(-7.4, 22.1, -11.2)], 1.24, COPPER)
	# The shutters sit over a recessed, hot exhaust. The exhaust stays
	# behind the sliding loader through the entire stroke.
	if rank < 3:
		_finder(Vector3(0, 39.63, 8.46), paint)
	box(0, 27.01, -12.48, 10.23, 7.91, .32, ORANGE, LIT)
	for side in [-1, 1]:
		box(side*6.27, 27.04, -12.86, 1.19, 9.22, 1.37, shaded, BR)
		box(0, 27.04+side*4.66, -12.86, 13.43, 1.12, 1.37, paint, Finish.ARMOUR)
		_rivet(side*6.23, 27.04+side*4.51, -13.74, 1.04, TITAN)
	_barrel(31.75, false, paint)
	_barrel(23.18, true, paint)
	if rank >= 2:
		_siege_package(paint, shaded)
	pop()

func _mortar_side(s: int, paint: Color, shaded: Color) -> void:
	joint(J.BODY)
	box(s * 8.1, 27.9, 8.22, 4.62, 13.97, 3.12, paint)
	box(s * 8.45, 26.54, 9.83, 4.11, 9.92, 1.08, shaded)
	box(s * 8.53, 27.78, 10.36, 3.91, 6.21, 0.53, paint)
	_rivet(s * 8.55, 29.3, 10.75, 1.12)
	_rivet(s * 8.56, 22.12, 10.52, 1.46)
	push(Vector3(s * 10.27, 27.31, -0.55), Vector3(0, s * 90, 0))
	mask(0, 0, 0, 18.22, 14.76, 3.18, 2.25, SLATE, FE)
	mask(0, 0, 1.41, 16.59, 12.7, 2.46, 1.98, shaded)
	mask(-s * 0.81, 1.27, 2.89, 13.45, 10.23, 1.31, 1.25, paint, Finish.ARMOUR)
	_cog_stamp(-s * 0.81, 1.37, 3.61, 6.0, WHITE)
	box(-s * .81, -2.96, 3.64, 7.48, .61, .37, shaded)
	for k in 3:
		box(s * (1.91 + k * .81), -2.93, 3.88, .46, .78, .21, BLACK, FE, Vector3(0, 0, -21))
	for a in [-1, 1]:
		for b in [-1, 1]:
			_rivet(-s * 0.81 + a * 5.13, 1.23 + b * 3.49, 3.74, 0.83)
	_indicator(-s * 6.32, -6.82, 1.82, SPARK)
	box(0, 7.57, 0, 12.43, 2.67, 2.1, BLACK, FE)
	for i in 4:
		box(i * 2.99 - 4.4, 7.56, 1.16, 1.78, 1.5, 0.88, EDGE, FE)
	# The ammunition belt runs from the drum to the receiver.
	joint(J.RETURN)
	box(s * 7.38, -1.23, 2.02, 4.36, 6.59, 4.65, BLACK, FE)
	box(s * 8.78, -.27, 3.39, 4.26, 4.89, 4.94, SLATE, FE)
	box(s * 8.78, 1.42, 3.51, 4.48, 1.22, 5.02, paint, Finish.ARMOUR)
	_rivet(s * 8.81, -.52, 6.07, 1.22, BLACK)
	box(s * 1.02, -7.39, 2.51, 4.76, 3.54, 6.61, GUN, FE)
	box(s * .71, -7.49, 5.57, 2.91, 2.63, 1.74, paint, Finish.ARMOUR)
	joint(J.CARTRIDGE, Vector3(s * 3.7, -1.72, 2.62))
	for i in 8:
		var a := deg_to_rad(15.0 * i + 5.0)
		var x := s * (3.7 + cos(a) * 5.8)
		var y := -1.72 - sin(a) * 7.42
		var z := 2.62
		push(Vector3(x, y, z), Vector3(0, 0, -s * rad_to_deg(a)))
		box(0, 0, 0, 2.12, 1.8, 3.87, GUN, FE)
		box(0, 0, 1.08, 1.56, 1.22, 3.94, GOLD, BR)
		box(0, 0, 2.39, 1.68, 1.34, .58, COPPER, BR)
		box(0, 0, 3.07, 1.19, 1.01, .54, HONEY, BR)
		box(0, 0, 3.34, .66, .59, .32, MUSTARD, FE)
		pop()
	pop()

func _barrel(y: float, low: bool, paint: Color) -> void:
	push(Vector3(0, y, 7.4), Vector3(-12, 0, 0))
	joint(J.SECOND if low else J.CANNON)
	mask(0, 0, 2.76, 9.85, 7.02, 7.51, 1.08, SLATE, FE)
	mask(0, 0, 5.43, 9.51, 6.83, 1.25, 1.19, paint)
	mask(0, 0, 6.57, 9.17, 6.66, 1.73, 1.21, BLACK, FE)
	mask(0, 0, 11.65, 7.31, 5.81, 10.57, 0.82, GUN, FE)
	box(0, 2.88, 11.81, 5.63, 0.57, 8.9, SLATE, FE)
	for s in [-1, 1]:
		box(s * 3.56, 0.72, 11.21, 0.63, 1.56, 7.18, SLATE, FE)
		# Slide rails stay attached to the two independently recoiling blocks.
		box(s*4.11, -.74, 11.71, 1.41, 2.17, 7.71, BLACK, FE)
		for j in range(1+mini(3, rank)):
			box(s*4.71, -.74, 8.61+j*1.81, 1.11, 2.61, 1.21, paint, Finish.ARMOUR, Vector3(14,0,0))
			box(s*5.41, -.74, 8.61+j*1.81, .47, 1.34, .74, EDGE, FE)
	mask(0, 0, 15.92, 8.31, 6.53, 2.13, 1.0, TAR, FE)
	mask(0, 0, 17.37, 8.79, 6.61, 1.21, 0.84, EDGE, FE)
	mask(0, 0, 18.61, 8.56, 6.33, 2.76, 0.85, BLACK, FE)
	box(0, 0, 19.68, 8.67, 6.18, 1.13, Color("0c0b14"))
	for s in [-1, 1]:
		# Square muzzle baffles surround the two warm recessed bores.
		box(s * 1.93, 0, 20.29, 2.66, 3.98, .13, Color("331421"))
		box(s * 1.93, 0, 20.41, 1.84, 2.77, .23, Color("100b19"))
		box(s * 1.93, 0, 20.53, 1.21, 2.26, .21, SPARK if path == 1 else Color("cd390e"), Finish.CRYSTAL)
		box(s * 1.93, 0, 20.74, .54, 1.56, .24, GLOW if path != 1 else LEMON, LIT)
		for j in [-1, 1]:
			box(s * 1.93, j * 1.97, 20.83, 2.81, .46, 1.23, GUN, FE)
		box(0, s * 2.72, 20.29, 8.83, 1.04, 3.37, SLATE, FE)
		box(s * 3.9, 0, 20.29, 1.06, 4.49, 3.37, SLATE, FE)
		box(s * 3.9, 0, 21.9, 1.24, 4.58, 1.18, YELLOW if path == 0 else ORANGE_STEEL, BR)
		for j in [-1, 1]:
			box(s * 3.9, j * .87, 22.53, 1.29, .73, .27, BLACK, FE, Vector3(0, 0, -s * 23))
		box(0, s * 2.78, 21.9, 8.86, 0.93, 0.53, EDGE, FE)
		_rivet(s * 3.74, 2.66, 22.17, 0.49, BLACK)
		_rivet(s * 3.74, -2.66, 22.17, .49, BLACK)
		box(s * 2.71, 3.48, 18.19, 1.18, .41, 3.49, TAR, FE)
		box(s * 2.71, 3.72, 17.88, .78, .26, 1.83, paint, Finish.ARMOUR)
		if rank == 1:
			box(s * 3.88, -.49, 10.71, .68, .69, 7.23, COPPER, BR)
			for j in 3:
				box(s * 3.91, .94, 8.46 + j * 2.11, .91, 2.01, .67, TITAN, FE, Vector3(21, 0, 0))
	box(0, 0, 21.08, 0.87, 4.66, 2.6, SLATE, FE)
	box(0, 0, 22.3, 0.93, 6.54, 0.45, EDGE, FE)
	if rank >= 2:
		box(0, 3.18, 11.58, 6.57, 0.99, 8.86, paint)
		# Vented recoil jacket. The whole slide follows its own firing cycle.
		for s: int in [-1, 1]:
			box(s * 4.07, 0, 10.47, 1.84, 6.26, 6.63, paint, Finish.ARMOUR)
			box(s * 5.01, 0.16, 10.41, 0.74, 4.73, 5.47, BLACK, FE)
			for j in 3:
				box(s * 5.39, 0.07, 8.83 + j * 1.59, 0.53, 3.61, 0.73,
					ORANGE if path == 1 else EDGE, FE, Vector3(-11, 0, 0))
		for i in 3:
			box(0, 3.73, 9.04 + i * 2.37, 4.33, 0.37, 1.11, BLACK if path == 0 else ORANGE, FE)
	if rank >= 3:
		mask(0, 0, 13.05, 8.66, 6.71, 1.66, 1.05, YELLOW if path == 0 else ORANGE_STEEL, BR)
		for s in [-1, 1]:
			box(s * 4.91, 0, 17.78, 1.47, 4.79, 4.02, paint)
			box(s * 5.71, 0, 17.78, 0.41, 2.63, 2.27, TAR)
			if path == 1:
				for k in 3:
					box(s * 5.99, 0.14, 16.79 + k * 1.03, 0.24, 1.96, 0.61, SPARK, CORE)
			elif path == 2:
				box(s * 5.83, 0, 19.11, 1.96, 6.98, 5.29, BLACK, FE)
				box(s * 6.84, 0, 19.26, 0.89, 6.15, 5.92, paint)
				for k in 2:
					box(s * 7.41, 0, 18.06 + k * 2.15, 0.41, 4.54, 1.18, ORANGE, LIT)
	tip(Vector3(0, 0, 22.91))
	pop()

func _siege_package(paint: Color, shaded: Color) -> void:
	joint(J.BODY)
	# Auxiliary rangefinder above the main breech.
	mask(0, 41.85, 0, 9.97, 4.86, 7.8, 1.01, GUN, FE)
	mask(0, 43.73, 0, 11.36, 2.17, 8.42, .88, paint, Finish.ARMOUR)
	box(0, 44.88, .02, 7.71, .43, 5.68, shaded, Finish.ARMOUR)
	for i in 3:
		box(0, 45.11, -1.77 + i * 1.78, 6.44, .43, 1.14, paint, Finish.ARMOUR)
	mask(0, 41.56, 4.18, 7.75, 2.68, 1.22, 0.55, BLACK)
	box(0, 41.56, 4.82, 6.54, 1.15, 0.32, SPARK if path != 2 else ORANGE, LIT)
	for s in [-1, 1]:
		_rivet(s * 4.12, 43.71, 4.24, 0.69)
		box(s * 6.98, 38.98, 2.39, 3.29, 3.39, 7.56, shaded)
		box(s * 7.21, 39.73, 2.39, 3.64, 2.32, 6.53, paint)
		box(s * 7.21, 39.5, 6.08, 2.06, 1.16, 0.88, LEMON, LIT)
	for s: int in [-1, 1]:
		# Folding blast shields flank the two muzzle brakes. Keep the cog exposed.
		push(Vector3(s * 9.94, 29.74, 8.47), Vector3(-11, s * 14, -s * 12))
		joint(J.BULWARK)
		mask(s * 1.47, 0, 0.61, 6.93, 16.11, 5.47, 1.91, BLACK, FE)
		mask(s * 1.61, 0, 2.89, 7.11, 15.13, 3.81, 1.69, shaded)
		mask(s * 1.76, 0.41, 4.31, 6.64, 13.39, 2.07, 1.34, paint, Finish.ARMOUR)
		_hazard(s * 1.74, -1.19, 5.41, 5.37, 3.63, 2, paint)
		box(s * 1.81, 3.31, 5.39, 4.31, 2.57, 0.61, BLACK, FE)
		box(s * 1.81, 3.41, 5.77, 3.36, 1.37, 0.46, LEMON, LIT)
		for j in [-1, 1]:
			_rivet(s * 1.71 + j * 1.94, -4.33, 5.46, 0.74)
			box(s * 4.89, j * 4.07, 1.04, 1.39, 2.93, 4.76, GUN, FE)
		pop()
	if rank < 3:
		return
	for s in [-1, 1]:
		push(Vector3(s * 9.04, 34.24, -7.15), Vector3(-13, 0, -s * 19))
		joint(J.PLUNGER)
		var h := 13.46 if path == 0 else 16.53
		slab(0, h * 0.48, 0, 5.02, h, 5.16, 0.82, BLACK, FE)
		slab(0, 5.67, 0, 7.31, 8.73, 7.29, 1.29, paint)
		_hazard(0, 7.17, 3.71, 4.57, 3.43, 2, paint)
		slab(0, h - 0.67, 0, 5.72, 1.88, 5.63, 1.04, SLATE, FE)
		box(0, h + 0.29, 0, 3.55, 0.43, 3.52, ORANGE if path != 2 else TAR, LIT if path != 2 else 0)
		if path == 1:
			for k in 3:
				slab(0, h - 2.8 - k * 1.53, 0, 5.38, 0.9, 5.41, 0.9, ORANGE, LIT)
			for a in [-1, 1]:
				box(a * 1.63, h + 1.78, 0, 1.13, 4.73, 2.99, ORANGE_STEEL, BR)
			box(0, h + 1.36, 0, 1.87, 3.76, 2.54, FIRE, CORE)
		pop()
		if path == 2:
			joint(J.SHUTTER, Vector3(s * 12, 26, 0))
			push(Vector3(s * 13.48, 30.7, 1.86), Vector3(0, s * 90, 0))
			mask(0, 0, 0, 15.94, 16.68, 3.5, 2.76, SLATE, FE)
			mask(0, 0, 1.72, 14.22, 15.34, 1.94, 2.25, BONE)
			_hazard(0, -3.12, 2.77, 12.61, 2.88, 4)
			_cog_stamp(0, 2.21, 2.83, 6.43, GUN)
			pop()
	if path != 0:
		joint(J.BODY)
		box(0, 45.11, 0, 7.63, 1.62, 5.33, BLACK, FE)
		if path == 1:
			for i in 3:
				box((i - 1) * 1.99, 46.9, 0, 1.07, 3.73, 3.63, FIRE, LIT)
		else:
			box(0, 47.73, 0, 5.27, 4.42, 5.17, SLATE, FE)
			box(0, 49.7, 0, 11.25, 3.48, 5.21, BONE)
			_hazard(0, 49.71, 2.85, 10.08, 2.43, 4)


func _arc() -> void:
	var paint := BLUE if path == 0 else VERDIGRIS if path == 1 else VIOLET
	var armor := WHITE if path != 2 else GOLD
	var energy := COOL if path == 0 else Color("43ffcb") if path == 1 else Color("de73ff")
	joint(J.BASE)
	slab(0, 1.15, 0, 28.1, 2.41, 26.82, 4.5, NAVY, FE)
	slab(0, 3.96, 0, 25.87, 5.08, 24.6, 4.2, paint, Finish.ARMOUR)
	slab(0, 6.41, 0, 25.16, 2.27, 23.76, 3.92, armor, Finish.ARMOUR)
	slab(0, 10.22, 0, 19.93, 9.14, 18.67, 3.73, NAVY)
	slab(0, 11.14, 0, 20.46, 8.81, 18.96, 3.62, paint)
	slab(0, 15.92, 0, 21.39, 2.91, 19.96, 3.48, armor, Finish.ARMOUR)
	# A replaceable capacitor and two insulated returns on the rear wall.
	slab(0, 3.68, -14.86, 10.83, 2.34, 7.81, 1.66, NAVY, FE)
	slab(0, 4.97, -14.76, 9.17, 1.07, 7.31, 1.43, armor, Finish.ARMOUR)
	slab(0, 8.82, -14.91, 6.68, 7.57, 5.91, 1.36, energy, Finish.DISTILLATE)
	slab(0, 12.96, -14.91, 8.91, 1.76, 7.43, 1.36, COPPER, BR)
	motif(["...xx","..xx.",".xxx.","xxxx.","..xx.",".xx..",".x..."],Vector3(0,8.82,-17.98),.81,.52,ICE,LIT)
	for side in [-1, 1]:
		cable([Vector3(side*4., 8., -14.72), Vector3(side*5.66, 9.41, -14.72),
			Vector3(side*5.66, 14.92, -14.72), Vector3(side*5.66, 15.02, -9.56)], 1.24, COPPER)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, 90 * i, 0))
		box(0, 4.34, 12.35, 10.43, 5.43, 1.76, NAVY, FE)
		box(0, 4.32, 13.07, 9.77, 4.62, 0.81, BLACK)
		box(0, 10.74, 9.82, 8.05, 9.53, 2.32, armor)
		box(0, 11.45, 11.25, 5.91, 7.81, 1.59, NAVY)
		box(0, 11.38, 12.13, 4.92, 6.62, 0.56, BLUE)
		for j in 5:
			box((j - 2) * 1.66, 4.11, 13.58, .91, 3.51, .49, energy, Finish.DISTILLATE)
		for j in 3:
			box((j - 1) * 1.43, 11.39, 12.44, .8, 5.44, .52, energy, Finish.VITREOUS)
		for s in [-1, 1]:
			var x: float = s * 8.77
			box(x, 4.41, 11.46, 5.79, 7.43, 4.18, paint)
			box(x, 5.02, 12.69, 3.21, 7.18, 3.55, armor, Finish.ARMOUR)
			box(x, 1.24, 13.97, 4.21, 2.32, 2.17, paint)
			box(x, 4.01, 14.57, 2.36, 2.54, .53, paint)
			for j in 2: box(x, 3.59 + j * 1.01, 14.92, 1.94, .52, .47, TITAN, FE)
			_rivet(x, 6.86, 14.62, 0.88, COPPER)
			box(s * 5.83, 14.43, 9.58, 3.08, 3.41, 2.58, armor)
			_rivet(s * 5.83, 14.75, 11.2, 0.87, COPPER)
			cable([Vector3(s * 4.2, 12.74, 10.36), Vector3(s * 6.04, 12.74, 12.06),
				Vector3(s * 6.04, 7.62, 12.06), Vector3(s * 8.52, 7.62, 11.18)], 1.04, COPPER, GUN)
			box(s * 6.04, 10.17, 12.09, 1.34, 0.57, 1.34, ORANGE_STEEL, BR)
		pop()
	# Segmented high-voltage column.
	joint(J.FEET)
	slab(0, 17.75, 0, 17.36, 1.63, 14.72, 3.12, paint)
	slab(0, 20.41, -1, 9.38, 6.11, 8.96, 2.11, NAVY, FE)
	slab(0, 22.78, -1, 9.97, 1.71, 9.44, 1.54, armor)
	for s in [-1, 1]:
		box(s * 3.6, 20.22, 2.39, 1.56, 4.53, 1.58, MIST, FE)
	box(0, 20.33, 3.65, 2.65, 3.96, 0.82, energy, LIT)
	box(0, 24.04, -1, 5.91, 2.73, 5.42, GUN, FE)
	slab(0, 24.96, -1, 7.65, 0.79, 7.23, 1.08, paint)
	slab(0, 25.62, -1, 5.14, 0.71, 4.87, 0.93, energy, LIT)
	var height := 31.79 + (1.42 if rank >= 3 else 0.0)
	joint(J.JEWEL, Vector3(0, height, -1))
	slab(0, height, -1, 8.81, 4.35, 8.81, 1.87, paint, Finish.VITREOUS)
	for s in [-1, 1]:
		slab(0, height + s * 2.63, -1, 7.17, 1.35, 7.17, 1.43, paint, Finish.VITREOUS)
		slab(0, height + s * 3.73, -1, 4.86, 0.89, 4.86, 0.87, energy, Finish.CRYSTAL)
	for i in 4:
		push(Vector3(0, height, -1), Vector3(0, i * 90, 0))
		mask(0, 0, 4.37, 4.81, 4.83, .59, 1.13, NAVY, FE)
		mask(0, 0, 4.59, 4.23, 4.05, .51, .67, energy, Finish.VITREOUS)
		box(0, 0, 4.92, 1.89, 1.87, .43, ICE if path != 2 else Color("ffe0ff"), CORE, Vector3(0, 0, 45))
		# Each corner capacitor ends in two bent brass electrodes.
		box(2.99, 0, 2.99, 1.69, 3.61, 1.69, paint, LIT, Vector3(0, 45, 0))
		for s in [-1, 1]:
			link(Vector3(2.89, 1.43 * s, 2.89), Vector3(4.09, 3.61 * s, 4.09), 1.24, 1.37, armor, BR)
			box(4.1, 3.66 * s, 4.1, 1.44, 1.46, 1.44, energy, Finish.VITREOUS, Vector3(0, 45, 0))
		pop()
	tip(Vector3(0, height, -1))
	if rank >= 2:
		joint(J.ORBIT, Vector3(0, height, -1))
		for i in 4:
			push(Vector3(0, height, -1), Vector3(0, 90 * i, 0))
			box(0, 0, 5.76, 4.31, 1.25, 1.83, armor, BR)
			box(0, 0, 6.71, 2.05, 1.93, 0.77, energy, LIT)
			pop()
		for s: int in [-1, 1]:
			_voltage_stack(s, armor, paint, energy)
	joint(J.FLOAT, Vector3(0, height + 8, -4))
	push(Vector3(0, height + 0.97, -3.07), Vector3(-12, 0, 0))
	slab(0, 5.41, 0, 5.41, 1.26, 5.48, 0.83, energy, LIT)
	slab(0, 6.79, 0, 7.19, 1.33, 6.95, 1.16, NAVY, FE)
	slab(0, 8.04, 0, 8.94, 1.39, 7.83, 1.27, armor)
	box(0, 12.1, 0, 5.54, 7.31, 5.27, paint)
	box(0, 12.25, 2.77, 2.68, 6.35, .87, energy, Finish.VITREOUS)
	box(0, 12.01, -2.69, 3.83, 6.13, .91, NAVY)
	for k in 3:
		box(0, 10.2 + k * 2, 3.21, 2.75, 0.41, 0.18, NAVY)
		box(0, 10.06 + k * 1.97, -3.26, 3.17, 1.04, .58, COPPER, BR)
	for s in [-1, 1]:
		box(s * 2.93, 12.01, 0.06, 1.91, 6.78, 5.58, armor, Finish.ARMOUR)
		_rivet(s * 2.94, 11.36, 3, 0.66, GOLD)
		box(s * 2.31, 16.26, 0, 1.96, 2.83, 4.06, armor)
		box(s * 3.74, 12.43, .17, .94, 4.46, 2.97, NAVY, FE)
		box(s * 4.24, 12.43, .17, .53, 3.33, 1.59, GOLD, BR)
	box(0, 17.19, 0, 4.38, 2.21, 3.95, armor)
	box(0, 18.57, 0, 2.52, 1.26, 2.88, armor)
	box(0, 16.71, 2.08, 3.18, 1.04, .83, paint)
	box(0, 16.77, 2.53, 1.94, .47, .29, energy, LIT)
	if rank >= 3:
		box(0, 19.41, 0, 2.91, 2.33, 2.95, paint)
		box(0, 21.21, 0, 1.73, 3.11, 1.84, energy, LIT)
	for s in [-1, 1]:
		joint(J.CONTACTOR, Vector3(s * 2.61, 9.11, 0))
		box(s * 2.61, 8.47, 1.32, 1.89, 2.31, 3.18, NAVY)
		box(s * 2.61, 6.56, 1.31, 1.21, 3.67, 1.31, GOLD, BR)
		box(s * 2.61, 5.16, 1.31, 1.41, 1.63, 1.54, energy, LIT)
	pop()
	for s in [-1, 1]:
		_arc_prong(s, armor, paint, energy)
		joint(J.DISCHARGE)
		var last := Vector3(s * 3.17, height, -1.0)
		for k in 5:
			var next := Vector3(s * (4.63 + k * 1.39), height + (1.26 if k % 2 == 0 else -0.78), -0.15)
			link(last, next, 0.46, 0.41, energy, CORE)
			last = next
	if path == 1:
		# Lattice form casts its net with an additional pair of prongs.
		push(Vector3(0, -3.1, 0), Vector3(0, 90, 0))
		for s in [-1, 1]:
			_arc_prong(s, paint, NAVY, energy)
		pop()
		joint(J.COUNTER, Vector3(0, height, 0))
		push(Vector3(0, height, 0), Vector3(90, 0, 0))
		ring(0, 0, 0, 14.63, 0.54, 0.72, energy, LIT, 12)
		pop()
	elif path == 2:
		joint(J.WHEEL, Vector3(0, height, -7.65))
		ring(0, height, -7.65, 13.28, 1.59, 2.74, GOLD, BR, 12)
		for i in 6:
			push(Vector3(0, height, -7.65), Vector3(0, 0, i * 60))
			box(0, 12.43, 0, 3.39, 4.87, 3.91, paint)
			box(0, 12.43, 2, 2.19, 3.59, 0.67, energy, LIT)
			pop()

func _voltage_stack(s: int, armor: Color, paint: Color, energy: Color) -> void:
	# Side-mounted capacitors deploy outwards before a discharge.
	push(Vector3(7.31 * s, 16.97, -4.17), Vector3(-9, 0, -s * 33))
	joint(J.COLLECTOR)
	box(0, 6.16, 0, 3.61, 13.83, 3.71, NAVY)
	slab(0, 3.31, 0, 5.11, 5.61, 5.26, 1.09, paint)
	for i in 4:
		slab(0, 6.41 + i * 1.49, 0, 4.63, 1.06, 4.47, 1.11, COPPER, BR)
	slab(0, 12.21, 0, 5.87, 2.39, 5.87, 1.43, armor)
	slab(0, 15.71, 0, 4.13, 4.91, 4.36, 0.97, energy, Finish.CRYSTAL)
	for k in 3:
		slab(0, 14.11 + k * 1.81, 0, 5.33, 0.89, 5.41, 1.11, paint)
	slab(0, 18.83, 0, 6.31, 2.44, 5.97, 1.41, armor)
	slab(0, 20.77, 0, 4.39, 1.63, 4.31, 1.17, NAVY)
	slab(0, 22.01, 0, 2.83, 1.61, 2.81, 0.61, energy, LIT)
	_rivet(0, 18.79, 3.06, 0.93, GOLD)
	pop()

func _arc_prong(s: int, armor: Color, paint: Color, energy: Color) -> void:
	joint(J.CLAW, Vector3(s * 7.5, 16.57, 0))
	push(Vector3(s * 7.5, 16.57, 0), Vector3(0, 0, -s * 19.2))
	slab(0, 1.66, 0, 6.17, 2.22, 6.29, 0.92, armor)
	box(0, 5.96, 0, 3.63, 8.13, 3.74, BLACK, FE)
	for i in 5:
		slab(0, 3.27 + i * 1.39, 0, 4.58, 0.92, 4.65, 0.73, ORANGE_STEEL, BR)
	slab(0, 10.02, 0, 5.45, 1.17, 5.49, 0.88, NAVY)
	slab(0, 11.09, 0, 6.34, 1.48, 6.46, 0.98, armor)
	pop()
	var x := s * 11.99
	# Outer forks follow the same claw joint. The conductor is set into a ceramic channel.
	var tine := Vector3(x+s*(3.71+rank), 35.11+rank*1.71, -1.74)
	strip([Vector3(x, 28., 0), Vector3(tine.x, 31.41, -1.11), tine,
		tine+Vector3(-s*1.71, 2.71, .41)], 2.47, 2.41, armor, Finish.ARMOUR, .57)
	link(Vector3(tine.x, 31.41, .17), tine+Vector3.BACK*1.11, .91, .91, energy, LIT)
	for i in range(1+mini(3,rank)):
		box(tine.x, 32.11+1.41*i, -.91, 3.31, .71, 3.11, paint, FE)
	mask(x, 29.12, 0, 6.47, 7.82, 7.21, 1.18, armor, Finish.ARMOUR)
	box(x, 34.74, 0, 4.15, 8.84, 5.19, paint, Finish.VITREOUS)
	box(x, 34.48, 2.72, 2.28, 5.89, .97, energy, Finish.VITREOUS)
	box(x, 34.48, -2.72, 2.28, 5.89, .97, energy, Finish.VITREOUS)
	box(x, 34.48, 3.24, .79, 3.31, .44, energy.lightened(.22), LIT)
	box(x + s * 2.28, 34.5, 0, 1.16, 5.91, 4.72, NAVY)
	box(x - s * 1.96, 34.33, 0, 1.03, 4.89, 5.45, energy, LIT)
	mask(x, 38.25, 0, 6.29, 4.13, 6.91, .74, armor, Finish.ARMOUR)
	_rivet(x, 38.39, 3.66, 0.91, COPPER)
	_rivet(x, 28.83, 3.71, 0.92, COPPER)
	box(x, 30.41, 3.49, 2.76, .64, .71, paint)
	box(x, 27.4, 3.49, 2.76, .64, .71, paint)
	for sgn in [-1, 1]:
		push(Vector3(x + sgn * 3.27, 29, 0), Vector3(0, sgn * 90, 0))
		mask(0, 0, 0, 5.42, 5.87, .68, 1.11, NAVY, FE)
		mask(0, 0, .44, 4.66, 5.1, .58, .91, paint, Finish.ARMOUR)
		motif(["..xx.", ".xx..", ".xxx.", "..xx.", ".xx.."], Vector3(0, 0, .83), .78, .36, armor)
		pop()
	for i in 4:
		var a := x - s * i * 1.34
		var y := 40.49 + i * 1.22
		box(a - s * 1.03, y - 1.31, 0.07, 2.95, 2.61, 4.28 - i * 0.43, paint)
		box(a, y, 0, 3.33 - i * 0.38, 2.15, 5.57 - i * 0.83, armor)
		if i == 1 or i == 3:
			_rivet(a, y, 2.92 - i * 0.415, 0.51, GOLD)
	box(s * 7.01, 44.63, 0, 2.13, 1.31, 2.13, armor)
	for a in [-1, 1]:
		box(x + a * 1.77, 30.13, 3.55, 0.53, 4.36, 0.25, MIST, FE)
		box(x + a * 1.27, 34.53, 3.13, 0.44, 3.65, 0.46, COBALT)
	if rank >= 2:
		box(s * 14.06, 34.6, 0, 2.51, 6.45, 5.54, NAVY)
		for k in 3:
			box(s * 14.52, 32.49 + k * 2.13, 0, 2.81, 1.4, 6.45, energy, Finish.VITREOUS)
	if rank >= 3:
		box(x, 42.84, -2.29, 4.11, 10.73, 3.71, paint)
		for i in 3:
			box(x, 42.47 + i * 1.69, -2.29, 4.73, 0.97, 4.39, energy, Finish.CRYSTAL)
		box(x, 48.52, -2.28, 4.26, 3.92, 4.39, armor)
		box(x, 51.71, -2.29, 2.31, 3.47, 2.73, energy, LIT)


func _bolt() -> void:
	var paint := VERMILION if path == 0 else Color("056db4") if path == 1 else Color("982554")
	var accent := WHITE if path != 2 else GOLD
	var pulse := FIRE if path == 0 else COOL if path == 1 else Color("ff4f96")
	joint(J.BASE)
	# Four low locking outriggers around a rotating drum.
	slab(0, 1.19, 0, 23.43, 2.49, 23.43, 4.05, BLACK, FE)
	slab(0, 3.43, 0, 21.89, 2.72, 21.89, 3.51, SLATE, FE)
	slab(0, 5.32, 0, 19.66, 2.17, 19.66, 3.44, paint)
	slab(0, 7.72, 0, 17.72, 3.46, 17.72, 3.51, GUN, FE)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(0, 3.87, 11.43, 9.13, 4.19, 2.19, BLACK, FE)
		for k in 3:
			box(0, 2.59 + k * 1.17, 12.63, 7.51, 0.59, 0.54, EDGE, FE)
		box(0, 6.35, 10.23, 6.77, 1.32, 1.11, accent)
		pop()
		push(Vector3.ZERO, Vector3(0, 45 + i * 90, 0))
		box(0, 1.39, 13.42, 6.41, 2.89, 6.62, GUN, FE)
		box(0, 4.81, 12.21, 5.84, 8.03, 5.53, paint, Finish.ARMOUR, Vector3(-26, 0, 0))
		box(0, 6.41, 11.17, 6.11, 1.7, 5.84, accent, 0, Vector3(-26, 0, 0))
		box(0, 4.11, 15.74, 4.61, 2.34, 1.15, BLACK, FE)
		box(0, 4.11, 16.43, 3.43, 1.01, 0.53, pulse, LIT)
		for s in [-1, 1]:
			box(s * 2.96, 4.06, 13.61, .81, 4.31, 3.38, SLATE, FE, Vector3(-26, 0, 0))
			box(s * 3.45, 4.31, 13.69, .52, 1.91, 1.91, GUN, FE, Vector3(45, 0, 0))
			box(s * 3.78, 4.31, 13.69, .33, 1.16, 1.16, GOLD, BR)
		pop()
	joint(J.BODY)
	slab(0, 9.36, 0, 18.84, 1.96, 17.47, 3.61, TAR)
	slab(0, 10.54, 0, 20.32, 1.32, 18.17, 3.37, accent)
	slab(0, 13.31, -0.72, 18.52, 4.96, 16.51, 3.22, GUN, FE)
	mask(0, 20.19, -2.64, 17.83, 13.91, 15.67, 2.84, paint, Finish.ARMOUR)
	mask(0, 20.44, -9.29, 15.48, 11.42, 4.62, 2.23, BLACK, FE)
	for k in 5:
		box(0, 17.04 + k * 1.65, -11.68, 9.36, 0.83, 0.48, EDGE, FE)
	for s in [-1, 1]:
		box(s * 5.79, 20.56, -11.54, 1.21, 8.16, 1.14, SLATE, FE)
		_rivet(s * 5.72, 23.66, -12.16, .87, COPPER)
		box(s * 5.79, 19.96, -12.04, .76, 4.56, .77, pulse, Finish.DISTILLATE)
		cable([Vector3(s * 7.01, 23.42, -10.16), Vector3(s * 7.13, 21.54, -11.33),
			Vector3(s * 7.38, 16.28, -11.88), Vector3(s * 5.38, 12.76, -8.12)], .81, COPPER, GUN)
	slab(0, 27.32, -1.02, 14.96, 3.16, 15.34, 2.34, paint, Finish.ARMOUR)
	slab(0, 28.91, -1.17, 11.48, 1.13, 13.74, 1.68, accent)
	box(0, 29.61, -1.69, 5.62, .71, 12.42, paint, Finish.ARMOUR)
	box(0, 29.98, -2.42, 5.04, .57, 7.98, GUN, FE)
	joint(J.BREECH)
	for i in 4:
		box(0, 30.49, i * 1.54 - 4.04, 4.01, .84, .91, paint, Finish.ARMOUR, Vector3(-14, 0, 0))
	_antenna(-7.06, 26.81, -6.23, 6.66, pulse)
	box(0, 20.19, -11.61, 8.26, 6.24, .18, pulse, LIT)
	for s in [-1, 1]:
		box(s*6.61, 24.61, -11.96, 1.16, 2.73, 1.71, GOLD, BR)
		box(s*6.61, 15.78, -11.96, 1.16, 2.23, 1.71, GOLD, BR)
		box(0, 20.19+s*5.36, -11.71, 12.91, .86, .97, COPPER, BR)
	if rank == 1:
		_finder(Vector3(0, 29.05, 7.22), GOLD)
		# Short starter belt feeds the outer hub. Later ranks have a
		# full return loop and a second, raised optical carriage.
		for s in [-1, 1]:
			push(Vector3(s*12.11, 18.56, 0), Vector3(0, s*90, 0))
			for i in 8:
				push(Vector3.ZERO, Vector3(0, 0, s*(109.+i*13.)))
				box(0, 6.61, 0, 1.57, 1.46, 2.35, BLACK, FE)
				box(0, 6.63, .67, 1.19, 1.59, 1.91, GOLD if i%3 else COPPER, BR)
				box(0, 6.63, 1.81, .79, .94, .57, HONEY, BR)
				pop()
			link(Vector3(-6.28*s,-2.16,0),Vector3(-6.28*s,-2.16,-4.),1.57,1.63,GOLD,BR)
			pop()
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 8.72, 17.91, 0, 4.47, 11.16, 12.17, BLACK, FE)
		box(s * 8.32, 22.95, 0, 4.92, 9.73, 14.62, paint, Finish.ARMOUR, Vector3(0, 0, s * 9))
		box(s * 8.86, 22.37, 0, 5.02, 9.69, 2.72, accent, Finish.ARMOUR, Vector3(0, 0, s * 9))
		box(s * 8.76, 22.63, 7.52, 2.31, 4.45, 0.96, accent)
		_rivet(s * 8.76, 20.75, 7.98, 1.11)
		box(s * 7.83, 26.04, 7.42, 3.33, 2.13, .86, INK)
		box(s * 7.83, 26.21, 7.97, 2.31, .93, .39, pulse, Finish.VITREOUS)
		box(s * 7.66, 28.01, 1.05, 3.88, .81, 9.08, paint, Finish.ARMOUR, Vector3(0, 0, s * 9))
		for k in 3:
			box(s * 7.66, 28.56, .36 + k * 1.39, 2.56, .56, .65, GUN, FE, Vector3(0, 0, s * 9))
		push(Vector3(s * 10.72, 18.56, 0), Vector3(0, s * 90, 0))
		joint(J.FEED)
		mask(0, 0, 0, 11.42, 11.42, 3.36, 2.76, SLATE, FE)
		ring(0, 0, 1.65, 4.84, 1.31, 1.43, GUN, FE)
		mask(0, 0, 2.11, 7.23, 7.23, 1.19, 1.61, paint, Finish.ARMOUR)
		box(0, 0, 2.85, 4.04, 4.04, 0.67, TAR, FE, Vector3(0, 0, 45))
		box(0, 0, 3.23, 1.91, 1.91, 0.53, pulse, LIT)
		for i in 4:
			_rivet(4.3 * sin(i * PI * 0.5), 4.3 * cos(i * PI * 0.5), 2.53, 0.94, TITAN)
			push(Vector3.ZERO, Vector3(0, 0, 45 + 90 * i))
			box(0, 4.27, 2.54, 2.47, 1.16, .91, INK)
			box(0, 4.29, 3.06, 1.71, .78, .33, GOLD, BR)
			pop()
		pop()
	joint(J.BODY)
	# Feed bridges lock the cheek plates to the trunnion.
	for s in [-1, 1]:
		strip([Vector3(s*6.41, 26.31, 6.41), Vector3(s*9.41, 27.61, 9.71),
			Vector3(s*12.71, 23.41, 9.74), Vector3(s*12.71, 17.31, 7.41)], 2.31, 2.47, GUN, FE)
		for j in mini(3, rank):
			box(s*10.71, 25.61-j*2.71, 10.11, 3.11, 1.61, 2.41, accent, Finish.ARMOUR)
			box(s*10.71, 25.61-j*2.71, 11.41, 1.74, .71, .67, pulse, LIT)
	mask(0, 21.31, 5.54, 14.41, 13.77, 6.12, 2.88, BLACK, FE)
	mask(0, 21.31, 8.53, 12.82, 12.42, 2.43, 2.84, accent)
	mask(0, 21.31, 9.58, 11.54, 11.57, 1.63, 2.56, TAR)
	if path != 2:
		_rotary(0, 21.31, 9.17, 1.0, paint, pulse, 4 if rank < 3 else 5)
	else:
		_sabot(paint, pulse)
	if rank >= 2:
		joint(J.BODY)
		box(0, 31.21, -0.27, 7.81, 3.91, 7.61, SLATE, FE)
		mask(0, 32.72, 0.24, 9.45, 5.32, 9.83, 1.23, paint, Finish.ARMOUR)
		mask(0, 32.46, 5.4, 7.63, 3.77, 1.03, 0.76, BLACK)
		for i in 3:
			box((i - 1) * 2.15, 32.46, 6.11, 1.61, 1.84, 0.53, pulse, LIT)
		box(0, 35.46, 0.31, 4.46, 0.78, 8.58, accent)
		_bolt_feed(paint, accent, pulse)
	if rank >= 3:
		for s: int in [-1, 1]:
			joint(J.DOOR, Vector3(s * 8.9, 29, -0.93))
			push(Vector3(s * 8.91, 29.36, -1.73), Vector3(-13, 0, -s * 12))
			mask(0, 0, 0, 6.44, 9.74, 11.41, 1.33, GUN, FE)
			box(0, 4.06, 0, 6.57, 2.53, 11.02, accent, Finish.ARMOUR)
			box(0, 5.38, -.27, 5.47, .68, 7.66, BLACK, FE)
			for j in 3:
				box(0, 5.84, -2.49 + j * 2.13, 4.13, .66, 1.09, paint, Finish.ARMOUR)
			for j in 4:
				box(s * 3.11, 0, j * 2.34 - 3.56, 1.63, 5.76, 1.54, COPPER, BR)
			box(0, -0.52, 5.93, 4.81, 5.66, 1.39, paint)
			_indicator(0, 0.37, 6.68, pulse)
			pop()
			if path == 1:
				_rotary(s * 9.92, 31.1, 5.04, 0.65, accent, pulse, 3)

func _bolt_feed(paint: Color, accent: Color, pulse: Color) -> void:
	# A tracked ammunition loop behind the drum and an independently yawing
	# laser rangefinder. Later ranks mount shoulder weapons over the feeders.
	push(Vector3(0, 35.91, 0.44))
	joint(J.SCOPE)
	mask(0, 1.43, 0, 6.61, 3.76, 6.17, 0.86, GUN, FE)
	mask(0, 1.49, 3.19, 5.79, 3.29, 1.41, 0.71, accent)
	box(0, 1.49, 4.11, 4.66, 2.21, 0.71, TAR)
	box(0, 1.49, 4.49, 3.61, 1.26, .43, pulse, Finish.DISTILLATE)
	box(0, 1.49, 4.78, .71, 1.12, .31, pulse.lightened(.31), LIT)
	box(0, 3.34, 0, 3.87, .57, 4.12, SLATE, FE)
	for s in [-1, 1]:
		box(s * .95, 3.72, 0, .78, .39, 2.31, accent, FE)
	pop()
	for s: int in [-1, 1]:
		push(Vector3(s * 10.36, 19.86, -4.44), Vector3(0, s * 16, -s * 14))
		joint(J.RETURN)
		mask(s * 2.43, 0, 0, 7.44, 11.37, 10.61, 1.69, GUN, FE)
		mask(s * 2.49, 0.21, 0.67, 7.66, 10.69, 8.71, 1.41, paint, Finish.ARMOUR)
		box(s * 2.37, 5.17, 0, 6.71, 2.38, 9.67, accent, Finish.ARMOUR)
		box(s * 2.41, 6.46, 0, 4.96, .62, 7.19, SLATE, FE)
		box(s * 2.41, 6.88, 0, 3.57, .48, 6.13, accent, Finish.ARMOUR)
		for j in 3:
			box(s * 2.41, 7.18, j * 1.38 - 1.27, 2.51, .21, .58, paint)
		box(s * 6.33, 0, 0.71, 0.71, 7.19, 6.87, BLACK, FE)
		box(s * 2.43, -.83, 5.43, 3.41, 3.24, .49, TAR, FE)
		box(s * 2.81, -.83, 5.74, 1.37, 1.43, .51, pulse, Finish.VITREOUS, Vector3(0, 0, 45))
		joint(J.TENSIONER, Vector3(s * 6.33, 0, 0))
		for i in 3:
			box(s * 6.77, 0.11, i * 2.14 - 1.39, 0.77, 5.31, 1.31, GOLD, BR)
			box(s * 6.76, 2.97, i * 2.14 - 1.39, 0.73, 1.31, 0.91, COPPER, BR)
			box(s * 6.81, -1.81, i * 2.14 - 1.39, .94, .61, 1.57, HONEY, BR)
		pop()

func _rotary(x: float, y: float, z: float, size: float, paint: Color, light: Color, count: int) -> void:
	push(Vector3(x, y, z))
	joint(J.ROTOR)
	var length := size * (11.51 if rank == 1 else 15.42)
	for i in count:
		push(Vector3.ZERO, Vector3(0, 0, i * 360.0 / count))
		var a := 2.92 * size
		box(0, a, length * 0.5, 2.61 * size, 2.61 * size, length, EDGE, FE)
		box(0, a, length * 0.53, 2.79 * size, 2.78 * size, length * 0.42, GUN, FE)
		box(0, a, length - .54 * size, 2.82 * size, 2.83 * size, 2.33 * size, SLATE, FE)
		box(0, a, length + .67 * size, 1.87 * size, 1.87 * size, .53 * size, TAR)
		box(0, a, length + .95 * size, 1.11 * size, 1.11 * size, .23 * size, light, LIT)
		if i == 0:
			box(0, a + 1.62 * size, length, 2.31 * size, 1.11 * size, 2.11 * size, YELLOW, BR)
			box(0, a + 1.67 * size, length + size, 1.04 * size, .71 * size, .42 * size, BLACK, FE)
		for s in [-1, 1]:
			box(0, a + s * 1.16 * size, length + .73 * size, 2.17 * size, .43 * size, .55 * size, EDGE, FE)
			box(s * 1.17 * size, a, length + .73 * size, .42 * size, 1.87 * size, .55 * size, EDGE, FE)
		pop()
	mask(0, 0, length * 0.38, 2.59 * size, 2.57 * size, length * 0.73, 0.61 * size, TAR, FE)
	ring(0, 0, length * 0.17, size * 4.52, size * 1.67, size * 3.33, paint, Finish.ARMOUR)
	ring(0, 0, length * 0.81, size * 4.64, size * 1.38, size * 1.9, BLACK, FE)
	ring(0, 0, length * 0.89, size * 4.75, size * 1.57, size * 0.83, COPPER, BR)
	box(0, 0, length - .24 * size, 2.18 * size, 2.18 * size, 2.61 * size, BLACK, FE, Vector3(0, 0, 45))
	box(0, 0, length + 1.09 * size, 1.43 * size, 1.43 * size, .68 * size, YELLOW, BR, Vector3(0, 0, 45))
	if size > .8:
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, i * 45))
			box(0, 4.81, length * .89 + .41, .91, .84, .43, HONEY if i % 2 == 0 else BLACK, FE)
			pop()
	if rank >= 2 and size > 0.8:
		ring(0, 0, length * 0.47, 4.63, 1.71, 4.76, paint)
		ring(0, 0, length * 0.57, 4.81, 1.61, 0.97, WHITE if path == 0 else BLUE)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, i * 45))
			box(0, 5.31, length * 0.44, 1.31, 0.91, 2.49, GUN, FE)
			pop()
	# Emit from the leading bore as the cluster winds up.
	tip(Vector3(0, 2.92 * size, length + 1.11 * size))
	pop()

func _sabot(paint: Color, light: Color) -> void:
	joint(J.RAM)
	mask(0, 21.31, 17.43, 9.82, 9.82, 18.57, 2.11, GUN, FE)
	mask(0, 21.31, 26.77, 11.26, 11.28, 3.74, 2.55, TAR)
	ring(0, 21.31, 28.11, 5.21, 1.24, 2.23, GOLD, BR)
	box(0, 21.31, 28.74, 5.52, 5.52, 0.72, paint, 0, Vector3(0, 0, 45))
	box(0, 21.31, 29.1, 3.65, 3.65, 0.54, light, LIT, Vector3(0, 0, 45))
	for i in 4:
		push(Vector3(0, 21.31, 0), Vector3(0, 0, i * 90))
		box(0, 5.14, 17.83, 3.9, 1.91, 16.01, paint, Finish.ARMOUR)
		box(0, 6.27, 17.65, 2.09, 0.54, 14.17, light, LIT)
		box(0, 5.24, 27.41, 3.14, 2.11, 4.37, paint, Finish.ARMOUR)
		box(0, 5.27, 29.54, 2.11, .81, .73, HONEY, BR)
		for j in 3:
			box(0, 6.46, 14.31 + j * 3.14, 4.22, .76, .84, GOLD, BR)
		for s in [-1, 1]:
			box(s * 2.38, 5.01, 19.24, .78, 1.37, 10.29, SLATE, FE)
		pop()
	tip(Vector3(0, 21.31, 29.52))


func _frost() -> void:
	var paint := Color("0e948b") if path == 0 else NAVY if path == 1 else Color("1aaa99")
	var energy := Color("29bff8") if path == 0 else Color("a790ff") if path == 1 else Color("5dffba")
	var edge := Color("7fadc9") if path == 0 else VIOLET if path == 1 else GOLD
	var depth := Color("085b8e") if path == 0 else Color("562691") if path == 1 else Color("108671")
	joint(J.BASE)
	slab(0, 1.37, 0, 26.22, 2.88, 26.22, 5.62, GUN, FE)
	slab(0, 3.08, 0, 24.83, 1.71, 24.83, 4.93, edge, FE)
	slab(0, 4.7, 0, 22.59, 2.02, 22.59, 4.72, paint)
	slab(0, 10.28, 0, 16.53, 10.17, 16.53, 3.94, NAVY)
	slab(0, 15.12, 0, 18.72, 1.36, 18.72, 4.89, TITAN, FE)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(0, 3.24, 12.91, 8.64, 3.28, 1.72, NAVY)
		box(0, 3.24, 13.86, 6.41, 1.62, .58, energy, Finish.DISTILLATE)
		for s in [-1, 1]:
			box(s * 4.24, 3.32, 13.72, .69, 2.47, .76, edge, FE)
			box(s * 3.51, 10.03, 9.46, .91, 8.73, 1.61, edge, FE)
		box(0, 9.66, 8.73, 7.02, 8.63, 1.54, paint)
		box(0, 9.76, 9.53, 5.94, 6.84, .77, NAVY, FE)
		for k in 4:
			box(0, 7.36 + k * 1.49, 10.02, 5.26, .76, 1.39, WHITE if k == 3 else edge, FE, Vector3(-21, 0, 0))
		box(0, 13.9, 9.36, 6.37, 1.12, 1.27, TITAN, FE)
		if i % 2:
			slab(0, 9.17, 12.42, 4.13, 7.66, 4.13, .91, energy, Finish.DISTILLATE)
			for k in [-1, 1]:
				slab(0, 9.17+k*3.46, 12.42, 4.54, 1.06, 4.61, .96, GOLD, BR)
				strip([Vector3(0,9.17+k*3.84,12.42),Vector3(0,9.17+k*4.88,12.42),
					Vector3(0,9.17+k*5.41,11.48),Vector3(0,9.17+k*5.41,8.14)],1.64,1.64,CHROME,FE)
			for k in 4:
				box(.71*sin(k*2.),7.31+k*1.31,14.52,.53,.67,.29,ICE,Finish.EYE)
		elif i == 0:
			mask(0, 9.66, 10.62, 6.04, 6.17, 1.11, 1.18, depth)
			for k in 3: box(0,9.66,11.31,.71,5.16,.46,ICE,Finish.CRYSTAL,Vector3(0,0,k*60))
		pop()
		push(Vector3.ZERO, Vector3(0, 45 + i * 90, 0))
		box(0, 7.73, 10.87, 6.62, 9.43, 4.98, MIST, FE)
		box(0, 9.57, 12.64, 5.36, 9.83, 4.28, WHITE, Finish.ARMOUR)
		mask(0, 8.87, 14.81, 3.68, 6.47, .71, .71, NAVY, FE)
		mask(0, 8.87, 15.24, 2.87, 5.73, .58, .57, paint, Finish.ARMOUR)
		box(0, 9.09, 15.66, .91, 3.73, .46, energy, Finish.VITREOUS)
		for s in [-1, 1]:
			box(s * .56, 9.58, 15.66, .74, 1.86, .42, ICE, Finish.VITREOUS, Vector3(0, 0, -s * 43))
		_rivet(0, 13.1, 14.97, 1.21, EDGE)
		box(0, 14.54, 12.41, 3.72, 2.17, 3.77, edge, FE)
		box(0, 15.69, 12.41, 2.69, .61, 2.63, depth)
		pop()
	joint(J.BODY)
	slab(0, 16.09, 0, 19.21, 1.36, 19.21, 4.87, paint)
	slab(0, 17.71, 0, 21.88, 2.07, 21.88, 5.72, WHITE, Finish.ARMOUR)
	slab(0, 19.16, 0, 18.08, 1.39, 18.08, 4.62, NAVY)
	slab(0, 20.15, 0, 15.84, .82, 15.84, 4.44, depth, FE)
	slab(0, 20.57, 0, 13.96, 1.07, 13.96, 3.81, energy, Finish.VITREOUS)
	push(Vector3(0, 21.14, 0), Vector3(-90, 0, 0))
	ring(0, 0, 0, 6.72, .81, .96, edge, FE, 12)
	ring(0, 0, .11, 4.33, .83, .77, NAVY, FE)
	ring(0, 0, .37, 3.72, .64, .44, ICE, LIT)
	mask(0, 0, .46, 5.42, 5.42, .81, 1.37, depth, Finish.DISTILLATE)
	pop()
	if rank >= 2:
		for s: int in [-1, 1]:
			push(Vector3(s * 6.57, 16.37, -5.84), Vector3(-4, 0, -s * 26))
			joint(J.RADIATOR)
			mask(0, 8.01, 0, 4.11, 15.47, 5.19, 1.34, NAVY)
			mask(0, 9.11, 0, 4.41, 10.43, 5.81, 0.93, paint, Finish.ARMOUR)
			for j in 4:
				box(0, 6.31 + j * 1.91, 2.93, 4.73, 1.11, 1.34, edge, FE)
				box(0, 6.31 + j * 1.91, -3.06, 4.73, 1.12, 1.19, edge, FE)
			box(s * 2.29, 9.02, 0, .68, 7.57, 2.84, depth)
			box(s * 2.61, 9.02, 0, .46, 5.76, 1.24, energy, LIT)
			slab(0, 15.01, 0, 5.44, 3.07, 6.09, 1.21, WHITE, Finish.ARMOUR)
			slab(0, 16.49, 0, 5.02, .71, 5.47, 1.26, NAVY)
			slab(0, 17.61, 0, 3.69, 3.03, 4.41, .93, energy, Finish.VITREOUS)
			slab(0, 20.11, 0, 2.57, 3.01, 3.03, .66, ICE, Finish.VITREOUS)
			if rank >= 3:
				slab(0, 23.31, 0, 1.47, 4.43, 1.67, 0.34, WHITE, Finish.CRYSTAL)
			pop()
	for i in 6:
		push(Vector3.ZERO, Vector3(0, i * 60, 0))
		joint(J.FROST_JAW, Vector3(0, 17.9, 9.41))
		push(Vector3(0, 17.9, 9.41), Vector3(22, 0, 0))
		box(0, 2.74, 0, 4.82, 6.93, 3.58, paint, Finish.ARMOUR)
		box(0, 3.12, 1.82, 3.24, 5.26, .86, depth)
		box(0, 3.44, 2.26, 1.67, 3.99, .46, energy, Finish.VITREOUS)
		box(0, 6.11, 0, 5.14, 1.02, 4.13, edge, FE)
		mask(0, 7.69, 0, 4.19, 4.31, 3.22, .91, WHITE, Finish.ARMOUR)
		_rivet(0, 7.77, 1.84, .94, depth)
		box(0, 10.37, 0, 2.98, 3.74, 2.17, energy, Finish.VITREOUS)
		box(0, 12.76, 0, 1.36, 2.19, 1.47, ICE, Finish.CRYSTAL)
		pop()
		if rank >= 2:
			joint(J.RETURN)
			box(0, 16.31, 11.82, 3.41, 5.61, 3.22, edge, FE)
			box(0, 16.41, 13.58, 2.11, 3.31, 0.93, energy, LIT)
			joint(J.ORBIT, Vector3.ZERO)
			box(0, 31.01, 11.82, 2.03, 3.96, 1.98, ICE, Finish.VITREOUS, Vector3(0, 0, 37))
			if rank >= 3:
				var mote := Vector3(2.1 * (i % 2), 34.1 + (i % 3) * 2.37, 13.56)
				joint(J.PRISM_DUST, mote)
				box(mote.x, mote.y, mote.z, 1.18, 1.46, 1.11, ICE, LIT)
		pop()
	var middle := 32.62 + 2.01 * (rank - 1)
	joint(J.JEWEL, Vector3(0, middle, 0))
	_ice_shard(0, middle, 0, 1.0, energy, paint)
	tip(Vector3(0, middle, 0))
	if rank >= 3 and path != 2:
		joint(J.COUNTER)
		for i in 3:
			push(Vector3.ZERO, Vector3(0, 120 * i, 0))
			_ice_shard(0, middle + 2.31, 9.61, 0.59, energy, paint)
			pop()
	if path == 1:
		joint(J.BODY)
		push(Vector3(0, middle, -9.72))
		for i in 13:
			push(Vector3.ZERO, Vector3(0, 0, i * 18 - 108))
			box(0, 13.11, 0, 4.46, 3.51, 2.67, edge, Finish.VITREOUS)
			box(0, 12.81, 1.41, 3.02, 1.68, .56, depth, FE)
			box(0, 12.81, 1.83, .91, .91, .28, energy, LIT, Vector3(0, 0, 45))
			box(0, 14.56, 0, 4.01, 1.17, 2.88, WHITE)
			if i % 2 == 0:
				box(0, 15.73, 0, 1.57, 2.11, 1.61, energy, LIT)
			pop()
		pop()
	elif path == 2:
		joint(J.ORBIT)
		for i in 6:
			push(Vector3.ZERO, Vector3(0, i * 60, 0))
			push(Vector3(0, middle + 5.23, 11.94), Vector3(20, 0, 0))
			_ice_shard(0, 0, 0, .61 if i % 2 == 0 else .46, energy, paint)
			pop()
			pop()

func _ice_shard(x: float, y: float, z: float, size: float, energy: Color, shell: Color) -> void:
	var base := Color("1760b5") if path == 0 else Color("54398e") if path == 1 else Color("1ab582")
	for i in 7:
		var r: float = [2.61, 6.12, 9.46, 10.87, 8.2, 5.12, 2.31][i] * size
		var color := base.lerp(energy, .29 + i * .13) if i < 5 else energy.lerp(ICE, .47 if i == 5 else .94)
		slab(x, y + (i - 3) * 3.04 * size, z, r, 3.09 * size, r, r * 0.22, color, Finish.VITREOUS)
		if i == 3:
			slab(x, y, z, r + 0.61 * size, 1.06 * size, r + 0.61 * size, r * 0.24, shell, FE)
	for i in 4:
		push(Vector3(x, y, z), Vector3(0, 90*i, 0))
		if size > .91:
			var height := 6.31+rank
			strip([Vector3(0, -height, 2.), Vector3(0, -4.11, 4.41),
				Vector3(0, 1.41, 5.41), Vector3(0, height, 2.11)], 1.11, 1.31, ICE, Finish.CRYSTAL, .51)
			box(0, 5.41, 4.11, 1.71, 1.71, .91, energy, LIT, Vector3(0,0,45))
			box(0, 0, 5.67, 4.97, 4.97, .71, NAVY, FE, Vector3(0, 0, 45))
			box(0, 0, 6.08, 3.84, 3.84, .61, energy, Finish.VITREOUS, Vector3(0, 0, 45))
			box(0, 0, 6.51, 2.04, 2.04, .57, ICE, LIT, Vector3(0, 0, 45))
			for s in [-1, 1]:
				box(s * 3.77, 0, 4.54, 1.26, 6.61, 1.34, base, FE, Vector3(0, s * 34, 0))
				box(s * 3.97, .34, 5.21, .77, 3.13, .63, ICE, Finish.VITREOUS)
				box(0, s * 2.98, 4.21 if s > 0 else 4.77, .71, 2.81, .37, ICE, Finish.CRYSTAL)
				box(s * 1.67, s * 4.98, 2.84, .66, 1.71, .76, energy, LIT, Vector3(0, 0, 41))
		else:
			box(0, 0, 5.77 * size, 2.76 * size, 2.76 * size, .62 * size, ICE, Finish.CRYSTAL, Vector3(0, 0, 45))
		pop()

func _sun() -> void:
	var armor := GOLD if path != 2 else BONE
	var paint := RUBY if path == 0 else Color("b62642") if path == 1 else Color("2e6798")
	var light := Color("ffac21") if path == 0 else Color("ff361a") if path == 1 else Color("a2ecff")
	var glass := Color("ee5c1a") if path == 0 else Color("ba2444") if path == 1 else Color("1575c3")
	joint(J.BASE)
	slab(0, 1.18, 0, 26.8, 2.41, 24.62, 5.21, TAR, FE)
	slab(0, 2.97, 0, 25.47, 1.63, 23.34, 4.88, armor, BR)
	slab(0, 5.11, 0, 21.82, 3.48, 20.04, 4.29, paint, Finish.ARMOUR)
	slab(0, 7.17, 0, 19.93, 1.26, 18.87, 3.62, HONEY, BR)
	slab(0, 9.27, 0, 14.82, 4.57, 14.82, 2.94, BLACK, FE)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, i * 45, 0))
		box(0, 5.64, 10.67, 4.3, 7.48, 4.37, GUN, FE, Vector3(-31, 0, 0))
		box(0, 5.94, 11.83, 3.23, 6.86, 3.68, armor, BR, Vector3(-31, 0, 0))
		box(0, 6.47, 13.11, 2.67, 2.68, 1.23, paint, 0, Vector3(0, 0, 45))
		box(0, 6.46, 13.62, 1.79, 1.88, 1.21, light, Finish.VITREOUS, Vector3(0, 0, 45))
		box(0, 2.34, 14.17, 2.42, 1.04, .87, GUN, FE)
		_rivet(0, 2.44, 14.73, .71, HONEY)
		pop()
	joint(J.BODY)
	slab(0, 11.52, 0, 18.68, 2.22, 16.57, 3.59, armor, BR)
	mask(0, 16.62, -1.66, 12.17, 9.53, 10.29, 2.41, paint, Finish.ARMOUR)
	mask(0, 15.73, 3.36, 10.83, 6.23, 2.17, 1.51, GUN, FE)
	mask(0, 15.92, 4.41, 9.38, 5.17, 1.42, 1.16, armor, BR)
	for k in 4:
		box((k - 1.5) * 1.92, 15.81, 5.11, 1.42, 3.15, .59, NAVY, FE)
		box((k - 1.5) * 1.92, 15.88, 5.39, .71, 2.31, .39, light, Finish.DISTILLATE)
	for s: int in [-1, 1]:
		joint(J.BODY)
		box(s * 7.23, 16.07, -1.1, 4.63, 10.67, 8.58, BLACK, FE, Vector3(0, 0, -s * 24))
		box(s * 10.43, 21.84, -1.62, 3.83, 11.94, 7.28, armor, BR, Vector3(0, 0, -s * 11))
		box(s * 11.94, 26.85, -1.62, 3.84, 8.34, 8.62, GUN, FE)
		cable([Vector3(s * 5.17, 12.18, -5.91), Vector3(s * 8.33, 13.88, -6.28), Vector3(s * 10.17, 20.96, -6.32),
			Vector3(s * 10.22, 22.62, -5.77)], 1.13, COPPER, SLATE)
		push(Vector3(s * 13.94, 26.73, -1.62), Vector3(0, s * 90, 0))
		joint(J.FEED)
		mask(0, 0, 0, 7.96, 7.98, 2.26, 1.88, armor, BR)
		box(0, 0, 1.13, 3.88, 3.88, 1.36, paint, 0, Vector3(0, 0, 45))
		box(0, 0, 1.98, 2.41, 2.41, 0.72, light, LIT, Vector3(0, 0, 45))
		for i in 4:
			push(Vector3.ZERO, Vector3(0, 0, i * 90 + 45))
			_rivet(0, 3.41, 1.18, .76, COPPER)
			pop()
		pop()
		if rank >= 2:
			_solar_fin(s, armor, paint, light)
	joint(J.BODY)
	push(Vector3(0, 29.66 + (1.57 if rank >= 3 else 0.0), -1.62), Vector3(-22, 0, 0))
	mask(0, 0, -3.36, 20.63, 20.63, 6.11, 4.51, GUN, FE)
	mask(0, 0, -5.49, 15.23, 15.23, 4.13, 3.93, paint)
	ring(0, 0, -7.41, 5.36, 1.72, 1.44, armor, BR)
	ring(0, 0, -8.17, 4.41, .86, 1.14, GUN, FE)
	box(0, 0, -7.66, 5.32, 5.32, 1.84, light, Finish.VITREOUS, Vector3(0, 0, 45))
	box(0, 0, -8.61, 3.74, 3.74, .78, glass, Finish.VITREOUS, Vector3(0, 0, 45))
	box(0, 0, -9.04, 2.31, 2.31, .43, light, LIT, Vector3(0, 0, 45))
	ring(0,0,-9.18,4.57,.66,1.67,armor,BR,12)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45))
		box(.58,2.54,-9.42,1.06,3.62,.54,HONEY if i%2 else armor,BR,Vector3(0,0,28))
		pop()
	for side in [-1,1]:
		push(Vector3(side*3.54,-7.39,-8.39))
		joint(J.WHEEL)
		ring(0,0,0,1.82,.64,1.73,COPPER,BR)
		for i in 4: box(0,0,0,.83,5.29,1.24,armor,BR,Vector3(0,0,45*i))
		box(0,0,-.96,1.29,1.29,.83,paint,Finish.ARMOUR)
		pop()
	joint(J.BODY)
	for i in 8:
		push(Vector3.ZERO, Vector3(0, 0, i * 45))
		box(0, 7.11, -6.84, 2.51, 3.53, .94, GUN, FE)
		box(0, 7.11, -7.36, 1.71, 2.91, .74, COPPER, BR)
		_rivet(0, 7.82, -7.92, .94, HONEY)
		pop()
	ring(0, 0, 0.11, 10.64, 2.71, 4.77, armor, BR, 12)
	ring(0, 0, 2.22, 8.55, 1.26, 3.63, paint, 0, 12)
	ring(0, 0, 3.12, 6.94, 1.63, 3.1, HONEY, BR)
	mask(0, 0, 4.26, 11.37, 11.37, 2.86, 2.86, glass, Finish.VITREOUS)
	mask(0, 0, 5.81, 8.82, 8.82, 1.77, 2.17, light, Finish.VITREOUS)
	box(0, 0, 6.74, 3.88, 3.88, .94, LEMON, CORE, Vector3(0, 0, 45))
	tip(Vector3(0, 0, 7.27))
	if path != 1:
		joint(J.IRIS)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, i * 45))
			box(0, 5.28, 6.34, 4.84, 2.64, 1.11, BLACK, FE, Vector3(0, 0, 23))
			box(0, 5.34, 6.93, 4.17, 1.68, .84, armor, BR, Vector3(0, 0, 23))
			box(1.19, 5.91, 7.41, 1.26, 1.26, .41, paint, FE, Vector3(0, 0, 45))
			box(-1.16, 4.61, 7.61, 1.51, .67, .64, HONEY, BR, Vector3(0, 0, 23))
			pop()
	joint(J.CLOCK)
	for i in 12:
		push(Vector3.ZERO, Vector3(0, 0, i * 30))
		if i%3==0 or rank>=2 and i%2==0:
			var h := 4.41+rank
			box(0, 11.41, .71, 2.71, h, 2.91, armor, BR)
			box(0, 11.41+h*.41, .71, 2.14, 2.14, 2.41, paint, Finish.ARMOUR, Vector3(0,0,45))
			box(0, 11.41+h*.41, 2.11, 1.41, 1.41, .71, light, LIT, Vector3(0,0,45))
		box(0, 10.61, 2.59, 3.39, 2.11, 1.09, HONEY, BR)
		_rivet(0, 10.61, 3.22, 0.84, COPPER)
		if i % 2 == 0 or rank >= 2:
			box(0, 12.54, 0, 3.86, 4.07, 3.58, armor, BR)
			box(0, 14.23, 0, 1.86, 2.79, 2.13, light, Finish.VITREOUS)
			box(0, 13.19, 1.91, 2.61, 2.48, .71, paint, Finish.ARMOUR)
			box(0, 13.58, 2.34, 1.29, 1.31, .47, light, Finish.VITREOUS, Vector3(0, 0, 45))
			if rank >= 3:
				box(0, 14.3, -1.61, 3.64, 3.51, 3.18, paint)
				box(0, 16.39, -1.61, 2.33, 2.63, 1.93, armor, BR)
				if i % 2 == 0:
					box(0, 18.04, -1.61, 1.37, 2.61, 1.39, light, LIT)
		pop()
	if rank >= 2:
		joint(J.CLOCK_BACK)
		ring(0, 0, -3.21, 12.89, 1.05, 1.33, paint, 0, 12)
		for k in 6:
			push(Vector3.ZERO, Vector3(0, 0, k * 60))
			box(0, 12.72, -2.21, 2.51, 2.51, 1.72, light, LIT, Vector3(0, 0, 45))
			pop()
	if path == 1:
		joint(J.RAM)
		ring(0, 0, 7.66, 6.06, 1.86, 5.73, GUN, FE)
		for i in 8:
			push(Vector3.ZERO, Vector3(0, 0, i * 45))
			box(0, 6.47, 6.41, 2.49, 1.53, 6.71, GOLD, BR)
			box(0, 7.26, 6.59, 1.67, .64, 4.65, light, Finish.VITREOUS)
			pop()
		ring(0, 0, 10.34, 6.31, 2.04, 1.55, armor, BR)
		ring(0, 0, 11.29, 4.98, 1.41, 1.35, RED)
		mask(0, 0, 10.35, 7.83, 7.83, 3.03, 1.92, light, LIT)
		box(0, 0, 12.43, 4.46, 4.46, 1.44, IVORY, CORE, Vector3(0, 0, 45))
		tip(Vector3(0, 0, 13.1), true)
	elif path == 2:
		joint(J.CLOCK_BACK)
		for k in 3:
			push(Vector3.ZERO, Vector3(0, 0, k * 120))
			var prism: Color = [COOL, Color("ff4e82"), LIME][k]
			mask(0, 9.57, 5.36, 6.87, 6.87, 4.23, 1.43, GOLD, BR)
			box(0, 9.57, 7.54, 4.31, 4.31, 1.11, NAVY, FE, Vector3(0, 0, 45))
			box(0, 9.57, 8.18, 3.61, 3.61, 1.74, prism, Finish.VITREOUS, Vector3(0, 0, 45))
			box(0, 9.57, 9.18, 1.95, 1.95, 1.11, prism, LIT, Vector3(0, 0, 45))
			pop()
	pop()

func _solar_fin(s: int, armor: Color, paint: Color, light: Color) -> void:
	push(Vector3(s * 9.61, 25.61, -5.51), Vector3(-13, s * 11, -s * 28))
	joint(J.PANEL)
	mask(0, 5.81, 0, 7.61, 19.07, 4.14, 1.47, BLACK, FE)
	mask(0, 6.29, 1.11, 7.26, 18.46, 3.14, 1.31, armor, BR)
	mask(0, 6.01, 2.94, 5.97, 16.81, 1.04, 0.94, paint)
	for i in 4:
		box(0, .44 + i * 3.66, 3.67, 4.86, 2.71, .81, NAVY, Finish.SOLAR)
		box(0, .44 + i * 3.66, 4.04, 3.61, 1.67, .59, light, Finish.VITREOUS)
		box(0, .44 + i * 3.66, -2.19, 5.11, 2.74, .72, NAVY, Finish.SOLAR)
		box(0, .44 + i * 3.66, -2.43, .61, 2.67, .61, GOLD, BR)
	if rank >= 3:
		mask(0, 16.33, 0.77, 5.73, 5.41, 3.27, 1.27, paint)
		box(0, 18.69, 0.77, 3.41, 3.47, 2.41, armor, BR)
		box(0, 20.76, 0.81, 1.94, 2.74, 1.74, light, LIT)
	pop()

func _bloom() -> void:
	var leaf := Color("459a36") if path != 1 else Color("156f68")
	var bud := Color("a5ef22") if path == 0 else Color("ff4b91") if path == 1 else Color("ffb817")
	var bark := Color("0c5542") if path != 1 else Color("153557")
	var collar := COPPER if path == 0 else VIOLET if path == 1 else GOLD
	joint(J.BASE)
	slab(0, 1.06, 0, 26.67, 2.19, 26.67, 5.06, GUN, FE)
	slab(0, 2.98, 0, 24.77, 2.18, 24.77, 5.25, collar, BR)
	slab(0, 7.51, 0, 22.86, 7.29, 22.86, 4.57, bark, Finish.ARMOUR)
	slab(0, 11.24, 0, 24.33, 2.1, 24.33, 5.18, collar, BR)
	slab(0, 12.49, 0, 21.14, 1.64, 21.14, 4.61, BLACK, FE)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		box(0, 7.39, 11.62, 10.05, 5.67, 1.29, BLACK, FE)
		for k in 4:
			var pin := (k - 1.5) * 2.09
			box(pin, 7.3, 12.43, 1.31, 4.44, .63, EMERALD, Finish.DISTILLATE)
			const READOUT := [1.83, 3.1, 4.11, 2.39]
			box(pin, 5.14 + READOUT[k] * .5, 12.82, 1.12, READOUT[k], .24, bud, Finish.CRYSTAL)
		for s in [-1, 1]:
			box(s * 5.47, 7.2, 11.8, .94, 6.56, 1.42, collar, BR)
			_rivet(s * 5.47, 9.14, 12.51, .69, HONEY)
		box(0, 11.3, 12.21, 6.38, .64, .55, HONEY, BR)
		pop()
		push(Vector3.ZERO, Vector3(0, i * 90 + 45, 0))
		box(0, 5.31, 12.48, 5.13, 9.93, 5.94, SLATE, FE, Vector3(-19, 0, 0))
		push(Vector3(0, 6.41, 13.81), Vector3(-19, 0, 0))
		box(0, 0, 0, 4.06, 8.61, 3.55, leaf, Finish.ARMOUR)
		box(0, -1.41, 1.91, 2.92, 4.94, .63, bark)
		for k in 3:
			box(0, -2.93 + k * 1.41, 2.34, 2.41, .69, .64, GOLD if k == 2 else collar, BR)
		pop()
		box(0, 9.93, 12.41, 5.37, 3.29, 5.07, collar, BR)
		_rivet(0, 9.91, 15.01, 1.39, HONEY)
		pop()
	joint(J.BODY)
	slab(0, 14.57, 0, 17.94, 3.03, 17.94, 4.54, leaf)
	slab(0, 19.81, 0, 11.58, 8.56, 11.58, 2.79, NAVY)
	slab(0, 19.81, 0, 11.91, 6.53, 11.91, 2.83, bud, Finish.DISTILLATE)
	slab(0, 24.42, 0, 15.23, 2.43, 15.23, 3.89, collar, BR)
	slab(0, 26.19, 0, 17.25, 2.31, 17.25, 4.34, EMERALD)
	for i in 4:
		push(Vector3.ZERO, Vector3(0, i * 90, 0))
		joint(J.BODY)
		box(0, 19.52, 5.82, 2.67, 8.46, 1.92, collar, BR)
		box(0, 19.52, 6.88, 1.41, 5.34, .72, bark)
		box(0, 19.52, 7.29, .74, 3.92, .39, HONEY, BR)
		cable([Vector3(0, 14.65, 8.01), Vector3(0, 17.36, 9.49),
			Vector3(0, 21.39, 9.49), Vector3(0, 24.07, 6.82)], 1.46, EMERALD, COPPER)
		if rank >= 2 or i == 2:
			_culture_vial(collar, bud, bark)
			joint(J.BODY)
			if i == 2:
				box(0,19.,13.11,.63,4.28,.51,bark)
				for side in [-1,1]:
					box(1.03*side,19.67,13.11,2.73,1.19,.58,leaf,0,Vector3(0,0,side*37))
					cable([Vector3(side*1.41,23.16,10.62),Vector3(side*4.06,22.61,10.62),
						Vector3(side*4.06,16.17,10.62),Vector3(side*5.12,14.91,7.11)],.82,collar)
		else:
			for k in 3:
				box(0, 18.19 + k * 1.32, 9.49, 2.1, .67, 2.09, GOLD if k == 1 else bark, BR)
		pop()
	var count := 5 if rank < 3 else 7
	for i in count:
		# Keep a clear firing lane in front of the nozzles at every angle.
		push(Vector3.ZERO, Vector3(0, 57.0 + i * 246.0 / (count - 1), 0))
		joint(J.TRELLIS, Vector3(0, 22.87, 6.64))
		_leaf(leaf, bud, i % 2 == 1)
		pop()
	joint(J.BODY)
	mask(0, 30.86, -0.73, 12.27, 10.73, 11.65, 2.66, bark, Finish.ARMOUR)
	push(Vector3(0, 30.81, -6.56), Vector3(0, 180, 0))
	mask(0, 0, 0, 6.83, 6.91, 1.26, 1.45, GUN, FE)
	ring(0, 0, .56, 3.21, .93, 1.37, collar, BR)
	mask(0, 0, .71, 5.43, 5.43, .61, 1.3, bud, Finish.DISTILLATE)
	box(0, -.47, 1.34, .52, 2.82, .54, bark)
	for s in [-1, 1]:
		box(s * .88, .61, 1.36, 2.03, .93, .51, bark, 0, Vector3(0, 0, s * 33))
	pop()
	slab(0, 35.17, -1.16, 10.53, 4.53, 9.81, 2.34, leaf, Finish.ARMOUR)
	slab(0, 37.67, -1.16, 8.33, 1.44, 8.15, 1.92, collar, BR)
	slab(0, 38.29, -1.16, 6.82, 1.8, 6.52, 1.56, bud, Finish.DISTILLATE)
	mask(0, 28.48, 5.36, 9.18, 3.36, 2.31, .84, collar, BR)
	box(0, 28.61, 6.62, 6.62, 1.94, .37, INK)
	for k in 3:
		box((k - 1) * 1.92, 28.61, 6.84, 1.37, 1.19, .46, bud, LIT)
	for s in [-1, 1]:
		push(Vector3(s * 6.21, 31.34, -1.68), Vector3(0, s * 90, 0))
		mask(0, 0, 0, 6.78, 6.89, 1.78, 1.51, collar, BR)
		mask(0, 0, .89, 5.29, 5.43, .81, 1.17, leaf, Finish.ARMOUR)
		box(0, 0, 1.45, 2.24, 2.21, .66, HONEY, BR, Vector3(0, 0, 45))
		pop()
	if rank >= 2:
		_calyx(leaf, bud, collar)
	else:
		for i in 4:
			push(Vector3(0, 37.86, -1.16), Vector3(0, i * 90, 0))
			box(0, 1.16, 2.58, 2.88, 1.64, 1.27, GOLD, BR, Vector3(-23, 0, 0))
			pop()
	joint(J.RAM)
	var nozzles := 1 if rank == 1 else 2 if rank < 4 else 3
	for i in nozzles:
		var x := (i - (nozzles - 1) * 0.5) * 5.41
		var y := 32.96 if i != 2 else 36.02
		push(Vector3(x, y, 4.89), Vector3(-8, 0, 0))
		mask(0, 0, 1.54, 5.77, 5.77, 5.97, 1.23, GUN, FE)
		box(0, 2.92, 1.39, 2.7, .64, 4.18, bark)
		for k in 3: box(0, 3.32, .14 + k * 1.19, 2.02, .46, .57, GOLD, BR)
		ring(0, 0, 4.61, 2.53, 1.05, 2.18, collar, BR)
		ring(0, 0, 5.67, 2.02, .61, .71, GOLD, BR)
		box(0, 0, 4.72, 2.32, 2.32, 2.16, bud, LIT, Vector3(0, 0, 45))
		for s in [-1, 1]:
			link(Vector3(0, s * 2.44, 5.11), Vector3(0, s * 1.07, 7.67), 1.93, 1.12, leaf)
			box(0, s * 1.07, 7.67, 1.26, .93, 1.13, GOLD, BR)
		box(0, 0, 6.87, 1.56, 1.56, 3.14, LEMON, LIT, Vector3(0, 0, 45))
		if rank == 1:
			ring(0,0,6.67,2.47,.81,3.19,collar,BR)
			ring(0,0,8.11,2.28,.71,1.06,GOLD,BR)
			for j in 3:
				var w := 2.66-.74*j
				box(0,0,8.23+j*.96,w,w,1.26,HONEY if j<2 else LEMON,Finish.VITREOUS,Vector3(0,0,45))
			tip(Vector3(0,0,10.73))
		else:
			tip(Vector3(0, 0, 8.51))
		pop()
	if path == 1:
		for s: int in [-1, 1]:
			joint(J.EAR, Vector3(s * 6, 26, -4))
			var p := Vector3(s * 5.33, 26.28, -4.21)
			for i in 6:
				var next := Vector3(s * (9.12 + 3.41 * sin(i * 0.89)), 30.1 + i * 3.87, -6.04 + i * 0.38)
				link(p, next, 2.03, 2.21, EMERALD)
				box(next.x, next.y, next.z, 2.54, 2.56, 2.53, VIOLET, Finish.ARMOUR)
				box(next.x, next.y, next.z, 2.67, .69, 2.68, GOLD, BR)
				box(next.x + s * 1.79, next.y, next.z, 2.43, 1.69, 1.58, bud, Finish.VITREOUS, Vector3(0, 0, s * 34))
				box(next.x + s * 2.79, next.y + .96, next.z, .97, .97, .98, bud.lightened(.41), LIT)
				p = next
	elif path == 2:
		joint(J.COUNTER)
		for i in 5:
			push(Vector3.ZERO, Vector3(0, i * 72, 0))
			for k in 3:
				var radius := 3.83 - k * 0.61
				slab(0, 37.49 + k * 3.11, 7.07 + k * 0.78, radius, 2.93, radius, 0.74, GOLD if k != 1 else YELLOW, BR)
				for s in [-1, 1]:
					box(s * radius * .37, 38.26 + k * 3.11, 7.7 + k * .78, 1.36, 2.96, 1.06, HONEY, BR, Vector3(0, 0, -s * 39))
			box(0, 46.18, 9.56, 1.33, 3.43, 1.58, bud, LIT)
			pop()

func _culture_vial(collar: Color, liquid: Color, casing: Color) -> void:
	push(Vector3(0, 19.67, 10.21))
	joint(J.FLOAT)
	slab(0, 0, 0, 4.83, 7.93, 4.83, .96, liquid, Finish.DISTILLATE)
	for s in [-1, 1]:
		slab(0, s * 3.89, 0, 5.26, 1.56, 5.26, 1.15, collar, BR)
		slab(0, s * 3.12, 0, 5.14, .4, 5.14, 1.09, casing)
		box(s * 2.22, 0, 1.35, .85, 6.94, .77, GOLD, BR)
		_rivet(s * 1.4, 3.86, 2.59, .73, HONEY)
	box(0, 4.94, 0, 2.17, .94, 2.16, casing)
	box(-1.21, .82, 2.46, .43, 2.43, .23, PEARL, Finish.CRYSTAL)
	for i in 4:
		box(.92, 1.94 - i * 1.19, 2.49, .81 if i % 2 == 0 else .49, .26, .24, casing)
	joint(J.MENISCUS)
	box(0, 0, 2.49, 2.9, .36, .14, liquid.lightened(.43), LIT)
	box(-.39, .67, 2.49, .49, .52, .24, liquid.lightened(.24), Finish.CRYSTAL)
	pop()

func _calyx(leaf: Color, bud: Color, collar: Color) -> void:
	joint(J.BODY)
	slab(0, 39.11, -1.06, 5.39, 2.76, 5.37, 1.33, collar, BR)
	var petal := Color("ff8c25") if path == 0 else VIOLET if path == 1 else YELLOW
	for i in 6:
		push(Vector3(0, 39.64, -1.11), Vector3(0, i * 60.0, 0))
		joint(J.SEPALS, Vector3(0, 0, 1.91))
		push(Vector3(0, 0, 1.91), Vector3(34 if rank == 2 else 56, 0, 0))
		mask(0, 2.81, 0, 4.81, 6.71, 2.39, 1.31, leaf if rank == 2 else petal)
		mask(0, 5.84, 0.31, 4.26, 4.11, 2.43, 1.09, petal)
		box(0, 6.91, 0.39, 2.61, 2.69, 2.49, HONEY, Finish.CRYSTAL)
		box(0, 3.29, 1.37, 1.17, 4.44, .52, petal.lightened(.31))
		box(0, 4.34, -1.33, .79, 5.44, .43, HONEY, BR)
		for s in [-1, 1]:
			box(s * 1.53, 4.07, -1.2, .76, 2.93, .69, petal.lightened(.24), 0, Vector3(0, 0, s * 19))
		pop()
		var seed := Vector3(.97, 2.11 + i * .57, 5.1 + (i % 3) * .78)
		joint(J.SEED_DUST, seed)
		box(seed.x, seed.y, seed.z, 1.12, 1.44, 1.11, bud.lightened(.27), LIT)
		pop()
	if rank >= 3:
		joint(J.JEWEL, Vector3(0, 44.21, -1.11))
		slab(0, 43.74, -1.11, 5.11, 6.47, 5.16, 1.26, bud, Finish.DISTILLATE)
		slab(0, 45.66, -1.11, 5.61, .93, 5.69, 1.28, GOLD, BR)
		slab(0, 47.39, -1.11, 3.67, 2.33, 3.84, 0.89, HONEY, LIT)
		slab(0, 48.87, -1.11, 1.73, 1.73, 1.79, 0.44, HONEY, LIT)

func _leaf(leaf: Color, bud: Color, short: bool) -> void:
	var h := (0.71 if short else 1.0) + .041*rank
	push(Vector3(0, 22.87, 6.64), Vector3(29, 0, 0))
	box(0, 1.42, 0, 3.43, 4.82, 2.46, COPPER, BR)
	box(0, 6.62 * h, 0, 6.37, 10.12 * h, 2.68, Color("126842"))
	box(0, 8.77 * h, 0.38, 5.28, 9.91 * h, 2.51, leaf, Finish.ARMOUR)
	for s in [-1, 1]:
		for j in mini(rank+1,3):
			var y := (5.71+j*3.11)*h
			link(Vector3(s*1.71,y,.41), Vector3(s*(4.11-j*.47),y+2.71,.74),
				1.71,1.47,leaf.lightened(.07*j),Finish.ARMOUR)
			box(s*(4.11-j*.47),y+2.71,.74,1.11,1.41,1.11,bud,Finish.CRYSTAL)
		box(s * 2.89, 6.86 * h, .19, 1.51, 5.31 * h, 2.82, leaf)
		for j in 2:
			box(s * 1.58, (6.86 + 3.36*j) * h, 1.76, 3.31, .56, .49, bud, Finish.CRYSTAL, Vector3(0, 0, s * 43))
	box(0, 13.87 * h, 0.21, 3.55, 3.26 * h, 2.25, leaf)
	box(0, 16.12 * h, 0.15, 1.88, 2.61 * h, 1.73, bud, Finish.CRYSTAL)
	box(0, 8.19 * h, 1.52, .86, 10.77 * h, .91, bud, Finish.CRYSTAL)
	box(0, 3.4 * h, 1.86, 1.94, 1.98, .57, GOLD, BR, Vector3(0, 0, 45))
	pop()
