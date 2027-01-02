extends RefCounted
## Author parts in local coordinates. Identical blocks are instanced, including
## their wind and lamp parameters, and never become individual scene nodes.
static var _unit: BoxMesh
var frame := Transform3D.IDENTITY
var sway := 0.0
var glow := 0.0
var gradient := 0.065
var _transforms: Array[Transform3D] = []
var _colors := PackedColorArray()
var _effects := PackedColorArray()
var _trim: RefCounted

# Append fine relief last. MultiMesh can then draw the core alone on Low
# without allocating a second mesh, material or draw call for the accents.
func detail():
	if not _trim:
		_trim = get_script().new()
	_trim.frame = frame
	_trim.sway = sway
	_trim.glow = glow
	_trim.gradient = gradient
	return _trim

func box(p: Vector3, size: Vector3, tint: Color, basis := Basis.IDENTITY) -> void:
	_transforms.append(frame * Transform3D(basis.scaled_local(size), p))
	_colors.append(tint.srgb_to_linear())
	_effects.append(Color(sway, glow, gradient, 1.0))

func put(x: float, y: float, z: float, w: float, h: float, depth: float, tint: Color, basis := Basis.IDENTITY) -> void:
	box(Vector3(x, y, z), Vector3(w, h, depth), tint, basis)

func beam(a: Vector3, b: Vector3, w: float, h: float, tint: Color) -> void:
	var delta := b - a
	if delta.length_squared() < 0.000001:
		return
	var up := Vector3.RIGHT if absf(delta.normalized().y) > 0.99 else Vector3.UP
	box((a + b) * 0.5, Vector3(w, h, delta.length()), tint, Basis.looking_at(delta, up))

func attach(parent: Node3D, title: String, mat: Material, shadows := true) -> MultiMeshInstance3D:
	var core := _transforms.size()
	if _trim:
		_transforms.append_array(_trim._transforms)
		_colors.append_array(_trim._colors)
		_effects.append_array(_trim._effects)
		_trim = null
	if _transforms.is_empty():
		return null
	if not _unit:
		_unit = BoxMesh.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _unit
	mm.instance_count = _transforms.size()
	for i in _transforms.size():
		mm.set_instance_transform(i, _transforms[i])
		mm.set_instance_color(i, _colors[i])
		mm.set_instance_custom_data(i, _effects[i])
	var node := MultiMeshInstance3D.new()
	node.name = title
	if core < _transforms.size():
		node.set_meta("base_instances",core)
	node.multimesh = mm
	node.material_override = mat
	node.extra_cull_margin = 0.3
	if not shadows:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node
