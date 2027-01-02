extends "res://world/frontier.gd"
## The furnace channels, six curved outlets and mouth share one molten surface.
## Hero silhouettes share a voxel batch. The train, auger and pupils
## use rigid transforms. Wind and steam advance with the island clock.
const BASALT := Color("322e42")
const COAL := Color("201d30")
const STEEL := Color("5e5971")
const EDGE := Color("938197")
const BRONZE := Color("954229")
const COPPER := Color("d77936")
const GILT := Color("ffb04a")
const RIM := Color("ffda88")
const HEAT := Color("ff640c")
const SPARK := Color("ffe355")
const ORE := Color("17cced")
const SILK := Color("b40c2b")
const TRACK := Vector3(0,1.97,-9.68)
const RIG := Vector3(12.39,3.72,-6.57)
var tram: Node3D
var wheels: Array[Node3D] = []
var drill: Node3D
var irises: Node3D
var melt := Voxels.new()
var cast := Faces.new()

func _draw(ground: Material) -> void:
	terraces(ground,Color("332d41"),Color("72687c"),BASALT,COAL,2.14)
	_dragon()
	_auger()
	_viaduct()
	_service_lines()
	_foundry()
	_bazaar()
	_crossings()
	_smelter_yard()
	_horizon()
	melt.attach(root,"Magma channels",glaze(3),false)
	melt = null
	cast.attach(root,"Horns, fangs and foundry castings",material)
	cast = null

func _portal(base: Vector3, yaw: float) -> void:
	# The entry is an open ingot lift. A tall lintel would obscure the rear
	# build sites through the low, straight-on play camera.
	blocks.frame = framing(base,yaw)
	disk(Vector3(0,-.047,-.169),1.425,.189,BRONZE,16)
	tube(Transform3D(Basis.IDENTITY,Vector3(0,.072,-.169)),1.396,.128,.114,GILT,16)
	for j in range(-5,6):
		var x := j*.191
		var depth := 1.519-.444*x*x
		blocks.put(x,.071,-.231,.136,.087,depth,STEEL)
		blocks.glow = 1.621
		blocks.put(x+.082,.087,-.243,.053,.039,depth,HEAT)
		blocks.glow = 0.
	for s: float in [-1.,1.]:
		var x := s*1.021
		blocks.put(x,.249,-.137,.411,.466,1.311,BASALT)
		blocks.put(x,.494,-.137,.433,.082,1.349,COPPER)
		for z: float in [-.641,.412]:
			blocks.put(x,.454,z,.371,.883,.387,BRONZE)
			blocks.put(x,.871,z,.44,.173,.459,GILT)
			blocks.glow = 2.369
			blocks.put(x,1.008,z,.237,.146,.242,HEAT)
			blocks.glow = 0.
			blocks.put(x,1.134,z,.193,.16,.159,GILT,Basis(Vector3.BACK,.785))
		blocks.put(x,.517,-.878,.346,.293,.117,STEEL)
		blocks.put(x,.217,.647,.348,.307,.453,COPPER)
	for i in range(-4,5):
		var axis := Basis(Vector3.UP,PI+i*.269)
		var p := axis*Vector3(0,.217,1.317)+Vector3.FORWARD*.166
		blocks.box(p,Vector3(.41,.407,.187),BASALT,axis)
		blocks.box(p+Vector3.UP*.21,Vector3(.434,.073,.224),COPPER,axis)
		blocks.glow = 1.71
		blocks.box(p+axis*Vector3(0,.017,-.106),Vector3(.241,.186,.054),HEAT,axis)
		blocks.glow = 0.
	blocks.frame = Transform3D.IDENTITY
	accent(base+Vector3.UP*.473,2.286,2.652,HEAT)

func _gate(frame: Transform3D,r: float) -> void:
	blocks.frame = frame
	for i in range(-4,5):
		var x := i*.246
		var y := r+.555-.521*x*x
		blocks.put(x,y*.47,-.39,.268,y,.287,COAL)
		blocks.glow = 1.7
		blocks.put(x,y*.43,-.218,.084,y*.86,.062,SPARK)
		blocks.glow = 0.
	for i in range(-6,7):
		var a := PI*i/12.
		var t := Basis(Vector3.BACK,a)
		var p := Vector3(0,r,0)+t*Vector3.UP*1.081
		blocks.box(p,Vector3(.319,.378,1.04),BASALT,t)
		blocks.box(p+Vector3.BACK*.492,Vector3(.283,.249,.163),COPPER,t)
		blocks.box(p+Vector3.BACK*.591,Vector3(.067,.064,.059),RIM,t)
	for s: float in [-1.,1.]:
		blocks.put(s*1.092,r*.5,0,.368,r+.171,1.036,STEEL)
		blocks.put(s*1.096,r*.5,.507,.214,r,.158,BRONZE)
		blocks.put(s*1.09,.144,.053,.604,.321,1.192,COPPER)
		blocks.put(s*1.092,.341,.053,.559,.099,1.171,GILT)
		blocks.put(s*1.372,r*.58,0,.277,r*1.146,.795,BRONZE)
		lantern(Vector3(s*1.371,r*1.18,.37),1.06)
	blocks.put(0,r+1.081,.53,.473,.472,.291,BRONZE)
	blocks.put(0,r+1.091,.698,.247,.247,.102,GILT,Basis(Vector3.BACK,.785))
	blocks.frame = Transform3D.IDENTITY

