extends "res://world/lotus_cliffs.gd"
## An elevated jade court with two channels and suspended porcelain aqueducts.
const POOL := preload("res://world/lotus_pool.gdshader")
const WATER := -5.91
const LIGHT_GOLD := Color("ffe8a0")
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
	terraces(ground,Color("386d54"),Color("8cb960"),Color("505569"),INK,3.15)
	_pond()
	_moon_gate()
	_flows.append(preload("res://world/moon_dragon.gd").new().build(root))
	_pavilion()
	_bell()
	grove(Vector3(11.71,0,-6.18),.631,[CARMINE,PETAL,BLUSH],true)
	grove(Vector3(-13.12,0,-6.18),.873,[CARMINE,PETAL,BLUSH])
	for i in range(5,10):
		var spot := layout.props[i]
		_garden_lamp(Vector3(spot.x,0,spot.y),i)
	grove(Vector3(-9.01,0,-8.89),.73,[CARMINE,PETAL,BLUSH],true)
	_drift()
	_falling_petals()

func _pond() -> void:
	# Only the channels hold water. The cascades fall through the clouds.
	var water := Faces.new()

	for z in range(-19,16):
		for x in range(-15,15):
			var p := Layout.centre(x,z)
			if layout.is_river(p):
				water.top(Vector3(p.x,-.44,p.y),.51,.51,Color.WHITE)
				if layout.road_distance_squared(p)<1.54: continue
				for side:float in [-1.,1.]:
					if layout.is_river(p+Vector2(.5*side,0)): continue
					var ledge := Vector3(p.x+.202*side,-.233,p.y)
					blocks.box(ledge,Vector3(.179,.401,.499),GLAZE)
					blocks.box(ledge+Vector3.UP*.197,Vector3(.216,.083,.413),Color("98ad59"))
					blocks.detail().box(ledge-Vector3(.131*side,.156,.0),Vector3(.172,.077,.296),Color("adfafa"))
	var mat := ShaderMaterial.new()
	mat.shader = POOL
	_flows.append(mat)
	var surface := water.attach(root,"Glaze lake",mat)
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var falls := Voxels.new()
	var drops := Voxels.new()
	for p: Vector4 in [Vector4(-5.72,-.451,7.919,1.477),Vector4(5.049,-.451,7.90,1.563),
		Vector4(-1.414,-1.662,10.074,1.106),Vector4(1.414,-1.662,10.074,1.106),
		Vector4(12.525,-.47,8.15,.81)]:
		Streams.waterfall(falls,drops,Vector3(p.x,p.y,p.z),p.w,WATER+.32,true)
	for p: Vector4 in [Vector4(-7.11,4.27,-9.04,.417),Vector4(6.46,1.78,-8.97,.54)]:
		Streams.waterfall(falls,drops,Vector3(p.x,p.y,p.z),p.w,-.22,false)
	for part in [falls,drops]:
		var flow := ShaderMaterial.new()
		flow.shader=Streams.Falls if part==falls else Streams.Mist
		_flows.append(flow)
		var curtain: MultiMeshInstance3D = part.attach(root,"Moon falls" if part==falls else "Silver spray",flow,false)
		curtain.extra_cull_margin=1.77
	_aqueduct()
	for j in 18:
		var stream := layout.tributary if j%2 else layout.watercourse
		var q := stream[mini(7,1+j/2)]
		_pad(Vector3(q.x+.233*cos(j*.607),-.403,q.y+.237*sin(j*4.218)),.35+.064*cos(j*2.4),j%3==0)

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
				blocks.frame = Transform3D(axis.scaled(Vector3.ONE*2.31),Vector3.ZERO)
				blocks.sway = ring
			else:
				blocks.frame = base*Transform3D(axis*Basis(Vector3.RIGHT,-.511-.46*ring),Vector3.UP*.081)
			var c := CARMINE if ring==0 else PETAL
			blocks.glow = .281+.167*ring
			blocks.put(0,.081,.276,.36,.154,.413,c)
			blocks.put(0,.12,.496,.37,.164,.213,PETAL)
			blocks.put(0,.19,.647,.236,.127,.172,BLUSH)
			blocks.put(0,.251,.734,.164,.118,.111,PORCELAIN)
			if articulated:
				blocks.put(0,.316,.798,.086,.099,.106,BLUSH)
				blocks.put(0,.03,.497,.286,.048,.243,CARMINE)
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
	var frame := Transform3D(Basis(Vector3.RIGHT,-.41),Vector3(.23,2.54,-8.83))
	for j in 80:
		var turn := Basis(Vector3.BACK,j*TAU/80.)
		blocks.frame = frame*Transform3D(turn,Vector3.ZERO)
		var jade := Color("488c99").lerp(Color("b9ebda"),.51+.19*cos(j*.71))
		blocks.glow=.22
		blocks.put(0,3.439,0,.303,.756,.489,jade)
		blocks.glow=.16
		blocks.put(0,3.791,.041,.312,.091,.519,PORCELAIN)
		blocks.put(0,3.068,.041,.252,.09,.531,LIGHT_GOLD)
		if j%10==0:
			blocks.put(0,3.441,0,.211,.86,.58,GOLD)
			blocks.put(0,3.441,.326,.318,.315,.124,LIGHT_GOLD,Basis(Vector3.BACK,PI*.25))
			blocks.put(0,3.441,.403,.143,.145,.084,COBALT,Basis(Vector3.BACK,PI*.25))
			for side:float in [-1.,1.]:
				blocks.beam(Vector3(side*.073,3.69,.311),Vector3(side*.439,3.51,.311),.095,.072,GOLD)
		else:
			var a := .88*sin(j*.79)
			blocks.detail().put(0,3.436+.141*cos(j*.79),.253,.385,.062,.054,Color("a2d5c8"),Basis(Vector3.BACK,a*.39))
			if j%4==0:
				blocks.detail().put(.06,3.431,.253,.053,.317,.049,Color("d0efda"),Basis(Vector3.BACK,.312))
	blocks.glow=0.
	# A deep-blue glimpse through the gateway separates the moon from the coils.
	blocks.frame=frame
	# Raised gilt cloud scrolls overlap the rim, leaving the opening clear.
	for side:float in [-1.,1.]:
		var q := Vector3(side*3.07,-1.06-.21*side,.431)
		blocks.box(q,Vector3(1.76,.158,.183),GOLD)
		blocks.box(q+Vector3.UP*.063,Vector3(1.63,.141,.225),PORCELAIN)
		for lobe in 3:
			var hub := q+Vector3(side*(lobe-1)*.437,.169+.18*(lobe%2),.043)
			var r := .223+.113*(lobe%2)
			for j in 14:
				var a := j*.548-.88
				var off := Vector3(side*cos(a),sin(a),0)
				var basis := Basis(Vector3.BACK,side*a)
				blocks.box(hub+off*r,Vector3(.154,r*.61,.163),GOLD,basis)
				blocks.box(hub+off*(r-.078)+Vector3.BACK*.098,Vector3(.193,r*.611,.128),LIGHT_GOLD,basis)
				r *= .934
	for row in range(-30,31):
		var span := sqrt(967.-row*row)
		var haze := Color("0a164b").lerp(Color("768bdf"),smoothstep(-17.,21.,-row))
		blocks.glow=.392
		blocks.put(0,row*.105,-1.073,span*.211,.109,.136,haze)
		if row%3==0:
			blocks.glow=1.61
			blocks.put(.081*span*sin(row*6.79),row*.105,-.982,.048,.046,.049,LIGHT_GOLD)
	# The two ridgelines and little waterfalls stay inside the inclined frame.
	for layer in 2:
		for j in range(-22,23):
			var x := .107*j
			var y := -.39+.29*layer-.18*absf(x)-.73*exp(-x*x*1.84)
			var top := y+.97*exp(-8.*pow(absf(x)-1.56-.36*layer,2.))+.197*sin(j*1.83+2.*layer)
			var fog := Color("6475b9") if layer else Color("253573")
			blocks.glow=.11
			blocks.put(x,top-.62,-.433-.19*layer,.113,1.24,.153,fog.lightened(.107*absf(sin(j*4.31))))
			blocks.put(x,top,-.428-.19*layer,.119,.082,.154,Color("668da6") if layer else Color("76b776"))
			if j in [-15,12,17]:
				blocks.glow=.511
				blocks.put(x,top-.62,-.315-.19*layer,.049,1.25,.054,Color("81edff"))
	for i in 61:
		var x := sin(31.651*i)*1.984
		var y := -.974+.19*sin(i*.647)+.152*absf(x)-.013*i
		blocks.glow=.58
		blocks.detail().put(x,y,-.281+.003*i,.317+.21*cos(i*.43),.137,.174,Color("b7d6ff"))
	for row in range(-11,12):
		var span := sqrt(131.-row*row)
		blocks.glow=.917
		blocks.put(0,.618+row*.092,-.87,span*.182,.094,.123,Color("ffe9bc"))
		for col in range(-floori(span)+1,floori(span)):
			var shadow := sin(row*.49+col*.221)+cos(col*.367-row*.15)+.51*sin(row*9.77+col*3.52)+.38*sin(row*col*1.722)
			if shadow<.43: continue
			blocks.glow=.36+.148*cos(col*1.137+row*2.87)
			blocks.detail().put(col*.089,.618+row*.092,-.786,.093,.095,.068,Color("ffce8a"))
	blocks.glow=0.
	blocks.frame=Transform3D.IDENTITY
	for p:Vector4 in [Vector4(-6.94,-10.55,5.61,1.08),Vector4(-8.47,-10.53,3.85,.91),
		Vector4(-3.02,-7.74,1.36,.63),Vector4(2.27,-7.81,1.18,.76),Vector4(6.57,-9.89,2.47,.87),
		Vector4(12.67,-7.51,1.34,1.11),Vector4(-1.62,-11.41,.71,.57),Vector4(2.34,-12.,1.11,.49)]:
		_peak(Vector3(p.x,0,p.y),p.z,p.w)
	_shrine(Vector3(-7.97,.34,-8.91),.551,.127)
	_shrine(Vector3(9.67,.19,-7.66),.727,-.396)
	accent(Vector3(.4,1.46,-7.8),1.8,4.6,Color("7be8ff"))

