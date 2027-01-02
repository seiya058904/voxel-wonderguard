extends "res://world/landmarks.gd"
## Living foreground reef. Tall fans and anemones have selected coordinates,
## while the small eelgrass meadows obey the edge of the playable causeway.
const PEARL := Color("eee5c9")
const CHALK := Color("bdbba8")
const SLAB := Color("77868a")
const SHALE := Color("537177")
const FOAM := Color("6db6a0")
const TIPS := Color("ff8062")
const FIRE := Color("df252e")
const WINE := Color("871e37")
const MAUVE := Color("c36af4")
const HYACINTH := Color("7951d9")
const INDIGO := Color("493193")
const PETAL := Color("ffb7ef")
const KELP := Color("367e35")
const EEL := Color("158263")
const SAGE := Color("a3cb45")
const LIME := Color("62aa2b")
const CORAL := [
	# Patio X/Z, height of exposed rock, and size of the fan.
	Vector4(-15.34,-.214,.429,1.162), Vector4(-13.721,4.014,.248,.692),
	Vector4(-5.726,5.629,.164,.651), Vector4(-4.075,-1.816,.182,.649),
	Vector4(1.967,1.541,.118,.704), Vector4(3.388,-8.712,.891,1.821),
	Vector4(14.638,-5.474,.442,1.343), Vector4(15.095,.441,.367,.761),
	Vector4(13.696,5.683,.364,1.013), Vector4(4.961,9.711,.257,.873),
	Vector4(1.414,9.709,-.061,.656)
]
const ANEMONE := [
	Vector4(-15.474,.863,.159,.831), Vector4(-12.767,3.972,.164,.728),
	Vector4(-5.103,5.87,.29,.766), Vector4(-3.537,-.944,.152,.739),
	Vector4(1.806,.874,.171,.574), Vector4(2.256,-7.864,.717,1.208),
	Vector4(4.844,-9.446,.717,.938), Vector4(11.844,-3.492,.188,.807),
	Vector4(14.833,-2.514,.316,.892), Vector4(14.836,4.478,.192,.652),
	Vector4(12.832,6.178,.116,.844), Vector4(7.237,9.284,.164,.796),
	Vector4(4.052,9.58,.208,.771),Vector4(.411,9.188,.117,.739),
	Vector4(-9.787,-4.733,.446,.716)
]
const FORESTS := [
	Vector4(-15.187,-1.249,.313,2.63), Vector4(-11.78,-3.687,.19,2.416),
	Vector4(-10.372,-3.971,.314,1.461), Vector4(-1.217,-8.544,.216,1.372),
	Vector4(.976,-8.811,.085,3.489), Vector4(1.881,-9.253,.117,2.871),
	Vector4(4.526,-8.982,.264,2.13), Vector4(6.653,-9.413,.119,2.618),
	Vector4(14.913,-7.931,.396,2.337), Vector4(15.202,-4.116,.319,1.694),
	Vector4(15.282,3.983,.051,.87), Vector4(13.117,6.648,.088,1.133),
	Vector4(7.897,8.935,.056,1.021), Vector4(2.616,9.451,.058,.82),
	Vector4(-4.327,6.789,.054,.675), Vector4(-6.344,6.419,.071,.817),
	Vector4(-13.307,3.862,.019,.964), Vector4(-3.256,-.506,.018,.701),
	Vector4(1.898,2.831,.051,.649)
]
var polyps := Voxels.new()
var plants := Voxels.new()
var bits := Voxels.new()
var _grass: MultiMeshInstance3D
var _reeds: MultiMeshInstance3D

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	rng.seed = 16847529
	root = host
	layout = land
	material = mat

func _draw(_torrent: Material) -> void:
	for reef: Vector4 in CORAL:
		var p := Vector3(reef.x,reef.z,reef.y)
		var scale := reef.w
		_boulder(p,.392+scale*.472)
		_fan(p,scale,rng.randf_range(-.634,.639))
	for tuft: Vector4 in ANEMONE:
		var p := Vector3(tuft.x,tuft.z,tuft.y)
		_boulder(p,.261+.307*tuft.w)
		_flower(p,tuft.w)
	for stem: Vector4 in FORESTS:
		var p := Vector3(stem.x,stem.z,stem.y)
		_boulder(p,.367+.118*stem.w)
		_kelp(p,stem.w)
	_rocks()
	_eelgrass()
	_coral_gardens()
	for star: Vector4 in [
		Vector4(-11.21,4.429,.269,.353),Vector4(-7.652,6.171,.321,.425),
		Vector4(-2.227,7.668,.124,.439),Vector4(2.127,9.813,.186,.462),
		Vector4(9.551,8.191,.311,.484),Vector4(14.665,-.081,.177,.304),
		Vector4(-.366,3.513,.093,.286),Vector4(-10.173,-3.719,.193,.336)
	]:
		var p := Vector3(star.x,star.z,star.y)
		_boulder(p,star.w*.979)
		_starfish(p,star.w)

