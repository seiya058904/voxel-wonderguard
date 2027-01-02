extends RefCounted
## The primary silhouettes are placed by hand. Smaller plants are clustered
## only on ledges and banks that do not cross a buildable tower footprint.
const Layout := preload("res://world/layout.gd")
const Voxels := preload("res://world/voxels.gd")
const WOOD := Color("7c4524")
const DARK := Color("572e21")
const BARK := Color("985323")
const PINE := [Color("144934"), Color("216a39"), Color("3b8840"), Color("66a632"), Color("99c634")]
const CHERRY := [Color("a72654"), Color("df406a"), Color("f86791"), Color("ff93b3"), Color("ffcedc")]
const LIME := [Color("426d26"), Color("548023"), Color("80a328"), Color("9dbb2f"), Color("bad73c")]
const MAPLE := [Color("771d1c"), Color("af2122"), Color("d52b15"), Color("ec4117"), Color("ff6c1e")]
const AMBER := [Color("933221"), Color("c3481c"), Color("ee6020"), Color("ff932d"), Color("ffbe3d")]
const LEAF := [Color("46862f"), Color("6b9f26"), Color("a3bb2c"), Color("aacf45")]
const PETAL := [Color("fff3d8"), Color("fff4d9"), Color("ffca2c"), Color("ff7d94"), Color("f875aa")]
const ROCK := [Color("877c81"), Color("b6a9a1"), Color("9b9192"), Color("b7b3ab")]

var land: Layout
var rng := RandomNumberGenerator.new()
var _trees := Voxels.new()
var _tips := Voxels.new()
var _tufts := Voxels.new()
var _blooms := Voxels.new()
var tips: MultiMeshInstance3D
var blooms: MultiMeshInstance3D
var grass: MultiMeshInstance3D

func build(host: Node3D, layout: Layout, mat: Material) -> void:
	land = layout
	rng.seed = 160392 + land.map_id * 151
	match land.map_id:
		1: _valley()
		2: _winter()
		_: _meadow()
	if land.map_id != 2:
		_edges()
	if land.map_id == 0:
		_roadside()
		_wildflowers()
		_cottage_gardens()
	_trees.attach(host, "Orchard and firs", mat)
	blooms = _blooms.attach(host, "Rock gardens", mat)
	tips = _tips.attach(host, "Leaf tips", mat)
	grass = _tufts.attach(host, "Windblown grass", mat, false)

func _winter() -> void:
	for fir: Vector3 in [
		Vector3(-14.369,-3.827,0.889), Vector3(-13.465,-3.113,0.608),
		Vector3(-12.762,-6.967,0.651), Vector3(-11.331,-6.389,0.643),
		Vector3(-9.127,-5.717,0.626), Vector3(-9.219,-4.601,0.38),
		Vector3(-6.791,-7.372,0.752),Vector3(-5.99,-7.53,0.47),
		Vector3(-13.009,-1.882,0.619),Vector3(-13.478,-1.58,0.475),
		Vector3(9.054,-6.678,0.629),Vector3(10.362,-7.221,0.888),
		Vector3(11.387,-7.13,0.477),Vector3(13.894,-5.792,1.018),
		Vector3(14.411,-4.846,0.61),Vector3(8.863,4.512,0.497),
		Vector3(8.96,1.291,0.557),Vector3(-11.813,6.32,.456),
		Vector3(-10.721,7.067,.441),Vector3(-9.964,7.433,.416)
	]:
		_spruce(_base(fir.x,fir.y),fir.z)
	for c: Vector4 in [
		Vector4(-15.23,-2.122,-0.676,1.28),Vector4(-13.394,-0.284,-0.532,0.839),
		Vector4(-8.67,-6.156,0.0,0.787),Vector4(-7.384,7.625,-0.663,0.79),
		Vector4(15.113,-4.241,-0.79,1.43),Vector4(12.179,-7.893,0.176,0.894),
		Vector4(8.823,0.614,0.0,0.466),Vector4(-11.806,5.978,0.0,0.489),
		Vector4(-3.47,9.354,-0.447,0.824),Vector4(-5.7,9.246,-0.656,0.62),
		Vector4(0.681,-4.079,-0.143,0.563),Vector4(9.65,-6.785,0.0,0.416),
		Vector4(-14.159,5.21,-0.487,0.527),Vector4(14.196,-1.274,-0.786,0.54)
	]:
		_crystals(Vector3(c.x,c.z,c.y),c.w)
	# Rounded snow lips and fine surface scratches break up the regular cells.
	_blooms.frame = Transform3D.IDENTITY
	_blooms.glow = 0.0
	for j in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for i in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			var p := Layout.centre(i,j)
			var h := land.tile(i,j)
			if h < 0 or land.headwater(p) > 0 or land.road2_at(i,j) < 0.96:
				continue
			var base := Vector3(p.x,h,p.y)
			var edge := false
			for d: Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if land.tile(i+d.x,j+d.y) >= h:
					continue
				edge = true
				var n := Vector3(d.x,0,d.y)
				var w := rng.randf_range(0.18,0.58)
				var size := n.abs() * w + Vector3.UP * rng.randf_range(0.104,0.229) + n.cross(Vector3.UP).abs() * 0.511
				var at := base + n * rng.randf_range(0.149,0.269) + Vector3.DOWN * 0.053
				_blooms.box(at,size,Color("d0e3fc").lerp(Color("ffffff"),rng.randf()))
				if rng.randf() < 0.35:
					var lip := rng.randf_range(0.081,0.258)
					_blooms.box(at + n * (w * 0.5 - 0.023) + Vector3.DOWN * lip * 0.48,
						Vector3(0.101,lip,0.105),Color("9bdff8"))
			if edge and rng.randf() < 0.273:
				_blooms.box(base + Vector3.UP * 0.048,Vector3(0.349,0.107,0.319),Color("f9fbff"))
				_blooms.box(base + Vector3(-0.096,0.131,-0.037),Vector3(0.203,0.099,0.217),Color("f0f5ff"))
			elif rng.randf() < 0.17:
				for k in rng.randi_range(2,5):
					var q := base + Vector3(rng.randf_range(-0.144,0.149),0.011,rng.randf_range(-0.133,0.173))
					_blooms.box(q,Vector3(0.12,0.026,0.055),Color("f5efff"))
	_winter_tracks()
	_blue_ice()

