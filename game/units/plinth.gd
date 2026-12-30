extends "res://core/blocks.gd"
## Concentric lacquer, enamel and brass inlays. All steps, ticks and castellated
## rims share one vertex-coloured surface. No scene materials or textures.
const INK := Color("101c31")
const LAPIS := Color("1c344c")
const BLUE := Color("2e5164")
const GREY := Color("486d7c")
const BRONZE := Color("92563c")
const GOLD := Color("f4b85a")
const PEARL := Color("ffe7b1")
const LIGHT := Color("62cde1")

func _disk(radius: float, top: float, height: float, tint: Color, steps := 18) -> void:
	var step := radius * 2.0 / steps
	for row in steps:
		var z := (row + .5) * step - radius
		var half := step * maxf(1., roundf(sqrt(maxf(.0, radius * radius - z * z)) / step))
		var c := tint.lightened(.008 if row % 3 == 1 else .0)
		add(Vector3(0, top - height * .5, z), Vector3(2.0 * half, height, step), c)

func _polar(angle: float, radius: float, y: float, tangent: float, height: float, depth: float, tint: Color) -> void:
	var base := Basis(Vector3.UP, angle)
	add(base * Vector3(0, y, radius), Vector3(tangent, height, depth), tint, base)

func _rail(radius: float, y: float, width: float, tint: Color, pieces := 32) -> void:
	var span := (2. * radius + width) * tan(PI / pieces)
	for i in pieces:
		_polar(TAU * i / pieces, radius, y, span, .003, width, tint)

func stand(parent: Node3D) -> void:
	_disk(.89, -.212, .037, INK)
	_disk(.93, -.178, .035, BRONZE)
	_disk(.944, -.148, .031, GOLD)
	_disk(.953, -.081, .068, LAPIS)
	_disk(.926, -.056, .026, INK)
	_disk(.95, -.028, .029, GREY)
	_disk(.92, .0, .029, BLUE)
	_rail(.827, .0021, .018, BRONZE)
	_rail(.802, .0021, .011, GOLD)
	_rail(.602, .0021, .008, GREY)
	for i in 48:
		var a := i * TAU / 48.
		if i % 6 == 0:
			_polar(a, .789, .005, .095, .006, .061, INK)
			_polar(a, .785, .010, .056, .007, .044, GOLD)
			_polar(a, .75, .009, .029, .007, .029, PEARL)
			_polar(a, .962, -.11, .091, .072, .113, BRONZE)
			_polar(a, .973, -.103, .072, .047, .116, GOLD)
			_polar(a, .991, -.103, .032, .026, .09, LAPIS)
		elif i % 2 == 0:
			_polar(a, .775, .004, .033, .005, .025, LIGHT)
		else:
			_polar(a, .756, .004, .017, .005, .019, GREY)
		if i % 6 == 3:
			_polar(a, .954, -.111, .18, .041, .057, INK)
			_polar(a, .959, -.108, .123, .018, .061, LIGHT)
	attach(parent)

func arena(parent: Node3D) -> void:
	# The presentation viewport is opaque so additive battle particles remain
	# luminous. A low-key surround keeps bright silhouettes legible while orbiting.
	add(Vector3(0,-.59,0), Vector3(24,.24,24), Color("0e2134"))
	_disk(2., -.33, .151, Color("11293e"), 36)
	_disk(1.57, -.306, .028, Color("162e43"), 42)
	_disk(1.27, -.273, .034, Color("193348"), 40)
	for i in 32:
		var a := i * TAU / 32.
		var r := 1.15 + .012 * float((i * 7) % 5)
		_polar(a, r, -.172, .136, .201, .171, INK)
		_polar(a, r, -.095, .127, .062, .15, Color("254359"))
		_polar(a, r, -.062, .061, .006, .018, LIGHT if i % 4 == 0 else GREY)
	_disk(1.016, -.237, .049, BRONZE, 40)
	_disk(1.03, -.204, .034, GOLD, 40)
	_disk(1.036, -.094, .112, INK, 40)
	_disk(1.024, -.061, .034, GREY, 40)
	_disk(1., -.034, .031, Color("294b5d"), 40)
	_rail(.962, -.031, .013, LAPIS, 48)
	_rail(.934, -.031, .006, GOLD, 48)
	_rail(.815, -.031, .012, Color("325568"), 48)
	_rail(.628, -.031, .005, Color("385b6f"), 48)
	_rail(.502, -.031, .004, LAPIS, 48)
	_rail(.32, -.031, .005, Color("385b6f"), 48)
	for i in 64:
		var a := TAU * i / 64.
		if i % 4 == 0:
			_polar(a, .906, -.025, .045, .007, .038, LAPIS)
			_polar(a, .906, -.018, .029, .009, .026, LIGHT if i % 8 == 0 else GOLD)
			_polar(a, .869, -.022, .011, .006, .051, Color("7b956e"))
			_polar(a, .717, -.03, .004, .005, .133, Color("35566a"))
			_polar(a, .57, -.026, .012, .005, .026, Color("466d7c"))
		elif i % 2:
			_polar(a, .911, -.028, .007, .004, .021, Color("4e7f8f"))
		else:
			_polar(a, .904, -.028, .008, .004, .039, GREY)
	attach(parent)
