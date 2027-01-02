extends "res://world/atelier.gd"
## The sunken city. The arena and causeway share world-space caustics. The
## island is supported by an aqueduct, with a deeper tidal slot at its centre.
const ReefLight := preload("res://world/undersea.gdshader")
const Nautilus := preload("res://world/nautilus.gd")
const Manta := preload("res://world/manta.gd")
const Coral := preload("res://world/coral.gd")
const Abyss := preload("res://world/abyss.gd")
const CALCITE := Color("ddd5b9")
const MARBLE := Color("fff1cd")
const GRANITE := Color("798892")
const TURQUOISE := Color("286a73")
const SEAFOAM := Color("65aa9d")
const DEEP := Color("153d53")
const PATINA := Color("225750")
const BRONZE := Color("7a4422")
const GLAZE := Color("32c3e9")
const SUN := Color("ffe08a")
var sand := ShaderMaterial.new()
var nautilus := Nautilus.new()
var manta := Manta.new()
var coral := Coral.new()
var abyss := Abyss.new()
var masonry := Voxels.new()
var _iris:Node3D
var _iris_axis:Transform3D
var _leaves:Array[Node3D]=[]
var _canopy:Node3D
var _hinge:Transform3D
var _valve:Node3D
var _wheel_frame:Transform3D
var _pumps: Array[Node3D] = []
var _spindles: Array[Transform3D] = []

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	rng.seed = 67179
	root = host
	layout = land
	material = mat
	sand.shader = ReefLight
	sand.set_shader_parameter("substrate",1)

func _draw(_torrent: Material) -> void:
	_bank()
	_aqueduct()
	_reef_span()
	_sea_lanterns()
	_airlock()
	_pearl()
	nautilus.build(root,layout,material,_torrent)
	manta.build(root,layout,material,_torrent)
	coral.build(root,layout,material,_torrent)
	abyss.build(root,layout,material,_torrent)
	masonry.attach(root,"Sunken arches",material)
	masonry = null

func set_quality(q: int) -> void:
	super.set_quality(q)
	nautilus.set_quality(q)
	manta.set_quality(q)
	coral.set_quality(q)
	abyss.set_quality(q)
	material.set_shader_parameter("detail",q)
	sand.set_shader_parameter("detail",q)

func animate(t: float) -> void:
	super.animate(t)
	nautilus.animate(t)
	manta.animate(t)
	abyss.animate(t)
	sand.set_shader_parameter("moment",t)
	var surge:=smoothstep(-.463,.731,cos(t*.827))
	_iris.transform=_iris_axis*Transform3D(Basis(Vector3.BACK,.23+.271*surge),Vector3.ZERO)
	for j in _leaves.size():
		var a:=TAU*j/_leaves.size()
		var axis:=Basis(Vector3.BACK,a)
		var pose:=axis*Basis(Vector3.BACK,.119+.614*surge)
		_leaves[j].transform=Transform3D(pose,axis*Vector3(.0,.93,.0))
	_valve.transform=_wheel_frame*Transform3D(Basis(Vector3.BACK,1.687*surge),Vector3.ZERO)
	var crest:=smoothstep(-.56,.939,sin(.791*t+.246))
	_canopy.transform=_hinge*Transform3D(Basis(Vector3.RIGHT,-.18+.442*crest),Vector3.ZERO)
	for i in _pumps.size():
		var lift:=.067*cos(t*1.511)+.176*(1.-crest)
		var drift := .092*sin(t*1.022)
		_pumps[i].transform = _spindles[i]*Transform3D(Basis(Vector3.UP,drift),Vector3.UP*lift)

