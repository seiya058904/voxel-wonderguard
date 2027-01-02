extends RefCounted
## Each projectile is one merged mesh at rest and a single dynamic instance in flight.
## Coordinates use +Z for the leading tip, in 1/32-unit design increments.
const Blocks=preload("res://core/blocks.gd")
const ShaderCode=preload("res://fx/ammunition.gdshader")
const Batch=preload("res://fx/batch.gd")
const STEP:=1./32.
const SALMON:=3
const TEA:=6
const MUSHROOM:=7
const BOTTLE:=8
const ACORN:=9
const STEAM:=10
const SWIFT:=11
const DRUM:=12
const RAIL:=13
const ROCKET:=14
const ACID:=15
const FIN:=16
const TUG:=17
# Six miniatures per family, in catalogue order.
const DART:=18
const RIFT:=DART+2
const SHELL:=24
const SEED:=30
const COMB:=36
const LETTER:=37
const MOON:=38
const ECHO_BLADE:=39
const RIFT_GATE:=40
const CRAB_ROCKET:=41
const SIEGE_SHELL:=42
const CARRIER_DART:=43
const INTERCEPTOR:=44
const VOID_LASH:=45
const LANCE:=46
const RIME:=47
const THORN:=48
const LOTUS:=49
const URCHIN:=50
const BAMBOO:=51
static var baked:Dictionary={}
var parts:Dictionary={}
var kit:Blocks
var dim:=false
var parent:Node3D

func _init(owner:Node3D)->void:
	parent=owner

func configure(quiet:bool)->void:
	dim=quiet
	for pool in parts.values():pool.mat.set_shader_parameter("flash_gain",.53 if dim else 1.)

func step(when:float)->void:
	for pool in parts.values():pool.step(when)

func clear()->void:
	for pool in parts.values():pool.reset()

func shoot(style:int,p:Vector3,target:Vector3,at:float,flight:float,scale:float,apex:float=0.,edge:Color=Color.WHITE)->void:
	if not parts.has(style):
		var system:=Batch.new()
		parent.add_child(system)
		system.init(ShaderCode,_mesh(style),40,true)
		system.step(parent.clock)
		system.mat.set_shader_parameter("flash_gain",.53 if dim else 1.)
		parts[style]=system
	if p.distance_squared_to(target)<.001:return
	var pool:Batch=parts[style]
	pool.spawn(p,target-p,Vector3.ONE*scale,edge,at,flight,style,apex)

func _b(x:float,y:float,z:float,width:float,height:float,length:float,tint:String,glow:float=0.,twist:float=0.)->void:
	var c:=Color(tint)
	c.a=glow
	kit.add(Vector3(x,y,z)*STEP,Vector3(width,height,length)*STEP,c,Basis(Vector3.FORWARD,deg_to_rad(twist)))

