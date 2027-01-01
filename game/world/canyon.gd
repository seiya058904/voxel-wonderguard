extends "res://world/frontier.gd"
## The high ore tram and the bucket hoist share a winch. Their return trip
## is visible behind the two diagonal crossings over the working quarry.
const EARTH := Color("994339")
const OXIDE := Color("c35836")
const COPPER := Color("df8141")
const SAND := Color("ffbd71")
const SHALE := Color("633241")
const MINE := Color("321f2d")
const TEAL := Color("009294")
const SEA := Color("0ed5ca")
const ICE := Color("9cfbf1")
const HUB := Vector3(11.51,4.78,-5.4)
const TRACK := Vector3(0,1.81,-9.55)
var tram: Node3D
var wheels: Array[Node3D] = []
var winch: Node3D
var sling: Node3D
var rope: Node3D

func _draw(ground: Material) -> void:
	terraces(ground,Color("af5133"),Color("db8a49"),OXIDE,SHALE,6.63)
	_horizon()
	_mine(Vector3(-12.53,0,-6.43),.39,1.51)
	_mine(Vector3(-4.21,0,-6.46),-.041,.947)
	_rail()
	_derrick()
	for i in range(4,layout.props.size()):
		var spot := layout.props[i]
		var at := Vector3(spot.x,0,spot.y)
		_outcrop(at,.78 if spot.y>1. else 1.37)
		_ore(at+Vector3(.13,.19,.06),.81)
		crate(at+Vector3(.48,0,.01),.52,-.41)
	_scrub()
	_shelves()

func _shelves() -> void:
	# Service walks and pickets cut into the near strata. The lower track
	# stays below the build plane and is deliberately darker than the road.
	for m:Vector4 in [Vector4(-11.63,-1.713,8.279,-.42),Vector4(-1.97,-2.234,8.964,-.111),
		Vector4(7.677,-1.817,9.541,.089),Vector4(13.36,-2.357,6.353,.321)]:
		var base := Vector3(m.x,m.y,m.z)
		var frame := framing(base,m.w)
		blocks.frame = frame
		for j in range(-5,6):
			blocks.put(.281*j,-.086,.077,.268,.163,1.439,OAK if j%2 else HONEY)
			blocks.put(.281*j,.011,.619,.069,.028,.061,IRON)
		blocks.put(0,-.237,.57,3.127,.219,.251,WOOD)
		blocks.put(0,.513,.671,2.864,.119,.126,BARK)
		blocks.put(0,.603,.671,2.86,.086,.151,HONEY)
		for s:float in [-1.,1.]:
			blocks.put(s*1.323,-.461,.636,.168,2.51,.193,WOOD)
			blocks.put(s*1.323,.457,.63,.202,.243,.256,IRON)
			blocks.put(s*1.323,.446,.77,.077,.077,.068,GOLD)
			blocks.put(s*1.323,.793,.637,.211,.113,.237,HONEY)
			blocks.beam(Vector3(s*1.323,-.331,.668),Vector3(s*1.323,-1.871,-.661),.167,.187,OAK)
			blocks.beam(Vector3(s*1.323,.734,.639),Vector3(s*1.323,-m.y-.243,-.849),.037,.041,BARK)
			blocks.put(1.324*s,-m.y-.293,-.849,.208,.233,.369,BRASS)
		lantern(Vector3(1.325,.876,.635),.868)
		blocks.frame = Transform3D.IDENTITY
		crate(frame*Vector3(-.847,.016,.119),.787,.21)
		_ore(frame*Vector3(.469,.023,.189),1.286)
		_ore(frame*Vector3(-.243,.016,.311),.684)
	for i: int in [4,5,6,7,8]:
		var spot := layout.props[i]
		var size := 1.694 if i==4 else .763
		var p := Vector3(spot.x-.338,.058,spot.y-.351)
		blocks.frame = framing(p,.74,size)
		var jade := Color("4e9861")
		var leaf := Color("96c251")
		blocks.put(0,.533,0,.311,1.111,.293,jade)
		blocks.put(.041,1.114,0,.213,.129,.224,leaf)
		blocks.put(.026,1.229,.04,.147,.16,.152,RED)
		for s:float in [-1.,1.]:
			var y := .487-.169*s
			blocks.put(.206*s,y,0,.509,.177,.189,jade)
			blocks.put(.39*s,y+.154,0,.159,.432,.181,jade)
			blocks.put(.39*s,y+.387,0,.163,.073,.153,leaf)
			blocks.put(.069*s,.559,.151,.043,.974,.038,leaf)
		blocks.frame = Transform3D.IDENTITY

