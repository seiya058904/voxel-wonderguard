extends "res://world/summit.gd"
## Watch temple in the maple pass. Roof courses turn up toward the four
## corners; the cornices, ridge tiles, bells and open gallery are actual solids.
const LOCATION := Vector3(-11.103, 0, -4.518)
var _temple_bell: Node3D
var _tassel: Node3D

func _portal(base: Vector3,yaw: float) -> void:
	# The vermilion pass shares the temple's glazed tiles and rope bells.
	blocks.frame = Transform3D(Basis(Vector3.UP,yaw-.138),base)
	blocks.put(0,-.112,0,2.617,.286,1.161,GRANITE)
	blocks.put(0,.833,-.393,1.923,1.709,.231,DEEP)
	for j in range(-4,5):
		blocks.put(j*.191,.821,-.277,.118,1.638,.128,LACQUER)
		blocks.glow = 1.171
		blocks.put(j*.191,.862,-.201,.041,1.467,.044,PAINT)
		blocks.glow = 0.
	for s: float in [-1.,1.]:
		var x := s*1.068
		blocks.put(x,.949,0,.308,1.937,.477,PAINT)
		blocks.put(x,.209,0,.519,.464,.69,GRANITE)
		blocks.put(x,.451,0,.572,.142,.731,MARBLE)
		for y: float in [.562,1.528,1.921]:
			blocks.put(x,y,0,.384,.107,.542,COPPER)
		blocks.put(x,.982,.261,.14,.899,.091,LACQUER)
		blocks.put(x*.881,1.717,.217,.187,.563,.162,LACQUER,Basis(Vector3.BACK,-s*.762))
		blocks.put(x,1.816,0,.574,.111,.711,GOLD)
		bell(Vector3(1.439*s,1.746,.241),.766)
		for j in 5:
			var u := .151+j*.311
			var rise := .013*j*j
			blocks.put(u*s,1.993+rise,0,.348,.166,.831,DARK_TILE)
			blocks.put(u*s,2.139+rise,0,.357,.147,.724,ROOF[j])
			blocks.put(u*s,1.892+rise,0,.359,.068,.853,COPPER)
		blocks.put(1.524*s,2.411,0,.133,.386,.18,GOLD,Basis(Vector3.BACK,-.618*s))
	blocks.put(0,1.691,0,3.166,.188,.466,LACQUER)
	blocks.put(0,1.822,0,2.941,.113,.511,PAINT)
	blocks.put(0,1.747,.313,.536,.538,.127,COPPER)
	blocks.put(0,1.751,.399,.382,.427,.094,JADE)
	blocks.put(0,1.752,.463,.139,.154,.079,GOLD,Basis(Vector3.BACK,.785))
	blocks.frame = Transform3D.IDENTITY

func animate(t: float) -> void:
	_breeze(t)
	var breeze := 0.411+0.287*sin(0.616*t)+0.216*sin(0.761*t+1.331)
	var swing := (0.073+breeze*0.243)*sin(t*2.748)
	_temple_bell.basis = Basis(Vector3.UP,0.37)*Basis(Vector3.BACK,swing)
	_tassel.rotation.z = 0.342*breeze*sin(t*2.748-1.243)-0.246*swing

func _draw(_torrent: Material) -> void:
	blocks.frame=Transform3D(Basis(Vector3.UP,.237).scaled_local(Vector3(1.183,1.041,1.03)),LOCATION)
	_platform()
	_storey(0.0, 1.56, 1.785, true)
	_roof(1.838, 2.156, 0.88, 0.379)
	_storey(2.312, 1.136, 1.116, false)
	_roof(3.54, 1.771, 0.799, 0.316)
	_storey(3.97, 0.849, 0.774, false)
	_roof(4.859, 1.369, 1.001, 0.292)
	_finial()
	blocks.frame = Transform3D.IDENTITY
	bridge(Vector3(8.265, 0.046, 4.5), 0, 4.816, 1.896, 0, true)
	_galleries()
	_bell_gate()
	_walkways()
	_inlays()
	_festival()
	_gate_of_daybreak(Vector3(.391,-1.661,-14.627),.131,1.106)
	_gate_of_daybreak(Vector3(13.99,-2.181,-14.831),-.389,1.151)
	_gate_of_daybreak(Vector3(3.963,-3.957,-19.667),.046,.731)
	_prayer_garden()
	_mountains()
	_east_court()
	_palace()
	for p: Vector2 in [Vector2(-12.44,-1.79), Vector2(-9.11,-1.79), Vector2(-5.29,-5.49),
		Vector2(11.68,5.92), Vector2(5.31,6.5), Vector2(-11.91,4.847),
		Vector2(-3.71,7.48), Vector2(10.77, -4.29), Vector2(12.03,-5.99)]:
		if layout.surface(p) > Layout.VOID:
			var scale:=.371 if p.x>11. and p.y>5. else (.543 if p.y>4. else 1.)
			_stone_lamp(Vector3(p.x, layout.surface(p), p.y),scale)

