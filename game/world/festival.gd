extends "res://world/atelier.gd"
## A lantern festival held in a stationary garden atop a living cloud carp.
const Streams := preload("res://world/streams.gd")
const Body := preload("res://world/carp_body.gd")
const Ground := preload("res://world/ground.gdshader")
const Stream := preload("res://world/water.gdshader")
const PINE := Color("147167")
const JADE := Color("269177")
const MINT := Color("58a551")
const YEW := Color("386120")
const TEA := Color("86b122")
const LIME := Color("acc921")
const IVORY := Color("ffedd4")
const EMBER := Color("ef431a")
const VERMILION := Color("c91b17")
const CINNABAR := Color("9c181a")
const DARK := Color("471c1c")
const CAP := Color("27314d")
const SKY := Color("284c84")
const GLINT := Color("ffe58a")
const SOFT := Color("ffb7ca")
const PINK := Color("f2779a")
const PURPLE := Color("c62a60")
const MORTAR := Color("6b6462")
const CHALK := Color("b0a798")
var ground := ShaderMaterial.new()
var brook := ShaderMaterial.new()
var fish := Body.new()
var drives: Array[MultiMeshInstance3D] = []
var sockets: Array[Transform3D] = []
var rates := PackedFloat32Array()
var _bell_arch: MultiMeshInstance3D
var _bell_socket := Transform3D.IDENTITY
var breeze := ShaderMaterial.new()
var banners := Voxels.new()
var petals := Voxels.new()
var blossoms: Voxels
var pollen: Voxels
var _pollen: MultiMeshInstance3D
var petals_mat := ShaderMaterial.new()
var spray_mat := ShaderMaterial.new()
var spray := Voxels.new()
var _spray_node: MultiMeshInstance3D
var _flowers: MultiMeshInstance3D
var _leaves: MultiMeshInstance3D

func _draw(torrent: Material) -> void:
	ground.shader = Ground
	ground.set_shader_parameter("biome",6)
	brook.shader = Stream
	brook.render_priority = -40
	fish.build(root)
	_meadow(torrent)
	_gates()
	_surrounds(torrent)
	_procession()
	_garden()
	_folding_fans()
	spray_mat.shader = preload("res://world/spray.gdshader")
	_spray_node = spray.attach(root,"Scented spray",spray_mat,false)
	_spray_node.extra_cull_margin = 2.47
	spray = null

func _folding_fans() -> void:
	# Folded paper caught in alternating light and shadow, with a painted
	# sun crossing all the pleats. The pivots fasten to the garden rim.
	for fan: Vector4 in [Vector4(-8.37,7.932,-.23,.876),Vector4(-3.48,8.944,-.11,1.141),
		Vector4(1.83,9.119,.13,1.014),Vector4(5.524,8.245,.326,.806)]:
		var face := Basis(Vector3.UP,fan.z)*Basis(Vector3.RIGHT,-.38)
		blocks.frame = Transform3D(face.scaled(Vector3.ONE*fan.w),Vector3(fan.x,-.224,fan.y))
		blocks.put(0,.021,-.263,.216,.273,.717,DARK)
		var color := VERMILION if fan.x<0 else SKY
		for i in range(-6,7):
			var rot := Basis(Vector3.BACK,i*.168)
			var crease := rot*Basis(Vector3.UP,.346 if i%2 else -.346)
			var tint := color if i%2 else color.lightened(.147)
			blocks.box(rot*Vector3.UP*.347,Vector3(.048,.751,.064),HONEY,rot)
			blocks.box(rot*Vector3.UP*.723,Vector3(.177,.394,.061),tint,crease)
			blocks.box(rot*Vector3.UP*.922,Vector3(.182,.068,.079),GOLD,crease)
			blocks.box(rot*Vector3.UP*.536,Vector3(.123,.074,.086),IVORY,crease)
			if absi(i)<=1:
				var stripe := .286-.096*absi(i)
				blocks.box(rot*Vector3(0,.741,.039),Vector3(.147,stripe,.044),GLINT,crease)
		blocks.put(0,0,.053,.193,.197,.126,GOLD,Basis(Vector3.BACK,.785))
		blocks.put(0,0,.131,.103,.114,.058,CINNABAR)
		blocks.sway = .027
		blocks.put(0,-.233,.13,.08,.379,.085,VERMILION)
		blocks.put(0,-.375,.129,.109,.106,.109,GOLD)
		for s: float in [-1.,1.]:
			blocks.beam(Vector3(.042*s,-.4,.104),Vector3(.196*s,-.73,.177),.083,.079,CINNABAR)
			blocks.put(.196*s,-.761,.177,.094,.143,.109,GLINT)
			blocks.put(.186*s,-.943,.168,.127,.233,.141,VERMILION,Basis(Vector3.BACK,.123*s))
		blocks.glow = .81
		blocks.put(0,-.72,.213,.168,.213,.162,GOLD,Basis(Vector3.BACK,.785))
		blocks.glow = 0.
		blocks.sway = 0.
	blocks.frame = Transform3D.IDENTITY

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	rng.seed = 217423
	root = host
	layout = land
	material = mat

func animate(t: float) -> void:
	ground.set_shader_parameter("moment",t)
	brook.set_shader_parameter("moment",t)
	fish.animate(t)
	spray_mat.set_shader_parameter("moment",t)
	breeze.set_shader_parameter("moment",t)
	petals_mat.set_shader_parameter("moment",t)
	for i in drives.size():
		var drive := rates[i]
		var spin := t*drive
		if drive>0:
			spin += sin(t*1.517+.317*i)*.143*drive
		drives[i].transform = sockets[i]*Transform3D(Basis(Vector3.BACK,spin),Vector3.ZERO)
	if _bell_arch:
		var angle := sin(t*2.719)*(.127+.067*cos(.793*t))
		_bell_arch.transform = _bell_socket*Transform3D(Basis(Vector3.BACK,angle),Vector3.ZERO)

func set_quality(q: int) -> void:
	super.set_quality(q)
	brook.set_shader_parameter("detail",q)
	_spray_node.visible = q>0
	_leaves.visible = q>0
	if _pollen: _pollen.visible = q>0
	_flowers.cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q>=2
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

func _meadow(torrent: Material) -> void:
	var grass := Faces.new()
	var water := Faces.new()
	var curtains := Voxels.new()
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			var h := layout.tile(x,z)
			if h == Layout.VOID:
				continue
			var p := Layout.centre(x,z)
			var v := Vector3(p.x,0,p.y)
			if h == Layout.BED:
				water.top(v+Vector3.DOWN*.069,.503,.503,Color.WHITE)
				if layout.tile(x,z+1)==Layout.VOID:
					# The lip clears the carp's broad flank even as the wind tosses the spray.
					var reach := 7.851
					var run := reach-v.z-.25
					var canal := Vector3(v.x,-.069,reach-run*.5)
					water.top(canal,.503,run+.002,Color.WHITE)
					blocks.box(canal+Vector3.DOWN*.141,Vector3(.502,.219,run+.114),Color("237fa7"))
					Streams.waterfall(curtains,spray,Vector3(p.x,-.058,reach),.501,-7.263,true)
				continue
			var wave := .36*sin(p.x*.66+cos(p.y*.91))+.131*cos(p.y*.68+.424*p.x)
			var shade := .541+wave+rng.randf_range(-.133,.116)
			var lawn := Color("53943b").lerp(Color("bbce42"),clampf(shade,0,1))
			var dew := .147+smoothstep(.656,1.61,sin(p.y*.47-p.x*.864)+cos(p.x*.272+p.y*.972))*.327
			lawn = lawn.lerp(Color("699e56"),dew)
			var path := 1.0-smoothstep(.826,1.672,layout.road2_at(x,z))
			grass.top(v,.5,.5,lawn.lerp(YEW,path*.39),.021)
			for d: Vector2i in NEIGHBORS:
				if layout.tile(x+d.x,z+d.y) == 0.0:
					continue
				var axis := Vector3(d.x,0,d.y)
				var edge := v+axis*.221
				blocks.box(edge+Vector3.DOWN*.29,Vector3(.489,.552,.484),
					MORTAR.lerp(CHALK,rng.randf_range(.0,.55)))
				blocks.box(edge+Vector3.DOWN*.06,Vector3(.506,.117,.507),lawn.darkened(.21))
				blocks.box(edge+Vector3.DOWN*.482,Vector3(.523,.099,.519),GOLD)
	for side: float in [-1,1]:
		for i in 5:
			var p := Vector3(8.+side*.634,-.206,6.482+.301*i)
			blocks.box(p,Vector3(.284,.441,.296),MORTAR)
			blocks.box(p+Vector3.UP*.226,Vector3(.289,.097,.295),CHALK)
			blocks.box(p+Vector3.DOWN*.161,Vector3(.298,.076,.308),GOLD)
	grass.attach(root,"A meadow on the wind",ground)
	var mirror := water.attach(root,"Spring-fed pools",brook)
	mirror.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	curtains.attach(root,"Falling ribbons",torrent,false)