func _peak(p: Vector3, h: float, width: float) -> void:
	for i in 29:
		var a := i*2.4
		var r := sqrt(i/29.)*width
		var top := h*(1.-.57*r/width)*rng.randf_range(.75,1.05)
		var b := p+Vector3(sin(a)*r,0,cos(a)*r)
		var side := width*rng.randf_range(.27,.58)
		var face := Color("1b2043").lerp(Color("575671"),rng.randf()*.91)
		blocks.box(b+Vector3.UP*(top-1.63)*.5,Vector3(side,top+1.63,side),face)
		if i%3==0:
			blocks.detail().box(b+Vector3(0,top*.62,side*.507),Vector3(side*.25,top*.687,.052),face.lightened(.191))
		blocks.box(b+Vector3.UP*top,Vector3(side,.138,side),Color("81a54b"))
		if i%4==0:
			blocks.box(b+Vector3.UP*(top+.146),Vector3(.411,.23,.391),PETAL)

func _pavilion() -> void:
	var foot := Vector3(-10.72,0,-6.68)
	for storey in 3:
		var scale := 1.-storey*.194
		var frame := framing(foot,.283,scale)
		blocks.frame=frame
		blocks.put(0,.158,0,3.29,.376,3.28,INK)
		blocks.put(0,.351,0,3.37,.127,3.37,PORCELAIN)
		blocks.glow=1.67
		blocks.put(0,1.105,0,2.32,1.492,2.32,Color("ffa92a"))
		blocks.glow=0.
		for i in 4:
			blocks.frame = frame*Transform3D(Basis(Vector3.UP,i*PI*.5),Vector3.ZERO)
			for j in range(-5,6):
				blocks.put(.222*j,1.096,1.177,.055,1.517,.106,BARK)
				if j%2: blocks.put(.258*j,.562,1.581,.077,.468,.077,SCARLET)
			for y: float in [.561,1.571,1.794]:
				blocks.put(0,y,1.184,2.668,.077,.149,SCARLET)
			blocks.put(0,.77,1.587,3.26,.091,.09,GOLD)
			blocks.put(1.261,1.084,1.262,.18,1.691,.18,SCARLET)
			# Lower roofs taper just to the gallery of the next storey.
			for j in range(-8,9):
				for k in (7 if storey==2 else 3):
					var r := 1.939-k*.258
					var x := j*r*.123
					var y := 1.941+.116*k+.559*pow(absf(x)*.497,4.)
					blocks.put(x,y,r,r*.14,.148,.387,COBALT if j%2 else Color("344883"),Basis(Vector3.RIGHT,.419))
					if k==0:
						blocks.put(x,y-.106,r+.147,.243,.082,.089,GOLD)
						blocks.put(x,y-.179,r+.156,.126,.085,.124,LIGHT_GOLD)
			blocks.beam(Vector3(1.55,2.131,1.55),Vector3(2.08,2.59,2.08),.126,.124,GOLD)
			blocks.put(2.08,2.672,2.08,.136,.267,.126,LIGHT_GOLD)
			blocks.beam(Vector3(2.08,2.6,2.08),Vector3(2.223,2.981,2.223),.09,.093,LIGHT_GOLD)
			lantern(Vector3(1.658,1.527,1.658),.812)
		foot.y+=2.179*scale
	blocks.frame=Transform3D.IDENTITY
	disk(foot+Vector3.UP*.324,.42,.19,GOLD)
	blocks.put(foot.x,foot.y+.673,foot.z,.141,.836,.141,LIGHT_GOLD)
	accent(Vector3(-10.72,1.43,-4.97),2.741,3.98,Color("ff893c"),1)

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
	for i in 12:
		blocks.glow=1.57
		blocks.put(.34*sin(i*.524),1.11,.34*cos(i*.524),.112,.601+.161*cos(i*4.37),.112,LIT)
	blocks.glow=0.
	bell(Vector3.UP*1.076,.769)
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
		if i in [6,7,8,9,10,11,12]: continue
		# Store a phase per entire lantern, including the wick and ribs.
		# They drift together in one batch, leaving the reflection clear.
		blocks.sway = -1.-i
		blocks.frame = framing(Vector3(-17.14+2.28*i,1.67+2.12*cos(i*4.55),-10.29-2.41*cos(i)),.49*i,.79+.18*cos(4.23*i))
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
		var y := .011 if layout.surface(p)==0. else -.419
		var tint := PETAL.lerp(BLUSH,rng.randf())
		filigree.box(Vector3(p.x,y,p.y),Vector3(.124,.027,.064),tint,Basis(Vector3.UP,a))
	# Pair the little lanterns with shallow pools of warm reflected light.
	for i in range(5,10):
		var p := layout.props[i]
		accent(Vector3(p.x,.711,p.y),.984,1.67,LAMP,2)

func animate(t: float) -> void:
	super.animate(t)
	for flower in petals: flower.rotation.y = .2*t
	glow.position = Vector3(4.612,1.388+.105*sin(t*2.762),.137)
	glow.rotation.y = 1.471*t
