extends "res://world/frontier.gd"
## The moon garden is an inset porcelain tray. Everything in the dark
## channels sits below the picking plane except lotus blooms and the bell.
const POOL := preload("res://world/lotus_pool.gdshader")
const WATER := -1.166
const Streams := preload("res://world/streams.gd")
const PORCELAIN := Color("e5eeff")
const COBALT := Color("2349a1")
const INK := Color("132450")
const GLAZE := Color("729ccb")
const LAPIS := Color("26598e")
const TEA := Color("188080")
const JADE := Color("3bb783")
const SCARLET := Color("a53731")
const TANGERINE := Color("ff732d")
const CARMINE := Color("b63a72")
const PETAL := Color("fe8bb5")
const BLUSH := Color("ffd8e4")
const LIT := Color("ffda67")
var petals: Array[Node3D] = []
var glow: Node3D

func _draw(ground: Material) -> void:
	terraces(ground,Color("34617b"),Color("3ea69d"),LAPIS,INK,1.34)
	_pond()
	_moon_gate()
	_pavilion()
	_bell()
	grove(Vector3(10.83,0,-6.91),1.183,[CARMINE,PETAL,BLUSH],true)
	grove(Vector3(-13.12,0,-6.18),.873,[COBALT,LAPIS,TEA])
	for i in range(5,10):
		var spot := layout.props[i]
		_garden_lamp(Vector3(spot.x,0,spot.y),i)
	_islets()
	_drift()
	_falling_petals()

func _border(p: Vector3,n: Vector3,_tint: Color,road2: float) -> void:
	var q := p+n*.079
	var stone := GLAZE.lerp(PORCELAIN,rng.randf()*.76)
	blocks.box(q+Vector3.DOWN*.19,Vector3(.506,.346,.499),INK)
	blocks.box(q+Vector3.DOWN*.084,Vector3(.531,.069,.524),COBALT)
	blocks.box(q-Vector3.UP*.029,Vector3(.517,.069,.511),stone)
	# Fluted sections at the corners of each raised ceramic bank.
	if absf(n.x*n.z)>.12 or posmod(roundi(2.*(p.x+p.z)),4)==1:
		var foot := q+n*.056
		blocks.box(foot+Vector3.DOWN*.68,Vector3(.453,.762,.462),GLAZE)
		blocks.box(foot+Vector3.DOWN*.414,Vector3(.505,.127,.508),stone)
		blocks.box(foot+Vector3.DOWN*1.088,Vector3(.547,.296,.535),COBALT)
		blocks.box(foot+Vector3.DOWN*.938,Vector3(.521,.047,.521),GOLD)
	if road2<1.72: return
	if rng.randf()<.156:
		blocks.box(q+Vector3.UP*.144,Vector3(.143,.268,.142),PORCELAIN)
		blocks.box(q+Vector3.UP*.294,Vector3(.166,.087,.167),GOLD)
		blocks.box(q+Vector3.UP*.379,Vector3.ONE*.106,LIT,Basis(Vector3.BACK,.788))
	elif rng.randf()<.39:
		for k in 5:
			var at := q+Vector3(.077*cos(k*2.39),.09,.156*sin(k*2.39))
			filigree.box(at,Vector3(.146,.183,.118),JADE.lerp(TEA,rng.randf()))
			if k%2: filigree.box(at+Vector3.UP*.113,Vector3(.077,.079,.081),PETAL)

