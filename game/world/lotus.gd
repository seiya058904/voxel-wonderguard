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
var _flight:Array[Node3D]=[]
var _wings:Array[Node3D]=[]
var _chimes:Array[Node3D]=[]

func _draw(ground: Material) -> void:
	terraces(ground,Color("386d54"),Color("8cb960"),Color("505569"),INK,3.15)
	_pond()
	_moon_gate()
	_flows.append(preload("res://world/moon_dragon.gd").new().build(root))
	_pavilion()
	_porch()
	_bell()
	_plinth()
	_cranes()
	grove(Vector3(11.71,0,-6.18),.631,[CARMINE,PETAL,BLUSH],true)
	grove(Vector3(-13.12,0,-6.18),.873,[CARMINE,PETAL,BLUSH])
	for i in range(5,10):
		var spot := layout.props[i]
		_garden_lamp(Vector3(spot.x,0,spot.y),i)
	grove(Vector3(-9.01,0,-8.89),.73,[CARMINE,PETAL,BLUSH],true)
	_drift()
	_falling_petals()
	_terraces()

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

func _lotus(articulated:bool)->void:
	var base:=blocks.frame
	if articulated:
		_bloom(base.origin)
	else:
		for ring in 2:
			for i in 7:
				var axis:=Basis(Vector3.UP,(i+.5*ring)*TAU/7.)
				blocks.frame=base*Transform3D(axis*Basis(Vector3.RIGHT,-.511-.46*ring),Vector3.UP*.081)
				blocks.glow=.28+.163*ring
				blocks.put(.0,.081,.276,.36,.154,.413,CARMINE if ring==0 else PETAL)
				blocks.put(.0,.12,.496,.37,.164,.213,PETAL)
				blocks.put(.0,.19,.647,.236,.127,.172,BLUSH)
				blocks.put(.0,.251,.734,.164,.118,.111,PORCELAIN)
	blocks.frame=base
	blocks.glow=1.43
	disk(Vector3.UP*.324,.196,.192,LIT,8)
	blocks.glow=.0

# Each petal has a folded middle, thin illuminated edges and an underside.
# UV carries its radial direction and whorl into the hinge shader.
func _bloom(p:Vector3)->void:
	var clay:=Faces.new()
	for ring in 3:
		var n:=10-ring*2
		for j in n:
			var angle:=(float(j)+.39*ring)*TAU/n
			var axis:=Basis(Vector3.UP,angle)
			var uv:=Vector2(axis.z.x,axis.z.z)*(1.+ring)
			var length:=1.81-ring*.254+.036*cos(j*2.371)
			var previous:=PackedVector3Array()
			for i in 10:
				var t:=i/9.
				var w:=.033+(.482-.062*ring)*pow(maxf(.0,sin(PI*pow(t,1.13))),.731)
				var current:=PackedVector3Array()
				for k in 10:
					var side:=float(k-2)*.5 if k<5 else (7.-k)*.5
					var x:=w*side
					var y:=.114+.371*t*t+.18*side*side*w+.081*t+.021*cos(j*3.14)
					if k>=5:y-=.081*w+.026
					current.append(axis*Vector3(x,y,.073+t*length))
				for k in 10:
					var m:=(k+1)%10
					var tint:=Color("ec1b4f").lerp(Color("ff81b6"),smoothstep(.01,.614,t))
					if k>4:tint=Color("9d0c44").lerp(Color("f74587"),t)
					if k in [0,3,4,9]:tint=tint.lerp(Color("ffe9cd"),.67)
					tint=tint.lerp(Color("fff0d8"),smoothstep(.623,1.,t)*.717)
					tint=tint.lerp(Color("ffb049"),(1.-smoothstep(.06,.497,t))*.91)
					if i==0 or i==9:
						clay.triangle(axis*Vector3(0,_petal_midline(t,j),.073+t*length),current[k],current[m],tint.srgb_to_linear())
						for count in 3:clay.uv.append(uv)
					if i==0:continue
					clay.quad(previous[k],previous[m],current[m],current[k],tint.srgb_to_linear())
					for count in 4:clay.uv.append(uv)
				previous=current
	var hinge:=ShaderMaterial.new()
	hinge.shader=preload("res://world/lotus_petal.gdshader")
	_flows.append(hinge)
	var flower:=clay.attach(root,"Unfurling lotus",hinge)
	flower.position=p
	flower.extra_cull_margin=1.81
	petals.append(flower)
	for j in 23:
		var axis:=Basis(Vector3.UP,j*TAU/23.)
		var base:=axis*Vector3(.0,.164,.19)
		var end:=axis*Vector3(.0,.793+.184*cos(j*1.81),.41)
		blocks.beam(base,end,.051,.043,GOLD)
		blocks.glow=2.11
		blocks.box(end,Vector3(.107,.116,.117),LIT,axis*Basis(Vector3.BACK,.719))
	blocks.glow=.0

