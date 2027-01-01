extends "res://world/frontier.gd"
## Letters travel by whale. The mailbag travels with the rib cage, while
## the tail, flukes, pectoral fins and signal pennant move about local joints.
const LEMON := Color("ffcc43")
const CREAM := Color("eabd83")
const SKY := Color("37c3d7")
const SEA := Color("107ca8")
const NAVY := Color("153c66")
const DEEP := Color("16345b")
const FOAM := Color("fff4d6")
const PAPAYA := Color("ffab52")
const CORAL := Color("f14337")
const SCARLET := Color("b32731")
const CLOUD := Color("d6eafd")
const CANVAS := Color("fff1ca")
const HAZEL := Color("b06432")
const WING := Color("f6fbff")
var whale: Node3D
var tail: Array[Node3D] = []
var fins: Array[Node3D] = []
var airships: Array[Node3D] = []
var propellers: Array[Node3D] = []
var wind: Node3D
var dispatch: Node3D
var satchel_wings: Array[Node3D] = []

func _draw(ground: Material) -> void:
	terraces(ground,Color("429e82"),Color("94cf77"),Color("7896ad"),Color("444c8b"),1.38)
	villages()
	_whale()
	_station()
	_light()
	_balloon(SCARLET,LEMON)
	_balloon(NAVY,SKY)
	_outriggers()
	for i in range(4,layout.props.size()):
		var p := layout.props[i]
		var base := Vector3(p.x,0,p.y)
		var h := .907*p.z
		blocks.frame = framing(base+Vector3(.178,0,-.051)*p.z,.178*sin(i*2.14),h)
		blocks.put(0,.414,0,.989,.826,.918,HAZEL)
		for j in 4:
			blocks.put(0,.139+j*.171,.469,.981,.05,.042,HONEY)
		for s:float in [-1.,1.]:
			blocks.put(s*.328,.418,0,.096,.894,.989,BARK)
		_letter(Vector3(0,.548,.506),.45,false)
		blocks.frame = Transform3D.IDENTITY
		crate(base+Vector3(.787,0,.282)*p.z,h*.423,-.19)
		_postbox(base+Vector3(-.628,0,.166)*p.z,h,-.181*sin(i))
	_shipping()
	_grass()

func _postbox(base: Vector3,size: float,yaw: float) -> void:
	blocks.frame = framing(base,yaw,size)
	disk(Vector3.UP*.106,.414,.196,NAVY,8)
	disk(Vector3.UP*.214,.34,.084,GOLD,8)
	blocks.put(0,.432,0,.216,.461,.256,HAZEL)
	blocks.put(0,.904,0,.674,.781,.548,CORAL)
	blocks.put(0,1.171,0,.772,.131,.662,SCARLET)
	blocks.put(0,1.297,0,.581,.143,.589,CORAL)
	blocks.put(0,1.043,.286,.483,.082,.041,DEEP)
	blocks.put(0,1.099,.324,.522,.043,.101,GOLD)
	_letter(Vector3(0,.782,.293),.313,false)
	blocks.put(.371,1.263,0,.064,.517,.091,HAZEL)
	blocks.put(.46,1.479,0,.212,.156,.069,LEMON)
	blocks.frame = Transform3D.IDENTITY

func _shipping() -> void:
	# A letter leaves the roof sign, flutters beside the whale and slips
	# into its satchel. The hinge blocks are parented to the envelope.
	var saved := blocks
	blocks = Voxels.new()
	_letter(Vector3.ZERO,.691,false)
	dispatch = blocks.attach(root,"Flying dispatch",material,false)
	for s:float in [-1.,1.]:
		var wing := Voxels.new()
		for i in 4:
			wing.put((.136+i*.118)*s,.193-i*.096,0,.647-i*.163,.123,.064,WING)
			wing.put((.409+i*.035)*s,.181-i*.096,0,.071,.121,.071,LEMON if i==0 else CLOUD)
		var joint := wing.attach(dispatch,"Winged envelope",material,false)
		joint.position = Vector3(.417*s,0,0)
		satchel_wings.append(joint)
	blocks = saved

