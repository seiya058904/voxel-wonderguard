extends "res://world/atelier.gd"
## Outlying submerged arcades and the diving boat. Their coordinates sit
## outside the arena's footprint, leaving the battle deck stationary.
const ReefLight := preload("res://world/undersea.gdshader")
const Wake := preload("res://world/bubbles.gdshader")
const Sweep := preload("res://world/sub_beam.gdshader")
const TURQUOISE := Color("247b89")
const MIDNIGHT := Color("164256")
const TEAL := Color("3b8992")
const PATINA := Color("287478")
const GRANITE := Color("858a8a")
const LIMESTONE := Color("cdc3a7")
const MARBLE := Color("e4dece")
const BRONZE := Color("aa4d1e")
const SHADOW := Color("6d3826")
const HULL := Color("ef8a22")
const IRIS := Color("155684")
const GLASS := Color("21d4e4")
const SUN := Color("ffe683")
var sub: Node3D
var propeller: Node3D
var scope:Node3D
var _foils:Array[Node3D]=[]
var _wash:MultiMeshInstance3D
var _lamp:MeshInstance3D
var bubbles: MultiMeshInstance3D
var searchlight: MeshInstance3D
var wake := ShaderMaterial.new()
var beam := ShaderMaterial.new()
var blue := ShaderMaterial.new()
var brass := ShaderMaterial.new()

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	sub = Node3D.new()
	rng.seed = 69251
	root = host
	layout = land
	material = mat
	blue.shader = ReefLight
	blue.set_shader_parameter("district",1)
	brass.shader = ReefLight
	brass.set_shader_parameter("district",2)
	beam.shader = Sweep
	wake.shader = Wake

func _draw(_torrent: Material) -> void:
	_sea_temple()
	blocks.attach(root,"Sea temple lintels",material)
	blocks = Voxels.new()
	_trenches()
	blocks.attach(root,"Submerged city",blue,false)
	blocks = Voxels.new()
	_swimmer()
	_plume()

func finish() -> void:
	blocks = null

func set_quality(q: int) -> void:
	blue.set_shader_parameter("detail",maxi(0,q-1))
	brass.set_shader_parameter("detail",q)
	bubbles.visible = q>0
	searchlight.visible=q>=1
	_lamp.visible=q>=2
	_wash.visible=q>=1

func animate(t: float) -> void:
	blue.set_shader_parameter("moment",t)
	brass.set_shader_parameter("moment",t)
	wake.set_shader_parameter("moment",t)
	beam.set_shader_parameter("moment",t)
	var a := t*.188
	var p := Vector3(-11.71+2.417*sin(a-.479),-3.173+.473*cos(.672*t),9.077+.723*sin(a+.492))
	var pitch := -.047+.113*sin(.713*t)
	var yaw:=.879+.337*sin(.372*t)
	var roll := .085*sin(.86*t+.736)
	sub.transform = Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)*Basis(Vector3.BACK,roll)*Basis.from_scale(Vector3.ONE*1.247),p)
	propeller.rotation.z=t*9.377+.673*sin(t*1.779)
	scope.rotation=Vector3(.239+.151*sin(.963*t),.586*sin(1.417*t)+.257*cos(.712*t),.0)
	for j in _foils.size():
		_foils[j].rotation.x=.073+.208*cos(t*1.738)+(.18 if j==0 else -.18)*sin(t*.86+.736)