func _mesh(id:int)->ArrayMesh:
	if baked.has(id):return baked[id]
	kit=Blocks.new()
	match id:
		0:
			_b(0,0,-1,2.8,2.8,11,"ffa21d",.52)
			_b(0,0,4.5,2.1,2.1,3.8,"fffcbc",1.)
			_b(0,0,-5,3.3,3.3,2.37,"bc3724",.26)
			_b(0,0,-7,1.56,1.56,2.2,"fff56e",.94)
		1:_sword()
		2:_harpoon()
		SALMON,TEA:_roll(id==TEA)
		4:_feather()
		5:_carrot()
		MUSHROOM:_fungus()
		BOTTLE:_potion()
		ACORN:_acorn()
		STEAM:_rocket()
		SWIFT:_dart()
		DRUM:_drum()
		RAIL:_shuttle()
		ROCKET:_missile()
		ACID:_ampoule()
		FIN:_sabre()
		TUG:_outrider()
		RIFT,ECHO_BLADE:_rift_blade(id==ECHO_BLADE)
		RIFT_GATE:_rift_gate()
		CRAB_ROCKET:_crab_rocket()
		SIEGE_SHELL:_siege_shell()
		CARRIER_DART,INTERCEPTOR:_patrol(id==INTERCEPTOR)
		VOID_LASH:_tendrils()
		LANCE:
			_b(0,0,-2,1.41,1.41,18.,"ff101e",.91,45.)
			_b(0,0,6,2.77,2.77,4.,"ff0936",.91,45.)
			_b(0,0,8,1.84,1.84,2.74,"ffac99",.88,45.)
			_b(0,0,10.,.93,.93,2.,"ffffff",.94,45.)
		RIME:
			for j in range(-3,4):
				var w:=4.41-absf(j)*1.11
				_b(0,0,2.*j,w,w,2.11,"7be8ff" if j>0 else "477ee8",.41,45.)
			_b(0,2.31,0,.77,.74,8.47,"e6ffff",.77)
		COMB:
			for n in 6:
				var a:=PI*n/3.
				_b(sin(a)*4.,cos(a)*4.,0.,4.19,.91,1.21,"ffa40b" if n%2 else "fff19e",.88,n*60.)
		LETTER:
			_b(0,0,0,12,8,1,"e89c28",.24)
			_b(0,0,1,10,6,1.35,"fff9e8",.42)
			for side in [-1,1]:
				_b(side*2.18,1.,1.83,5.,.57,.46,"ce8241",.19,-side*29)
			_b(0,-.09,2.08,2.27,2.27,.94,"e6233c",.35,45)
		MOON:
			for n in range(-5,6):
				var f:=n*.236
				var w:=1.-absf(f)*.65
				_b((cos(f)-.61)*9.,sin(f)*9.,0.,4.5*w,2.71,2.81*w,"78dfff",.59,rad_to_deg(-f))
				_b((cos(f)-.61)*9.+1.61*w,sin(f)*9.,1.33*w,1.38*w,2.4,.72,"dcffff",1.,rad_to_deg(-f))
		THORN:
			# Dosed ampoule, amber stopper and opposed cutting barbs.
			_b(0,0,0,2.44,2.44,8.11,"1c936b",.23,45.)
			_b(0,0,4,1.41,1.41,6.47,"d8ff5b",.71)
			_b(0,0,-3,3.39,3.39,1.45,"ffb230",.36,45.)
			for s in [-1,1]:_b(s*1.47,0,1.,.94,1.,3.61,"69ffba",.46)
		LOTUS:
			_b(0,0,0,1.26,1.26,12.,"60bb22",.24)
			for n in 4:
				var a:=n*PI*.5
				_b(1.63*cos(a),1.63*sin(a),.86,1.7,2.36,5.11,"fd6989",.31,-90.*n)
				_b(2.1*cos(a),2.1*sin(a),-1.,1.47,1.66,3.46,"ffb2aa",.41,-90.*n)
			_b(0,0,5.36,2.,2.,2.86,"ffe78a",.74,45.)
		URCHIN:
			_b(0,0,-1,4.34,4.34,4.21,"1ec8dc",.24,45.)
			_b(0,0,3,1.48,1.48,10.64,"e4ffff",.61)
			for n in 6:
				var a:=n*PI/3.
				_b(2.01*cos(a),2.01*sin(a),.39,1.17,.92,6.37,"ff627d",.41,-60.*n)
		BAMBOO:
			for j in range(-3,4):
				_b(.23*j,.0,2.*j,4.23-1.07*absi(j),.61,2.16,"6ddd28" if j<1 else "94f022",.22)
				_b(.23*j,.31,2.*j,.47,.24,2.17,"effe62",.53)
		_:
			if id>=SEED:_pollen(id-SEED)
			elif id>=SHELL:_cargo(id-SHELL)
			else:_missive(id-DART)
	var result:=kit.mesh()
	kit=null
	baked[id]=result
	return result

