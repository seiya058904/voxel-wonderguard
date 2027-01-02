extends RefCounted
## Shallow bent rivers, segmented cascades and suspended spray. The bridge,
## waterfall ledges and the placement mask share the same half-metre cells.
const Faces := preload("res://world/faces.gd")
const Voxels := preload("res://world/voxels.gd")
const Layout := preload("res://world/layout.gd")
const Surface := preload("res://world/water.gdshader")
const Sea := preload("res://world/sea.gdshader")
const Glint := preload("res://world/glint.gdshader")
const Falls := preload("res://world/cascade.gdshader")
const Mist := preload("res://world/spray.gdshader")
const Koi := preload("res://world/koi.gdshader")

var surface := ShaderMaterial.new()
var falls := ShaderMaterial.new()
var mist := ShaderMaterial.new()
var sea: ShaderMaterial
var glint: ShaderMaterial
var _glints: MultiMeshInstance3D
var _water := Faces.new()
var _curtain := Voxels.new()
var _spray := Voxels.new()
var _plants := Voxels.new()
var _rng := RandomNumberGenerator.new()
var _spray_node: MultiMeshInstance3D
var _shoal: ShaderMaterial

func build(host: Node3D, land: Layout, mat: Material) -> void:
	_rng.seed = 2370
	surface.shader = Surface
	surface.render_priority = -40
	falls.shader = Falls
	mist.shader = Mist
	if land.map_id >= 3:
		return
	for iz in range(-Layout.EXTENT.y, Layout.EXTENT.y):
		for ix in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			var p := land.centre(ix, iz)
			var head := land.headwater(p)
			if head > 0.0:
				_water.top(Vector3(p.x, head, p.y), Layout.CELL, Layout.CELL, Color.WHITE)
			if land.tile(ix, iz) != Layout.BED:
				continue
			var here := Vector3(p.x, Layout.WATER, p.y)
			_water.top(here, Layout.CELL, Layout.CELL, Color.WHITE)
			if land.tile(ix, iz + 1) == Layout.VOID:
				var bottom := -1.48 if land.map_id == 2 else _rng.randf_range(-6.7, -5.2)
				if land.map_id==0:
					waterfall(_curtain,_spray,here + Vector3.BACK*.244,.501,bottom+.581,true)
				else:
					_cascade(here + Vector3.BACK * 0.25, 0.5, bottom, false)
			elif land.map_id == 0 and not land.on_bridge(p) and _rng.randf() < 0.044:
				_lily(here, _rng.randf() < 0.39)
	match land.map_id:
		1:
			pass
		2:
			sea = ShaderMaterial.new()
			sea.shader = Sea
			sea.render_priority = -54
			var ocean := Faces.new()
			ocean.top(Vector3(0, Layout.SEA, 0), 96, 96, Color.WHITE)
			var waterline := ocean.attach(host, "Fjord", sea)
			waterline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			surface.set_shader_parameter("deep", Color("12409c"))
			surface.set_shader_parameter("shallows", Color("33c8dc"))
			surface.set_shader_parameter("sky", Color("83b7ed"))
			_cascade(Vector3(-10, 2.44, -3.5), 1.0, Layout.WATER, true)
		0:
			surface.set_shader_parameter("meadow",true)
			_headwaters()
			_shoal = school(host)
	var stream := _water.attach(host, "Glass streams", surface)
	if stream:
		stream.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_curtain.attach(host, "Cascades", falls)
	_spray_node = _spray.attach(host, "Spray", mist, false)
	if _spray_node:
		_spray_node.extra_cull_margin = 1.617
	_plants.attach(host, "Lilies", mat)
	_water = null
	_curtain = null
	_spray = null
	_plants = null

