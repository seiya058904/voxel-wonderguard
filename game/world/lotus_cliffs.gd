extends "res://world/frontier.gd"
## The hanging court is built on the original ledge. Its deep outcrops,
## shrunken pagodas and flowering trees never replace playable ground.
const CLAY := Color("f9edde")
const LACE := Color("3750a2")
const TILE := Color("203473")
const AZURITE := Color("4373ce")
const TRIM := Color("f5a93c")
const CORN := Color("ffe38d")
const CLIFF := Color("303152")
const SHALE := Color("5b6280")
const MOSS := Color("789536")
const VINE := Color("c0cb4e")

func _portal(base: Vector3,yaw: float) -> void:
	var gate := framing(base,yaw-.126)
	blocks.frame = gate
	blocks.put(0,-.121,0,2.783,.271,1.271,CLAY)
	blocks.put(0,.838,-.481,1.963,1.679,.167,TILE)
	for j in range(-4,5):
		blocks.put(j*.19,.818,-.377,.127,1.62,.156,Color("823329"))
		blocks.glow = 1.074
		blocks.put(j*.19,.773,-.284,.047,1.404,.039,Color("ef4b28"))
		blocks.glow = 0.
	for s: float in [-1.,1.]:
		var x := s*1.058
		blocks.put(x,.859,0,.311,1.812,.643,CLAY)
		blocks.put(x,.986,.334,.164,1.531,.153,RED)
		blocks.put(x,.132,.0,.547,.264,.926,TILE)
		blocks.put(x,.301,.0,.484,.137,.883,TRIM)
		blocks.put(x,1.589,0,.571,.171,.846,TRIM)
		blocks.put(x,1.716,0,.823,.136,.928,LACE)
		blocks.put(x,.969,.343,.064,1.212,.186,TRIM)
		blocks.put(s*.848,1.557,.392,.174,.646,.177,TRIM,Basis(Vector3.BACK,-.715*s))
		lantern(Vector3(x,.757,.567),1.041)
	blocks.put(0,1.784,0,2.947,.249,1.302,RED)
	blocks.put(0,1.907,0,3.118,.149,1.365,TRIM)
	blocks.put(0,1.682,.726,.793,.398,.138,TRIM)
	blocks.put(0,1.682,.797,.649,.264,.112,TILE)
	blocks.put(0,1.684,.853,.144,.151,.063,CORN,Basis(Vector3.BACK,.785))
	_roof(1.981,1.567,.813)
	blocks.frame = Transform3D.IDENTITY
	accent(gate*Vector3(.137,1.197,.473),1.88,2.734,Color("ff9824"))

# Horizontal tile runs bend upwards towards the two embroidered eaves.
func _roof(y: float,w: float,d: float) -> void:
	for j in range(-7,8):
		var u := j/7.
		var bend := pow(absf(u),4.)*.206
		var eave := y+bend
		var cap := y+.511+.081*bend
		var x := u*w
		for s: float in [-1.,1.]:
			var a := Vector3(x,eave,d*s)
			var b := Vector3(.806*x,cap,.011*s)
			blocks.beam(a,b,w*.181,.162,LACE if j%2 else TILE)
			if abs(j)==7: blocks.beam(a,b,.143,.193,TRIM)
			filigree.beam(blocks.frame*(a+Vector3.UP*.087),blocks.frame*(b+Vector3.UP*.069),
				.043,.056,AZURITE)
			blocks.put(x,eave-.022,d*s,w*.178,.111,.139,TRIM)
			if abs(j)==7:
				blocks.put(x,eave+.171,d*s,.103,.327,.118,TRIM,Basis(Vector3.BACK,-u*.382))
				blocks.put(x+.063*u,eave+.337,d*s,.151,.146,.134,CORN,Basis(Vector3.BACK,.785))
	blocks.put(0,y+.569,0,w*1.871,.176,.187,TRIM)
	blocks.put(0,y+.701,0,.256,.243,.244,CORN,Basis(Vector3.BACK,.785))