func _sword()->void:
	_b(0,0,2,2.24,1.01,14.22,"eaffff",.43)
	_b(0,.08,2,.73,1.13,14.74,"61eeeb",.7)
	_b(0,0,10,1.35,.87,1.82,"ffffc9",.8)
	_b(0,0,11.42,.62,.61,1.04,"fffcd3",1.)
	_b(0,0,-5.46,7.62,1.4,1.57,"ffa317",.52)
	for side in [-1,1]:
		_b(side*3.51,0,-4.61,1.37,1.51,1.57,"ffe555",.52)
		_b(side*1.23,0,-4.9,.55,1.44,2.66,"ffda5e",.63)
	_b(0,0,-5.48,2.32,2.05,2.26,"31cbb9",.3,45.)
	_b(0,0,-8.76,1.14,1.1,4.7,"992647")
	_b(0,0,-11.4,1.97,1.68,1.42,"ffc64e",.3)
	_b(.21,0,-13,1.12,.81,2.08,"ef3243",.21)

func _harpoon()->void:
	_b(0,0,-.31,1.53,1.51,16.7,"6edfff",.57)
	_b(0,0,.91,.71,1.71,17.9,"e8feff",.74,45.)
	for side in [-1,1]:
		for i in 4:_b(side*(.37+i*.53),0,7.39-i*1.44,1.13,.86,1.78,"82e9ff" if i%2 else "3d99ff",.63)
		_b(side*1.19,0,-6.35,.93,.74,3.37,"1644bd",.31)
		_b(side*2.08,0,-7.59,1.01,.65,2.99,"57fcff",.56)
	_b(0,0,-4.62,2.18,2.16,.87,"ffd249",.32)

func _roll(is_green:bool)->void:
	_b(0,-.6,0,8.,5.3,7.92,"16293a")
	_b(0,-.5,0,9.2,5.07,5.51,"102733")
	_b(0,-.5,0,5.84,5.07,9.15,"113341")
	_b(0,2.36,0,7.1,1.05,7.21,"fff5cd")
	_b(.64,2.86,-.4,3.24,1.15,4.1,"69e849" if is_green else "ff6440",.17)
	_b(-1.67,2.71,-.8,1.39,1.26,2.77,"fff982",.24)
	_b(1.62,2.81,1.44,2.5,1.15,1.3,"fca124" if is_green else "72d31e")
	for i in 3:_b(-3.37+3.*i,-.37,4.11,.86,2.74,1.09,"21564b")

func _feather()->void:
	_b(0,0,-.67,.91,.74,19.7,"fcba36",.73)
	_b(0,0,9.21,1.3,1.31,2.4,"ffec97",.75,45.)
	for side in [-1,1]:
		for j in 8:
			var scale:=1.+2.12*sin(PI*j/8.)
			_b(side*(scale*.46+.31),0,6.65-j*1.87,scale,.47,1.61,"f1ffff" if j%3 else "8ef6e2",.45)
			_b(side*(scale+.28),0,5.9-j*1.87,.56,.42,1.35,"fff0b5",.59)
	_b(0,0,-8.61,1.51,1.31,2.29,"bb163d",.29)

func _carrot()->void:
	_b(0,0,-3.44,1.14,1.1,12.3,"76412a")
	for j in 6:
		var w:=3.78-j*.54
		_b(0,0,1.06+j*1.33,w,w,1.47,"ff8721" if j%2 else "ffb331",.26,45.)
	for side in [-1,1]:
		_b(side*1.06,0,-6.79,1.25,.78,3.4,"8cdf27",.28)
		_b(side*2.18,0,-8.18,1.1,.58,2.57,"3ab559",.24)
	_b(0,0,-.94,2.74,2.74,1.1,"fff69f",.42)

func _fungus()->void:
	_b(0,-.73,.0,3.48,5.8,3.39,"fff1c7")
	_b(0,2.,0,8.34,2.86,6.5,"de285c",.26)
	_b(0,2.,0,6.48,2.79,8.26,"ed2d68",.26)
	_b(0,3.56,0,5.29,1.76,5.34,"fb6466",.22)
	_b(-1.1,4.41,.1,2.1,.73,1.91,"fffb9a",.46)
	_b(2.61,3.49,.8,1.87,.73,1.77,"fffb9a",.48)