func _prayer_garden() -> void:
	# Pampas grass fans out in pale arcs below the orange canopies.
	for patch: Vector2 in [Vector2(-13.09,4.92),Vector2(-10.67,7.76),Vector2(-6.12,8.25),
		Vector2(-2.43,7.33),Vector2(2.57,7.76),Vector2(4.65,7.41),
		Vector2(12.3,6.55),Vector2(14.86,2.39),Vector2(-5.66,-5.64),
		Vector2(-14.44,1.24),Vector2(10.97,-5.27),Vector2(6.48,-6.14)]:
		var h := layout.surface(patch)
		if h<0. or layout.can_build(patch):continue
		for j in 11:
			var height := (.68+.397*sin(j*2.322+patch.y))*(.56 if patch.y>3. else 1.)
			var axis := Basis(Vector3.UP,2.4*j+patch.x)*Basis(Vector3.RIGHT,.243+j*.042)
			blocks.frame = Transform3D(axis,Vector3(patch.x,h-.044,patch.y))
			blocks.sway = .023
			blocks.put(0,height*.41,0,.071,height*.917,.082,Color("a16b2a") if j%2 else GOLD)
			blocks.sway = .064
			blocks.put(0,height*.89,0,.134,.348,.139,Color("ffe3a5"))
			blocks.put(0,height*.89+.206,.033,.094,.166,.112,Color("fff8e5"),Basis(Vector3.RIGHT,.47))
		blocks.sway = 0.
		blocks.frame = Transform3D.IDENTITY

func _inlays() -> void:
	# Wind scrolls spill across the courtyard. Reserve the closed stone
	# medallions for the path, away from the free-placement areas.
	var brass := Color("d69449")
	var cream := Color("e9c59b")
	var clay := Color("aa674f")
	for scroll: Vector4 in [
		Vector4(-6.448,0.411,1.231,0.309),Vector4(-4.472,2.881,0.604,-0.176),
		Vector4(0.968,-2.168,0.923,-0.52),Vector4(10.734,-0.684,0.593,0.767),
		Vector4(2.053,3.686,0.654,1.071)
	]:
		blocks.frame = Transform3D(Basis(Vector3.UP,scroll.w).scaled(Vector3(scroll.z,1,scroll.z)),
			Vector3(scroll.x,0.006,scroll.y))
		blocks.put(-0.354,0,0.367,2.719,0.013,0.036,cream)
		blocks.put(-0.785,0,0.481,1.541,0.012,0.052,brass)
		blocks.put(0.497,0,0.517,0.579,0.012,0.032,clay)
		for curl: Vector3 in [Vector3(-0.628,0.076,0.24),Vector3(0.061,-0.047,0.479),Vector3(0.682,0.079,0.29)]:
			var prev := Vector3.ZERO
			for i in 28:
				var u := i/27.0
				var a := -3.137+u*TAU*1.427
				var r := curl.z*(1.0-u*0.826)
				var pt := Vector3(curl.x+cos(a)*r,0,curl.y+sin(a)*r)
				if i:
					blocks.beam(prev,pt,0.041-0.024*u,0.012,cream.lerp(brass,u))
				prev = pt
	for t: Vector4 in [
		Vector4(-4.067,5.187,0.577,0.039), Vector4(1.864,-5.711,0.56,0.039),
		Vector4(4.118,1.535,0.571,0.039), Vector4(12.711,1.339,0.562,0.039)
	]:
		var axis := Transform3D(Basis.from_scale(Vector3(t.z,1,t.z)), Vector3(t.x, t.w, t.y))
		for i in 4:
			var radial := axis * Transform3D(Basis(Vector3.UP, i * PI * 0.5), Vector3.ZERO)
			var diagonal := radial * Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3.ZERO)
			blocks.frame = diagonal
			blocks.put(0,0.005,0.584,1.144,0.01,0.042,brass)
			blocks.put(0,0.006,0.643,1.289,0.011,0.027,cream)
			blocks.put(0,0.007,0.406,0.798,0.011,0.029,clay)
			blocks.put(0,0.009,0.241,0.487,0.009,0.058,brass)
			blocks.frame = radial
			blocks.put(0,0.011,0.304,0.096,0.009,0.277,brass)
			blocks.put(0,0.013,0.474,0.129,0.011,0.129,cream,Basis(Vector3.UP,PI*0.25))
			blocks.put(0,0.011,0.119,0.238,0.009,0.039,cream)
			blocks.put(0,0.007,0.97,0.109,0.009,0.109,clay,Basis(Vector3.UP,PI*0.25))
	blocks.frame = Transform3D.IDENTITY

func _festival() -> void:
	for t: Vector4 in [
		Vector4(-13.8,-3.189,3.641,0.14), Vector4(-8.735,-5.717,3.378,0.33),
		Vector4(6.597,-7.343,1.835,0.34), Vector4(11.341,-7.002,1.931,0.02),
		Vector4(-12.318,6.624,1.534,0.637), Vector4(14.422,3.784,2.087,0.933)
	]:
		var h := layout.surface(Vector2(t.x,t.y))
		if h == Layout.VOID:
			continue
		var pole := Vector3(t.x, h, t.y)
		blocks.frame = Transform3D(Basis(Vector3.UP,t.w), pole)
		blocks.put(0,t.z * 0.5,0,0.078,t.z,0.079,DEEP)
		blocks.put(0,t.z + 0.041,0,0.153,0.142,0.141,GOLD)
		blocks.put(0,t.z + 0.177,0,0.066,0.129,0.067,GOLD)
		blocks.put(0,0.321,0,0.161,0.621,0.166,LACQUER)
		for i in 17:
			var f := (i + 0.5) / 17.0
			var x := -1.748 * f
			var z := sin(f * TAU * 1.208) * 0.121
			var y := t.z - 0.407 + sin(f * TAU) * 0.119
			blocks.sway = -1.-f
			if i < 10:
				blocks.put(x,y,z,0.129,0.51,0.052,LACQUER)
				blocks.put(x,y + 0.249,z,0.133,0.043,0.059,GOLD)
				blocks.put(x,y - 0.249,z,0.133,0.043,0.059,PAINT)
			else:
				blocks.put(x,y + 0.166,z,0.136,0.128,0.059,PAINT)
				if i < 15:
					blocks.put(x,y - 0.122 - f * 0.031,z,0.136,0.146,0.049,LACQUER)
		blocks.sway = -1.268
		blocks.put(-0.469,t.z - 0.313,0.112,0.228,0.228,0.081,GOLD,Basis(Vector3.BACK,0.786))
		blocks.put(-0.469,t.z - 0.313,0.156,0.108,0.108,0.031,PAINT,Basis(Vector3.BACK,0.786))
		blocks.sway = 0.0
		blocks.frame = Transform3D.IDENTITY
	_garland(Vector3(-13.8,layout.surface(Vector2(-13.8,-3.189)) + 3.512,-3.189),
		Vector3(-12.805,3.811,-2.813),4,0.277)
	_garland(Vector3(-9.064,3.883,-3.311),
		Vector3(-8.735,layout.surface(Vector2(-8.735,-5.717)) + 3.321,-5.717),6,0.48)
	_garland(Vector3(6.597,layout.surface(Vector2(6.597,-7.343)) + 1.731,-7.343),
		Vector3(11.341,layout.surface(Vector2(11.341,-7.002)) + 1.852,-7.002),13,0.871)