func _dragon() -> void:
	# Local +Z runs from the nape to the snout. Deep dark gaps separate the
	# cheek plates, segmented swept horns, eye sockets and hot underjaw.
	var head := framing(Vector3(-12.66,.0,-6.781),-.948)
	head.basis = head.basis.scaled_local(Vector3(1.079,1.104,1.037))
	blocks.frame = head
	filigree.frame = head
	blocks.put(0,1.982,-.376,3.402,3.976,2.981,BASALT)
	blocks.put(0,3.707,-.217,2.783,1.132,3.27,STEEL)
	blocks.put(0,2.687,1.657,2.833,1.111,3.731,BASALT,Basis(Vector3.RIGHT,.122))
	blocks.put(0,3.318,1.774,2.364,.431,2.666,STEEL,Basis(Vector3.RIGHT,.256))
	blocks.put(0,2.567,3.237,1.866,.69,1.043,STEEL,Basis(Vector3.RIGHT,.189))
	blocks.put(0,2.277,3.661,1.371,.472,.386,BASALT)
	blocks.put(0,1.201,.684,2.832,2.264,1.042,BRONZE)
	blocks.put(0,.31,2.031,2.208,.504,2.218,BASALT)
	blocks.put(0,.371,3.119,1.591,.542,.814,STEEL)
	melt.frame = head
	melt.put(0,1.283,1.196,1.871,1.647,.191,HEAT)
	melt.put(0,.633,2.192,1.75,.163,2.173,HEAT)
	# The throat narrows into a white-hot core. Animated slag wraps it at
	# the back, leaving space for the upper and lower teeth to silhouette.
	for j in 13:
		var u := j/12.
		var bridge := 1.214+2.278*u
		var h := .869*(1.-u)+.261+.238*sin(j*2.731)
		melt.put(0,.771+.42*h,bridge,1.581-.927*u,h,.352,HEAT,Basis(Vector3.RIGHT,.237))
		blocks.glow = 2.748
		blocks.put(0,.858+.392*h,bridge,.815-.383*u,h*.851,.251,SPARK.lerp(HEAT,u))
		blocks.glow = 0.
	melt.frame = Transform3D.IDENTITY
	blocks.put(0,1.284,1.251,2.196,1.738,.103,BRONZE)
	for j in range(-9,10):
		var x := j*.109
		var h := 1.263-.497*x*x+.147*sin(j*4.282)
		var hue := SPARK.lerp(HEAT,absf(x))
		blocks.glow = 2.139
		blocks.put(x,.617+h*.5,1.379,.117,h,.139,hue)
		blocks.put(x,.772+h*.461,1.296,.169,h+.311,.061,HEAT)
		blocks.glow = 0.
	# The two sockets use one rigid frame. Compressing their local Y axis
	# closes the illuminated irises beneath the static angular brow plates.
	var eyes := Voxels.new()
	var axis := Basis(Vector3.RIGHT,.345)
	# Centre ridge breaks into three shields, with a taller swept barb aft.
	for j in 3:
		var z := 2.74-j*.993
		var p := Vector3(0,3.1+j*.612,z)
		_cast(p,p+Vector3(0,.582+.137*j,-.884-.126*j),.366,.071,STEEL,6)
		_cast(p+Vector3(0,.119,.063),p+Vector3(0,.521+.144*j,-.762),.214,.061,EDGE,5)
		blocks.box(p,Vector3(1.012,.253,.891),BASALT,Basis(Vector3.RIGHT,.361))
	for i in 5:
		var x := .317*i-.634
		var h := .526+.676*absf(x)
		_fang(Vector3(x,2.173,3.671-absf(x)*.28),h,-1.)
	for s: float in [-1.,1.]:
		blocks.put(1.338*s,1.567,1.008,.651,2.894,1.044,BASALT,Basis(Vector3.RIGHT,-.32))
		blocks.put(1.663*s,1.081,1.068,.438,1.638,.971,STEEL,Basis(Vector3.RIGHT,.302))
		blocks.put(1.548*s,.477,1.627,.543,.526,.786,BRONZE,Basis(Vector3.RIGHT,.114))
		blocks.put(1.289*s,.484,1.984,.523,.57,1.946,BASALT,Basis(Vector3.RIGHT,.139))
		blocks.put(1.096*s,.463,2.938,.531,.398,1.224,STEEL,Basis(Vector3.UP,-s*.413))
		blocks.put(1.399*s,2.503,2.427,.539,.629,1.826,STEEL,Basis(Vector3.UP,-.19*s))
		blocks.put(.637*s,2.826,3.523,.583,.278,.448,COAL,Basis(Vector3.BACK,.354*s))
		blocks.put(.767*s,3.012,3.491,.557,.143,.514,EDGE,Basis(Vector3.BACK,-.437*s))
		for j in 4:
			_fang(Vector3((1.437-.084*j)*s,2.218,1.739+j*.511),.623+.19*cos(j*2.53),-1.)
			_fang(Vector3((1.288-.153*j)*s,.652,2.083+j*.418),.421+.168*cos(j*2.1),1.)
			blocks.glow = 1.677
			blocks.put((1.319-.131*j)*s,.681,1.846+j*.379,.163,.082,.43,HEAT)
			blocks.glow = 0.
		_cast(Vector3(.93*s,.373,3.291),Vector3(1.077*s,.831,3.746),.207,.083,COPPER)
		_cast(Vector3(1.077*s,.831,3.746),Vector3(1.114*s,1.272,3.571),.098,.013,RIM,6)
		# A hot slanted almond with black outline, white iris and a vertical slit.
		blocks.put(1.696*s,3.117,1.196,.443,1.048,1.876,COAL,Basis(Vector3.RIGHT,.347))
		for k in range(-6,7):
			var u := k/6.
			var h := .283+.493*(1.-absf(u))
			eyes.glow = 1.498
			eyes.put(1.947*s,.02,.103*k,.144,h+.081,.113,HEAT)
			eyes.glow = 2.531
			eyes.put(2.018*s,.03,.103*k,.087,h*.783,.106,SPARK.lerp(HEAT,u*u))
		eyes.glow = 2.746
		eyes.put(2.067*s,.016,-.041,.076,.413,.344,RIM,Basis(Vector3.RIGHT,-.345))
		eyes.glow = 0.
		eyes.put(2.116*s,.022,-.041,.061,.479,.079,COAL,Basis(Vector3.RIGHT,-.345))
		eyes.glow = 2.71
		eyes.put(2.147*s,.129,.047,.054,.102,.109,Color.WHITE)
		eyes.glow = 0.
		_cast(Vector3(1.826*s,3.331,2.239),Vector3(2.486*s,4.384,-.759),.316,.18,BASALT)
		_cast(Vector3(2.039*s,3.237,2.019),Vector3(2.647*s,4.171,-.641),.211,.058,STEEL,5)
		blocks.put(1.85*s,3.82,1.109,.727,.486,2.587,STEEL,Basis(Vector3.RIGHT,.382))
		blocks.put(1.992*s,3.995,1.037,.291,.141,2.339,EDGE,Basis(Vector3.RIGHT,.382))
		blocks.put(1.981*s,2.712,1.308,.481,.239,1.751,BASALT,Basis(Vector3.RIGHT,.183))
		for j in 4:
			var angle := Basis(Vector3.UP,-s*(.333+j*.087))*Basis(Vector3.RIGHT,.381-.25*j)
			var x := (1.969-.081*j)*s
			var y := 3.252-j*.494
			blocks.box(Vector3(x,y,.018),Vector3(.697,.543,2.857-.324*j),BASALT if j%2 else STEEL,angle)
			blocks.box(Vector3(x,y,.018)+angle*Vector3(.342*s,.156,-.162),
				Vector3(.113,.117,2.087-.131*j),EDGE,angle)
			blocks.glow = 1.31
			blocks.box(Vector3(x,y,.018)+angle*Vector3(.348*s,-.139,-.481),
				Vector3(.089,.135,1.693-.297*j),ORE if j==0 else COPPER,angle)
			blocks.glow = 0.
			# Faceted rearward blades frame the warm orbital and expose cool vents.
			var start := Vector3(x,y,.018)+angle*Vector3(.19*s,.118,.569)
			var end := Vector3(x,y,.018)+angle*Vector3(.224*s,-.117,-2.136+.158*j)
			_cast(start,end,.399,.018,STEEL if j%2 else BASALT,6)
			_cast(start+Vector3.UP*.153,end+Vector3.UP*.037,.192,.011,EDGE,5)
		for j in 6:
			var t := j/5.
			var tip := Vector3((1.211+.329*t)*s,2.611+.38*t,3.311-2.173*t)
			var foot := tip+Vector3((-.377+.131*t)*s,.576,-.398)
			blocks.beam(tip,foot,.446,.424,BASALT if j%2 else STEEL)
			blocks.beam(tip+Vector3(.221*s,.03,.038),foot+Vector3(.22*s,.03,.013),.081,.179,EDGE)
		for j in 4:
			var a := Vector3((.44-.137*j)*s,3.061+.222*j,3.06-.478*j)
			blocks.beam(a,a+Vector3(.891*s,-.058,-.349),.418,.167,STEEL)
		# A continuous lip ties the fangs back into the hinge. The leaf-like
		# underside plates overlap, but each has a distinct raised edge.
		var start := Vector3(1.513*s,2.483,1.544)
		var end := Vector3(1.054*s,2.289,3.726)
		_cast(start,end,.31,.199,STEEL,6)
		_cast(start+Vector3(.17*s,-.147,.0),end+Vector3(.149*s,-.097,.0),.119,.071,BASALT)
		for j in 4:
			var root_plate := Vector3((1.491-.108*j)*s,.401,1.912+.404*j)
			_cast(root_plate,root_plate+Vector3(.227*s,.259,.378),.237,.091,STEEL,5)
			blocks.box(root_plate+Vector3(.211*s,.093,.036),Vector3(.113,.137,.214),BASALT)
		var hinge := Vector3(1.62*s,1.171,.928)
		_cast(hinge,hinge+Vector3(.417*s,.071,-.304),.586,.473,BRONZE)
		_cast(hinge+Vector3(.361*s,.061,-.279),hinge+Vector3(.481*s,.116,-.371),.417,.318,BASALT)
		blocks.glow = 1.423
		blocks.box(hinge+Vector3(.494*s,.156,-.379),Vector3(.14,.296,.278),HEAT,Basis(Vector3.RIGHT,.78))
		blocks.glow = 0.
		for j in 8:
			var circle := Basis(Vector3.RIGHT,j*PI*.25)*Vector3(0,.387,0)
			filigree.box(hinge+Vector3(.482*s,.086,-.336)+circle,Vector3.ONE*.081,GILT)
		var last := Vector3(1.56*s,4.02,.23)
		for j in 16:
			var f := (j+1.)/16.
			var w := .742*pow(1.-f,.714)+.058
			var bend := 1.998 if s>0. else .617
			var p := Vector3(s*(1.56+2.213*sin(f*3.432)),4.021+bend*f+.087*sin(f*PI),.23-4.703*sin(f*2.421))
			_cast(last,p,w*.647+.016,w*.619,BRONZE)
			_cast(last.lerp(p,.026),last.lerp(p,.937),w*.693+.033,w*.67,GILT)
			_cast(last,last.lerp(p,.13),w*.704+.053,w*.691,RIM)
			last = p
		blocks.put(.68*s,4.318,-.031,.223,.586,2.057,BASALT,Basis(Vector3.RIGHT,.39))
		blocks.put(.61*s,4.716,-.732,.161,.439,1.143,STEEL,Basis(Vector3.RIGHT,.436))
	irises = eyes.attach(root,"Furnace eyes",material,false)
	# Build the socket in composed local scale so that repeated blink
	# updates never have to decompose a sheared transform.
	var orbit := head.basis.orthonormalized()*axis
	irises.transform = Transform3D(orbit.scaled_local(Vector3(1.156,1.104,1.175)),head*Vector3(0,3.122,1.346))
	blocks.frame = Transform3D.IDENTITY
	filigree.frame = Transform3D.IDENTITY
	accent(head*Vector3(.843,1.476,2.761),4.61,3.17,HEAT)
	accent(head*Vector3(2.651,3.156,1.417),2.31,1.619,HEAT)
	_spine()
	_gate(framing(Vector3(-4.21,.014,-6.15),-.192),1.178)
	accent(Vector3(-4.26,1.11,-5.341),3.21,2.94,HEAT)