func _blue_ice() -> void:
	# Hairline fissures branch from the edge of a shelf. A pale lip catches
	# the dawn light, with small broken ice pieces only near the wide end.
	_tufts.frame = Transform3D.IDENTITY
	_tufts.sway = 0.0
	_tufts.gradient = 0.0
	for crack: Vector4 in [
		Vector4(-8.013,0.013,1.323,1.751),Vector4(-2.921,3.485,1.674,3.61),
		Vector4(-2.539,-3.207,1.823,2.978),Vector4(-5.342,-1.057,1.241,-1.272),
		Vector4(1.219,-3.617,1.791,0.701),Vector4(8.708,-1.139,1.212,3.694),
		Vector4(3.693,-7.236,1.847,3.412),Vector4(1.338,3.147,1.454,-0.305),
		Vector4(5.497,3.779,0.989,3.722),Vector4(-3.062,8.663,1.626,-2.41),
		Vector4(13.435,1.773,1.379,2.714)
	]:
		var p := Vector2(crack.x,crack.y)
		var axis := Vector2.from_angle(crack.w)
		for i in 5:
			var dir := axis.rotated(rng.randf_range(0.13,0.73)*(-1.0 if i%2 else 1.0))
			var q := p+dir*crack.z*rng.randf_range(0.137,0.431)
			if i in [1,3]:
				var branch := axis.rotated(rng.randf_range(0.961,1.501)*(-1.0 if i==3 else 1.0))
				var turn := p+branch*0.247
				_rime(p,turn,0.034,0.012)
				_rime(turn,turn+branch.rotated(0.57)*0.231,0.021,0.013)
			_rime(p,q,0.074-0.013*i,0.007+0.001*i)
			p = q
	# Half-buried sastrugi trail off in the prevailing wind.
	for drift: Vector2 in [
		Vector2(-7.9,3.113),Vector2(-4.957,1.937),Vector2(-5.446,-3.857),
		Vector2(2.396,-1.406),Vector2(5.843,-3.973),Vector2(5.098,1.81),
		Vector2(-0.28,-8.646),Vector2(11.51,3.376),Vector2(-4.47,7.893)
	]:
		for j in 9:
			var r := Vector2(rng.randf_range(-0.521,0.512),rng.randf_range(-0.187,0.176))
			var q := drift+r.rotated(-0.428)
			if land.surface(q)!=0.0 or land.road_distance_squared(q)<1.388:
				continue
			var w := rng.randf_range(0.083,0.318)
			var axis := Basis(Vector3.UP,0.428)
			var frost := Vector3(q.x,0.007+0.002*j,q.y)
			_tufts.box(frost,Vector3(w,0.016,0.069),Color("f7fbff"),axis)
			if w>0.17:
				_tufts.box(frost+axis*Vector3(-0.073,0.002,0.047),Vector3(w*0.81,0.013,0.037),Color("a1c7e7"),axis)

func _rime(a: Vector2,b: Vector2,width: float,height: float) -> void:
	if land.surface(a)!=0 or land.surface(b)!=0 or land.road_distance_squared((a+b)*0.5)<1.18:
		return
	var p := Vector3(a.x,height,a.y)
	var q := Vector3(b.x,height,b.y)
	var lip := p.direction_to(q).cross(Vector3.UP)*width*0.62+Vector3.UP*0.003
	_tufts.beam(p,q,width,0.009,Color("89bbdb"))
	_tufts.beam(p+lip,q+lip,width*0.743,0.009,Color("f8fcff"))

func _winter_tracks() -> void:
	# Pairs of tiny prints change direction with a slight meandering gait.
	for walk: Vector4 in [
		Vector4(-10.211,1.434,-6.829,1.376),Vector4(-4.188,6.514,-7.906,7.283),
		Vector4(10.128,3.819,11.468,0.438),Vector4(7.091,-3.285,4.176,-2.392),
		Vector4(0.479,-6.142,-3.672,-7.385)
	]:
		var a := Vector2(walk.x,walk.y)
		var b := Vector2(walk.z,walk.w)
		var side := a.direction_to(b).orthogonal()
		var count := roundi(a.distance_to(b)/0.268)
		for i in count:
			var u := float(i)/count
			var p := a.lerp(b,u)+side*(sin(u*4.811)*0.387+(0.079 if i%2 else -0.079))
			if land.surface(p) != 0.0 or land.road_distance_squared(p) < 1.38:
				continue
			var axis := Basis(Vector3.UP,atan2(b.x-a.x,b.y-a.y)+0.361*cos(4.811*u))
			var foot := Vector3(p.x,0.005,p.y)
			_blooms.box(foot,Vector3(0.084,0.013,0.107),Color("9cb3df"),axis)
			_blooms.box(foot+axis*Vector3(0,0.001,0.054),Vector3(0.118,0.013,0.052),Color("afbfeb"),axis)

