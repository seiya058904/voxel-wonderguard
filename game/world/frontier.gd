extends "res://world/atelier.gd"
## The four outer islands use exposed half-metre faces, with separate
## batches for close-up ornament and the non-shadowing distant landscape.
var filigree := Voxels.new()
var backdrop := Voxels.new()
var _inlay: MultiMeshInstance3D
var _weather: MultiMeshInstance3D

func finish() -> void:
	_airborne()
	super.finish()
	_inlay = filigree.attach(root,"Fine inlay",material,false)
	if layout.map_id!=Layout.LOTUS:
		var haze := material.duplicate() as ShaderMaterial
		haze.set_shader_parameter("satellite",true)
		_flows.append(haze)
		backdrop.attach(root,"Horizon",haze,false)
	filigree = null
	backdrop = null

func set_quality(q: int) -> void:
	super.set_quality(q)
	if _inlay: _inlay.visible = q > 0
	if _weather: _weather.visible = q > 0

func _airborne() -> void:
	# Keep moving flecks around the landscape rather than on the lane.
	# The existing drift shader animates each bank in a single opaque draw.
	var specks := Voxels.new()
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/drift.gdshader")
	_flows.append(mat)
	for i in 109:
		specks.gradient = rng.randf()
		var t := rng.randf_range(0.,TAU)
		var p := Vector3(cos(t)*15.17,rng.randf_range(.21,1.82),sin(t)*8.28)
		match layout.map_id:
			Layout.APIARY:
				if i%5==0:
					specks.sway = 3.
					for s: float in [-1.,1.]:
						specks.glow = s
						specks.box(p,Vector3(.146,.047,.141),Color("ffbc29") if i%2 else Color("fff5d2"))
				else:
					specks.sway = 4.
					specks.box(p,Vector3.ONE*.067,Color("fff584"))
			Layout.CANYON:
				specks.sway = 8.
				p.y = -.21-rng.randf()*1.841
				var seam := layout.watercourse if i%2 else layout.tributary
				var ledge := seam[rng.randi_range(1,seam.size()-2)]
				p.x = ledge.x+rng.randf_range(-.267,.267)
				p.z = ledge.y+rng.randf_range(-1.22,1.22)
				specks.box(p,Vector3(.093,.079,.056),Color("ffb827"))
			Layout.AIRMAIL:
				specks.sway = 4.
				p.y -= 3.36
				specks.box(p,Vector3(.341,.052,.061),Color("f0fcff"))
			Layout.LOTUS:
				specks.sway = 1. if i%3 else 8.
				p = Vector3(10.85,2.22,-6.92)+Vector3(2.416*cos(t),rng.randf(),2.13*sin(t))
				specks.box(p,Vector3(.143,.119,.073),Color("ffbcdf"))
	_weather = specks.attach(root,"Seasonal drift",mat,false)
	_weather.extra_cull_margin = 3.5

func _portal(base: Vector3,yaw: float) -> void:
	super._portal(base,yaw)
	# Keep the red entry slit common across the atlas. The upper lintel is
	# finished with local materials and the crest of its district.
	var motif := layout.map_id - Layout.APIARY
	var trim := [Color("f1b025"),Color("c06c3d"),Color("ef4435"),Color("3561af")][motif] as Color
	var tile := [Color("72ad39"),WOOD,Color("e8d5ac"),Color("dfedff")][motif] as Color
	blocks.frame = framing(base,yaw-.26)
	for s: float in [-1.,1.]:
		blocks.put(1.026*s,.156,.043,.513,.157,1.203,trim)
		blocks.put(1.027*s,.312,.572,.241,.121,.091,tile)
		blocks.put(1.069*s,1.329,.032,.326,.121,1.119,trim)
		# A low copper strap replaces the crest on the western-facing
		# mine portal. The last rear tower sits directly behind this gate.
		if layout.map_id == Layout.CANYON: continue
		for j in 4:
			var x := .109+.224*j
			var h := 2.223-.124*j
			blocks.put(s*x,h,0,.251,.173,1.205,trim)
			blocks.put(s*x,h+.089,0,.219,.047,1.247,tile)
			blocks.put(s*x,h-.018,.62,.076,.077,.055,GOLD)
		blocks.put(.79*s,2.166,-.231,.088,.501,.111,BRASS)
		blocks.put(.79*s,2.396,-.23,.158,.158,.153,trim,Basis(Vector3.BACK,.785))
	if layout.map_id != Layout.CANYON:
		blocks.put(0,2.252,0,.294,.244,1.326,BRASS)
		blocks.put(0,2.317,.693,.192,.193,.087,GOLD,Basis(Vector3.BACK,.785))
	blocks.frame = Transform3D.IDENTITY

