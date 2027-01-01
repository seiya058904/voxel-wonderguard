extends "res://core/blocks.gd"
## Art coordinates are 5 cm per step, with +Z towards the face of the toy.
## A complete model, including the animated components, is one indexed surface.

const STEP := 0.05
enum Finish { LACQUER, BRASS, LIGHT, HOT, EYE, PLUSH, CRYSTAL, IRON,
	JELLY, NEBULA, TOFFEE, PORCELAIN, SOLAR, VITREOUS, ARMOUR, HORIZON, DISTILLATE }

const INK := Color("202039")
const DARK := Color("352938")
const SHADOW := Color("533141")
const WOOD := Color("8c4331")
const CEDAR := Color("bc6035")
const OAK := Color("e4954b")
const COPPER := Color("b26035")
const GOLD := Color("ef9f37")
const HONEY := Color("ffd168")
const IVORY := Color("ffefbf")
const PEARL := Color("fff9de")
const BLUE_STEEL := Color("3a4960")
const STEEL := Color("73879c")
const CHROME := Color("a9c6cf")
const COAL := Color("19243a")
const FIRE := Color("ff712f")
const LEMON := Color("fff5a7")

var _part := Vector2.ZERO
var _anchor_xz := Vector2.ZERO
var _tags := PackedVector2Array()
var _pivots := PackedVector2Array()
var _tangents := PackedVector4Array()
var _face := PackedInt32Array()
# Reuse a whole box of identical attributes instead of building it corner by corner.
var _box_uv := PackedVector2Array()
var _box_bytes := PackedInt32Array()
var _detail_start := 0
var _distant := PackedInt32Array()
var _breakable := false
var _centres := PackedInt32Array()
var _frame := Transform3D.IDENTITY
var _frames: Array[Transform3D] = []
var ports := PackedVector3Array()
var sockets := PackedVector4Array()

func joint(id: int, pivot := Vector3.ZERO) -> void:
	var point := (_frame * pivot) * STEP
	_part = Vector2(id, point.y)
	_anchor_xz = Vector2(point.x, point.z)

func push(origin: Vector3, angles := Vector3.ZERO) -> void:
	_frames.push_back(_frame)
	_frame = _frame * Transform3D(Basis.from_euler(angles * (PI / 180.0)), origin)

## Align a stack of cuboids with a segment, keeping local +Z on its centreline.
func along(a: Vector3, b: Vector3, up := Vector3.UP) -> void:
	_frames.push_back(_frame)
	var delta := (b - a).normalized()
	if absf(delta.dot(up)) > 0.997:
		up = Vector3.BACK if absf(delta.z) < 0.99 else Vector3.RIGHT
	_frame = _frame * Transform3D(Basis.looking_at(delta, up, true), (a + b) * 0.5)

func pop() -> void:
	_frame = _frames.pop_back()

## Record the active joint, even inside a rotated barrel frame. A terminal
## lens can replace the emitter underneath it on the same tower.
func tip(point: Vector3, replace := false) -> void:
	if replace:
		ports.clear()
		sockets.clear()
	ports.append((_frame * point) * STEP)
	sockets.append(Vector4(_anchor_xz.x, _part.y, _anchor_xz.y, _part.x))

func box(x: float, y: float, z: float, w: float, h: float, d: float,
		color: Color, finish := Finish.LACQUER, degrees := Vector3.ZERO) -> void:
	var rotation := _frame.basis
	if degrees != Vector3.ZERO:
		rotation *= Basis.from_euler(degrees * (PI / 180.0))
	_cuboid(_frame * Vector3(x, y, z), Vector3(w, h, d), color, finish, rotation)

func _cuboid(center: Vector3, extent: Vector3, color: Color, finish: int, rotation: Basis) -> void:
	color.a = finish / 16.0
	# A second index stream reuses all vertex and joint data. At board scale
	# omit only small trim, retaining eyes, lights, cables and anything structural.
	add(center * STEP, extent * STEP, color, rotation)
	var first := _idx.size() - 36
	var longest := maxf(extent.x, maxf(extent.y, extent.z))
	if longest <= 1.86 and extent.x * extent.y * extent.z <= 1.6 and finish in [Finish.LACQUER, Finish.BRASS, Finish.IRON, Finish.ARMOUR]:
		if first > _detail_start:
			_distant.append_array(_idx.slice(_detail_start, first))
		_detail_start = _idx.size()
	elif not _breakable and _part.x <= 2.0 and rotation.y.y > .99999:
		# The base, bearing and body can yaw but never pitch. At board
		# distance their -Y faces always face away from the overhead camera.
		# Blocks.add places these six indices after +X, -X and +Y.
		_distant.append_array(_idx.slice(_detail_start, first + 18))
		_detail_start = first + 24
	if _box_uv.is_empty():
		_box_uv.resize(24)
		_box_bytes.resize(24)
	_box_uv.fill(_part)
	_tags.append_array(_box_uv)
	_box_uv.fill(_anchor_xz)
	_pivots.append_array(_box_uv)
	# RGBA8 custom channels are stored in little-endian order on Windows and wasm.
	if _breakable:
		var cx := clampi(roundi(center.x * 2) + 128, 0, 255)
		var cy := clampi(roundi(center.y * 2) + 8, 0, 255)
		var cz := clampi(roundi(center.z * 2) + 128, 0, 255)
		var seed_byte := (roundi(_pos.size() / 24.0) * 113 + 57) & 255
		_box_bytes.fill(cx | (cy << 8) | (cz << 16) | (seed_byte << 24))
		_centres.append_array(_box_bytes)
	for i in 6:
		var axis: Vector3 = rotation * U[i]
		var tangent := Vector4(axis.x, axis.y, axis.z, 1.)
		var width := clampi(roundi(absf(extent.dot(U[i])) * 4.0), 1, 255)
		var height := clampi(roundi(absf(extent.dot(V[i])) * 4.0), 1, 255)
		var dims := (width << 16) | (height << 24)
		_tangents.append(tangent)
		_tangents.append(tangent)
		_tangents.append(tangent)
		_tangents.append(tangent)
		_face.append(dims)
		_face.append(dims | 0x00ff)
		_face.append(dims | 0xffff)
		_face.append(dims | 0xff00)

