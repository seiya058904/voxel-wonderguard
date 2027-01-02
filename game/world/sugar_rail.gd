extends RefCounted
## The engine and each carriage have an independent pair of axles and sample
## the same closed 3D railway by distance, including the rising rear viaduct.
const Voxels := preload("res://world/voxels.gd")
const COCOA := Color("632932")
const MOCHA := Color("a45435")
const BISCUIT := Color("eea339")
const CREAM := Color("fff1d9")
const CHERRY := Color("e53947")
const BRASS := Color("ffbf3f")
const MINT := Color("189383")
const CANDY := [Color("74dcc5"),Color("fd92b1"),Color("bf85d6"),Color("ffae3d")]
const SPEED := 2.481
const OFFSET := -10.394
const RADIUS := 0.212
const FLOOR_Y := -3.087

var _track := Curve3D.new()
var _length := 0.0
var _cars: Array[Node3D] = []
var _axles: Array[Node3D] = []
var _steam: MultiMeshInstance3D
var _cranks: Node3D
var _lid: Node3D
var _baker: Node3D
var _parts := Voxels.new()

func build(root: Node3D, material: Material) -> void:
	_track.bake_interval = 0.131
	var knots := PackedVector3Array()
	for j in 4:
		var x := -11.43 if j < 2 else 11.43
		var z := -4.31 if j == 0 or j == 3 else 4.31
		for i in 8:
			var a := -PI*0.5-j*PI*0.5-i*PI/16
			knots.append(_point(x+5.536*cos(a),z+5.536*sin(a)))
		for i in 8:
			var u := i*0.125
			match j:
				0: knots.append(_point(-16.966,lerpf(-4.31,4.31,u)))
				1: knots.append(_point(lerpf(-11.43,11.43,u),9.846))
				2: knots.append(_point(16.966,lerpf(4.31,-4.31,u)))
				3: knots.append(_point(lerpf(11.43,-11.43,u),-9.846))
	for i in knots.size()+1:
		var j := i%knots.size()
		var n := (knots[(j+1)%knots.size()]-knots[j-1])*0.167
		_track.add_point(knots[j],-n,n)
	_length = _track.get_baked_length()
	_track_bed()
	_parts.attach(root,"Peppermint viaduct",material)
	for idx in 4:
		var car := Node3D.new()
		car.name = "Biscuit express" if idx==0 else "Macarons"
		root.add_child(car)
		_cars.append(car)
		_parts = Voxels.new()
		if idx == 0:
			_engine()
		else:
			_wagon(idx)
		_parts.attach(car,"Coach",material)
		if idx==0:
			_connecting_rods(car,material)
		elif idx==3:
			_baker_box(car,material)
		var axle_count := 3 if idx==0 else 2
		for j in axle_count:
			_parts = Voxels.new()
			_wheel_pair()
			var axle := _parts.attach(car,"Driving wheels",material)
			axle.position = Vector3((j-(axle_count-1)*0.5)*(0.685 if idx==0 else 0.848),RADIUS,0)
			_axles.append(axle)
	_parts = Voxels.new()
	for j in 17:
		_parts.box(Vector3.ZERO,Vector3.ONE,Color("fff8ed"))
	_steam = _parts.attach(root,"Steam",material,false)
	_steam.multimesh.custom_aabb = AABB(Vector3(-21,-3.1,-14),Vector3(42,10,28))
	_parts = null

func _point(x: float, z: float) -> Vector3:
	var h:=-.118-1.408*clampf(z/9.864,-1.,1.)
	h+=.562*smoothstep(-1.35,8.41,-z)
	h += 0.279*sin(x*0.278-0.081)*maxf(0.0,-z*0.113)
	return Vector3(x,h,z)

func _pos(d: float) -> Vector3:
	return _track.sample_baked(fposmod(d,_length),true)

func _frame(d: float) -> Transform3D:
	var tangent := (_pos(d+0.291)-_pos(d-0.291)).normalized()
	var across := tangent.cross(Vector3.UP).normalized()
	return Transform3D(Basis(tangent,across.cross(tangent).normalized(),across),_pos(d))