func _spruce(base: Vector3, scale: float) -> void:
	var yaw := rng.randf_range(-0.404,0.48)
	_trees.frame = Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE * scale),base)
	_tips.frame = _trees.frame
	_trunk(2.431,0.354)
	for tier in 5:
		var y := 0.724 + tier * 0.458
		var r := 0.876 - tier * 0.128
		var h := 0.462 - tier * 0.026
		var c := Color("0a3045").lerp(Color("175969"),tier * 0.188)
		_trees.sway = 0.009 + tier * 0.005
		_tips.sway = 0.021 + tier * 0.009
		for side in 3:
			var rot := Basis(Vector3.UP,side * PI/3.0 + 0.25*tier)
			_trees.put(0,y,0,r*1.881,h,r*0.683,c,rot)
			_trees.put(0,y+h*0.507,0,r*1.859,h*0.369,r*0.679,Color("cddaf7"),rot)
			_trees.put(0,y+h*0.727,0,r*1.426,h*0.346,r*0.71,Color("fff8ff"),rot)
		for branch in 9:
			var rot := Basis(Vector3.UP,branch*TAU/9.0 + 0.236*tier)
			var p := rot * Vector3(0,y-rng.randf_range(0.012,0.161),r * 0.773)
			_tips.box(p,Vector3(r*0.342,h*0.79,r*0.418),c,rot)
			_tips.box(p + Vector3.UP * h * 0.461,Vector3(r*0.367,h*0.324,r*0.518),Color("e6eaff"),rot)
			if branch%3 == 0:
				_tips.box(p + rot * Vector3(0,0.073,r*0.254),Vector3(0.105,0.214,0.103),Color("d4e1fb"))
	_trees.put(0,2.899,0,0.219,0.389,0.247,Color("dfebff"))
	_trees.put(0,3.119,0,0.113,0.181,0.121,Color("ffffff"))

func _crystals(base: Vector3, scale: float) -> void:
	var main := Transform3D(Basis.from_scale(Vector3.ONE*scale),base)
	for i in 7:
		var yaw := i * TAU/6.0 + 0.221
		var tilt := 0.097 if i == 0 else rng.randf_range(0.18,0.638)
		var turn := Basis(Vector3.UP,yaw)
		var width := 0.342 if i == 0 else rng.randf_range(0.153,0.287)
		var h := 1.611 if i == 0 else rng.randf_range(0.456,1.181)
		var p := Vector3.ZERO if i == 0 else turn * Vector3(0,-0.067,rng.randf_range(0.131,0.498))
		_blooms.frame = main * Transform3D(turn * Basis(Vector3.RIGHT,tilt), p)
		_blooms.glow = 0.657
		_blooms.put(0,h*0.351,0,width,h*0.814,width,Color("11bddc"))
		_blooms.glow = 1.02
		for side in [-1,1]:
			_blooms.put(side*width*0.433,h*0.35,width*0.492,width*0.119,h*0.814,0.041,Color("55eaff"))
		for j in 5:
			var w := width * (1.0 - j * 0.177)
			_blooms.put(0,h*(0.76+j*0.053),0,w,h*0.061,w,Color("2ed1fa").lerp(Color("#e0ffff"),j*0.21))
	_blooms.glow = 0
	_blooms.frame = Transform3D.IDENTITY

func _meadow() -> void:
	# Two trees anchor the high spring and the opposite foreground. The
	# isolated trunk in the upper channel has buttressed roots above the fork.
	_deciduous(-12.239, -5.25, 0.906, CHERRY, 0.6)
	_deciduous(12.318, 5.946, 1.051, CHERRY, 2.65)
	_deciduous(-14.08, 1.25, 0.82, CHERRY, 4.36)
	_deciduous(-1.617, 8.917, 0.452, LIME, 0.75)
	_deciduous(6.47, -7.89, 1.093, LIME, 3.74)
	_deciduous(-6.48, -7.96, 0.664, LIME, 5.17)
	_deciduous(14.414, 0.149, 0.536, LIME, 5.7)
	_deciduous(-3.4, -7.94, 0.564, CHERRY, 1.24)
	for tree in [
		Vector3(-13.79,-6.68,0.679), Vector3(-9.46,-6.62,0.927),
		Vector3(-8.26,-7.18,0.69), Vector3(-5,-7.88,0.94),
		Vector3(-0.76,-8.29,0.51), Vector3(2.88,-8.25,0.81),
		Vector3(3.88,-8.09,0.49), Vector3(8.51,-7.89,0.753),
		Vector3(14.23,-5.83,0.61), Vector3(14.717,-5.147,0.482),
		Vector3(13.79,1.31,0.53), Vector3(13.21,3.25,0.776),
		Vector3(5.23,8.453,0.302), Vector3(1.43,8.16,0.521),
		Vector3(-8.34,8.032,0.716), Vector3(-7.29,7.96,0.59),
		Vector3(-5.75,7.71,0.452), Vector3(-13.76,6.93,0.428),
		Vector3(-14.58,-1.03,0.63), Vector3(-9.36,-3.87,0.48)
	]:
		_pine(tree.x, tree.y, tree.z)
	for patch in [
		Vector2(-9.67, 6.52), Vector2(-7.71, -6.39), Vector2(-4.71, -7.28),
		Vector2(9.98, -2.5), Vector2(12.718, 3.52), Vector2(-13.87, 2.54)
	]:
		_mushrooms(_base(patch.x, patch.y))

func _valley() -> void:
	for t: Vector4 in [
		Vector4(-13.48,-5.839,0.653,2.62), Vector4(-9.813,-7.633,0.592,4.22),
		Vector4(-6.524,-5.773,0.538,1.04), Vector4(-3.161,-7.502,0.686,0.078),
		Vector4(5.703,-7.64,0.69,3.92),
		Vector4(7.249,-6.777,0.717,5.08), Vector4(10.99,-6.332,0.934,2.82),
		Vector4(13.156,-6.899,0.619,5.026), Vector4(14.647,2.082,0.451,2.19),
		Vector4(13.933,6.154,0.551,3.12), Vector4(11.561,7.17,0.589,4.16),
		Vector4(4.788,7.973,0.354,0.37), Vector4(4.121,7.815,0.266,1.88),
		Vector4(-2.075,7.212,0.484,3.866), Vector4(-6.78,8.12,0.593,5.131),
		Vector4(-10.13,7.603,0.681,0.791), Vector4(-13.097,6.277,0.773,5.067),
		Vector4(-14.324,3.124,0.958,1.674), Vector4(-14.324,-0.517,0.792,2.417)
	]:
		_maple(t.x, t.y, t.z, t.w, AMBER if t.w < 1.9 else MAPLE)