func _drive(moving: Voxels, socket: Transform3D, rate: float, label: String) -> void:
	var node := moving.attach(root,label,material)
	sockets.append(socket)
	drives.append(node)
	rates.append(rate)

func _lantern(p: Vector3, scale: float, yaw: float) -> void:
	var old := blocks.frame
	blocks.frame = old*Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),p)
	blocks.sway = .012
	blocks.put(0,.283,0,.048,.328,.049,DARK)
	blocks.put(0,.213,0,.228,.056,.226,GOLD)
	blocks.put(0,-.214,0,.221,.063,.217,BRASS)
	blocks.put(0,-.342,0,.071,.247,.078,VERMILION)
	blocks.put(0,-.301,0,.092,.051,.094,GOLD)
	for j in range(-2,3):
		var width := .333-.047*absf(j)
		blocks.sway = .019-.002*j
		blocks.glow = 1.73 if absf(j)<2 else .83
		blocks.put(0,j*.078,0,width,.081,width,Color("ff7817") if j else Color("ffb52b"))
		blocks.glow = 0
		for s: float in [-1.0,1.0]:
			blocks.put(s*width*.369,j*.078,0,.028,.082,width+.016,CINNABAR)
			blocks.put(0,j*.078,s*width*.369,width+.021,.082,.026,CINNABAR)
	blocks.glow = 1.061
	blocks.put(.013,0,.162,.067,.097,.021,GLINT,Basis(Vector3.BACK,PI*.25))
	blocks.glow = 0
	blocks.sway = 0
	blocks.frame = old

func _gates() -> void:
	var shrine := Transform3D(Basis(Vector3.UP,.369),Vector3(-13.637,0,-.764))
	blocks.frame = shrine
	for s: float in [-1,1]:
		_post(s*1.123,2.717,false)
		lantern(Vector3(s*1.546,.343,.461),1.112)
		blocks.put(s*1.531,.169,.462,.447,.34,.472,CHALK)
	blocks.put(0,1.914,0,3.317,.221,.247,CINNABAR)
	blocks.put(0,2.028,0,3.343,.067,.274,EMBER)
	blocks.put(0,2.271,0,.314,.491,.197,VERMILION)
	blocks.put(0,2.547,0,3.162,.299,.461,DARK)
	blocks.put(0,2.491,.07,3.506,.21,.433,EMBER)
	blocks.put(0,2.697,.07,3.643,.081,.572,GOLD)
	for s: float in [-1,1]:
		for j in 4:
			var p := Vector3(s*(1.227+.163*j),2.761+.027*j*j,0)
			blocks.box(p,Vector3(.196,.173,.536),CAP)
			blocks.box(p+Vector3.UP*.109,Vector3(.217,.066,.591),GOLD)
		blocks.put(s*1.814,2.976,0,.15,.294,.686,GLINT)
	blocks.put(0,2.767,0,2.572,.162,.543,CAP)
	blocks.put(0,2.873,0,2.543,.071,.573,GOLD)
	for j in 3:
		_lantern(Vector3(.617*(j-1),1.618,.064),.741,j*.317)
	blocks.frame = Transform3D(Basis(Vector3.UP,-1.243),Vector3(12.055,0,-1.384))
	# The last stones meet the bell dais. Both lamps stand clear of the arrival lane.
	blocks.put(0,-.047,-.129,1.819,.208,1.454,MORTAR)
	for j in 5:
		blocks.put((j-2)*.339,.064,-.115,.332,.079,1.318,IVORY.lerp(CHALK,.36+.032*j))
	blocks.put(0,.093,-.747,1.697,.082,.073,GOLD)
	for s: float in [-1.0,1.0]:
		_post(s*1.166,2.463,true)
		blocks.put(s*1.407,.166,.563,.533,.334,.548,MORTAR)
		blocks.put(s*1.407,.391,.563,.479,.119,.496,CHALK)
		lantern(Vector3(s*1.407,.449,.563),1.329)
	blocks.put(0,2.156,0,2.86,.26,.623,CINNABAR)
	blocks.put(0,2.274,0,2.927,.078,.666,GOLD)
	blocks.put(0,2.365,0,2.817,.163,.763,DARK)
	blocks.put(0,2.13,.327,1.249,.096,.09,GOLD)
	_roof(2.39,1.763,1.206,.866)
	blocks.put(0,3.279,0,1.727,.172,.247,DARK)
	blocks.put(0,3.368,0,1.782,.089,.292,GOLD)
	for s: float in [-1.0,1.0]:
		blocks.put(s*.86,3.492,0,.14,.308,.267,BRASS,Basis(Vector3.BACK,-.291*s))
		blocks.put(s*.932,3.628,0,.142,.205,.162,GOLD)
	for j in 16:
		var axis := Basis(Vector3.BACK,j*TAU/16)
		blocks.box(Vector3(0,3.157,.36)+axis*Vector3(0,.278,0),Vector3(.128,.069,.095),GOLD,axis)
	flat_star(Vector3(0,3.164,.428),.412,GLINT)
	_big_bell()
	blocks.frame = Transform3D.IDENTITY
	accent(Vector3(11.279,.861,-1.126),1.879,2.749,Color("ffc256"),2)

func _post(x: float,h: float,arch: bool) -> void:
	blocks.put(x,.097,0,.672,.192,.643,MORTAR)
	blocks.put(x,.246,0,.53,.118,.511,CHALK)
	blocks.put(x,.428,0,.397,.272,.394,DARK)
	blocks.put(x,h*.5,0,.296,h,.303,CINNABAR)
	blocks.put(x,h*.5,.154,.221,h*.796,.026,EMBER)
	for j: float in [.568,h-.434]:
		blocks.put(x,j,0,.372,.088,.357,BRASS)
		blocks.put(x,j+.058,0,.36,.063,.346,GOLD)
	blocks.put(x,h-.198,0,.46,.226,.439,VERMILION)
	blocks.put(x,h-.094,0,.503,.11,.514,GOLD)
	if arch:
		blocks.put(x,h-.226,.267,.109,.121,.097,GLINT,Basis(Vector3.BACK,PI*.25))
		blocks.put(x-signf(x)*.178,h-.469,0,.196,.648,.287,VERMILION,Basis(Vector3.BACK,-signf(x)*.813))