func _track_bed() -> void:
	var count := roundi(_length/2.106)
	var dx := _length/(count*12)
	for i in count*12:
		var d := dx*i
		var f := _frame(d)
		_parts.frame = f
		if i%2==0:
			_parts.put(0,-0.203,0,0.42,0.166,1.028,CREAM)
			_parts.put(0,-0.132,0,0.144,0.082,0.948,MOCHA)
		for side in [-1.0,1.0]:
			var s := float(side)
			if i%3 == 0:
				_parts.put(0,-0.047,s*0.31,dx*3.311,0.098,0.084,COCOA)
				_parts.put(0,0.002,s*0.31,dx*3.313,0.017,0.102,BRASS)
				_parts.put(0,-0.242,s*0.527,dx*1.596,0.233,0.068,CHERRY,Basis(Vector3.BACK,0.397))
		if i%12 != 0:
			continue
		var p := f.origin
		var axis := Basis(Vector3.UP,atan2(-f.basis.x.z,f.basis.x.x))
		_parts.frame = Transform3D(axis,p)
		var h := p.y-FLOOR_Y
		_parts.put(0,-0.322,0,1.536,0.137,0.686,CREAM)
		_parts.put(0,-0.467,0,0.816,0.211,0.714,CREAM)
		for s in [-1.0,1.0]:
			_parts.put(s*0.428,-0.476,0,0.838,0.228,0.583,CREAM,Basis(Vector3.BACK,s*0.642))
		var stripes := maxi(4,roundi((h-0.531)/0.331))
		var step := (h-0.511)/stripes
		for j in stripes:
			_parts.put(0,-0.511-(j+0.5)*step,0,0.453,step+0.008,0.464,CREAM if j%2 else CHERRY)
		for s:float in [-1.,1.]:
			_parts.put(s*.446,-.478,.0,.958,.142,.721,BISCUIT,Basis(Vector3.BACK,s*.429))
			_parts.put(s*.316,-.396,.0,.113,.133,.794,MOCHA)
			_parts.detail().put(s*.316,-.388,.0,.063,.073,.826,BRASS)
		_parts.put(.0,-.677,.0,.582,.127,.611,CREAM)
		_parts.put(.0,-.761,.0,.492,.096,.523,BISCUIT)
		_parts.put(0,-h+0.152,0,0.607,0.303,0.633,MOCHA)
		_parts.put(0,-h+0.267,0,0.644,0.094,0.669,BISCUIT)

func _engine() -> void:
	_parts.put(0,0.365,0,2.178,0.191,0.628,CHERRY)
	_parts.put(-0.023,0.502,0,2.051,0.094,0.795,BRASS)
	_parts.put(-0.652,0.813,0,0.758,0.654,0.761,MINT)
	_parts.put(-0.652,1.249,0,0.862,0.115,0.851,BRASS)
	_parts.put(-0.652,1.343,0,0.934,0.124,0.907,MINT)
	_parts.put(-0.652,1.428,0,0.728,0.061,0.853,Color("5bcbc1"))
	_parts.put(0.327,0.804,0,1.289,0.536,0.646,CHERRY)
	_parts.put(0.338,0.813,0,1.281,0.668,0.454,CHERRY)
	for x in [-0.171,0.339,0.867]:
		_parts.put(x,0.807,0,0.064,0.558,0.681,BRASS)
		_parts.put(x,0.809,0,0.067,0.701,0.467,BRASS)
	for s in [-1.0,1.0]:
		_parts.put(-0.633,1.037,s*0.376,0.544,0.278,0.019,COCOA)
		_parts.put(-0.653,1.023,s*0.397,0.042,0.346,0.052,BRASS)
		_parts.put(-0.667,0.683,s*0.398,0.406,0.072,0.047,BRASS)
		_parts.put(-0.663,1.039,s*0.373,0.746,0.056,0.051,COCOA)
		_parts.glow = .663
		_parts.put(-.65,1.038,s*.39,.478,.217,.026,Color("ffae47"))
		_parts.glow = 0
		_parts.put(-.65,.881,s*.407,.638,.044,.066,BISCUIT)
		for shift in [-.283,.283]:
			_parts.put(-.65+shift,1.035,s*.41,.048,.359,.045,BISCUIT)
		for dot in 7:
			_parts.put(-.093+.142*dot,.743,s*.333,.047,.052,.031,BISCUIT)
		_parts.put(.353,.923,s*.342,1.174,.047,.034,BRASS)
		_parts.put(.228,.524,s*.418,1.391,.049,.048,MOCHA)
		_parts.put(.883,.393,s*.487,.297,.144,.141,CHERRY)
		_parts.put(.949,.398,s*.494,.057,.181,.149,BRASS)
		_parts.put(-.871,1.435,s*.227,.114,.035,.139,BRASS)
		_parts.put(0.581,0.411,s*0.39,0.803,0.147,0.088,COCOA)
	for i in 6:
		var a := Basis(Vector3.RIGHT,i*PI/6)
		_parts.put(1.012,0.806,0,0.121,0.554,0.148,BRASS,a)
		_parts.glow = 2.634
		_parts.put(1.096,0.806,0,0.077,0.398,0.107,CREAM,a)
		_parts.glow = 0.0
	_parts.put(0.646,1.297,0,0.192,0.442,0.192,COCOA)
	_parts.put(.646,1.424,0,.257,.061,.251,BISCUIT)
	_parts.put(.646,1.194,0,.255,.119,.257,BRASS)
	_parts.put(.646,1.613,0,.236,.023,.232,COCOA)
	_parts.put(-.196,1.282,0,.094,.278,.093,MOCHA)
	_parts.put(-.196,1.412,0,.126,.072,.13,BRASS)
	_parts.put(0.644,1.522,0,0.316,0.149,0.321,CHERRY)
	_parts.put(0.642,1.589,0,0.361,0.054,0.371,BRASS)
	_parts.put(0.034,1.211,0,0.211,0.214,0.219,BRASS)
	_parts.put(0.036,1.339,0,0.133,0.052,0.144,BISCUIT)
	_parts.put(-1.134,0.287,0,0.292,0.112,0.143,COCOA)
	for j in range(-3,4):
		_parts.put(1.125,0.238,j*0.104,0.096,0.352,0.06,CHERRY,Basis(Vector3.BACK,0.538))
	_parts.put(1.214,.103,0,.064,.063,.817,BRASS)