func _fang(p: Vector3, h: float, s: float) -> void:
	var m := p+Vector3(.0,s*h*.61,-.022)
	_cast(p,m,h*.252,h*.135,GILT)
	_cast(m,m+Vector3(0,s*h*.39,-.106),h*.135,.016,RIM)

# Wind each plate in its own cross-section so a bent horn retains a solid
# root and a sharp tip. The flat facets pick up the forge and sky separately.
func _cast(a: Vector3,b: Vector3,base: float,tip: float,hue: Color,n: int = 8) -> void:
	var axis := (b-a).normalized()
	var u := axis.cross(Vector3.RIGHT if absf(axis.y)>.886 else Vector3.UP).normalized()
	var v := axis.cross(u)
	var t := blocks.frame
	var tint := hue.srgb_to_linear()
	for j in n:
		var p := TAU*j/n
		var q := TAU*(j+1)/n
		var begin := u*cos(p)+v*sin(p)
		var end := u*cos(q)+v*sin(q)
		var p0 := t*(a+begin*base)
		var p1 := t*(b+begin*tip)
		var p2 := t*(b+end*tip)
		var p3 := t*(a+end*base)
		cast.quad(p0,p1,p2,p3,tint,.096)
		cast.triangle(t*a,p0,p3,tint)
		cast.triangle(t*b,p2,p1,tint)

func _spine() -> void:
	for i in 8:
		var f := i/7.
		var r := 1.-.54*pow(f,3.)
		var p := Vector3(-11.291+i*1.57,1.656+.528*sin(f*3.24)-.391*f,-8.361-3.631*sin(f*1.91))
		blocks.frame = framing(p,.522*(1.-f)-.073,r)
		blocks.put(0,-.73,0,2.543,3.367,2.971,COAL)
		blocks.put(0,1.031,0,2.539,1.707,2.413,BASALT)
		for k in 3:
			var c := Vector3(-.834+.769*k,-.349+.138*k,1.64)
			var lean := Basis(Vector3.BACK,-.321)
			blocks.box(c,Vector3(.864,1.349,.318),BASALT if k%2 else STEEL,lean)
			blocks.box(c+lean*Vector3(.326,-.043,.175),Vector3(.115,1.044,.154),EDGE,lean)
			blocks.glow = 1.34
			blocks.box(c+lean*Vector3(.03,-.431,.163),Vector3(.396,.069,.076),HEAT,lean)
			blocks.glow = 0.
		for j in range(-4,5):
			var a := j*.417
			var axis := Basis(Vector3.RIGHT,a)
			var cap := axis*Vector3.UP*1.716
			blocks.glow = 2.101
			blocks.box(cap,Vector3(2.086,.199,.756),HEAT,axis)
			blocks.glow = 0.
			blocks.box(cap+axis*Vector3(.137,.113,.0),Vector3(1.229,.461,.777),
				BASALT.lerp(STEEL,rng.randf()),axis)
			blocks.box(cap+axis*Vector3(-.614,.192,0),Vector3(.268,.551,.816),COAL,axis)
			if j in [1,2,3]:
				var band := cap+axis*Vector3(.639,.274,.0)
				blocks.box(band,Vector3(.147,.163,.841),STEEL,axis)
				filigree.box(blocks.frame*(band+axis*Vector3(.0,.101,.0)),Vector3(.097,.076,.187),EDGE,blocks.frame.basis*axis)
		var root_plate := Vector3(-.087,2.007,0)
		for j in 5:
			var f1 := (j+1.)/5.
			var p1 := Vector3(-.087+1.353*f1*f1,2.007+1.274*f1,0)
			_cast(root_plate,p1,.632-.101*j,.617-.111*j,COPPER)
			_cast(root_plate,root_plate.lerp(p1,.85),.651-.108*j,.651-.119*j,GILT)
			root_plate = p1
	blocks.frame = Transform3D.IDENTITY