func _outriggers() -> void:
	# Three ducted propellers support the quays. The bearing and nacelle
	# stay fixed to the stone while the separate varnished blades turn.
	for p: Vector3 in [Vector3(-10.31,-1.71,6.638),Vector3(.13,-1.88,7.123),Vector3(9.61,-1.79,7.02)]:
		var size := 1.23 if absf(p.x)<2. else .89
		var frame := framing(p,.088*sin(p.x),size)
		blocks.frame = frame
		blocks.put(0,.044,-.547,2.341,1.499,1.343,NAVY)
		for s:float in [-1.,1.]:
			blocks.put(s*1.38,.43,-.459,.233,1.56,.486,HAZEL,Basis(Vector3.BACK,-.49*s))
			blocks.put(s*1.61,.899,-.461,.39,.21,.555,GOLD)
			blocks.beam(Vector3(s*1.09,-.566,-.231),Vector3(s*1.713,.813,-.501),.154,.166,BARK)
			blocks.beam(Vector3(s*1.66,.611,-.557),Vector3(s*2.524,.036,.114),.046,.049,GOLD)
			for j in 3:
				var angle := Basis(Vector3.BACK,s*(.061+.074*j))
				blocks.put(s*(1.676+.161*j),-.386+.246*j,.14,1.369+.277*j,.28,.147,FOAM,angle)
				blocks.put(s*(2.284+.282*j),-.339+.349*j,.146,.212,.211,.153,GOLD,angle)
		var motor := frame*Transform3D(Basis(Vector3.RIGHT,-.28),Vector3.ZERO)
		blocks.frame = motor*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
		disk(Vector3.ZERO,1.191,.417,DEEP,16)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*.21),1.221,.616,.113,HAZEL,16)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*.481),1.242,.146,.147,GOLD,16)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*.181),1.231,.186,.081,CORAL,16)
		var vane := Voxels.new()
		for j in 6:
			var axis := Basis(Vector3.BACK,j*TAU/6.)
			blocks.box(axis*Vector3(0,.554,1.157),Vector3(.092,.092,.078),FOAM,axis)
			vane.box(axis*Vector3(0,.589,0),Vector3(.217,.773,.09),HAZEL,axis)
			vane.box(axis*Vector3(.084,.613,.058),Vector3(.068,.72,.053),PAPAYA,axis)
			vane.box(axis*Vector3(0,.891,.072),Vector3(.239,.159,.071),FOAM,axis)
		vane.put(0,0,.131,.383,.389,.191,GOLD,Basis(Vector3.BACK,.786))
		vane.put(0,0,.253,.21,.21,.101,CORAL)
		var blade := vane.attach(root,"Air screw",material,false)
		blade.position = motor*Vector3(0,0,.332)
		propellers.append(blade)
	blocks.frame = Transform3D.IDENTITY

func _grass() -> void:
	for j in 611:
		var ix := rng.randi_range(-29,29)
		var iz := rng.randi_range(-15,15)
		if layout.tile(ix,iz)!=0. or layout.road2_at(ix,iz)<1.11: continue
		var centre := Layout.centre(ix,iz)
		var hue := Color("47945d").lerp(Color("b3d556"),rng.randf())
		for k in range(-2,3):
			var q := Vector3(centre.x+.083*k,.064,centre.y+.068*sin(k*1.41))
			filigree.box(q,Vector3(.06,.106,.051),hue,Basis(Vector3.BACK,-k*.28))
			if k%2==0 and j%4==0: filigree.box(q+Vector3.UP*.067,Vector3(.087,.059,.077),WING)

