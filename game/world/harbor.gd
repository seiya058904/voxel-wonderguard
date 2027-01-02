extends "res://world/glacier.gd"
## The beacon is a tapered, coursed masonry tower. Its independently turning
## lamp shines through an open cage of brass and a depth-clipped mist shaft.
const Beam := preload("res://world/beacon.gdshader")
const LIGHTHOUSE := Vector3(12.277,0,-4.724)
const LAMP_Y := 4.076
var sector: Node3D
var beam := ShaderMaterial.new()
var ship: Node3D
var cargo: Node3D
var chain:Node3D
var _derrick:Node3D
var _rod:Node3D
var _line:Node3D
var _float:Node3D
var _catch:Node3D
var _chicks:Array[Node3D]=[]
var ibex_head: Node3D
var grazing := Transform3D.IDENTITY
var tram: Node3D
var rollers:Array[Node3D]=[]
const WEST := Vector3(-7.83,3.21,-9.68)
const EAST := Vector3(5.97,2.17,-9.67)

func _portal(base: Vector3,yaw: float) -> void:
	# An icebound boathouse. Dark ribs, bright vents and long hanging icicles
	# remain distinct against the inlet's blue snow.
	blocks.frame = Transform3D(Basis(Vector3.UP,yaw-.193),base)
	blocks.put(0,-.136,0,2.73,.319,1.561,MARINE)
	blocks.put(0,.804,-.469,2.017,1.621,.216,TAR)
	for i in range(-5,6):
		blocks.put(i*.177,.767,-.349,.138,1.546,.099,MARINE)
		blocks.glow = 1.747
		blocks.put(i*.177,.778,-.28,.046,1.463,.063,CINNABAR)
		blocks.glow = 0.
	for s: float in [-1.,1.]:
		var x := s*1.079
		blocks.put(x,.616,0,.391,1.291,1.293,MARINE)
		blocks.put(x,.193,0,.548,.429,1.422,BRICK)
		blocks.put(x,.463,0,.533,.141,1.419,SNOW)
		blocks.put(x,.841,0,.503,.124,1.351,CINNABAR)
		blocks.put(x,1.126,0,.528,.268,1.463,SNOW_SHADOW)
		blocks.put(.853*s,1.482,0,.404,.951,1.307,MARINE,Basis(Vector3.BACK,.723*s))
		blocks.put(1.046*s,1.592,0,.207,.979,1.451,SNOW,Basis(Vector3.BACK,.723*s))
		blocks.put(.874*s,1.511,.653,.141,.891,.09,TIMBER,Basis(Vector3.BACK,.723*s))
		lantern(Vector3(x,.53,.729),.947,true)
		for k in 12:
			var a := Basis(Vector3.RIGHT,k*TAU/12.)
			var buoy := Vector3(1.361*s,.741,.017)+a*Vector3.UP*.296
			blocks.box(buoy,Vector3(.133,.129,.173),SNOW if k%3==1 else CINNABAR,a)
		for j in 6:
			var h := .211+.189*sin(j*2.334+s)
			blocks.put(1.297*s,1.229-h*.5,.52-j*.207,.116,h,.119,Color("92def5"))
			blocks.put(1.296*s,1.167-h,.52-j*.207,.068,.146,.078,SNOW)
	blocks.put(0,1.797,0,1.429,.394,1.407,BRICK)
	blocks.put(0,2.007,0,1.659,.242,1.544,SNOW_SHADOW)
	blocks.put(0,2.136,0,1.297,.102,1.438,SNOW)
	blocks.put(.469,2.442,-.478,.089,.951,.087,TAR)
	for k in 5:
		blocks.sway = .018*k
		blocks.put(.469,2.789-.042*sin(k*1.671),-.529-.121*k,.079,.342-.047*k,.137,CINNABAR if k!=1 else SNOW)
	blocks.sway = 0.
	for j in 3:
		blocks.put(0,1.839,.756,.073,.596,.104,SNOW,Basis(Vector3.BACK,j*PI/3.))
	blocks.frame = Transform3D.IDENTITY

func _draw(_torrent: Material) -> void:
	sector = Node3D.new()
	_lighthouse()
	_settlement()
	_harbor()
	_vessel()
	_polar_fishing()
	_ridge()
	_cableway()
	_fjord(beam)
	_warehouses()

func _track(t: float) -> Vector3:
	return WEST.lerp(EAST,t)-Vector3.UP*(2.54*t*(1.-t))

func _cableway() -> void:
	# A small working cable car links the cabins on high pylons. The wire
	# and rolling carriage share one sag curve above the far edge of the ice.
	for p: Vector3 in [WEST,EAST]:
		var height := p.y-Layout.SEA
		blocks.frame = Transform3D(Basis.IDENTITY,p)
		for s: float in [-1.,1.]:
			blocks.put(.254*s,-height*.5,0,.141,height+.1,.266,SPRUCE)
			blocks.put(.254*s,-height+.256,0,.351,.516,.496,MARINE)
			blocks.put(.254*s,-height+.517,0,.382,.142,.532,SNOW)
			for j in 3:
				var y := -height+.62+j*(height-.8)/3.
				blocks.beam(Vector3(.237*s,y,0),Vector3(-.237*s,y+(height-.8)/3.,0),.079,.087,TIMBER)
		blocks.put(0,-.106,0,.988,.211,.351,TIMBER)
		blocks.put(0,.016,0,1.056,.089,.376,SNOW)
		lantern(Vector3(0,-.724,.112),1.08)
	blocks.frame = Transform3D.IDENTITY
	for i in 24:
		blocks.beam(_track(i/24.),_track((i+1)/24.),.042,.046,MARINE)
	var cab := Voxels.new()
	cab.put(0,-.216,0,.084,.494,.085,SPRUCE)
	cab.put(0,-.018,0,.407,.123,.177,TAR)
	cab.put(0,-.487,0,1.417,.14,.97,BRICK)
	cab.put(0,-.39,0,1.38,.084,.944,SNOW)
	cab.put(0,-.341,0,1.146,.057,.796,SNOW_SHADOW)
	cab.glow = 1.53
	cab.put(0,-.78,0,1.16,.501,.783,WINDOWS)
	cab.glow = 0.
	cab.put(0,-1.13,0,1.246,.354,.884,CINNABAR)
	cab.put(0,-1.244,0,1.249,.064,.905,SNOW)
	cab.put(0,-1.33,0,1.181,.106,.851,TAR)
	for k in [-.577,-.196,.196,.577]:
		cab.put(k,-.767,0,.086,.472,.816,BRICK)
	for s: float in [-1.,1.]:
		cab.put(s*.129,0,0,.171,.172,.191,GOLD,Basis(Vector3.BACK,.784))
		cab.put(s*.579,-.771,0,.071,.447,.064,BRICK)
	for s:float in [-1.,1.]:
		cab.beam(Vector3(.491*s,-.183,.0),Vector3(.231*s,-.421,.0),.066,.081,MARINE)
		cab.put(.421*s,-.219,.0,.125,.279,.123,TIMBER)
		cab.put(.0,-1.073,s*.451,.943,.052,.041,GOLD)
		cab.put(.0,-1.071,s*.472,.236,.214,.059,BRICK,Basis(Vector3.BACK,.785))
		cab.put(.0,-1.071,s*.489,.137,.131,.061,SNOW,Basis(Vector3.BACK,.785))
	tram = cab.attach(root,"Harbour cable car",material)
	for i in 2:
		var roller:=spur_wheel(root,"Tram carriage",.156,10,5,MARINE,GOLD)
		rollers.append(roller)