func _auger() -> void:
	var frame := Transform3D(Basis(Vector3.UP,-.087)*Basis(Vector3.RIGHT,-.439),RIG+Vector3(.147,.13,-.476))
	# Static spoke-wheel and steam pistons frame the spinning screw.
	blocks.frame = frame
	_rim(0.,2.634,.653,.49,BRONZE,24)
	_rim(.374,2.616,.201,.144,GILT,24)
	_rim(.403,2.263,.181,.189,COPPER,24)
	_rim(.293,1.347,.767,.421,COPPER,20)
	_rim(.639,1.389,.169,.193,GILT,20)
	blocks.put(0,0,.093,1.588,1.588,.949,COAL)
	_rim(-.289,2.813,.39,.193,BASALT,24)
	_rim(-.081,2.866,.149,.108,COPPER,24)
	for i in 16:
		var a := Basis(Vector3.BACK,TAU*i/16.)
		blocks.box(a*Vector3(0,1.487,0),Vector3(.281,1.896,.454),STEEL,a)
		blocks.box(a*Vector3(0,2.579,.278),Vector3(.522,.718,.693),COPPER,a)
		blocks.box(a*Vector3(0,2.849,.471),Vector3(.533,.322,.497),GILT,a)
		blocks.box(a*Vector3(0,2.587,.683),Vector3(.149,.153,.112),RIM,a)
	var old := blocks
	blocks = Voxels.new()
	_rim(-.148,1.031,.852,.671,BASALT,16)
	for j in 4:
		var z := .067+j*.532
		_rim(z,1.224,.519,.457,STEEL if j%2 else COAL,16)
		_rim(z-.14,1.251,.14,.191,COPPER,16)
		for i in 10:
			var a := Basis(Vector3.BACK,TAU*i/10.)
			blocks.glow = .534
			blocks.box(a*Vector3(0,1.208,z+.08),Vector3(.304,.157,.329),ORE if j==2 else COPPER,a)
			blocks.glow = 0.
	_rim(1.819,1.316,.292,.351,COPPER,20)
	_rim(1.931,1.319,.09,.353,GILT,20)
	# A tapered helical flange rather than a stack of unconnected cones.
	for i in 30:
		var r := 1.04-i*.033
		var z := 2.071+i*.089
		blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.BACK*z)
		disk(Vector3.ZERO,.934*r,.128,COPPER.darkened(.186+i%2*.061),10)
	blocks.frame = Transform3D.IDENTITY
	for i in 82:
		var f := i/82.
		var r := 1.271*(1.-f)+.069
		var a := Basis(Vector3.BACK,f*TAU*5.)
		var t := a*Basis(Vector3.UP,.088+.233*f)
		var p := a*Vector3(0,r*.861,2.046+2.773*f)
		blocks.box(p,Vector3(r*.439,r*.378,.167-.067*f),COPPER,t)
		blocks.box(p+a*Vector3.UP*r*.156,Vector3(r*.417,r*.12,.077-.038*f),RIM,t)
	drill = blocks.attach(root,"Screw cutter",material)
	blocks = old
	blocks.frame = framing(Vector3(12.181,0,-5.981),-.26)
	for s: float in [-1.,1.]:
		var x := 2.164*s
		blocks.put(x,1.28,0,.799,2.693,.795,STEEL)
		blocks.put(x,.304,0,.94,.717,.904,BASALT)
		blocks.put(x,1.432,.428,.378,1.496,.096,COAL)
		blocks.put(x,1.63,-.864,.674,3.392,1.687,BASALT)
		for j in 4:
			blocks.put(x,.989+j*.469,.429,.699,.097,.082,EDGE)
		blocks.glow = 2.14
		blocks.put(x,1.447,.49,.213,1.062,.071,HEAT)
		blocks.put(x,3.316,0,.598,1.063,.587,ORE)
		blocks.put(x-.111,3.256,.29,.069,.871,.061,Color("ebffff"))
		blocks.glow = 0.
		for y: float in [.646,2.732,3.787]:
			blocks.put(x,y,0,.924,.392,.922,COPPER)
			blocks.put(x,y+.17,0,.979,.109,.967,GILT)
			blocks.put(x,y,.491,.162,.17,.091,RIM)
		for j in 4:
			var r := Basis(Vector3.UP,j*PI*.5)
			blocks.box(Vector3(x,3.251,0)+r*Vector3(.303,0,.291),Vector3(.101,1.001,.109),STEEL)
		blocks.put(x,4.074,0,.561,.183,.569,BRONZE)
		blocks.put(x,4.21,0,.189,.237,.211,RIM)
		blocks.put(x*1.133,1.676,.431,.139,2.191,.178,COPPER)
		blocks.put(x*.867,1.676,.431,.139,2.191,.178,COPPER)
		for y: float in [1.153,1.61,2.092]:
			blocks.put(x*1.133,y,.539,.109,.136,.126,RIM,Basis(Vector3.BACK,.785))
		crate(Vector3(x*.551,0,-.83),1.13,0.)
		for i in 5:
			var k := 5-i
			blocks.put(x*.83,k*.086,1.076+.22*i,1.6,k*.172,.291,STEEL)
			blocks.put(x*.83,k*.171+.011,1.076+.22*i,1.62,.039,.297,COPPER)
			blocks.put(x*1.203,k*.136,1.076+.22*i,.113,k*.347,.237,BASALT)
			blocks.put(x*1.203,k*.311,1.076+.22*i,.153,.11,.191,GILT)
	blocks.frame = Transform3D.IDENTITY
	accent(Vector3(11.13,1.996,-2.772),3.1,3.767,HEAT)
	accent(Vector3(9.5,3.27,-5.387),2.411,2.974,ORE,2)

func _rim(z: float,r: float,h: float,w: float,c: Color,n: int = 12) -> void:
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.BACK*z),r,h,w,c,n)