func _big_bell() -> void:
	_bell_socket = blocks.frame*Transform3D(Basis.IDENTITY,Vector3(0,2.169,0))
	var keep := blocks
	blocks = Voxels.new()
	blocks.put(0,-.157,0,.117,.364,.103,BRASS)
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,-.266,0)),.174,.135,.064,GOLD)
	for i in 9:
		var y := -.502-i*.101
		var r := [.265,.381,.443,.472,.499,.501,.526,.561,.649][i] as float
		var tint := BRASS if i in [2,6] else GOLD
		disk(Vector3(0,y,0),r,.106,tint,16)
		if i in [2,6,8]:
			tube(Transform3D(Basis.IDENTITY,Vector3(0,y-.016,0)),r+.049,.069,.077,GLINT,16)
	tube(Transform3D(Basis.IDENTITY,Vector3(0,-1.396,0)),.638,.111,.128,BRASS,16)
	blocks.put(0,-1.403,0,.109,.29,.162,DARK)
	disk(Vector3(0,-1.564,0),.151,.148,GOLD)
	for i in 8:
		var a := Basis(Vector3.UP,i*TAU/8)
		var p := a*Vector3(0,-.919,.497)
		blocks.box(p,Vector3(.178,.173,.091),BRASS,a*Basis(Vector3.BACK,.783))
		blocks.box(p+a*Vector3(0,0,.047),Vector3(.111,.106,.047),GLINT,a*Basis(Vector3.BACK,.783))
	_bell_arch = blocks.attach(root,"The wish bell",material)
	blocks = keep

func _roof(y: float, width: float, depth: float, rise: float) -> void:
	# The rounded corners sweep up from a broad low eave. Each tile has
	# a green barrel rib and a paler cap. The ends finish in gold shoes.
	var frame := blocks.frame
	for side in 4:
		blocks.frame = frame*Transform3D(Basis(Vector3.UP,side*PI*.5),Vector3.ZERO)
		var w := width if side%2==0 else depth
		var d := depth if side%2==0 else width
		var diagonal := Vector3.ZERO
		for row in 7:
			var t := row/7.0
			var count := ceili(2*w*(1.0-t)/.171)
			var tile := (1.0-t)*w*2/count
			var curve := t*t*rise*.638+t*rise*.362
			for i in count:
				var u := (i+.5)/count*2.0-1.0
				var corner := pow(absf(u),3.116)*pow(1.0-t,2.859)
				var p := Vector3((1.0-t)*w*u,y+curve+corner*.34,(1.0-t)*d)
				var pitch := Basis(Vector3.RIGHT,.176+.579*t)
				var c := PINE.lerp(JADE,rng.randf())
				blocks.box(p,Vector3(tile+.017,.181,d*.194),c,pitch)
				blocks.box(p+Vector3(.0,.093,.026),Vector3(.077,.053,d*.193),c.lightened(.102),pitch)
				if row==0:
					blocks.box(p+Vector3(0,-.119,0),Vector3(tile+.018,.158,.232),DARK)
					blocks.box(p+Vector3(0,-.088,.112),Vector3(tile+.012,.053,.061),GOLD)
					blocks.box(p+Vector3(0,.017,.152),Vector3(.066,.081,.056),BRASS)
			var tip := Vector3((1-t)*w,y+curve+.34*pow(1.0-t,2.859),(1-t)*d)
			var seam := tip+Vector3.UP*.068
			if row:
				blocks.beam(diagonal,seam,.208,.164,PINE)
				blocks.beam(diagonal+Vector3.UP*.079,seam+Vector3.UP*.079,.107,.073,GOLD)
			diagonal = seam
			blocks.box(seam,Vector3(.157,.183,.161),GOLD)
		var corner := Vector3(w,y+.52,d)
		blocks.box(corner,Vector3(.129,.233,.114),BRASS)
		blocks.beam(corner+Vector3.DOWN*.116,corner+Vector3(-.081,-.154,-.086),.18,.178,GOLD)
		blocks.box(corner+Vector3.UP*.132,Vector3(.166,.133,.137),GOLD)
	blocks.frame = frame
	blocks.put(0,y+rise-.162,0,width*.506,.254,depth*.611,PINE)
	blocks.put(0,y+rise-.014,0,.284,.169,.287,JADE)
	blocks.put(0,y+rise+.101,0,.209,.127,.217,GOLD)

func _surrounds(torrent: Material) -> void:
	# Three open-sided tea houses flank the central waterwheel.
	for village: Vector4 in [
		Vector4(-10.481,-5.467,.837,.041),Vector4(.114,-7.244,.956,-.249),
		Vector4(7.929,-5.614,.971,-.484)
	]:
		_teahouse(Vector3(village.x,0,village.y),village.z,village.w)
	_stalls()
	_tea_gate()
	var base := Vector3(-2.044,1.197,-5.991)
	var axis := Basis(Vector3.UP,-.551)
	_mill(base,axis,1.317)
	_mill(base+axis*Vector3(1.056,-.48,.725),axis,.679)
	blocks.put(-2.113,.253,-6.433,2.561,.491,1.063,MORTAR)
	var run := Voxels.new()
	Streams.waterfall(run,spray,Vector3(-2.219,1.027,-5.12),.836,.19,false)
	Streams.waterfall(run,spray,Vector3(-2.016,.287,-4.089),.956,-.163,false)
	blocks.put(-2.236,.441,-5.261,1.13,.912,.679,CHALK)
	blocks.put(-2.308,.163,-4.659,1.17,.361,.967,MORTAR)
	for i in 6:
		blocks.put(-2.568+i*.128,.266,-4.578,.149,.086,1.218,Color("5ad3e9"))
	blocks.put(-2.207,.981,-5.33,.873,.091,.719,Color("6acaf4"))
	run.attach(root,"Mill race",torrent)
	fence(Vector3(-8.134,0,7.117),Vector3(-5.104,0,7.85),4,true)
	fence(Vector3(4.321,0,-7.726),Vector3(6.203,0,-7.184),3,true)
	fence(Vector3(-12.337,0,-3.062),Vector3(-11.76,0,-4.357),2,true)