func _sea_temple() -> void:
	# A pair of crumbling lintels frames the pressure lock. Behind it the
	# drowned street leads the eye into the distant colonnades.
	for feature: Vector4 in [
		Vector4(-13.882,-3.362,.394,1.051),Vector4(-11.099,-3.762,.325,.659)
	]:
		var origin := Vector3(feature.x,-.131,feature.y)
		var axis := Basis(Vector3.UP,feature.z).scaled(Vector3.ONE*feature.w)
		blocks.frame = Transform3D(axis,origin)
		for side: float in [-1.,1.]:
			var centre := side*.903
			blocks.put(centre,-1.971,0,.679,4.817,.751,PATINA)
			blocks.put(centre,.31,0,.781,.392,.791,GRANITE)
			blocks.put(centre,.529,0,.734,.147,.727,LIMESTONE)
			for j in 6:
				var tone := GRANITE.lerp(LIMESTONE,rng.randf_range(.331,.927))
				blocks.put(centre,.806+.373*j,0,.474,.369,.488,tone)
				for n: float in [-1.,1.]:
					var z := .237*n
					blocks.put(centre-.131,.806+.373*j,z,.056,.357,.073,tone.lerp(MARBLE,.471))
					blocks.put(centre+.131,.806+.373*j,z,.056,.358,.073,tone.lerp(MARBLE,.394))
			blocks.put(centre,2.874,0,.614,.165,.618,GRANITE)
			blocks.put(centre,3.029,0,.724,.176,.747,MARBLE)
			blocks.put(centre,3.164,0,.759,.096,.791,LIMESTONE)
		blocks.put(0,3.329,0,2.533,.259,.623,GRANITE)
		blocks.put(0,3.47,0,2.743,.094,.702,LIMESTONE)
		for j in range(-3,4):
			var shade := LIMESTONE.lerp(MARBLE,rng.randf())
			blocks.put(j*.353,3.326,.314,.339,.243,.122,shade)
			if j<1 or j>2:
				blocks.put(j*.369,3.571,.117,.359,.154,.547,shade)
		for j in 3:
			blocks.put((j-1)*.313,3.696,-.038,.288,.118,.437,MARBLE)

func _trenches() -> void:
	# Each arch sits on a step of its own. Long vertical drops dissolve into
	# the haze instead of forming a hard bottom at the edge of the camera.
	for road: Array in [
		[Vector3(-18.027,-2.694,-10.261),.462,2,1.443,.74],
		[Vector3(-12.203,-13.374,-17.753),-.054,2,1.027,.63],
		[Vector3(-1.236,-1.943,-12.747),.421,3,1.323,1.],
		[Vector3(2.169,-7.778,-17.783),-.32,4,1.679,.91],
		[Vector3(8.041,-6.154,-17.282),-.174,4,1.173,.81],
		[Vector3(17.851,-5.271,-11.031),-.664,3,1.444,.79],
		[Vector3(18.459,-6.716,-5.488),-.581,2,1.633,.77],
		[Vector3(19.778,-6.682,4.971),-1.006,2,1.163,.84],
		[Vector3(12.393,-6.433,11.271),.734,2,1.148,.63],
		[Vector3(6.756,-8.229,13.263),.208,3,1.531,.68],
		[Vector3(-3.814,-8.611,13.897),.187,3,1.726,.66],
		[Vector3(-15.832,-5.324,10.863),-.811,4,1.631,.77],
		[Vector3(-17.076,-3.844,3.814),.728,3,1.473,.731],
		[Vector3(-18.52,-3.62,-3.337),1.299,3,1.256,.56]
	]:
		var frame := Transform3D(Basis(Vector3.UP,road[1]),road[0])
		var n := int(road[2])
		var r := float(road[3])
		for i in n:
			var along := (2.*i-(n-1))*r
			var step := .154*sin(i*1.741)
			blocks.frame = frame.translated_local(Vector3(along,step,0))
			_remote_arch(r,road[4],i==n-1)
	for i in 12:
		var a := i*TAU/12.+.271
		var axis := Vector3(sin(a),0,cos(a))
		var p := axis*rng.randf_range(18.,22.243)
		p.y = rng.randf_range(-8.151,-5.714)
		if p.z < -9.:
			p.y -= 4.718+maxf(-p.z-17.,0.)*.628
		blocks.frame = Transform3D(Basis(Vector3.UP,a-.671),p)
		_ruined_court()
	# Under the near lip, a different rhythm of collapsed columns interrupts
	# the long rectangular sill of the shelf.
	for index in 10:
		var a := TAU*index/10.-.218
		var p := Vector3(13.61*sin(a),-9.951-.648*sin(1.761*a),6.457*cos(a))
		blocks.frame = Transform3D(Basis(Vector3.UP,a),p)
		_ruined_court()

