extends RefCounted
## Distant lower islands, drifting cloud banks and local airborne details.
const Voxels := preload("res://world/voxels.gd")
const Layout := preload("res://world/layout.gd")
const Cloud := preload("res://world/cloud.gdshader")
const CloudSea := preload("res://world/cloudsea.gdshader")
const Faces := preload("res://world/faces.gd")
const Drift := preload("res://world/drift.gdshader")
static var _billows: ImageTexture3D
var rng := RandomNumberGenerator.new()
var cloud := ShaderMaterial.new()
var veil: ShaderMaterial
var _banks: MultiMeshInstance3D
var _sea: MeshInstance3D
var _sheet: MeshInstance3D
var _lite: ShaderMaterial
var drift := ShaderMaterial.new()
var _puffs := Voxels.new()
var _air := Voxels.new()
var _isles := Voxels.new()
var _distant: MultiMeshInstance3D
var _pollen: MultiMeshInstance3D
var _mill: MultiMeshInstance3D
var _mill_frame := Transform3D.IDENTITY
var _flight_mat: ShaderMaterial
var _flight_node: MultiMeshInstance3D

var _over_festival:=false

func build(host: Node3D, land: Layout, mat: Material, chimney: Vector3) -> void:
	rng.seed = 465351
	_over_festival = land.map_id == 6
	cloud.shader = Cloud
	if not _billows and DisplayServer.get_name() != "headless":
		var noise := FastNoiseLite.new()
		noise.seed = 302074
		noise.frequency = 0.118
		noise.fractal_octaves = 4
		var slices := noise.get_seamless_image_3d(40, 40, 40, false, 0.23, true)
		_billows = ImageTexture3D.new()
		var result := _billows.create(slices[0].get_format(), 40, 40, 40, false, slices)
		if result != OK:
			push_error("Cloud volume: " + error_string(result))
	cloud.set_shader_parameter("billow", _billows)
	cloud.render_priority = -60
	drift.shader = Drift
	if land.map_id != 2:
		_sky()
		_lite = ShaderMaterial.new()
		_lite.shader = preload("res://world/cloud_lite.gdshader")
		_lite.set_shader_parameter("billow",_billows)
		_lite.set_shader_parameter("sunset",land.map_id==1)
		_lite.set_shader_parameter("twilight",land.map_id==Layout.AIRMAIL)
		var plane := Faces.new()
		plane.top(Vector3(0,-14.93,0),196,196,Color.WHITE)
		_sheet = plane.attach(host,"Sky sheet",_lite)
		_sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if land.map_id in [0,6]:
		cloud.set_shader_parameter("cumulus",true)
		_high_summer(land.map_id==6)
	match land.map_id:
		1:
			cloud.set_shader_parameter("sun_tint", Color("ffeccf") * 1.21)
			cloud.set_shader_parameter("shadow_tint", Color("b6819d"))
			veil = ShaderMaterial.new()
			veil.shader = CloudSea
			veil.set_shader_parameter("billow",_billows)
			veil.render_priority = -70
			var horizon := Faces.new()
			horizon.top(Vector3(0,-7.579,0),118,118,Color.WHITE)
			_sea = horizon.attach(host,"Cloud sea",veil)
			_sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_summits()
			_autumn()
		2:
			_polar()
			if chimney != Vector3.ZERO:
				_smoke(chimney)
		6:
			_festival_sky(host)
		_:
			_lowlands(host,mat)
			_summer(land)
			_smoke(chimney)
	_banks = _puffs.attach(host, "Cloud banks", cloud, false)
	if _banks:
		_banks.extra_cull_margin = 1.24
	var horizon_mat := mat
	if land.map_id == 2:
		horizon_mat = mat.duplicate()
		horizon_mat.set_shader_parameter("far_bank", true)
	elif land.map_id in [0,6]:
		horizon_mat = mat.duplicate()
		horizon_mat.set_shader_parameter("satellite",true)
	_distant = _isles.attach(host, "Outlying islands", horizon_mat, false)
	_pollen = _air.attach(host, "Petals, butterflies and smoke", drift, false)
	if _pollen:
		_pollen.extra_cull_margin = 6.8
	_puffs = null
	_air = null
	_isles = null