func _viaduct() -> void:
	blocks.frame = framing(TRACK,0.)
	for s: float in [-1.,1.]:
		blocks.put(0,-.113,.417*s,18.17,.267,.197,BASALT)
		blocks.put(0,.123,.417*s,18.17,.102,.124,EDGE)
		blocks.put(0,-.272,.43*s,18.19,.104,.198,COPPER)
	for i in range(-24,25):
		blocks.put(i*.369,.041,0,.247,.113,1.146,BRONZE)
		blocks.put(i*.369,-.111,.529,.094,.129,.1,GILT)
	for i in range(-4,5):
		var x := i*2.217
		blocks.put(x,-1.871,0,.381,3.453,.686,BASALT)
		blocks.put(x,-.29,0,.573,.526,1.246,COPPER)
		blocks.put(x,-.286,.644,.218,.226,.162,GILT)
		blocks.put(x,-.368,.31,.664,.116,.831,GILT)
		blocks.put(x,-1.899,0,.236,2.753,.747,STEEL)
		for s: float in [-1.,1.]:
			blocks.beam(Vector3(x,-1.259,.169),Vector3(x+s*.863,-.181,.169),.152,.211,BRONZE)
		if i==1 or i==-2:
			_banner(framing(TRACK+Vector3(x,-.321,.674),0,.94))
			blocks.frame = framing(TRACK,0.)
		elif i%2:
			lantern(Vector3(x,-.532,.846),1.07)
		if absf(x)>1.:
			blocks.put(x,-.611,.561,.212,.337,.448,BRONZE)
		blocks.put(x,-.316,.631,.123,.133,.128,RIM)
	# Latticework under the track. Leave the locomotive's swept volume free.
	for i in 8:
		var x := (i-3.5)*2.217
		for s:float in [-1.,1.]:
			blocks.beam(Vector3(x-.996,-.216,.383*s),Vector3(x,-.851,.383*s),.082,.113,COPPER)
			blocks.beam(Vector3(x+.996,-.216,.383*s),Vector3(x,-.851,.383*s),.082,.113,COPPER)
			blocks.put(x,-.782,.383*s,2.233,.146,.183,BASALT)
			blocks.put(x,-.819,.493*s,.194,.191,.087,GILT)
	blocks.frame = Transform3D.IDENTITY
	var old := blocks
	blocks = Voxels.new()
	for i in 4:
		var x := 1.731-i*1.411
		blocks.put(x,-.107,0,1.319,.197,.937,BASALT)
		blocks.put(x,.011,.0,1.344,.067,.966,COPPER)
		if i>0:
			blocks.put(x,.233,0,1.126,.34,.866,BRONZE)
			blocks.put(x,.417,0,1.251,.106,.967,GILT)
			for s: float in [-1.,1.]:
				blocks.put(x+s*.391,.219,.427,.083,.374,.081,STEEL)
			_ore(Vector3(x,.462,0),.821)
		else:
			blocks.put(x+.692,.361,0,1.473,.656,.729,STEEL)
			blocks.put(x+1.333,.001,0,.431,.221,1.079,BRONZE)
			blocks.put(x-.261,1.21,0,1.156,.104,1.21,GILT)
			for j in 3:
				blocks.put(x+.19+j*.521,.357,0,.123,.742,.783,COPPER)
			blocks.glow = 4.124
			blocks.put(x+1.45,.472,0,.076,.376,.397,SPARK)
			blocks.glow = 0.
			blocks.put(x+1.07,.884,0,.24,.463,.261,COAL)
			blocks.put(x+1.07,1.123,0,.377,.142,.384,GILT)
			blocks.put(x-.263,.544,0,.86,1.066,.968,BRONZE)
			blocks.put(x-.262,1.141,0,1.09,.139,1.116,COPPER)
			blocks.glow = 1.319
			blocks.put(x-.268,.737,0,.583,.543,.991,LAMP)
			blocks.glow = 0.
			blocks.put(x-.272,.738,0,.096,.583,1.034,COAL)
			blocks.put(x-.273,.732,0,.581,.073,1.054,BRONZE)
	blocks.put(.14,-.126,0,6.32,.193,.62,COAL)
	for i in 7:
		blocks.frame = framing(Vector3(-2.86+i*.687,-.24,.407),0.)
		_rim(0,.217,.171,.089,COAL,8)
		_rim(.09,.201,.037,.047,COPPER,8)
		blocks.put(0,0,.149,.112,.128,.112,GILT)
	tram = blocks.attach(root,"Ore train",material)
	for i in range(7,9):
		blocks = Voxels.new()
		_rim(0,.217,.171,.089,COAL,8)
		_rim(.09,.201,.037,.047,COPPER,8)
		blocks.put(0,0,0,.079,.392,.188,BRONZE)
		blocks.put(0,0,0,.391,.076,.188,BRONZE)
		blocks.put(0,0,.149,.112,.128,.112,GILT)
		var wheel := blocks.attach(tram,"Driving wheel",material)
		wheel.position = Vector3(-2.86+i*.687,-.24,.407)
		wheels.append(wheel)
	blocks = Voxels.new()
	var smoke := ShaderMaterial.new()
	smoke.shader = preload("res://world/drift.gdshader")
	_flows.append(smoke)
	blocks.sway = 2.
	for i in 24:
		blocks.gradient = i/24.
		var p := Vector3(2.81+rng.randf_range(-.11,.11),1.21,rng.randf_range(-.151,.151))
		blocks.box(p,Vector3.ONE*rng.randf_range(.176,.342),Color("ddc7d5"))
	# Small puffs escape the chimney vertically. A crosswind pulls their
	# upper trail back along the cars, keeping the solar corona clear.
	for i in 47:
		var f := i/46.
		var rise := 1.413+1.294*sqrt(f)+.209*sin(7.15*f)
		var r := (.227+.199*f)*(.907+.192*sin(i*5.731))
		blocks.gradient = f*1.044+.092*(i%3)
		blocks.sway = 5. if i%3 else 4.
		var x := 2.782-f*5.611-(.671 if i%3==0 else 0.)
		var p := Vector3(x,rise+.089*sin(i*1.879),.19*sin(i*2.811))
		blocks.box(p,Vector3.ONE*r,Color("eddbcf").lerp(Color("a989b1"),f),Basis(Vector3.BACK,.726*i))
	var vapor := blocks.attach(tram,"Steam",smoke,false)
	vapor.extra_cull_margin = 3.
	blocks = old

func _ore(p: Vector3,r: float) -> void:
	for j in 5:
		var axis := Basis(Vector3.UP,2.399*j)
		var pivot := p+axis*Vector3(.097*j*r,0,0)
		var lean := axis*Basis(Vector3.BACK,-.141*j)
		var h := (.844-.113*j)*r
		blocks.glow = .481
		blocks.box(pivot+lean*Vector3.UP*h*.49,Vector3(.284*r,h,.259*r),ORE,lean)
		blocks.glow = 1.06
		blocks.box(pivot+lean*Vector3.UP*h,Vector3(.188,.192,.181)*r,Color("7cf4ff"),lean*Basis(Vector3.BACK,.786))
		blocks.box(pivot+lean*Vector3(.113*r,h*.721,.114*r),Vector3(.057*r,h*.471,.071*r),Color("c9ffff"),lean)
		blocks.glow = 0.

func animate(t: float) -> void:
	super.animate(t)
	if not drill: return
	if irises:
		var lid := smoothstep(.947,1.,cos(t*1.273+.91))
		irises.scale.y = 1.104*(1.-.94*lid*lid)
	var x := 5.086*sin(t*.217)
	tram.position = TRACK+Vector3(x,.603,0.)
	for wheel in wheels: wheel.rotation.z = -x/.213
	var axis := Basis(Vector3.UP,-.392)*Basis(Vector3.RIGHT,.481)
	drill.transform = Transform3D(axis*Basis(Vector3.BACK,t*1.077),RIG+axis*Vector3.BACK*(.105*sin(t*.73)))