func _remote_arch(r: float,wear: float,broken: bool) -> void:
	var span := r-.287
	var tint := TEAL.lerp(MIDNIGHT,rng.randf())
	var h := span+.34
	for side: float in [-1.,1.]:
		var x := (r-.14)*side
		blocks.put(x,-12.143,0,.479,24.371,.573,tint)
		blocks.put(x,-.062,0,.584,.26,.634,TEAL)
		blocks.put(x,-.238,0,.612,.093,.656,TURQUOISE)
		for offset: float in [-.089,.089]:
			blocks.put(x+offset,-1.916,.29,.066,3.333,.047,PATINA)
	for j in 13:
		if broken and j>=4 and j<=8:
			continue
		var a := PI*(j+.5)/13.
		var rot := Basis(Vector3.BACK,a-PI*.5)
		var node := rot*Vector3.UP*span
		var height := h-node.y
		var color := TURQUOISE.lerp(GRANITE,rng.randf()*.341)
		blocks.put(node.x,node.y+height*.5,0,.246*span,height,.422,tint)
		blocks.box(node,Vector3(.242*span,.284,.588),color,rot)
	for k in 6:
		if broken and k in [2,3]:
			continue
		var d := (k-2.5)*r/3.
		blocks.put(d,h+.089,0,r*.327,.188,.599,TEAL)
		if rng.randf()<wear:
			var high := rng.randf_range(.117,.48)
			blocks.put(d,h+.17+high*.5,0,r*.314,high,.502,PATINA)

func _ruined_court() -> void:
	for j in 8:
		var x := .713*(j-3.5)
		var h := rng.randf_range(.442,2.321)
		var z := rng.randf_range(-1.436,1.481)
		var tint := MIDNIGHT.lerp(TEAL,rng.randf())
		blocks.put(x,-13.27+h*.5,z,.746,26.521+h,1.672,tint)
		blocks.put(x,h,z,.769,.279,1.743,PATINA)
		if j%3==0:
			blocks.put(x,h+.627,z,.549,1.071,.579,TEAL)
			blocks.put(x,h+1.232,z,.719,.181,.673,GRANITE)