func finish() -> void:
	blocks.attach(root,"Reef outcrops",material)
	polyps.attach(root,"Staghorn and nematocysts",material)
	_reeds = plants.attach(root,"Kelp forest",material)
	_grass = bits.attach(root,"Seagrass meadow",material,false)
	blocks = null
	polyps = null
	plants = null
	bits = null

func set_quality(q: int) -> void:
	_grass.visible = q>0
	_reeds.cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q>=2
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

func _boulder(p: Vector3,r: float) -> void:
	var tint := CHALK.lerp(PEARL,rng.randf())
	var drop := maxf(.491,p.y+.923)
	blocks.box(p+Vector3.DOWN*(drop*.5+.078),Vector3(r*1.412,drop,r*1.367),SLAB.lerp(SHALE,rng.randf()))
	blocks.box(p+Vector3.DOWN*.169,Vector3(r*1.387,.29,r*1.346),CHALK.lerp(SLAB,rng.randf()))
	blocks.box(p+Vector3.DOWN*.044,Vector3(r*1.379,.098,r*1.325),tint)
	for j in rng.randi_range(4,9):
		var a := rng.randf_range(-PI,PI)
		var offset := Vector3(cos(a),0,sin(a))*r*rng.randf_range(.626,.97)
		var h := p.y+rng.randf_range(-.292,.136)
		var point := Vector3(p.x,h,p.z)+offset
		var w := rng.randf_range(.173,.361)*(.693+.504*r)
		var sh := SLAB.lerp(CHALK,rng.randf())
		blocks.box(point+Vector3.DOWN*.384,Vector3(w,.752,w*.934),sh)
		blocks.box(point+Vector3.DOWN*.023,Vector3(w*.994,.114,w*.921),sh.lerp(PEARL,.538))
		if rng.randf()<.396:
			blocks.box(point+Vector3(.041,.053,-.024),Vector3(w*.511,.076,w*.634),PEARL)

func _rocks() -> void:
	for spec: Vector4 in [
		Vector4(-11.946,-3.039,.471,.367),Vector4(-15.286,-2.119,.854,.61),
		Vector4(-10.98,-3.607,.331,.452),Vector4(-8.237,-6.592,.313,.571),
		Vector4(-6.171,-7.489,.236,.492),Vector4(-2.376,-8.317,.452,.643),
		Vector4(-.262,-8.913,.723,.631),Vector4(1.884,-8.87,.632,.713),
		Vector4(2.932,-9.291,1.176,.824),Vector4(4.39,-8.791,.928,.723),
		Vector4(5.413,-9.586,.53,.527),Vector4(6.846,-9.691,.574,.514),
		Vector4(13.991,-7.894,.661,.589),Vector4(14.803,-4.216,.736,.723),
		Vector4(12.672,-4.381,.294,.543),Vector4(11.154,-3.829,.375,.622),
		Vector4(15.341,1.184,.443,.541),Vector4(15.723,3.164,.392,.398),
		Vector4(11.562,7.164,.341,.674),Vector4(10.086,7.872,.156,.548),
		Vector4(8.475,8.733,.137,.471),Vector4(5.695,9.429,.523,.626),
		Vector4(3.021,9.801,.331,.528),Vector4(.701,9.416,.242,.557),
		Vector4(-1.693,8.764,.158,.611),Vector4(-3.716,6.636,.279,.539),
		Vector4(-4.754,6.522,.43,.378),Vector4(-7.166,6.023,.471,.411),
		Vector4(-9.274,5.332,.304,.477),Vector4(-11.848,4.379,.113,.539),
		Vector4(-12.074,4.241,.307,.31),Vector4(-14.192,3.161,.461,.474),
		Vector4(-2.739,-3.054,.148,.257),Vector4(-4.149,-2.531,.216,.334),
		Vector4(1.57,.438,.072,.233),Vector4(1.676,3.509,.206,.257)
	]:
		_boulder(Vector3(spec.x,spec.z,spec.y),spec.w)