func _border(p: Vector3,n: Vector3,_tint: Color,road2: float) -> void:
	var q := p+n*.127
	var d := rng.randf_range(.54,2.36)+.341*cos(p.z*1.79-p.x*.648)
	var rock := Color("32517f").lerp(Color("8ea1b4"),rng.randf())
	blocks.box(q-Vector3.UP*(.35+d*.5),Vector3(.498,d,.499),rock)
	blocks.box(q-Vector3.UP*.314,Vector3(.525,.396,.521),NAVY)
	blocks.box(q-Vector3.UP*.247,Vector3(.553,.071,.551),GOLD)
	blocks.box(q-Vector3.UP*.079,Vector3(.546,.141,.544),FOAM)
	if rng.randf()<.34:
		var pile := q+n*.204
		blocks.box(pile-Vector3.UP*(.143+d*.5),Vector3(.187,d,.189),HAZEL)
		blocks.box(pile-Vector3.UP*(.098+d*.7),Vector3(.226,.112,.224),GOLD)
		blocks.box(pile-Vector3.UP*.314,Vector3(.247,.117,.243),CORAL)
	if road2<1.512: return
	if rng.randf()<.266:
		blocks.box(q+Vector3.UP*.112,Vector3(.217,.237,.215),NAVY)
		blocks.box(q+Vector3.UP*.237,Vector3(.234,.117,.231),FOAM)
		blocks.box(q+Vector3.UP*.331,Vector3(.227,.093,.226),CORAL)
	else:
		var c := Color("06a484").lerp(Color("bacf32"),rng.randf())
		blocks.box(q+Vector3.UP*.073,Vector3(.284,.147,.291),c)
		for k in 5:
			var flower := q+Vector3(.176*cos(k*2.35),.181,.146*sin(k*2.35))
			filigree.box(flower,Vector3(.119,.143,.121),c.lightened(.131))
			if k%3==0: filigree.box(flower+Vector3.UP*.116,Vector3(.076,.071,.086),FOAM)

func _letter(at: Vector3,scale: float,winged: bool) -> void:
	var prev := blocks.frame
	blocks.frame = prev*framing(at,0,scale)
	blocks.put(0,0,0,1.279,.781,.137,FOAM)
	blocks.put(0,-.392,0,1.284,.063,.161,CREAM)
	for s: float in [-1.,1.]:
		blocks.beam(Vector3(s*.598,.343,.077),Vector3(0,-.061,.077),.096,.087,CORAL)
		blocks.beam(Vector3(s*.602,-.327,.086),Vector3(s*.181,.036,.086),.036,.057,CREAM)
		if winged:
			for j in 3:
				var rot := Basis(Vector3.BACK,s*(.12+.16*j))
				blocks.put(s*(.819+.055*j),.016+j*.176,0,.564+j*.093,.191,.136,WING,rot)
				blocks.put(s*(1.023+.119*j),.071+j*.231,0,.129,.173,.143,CLOUD,rot)
	blocks.put(0,-.049,.162,.164,.171,.084,GOLD,Basis(Vector3.BACK,.785))
	blocks.frame = prev