func _teahouse(p: Vector3,size: float,yaw: float) -> void:
	blocks.frame = Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),p)
	blocks.put(0,.091,0,2.157,.194,1.936,CHALK)
	blocks.put(0,.224,0,2.063,.129,1.866,DARK)
	blocks.put(0,.317,0,1.981,.061,1.831,WOOD)
	blocks.put(0,.098,1.039,1.253,.204,.29,STONE)
	blocks.put(0,.194,.933,1.069,.219,.191,CHALK)
	blocks.put(0,.93,0,1.364,1.233,1.328,OAK)
	blocks.glow = 1.879
	blocks.put(0,1.093,0,1.422,.676,1.367,Color("ffb95d"))
	blocks.glow = 0
	for s: float in [-1,1]:
		for k: float in [-1,1]:
			blocks.put(s*.839,.912,k*.713,.167,1.357,.166,WOOD)
			blocks.put(s*.839,.426,k*.713,.228,.158,.209,DARK)
			blocks.put(s*.839,1.411,k*.713,.211,.181,.23,VERMILION)
			blocks.put(s*.839,1.515,k*.713,.356,.102,.281,GOLD)
		for j in 7:
			var tint := BARK if j%3==0 else WOOD
			blocks.put((j-3)*.229,1.088,s*.704,.042,.688,.049,tint)
			blocks.put(s*.719,1.088,(j-3)*.23,.048,.694,.037,tint)
		for h in [.767,1.17,1.379]:
			blocks.put(0,h,s*.712,1.531,.056,.046,BARK)
			blocks.put(s*.733,h,0,.04,.055,1.431,BARK)
		_lantern(Vector3(s*.941,1.169,.891),.577,s*.487)
	blocks.put(0,.677,0,1.474,.123,1.47,BARK)
	blocks.put(0,1.398,.804,.689,.19,.118,DARK)
	for j in 3:
		blocks.put((j-1)*.169,1.398,.878,.093,.08,.056,GOLD,Basis(Vector3.BACK,.796))
	_roof(1.606,1.34,1.133,.631)
	if absf(p.x)<.5:
		# Behind the water wheels a second storey breaks the line of the ridge.
		var anchor := blocks.frame
		var seed_state := rng.state
		blocks.frame = anchor*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.863),Vector3(0,2.024,0))
		blocks.put(0,.193,0,1.594,.257,1.442,DARK)
		blocks.put(0,.763,0,1.213,1.189,1.123,VERMILION)
		blocks.glow = 1.638
		blocks.put(0,.861,0,1.318,.714,1.192,Color("ff9e38"))
		blocks.glow = 0.
		for s: float in [-1,1]:
			blocks.put(0,.439,s*.641,1.703,.111,.123,GOLD)
			blocks.put(s*.688,.439,0,.121,.113,1.39,GOLD)
			for j in 7:
				blocks.put((j-3)*.231,.879,s*.619,.044,.841,.073,CINNABAR if j in [0,6] else DARK)
				blocks.put(s*.691,.879,(j-3)*.199,.068,.836,.058,CINNABAR if j in [0,6] else DARK)
			_lantern(Vector3(s*.869,.945,.769),.719,s*.561)
		_roof(1.252,1.27,1.146,.873)
		disk(Vector3(0,2.287,0),.164,.199,GOLD,8)
		disk(Vector3(0,2.468,0),.064,.361,BRASS,8)
		disk(Vector3(0,2.719,0),.119,.163,GOLD,8)
		blocks.frame = anchor
		rng.state = seed_state
	elif p.x>3.:
		# A plum-coloured shop curtain and a handrail under the low green eave.
		for j in 6:
			blocks.put((j-2.5)*.214,1.239,.881,.206,.269,.031,CINNABAR)
			blocks.put((j-2.5)*.214,1.14,.907,.181,.031,.026,GOLD)
		for s: float in [-1,1]:
			blocks.put(s*.728,.562,1.029,.115,.468,.103,WOOD)
			blocks.put(s*.832,.721,1.029,.332,.093,.11,HONEY)
	blocks.frame = Transform3D.IDENTITY
	accent(p+Vector3.UP*1.136,1.131,2.413,Color("ffc36b"),3)

func _stalls() -> void:
	# A parasol, tray of tea and low stools between the two houses.
	blocks.frame = Transform3D(Basis(Vector3.UP,-.269),Vector3(6.174,0,-6.496))
	blocks.put(0,.111,.019,1.51,.23,1.292,BARK)
	for i in 8:
		blocks.put((i-3.5)*.187,.219,0,.178,.072,1.293,WOOD if i%2 else OAK)
	blocks.put(.143,1.097,-.232,.068,1.814,.069,DARK)
	for i in 16:
		var yaw := Basis(Vector3.UP,TAU*i/16)
		for k in 4:
			var t := (k+.5)*.25
			var p := Vector3(.143,1.964,-.232)+yaw*Vector3(0,-.249*t*t,t*.873)
			var tint := EMBER if i%4==0 else IVORY
			var bend := yaw*Basis(Vector3.RIGHT,.604*t)
			blocks.box(p,Vector3(.356*t+.072,.076,.261),tint,bend)
			blocks.box(p+yaw*Vector3(.167*t,.019,0),Vector3(.023,.073,.259),GOLD,bend)
			if k==3:
				blocks.box(p+yaw*Vector3(0,-.085,.094),Vector3(.341,.057,.071),GOLD,yaw)
	blocks.put(.143,2.049,-.232,.116,.132,.123,GOLD,Basis(Vector3.UP,.762))
	blocks.put(0,.397,.146,.467,.301,.239,BARK)
	blocks.put(0,.541,.141,.978,.063,.413,DARK)
	blocks.put(0,.586,.141,.934,.067,.381,WOOD)
	for side: float in [-1,1]:
		blocks.put(side*.604,.363,.327,.241,.246,.249,WOOD)
		blocks.put(side*.604,.488,.327,.272,.074,.261,VERMILION)
		disk(Vector3(side*.264,.677,.176),.072,.103,IVORY,8)
		disk(Vector3(side*.264,.731,.176),.054,.019,TEA,8)
	disk(Vector3(.031,.709,.071),.126,.151,JADE,8)
	disk(Vector3(.031,.811,.071),.074,.057,GOLD,8)
	blocks.beam(Vector3(.094,.697,.087),Vector3(.219,.787,.099),.067,.067,JADE)
	for i in 10:
		var axis:=Basis(Vector3.BACK,i*PI/9)
		blocks.box(Vector3(-.078,.709,.072)+axis*Vector3(0,.089,0),Vector3(.041,.042,.048),BRASS,axis)
	for i in 17:
		blocks.sway=-3.11-i*.061
		blocks.glow=.143
		blocks.detail().put(-.018,.861,.071,.036,.057,.041,IVORY)
	blocks.sway=.0
	blocks.glow=.0
	blocks.frame = Transform3D.IDENTITY
	for c: Vector3 in [Vector3(-11.549,0,-4.398),Vector3(-9.312,0,-5.293),Vector3(8.986,0,-4.648)]:
		disk(c+Vector3.UP*.259,.282,.499,WOOD)
		disk(c+Vector3.UP*.526,.282,.061,HONEY)
		for y in [.107,.393]:
			tube(Transform3D(Basis.IDENTITY,c+Vector3.UP*y),.308,.073,.049,BRASS)
		for k in 3:
			blocks.box(c+Vector3(.151*(k-1),.563,0),Vector3(.143,.051,.497-.104*absf(k-1)),OAK)
		blocks.box(c+Vector3(0,.289,.279),Vector3(.181,.194,.023),IVORY,Basis(Vector3.BACK,.788))
		blocks.box(c+Vector3(0,.289,.301),Vector3(.083,.077,.041),VERMILION)