func _pond() -> void:
	var water := Faces.new()
	water.top(Vector3(0,WATER,0),126,126,Color.WHITE)
	var mat := ShaderMaterial.new()
	mat.shader = POOL
	_flows.append(mat)
	var surface := water.attach(root,"Glaze lake",mat)
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flows.append(Streams.school(root,WATER))
	for j in 206:
		var p := Vector2(rng.randf_range(-20.,20.),rng.randf_range(-14.,14.))
		if layout.surface(p)==0. or layout.road_distance_squared(p)<2.05: continue
		if p.distance_squared_to(Vector2(5.78,-14.16))<7.: continue
		var r := rng.randf_range(.178,.479)
		_pad(Vector3(p.x,WATER+.043,p.y),r,j%6==0)
	for xy: Vector2 in [Vector2(-4.68,-1.17),Vector2(-4.8,2.47),Vector2(5.12,-2.61),
		Vector2(5.94,2.68),Vector2(-5.274,7.56),Vector2(5.617,7.36),Vector2(9.51,9.72)]:
		_pad(Vector3(xy.x,WATER+.062,xy.y),.719,true)

func _pad(p: Vector3,r: float,bloom: bool) -> void:
	var saved := blocks.frame
	blocks.frame = framing(p,rng.randf()*TAU,r)
	var hue := TEA.lerp(JADE,rng.randf())
	for k in 7:
		var a := Basis(Vector3.UP,k*TAU/8.)
		blocks.box(a*Vector3(0,.01,.49),Vector3(.64,.086,.757),hue,a)
		blocks.box(a*Vector3(0,.04,.476),Vector3(.05,.048,.649),hue.lightened(.183),a)
	blocks.put(0,.024,0,.659,.129,.559,hue)
	if bloom:
		_lotus(false)
	blocks.frame = saved

func _lotus(articulated: bool) -> void:
	var prev := blocks
	var base := blocks.frame
	if articulated: blocks = Voxels.new()
	for ring in 2:
		for i in 7:
			var axis := Basis(Vector3.UP,(i+.5*ring)*TAU/7.)
			if articulated:
				blocks.frame = Transform3D(axis.scaled(Vector3.ONE*1.38),Vector3.ZERO)
				blocks.sway = ring
			else:
				blocks.frame = base*Transform3D(axis*Basis(Vector3.RIGHT,-.511-.46*ring),Vector3.UP*.081)
			var c := CARMINE if ring==0 else PETAL
			blocks.glow = .281+.167*ring
			blocks.put(0,.081,.276,.36,.154,.413,c)
			blocks.put(0,.12,.496,.37,.164,.213,PETAL)
			blocks.put(0,.19,.647,.236,.127,.172,BLUSH)
			blocks.put(0,.251,.734,.124,.118,.091,PORCELAIN)
			blocks.glow = 0.
	if articulated:
		var hinge := ShaderMaterial.new()
		hinge.shader = preload("res://world/lotus_petal.gdshader")
		hinge.set_shader_parameter("hinge",base.origin)
		_flows.append(hinge)
		var flower := blocks.attach(root,"Unfurling lotus",hinge)
		flower.position = base.origin
		flower.extra_cull_margin = 1.31
		petals.append(flower)
		blocks = prev
	blocks.frame = base
	blocks.glow = 1.43
	disk(Vector3.UP*.324,.196,.192,LIT,8)
	blocks.glow = 0.