func _bank() -> void:
	var bed := Faces.new()
	var stonework := Faces.new()
	var ground := Color("79c7a9")
	var light := Color("bad790")
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			var level := layout.tile(x,z)
			if level==Layout.VOID:
				continue
			var cell := Layout.centre(x,z)
			var p := Vector3(cell.x,0,cell.y)
			if level==Layout.BED:
				stonework.top(p+Vector3.DOWN*3.962, .5, .5, Color("1e6873"))
				continue
			var depth := minf(1.,.19*layout.road2_at(x,z))
			var pool := .16*sin(p.z*.783+p.x*.622)+.08*cos(p.x*1.937-p.z*1.182)
			var edge := .053+.302*depth
			var grass := ground.lerp(light,clampf(.51+pool+rng.randf_range(-.092,.082),0.,1.))
			var banks := 0
			var axis := Vector2i.ZERO
			var trench := false
			for n: Vector2i in NEIGHBORS:
				var beside := layout.tile(x+n.x,z+n.y)
				if beside!=0.:
					banks += 1
					axis += n
					if beside==Layout.BED:
						trench = true
			if banks>0:
				var outward := Vector3(axis.x,0,axis.y).normalized()
				var base := 3.971 if trench else rng.randf_range(2.377,5.662)
				_ledge(p,outward,base,trench,layout.road2_at(x,z))
				grass = grass.lerp(TURQUOISE,.188)
			grass = grass.darkened(edge*.114)
			bed.top(p,.5,.5,grass,.021)
			stonework.top(p+Vector3.DOWN*.353,.5,.5,Color("65948e"))
	# Bottom of the stone canopy is visible from beneath the shelf.
	for j in range(0,stonework.indices.size(),3):
		var i := stonework.indices[j]
		if stonework.vertices[i].y > -1.:
			stonework.indices[j] = stonework.indices[j+2]
			stonework.indices[j+2] = i
			for v in range(i,i+3):
				stonework.normals[v] = Vector3.DOWN
	bed.attach(root,"Sea glass sand",sand)
	stonework.attach(root,"Ancient ceiling",sand)

func _ledge(p: Vector3,n: Vector3,depth: float,trench: bool,road2: float) -> void:
	var r := rng.randf()
	var rock := GRANITE.lerp(CALCITE,r)
	var shade := DEEP.lerp(TURQUOISE,rng.randf())
	var close := road2<1.453
	# The deeper openings are left free for the arcade's springing piers.
	var colonnade:=p.z>3.366 and (p.x<-.428 or p.z>6.927) and not trench
	if colonnade:
		depth = rng.randf_range(.813,1.343)
	masonry.gradient = .359
	masonry.box(p+Vector3.DOWN*depth*.5,Vector3(.501,depth,.501),shade)
	var below := rng.randf_range(.403,.867)
	masonry.box(p+n*.084+Vector3.DOWN*below*.531,Vector3(.481,below,.477),rock.lerp(TURQUOISE,.314))
	if depth>2. and rng.randf()<.64:
		var stem := depth*rng.randf_range(.513,.947)
		masonry.box(p+n*.237+Vector3.DOWN*(.448+stem*.5),Vector3(.294,stem,.287),shade.lerp(SEAFOAM,.253))
		masonry.box(p+n*.239+Vector3.DOWN*.726,Vector3(.361,.106,.363),shade.lerp(CALCITE,.376))
	if close:
		return
	var rise := .058+.146*r
	if not trench and rng.randf()<.327:
		rise += rng.randf_range(.116,.452)
	masonry.gradient = .167
	masonry.box(p+n*.103+Vector3.UP*(rise-.186),Vector3(.497,.373,.496),rock)
	masonry.box(p+n*.096+Vector3.UP*(rise+.014),Vector3(.489,.067,.482),rock.lerp(MARBLE,.546))
	if rng.randf()<.646:
		var s := rng.randf_range(.14,.317)
		var q := p+n*.246+Vector3.UP*(rise-.273)
		masonry.box(q,Vector3(.292,s,.299),rock.lerp(GRANITE,.413))
		masonry.box(q+Vector3.UP*s*.484,Vector3(.282,.06,.287),CALCITE)
	if rng.randf()<.417:
		masonry.box(p-n*.185+Vector3.UP*.057,Vector3(.176,.179,.214),rock.lerp(MARBLE,.28))
	if not trench and rng.randf()<.47:
		for j in rng.randi_range(2,6):
			var l := rng.randf_range(.58,2.17)
			var q := p+n*.452+Vector3(rng.randf_range(-.126,.126),0,rng.randf_range(-.126,.126))
			masonry.sway = .091
			masonry.box(q+Vector3.DOWN*(l*.5+.195),Vector3(.072,l,.081),Color("247463"))
			for k in 4:
				masonry.box(q+Vector3(.038*cos(k),-l*(.19*k+.33),.058*sin(k)),Vector3(.097,.168,.098),Color("43945d"))
		masonry.sway = 0.