func _station() -> void:
	gatehouse(Vector3(-11.74,0,-1.622),1.045,FOAM,SCARLET)
	var pivot := framing(Vector3(-12.74,0,-4.49),.411)
	blocks.frame = pivot
	blocks.put(0,1.018,0,3.72,2.061,2.43,CANVAS)
	blocks.put(0,.222,0,3.88,.411,2.58,STONE)
	for s:float in [-1.,1.]:
		blocks.put(s*1.832,1.21,0,.143,1.97,2.503,HAZEL)
		blocks.put(s*1.939,1.067,0,.085,.684,.54,NAVY)
		blocks.put(s*1.282,1.095,1.243,.659,.809,.125,SEA)
		blocks.put(s*1.282,1.095,1.311,.071,.846,.096,FOAM)
		blocks.put(s*1.282,1.095,1.311,.707,.055,.098,FOAM)
		blocks.put(s*1.282,.656,1.388,.808,.113,.272,HAZEL)
		for j in 8:
			var x := (.5+j)*.264
			var h := 3.091-x*.521
			blocks.put(s*x,(2.0+h)*.5,0,.272,maxf(h-1.973,.061),2.339,FOAM)
			blocks.put(s*x,h,0,.279,.195,2.837,SCARLET if j%2 else CORAL)
			blocks.put(s*x,h+.102,1.372,.279,.058,.197,PAPAYA)
	blocks.put(0,.946,1.264,1.308,1.611,.164,NAVY)
	for j in 9:
		var stripe := SCARLET if j%2 else FOAM
		blocks.put((j-4)*.182,1.821,1.563,.187,.14,.766,stripe,Basis(Vector3.RIGHT,.39))
		blocks.put((j-4)*.182,1.603,1.907,.181,.207,.116,stripe)
	blocks.put(0,2.401,1.242,.811,.772,.113,NAVY)
	blocks.put(0,2.403,1.323,.679,.643,.113,FOAM)
	blocks.put(0,2.482,1.389,.043,.217,.056,DEEP)
	blocks.put(.084,2.402,1.389,.213,.049,.057,DEEP)
	blocks.put(0,3.276,0,.124,1.413,.126,GOLD)
	_letter(Vector3(0,3.794,0),1.211,true)
	for x: float in [-1.273,1.273]:
		blocks.put(x,.708,1.387,.816,.166,.233,BARK)
		for k in 6:
			blocks.put(x-.331+k*.127,.913,1.413,.121,.224,.14,Color("63a934"))
			blocks.put(x-.331+k*.127,1.035,1.411,.112,.088,.136,PAPAYA if k%2 else CORAL)
	for j in 3:
		blocks.put(0,.331-.104*j,1.481+.194*j,1.626,.113,.23,FOAM)
	blocks.frame = Transform3D.IDENTITY
	grove(Vector3(-14.1,0,-6.41),.778,[SEA,Color("509b49"),Color("9fc243")])

func _light() -> void:
	var base := Vector3(12.887,0,-5.84)
	blocks.frame = framing(base,-.1)
	for i in 7:
		disk(Vector3.UP*(.263+.469*i),1.08-.082*i,.484,FOAM if i%2 else CORAL,12)
	disk(Vector3.UP*3.311,.95,.17,NAVY)
	disk(Vector3.UP*3.44,.819,.108,GOLD)
	for j in 12:
		var turn := Basis(Vector3.UP,j*TAU/12.)
		blocks.box(turn*Vector3(0,3.537,.918),Vector3(.061,.43,.063),NAVY,turn)
		blocks.box(turn*Vector3(0,3.721,.918),Vector3(.504,.056,.074),GOLD,turn)
		if j%3==0:
			blocks.box(turn*Vector3(0,1.743,.889),Vector3(.276,.44,.077),NAVY,turn)
			blocks.box(turn*Vector3(0,1.743,.933),Vector3(.173,.315,.072),LEMON,turn)
	blocks.put(0,.486,1.041,.47,.891,.141,NAVY)
	blocks.put(0,.681,1.124,.309,.313,.047,SKY)
	blocks.glow = 1.821
	disk(Vector3.UP*3.794,.554,.674,Color("ffda59"))
	blocks.glow = 0.
	for j in 8:
		var a := j*TAU/8.
		blocks.put(.59*sin(a),3.78,.59*cos(a),.105,.784,.096,NAVY)
	for i in 4: disk(Vector3.UP*(4.136+i*.139),.943-i*.172,.149,SCARLET)
	blocks.put(0,4.886,0,.079,1.376,.083,GOLD)
	blocks.frame = Transform3D.IDENTITY
	var flag := Voxels.new()
	for k in 7:
		flag.put(.166*k,.027*sin(k),.072*sin(.861*k),.186,.423-.107*maxi(0,k-4),.077,CORAL)
	wind = flag.attach(root,"Landing pennant",material)
	wind.position = base+Vector3.UP*5.242
	accent(base+Vector3(0,3.75,.75),2.14,3.767,LAMP,1)