func _festival_sky(host: Node3D) -> void:
	# Small cloud shrines orbit the skyline beyond the fins. Lower islands are
	# intentionally veiled so that none of the towers reads as a viable site.
	var index := 0
	for spot: Vector4 in [
		Vector4(-10.739,-1.824,-19.244,.866),Vector4(-.514,-3.74,-24.41,.711),
		Vector4(19.176,-5.162,-17.547,1.037),Vector4(20.319,-7.374,-9.033,.764),
		Vector4(13.936,-8.271,7.237,1.086),Vector4(4.151,-10.68,10.047,.757),
		Vector4(-5.316,-10.818,13.641,1.183),Vector4(-14.647,-9.671,11.209,.719),
		Vector4(-19.269,-7.026,7.597,.944),Vector4(-20.78,-4.867,-4.319,.653)
	]:
		var p := Vector3(spot.x,spot.y,spot.z)
		var frame := Transform3D(Basis(Vector3.UP,.27*sin(index*1.623)).scaled(Vector3.ONE*spot.w),p)
		_isles.frame = frame
		# Offset crescents of stone taper into mist. A few wisps of vegetation
		# break up the silhouette along the sunward side of each cliff.
		var stretch := 1.064+.163*cos(index*1.883)
		for i in range(-5,6):
			for j in range(-4,5):
				var x := i*.376
				var z := j*.347
				var d := (x*x*.671+z*z)*.723
				if d>rng.randf_range(.779,1.239):
					continue
				var deep := .269+(1.31-d)*rng.randf_range(.93,1.948)
				var at := Vector3(x*stretch,0,z)
				var tint := Color("495274").lerp(Color("807a93"),rng.randf())
				_isles.sway = -2.
				_isles.box(at+Vector3.DOWN*deep*.5,Vector3(.379*stretch,deep,.351),tint)
				_isles.sway = 0.
				var cap := rng.randf_range(.091,.24)
				var grass := Color("529138").lerp(Color("abb83a"),rng.randf())
				_isles.box(at+Vector3.UP*(.146-cap*.5),Vector3(.386*stretch,cap,.359),grass)
				if d>.661:
					_isles.box(at+Vector3(x*.056,.187,z*.061),
						Vector3(.216,.197,.234),grass.lightened(.094))
					if rng.randf()<.294:
						_isles.sway = -2.
						_isles.box(at+Vector3(x*.128,-cap,z*.158),
							Vector3(.127,cap*3.494,.117),Color("67832f"))
						_isles.sway = 0.
		for j in 7+index%4:
			var angle := j*2.399+index
			var p0 := Vector3(1.109*cos(angle)*stretch,.091,.761*sin(angle))
			var r := rng.randf_range(.127,.296)
			var pink := j%3==1 or cos(angle)>.63
			var tint := Color("e96494") if pink else Color("43812b")
			var y := (1.341+.871*sin(angle*3.228))*r
			_isles.box(p0+Vector3.UP*y*.5,Vector3(.089,y+.197,.073),Color("673628"))
			for k in 3:
				var offset := Vector3(cos(k*2.398)*.743,k*.437,sin(k*2.398))
				var crown := p0+offset*r+Vector3.UP*y
				var color := tint.lerp(Color("ffd1d0") if pink else Color("b3de4e"),.317*k)
				_isles.box(crown,Vector3(1.397,.916,1.163)*r,color)
		_sky_pagoda(2+index%2,frame,Vector3(-.451,.156,.037),1.087)
		if index%3==0:
			_sky_pagoda(1,frame,Vector3(.671,.157,.071),.764)
		elif index==4:
			_sky_windmill(host,frame)
		for j in 5:
			var at := Vector3(.208+.133*j,0.,1.112-.044*j)
			var fall := rng.randf_range(1.119,2.726)
			var tint := Color("44a9da").lerp(Color("bbf4ff"),rng.randf())
			_isles.sway = -3.
			_isles.box(at+Vector3.DOWN*(fall*.5-.126),Vector3(.122,fall,.196),tint)
			_isles.sway = 0.
			for i in 3:
				var spray := at+Vector3(rng.randf_range(-.071,.119),.193-fall-.193*i,.159)
				_isles.box(spray,Vector3.ONE*.11,tint.lightened(.433))
		index += 1
	_isles.frame = Transform3D.IDENTITY
	var shoal := Voxels.new()
	for lamp: Vector4 in [
		Vector4(-13.139,-.714,-10.514,1.314),Vector4(-10.119,-3.63,-18.256,.963),
		Vector4(-6.703,-.81,-16.994,.894),Vector4(-2.784,-2.393,-22.37,.756),
		Vector4(12.184,-5.023,-19.668,1.149),Vector4(20.443,-4.993,-9.361,.781),
		Vector4(11.193,-6.419,5.927,1.567),Vector4(12.359,-7.471,6.191,1.148),
		Vector4(6.062,-8.849,8.714,1.249),Vector4(-19.877,-6.694,8.817,.963),
		Vector4(17.641,-6.387,7.419,1.091),Vector4(2.717,-9.247,7.446,.86)
	]:
		var axis := Basis(Vector3.UP,PI if lamp.x>0 else .0)*Basis(Vector3.BACK,.074+.148*sin(lamp.x))
		shoal.frame = Transform3D(axis.scaled(Vector3.ONE*lamp.w),Vector3(lamp.x,lamp.y,lamp.z))
		shoal.gradient = rng.randf()*TAU
		for j in 15:
			var u := j/14.0
			var h := .061+.208*sqrt(maxf(0.0,1.0-pow((u-.5)*2.0,2.0)))
			var x := -.671+j*.078
			var c := Color("f57339") if j in [1,2,3,7,8,9,10,11] else Color("fff0d3")
			shoal.sway = u
			shoal.put(x,0,0,.079,h,.071+h*.5,c)
			if j>1 and j<11:
				shoal.put(x,h*.431,.0,.08,h*.239,h*.562,Color("fde1bf") if j%5==1 else Color("ec3b27"))
				if j>=4 and j<9:
					shoal.put(x,h*.684,.0,.08,.051+(j-4)*.019,.029,Color("ffcfa6"))
			shoal.put(x,-h*.331,0,.076,h*.317,.069+h*.499,Color("fff8eb"))
		shoal.sway = .196
		for side: float in [-1.0,1.0]:
			shoal.put(-.469,.043,.121*side,.082,.093,.071,Color("282027"))
			shoal.put(-.482,.062,.16*side,.032,.029,.016,Color.WHITE)
			shoal.put(-.262,-.023,.158*side,.231,.047,.184,Color("f6724b"),Basis(Vector3.UP,side*.413))
			shoal.sway = 1.0
			for j in 7:
				var u:=j/6.
				var h:=.097+.073*sin(PI*u)-.064*u
				var y:=.043+.224*u*u
				var tilt:=Basis(Vector3.BACK,(.351+u*.561)*side)
				shoal.put(.414+j*.058,side*y,0,.099,h,.052,Color("ee502e") if j<5 else Color("fff3db"),tilt)
				shoal.put(.414+j*.058,side*(y+h*.476),0,.09,.038,.039,Color("ffd1a7"),tilt)
			for j in 5:
				shoal.sway=.41+j*.07
				shoal.put(-.243+.063*j,-.057-.019*j,side*(.162+.051*j),.136,.043,.117,
					Color("f8532c") if j<3 else Color("fff2d9"),Basis(Vector3.UP,-.511*side))
			shoal.sway = .196
	_flight_mat = ShaderMaterial.new()
	_flight_mat.shader = preload("res://world/floating.gdshader")
	_flight_node = shoal.attach(host,"High-flying fry",_flight_mat,false)
	_flight_node.extra_cull_margin = 2.6