func terraces(ground: Material, grass: Color, light: Color, stone: Color, shade: Color, depth: float) -> void:
	var land := Faces.new()
	for z in range(-Layout.EXTENT.y, Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			if layout.tile(x,z) != 0.: continue
			var site := Layout.centre(x,z)
			var p := Vector3(site.x,0,site.y)
			var d2 := layout.road2_at(x,z)
			var patch := .49+.146*sin(site.x*.91+site.y*.57)+.118*cos(site.y*1.23-site.x*.42)
			var turf := grass.lerp(light,patch+rng.randf_range(-.071,.071))
			var contact := .25*(1.-smoothstep(.54,1.67,d2))
			for marker in layout.props:
				var d := site.distance_squared_to(Vector2(marker.x,marker.y))/(marker.z*marker.z)
				contact = maxf(contact,.32*(1.-smoothstep(.21,1.61,d)))
			var rim := Vector3.ZERO
			for n: Vector2i in NEIGHBORS:
				var other := layout.tile(x+n.x,z+n.y)
				if other == 0.: continue
				var normal := Vector3(n.x,0,n.y)
				var along := Vector3(n.y,0,-n.x)*.25
				rim += normal
				var edge := p+normal*.25
				var down := Vector3.DOWN*(.91 if other == Layout.BED and layout.map_id == Layout.APIARY else depth)
				var rock := stone.lerp(shade,rng.randf()*.68)
				land.quad(edge-along,edge+along,edge+along+down,edge-along+down,rock,.36)
			if rim != Vector3.ZERO:
				_border(p,rim.normalized(),turf,d2)
				contact = maxf(contact,.126)
			land.top(p,.5,.5,turf.darkened(contact),.022)
	land.attach(root,"Cut terrace",ground)

func _border(_p: Vector3,_n: Vector3,_tint: Color,_road2: float) -> void:
	pass

func framing(p: Vector3, yaw: float, scale: float = 1.) -> Transform3D:
	return Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),p)

func villages() -> void:
	var points := [
		Vector4(-17.7,-3.63,-15.56,.93),Vector4(-.73,-2.48,-15.16,.84),
		Vector4(10.31,-4.117,-18.03,.87),Vector4(17.42,-5.28,-9.1,1.28),
		Vector4(15.03,-6.16,1.6,1.07),Vector4(-14.58,-6.43,3.79,1.0),
		Vector4(-7.91,-7.61,6.7,.861),Vector4(7.74,-8.38,4.83,.69)]
	for j in points.size():
		var p: Vector4 = points[j]
		if j==1 and layout.map_id==Layout.AIRMAIL: continue
		backdrop.frame = framing(Vector3(p.x,p.y,p.z),.27*cos(j),p.w)
		for x in range(-4,5):
			for z in range(-3,4):
				var d := (x*x*.069+z*z*.134)
				if d>rng.randf_range(.883,1.22): continue
				var h := (.38+maxf(0,1.14-d))*rng.randf_range(1.19,1.97)
				var rock := Color("646489").lerp(Color("a09baf"),rng.randf())
				var grass := Color("468838").lerp(Color("abc347"),rng.randf())
				backdrop.put(x*.46,-h*.5,z*.442,.464,h,.447,rock)
				backdrop.put(x*.46,.084,z*.442,.477,.234,.464,grass)
				if d<.52 and rng.randf()<.321:
					var bush := rng.randf_range(.437,1.121)
					backdrop.put(x*.46,bush*.531,z*.442,.117,bush,.121,BARK)
					backdrop.put(x*.46,bush,z*.442,.496,.621,.481,grass.darkened(.17))
					backdrop.put(x*.46,bush+.411,z*.442,.324,.292,.374,grass)
		if j%2:
			for i in 4:
				var h := rng.randf_range(1.9,3.43)
				backdrop.put(i*.131-.127,.166-h*.5,1.492,.147,h,.151,Color("aaeafb"))
		else:
			backdrop.put(.473,.638,.451,.874,.946,1.026,Color("fff0bf"))
			for k in range(-3,4):
				backdrop.put(.473+k*.159,1.42-.13*absf(k),.451,.174,.29,1.219,RED)
	backdrop.frame = Transform3D.IDENTITY