func animate(t: float) -> void:
	_tidal_clock(t)
	if tram:
		var phase := t*.261
		var u:=.5-.409*cos(phase)
		var slope:=atan2(_track(u+.01).y-_track(u-.01).y,.276)
		tram.transform=Transform3D(Basis(Vector3.BACK,slope*.486+sin(phase*5.)*.053),_track(u))
		for i in rollers.size():
			var f:=u+.028*(2.*i-1.)
			rollers[i].transform=Transform3D(Basis(Vector3.BACK,-13.8*f/.156),_track(f)+Vector3(0,.094,.017))
	sector.rotation.y = t * 0.445 - 2.468
	if ship:
		ship.position = Vector3(11.866 + 0.079 * sin(t * 0.912), Layout.SEA + 0.074 * sin(t * 1.57), 8.617 + 0.072 * cos(t * 1.321))
		ship.rotation = Vector3(0.047 * cos(t * 1.66),0.044 + 0.028 * sin(t * 0.541),0.028 * sin(t * 1.16))
	_winch(t)
	_ice_fishing(t)
	if ibex_head:
		var nod := smoothstep(0.61,0.981,cos(t*1.01))*0.487
		var turn := Basis(Vector3.UP,sin(t*0.779)*0.373)*Basis(Vector3.RIGHT,0.03+nod)
		ibex_head.transform = grazing * Transform3D(turn,Vector3.ZERO)

func set_quality(q: int) -> void:
	super.set_quality(q)
	beam.set_shader_parameter("steps",[5,8,12,16][q])
	_herring_school.visible=q>0

func _ring(y: float, radius: float, h: float, tint: Color, depth := 0.103) -> void:
	var w := 2.0 * radius * tan(PI/12.0)
	for i in 12:
		var turn := Basis(Vector3.UP,i * TAU / 12.0)
		var p := turn * Vector3(0,y,radius - depth * 0.358)
		blocks.box(p,Vector3(w+0.013,h,depth),tint,turn)

func _lighthouse() -> void:
	blocks.frame = Transform3D(Basis.IDENTITY,LIGHTHOUSE)
	_ring(0.064,1.126,0.224,MARINE,0.217)
	_ring(0.224,1.063,0.134,SNOW_SHADOW,0.229)
	for j in 13:
		var radius := 0.963 - j * 0.029
		var y := 0.364 + j * 0.231
		var red := j in [0,1,6,7,8,12]
		_ring(y,radius,0.237,(BRICK if j%2 == 0 else CINNABAR) if red else SNOW,0.167)
		if j % 2 == 0:
			_ring(y - 0.103,radius + 0.039,0.04,BRICK if red else SNOW_SHADOW,0.07)
		if j in [3,5,9,11]:
			for k in range(1,12,3):
				var rot := Basis(Vector3.UP,(k + (1 if j % 4 == 1 else 0)) * TAU/12.0)
				var p := rot * Vector3(0,y,radius)
				blocks.box(p,Vector3(0.237,0.328,0.152),TAR,rot)
				blocks.glow = 4.38
				blocks.box(p + rot.z * 0.073,Vector3(0.117,0.222,0.035),WINDOWS,rot)
				blocks.glow = 0
	# A side entrance meets the final stone paver.
	blocks.put(-0.916,0.549,0,0.213,1.14,0.918,TIMBER)
	blocks.put(-1.027,0.514,0,0.091,0.936,0.632,TAR)
	for i in range(-2,3):
		blocks.put(-1.08,0.493,i*0.104,0.071,0.889,0.092,WOOD)
	blocks.put(-1.11,0.955,0,0.381,0.118,1.017,OAK)
	blocks.put(-1.141,1.041,0,0.438,0.058,1.064,SNOW)
	bell(Vector3(-1.292,0.691,0),0.658)
	for s in [-1,1]:
		lantern(Vector3(-0.951,0.551,0.61*s),0.77)
	_ring(3.289,0.727,0.157,MARINE)
	_ring(3.418,0.889,0.122,CINNABAR)
	_ring(3.503,0.968,0.083,SNOW)
	_ring(3.522,0.607,0.094,MARINE,0.41)
	_ring(3.612,0.521,0.176,BRICK,0.186)
	_ring(3.735,0.549,0.081,GOLD)
	_ring(3.86,0.94,0.053,GOLD,0.057)
	for j in 12:
		var b := Basis(Vector3.UP,j * TAU / 12.0)
		blocks.box(b * Vector3(0,3.702,0.918),Vector3(0.043,0.372,0.046),MARINE,b)
		if j % 2 == 1:
			blocks.box(b * Vector3(0,LAMP_Y,0.487),Vector3(0.073,0.767,0.079),SPRUCE,b)
			blocks.box(b * Vector3(0,4.367,0.497),Vector3(0.117,0.107,0.127),GOLD,b)
	blocks.glow = 6.81
	blocks.put(0,LAMP_Y,0,0.548,0.567,0.54,WINDOWS)
	_ring(LAMP_Y,0.34,0.556,Color("ffbd37"))
	blocks.glow = 0
	_ring(4.436,0.589,0.113,GOLD)
	_ring(4.546,0.722,0.136,BRICK,0.161)
	for j in 5:
		var r := 0.697 - 0.124 * j
		_ring(4.651+j*0.078,r,0.089,BRICK if j%2 else CINNABAR,0.206)
	blocks.put(0,4.98,0,0.232,0.196,0.228,GOLD)
	blocks.put(0,5.383,0,0.071,0.867,0.076,OAK)
	blocks.put(0,5.843,0,0.141,0.142,0.146,GOLD)
	_streamer(Vector3(0,5.534,0))
	blocks.frame = Transform3D.IDENTITY
	accent(LIGHTHOUSE + Vector3(0,LAMP_Y,0),3.091,3.28,WINDOWS)
	var shaft := MeshInstance3D.new()
	root.add_child(sector)
	sector.position = LIGHTHOUSE + Vector3.UP * LAMP_Y
	sector.add_child(shaft)
	shaft.mesh = BoxMesh.new()
	shaft.scale = Vector3(2.955,2.47,7.138)
	shaft.position = Vector3(0,0,3.672)
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.shader = Beam
	beam.render_priority = -10
	shaft.material_override = beam