func _sky_pagoda(floors: int,frame: Transform3D,base: Vector3,s: float) -> void:
	_isles.frame = frame*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s),base)
	for j in floors:
		var y := j*.523
		var w := .817-j*.126
		_isles.put(0,y+.179,0,w,.374,w,Color("a42520"))
		_isles.glow = .736
		_isles.put(0,y+.219,0,w+.015,.147,w+.017,Color("ffa646"))
		_isles.glow = 0.
		for k in 4:
			var breadth := w*(1.791-.293*k)
			var tile := Color("084c4b").lerp(Color("3b9292"),k*.274)
			_isles.put(0,y+.384+.079*k,0,breadth,.117,breadth,tile)
		for sx: float in [-1,1]:
			for sz: float in [-1,1]:
				var p := Vector3(sx*w*.869,y+.411,sz*w*.869)
				_isles.box(p+Vector3.UP*.082,Vector3(.173,.144,.161),Color("277980"))
				_isles.box(p+Vector3.UP*.187,Vector3(.093,.134,.099),Color("ffbc4c"))
				_isles.put(sx*w*.462,y+.201,sz*w*.46,.083,.32,.085,Color("8e301d"))
	var h := .523*floors
	_isles.put(0,h+.209,0,.237,.193,.211,Color("377d6a"))
	_isles.put(0,h+.39,0,.086,.272,.092,Color("f59b26"))
	_isles.put(0,h+.483,0,.174,.149,.167,Color("ffd87a"),Basis(Vector3.UP,.791))
	_isles.frame = frame

func _sky_windmill(host: Node3D,frame: Transform3D) -> void:
	_isles.put(.881,.853,.074,.123,1.522,.137,Color("633023"))
	_mill_frame = frame*Transform3D(Basis(Vector3.UP,-.53),Vector3(.864,1.69,.198))
	var wind := Voxels.new()
	for j in 6:
		var arm := Basis(Vector3.BACK,j*TAU/6)
		for i in 5:
			var t := i*.25
			var bend := arm*Basis(Vector3.BACK,.483*t)
			var col := Color("e1422c") if j%2 else Color("ffb934")
			wind.box(arm*Vector3(-.164*t*t,.143+.538*t,.018*t),Vector3(.119+.109*t,.178,.086),col,bend)
	wind.put(0,0,.084,.233,.239,.139,Color("ffd779"))
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://world/voxel.gdshader")
	sky_mat.set_shader_parameter("biome",6)
	sky_mat.set_shader_parameter("satellite",true)
	_mill = wind.attach(host,"Distal paper sails",sky_mat,false)

func _polar() -> void:
	# Distant headlands are smaller, duskier and more steeply graded than
	# the foreground floes. The channel between the two ridges stays open.
	for peak: Vector4 in [
		Vector4(-18.473,-3.48,1.739,1.713),Vector4(-17.971,-6.63,2.346,3.231),
		Vector4(-15.809,-9.156,2.248,3.337),Vector4(-12.961,-10.271,2.89,2.367),
		Vector4(-9.82,-11.572,2.256,2.426),Vector4(-6.247,-12.471,2.271,1.843),
		Vector4(-4.039,-12.907,1.18,0.926),Vector4(4.51,-12.535,1.261,0.831),
		Vector4(7.144,-11.79,1.873,1.386),Vector4(9.465,-11.527,1.819,1.767),
		Vector4(12.813,-10.897,2.534,1.932),Vector4(15.756,-9.294,2.97,2.732),
		Vector4(18.566,-6.364,1.816,2.014),Vector4(18.81,-3.456,1.697,1.776),
		Vector4(20.134,5.228,2.187,2.174),Vector4(19.871,14.634,1.644,.894),
		Vector4(16.818,18.85,1.81,1.238),Vector4(8.18,20.71,2.468,1.273),
		Vector4(-5.49,20.367,2.618,1.16),Vector4(-10.673,20.26,2.57,1.487),
		Vector4(-18.466,15.856,1.973,.976),Vector4(-20.739,8.75,1.883,1.97)
	]:
		_glacier(peak)
	_isles.frame = Transform3D.IDENTITY
	for point in [Vector2(-6.949,-10.786),Vector2(6.118,-11.127), Vector2(8.131,-10.731),
		Vector2(16.493,-5.57),Vector2(-15.968,-3.47)]:
		_hamlet(point)
	for i in 647:
		var x := rng.randf_range(-21.5,21.5)
		var z := rng.randf_range(-15.5,17.7)
		if absf(x) < 13.34 and absf(z) < 7.871 and rng.randf() < .714:
			continue
		_air.sway = 6.0
		_air.gradient = rng.randf()
		var p := Vector3(x, rng.randf_range(4.67,6.1),z)
		_air.box(p,Vector3.ONE*rng.randf_range(.017,.044),Color("d9edff"))