func _moon_gate() -> void:
	var frame := framing(Vector3(-.44,1.369,-7.912),-.097)
	# A gilded ring in front of a blue-and-white stepped wall. Leave a
	# real opening through which the distant moon and the lake are visible.
	for j in 48:
		var turn := Basis(Vector3.BACK,j*TAU/48.)
		blocks.frame = frame*Transform3D(turn,Vector3.ZERO)
		blocks.put(0,1.675,0,.246,.422,.489,PORCELAIN)
		blocks.put(0,1.413,.072,.216,.114,.522,GOLD)
		blocks.put(0,1.494,.242,.214,.079,.076,COBALT)
		blocks.put(0,1.922,0,.286,.147,.621,COBALT)
		if j%3==0:
			blocks.put(0,1.964,0,.077,.133,.647,GLAZE)
			blocks.put(0,1.761,.262,.076,.133,.044,LAPIS,Basis(Vector3.BACK,.785))
	blocks.frame = frame
	blocks.put(0,-1.439,0,8.121,.213,1.488,INK)
	blocks.put(0,-1.325,0,8.192,.064,1.541,GOLD)
	blocks.put(0,-1.254,0,8.331,.093,1.671,GLAZE)
	for i in 3:
		blocks.put(0,-1.13-.088*i,.454+.196*i,2.286+.284*i,.111,.412,PORCELAIN)
	for s:float in [-1.,1.]:
		for k in 2:
			blocks.put((3.16+.718*k)*s,-1.937,0,.456,1.263,1.138,GLAZE)
			blocks.put((3.16+.718*k)*s,-2.406,0,.544,.308,1.316,COBALT)
		blocks.put(3.718*s,-.146,.157,.265,2.294,.522,COBALT)
		blocks.put(3.718*s,-.146,.427,.093,2.225,.068,GOLD)
		blocks.put(3.718*s,1.37,.057,.346,.141,.916,GOLD)
		lantern(Vector3(3.718*s,.521,.492),1.084)
		for j in 10:
			var x := 1.53+j*.257
			var h := 2.662+.387*cos(j*.58+.285)
			var width := minf(1.,j*.36)
			blocks.put(x*s,.5*h-1.37,-.086,.262,h,.361,PORCELAIN)
			blocks.put(x*s,h-1.37,-.086,.307,.217,.693,COBALT)
			blocks.put(x*s,h-1.29,-.086,.221,.077,.736,GLAZE)
			blocks.put(x*s,h-1.514,-.086,.281,.061,.421,GOLD)
			if width>.61:
				blocks.put(x*s,-1.28,-.086,.266,.227,.431,LAPIS)
				blocks.put(x*s,-.979,-.086,.266,.082,.44,GLAZE)
		for k in 3:
			var mid := Vector3(s*(2.079+.721*k),.232+.409*cos(2.641*k),.134)
			blocks.box(mid,Vector3.ONE*.116,GLAZE)
			for i in 5:
				var a := Basis(Vector3.BACK,i*TAU/5.)
				blocks.box(mid+a*Vector3.UP*.148,Vector3(.117,.132,.083),COBALT,a)
			blocks.beam(mid+Vector3.DOWN*.161,mid+Vector3(-.11,-.516,0),.047,.046,LAPIS)
	blocks.put(0,1.967,0,.392,.391,.719,GOLD)
	blocks.put(0,1.972,.371,.216,.216,.059,COBALT,Basis(Vector3.BACK,.785))
	blocks.put(0,-1.21,0,3.971,.251,.991,GLAZE)
	blocks.frame = Transform3D.IDENTITY
	for s: float in [-1.,1.]:
		_planter(frame*Vector3(2.576*s,-1.178,.696),.815,true)

func _pavilion() -> void:
	var frame := framing(Vector3(-10.58,0,-6.67),.349)
	blocks.frame = frame
	blocks.put(0,.189,0,3.529,.421,3.037,INK)
	blocks.put(0,.411,0,3.61,.139,3.148,PORCELAIN)
	for x:float in [-1.,1.]:
		for z:float in [-1.,1.]:
			blocks.put(x*1.271,1.639,z*1.161,.189,2.491,.201,SCARLET)
			blocks.put(x*1.271,.613,z*1.161,.281,.233,.284,GOLD)
			blocks.put(x*1.271,2.618,z*1.161,.479,.238,.396,LIT)
	blocks.glow = 1.451
	blocks.put(0,1.598,0,2.271,2.06,2.201,TANGERINE)
	blocks.glow = 0.
	for i in 4:
		blocks.frame = frame*Transform3D(Basis(Vector3.UP,i*PI*.5),Vector3.ZERO)
		for j in range(-5,6):
			blocks.put(.207*j,1.637,1.158,.057,2.138,.109,INK)
		for h: float in [.781,1.227,1.997,2.501]:
			blocks.put(0,h,1.171,2.523,.091,.094,INK)
		for j in range(-9,10):
			for k in 7:
				var r := 1.971-k*.251
				var x := j*r*.111
				var y := 2.844+.169*k+.29*pow(absf(x)*.54,3.)
				blocks.put(x,y,r,r*.129,.149,.439,COBALT if j%2 else LAPIS,Basis(Vector3.RIGHT,.463))
				if k==0: blocks.put(x,y-.122,r+.117,.198,.109,.129,GOLD)
		blocks.put(1.83,3.39,1.817,.161,.313,.182,GOLD)
		lantern(Vector3(1.732,2.461,1.738),.946)
	disk(Vector3.UP*4.022,.577,.187,INK)
	disk(Vector3.UP*4.149,.313,.177,GOLD)
	blocks.put(0,4.377,0,.213,.491,.225,LIT)
	blocks.frame = Transform3D.IDENTITY
	accent(frame*Vector3(0,1.431,1.806),2.741,3.98,Color("ff893c"),1)