func _streamer(p: Vector3) -> void:
	for i in 12:
		var u := i / 11.0
		var lift := cos(u * TAU) * 0.056
		var c := CINNABAR if i % 4 < 2 else BRICK
		blocks.sway = 0.126 * u
		blocks.box(p + Vector3(u*1.194,lift+0.073,sin(u*5.73)*0.102),Vector3(0.139,0.186,0.073),c)
		if i < 10:
			blocks.box(p + Vector3(u*1.194,lift-0.078,sin(u*5.73)*0.102),Vector3(0.139,0.135,0.078),c)
	blocks.sway = 0

func _settlement() -> void:
	var p := Vector3(-12.073,2.75,-3.933)
	_cabin(p,0.972,0.338)
	_cabin(Vector3(-14.05,2.75,-5.939),0.659,0.44)
	_cabin(Vector3(-8.541,layout.surface(Vector2(-8.541,-7.17)),-7.17),0.634,0.431)
	_cabin(Vector3(14.249,-0.048,-3.61),0.732,-0.513)
	accent(p + Vector3(0.079,0.61,0.966),2.83,2.686,Color("ffae57"))
	accent(Vector3(13.836,0.64,-2.934),2.49,2.29,Color("ffb148"),2)
	chimney_top = p + Basis(Vector3.UP,0.338) * Vector3(-0.596,2.149,-0.184)
	for j in 8:
		var x := -13.729 + j * 0.461
		var y := layout.surface(Vector2(x,-2.566))
		if y > 0:
			blocks.put(x,y + 0.162,-2.566,0.091,0.387,0.091,SPRUCE)
			blocks.put(x,y + 0.309,-2.566,0.487,0.107,0.097,OAK)
			blocks.put(x,y + 0.376,-2.566,0.475,0.051,0.125,SNOW)

func _cabin(base: Vector3, scale: float, yaw: float) -> void:
	var prev := blocks.frame
	var frame := Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE * scale),base)
	blocks.frame = frame
	blocks.put(0,-0.21,0,2.232,0.524,1.553,MARINE)
	blocks.put(0,0.088,0,2.247,0.153,1.599,SNOW_SHADOW)
	blocks.put(0,0.737,0,1.997,1.196,1.377,SPRUCE)
	for j in 8:
		blocks.put(0,0.198+j*0.151,0,2.075,0.141,1.465,WOOD if j % 2 else TIMBER)
	for side in [-1,1]:
		for z in [-1,1]:
			blocks.put(side*0.922,0.717,z*0.714,0.136,1.241,0.143,SPRUCE)
		for i in 8:
			var x: float = side * (i+0.5) * 0.151
			var h := 2.164 - 0.884 * absf(x)
			var ridge := h - 1.254
			if ridge > 0.0:
				blocks.put(x,1.241 + ridge * 0.5,0,0.16,ridge + 0.056,1.397,WOOD)
			blocks.put(x,h,0,0.16,0.209,1.937,BRICK)
			blocks.put(x,h + 0.119,0,0.164,0.231,1.968,SNOW)
			for s in [-1,1]:
				blocks.put(x,h - 0.062,s * 0.962,0.157,0.123,0.18,OAK)
				if i == 7 or rng.randf() < 0.31:
					var icicle := rng.randf_range(0.084,0.286)
					blocks.put(x,h - icicle * 0.5,s * 0.989,0.062,icicle,0.077,SNOW_SHADOW)
		_window(Vector3(side * 0.614,0.722,0.744),0.513,0.564)
		blocks.frame = frame * Transform3D(Basis(Vector3.UP,side * PI * 0.5),Vector3.ZERO)
		_window(Vector3(0,0.72,1.053),0.67,0.507)
		blocks.frame = frame
	_window(Vector3(0,1.529,0.722),0.414,0.426)
	blocks.put(0,0.632,0.764,0.552,1.002,0.103,TAR)
	for i in range(-2,3):
		blocks.put(i*0.087,0.596,0.832,0.081,0.908,0.048,TIMBER)
	_window(Vector3(0,0.858,0.867),0.247,0.258)
	blocks.put(0.133,0.494,0.849,0.073,0.073,0.078,GOLD)
	blocks.put(0,0.119,0.96,0.795,0.169,0.357,OAK)
	blocks.put(0,0.056,1.191,1.019,0.097,0.182,HONEY)
	blocks.put(-0.597,1.823,-0.184,0.259,0.665,0.271,MARINE)
	blocks.put(-0.597,2.181,-0.184,0.327,0.104,0.332,SPRUCE)
	blocks.put(-0.597,2.237,-0.184,0.306,0.061,0.316,SNOW_SHADOW)
	blocks.frame = prev