func _headwaters() -> void:
	# Both falls descend from the same spring. One drops directly to the
	# valley floor while the other splits over a smaller shelf.
	waterfall(_curtain,_spray,Vector3(-11.25,3.44,-5.0),1.5,Layout.WATER,false)
	waterfall(_curtain,_spray,Vector3(-13.,3.44,-4.5),1.,1.44,false)
	waterfall(_curtain,_spray,Vector3(-13.,1.44,-1.5),1.,Layout.WATER,false)
	_lily(Vector3(-10.1, Layout.WATER, -2.05), true)
	_lily(Vector3(-12.48, Layout.WATER, 0.75), true)
	_lily(Vector3(10.05, Layout.WATER, 4.38), true)
	_lily(Vector3(10.236, Layout.WATER, 0.884), true)
	_lily(Vector3(-10.221, Layout.WATER, 1.181), false)
	_lily(Vector3(-11.77, Layout.WATER, 2.446), true)
	_lily(Vector3(-11.941, Layout.WATER, 6.917), false)
	_lily(Vector3(-11.579, Layout.WATER, 6.646), true)
	_lily(Vector3(8.431, Layout.WATER, 6.844), false)

static func school(host: Node3D, lake_level: float = 0.) -> ShaderMaterial:
	var fish := Voxels.new()
	for j in 6:
		fish.sway = j
		var size := .907+.191*(j%3)
		fish.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*size),Vector3.ZERO)
		var pale := Color("ffcc62") if j%3==0 else Color("fff6cf")
		var red := Color("d92b16") if j%3 else Color("ef5917")
		for k in 12:
			var u := k/11.
			var z := -.238+.562*u
			var curve := sqrt(maxf(.001,1.-pow((u-.571)*1.688,2.)))
			var w := .043+.157*curve
			var h := .037+.094*curve
			var color := red if k in [2,3,4,7,8,9] else pale
			fish.put(0,0,z,w,h,.055,color)
			fish.put(0,-h*.328,z,w*.841,h*.437,.053,pale)
			if k>3 and k<10:
				fish.put(0,h*.383,z,.079,h*.389,.055,red)
		fish.put(0,.069,.009,.039,.073,.176,Color("ffbf3e"),Basis(Vector3.RIGHT,-.257))
		for s: float in [-1.,1.]:
			fish.put(s*.079,.047,.268,.048,.043,.056,Color("221430"))
			fish.put(s*.087,.069,.271,.017,.019,.022,Color.WHITE)
			fish.put(s*.117,.017,.036,.106,.032,.144,pale,Basis(Vector3.UP,-s*.648))
			fish.put(s*.043,0,-.274,.087,.044,.163,red,Basis(Vector3.UP,-s*.497))
			fish.put(s*.079,0,-.332,.066,.041,.109,pale,Basis(Vector3.UP,-s*.649))
			# A few white marks follow the fish at the waterline. The ripples
			# spread from the head and fade as the fish dives.
			for k in 4:
				var angle := (k+.319)*.601
				fish.glow = (k+1)/6.
				fish.put(s*.227*sin(angle),.0,.322*cos(angle),.078,.013,.013,Color("86ded8"),
					Basis(Vector3.UP,s*angle))
			fish.glow = 0.
		if lake_level>=0.:
			for i in 17:
				var r:=.1+.137*absf(sin(i*4.31))
				var a:=i*2.399
				fish.glow=1.03+.883*absf(cos(2.117*i))
				fish.detail().put(cos(a)*r,.0,sin(a)*r,.031,.051,.027,Color("b5f4ff"))
			fish.glow=.0
	var shoal := ShaderMaterial.new()
	shoal.shader = Koi
	shoal.set_shader_parameter("lake_level",lake_level)
	var node := fish.attach(host,"Koi under the lilies",shoal,false)
	if lake_level<0.:
		node.multimesh.custom_aabb = AABB(Vector3(-13,lake_level-.49,8.),Vector3(26,.984,6.12))
	else:
		node.multimesh.custom_aabb = AABB(Vector3(-13,-.87,-3.71),Vector3(26,1.641,10.883))
	return shoal