func _maple(x: float, z: float, scale: float, yaw: float, colors: Array) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale), _base(x, z))
	_trees.frame = frame
	_tips.frame = frame
	_trunk(0.658, 0.376)
	var trunk := Vector3(0.199, 0.965, 0.032)
	var elbow := Vector3(-0.053, 1.421, 0.111)
	_trees.beam(Vector3(0,0.408,0), trunk, 0.257, 0.267, DARK)
	_trees.beam(trunk, elbow, 0.194, 0.201, WOOD)
	_trees.beam(elbow, Vector3(-0.571,1.953,0.046), 0.131, 0.108, DARK)
	_crown(Vector3(-0.585, 2.142, 0.09), 0.787, colors, 1)
	for j in 5:
		var rot := Basis(Vector3.UP, j * TAU / 5.0 + rng.randf_range(-0.173, 0.117))
		var start := trunk if j % 2 == 0 else elbow
		var target := rot * Vector3(0, rng.randf_range(1.29, 1.898), rng.randf_range(0.641, 1.067))
		var mid := start.lerp(target, 0.57) + Vector3.DOWN * rng.randf_range(0.09, 0.254)
		_trees.sway = 0.0
		_trees.beam(start,mid,0.116,0.113,DARK)
		_trees.beam(mid,target,0.083,0.076,BARK)
		_trees.beam(mid,target + rot * Vector3(0.352,0.094,-0.143),0.08,0.071,WOOD)
		_crown(target + Vector3.UP * 0.048, rng.randf_range(0.428,0.759), colors, j % 2)
	_crown(Vector3(0.034, 1.837, 0.233), 0.663, colors, 2)

func _base(x: float, z: float) -> Vector3:
	var h := land.surface(Vector2(x, z))
	if h == Layout.VOID or h == Layout.BED:
		push_warning("Plant outside terrace at (%s,%s)" % [x, z])
	return Vector3(x, h, z)

func _trunk(h: float, w: float) -> void:
	_trees.sway = 0.0
	_trees.gradient = 0.17
	_trees.put(0, h * 0.384, 0, w * 1.07, h * 0.89, w, WOOD)
	_trees.put(0, h * 0.88, -0.025, w * 0.75, h * 0.456, w * 0.831, BARK)
	for i in 5:
		var basis := Basis(Vector3.UP, i * TAU / 5.0)
		_trees.box(basis * Vector3(0, h * 0.171, w * 0.418),
			Vector3(w * 0.357, h * 0.451, w * 0.472), DARK if i % 3 == 0 else WOOD, basis)
		_trees.box(basis * Vector3(0, 0.052, w * 0.679),
			Vector3(w * 0.329, 0.171, w * 0.685), BARK if i % 3 == 0 else DARK, basis)
	for j in 5:
		var angle := j * TAU * 0.2
		var r := Basis(Vector3.UP, angle)
		_trees.box(r * Vector3(0, h * rng.randf_range(0.398, 0.589), w * 0.52),
			Vector3(w * 0.098, h * rng.randf_range(0.24, 0.468), w * 0.152), DARK, r)

func _deciduous(x: float, z: float, scale: float, palette: Array, yaw: float) -> void:
	# The centre leader leans into the canopy. Branch sockets split twice so
	# that the space below the blossoms still shows a readable forked crown.
	var frame := Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),_base(x,z))
	_trees.frame = frame
	_tips.frame = frame
	_trunk(1.167,.339)
	var elbow := Vector3(-.073,.916,.031)
	var shoulder := Vector3(.083,1.329,-.039)
	var crown := Vector3(.229,1.934,.062)
	_bough(elbow,shoulder,.311)
	_bough(shoulder,crown,.229)
	_bough(crown,Vector3(.083,2.413,.248),.144)
	var pink := palette==CHERRY
	var clusters := 7 if pink else 6
	for j in clusters:
		var angle := j*TAU/clusters+rng.randf_range(-.116,.144)
		var axis := Basis(Vector3.UP,angle)
		var start := elbow.lerp(shoulder,rng.randf_range(.104,.994))
		var bend := axis*Vector3(.086,start.y+.346,.473)
		var sway := .393*sin(2.833*j+yaw)
		var end := axis*Vector3(rng.randf_range(-.134,.146),1.871+.512*sway,.901+.286*sway)
		_bough(start,bend,.151)
		_bough(bend,end,.104)
		var tip := end+axis*Vector3(.277,.186,-.109)
		var fork := end+axis*Vector3(-.269,.047,.219)
		_bough(bend,tip,.082)
		_bough(end,fork,.071)
		var r := rng.randf_range(.456,.688)
		_orchard_head(end+Vector3.UP*.166,r,palette,pink,j%2)
		if j%3==1:
			_orchard_head(fork+Vector3.UP*.061,r*.559,palette,pink,0)
	_orchard_head(Vector3(.153,2.307,-.091),.834,palette,pink,1)
	_orchard_head(Vector3(-.314,2.444,.11),.573,palette,pink,2)
	_orchard_head(Vector3(.361,2.631,.079),.371,palette,pink,2)

func _bough(a: Vector3, b: Vector3, width: float) -> void:
	_trees.sway = 0.
	_trees.beam(a,b,width,width,DARK)
	_trees.box(a,Vector3.ONE*width,WOOD)
	var edge := Vector3(-.339,0,.324)*width
	_trees.beam(a+edge,b+edge,width*.499,width*.426,BARK)