func _aqueduct() -> void:
	# Straight courses on a stepped contour, each running at its own depth.
	for reach: Vector4 in [
		Vector4(-12.53,3.893,.21,2.474),Vector4(-10.132,4.836,.344,2.688),
		Vector4(-7.582,5.638,.23,2.841),Vector4(-4.867,6.016,.343,2.584),
		Vector4(-2.56,7.14,.53,2.547),Vector4(-.579,8.11,.478,2.618)
	]:
		var frame := Transform3D(Basis(Vector3.UP,-reach.z),Vector3(reach.x,-2.916,reach.y))
		_arcade(frame,reach.w*.5,.478,Color("387d82"),.119)
	_deep_arcade()
	for i in 5:
		var frame := Transform3D(Basis(Vector3.UP,.759),Vector3(-7.678-1.814*i,-6.614,6.183+1.721*i))
		_arcade(frame,1.326,.546,TURQUOISE,.134)

func _arcade(frame: Transform3D,r: float,thickness: float,col: Color,lip: float) -> void:
	var origin := masonry.frame
	masonry.frame = frame
	masonry.gradient = .183
	var inner := r-.286
	var height := inner+.281
	for side: float in [-1.,1.]:
		var x := side*(r-.151)
		masonry.put(x,-2.842,0,.412,5.921,thickness,col.darkened(.224))
		masonry.put(x,-.113,0,.527,.261,thickness+.213,col.lerp(SEAFOAM,.361))
		masonry.put(x,-.314,0,.472,.117,thickness+.14,col.darkened(.24))
		masonry.put(x,-.786,0,.419,.116,thickness+.088,col)
		for u: float in [-.08,.08]:
			masonry.put(x+u,-2.11,.51*thickness,.052,3.437,.049,col)
	for j in 13:
		var a := (j+.5)*PI/13
		var rot := Basis(Vector3.BACK,a-PI*.5)
		var y := inner*sin(a)
		var x := inner*cos(a)
		var c := col.lerp(SEAFOAM,.11+.117*sin(7.63*j))
		var half := (height-y)*.5
		masonry.put(x,half+y,0,inner*.254,2.*half,thickness,c.darkened(.117))
		var w := .246*inner
		masonry.box(rot*Vector3.UP*(inner+.039),Vector3(w,.259,thickness+lip),c,rot)
		if j==6:
			masonry.box(rot*Vector3.UP*inner,Vector3(.299,.441,thickness+.18),c.lightened(.071),rot)
	masonry.put(0,height+.073,0,2.*r,.156,thickness+.141,col.lerp(SEAFOAM,.324))
	masonry.frame = origin