func _petal_midline(t:float,j:int)->float:
	return .107+.371*t*t+.081*t+.021*cos(j*3.14)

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
	_valley(frame)
	blocks.frame=frame
	for row in range(-11,12):
		var span := sqrt(131.-row*row)
		blocks.glow=.811
		blocks.put(0,.861+row*.092,-.87,span*.182,.094,.123,Color("ffe9bc"))
		for col in range(-floori(span)+1,floori(span)):
			var shadow := sin(row*.49+col*.221)+cos(col*.367-row*.15)+.51*sin(row*9.77+col*3.52)+.38*sin(row*col*1.722)
			if shadow<.43: continue
			blocks.glow=.277+.144*cos(col*1.137+row*2.87)
			blocks.detail().put(col*.089,.861+row*.092,-.786,.093,.095,.068,Color("ffce8a"))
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
		var scale := 1.-storey*.177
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
			_lattice(frame,i,storey)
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
	for i in 4:
		disk(foot+Vector3.UP*(.476+i*.163),.287-.054*i,.191,BRASS if i%2 else TRIM)
		disk(foot+Vector3.UP*(.516+i*.163),.317-.051*i,.051,LIGHT_GOLD)
	blocks.put(foot.x,foot.y+1.147,foot.z,.174,.331,.181,GOLD,Basis(Vector3.BACK,.37))
	blocks.put(foot.x,foot.y+1.418,foot.z,.126,.236,.136,LIGHT_GOLD,Basis(Vector3.BACK,-.36))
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
		var h:=.84+.147*cos(i*3.77)
		var tip:=Vector3(.317*sin(i*.524),h,.317*cos(i*.524))
		blocks.beam(Vector3.UP*.219,tip,.034,.038,GOLD)
		blocks.glow=.56
		blocks.box(tip,Vector3(.121,.123,.137),LIT,Basis(Vector3.BACK,.785))
		blocks.glow=.0
	blocks.glow=0.
	bell(Vector3.UP*1.128,.893)
	blocks.frame = Transform3D.IDENTITY
	var flare := Voxels.new()
	flare.glow = 2.71
	flare.box(Vector3.ZERO,Vector3(.211,.33,.211),LIT,Basis(Vector3.BACK,.61))
	glow = flare.attach(root,"Bell light",material,false)
	accent(p+Vector3.UP*1.13,1.833,3.194,Color("ff5263"),1)

func _garden_lamp(p: Vector3,i: int) -> void:
	blocks.frame = framing(p,-.17,.871+.039*cos(i*2.78))
	blocks.frame.basis=blocks.frame.basis.scaled_local(Vector3(1.,.804,1.))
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
	for flower in petals: flower.rotation.y = .083*t
	glow.position = Vector3(4.612,1.388+.105*sin(t*2.762),.137)
	glow.rotation.y = 1.471*t
	_procession(t)