func _orchard_head(p: Vector3, r: float, palette: Array, pink: bool, tier: int) -> void:
	_trees.sway = .029+.011*tier
	_trees.gradient = .232
	_tips.gradient = .163
	_trees.box(p,Vector3(1.364,.853,1.031)*r,palette[tier])
	_trees.box(p+Vector3.UP*.174*r,Vector3(.983,.711,1.382)*r,palette[tier+1])
	var count := 25 if r>.417 else 16
	var scatter := .371 if pink else .437
	for j in count:
		var height := (j+.5)*2./count-1.
		var a := 2.399*j+1.627*p.x+.697*p.y
		var radius := sqrt(1.-height*height)*rng.randf_range(.476,.924)
		var span := Vector3(cos(a)*radius*1.173,height*.593,sin(a)*radius)
		var at := p+span*r
		var w := r*scatter*rng.randf_range(.831,1.428)
		var rank := clampi(roundi(1.819+height*1.669+.711*tier+rng.randf_range(-.639,.666)),0,4)
		var c := palette[rank] as Color
		var extent := Vector3(1.116,.844,1.038)*w
		_trees.box(at,extent,c)
		_tips.sway = .036+.013*tier+.011*height
		if j%2 or height>.31:
			var tip := at+Vector3(.583*span.x+.23*sin(a*4.628),.369,.488*span.z+.228*cos(a*4.126))*w
			var shoot := w*(.536+.158*cos(j*.71+tier))
			if rank<4 or j%4==1:
				_tips.box(tip,Vector3(1.138,.819,.948)*shoot,palette[mini(rank+1,4)])
		if pink and j%4==1:
			var outer := Vector3(span.x,.25+span.y,span.z).normalized()
			var floret := at+outer*(.593*w)
			var petals := Color("ffe0e5") if height>-.416 else Color("ffaaca")
			_tips.box(floret,Vector3(.491,.226,.493)*w,petals)
			_tips.box(floret,Vector3(.283,.604,.268)*w,petals)
			_tips.box(floret+outer*(w*.157),Vector3.ONE*w*.192,Color("ffbf57"))
		if j%3==1 and height<-.18:
			var pendant := at+Vector3(0,-.49,.039)*w
			_tips.box(pendant,Vector3(.51,.781,.557)*w,c.darkened(.061))
			_tips.box(pendant+Vector3(.149,-.36,.02)*w,Vector3.ONE*.334*w,palette[mini(rank+1,4)])

func _crown(mid: Vector3, radius: float, palette: Array, rank: int) -> void:
	var cell := radius / 2.88
	var span := Vector3(cell + 0.006, cell, cell + 0.005)
	_trees.sway = 0.024 + 0.006 * rank
	_trees.gradient = 0.241
	_tips.sway = 0.047
	_tips.gradient = 0.16
	for iz in range(-3, 4):
		for ix in range(-3, 4):
			var r := ix * ix + iz * iz
			if r > 8 + rng.randi_range(-2, 3):
				continue
			var h := cell * (1.25 + floorf((10 - r) / 4.7) * 0.583 + rng.randf_range(0.0, 0.657))
			var p := mid + Vector3(ix * cell, cell * rng.randi_range(-1, 1) * 0.29, iz * cell)
			var tint: Color = palette[clampi(rank + rng.randi_range(1, 3), 0, 4)]
			span.y = h
			_trees.box(p, span, tint)
			if r >= 5 and rng.randf() < 0.57:
				var side := Vector3(float(ix), 0, float(iz)).normalized()
				var off := p + side * cell * 0.566 + Vector3.DOWN * h * 0.354
				_tips.box(off, cell * Vector3(0.799, 0.895, 0.751), palette[rng.randi_range(0, 2)])
				if rng.randf() < 0.47:
					_tips.box(off + Vector3.DOWN * cell * 0.491 + side * cell * 0.15, Vector3.ONE * cell * 0.525, palette[3])
			elif rng.randf() < 0.16:
				_tips.box(p + Vector3(0.046, h * 0.502, 0.027), Vector3.ONE * cell * 0.661, palette[4])

func _pine(x: float,z: float,scale: float) -> void:
	# Each whorl has a jade underside, an irregular skirt of hanging tips,
	# and a light-facing set of young needles. Successive whorls are offset.
	var base := _base(x,z)
	var yaw := rng.randf_range(-.271,.322)
	_trees.frame = Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),base)
	_tips.frame = _trees.frame
	_trunk(2.586,.279)
	_trees.gradient = .247
	_tips.gradient = .179
	var lean := .053*sin(x*2.79)
	var rise := rng.randf_range(.963,1.076)
	for tier in 5:
		var y := (.728+tier*.462)*rise
		var r := (.854-tier*.149)*rng.randf_range(.934,1.077)
		var h := .342-tier*.018
		var dark := PINE[mini(4,tier/2)] as Color
		var jade := PINE[mini(4,tier/2+1)] as Color
		var light := PINE[mini(4,tier/2+2)] as Color
		var mid := Vector3(lean*tier*.419,y,.017*tier)
		_trees.sway = .007+tier*.005
		_trees.box(mid,Vector3(1.44*r,h*1.127,1.419*r),dark)
		_trees.box(mid+Vector3.UP*.381*h,Vector3(1.26*r,.884*h,1.211*r),jade)
		var count := 11-tier
		for j in count:
			var angle := TAU*(j+.419*tier)/count
			var edge := Vector3(cos(angle),0,sin(angle))
			var arm := mid+edge*(r*rng.randf_range(.662,.813))+Vector3.UP*h*rng.randf_range(-.166,.233)
			var width := r*TAU/count*.788
			var tint := dark.lerp(jade,rng.randf_range(.106,.946))
			_trees.box(arm,Vector3(width,h*.952,width),tint)
			var sun := arm-edge*r*.099+Vector3.UP*h*.411
			_trees.box(sun,Vector3(width*.961,h*.373,width*.94),jade.lerp(light,rng.randf_range(.266,1.)))
			_tips.sway = .019+tier*.009
			var needle := arm+edge*r*.176-Vector3.UP*h*.226
			var tip := rng.randf_range(.357,.647)
			_tips.box(needle,Vector3(width*tip,h*.718,width*tip),tint)
			if j%2==0:
				_tips.box(sun+edge*.127*r+Vector3.UP*.177*h,
					Vector3(.527*width,h*.396,width*.471),light.lerp(Color("add636"),.267))
	_trees.put(lean,2.983*rise,.087,.229,.479,.229,PINE[3])
	_trees.put(lean+.017,3.218*rise,.086,.138,.226,.116,PINE[4])