func _whale() -> void:
	var saved := blocks
	blocks = Voxels.new()
	for i in range(-11,12):
		var x := i*.192
		var taper := sqrt(1.-pow(x/2.284,2.))
		var width := (1.346+x*.129)*taper
		var level := -.16*x
		for k in range(-7,8):
			var z := k*.184
			if absf(z)>width: continue
			var h := sqrt(maxf(.01,1.-z*z/(width*width)))*taper
			var top := snappedf(1.408*h,.172)
			var below := snappedf(1.181*h,.16)
			var tint := SEA.lerp(SKY,.45+.064*(7-abs(k))+.075*cos(i*7.91+k))
			blocks.put(x,level+top*.5-.059,z,.201,top+.31,.189,tint)
			blocks.put(x,level-below*.5-.261,z,.202,below+.139,.189,FOAM)
	# Tapered cheek, scalloped belly and glazed catchlights.
	for side:float in [-1.,1.]:
		blocks.put(1.334,.044,side*1.236,.416,.445,.252,DEEP)
		blocks.put(1.427,.148,side*1.374,.139,.109,.047,WING)
		blocks.put(.904,-.18,side*1.364,.327,.179,.159,Color("fa878e"))
		blocks.put(-.616,.247,side*1.244,1.642,1.096,.36,BARK)
		blocks.put(-.616,.33,side*1.398,1.437,.823,.141,HAZEL)
		blocks.put(-.616,.631,side*1.463,1.523,.397,.112,HONEY)
		blocks.frame = framing(Vector3(-.607,.383,side*1.566),0 if side>0 else PI)
		_letter(Vector3.ZERO,.729,false)
		blocks.frame = Transform3D.IDENTITY
		for j in 2:
			var bx := .016-j*1.253
			blocks.put(bx,.97,side*1.199,.181,.821,.156,BARK)
			blocks.put(bx,1.296,side*.96,.181,.157,.591,HAZEL)
			blocks.put(bx,1.089,side*1.284,.268,.267,.076,GOLD)
	for j in range(-3,4):
		blocks.put(2.171,-.44,j*.181,.181,.135,.194,FOAM)
	blocks.put(2.267,-.543,0,.082,.112,1.116,NAVY)
	blocks.put(-.287,1.434,0,1.831,.231,1.831,BARK)
	blocks.put(-.285,1.641,0,1.063,.327,1.129,SCARLET)
	blocks.put(-.284,1.914,0,.882,.249,.971,FOAM)
	blocks.put(-.284,2.113,0,1.072,.141,1.164,SCARLET)
	for s:float in [-1.,1.]:
		for j in range(-2,3):
			blocks.put(-.28+.197*j,1.599,.617*s,.071,.371,.067,GOLD)
			blocks.put(-.28+.197*j,1.769,.617*s,.228,.06,.083,HAZEL)
		blocks.put(-.284+.372*s,2.456,.322,.077,.539,.074,NAVY)
		blocks.put(-.284+.372*s,2.456,-.322,.077,.539,.074,NAVY)
		blocks.put(-.284+.531*s,1.277,0,.184,.259,1.868,HAZEL)
	blocks.glow = 1.06
	blocks.put(-.284,2.44,0,.679,.581,.719,LEMON)
	blocks.glow = 0.
	blocks.put(-.284,2.814,0,.931,.177,.943,CORAL)
	blocks.put(-.284,2.961,0,.721,.136,.788,SCARLET)
	blocks.put(-.284,3.061,0,.269,.168,.281,GOLD)
	whale = blocks.attach(root,"Whale courier",material,false)
	var parent := whale
	for j in 3:
		var part := Voxels.new()
		var r := .653-.123*j
		for k in 3:
			var x := -.246*k
			part.put(x,.038*k,0,.298,r*1.18,r*1.737,SKY)
			part.put(x,.038*k-.676*r,0,.304,.312*r,1.34*r,WING)
		if j==2:
			for s:float in [-1.,1.]:
				for i in 5:
					part.put(-.417-.11*i,.144+.054*i,s*.242*i,.823-i*.074,.249,.278,FOAM)
		var joint := part.attach(parent,"Tail joint",material,false)
		joint.position = Vector3(-1.847,.279,0) if j==0 else Vector3(-.526,.089,0)
		parent = joint
		tail.append(joint)
	for s:float in [-1.,1.]:
		var fin := Voxels.new()
		for i in 6:
			fin.put(-.091*i,0,.222*i*s,.741-.061*i,.247,.241,FOAM if i>1 else SKY)
		var flipper := fin.attach(whale,"Pectoral fin",material,false)
		flipper.position = Vector3(.786,-.638,s*1.119)
		fins.append(flipper)
	blocks = saved