func _window(p: Vector3, width: float, h: float) -> void:
	blocks.box(p,Vector3(width+0.082,h+0.097,0.087),TAR)
	blocks.glow = 2.874
	blocks.box(p + Vector3.BACK * 0.057,Vector3(width-0.047,h-0.056,0.074),WINDOWS)
	blocks.glow = 0.0
	blocks.box(p + Vector3.BACK * 0.104,Vector3(width,0.057,0.043),WOOD)
	blocks.box(p + Vector3.BACK * 0.106,Vector3(0.047,h,0.049),SPRUCE)
	blocks.box(p + Vector3(0,-0.5*h-0.044,0.055),Vector3(width+0.149,0.081,0.18),OAK)
	blocks.box(p + Vector3(0,-0.5*h+0.011,0.128),Vector3(width+0.13,0.044,0.088),SNOW)

func _harbor() -> void:
	# L-shaped quay with a stepped plank edge. The landing itself remains
	# off the valid island footprint to keep towers clear of the crane.
	_jetty(Vector3(12.447,-0.003,5.724),4.085,1.732)
	_jetty(Vector3(14.63,-0.009,2.542),1.633,5.44)
	_jetty(Vector3(14.324,-0.079,-3.634),1.974,1.657)
	_jetty(Vector3(14.271,-0.218,-1.327),0.864,2.928)
	_jetty(Vector3(-14.66,-0.17,0.489),2.51,2.816)
	_cabin(Vector3(14.496,-0.022,.344),.751,-.507)
	for p in [Vector3(11.926,0,5.868),Vector3(12.376,0,5.917),Vector3(11.801,0.414,5.896),
		Vector3(14.76,0,3.24),Vector3(15.025,0,2.82),Vector3(14.926,0.377,2.817),
		Vector3(-14.784,-0.169,0.06),Vector3(-15.147,-0.171,0.349)]:
		crate(p,0.419,rng.randf_range(-0.41,0.387))
	for p in [Vector3(10.497,0.25,6.485),Vector3(14.373,0.25,6.485),
		Vector3(15.323,0.25,5.15),Vector3(-15.761,0.076,1.768),Vector3(-13.58,0.071,1.784)]:
		lantern(p,1.078)
	_jetty(Vector3(11.245,.019,6.838),1.289,1.231)
	_crane(Vector3(11.11,-.026,7.181))
	accent(Vector3(13.873,0.943,5.84),2.007,3.173,Color("ffad47"),2)
	for p in [Vector3(10.64,0,5.43),Vector3(15.17,0,4.432),Vector3(-15.21,-0.171,1.279)]:
		_barrel(p)

func _jetty(mid: Vector3, w: float, depth: float) -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis.IDENTITY,mid)
	var count := roundi(w / 0.187)
	for i in count:
		var x := ((i+0.5) / count - 0.5) * w
		var timber := Color("a85939").lerp(Color("d89451"),rng.randf())
		blocks.put(x,-0.083,0,w/count - 0.009,0.159,depth + rng.randf_range(-0.02,0.106),timber)
		for s in [-1,1]:
			blocks.put(x,0.006,s * (depth * 0.5 - 0.232),0.045,0.021,0.046,TAR)
	for s in [-1,1]:
		var z: float = s * (depth * 0.5 - 0.104)
		blocks.put(0,-0.263,z,w,0.221,0.194,TIMBER)
		var n := ceili(w / 1.27)
		for i in n+1:
			var x := (float(i)/n - 0.5) * (w - 0.223)
			blocks.put(x,-0.751,z,0.187,2.029,0.195,SPRUCE)
			blocks.put(x,0.26,z,0.197,0.063,0.204,SNOW)
			for h in [-0.307,0.043,0.112]:
				blocks.put(x,h,z,0.207,0.041,0.224,PALE)
	blocks.frame = prev

func _barrel(p: Vector3) -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	for j in 4:
		var b := Basis(Vector3.UP,j * PI * 0.25)
		blocks.put(0,0.282,0,0.196,0.532,0.463,WOOD if j%2 == 0 else OAK,b)
		for y in [0.1,0.412]:
			blocks.put(0,y,0,0.211,0.072,0.492,MARINE,b)
		blocks.put(0,0.571,0,0.206,0.056,0.461,SNOW,b)
	blocks.frame = prev

func _crane(p: Vector3) -> void:
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	blocks.put(0,0.153,0,0.588,0.306,0.566,MARINE)
	blocks.put(0,1.111,0,0.289,2.153,0.286,SPRUCE)
	for y in [0.4,0.603,1.732,2.073]:
		blocks.put(0,y,0,0.327,0.088,0.332,BRASS)
	blocks.put(-0.783,2.013,0,2.461,0.21,0.216,TIMBER)
	blocks.put(-0.783,2.143,0,2.493,0.072,0.23,SNOW)
	blocks.beam(Vector3(0,1.044,0),Vector3(-1.292,1.965,0),0.151,0.156,WOOD)
	blocks.put(-1.819,1.927,0,0.378,0.361,0.363,MARINE)
	blocks.put(-1.819,1.927,0,0.246,0.219,0.419,GOLD)
	blocks.put(-1.819,1.927,0,0.108,0.104,0.442,TAR)
	for s in [-1,1]:
		blocks.put(-0.084,1.54,s*0.139,0.067,0.062,0.071,GOLD)
	blocks.frame = Transform3D.IDENTITY
	var hook := Voxels.new()
	var rig:=Voxels.new()
	rig.put(0,-.502,.0,.043,1.018,.043,TAR)
	_derrick=Node3D.new()
	_derrick.position=p+Vector3(-1.819,1.841,.0)
	root.add_child(_derrick)
	chain=rig.attach(_derrick,"Winding line",material)
	hook.put(0,-1.014,0,0.144,0.164,0.144,OAK)
	for s in [-1,1]:
		for z in [-1,1]:
			hook.beam(Vector3(0,-1.037,0),Vector3(s*0.267,-1.418,z*0.272),0.038,0.04,SPRUCE)
	hook.put(0,-1.735,0,0.689,0.076,0.675,WOOD)
	hook.glow = 1.49
	hook.put(0,-1.549,0,0.528,0.407,0.527,Color("35c8df"))
	cargo=hook.attach(_derrick,"Swinging ice",material)