func _border(p: Vector3,n: Vector3,_tint: Color,road2: float) -> void:
	# Narrow strata continue across neighbouring stacks, then split into
	# scree and horizontal quartz seams near the lip of each fault.
	var q := p+n*rng.randf_range(.01,.194)
	var strata := .12*sin(p.x*.73-p.z*.51)
	var d := -1.11+strata
	var color := OXIDE.lerp(COPPER,rng.randf())
	blocks.box(q+Vector3.UP*(d-.05)*.5,Vector3(.504,-d-.05,.504),color)
	blocks.box(q+Vector3.UP*(d-.117),Vector3(.524,.216,.509),SAND.lerp(OXIDE,.49))
	blocks.box(q+Vector3.UP*(d-.837),Vector3(.502,1.27,.497),EARTH.lerp(OXIDE,rng.randf()))
	var deep := rng.randf_range(1.6,4.08)
	blocks.box(q+n*.097+Vector3.UP*(d-1.61-deep*.5),Vector3(.496,deep,.478),SHALE.lerp(EARTH,rng.randf()))
	# Exposed turquoise seams grow along a fault at varying elevations.
	var fault := sin(q.x*1.06+q.z*.214)+.57*cos(q.z*1.53)
	if fault>.59:
		var ledge := q+n*.26+Vector3.DOWN*(1.76+.469*sin(q.x*1.73)+.39*absf(n.z))
		blocks.box(ledge,Vector3(.531,.48,.531),EARTH)
		blocks.box(ledge+Vector3.UP*.157,Vector3(.546,.182,.546),SAND.lerp(OXIDE,.44))
		if fault>.937:
			_ore(ledge+n*.156+Vector3.UP*.196,.424+.161*sin(q.x*7.94))
	elif fault<-.72:
		var wedge := q+n*.152+Vector3.DOWN*(2.637+.376*sin(q.z*1.41))
		blocks.box(wedge,Vector3(.521,.159,.524),OXIDE)
		blocks.box(wedge+Vector3.UP*.063,Vector3(.537,.044,.54),SAND)
	if road2<1.74: return
	var step := rng.randf_range(.056,.291)
	blocks.box(q+Vector3.UP*(step-.19),Vector3(.463,.38,.468),color)
	blocks.box(q+Vector3.UP*step,Vector3(.451,.04,.434),color.lightened(.121))
	if rng.randf()<.14:
		_ore(q+n*.211+Vector3.UP*step,.35)

func _outcrop(at: Vector3,size: float) -> void:
	var place := blocks.frame
	blocks.frame = framing(at,-.141,size)
	for j in 8:
		var a := j*2.399
		var d := .71*sqrt(j/8.)
		var h := (.82-d)*rng.randf_range(.79,1.28)
		var col := EARTH.lerp(COPPER,rng.randf())
		var base := Vector3(cos(a)*d,h*.5,sin(a)*d)
		blocks.box(base,Vector3(.435,h,.463),col)
		blocks.box(base+Vector3.UP*h*.49,Vector3(.419,.054,.448),col.lightened(.106))
	blocks.frame = place

func _ore(at: Vector3,scale: float) -> void:
	var old := blocks.frame
	blocks.frame = framing(at,.13,scale)
	for j in 5:
		var axis := Basis(Vector3.UP,2.399*j)
		var pivot := axis*Vector3(.07*j,0,0)
		var lean := axis*Basis(Vector3.BACK,-.13*j)
		var h := .712-.081*j
		blocks.box(pivot+lean*Vector3.UP*h*.51,Vector3(.209,h,.19),TEAL,lean)
		blocks.glow = .558
		blocks.box(pivot+lean*Vector3.UP*h,Vector3(.148,.141,.146),SEA,lean*Basis(Vector3.BACK,.786))
		blocks.box(pivot+lean*Vector3(.086,h*.767,.082),Vector3(.051,h*.446,.037),ICE,lean)
		blocks.glow = 0.
	blocks.frame = old