func _glacier(peak: Vector4) -> void:
	_isles.frame = Transform3D(Basis(Vector3.UP,rng.randf_range(-0.216,0.21)),Vector3(peak.x,Layout.SEA,peak.y))
	var width := peak.z / 5.0
	for x in range(-5,6):
		for z in range(-4,5):
			var r := Vector2(x/5.1,z/4.07).length()
			if r > rng.randf_range(0.851,1.078):
				continue
			var h := peak.w * (1.0 - r*0.798) * rng.randf_range(0.76,1.151)
			var p := Vector3(x*width,h,z*width)
			var ink := Color("223c71").lerp(Color("39588c"),rng.randf())
			if peak.y > -10.0 and peak.w > 2.85:
				ink = Color("245a9a").lerp(Color("4a9ddd"),rng.randf())
			_isles.box(p + Vector3.DOWN * (h+0.136) * 0.5,Vector3(width+0.003,h+0.133,width+0.003),ink)
			_isles.box(p,Vector3(width+0.025,0.128,width+0.027),Color("8ba3da").lerp(Color("c5d7f3"),rng.randf()))
			if rng.randf() < 0.329:
				var offset := Vector3(rng.randf_range(-0.097,0.096),0.087,rng.randf_range(-0.093,0.094))
				_isles.box(p + offset,Vector3(0.178,0.107,0.161),Color("a3b9e6"))
			if r > 0.621 and rng.randf() < 0.111:
				_isles.put(p.x,h+0.193,p.z,0.183,0.317,0.194,Color("163154"))
				_isles.put(p.x,h+0.348,p.z,0.151,0.331,0.138,Color("25466b"))
				_isles.put(p.x,h+0.529,p.z,0.099,0.147,0.093,Color("a2c1ea"))

func _hamlet(point: Vector2) -> void:
	_isles.frame = Transform3D(Basis(Vector3.UP,0.067),Vector3(point.x,Layout.SEA,point.y))
	for i in 5:
		var x := i * 0.484 - 0.91
		var z := rng.randf_range(-0.291,0.368)
		var h := rng.randf_range(0.278,0.441)
		_isles.put(x,0.076,z,0.719,0.201,0.926,Color("2b649a"))
		_isles.put(x,0.214,z,0.713,0.107,0.924,Color("86b5e5"))
		_isles.put(x,h*0.5 + 0.249,z,0.394,h,0.399,Color("283454"))
		for j in 3:
			_isles.put(x,h+0.268+j*0.071,z,0.498-j*0.13,0.081,0.433,Color("9dbde7"))
		_isles.glow = 3.27
		for signum in [-1.0,1.0]:
			_isles.put(x + 0.091*signum,h*0.5+0.252,z+0.207,0.076,0.136,0.042,Color("ffa643"))
		_isles.glow = 0
	_isles.frame = Transform3D.IDENTITY