func _potion()->void:
	_b(0,-1.32,0,6.46,6.2,6.46,"349ef3",.34)
	_b(0,-1.69,0,7.38,4.12,5.41,"a925f0",.54)
	_b(0,-1.69,0,5.41,4.12,7.38,"c549ed",.5)
	_b(0,2.91,0,3.12,3.46,3.12,"b6fbff",.42)
	_b(0,4.32,0,4.86,1.16,4.86,"ffa345",.14)
	_b(0,5.65,0,3.21,1.6,3.21,"ad662f")
	_b(2.71,.11,3.26,1.,2.39,.91,"fffde9",.77)

func _acorn()->void:
	_b(0,0,1.,7.94,8.,8.34,"c87320")
	_b(0,0,1.63,9.79,6.82,7.03,"ed9228",.14)
	_b(0,0,2.27,6.8,9.72,5.86,"f4b741",.21)
	_b(0,0,5.62,4.28,4.29,2.91,"ffca4d",.53)
	_b(0,0,7.,2.24,2.24,2.02,"fff183",.85)
	_b(0,0,-2.8,10.39,10.32,2.6,"88472f")
	_b(0,0,-3.91,8.78,8.72,2.51,"663127",.13,45.)
	_b(0,0,-5.74,5.4,5.4,1.81,"99612d")
	_b(0,0,-7.44,1.72,1.71,3.11,"734724")
	_b(2.44,0,-7.58,4.36,1.01,1.61,"64ca31")
	_b(4.22,0,-8.94,2.41,1.01,1.16,"9bea37")

func _rocket()->void:
	_b(0,0,0,5.1,5.12,10.71,"337b8c")
	_b(0,0,4.23,6.11,6.16,3.77,"ce421c")
	_b(0,0,6.74,4.36,4.39,2.33,"ff9533")
	_b(0,0,8.33,2.69,2.71,1.19,"ffcc5a",.42)
	_b(0,0,-5.1,6.1,6.1,1.67,"ffb329")
	_b(0,0,-7.,4.2,4.2,2.51,"403543")
	_b(0,0,-8.59,2.84,2.82,1.88,"fff197",1.)
	for i in 4:
		var a:=i*PI*.5
		_b(3.5*cos(a),3.5*sin(a),-4.46,2.09,1.14,4.47,"ed5123",.14,-90.*i)

func _dart()->void:
	# A split sunlit feather. The cyan core remains visible against the clouds.
	_b(0,0,1.26,1.31,1.27,16.8,"00faff",.88)
	_b(0,0,8.24,1.82,1.83,4.3,"fffbb7",.78,45.)
	_b(0,0,-4.71,2.66,2.57,2.54,"ffaa00",.66,45.)
	for side in [-1,1]:
		for j in 5:
			_b(side*(j+1)*.93,0,-.29-j*1.41,1.37,.81,7.588-j*.59,"ffb519" if j==0 else "20f6eb",.73-.091*j)
			_b(side*(j+1)*.93,0,3.43-j*1.71,1.61,.893,1.813,"ffffbb",.64)
		_b(side*1.14,0,-7.693,1.127,1.37,4.831,"7eefff",.58)

func _drum()->void:
	_b(0,0,0,12.211,9.712,6.607,"ac0927",.158)
	_b(0,0,0,6.987,9.687,12.158,"f91e25",.211)
	_b(0,0,0,10.187,9.78,10.093,"de1323",.167)
	for s in [-1.,1.]:
		_b(0,s*4.763,0,13.278,1.424,7.191,"ffb50b",.15)
		_b(0,s*4.764,0,7.175,1.571,13.371,"ffc73a",.157)
		_b(0,s*4.756,0,11.233,1.443,11.279,"ffad00",.264)
		_b(0,s*5.462,0,10.483,.871,6.731,"fff5d1",.36)
		_b(0,s*5.468,0,6.947,.888,10.467,"fff2c4",.32)
		_b(0,s*5.936,0,4.516,.409,4.508,"ff343b",.33)
		for v in [-1.,1.]:
			_b(s*5.,v*2.912,5.,1.56,1.25,1.61,"ffda49",.48)
			_b(s*5.,v*2.912,-5.,1.57,1.249,1.61,"ffcc42",.34)
			_b(s*3.811,0,v*5.25,1.424,8.426,.992,"44182d")
		_b(s*6.225,.06,0,.996,3.427,3.417,"ffeb48",.496,0)
		_b(0,.06,s*6.122,3.313,3.262,.889,"ffef6a",.413,45.)