func _mine(at: Vector3,yaw: float,r: float) -> void:
	var frame := framing(at,yaw,r)
	if r<1.:
		# Leave the last rear tower visible between the shaft and fault.
		frame.basis = frame.basis.scaled_local(Vector3(.814,1.,1.))
	blocks.frame = frame
	for j in range(-6,7):
		var y := 1.221+1.739*sqrt(1.-pow(j/6.31,2.))
		var x := j*.336
		var edge := absf(x)>1.177
		var depth := 1.079+.558*sin(j*2.14)
		if edge:
			blocks.put(x,.47*y,0,.368,y+.09,depth+1.109,EARTH.lerp(OXIDE,rng.randf()))
			blocks.put(x,1.196,depth*.54,.383,.212,1.09,COPPER)
		blocks.put(x,y-.163,0,.361,.526,depth+1.157,OXIDE.lerp(COPPER,rng.randf()))
		blocks.put(x,y+.117,0,.373,.106,depth+1.091,SAND)
		var ledge := (.576+.579*sin(j*1.52+r*3.411))*.366
		blocks.put(x,y+.126+ledge*.5,-.384,.364,ledge+.067,depth+.106,OXIDE.lerp(SAND,.417))
		if j%3==0: _ore(frame*Vector3(x,y+.18+ledge,-.271),r*(.51+.179*cos(2.22*j)))
		blocks.frame = frame
	blocks.put(0,1.13,-.023,2.483,2.49,.39,MINE)
	for side: float in [-1.,1.]:
		blocks.put(side*1.161,1.083,.949,.353,2.226,.423,WOOD)
		blocks.put(side*1.162,1.056,1.153,.218,2.115,.076,OAK)
		blocks.put(side*.912,1.657,.891,.173,1.034,.367,WOOD,Basis(Vector3.BACK,.721*side))
		for y: float in [.29,1.78]:
			blocks.put(side*1.16,y,.939,.373,.169,.501,IRON)
			blocks.put(side*1.16,y,1.196,.092,.092,.051,GOLD)
		lantern(Vector3(side*1.283,1.241,1.324),.923)
		blocks.put(side*.482,.049,.628,.068,.114,1.269,IRON)
	blocks.put(0,2.221,.956,3.151,.278,.54,WOOD)
	blocks.put(0,2.332,1.151,3.266,.086,.137,HONEY)
	blocks.put(0,2.231,1.212,2.869,.127,.154,OAK)
	for i in range(-4,5):
		blocks.put(i*.336,2.249,1.296,.067,.076,.051,GOLD)
	# A pair of crossed picks over the loading hall, a sunburst at the exit.
	var plaque := frame*framing(Vector3(0,2.677,1.424),0)
	blocks.frame = plaque*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	disk(Vector3.ZERO,.489,.181,BARK,8)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.118),.461,.089,.058,BRASS,8)
	blocks.frame = plaque
	if r>1.:
		for s: float in [-1.,1.]:
			var a := Basis(Vector3.BACK,.756*s)
			blocks.frame = plaque*Transform3D(a,Vector3(0,0,.151+.022*s))
			blocks.put(0,-.037,0,.073,.684,.069,HONEY)
			blocks.put(0,.198,0,.388,.093,.073,ICE)
			for t: float in [-1.,1.]:
				blocks.put(t*.217,.163,0,.128,.074,.069,ICE,Basis(Vector3.BACK,-.47*t))
	else:
		flat_star(Vector3(0,0,.138),.653,SEA)
	blocks.frame = frame
	bell(Vector3(0,1.954,1.142),.79)
	for j in 3: blocks.put(0,.021,.339+j*.431,1.68,.089,.151,WOOD)
	accent(frame*Vector3(0,.521,.681),3.12*r,2.74*r,Color("ff7214"))
	blocks.glow = 2.3
	for j in range(-4,5):
		blocks.put(j*.21,.065,.176,.189,.119+.074*cos(j*1.971),.093,LAMP)
	blocks.glow = 0.
	blocks.frame = Transform3D.IDENTITY
	_ore(frame*Vector3(-1.66,.003,1.24),r*.76)