func _foundry() -> void:
	# Exactly follow both open faults, including the floor hidden by the
	# crossings. The pouring lips sit below the route and clear of the supports.
	for course: PackedVector3Array in [layout.watercourse,layout.tributary]:
		for i in range(1,course.size()):
			var a := course[i-1]
			var b := course[i]
			var d := maxf(a.z,b.z)+.314
			b.y = minf(9.074,b.y)
			a.y = maxf(a.y,-8.944)
			melt.beam(Vector3(a.x,-.981,a.y),Vector3(b.x,-.981,b.y),d*2.,.267,HEAT)
			if i+1<course.size(): melt.put(b.x,-.987,b.y,d*1.824,.263,d*1.241,HEAT)
		for i in [2,4,6]:
			var p := course[i]
			accent(Vector3(p.x,-.386,p.y),3.116,3.321,HEAT,2)
	for j in range(-21,22):
		var x := j*.541
		var frame := _forge_frame(x)
		blocks.frame = frame
		var deep := rng.randf_range(1.971,3.762)+1.68-.0146*x*x
		blocks.put(0,-.591-deep*.5,-.786,.632,deep,1.882,BASALT.lerp(COAL,rng.randf()))
		blocks.put(0,-.948,.17,.617,.961,.433,BRONZE)
		blocks.put(0,-.933,.391,.531,.607,.122,STEEL)
		for s: float in [-1.,1.]:
			blocks.put(0,-.917+s*.418,.414,.568,.089,.123,COPPER)
		if j%2==0:
			blocks.put(0,-.916,.493,.141,.152,.104,GILT)
		else:
			blocks.put(0,-.916,.469,.062,.631,.081,BASALT)
			blocks.put(0,-.913,.463,.141,.173,.083,COPPER,Basis(Vector3.BACK,.785))
	for s: float in [-1.,1.]:
		for i in 3:
			var x := s*(1.72+i*3.524)
			var frame := _forge_frame(x)
			frame.origin.y -= 2.26
			blocks.frame = frame
			blocks.put(0,0,.141,1.467,1.251,.694,BASALT)
			_rim(.493,.783,.617,.236,BRONZE)
			_rim(.847,.813,.209,.213,COPPER)
			_rim(.963,.711,.096,.084,GILT)
			for j in 6:
				var bolt := Basis(Vector3.BACK,j*PI/3.)*Vector3(.0,.716,1.012)
				blocks.box(bolt,Vector3.ONE*.116,RIM)
			melt.frame = frame
			for j in range(-4,5):
				var k := j*.112
				var u := Vector3(k,.0,.391)
				for a in 6:
					var f := (a+1.)/6.
					var v := Vector3(k,-f*f*.638,1.036+.722*sin(f*1.46)-k*k*.596)
					melt.beam(u,v,.134,.818-.907*absf(k),HEAT)
					u = v
				var h := 4.597+rng.randf_range(-.59,.68)
				melt.put(k,u.y-h*.5+.154,u.z,.129,h,.756-.919*absf(k),HEAT)
			melt.frame = Transform3D.IDENTITY
			accent(frame*Vector3(0,.03,1.519),3.543,2.899,HEAT,2)
		for x: float in [3.241,6.993,10.57]:
			blocks.frame = _forge_frame(x*s)
			blocks.put(0,-1.43,.391,.476,2.134,.611,BRONZE)
			blocks.put(0,-1.491,.722,.329,1.851,.107,COPPER)
			blocks.put(0,-2.483,.434,.577,.621,.916,BASALT)
			blocks.put(0,-2.732,1.01,.341,.376,.891,BRONZE)
			blocks.put(0,-2.641,.934,.366,.271,.852,COPPER)
			blocks.put(0,-2.843,1.357,.487,.537,.278,GILT)
			blocks.put(0,-2.896,1.512,.309,.32,.09,BASALT,Basis(Vector3.BACK,.785))
			for y: float in [-.52,-2.391]:
				blocks.put(0,y,.607,.67,.421,.685,COPPER)
				blocks.put(0,y,.981,.219,.161,.154,GILT)
			if x>8.:
				blocks.glow = 2.184
				blocks.put(0,-1.49,.781,.441,1.429,.193,LAMP)
				blocks.glow = 0.
				for j in range(-1,2): blocks.put(0,-1.486+.391*j,.873,.487,.066,.136,BRONZE)
	blocks.frame = framing(Vector3(0,-1.164,10.262),0.)
	_rim(0,1.741,.862,.532,BRONZE,20)
	_rim(.491,1.673,.199,.143,GILT,20)
	_rim(.421,1.217,.397,.317,COPPER,20)
	_rim(.632,1.07,.183,.119,GILT,20)
	blocks.glow = 3.621
	blocks.put(0,0,.346,2.013,2.096,.261,HEAT)
	blocks.glow = 0.
	for i in range(-2,3):
		var w := sqrt(1.-pow(i*.374,2.))*2.149
		blocks.put(.374*i,0,.532,.087,w,.097,BRONZE)
		blocks.put(0,.374*i,.577,w,.078,.099,BRONZE)
	for i in 12:
		var axis := Basis(Vector3.BACK,i*PI/6.)
		var p := axis*Vector3(0,1.612,.373)
		blocks.box(p,Vector3(.411,.591,.637),COPPER,axis)
		blocks.box(p+Vector3.BACK*.327,Vector3(.172,.171,.127),RIM,axis)
	for s: float in [-1.,1.]:
		blocks.put(1.892*s,-.613,.106,.361,1.399,.591,STEEL)
		blocks.put(1.883*s,-.267,.438,.197,.311,.17,GILT,Basis(Vector3.BACK,.785))
	blocks.put(0,-2.664,.213,.491,2.063,.545,BRONZE)
	blocks.put(0,-2.487,.476,.237,1.622,.111,COPPER)
	blocks.put(0,-3.621,.226,.383,.416,.464,GILT,Basis(Vector3.BACK,.785))
	blocks.frame = Transform3D.IDENTITY
	accent(Vector3(0,-1.071,11.69),4.517,3.943,HEAT)

func _forge_frame(x: float) -> Transform3D:
	return framing(Vector3(x,.0031*x*x,9.829-.018*x*x),atan(.044*x))

func _banner(t: Transform3D) -> void:
	var old := blocks.frame
	blocks.frame = t
	blocks.put(0,0,0,1.591,.126,.174,GILT)
	for j in range(-3,4):
		var h := 2.049-.119*absi(j)
		blocks.put(j*.184,-h*.5,0,.188,h,.077,SILK)
		blocks.put(j*.184,-h,0,.184,.061,.089,GILT)
	for s: float in [-1.,1.]:
		blocks.put(.641*s,-.79,.043,.046,1.589,.041,GILT)
		blocks.put(.756*s,0,0,.197,.217,.214,RIM)
	blocks.frame = t*framing(Vector3(0,-.84,.081),0)
	_rim(0,.269,.068,.089,GILT)
	for i in 4:
		var axis := Basis(Vector3.BACK,i*.785)
		for s: float in [-1.,1.]:
			blocks.box(axis*Vector3(0,s*.302,0),Vector3(.086,.169,.059),GILT,axis)
	blocks.frame = old