func _mill(p: Vector3,axis: Basis,size: float) -> void:
	var wheel := Voxels.new()
	for i in 16:
		var a := Basis(Vector3.BACK,i*TAU/16)
		wheel.frame = Transform3D(a,Vector3.ZERO)
		wheel.put(0,.938,0,.201,.088,.613,OAK)
		wheel.put(.112,.982,0,.039,.149,.583,HONEY)
		# Combed cypress scoops with forward spouts and clamped end plates.
		wheel.put(-.082,.996,0,.037,.163,.558,WOOD)
		wheel.put(-.013,.998,-.262,.181,.114,.041,BARK)
		for side: float in [-1.,1.]:
			wheel.put(.011,1.021,side*.236,.259,.037,.043,BRASS)
			wheel.put(0,.923,side*.32,.117,.202,.049,WOOD)
			wheel.detail().put(0,.966,side*.354,.057,.072,.029,GOLD)
			wheel.detail().put(.081,.877,side*.348,.048,.04,.037,GLINT)
		wheel.put(.015,.949,.346,.151,.063,.155,OAK)
		wheel.detail().put(.015,.971,.379,.174,.026,.113,BRASS)
		for s: float in [-1,1]:
			wheel.put(0,.842,s*.294,.349,.113,.09,WOOD)
			wheel.put(0,.877,s*.334,.344,.047,.031,HONEY)
			if i%2:
				continue
			wheel.put(0,.484,s*.262,.112,.781,.069,BARK)
			wheel.put(0,.806,s*.34,.123,.131,.079,BRASS)
			wheel.put(0,.807,s*.389,.045,.043,.021,GOLD)
		wheel.put(0,.181,0,.129,.127,.662,WOOD)
	wheel.frame = Transform3D.IDENTITY
	wheel.put(0,0,0,.16,.166,1.363,BARK)
	wheel.put(0,0,.37,.26,.264,.088,BRASS,Basis(Vector3.BACK,.786))
	wheel.put(0,0,.434,.201,.214,.077,GOLD)
	for i in 12:
		var turn:=Basis(Vector3.BACK,TAU*i/12)
		wheel.box(turn*Vector3(.0,.221,.366),Vector3(.135,.09,.073),HONEY,turn)
		wheel.box(turn*Vector3(.0,.197,.416),Vector3(.047,.067,.04),GOLD,turn)
	_drive(wheel,Transform3D(axis.scaled(Vector3.ONE*size),p),-.616/size,"River wheel")
	if size>1.:
		var saved:=blocks.frame
		blocks.frame=Transform3D(axis,p)
		for j in 25:
			var h:=j/24.
			var x:=-1.239+.061*sin(h*38.789)
			blocks.sway=-1.124-.618*h
			blocks.glow=.164
			blocks.detail().put(x,.413,.539,.059,.128+.027*(j%3),.057,IVORY if j%3==1 else Color("6adbff"))
		blocks.sway=.0
		blocks.glow=.0
		blocks.frame=saved
	for s: float in [-1,1]:
		var high := p+axis*Vector3(0,0,.537*s)*size
		blocks.box(high,Vector3(.288,.268,.23)*size,BRASS,axis)
		for dx: float in [-1,1]:
			var low := high+axis*Vector3(.478*dx*size,-p.y,0)
			blocks.beam(low,high,.131,.142,WOOD)

func _procession() -> void:
	breeze.shader = preload("res://world/festival_breeze.gdshader")
	var mast := Vector3(2.794,0,-7.776)
	_pole(mast,4.831)
	for i in 3:
		var scale := [1.038,.739,.489][i] as float
		var tip := mast+Vector3(0,4.262-.971*i,0)
		var hoop := tip+Vector3(.621,-.046,0)
		for s: float in [-1.0,1.0]:
			blocks.beam(tip,hoop+Vector3(0,s*.447*scale,0),.037,.029,BRASS)
		_streamer(hoop,scale,float(i)*1.18)
	# A narrow ceremonial pennant at the gate points along the prevailing wind.
	var start := Vector3(-14.239,0,-1.868)
	_pole(start,3.817)
	banners.frame = Transform3D(Basis(Vector3.UP,.173),start+Vector3(0,3.794,0))
	banners.gradient = 1.347
	for i in 24:
		var u := (i+.5)/24
		banners.sway = u
		var y := .218*sin(4.239*u+2.568)-.101
		var z := .189*sin(6.183*u)
		if i<15:
			banners.put(2.624*u,y,z,.133,.48,.061,VERMILION if i>3 else GOLD)
			banners.put(2.624*u,y+.22,z,.134,.061,.084,GLINT)
			banners.put(2.624*u,y-.212,z,.133,.048,.087,IVORY)
			if i>4 and i<12:
				banners.put(2.624*u,y,z+.033,.103,.089+.046*(3.5-absf(i-8)),.041,GOLD)
		else:
			for s: float in [-1,1]:
				banners.put(2.624*u,y+s*.222+.161*s*sin(8.431*u),z,.129,.149,.063,
					EMBER if s>0 else GLINT)
	banners.attach(root,"Carp streamers",breeze,false)
	banners = null
	var flags := [
		Vector3(-12.387,4.857,-4.091),Vector3(-7.836,2.719,-7.043),
		Vector3(-4.497,3.211,-8.296),Vector3(1.874,3.454,-8.143),
		mast+Vector3.UP*1.874,Vector3(6.357,2.941,-7.402),Vector3(10.102,3.157,-4.981)
	]
	for j in flags.size():
		var anchor: Vector3 = flags[j]
		if j not in [0,3,4,6]:
			_pole(Vector3(anchor.x,0,anchor.z),anchor.y+.19)
		if j==0:
			continue
		_garland(flags[j-1],anchor,.569 if j%3 else .781)
	for spinner: Vector4 in [
		Vector4(-12.387,4.857,-4.091,1.573),Vector4(-12.959,1.668,-3.891,.617),
		Vector4(1.874,3.454,-8.143,.748),Vector4(10.102,3.157,-4.981,.774),
		Vector4(-10.261,.861,6.563,.392),Vector4(-6.408,.768,7.223,.286)
	]:
		_pinwheel(Vector3(spinner.x,spinner.y,spinner.z),spinner.w)

func _pole(p: Vector3,h: float) -> void:
	blocks.box(p+Vector3.UP*h*.5,Vector3(.084,h,.086),WOOD)
	blocks.box(p+Vector3.UP*.231,Vector3(.171,.467,.174),BARK)
	blocks.box(p+Vector3.UP*.47,Vector3(.193,.081,.176),BRASS)
	blocks.box(p+Vector3.UP*h,Vector3(.137,.137,.141),GOLD)
	blocks.box(p+Vector3.UP*(h+.141),Vector3(.189,.138,.18),GOLD,Basis(Vector3.UP,.783))

func _streamer(tip: Vector3,size: float,phase: float) -> void:
	banners.frame = Transform3D(Basis(Vector3.UP,.037).scaled(Vector3.ONE*size),tip)
	banners.gradient = phase
	for i in 18:
		var u := i/17.0
		var radius := .449-.243*u+.063*sin(u*3.121)
		var x := i*.117
		var center := Vector3(x,-.249*u+.076*sin(u*5.781),.07*sin(u*4.917))
		banners.sway = .054+u*.653
		for j in 12:
			var a := Basis(Vector3.RIGHT,j*TAU/12)
			var tint := VERMILION if i<8 else EMBER
			if i in [0,1,3,9] or (i>9 and (i+j%2*2)%4==2):
				tint = IVORY
			if i in [0,2,8,17]:
				tint = GOLD
			banners.box(center+a*Vector3(0,radius,0),Vector3(.123,.072,radius*.538+.034),tint,a)
	for s: float in [-1,1]:
		banners.sway = .261
		banners.put(.643,.018,s*.451,.344,.336,.097,GLINT,Basis(Vector3.BACK,.763))
		banners.put(.643,.018,s*.483,.292,.294,.086,IVORY)
		banners.put(.613,.029,s*.534,.237,.236,.058,CAP)
		banners.put(.58,.094,s*.583,.06,.072,.051,IVORY)
		for k in 13:
			var t := k/12.0
			banners.sway = .716+.284*t
			var x := 2.071+t*1.327
			var y := -.269+s*(.158+t*.183+.074*cos(t*6.837))
			var z := -.058+.163*s*sin(t*4.573)
			banners.put(x,y,z,.14,.176,.098,EMBER if s>0 else IVORY)
			banners.put(x,y+.101,z,.14,.044,.116,GOLD)

func _garland(a: Vector3,b: Vector3,depth: float) -> void:
	var count := roundi(a.distance_to(b)/.628)
	var prev := a
	for i in range(1,count+1):
		var t := float(i)/count
		var hi := a.lerp(b,t)-Vector3.UP*(4.0*t*(1.0-t))*depth
		blocks.beam(prev,hi,.043,.034,DARK)
		if i<count:
			_lantern(hi+Vector3.DOWN*.279,.673+.093*sin(t*7.67),t)
		prev = hi