## Three box slices for a stepped horizontal plate or upright mask.
func slab(x: float, y: float, z: float, w: float, h: float, d: float,
		cut: float, color: Color, finish := Finish.LACQUER) -> void:
	box(x, y, z, w - cut * 2.0, h, d, color, finish)
	for s in [-1.0, 1.0]:
		box(x + s * (w - cut) * 0.5, y, z, cut, h, d - cut * 2.0, color, finish)

func mask(x: float, y: float, z: float, w: float, h: float, d: float,
		cut: float, color: Color, finish := Finish.LACQUER) -> void:
	box(x, y, z, w, h - cut * 2.0, d, color, finish)
	for s in [-1.0, 1.0]:
		box(x, y + s * (h - cut) * 0.5, z, w - cut * 2.0, cut, d, color, finish)

func link(a: Vector3, b: Vector3, width: float, height: float,
		color: Color, finish := Finish.LACQUER) -> void:
	var delta := b - a
	var guide := Vector3.UP if absf(delta.normalized().y) < 0.98 else Vector3.BACK
	var rotation := _frame.basis * Basis.looking_at(delta, guide, true)
	_cuboid(_frame * ((a + b) * 0.5), Vector3(width, height, delta.length()), color, finish, rotation)

## A faceted rim around +Z. These are individual, square-cut segments of one mesh.
func ring(x: float, y: float, z: float, r: float, width: float, depth: float,
		color: Color, finish := Finish.LACQUER, sides := 8, phase := 0.0) -> void:
	var chord := 2.0 * r * tan(PI / sides) + 0.04
	for i in sides:
		var a := TAU * i / sides + phase
		box(x + sin(a) * r, y + cos(a) * r, z, chord, width, depth,
			color, finish, Vector3(0, 0, -rad_to_deg(a)))

func cable(points: Array[Vector3], gauge: float, color: Color, clamp_color := COAL) -> void:
	for i in points.size():
		if i > 0:
			link(points[i - 1], points[i], gauge, gauge, color, Finish.BRASS)
		var size := gauge * (1.52 if i == 0 or i == points.size() - 1 else 1.18)
		var v := points[i]
		box(v.x, v.y, v.z, size, size, size, clamp_color, Finish.IRON)

## Pixel motifs remain real geometry. Coalesce horizontal runs for cloth, crests and eyes.
func motif(rows: Array, center: Vector3, pixel: float, depth: float,
		color: Color, finish := Finish.LACQUER) -> void:
	for y in rows.size():
		var row: String = rows[y]
		var start := -1
		for x in row.length() + 1:
			if x < row.length() and row[x] != ".":
				if start == -1: start = x
			elif start != -1:
				var px := center.x + (start + x - row.length()) * 0.5 * pixel
				var py := center.y + ((rows.size() - 1) * 0.5 - y) * pixel
				box(px, py, center.z, (x - start) * pixel, pixel, depth, color, finish)
				start = -1

func strip(points: Array[Vector3], width: float, height: float, color: Color,
		finish := Finish.LACQUER, taper := 1.0) -> void:
	for i in range(1, points.size()):
		var amount := lerpf(1.0, taper, float(i - 1) / maxi(1, points.size() - 2))
		var delta := (points[i] - points[i - 1]).normalized() * minf(width, height) * 0.15
		link(points[i - 1] - delta, points[i] + delta, width * amount, height * amount, color, finish)

func bake(surface: Material) -> ArrayMesh:
	var result := ArrayMesh.new()
	var geometry := []
	geometry.resize(Mesh.ARRAY_MAX)
	geometry[Mesh.ARRAY_VERTEX] = _pos
	geometry[Mesh.ARRAY_NORMAL] = _nrm
	geometry[Mesh.ARRAY_COLOR] = _col
	geometry[Mesh.ARRAY_INDEX] = _idx
	geometry[Mesh.ARRAY_TEX_UV] = _tags
	geometry[Mesh.ARRAY_TEX_UV2] = _pivots
	geometry[Mesh.ARRAY_TANGENT] = _tangents.to_byte_array().to_float32_array()
	geometry[Mesh.ARRAY_CUSTOM0] = _face.to_byte_array()
	var flags := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	if _breakable:
		geometry[Mesh.ARRAY_CUSTOM1] = _centres.to_byte_array()
		flags |= Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	var lods := {}
	if _detail_start > 0:
		var indices := _distant.duplicate()
		indices.append_array(_idx.slice(_detail_start))
		if indices.size() < _idx.size() * .97 and indices.size() > _idx.size() * .5:
			lods[.018] = indices
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, geometry, [], lods, flags)
	result.surface_set_material(0, surface)
	return result