func _vessel() -> void:
	var static_blocks := blocks
	blocks = Voxels.new()
	# Transverse clinker courses. The keel and freeboard each taper twice
	# at the stem, leaving a visibly raised open prow and an inset deck.
	for j in range(-10,11):
		var u := j / 10.0
		var x := u * 2.106
		var width := 0.745 - 0.563 * pow(absf(u),2.461)
		var up := pow(absf(u),2.913) * (0.597 if u < 0 else 0.413)
		blocks.put(x,up - 0.011,0,0.231,0.557,width * 1.61,TAR)
		blocks.put(x,up + 0.189,0,0.227,0.146,width * 1.823,BRICK)
		blocks.put(x,up + 0.316,0,0.226,0.139,width * 1.938,CINNABAR)
		blocks.put(x,up + 0.395,0,0.213,0.07,width * 1.878,OAK)
		for s in [-1,1]:
			blocks.put(x,up + 0.418,s * width * 0.912,0.227,0.083,0.163,BRICK)
			blocks.put(x,up + 0.494,s * width * 0.914,0.223,0.052,0.184,GOLD)
			if j % 2 == 0:
				blocks.put(x,up + 0.303,s * width * 0.991,0.076,0.073,0.062,BRASS)
	for s in [-1,1]:
		for i in range(-2,3):
			var z: float = s * (0.766 - 0.04 * absf(i))
			var x := i * 0.469
			var h := 0.375 + 0.023 * i * i
			for angle in [0,PI * 0.25]:
				var r := Basis(Vector3.BACK, angle)
				blocks.put(x,h,z,0.289,0.292,0.101,GOLD,r)
				blocks.put(x,h,z+s*0.059,0.246,0.246,0.071,Color("b42527") if i%2 else SNOW,r)
			blocks.put(x,h,z+s*0.109,0.153,0.161,0.058,SNOW if i%2 else CINNABAR,Basis(Vector3.BACK,0.786))
			blocks.put(x,h,z+s*0.15,0.062,0.067,0.054,BRASS)
	blocks.put(-2.044,1.127,0,0.239,0.493,0.211,BRICK)
	blocks.put(-2.167,1.439,0,0.309,0.348,0.218,GOLD)
	blocks.put(-2.294,1.473,0,0.244,0.188,0.24,CINNABAR)
	blocks.put(-2.498,1.418,0,0.285,0.148,0.202,GOLD)
	blocks.put(-2.507,1.334,0,0.213,0.067,0.171,BRICK)
	for s in [-1,1]:
		blocks.put(-2.307,1.513,s*0.121,0.084,0.086,0.036,MARINE)
		blocks.beam(Vector3(-2.114,1.541,s*0.061),Vector3(-1.937,1.811,s*0.119),0.073,0.069,GOLD)
	blocks.put(1.959,1.072,0,0.189,0.591,0.172,OAK)
	lantern(Vector3(1.959,1.331,0),0.931)
	for j in 3:
		crate(Vector3(0.648+j*0.377,0.447+j*0.035,-0.147),0.367,-0.271+j*0.091)
	_barrel(Vector3(-1.187,0.481,-0.048))
	blocks.put(0,2.047,0,0.107,3.19,0.117,SPRUCE)
	blocks.put(0,3.689,0,0.192,0.189,0.193,GOLD)
	_streamer(Vector3(0.067,3.411,0))
	for h in [1.229,3.118]:
		blocks.put(0,h,0.043,2.676,0.086,0.081,SPRUCE)
		for s in [-1,1]:
			blocks.put(s*1.292,h,0.043,0.072,0.111,0.099,GOLD)
			blocks.beam(Vector3(s*1.267,h,0),Vector3(s*1.731,0.561,-0.251),0.023,0.027,HONEY)
	for s in [-1,1]:
		blocks.beam(Vector3(0,3.521,0),Vector3(s * 1.192,3.146,0.031),0.034,0.036,PALE)
	# Square-rigged cloth, bowed in both axes. Stitched gold seams and the
	# white six-spoke snow star are seated directly on the windward surface.
	var sail := [Color("a21732"),Color("c51d32"),Color("da2434"),Color("c91d2c")]
	for xindex in range(-8,9):
		var u := xindex / 8.0
		for j in 12:
			var v := (j + 0.5) / 12.0
			var pos := _sail_point(u,v)
			var hue: Color = sail[(xindex+8) % 4]
			if j == 0 and xindex % 2 == 0:
				hue = PALE
			var axis := Basis(Vector3.UP,0.149*u) * Basis(Vector3.RIGHT, atan(0.503 * cos(PI * v)))
			blocks.sway = -1.-sin(PI * v)
			blocks.box(pos,Vector3(0.153,0.171/cos(0.409*cos(PI*v)),0.076),hue,axis)
			if abs(xindex) == 8:
				blocks.box(pos + Vector3(0.063*signf(u),0,0.026),Vector3(0.041,0.174,0.076),GOLD,axis)
		blocks.sway = 0
		blocks.put(xindex*0.142,3.091,0.043,0.027,0.186,0.156,PALE)
	for j in 6:
		var a := j * TAU/6.0
		var d := Vector2(cos(a),sin(a))
		_stitch(d * 0.149,d * 0.53)
		_stitch(d * 0.267,d * 0.424 + d.orthogonal() * 0.149)
		_stitch(d * 0.267,d * 0.424 - d.orthogonal() * 0.149)
		_stitch(d * 0.149,d.rotated(TAU/6) * 0.149)
	ship = blocks.attach(root,"Frostwing",material)
	blocks = static_blocks

func _sail_point(u: float, v: float) -> Vector3:
	return Vector3(1.136 * u - sin(PI*v) * 0.079,1.272 + v * 1.802,
		0.071 + (0.364 - 0.097 * u * u) * sin(v*PI) + 0.026 * cos(u*8.0))

func _stitch(a: Vector2, b: Vector2) -> void:
	var u := _sail_point(a.x / 1.136,0.5 + a.y / 1.802) + Vector3.BACK * 0.053
	var v := _sail_point(b.x / 1.136,0.5 + b.y / 1.802) + Vector3.BACK * 0.053
	blocks.sway = -1.-sin(PI*(.5+(a.y+b.y)/3.604))
	blocks.glow = 0.35
	blocks.beam(u,v,0.082,0.082,SNOW)
	blocks.box(u,Vector3.ONE * 0.093,SNOW)
	blocks.sway = 0
	blocks.glow = 0

