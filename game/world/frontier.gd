extends "res://world/atelier.gd"
## The outer islands use exposed half-metre faces, with separate
## batches for close-up ornament and the non-shadowing distant landscape.
var filigree := Voxels.new()
var backdrop := Voxels.new()
var _inlay: MultiMeshInstance3D
var _weather: MultiMeshInstance3D

func finish() -> void:
	_airborne()
	super.finish()
	_inlay = filigree.attach(root,"Fine inlay",material,false)
	if layout.biome()!=Layout.LOTUS:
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
		match layout.biome():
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
				# Drift mode 8 can lift a spark nearly two metres above the
				# fault. Keep that arc beneath the spans near the crossings.
				if layout.road_distance_squared(Vector2(p.x,p.z))<5.06: p.y -= 1.741
				specks.box(p,Vector3(.093,.079,.056),Color("ffb827"))
			Layout.AIRMAIL:
				specks.sway = 4.
				p.y -= 3.36
				specks.box(p,Vector3(.341,.052,.061),Color("f0fcff"))
			Layout.LOTUS:
				specks.sway = 1. if i%3 else 8.
				p = Vector3(10.85,2.22,-6.92)+Vector3(2.416*cos(t),rng.randf(),2.13*sin(t))
				specks.box(p,Vector3(.143,.119,.073),Color("ffbcdf"))
	if layout.biome() == Layout.CANYON:
		specks.sway = 9.
		for x: float in [-8.768,-5.242,-1.72,1.72,5.242,8.768]:
			var lip := Vector3(x*1.074,-2.657+.0031*x*x,11.512-.018*x*x)
			for j in 28:
				var p := lip+Vector3(rng.randf_range(-.533,.533),rng.randf(),rng.randf_range(-.342,.513))
				specks.gradient = rng.randf()
				specks.box(p,Vector3(.036,.087,.041),Color("ffb331"))
	_weather = specks.attach(root,"Seasonal drift",mat,false)
	_weather.extra_cull_margin = 5.6 if layout.biome() == Layout.CANYON else 3.5

func _portal(base: Vector3,yaw: float) -> void:
	super._portal(base,yaw)
	# Keep the red entry slit common across the atlas. The upper lintel is
	# finished with local materials and the crest of its district.
	var motif := layout.biome() - Layout.APIARY
	var trim := [Color("f1b025"),Color("c06c3d"),Color("ef4435"),Color("3561af")][motif] as Color
	var tile := [Color("72ad39"),WOOD,Color("e8d5ac"),Color("dfedff")][motif] as Color
	blocks.frame = framing(base,yaw-.26)
	for s: float in [-1.,1.]:
		blocks.put(1.026*s,.156,.043,.513,.157,1.203,trim)
		blocks.put(1.027*s,.312,.572,.241,.121,.091,tile)
		blocks.put(1.069*s,1.329,.032,.326,.121,1.119,trim)
		# A low copper strap replaces the crest on the western-facing
		# mine portal. The last rear tower sits directly behind this gate.
		if layout.biome() == Layout.CANYON: continue
		for j in 4:
			var x := .109+.224*j
			var h := 2.223-.124*j
			blocks.put(s*x,h,0,.251,.173,1.205,trim)
			blocks.put(s*x,h+.089,0,.219,.047,1.247,tile)
			blocks.put(s*x,h-.018,.62,.076,.077,.055,GOLD)
		blocks.put(.79*s,2.166,-.231,.088,.501,.111,BRASS)
		blocks.put(.79*s,2.396,-.23,.158,.158,.153,trim,Basis(Vector3.BACK,.785))
	if layout.biome() != Layout.CANYON:
		blocks.put(0,2.252,0,.294,.244,1.326,BRASS)
		blocks.put(0,2.317,.693,.192,.193,.087,GOLD,Basis(Vector3.BACK,.785))
	blocks.frame = Transform3D.IDENTITY

func terraces(ground: Material, grass: Color, light: Color, stone: Color, shade: Color, depth: float) -> void:
	if layout.biome() == Layout.LOTUS:
		grass = Color("307455")
		light = Color("82b95d")
		stone = Color("353654")
		shade = Color("171d43")
		depth = 1.861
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
				var down := Vector3.DOWN*(.91 if other == Layout.BED and layout.biome() == Layout.APIARY else depth)
				var rock := stone.lerp(shade,rng.randf()*.68)
				land.quad(edge-along,edge+along,edge+along+down,edge-along+down,rock,.36)
			if rim != Vector3.ZERO:
				_border(p,rim.normalized(),turf,d2)
				contact = maxf(contact,.126)
			land.top(p,.5,.5,turf.darkened(contact),.022)
	land.attach(root,"Cut terrace",ground)