func _bazaar() -> void:
	for i in range(4,layout.props.size()):
		var spot := layout.props[i]
		var frame := framing(Vector3(spot.x,0,spot.y),-.271+.214*(i%3),.77 if i==4 else .545)
		blocks.frame = frame
		blocks.put(0,.301,0,2.062,.589,.798,BRONZE)
		blocks.put(0,.61,0,2.271,.123,.942,COPPER)
		for s: float in [-1.,1.]:
			blocks.put(s*.94,.836,0,.123,1.713,.123,BARK)
			_ore(Vector3(s*.46,.653,0),.718)
		for j in range(-3,4):
			var cloth := RED if j%2 else Color("ffe6a2")
			blocks.put(j*.316,1.709,0,.319,.119,1.628,cloth,Basis(Vector3.RIGHT,.231))
			blocks.put(j*.316,1.432,.766,.318,.235,.117,cloth)
		blocks.frame = Transform3D.IDENTITY
	for p: Vector4 in [Vector4(-12.362,-.16,7.837,-.461),Vector4(12.842,-.177,6.591,.249)]:
		blocks.frame = framing(Vector3(p.x,p.y,p.z),p.w,.891)
		for s: float in [-1.,1.]:
			blocks.put(.916*s,-1.162,-.47,.443,2.681,.907,BRONZE)
			blocks.put(.915*s,-.099,.011,.422,.418,.271,COPPER)
			blocks.put(.915*s,-.088,.154,.191,.204,.069,GILT)
		blocks.put(0,-.199,-.437,1.632,.442,.901,STEEL)
		blocks.frame = Transform3D.IDENTITY
		_banner(framing(Vector3(p.x,p.y,p.z),p.w,.891))
	for q: Vector3 in [Vector3(-14.979,.0,4.933),Vector3(-10.47,-.04,8.362),
		Vector3(11.832,-.077,5.994),Vector3(14.176,-.046,3.568)]:
		crate(q,.488,-.237)
		crate(q+Vector3.RIGHT*.411,.321,.144)
	for point: Vector3 in [Vector3(-15.534,-.12,3.028),Vector3(-10.,-.03,8.232),Vector3(10.32,-.27,7.871),
		Vector3(14.,-.16,5.424),Vector3(-9.521,.019,-6.419)]:
		_ore(point,.917)

func _crossings() -> void:
	# The walk can turn above a fault. Brace every submerged segment along
	# its own tangent, ending each run with a lamp on the abutment.
	var road := layout.path
	var wet := false
	for i in range(road.size()-1):
		var a := road[i]
		var b := road[i+1]
		var midpoint := a.lerp(b,.5)
		var over := layout.surface(midpoint)<0.
		if not wet and not over: continue
		var length := a.distance_to(b)
		var angle := -a.angle_to_point(b)
		var base := framing(Vector3(a.x,0.,a.y),angle)
		blocks.frame = base
		if wet!=over:
			# The long eastern crossing abuts buildable ground on the
			# outside of both bends. Recess the lamp piers into its span.
			if absf(a.x)<2.:
				blocks.frame = base.translated_local(Vector3(.462 if over else -.462,0.,0.))
			blocks.put(0,-.191,0,.349,.347,2.303,BASALT)
			for s: float in [-1.,1.]:
				blocks.put(0,-.432,.931*s,.46,1.101,.447,STEEL)
				blocks.put(0,.083,.931*s,.517,.154,.514,BRONZE)
				blocks.put(0,.168,.931*s,.454,.067,.457,GILT)
				lantern(Vector3(0,.184,.931*s),.779)
			blocks.frame = base
		wet = over
		if not over: continue
		var half := length*.5
		for s: float in [-1.,1.]:
			var z := s*.847
			blocks.put(half,-.172,z,length+.081,.444,.174,COAL)
			blocks.put(half,-.302,z,length+.077,.089,.286,COPPER)
			blocks.put(half,.079,z,length+.041,.071,.187,GILT)
			blocks.put(.0,-.191,z,.207,.464,.281,BRONZE)
			blocks.put(.0,.026,z,.179,.137,.246,COPPER)
			blocks.detail().put(.0,.136,z,.09,.113,.104,RIM)
			blocks.detail().put(.0,-.117,z+s*.149,.101,.101,.103,GILT)
			blocks.detail().beam(Vector3(0,-.261,z+s*.069),Vector3(length,.012,z+s*.069),.087,.073,COPPER)
			if i%3==1:
				blocks.put(0,-.331,z,.267,.873,.295,STEEL)
				blocks.put(0,-.582,z,.341,.117,.362,BRONZE)
				blocks.beam(Vector3(0,-.54,z),Vector3(length,-.237,z),.124,.129,GILT)
	blocks.frame = Transform3D.IDENTITY

func _smelter_yard() -> void:
	# Crucible lids are shallow enough to support a defender. Keep the
	# glowing coal and the assembly bolts below the placement ghost.
	for point: Vector2 in [Vector2(-10.4,1.07),Vector2(-2.893,-1.833),Vector2(-1.991,4.17),
			Vector2(4.828,-2.146),Vector2(7.738,2.193),Vector2(12.546,-1.141)]:
		blocks.frame = framing(Vector3(point.x,.012,point.y),-.144)
		disk(Vector3.ZERO,.816,.038,COAL,8)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*.011),.806,.049,.048,COPPER,8)
		for i in range(-2,3):
			var width := 1.244-.089*i*i
			blocks.put(i*.226,.019,.0,.187,.023,width,STEEL)
			blocks.detail().put(i*.226,.031,.0,.081,.008,width*.643,BASALT)
			if i==2: continue
			blocks.glow = .68
			blocks.put(i*.226+.113,.019,.0,.029,.009,width*.624,HEAT)
			blocks.glow = 0.
		for i in 8:
			var rot := Basis(Vector3.UP,i*PI*.25)
			blocks.detail().box(rot*Vector3(.0,.036,.732),Vector3(.073,.017,.071),RIM,rot)
	blocks.frame = Transform3D.IDENTITY
	# A layered red pennant at each end of the train and a service
	# platform behind the vault break the long, level cuts in the rock.
	for i in 2:
		var pivot := Vector3(7.194,2.193,-10.581) if i else Vector3(-1.471,2.182,-10.476)
		blocks.frame = framing(pivot,.18)
		blocks.put(0,-.513,.246,.399,.193,.768,BASALT)
		blocks.put(0,-.462,.243,.198,.261,.692,COPPER)
		blocks.beam(Vector3(0,-1.221,.0),Vector3(0,-.528,.547),.113,.138,BRONZE)
		blocks.put(0,.367,0,.134,3.281,.144,BRONZE)
		blocks.put(0,1.967,0,.262,.321,.264,GILT,Basis(Vector3.BACK,.785))
		for k in 8:
			var taper := .68-.046*k
			var offset := -.151*k
			var top := 1.871+.103*sin(k*.906)
			blocks.sway = k*.0167
			blocks.put(offset,top-.5*taper,0.,.174,taper,.077,SILK)
			blocks.put(offset,top-taper,.003,.174,.044,.086,GILT)
		blocks.sway = 0.
	blocks.frame = Transform3D.IDENTITY
	for p: Vector3 in [Vector3(-10.513,.037,-5.673),Vector3(-7.036,.0,-6.112),
			Vector3(-1.661,.0,-8.148),Vector3(4.875,.0,-6.934),Vector3(13.849,.0,-3.451)]:
		blocks.frame = framing(p,-.133)
		blocks.put(.0,.048,.0,.931,.319,.891,BASALT)
		blocks.put(.0,.17,.0,.979,.147,.962,BRONZE)
		blocks.put(.0,.357,.0,.712,.296,.728,STEEL)
		blocks.put(.0,.534,.0,.81,.094,.798,GILT)
		lantern(Vector3.UP*.588,1.139)
	blocks.frame = Transform3D.IDENTITY

