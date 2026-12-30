extends RefCounted
## Only visible faces are built. A cliff or a winding lane is a single draw,
## with split normals and baked contact tones at the base of each ledge.
const Blocks := preload("res://core/blocks.gd")
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var uv := PackedVector2Array()
var indices := PackedInt32Array()

func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color) -> void:
	var n := (c-a).cross(b-a).normalized()
	for p: Vector3 in [a,b,c]:
		indices.append(vertices.size())
		vertices.append(p)
		normals.append(n)
		colors.append(tint)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, shadow: float = 0.0) -> void:
	var v := vertices.size()
	var n := (d - a).cross(b - a).normalized()
	var lower := tint.darkened(shadow)
	vertices.append(a)
	vertices.append(b)
	vertices.append(c)
	vertices.append(d)
	normals.append(n)
	normals.append(n)
	normals.append(n)
	normals.append(n)
	colors.append(tint)
	colors.append(tint)
	colors.append(lower)
	colors.append(lower)
	indices.append(v)
	indices.append(v + 1)
	indices.append(v + 2)
	indices.append(v)
	indices.append(v + 2)
	indices.append(v + 3)

func top(p: Vector3, w: float, depth: float, tint: Color, shadow := 0.0) -> void:
	var x := Vector3(w * 0.5, 0, 0)
	var z := Vector3(0, 0, depth * 0.5)
	quad(p - x - z, p + x - z, p + x + z, p - x + z, tint, shadow)

func attach(parent: Node3D, title: String, mat: Material = null) -> MeshInstance3D:
	if vertices.is_empty():
		return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	if not uv.is_empty():
		arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat if mat else Blocks.material())
	var node := MeshInstance3D.new()
	node.name = title
	node.mesh = mesh
	parent.add_child(node)
	return node