func _sea_lanterns() -> void:
	# Anemones have colonised the drowned arcade. Drooping luminous stamens
	# bend with the current in the same draw as the surrounding stonework.
	for ledge: Vector4 in [Vector4(-12.391,4.398,-1.196,.86),Vector4(-9.977,5.441,-1.413,1.18),
		Vector4(-7.618,6.371,-1.311,.67),Vector4(-4.702,6.615,-1.393,1.074),
		Vector4(-2.453,7.793,-1.486,.754),Vector4(.03,8.546,-1.31,1.11),
		Vector4(3.366,9.896,-.741,.753),Vector4(6.321,9.542,-.57,.927),
		Vector4(10.273,8.406,-.73,1.284),Vector4(12.349,7.676,-.814,.711)]:
		var origin := Vector3(ledge.x,ledge.z,ledge.y)
		origin.z += .981 if ledge.x<1. else .658
		masonry.frame = Transform3D(Basis(Vector3.UP,ledge.x*.044).scaled(Vector3.ONE*ledge.w),origin)
		masonry.put(0,-.124,-.681,.513,.326,1.752,PATINA)
		masonry.put(.0,-.238,-.167,.611,.126,.627,TURQUOISE)
		masonry.put(.0,-.431,-.212,.371,.379,.436,SEAFOAM)
		for k in 9:
			var axis := Basis(Vector3.UP,k*TAU/9.)
			var tint := Color("c44185").lerp(Color("f95a3b"),.5+.44*sin(ledge.x*.82))
			masonry.sway = .061
			masonry.box(axis*Vector3(0,.091,.284),Vector3(.227,.171,.519),tint,axis*Basis(Vector3.RIGHT,-.479))
			masonry.box(axis*Vector3(0,.249,.478),Vector3(.164,.127,.207),tint.lightened(.36),axis)
			if k%2==0:continue
			var end := -.911+.343*cos(2.867*k+ledge.x)
			masonry.sway = .133
			masonry.box(axis*Vector3(0,end*.5,.286),Vector3(.049,-end,.05),SEAFOAM,axis)
			masonry.glow = 2.116
			masonry.box(axis*Vector3(0,end,.286),Vector3(.126,.237,.133),GLAZE,axis)
			masonry.glow = 0.
		masonry.glow = 1.17
		masonry.put(0,.113,0,.327,.346,.333,SUN)
		masonry.sway = 0.
		masonry.glow = 0.
		if ledge.w<.9: continue
		# A fan coral surrounds the lamp. Both its branches and its polyps
		# follow the same current, with the greatest bend nearest the tips.
		var root_tip:=Vector3(.093,-1.734,.387)
		masonry.beam(root_tip,Vector3(.073,-.283,.0),.127,.139,PATINA)
		masonry.box(root_tip,Vector3(.257,.257,.239),HONEY,Basis(Vector3.BACK,.784))
		for k in range(-4,5):
			var axis := Basis(Vector3.BACK,k*.269)
			var end := root_tip+axis*Vector3.UP*(.896+.172*cos(k*3.768))
			masonry.sway = .054
			masonry.box(root_tip.lerp(end,.5),Vector3(.089,end.distance_to(root_tip),.11),
				Color("bc3d59"),axis)
			masonry.glow = .741
			for side: float in [-1.,1.]:
				var head := end+axis*Vector3(side*.119,.143,.0)
				masonry.detail().beam(end,head,.058,.069,Color("f68066"))
				masonry.detail().box(head,Vector3.ONE*.091,Color("ffb956"))
			masonry.glow = 0.
		masonry.sway = 0.
	masonry.frame = Transform3D.IDENTITY

func _reef_span() -> void:
	var bearing := Basis(Vector3.UP,.662)
	var anchor := Vector3(-1.113,-2.018,.011)
	_arcade(Transform3D(bearing,anchor),1.758,1.531,Color("b7b091"),.093)
	var frame := Transform3D(bearing,anchor)
	masonry.frame = frame
	for side: float in [-1.,1.]:
		for j in 17:
			var a := (j+.5)*PI/17
			var rot := Basis(Vector3.BACK,a-PI*.5)
			var point := rot*Vector3.UP*1.472
			point.z = side*.8
			var sandstone := CALCITE.lerp(MARBLE,.526+.273*cos(8.371*j))
			masonry.box(point,Vector3(.267,.289,.119),sandstone,rot)
			masonry.box(point+rot*Vector3.DOWN*.121,Vector3(.262,.031,.141),HONEY,rot)
	masonry.frame = Transform3D.IDENTITY