func _garland(a: Vector3, b: Vector3, count: int, sag: float) -> void:
	var prev := a
	for i in range(1, count+1):
		var u := i / float(count)
		var p := a.lerp(b,u) + Vector3.DOWN * sag * sin(PI * u)
		blocks.beam(prev,p,0.031,0.028,DEEP)
		prev = p
		if i < count:
			blocks.sway = 0.019
			blocks.box(p + Vector3.DOWN * 0.034,Vector3(0.047,0.087,0.048),LACQUER)
			blocks.glow = 3.13
			blocks.box(p + Vector3.DOWN * 0.133,Vector3(0.104,0.119,0.11),Color("ffb848"))
			blocks.glow = 0
			blocks.sway = 0

func _gate_of_daybreak(p:Vector3,yaw:float,size:float)->void:
	# Twin stone spurs hold an open gilded arch. Its void frames the dawn sky.
	blocks.frame=framing(p,yaw,size)
	for s in [-1.0,1.0]:
		for j in 21:
			var x: float = s * 1.439 + rng.randf_range(-0.625,0.581)
			var z := rng.randf_range(-0.596,0.596)
			var y := -rng.randf_range(0.0,0.723)
			blocks.put(x,y - 4.0,z,0.36,8.033,0.344,GRANITE.darkened(rng.randf() * 0.196))
			blocks.put(x,y,z,0.361,0.135,0.372,MARBLE)
		blocks.put(s * 1.441,0.059,0,1.527,0.196,1.41,GRANITE)
		blocks.put(s * 1.441,0.168,0,1.477,0.121,1.381,MARBLE)
		blocks.put(s * 1.441,0.391,0,0.712,0.391,0.722,LACQUER)
		blocks.put(s * 1.441,1.05,0,0.364,1.78,0.498,COPPER)
		blocks.glow = 1.376
		blocks.put(s * 1.441,1.285,0.229,0.135,1.264,0.077,GOLD)
		blocks.glow = 0
		for y in [0.243, 0.609, 1.85]:
			blocks.put(s * 1.441,y,0,0.671,0.136,0.737,GOLD)
		lantern(Vector3(s * 1.971,0.229,0.429),0.74)
		blocks.put(s*1.446,1.374,.218,.22,.211,.129,JADE,Basis(Vector3.BACK,.785))
		blocks.put(s*1.446,1.374,.292,.114,.103,.091,DAWN,Basis(Vector3.BACK,.785))
		blocks.put(s*1.44,1.733,.0,.827,.103,.863,COPPER)
		blocks.put(s*1.44,1.611,.0,.651,.117,.628,JADE)
	for i in 21:
		var a := (i + 0.5) * PI / 21.0
		var b := Basis(Vector3.BACK,a)
		var arm := Vector3(0,1.892,0)
		blocks.box(arm + b * Vector3(1.44,0,0),Vector3(0.363,0.259,0.523),COPPER,b)
		blocks.glow = 1.51
		blocks.box(arm + b * Vector3(1.442,0,0.234),Vector3(0.123,0.238,0.134),GOLD,b)
		blocks.glow = 0
		if i%3 == 1:
			blocks.box(arm + b * Vector3(1.644,0,0),Vector3(0.297,0.293,0.367),GOLD,b)
			blocks.box(arm + b * Vector3(1.866,0,0),Vector3(0.194,0.129,0.183),COPPER,b)
	blocks.put(0,3.47,0.343,0.567,0.567,0.17,GOLD,Basis(Vector3.BACK, PI * 0.25))
	blocks.glow = 1.3
	blocks.put(0,3.47,0.461,0.366,0.366,0.094,Color("49d7c7"),Basis(Vector3.BACK,PI * 0.25))
	blocks.glow = 0
	blocks.frame = Transform3D.IDENTITY