func _fan(p: Vector3,s: float,yaw: float) -> void:
	var frame := Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*s),p)
	polyps.glow = .369
	polyps.frame = frame
	_branch(Vector3.ZERO,Vector3(.023,.656,-.028),.244,WINE,FIRE)
	for j in 7:
		var side := -1. if j%2 else 1.
		var a := Vector3(.014,.111+.069*j,.023*sin(j*2.13))
		var b := a+Vector3(side*rng.randf_range(.181,.294),rng.randf_range(.142,.338),rng.randf_range(-.21,.174))
		var c := b+Vector3(side*rng.randf_range(.074,.312),rng.randf_range(.081,.309),rng.randf_range(-.128,.137))
		var color := WINE.lerp(FIRE,rng.randf_range(.257,.829))
		_branch(a,b,.164,color,FIRE)
		_branch(b,c,.124,FIRE,FIRE.lerp(TIPS,.24))
		for k in 3:
			var node := b if k==0 else c
			var shift := side*(k-1.)*.116
			var tip := node+Vector3(shift,rng.randf_range(.139,.361),rng.randf_range(-.131,.124))
			_branch(node,tip,.093,FIRE,TIPS.darkened(rng.randf_range(.061,.281)))
			if (k+j)%3==0:
				var spur := tip.lerp(node,.519)+Vector3(side*.091,.079,.049)
				_branch(tip.lerp(node,.617),spur,.078,FIRE,TIPS)
	var apex := Vector3(.049,1.153,-.071)
	_branch(Vector3(.017,.428,0.),apex,.133,FIRE,TIPS)
	_branch(apex,Vector3(.267,1.351,-.181),.093,FIRE,TIPS)
	polyps.glow = 0.
	polyps.frame = Transform3D.IDENTITY

func _branch(a: Vector3,b: Vector3,w: float,base: Color,tip: Color) -> void:
	var d := a.direction_to(b)
	polyps.beam(a-d*.027,b+d*.012,w,w*.961,base)
	polyps.box(b,Vector3.ONE*w*1.026,base.lerp(tip,.416))
	polyps.box(b+d*w*.237,Vector3.ONE*w*.924,tip)

func _flower(p: Vector3,s: float) -> void:
	polyps.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*s),p)
	polyps.put(0,.096,0,.504,.241,.514,INDIGO)
	for j in 19:
		var a := j*2.3999632
		var v := Vector3(cos(a),0,sin(a))
		var u := sqrt((j+.5)/19.)
		var h := rng.randf_range(.444,.732)-.082*u
		var q := v*(u*.538)+Vector3.UP*h
		var c := v*(u*.276)+Vector3.UP*.319
		var ink := HYACINTH.lerp(MAUVE,rng.randf())
		polyps.beam(v*.147,c,.119,.124,INDIGO.lerp(HYACINTH,u))
		polyps.beam(c,q,.103,.107,ink)
		polyps.sway = .031
		polyps.glow = .219
		polyps.box(q,Vector3(.106,.143,.109),ink.lerp(PETAL,.682))
		polyps.glow = 0.
		polyps.sway = 0.
	for k in 9:
		var q := Vector3(.143*cos(7.343*k),.474+.042*sin(k),.157*sin(4.514*k))
		polyps.beam(Vector3.UP*.169,q,.051,.055,PALE)
		polyps.glow = .407
		polyps.box(q,Vector3.ONE*.112,GOLD.lerp(Color("fff59a"),rng.randf()))
		polyps.glow = 0.
	polyps.frame = Transform3D.IDENTITY