func _airlock() -> void:
	var p := layout.path[0]
	var f := p.direction_to(layout.path[1])
	var yaw := atan2(f.x,f.y)
	var frame := Transform3D(Basis(Vector3.UP,yaw),Vector3(p.x,1.061,p.y))
	blocks.frame = frame
	var rot := Basis(Vector3.RIGHT,PI*.5)
	# Riveted pressure tube sunk into the western apron.
	for band: Vector4 in [
		Vector4(-1.722,1.163,.413,.582),Vector4(-1.483,1.387,.289,.457),
		Vector4(-1.226,1.514,.352,.341),Vector4(-.853,1.583,.462,.297),
		Vector4(-.471,1.536,.324,.271),Vector4(-.191,1.439,.241,.224)
	]:
		var bronze := BRONZE.lerp(OAK,.391+.313*cos(band.x*3.346))
		tube(Transform3D(rot,Vector3(0,0,band.x)),band.y,band.z,band.w,bronze,24)
	tube(Transform3D(rot,Vector3(0,0,-.058)),1.388,.174,.258,BRONZE,24)
	tube(Transform3D(rot,Vector3(0,0,.074)),1.372,.173,.181,GOLD,24)
	tube(Transform3D(rot,Vector3(0,0,.176)),1.187,.078,.048,HONEY,24)
	tube(Transform3D(rot,Vector3(0,0,-.741)),1.179,1.561,.08,Color("67311f"),24)
	for z in [-.329,-.923,-1.427]:
		tube(Transform3D(rot,Vector3(0,0,z)),1.117,.154,.089,Color("8c5029"),24)
		tube(Transform3D(rot,Vector3(0,0,z-.073)),1.1,.052,.051,Color("b47431"),24)
	blocks.frame = frame*Transform3D(rot,Vector3.ZERO)
	disk(Vector3.DOWN*1.631,1.193,.148,Color("211d21"),24)
	blocks.frame = frame
	for j in 24:
		var axis := Basis(Vector3.BACK,TAU*j/24)
		var q := axis*Vector3.UP
		if j%3==1:
			blocks.box(q*1.527+Vector3.FORWARD*.753,Vector3(.208,.208,1.063),BRONZE,axis)
			blocks.box(q*1.628+Vector3.FORWARD*.753,Vector3(.116,.052,1.049),HONEY,axis)
		blocks.box(q*1.278+Vector3.BACK*.172,Vector3(.081,.093,.072),BRASS,axis)
		blocks.box(q*1.278+Vector3.BACK*.203,Vector3(.071,.068,.023),SUN,axis)
	# The foreground edge of the road remains level where the tube meets it.
	for i in 6:
		blocks.put(0,-1.051,-.124-.214*i,1.719,.099,.198,OAK.lerp(BRONZE,i*.19))
	for side: float in [-1.,1.]:
		blocks.put(.871*side,-1.034,-.676,.096,.139,1.523,GOLD)
		blocks.put(1.137*side,-.821,-.713,.502,.457,1.779,BRONZE)
		blocks.put(1.146*side,-.653,-.709,.424,.091,1.869,BRASS)
		blocks.put(1.348*side,-.219,-.212,.318,.261,.457,PATINA)
		blocks.put(1.346*side,.517,-.179,.288,.217,.453,BRASS)
		blocks.put(1.352*side,.498,.061,.173,.166,.111,SUN)
	blocks.frame = frame.translated_local(Vector3(0,1.551,-.792))
	disk(Vector3.ZERO,.627,.141,BRONZE,16)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.099),.672,.097,.132,GOLD,16)
	blocks.glow = .214
	for j in 4:
		disk(Vector3.UP*(.139+.056*j),.566-.073*j,.093,Color("1678a6"),16)
	blocks.glow = 0.
	disk(Vector3.UP*.371,.239,.067,GOLD,16)
	disk(Vector3.UP*.454,.133,.183,BRASS,12)
	disk(Vector3.UP*.547,.186,.066,BRONZE,12)
	for j in 8:
		var axis := Basis(Vector3.UP,j*PI*.25)
		blocks.beam(axis*Vector3(0,.161,.591),axis*Vector3(0,.358,.206),.038,.039,GOLD)
		blocks.box(axis*Vector3(0,.089,.659),Vector3(.071,.068,.083),SUN,axis)
	blocks.frame = frame
	_hatch(frame,rot)
	_pressure(frame)
	blocks.frame = Transform3D.IDENTITY
	accent(frame*Vector3(0,.316,-.195),1.453,2.89,Color("ff9831"))