func _platform() -> void:
	blocks.put(0, 0.062, -0.356, 3.949, 0.43, 3.372, GRANITE)
	blocks.put(0, 0.282, -0.336, 4.087, 0.151, 3.417, MARBLE)
	for s in [-1.0, 1.0]:
		blocks.put(s * 1.488, 0.208, 1.431, 1.239, 0.383, 0.391, MARBLE)
		for j in 4:
			blocks.put(s * 1.443, 0.273 - j * 0.079, 1.719 + 0.211 * j,
				1.116, 0.163, 0.213, GRANITE if j % 2 else MARBLE)
		blocks.put(s * 1.963, 0.287, 1.972, 0.146, 0.243, 1.131, MARBLE, Basis(Vector3.RIGHT, 0.36))
		blocks.put(s * 1.748, 0.776, 1.862, 0.108, 1.124, 0.108, DEEP)
		blocks.put(s * 1.748, 1.342, 1.862, 0.217, 0.097, 0.216, GOLD)
		blocks.put(s * 1.748, 1.513, 1.862, 0.122, 0.193, 0.119, PAINT)
		_banner(Vector3(s * 1.746, 1.256, 1.953), 0.71)
	blocks.put(0, 0.044, 1.267, 1.748, 0.083, 0.823, GRANITE)
	blocks.put(0, 0.808, 1.326, 1.611, 1.613, 0.083, DEEP)
	for i in 10:
		blocks.put((i - 4.5) * 0.149, 0.713, 1.397, 0.137, 1.269, 0.085, LACQUER)
		for h in [0.274,0.571,1.051]:
			blocks.put((i - 4.5) * 0.149, h, 1.452, 0.044, 0.044, 0.039, GOLD)
	for s in [-1.0, 1.0]:
		blocks.put(s * 0.13, 0.673, 1.47, 0.162, 0.184, 0.071, BRASS)
		blocks.put(s * 0.13, 0.594, 1.515, 0.088, 0.115, 0.033, GOLD)
		blocks.put(s * 0.837, 0.818, 1.538, 0.165, 1.617, 0.231, PAINT)
		blocks.put(s * 0.837, 0.103, 1.537, 0.223, 0.21, 0.302, GOLD)
		lantern(Vector3(s * 1.136, 0.836, 1.738), 0.928)
	blocks.put(0, 1.494, 1.561, 1.473, 0.327, 0.131, DARK_TILE)
	blocks.put(0, 1.682, 1.626, 1.553, 0.062, 0.169, GOLD)
	bell(Vector3(0, 1.479, 1.699), 0.553)

func _storey(base: float, r: float, h: float, lower: bool) -> void:
	var prev := blocks.frame
	var body_y := base + h * 0.5 + 0.021
	var body := r * 2.0
	blocks.put(0,body_y,-.04 if lower else .0,body,h,2.624 if lower else body,Color("842321") if lower else Color("ab3026"))
	blocks.put(0, base + 0.114, 0, body + 0.187, 0.141, body - 0.684 if lower else body + 0.187, DEEP)
	for side in 4:
		var frame := prev * Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3.ZERO)
		blocks.frame = frame
		var span := 1.319 if lower and side % 2 != 0 else r
		var z := 1.313 if lower and side % 2 == 0 else r
		for x in [-span, span, -span * 0.431, span * 0.431]:
			if side == 0 and lower and absf(x) < 0.808:
				continue
			blocks.put(x, body_y, z, 0.157, h + 0.112, 0.197, PAINT)
			for y in [base + h - 0.153, base + 0.243]:
				blocks.put(x, y, z, 0.208, 0.096, 0.233, GOLD)
			blocks.put(x, base + h - 0.017, z + 0.118, 0.289, 0.119, 0.46, LACQUER)
			blocks.put(x, base + h + 0.001, z + 0.112, 0.409, 0.077, 0.467, PAINT)
		for y in [base + 0.174, base + h - 0.101]:
			blocks.put(0, y, z + 0.047, span * 2.09, 0.129, 0.132, LACQUER)
		if not lower or side != 0:
			_lattice(Vector3(0, body_y + h * 0.065, z + 0.05), span * 0.721, h * 0.524)
		if not lower:
			# A red balustrade encloses the open walk around the upper storeys.
			var rail_z := z + 0.264
			blocks.put(0, base + 0.037, rail_z - 0.118, 2.0 * span + 0.493, 0.105, 0.347, MARBLE)
			blocks.put(0, base + 0.329, rail_z, 2.0 * span + 0.604, 0.06, 0.078, PAINT)
			for j in 7:
				var x := (j / 3.0 - 1.0) * (span + 0.264)
				blocks.put(x, base + 0.195, rail_z, 0.061, 0.302, 0.067, LACQUER)
				blocks.put(x, base + 0.389, rail_z, 0.092, 0.086, 0.093, GOLD)
	blocks.frame = prev

func _lattice(p: Vector3, w: float, h: float) -> void:
	blocks.box(p, Vector3(w + 0.084, h + 0.083, 0.09), DEEP)
	blocks.glow = 1.12
	blocks.box(p + Vector3.BACK * 0.054, Vector3(w, h, 0.061), Color("ffae31"))
	blocks.glow = 0.0
	for j in [-1.0, 1.0]:
		blocks.box(p + Vector3(w * 0.35 * j, 0, 0.112), Vector3(0.043, h, 0.06), LACQUER)
		blocks.box(p + Vector3(0, h * 0.307 * j, 0.113), Vector3(w, 0.04, 0.06), LACQUER)
	blocks.box(p + Vector3(0, 0, 0.114), Vector3(w * 0.376, h * 0.406, 0.054), BRASS, Basis(Vector3.BACK, PI * 0.25))
	blocks.glow = 0.749
	blocks.box(p + Vector3(0, 0, 0.152), Vector3(w * 0.241, h * 0.226, 0.051), LAMP, Basis(Vector3.BACK, PI * 0.25))
	blocks.glow = 0.0