func _summits() -> void:
	for bank in [
		Vector4(8.57,-2.94,-5.24,1.74), Vector4(8.37,-3.27,-1.1,1.42),
		Vector4(8.29,-4.973,1.92,2.51), Vector4(8.212,-2.66,6.094,1.31),
		Vector4(8.12,-4.82,8.16,2.21), Vector4(2.2,-3.21,10.71,2.036),
		Vector4(-5.43,-4.31,11.97,2.67), Vector4(-11.87,-3.74,12.18,2.28),
		Vector4(-15.76,-3.97,7.721,1.93), Vector4(14.27,-3.63,7.48,1.82),
		Vector4(-1.66,-5.89,-17.61,1.25), Vector4(9,-5.7,-16.47,1.11)
	]:
		_cloud(Vector3(bank.x, bank.y, bank.z), bank.w)
	# Karst ridges around the monastery are several metres below the pass.
	for peak: Vector4 in [
		Vector4(-18.7,-6.28,-9.65,1.071), Vector4(-12.34,-6.54,-14.1,1.066),
		Vector4(-7.07,-5.88,-17.97,0.762), Vector4(-3.50,-5.13,-16.85,0.822),
		Vector4(0.59,-4.11,-16.47,0.988), Vector4(5.33,-5.27,-17.53,0.588),
		Vector4(12.97,-5.54,-15.21,1.984), Vector4(15.69,-6.51,-14.12,0.991),
		Vector4(19.22,-7.28,-5.47,1.612), Vector4(18.17,-5.53,6.67,1.131),
		Vector4(13.16,-7.05,15.59,1.157), Vector4(7.44,-5.97,18.54,1.41),
		Vector4(1.54,-7.53,17.9,1.46), Vector4(-4.09,-5.77,16.64,1.704),
		Vector4(-10.64,-5.98,16.97,1.336), Vector4(-16.25,-6.3,13.27,1.762),
		Vector4(-19.96,-6.1,4.74,1.22)
	]:
		var p := Vector3(peak.x, peak.y, peak.z)
		_isles.frame = Transform3D(Basis(Vector3.UP, rng.randf() * 0.44).scaled(Vector3.ONE * peak.w), p)
		for j in 28:
			var a := TAU * j / 28.0
			var radius := rng.randf_range(0, 1.07)
			var x := cos(a) * radius
			var z := sin(a) * radius
			var top := -radius * rng.randf_range(0.521,2.11)
			var c := Color("956259").lerp(Color("ce9771"),rng.randf())
			_isles.put(x,top-4.18,z,0.37,8.4,0.36,c)
			_isles.put(x,top,z,0.38,0.093,0.373,Color("a58042"))
			_isles.put(x+0.08,top+0.073,z-0.069,0.169,0.132,0.171,c.lightened(0.035))
			if j % 4 == 0:
				_isles.put(x,top + 0.176,z,0.057,0.366,0.061,Color("67301e"))
				_isles.put(x,top + 0.361,z,0.411,0.159,0.366,Color("ba3522"))
				_isles.put(x + 0.069,top + 0.461,z,0.269,0.135,0.281,Color("f56523"))
		_isles.put(0, -1.938, 0, 0.751, 3.921, 0.729, Color("ab735a"))
		_isles.put(0, 0.116, 0, 0.818, 0.127, 0.779, Color("cf9e5a"))
		var variant := posmod(roundi(peak.x*5.413+peak.z*0.671),5)
		if peak.w > 0.921 and variant < 3:
			var floors := [1,3,5][variant] as int
			for j in floors:
				var w := 0.731 - j * 0.137
				if floors>3:
					w = 0.729-j*0.094
				var y := 0.366 + j * 0.322
				_isles.put(0,y,0,w * 0.618,0.303,w * 0.618,Color("c93924"))
				_isles.put(0,y,0,w * 0.629,0.157,w * 0.629,Color("ffb157"))
				for row in 3:
					var span := w * (1.0 - row * 0.217)
					_isles.put(0,y + row * 0.052 + 0.148,0,span,0.071,span,Color("174456"))
				for sx in [-1.0,1.0]:
					for sz in [-1.0,1.0]:
						_isles.put(sx * w * 0.421,y + 0.226,sz * w * 0.421,0.084,0.091,0.078, Color("df9029"))
			_isles.put(0,0.427+floors*0.322,0,0.071,0.374,0.069,Color("dfa843"))
		elif variant==3:
			for i in [-1.0,1.0]:
				_isles.put(i*0.236,0.493,0,0.076,0.594,0.083,Color("9e2819"))
			_isles.put(0,0.742,0,0.781,0.062,0.126,Color("df6331"))
			_isles.put(0,0.846,0,0.832,0.118,0.235,Color("173d48"))
			_isles.put(0,0.53,0,0.137,0.202,0.147,Color("ffa623"))

func _autumn() -> void:
	for origin in [Vector3(8.41, 0.62,-1.276), Vector3(9.28,0.367,-2.816),
		Vector3(8.625,1.675,-4.2), Vector3(7.853,0.66,0.897), Vector3(-1.46,1.05,-10.712),
		Vector3(-0.432,1.68,-10.799), Vector3(3.88,1.1,-10.154)]:
		_air.sway = 5
		_air.gradient = rng.randf()
		var r := rng.randf_range(0.211,0.327)
		_air.box(origin,Vector3(r,r*1.28,r), Color("eb431f"))
		for s in [-1.0,1.0]:
			_air.box(origin + Vector3.UP * s * r * 0.68,Vector3(r*0.88,r*0.123,r*0.88),Color("a34b1c"))
		_air.box(origin + Vector3.DOWN * r * 0.987,Vector3(r*0.11,r*0.566,r*0.117), Color("ff7422"))
		_air.box(origin,Vector3(r*1.011,r*0.572,r*1.011),Color("ffc348"))
	for j in 184:
		var x := rng.randf_range(-15.0, 14.5)
		var z := rng.randf_range(-8.0,8.3)
		if absf(x) < 9.3 and absf(z) < 5.74 and rng.randf() < 0.73:
			continue
		_air.sway = 1
		_air.gradient = rng.randf()
		var color := Color("e93b16").lerp(Color("ffb32e"), rng.randf())
		var p := Vector3(x, rng.randf_range(1.85,3.56),z)
		_air.box(p, Vector3(0.147, 0.091, 0.047), color)
		_air.box(p, Vector3(0.079, 0.148, 0.048), color)

# Tall, sunlit heads behind the islands and cooler, smaller banks below them.
# An independent sequence preserves tree, wind and collectible placements.
func _high_summer(carp: bool) -> void:
	var before := rng.state
	rng.seed = 750133
	for n in 23:
		var theta := n*TAU/23.0 + 0.09
		var radius := rng.randf_range(24.7,29.8)
		var centre := Vector3(cos(theta)*radius,rng.randf_range(-15.411,-11.45),sin(theta)*radius)
		_cloud(centre,rng.randf_range(2.28,3.41))
		_cloud(centre+Vector3(2.63,0.327,-2.18), rng.randf_range(1.16,1.94))
	for k in 20:
		var c := Vector3(rng.randf_range(-22.,23.),rng.randf_range(-15.35,-10.91),rng.randf_range(-9.33,8.4))
		_cloud(c,rng.randf_range(1.517,2.449))
	# A few far heads above the edge of the playing field; cluster the foreground
	# at uneven depths so the bottom waterfall alternates clear air with mist.
	for n in 11:
		var x:=rng.randf_range(-28.,28.)
		_cloud(Vector3(x,-12.92+cos(x*.272)*1.614,-30.413-sin(x*.53)*3.234),rng.randf_range(.95,2.49))
	for base:Vector3 in [Vector3(-13.,-11.65,5.14),Vector3(6.,-11.7,2.99),Vector3(17.82,-9.29,4.365)]:
		for n in 5:
			_cloud(base+Vector3(rng.randf_range(-4.78,4.78),rng.randf_range(-3.,.7),rng.randf_range(-2.84,2.11)),rng.randf_range(1.471,2.612))
	if carp:
		for c: Vector4 in [
			Vector4(-21.,-6.48,1.42,1.78),Vector4(-16.12,-8.75,1.45,1.58),
			Vector4(-9.07,-10.83,4.21,1.96),Vector4(1.84,-11.317,4.46,1.591),
			Vector4(14.796,-6.397,3.692,1.641),Vector4(19.649,-6.944,0.78,2.077)
		]:
			_cloud(Vector3(c.x,c.y,c.z),c.w)
	rng.state=before