func _hatch(frame: Transform3D,rot: Basis) -> void:
	var pivot := frame.translated_local(Vector3(1.328,-.107,.049))
	blocks.frame = pivot
	blocks.put(0,0,0,.127,1.286,.12,BRASS)
	for sign_z: float in [-1.,1.]:
		blocks.put(0,.447*sign_z,0,.191,.248,.186,GOLD)
		blocks.put(.104,.447*sign_z,.073,.348,.117,.131,BRASS)
	var hatch := pivot*Transform3D(Basis(Vector3.UP,.238).scaled(Vector3.ONE*.913),Vector3(.849,.014,-.206))
	blocks.frame = hatch
	tube(Transform3D(rot,Vector3.ZERO),.936,.217,.271,GOLD,22)
	tube(Transform3D(rot,Vector3.BACK*.097),.849,.131,.211,OAK,22)
	tube(Transform3D(rot,Vector3.BACK*.159),.703,.067,.087,GOLD,22)
	blocks.frame = hatch*Transform3D(rot,Vector3.ZERO)
	blocks.glow = .237
	disk(Vector3.UP*.117,.654,.063,Color("1689a6"),20)
	blocks.glow = 0.
	blocks.frame = hatch
	for j in 16:
		var axis := Basis(Vector3.BACK,j*PI*.125)
		blocks.box(axis*Vector3(0,.794,.191),Vector3(.071,.062,.076),BRONZE,axis)
	for side: float in [-1.,1.]:
		blocks.put(.228*side,0,.214,.064,1.271,.071,BRONZE)
		blocks.put(0,.214*side,.218,1.273,.056,.077,BRONZE)
		blocks.put(-.021,.228*side,.254,1.253,.026,.041,HONEY)
		blocks.put(-.227*side,0,.255,.032,1.268,.039,HONEY)
	blocks.put(0,0,.229,.147,.158,.174,GOLD)

func _pearl() -> void:
	var p := layout.path[-1]
	var frame := Transform3D(Basis(Vector3.UP,-.148),Vector3(p.x+.819,.079,p.y+.243))
	blocks.frame = frame
	blocks.put(0,.023,.031,1.991,.21,.93,BRONZE)
	blocks.put(0,.162,.037,1.931,.117,.943,GOLD)
	blocks.put(0,.228,.061,1.739,.064,.789,CALCITE)
	for side: float in [-1.,1.]:
		var x := side*.774
		blocks.put(x,.21,.136,.18,.529,.796,BRASS)
		blocks.put(x,.427,.169,.246,.12,.66,HONEY)
		blocks.put(x,.531,.349,.128,.207,.136,GOLD)
		blocks.put(x,.647,.344,.164,.104,.169,SUN)
	var hinge:=frame.translated_local(Vector3(.0,.179,-.29))
	_hinge=hinge.translated_local(Vector3(.51,.0,-.126))
	var main:=blocks
	blocks=Voxels.new()
	var fan:=Basis(Vector3.BACK,-.461)*Basis(Vector3.RIGHT,-.111)
	_scallop(Transform3D(fan.scaled(Vector3(.986,1.018,1.034)),Vector3.ZERO),false)
	for s:float in [-1.,1.]:
		blocks.put(s*.47,.0,.0,.531,.243,.244,GOLD)
		blocks.put(s*.47,.0,.078,.371,.163,.217,BRONZE)
	_canopy=blocks.attach(root,"Scallop upper valve",material)
	blocks=main
	var lower:=hinge.translated_local(Vector3(.0,.124,.162))
	_scallop(lower*Transform3D(Basis(Vector3.RIGHT,1.459),Vector3.ZERO),true)
	blocks.frame = Transform3D.IDENTITY
	var jewel := Voxels.new()
	jewel.sway = -1.
	jewel.glow = .291
	for y in range(-8,9):
		for x in range(-8,9):
			var r := 68.-x*x-y*y
			if r>0.:
				var color := Color("c08186").lerp(Color("fbeadc"),.5+.48*cos(.317*y+.127*x-.717))
				if x>3:
					color = color.lerp(Color("77c6d5"),.089*(x-3))
				var radius := .077*sqrt(r)
				jewel.put(x*.077,y*.077,0,.078,.078,2.*radius,color)
				if Vector2(x,y).distance_to(Vector2(-3,3))<1.941:
					jewel.glow = 1.213
					jewel.put(x*.077,y*.077,radius,.072,.074,.043,Color.WHITE)
					jewel.glow = .291
	_pumps.append(jewel.attach(root,"Pearl of the tide",material))
	_spindles.append(frame.translated_local(Vector3(0,.911,.429)))
	accent(frame*Vector3(0,1.081,.618),1.961,2.92,Color("ffc676"))