func _shuttle()->void:
	_b(0,0,1.982,2.484,2.441,16.19,"f4feff",.677,45.)
	_b(0,0,10.55,1.531,1.473,4.231,"bbffff",1.)
	for j in 4:
		var a:=PI*.5*j
		_b(sin(a)*1.684,cos(a)*1.684,-.31,1.892,1.111,12.243,"1287ff",.49,j*90.)
		_b(sin(a)*2.24,cos(a)*2.24,-.54,1.667,.727,6.789,"304484",.15,j*90.)
	for j in 2:
		_b(0,0,-5.573+j*7.536,4.031,3.936,1.22,"36eeff",.84,45.)
	_b(0,0,-7.284,3.12,3.079,2.392,"132556")
	_b(0,0,-9.143,2.494,2.523,1.932,"53eaff",1.,45.)

func _missile()->void:
	_b(0,0,-.43,6.438,6.517,16.33,"efeee8")
	_b(0,0,-.518,7.038,6.889,15.015,"ff5932",.127,45.)
	_b(0,0,-5.338,7.359,7.264,1.946,"143455",0.,45.)
	_b(0,0,5.521,7.333,7.241,1.329,"7a2133",0.,45.)
	for i in 4:
		_b(0,0,7.942+i*1.131,6.128-i*1.227,6.119-i*1.241,1.655,"ffc43e" if i==3 else "ff262a",.192,45.)
		var a:=PI*.5*i
		_b(sin(a)*4.177,cos(a)*4.177,-6.722,1.071,4.721,6.693,"13335a",0.,90.*i)
		_b(sin(a)*6.466,cos(a)*6.466,-7.721,1.335,1.467,4.677,"ffa338",.074,90.*i)
		_b(sin(a)*4.631,cos(a)*4.631,2.514,1.629,.772,2.863,"ffd64a",.49,90.*i)
	_b(0,0,-8.579,5.903,5.893,3.821,"16293b")
	_b(0,0,-10.782,5.336,5.321,1.221,"ff4322",.563,45.)
	_b(0,0,-12.33,3.671,3.625,2.763,"ffdb38",.916,45.)
	_b(0,0,-14.364,2.296,2.314,2.48,"fffff2",1.)

func _ampoule()->void:
	_b(0,0,0,6.73,6.62,11.7,"7eec11",.313,45.)
	_b(0,0,0,6.393,6.471,11.761,"b4ff12",.42)
	for s in [-1,1]:
		_b(0,0,s*4.772,7.546,7.392,1.616,"164d53",0.,45.)
		_b(0,0,s*4.621,7.462,7.437,1.318,"ef9e14",.174)
		_b(s*4.659,0,0,1.153,1.274,8.891,"e2ffd8",.648)
		_b(0,s*4.22,0,1.641,1.527,8.218,"0c7064",.0)
	_b(0,0,6.479,5.261,5.271,1.723,"ffb320",.19,45.)
	_b(0,0,7.637,3.006,3.041,1.614,"ffff84",.81,45.)
	_b(0,0,-6.5,4.177,4.131,2.543,"18843a")

func _sabre()->void:
	_b(0,0,0,1.678,1.501,25.88,"82f7ff",.783)
	for i in 8:
		var w:=sin(PI*(i+.58)/8.)*7.777
		_b(w*.217,.341,-6.961+i*2.543,.893+w,1.251,2.783,"1db4ff",.315)
		_b(w*.698,.676,-6.93+i*2.543,1.679,.783,3.107,"daffff",.813)
	_b(0,0,-8.841,8.824,2.007,2.156,"ffbf1d",.476,12.)
	_b(0,0,-12.021,1.992,1.973,5.751,"17619c")
	_b(0,0,-15.093,2.731,2.771,1.371,"ffc14d",.34,45.)