func _horizon() -> void:
	var eclipse := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE*6.658
	eclipse.mesh = plane
	eclipse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	eclipse.name = "Solar corona"
	eclipse.transform = Transform3D(Basis(Vector3.RIGHT,-.512),Vector3(6.523,-.864,-19.817))
	var halo := ShaderMaterial.new()
	halo.shader = preload("res://world/eclipse.gdshader")
	halo.render_priority = -68
	_flows.append(halo)
	eclipse.material_override = halo
	root.add_child(eclipse)
	# The crater is real geometry. Its hot seams rise in front of the corona
	# and slip past it in parallax when the player rotates the map.
	backdrop.frame = framing(Vector3(6.469,-1.221,-18.814),.044)
	for j in range(-17,18):
		var x := j*.232
		var flank := absf(x-.13)
		var h := -.619*flank-.227*sin(x*3.16)-rng.randf_range(0,.37)
		h -= .482*(1.-smoothstep(.22,.81,flank))
		var z := rng.randf_range(-.256,.323)
		backdrop.put(x,h-1.576,z,.31,3.181,.627,COAL.lerp(BASALT,rng.randf()))
		for k in 3:
			var c := Color("3a2247").lerp(Color("76415f"),rng.randf()*.77)
			var y := h-k*.774-rng.randf_range(.24,.56)
			backdrop.put(x,y,z+.589+.423*k,.281,.977,.474,c,Basis(Vector3.BACK,.22*signf(x)))
			if j%3==0 and k<2:
				backdrop.glow = 2.491
				backdrop.put(x-.119,y+.051,z+.826+.423*k,.059,1.051,.071,HEAT,Basis(Vector3.BACK,.22*signf(x)))
				backdrop.glow = 0.
		if flank<1.174:
			backdrop.glow = 2.17
			backdrop.put(x,h+.056,z+.132,.27,.107,.746,HEAT)
			backdrop.glow = 0.
	backdrop.frame = Transform3D.IDENTITY
	for j in 17:
		var a := j*TAU/17.
		var r := 18.6+3.571*cos(j*7.9)
		var p := Vector3(r*cos(a),-6.693+1.967*sin(a*3.98),r*sin(a))
		if p.z>2. and absf(p.x)<12.: continue
		backdrop.frame = framing(p,.073*j,rng.randf_range(.378,1.183))
		for k in 16:
			var d := sqrt(k/16.)
			var h := rng.randf_range(1.091,2.967)*(1.465-d)
			var x := d*cos(k*2.399)
			var z := d*sin(k*2.399)
			backdrop.put(x,-h*.5,z,.486,h,.472,BASALT.lerp(STEEL,rng.randf()))
			if k%4==1:
				backdrop.glow = 1.111
				backdrop.put(x,-h,z,.151,.655,.139,ORE)
				backdrop.put(x,.173,z,.161,.341,.151,ORE)
				backdrop.glow = 0.
	backdrop.frame = Transform3D.IDENTITY

func _service_lines() -> void:
	# Narrow feed pipes below the roadway carry ore across the two hot
	# faults. Their clearance, material and width differ from the lane.
	for seam: Vector2 in [Vector2(-6.639,.036),Vector2(1.18,1.716)]:
		var frame := framing(Vector3(seam.x,-.16,seam.y),0.)
		blocks.frame = frame
		for s: float in [-1.,1.]:
			blocks.put(0,-.103,s*.24,2.693,.187,.149,BRONZE)
			blocks.put(0,.046,s*.236,2.682,.087,.137,COPPER)
			blocks.put(s*.766,-.091,0,.267,.281,.863,STEEL)
			blocks.put(s*.776,.109,0,.239,.241,.502,BRONZE)
			blocks.glow = 1.162
			blocks.put(s*.776,.269,0,.142,.103,.162,LAMP)
			blocks.glow = 0.
		blocks.put(0,-.048,.01,2.783,.076,.419,BASALT)
		blocks.put(0,.051,0,.537,.153,.731,COPPER)
		blocks.frame = frame*framing(Vector3(0,-.284,.232),0)
		_rim(.109,.32,.116,.069,GILT,10)
		for j in 4:
			blocks.put(0,0,.124,.067,.794,.078,COPPER,Basis(Vector3.BACK,j*.7854))
		blocks.put(0,0,.222,.137,.154,.127,BASALT)
	# Brace the drill frame. A small loading jib carries blue ore above
	# the outermost pier rather than over the playable part of the forge.
	blocks.frame = framing(Vector3(8.527,2.12,-9.631),.199)
	blocks.put(0,.123,0,.971,.411,1.391,STEEL)
	blocks.put(0,.336,0,1.071,.139,1.496,GILT)
	blocks.put(0,.959,0,.347,1.671,.397,BRONZE)
	blocks.put(0,1.037,.21,.168,1.17,.123,COPPER)
	blocks.put(0,1.711,0,.534,.271,.561,GILT)
	blocks.beam(Vector3(.197,1.647,0),Vector3(-1.679,2.129,0),.186,.231,BASALT)
	blocks.beam(Vector3(0,1.024,0),Vector3(-1.28,1.986,0),.13,.142,BRONZE)
	blocks.put(-1.61,2.031,0,.254,.289,.244,COPPER)
	blocks.put(-1.59,1.558,0,.052,1.013,.061,STEEL)
	blocks.put(-1.59,.901,0,.49,.337,.471,BRONZE)
	blocks.put(-1.59,1.103,0,.517,.096,.52,GILT)
	_ore(Vector3(-1.584,1.098,0),.391)
	blocks.frame = Transform3D.IDENTITY
	# Vent stacks and narrow clusters of raw azurite at the lower ledges.
	for p: Vector4 in [Vector4(-14.56,-1.044,5.91,.83),Vector4(-10.25,-2.861,8.89,.66),
			Vector4(-6.82,-3.327,9.836,.569),Vector4(3.76,-3.726,10.209,.66),
			Vector4(9.91,-2.677,8.72,.911),Vector4(14.86,-1.16,5.93,.74)]:
		var position := Vector3(p.x,p.y,p.z)
		var frame := framing(position,.19*signf(p.x),p.w)
		blocks.frame = frame
		for j in 6:
			var h := rng.randf_range(.793,2.167)
			var stone := BASALT.lerp(STEEL,rng.randf()*.82)
			var x := cos(j*2.399)*.553
			var z := sin(j*2.399)*.526-.351
			blocks.put(x,-h*.5,z,.713,h,.726,stone)
			blocks.put(x,-.031,z,.747,.107,.739,Color("557073"))
		_ore(Vector3(.089,.031,0),.979)
		blocks.frame = Transform3D.IDENTITY