func _rail() -> void:
	blocks.frame = Transform3D(Basis.IDENTITY,TRACK)
	for side: float in [-1.,1.]:
		blocks.put(0,-.168,side*.419,22.38,.262,.173,WOOD)
		blocks.put(0,.069,side*.419,22.47,.146,.119,IRON)
		blocks.put(0,.142,side*.419,22.46,.033,.131,Color("c4aca1"))
	for i in range(-25,26):
		blocks.put(i*.44,-.054,0,.248,.116,1.36,OAK)
		blocks.put(i*.44,-.028,.563,.076,.107,.067,BRASS)
	for i in range(-5,6):
		var x := 2.104*i
		blocks.put(x,-.26,0,.433,.261,1.511,OAK)
		for s:float in [-1.,1.]:
			blocks.put(x,-3.49,.45*s,.221,6.57,.231,WOOD)
			blocks.put(x,-5.97,.45*s,.47,1.94,.47,SHALE)
			blocks.put(x,-.451,.451*s,.269,.14,.289,IRON)
			if i<5:
				blocks.beam(Vector3(x,-.413,.456*s),Vector3(x+2.104,-2.081,.456*s),.112,.144,BARK)
				blocks.beam(Vector3(x,-2.081,.481*s),Vector3(x+2.104,-.413,.481*s),.106,.144,OAK)
	blocks.frame = Transform3D.IDENTITY
	var saved := blocks
	blocks = Voxels.new()
	_basket()
	_ore(Vector3(-.253,.452,0),.91)
	_ore(Vector3(.329,.517,.071),.764)
	tram = blocks.attach(root,"Copper ore tram",material)
	for x: float in [-.592,.592]:
		for s: float in [-1.,1.]:
			blocks = Voxels.new()
			blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
			tube(Transform3D.IDENTITY,.262,.109,.064,IRON)
			disk(Vector3.ZERO,.097,.17,GOLD,8)
			for j in 3: blocks.put(0,0,0,.051,.09,.479,OAK,Basis(Vector3.UP,j*PI/3.))
			var wheel := blocks.attach(tram,"Flanged wheel",material)
			wheel.position = Vector3(x,-.047,s*.454)
			wheels.append(wheel)
	blocks = saved

func _basket() -> void:
	blocks.put(0,.114,0,1.661,.202,.824,BARK)
	for s:float in [-1.,1.]:
		for j in 3: blocks.put(0,.242+j*.157,.412*s,1.648,.151,.091,HONEY if j%2 else OAK)
		blocks.put(.776*s,.418,0,.081,.529,.769,WOOD)
		blocks.put(0,.713,.424*s,1.791,.112,.151,WOOD)
		for x:float in [-.708,.0,.708]:
			blocks.put(x,.382,.471*s,.139,.642,.092,IRON)
			blocks.put(x,.638,.537*s,.076,.071,.043,GOLD)

func _derrick() -> void:
	var rack := Transform3D(Basis.IDENTITY,HUB)
	blocks.frame = rack
	for x:float in [-1.,1.]:
		for z:float in [-1.,1.]:
			blocks.put(x*1.39,-2.38,z*.969,.301,5.041,.341,WOOD)
			blocks.put(x*1.39,-4.61,z*.969,.535,.42,.526,IRON)
			for h:float in [-3.433,-1.4,-.08]:
				blocks.put(x*1.39,h,z*.969,.361,.268,.431,BARK)
				blocks.put(x*1.39,h,z*1.2,.101,.107,.081,GOLD)
		for i in 2:
			var y := -4.513+i*2.141
			blocks.beam(Vector3(x*1.34,y,-.96),Vector3(x*1.34,y+2.141,.96),.17,.203,OAK)
			blocks.beam(Vector3(x*1.34,y,.96),Vector3(x*1.34,y+2.141,-.96),.17,.203,OAK)
			blocks.beam(Vector3(x*1.342,y,-.96),Vector3(-x*1.342,y+2.141,-.96),.19,.216,HONEY)
		blocks.put(x*1.39,-.037,.181,.449,.366,3.268,OAK)
	for z:float in [-.934,1.252]:
		blocks.put(0,.022,z,3.58,.421,.292,WOOD)
		blocks.put(0,.227,z,3.68,.086,.343,HONEY)
	blocks.put(0,.094,.688,.201,.203,2.841,IRON)
	blocks.put(0,-4.612,.719,3.601,.31,3.112,EARTH)
	for x:float in [-1.492,1.492]: lantern(Vector3(x,.207,1.317),1.346)
	blocks.frame = Transform3D.IDENTITY
	_ore(HUB+Vector3(1.098,-4.45,1.086),.89)
	var saved := blocks
	blocks = Voxels.new()
	blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	tube(Transform3D.IDENTITY,.712,.32,.176,BARK,16)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.172),.677,.084,.099,HONEY,16)
	for j in 4: blocks.put(0,0,0,.123,.181,1.21,OAK,Basis(Vector3.UP,j*PI*.25))
	disk(Vector3.UP*.056,.192,.464,GOLD)
	winch = blocks.attach(root,"Bucket sheave",material)
	winch.position = HUB+Vector3(0,.094,1.671)
	blocks = Voxels.new()
	_basket()
	_ore(Vector3(.13,.489,.061),1.064)
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(.744*s,.621,.381),Vector3(0,1.341,0),.037,.039,IRON)
		blocks.beam(Vector3(.744*s,.621,-.381),Vector3(0,1.341,0),.037,.039,IRON)
	sling = blocks.attach(root,"Ore sling",material)
	blocks = Voxels.new()
	blocks.put(0,-.5,0,.057,1,.056,BARK)
	rope = blocks.attach(root,"Hoist cable",material)
	rope.position = winch.position+Vector3.LEFT*.703
	blocks = saved

