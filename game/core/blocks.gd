extends RefCounted
## Build an immutable mesh snapshot of many boxes. Public colours are sRGB.
## Corners are intentionally split so edges stay perfectly flat under specular light.
const NORMALS = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]
const U = [Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]
const V = [Vector3.BACK, Vector3.BACK, Vector3.RIGHT, Vector3.RIGHT, Vector3.UP, Vector3.UP]
var _pos := PackedVector3Array()
var _nrm := PackedVector3Array()
var _col := PackedColorArray()
var _idx := PackedInt32Array()
static var _primary: StandardMaterial3D

static func material() -> StandardMaterial3D:
	if not _primary:
		_primary = StandardMaterial3D.new()
		_primary.vertex_color_use_as_albedo = true
		_primary.vertex_color_is_srgb = true
		_primary.roughness = 0.79
		_primary.metallic_specular = 0.32
	return _primary

func add(c: Vector3, size: Vector3, tint: Color, rot: Basis = Basis.IDENTITY) -> void:
	var half := size * 0.5
	for i in 6:
		var n: Vector3 = rot * NORMALS[i]
		var a: Vector3 = c + rot * (NORMALS[i] * half)
		var u: Vector3 = rot * (U[i] * half)
		var v: Vector3 = rot * (V[i] * half)
		var base := _pos.size()
		_pos.push_back(a-u-v)
		_pos.push_back(a+u-v)
		_pos.push_back(a+u+v)
		_pos.push_back(a-u+v)
		for j in 4:
			_nrm.push_back(n)
			_col.push_back(tint)
		_idx.push_back(base)
		_idx.push_back(base+2)
		_idx.push_back(base+1)
		_idx.push_back(base)
		_idx.push_back(base+3)
		_idx.push_back(base+2)

func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	if _pos.is_empty(): return m
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = _pos
	data[Mesh.ARRAY_NORMAL] = _nrm
	data[Mesh.ARRAY_COLOR] = _col
	data[Mesh.ARRAY_INDEX] = _idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	m.surface_set_material(0, material())
	return m

func attach(parent: Node3D, mat: Material = null) -> MeshInstance3D:
	var model := MeshInstance3D.new()
	model.mesh = mesh()
	if mat: model.material_override = mat
	parent.add_child(model)
	return model