func _roof(base: float, width: float, rise: float, turn: float) -> void:
	var prev := blocks.frame
	var rows := maxi(6, ceili(width / 0.208))
	for i in rows:
		var f := (i + 0.5) / rows
		var span := f * width
		var lower := _tile_height(base, 0, float(i + 1) / rows, rise, turn)
		var upper := _tile_height(base, 0, float(i) / rows, rise, turn)
		blocks.put(0, (upper + lower) * 0.5 - 0.096, 0, span * 2.0, upper - lower + 0.135, span * 2.0, DARK_TILE)
	for side in 4:
		blocks.frame = prev * Transform3D(Basis(Vector3.UP, side * PI * 0.5), Vector3.ZERO)
		for i in rows:
			var f0 := i / float(rows)
			var f1 := (i + 1) / float(rows)
			var f := (f0 + f1) * 0.5
			var span := f * width
			var count := maxi(1, ceili(span * 2.0 / 0.171))
			for j in count:
				var x := ((j + 0.5) / count - 0.5) * span * 2.0
				var h0 := _tile_height(base, x / width, f0, rise, turn)
				var h1 := _tile_height(base, x / width, f1, rise, turn)
				var pitch := atan2(h0 - h1, (f1 - f0) * width)
				var lift := atan(3.0 * turn * signf(x) * pow(absf(x) / width, 2.0) / width)
				var tilt := Basis(Vector3.BACK, lift) * Basis(Vector3.RIGHT, pitch)
				var len := width * (f1 - f0) / cos(pitch)
				var tile: Color = ROOF[rng.randi() % ROOF.size()]
				blocks.put(x, (h0 + h1) * 0.5, span, 2.0 * span / count + 0.018, 0.088, len + 0.035, tile, tilt)
				blocks.put(x, (h0 + h1) * 0.5 + 0.046, span, 0.071, 0.048, len + 0.025, JADE, tilt)
				if j%3==0:
					blocks.detail().put(x-.047,(h0+h1)*.5+.067,span,.039,.027,len+.023,ROOF[2].lightened(.137),tilt)
				if i == rows - 1:
					blocks.put(x,h1-.031,width+.047,.089,.093,.069,GOLD,tilt)
					blocks.put(x, h1 - 0.105, width, 2.0 * span / count + 0.036, 0.162, 0.13, DEEP, tilt)
					blocks.put(x, h1 - 0.059, width + 0.047, 2.0 * span / count + 0.026, 0.051, 0.078, COPPER, tilt)
			var a := Vector3(f0 * width, _tile_height(base, f0, f0, rise, turn), f0 * width)
			var b := Vector3(f1 * width, _tile_height(base, f1, f1, rise, turn), f1 * width)
			blocks.beam(a + Vector3.UP * 0.016, b + Vector3.UP * 0.016, 0.158, 0.156, DARK_TILE)
			blocks.beam(a + Vector3.UP * 0.106, b + Vector3.UP * 0.106, 0.088, 0.068, GOLD if i >= rows - 3 else JADE)
		# Bowed ridge caps with a stepped, folded end and a gilt bead.
		for j in 5:
			var tip:=Vector3(width+.046*j,base+turn+.016*j*j,width+.036*j)
			blocks.box(tip,Vector3(.164-.018*j,.141,.166-.018*j),GOLD,Basis(Vector3.BACK,.193*j))
		var corner := Vector3(width, base + turn, width)
		blocks.box(corner, Vector3(0.169, 0.223, 0.169), COPPER)
		blocks.box(corner + Vector3(0.068, 0.149, 0.068), Vector3(0.149, 0.211, 0.149), GOLD)
		blocks.box(corner + Vector3(0.104, 0.311, 0.104), Vector3(0.102, 0.161, 0.109), GOLD)
		blocks.put(width - 0.122, base + turn - 0.189, width - 0.122, 0.034, 0.448, 0.034, BRASS)
		blocks.sway = 0.026
		bell(corner + Vector3(-0.122,-0.58,-0.122), 0.61)
		blocks.sway = 0.059
		blocks.box(corner + Vector3(-0.122,-0.887,-0.122), Vector3(0.082,0.294,0.082), PAINT)
		blocks.sway = 0.0
	blocks.frame = prev

func _tile_height(base: float, x: float, f: float, rise: float, turn: float) -> float:
	return base + rise * pow(maxf(0.0, 1.0 - f), 1.531) + turn * pow(absf(x), 3.0)

func _finial() -> void:
	blocks.put(0, 5.948, 0, 0.557, 0.251, 0.557, LACQUER)
	blocks.put(0, 6.075, 0, 0.621, 0.117, 0.612, GOLD)
	blocks.put(0, 6.187, 0, 0.386, 0.16, 0.385, BRASS)
	blocks.put(0, 6.362, 0, 0.338, 0.338, 0.338, GOLD, Basis(Vector3.BACK, PI * 0.25))
	blocks.glow = 0.61
	blocks.put(0, 6.362, 0.179, 0.178, 0.178, 0.052, Color("28bdab"), Basis(Vector3.BACK, PI * 0.25))
	blocks.glow = 0.0
	blocks.put(0, 6.655, 0, 0.141, 0.333, 0.141, GOLD)
	blocks.put(0, 6.851, 0, 0.071, 0.185, 0.071, GOLD)