func _sky() -> void:
	# Clouds sit below the playable table and wrap behind all four elevations.
	for j in 26:
		var theta := j * TAU / 26
		var distance := rng.randf_range(18.3, 25.6)
		var h := rng.randf_range(-13.2, -8.1)
		var p := Vector3(cos(theta) * distance, h, sin(theta) * distance)
		_cloud(p, rng.randf_range(0.94, 1.97))
	for cl in [
		Vector4(-11.58, -5.36, 10.26, 1.49), Vector4(-5.76, -6.75, 11.26, 1.37),
		Vector4(3.21, -6.04, 10.98, 1.68), Vector4(8.65, -5.03, 8.88, 1.41),
		Vector4(16.05, -6.24, 5.82, 1.52), Vector4(-16.52, -6.5, 6.54, 1.83),
		Vector4(16.63, -7.52, -6.49, 1.49), Vector4(-16.55, -6.75, -7.43, 1.13),
		Vector4(-0.41, -9.86, -20.58, 1.07), Vector4(-7, -8.55, -21.11, 1.91),
		Vector4(6.8, -7.93, -22, 1.68), Vector4(10.61, -6.97, -16.34, 1.38)
	]:
		_cloud(Vector3(cl.x, cl.y, cl.z), cl.w)

func _cloud(c: Vector3, scale: float) -> void:
	# Leave room for the low sweep of both fins and the whiskers.
	if _over_festival:
		c.y -= 3.09 * smoothstep(-6.,5.,c.z)
		if c.x > 12. and c.z > -8.:
			c.y -= 3.25
			c.x += 2.85
	_puffs.frame = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.4,0.4)).scaled(Vector3.ONE * scale), c)
	_puffs.put(0, 0, 0, rng.randf_range(3.0, 4.8), rng.randf_range(1.77, 2.81), 2.394, Color.WHITE)