func _scallop(frame: Transform3D,lower: bool) -> void:
	blocks.frame = frame
	blocks.sway = -1.
	var scale := .571 if lower else 1.
	for j in range(-8,9):
		var a := j*.133
		var axis := Basis(Vector3.BACK,a)
		var radius := (2.451-.646*absf(a))*scale
		var broad := 10 if lower else 14
		var tone := Color("a2432c").lerp(Color("ffae71"),.497+.495*cos(2.951*j))
		for k in broad:
			var u := (k+.5)/broad
			var z := -.296*sin(u*2.957)*scale+.056*cos(j*PI)
			var pos := axis*Vector3(0,u*radius,z)
			var w := .151*u*radius+.017
			var h := radius/broad+.071
			var tilt := axis*Basis(Vector3.RIGHT,-.329*cos(2.941*u))
			var color := tone.lerp(Color("ffe1b2"),.177+.163*sin(u*4.427))
			blocks.box(pos,Vector3(w,h,.177),color,tilt)
			if k==broad-1:
				blocks.box(pos+axis*Vector3.UP*.096,Vector3(w*.891,.139,.201),MARBLE,tilt)
				blocks.box(pos+axis*Vector3(.0,.14,.018),Vector3(w*.613,.107,.216),SUN,tilt)
			elif j%2==0:
				blocks.box(pos+Vector3.BACK*.083,Vector3(w*.467,h,.072),Color("ffcb9d"),tilt)
	blocks.sway = 0.

func _pressure(frame:Transform3D)->void:
	# An inner iris sits behind the grate, completely behind the spawn plane.
	# Each blade pivots about a pin in the same rotating crown.
	_iris=Node3D.new()
	_iris.name="Rotating diaphragm"
	root.add_child(_iris)
	_iris_axis=frame.translated_local(Vector3(.0,.0,-1.473))
	var leaf:=Voxels.new()
	for i in 9:
		var u:=(i+.5)/9.
		var w:=.661-.41*u
		leaf.put(.044+.138*sin(PI*u),-.099*i,.01*i,w,.13,.036,BRONZE.lerp(PATINA,u))
		leaf.put(.046+.138*sin(PI*u)+.477*w,-.099*i,.01*i+.027,.047,.119,.031,HONEY)
	leaf.put(.0,.0,.074,.161,.149,.114,GOLD)
	leaf.put(.0,.0,.167,.081,.081,.057,SUN)
	var proto:=leaf.attach(_iris,"Brass vane",material)
	for j in 9:
		var vane:=proto if j==0 else proto.duplicate() as MultiMeshInstance3D
		if j:_iris.add_child(vane)
		_leaves.append(vane)
	var spin:=Basis(Vector3.RIGHT,PI*.5)
	blocks.frame=frame*Transform3D(spin,Vector3(.0,.0,-1.526))
	blocks.glow=1.199
	disk(Vector3.ZERO,.998,.043,Color("218bd6"),24)
	blocks.glow=.0
	blocks.frame=frame
	for j in 16:
		var turn:=Basis(Vector3.BACK,TAU*j/16.)
		var centre:=turn*Vector3(.0,.988,-.484)
		blocks.box(centre,Vector3(.373,.113,.183),PATINA,turn)
		blocks.glow=1.871
		blocks.box(centre+Vector3.BACK*.097,Vector3(.241,.067,.043),GLAZE if j%4 else SUN,turn)
		blocks.glow=.0
	blocks.frame=frame.translated_local(Vector3(.0,.0,-.841))
	for s:float in [-1.,1.]:
		var a:=Vector3(.551*s,1.633,.0)
		blocks.box(a,Vector3(.241,.19,.329),BRONZE)
		for j in 13:
			var axis:=Basis(Vector3.BACK,(-.191-.131*j)*s)
			var b:=axis*Vector3(.0,1.643,.0)
			blocks.beam(a,b,.111,.097,GOLD)
			blocks.detail().box(b,Vector3(.153,.117,.131),PATINA,axis)
			a=b
	blocks.frame=Transform3D.IDENTITY
	var pivot:=frame.translated_local(Vector3(1.328,-.107,.049))
	var hatch:=pivot*Transform3D(Basis(Vector3.UP,.238).scaled(Vector3.ONE*.913),Vector3(.849,.014,-.206))
	_wheel_frame=hatch.translated_local(Vector3(.0,.0,.341))
	_valve=spur_wheel(root,"Flood valve",.364,16,5,BRASS,SUN)