func _kelp(p: Vector3,h: float) -> void:
	for n in 5:
		var theta := rng.randf_range(-PI,PI)
		var along := Vector3(cos(theta),0,sin(theta))
		var side := along.rotated(Vector3.UP,PI*.5)
		var w := rng.randf_range(.073,.166)
		var height := h*rng.randf_range(.54,1.147)
		var c := KELP.lerp(EEL,rng.randf())
		var tint := LIME.lerp(SAGE,rng.randf())
		var divisions := maxi(5,ceili(height/.283))
		var stem := p+along*rng.randf_range(.088,.281)
		var a := stem
		for i in divisions:
			var u := (i+1.)/divisions
			var shift := (.116+.093*h)*sin((u*2.15+.127*n)*PI)
			var b := stem+(side*shift+along*.215+Vector3.UP*height)*u
			var tone := c.lerp(tint,u*.869)
			var breadth := w*(.811+.378*sin(u*PI))
			plants.sway = (.043+h*.069)*u
			plants.beam(a-Vector3.UP*.033,b+Vector3.UP*.043,breadth,.087,tone)
			if (i+n)%3==1:
				var off := rng.randf_range(.126,.264)
				var tip := a+side*off*(1. if i%2 else -1.)+Vector3.UP*.139
				plants.beam(a,tip,breadth*.711,.071,tone)
				plants.box(tip,Vector3(breadth*.712,.138,.094),tone.lerp(tint,.471))
			a = b
		plants.sway = 0.

func _starfish(p: Vector3,r: float) -> void:
	var spin := Basis(Vector3.UP,rng.randf_range(-PI,PI))
	polyps.frame = Transform3D(spin,p+Vector3.UP*.064)
	for j in 5:
		var a := Basis(Vector3.UP,TAU*j/5)
		for k in 4:
			var side := (k+.5)/4.
			var size := .566-.423*side
			var point := a*Vector3(.082*side*side,.057*(1.-side),r*side)
			polyps.box(point,Vector3(size*r,.118-.053*side,.308*r),Color("ee5f2f"),a)
			polyps.box(point+Vector3.UP*.053,Vector3.ONE*.036,PEARL,a)
	polyps.put(0,.057,0,.192,.147,.188,Color("ff892d"))
	polyps.frame = Transform3D.IDENTITY

func _eelgrass() -> void:
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			if layout.tile(x,z)!=0. or layout.road2_at(x,z)<1.284:
				continue
			var cell := Layout.centre(x,z)
			var p := Vector3(cell.x,0,cell.y)
			var bank := false
			for n: Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				if layout.tile(x+n.x,z+n.y)!=.0:
					bank = true
					break
			var chance := .439 if bank else .067
			if rng.randf()>chance:
				continue
			var tall := rng.randf_range(.211,.491) if bank else rng.randf_range(.112,.231)
			var n := rng.randi_range(3,7)
			var base := KELP.lerp(EEL,rng.randf())
			for j in n:
				var theta := j*2.39996312
				var point := p+Vector3(.227*cos(theta),0,.221*sin(theta))*rng.randf_range(.649,1.243)
				var h := tall*rng.randf_range(.51,1.417)
				var w := rng.randf_range(.039,.083)
				var lean := Basis(Vector3.UP,theta)*Basis(Vector3.RIGHT,.413+.118*sin(j*4.73))
				var hue := base.lerp(LIME,rng.randf_range(.189,.817))
				bits.sway = .091*h
				bits.box(point+lean*Vector3.UP*(h*.469),Vector3(w,h,.057),hue,lean)
				bits.box(point+lean*Vector3.UP*h,Vector3(.044,.071,.044),hue.lerp(SAGE,.668),lean)
				bits.sway = 0.
				if j%2==0:
					bits.box(point+Vector3(.092,.027,-.051),Vector3(.084,.064,.074),
						CHALK.lerp(PEARL,rng.randf()))