func _wagon(idx: int) -> void:
	_parts.put(-0.022,0.357,0,1.514,0.146,0.669,COCOA)
	_parts.put(0,0.534,0,1.462,0.266,0.838,MOCHA)
	_parts.put(0,0.322,0,2.143,0.127,0.093,COCOA)
	for s in [-1.0,1.0]:
		for j in 9:
			_parts.put(-0.691+j*0.172,0.601,s*0.426,0.049,0.386,0.047,BISCUIT)
		for j in 3:
			_parts.put(0,0.446+j*0.168,s*0.423,1.481,0.058,0.061,BISCUIT)
		_parts.put(s*0.711,0.622,0,0.067,0.302,0.849,BISCUIT)
	if idx==3:
		for s in [-1.,1.]:
			_parts.put(0,.678,s*.442,1.474,.395,.091,MINT)
			_parts.put(0,.499,s*.455,1.492,.067,.093,BRASS)
			_parts.put(0,.821,s*.452,1.492,.051,.084,BRASS)
			_parts.put(0,.665,s*.478,.193,.406,.065,CHERRY)
			_parts.put(0,.673,s*.513,.093,.094,.036,BRASS,Basis(Vector3.BACK,.785))
			_parts.put(s*.694,.669,0,.111,.381,.896,MINT)
			_parts.put(s*.741,.671,0,.057,.391,.174,CHERRY)
		return
	for j in 3:
		var tint: Color = CANDY[(idx+j)%CANDY.size()]
		var p := Vector3((j-1)*0.446,0.842,0.059*sin(idx*7+j))
		for k in 4:
			var axis := Basis(Vector3.UP,k*PI*0.25)
			_parts.box(p,Vector3(0.412,0.088,0.173),CREAM,axis)
			for s in [-1.0,1.0]:
				_parts.box(p+Vector3.UP*s*0.092,Vector3(0.424,0.116,0.175),tint,axis)
				_parts.box(p+Vector3.UP*s*0.157,Vector3(0.311,0.041,0.136),tint,axis)

func _connecting_rods(engine: Node3D, material: Material) -> void:
	# Each axle uses the same throw, so both rods translate in a circle
	# and remain horizontal while their pins turn with the wheels.
	var linkage := Voxels.new()
	for s in [-1.,1.]:
		linkage.put(0,0,s*.479,1.477,.078,.052,BISCUIT)
		linkage.put(0,0,s*.504,1.369,.037,.034,CREAM)
		for j in range(-1,2):
			linkage.put(j*.685,0,s*.474,.116,.118,.118,CHERRY,Basis(Vector3.BACK,.785))
			linkage.put(j*.685,0,s*.537,.064,.065,.043,BRASS)
	_cranks = linkage.attach(engine,"Synchronous crank pins",material)