func _deep_arcade()->void:
	# Follow both faces of the shelf. The masonry sits ahead of the
	# vertical drop, allowing real negative space between the piers.
	var bank:=PackedVector3Array([
		Vector3(-14.526,-3.127,3.841),Vector3(-11.146,-3.127,4.929),
		Vector3(-7.842,-3.127,6.413),Vector3(-4.134,-3.127,7.134),
		Vector3(-1.486,-3.127,9.211),Vector3(2.212,-3.127,9.932),
		Vector3(6.117,-3.127,9.912),Vector3(9.534,-3.127,9.038),
		Vector3(13.149,-3.127,7.577),Vector3(15.316,-3.127,5.716)])
	for i in range(1,bank.size()):
		var a:=bank[i-1]
		var b:=bank[i]
		var d:=b-a
		var r:=d.length()*.5
		var frame:=framing((a+b)*.5,atan2(-d.z,d.x))
		var sandstone:=SEAFOAM.lerp(TURQUOISE,.331+.227*sin(i))
		_arcade(frame,r,1.104,sandstone,.157)
		masonry.frame=frame
		for j in 17:
			var spin:=Basis(Vector3.BACK,(j-8.)*PI/17.)
			var q:=spin*Vector3(.0,r-.164,.684)
			var w:=.182*(r-.197)
			var tile:=sandstone.lerp(CALCITE,.131+.179*absf(cos(j*1.391)))
			masonry.box(q,Vector3(w,.214,.366),tile,spin)
			masonry.box(q+spin*Vector3(.0,.118,.164),Vector3(w,.057,.137),MARBLE if j%2 else SEAFOAM,spin)
			masonry.detail().box(q+spin*Vector3(.0,-.077,.191),Vector3(w,.038,.069),PATINA,spin)
		masonry.box(Vector3(.0,r-.121,.919),Vector3(.341,.347,.247),TURQUOISE,Basis(Vector3.BACK,.785))
		masonry.glow=.937
		masonry.box(Vector3(.0,r-.118,1.049),Vector3(.191,.191,.055),GLAZE,Basis(Vector3.BACK,.785))
		masonry.glow=.0
		for s:float in [-1.,1.]:
			var foot:=Vector3(s*(r-.196),.0,.597)
			for k in 13:
				var p:=foot-Vector3.UP*(k*.419+.083)
				masonry.box(p,Vector3(.411,.403,.441),sandstone.darkened(.274+.17*cos(k*2.84)))
				if k%5==0:
					masonry.box(p,Vector3(.558,.143,.613),SEAFOAM)
					masonry.box(p+Vector3.UP*.113,Vector3(.441,.063,.496),CALCITE)
		for k in 8:
			var x:=(k-3.5)*r*.249
			masonry.put(x,1.812,.0,r*.253,.347,1.519,PATINA if k%2 else TURQUOISE)
			masonry.put(x,2.045,.0,r*.251,.139,1.611,sandstone)
			masonry.detail().put(x,2.183,.18,r*.219,.123,1.171,GRANITE)
		masonry.frame=Transform3D.IDENTITY