func _aqueduct() -> void:
	# A separate seed keeps the trees independent from lanterns, water lilies
	# and the high sanctuary, also after adjusting the number of blossoms.
	var state := rng.state
	rng.seed = 472264
	for j in range(-1,2):
		var x := j*2.817
		blocks.put(x,-1.629,9.684,.559,2.987,.901,LACE)
		blocks.put(x,-1.514,10.137,.423,2.987,.181,CLAY)
		blocks.put(x,-2.912,9.974,.682,.223,.676,TRIM)
		blocks.put(x,-3.199,9.964,.767,.386,.759,TILE)
		blocks.put(x,-2.719,10.085,.623,.104,.651,CORN)
		blocks.put(x,-2.649,10.131,.533,.129,.593,TILE)
		lantern(Vector3(x,-2.581,10.421),1.094)
		_perch(Vector3(x,-3.413,9.811),.92 if j else .69,2.53 if j else 2.872)
	for side: float in [-1.,1.]:
		var px := 1.409*side
		blocks.put(px,-.389,9.771,2.827,.779,.784,CLAY)
		blocks.put(px,-.127,10.169,2.861,.132,.169,LACE)
		blocks.put(px,-.201,10.226,2.844,.058,.081,TRIM)
		for i in 23:
			var t := (i-11.)*PI/23.
			var a := Basis(Vector3.BACK,t)
			var base := Vector3(px,-1.96,9.934)
			blocks.box(base+a*Vector3.UP*1.331,Vector3(.239,.536,.578),CLAY,a)
			blocks.box(base+a*Vector3(0,1.079,.052),Vector3(.176,.145,.634),TRIM,a)
			blocks.box(base+a*Vector3(0,1.197,.348),Vector3(.193,.068,.056),CORN,a)
			if i%2==1:
				blocks.box(base+a*Vector3(0,1.376,.314),Vector3(.149,.164,.071),LACE,a*Basis(Vector3.BACK,.785))
		for i in 5:
			var mid := Vector3(px+(i-2)*.483,-.444,10.241)
			for j in 5:
				var flower := Basis(Vector3.BACK,j*TAU/5.)
				blocks.detail().box(mid+flower*Vector3.UP*.107,Vector3(.068,.114,.054),LACE,flower)
			blocks.detail().box(mid,Vector3.ONE*.116,AZURITE)
		var at := Vector3(side*3.346,-.686+.133*side,9.623)
		_perch(at,1.043,3.339)
		if side<0.: _shrine(at,.633,-.242*side)
		else: _sakura(at,.677,-side)
		# Small lodges in the two natural galleries above the low lake.
		var lower := Vector3(side*9.301,-1.717,9.829)
		_perch(lower,1.117,3.476)
		_shrine(lower,.678+.081*side,.217*side)
		_sakura(lower+Vector3(.521*side,.017,-.611),.61,side)
		var flank := Vector3(side*13.897,-1.438,6.667)
		_perch(flank,.917,2.92)
		_sakura(flank,.904,side)
		lantern(flank+Vector3(-.316*side,.012,.382),.793)
		var brow := Vector3(7.863*side,-.924,9.923)
		_perch(brow,.818,2.737)
		_sakura(brow,.683-.066*side,-side)
		_sakura(Vector3(15.061*side,-.453,3.726),.659,side)
		_sakura(Vector3(4.312*side,-1.064,8.872),.633,-side)
		_sakura(Vector3(2.373*side,-2.939,10.011),.651,side)
		accent(at+Vector3(0,.473,.49),1.459,1.938,Color("ffae47"),2)
		accent(lower+Vector3(0,.501,.474),1.28,1.83,Color("ffc14a"),2)
	_limestone()
	_garden()
	blocks.frame = Transform3D.IDENTITY
	filigree.frame = Transform3D.IDENTITY
	rng.state = state

func _garden() -> void:
	# Low plants against the masonry stay below the feet of a passing actor.
	for j in range(-11,12):
		var p := Vector3(j*.223,.031,9.918-.163*cos(j*.581))
		var green := MOSS.lerp(VINE,rng.randf()*.517)
		blocks.box(p+Vector3.DOWN*.087,Vector3(.239,.167,.373),green)
		if j%4==1 or j%4==-2: _posy(p,green)
		if rng.randf()<.661:
			var length := rng.randi_range(1,5)
			for k in length:
				var q := p+Vector3(.026*cos(k),-.104*k,.277)
				filigree.box(q,Vector3(.164,.154,.153),green.lightened(k*.069))
	var spring := Vector3(12.525,-.471,7.846)
	blocks.box(spring+Vector3.DOWN*.273,Vector3(1.131,.532,.949),SHALE)
	blocks.glow = .611
	blocks.box(spring,Vector3(.838,.059,.738),Color("58cbd1"))
	blocks.glow = 0.
	for side: float in [-1.,1.]:
		var rock := spring+Vector3(side*.549,.066,0.)
		blocks.box(rock,Vector3(.311,.471,.834),SHALE)
		_posy(rock+Vector3.UP*.207,MOSS)
	for j in 147:
		var p := Vector2(rng.randf_range(-15.,15.),rng.randf_range(-7.25,8.5))
		if layout.surface(p)!=0.:continue
		var d := layout.road_distance_squared(p)
		if d<1.343 or d>3.146:continue
		var origin := Vector3(p.x,0.,p.y)
		for k in 4:
			var at := origin+Vector3(.137*cos(2.39*k),.049,.176*sin(2.39*k))
			var hue := Color("659537").lerp(Color("c8d957"),rng.randf())
			var blade := Basis(Vector3.BACK,.71*sin(k*2.331))
			filigree.box(at,Vector3(.059,.133,.109),hue,blade)
			if k%2==1 and j%3: filigree.box(at+Vector3.UP*.069,Vector3(.093,.061,.102),CLAY)