func _outrider()->void:
	# The model leaving the dock uses the same scale and paired turbines as the tow boats.
	_b(0,0,-.33,9.594,7.379,15.75,"2d3c5c")
	_b(0,0,-.69,7.771,9.047,14.43,"414e66")
	_b(0,1.32,4.336,10.887,6.697,9.224,"eb3840")
	_b(0,2.,5.874,7.593,7.357,5.827,"ff4b46")
	_b(0,1.02,9.254,8.654,6.12,2.351,"10162a")
	_b(0,-.386,10.348,7.22,2.899,.815,"ff5222",.853)
	_b(0,5.593,-1.728,2.83,2.911,6.348,"bd1628")
	_b(0,4.832,-5.377,3.178,1.289,7.173,"8297a8")
	for s in [-1.,1.]:
		_b(s*4.438,2.512,9.35,2.682,1.916,2.669,"ffe25a",1.,28.*s)
		_b(s*6.276,-.58,-4.614,5.499,1.921,7.662,"cf2338",0.,11.*s)
		_b(s*7.68,-.58,-7.413,3.234,1.967,4.13,"f0ae34",.297)
		for k in 2:
			_b(s*(2.014+k*1.394),.334,10.519,1.169,2.361,1.194,"e2e2d8",.316)
		_b(s*3.12,-.242,-8.726,4.477,4.868,4.77,"9b4f1a")
		_b(s*3.12,-.242,-11.135,3.512,3.681,2.303,"1a66ad",.264)
		_b(s*3.12,-.245,-13.373,2.99,3.,3.204,"30dffe",1.)
		_b(s*3.12,-.24,-16.411,1.363,1.58,6.023,"26b1ff",.716)

func _rift_blade(echo:bool)->void:
	# Split obsidian crescent. The cutting edge is visible from both faces.
	var edge:="b866ff" if echo else "0ce6ff"
	var spine:="6429d7" if echo else "0066c6"
	_b(0,0,2,8,3.4,9,"17132e")
	_b(0,0,6.8,8,2.9,2.6,edge,.66)
	_b(0,0,8.54,4.8,1.8,1.3,"e8ffff",.87)
	for side in [-1,1]:
		for i in 3:
			var x:float=side*(5.68+3.28*i)
			var z:=4.8-2.38*i-.74*i*i
			var span:=6.5-1.3*i
			_b(x,0,z-span*.5,3.39,2.76-.45*i,span,"211b44" if i<2 else spine)
			_b(x,0,z+.61,3.39,2.4-.42*i,2.22,edge,.58)
	_b(0,0,-1.67,4.4,4.7,4.4,"ffaf22",.27,45.)
	_b(0,0,-6.75,2.2,2.2,6.4,spine,.66,45.)

func _rift_gate()->void:
	# Broken octagonal iris around the rear socket, with a clear aperture.
	for n in 8:
		var a:=n*PI/4.
		var x:=sin(a)
		var y:=cos(a)
		_b(11*x,11*y,0,8.72,2.84,2.22,"412170",.12,n*45.)
		_b(9.47*x,9.47*y,0,7.89,1.44,2.32,"be66ff",.74,n*45.)
		if n%2==0:_b(13*x,13*y,0,2.34,2.34,2.68,"ffc044",.48,45.)

func _crab_rocket()->void:
	# Ivory pod, tapered vermilion nose and a recessed jet.
	_b(0,0,-1.,4.64,4.64,11.14,"ddd8e0",.21)
	_b(0,0,-1.,4.54,4.54,11.34,"fff7ea",.19,45.)
	for j in 3:
		var d:=5.14-1.44*j
		_b(0,0,4.87+1.71*j,d,d,1.84,"ee1625",.27,45.)
	_b(0,0,-4.,5.17,5.17,1.91,"392e47",.09,45.)
	for k in 4:_b(3.14*sin(k*PI*.5),3.14*cos(k*PI*.5),-5.,.91,2.,4.41,"c31936",.14,90.*k)
	_b(0,0,-7.37,3.87,3.87,3.11,"ff6014",.81,45.)
	_b(0,0,-10.61,1.87,1.87,4.74,"fff08e",1.,45.)

