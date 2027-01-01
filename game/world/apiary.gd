extends "res://world/frontier.gd"
## A working orchard. Bees travel between the brass flower pump and the
## glasshouse. The paddle wheel and the visible gear turn in opposition.
const GLASS := preload("res://world/crystal.gdshader")
const Streams := preload("res://world/streams.gd")
const LINEN := Color("fff3cf")
const LEMON := Color("ffd52f")
const WAX := Color("ee9712")
const TIP := Color("fff57c")
const LEAF := Color("5f982b")
const MOSS := Color("357039")
const CREAM := Color("efc891")
const WHEEL := Vector3(11.68,2.62,-6.79)
var rotor: Node3D
var gear: Node3D
var spray: MultiMeshInstance3D
var workers: Array[Node3D] = []
var wings: Array[Node3D] = []

func _draw(ground: Material) -> void:
	terraces(ground,Color("59962e"),Color("b2d73a"),Color("b5987f"),Color("767591"),3.1)
	_spring()
	villages()
	_glasshouse()
	_pump()
	gatehouse(Vector3(12.51,0,-4.46),-.973,LINEN,MOSS)
	_scatter()
	grove(Vector3(-13.22,0,-6.91),.99,[MOSS,LEAF,Color("bed53b")])
	_hive(Vector3(14.49,0,-4.27),.881)
	grove(Vector3(-2.26,0,-7.41),.78,[LEAF,Color("c5d42c"),Color("99b629")])
	for i in range(3,layout.props.size()):
		var spot := layout.props[i]
		if i==4: continue
		var size := .59 if spot.y>3. else 1.
		if i in [3,5,7,9]:
			_hive(Vector3(spot.x,0,spot.y),size)
		else:
			_flower(Vector3(spot.x,0,spot.y),1.31*size)
			_flower(Vector3(spot.x-.52,0,spot.y+.29),.77*size)
		for j in 6:
			var a := j*2.399
			_flower(Vector3(spot.x+.67*cos(a),0,spot.y+.67*sin(a)),.38+.21*cos(j*3.1))
	for i in 3: _bee()
	_seedbeds()
	accent(Vector3(-10.6,1.81,-5.51),1.41,3.27,LAMP,2)
	accent(WHEEL+Vector3(-1,-1,.8),1.37,3.15,LAMP,2)

func _seedbeds() -> void:
	# Stepped beds hug the ledges, leaving the inside turns uncluttered.
	for m: Vector4 in [
		Vector4(-11.89,7.683,.883,.531),Vector4(-7.11,8.219,.967,-.112),Vector4(-5.923,8.664,.651,-.33),
		Vector4(-4.363,8.309,.81,-.19),Vector4(1.367,8.124,.937,.061),Vector4(5.389,9.214,.994,.36),
		Vector4(6.712,8.988,.727,.52),Vector4(8.559,8.547,1.137,.269),Vector4(12.616,5.897,.897,.019),
		Vector4(-14.951,-4.273,1.11,.638),Vector4(-4.115,-8.26,1.018,.061),Vector4(6.886,-8.323,1.11,.21)]:
		var base := Vector3(m.x,0,m.y)
		# Hang the two eastern baskets over the cliff, clear of the row
		# of legal tower centres immediately behind their petals.
		if m.x>8. and m.y>5.:
			base += Vector3(0,-.613,.214)
		var frame := framing(base,m.w,m.z)
		blocks.frame = frame
		disk(Vector3.DOWN*.456,.522,1.21,BARK,8)
		disk(Vector3.DOWN*.207,.589,.562,HONEY,8)
		disk(Vector3.DOWN*.141,.614,.1,BRASS,8)
		disk(Vector3.UP*.083,.678,.161,LINEN,8)
		disk(Vector3.UP*.193,.601,.069,MOSS,8)
		for k in 8:
			var a := Basis(Vector3.UP,k*PI*.25)
			blocks.box(a*Vector3(0,-.527,.53),Vector3(.254,.266,.093),OAK,a)
			blocks.box(a*Vector3(0,.211,.476),Vector3(.31,.237,.267),LEAF.lerp(MOSS,rng.randf()),a)
		blocks.frame = Transform3D.IDENTITY
		for k in 9:
			var a := k*2.399
			var d := sqrt(k/9.)*.509
			var p := frame*Vector3(d*cos(a),.239,d*sin(a))
			_flower(p,m.z*(.895-d)*rng.randf_range(.738,1.147))
	# Crops curve away from the lane along both banks. The blossoms stay
	# low even at the river crossing and can be covered by tower feet.
	for i in 137:
		var bend := rng.randi_range(0,layout.watercourse.size()-2)
		var v := layout.watercourse[bend].lerp(layout.watercourse[bend+1],rng.randf())
		var x := v.x+(v.z+rng.randf_range(.336,.903))*(1 if i%2 else -1)
		var p := Vector2(x,v.y)
		if layout.surface(p)!=0. or layout.road_distance_squared(p)<1.496: continue
		_flower(Vector3(p.x,0,p.y),rng.randf_range(.141,.328))