func _baker_box(car: Node3D, material: Material) -> void:
	# A hinged parcel hides the biscuit chef on the approach to a bend.
	var top := Voxels.new()
	top.put(.686,0,0,1.493,.149,1.011,MINT)
	top.put(.686,.081,0,1.516,.054,1.029,Color("75d7af"))
	top.put(.686,.061,0,.193,.221,1.036,CHERRY)
	top.put(.686,.062,0,1.521,.215,.175,CHERRY)
	for s in [-1.,1.]:
		top.put(.686+s*.131,.183,0,.324,.081,.139,CHERRY,Basis(Vector3.BACK,s*.449))
		top.put(.686+s*.241,.181,0,.108,.144,.137,CHERRY)
		top.put(.686+s*.137,.143,0,.267,.047,.106,CHERRY)
		top.put(0,0,s*.329,.148,.159,.141,BRASS)
	top.put(.686,.184,0,.144,.143,.194,BRASS)
	_lid = top.attach(car,"Ribbon lid",material)
	_lid.position = Vector3(-.686,.899,0)
	var chef := Voxels.new()
	var honey := Color("f6a14d")
	var heart := Color("f86867")
	chef.put(0,-.313,0,.427,.43,.382,CREAM)
	chef.put(0,-.21,0,.486,.094,.424,CHERRY)
	chef.put(0,.049,0,.593,.492,.436,honey)
	chef.put(0,.043,0,.432,.541,.441,honey)
	chef.put(0,.054,0,.676,.311,.358,honey)
	for s in [-1.,1.]:
		chef.put(.073,-.192,s*.238,.097,.097,.064,CHERRY,Basis(Vector3.BACK,.785))
		chef.put(-.042,-.323,s*.193,.052,.049,.029,COCOA)
		chef.put(0,-.012,s*.219,.379,.174,.043,CREAM)
		chef.put(0,.028,s*.251,.062,.042,.041,COCOA)
		for side in [-1.,1.]:
			chef.put(side*.154,.079,s*.229,.069,.093,.039,COCOA)
			chef.put(side*.164,.096,s*.249,.027,.03,.029,CREAM)
			chef.put(side*.216,-.008,s*.221,.083,.051,.041,heart)
		chef.put(s*.267,.25,0,.169,.164,.139,honey,Basis(Vector3.BACK,.785))
		chef.put(s*.267,.247,s*.068,.096,.097,.034,heart,Basis(Vector3.BACK,.785))
		chef.put(s*.271,-.261,0,.161,.264,.16,CREAM,Basis(Vector3.BACK,s*.711))
		chef.put(s*.371,-.181,0,.169,.164,.164,honey)
		chef.put(s*.182,.413,0,.221,.212,.313,CREAM,Basis(Vector3.BACK,s*.26))
	chef.put(0,.317,0,.404,.135,.298,CREAM)
	chef.put(0,.277,0,.423,.038,.311,BRASS)
	chef.put(0,.468,0,.273,.242,.359,CREAM)
	_baker = chef.attach(car,"Gingerbread pastry chef",material)

func _wheel_pair() -> void:
	_parts.put(0,0,0,0.081,0.081,0.728,COCOA)
	for s in [-1.0,1.0]:
		for i in 5:
			var a := Basis(Vector3.BACK,i*PI*0.2)
			_parts.put(0,0,s*0.329,0.138,0.421,0.125,COCOA,a)
			_parts.put(0,0,s*0.394,0.111,0.328,0.044,BRASS,a)
			_parts.put(0,0,s*0.417,0.034,0.23,0.041,CHERRY,a)
		_parts.put(0,0,s*0.45,0.091,0.089,0.084,CREAM)

func locomotive()->Vector3:
	return _cars[0].position

func animate(t: float) -> void:
	var d := OFFSET+SPEED*t
	for idx in _cars.size():
		var offset := 0.0 if idx==0 else 2.108+(idx-1)*1.871
		_cars[idx].transform = _frame(d-offset)
	for axle in _axles:
		axle.rotation.z = -d/RADIUS
	_cranks.position = Vector3(.12*sin(d/RADIUS),RADIUS+.12*cos(d/RADIUS),0)
	var open := clampf(1.25-absf(_cars[3].position.x)*.105,0,1)
	var tilt := smoothstep(.11,.34,open)
	var rise := smoothstep(.327,.609,open)
	_lid.rotation.z = 1.891*tilt+.029*sin(t*4.17)*tilt
	_baker.position = Vector3(.037,.628+(.691+.036*sin(t*6.17))*rise,0)
	_baker.scale = Vector3.ONE*(.332+rise*.668)
	_baker.rotation.z = sin(3.573*t)*.137*rise
	for j in _steam.multimesh.instance_count:
		var u := fposmod(t*0.674+j/17.0,1.0)
		var old := _frame(d-u*SPEED/0.674)
		var puff := old * Vector3(0.646,1.621,0)
		puff += Vector3(0.226*sin(j*9.65+u*3.47),u*1.221,0.216*cos(j*72.3+u*1.852))
		var size := maxf(0.008,(0.107+u*0.239)*(1.0-smoothstep(0.679,1.0,u)))
		var axis := Basis(Vector3.BACK,j*4.311+u*1.2).scaled(Vector3.ONE*size)
		_steam.multimesh.set_instance_transform(j,Transform3D(axis,puff))