func _pinwheel(at: Vector3,size: float) -> void:
	var shaft := Vector3(at.x,0,at.z)
	_pole(shaft,at.y)
	var yaw := -.499+.272*cos(at.x)
	var axis := Basis(Vector3.UP,yaw)
	var spin := Voxels.new()
	for i in 6:
		var blade := Basis(Vector3.BACK,i*TAU/6)
		var tint := [EMBER,CAP,CINNABAR,EMBER,CAP,CINNABAR][i] as Color
		spin.frame = Transform3D(blade,Vector3.ZERO)
		for k in 7:
			var t := k/6.0
			var width := .132+.343*sin(t*PI)+.11*t
			var x := .113*t-.373*t*t
			var p := Vector3(x,.204+t*.75,.117*sin(PI*t))
			var bend := Basis(Vector3.UP,.681-.834*t)*Basis(Vector3.BACK,.664*t)
			spin.box(p,Vector3(width,.176,.067),tint,bend)
			spin.box(p+bend*Vector3(width*.497,0,.046),Vector3(.04,.164,.064),GOLD,bend)
			spin.box(p+bend*Vector3(-width*.446,0,.058),Vector3(.097,.162,.062),IVORY if i%2 else GLINT,bend)
			if k in [2,4,5]:
				spin.box(p+bend*Vector3(.03,.018,.054),Vector3(.049,.047,.041),GOLD,bend)
	spin.frame = Transform3D.IDENTITY
	spin.put(0,0,.141,.323,.332,.192,GOLD,Basis(Vector3.BACK,.784))
	spin.put(0,0,.24,.227,.242,.11,BRASS)
	spin.put(0,0,.291,.178,.172,.096,GLINT,Basis(Vector3.BACK,.784))
	var pivot := at+axis*Vector3(0,0,.114+.13*size)
	_drive(spin,Transform3D(axis.scaled(Vector3.ONE*size),pivot),1.946/maxf(size,.659),"Paper pinwheel")

func _garden() -> void:
	blossoms = Voxels.new()
	pollen = Voxels.new()
	petals_mat.shader = preload("res://world/drift.gdshader")
	_plum_tree(Vector3(-4.021,0,-7.413))
	_tea(Vector3(-7.344,0,-6.971),Vector3(1.991,1.293,1.142),3,.071)
	_tea(Vector3(4.208,0,-7.443),Vector3(1.714,1.237,.796),3,-.297)
	_tea(Vector3(5.258,0,7.243),Vector3(.849,.327,.276),1,.112)
	_stones()
	_banks()
	_wildbeds()
	_terrace()
	_flowers = blossoms.attach(root,"Flowering plum",material)
	_pollen = pollen.attach(root,"Plum stamens",material,false)
	blossoms = null
	pollen = null
	_leaves = petals.attach(root,"Plum petals in the wind",petals_mat,false)
	_leaves.extra_cull_margin = 3.517
	petals = null

func _plum_tree(p: Vector3) -> void:
	# Three large branches hold up one continuous, leaning canopy.
	var spine := [
		Vector3(-.333,.133,.087),Vector3(.071,.667,.043),
		Vector3(.179,1.211,-.071),Vector3(-.117,1.732,.078),
		Vector3(.132,2.11,.194),Vector3(.81,2.718,.123),
		Vector3(1.223,3.357,.139),Vector3(1.934,3.621,.124)
	]
	for j in range(1,spine.size()):
		var a: Vector3 = p+spine[j-1]
		var b: Vector3 = p+spine[j]
		var w := .54-.061*j
		_bough(a,b,w)
	for i in 7:
		var vec := Vector3(cos(TAU*i/7),0,sin(TAU*i/7))
		_bough(p+spine[1],p+vec*rng.randf_range(.349,.776)+Vector3.UP*.061,.192)
	for branch: Vector4 in [
		Vector4(-1.332,2.377,.571,3),Vector4(-1.864,2.812,.044,3),
		Vector4(-.671,2.517,-.394,4),Vector4(.678,2.731,-.694,5),
		Vector4(.732,3.067,.769,5),Vector4(1.877,3.423,.311,6),
		Vector4(1.146,3.747,-.485,6)
	]:
		var root_p: Vector3 = p+spine[int(branch.w)]
		var joint := p+Vector3(branch.x,branch.y,branch.z)
		_bough(root_p,root_p.lerp(joint,.633)+Vector3.DOWN*.113,.178)
		_bough(root_p.lerp(joint,.633)+Vector3.DOWN*.113,joint,.151)
		for j in 3:
			var yaw := TAU*j/3+branch.w
			var sprout := joint+Vector3(cos(yaw)*rng.randf_range(.51,.916),rng.randf_range(.14,.649),sin(yaw)*.512)
			_bough(joint,sprout,.082)
			_floret(sprout,rng.randf_range(.396,.698))
	_floret(p+spine[7],.849)
	_floret(p+Vector3(-2.473,2.649,.124),.544)
	_floret(p+Vector3(.069,3.146,.374),.519)
	_floret(p+Vector3(2.283,4.056,-.166),.564)
	_lantern(p+Vector3(-1.72,2.123,.711),.857,.147)
	_lantern(p+Vector3(.541,2.158,.92),.733,-.137)
	blocks.beam(p+Vector3(-1.72,2.219,.711),p+Vector3(-1.619,2.718,.433),.028,.028,WOOD)
	blocks.beam(p+Vector3(.541,2.31,.92),p+Vector3(.619,2.789,.589),.027,.031,WOOD)
	for j in 86:
		petals.sway = 1 if j%3 else 8
		petals.gradient = rng.randf()
		var position := p+Vector3(rng.randf_range(-3.251,3.176),rng.randf_range(2.267,4.64),rng.randf_range(-1.03,3.674))
		petals.box(position,Vector3(.104,.073,.064),PINK.lerp(IVORY,rng.randf()))

func _bough(a: Vector3,b: Vector3,width: float) -> void:
	blocks.beam(a,b,width,width,BARK)
	blocks.box(a,Vector3.ONE*(width*1.029),DARK)
	var rib := Vector3(-.279,.049,.423)*width
	blocks.beam(a+rib,b+rib,width*.297,width*.261,WOOD)

func _floret(p: Vector3,r: float) -> void:
	var n := 17 if r<.349 else 42
	var width := r*.347
	blossoms.sway = .014
	blossoms.box(p,Vector3(r*1.07,r*.721,r*.987),PURPLE)
	blossoms.box(p+Vector3.UP*.196*r,Vector3(r*.936,r*.696,r*1.261),PINK)
	for j in n:
		var h := (j+.5)/n*2.0-1.0
		var t := 2.399*j+1.43*p.z
		var u := sqrt(1.0-h*h)*rng.randf_range(.459,.817)
		var delta := Vector3(cos(t)*u*1.467,h*.559,sin(t)*u)
		var q := p+delta*r
		var tint := PURPLE.lerp(PINK,clampf(.735+h*.961+rng.randf_range(-.14,.287),0.0,1.0))
		tint = tint.lerp(SOFT,clampf(.187+h*.721+rng.randf_range(-.098,.096),0.0,1.0))
		var w := width*rng.randf_range(.751,1.481)
		blossoms.sway = .024+.019*(h+.983)
		# The body and every other petal define the silhouette. Batch
		# stamens and tiny overlapping caps without a second shadow cast.
		pollen.sway = blossoms.sway
		var sprig := pollen if j%2 else blossoms
		sprig.box(q,Vector3(w*1.117,w*.776,w),tint)
		if j%3==0 or h>.673:
			var fresh := SOFT.lerp(IVORY,rng.randf_range(.06,.818))
			sprig.box(q+delta*.17*r+Vector3.UP*.387*w,Vector3(w*.769,w*.661,w*.614),fresh)
		if j%5==2:
			var tuft := q+Vector3(0,.313*w,.543*w)
			pollen.box(tuft,Vector3(w*.864,w*.247,w*.313),IVORY)
			pollen.box(tuft,Vector3(w*.274,w*.843,w*.271),SOFT)
			pollen.box(tuft+Vector3.BACK*.143*w,Vector3.ONE*.203*w,GOLD)
	blossoms.sway = 0