func quay_lights(host: Node3D, lamps: PackedVector3Array) -> void:
	# Long red reflections in moving water come from the positions of actual
	# lamps, even when the source itself is outside the reflective screen area.
	lamps.append_array(PackedVector3Array([
		Vector3(10.497,0.49,6.485),Vector3(14.373,0.49,6.485),
		Vector3(15.323,0.49,5.15),Vector3(-15.761,0.31,1.768),Vector3(-13.58,0.321,1.784),
		Vector3(13.8,0.14,8.01),Vector3(12.277,4.076,-4.724)
	]))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = QuadMesh.new()
	mm.instance_count = lamps.size()
	for j in lamps.size():
		mm.set_instance_transform(j, Transform3D(Basis.IDENTITY,lamps[j]))
		var wide := j >= lamps.size()-7
		mm.set_instance_custom_data(j, Color(0.0,1.21 if wide else 0.94,1.41 if wide else 0.911,1.0))
	glint = ShaderMaterial.new()
	glint.shader = Glint
	glint.render_priority = -50
	glint.set_shader_parameter("surface_y",Layout.SEA + 0.003)
	_glints = MultiMeshInstance3D.new()
	_glints.name = "Lamp trails"
	_glints.multimesh = mm
	_glints.material_override = glint
	_glints.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glints.extra_cull_margin = 4.97
	host.add_child(_glints)

func _cascade(lip: Vector3, width: float, base: float, spray: bool) -> void:
	var count := maxi(3, roundi(width / 0.123))
	var dx := width / float(count)
	for i in count:
		var x := lip.x - width * 0.5 + dx * (i + 0.5)
		var size := _rng.randf_range(0.18, 0.34)
		var z := lip.z + size * 0.40
		var y := lip.y + _rng.randf_range(-0.009, 0.032)
		var bottom := base - _rng.randf_range(0.03, 0.19)
		var c := Color("1494ba").lerp(Color("a3f2ff"), _rng.randf())
		_curtain.put(x, (y + bottom) * 0.5, z, dx + 0.0015, y - bottom, size, c)
		if not spray:
			continue
		var foot := Vector3(x, base, z + 0.12)
		for j in 2:
			var foam := _rng.randf_range(0.161, 0.331)
			_spray.sway = 0
			_spray.box(foot + Vector3(0, _rng.randf_range(0.034, 0.18), j * 0.183),
				Vector3(foam, foam * 0.87, foam), Color("c9f7ff"))
			_spray.sway = 1
			_spray.box(foot + Vector3(_rng.randf_range(-0.08, 0.08), 0.04, j * 0.08),
				Vector3.ONE * _rng.randf_range(0.037, 0.086), Color("f4feff"))