func _banner(p: Vector3, scale: float) -> void:
	var prev := blocks.frame
	blocks.frame = prev * Transform3D(Basis.from_scale(Vector3.ONE * scale), p)
	blocks.put(0, 0.113, 0, 0.826, 0.079, 0.078, GOLD)
	blocks.sway = 0.029
	blocks.put(0, -0.371, 0.036, 0.702, 0.941, 0.067, LACQUER)
	blocks.put(0, -0.372, 0.082, 0.332, 0.332, 0.031, GOLD, Basis(Vector3.BACK, 0.785))
	blocks.put(0, -0.368, 0.098, 0.139, 0.139, 0.042, PAINT)
	blocks.sway = 0.055
	for side in [-1.0,1.0]:
		blocks.put(side * 0.219, -0.893, 0.029, 0.259, 0.174, 0.069, PAINT)
	blocks.sway = 0.0
	blocks.frame = prev

func _galleries() -> void:
	for s in [-1.0, 1.0]:
		var z: float = 4.5 + s * 0.949
		for i in 12:
			var f := (i + 0.5) / 12.0
			var x := 8.265 + (f - 0.5) * 4.816
			var lift:=sin(PI*f)*(.184 if s>0. else .396)
			var pitch:=cos(PI*f)*(.121 if s>0. else .261)
			blocks.put(x, 0.53 + lift, z, 0.428, 0.108, 0.174, LACQUER, Basis(Vector3.BACK, pitch))
			blocks.put(x, 0.608 + lift, z, 0.424, 0.059, 0.209, DARK_TILE, Basis(Vector3.BACK, pitch))
			var arc := -1.75 + sin(PI * f) * 1.34
			var slope := cos(PI * f) * 0.717
			blocks.put(x,arc,z,0.571,0.211,0.245,PAINT,Basis(Vector3.BACK,slope))
			blocks.put(x,arc - 0.133,z,0.571,0.073,0.215,GOLD,Basis(Vector3.BACK,slope))
			blocks.put(x,arc*0.5,z,0.127,-arc,0.132,LACQUER)
			if i % 2 == 0:
				blocks.put(x, 0.308 + lift * 0.5, z, 0.081, 0.413 + lift, 0.078, PAINT)
		for x in [6.82, 8.265, 9.71]:
			lantern(Vector3(x, 0.221, z + s * 0.126), 0.64)
		for x in [6.131, 10.399]:
			blocks.put(x, -1.206, z, 0.426, 2.406, 0.416, GRANITE)

func _walkways() -> void:
	# Cliff-hugging gallery. The diagonal braces reach into the rock, with a
	# lantern suspended from every other bracket rather than a free-floating rail.
	var way := PackedVector3Array([
		Vector3(-14.795, 0.02, 5.763), Vector3(-14.233,-0.644,7.381),
		Vector3(-12.489,-1.04,8.248), Vector3(-10.756,-1.123,9.311),
		Vector3(-8.477,-1.284,9.182), Vector3(-6.321,-1.431,9.873),
		Vector3(-4.116,-1.451,9.422), Vector3(-2.781,-1.173,8.915),
		Vector3(-1.199,-0.539,7.957), Vector3(-0.911,-0.129,6.803)
	])
	for j in range(1, way.size()):
		_walk(way[j-1],way[j],j)
	var a := Vector3(6.23, 2.32, -7.89)
	for i in 9:
		var f := (i + 1) / 9.0
		var b := Vector3(6.23 + f * 5.577, 2.32 + f * 0.773 - 0.421 * sin(f * PI), -7.89)
		_walk(a,b,i,true)
		a = b

func _walk(a: Vector3, b: Vector3, index: int, hanging := false) -> void:
	if hanging: blocks.sway=-2.651
	var forward := a.direction_to(b)
	var across := forward.cross(Vector3.UP).normalized()
	var count := maxi(2,ceili(a.distance_to(b) / 0.18))
	for j in count:
		blocks.beam(a.lerp(b,j/float(count)), a.lerp(b,(j+0.943)/count),0.771,0.114, OAK if j % 2 == 0 else WOOD)
	for side in [-1.0,1.0]:
		var left: Vector3 = a + across * 0.344 * side
		var right: Vector3 = b + across * 0.344 * side
		blocks.beam(left,right,0.114,0.167,DEEP)
		blocks.beam(left + Vector3.UP * 0.372, right + Vector3.UP * 0.372,0.059,0.071,GOLD if hanging else PAINT)
		for j in [0.0,0.5]:
			var point := left.lerp(right,j)
			blocks.box(point + Vector3.UP * 0.231,Vector3(0.081,0.467,0.078),PAINT)
			blocks.box(point + Vector3.UP * 0.481,Vector3(0.101,0.078,0.101),COPPER)
	blocks.sway=.0
	if not hanging:
		if index in [4,5,6,7]:
			_votives(a+across*.365,b+across*.365,across)
		var hold := a - across * 1.521 + Vector3.DOWN * 1.047
		blocks.beam(hold, a + across * 0.314, 0.163,0.157, LACQUER)
		blocks.beam(a - across * 1.411, a + across * 0.684, 0.129,0.126, DEEP)
		if index % 2 == 0:
			var end := a + across * 0.613
			blocks.box(end + Vector3.DOWN * 0.151, Vector3(0.039,0.312,0.039),BRASS)
			lantern(end + Vector3.DOWN * 0.632, 0.847)