func _scrub() -> void:
	for j in 691:
		var ix := rng.randi_range(-30,30)
		var iz := rng.randi_range(-16,16)
		if layout.tile(ix,iz)!=0. or layout.road2_at(ix,iz)<1.32: continue
		var p := Layout.centre(ix,iz)
		var c := SAND.lerp(OXIDE,rng.randf())
		filigree.put(p.x,.017,p.y,.127,.061,.139,c)
		if rng.randf()>.29: continue
		for i in range(-2,3):
			filigree.put(p.x+.069*i,.081,p.y+.067*sin(i),.061,.154+.071*cos(i),.051,
				c.lerp(Color("ffd95e"),.61),Basis(Vector3.BACK,-.294*i))

func _horizon() -> void:
	# The silhouettes rise in tiers, through a band of amber haze.
	for s: float in [-1.,1.]:
		for k in 3:
			var base := Vector3(s*(10.716+4.092*k),-4.05-.41*k,-15.192+2.89*k)
			backdrop.frame = framing(base,.116*s)
			for j in range(-4,5):
				var h := (.637+.51*cos(.766*j+1.113*k))*(2.62+.719*k)
				var x := j*.593
				var z := .453*cos(j*1.72)
				backdrop.put(x,h-4.92,z,.623,9.839,2.034,SHALE)
				backdrop.put(x,h-.381,z,.644,.136,2.138,COPPER)
				backdrop.put(x,h-.087,z,.653,.479,2.087,EARTH)
				backdrop.put(x,h+.206,z,.637,.118,2.112,OXIDE)
	for j in 24:
		var a := TAU*j/24.
		var r := rng.randf_range(21.,28.)
		var base := Vector3(r*cos(a),rng.randf_range(-7.44,-3.94),r*sin(a))
		backdrop.frame = framing(base,.29*sin(a))
		for i in range(-4,5):
			var h := .89+1.42*sin(i*.673+j)+rng.randf_range(-.37,.17)
			var x := i*1.218
			backdrop.put(x,h-5.23,0,1.26,10.45,3.71,SHALE)
			backdrop.put(x,h-1.09,.02,1.283,2.241,3.84,EARTH)
			backdrop.put(x,h-.244,.072,1.296,.274,3.916,COPPER)
			backdrop.put(x,h+.11,.087,1.293,.363,3.87,OXIDE)
	backdrop.frame = Transform3D(Basis(Vector3.RIGHT,-.71),Vector3(4.24,-2.81,-16.43))
	backdrop.glow = 2.11
	for i in range(-13,14):
		var width := sqrt(13.67*13.67-i*i)*.231
		backdrop.put(0,i*.116,0,width,.117,.111,SAND.lerp(Color("fff491"),(i+14)/28.))
	backdrop.glow = 0.
	backdrop.frame = Transform3D.IDENTITY

func animate(t: float) -> void:
	super.animate(t)
	var x := 9.661*sin(t*.341)
	tram.position = TRACK+Vector3(x,.46,0)
	for wheel in wheels: wheel.rotation.z = -x/.263
	var length := 1.67+1.121*cos(t*.682)
	var hook := rope.position+Vector3.DOWN*length
	rope.scale.y = length
	winch.rotation.z = length/.703
	sling.position = hook+Vector3.DOWN*1.341