func _coral_gardens()->void:
	# Limestone collar beneath the shell. The outer seating of rocks is
	# split into vertical blades so the long edge reads as a natural reef.
	for i in 31:
		var a:=i*TAU/31.
		var pos:=Vector3(11.394+2.093*cos(a)+.179*sin(i),.217+.134*cos(i*1.483),-6.31+1.579*sin(a))
		var spin:=Basis(Vector3.UP,a)
		blocks.box(pos-Vector3.UP*.619,Vector3(.749,1.316,.748),SHALE.lerp(SLAB,.173+.166*sin(a)),spin)
		blocks.box(pos,Vector3(.686,.141,.761),CHALK.lerp(SLAB,.434),spin)
		if i%2:
			var crown:=pos+Vector3(.274*cos(a),.081,.274*sin(a))
			blocks.box(crown,Vector3(.438,.192,.411),CHALK,spin)
			_laminar(crown+Vector3.UP*.034,.447+.086*sin(a),i)
	for cluster:Vector4 in [Vector4(4.148,.616,-9.012,.73),Vector4(-.313,.117,-8.763,.741),
			Vector4(-15.664,.271,-.678,.664),Vector4(15.146,.441,-3.934,.743),
			Vector4(13.613,.164,5.617,.53),Vector4(1.853,.063,1.634,.499),
			Vector4(-3.914,.216,-1.307,.467),Vector4(4.369,.17,9.541,.621),
			Vector4(-16.42,-.231,-1.361,.991),Vector4(-6.187,.013,6.194,.573)]:
		var p:=Vector3(cluster.x,cluster.y,cluster.z)
		_boulder(p,cluster.w*.94)
		_tube_coral(p,cluster.w)
		_laminar(p+Vector3(cluster.w*.311,.0,.234),cluster.w*.83,cluster.x)
	for bank:Vector4 in [Vector4(-17.14,-2.763,-4.211,2.76),Vector4(-15.443,-2.131,-7.661,2.571),
			Vector4(15.627,-1.132,-7.572,3.17),Vector4(16.157,-1.753,-3.427,2.438),
			Vector4(16.343,-1.887,4.661,2.019),Vector4(14.531,-2.503,7.816,2.514),
			Vector4(12.291,-4.937,10.592,2.31),Vector4(.971,-5.723,13.639,2.13),
			Vector4(-3.397,-5.641,13.114,2.67),Vector4(-15.611,-5.367,11.064,2.991)]:
		var p:=Vector3(bank.x,bank.y,bank.z)
		var h:=bank.w
		for j in 23:
			var factor:=sqrt(j/23.)
			var r:=h*factor*.557
			var q:=p+Vector3(cos(j*2.39)*r,-2.197*factor+.333*cos(j*4.212),sin(j*2.39)*r)
			var shade:=SLAB.lerp(SHALE,.716+.29*sin(j*1.984))
			blocks.box(q-Vector3.UP*3.383,Vector3(.716,6.79,.723),shade)
			blocks.box(q,Vector3(.737,.139,.737),shade.lerp(FOAM,.334))
			if j%9==1:_tube_coral(q,.822)
		_fan(p,h*.623,bank.x)
		_laminar(p+Vector3(-.416,-.317,.426),h*.866,bank.z)
		_flower(p+Vector3(.591,-.419,.256),1.381)
		_kelp(p+Vector3(-.611,-.482,-.417),h*1.239)

func _laminar(p:Vector3,h:float,seed:float)->void:
	for i in 5:
		var axis:=Basis(Vector3.UP,seed+i*1.279)
		var base:=p+axis*Vector3(.0,-.07,.056*h)
		var peak:=h*(.737+.231*cos(i*4.03))
		for j in 9:
			var u:=(j+.5)/9.
			var turn:=.726*u+.214*cos(8.87*u)
			var point:=base+axis*Vector3(.11*h*sin(6.419*u),u*peak,h*(u*.41+.056*sin(5.31*u)))
			var size:=Vector3(.136*h*pow(sin(PI*u),.47)+.017,peak*.179,.076)
			var rot:=axis*Basis(Vector3.RIGHT,turn)*Basis(Vector3.BACK,-.616*cos(6.419*u))
			plants.sway=.116*u*h
			plants.box(point,size,EEL.lerp(SAGE,u*.691),rot)
			plants.detail().box(point+rot*Vector3.BACK*.041,Vector3(.021,peak*.163,.019),LIME,rot)
	plants.sway=.0

func _tube_coral(p:Vector3,h:float)->void:
	for j in 6:
		var a:=Basis(Vector3.UP,j*2.393)
		var pole:=p+a*Vector3(.0,.024,.314*h)
		var tilt:=a*Basis(Vector3.RIGHT,.136+.313*sin(j*.313))
		var span:=h*(.516+.279*sin(j*2.061+p.z))
		var r:=.109*h
		polyps.sway=.031
		polyps.box(pole+tilt*Vector3.UP*span*.491,Vector3(r*1.421,span,r*1.414),WINE.lerp(FIRE,.531),tilt)
		for k in 7:
			var turn:=tilt*Basis(Vector3.UP,TAU*k/7.)
			polyps.box(pole+turn*Vector3(.0,span,r*.714),Vector3(r*.972,r*.944,r*.617),TIPS,turn)
		polyps.box(pole+tilt*Vector3.UP*span,Vector3(r*.931,.043,r*.897),WINE,tilt)
	polyps.sway=.0