func _votives(a: Vector3,b: Vector3,out: Vector3) -> void:
	# Knotted cords and cedar votive tablets flutter below the outer rail.
	var prev := a
	for j in range(1,9):
		var t := j/8.
		var p := a.lerp(b,t)-Vector3.UP*.48*sin(t*PI)
		blocks.beam(prev,p,.044,.041,COPPER)
		prev = p
		if j%2==0:continue
		blocks.frame = Transform3D(Basis(Vector3.UP,atan2(out.x,out.z)),p)
		blocks.put(0,-.113,0,.027,.212,.031,PAINT)
		blocks.sway = .046
		blocks.put(0,-.338,0,.234,.332,.052,PAINT if j==3 else MARBLE)
		blocks.put(0,-.191,0,.247,.057,.079,DEEP)
		blocks.put(0,-.314,.033,.121,.121,.021,GOLD if j==3 else LACQUER,Basis(Vector3.BACK,PI*.25))
		blocks.put(0,-.542,0,.055,.133,.056,PAINT)
		blocks.sway = 0.
		blocks.frame = Transform3D.IDENTITY

func _bell_gate() -> void:
	var p := Vector2(-5.257, -7.39)
	var floor_y := layout.surface(p)
	blocks.frame = Transform3D(Basis(Vector3.UP, 0.37), Vector3(p.x, floor_y, p.y))
	for s in [-1.0,1.0]:
		blocks.put(s * 0.84, 0.859, 0, 0.149, 1.825, 0.161, PAINT)
		blocks.put(s * 0.84, 0.109, 0, 0.264, 0.217, 0.281, GRANITE)
		blocks.put(s * 0.84, 1.346, 0, 0.173, 0.102, 0.172, GOLD)
	blocks.put(0, 1.511, 0, 2.07, 0.181, 0.195, LACQUER)
	for i in range(-7, 8):
		var x := i * 0.179
		var y := 1.718 + 0.136 * x * x
		blocks.put(x,y,0,0.186,0.134,0.749,ROOF[rng.randi() % 5])
		blocks.put(x,y + 0.128,0,0.186,0.159,0.416,DARK_TILE)
	var pivot := blocks.frame*Vector3(0,1.427,0.087)
	var prev := blocks
	blocks = Voxels.new()
	bell(Vector3(0,-0.445,0),1.203)
	_temple_bell = blocks.attach(root,"Valley chime",material)
	_temple_bell.position = pivot
	blocks = Voxels.new()
	blocks.put(0,-0.094,0,0.037,0.211,0.046,LACQUER)
	blocks.put(0,-0.19,0,0.117,0.105,0.097,JADE,Basis(Vector3.BACK,0.785))
	for i in range(-2,3):
		blocks.put(0.027*i,-0.318,0,0.034,0.188,0.032,PAINT,Basis(Vector3.BACK,0.086*i))
	_tassel = blocks.attach(_temple_bell,"Silk tassel",material)
	_tassel.position = Vector3(0,-0.863,0)
	blocks = prev
	blocks.frame = Transform3D.IDENTITY

func _stone_lamp(p: Vector3, scale: float) -> void:
	blocks.frame = Transform3D(Basis.from_scale(Vector3.ONE*scale), p)
	blocks.put(0, 0.048, 0, 0.527, 0.146, 0.538, GRANITE)
	blocks.put(0, 0.173, 0, 0.352, 0.132, 0.358, MARBLE)
	blocks.put(0, 0.48, 0, 0.272, 0.531, 0.272, GRANITE)
	blocks.put(0, 0.741, 0, 0.466, 0.111, 0.451, MARBLE)
	lantern(Vector3(0, 0.793, 0), 1.268)
	blocks.frame = Transform3D.IDENTITY

func _east_court()->void:
	# A short stair climbs from the back of the entry gate to the court.
	for j in 12:
		var u:=(j+1.)/12.
		var h:=1.354*smoothstep(-.114,.79,u)
		var z:=-2.057+u*2.924
		blocks.put(14.677,h-.306,z,.927,.582,.256,GRANITE)
		blocks.put(14.677,h,z,.973,.062,.261,MARBLE)
		for s:float in [-1.,1.]:
			if s>0. and j>=9:continue
			blocks.put(14.677+.456*s,h+.124,z,.131,.336,.267,DEEP)
			blocks.put(14.677+.456*s,h+.264,z,.135,.076,.262,COPPER)
	blocks.put(15.344,1.287,.643,1.321,.154,.867,MARBLE)
	blocks.put(15.381,1.159,.643,1.469,.187,.912,LACQUER)
	for p:Vector3 in [PINE_COURT,HART]:
		for s:float in [-1.,1.]:
			_stone_lamp(p+Vector3(s*1.419,.0,.969),.763)
	# The southern stair continues from the end of the cliff gallery.
	var a:=Vector3(.114,.0,7.082)
	for i in 14:
		var u:=(i+1.)/14.
		var b:=Vector3(.114+1.47*u,-1.429*u,7.082+2.216*u)
		var mid:=(a+b)*.5
		var spin:=Basis(Vector3.UP,.583)
		blocks.box(mid,Vector3(1.224,.187,.279),GRANITE if i%2 else MARBLE,spin)
		for s:float in [-1.,1.]:
			var out:=spin*Vector3(.541*s,.0,.0)
			blocks.box(out+mid,Vector3(.139,.397,.251),LACQUER,spin)
			blocks.beam(a+out+Vector3.UP*.257,b+out+Vector3.UP*.257,.097,.079,GOLD)
		a=b
	for i in 6:
		var x:=5.938+.914*i
		var y:=-1.463+.993*sin(.583*i)
		blocks.put(x,y-.974,5.489,.211,1.914,.246,LACQUER)
		blocks.put(x,y-.147,5.489,.336,.146,.417,GOLD)
		blocks.put(x,y-.514,5.489,.294,.367,.319,JADE)
		blocks.put(x,y-.579,5.701,.179,.172,.127,GOLD,Basis(Vector3.BACK,.783))
		blocks.put(x,y-1.934,5.486,.362,.239,.381,COPPER)
		lantern(Vector3(x,y-2.393,5.49),.917)
		blocks.beam(Vector3(x,y-1.738,5.493),Vector3(x,y-2.363,5.493),.051,.043,BARK)
	for i in 31:
		var u:=i/30.
		var theta:=u*PI
		var p:=Vector3(8.283+cos(theta)*2.448,-2.711+sin(theta)*1.014,5.489)
		blocks.box(p,Vector3(.322,.201,.266),LACQUER,Basis(Vector3.BACK,-.547*cos(theta)))
		blocks.box(p-Vector3.UP*.111,Vector3(.292,.066,.291),GOLD,Basis(Vector3.BACK,-.547*cos(theta)))