func _polar_fishing() -> void:
	# The open fishing hole sees the same 3D water and floating reflection
	# as the rest of the bay. These floes are below the buildable ice sheet.
	for floe: Vector4 in [
		Vector4(-12.79,8.148,1.386,0.63),Vector4(-14.37,8.773,0.711,0.294),
		Vector4(-10.342,9.396,1.013,0.372),Vector4(-8.513,10.131,0.582,0.328),
		Vector4(-6.353,11.141,0.617,0.214),Vector4(-3.717,10.676,0.388,0.259),
		Vector4(-0.351,7.596,0.674,0.294),Vector4(-1.21,10.968,0.372,0.176),
		Vector4(6.823,7.541,0.622,0.334),Vector4(7.94,7.462,0.372,0.202),
		Vector4(14.909,7.368,0.841,0.391),Vector4(15.828,6.46,0.568,0.284),
		Vector4(14.632,9.697,0.473,0.242),Vector4(-16.699,3.028,0.628,0.32),
		Vector4(-15.716,4.763,0.336,0.31),Vector4(-0.413,1.668,0.448,0.294),
		Vector4(-0.714,2.673,0.239,0.17),Vector4(-0.117,-2.583,0.324,0.201),
		Vector4(6.25,-8.347,0.861,0.331),Vector4(5.721,-9.222,0.378,0.257),
		Vector4(8.228,-9.281,0.488,0.259),Vector4(-15.89,-6.54,0.658,0.414),
		Vector4(16.123,-1.134,0.792,0.366), Vector4(16.247,0.016,0.413,0.244),
		Vector4(-1.893,-11.413,1.091,0.681),Vector4(-0.537,-11.201,0.547,0.529),
		Vector4(-3.998,-10.137,0.526,0.461),Vector4(-3.622,-11.031,0.252,0.287),
		Vector4(3.417,-10.328,0.772,0.524),Vector4(3.939,-11.264,0.412,0.357),
		Vector4(4.993,-10.681,0.279,0.273),Vector4(7.415,-10.224,0.218,0.216)
	]:
		var p := Vector3(floe.x, Layout.SEA + floe.w, floe.y)
		var count := maxi(1,roundi(floe.z/0.297))
		var r := floe.z / count
		var fishing := floe.x < -12.71 and floe.x > -12.8
		for x in range(-count,count+1):
			for z in range(-count,count+1):
				var rr := float(x*x + z*z) / float(count*count)
				if rr > rng.randf_range(0.891,1.248):
					continue
				if fishing and x >= 0 and x <= 2 and abs(z) <= 1:
					continue
				var pos := p + Vector3(x*r,-0.069,z*r)
				var w := floe.w + 0.117
				var c := Color("3f86c8").lerp(Color("59ccf5"),rng.randf())
				blocks.box(pos + Vector3.DOWN * w*0.5,Vector3(r+0.001,w,r+0.001),c)
				var snow := SNOW if rng.randf() > 0.37 else SNOW_SHADOW
				blocks.box(pos,Vector3(r+0.005,0.139 if snow==SNOW else 0.127,r+0.005),snow)
	# The taller bird wears a red wool cap. The chick faces the bobber.
	_penguin(Vector3(-13.447,-0.763,7.873),1.381,0.841,true,true)
	_penguin(Vector3(-11.856,-0.763,8.677),0.95,-1.154,false,false)
	_penguin(Vector3(-10.397,-1.023,9.247),1.003,0.384,false,false)
	_penguin(Vector3(-9.973,-1.023,9.652),0.728,-0.493,true,false)
	_penguin(Vector3(14.812,-1.004,7.401),0.94,-0.824,false,false)
	_penguin(Vector3(15.163,-1.004,7.627),0.681,-0.86,false,false)
	_penguin(Vector3(-2.153,-0.712,-11.364),1.096,0.784,false,false)
	_penguin(Vector3(-1.714,-0.712,-11.049),0.75,0.44,true,false)
	_penguin(Vector3(-0.316,-0.864,-11.166),0.894,-0.84,false,false)
	# Broken blue ice scatters in short trails along the edges. Kept clear
	# of the egret's glide so its trail reads against the dark open channel.
	for cluster: Vector3 in [
		Vector3(-15.198,7.372,1.74),Vector3(-8.022,10.103,1.586),
		Vector3(-2.331,10.049,1.21),Vector3(0.571,7.936,0.881),
		Vector3(7.429,7.821,0.911),Vector3(15.366,8.669,1.248),
		Vector3(16.389,0.511,1.565),Vector3(2.057,-10.361,1.766),
		Vector3(7.084,-8.928,1.174),Vector3(-4.697,-10.947,0.894)
	]:
		for i in 14:
			var q := Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(0.33,1.0)
			var r := rng.randf_range(0.047,0.18)
			var ice := Color("38e3f5").lerp(Color("2c96dd"),rng.randf())
			blocks.glow = rng.randf_range(0.396,1.259)
			blocks.put(cluster.x+q.x*cluster.z,Layout.SEA+r*0.133,cluster.y+q.y*0.677,
				r,r*0.891,r*0.924,ice,Basis(Vector3.UP,rng.randf_range(-0.587,0.363)))
	blocks.glow = 0.0
	_ice_rod()

func _ice_rod()->void:
	var grip:=Vector3(-13.45,-.374,8.169)
	var tip:=Vector3(-12.452,.454,8.021)-grip
	var joint:=Vector3(-12.863,.391,8.088)-grip
	var pole:=Voxels.new()
	pole.beam(Vector3.ZERO,joint,.044,.046,SPRUCE)
	pole.beam(joint,tip,.033,.032,TIMBER)
	pole.box(tip,Vector3(.063,.057,.067),GOLD)
	_rod=pole.attach(root,"Willow rod",material)
	_rod.position=grip
	var thread:=Voxels.new()
	thread.put(.0,-.5,.0,.018,1.,.018,TAR)
	_line=thread.attach(root,"Fishing line",material,false)
	var cork:=Voxels.new()
	cork.put(.0,.046,.0,.11,.132,.112,CINNABAR)
	cork.put(.0,.14,.0,.091,.077,.093,GOLD)
	_float=cork.attach(root,"Biting float",material)
	var fish:=Voxels.new()
	fish.put(.0,-.12,.0,.113,.296,.168,SEAFOAM)
	fish.put(.049,-.056,.0,.069,.211,.148,SNOW)
	for s:float in [-1.,1.]:
		fish.put(.0,-.297,.061*s,.071,.12,.096,TWILIGHT,Basis(Vector3.RIGHT,-s*.614))
		fish.put(.021,-.034,.087*s,.044,.047,.036,MARINE)
	_catch=fish.attach(root,"A single smelt",material)