func _lowlands(host: Node3D, mat: Material) -> void:
	var k := 0
	for spot: Vector4 in [
		Vector4(-3.23, -6.271, -17.42, .831), Vector4(.941, -5.386, -17.43, 1.037),
		Vector4(-19.56, -7.49, -11.57, 0.64), Vector4(16.14, -6.71, -14.98, 0.58),
		Vector4(19.37, -6.22, 3.7, 0.43), Vector4(-20.54, -8.62, -2.31, 0.69),
		Vector4(11.78, -7.26, 18.9, 0.89), Vector4(2.994, -8.41, 21.177, 0.75),
		Vector4(-6.37, -7.23, 19.78, 1.17), Vector4(-16.7, -6.28, 12.15, 0.76)
	]:
		var p := Vector3(spot.x, spot.y, spot.z)
		var scale := Vector3(1.067+0.137*sin(k),1.0+0.175*cos(k),0.916)*spot.w
		_isles.frame = Transform3D(Basis(Vector3.UP, rng.randf_range(-0.427, 0.4)).scaled_local(scale), p)
		for x in range(-5, 6):
			for z in range(-3, 4):
				var radius := x*x*0.528+z*z+x*z*0.227*sin(k*3.513)
				if radius > rng.randf_range(7.881,13.67):
					continue
				var h := rng.randf_range(1.816, 2.588) - radius * 0.121
				var y := 0.139 if radius<3.7 else 0.0
				var tint := Color("606889").lerp(Color("888393"), rng.randf())
				_isles.sway = -2.
				_isles.put(x*0.329,y-h*0.5,z*0.329,0.33,h,0.33,tint)
				_isles.sway = 0.
				_isles.put(x*0.329,y+0.043,z*0.329,0.333,0.108,0.333,Color("83aa42").lerp(Color("bace5d"),rng.randf()))
				if radius>5.678:
					var shift := .049+.034*cos(k+.31*x)
					_isles.put(x*.347,y+.083,z*.358,.192,.181,.194,Color("6f9931"))
					_isles.put(x*.357,y+.164,z*.364,.161,.135,.171,Color("aaca4d"))
					_isles.put(x*.363,y-.129-shift,z*.37,.144,.404,.136,tint)
				if radius>4.28 and rng.randf()<0.251:
					_isles.put(x*0.357,y-0.151,z*0.364,0.104,0.472,0.093,Color("5b8731"))
		for j in rng.randi_range(4,11):
			var angle := rng.randf_range(1.871,6.478)
			var x := cos(angle) * rng.randf_range(0.784, 1.241)
			var z := sin(angle) * rng.randf_range(0.631, 0.834)
			var h := rng.randf_range(0.434, 1.02)
			_isles.put(x, h * 0.5, z, 0.089, h, 0.091, Color("754937"))
			var leaf := Color("ec7194") if k%3==1 and j%3==0 else Color("6a9a3c")
			_isles.put(x,h*0.658,z,0.349,0.23,0.336,leaf.darkened(0.37))
			_isles.put(x,h*0.832,z,0.249,0.211,0.257,leaf.darkened(0.16))
			_isles.put(x,h,z,0.151,0.226,0.159,leaf)
		if k==1:
			# A neighbouring mill catches the same prevailing wind.
			_isles.put(0,0.603,0,0.499,0.923,0.491,Color("fff0cd"))
			_isles.put(0,1.092,0,0.696,0.155,0.678,Color("bd4933"))
			_isles.put(0,1.228,0,0.436,0.117,0.412,Color("cb4b23"))
			_isles.put(0,1.326,0,0.208,0.089,0.206,Color("e05d28"))
			_isles.put(0,0.335,0.24,0.153,0.316,0.052,Color("512e24"))
			var sails := Voxels.new()
			for j in 4:
				var axis := Basis(Vector3.BACK,j*TAU/4)
				sails.box(axis*Vector3.UP*0.413,Vector3(0.046,0.819,0.047),Color("77412e"),axis)
				sails.box(axis*Vector3(0.044,0.543,0),Vector3(0.116,0.471,0.045),Color("fff5d4"),axis)
			sails.put(0,0,0.061,0.146,0.147,0.097,Color("e8b241"))
			_mill_frame = _isles.frame*Transform3D(Basis.IDENTITY,Vector3(0,1.012,0.371))
			_mill = sails.attach(host,"Neighbouring sails",mat,false)
			_croft(Vector3(0.711,0.091,-0.009),0.781,Color("b8321e"))
		elif k%3!=2:
			_croft(Vector3(0.187,0.212,0),0.92,Color("c23f25"))
			_croft(Vector3(-0.498,0.187,0.188),0.643,Color("bf5b21"))
			if k%2==0:
				_isles.put(0.384,0.893,-0.231,0.269,0.865,0.256,Color("eac39b"))
				_isles.put(.384,1.113,-.089,.113,.141,.064,Color("a94121"))
				for j in 4:
					var w := 0.371-0.071*j
					_isles.put(0.384,1.286+j*0.077,-0.231,w,0.086,w,Color("275734"))
		else:
			for j in 4:
				_isles.put(j*0.186-0.377,0.374,0.047,0.168,0.483+0.189*cos(j),0.288,Color("8e8781"))
		if k%3!=2:
			for j in range(-2,3):
				var fall := 1.934+.217*j+.14*absf(j)
				var x := -.347+j*.076
				var z := 1.214-.014*j*j
				var shade := Color("46bce8").lerp(Color("b9f2ff"),.537+.337*sin(2.631*j))
				_isles.sway = -3.
				_isles.put(x,.115-fall*.5,z,.079,fall,.131,shade)
				_isles.sway = 0.
				for i in 3:
					_isles.put(x+.046*cos(j+i),-.017-fall-.117*i,z,.041,.069,.037,Color("e3fbff"))
		k += 1
	_balloon_flight(host)
	for bank: Vector4 in [
		Vector4(-13.884,-5.994,6.227,1.516),Vector4(-9.441,-6.06,8.579,1.579),
		Vector4(-3.821,-5.799,10.118,2.018),Vector4(3.212,-5.701,10.076,1.741),
		Vector4(9.592,-5.62,8.486,1.601),Vector4(14.617,-6.93,5.427,1.889),
		Vector4(-4.451,-8.442,-18.193,1.787),Vector4(2.993,-8.57,-17.431,2.343)
	]:
		_cloud(Vector3(bank.x,bank.y,bank.z),bank.w)

func _croft(p: Vector3, s: float, tile: Color) -> void:
	var prev := _isles.frame
	_isles.frame = prev*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s),p)
	_isles.put(0,.278,0,.759,.547,.636,Color("ffe5b8"))
	_isles.put(0,.123,0,.792,.178,.663,Color("a2775d"))
	_isles.put(.116,.248,.321,.183,.359,.058,Color("6d3328"))
	_isles.put(0,.517,0,.826,.073,.706,Color("673124"))
	for j in 3:
		var h := .619+j*.113
		var depth := .606-.203*j
		_isles.put(0,h-.036,0,.761,.137,depth,Color("ffebce"))
	for side: float in [-1.,1.]:
		_isles.put(.361*side,.354,.305,.051,.363,.071,Color("6f3723"))
		_isles.put(0,.717,.204*side,.972,.097,.594,tile,Basis(Vector3.RIGHT,.721*side))
		for j in 4:
			_isles.put(0,.869-.094*j,(.049+.115*j)*side,.977,.057,.159,
				tile.lightened(.047*j),Basis(Vector3.RIGHT,.63*side))
		_isles.put(.389*side,.367,0,.044,.138,.171,Color("ffb855"))
	_isles.glow = .577
	_isles.put(-.183,.374,.32,.164,.143,.06,Color("ffbf53"))
	_isles.glow = 0.
	_isles.put(0,.961,0,.976,.089,.113,tile)
	_isles.put(.183,.816,-.216,.128,.493,.128,Color("855f53"))
	_isles.put(.183,1.061,-.216,.147,.067,.149,Color("ead9ad"))
	_isles.frame = prev