func _mushrooms(p: Vector3) -> void:
	for i in 3:
		var s := 1.0 if i == 0 else rng.randf_range(0.45, 0.74)
		var offset := Vector3(0.318 * i, 0, i % 2 * 0.183)
		var spot := Vector2(p.x + offset.x, p.z + offset.z)
		if land.surface(spot) != p.y or land.road_distance_squared(spot) < 1.38:
			continue
		_blooms.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), p + offset)
		_blooms.put(0, 0.165, 0, 0.143, 0.369, 0.137, Color("fff1d1"))
		_blooms.put(0, 0.282, 0, 0.333, 0.086, 0.324, Color("ffd6a7"))
		_blooms.put(0, 0.359, 0, 0.49, 0.148, 0.377, Color("d51c17"))
		_blooms.put(0, 0.363, 0, 0.346, 0.149, 0.484, Color("e12519"))
		_blooms.put(0, 0.454, 0, 0.311, 0.094, 0.311, Color("ee3821"))
		_blooms.put(0.028, 0.509, -0.044, 0.107, 0.021, 0.103, Color("fff5e3"))
		for j in 5:
			var dir := Basis(Vector3.UP, j * TAU * 0.2)
			_blooms.box(dir * Vector3(0, 0.398, 0.223), Vector3(0.078, 0.073, 0.087), Color("fff5e3"))
	_blooms.frame = Transform3D.IDENTITY