func _ice_fishing(t:float)->void:
	# The pole pivots around the flipper. Solve the line from the moving
	# tip to the cork, including slack take-up and the drop back into ice.
	var phase:=fposmod(t,7.731)
	var tug:=smoothstep(1.47,2.157,phase)*(1.-smoothstep(2.77,3.73,phase))
	var up:=smoothstep(3.133,3.717,phase)*(1.-smoothstep(5.873,7.131,phase))
	_rod.rotation.z=-.083*tug+.237*up+.016*cos(t*2.137)
	var tip:=_rod.transform*Vector3(.998,.828,-.148)
	var hook:=Vector3(-12.452,Layout.SEA+.011*cos(t*2.71)-tug*.119,8.021)
	hook+=Vector3(-.084+cos(t*3.162)*.089,1.426+.057*sin(2.919*t),.037*cos(t*2.198))*up
	var down:=hook-tip
	var plane:=Basis(Quaternion(Vector3.DOWN,down.normalized()))
	_line.transform=Transform3D(plane.scaled_local(Vector3(1.,down.length(),1.)),tip)
	_float.position=hook
	_catch.position=hook
	_catch.rotation=Vector3(.877*cos(10.348*t)*up,2.711*t,.43*sin(13.16*t))
	for i in _chicks.size():
		var hop:=pow(maxf(.0,sin(t*2.703+i*3.716)),4.)*.15*up if i<3 else .0
		_chicks[i].rotation.z=.047*sin(1.773*t+i)+hop*(1. if i%2 else -1.)
		_chicks[i].rotation.x=-.071+.136*up*cos(1.147*t+.436*i)

func _winch(t:float)->void:
	# The packed ice never stretches. Only the free rope between the
	# pulley and the hook shortens while the sling swings under load.
	var u:=fposmod(t+.76,8.363)
	var lift:=smoothstep(.642,2.711,u)*(1.-smoothstep(4.631,7.121,u))
	var length:=1.014-.536*lift
	chain.scale.y=length
	cargo.position.y=1.014-length
	_derrick.rotation.z=(.061+.117*lift)*sin(t*1.847)
	_derrick.rotation.x=.057*cos(t*1.421)
	cargo.rotation.y=.38*sin(t*1.171)

func _penguin(base: Vector3, scale: float, yaw: float, hat: bool, fishing: bool) -> void:
	var prev:=blocks
	var move:=not fishing and (base.z>7.261 or base.z < -10.)
	if move:
		blocks=Voxels.new()
		blocks.frame=framing(Vector3.ZERO,yaw,scale)
	else:
		blocks.frame=framing(base,yaw,scale)
	var coat := Color("15223e")
	blocks.put(0,0.287,0,0.331,0.389,0.278,coat)
	blocks.put(0,0.273,0.089,0.279,0.356,0.204,SNOW)
	blocks.put(0,0.463,0.027,0.321,0.17,0.272,coat)
	blocks.put(0,0.582,0.056,0.295,0.172,0.257,coat)
	blocks.put(0,0.655,0.064,0.237,0.087,0.208,coat)
	blocks.put(0,0.507,0.213,0.116,0.063,0.135,GOLD)
	blocks.put(0,0.476,0.225,0.093,0.036,0.087,BRASS)
	for s in [-1,1]:
		blocks.put(s*0.102,0.041,0.102,0.143,0.073,0.256,GOLD,Basis(Vector3.UP,s * 0.239))
		blocks.put(s*0.094,0.534,0.176,0.086,0.137,0.043,SNOW)
		blocks.put(s*0.093,0.556,0.201,0.039,0.058,0.019,TAR)
		blocks.put(s*0.091,0.563,0.212,0.013,0.019,0.011,SNOW)
		blocks.sway = 0.011
		var arm := Vector3(0.176*s,0.392,0)
		var end := Vector3(s*0.224,0.361,0.265) if fishing else Vector3(s*0.233,0.163,0.052)
		blocks.beam(arm,end,0.088,0.113,coat)
		blocks.sway = 0
	if hat:
		blocks.put(0,0.658,0.078,0.367,0.092,0.322,CINNABAR)
		blocks.put(0.029,0.745,0.051,0.284,0.092,0.239,BRICK)
		blocks.put(0.072,0.806,0.015,0.172,0.081,0.184,CINNABAR)
		blocks.put(0.116,0.861,0.027,0.114,0.112,0.113,SNOW)
		blocks.put(0,0.419,0.033,0.396,0.073,0.376,CINNABAR)
		blocks.put(-0.089,0.327,0.226,0.089,0.186,0.063,BRICK)
		blocks.put(-0.089,0.235,0.226,0.09,0.043,0.067,SNOW)
	blocks.frame=Transform3D.IDENTITY
	if move:
		var chick:=blocks.attach(root,"Watching chick",material)
		chick.position=base
		_chicks.append(chick)
		blocks=prev

func _ridge() -> void:
	# A narrow shelf carries a watchful ibex and its kid. The flat landing
	# remains outside both the playable ice and the egret's return flight.
	var shelf := Vector3(-5.528,0.713,-9.991)
	for i in range(-4,5):
		for j in range(-3,4):
			var radius := i*i + j*j*1.893
			if radius > 19.03 + 2.443*sin(i+j):
				continue
			var lip := 0.0 if radius < 11.1 else rng.randf_range(0.111,0.56)
			var p := shelf + Vector3(i*0.316,-lip,j*0.289)
			var h := p.y - Layout.SEA + 0.173
			var ice := Color("2c94d4").lerp(Color("3a5baf"),rng.randf())
			blocks.box(p-Vector3.UP*(h*0.5+0.07),Vector3(0.317,h,0.29),ice)
			blocks.box(p-Vector3.UP*0.072,Vector3(0.337,0.144,0.317),SNOW)
			if j>=2 and i%3:
				blocks.glow = 0.584
				blocks.box(p+Vector3(0.036,-0.574,0.161),Vector3(0.089,0.796,0.147),Color("7cdeff"))
				blocks.glow = 0.0
	_ibex(shelf+Vector3(-0.515,0,-0.115),1.143,1.027,true)
	_ibex(shelf+Vector3(0.564,0,0.044),0.755,-0.458,false)