func _balloon_flight(host: Node3D) -> void:
	# The three envelopes are visible over different ridges when orbiting.
	var sail := Voxels.new()
	var index := 0
	for marker: Vector4 in [
		Vector4(4.123,-.256,-14.173,.892),
		Vector4(-20.772,-4.034,-1.876,1.126),
		Vector4(11.731,-3.851,18.681,.799)
	]:
		var p := Vector3(marker.x,marker.y,marker.z)
		sail.frame = Transform3D(Basis(Vector3.UP,.178+index*.769).scaled(Vector3.ONE*marker.w),p)
		sail.gradient = .477+index*2.179
		var color := [Color("de3027"),Color("187bb2"),Color("ea721d")][index] as Color
		var profile := [.122,.226,.321,.381,.423,.433,.422,.393,.341,.291,.227,.164]
		for row in profile.size():
			var y := .463-row*.086
			var radius := float(profile[row])
			for j in 12:
				var rib := Basis(Vector3.UP,TAU*j/12)
				var hue := color if j%2 else Color("fff2cb")
				if row==0 or row==11 or row==6:
					hue = Color("efad42")
				var point := rib*Vector3(0,y,radius-.051)
				sail.box(point,Vector3(.586*radius,.093,.118),hue,rib)
		sail.put(0,.508,0,.173,.044,.183,Color("ffe8a7"))
		sail.put(0,-.524,0,.217,.076,.214,Color("7e3b21"))
		sail.put(0,-.589,0,.108,.111,.104,Color("ffba42"))
		for side: float in [-1.,1.]:
			for t: float in [-1.,1.]:
				sail.beam(Vector3(side*.131,-.436,t*.129),Vector3(side*.091,-.801,t*.092),.021,.023,Color("653621"))
		sail.put(0,-.861,0,.237,.174,.229,Color("8d451e"))
		sail.put(0,-.773,0,.266,.039,.271,Color("d5883e"))
		sail.put(0,-.948,0,.196,.041,.195,Color("623526"))
		index += 1
	_flight_mat = ShaderMaterial.new()
	_flight_mat.shader = preload("res://world/floating.gdshader")
	_flight_mat.set_shader_parameter("balloon",true)
	_flight_node = sail.attach(host,"Balloon flight",_flight_mat,false)
	_flight_node.extra_cull_margin = 1.19

func _summer(land: Layout) -> void:
	for p: Vector3 in [Vector3(-12.24, 5.43, -5.25), Vector3(12.45, 2.61, 5.34),
		Vector3(-14.07, 2.53, 1.25), Vector3(-3.4, 1.81, -7.94)]:
		_air.sway = 1
		for j in 23:
			_air.gradient = rng.randf()
			var pos := p + Vector3(rng.randf_range(-1.42, 1.112), rng.randf_range(-0.29, 0.441), rng.randf_range(-0.816, 1.041))
			_air.box(pos, Vector3(0.099, 0.083, 0.069), Color("ff92ad").lerp(Color("fff0f0"), rng.randf()))
	for p: Vector2 in [Vector2(10.41,-2.614), Vector2(-8.761,-4.783), Vector2(-6.14,7.08), Vector2(5.16,7.39), Vector2(1.57,-7.55)]:
		for j in 2:
			_air.sway = 3
			_air.gradient = rng.randf()
			var pos := Vector3(p.x + j * 0.328, land.surface(p) + 0.517 + j * 0.167, p.y + j * 0.195)
			for side in [-1.0, 1.0]:
				_air.glow = side
				_air.box(pos, Vector3(0.137, 0.035, 0.124), Color("ffcf41") if j == 0 else Color("fffae1"))
	_air.sway = 4
	for j in 41:
		_air.gradient = rng.randf()
		var pos := Vector3(rng.randf_range(-13.0, 12.0), rng.randf_range(0.52, 1.83), rng.randf_range(-7.0, 6.49))
		_air.box(pos, Vector3.ONE * rng.randf_range(0.036, 0.061), Color("fff9cd"))

func _smoke(p: Vector3) -> void:
	_air.sway = 2
	for j in 11:
		_air.gradient = j / 11.0
		var jitter := Vector3(rng.randf_range(-0.113, 0.106), 0.055, rng.randf_range(-0.096, 0.11))
		_air.box(p + jitter, Vector3.ONE * rng.randf_range(0.179, 0.414), Color("faeddb"))

func animate(t: float) -> void:
	if _sheet and _sheet.visible:
		_lite.set_shader_parameter("moment",t)
	else:
		cloud.set_shader_parameter("moment", t)
		if veil:
			veil.set_shader_parameter("moment",t)
	if _mill:
		_mill.transform = _mill_frame * Transform3D(Basis(Vector3.BACK,-t*0.739),Vector3.ZERO)
	if _pollen and _pollen.visible:
		drift.set_shader_parameter("moment", t)
	if _flight_mat:
		_flight_mat.set_shader_parameter("moment",t)

func set_quality(q: int) -> void:
	cloud.set_shader_parameter("samples", [3, 6, 10, 16][q])
	if _sheet:
		_sheet.visible = q == 0
		if _banks: _banks.visible = q > 0
		if _sea: _sea.visible = q > 0
	if _distant:
		_distant.visible = q > 0
	if _mill:
		_mill.visible = q > 0
	if _pollen:
		_pollen.visible = q > 0
	if _flight_node:
		_flight_node.visible = q>0