func _bell() -> void:
	var p := Vector3(4.613,0,.137)
	disk(p+Vector3.DOWN*.681,.634,1.191,GLAZE)
	disk(p+Vector3.DOWN*1.053,.779,.313,COBALT)
	disk(p+Vector3.DOWN*.278,.817,.218,PORCELAIN)
	disk(p,.977,.416,INK)
	disk(p+Vector3.UP*.249,.89,.126,GOLD)
	disk(p+Vector3.UP*.409,.777,.224,PORCELAIN)
	blocks.frame = Transform3D(Basis.IDENTITY,p+Vector3.UP*.467)
	_lotus(true)
	bell(Vector3.UP*1.627,1.46)
	blocks.frame = Transform3D.IDENTITY
	var flare := Voxels.new()
	flare.glow = 2.71
	flare.box(Vector3.ZERO,Vector3(.211,.33,.211),LIT,Basis(Vector3.BACK,.61))
	glow = flare.attach(root,"Bell light",material,false)
	accent(p+Vector3.UP*1.13,2.641,3.7,Color("ff7c82"),1)

func _garden_lamp(p: Vector3,i: int) -> void:
	blocks.frame = framing(p,-.17,.901+.05*cos(i*2.78))
	disk(Vector3.UP*.074,.739,.137,LAPIS,8)
	disk(Vector3.UP*.161,.687,.081,PORCELAIN,8)
	disk(Vector3.UP*.221,.541,.049,TEA,8)
	blocks.put(0,.457,0,.298,.621,.298,PORCELAIN)
	blocks.put(0,.611,0,.396,.082,.396,GOLD)
	blocks.put(0,.713,0,.672,.139,.661,COBALT)
	lantern(Vector3.UP*.811,1.411)
	for j in 9:
		var a := Basis(Vector3.UP,j*TAU/9.)
		var v := a*Vector3(0,.284,.458)
		blocks.box(v,Vector3(.264,.193,.253),JADE.lerp(TEA,rng.randf()),a)
		if (j+i)%2: blocks.box(v+Vector3.UP*.133,Vector3(.176,.119,.143),PETAL,a)
	blocks.frame = Transform3D.IDENTITY

func _islets() -> void:
	# The near lotus urns sit on their own stepping stones, separated
	# from the build surface by a band of water on every side.
	for m: Vector4 in [Vector4(-13.92,7.922,1.391,.681),Vector4(-12.321,8.768,.724,.092),
		Vector4(-5.39,9.891,.927,.26),Vector4(4.761,9.89,.89,.156),Vector4(11.794,10.136,1.319,.359),
		Vector4(13.388,9.631,.692,.196),Vector4(14.82,8.107,1.347,.792),
		Vector4(15.94,-4.62,1.102,.982),Vector4(-6.147,-10.223,.99,.831)]:
		var p := Vector3(m.x,WATER,m.y)
		disk(p+Vector3.UP*(m.w*.5),.941*m.z,m.w+.073,INK,8)
		disk(p+Vector3.UP*(m.w-.044),.846*m.z,.168,COBALT,8)
		disk(p+Vector3.UP*(m.w+.038),.907*m.z,.047,GOLD,8)
		disk(p+Vector3.UP*(m.w+.128),.814*m.z,.181,GLAZE,8)
		_planter(p+Vector3.UP*(m.w+.236),m.z,m.z<1.1)