func _ibex(base: Vector3, scale: float, yaw: float, adult: bool) -> void:
	var frame := Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),base)
	blocks.frame = frame
	var fleece := Color("fff6e1") if adult else Color("f2d8bf")
	var dun := Color("a67c61")
	blocks.put(0,0.511,-0.043,0.369,0.385,0.672,fleece)
	blocks.put(0,0.663,-0.048,0.256,0.153,0.572,SNOW)
	blocks.put(0,0.442,-0.289,0.33,0.233,0.273,dun)
	blocks.put(0,0.598,-0.383,0.148,0.104,0.207,SNOW,Basis(Vector3.RIGHT,0.737))
	blocks.beam(Vector3(0,0.401,0.14),Vector3(0,0.792,0.273),0.263,0.257,fleece)
	for side in [-1,1]:
		for stride in [-1,1]:
			var p := Vector3(0.133*side,0,stride*0.222 + side*0.048 - 0.037)
			blocks.box(p+Vector3.UP*0.291,Vector3(0.109,0.291,0.147),fleece)
			blocks.box(p+Vector3.UP*0.116,Vector3(0.08,0.187,0.086),dun)
			blocks.box(p+Vector3(0,0.033,0.009),Vector3(0.092,0.071,0.118),TAR)
	var head := frame*Transform3D(Basis.IDENTITY,Vector3(0,0.714,0.251))
	var body := blocks
	if adult:
		grazing = head
		blocks = Voxels.new()
	else:
		blocks.frame = head
	blocks.put(0,0.123,0.104,0.244,0.216,0.264,fleece)
	blocks.put(0,0.062,0.242,0.183,0.136,0.166,dun)
	blocks.put(0,0.09,0.317,0.142,0.072,0.048,TAR)
	if adult:
		blocks.put(0,-0.066,0.231,0.091,0.169,0.103,TAR,Basis(Vector3.RIGHT,-0.307))
	for s in [-1,1]:
		blocks.put(s*0.119,0.142,0.191,0.041,0.047,0.077,TAR)
		blocks.put(s*0.158,0.159,0.022,0.159,0.069,0.098,dun,Basis(Vector3.BACK,s*0.456))
		var last := Vector3(0.083*s,0.191,0.065)
		for j in (9 if adult else 2):
			var a := (j+1)*0.282
			var tip := Vector3((0.083+0.008*j)*s,0.191+sin(a)*0.244,0.223*cos(a)-0.158)
			var size := 0.09-0.007*j
			var horn := Color("82544a").lerp(TAR,j/8.0)
			blocks.beam(last,tip,size,size,horn)
			blocks.box(tip,Vector3.ONE*size,horn)
			last = tip
	if adult:
		ibex_head = blocks.attach(root,"Lookout",material)
		blocks = body
	blocks.frame = Transform3D.IDENTITY

func _warehouses()->void:
	# Short pontoons against the crags, with a raised fish market above
	# the tide. The wedge-shaped stairs lead to the existing cargo quay.
	_jetty(FISHERY+Vector3(.067,-.017,-1.371),3.44,1.031)
	_jetty(Vector3(-16.392,-.174,.106),2.847,2.276)
	_jetty(Vector3(16.357,.071,2.947),2.273,3.191)
	_jetty(Vector3(15.883,-.153,-1.831),1.897,1.596)
	_cabin(FISHERY+Vector3(-.117,.063,-.193),.827,1.079)
	_cabin(Vector3(-16.427,-.086,.053),.84,1.026)
	_cabin(Vector3(-15.78,.443,-2.169),.576,.749)
	_cabin(Vector3(15.529,-.037,-1.57),.691,-.783)
	for j in 15:
		var x:=-1.309+j*.181
		var rot:=Basis(Vector3.RIGHT,.194)
		blocks.put(-16.731+x,1.324,4.147,.186,.103,.841,SNOW if j%3==1 else BRICK,rot)
		blocks.put(-16.731+x,1.181,4.571,.184,.197,.113,SNOW if j%3==1 else CINNABAR)
	for s:float in [-1.,1.]:
		blocks.put(-16.731+1.139*s,.47,4.354,.147,1.539,.14,TAR)
		lantern(Vector3(-16.731+1.146*s,.86,4.553),.846)
		blocks.put(-16.731+1.083*s,.211,4.172,.146,.169,1.036,TAR)
	blocks.put(-16.731,.121,4.282,2.397,.514,.714,TIMBER)
	blocks.put(-16.731,.434,4.243,2.498,.136,.791,SNOW)
	for i in 7:
		var x:=-17.661+.284*i
		blocks.put(x,.536,4.276,.149,.109,.536,SEAFOAM if i%2 else FROST,Basis(Vector3.UP,.197*sin(i)))
		blocks.put(x,.547,4.471,.119,.092,.137,MARINE)
		blocks.put(x-.053,.579,4.509,.066,.054,.067,SNOW)
	for z:float in [-1.127,2.316,5.016]:
		var x:=-15.851+.115*z
		blocks.put(x,1.104,z,.102,2.567,.108,SPRUCE)
		blocks.put(x+.397,2.277,z,1.067,.094,.073,GOLD)
		for j in 8:
			blocks.sway=.041+.009*j
			blocks.put(x+.473,2.174-.123*j,z,.717,.137,.073,BRICK if j%2 else CINNABAR)
		blocks.sway=.0
		flat_star(Vector3(x+.473,1.713,z+.041),.417,SNOW)
		lantern(Vector3(x+.913,2.044,z),.893)
	_jetty(Vector3(16.133,.014,.019),2.213,2.801)
	_shore_ice()
	_spruce(Vector3(-14.753,.0,5.15),1.081)
	_spruce(Vector3(-15.249,-.31,5.424),.817)
	accent(FISHERY+Vector3(.249,1.215,1.756),1.621,2.839,WINDOWS)
	# A second band of far houses across the water silhouettes the cable.
	for i in 12:
		var s:=1. if i%2 else -1.
		var p:=Vector3(s*(2.614+1.249*floorf(i*.5)),.047+.277*absf(sin(i*1.711)),-12.291-.512*cos(i))
		_berg(p,1.641,1.58,.0)
		_cabin(p,.413+.139*cos(i*1.716),-.376*s)