func _swimmer() -> void:
	sub.name = "Bathyscaphe"
	root.add_child(sub)
	var rot := Basis(Vector3.RIGHT,PI*.5)
	blocks.frame = Transform3D(rot,Vector3.ZERO)
	for contour: Vector3 in [
		Vector3(-1.063,.288,.194),Vector3(-.896,.424,.193),Vector3(-.738,.531,.173),
		Vector3(-.598,.621,.19),Vector3(-.396,.68,.255),Vector3(-.119,.71,.317),
		Vector3(.163,.691,.278),Vector3(.398,.65,.221),Vector3(.548,.589,.143)
	]:
		var hue := BRONZE.lerp(HULL,.491+.437*sin(contour.x*4.36+.697))
		disk(Vector3.UP*contour.x,contour.y,contour.z,hue,16)
	blocks.frame = Transform3D.IDENTITY
	for band: Vector2 in [Vector2(-.859,.479),Vector2(-.583,.662),Vector2(.191,.741),Vector2(.524,.682)]:
		var z := band.x
		var r := band.y
		tube(Transform3D(rot,Vector3.BACK*z),r,.124,.096,SHADOW,16)
		tube(Transform3D(rot,Vector3.BACK*(z+.054)),r+.016,.061,.063,GOLD,16)
		for j in 12:
			var axis := Basis(Vector3.BACK,TAU*j/12)
			blocks.box(axis*Vector3(0,r+.019,z-.039),Vector3(.041,.047,.052),SUN,axis)
	blocks.frame = Transform3D(rot,Vector3.ZERO)
	blocks.glow = .331
	for j in 8:
		var u := (j+.5)/8.
		var z := .563+u*.525
		var r := .581*sqrt(1.-u*u)
		disk(Vector3.UP*z,r,.084,IRIS.lerp(GLASS,u*.964),16)
	blocks.glow = 0.
	blocks.frame = Transform3D.IDENTITY
	# Two copper hoops and four meridians wrap the observation window.
	for j in 4:
		var axis := Basis(Vector3.BACK,j*PI*.5)
		var a := axis*Vector3(0,.606,.548)
		for k in 9:
			var f := (k+1.)*PI/18.
			var b := axis*Vector3(0,.616*cos(f),.548+.588*sin(f))
			blocks.beam(a,b,.046,.051,GOLD)
			a = b
	tube(Transform3D(rot,Vector3.BACK*.753),.598,.038,.042,BRASS,16)
	tube(Transform3D(rot,Vector3.BACK*.928),.488,.038,.042,HONEY,16)
	for side: float in [-1.,1.]:
		var spin := Basis(Vector3.UP,side*PI*.5)
		var rig := Transform3D(spin,Vector3(side*.686,.039,-.141))
		blocks.frame = rig
		tube(Transform3D(rot,Vector3.ZERO),.247,.117,.123,SHADOW,16)
		tube(Transform3D(rot,Vector3.BACK*.041),.216,.101,.063,GOLD,16)
		blocks.glow = .297
		blocks.frame = rig*Transform3D(rot,Vector3.ZERO)
		disk(Vector3.UP*.065,.166,.068,GLASS,12)
		blocks.glow = 0.
		blocks.frame = rig
		blocks.put(0,0,.112,.035,.354,.033,BRONZE)
		blocks.put(0,0,.112,.354,.035,.034,BRONZE)
		blocks.frame = Transform3D.IDENTITY
		var foil:=Voxels.new()
		for k in 9:
			var u:=(k+.5)/9.
			var length:=.473-.197*u+.128*sin(PI*u)
			var x:=.089*side*k
			var z:=-.217*u
			foil.put(x,.017*sin(u*PI),z,.098,.106-.036*u,length,HULL if k<8 else GOLD)
			foil.put(x,.037,z+length*.497,.1,.077,.058,SUN)
			if k%2==0:foil.put(x,.061,z,.041,.029,length*.816,BRONZE)
		foil.put(side*.71,.094,-.197,.071,.32,.211,BRONZE,Basis(Vector3.RIGHT,-.414))
		foil.put(side*.71,.196,-.28,.107,.107,.173,GOLD)
		var wing:=foil.attach(sub,"Diving plane",brass,false)
		wing.position=Vector3(.549*side,-.129,-.688)
		_foils.append(wing)
		blocks.put(side*.523,-.213,-.68,.241,.147,.536,BRONZE)
		for k in 5:
			var u:=k/4.
			var slat:=Basis(Vector3.RIGHT,-.211)
			blocks.put(side*.649,.044,k*.09+.004,.079,.217,.071,BRONZE.lerp(HULL,u),slat)
			blocks.put(side*.683,.097,k*.09+.011,.073,.052,.09,SUN,slat)
		blocks.put(side*.391,-.721,-.076,.082,.264,.081,BRASS)
		blocks.put(side*.391,-.82,-.022,.119,.093,.683,SHADOW)
	disk(Vector3(0,.712,-.063),.317,.179,BRASS,12)
	disk(Vector3(0,.819,-.063),.361,.091,GOLD,12)
	disk(Vector3(0,.891,-.063),.253,.113,SHADOW,12)
	disk(Vector3(0,1.039,-.06),.101,.306,BRONZE,12)
	var hull:=blocks
	blocks=Voxels.new()
	blocks.frame=Transform3D(Basis.IDENTITY,Vector3(.0,-1.197,.063))
	blocks.put(0,1.197,.063,.196,.183,.397,BRASS)
	tube(Transform3D(rot,Vector3(0,1.197,.292)),.164,.136,.073,HULL,14)
	tube(Transform3D(rot,Vector3(0,1.197,.374)),.153,.092,.066,SHADOW,14)
	blocks.glow = 2.341
	blocks.frame=Transform3D(rot,Vector3(0.,.0,.476))
	disk(Vector3.ZERO,.126,.043,SUN,14)
	blocks.glow = 0.
	blocks.frame=Transform3D.IDENTITY
	for j in 12:
		var a:=Basis(Vector3.BACK,j*TAU/12.)
		blocks.box(a*Vector3(.0,.184,.387),Vector3(.051,.041,.149),SHADOW,a)
	scope=blocks.attach(sub,"Survey lamp",brass,false)
	scope.position=Vector3(.0,1.197,-.063)
	blocks=hull
	blocks.put(0,.421,-.871,.104,.471,.377,HULL,Basis(Vector3.RIGHT,-.283))
	blocks.put(0,.597,-.977,.123,.127,.273,GOLD)
	blocks.attach(sub,"Copper bell",brass,false)
	blocks = Voxels.new()
	for j in 4:
		var axis := Basis(Vector3.BACK,PI*.5*j)
		var twist := axis*Basis(Vector3.UP,.426)
		blocks.box(axis*Vector3.UP*.286,Vector3(.114,.471,.081),SHADOW,twist)
		blocks.box(axis*Vector3(.035,.371,0),Vector3(.123,.249,.107),BRASS,twist)
		blocks.box(axis*Vector3(.058,.492,0),Vector3(.111,.094,.067),GOLD,twist)
	blocks.frame = Transform3D(rot,Vector3.ZERO)
	disk(Vector3.ZERO,.137,.23,HULL,12)
	propeller = blocks.attach(sub,"Propeller",brass,false)
	propeller.position = Vector3(0,0,-1.247)
	_search_beam()