func _valley(frame:Transform3D)->void:
	var air:=Voxels.new()
	air.frame=frame
	var last:=rng.state
	rng.seed=713679
	# Three receding ridges with freely standing peaks and a lit monastery
	# on the near ridge. Everything remains inside the deep moon opening.
	blocks.frame=frame
	for row in 3:
		for i in range(-22,23):
			var x:=i*.116
			var flank:=absf(x)
			var foot:=-sqrt(9.51-x*x)+.117
			var ridge:=exp(-5.117*pow(flank-1.641-.31*row,2.))
			var notch:=exp(-1.37*x*x)
			var h:=-.571+.267*row+.911*ridge-.837*notch
			h+=.179*sin(.941*i+1.7*row)+.171*cos(i*2.171)+.147*absf(sin(3.811*x))
			var z:=-.311*row+.034*cos(i*3.17)
			var stone:=Color("20335b").lerp(Color("7494dc"),.32*row+.117*rng.randf())
			blocks.put(x,(foot+h)*.5,z,.139,h-foot,.249,stone)
			blocks.put(x,h,z,.134,.057,.263,Color("8abf9e").lerp(Color("aac0ed"),row*.417))
			blocks.put(x,h-.041,z+.121,.111,.057,.039,Color("617c8b").lerp(GLAZE,rng.randf()))
			if i%3!=0:
				blocks.detail().put(x+.017,h-.561,z+.131,.034,.913,.046,stone.lightened(.193))
			if row<2 and i in [-19,-16,-12,11,14,19]:
				for d in 3:
					air.put(x+.027*(d-1),h-.773,z+.162,.036,1.547,.054,Color("4aaedf") if d==0 else Color("bdefff"))
	# A valley cloud bank curls between miniature spires at different depths.
	for j in 11:
		var s:=1. if j%2 else -1.
		var m:=Vector3(s*(.811+.377*(j%5)),-1.821+.977*sin(j*1.477)+.177*absf(j-5),.337+j*.011)
		var h:=clampf(m.y,-1.771,-.714+.327*absf(m.x))
		var front:=Color("5473ae") if j<4 else Color("c2ddf9")
		air.sway=2.+.734*j
		for i in range(-5,6):
			var x:=m.x+i*.104
			var y:=h+.071*cos(i*2.13+j)
			if x*x+y*y>7.23:continue
			var r:=.073+.136*sqrt(1.-.039*i*i)
			air.box(Vector3(x,y,m.z),Vector3(.184,r,.207),front)
			air.box(Vector3(x,y+.367*r,m.z+.076),Vector3(.167,.426*r,.12),front.lightened(.187))
	for j in 8:
		air.sway=4.86-.281*j
		var span:=3.796-.226*j
		for i in range(-5,6):
			air.put(i*span*.087,-1.491-.141*j+.101*sin(2.81*i+j),.169+.046*j,
					.411,.127+.091*cos(i*3.51),.147,Color("3b659e").lerp(Color("b1ccff"),.057*j))
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/moon_cloud.gdshader")
	_flows.append(mat)
	air.attach(root,"Mist in the moon gate",mat,false)
	# Architectural scale changes across the boundary. Distant roofs repeat
	# the blue-gold rhythm of the three-storey shrine next to the court.
	for side:float in [-1.,1.]:
		var p:=Vector3(-1.68,.603,.086) if side<0 else Vector3(1.677,.403,.036)
		blocks.frame=frame*framing(p,-side*.41,.213 if side<0. else .146)
		blocks.put(.0,-.836,.0,1.449,1.711,1.363,CLIFF)
		blocks.put(.0,.0,.0,1.577,.229,1.427,VINE)
		for level in 2:
			var y:=.427+.671*level
			var w:=1.379-.29*level
			blocks.glow=.814
			blocks.put(.0,y,.0,w,.611,w*.714,LIT)
			blocks.glow=.0
			for i in 5:blocks.put(w*(i-2)*.211,y,w*.37,.069,.673,.077,RED)
			for i in 4:
				blocks.put(.0,y+.347+i*.094,.0,w*(1.471-.214*i),.103,w*(1.177-.147*i),TILE if i else TRIM)
		blocks.put(.0,1.871,.0,.104,.713,.103,GOLD)
		blocks.frame=frame
		for i in 17:
			var axis:=Basis(Vector3.BACK,side*(.423+i*.063))
			var p2:=axis*Vector3(.0,3.736,.426)
			var r:=.151+.076*sin(i*.64)
			blocks.box(p2,Vector3(.293,r,.171),BRASS,axis)
			blocks.box(p2+axis*Vector3.UP*.073,Vector3(.279,.072,.213),LIGHT_GOLD,axis)
			if i%3==0:
				var tip:=p2+axis*Vector3(side*.191,.231,.017)
				blocks.beam(p2,tip,.197,.213,GOLD)
				blocks.beam(tip,tip+axis*Vector3(side*.273,.171,.031),.081,.103,LIGHT_GOLD)
		for n in 2:
			var rot:=Basis(Vector3.BACK,side*(.531+.853*n))
			var q:=rot*Vector3(.0,3.463,.423)
			var a:=q+rot*Vector3(.27,.0,.0)
			for j in 17:
				var r:=.271-.011*j
				var b:=q+rot*Vector3(cos(.421*j)*r,sin(.421*j)*r,.0)
				blocks.beam(a,b,.111,.139,GOLD)
				blocks.beam(a+Vector3.BACK*.077,b+Vector3.BACK*.077,.073,.079,LIGHT_GOLD)
				a=b
	rng.state=last