## Tossed spray and stratified water sheets share a clock. The main jet always
## reaches its basin, while a hanging fall breaks up into drops in open air.
static func waterfall(out: Voxels, drops: Voxels, lip: Vector3, width: float, bottom: float, hanging: bool) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 318377 + roundi(676.7*lip.x+1133.1*lip.z)
	var count := maxi(3,ceili(width/.114))
	var dx := width/count
	var distance := lip.y-bottom
	var shallow := distance<1.3
	for i in count:
		var x := lip.x+(i+.5-count*.5)*dx
		var rim := Vector3(x,lip.y,lip.z)
		var depth := random.randf_range(.247,.418) * (.69 if shallow else 1.)
		var y := lip.y+random.randf_range(-.004,.039)
		var stop := bottom-random.randf_range(.031,.137)
		if hanging:
			stop += distance*random.randf_range(-.011,.281)
		var color := Color("137bbc").lerp(Color("6bd5ee"),random.randf())
		out.sway = 2 if hanging else 1
		out.put(x,(y+stop)*.5,lip.z+depth*.426,dx+.002,y-stop,depth,color)
		# Stagger the airy white face so that the bottom is not a flat bar.
		var tail := lerpf(y,stop,random.randf_range(.371,.914))
		var bright := Color("2c9bd6").lerp(Color("b7e8ff"),random.randf())
		out.put(x,(y+tail)*.5,lip.z+depth*.926,dx*.622,y-tail,.047,bright)
		drops.sway = 0
		var w := random.randf_range(.099,.217)
		drops.box(rim+Vector3(0,.039,depth*.413),Vector3(w,.52*w,w*1.93),Color("c6f1fe"))
		if not hanging:
			var foot := Vector3(x,bottom,lip.z+depth*.926)
			for j in 3:
				var foam := random.randf_range(.144,.317)*(.701 if shallow else 1.)
				var plume := foot+Vector3(random.randf_range(-.114,.129),foam*random.randf_range(.344,.836),j*foam*.842)
				drops.box(plume,Vector3(foam*.831,foam*.831,foam),Color("b4f0ff").lerp(Color.WHITE,random.randf()))
				if j>0:
					drops.box(plume+Vector3(.021,.657,.171)*foam,Vector3.ONE*.413*foam,Color("effbff"))
			drops.sway = 1
			for j in 3:
				var p := foot+Vector3(random.randf_range(-.079,.093),.068,j*.096)
				drops.box(p,Vector3.ONE*random.randf_range(.049,.132),Color("f3fafa"))
		drops.sway = 2
		for j in (14 if hanging else (3 if shallow else 6)):
			drops.glow = distance*(random.randf_range(.849,1.157) if hanging else 1.0)
			drops.gradient = random.randf()
			var offset := Vector3(random.randf_range(-.091,.106),.119,depth*1.04)
			var size := random.randf_range(.032,.083)
			drops.box(rim+offset,Vector3(size,size*random.randf_range(1.,2.13),size),Color("d4f7ff"))
		if hanging:
			# An airy cloud of spray catches the last light under the ledge.
			drops.sway = 3
			for j in 9:
				var puff := random.randf_range(.087,.238)
				drops.gradient = random.randf()
				drops.put(x+random.randf_range(-.439,.436),bottom+random.randf_range(-.722,.845),
					lip.z+random.randf_range(.048,.779),puff,puff*.878,puff,Color("cef2ff"))
	out.sway = 0
	drops.sway = 0
	drops.gradient = .065
	drops.glow = 0

func _lily(p: Vector3, flower: bool) -> void:
	var yaw := _rng.randf()*TAU
	_plants.frame = Transform3D(Basis(Vector3.UP,yaw),p)
	for i in 7:
		var orientation := Basis(Vector3.UP,i*TAU/8.)
		var color := Color("4e922b").lerp(Color("94c83f"),.474+.326*cos(i*2.739))
		_plants.box(orientation*Vector3(.0,.018,.142),Vector3(.162,.034,.153),color,orientation)
		_plants.box(orientation*Vector3(0,.039,.157),Vector3(.043,.017,.113),color.lightened(.177),orientation)
	_plants.put(0,.023,0,.249,.036,.224,Color("72b12c"))
	if not flower:
		return
	for i in 8:
		var dir := Basis(Vector3.UP,TAU*i/8.)
		var rot := dir*Basis(Vector3.RIGHT,-.689)
		var tint := Color("ed65ac").lerp(Color("ffb9e2"),.517+.291*sin(i*2.719))
		_plants.box(dir*Vector3(0,.086,.09),Vector3(.079,.044,.158),tint,rot)
		_plants.box(dir*Vector3(0,.12,.13),Vector3(.063,.039,.091),Color("ffe4ec"),rot)
		_plants.box(dir*Vector3(0,.159,.068),Vector3(.067,.089,.056),Color("ffd6e5"),dir)
	_plants.put(0,.178,0,.109,.094,.106,Color("ffc937"),Basis(Vector3.UP,.742))

func set_quality(level: int) -> void:
	surface.set_shader_parameter("detail", level)
	if sea:
		sea.set_shader_parameter("detail", level)
		_glints.visible = level > 0
	if _spray_node:
		_spray_node.visible = level > 0

func animate(t: float) -> void:
	if _shoal:
		_shoal.set_shader_parameter("moment",t)
	if sea:
		sea.set_shader_parameter("moment", t)
		glint.set_shader_parameter("moment",t)
	surface.set_shader_parameter("moment", t)
	falls.set_shader_parameter("moment", t)
	mist.set_shader_parameter("moment", t)