func _tea(p: Vector3,radius: Vector3,tiers: int,yaw: float) -> void:
	var basis := Basis(Vector3.UP,yaw)
	var step := radius.y/tiers
	blocks.frame = Transform3D(basis,p)
	blossoms.frame = blocks.frame
	pollen.frame = blocks.frame
	for j in tiers:
		var s := 1.0-j*.216
		var rx := radius.x*s
		var rz := radius.z*s
		var y := j*step
		blocks.put(0,y+step*.41,0,rx*1.612,step*.882,rz*1.187,YEW)
		var n := maxi(12,ceili(12.5*(rx+rz)))
		var last := Vector3.ZERO
		for i in range(n+1):
			var a := i*TAU/n
			var o := Vector3(cos(a),0,sin(a))
			var point := Vector3(o.x*rx,y+.047,o.z*rz)
			if i:
				blocks.beam(last,point,.147,step*.589,WOOD if j else CHALK)
				blocks.beam(last+Vector3.UP*.101,point+Vector3.UP*.101,.149,.079,HONEY)
			last = point
			var hedge := point-o*.053+Vector3.UP*step*.48
			var w := rng.randf_range(.229,.317)
			blossoms.box(hedge,Vector3(w,step*.633,w),YEW)
			for k in 4:
				var tuft := hedge+Vector3(rng.randf_range(-.121,.116),step*rng.randf_range(.177,.446),rng.randf_range(-.09,.174))
				var leaf := MINT.lerp(LIME,rng.randf_range(.259,.919))
				blossoms.sway = .006
				pollen.sway = .006
				var sprig := pollen if k%2 else blossoms
				sprig.box(tuft,Vector3.ONE*rng.randf_range(.128,.191),leaf)
		blocks.put(0,y+step*.691,0,rx*1.268,.077,rz*1.28,TEA)
	blocks.frame = Transform3D.IDENTITY
	blossoms.frame = Transform3D.IDENTITY
	pollen.frame = Transform3D.IDENTITY
	blossoms.sway = 0

func _stones() -> void:
	for rock: Vector4 in [
		Vector4(-3.116,-4.719,.11,.389),Vector4(-2.929,-5.219,.31,.463),
		Vector4(-3.057,-5.829,.43,.456),Vector4(-2.748,-5.16,.37,.286),
		Vector4(-1.16,-4.931,.29,.34),Vector4(-1.164,-4.61,.149,.296),
		Vector4(-.809,-4.713,.127,.288),Vector4(-2.841,-3.615,.175,.22),
		Vector4(-2.516,-2.958,.087,.273),Vector4(-1.684,-2.941,.121,.221),
		Vector4(7.232,5.144,.091,.328),Vector4(6.949,5.652,.131,.397),
		Vector4(7.479,6.731,.092,.273),Vector4(8.812,5.087,.29,.412),
		Vector4(8.932,4.713,.127,.282),Vector4(8.658,4.491,.173,.257),
		Vector4(-13.975,2.937,.161,.341),Vector4(11.979,2.637,.184,.353)
	]:
		var p := Vector3(rock.x,rock.z,rock.y)
		var r := rock.w
		var size := Vector3(1.717,.988,1.723)*r
		blocks.box(p,size,MORTAR)
		blocks.box(p+Vector3.UP*r*.426,size*Vector3(.923,.399,.877),CHALK)
		for i in 5:
			var q := p+Vector3(rng.randf_range(-.638,.738),.687,rng.randf_range(-.681,.742))*r
			blossoms.box(q,Vector3.ONE*r*.319,MINT.lerp(LIME,rng.randf()))

func _banks() -> void:
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			if layout.tile(x,z)!=0.0 or layout.road2_at(x,z)<1.116:
				continue
			var p := Layout.centre(x,z)
			var rim := false
			for d: Vector2i in NEIGHBORS:
				if layout.tile(x+d.x,z+d.y)<0:
					rim = true
					break
			if not rim:
				continue
			var edge := Vector3(p.x,0,p.y)
			var lush := .497+.247*cos(p.x*1.697+p.y*.431)+.339*cos(p.x*.571-p.y*.617)
			if rng.randf()<.211:
				var stone := MORTAR.lerp(CHALK,rng.randf())
				blocks.box(edge+Vector3.UP*.061,Vector3(.489,.313,.351),stone)
				blocks.box(edge+Vector3.UP*.214,Vector3(.377,.098,.33),stone.lightened(.18))
			for j in maxi(2,ceili(lush*8.71)):
				var q := edge+Vector3(rng.randf_range(-.236,.237),.09*lush,rng.randf_range(-.249,.262))
				var color := YEW.lerp(TEA,rng.randf())
				var w := rng.randf_range(.161,.289)
				blossoms.box(q,Vector3(w,.157,w),color)
				blossoms.sway = .012
				blossoms.box(q+Vector3.UP*w*.458,Vector3(w*.75,.117,w*.813),color.lerp(LIME,.731))
				blossoms.sway = 0
				if j%3==0 and lush>.231:
					_flower(q+Vector3.UP*(w*.653),.074,PINK if j%2 else SOFT)
			if lush>.568 and rng.randf()<.39:
				var h := rng.randf_range(.171,.432)
				_floret(edge+Vector3.UP*h,h*.873)

func _flower(p: Vector3,w: float,tint: Color) -> void:
	var yaw := rng.randf()*PI
	blossoms.sway = .016
	for i in 4:
		var basis := Basis(Vector3.UP,yaw+PI*.5*i)
		blossoms.box(p+basis*Vector3(.867*w,0,0),Vector3(w,.719*w,w),tint,basis)
	blossoms.box(p+Vector3.UP*w*.289,Vector3(w,.827*w,w),GOLD)
	blossoms.sway = 0

func _wildbeds() -> void:
	for cluster: Vector3 in [
		Vector3(-12.433,5.397,.311),Vector3(-10.514,6.491,.398),
		Vector3(-7.438,7.376,.413),Vector3(-4.676,7.868,.449),
		Vector3(.633,7.863,.527),Vector3(5.716,7.118,.487),
		Vector3(7.059,6.668,.489),Vector3(8.873,5.127,.407),
		Vector3(12.394,2.676,.372),Vector3(12.607,-3.414,.738),
		Vector3(13.16,.416,.487),Vector3(9.419,-5.335,.573),
		Vector3(-12.416,-3.081,.578),Vector3(-11.039,-5.918,.644),
		Vector3(-4.057,-5.963,.649),Vector3(-2.913,-3.656,.411),
		Vector3(-1.231,-3.536,.416),Vector3(-2.667,-2.993,.358)
	]:
		var p := Vector3(cluster.x,0,cluster.y)
		for i in 5:
			var radius := cluster.z*rng.randf_range(.417,.947)
			var a := i*TAU/5.0
			var q := p+Vector3(.661*cos(a),0,.66*sin(a))*cluster.z
			blossoms.box(q+Vector3.UP*.146,Vector3(1.3,.728,1.289)*radius,YEW)
			_floret(q+Vector3.UP*radius*.994,radius*.819)
	for at: Vector2 in [
		Vector2(-11.246,-.276),Vector2(-6.776,-1.232),Vector2(-6.482,3.18),
		Vector2(-8.191,4.424),Vector2(-2.539,-1.283),Vector2(-1.237,1.588),
		Vector2(-2.117,6.312),Vector2(2.47,-2.371),Vector2(3.426,.733),
		Vector2(7.64,-2.141),Vector2(3.147,5.372),Vector2(8.137,1.092),
		Vector2(10.576,1.52),Vector2(-6.998,1.869)
	]:
		var count := rng.randi_range(1,5)
		var yaw := rng.randf_range(-.826,.739)
		var radius := rng.randf_range(.13,.268)
		var color := SOFT if count%2 else IVORY
		for j in rng.randi_range(12,23):
			var r := sqrt(j+.069)*radius
			var point := at+Vector2(cos(j*2.399),sin(j*2.399)*.57).rotated(yaw)*r
			if layout.surface(point)!=0.0 or layout.road_distance_squared(point)<1.067:
				continue
			var foot := Vector3(point.x,0,point.y)
			var leaf := MINT.lerp(LIME,rng.randf())
			blossoms.box(foot+Vector3.UP*.027,Vector3(rng.randf_range(.109,.196),.057,.078),leaf,Basis(Vector3.UP,j*2.421))
			if j<count:
				_flower(foot+Vector3.UP*.063,rng.randf_range(.061,.093),color if j%3 else PINK)