func _search_beam() -> void:
	var beam_mesh := Faces.new()
	var origin := Vector3.FORWARD*1.82
	var tip := Vector3.BACK*1.82
	for j in 24:
		var a := Basis(Vector3.BACK,TAU*j/24)*Vector3.UP
		var b := Basis(Vector3.BACK,TAU*(j+1)/24)*Vector3.UP
		beam_mesh.quad(origin+a*.061,origin+b*.061,tip+b*.788,tip+a*.788,Color.WHITE)
	searchlight = beam_mesh.attach(sub,"Beam through the water",beam)
	searchlight.position = Vector3(0,-.01,2.897)
	searchlight.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamp=searchlight.duplicate() as MeshInstance3D
	scope.add_child(_lamp)
	_lamp.position=Vector3(.0,.0,1.722)
	_lamp.scale=Vector3(.358,.358,.679)
	var trail:=MultiMesh.new()
	trail.mesh=SphereMesh.new()
	trail.mesh.set("radial_segments",9)
	trail.mesh.set("rings",4)
	trail.transform_format=MultiMesh.TRANSFORM_3D
	trail.use_custom_data=true
	trail.instance_count=27
	for i in 27:
		var u:=i/27.
		var p:=Vector3(.33*sin(i*2.39),.23*cos(i*2.39),-1.351-.964*u)
		trail.set_instance_transform(i,framing(p,i,.059+.117*fposmod(i*.291,1.)))
		trail.set_instance_custom_data(i,Color(1.327,u,.444+.213*fposmod(i*.297,1.)))
	_wash=MultiMeshInstance3D.new()
	_wash.name="Propeller wash"
	_wash.multimesh=trail
	_wash.material_override=wake
	_wash.extra_cull_margin=1.91
	_wash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sub.add_child(_wash)

func _plume() -> void:
	var air := MultiMesh.new()
	air.transform_format = MultiMesh.TRANSFORM_3D
	air.use_custom_data = true
	var pearl := SphereMesh.new()
	pearl.radius = .5
	pearl.height = 1.
	pearl.radial_segments = 12
	pearl.rings = 5
	air.mesh = pearl
	var sources := [
		Vector4(-15.992,-3.146,2.334,7.442),Vector4(-12.843,-6.441,7.148,5.622),
		Vector4(-7.144,-7.983,6.697,6.712),Vector4(-14.647,-1.229,-5.587,5.449),
		Vector4(-1.234,-3.991,-11.368,7.338),Vector4(4.422,.519,-8.938,5.297),
		Vector4(13.626,-1.138,-8.669,5.182),Vector4(15.968,-2.945,-1.439,5.729),
		Vector4(15.471,-6.161,5.396,6.446),Vector4(9.621,-7.331,8.653,6.639),
		Vector4(1.786,-8.283,10.042,6.337),Vector4(-3.542,-6.393,7.117,4.981),
		Vector4(-2.482,-3.214,-1.528,4.899),Vector4(.834,-2.631,2.269,3.639),
		Vector4(10.176,-1.221,-9.841,7.368)
	]
	var count := 11
	air.instance_count = sources.size()*count
	for j in sources.size():
		var vent := sources[j] as Vector4
		for i in count:
			var p := Vector3(vent.x+rng.randf_range(-.334,.317),vent.y,vent.z+rng.randf_range(-.367,.38))
			var d := rng.randf_range(.048,.163) if i%3 else rng.randf_range(.146,.391)
			if j in [12,13]:
				d *= .503
			var index := j*count+i
			var speed := rng.randf_range(.106,.219)
			air.set_instance_transform(index,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*d),p))
			air.set_instance_custom_data(index,Color(vent.w,rng.randf(),speed))
	bubbles = MultiMeshInstance3D.new()
	bubbles.name = "Spring bubbles"
	bubbles.multimesh = air
	bubbles.material_override = wake
	bubbles.extra_cull_margin = 7.968
	bubbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bubbles)