func _lattice(frame:Transform3D,face:int,floor_id:int)->void:
	var local:=blocks.frame
	for side:float in [-1.,1.]:
		var x:=side*.764
		blocks.put(x,1.121,1.251,.136,1.616,.119,SCARLET)
		blocks.put(x,.533,1.249,.196,.164,.151,GOLD)
		blocks.put(x,1.623,1.252,.214,.124,.217,GOLD)
		for j in 3:
			blocks.put(x,1.661+.108*j,1.271+j*.137,.244+j*.147,.114,.143,RED if j%2 else TRIM)
		blocks.put(1.341*side,1.081,1.341,.141,1.733,.148,RED)
		blocks.put(1.339*side,1.691,1.341,.269,.163,.243,GOLD)
		for j in 5:
			blocks.put(side*(.234+.269*j),.551,1.59,.051,.367,.076,RED)
		blocks.put(side*.986,.677,1.593,1.157,.059,.083,TRIM)
	for row:float in [.876,1.316]:
		blocks.put(.0,row,1.234,2.437,.053,.081,BARK)
		for i in range(-3,4):
			blocks.put(.323*i,row,1.269,.104,.104,.073,GOLD,Basis(Vector3.BACK,PI*.25))
	blocks.put(.0,1.614,1.472,1.187,.381,.174,BRASS)
	blocks.put(.0,1.611,1.581,1.083,.311,.101,LAPIS)
	for i in range(-1,2):blocks.put(i*.247,1.614,1.649,.112,.112,.069,TRIM,Basis(Vector3.BACK,PI*.25))
	blocks.beam(Vector3(1.647,1.481,1.647),Vector3(1.941,2.231,1.941),.106,.117,RED)
	blocks.put(.0,.294,1.69,3.417,.153,.093,LACE)
	for i in 11:blocks.put(i*.319-1.587,.297,1.76,.097,.096,.084,PORCELAIN,Basis(Vector3.BACK,.785))
	if floor_id<2:
		var chime:=Voxels.new()
		chime.put(.0,-.091,.0,.037,.211,.043,TRIM)
		chime.put(.0,-.261,.0,.143,.176,.147,BRASS)
		chime.put(.0,-.331,.0,.201,.067,.206,GOLD)
		chime.put(.0,-.419,.0,.076,.116,.071,LIGHT_GOLD)
		chime.put(.0,-.62,.0,.117,.297,.064,SCARLET)
		var handbell:=chime.attach(root,"Eaves bell",material,false)
		handbell.transform=frame*Transform3D(Basis(Vector3.UP,PI*.5*face),Vector3.ZERO)*framing(Vector3(2.063,2.409,2.063),.0)
		handbell.set_meta("rest",handbell.transform)
		_chimes.append(handbell)
	blocks.frame=local

func _porch()->void:
	var base:=framing(Vector3(-10.72,.0,-6.68),.283)
	blocks.frame=base
	for i in 5:
		var h:=.073*(5-i)
		blocks.put(.0,h*.5,1.68+i*.18,1.446,h,.266,PORCELAIN)
		blocks.put(.0,h,1.743+i*.18,1.417,.04,.126,GLAZE)
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(.781*s,.409,1.561),Vector3(.781*s,.104,2.53),.177,.186,CLAY)
		blocks.beam(Vector3(.781*s,.566,1.561),Vector3(.781*s,.264,2.53),.096,.079,GOLD)
		blocks.put(.773*s,.217,2.314,.197,.427,.197,LACE)
		lantern(Vector3(.771*s,.441,2.314),.643)
		for i in 4:
			blocks.frame=base*Transform3D(Basis(Vector3.UP,i*PI*.5),Vector3.ZERO)
			blocks.put(s*1.399,.603,1.602,.164,.764,.171,CLAY)
			blocks.put(s*1.399,.981,1.602,.197,.103,.213,TRIM)
		blocks.frame=base
	blocks.frame=Transform3D.IDENTITY
	# A pair of causeways climbs the cliffs on the far side of the battlefield.
	for side:float in [-1.,1.]:
		var p:=Vector3(-9.347,.611,-9.336) if side<0. else Vector3(11.31,.489,-7.74)
		var span:=1.41 if side<0. else 1.116
		var at:=framing(p,.184 if side<0. else -.254,span)
		blocks.frame=at
		for j in range(-1,2):
			blocks.put(j*1.387,-.471,.0,.311,1.457,.831,LACE)
			blocks.put(j*1.387,.261,.0,.397,.191,.866,GOLD)
			blocks.put(j*1.387,.417,.0,.269,.223,.269,CLAY)
			if j!=0:lantern(Vector3(j*1.387,.561,.0),.707)
		for sign_x:float in [-1.,1.]:
			for i in range(-6,7):
				var rot:=Basis(Vector3.BACK,i*PI/12.)
				var v:=Vector3(sign_x*.696,-.483,.0)+rot*Vector3.UP*.578
				blocks.box(v,Vector3(.177,.307,.891),CLAY,rot)
				blocks.box(v+Vector3.BACK*.472,Vector3(.171,.077,.122),TRIM,rot)
				if i%2==0:blocks.box(v+Vector3.BACK*.531,Vector3(.079,.081,.049),LACE,rot)
		blocks.put(.0,.189,.0,3.151,.173,1.051,CLAY)
		for s:float in [-1.,1.]:blocks.put(.0,.459,.413*s,2.941,.087,.093,TRIM)
		blocks.frame=Transform3D.IDENTITY
	_shrine(Vector3(-8.371,.943,-9.572),.423,-.138)

