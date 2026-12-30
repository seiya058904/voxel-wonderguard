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

func shoot(style:int,p:Vector3,target:Vector3,at:float,flight:float,scale:float,apex:float=0.)->void:
	if not parts.has(style):
		var system:=Batch.new()
		parent.add_child(system)
		system.init(ShaderCode,_mesh(style),40)
		system.mat.set_shader_parameter("flash_gain",.53 if dim else 1.)
		parts[style]=system
	if p.distance_squared_to(target)<.001:return
	var pool:Batch=parts[style]
	pool.spawn(p,target-p,Vector3.ONE*scale,Color.WHITE,at,flight,style,apex)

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