func _planter(p: Vector3,size: float,small: bool) -> void:
	blocks.frame = framing(p,rng.randf()*TAU,size)
	disk(Vector3.UP*.069,.386,.137,COBALT,8)
	disk(Vector3.UP*.181,.493,.161,PORCELAIN,8)
	disk(Vector3.UP*.352,.578,.237,GLAZE,8)
	disk(Vector3.UP*.487,.62,.061,GOLD,8)
	disk(Vector3.UP*.541,.657,.081,COBALT,8)
	disk(Vector3.UP*.571,.587,.067,TEA,8)
	for j in 8:
		var a := Basis(Vector3.UP,j*PI*.25)
		blocks.box(a*Vector3(0,.342,.586),Vector3(.126,.126,.031),PORCELAIN,a*Basis(Vector3.BACK,.785))
		var h := rng.randf_range(.279,.721)*(.611 if small else 1.)
		var leaf := a*Vector3(0,.581+h*.36,.421)
		blocks.sway = .021
		blocks.box(leaf,Vector3(.194,h,.175),JADE.lerp(TEA,rng.randf()),a*Basis(Vector3.RIGHT,.869))
		blocks.sway = 0.
		if j%2: blocks.box(leaf+Vector3.UP*.073,Vector3(.129,.161,.132),PETAL,a)
	blocks.frame *= framing(Vector3.UP*.668,0,.657 if small else .839)
	_lotus(false)
	blocks.frame = Transform3D.IDENTITY

func _drift() -> void:
	var old := blocks
	blocks = Voxels.new()
	for i in 16:
		if i==10: continue
		# Store a phase per entire lantern, including the wick and ribs.
		# They drift together in one batch, leaving the reflection clear.
		blocks.sway = -1.-i
		blocks.frame = framing(Vector3(-17.14+2.28*i,1.01,-10.29-.41*cos(i)),.49*i,.79+.18*cos(4.23*i))
		disk(Vector3.UP*.176,.211,.168,TANGERINE,8)
		blocks.glow = 2.03
		disk(Vector3.UP*.478,.312,.577,LIT,8)
		blocks.glow = .937
		disk(Vector3.UP*.821,.247,.173,TANGERINE,8)
		blocks.glow = 0.
		for j in 6:
			var a := TAU*j/6.
			blocks.put(.311*sin(a),.479,.311*cos(a),.024,.547,.027,CARMINE)
		blocks.put(0,-.039,0,.064,.259,.064,GOLD)
	var wishes := blocks.attach(root,"Wish lights",material,false)
	wishes.extra_cull_margin = 2.
	blocks = old

func _falling_petals() -> void:
	for j in 487:
		var a := rng.randf_range(0.,TAU)
		var centre := Vector2(10.84,-6.87) if j%4 else Vector2(-9.63,-5.13)
		var p := centre+Vector2.from_angle(a)*rng.randf_range(.84,6.44)
		var y := .011 if layout.surface(p)==0. else WATER+.029
		var tint := PETAL.lerp(BLUSH,rng.randf())
		filigree.box(Vector3(p.x,y,p.y),Vector3(.124,.027,.064),tint,Basis(Vector3.UP,a))
	# Pair the little lanterns with shallow pools of warm reflected light.
	for i in range(5,10):
		var p := layout.props[i]
		accent(Vector3(p.x,.711,p.y),.984,1.67,LAMP,2)

func animate(t: float) -> void:
	super.animate(t)
	for flower in petals: flower.rotation.y = .2*t
	glow.position = Vector3(4.612,1.863+.105*sin(t*2.762),.137)
	glow.rotation.y = 1.471*t