func _siege_shell()->void:
	# Heavy armour-piercing round with two contrasting driving bands.
	for j in 2:
		_b(0,0,-1.,6.17,6.17,13.11,"292334",.11,j*45.)
		for z in [-4.71,2.47]:_b(0,0,z,6.41,6.41,2.61,"ffad15",.41,j*45.)
	_b(0,0,6.41,5.47,5.47,2.17,"ffbf14",.31,45.)
	_b(0,0,8.31,3.47,3.47,1.87,"fff1a4",.23,45.)
	_b(0,0,-8.,5.71,5.71,1.26,"805533",.16)

func _patrol(wing:bool)->void:
	_b(0,0,0,2.41,2.41,11.47,"b924ff",.89,45.)
	_b(0,0,6.64,1.47,1.47,4.87,"fff6ff",1.,45.)
	_b(0,0,-7.,1.,1.,5.11,"f284ff",.84,45.)
	if not wing:return
	_b(0,0,0,6.,3.41,9.14,"24213f",.11)
	_b(0,1.74,1.41,2.64,1.17,4.31,"d56aff",.53)
	for s in [-1,1]:
		for j in 3:
			_b(s*(3.17+1.27*j),.34*j,-1.11-2.47*j,1.71,1.74,8.14-1.74*j,"493766" if j<2 else "ffb64d",.22)
		_b(s*3.,0,-6.17,1.77,1.44,4.64,"b641ff",.94)
		_b(s*3.,0,-10.,.84,.84,4.44,"ff73f4",.81)

func _tendrils()->void:
	# Local Z is the longitudinal parameter, not a fixed world length.
	# The shader moves shared segment endpoints together as the lash curls.
	var step := 32. / 14.
	for lane in range(-1,2):
		for j in 14:
			_b(lane*16.,0.,(j+.5)*step,1.61 if lane else 2.47,1.67 if lane else 2.21,step,"451b71",.07)

func _missive(family:int)->void:
	match family:
		0: # Amber capsule with a dark bee band
			_b(0,0,0,5.3,5.3,8.4,"ffae10",.47,45.)
			_b(0,0,-1,5.7,5.7,2.8,"542833",.0,45.)
			_b(0,0,5,3.6,3.6,2.2,"fff484",.82,45.)
			for x in [-1,1]:_b(x*3.,1,-2,3.,1.4,4.6,"fffbed",.39,x*22.)
		1: # Spinning carbide bit
			for i in 6:
				var w:=6.3-.82*i
				_b(0,0,-5.2+2.15*i,w,w,2.23,"83fff6" if i%2 else "168ea8",.41,i*33.)
			_b(0,0,-7,7,7,2,"ff9d24",.22)
		3:
			_b(0,0,0,1.6,1.6,16.,"a7cfff",.41)
			_b(0,0,7,4.9,1.9,4.,"ffe645",.68,45.)
			for s in [-1,1]:_b(s*1.4,0,-6,2.4,.9,4.7,"4753ff",.31,45.)
		4:
			_b(0,0,0,3.4,3.2,12.,"fffcd6",.44)
			_b(0,2.,-2,2.2,2.6,7.3,"302044",.18)
			_b(0,0,6,3.7,3.5,1.6,"ff4770",.67)
		5:
			_b(0,0,0,7.6,.94,11.1,"fff1ce",.4)
			_b(0,0,0,3.,1.16,4.5,"f11349",.52)
			for x in [-1,1]:_b(x*2.46,0,x*3.8,1.1,1.24,1.3,"dd2346",.33)