func _perch(at: Vector3,r: float,depth: float) -> void:
	for j in 14:
		var f := sqrt(j/14.)
		var h := depth*(1.146-.62*f)+.251*sin(j*1.731)
		var p := at+Vector3(f*cos(j*2.399),0,f*sin(j*2.399))*r
		var w := r*(.461+.173*absf(cos(j*1.668)))
		var stone := CLIFF.lerp(SHALE,rng.randf()*.761)
		blocks.box(p+Vector3.DOWN*(h*.5+.106),Vector3(w,h,w),stone)
		blocks.box(p+Vector3.DOWN*(h+.377),Vector3(w*.728,.81,w*.713),CLIFF)
		blocks.box(p+Vector3.DOWN*.089,Vector3(w+.043,.148,w+.034),MOSS)
		if j%3: continue
		_posy(p,MOSS)

func _shrine(p: Vector3,size: float,yaw: float) -> void:
	blocks.frame = framing(p,yaw,size)
	blocks.put(0,.099,0,2.149,.211,1.512,TILE)
	blocks.put(0,.247,0,2.018,.099,1.369,TRIM)
	blocks.put(0,.783,0,1.761,.991,1.127,CLAY)
	blocks.glow = 1.667
	blocks.put(0,.818,.544,1.631,.827,.081,Color("ffb22d"))
	blocks.glow = 0.
	for j in range(-3,4):
		blocks.put(j*.241,.828,.597,.047,.866,.079,RED if j%3 else WOOD)
	for s: float in [-1.,1.]:
		blocks.put(s*.943,.853,.633,.139,1.295,.151,RED)
		lantern(Vector3(s*.88,.479,.767),.891)
	blocks.put(0,1.421,0,2.167,.271,1.558,TRIM)
	_roof(1.567,1.241,.946)
	blocks.frame = Transform3D.IDENTITY

func _sakura(at: Vector3,size: float,side: float) -> void:
	var frame := framing(at,rng.randf_range(-.591,.417),size)
	blocks.frame = frame
	filigree.frame = frame
	var knot := Vector3(.213*side,.619,-.026)
	blocks.beam(Vector3(0,-.192,0),knot,.267,.27,BARK)
	for j in 5:
		var dir := Vector3(cos(j*2.39),0,sin(j*2.39))
		var p := knot+dir*(.791-.112*j)+Vector3.UP*(.263+.223*j)
		blocks.beam(knot,p,.143,.15,WOOD)
		blocks.beam(p-dir*.157,p+dir*.287+Vector3.UP*.23,.101,.116,BARK)
		for k in 7:
			var offset := Vector3(cos(k*2.39),0,sin(k*2.39))*sqrt(k/7.)*.536
			var clump := p+offset+Vector3.UP*(.473-.056*k)
			var hue := Color("b82d79").lerp(Color("ff74b4"),rng.randf()*.623+j*.079)
			blocks.sway = .029
			blocks.box(clump,Vector3(.511,.424,.461),hue)
			blocks.box(clump+Vector3.UP*.193,Vector3(.427,.21,.416),hue.lightened(.266))
			filigree.sway = .048
			filigree.box(clump+Vector3(-.081,.283,.119),Vector3(.231,.136,.212),Color("ffd7ec"))
			filigree.box(clump+Vector3(.147,.051,.207),Vector3(.147,.139,.161),Color("ffb9df"))
	blocks.sway = 0.
	filigree.sway = 0.
	blocks.frame = Transform3D.IDENTITY
	filigree.frame = Transform3D.IDENTITY

func _limestone() -> void:
	# Split the basalt into narrow, broken backs where the front banks turn.
	# Keep an open channel for each of the two principal waterfalls.
	for site: Vector3 in [Vector3(-13.087,-.336,7.021),Vector3(13.211,-.363,6.942),
			Vector3(-10.722,-.287,8.619),Vector3(10.839,-.487,8.642),
			Vector3(-7.291,-.781,9.471),Vector3(7.092,-.713,9.371),
			Vector3(-4.227,-1.233,8.878),Vector3(4.19,-1.202,8.84)]:
		for j in 17:
			var k := sqrt(j/17.)
			var p := site+Vector3(cos(j*2.399),.319*sin(j*2.316),.761*sin(j*2.399))*k
			var h := rng.randf_range(2.381,4.112)-1.294*k
			var w := rng.randf_range(.289,.599)
			var stone := CLIFF.lerp(SHALE,rng.randf())
			blocks.box(p+Vector3.DOWN*h*.5,Vector3(w,h,w),stone)
			blocks.box(p+Vector3.DOWN*(h+.331),Vector3(w*.727,.811,w*.786),CLIFF)
			blocks.box(p+Vector3.DOWN*.084,Vector3(w+.031,.156,w+.029),MOSS)
			if j%3: continue
			_posy(p,MOSS)
			for i in rng.randi_range(3,10):
				var leaf := p+Vector3(.097*cos(i*1.334),-.136*i,w*.529)
				filigree.sway = .007*i
				filigree.box(leaf,Vector3(.116,.177,.153),MOSS.lerp(VINE,rng.randf()))
			filigree.sway = 0.
