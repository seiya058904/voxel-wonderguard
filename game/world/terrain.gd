extends RefCounted
## Slab tops, exposed escarpments and slightly chamfered individual paving stones.
const Faces := preload("res://world/faces.gd")
const Voxels := preload("res://world/voxels.gd")
const Layout := preload("res://world/layout.gd")
const Quay := preload("res://world/quay.gdshader")

const SIDES := [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const ROCKS := [Color("827689"), Color("86818c"), Color("70687f"), Color("939094"), Color("847888")]
const CANYON := [Color("86666d"), Color("a98577"), Color("80616c"), Color("ba9385"), Color("897576")]
const GLACIER := [Color("3587c9"), Color("4b9de0"), Color("3765a8"), Color("619dd4"), Color("337abe")]

var land: Layout
var rng := RandomNumberGenerator.new()
var cliff := Faces.new()
var rock := Voxels.new()
var moss := Voxels.new()
var fringe := Voxels.new()
var paving := Faces.new()
var supports := Voxels.new()
var normals := PackedVector2Array()
var lamps := PackedVector3Array()
var palette: Array
var trailing: MultiMeshInstance3D
var tendrils: MultiMeshInstance3D

func build(host: Node3D, layout: Layout, mat: Material, ground: Material) -> PackedVector3Array:
	land = layout
	palette = [ROCKS, CANYON, GLACIER][land.map_id]
	rng.seed = 751763 + land.map_id
	for iz in range(-Layout.EXTENT.y, Layout.EXTENT.y):
		for ix in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			var h := land.tile(ix, iz)
			if h == Layout.VOID:
				continue
			var p := Layout.centre(ix, iz)
			var centre := Vector3(p.x, h, p.y)
			var grass := _turf(p)
			if h == 0 and land.map_id == 1 and _plaza(p):
				var tile:=Color("955e51").lerp(Color("f0b27d"),rng.randf_range(.26,.87))
				var patch := .56+.21*sin(.83*p.x-.56*p.y)+.129*cos(1.2*p.y+.76*p.x)
				var stone:=Color("926962").lerp(Color("d1a47c"),patch)
				var d := land.road2_at(ix,iz)
				grass=tile.lerp(stone,smoothstep(.74,1.663,d)*(.43+.246*sin(p.y*1.71+p.x)))
			var channel := h == Layout.BED or land.headwater(p) > 0.0
			var shadow := 0.0
			for d: Vector2i in SIDES:
				var h2 := land.tile(ix + d.x, iz + d.y)
				if h2 < h:
					_wall(centre, Vector3(d.x, 0, d.y), h2, grass, channel)
				elif h2 > h:
					shadow += minf(0.085, (h2 - h) * 0.12)
			var face := grass.darkened(shadow)
			if channel:
				face = Color("175274").lerp(Color("359a9b"), rng.randf())
			if land.map_id == 1:
				if h==0. and not _plaza(p):
					var fringe:=Color("924039").lerp(Color("bd8559"),.517+.281*sin(p.x*1.78+p.y))
					face=face.lerp(fringe,.467)
				# Contact shade follows the real foot of the elevated causeway.
				face = face.darkened(.519*(1.-smoothstep(.589,1.541,land.road2_at(ix,iz))))
			if not channel and land.map_id==2:
				var r:=land.road2_at(ix,iz)
				face=face.lerp(Color("394d87"),.47*(1.-smoothstep(.447,2.383,r)))
			if not channel and land.map_id==0:
				var verge := 1.0-smoothstep(0.85,1.813,land.road2_at(ix,iz))
				face = face.lerp(Color("416027"),verge*0.253)
				for prop in land.props:
					var d := Vector2(prop.x,prop.y).distance_squared_to(p)/(prop.z*prop.z)
					if d < 1.586:
						face = face.lerp(Color("365327"),0.474*(1.0-smoothstep(0.149,1.586,d)))
			cliff.top(centre, Layout.CELL, Layout.CELL, face, 0.011)
	_lane()
	cliff.attach(host, "Terraces", ground)
	rock.attach(host, "Basalt", mat)
	trailing = moss.attach(host, "Trailing moss", mat)
	tendrils = fringe.attach(host, "Fine tendrils", mat, false)
	var lane_material: ShaderMaterial
	if land.map_id == 2:
		_bake_quay()
		lane_material = ShaderMaterial.new()
		lane_material.shader = Quay
	paving.attach(host, "Hand-cut lane", lane_material)
	supports.attach(host, "Skyway foundations", mat)
	return lamps

func _bake_quay() -> void:
	# Cache repeated paver corners while baking the static points of light.
	var radiance := {}
	for p: Vector3 in paving.vertices:
		var at := Vector3(snappedf(p.x, 0.033),0,snappedf(p.z,0.033))
		if not radiance.has(at):
			var d := 3.0
			for lamp in lamps:
				d = minf(d, at.distance_squared_to(lamp))
			radiance[at] = exp(-d * 2.287)
		paving.uv.append(Vector2(radiance[at],0))

func _plaza(p: Vector2) -> bool:
	return (p.x > -9.5 and p.x < 6.0 and p.y < 5.25 and p.y > -4.53) or (p.x > 8.0 and p.x < 12.0 and absf(p.y) < 3.38)

func _turf(p: Vector2) -> Color:
	# Local grid clusters dominate individual tile variation. The centre of the
	# battlefield stays bright and calm, the damp edges turn darker and cooler.
	var patch := sin(p.x * 0.93 + 0.6 * sin(p.y * 1.83)) * cos(p.y * 0.89 - p.x * 0.2)
	patch += 0.3 * sin(p.x * 0.47 + p.y * 0.9)
	var t := clampf(0.56 + 0.21 * patch + rng.randf_range(-0.115, 0.115), 0, 1)
	match land.map_id:
		1: return Color("91582e").lerp(Color("dc9240"), t)
		2: return Color("b3c4ef").lerp(Color("fbfcff"), t)
	return Color("44812e").lerp(Color("a2c937"), t)

func _wall(p: Vector3, n: Vector3, other: float, grass: Color, channel: bool) -> void:
	var edge := p + n * Layout.CELL * 0.5
	var span := Vector3(n.z, 0, -n.x) * (Layout.CELL * 0.5)
	var ledge := other == Layout.VOID
	var bottom := rng.randf_range(-4.1, -2.45) if ledge else other
	if ledge and land.map_id == 1:
		bottom = rng.randf_range(-13.88, -11.41)
	var top := p.y
	var stone: Color = palette[rng.randi() % palette.size()]
	var inner := land.map_id == 1 and _plaza(Vector2(p.x, p.z))
	if ledge and not channel and land.map_id != 2 and not inner:
		_outcrop(edge, n, span, grass)
	if land.map_id==0 and not channel and p.y>=0 and p.y-bottom>.49:
		_weathered_rim(edge,n,span,grass,stone)
	if ledge and inner:
		rock.box(edge + n * 0.031 + Vector3.DOWN * 0.123,
			span.abs() * 1.967 + n.abs() * 0.19 + Vector3.UP * 0.24, Color("b89078"))
		rock.box(edge + n * 0.056 + Vector3.DOWN * 0.246,
			span.abs() * 2.0 + n.abs() * 0.116 + Vector3.UP * 0.056, Color("825544"))
	if not channel:
		var lip := minf(top - bottom, rng.randf_range(0.085, 0.19))
		var cap := edge + n * 0.022 + Vector3.DOWN * lip * 0.5
		var dim := span.abs() * 2.0 + n.abs() * 0.075 + Vector3.UP * lip
		if not inner:
			rock.box(cap, dim, grass.darkened(0.045))
		if not inner and top - bottom > 0.49 and rng.randf() < (0.36 if land.map_id != 1 else 0.143):
			_vine(cap, n, span, top - bottom, grass)
	var a := edge - span
	var b := edge + span
	while top - bottom > 0.001:
		var next := maxf(bottom, top - rng.randf_range(0.42, 1.65))
		a.y = top
		b.y = top
		var offset := Vector3.DOWN * (top - next)
		cliff.quad(a, b, b + offset, a + offset, stone, 0.08)
		top = next
		stone = stone.lerp(palette[rng.randi() % palette.size()], 0.68).darkened(0.07)
	if p.y - bottom > 0.55 and not channel:
		var depth := rng.randf_range(0.07, 0.25)
		var cap_y := p.y - rng.randf_range(0.27, 0.72)
		var end_y := bottom - (rng.randf_range(0.2, 0.75) if ledge else 0.015)
		if land.map_id == 1:
			end_y = maxf(end_y, minf(-2.93, cap_y - 1.23))
		if cap_y > end_y:
			var mid := edge + n * depth * 0.36 + span * rng.randf_range(-0.25, 0.25)
			mid.y = (cap_y + end_y) * 0.5
			var dims := span.abs() * rng.randf_range(1.13, 1.65) + Vector3.UP * (cap_y - end_y) + n.abs() * depth
			rock.box(mid, dims, palette[rng.randi() % palette.size()])
			if cap_y > Layout.WATER and p.y >= 0 and rng.randf() < 0.42:
				mid.y = cap_y + 0.021
				dims.y = 0.054
				rock.box(mid, dims * Vector3(1.03, 1.0, 1.03), grass.darkened(0.13))

func _weathered_rim(at: Vector3,n: Vector3,span: Vector3,grass: Color,stone: Color) -> void:
	# Individual chunks of warm limestone break through the turf. Capstones,
	# fine splits and clustered moss give a readable scale to the cliff.
	var site := Vector2(at.x,at.z)
	if land.road_distance_squared(site)<1.28:
		return
	if Layout.mill_deck_height(site,.52)!=Layout.VOID:
		return
	var noise := at.x*18.739+at.z*3.818+at.y*5.447+n.x*7.919
	var t := .5+.5*sin(noise)
	if t<.514:
		return
	var vein := .5+.5*cos(noise*2.919)
	var width := 1.033+.711*vein
	var point := at-n*(.056+.093*t)+span*(.289*cos(noise))
	var h := .084+.141*t+.111*vein
	var extent := span.abs()*width+n.abs()*(.211+.227*vein)
	var warm := stone.lerp(Color("c7b399"),.377+.452*vein)
	rock.box(point+Vector3.UP*.061,extent+Vector3.UP*h,warm)
	if vein>.337:
		rock.box(point+Vector3.UP*(.051+h*.521),extent*.819+Vector3.UP*.047,warm.lightened(.124))
	rock.box(point+span*.579+Vector3.DOWN*.008,extent*.521+Vector3.UP*(h*.691),stone)
	if t>.874:
		rock.box(point+Vector3.UP*(h*.509+.091)+span*.217,
			extent*.521+Vector3.UP*.053,grass.lerp(Color("aac33e"),.468))
	for j in 4:
		var y := .024+.039*cos(2.866*j+noise)
		var scatter := span*(.89*sin(noise+j*3.478))+n*.036
		var offset := at+scatter+Vector3.UP*y
		var color := grass.lerp(Color("b3d443"),t*.613)
		moss.sway = .007
		moss.box(offset,Vector3(.124,.138,.111),color)
		fringe.sway = moss.sway
		fringe.box(offset+Vector3(0,.063,.019),Vector3(.083,.076,.081),color.lightened(.118))
	moss.sway = 0.

func _outcrop(edge: Vector3, n: Vector3, span: Vector3, grass: Color) -> void:
	var along := edge.x if absf(n.z) > 0.5 else edge.z
	var formation := sin(along * 1.38 + 0.9) * 0.5 + 0.5
	var width := span.abs() * rng.randf_range(2.1, 2.68)
	var depth := 0.192 + formation * rng.randf_range(0.214, 0.692)
	var top := edge.y - 0.167 - 0.58 * formation - rng.randf_range(0.0, 0.69)
	var rockline := edge + n * depth * 0.461
	var end := -3.68 - sin(along * 0.862) * 0.607 - rng.randf_range(0.0, 0.71)
	var dim := width + n.abs() * depth * 1.174
	# Hang a second, heavier layer of rock behind the narrow spires. Its
	# undulating underside keeps the silhouette intact as the camera turns.
	var inner := edge - n * 0.493
	var roof := minf(edge.y, 0.0) - 0.185
	inner.y = (end - 0.185 + roof) * 0.5
	var core := width * 1.07 + n.abs() * 0.78 + Vector3.UP * (roof - end + 0.185)
	rock.box(inner, core, Color("554963").lerp(Color("6f6076"), formation))
	var stop := maxf(end + 0.444, top - rng.randf_range(0.57, 1.89))
	if stop >= top:
		return
	var b: Color = palette[rng.randi() % palette.size()]
	rockline.y = (top + stop) * 0.5
	rock.box(rockline, dim + Vector3.UP * (top - stop), b)
	rockline.y = (stop + end) * 0.5
	rock.box(rockline - n * 0.084, dim * 0.893 + Vector3.UP * (stop - end), b.darkened(0.231))
	if land.map_id == 0:
		_split_basalt(rockline,n,span,depth,b,grass,top,stop,end)
	if rng.randf() < 0.71:
		rockline.y = top + 0.043
		rock.box(rockline, dim * 1.039 + Vector3.UP * 0.132, grass.darkened(0.084))
		var tip := rockline + n * depth * 0.632
		_ivy(tip, span, n, grass)
	if rng.randf() < 0.371:
		var tip := edge + n * 0.101
		_ivy(tip, span, n, grass.lightened(0.02))

func _split_basalt(p: Vector3, n: Vector3, span: Vector3, depth: float, stone: Color,
	grass: Color, top: float, shelf: float, bottom: float) -> void:
	# Shallow fracture planes break the long faces. Use the same local rhythm
	# for the mineral bands, the ledges and the blocks left under each shelf.
	var seed := p.x*2.643+p.z*4.317
	var k := 0.5+0.5*sin(seed)
	var lip := p+n*(depth*0.589)
	var edge := span.abs()*1.915+n.abs()*0.112
	lip.y = shelf+0.108
	rock.box(lip,edge+Vector3.UP*0.172,stone.lightened(0.062))
	rock.box(lip+Vector3.DOWN*0.079+n*0.024,edge*0.919+Vector3.UP*0.046,stone.darkened(0.281))
	for i in 3:
		var u := 0.5+0.5*sin(seed*6.188+i*1.39)
		var key := 0.5+0.5*cos(seed*3.738+i)
		var cap := lerpf(bottom+0.222,top-0.133,u)
		var h := 0.09+key*0.137
		var pos := lip+span*((i-1)*0.716)
		pos.y = cap-h*0.5
		var dims := span.abs()*(0.416+k*0.374)+n.abs()*(0.179+u*0.143)
		var shade := stone.lerp(Color("89879f"),0.222).darkened(0.192*(1.0-u))
		rock.box(pos-n*0.086,dims+Vector3.UP*h,shade)
		if k>0.581 and i==1:
			rock.box(pos+Vector3.UP*h*0.588-n*0.094,dims+Vector3.UP*0.063,grass.darkened(0.262))
	var length := 0.391+0.639*k
	var foot := p-n*(0.085+depth*0.26)
	foot.y = bottom-0.14
	rock.box(foot,span.abs()*1.28+n.abs()*0.211+Vector3.UP*length,stone.darkened(0.311))

func _ivy(tip: Vector3, span: Vector3, n: Vector3, grass: Color) -> void:
	var branches := rng.randi_range(1, 3)
	var count := rng.randi_range(4, 14)
	var shadow := grass.lerp(Color("834024") if land.map_id == 1 else Color("315e2d"), 0.622)
	for k in branches:
		# Keep a full-length strand per root at every level. The other
		# strands and sub-pixel leaf glints share a separate detail pass.
		var vine := moss if k==0 else fringe
		var p := tip + span * rng.randf_range(-0.75, 0.75)
		var size := maxi(count - rng.randi_range(0, 5), 3)
		for j in size:
			vine.sway = 0.0028 * j
			var w := rng.randf_range(0.088, 0.162) * (1.06 - 0.39 * j / size)
			p += Vector3.DOWN * 0.118 + span * rng.randf_range(-0.215, 0.211)
			vine.box(p, Vector3(w, 0.174, w), grass.lerp(shadow, rng.randf_range(0.06, 0.72)))
			if j % 2 == 0:
				var leaf := p + n * 0.025 + span * (0.399 if j % 4 == 0 else -0.419)
				if land.map_id==0:
					leaf = p.lerp(leaf,.727)
				fringe.sway = vine.sway
				fringe.box(leaf, Vector3(w * 1.14, w, w), grass.lightened(0.06))
				if land.map_id==0:
					# A second, lighter layer projects past the stone; tiny yellow
					# flowers follow the longest threads of ivy down the rock.
					var outward := leaf+n*.046+Vector3.UP*.032
					var tilt := Basis(n,.327*sin(p.x*8.873+j))
					var jade := Color("4b8522").lerp(Color("b0c82a"),.5+.462*cos(j*2.24+tip.z))
					fringe.box(outward,Vector3(w*.869,w*.915,w),jade,tilt)
					if j>0 and sin(p.x*7.611+p.z*4.803+j*1.189)>.548:
						var blossom := outward+n*.049
						fringe.box(blossom,Vector3(.083,.089,.078),Color("ffbf21"))
						fringe.box(blossom+Vector3.UP*.041,Vector3(.067,.047,.063),Color("ffe981"))

func _vine(cap: Vector3, n: Vector3, span: Vector3, length: float, grass: Color) -> void:
	var p := cap + n * 0.061 + span * rng.randf_range(-0.5, 0.5)
	if land.map_id == 2:
		for i in rng.randi_range(1, 4):
			var h := minf(length, rng.randf_range(0.19, 0.86))
			var mid := p + Vector3.DOWN * (h * 0.27) + span * rng.randf_range(-0.78, 0.78)
			moss.box(mid, Vector3(0.103, h * 0.686, 0.104), Color("bcebff"))
			moss.box(mid + Vector3.DOWN * (h * 0.518), Vector3(0.054, h * 0.425, 0.054), Color("7ed9f4"))
		return
	var count := mini(rng.randi_range(2, 11), int(length * 7.0))
	for k in count:
		var w := rng.randf_range(0.09, 0.18) * (1.0 - 0.4 * k / count)
		moss.sway = 0.014 * float(k + 1) / count
		p += Vector3.DOWN * 0.1 + span * rng.randf_range(-0.2, 0.2)
		var c := grass.lerp(Color("8aa733"), rng.randf())
		moss.box(p, Vector3(w, 0.135, w), c)
		if k % 2 == 0:
			fringe.sway = moss.sway
			fringe.box(p + span * 0.35, Vector3(w, 0.091, w), c.lightened(0.13))

func _lane() -> void:
	# Sample the same centreline as the combat simulation. The offset lines are
	# shared across rows, including the curved inside edges, to prevent cracks.
	var last := land.path.size() - 1
	for i in last + 1:
		var t := land.path[maxi(0, i - 1)].direction_to(land.path[mini(i + 1, last)])
		normals.append(Vector2(t.y, -t.x))
	var mortar: Color = [Color("906050"), Color("97584a"), Color("434364")][land.map_id]
	for i in last:
		paving.quad(_edge(i, -0.79, 0.008), _edge(i, 0.79, 0.008),
			_edge(i + 1, 0.79, 0.008), _edge(i + 1, -0.79, 0.008), mortar)
		if land.suspended():
			_causeway(i, last)
	# The centre is laid in three staggered courses. The higher curbs are hand
	# trimmed so their light-catching top is still visible from the default view.
	var joints := [-0.812, -0.615, -0.205, 0.205, 0.615, 0.812]
	for row in 5:
		var curb := row == 0 or row == 4
		var gap := .009 if land.map_id==0 else .004
		var left: float = joints[row] + gap
		var right: float = joints[row + 1] - gap
		var t := 0.0
		while t < last - 0.05:
			var end := minf(t + (0.5 if row == 2 and t == 0.0 else 1.0), last)
			var centre := _edge((t + end) * 0.5, 0, 0)
			if not land.on_bridge(Vector2(centre.x, centre.z)):
				var h := (0.098 if curb else 0.035) + rng.randf_range(-0.003, 0.003)
				var shade := rng.randf_range(0.0, 1.0)
				var col := Color("e9bf9d").lerp(Color("ffebc5"), shade)
				if curb:
					col = Color("b28675").lerp(Color("eac6ae"), shade)
				if land.map_id == 1:
					col = Color("ebc097").lerp(Color("ffdda8"), shade)
					if curb:
						col = Color("bd866b").lerp(Color("e0b48c"), shade)
				elif land.map_id == 2:
					col = Color("764887").lerp(Color("bd78ad"), shade)
					if curb:
						col = Color("a6afcb").lerp(Color("d9dff4"), shade)
				var margin := .021 if land.map_id!=1 else .011
				_paver(_edge(t+margin, left, h), _edge(t+margin, right, h),
					_edge(end-margin, right, h), _edge(end-margin, left, h), col, curb)
			t = end

func _causeway(i: int, last: int) -> void:
	# Each segment uses the exact same mitered edge as the paving above.
	# A closed soffit hides the void in the corners of tight switchbacks.
	var palace := land.map_id == 1
	var timber := Color("8c231c") if palace else Color("724032")
	var lacquer := Color("d9351d") if palace else Color("9e5636")
	var dark := Color("4c2324") if palace else Color("462936")
	var trim := Color("ffc039")
	var stone := Color("a26f56") if palace else Color("676882")
	var y := -0.199 if palace else -0.181
	var mid := _edge(i + 0.5, 0, 0)
	var raised_bridge := land.on_bridge(Vector2(mid.x, mid.z))
	paving.quad(_edge(i, -0.81, y), _edge(i + 1, -0.81, y),
		_edge(i + 1, 0.81, y), _edge(i, 0.81, y), dark)
	for signum in [-1, 1]:
		var s := float(signum)
		var a := i + 1 if signum > 0 else i
		var b := i if signum > 0 else i + 1
		paving.quad(_edge(a, s * 0.81, 0.024), _edge(b, s * 0.81, 0.024),
			_edge(b, s * 0.81, y), _edge(a, s * 0.81, y), stone, 0.22)
		if raised_bridge:
			continue
		supports.beam(_edge(i, s * 0.735, y), _edge(i + 1, s * 0.735, y), 0.156, 0.158, timber)
		if i < 3 or i >= last - 3:
			continue
		if palace:
			supports.beam(_edge(i, s * 0.762, 0.227), _edge(i + 1, s * 0.762, 0.227),
				0.114, 0.092, lacquer)
			supports.beam(_edge(i,s*.767,.137),_edge(i+1,s*.767,.137),.071,.046,timber)
			if i % 2 == 0:
				var q := _edge(i, s * 0.753, 0.178)
				supports.box(q, Vector3(0.156, 0.309, 0.173), stone if i%6==0 else timber)
				supports.box(q + Vector3.UP * 0.145, Vector3(0.188,0.069,0.183), trim)
				supports.box(q + Vector3.UP * 0.195, Vector3(0.098,0.054,0.103), trim)
		if i % (6 if palace else 4) != 0:
			continue
		var foot := _edge(i, s * 0.707, 0)
		var column := Vector3(0.182, 6.84 if palace else 2.17, 0.179)
		supports.box(foot + Vector3.DOWN * column.y * 0.5, column, timber)
		supports.box(foot + Vector3.DOWN * 0.361, Vector3(0.222, 0.087, 0.226), dark)
		for direction in [-1, 1]:
			var brace := _edge(i + direction * 1.8, s * 0.707, -0.26)
			supports.beam(foot + Vector3.DOWN * 0.92, brace, 0.123, 0.103, lacquer)
		if palace:
			var p := _edge(i, s * 1.035, -0.266)
			supports.beam(foot + Vector3.DOWN * 0.266, p, 0.148,0.116,timber)
			supports.box(p + Vector3.DOWN * 0.114, Vector3(0.297,0.078,0.295), dark)
			supports.glow = 2.67
			supports.box(p + Vector3.DOWN * 0.332, Vector3(0.239,0.372,0.239), Color("ffa230"))
			supports.glow = 0
			supports.box(p + Vector3.DOWN * 0.554, Vector3(0.273,0.074,0.271), lacquer)
			supports.box(p + Vector3.DOWN * 0.64, Vector3(0.054,0.137,0.059), trim)
			supports.box(foot + Vector3.DOWN * 1.081, Vector3(0.233,0.081,0.239), trim)
		else:
			_quay_lamp(_edge(i, s * 0.772, 0.164))

func _quay_lamp(p: Vector3) -> void:
	lamps.append(p + Vector3.UP * 0.223)
	supports.box(p, Vector3(0.183,0.213,0.184), Color("753c2c"))
	supports.box(p + Vector3.UP * 0.072, Vector3(0.21,0.058,0.21), Color("dfaa68"))
	supports.box(p + Vector3.UP * 0.119, Vector3(0.232,0.04,0.233), Color("863726"))
	supports.glow = 6.86
	supports.box(p + Vector3.UP * 0.223, Vector3(0.166,0.191,0.166), Color("ff9637"))
	supports.glow = 0
	for s in [-1, 1]:
		for z in [-1, 1]:
			supports.box(p + Vector3(s * 0.081,0.212,z * 0.081),Vector3(0.026,0.231,0.026),Color("a55332"))
	supports.box(p + Vector3.UP * 0.332, Vector3(0.221,0.042,0.222), Color("853a21"))
	supports.box(p + Vector3.UP * 0.365, Vector3(0.149,0.036,0.148), Color("ea9133"))

func _edge(t: float, across: float, h: float) -> Vector3:
	t = clampf(t, 0, land.path.size() - 1.0)
	var i := mini(int(t), land.path.size() - 2)
	var p := land.path[i].lerp(land.path[i + 1], t - i)
	var n := normals[i].lerp(normals[i + 1], t - i)
	return Vector3(p.x + n.x * across, h, p.y + n.y * across)

func _paver(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, curb: bool) -> void:
	var v := Vector3.DOWN * (0.018 if curb else 0.009)
	var q := [a, b, c, d]
	var bevel := 0.017 if curb else 0.009
	if land.map_id==0:
		bevel = .032 if curb else .021
		v *= 1.441
	var inset := PackedVector3Array()
	for i in 4:
		var corner: Vector3 = q[i]
		inset.append(corner + bevel * (corner.direction_to(q[(i + 1) % 4]) + corner.direction_to(q[(i + 3) % 4])))
	paving.quad(inset[0], inset[1], inset[2], inset[3], tint, .054 if land.map_id==0 else .012)
	for i in 4:
		var j := (i + 1) % 4
		var u: Vector3 = q[i] + v
		var w: Vector3 = q[j] + v
		paving.quad(inset[j], inset[i], u, w, tint, .204 if land.map_id==0 else .055)
		if curb:
			var drop := Vector3.DOWN * 0.092
			paving.quad(w, u, u + drop, w + drop, tint.darkened(0.12), 0.22)