func gatehouse(base: Vector3, yaw: float, wall: Color, roof: Color) -> void:
	var prev := blocks.frame
	blocks.frame = framing(base,yaw)
	blocks.put(0,-.046,0,2.67,.19,1.17,wall)
	for s: float in [-1.,1.]:
		blocks.put(s*1.03,.93,0,.281,1.89,.323,wall)
		blocks.put(s*1.03,.121,0,.464,.24,.488,BRASS)
		blocks.put(s*1.03,.29,0,.371,.084,.422,GOLD)
		blocks.put(s*1.03,1.69,0,.431,.131,.471,GOLD)
		blocks.put(s*.837,1.66,0,.173,.581,.26,wall,Basis(Vector3.BACK,s*.71))
		lantern(Vector3(s*1.03,.92,.26),.86)
	blocks.put(0,1.91,0,2.76,.23,.717,roof)
	blocks.put(0,2.06,0,2.52,.081,.597,GOLD)
	blocks.put(0,2.18,0,2.21,.183,.477,roof)
	bell(Vector3(0,1.69,.31),.81)
	blocks.frame = prev

func grove(at: Vector3, scale: float, shades: Array, bloom: bool = false) -> void:
	var prev := blocks.frame
	blocks.frame = framing(at,rng.randf_range(-.31,.31),scale)
	blocks.put(0,.49,0,.47,1.11,.43,BARK)
	blocks.put(-.11,1.21,0,.33,.83,.34,WOOD,Basis(Vector3.BACK,.21))
	for i in 6:
		var a := i*2.399
		var v := Vector3(cos(a),0,sin(a))
		var foot := Vector3(-.11,1.26+i*.09,0)
		var end := v*(1.41-i*.154)+Vector3.UP*(1.84+i*.24)
		blocks.beam(foot,end,.21,.24,BARK)
		blocks.beam(end-v*.32,end+v*.58+Vector3.UP*.27,.119,.137,WOOD)
		var c: Color = shades[i%shades.size()]
		filigree.frame = blocks.frame
		for j in 12:
			var phi := j*2.399
			var d := sqrt(j/12.)*.86
			var leaf := end + Vector3(cos(phi)*d,.92-d+rng.randf_range(-.16,.12),sin(phi)*d)
			var hue := c.lerp(shades[(i+1)%shades.size()],rng.randf()*.6)
			blocks.sway = .026
			blocks.box(leaf,Vector3(.69,.53,.68),hue)
			blocks.box(leaf+Vector3.UP*.271,Vector3(.51,.21,.53),hue.lightened(.127))
			filigree.sway = .048
			filigree.box(leaf+Vector3(.26,.209,.23),Vector3(.343,.27,.29),hue.lightened(.249))
			if bloom and j%2:
				blocks.box(leaf+Vector3(-.22,-.038,.32),Vector3(.193,.227,.179),Color("ffe2dc"))
		blocks.sway = 0.
		filigree.sway = 0.
	blocks.frame = prev
	filigree.frame = Transform3D.IDENTITY