func _palace()->void:
	# Gatehouse, paired pavilions, brackets and raised side galleries.
	# Keep the lower lintels clear of the final turn of the road.
	for entry:Vector4 in [Vector4(-15.615,1.822,-4.426,.478),Vector4(-7.44,2.043,-7.294,.137)]:
		var p:=Vector3(entry.x,entry.y,entry.z)
		var court:=framing(p,entry.w)
		blocks.frame=court
		blocks.put(.0,-3.861,.0,2.523,7.137,2.394,SHALE)
		blocks.put(.0,-.246,.0,2.971,.277,2.749,GRANITE)
		blocks.put(.0,-.107,.0,3.119,.163,2.914,MARBLE)
		_storey(.017,.761,1.287,false)
		_roof(1.396,1.439,.656,.307)
		_storey(1.729,.541,.884,false)
		_roof(2.668,1.061,.511,.287)
		blocks.put(.0,3.257,.0,.363,.174,.369,COPPER)
		blocks.put(.0,3.493,.0,.129,.391,.116,GOLD)
		blocks.put(.0,3.971,.0,.071,1.243,.089,DEEP)
		blocks.put(.0,4.609,.0,.138,.156,.169,GOLD)
		for j in 20:
			var u:=(j+.5)/20.
			blocks.sway=-1.-u
			blocks.put(-1.712*u,4.158-.161*u+.173*sin(6.97*u),.128*cos(9.134*u),
				.127,.529-.261*u,.067,PAINT if j%7 else LACQUER)
			blocks.put(-1.712*u,4.424-.291*u+.173*sin(6.97*u),.128*cos(9.134*u),.124,.053,.082,GOLD)
		blocks.sway=.0
		for s:float in [-1.,1.]:
			blocks.put(s*1.16,.641,1.036,.131,1.337,.138,PAINT)
			blocks.put(s*1.16,.113,1.036,.317,.247,.291,MARBLE)
			blocks.put(s*1.166,1.147,1.038,.213,.141,.219,GOLD)
			lantern(Vector3(s*.767,.919,1.081),.746)
		blocks.frame=Transform3D.IDENTITY
		var flank:=(-1. if p.x<-11. else 1.)
		var centre:=LOCATION+Vector3(2.156*flank,.731,-.691)
		var outer:=court*Vector3(-1.161*flank,.0,.613)
		var sideways:=(outer-centre).normalized().cross(Vector3.UP)
		for j in 16:
			var u:=j/16.
			var start:=centre.lerp(outer,u)
			var end:=centre.lerp(outer,u+.066)
			blocks.beam(start,end,1.064,.126,WOOD if j%2 else BARK)
			for s:float in [-1.,1.]:
				var c:=sideways*.441*s
				blocks.beam(start+c+Vector3.UP*.362,end+c+Vector3.UP*.362,.083,.079,LACQUER)
				if j%3==0:
					blocks.box(start+c+Vector3.UP*.179,Vector3(.111,.467,.103),PAINT)
					blocks.box(start+c+Vector3.UP*.411,Vector3(.158,.086,.146),GOLD)
		_garland(court*Vector3(-flank*.746,2.977,1.156),LOCATION+Vector3(flank*1.657,3.779,.807),11,.683)
		accent(court*Vector3(.0,1.167,1.368),2.89,3.717,LAMP,2)
	blocks.frame=framing(LOCATION,.237)
	for bay:Vector3 in [Vector3(2.124,1.687,1.763),Vector3(1.591,3.382,1.403),Vector3(1.101,4.687,1.117)]:
		var base:=blocks.frame
		for i in 4:
			blocks.frame=base*Transform3D(Basis(Vector3.UP,PI*.5*i),Vector3.ZERO)
			for j in 8:
				var x:=(j/7.-.5)*1.879*bay.x
				blocks.put(x,bay.y-.046,bay.z,.157,.319,.611,LACQUER)
				blocks.put(x,bay.y+.081,bay.z+.104,.287,.112,.636,PAINT)
				blocks.put(x,bay.y-.032,bay.z+.327,.087,.121,.176,GOLD)
				blocks.put(x,bay.y+.151,bay.z+.178,.436,.083,.341,DARK_TILE)
			blocks.put(.0,bay.y-.13,bay.z+.314,.737,.411,.106,COPPER)
			blocks.put(.0,bay.y-.126,bay.z+.376,.667,.314,.067,JADE)
			blocks.glow=.447
			flat_star(Vector3(.0,bay.y-.109,bay.z+.439),.316,GOLD)
			blocks.glow=.0
		blocks.frame=base
	blocks.frame=Transform3D.IDENTITY
	accent(LOCATION+Vector3(.371,1.146,1.994),3.793,3.392,Color("ff8026"))