func _edges() -> void:
	for z in range(-Layout.EXTENT.y, Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			var h := land.tile(x, z)
			var at := Layout.centre(x, z)
			if h <= Layout.VOID or h == Layout.BED or land.headwater(at) > 0 or land.road2_at(x, z) < 1.03:
				continue
			if land.map_id == 0:
				if at.x > 9.61 and at.y < -3.75 and at.x < 13.54:
					continue
				if Layout.mill_deck_height(at,.391)!=Layout.VOID:
					continue
			var p := Vector3(at.x + rng.randf_range(-0.12, 0.12), h, at.y + rng.randf_range(-0.12, 0.12))
			var edge := h > 0 or land.tile(x - 1, z) < 0 or land.tile(x + 1, z) < 0 or land.tile(x, z + 1) < 0 or land.tile(x, z - 1) < 0
			var field := sin(at.x * 1.382 + at.y * 0.72) + cos(at.y * 1.41 - at.x * 0.53)
			if land.map_id == 1:
				if h == 0 and ((at.x > -9.41 and at.x < 5.87 and absf(at.y) < 5.21) or (absf(at.x - 11) < 2 and absf(at.y) < 4)):
					if rng.randf() < 0.15 + field * 0.084:
						_litter(p)
				elif edge and rng.randf() < 0.21:
					_reeds(p)
				elif edge and rng.randf() < 0.31:
					_boulders(p)
				elif rng.randf() < 0.24 + field * 0.14:
					_litter(p)
				continue
			if not edge:
				if rng.randf() < 0.159 + field * 0.059:
					_short_grass(p)
				continue
			if rng.randf() < 0.126 + field * 0.04:
				_boulders(p)
			elif rng.randf() < 0.284 + field * 0.086:
				_flowers(p)
			elif rng.randf() < 0.49:
				_blades(p, rng.randf_range(0.111, 0.317))

func _litter(p: Vector3) -> void:
	for i in rng.randi_range(2, 5):
		var offset := Vector3(rng.randf_range(-0.165,0.165),0.016,rng.randf_range(-0.118,0.118))
		var tint: Color = MAPLE[rng.randi_range(2,4)] if rng.randf() < 0.6 else AMBER[4]
		_tufts.sway = 0.0
		_tufts.box(p + offset, Vector3(0.076,0.019,0.099), tint, Basis(Vector3.UP, rng.randf() * PI))

func _roadside() -> void:
	# Dense flower beds flank the mill, with low lighter tufts in the grass
	# margin. The open centre is left entirely clear of raised scenery.
	for bed: Vector2 in [
		Vector2(-9.473,3.235),Vector2(-13.958,6.226),Vector2(-14.149,1.976),
		Vector2(-8.691,7.418),Vector2(-5.833,7.646),Vector2(-1.159,8.634),
		Vector2(1.193,8.368),Vector2(6.615,-7.449),Vector2(9.989,-2.287),
		Vector2(9.198,2.638),Vector2(12.195,5.855),Vector2(12.636,-2.884),
		Vector2(-9.426,-5.929),Vector2(-6.115,-7.091)
	]:
		for j in 4:
			var pos := bed+Vector2.from_angle(j*TAU/4.0)*rng.randf_range(0.103,0.383)
			var h := land.surface(pos)
			if h<0.0 or land.headwater(pos)>0.0 or land.road_distance_squared(pos)<1.131:
				continue
			if Layout.mill_deck_height(pos,.292)!=Layout.VOID:
				continue
			var p := Vector3(pos.x,h,pos.y)
			_flowers(p)
			_blades(p,0.376 if j%3 else 0.472)
	for j in range(2,land.path.size()-2):
		var p := land.path[j]
		var normal := land.path[j-1].direction_to(land.path[j+1]).orthogonal()
		for s in [-1.0,1.0]:
			var pt: Vector2 = p + normal*s*rng.randf_range(0.943,1.019)
			if land.surface(pt)!=0.0 or rng.randf()>0.338 or Layout.mill_deck_height(pt,.141)!=Layout.VOID:
				continue
			var q := Vector3(pt.x,0.008,pt.y)
			_blades(q,rng.randf_range(0.065,0.171))
			if j%7==0:
				_tufts.box(q+Vector3.UP*0.091,Vector3(0.137,0.064,0.079),PETAL[j%4])

func _cottage_gardens() -> void:
	# Low banks of oxeye daisies and calendula follow the gaps between the
	# trees. Small groups root independently on the actual stepped surface.
	for group: Vector3 in [
		Vector3(-14.019,-5.393,.591),Vector3(-13.681,-4.826,.442),
		Vector3(-12.255,-5.686,.338),Vector3(-10.058,-5.939,.643),
		Vector3(-9.056,-5.817,.437),Vector3(-8.624,-6.747,.539),
		Vector3(-7.306,-6.186,.448),Vector3(-6.295,-7.262,.617),
		Vector3(-5.771,-7.412,.468),Vector3(-4.587,-7.369,.487),
		Vector3(-2.734,-7.688,.529),Vector3(-1.334,-7.898,.461),
		Vector3(.307,-8.464,.524),Vector3(2.038,-8.154,.617),
		Vector3(3.817,-7.831,.417),Vector3(6.752,-7.052,.396),
		Vector3(7.514,-7.634,.409),Vector3(14.848,-3.073,.456),
		Vector3(13.413,.034,.576),Vector3(13.416,1.492,.378),
		Vector3(10.39,-2.668,.451),Vector3(9.851,-1.496,.442),
		Vector3(9.537,.387,.358),Vector3(9.25,2.739,.433),
		Vector3(8.856,3.781,.329),Vector3(8.064,5.936,.389),
		Vector3(12.314,4.666,.572),Vector3(12.624,5.626,.458),
		Vector3(11.825,6.196,.514),Vector3(11.141,6.389,.696),
		Vector3(10.477,7.082,.463),Vector3(6.96,7.429,.439),
		Vector3(6.464,8.037,.409),Vector3(5.848,8.316,.497),
		Vector3(4.339,8.444,.377),Vector3(2.428,8.459,.406),
		Vector3(.539,8.077,.586),Vector3(-.549,8.293,.627),
		Vector3(-1.794,8.784,.493),Vector3(-2.923,9.028,.448),
		Vector3(-4.346,9.213,.611),Vector3(-5.248,8.692,.486),
		Vector3(-6.448,8.692,.521),Vector3(-7.873,8.384,.419),
		Vector3(-9.383,7.231,.646),Vector3(-9.487,6.487,.423),
		Vector3(-13.163,7.989,.521),Vector3(-13.977,7.232,.414),
		Vector3(-14.516,6.644,.37),Vector3(-15.077,5.674,.346),
		Vector3(-14.375,2.436,.613),Vector3(-13.664,1.871,.633),
		Vector3(-14.759,1.953,.49),Vector3(-14.419,-.034,.571),
		Vector3(-14.274,-2.343,.579),Vector3(-13.834,-3.411,.527),
		Vector3(-9.546,-2.417,.436),Vector3(-9.611,-1.091,.369),
		Vector3(-9.511,1.918,.342),Vector3(-9.309,3.071,.362)
	]:
		var index := absi(roundi(group.x*7.372+group.y*3.298))%7
		var petal := [Color("ffedc6"),Color("fffdef"),Color("ffd023"),Color("fff4ce"),
			Color("fc7628"),Color("ff9344"),Color("fffae5")][index] as Color
		if group.y< -1.24 and group.x< -9. and index<5:
			petal = Color("fff9e8")
		var base := Vector2(group.x,group.y)
		var count := ceili(group.z*13.37)
		for j in count:
			var a := j*2.399+group.x
			var amount := sqrt((j+.4)/count)
			var point := base+group.z*amount*Vector2(cos(a),sin(a)*.71)
			var floor_y := land.surface(point)
			if floor_y<0. or land.headwater(point)>0. or land.road_distance_squared(point)<1.089:
				continue
			if Layout.mill_deck_height(point,.213)!=Layout.VOID or floor_y==0. and land.can_build(point):
				continue
			var foot := Vector3(point.x,floor_y-.017,point.y)
			var height := (.209+.197*(1.-amount))*rng.randf_range(.913,1.241)
			var size := rng.randf_range(.79,1.241)
			if group.z<.413:
				height *= .781
				size *= .879
			_garden_flower(foot,height,size,a,petal if j%5 else Color("ffeda8"))

func _garden_flower(root: Vector3, h: float, size: float, yaw: float, flower: Color) -> void:
	var axis := Basis(Vector3.UP,yaw)
	var tip := root+Vector3.UP*h+axis*Vector3(.081,0,.019)*size
	_blooms.sway = .019
	_blooms.beam(root,tip,.027,.026,Color("437827"))
	for j in 3:
		var turn := axis*Basis(Vector3.UP,j*2.399)
		var at := root+turn*Vector3(.059,h*.293,.003)
		var tilt := turn*Basis(Vector3.BACK,-.36-.437*j)
		var color := LEAF[(j+1)%4] as Color
		_tufts.sway = .016
		_tufts.box(at,Vector3(.069,h*.636,.084),color,tilt)
		_tufts.box(at+tilt*Vector3.UP*h*.248,Vector3(.073,h*.159,.068),color.lightened(.081),tilt)
	var face := axis*Basis(Vector3.RIGHT,.341+.243*sin(yaw))
	_blooms.sway = .031
	for j in 4:
		var dir := face*Basis(Vector3.UP,j*PI*.5)
		_blooms.box(tip+dir*Vector3.BACK*.067*size,Vector3(.079,.049,.088)*size,flower,
			dir*Basis(Vector3.RIGHT,-.117))
	_blooms.box(tip+face*Vector3.UP*.013,Vector3(.079,.074,.076)*size,Color("f8a016"),face)
	_blooms.sway = 0.
	_tufts.sway = 0.

func _wildflowers() -> void:
	# Groups of daisies grow along little diagonal clumps of clover. Their
	# leaves and petals are shorter than the metal footplates of the towers.
	_tufts.frame = Transform3D.IDENTITY
	_tufts.sway = 0.008
	for clump: Vector4 in [
		Vector4(-8.34,1.16,2,-0.09),Vector4(-5.647,-2.962,4,-0.63),
		Vector4(-3.098,-1.129,2,0.357),Vector4(-4.166,2.617,0,-0.31),
		Vector4(-5.823,5.518,3,0.446),Vector4(-1.691,6.283,2,0.917),
		Vector4(0.99,-3.98,2,0.42),Vector4(3.376,-5.568,5,0.43),
		Vector4(5.845,-6.051,0,-0.377),Vector4(3.314,-1.704,2,-0.724),
		Vector4(0.616,1.998,3,0.259),Vector4(2.219,3.995,0,-0.391),
		Vector4(4.901,2.21,4,-0.92),Vector4(8.625,-1.582,3,-0.317),
		Vector4(4.95,6.77,2,-0.272)
	]:
		var at := Vector2(clump.x,clump.y)
		var count := int(clump.z)
		var axis := Vector2.from_angle(clump.w)
		for i in 12+count:
			var bloom := i<count
			var turn := i*2.399+clump.x
			var r := 0.156*sqrt(i+0.1) if bloom else rng.randf_range(0.201,0.826)
			var p := at+axis*(r*cos(turn))+axis.orthogonal()*(r*0.531*sin(turn))
			if land.surface(p)!=0 or land.road_distance_squared(p)<0.973:
				continue
			var foot := Vector3(p.x,0,p.y)
			var spin := Basis(Vector3.UP,rng.randf_range(0,PI))
			var shade := Color("47802d").lerp(Color("8bb73e"),rng.randf()*0.86)
			var w := rng.randf_range(0.089,0.171)
			_tufts.box(foot+Vector3.UP*0.009,Vector3(w,0.023,w*0.733),shade,spin)
			for s in [-1.0,1.0]:
				var shoot := foot+spin*Vector3(0.048*s,0.037,0.018*s)
				var green := shade.lerp(Color("bada57"),rng.randf_range(0.259,0.907))
				var tilt := spin*Basis(Vector3.BACK,s*rng.randf_range(0.229,0.67))
				_tufts.box(shoot,Vector3(0.103,0.041,0.049),green,tilt)
			if bloom:
				var top := foot+Vector3.UP*rng.randf_range(0.07,0.097)
				var petal := Color("ffec8a") if i%3==2 else Color("fff9e6")
				var d := rng.randf_range(0.052,0.077)
				for j in 4:
					var yaw := spin*Basis(Vector3.UP,PI*0.5*j)
					_tufts.box(top+yaw*Vector3(0,0,d*0.81),Vector3(d,0.032,d),petal,yaw)
				_tufts.box(top+Vector3.UP*0.014,Vector3(d,0.038,d),Color("f6ac22"),spin)

func _reeds(p: Vector3) -> void:
	for j in rng.randi_range(3, 7):
		var a := rng.randf() * TAU
		var basis := Basis(Vector3.UP, a)
		var h := rng.randf_range(0.214, 0.592)
		var foot := p + basis * Vector3(0, -0.026, 0.083)
		var end := foot + basis * Vector3(0, h, rng.randf_range(0.088,0.256))
		_tufts.sway = 0.032
		_tufts.beam(foot, end, 0.037, 0.041, Color("ce8e38"))
		_tufts.sway = 0.051
		_tufts.box(end, Vector3(0.071, 0.201, 0.078), Color("f3d298"), basis * Basis(Vector3.RIGHT,0.452))
		_tufts.box(end + basis * Vector3(0,0.09,0.065), Vector3(0.051,0.143,0.054), Color("fff1c9"), basis * Basis(Vector3.RIGHT,0.855))

func _short_grass(p: Vector3) -> void:
	_tufts.sway = 0.009
	for j in rng.randi_range(2, 6):
		var off := Vector3(rng.randf_range(-0.196, 0.196), 0.017, rng.randf_range(-0.137, 0.137))
		_tufts.box(p + off, Vector3(rng.randf_range(0.042, 0.125), 0.032, 0.059), LEAF[rng.randi_range(1, 3)])

func _blades(p: Vector3, h: float) -> void:
	_tufts.sway = h * 0.123
	for j in 5:
		var a := rng.randf_range(0, TAU)
		var rot := Basis(Vector3.UP, a)
		var height := rng.randf_range(0.57, 1.13) * h
		var off := rot * Vector3(0, height * 0.398, rng.randf_range(0.026, 0.134))
		_tufts.box(p + off, Vector3(0.052, height, 0.056), LEAF[rng.randi() % 4], rot * Basis(Vector3.RIGHT, rng.randf_range(0.23, 0.69)))

func _flowers(p: Vector3) -> void:
	_blades(p, 0.237)
	var c: Color = PETAL[rng.randi() % PETAL.size()]
	_blooms.sway = 0.026
	for j in rng.randi_range(2, 5):
		var h := rng.randf_range(0.176, 0.349)
		var off := Vector3(rng.randf_range(-0.162, 0.163), 0, rng.randf_range(-0.132, 0.142))
		var head := p + off + Vector3.UP * h
		_blooms.box(p + off + Vector3.UP * h * 0.5, Vector3(0.03, h, 0.028), LEAF[0])
		var spin := Basis(Vector3.UP, rng.randf() * PI)
		var tilt := spin * Basis(Vector3.RIGHT, rng.randf_range(-0.4, 0.38))
		_blooms.box(head, Vector3(0.154, 0.05, 0.056), c, tilt)
		_blooms.box(head + Vector3.UP * 0.004, Vector3(0.057, 0.051, 0.153), c, tilt)
		_blooms.box(head + Vector3.UP * 0.029, Vector3(0.061, 0.041, 0.059), Color("ffae23"), tilt)
	_blooms.sway = 0

func _boulders(p: Vector3) -> void:
	var w := rng.randf_range(0.174, 0.507)
	var basis := Basis(Vector3.UP, rng.randf_range(-0.38, 0.39))
	var c: Color = ROCK[rng.randi() % ROCK.size()]
	_blooms.box(p + Vector3.UP * w * 0.22, Vector3(w, w * 0.69, w * 0.83), c, basis)
	_blooms.box(p + Vector3.UP * w * 0.544, Vector3(w * 0.81, w * 0.23, w * 0.627), c.lightened(0.097), basis)
	_blooms.box(p + basis * Vector3(w * 0.417, w * 0.12, w * 0.349),
		Vector3(w * 0.566, w * 0.38, w * 0.622), c.darkened(0.124), basis)