func _border(p: Vector3,n: Vector3,tint: Color,road2: float) -> void:
	var forge := layout.biome() == Layout.CANYON
	var lotus := layout.biome() == Layout.LOTUS
	var outer := not Geometry2D.is_point_in_polygon(Vector2(p.x+n.x*.632,p.z+n.z*.632),layout.contour)
	var gap := lotus and p.z>7.12 and absf(p.x)<3.28
	var lip := p+n*rng.randf_range(.006,.114 if outer and not gap else .061)
	var rock := Color("343552") if lotus else Color("443847")
	var strata := Color("6d7992") if lotus else Color("827380")
	var basalt := rock.lerp(strata,rng.randf()*.83)
	var shelf := -.847-.331*cos(p.x*1.343+p.z*.973)-rng.randf()*.409
	var ridge := .5+.288*cos(p.x*.961)+.17*sin(p.z*1.47+p.x*.31)
	var h := maxf(2.14,2.466+ridge*2.446+.631*cos(p.x*4.319+p.z*2.03)+rng.randf_range(-.29,.38))
	var inset := rng.randf_range(-.064,.209) if outer and not gap else -.029
	blocks.box(lip+Vector3.UP*shelf*.501,Vector3(.518,-shelf-.067,.521),basalt)
	blocks.box(lip+n*inset+Vector3.UP*(shelf-h)*.5,Vector3(.506,shelf+h+.17,.511),rock.lerp(basalt,.36))
	if outer:
		blocks.box(lip+n*(inset-.043)+Vector3.DOWN*(h+.289),Vector3(.328,.867,.337),rock.darkened(.226))
		if not gap:
			filigree.box(lip+n*.264+Vector3.UP*(shelf+.247),Vector3(.217,.718,.214),basalt.lightened(.127))
		if ridge>.75 and not gap:
			filigree.box(lip+n*.318+Vector3.DOWN*(h*.453),Vector3(.318,.839,.314),basalt.darkened(.231))
	var step := rng.randf_range(.014,.164) if road2>1.873 else -.012
	if forge:
		var cap := Color("c06635") if rng.randf()<.238 else basalt
		blocks.box(lip+Vector3.UP*(step-.143),Vector3(.522,.284,.524),cap)
		if outer and rng.randf()<.134:
			filigree.box(lip+Vector3.UP*step,Vector3(.156,.091,.161),Color("e9934a"))
		return
	blocks.box(lip+Vector3.UP*(step-.163),Vector3(.543,.313,.537),tint.darkened(.111))
	if road2<1.944 or gap: return
	var seed := lip+Vector3.UP*step
	if ridge>.349 and rng.randf()<.571:
		_posy(seed,tint)
	if outer and rng.randf()<.47:
		var pos := lip+n*.237
		var leaves := int(rng.randf_range(2.,5.+ridge*5.))
		for j in leaves:
			var sprig := pos+n*.061*sin(j*2.081)+Vector3.DOWN*j*.147
			var w := .256-.118*j/leaves
			filigree.sway = .0062*j
			filigree.box(sprig,Vector3(w,.221,w),tint.lerp(Color("c1ce55"),rng.randf()*.69))
		filigree.sway = 0.

func _posy(seed: Vector3,tint: Color) -> void:
	var ivory := Color("fff1e6") if rng.randf()<.76 else Color("ffbef6")
	for j in 4:
		var axis := Basis(Vector3.UP,j*2.399)
		var flower := seed+axis*Vector3(0,.127+.032*sin(j*3.026),.171)
		var c := tint.lerp(Color("b3d754"),rng.randf())
		blocks.box(flower+Vector3.DOWN*.093,Vector3(.149,.182,.239),c,axis)
		filigree.sway = .027
		filigree.box(flower,Vector3(.204,.077,.093),ivory,axis)
		filigree.box(flower,Vector3(.093,.072,.197),ivory,axis)
		filigree.box(flower+Vector3.UP*.036,Vector3.ONE*.083,Color("ffbe27"))
	filigree.sway = 0.

# A shallow rim for the courier's deck. The gilded rail starts at y = -.30.
func _meadow_lip(p: Vector3,n: Vector3,tint: Color,road2: float) -> void:
	var crest := .5+.211*cos(p.x*5.412+p.z*.614)+.278*sin(p.z*3.191)
	var step := .082*crest if road2>1.621 else -.009
	var lip := p+n*(.029+.021*crest)
	blocks.box(lip+Vector3.UP*(step-.318)*.5,Vector3(.516,step+.318,.511),tint.darkened(.161))
	blocks.box(lip+Vector3.UP*(step-.058),Vector3(.518,.117,.524),tint)
	if road2<2.127 or crest<.596: return
	var seed := lip+Vector3.UP*step
	for j in 4:
		var axis := Basis(Vector3.UP,j*2.399+p.x)
		var q := seed+axis*Vector3(0,.051-.014*j,.158)
		var c := Color("8b9075").lerp(Color("ddd6ba"),.16+.197*j)
		blocks.box(q,Vector3(.193,.161,.171)*(1.-.147*j),c,axis)
		filigree.sway = .018
		filigree.box(q-axis*Vector3(.063,-.038,.03),Vector3(.059,.156,.076),tint.lightened(.243),axis)
		if j%2: filigree.box(q+Vector3.UP*.123,Vector3(.116,.054,.114),Color("fff7f3"))
	filigree.sway = 0.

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
		if j==1 and layout.biome()==Layout.AIRMAIL: continue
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