func _spring() -> void:
	var stream := Faces.new()
	var curtains := Voxels.new()
	var drops := Voxels.new()
	var falls := ShaderMaterial.new()
	var spray_mat := ShaderMaterial.new()
	falls.shader = Streams.Falls
	spray_mat.shader = Streams.Mist
	_flows.append(falls)
	_flows.append(spray_mat)
	for z in range(-Layout.EXTENT.y, Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			if layout.tile(x,z)!=Layout.BED: continue
			var cell := Layout.centre(x,z)
			var p := Vector3(cell.x,-.131,cell.y)
			stream.top(p,.5,.5,Color.WHITE)
			if layout.tile(x,z+1)==Layout.VOID:
				Streams.waterfall(curtains,drops,p+Vector3.BACK*.241,.504,-5.571,true)
	var sheet := stream.attach(root,"Garden stream",glaze(2))
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	curtains.attach(root,"Foaming runnels",falls,false)
	spray = drops.attach(root,"Windblown spray",spray_mat,false)
	spray.extra_cull_margin = 6.

func set_quality(q: int) -> void:
	super.set_quality(q)
	spray.visible = q>0

func _scatter() -> void:
	for j in 671:
		var ix := rng.randi_range(-28,28)
		var iz := rng.randi_range(-16,16)
		if layout.tile(ix,iz)!=0. or layout.road2_at(ix,iz)<1.116: continue
		var p := Layout.centre(ix,iz)
		var meadow := sin(.677*p.x+.43*p.y)+.58*cos(p.y*1.83-p.x*.558)
		if meadow<.31: continue
		for i in 5:
			var q := Vector3(p.x+.169*cos(i*2.39),.042,p.y+.178*sin(i*2.39))
			var tint := MOSS.lerp(Color("ccdf45"),rng.randf())
			filigree.box(q,Vector3(.059,.12,.074),tint,Basis(Vector3.BACK,.47*sin(i)))
			if i and meadow>1.01:
				filigree.box(q+Vector3.UP*.071,Vector3(.092,.063,.084),LINEN if j%2 else LEMON)
	for at in [Vector3(-12.23,0,-4.44),Vector3(-7.69,0,-6.57),Vector3(6.41,0,-6.58)]:
		fence(at,at+Vector3.RIGHT*1.694,3)

func _border(p: Vector3,n: Vector3,tint: Color,road2: float) -> void:
	var q := p+n*.139
	var color := Color("ac9a8f").lerp(Color("eee0cf"),rng.randf())
	var d := rng.randf_range(.66,2.42)
	blocks.box(q+Vector3.DOWN*(d*.5+.11),Vector3(.49,d,.48),color)
	blocks.box(q+Vector3.DOWN*.109,Vector3(.487,.193,.491),tint)
	var outside := q+n*.487
	if layout.surface(Vector2(outside.x,outside.z))==Layout.VOID:
		var h := rng.randf_range(1.73,3.96)+.51*sin(q.x*1.56)
		var toe := q+n*.172
		var col := Color("846c7a").lerp(STONE,rng.randf())
		blocks.box(toe-Vector3.UP*(.719+h*.5),Vector3(.35,h,.376),col)
		blocks.box(toe-Vector3.UP*.654,Vector3(.377,.221,.391),color)
		blocks.box(toe-Vector3.UP*.593,Vector3(.394,.087,.412),tint)
		blocks.box(toe+n*.137-Vector3.UP*(1.31+h*.32),Vector3(.191,h*.61,.194),col.lightened(.139))
	if road2<1.39: return
	if rng.randf()<.37:
		var length := rng.randi_range(3,10)
		for i in length:
			var leaf := q + n*(.32+.068*cos(i*1.64))+Vector3.DOWN*(.149*i)
			var c := MOSS.lerp(Color("bbd443"),rng.randf())
			blocks.sway = .018
			blocks.box(leaf,Vector3(.199,.257,.217),c)
			filigree.box(leaf+Vector3(.096,.066,.093),Vector3(.137,.136,.113),c.lightened(.24))
		blocks.sway = 0.
	if rng.randf()<.38:
		_flower(p,.182+rng.randf()*.143)
	else:
		for j in 4:
			filigree.put(p.x+.13*sin(j*1.8),.042,p.z+.16*cos(j),.078,.137,.091,LEAF)

func _flower(p: Vector3,r: float) -> void:
	var prev := blocks.frame
	blocks.frame = framing(p,rng.randf()*.9-.45,r)
	blocks.put(0,.383,0,.096,.88,.123,MOSS)
	blocks.put(.16,.28,0,.42,.19,.24,LEAF,Basis(Vector3.BACK,.41))
	blocks.frame *= Transform3D(Basis(Vector3.RIGHT,-.76),Vector3.UP*.84)
	var petal := LINEN if rng.randf()<.56 else LEMON
	for i in 6:
		var axis := Basis(Vector3.BACK,i*TAU/6.)
		blocks.box(axis*Vector3.UP*.33,Vector3(.217,.366,.13),petal,axis)
	blocks.put(0,0,.066,.31,.32,.18,WAX)
	blocks.frame = prev

func _glasshouse() -> void:
	# Thin brass sash bars sit outside the single pane shell. The plants
	# stay opaque and visible through the open door even at low quality.
	var place := framing(Vector3(-10.57,0,-6.59),.233,1.117)
	blocks.frame = place
	blocks.put(0,.086,0,4.68,.173,3.27,STONE)
	blocks.put(0,.21,0,4.56,.12,3.12,LINEN)
	for i in range(-9,10):
		var x := i*.24
		var h := .128+.092*sin(x*1.816)
		blocks.put(x,h,1.612,.244,.273,.349,CREAM.lerp(STONE,rng.randf()))
		blocks.put(x,h+.137,1.626,.231,.152,.361,LEAF)
		if i%2: _flower(place*Vector3(x,h+.218,1.671),.291)
	var panes := Faces.new()
	for side: float in [-1.,1.]:
		blocks.put(0,.39,1.42*side,4.43,.28,.21,CREAM)
		blocks.put(0,1.89,1.42*side,4.67,.18,.18,LINEN)
		blocks.put(2.18*side,1.071,0,.12,1.773,2.87,Color("76b5c5"))
		for k in range(-2,3):
			blocks.put(2.29*side,1.054,k*.67,.113,1.76,.091,LINEN)
		for k in range(-3,4):
			var x := k*.723
			blocks.put(x,1.127,1.451*side,.086,1.54,.086,LINEN)
			blocks.put(x,.59,1.45*side,.15,.1,.15,GOLD)
			blocks.put(x,.681,.885*side,.55,.4,.486,Color("b95c32"))
			_flower(place*Vector3(x,.864,.871*side),.746+.143*cos(k*3.14))
		var z := side*1.433
		var right := Vector3.RIGHT*2.171*side
		panes.quad(-right+Vector3(0,.461,z),-right+Vector3(0,1.89,z),
			right+Vector3(0,1.89,z),right+Vector3(0,.461,z),Color.WHITE)
	for j in 14:
		var a := j*PI/14.
		var b := (j+1)*PI/14.
		var start := Vector3(0,1.89+sin(a)*1.41,cos(a)*1.411)
		var end := Vector3(0,1.89+sin(b)*1.41,cos(b)*1.411)
		var wide := Vector3.RIGHT*2.18
		panes.quad(start-wide,end-wide,end+wide,start+wide,Color.WHITE)
		for k in range(-3,4):
			var edge := Vector3.RIGHT*k*.723
			blocks.beam(start+edge,end+edge,.093,.109,LINEN)
		if j%3==1: blocks.beam(start-wide,start+wide,.061,.071,LINEN)
		for side:float in [-1.,1.]:
			var size := .5*(start.y+end.y)-1.89
			blocks.put(side*2.14,1.89+size*.5,(start.z+end.z)*.5,.11,size,absf(start.z-end.z)+.01,
				Color("8fc7cc"))
	blocks.put(0,3.32,0,4.61,.112,.11,GOLD)
	# A small arched porch with glazed amber shutters.
	blocks.put(0,.91,1.576,1.161,1.411,.183,MOSS)
	blocks.put(0,.956,1.694,.991,1.393,.126,Color("316e58"))
	for k in range(-3,4):
		var x := k*.166
		var y := 1.673+.32*sqrt(1.-pow(k/3.461,2.))
		blocks.put(x,y,1.741,.194,.176,.767,LINEN if k%2 else LEAF)
		blocks.put(x,y-.121,1.987,.187,.134,.123,HONEY)
		blocks.put(x,y-.37,1.694,.142,.417,.129,Color("91ced8"))
	for s:float in [-1.,1.]:
		blocks.put(.579*s,.881,1.821,.119,1.477,.14,LINEN)
		blocks.put(.17*s,.869,1.792,.077,.127,.09,GOLD)
		lantern(Vector3(.82*s,1.058,1.62),.741)
	for j in 3:
		blocks.put(0,.294-.104*j,1.844+.139*j,1.22+.14*j,.116,.202,LINEN)
	for k in [-2.17,2.17]:
		blocks.put(k,3.52,0,.147,.39,.14,LINEN)
		blocks.put(k,3.746,0,.23,.23,.23,GOLD,Basis(Vector3.BACK,.785))
	for k: float in [-2.,1.381]:
		for j in 31:
			var angle := j*.073
			var y := 1.89+1.48*cos(minf(PI*.5,angle))-.11*maxi(0,j-21)
			var z := sin(minf(PI*.5,angle))*1.57
			var x := k+.099*cos(j*1.94)
			var color := MOSS.lerp(Color("b9dc43"),rng.randf())
			blocks.put(x,y,z,.223,.189,.233,color)
			blocks.put(x+.119,y+.1,z+.033,.133,.106,.139,color.lightened(.17))
			if j%5==1: blocks.put(x-.091,y+.021,z+.097,.115,.133,.127,LINEN)
	blocks.frame = Transform3D.IDENTITY
	var glass := ShaderMaterial.new()
	glass.shader = GLASS
	_flows.append(glass)
	var shell := panes.attach(root,"Sun room",glass)
	shell.transform = place
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _pump() -> void:
	var axis := Basis(Vector3.UP,-.14)
	var pedestal := Transform3D(axis,WHEEL)
	blocks.frame = pedestal
	blocks.put(0,-1.09,-.796,3.547,2.83,.72,WOOD)
	for k in range(-5,6):
		blocks.put(k*.346,-1.034,-.403,.321,2.66,.19,OAK if k%2 else HONEY)
		blocks.put(k*.346,-2.51,-.217,.358,.368,1.453,STONE)
	blocks.put(0,-2.311,-.117,4.16,.116,1.742,LINEN)
	for side: float in [-1.,1.]:
		for j in 5:
			blocks.put(1.18*side,-1.908+j*.378,-.32,.749,.223,.189,BARK)
	for side: float in [-1.,1.]:
		blocks.put(side*.81,-1.05,-.55,.31,2.71,.41,WOOD,Basis(Vector3.BACK,side*.32))
		blocks.put(side*.76,-2.13,-.57,.671,.48,.88,STONE)
		blocks.put(side*.77,-2.,-.57,.71,.137,.966,LINEN)
	blocks.put(0,.04,-.57,1.76,.4,.42,BARK)
	blocks.put(0,0,-.12,.33,.33,1.33,BRASS)
	# The small gear has an independent bearing on the pump housing.
	blocks.put(2.064,-2.021,-.22,.387,1.317,.441,OAK)
	blocks.put(2.064,-2.466,-.222,.611,.362,.637,STONE)
	blocks.put(2.064,-1.456,.08,.207,.202,.821,BRASS)
	blocks.put(2.064,-1.456,.472,.291,.294,.118,LEMON)
	blocks.frame = Transform3D.IDENTITY
	var saved := blocks
	blocks = Voxels.new()
	for j in 16:
		var turn := Basis(Vector3.BACK,j*TAU/16.)
		blocks.frame = Transform3D(turn,Vector3.ZERO)
		if j%2==0: blocks.put(0,.81,0,.183,1.62,.28,WOOD)
		blocks.put(0,1.37,0,.568,.27,.41,BARK)
		blocks.put(0,1.354,.151,.543,.171,.176,OAK)
		blocks.put(0,1.511,.112,.435,.29,.31,WAX)
		blocks.put(0,1.786,.114,.618,.381,.337,LEMON)
		blocks.put(0,2.017,.114,.422,.151,.264,LEMON)
		blocks.put(0,2.126,.114,.266,.111,.209,TIP)
		blocks.put(-.144,1.797,.298,.102,.361,.061,TIP)
		blocks.put(0,1.337,.276,.086,.086,.085,GOLD)
	blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	disk(Vector3.UP*.21,.431,.22,WOOD)
	disk(Vector3.UP*.34,.354,.13,LEMON,6)
	disk(Vector3.UP*.43,.208,.17,BRASS,6)
	rotor = blocks.attach(root,"Sunflower wheel",material)
	rotor.transform = pedestal
	blocks = Voxels.new()
	for j in 11:
		var a := Basis(Vector3.BACK,j*TAU/11.)
		blocks.box(a*Vector3.UP*.744,Vector3(.221,.21,.237),OAK,a)
		blocks.box(a*Vector3.UP*.591,Vector3(.377,.186,.341),BARK,a)
		if j%2: blocks.box(a*Vector3.UP*.284,Vector3(.099,.62,.257),GOLD,a)
	gear = blocks.attach(root,"Reduction gear",material)
	gear.position = pedestal*Vector3(2.064,-1.456,.261)
	blocks = saved

func _hive(at: Vector3, scale: float) -> void:
	blocks.frame = framing(at,-.4*sin(at.x),scale)
	blocks.put(0,.121,0,1.041,.266,1.038,OAK)
	blocks.put(0,.284,0,1.143,.113,1.138,BARK)
	for i in 6:
		var r := .537-.012*(i-1)*(i-1)
		disk(Vector3.UP*(.43+.181*i),r,.177,LEMON if i%2 else WAX,8)
	blocks.put(0,.572,.536,.247,.287,.058,BARK)
	blocks.put(0,.391,.641,.49,.066,.231,HONEY)
	blocks.put(0,1.52,0,.073,.196,.106,MOSS)
	blocks.put(.104,1.599,0,.31,.092,.177,LEAF,Basis(Vector3.BACK,.31))
	blocks.frame = Transform3D.IDENTITY

func _bee() -> void:
	var bee := Voxels.new()
	bee.put(0,0,0,.481,.501,.752,LEMON)
	for i in 2:
		bee.put(0,0,-.193+i*.274,.514,.527,.129,BARK)
	bee.put(0,.031,.372,.56,.473,.288,LEMON)
	bee.put(0,-.024,-.421,.098,.119,.171,BARK)
	for s: float in [-1.,1.]:
		bee.put(s*.161,.047,.529,.089,.117,.071,SLATE)
		bee.put(s*.177,.077,.569,.027,.033,.028,LINEN)
		bee.put(s*.177,.336,.414,.049,.189,.049,WOOD,Basis(Vector3.BACK,-s*.48))
		bee.put(s*.22,.426,.416,.09,.092,.096,WAX)
	var worker := bee.attach(root,"Pollinator",material)
	workers.append(worker)
	for s: float in [-1.,1.]:
		var wing := Voxels.new()
		wing.put(s*.234,.006,-.047,.484,.081,.341,LINEN)
		wing.put(s*.48,.026,-.099,.203,.087,.214,Color("d0f3fa"))
		var vane := wing.attach(worker,"Wax wing",material,false)
		vane.position = Vector3(s*.127,.218,.016)
		wings.append(vane)

func animate(t: float) -> void:
	super.animate(t)
	var axis := Basis(Vector3.UP,-.14)
	var angle := t*.461+.063*sin(1.61*t)
	rotor.basis = axis*Basis(Vector3.BACK,angle)
	gear.basis = axis*Basis(Vector3.BACK,-angle*16./11.)
	for i in workers.size():
		var u := .421*t+2.094*i
		var pos := Vector3(7.18*sin(u),2.467+.37*cos(t*2.941+i),-5.94+1.15*sin(2.*u))
		var forward := atan2(7.18*cos(u),2.3*cos(2.*u))
		workers[i].transform = Transform3D(Basis(Vector3.UP,forward)*Basis(Vector3.RIGHT,.156*sin(t*1.44+i)),pos)
		var beat := .641+.58*sin(t*36.14+i)
		wings[2*i].rotation.z = -beat
		wings[2*i+1].rotation.z = beat
