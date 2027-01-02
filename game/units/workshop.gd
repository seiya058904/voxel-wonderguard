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

## A tapered voxel between two rectangular cuts. It retains all six flat
## faces, the original joint, fracture centre and both index streams. Face
## normals and the tangent frame follow the slope, including on a turned part.
func taper(x: float, y: float, z: float, bottom: Vector2, top: Vector2, height: float,
		color: Color, finish := Finish.LACQUER, degrees := Vector3.ZERO) -> void:
	var rotation := _frame.basis
	if degrees != Vector3.ZERO:
		rotation *= Basis.from_euler(degrees * (PI / 180.0))
	var center := _frame * Vector3(x, y, z)
	var half := rotation.y * (.5 * height)
	_cut(center-half, center+half, bottom, top, rotation, rotation, color, finish)

## Loft contiguous tapered segments along a horn, feather, tail or lock of
## hair. Two neighbouring cuts share the very same section in the bend.
## The guide controls the roll; keep it away from the direction of travel.
func plume(points: Array[Vector3], sections: Array[Vector2], colors: Array[Color],
		finish := Finish.LACQUER, guide := Vector3.BACK) -> void:
	assert(points.size() == sections.size() and not colors.is_empty())
	var prior := Basis.IDENTITY
	for i in points.size():
		var prev := maxi(0, i-1)
		var next := mini(points.size()-1, i+1)
		var axis := (points[prev].direction_to(points[i]) + points[i].direction_to(points[next])).normalized()
		var across := axis.cross(guide).normalized()
		if across.is_zero_approx():
			across = axis.cross(Vector3.RIGHT if absf(axis.x) < .95 else Vector3.UP).normalized()
		var plane := _frame.basis * Basis(across,axis,across.cross(axis))
		if i > 0:
			if plane.x.dot(prior.x)<0.:
				plane.x = -plane.x
				plane.z = -plane.z
			_cut(_frame*points[prev],_frame*points[i],sections[prev],sections[i],prior,plane,
				colors[mini(prev,colors.size()-1)],finish)
		prior = plane

func _cut(a: Vector3, b: Vector3, bottom: Vector2, top: Vector2, low: Basis, high: Basis,
		color: Color, finish: int) -> void:
	var mid := (bottom + top) * .5
	var size := Vector3(mid.x, a.distance_to(b), mid.y)
	var first := _pos.size()
	_cuboid((a+b)*.5, size, color, finish, low)
	for face in 6:
		var base := first + face * 4
		for k in 4:
			var corner: Vector3 = NORMALS[face] + U[face] * (1 if k==1 or k==2 else -1) + V[face] * (1 if k >= 2 else -1)
			var section := bottom if corner.y < 0 else top
			var point := Vector3(section.x * corner.x, 0., section.y * corner.z) * .5
			_pos[base + k] = (a+low*point if corner.y<0 else b+high*point) * STEP
		var across := _pos[base + 1] - _pos[base] + (_pos[base + 2] - _pos[base + 3])
		var rise := _pos[base + 3] - _pos[base] + (_pos[base + 2] - _pos[base + 1])
		var normal := across.cross(rise).normalized()
		var axis := across.normalized()
		for k in 4:
			_nrm[base + k] = normal
			_tangents[base + k] = Vector4(axis.x, axis.y, axis.z, 1.)

## Flat enamel or cloth bounded by pairs of left and right edges, ordered
## from bottom to top. Preserve a single vertical bevel along the entire
## inlay instead of reflecting a key light at every interior join.
func inlay(cuts: Array[Vector3], z: float, depth: float, color: Color, finish: int) -> void:
	var height := cuts[-1].y - cuts[0].y
	var left:=cuts[0].x
	var right:=cuts[0].z
	for cut in cuts:
		left=minf(left,cut.x)
		right=maxf(right,cut.z)
	var width:=right-left
	for i in range(1,cuts.size()):
		var a:=cuts[i-1]
		var b:=cuts[i]
		assert(a.z>a.x and b.z>b.x and b.y>a.y)
		var center_a:=_frame*Vector3(.5*(a.x+a.z),a.y,z)
		var center_b:=_frame*Vector3(.5*(b.x+b.z),b.y,z)
		var first:=_face.size()
		_cut(center_a,center_b,Vector2(a.z-a.x,depth),Vector2(b.z-b.x,depth),
			_frame.basis,_frame.basis,color,finish)
		var dims:=(clampi(roundi(height*4.),1,255)<<24)|(clampi(roundi(width*4.),1,255)<<16)
		for j in range(first+16,first+24):
			var cut:=a if j%4<2 else b
			var x:=cut.z if (j%4==1 or j%4==2)==(j<first+20) else cut.x
			var u:=roundi((x-left)*255./width)
			var v:=roundi((cut.y-cuts[0].y)*255./height)
			_face[j]=dims|(v<<8)|(u if j<first+20 else 255-u)

## Align the two cuts with the endpoints of a tooth, feather or strut.
func wedge(a: Vector3, b: Vector3, heel: Vector2, point: Vector2, color: Color,
		finish := Finish.LACQUER, up := Vector3.UP) -> void:
	along(a, b, up)
	taper(0, 0, 0, heel, point, a.distance_to(b), color, finish, Vector3(90, 0, 0))
	pop()

## Thin folded cloth, membranes and cut paper. Supply the boundary in
## order. Coincident last corners form a point with a tiny closed edge.
func panel(a: Vector3, b: Vector3, c: Vector3, d: Vector3, thickness: float,
		color: Color, finish := Finish.LACQUER) -> void:
	var low := a.direction_to(b)
	var high := d.direction_to(c) if c != d else low
	var travel := c+d-a-b
	var n0 := low.cross(travel).normalized()
	var n1 := high.cross(travel).normalized()
	assert(not n0.is_zero_approx() and not n1.is_zero_approx())
	_cut(_frame*((a+b)*.5),_frame*((c+d)*.5),Vector2(a.distance_to(b),thickness),
		Vector2(maxf(.081,c.distance_to(d)),thickness),
		_frame.basis*Basis(low,n0.cross(low),n0),_frame.basis*Basis(high,n1.cross(high),n1),color,finish)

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

## Bevelled staves for a tapered, hollow drum. Keep the wall thickness
## constant as the chord shrinks so the inner faces overlap at each seam.
func casing(low: float, high: float, heel: float, lip: float, wall: float,
		color: Color, finish := Finish.LACQUER, sides := 12) -> void:
	var widths := Vector2(heel, lip) * (2.0 * tan(PI / sides))
	for i in sides:
		var plane := _frame.basis * Basis(Vector3.UP, TAU * i / sides)
		var a := _frame.origin + plane * Vector3(0, low, heel-wall*.5)
		var b := _frame.origin + plane * Vector3(0, high, lip-wall*.5)
		_cut(a, b, Vector2(widths.x, wall), Vector2(widths.y, wall),
				plane, plane, color, finish)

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