func _plinth()->void:
	var p:=Vector3(4.613,.0,.137)
	blocks.frame=framing(p,.0)
	for j in 24:
		var axis:=Basis(Vector3.UP,TAU*j/24.)
		var at:=axis*Vector3(.0,.226,.919)
		blocks.box(at,Vector3(.267,.429,.113),PORCELAIN,axis)
		blocks.box(at+axis*Vector3(.0,.029,.071),Vector3(.177,.134,.053),COBALT,axis*Basis(Vector3.BACK,.76))
		blocks.box(at+axis*Vector3(.0,.057,.099),Vector3(.067,.071,.031),LIT,axis)
		if j%6 in [1,5]:
			var a:=at+axis*Vector3(.0,-.11,.127)
			for k in 8:
				var b:=at+axis*Vector3(.0,.131+.413*sin(k*.61),.304-.229*cos(k*.61))
				blocks.beam(a,b,.121,.084,GOLD)
				a=b
	for i in 4:
		blocks.put(-1.057-i*.236,.047*(4-i),.0,.294,.094*(4-i),1.067,PORCELAIN)
		blocks.put(-1.184-i*.236,.094*(4-i),.0,.053,.054,1.137,GOLD)
	blocks.frame=Transform3D.IDENTITY
	for s:float in [-1.,1.]:
		var base:=Vector3(1.216*s,-2.219,10.469)
		for ring in 4:
			var frame:=framing(base+Vector3(.647*s,.699*ring,.0),.0)
			blocks.frame=frame
			for k in 5:
				var axis:=Basis(Vector3.BACK,TAU*k*.2)
				blocks.box(axis*Vector3.UP*.136,Vector3(.081,.137,.084),LACE,axis)
			blocks.put(.0,.0,.0,.087,.091,.079,GOLD)
		blocks.frame=Transform3D.IDENTITY

func _terraces()->void:
	# Rock scallops under the curtain wall and a scatter of flowering
	# branches in the gaps between the tall basalt teeth.
	for s:float in [-1.,1.]:
		for i in 11:
			var p:=Vector3(s*(2.87+.979*i),-1.171-.381*sin(i*3.47+s),9.493-.185*i+.67*sin(i*1.319))
			if i in [2,3]:continue
			var h:=2.74+1.34*cos(i*2.131)
			for k in 5:
				var v:=p+Vector3(.247*(k-2),.287*sin(i+k*1.21),.619+.226*cos(i+k*.947))
				var deep:=h+.489*sin(k*2.492)
				blocks.box(v-Vector3.UP*deep*.5,Vector3(.379,deep,.731),SHALE.lerp(CLIFF,.639+.217*cos(k)))
				blocks.box(v,Vector3(.394,.16,.724),MOSS)
				blocks.box(v+Vector3(.0,-.37,.331),Vector3(.277,.72,.184),MOSS.lerp(CLIFF,.57))
				for d in 3:
					var bud:=v+Vector3(.097*sin(k*d),.113,.289)
					if d==0:blocks.box(bud,Vector3(.214,.167,.137),PETAL if k%2 else BLUSH)
					else:blocks.box(bud+Vector3(.113*d,-.176*d,.126),Vector3(.136,.134,.171),VINE)
			if i in [4,7,10]:
				_sakura(p+Vector3(.0,-.193,1.144),.587,-s)
		# Broad horizontal flowering crowns overhanging the side cliffs.
		for j in 3:
			var p:=Vector3(s*(15.998-.334*j),-1.356-.419*j,2.931+1.641*j)
			_perch(p,.792,2.957)
			_sakura(p,.743-.069*j,-s)
	_sakura(Vector3(-14.101,.0,-5.707),1.234,-1.)
	_sakura(Vector3(11.874,.0,-6.564),.917,1.)
	_sakura(Vector3(-7.93,3.53,-10.376),.873,-1.)
	for s:float in [-1.,1.]:
		var start:=Vector3(3.037*s,.0,-7.891)
		_sakura(start,.741,s)
		for i in 4:
			var foot:=start+Vector3(s*(.531-.214*i),-.034,.184*cos(3.724*i))
			var top:=foot+Vector3(.0,.533+.317*sin(i*.741),.0)
			blocks.beam(foot,top,.31,.413,SHALE)
			blocks.box(top,Vector3(.334,.139,.426),MOSS)
			_posy(top,MOSS)