func _cargo(family:int)->void:
	match family:
		0:
			_b(0,0,0,9,9,10,"be6122")
			_b(0,0,0,8,8,10,"ffad21",.27,45.)
			for z in [-3,3]:_b(0,0,z,9.8,9.8,1.25,"633835",0.,45.)
			_b(0,0,5,6.4,6.4,2.1,"ffe822",.75)
		1:
			_b(0,0,0,10.,10.,11.,"26556a")
			_b(0,0,0,9.,9.,11.5,"27d6cc",.32,45.)
			for z in [-4,4]:_b(0,0,z,11.,11.,1.9,"ec8d25",.26)
			_b(0,0,6.2,6.,6.,3.,"fff1ad",.68,45.)
		2:
			_b(0,0,0,11.,9.,10.,"f5ae53",.13)
			_b(0,0,0,11.4,9.4,2.1,"ef354c",.21)
			_b(0,0,0,2.1,9.6,10.35,"f93950",.24)
			_b(0,4.9,0,4.2,2.,3.6,"fff2cf",.47)
		3:
			_b(0,0,0,7.2,7.,9.2,"f8e4ce",.26)
			_b(0,0,.5,8.,7.7,4.7,"f95b34",.42)
			_b(0,0,-5,2.,3.,3.,"eed4aa",.24)
			for s in [-1,1]:
				_b(s*2.,0,-7,4.8,1.6,3.7,"f8446d",.5,s*22.)
				_b(s*2.,2.,3.4,2.,2.,2.,"13244c")
		4:
			_b(0,0,0,6.,6.,10.,"7a373a",0.,45.)
			for i in 3:_b(0,0,2.+2.*i,6.+2.*i,6.+2.*i,2.,"ffd445",.43,45.)
			_b(0,0,7,7.,7.,1.,"ff6c22",.34,45.)
		5:
			_b(0,0,0,8.7,8.7,8.7,"432662")
			_b(0,0,0,9.2,9.2,2.2,"ff3964",.32)
			_b(0,0,4.5,12.,12.,2.,"322441")
			for x in [-1,1]:_b(x*2.6,0,7.,2.5,3.,5.8,"fff1fc",.42)

func _pollen(family:int)->void:
	match family:
		0: # A hinged seed with two toothed jaws
			_b(0,0,-3.,2.35,2.57,6.,"7bbc24",.17)
			for s in [-1,1]:
				_b(0,s*2.06,.27,4.62,1.69,6.24,"d9204b",.22)
				for x in [-1,1]:_b(x*1.57,s*1.21,3.47,.91,1.44,2.35,"fff4a8",.39)
		1: # Copper reagent in a green glass cartridge
			_b(0,0,0,4.13,4.13,6.42,"25d897",.27,45.)
			for z in [-3.,3.]:_b(0,0,z,4.53,4.53,1.53,"df7017",.17,45.)
			_b(0,0,5.1,1.46,1.46,3.81,"afffba",.72)
			_b(-1.4,1.37,0,.61,.61,4.1,"ecffff",.73)
		2: # Quill nib, split tines and a droplet of ink
			_b(0,0,-3.,1.14,1.14,6.78,"272051",.13)
			_b(0,0,-.53,4.13,1.64,2.33,"f1b857",.16)
			for s in [-1,1]:
				_b(s*1.16,0,1.47,1.53,1.27,3.12,"fee8b7",.39)
				_b(s*.71,0,3.69,.84,1.,2.33,"bb8b36",.22)
			_b(0,0,5.61,2.13,2.13,2.16,"5443ff",.47,45.)
		3: # Orchid petals folded back around a jade filament
			for n in 5:
				var a:=n*TAU/5.
				_b(2.22*cos(a),2.22*sin(a),.14,1.44,2.76,5.83,"fa74bf",.27,-72.*n)
				_b(2.87*cos(a),2.87*sin(a),-2.46,1.37,2.13,2.14,"f7b5ff",.32,-72.*n)
			_b(0,0,2.,1.91,1.91,8.26,"2effcf",.63,45.)
		4: # Accordion reed with a brass throat and concertina folds
			_b(0,0,2.,1.46,1.46,10.74,"ffad30",.57)
			for j in 6:_b(0,0,-5.23+1.18*j,3.91,3.91,1.2,"fff3bf" if j%2 else "da3932",.23,45.)
		5: # Rose wrapped around opposing thorns
			_b(0,0,-1.17,1.61,1.61,12.87,"369547",.23)
			for s in [-1,1]:_b(s*1.31,0,-2.1,.87,1.06,3.62,"9cf545",.43)
			for n in 4:
				_b(0,0,.51+1.24*n,5.43-.85*n,5.43-.85*n,1.51,"ed1c4a" if n%2 else "971a4d",.29,n*29.)
			_b(0,0,5.,1.61,1.61,1.76,"ffdc77",.71,45.)