func _tea_gate() -> void:
	# A sheltered serving counter with trays, kettles and a low noren.
	var saved:=blocks.frame
	blocks.frame=framing(Vector3(-12.159,0,-4.521),.439,.869)
	blocks.put(0,.137,.0,1.71,.271,1.177,BARK)
	for i in 9:
		blocks.put((i-4.)*.192,.253,.0,.183,.119,1.198,OAK if i%3 else HONEY)
		blocks.put((i-4.)*.144,.562,.269,.136,.554,.394,WOOD if i%3 else BARK)
	blocks.put(.0,.773,.235,1.457,.123,.607,DARK)
	for side:float in [-1.,1.]:
		blocks.put(side*.797,.836,-.283,.117,1.544,.117,CINNABAR)
		blocks.put(side*.797,.397,-.283,.152,.216,.155,GOLD)
		blocks.beam(Vector3(side*.797,1.049,-.283),Vector3(side*.797,1.611,.462),.079,.079,OAK)
		_lantern(Vector3(side*.811,1.231,.633),.727,side*.451)
		disk(Vector3(side*.463,.926,.217),.171,.197,PINE)
		disk(Vector3(side*.463,1.027,.217),.157,.036,GOLD)
		disk(Vector3(side*.463,1.094,.217),.059,.086,BRASS,8)
	for i in 5:
		var h:=.346-.089*absf(2-i)
		blocks.put((i-2.)*.216,1.674-h*.5,.596,.209,h,.038,CINNABAR)
		blocks.put((i-2.)*.216,1.743-h,.623,.196,.052,.032,GLINT)
	for i in 7:
		var b:=Basis(Vector3.RIGHT,(i-3)*.179)
		blocks.put(.0,1.926-.038*(i-3)*(i-3),-.071+i*.214-.529,2.061,.079,.279,TEA if i%2 else MINT,b)
		blocks.put(.0,1.943-.038*(i-3)*(i-3),-.071+i*.214-.529,2.12,.037,.043,GLINT,b)
	for k in 4:
		blocks.put(.0,1.649-.053*k,.721,2.097,.057,.089,GOLD if k%2 else WOOD)
	blocks.frame=saved

func _terrace() -> void:
	# Small mounds break up the ruler-straight gold rail. Planted banks
	# run above the cheeks, leaving all of the winding approach visible.
	var anchor:=Vector3(10.481,0,-4.421)
	var trunk:=anchor+Vector3(.237,1.226,.12)
	_bough(anchor,trunk,.27)
	for i in 7:
		var theta:=TAU*i/7.
		var arm:=trunk+Vector3(.747*cos(theta),.196+.13*(i%3),.594*sin(theta))
		var tip:=arm+Vector3(.409*cos(theta),.251,.182*sin(theta))
		_bough(trunk,arm,.127)
		_bough(arm,tip,.096)
		_floret(tip,.592)
		_floret(arm+Vector3.UP*.386,.536)
	_floret(trunk+Vector3.UP*1.163,.77)
	for i in 25:
		petals.sway=1
		petals.gradient=rng.randf()
		petals.box(trunk+Vector3(rng.randf_range(-1.11,1.317),rng.randf_range(.207,1.476),rng.randf_range(-.4,.934)),Vector3(.088,.067,.073),PINK.lerp(IVORY,rng.randf()))
	for mound:Vector3 in [Vector3(-13.614,3.812,.591),Vector3(-12.769,5.103,.389),Vector3(-11.912,5.781,.483),
		Vector3(-9.782,6.614,.501),Vector3(-8.991,6.798,.477),Vector3(-6.773,7.683,.437),
		Vector3(-4.24,8.277,.512),Vector3(-3.147,8.114,.412),Vector3(1.382,8.341,.527),
		Vector3(2.69,8.387,.587),Vector3(4.119,7.673,.491),Vector3(5.728,7.047,.481),
		Vector3(6.861,6.167,.649),Vector3(11.728,3.264,.446),Vector3(10.537,-4.279,.661),
		Vector3(9.513,-4.721,.484),Vector3(1.409,-6.172,.347),Vector3(-6.157,-5.612,.478)]:
		var p:=Vector3(mound.x,-.461 if mound.x< -13. else -.083,mound.y)
		var r:=mound.z
		var angle:=Basis(Vector3.UP,rng.randf_range(-.514,.514))
		blocks.box(p,Vector3(r*1.663,r*1.183,r*1.377),MORTAR,angle)
		blocks.box(p+Vector3.UP*r*.527,Vector3(r*1.513,.183,r*1.26),CHALK,angle)
		blocks.box(p+Vector3.UP*r*.783,Vector3(r*1.373,.167,r*1.115),YEW,angle)
		for k in 11:
			var q:=p+Vector3(rng.randf_range(-.647,.652),rng.randf_range(.791,.959),rng.randf_range(-.526,.533))*r
			var scale:=rng.randf_range(.212,.426)*r
			blossoms.box(q,Vector3.ONE*scale,TEA.lerp(MINT,rng.randf()))
			blossoms.box(q+Vector3.UP*scale*.58,Vector3(scale*.797,.097,scale*.868),LIME.lerp(TEA,rng.randf()))
			if k%4==1:_flower(q+Vector3.UP*scale*.783,.085,PINK)
		if rng.randf()>.453:_floret(p+Vector3.UP*r*1.232,r*.611)
	# Slate stepping stones are almost flush with the turf under a tower.
	for at:Vector2 in [Vector2(-11.147,-1.32),Vector2(-9.389,4.144),Vector2(-5.972,-1.69),
		Vector2(-1.994,1.813),Vector2(.311,6.238),Vector2(3.09,-1.791),Vector2(3.496,1.633),
		Vector2(7.421,.778),Vector2(8.163,-2.56),Vector2(10.97,1.051)]:
		for i in range(-1,2):
			for j in range(-1,2):
				if i*j!=0 and rng.randf()<.481:continue
				var xy:=at+Vector2(i*.603+.134*j,j*.491)
				if layout.road_distance_squared(xy)<1.337:continue
				var tint:=Color("a9b876").lerp(Color("80a479"),rng.randf())
				var foot:=Vector3(xy.x,.009,xy.y)
				blocks.box(foot,Vector3(.577,.04,.473),tint)
				blocks.detail().box(foot+Vector3(.0,.026,-.201),Vector3(.558,.023,.064),tint.lightened(.169))