func _cranes()->void:
	# Long-legged cranes in silhouette cross the distant water. Inner and
	# outer wing sections use separate pivots, with a delayed wrist beat.
	for j in 3:
		var bird:=Voxels.new()
		bird.put(.0,.0,.0,.644,.194,.211,CLAY)
		bird.put(-.29,.061,.0,.274,.131,.184,LAPIS,Basis(Vector3.BACK,-.197))
		bird.beam(Vector3(.247,.0,.0),Vector3(.587,.296,.0),.079,.091,PORCELAIN)
		bird.put(.631,.294,.0,.243,.136,.127,PORCELAIN)
		bird.put(.643,.367,.0,.131,.056,.117,SCARLET)
		bird.put(.841,.291,.0,.264,.046,.054,TRIM)
		for s:float in [-1.,1.]:
			bird.beam(Vector3(-.161,-.071,.037*s),Vector3(-.941,-.094,.073*s),.033,.031,GOLD)
			bird.put(.687,.319,.067*s,.041,.039,.023,INK)
		var body:=bird.attach(root,"Moon crane",material,false)
		_flight.append(body)
		for s:float in [-1.,1.]:
			var wing:=Voxels.new()
			wing.put(.0,.0,.294*s,.474,.091,.663,CLAY)
			wing.put(-.241,.0,.341*s,.184,.074,.537,GLAZE)
			var arm:=wing.attach(body,"Wing",material,false)
			arm.position=Vector3(-.023,.089,.093*s)
			_wings.append(arm)
			wing=Voxels.new()
			for k in 7:
				var end:=Vector3(-.79+.127*k,.093,s*(.661-.097*absf(k-4)))
				wing.beam(Vector3(-.131+.064*k,.0,.0),end,.117,.073,INK if k<4 else CLAY)
			var hand:=wing.attach(arm,"Primaries",material,false)
			hand.position=Vector3(.0,.0,.588*s)
			_wings.append(hand)

func _procession(t:float)->void:
	for i in _chimes.size():
		var rest:Transform3D=_chimes[i].get_meta("rest")
		var wind:=.681+.319*sin(t*.641-.773*i)
		var lean:=.376*wind*sin(t*2.437+.861*i)
		_chimes[i].transform=rest*Transform3D(Basis(Vector3.BACK,lean)*Basis(Vector3.RIGHT,.19*sin(.77*t+i)),Vector3.ZERO)
	for j in _flight.size():
		var k:=t*.291+.121*j
		var phase:=t*(3.179+j*.166)+2.37*j
		var at:=Vector3(18.41*cos(k),2.211+1.174*cos(2.*k)+.086*sin(phase)-.513*j,-15.67+1.483*sin(k)-.718*j)
		var turn:=atan2(-1.483*cos(k),-18.41*sin(k))
		_flight[j].transform=framing(at,turn,.866-j*.081)*Transform3D(Basis(Vector3.RIGHT,.297*sin(k+.219)),Vector3.ZERO)
		for i in 2:
			var s:=i*2.-1.
			var wing:=4*j+2*i
			_wings[wing].rotation.x=-s*(.124+.699*sin(phase))
			_wings[wing+1].rotation.x=-s*(.371*sin(phase-.817)-.138)