func _balloon(silk: Color,gore: Color) -> void:
	var saved := blocks
	blocks = Voxels.new()
	disk(Vector3.UP*.217,.367,.466,HAZEL,8)
	_letter(Vector3(0,.264,.371),.413,false)
	for j in 12:
		var axis := Basis(Vector3.UP,j*TAU/12.)
		blocks.frame = Transform3D(axis,Vector3.ZERO)
		if j%3==0: blocks.beam(Vector3(0,.362,.306),Vector3(0,1.166,.59),.044,.047,BARK)
		for i in 11:
			var arc := (i+1.)*PI/12.
			var r := sin(arc)*.973
			blocks.put(0,2.192-1.141*cos(arc),r,.548*r,.32,.159,gore if j%3==0 else silk)
	blocks.frame = Transform3D.IDENTITY
	disk(Vector3.UP*3.352,.384,.136,GOLD)
	airships.append(blocks.attach(root,"Parcel balloon",material,false))
	blocks = saved

func animate(t: float) -> void:
	super.animate(t)
	var turn := -.531+.136*sin(t*.491)
	var origin := Vector3(-4.697+2.53*sin(t*.297),.841+.254*cos(t*.971),-9.269+.406*sin(t*.783))
	var pose := Basis(Vector3.UP,turn)*Basis(Vector3.BACK,.074+.09*sin(t*1.168))
	whale.transform = Transform3D(pose.scaled(Vector3.ONE*1.146),origin)
	if dispatch:
		var u := fposmod(t*.173,1.)
		var start := Vector3(-12.282,3.83,-4.57)
		var bag := whale.transform*Vector3(-.645,1.102,1.621)
		var p := start.lerp(bag,u)+Vector3(.213*cos(11.*u),.824*sin(PI*u),-2.287*sin(PI*u))
		var size := .021+smoothstep(.0,.107,u)*(1.-smoothstep(.892,.999,u))
		dispatch.transform = framing(p,-.142+.21*sin(u*7.1),size)
		var angle := .178+.61*sin(t*18.1)
		satchel_wings[0].rotation.z = -angle
		satchel_wings[1].rotation.z = angle
	for j in tail.size(): tail[j].rotation.z = -.189+.164*cos(t*2.133-.615*j)
	for j in fins.size(): fins[j].rotation.x = (2.*j-1.)*(.217+.399*sin(t*1.68))
	for j in airships.size():
		var c := t*.297+j*3.
		var pos := Vector3(16.11-32.5*j+.82*cos(c),-1.92+1.1*sin(c*1.247),-3.37-5.471*j+.439*cos(c))
		airships[j].transform = Transform3D(Basis(Vector3.BACK,.136*sin(c)),pos)
	wind.rotation.y = .23*sin(3.*t)
	for j in propellers.size():
		var pos := propellers[j].position
		var axis := Basis(Vector3.UP,.088*sin(pos.x))*Basis(Vector3.RIGHT,-.28)
		propellers[j].basis = (axis*Basis(Vector3.BACK,t*(3.43+.39*j))).scaled(Vector3.ONE*(1.23 if j==1 else .89))
