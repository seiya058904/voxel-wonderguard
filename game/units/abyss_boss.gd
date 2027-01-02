extends "res://units/foe_rig.gd"
## Breakwater. The mouth is an open submarine dock. It has working
## landing lights, two sliding tugs, a hoist, a bridge and an articulated ramp.
enum S { KEEL=320, RAMP, UPPER, EYE, BAIT, BEACON, FINS, FAN, RUDDER, VANE, GILL, HOIST, SHUTTLE, GUIDES=334 }
const NIGHT:=Color("10162a")
const NAVY:=Color("19233a")
const ARMOR:=Color("2d3c5c")
const SLATE:=Color("4f5d7b")
const LEAD:=Color("7288a2")
const SHELL_BLUE:=Color("384965")
const RUST:=Color("803337")
const BURGUNDY:=Color("581c32")
const ENAMEL:=Color("a72136")
const LACQUER:=Color("cc2538")
const SUNSET:=Color("eb3840")
const BRONZE:=Color("ac652c")
const SAFFRON:=Color("fcac19")
const PAPER:=Color("fff1be")
const LAMP:=Color("ffe25a")
const FLARE:=Color("ff4308")
const FLINT:=Color("ffe0c8")
const TOOTH:=Color("e2e2d8")
const DENTIN:=Color("8996ae")
const SEA:=Color("30dffe")
const JET:=Color("0e80ff")
const ARM:=Finish.ARMOUR
const GEM:=Finish.CRYSTAL
# Coordinates in workshop steps, 5 cm each.
const BODY:=Vector3(0,33.,-2.)
const GATE:=Vector3(0,43.5,-6.6)
const JAW:=Vector3(0,23.1,-6.1)
const CAST:=Vector3(0,55.,9.)
const BULB:=Vector3(0,53.4,51.3)
const TAIL:=Vector3(0,33.6,-21.)
const MOUTH:=Vector3(0,26.73,30.08)
const WAKE:=Vector3(0,33.6,-55.)

static func _turn(p:Vector3,x:Vector3,rot:Basis)->Vector3:
	return x*STEP+rot*(p-x*STEP)

# The effect ports use the same nested transforms as the material. Chassis
# translation and the short damage reaction are applied once by Sockets.boss.
static func anchor(port:int,p:Vector3,t:float,stride:float,action:float)->Vector3:
	var value:=p
	match port:
		0:
			var swing:=Basis(Vector3.BACK,.167*sin(t*1.907)+action*.142)
			swing*=Basis(Vector3.RIGHT,.047*cos(t*2.48)-.154*action)
			swing*=Basis(Vector3.UP,.103*cos(t*1.857))
			value=_turn(value,CAST,swing)
			value=_turn(value,GATE,Basis(Vector3.RIGHT,-.013-.116*action-.019*cos(t*2.574)))
		1:
			value=_turn(value,JAW,Basis(Vector3.RIGHT,-.156+.207*action+.053*cos(t*2.574)))
		2:
			value=_turn(value,TAIL,Basis(Vector3.UP,.157*cos(t*2.157+.167*stride)))
		3,4:
			var ready:=smoothstep(.11,.98,action)
			value.z+=.183*sin(3.74*t+p.x*9.212)+.957*ready
			value.y+=.041*sin(t*2.973+p.z*2.23)+.08*ready
	var trim:=Basis(Vector3.BACK,.043*sin(t*1.747)+.013*sin(stride))
	trim*=Basis(Vector3.RIGHT,.043*sin(t*1.801+.617)+.027*action)
	value=_turn(value,BODY,trim)
	return value+Vector3(0,.131*sin(t*2.103+.234)-absf(sin(stride))*.1404,0)

func make(kind:String)->void:
	assert(kind=="boss")
	joint(S.BEACON,BULB)
	tip(BULB)
	joint(S.RAMP,JAW)
	tip(MOUTH)
	joint(S.RUDDER,TAIL)
	tip(WAKE)
	_drydock()
	_hull()
	for sign_side:float in [-1.,1.]:
		_instrument(sign_side)
		_hydroplane(sign_side)
	_faceplates()
	_antenna()
	_motors()

func _armor_screw(x:float,y:float,z:float,side:float=1.,paint:=LEAD)->void:
	box(x,y,z,1.593*side,1.588*side,.962*side,NIGHT,FE)
	box(x,y,z+.424*side,1.296*side,1.331*side,.753*side,paint,FE,Vector3(0,0,45.))
	box(x,y,z+.855*side,1.096*side,.326*side,.152*side,ARMOR)

func _drydock()->void:
	# No solid blocks in the view corridor. Individual ribs carry the lamps.
	joint(S.KEEL,BODY)
	mask(0,33.76,-6.97,42.02,32.691,6.83,5.81,ARMOR,FE)
	mask(0,33.45,-3.427,35.24,25.482,1.08,4.62,NAVY,FE)
	mask(0,33.05,-2.788,29.141,21.425,1.36,4.182,NIGHT)
	mask(0,33.48,-1.973,24.419,15.883,1.271,3.976,ARMOR,FE)
	mask(0,32.86,-1.277,21.439,13.361,.789,3.137,NIGHT)
	for k in 9:
		box(0.,27.317+k*1.41,-.788,17.658,1.159,.93,SLATE if k in [0,8] else NAVY,FE)
	for s:float in [-1.,1.]:
		box(s*16.254,34.192,-1.916,2.882,15.06,1.487,BRONZE,BR)
		for j in 5:
			box(15.919*s,28.74+2.461*j,-.954,1.318,1.147,.983,FLARE if j%3 else SEA,LIT)
		for i in 4:
			var dist:=.384+4.332*i
			push(Vector3(s*(17.463+i*.185),33.711,dist),Vector3(0,-90.*s,0))
			box(0,0,-1.978,4.734,23.367,5.411,ARMOR,FE)
			box(0,1.311,.994,3.843,16.392,.826,NAVY)
			box(0,1.268,1.608,1.351,12.191,.793,SLATE,FE)
			box(0,4.814,2.186,1.427,4.318,.631,SAFFRON,LIT)
			box(0,-4.133,1.734,1.923,1.663,1.302,SEA,HOT)
			box(0,8.043,1.841,3.571,4.371,3.685,BRONZE,BR,Vector3(-47.,0,0))
			pop()
	# Retracting roof crane and light bridges.
	joint(S.UPPER,GATE)
	for i in 4:
		var z:=1.527+i*6.45
		box(0,44.311,z,35.917,2.117,3.695,NAVY,FE)
		box(0,43.716,z,32.287,1.737,2.391,BRONZE,BR)
		for side:float in [-1.,1.]:
			box(10.919*side,42.737,z,7.414,.778,1.386,LAMP,HOT)
			box(14.618*side,42.694,z,1.716,1.238,2.525,BRONZE,BR)
	box(0,42.81,11.893,18.769,2.126,2.461,SAFFRON,BR)
	for i in 6:box(-7.614+3.039*i,42.825,13.247,1.046,1.861,.477,NIGHT,0,Vector3(0,0,-32.))
	joint(S.HOIST,Vector3(0,42.181,12.719))
	mask(0,41.784,12.79,4.694,2.728,3.831,.727,SAFFRON,BR)
	for s:float in [-1.,1.]:
		box(.749*s,39.393,13.187,.479,3.468,.529,LEAD,FE)
		link(Vector3(.348*s,37.973,13.178),Vector3(2.036*s,36.672,13.178),.637,.631,SAFFRON,BR)
		link(Vector3(2.036*s,36.672,13.178),Vector3(1.127*s,35.178,13.179),.619,.746,HONEY,BR)
	# The jaw itself is the hangar runway. White warning marks and moving
	# paired centreline lights let the eye follow the small escaping tugs.
	joint(S.RAMP,JAW)
	slab(0,16.713,11.634,42.167,7.387,43.017,10.134,ARMOR,FE)
	slab(0,13.536,10.263,35.618,3.954,38.127,9.419,NAVY,FE)
	slab(0,11.796,8.374,26.49,2.331,32.179,7.225,SHELL_BLUE,FE)
	slab(0,20.798,11.118,42.412,2.224,43.037,9.944,BURGUNDY,ARM)
	slab(0,21.902,11.184,38.686,1.291,40.738,9.719,ARMOR)
	for k in 11:
		var dist:=.126+2.647*k
		box(0,22.619,dist,27.792,.723,2.37,NAVY if k%2 else ARMOR,FE)
		box(0,23.144,dist,1.399,.442,1.674,TOOTH)
		for s:float in [-1.,1.]:box(7.157*s,23.132,dist,1.023,.74,2.394,SAFFRON,BR)
	for s:float in [-1.,1.]:
		box(s*12.583,23.239,10.318,.861,.756,24.613,SAFFRON,BR)
		for level in 2:
			box(s*13.773,24.381+1.687*level,9.091,.68,.683,20.084,SAFFRON,BR)
		for k in 5:
			box(s*13.785,24.589,-.672+4.933*k,.727,3.871,.716,SAFFRON,BR)
		for k in 3:
			box(8.423*s,16.924,-5.12+k*6.11,1.797,10.964,3.784,PLATE,FE)
	for k in 9:
		var dist:=2.399+3.199*k
		joint(S.GUIDES,Vector3(0,23.174,dist))
		for s:float in [-1.,1.]:
			box(s*3.027,23.137,dist,1.138,.582,2.277,SAFFRON,HOT)
	for s:float in [-1.,1.]:
		var p:=Vector3(s*6.268,29.631,10.537+s*3.43)
		joint(S.SHUTTLE,p)
		tip(p)
		push(p)
		mask(0,0,0,6.611,6.17,9.248,1.488,ARMOR,FE)
		mask(0,.36,2.997,7.038,6.291,5.227,1.334,SUNSET,ARM)
		mask(0,.26,5.733,6.277,4.586,1.717,1.513,NIGHT)
		mask(0,-.812,6.379,4.997,2.009,.739,.54,FLARE,LIT)
		for v:float in [-1.,1.]:
			box(v*2.761,1.593,5.724,1.579,1.229,1.841,LAMP,HOT,Vector3(0,0,v*26.))
			box(v*3.941,-.355,-2.871,2.82,1.043,4.479,ENAMEL,ARM,Vector3(0,v*25.,0))
			for k in 2:
				box(v*(1.273+k*.816),.211,6.589,.689,1.217,.928,TOOTH,FE)
			box(v*1.921,-.166,-5.463,2.796,3.037,2.637,BRONZE,BR)
			box(v*1.921,-.166,-6.934,1.694,1.687,1.14,SEA,HOT)
		box(0,3.343,-1.237,1.366,2.018,3.967,ENAMEL,ARM)
		pop()

func _hull()->void:
	joint(S.KEEL,BODY)
	# Descending armour belts enclose the engine room and narrow to the swivel.
	mask(0,32.077,-11.067,49.943,42.996,14.583,10.046,NIGHT,FE)
	for i in 5:
		var width:float=[54.028,51.118,47.251,42.714,35.827][i]
		var h:float=[44.123,42.074,39.876,34.923,30.135][i]
		var z:=-8.846-5.463*i
		var coat:Color=[ARMOR,NAVY,SHELL_BLUE,ARMOR,NAVY][i]
		mask(0,33.071,z,width-1.493,h,6.782,h*.251,NAVY,FE)
		mask(0,33.071,z+.171,width,h-2.187,4.915,h*.227,coat,FE)
		mask(0,33.071,z+2.47,width+.643,h+.183,.899,h*.253,LEAD if i in [0,3] else SLATE,FE)
		for s:float in [-1.,1.]:
			push(Vector3(s*.483*width,33.221,z),Vector3(0.,s*90.,0.))
			box(0,-1.,1.016,4.793,h*.438,1.742,coat,ARM)
			for v:float in [-1.,1.]:
				_armor_screw(.314,7.707*v,1.97,.688,KNIFE)
			if i in [2,3,4]:
				for k in 3:
					box(0,2.392-k*2.693,2.018,3.819,1.776,.572,NIGHT,FE)
					box(0,2.379-k*2.694,2.29,2.474,1.012,.579,FLARE if i%2 else LAMP,LIT)
			pop()
			for f:float in [-1.,1.]:
				push(Vector3(s*(width*.5-5.314),33.162+f*(h*.51-5.879),z+.1),Vector3(0,0,-s*f*45.))
				box(0,0,0,15.861,2.444,5.349,coat,FE)
				box(0,1.242*f,.166,12.282,.991,4.487,SLATE if i%3 else ARMOR,FE)
				for b:float in [-1.,1.]:box(5.854*b,1.67*f,.433,.943,.81,1.182,KNIFE,FE)
				pop()
		# A spine of amber translucent radiator plates with sloping backs.
		if i%2==0:
			var q:=i*.5
			_ridge(Vector3(0,32.678+h*.49,z-1.327),1.169-q*.211)
	for s:float in [-1.,1.]:
		# Curved gunwales over the gill vents.
		for j in 4:
			var r:=deg_to_rad(28.4+12.97*j)
			push(Vector3(23.816*s*sin(r),33.47+21.937*cos(r),1.967),Vector3(0.,-s*4.7,s*-rad_to_deg(r)))
			box(0,.76,0,6.291,3.357,11.657,ARMOR,FE)
			box(0,2.281,0,5.772,.883,10.856,SLATE,ARM)
			box(0,2.954,3.781,1.857,1.038,1.848,BRONZE,BR)
			pop()
		box(s*19.496,30.014,-2.215,9.072,12.327,16.817,NIGHT,FE)
		# Side intake tubes run back to the twin screw drives.
		for i in 3:
			var x:=s*(20.273-i*2.38)
			mask(x,27.771-i*.58,-20.677-i*5.473,7.523,7.464,9.421,1.849,NAVY,FE)
			mask(x,27.788-i*.58,-23.741-i*5.477,8.014,7.817,2.185,1.968,BRONZE,BR)
	joint(S.UPPER,GATE)
	# Forehead layers overhang the runway, leaving a deep shadow within.
	slab(0,47.621,9.361,45.737,6.317,33.917,8.384,ARMOR,FE)
	slab(0,51.838,8.279,39.84,4.589,29.377,6.661,NAVY,ARM)
	slab(0,54.674,6.664,30.269,3.328,25.899,5.976,ARMOR,FE)
	slab(0,56.641,4.462,22.431,2.76,20.113,5.472,SHELL_BLUE,FE)
	for u in 5:
		box(0,58.141,-3.124+2.381*u,14.838,1.414,1.657,ARMOR if u%2 else NAVY,FE)
		box(0,58.871,-2.761+2.375*u,9.891,.492,.688,LEAD,FE)
	for s:float in [-1.,1.]:
		box(s*9.213,57.884,1.261,1.613,1.217,11.373,LEAD,FE)
		for v:float in [-1.,1.]:
			box(s*9.143,58.759,1.245+v*4.195,1.346,1.317,1.366,BRONZE,BR)

func _ridge(pos:Vector3,scale:float)->void:
	joint(S.VANE,pos)
	push(pos,Vector3(-24.,0.,0.))
	for i in 5:
		var len_z:=(10.851-i*1.824)*scale
		var len_x:=(6.147-i*.841)*scale
		var y:=i*2.472*scale
		box(0,y,-.483*i*scale,len_x,2.817*scale,len_z,BURGUNDY,ARM)
		box(0,y,-.419*i*scale,len_x+.284,2.046*scale,len_z*.723,FLARE if i>1 else LAMP,LIT)
		box(0,y,-.483*i*scale+len_z*.461,len_x+1.032,2.989*scale,1.543*scale,LACQUER,ARM)
	box(0,10.948*scale,-2.467*scale,2.916*scale,1.997*scale,3.738*scale,SUNSET,ARM)
	pop()

func _instrument(s:float)->void:
	joint(S.KEEL,BODY)
	# One hinge and a fire-proof bearing on each side of the mouth.
	push(Vector3(21.97*s,31.287,9.169),Vector3(0,90.*s,0))
	mask(0,0,0,17.046,16.977,6.146,4.612,ARMOR,FE)
	ring(0,0,2.681,6.914,2.036,2.714,NIGHT,FE,12)
	ring(0,0,4.419,5.634,1.687,2.461,SLATE,FE,12)
	mask(0,0,5.194,9.343,9.016,3.767,2.29,LEAD,FE)
	mask(0,0,6.89,7.054,7.432,2.83,1.838,NAVY,FE)
	ring(0,0,8.043,2.821,1.331,1.438,BRONZE,BR,8)
	_armor_screw(0,0,8.138,1.83,HONEY)
	for k in 8:
		var rad:=TAU*k/8.
		_armor_screw(cos(rad)*6.212,sin(rad)*6.212,5.416,.596)
	pop()
	push(Vector3(s*25.947,36.473,-4.963),Vector3(0,90.*s,0))
	mask(0,0,0,15.417,18.632,5.992,3.829,BURGUNDY,ARM)
	mask(0,.781,1.814,14.871,16.421,5.811,3.758,LACQUER,ARM)
	mask(0,1.357,2.561,13.692,14.42,6.667,3.719,ENAMEL,ARM)
	mask(0,.78,5.976,10.814,12.076,1.313,1.694,NIGHT)
	mask(0,.752,6.686,9.45,10.818,.733,1.846,FLARE,LIT)
	for k in 3:
		box((k-1)*3.042,.658,7.213,1.638,8.167,.884,LAMP,HOT)
		joint(S.GILL,Vector3(k*3.093-4.573,1.244,7.465))
		box((k-1)*3.091-1.247,.983,7.538,1.095,10.645,2.195,ARMOR,FE)
	joint(S.KEEL)
	for j:float in [-1.,1.]:
		_armor_screw(j*4.664,6.814,5.62,.778,BRONZE)
		_armor_screw(j*4.664,-5.774,5.461,.778,BRONZE)
	box(0,9.029,2.327,10.157,1.749,7.341,SUNSET,ARM)
	for k in 3:box((k-1)*2.812,10.003,2.481,1.376,.953,3.884,ENAMEL,ARM)
	pop()
	# Retracting iris, octagonal amber Fresnel lens, asymmetric angry visor.
	joint(S.UPPER,GATE)
	push(Vector3(18.148*s,49.579,17.731),Vector3(-11.469,46.537*s,12.874*s))
	mask(0,0,-1.566,18.387,14.691,10.776,3.628,ARMOR,FE)
	mask(0,0,2.08,16.384,13.919,7.49,3.741,NIGHT,FE)
	ring(0,0,5.581,6.832,2.174,2.116,SLATE,FE,10)
	ring(0,0,6.18,5.198,1.114,1.731,BRONZE,BR,10)
	mask(0,0,6.839,10.292,9.976,1.381,2.618,ENAMEL,GEM)
	mask(0,0,7.461,8.713,8.429,1.159,2.142,FLARE,LIT)
	joint(S.EYE,Vector3(0,0,7.816))
	mask(s*-.77,-.078,8.094,5.461,7.231,1.104,1.63,SAFFRON,HOT)
	box(s*-.354,.041,8.866,2.39,6.973,.762,NIGHT)
	box(s*-.379,.086,9.39,.963,5.897,.496,FLARE,Finish.EYE)
	box(-1.478,1.697,9.39,1.798,1.693,.846,PAPER,LIT)
	# Reacquire the world-space cranial pivot after leaving the lens.
	pop()
	joint(S.UPPER,GATE)
	push(Vector3(18.148*s,49.579,17.731),Vector3(-11.469,46.537*s,12.874*s))
	mask(0,5.531,6.074,18.943,4.112,8.174,1.184,NIGHT,FE)
	mask(0,6.872,6.224,18.642,3.636,8.432,1.117,ARMOR,FE)
	mask(0,8.419,5.715,15.715,1.571,7.818,.585,SLATE,FE)
	box(-7.077*s,5.616,9.73,1.747,1.758,1.643,HONEY,BR)
	box(6.048*s,6.815,10.141,1.546,1.616,1.327,LEAD,FE)
	pop()

func _hydroplane(s:float)->void:
	var pivot:=Vector3(s*22.715,24.927,-3.349)
	joint(S.FINS,pivot)
	push(pivot,Vector3(-12.6,s*19.8,-s*23.45))
	for i in 7:
		var x:=s*(1.747+i*3.551)
		var z:=-.883*i
		var width:=17.931-i*1.826
		var thick:=4.94-.354*i
		box(x,0,z,3.968,thick,width,NAVY,FE)
		box(x,thick*.466,z,3.829,1.412,width-1.598,LACQUER if i%2 else ENAMEL,ARM)
		box(x,thick*.912,z-.263,3.616,.971,width*.641,ARMOR,FE)
		box(x,thick*.917,z+width*.109,1.212,1.089,width*.392,LAMP if i%3==0 else FLARE,LIT)
		box(x,.419,z+width*.491,3.914,thick-.411,2.166,SLATE,FE)
		box(x,.272,z-width*.451,3.76,thick-.717,1.574,BRONZE,BR)
		if i%2==0:box(x,thick*.556,z+width*.461,1.224,1.114,1.234,KNIFE,FE)
	# Colour-coded wingtip lights open with the hydroplanes before launch.
	push(Vector3(s*23.14,0,-5.93),Vector3(-14,0,s*8))
	mask(0,0,0,5.38,5.71,10.67,1.36,NIGHT,FE)
	mask(0,0,2.97,5.59,5.93,1.74,1.16,BRONZE,BR)
	mask(0,0,5.04,4.71,4.77,2.68,.89,SEA if s>0 else FLARE,LIT)
	box(0,.27,6.34,2.88,1.88,1.17,PAPER,Finish.EYE)
	box(0,3.77,-1.41,1.74,5.14,5.31,SUNSET,ARM,Vector3(-31,0,0))
	pop()
	pop()

func _faceplates()->void:
	# Rim plates overlap in azimuth but have solid end caps, so the
	# silhouette still reads as chipped enamel when seen from behind.
	for lower in [false,true]:
		var side:float=1. if lower else -1.
		var joint_id:=S.RAMP if lower else S.UPPER
		var hinge:=JAW if lower else GATE
		joint(joint_id,hinge)
		for i in 17:
			var a:=deg_to_rad((i-8)*11.25)
			var ar:=absf(sin(a))
			var y:float=(19.872+3.126*pow(ar,4.)) if lower else (46.773-5.472*ar*ar)
			var v:=Vector3(sin(a)*21.496,y,13.042+cos(a)*19.064)
			push(v,Vector3(0.,rad_to_deg(a),0.))
			var paint:=LACQUER if (i%3==1 or i==8) else ENAMEL
			box(0,-side*1.278,-2.144,4.923,7.736,6.841,BURGUNDY,FE)
			mask(0,-side*1.937,.787,4.75,5.913,3.861,.877,paint,ARM)
			box(0,-side*4.041,1.486,4.112,1.166,3.726,RUST if lower else SUNSET,ARM)
			box(0,side*.263,2.681,4.637,1.056,1.252,BRONZE,BR)
			mask(0,side*1.847,1.71,4.598,2.076,4.388,.517,SILVER,FE)
			box(0,side*2.842,1.597,4.461,.713,3.571,KNIFE,FE)
			if i%2==0:_armor_screw(0,-side*1.77,2.863,.74)
			if i>0 and i<16:
				var fang:=7.161 if i in [3,5,11,13] else 5.732 if i%2==0 else 3.966
				if lower:fang*=.741
				push(Vector3(0,side*2.524,1.417),Vector3(-16.*side,-.417*rad_to_deg(a),sin(i*1.719)*7.321))
				var ridge:=Vector3(.0,side*fang*.46,1.01)
				var point:=Vector3(.0,side*fang*1.14,.21)
				plume([Vector3.ZERO,ridge,point],[Vector2(3.29,3.61),Vector2(2.24,2.81),Vector2(.21,.18)],[DENTIN,TOOTH],FE)
				plume([Vector3(-.21,0,1.68),ridge+Vector3(-.21,0,1.37),point],[Vector2(1.46,.61),Vector2(.92,.43),Vector2(.19,.16)],[FLINT],FE)
				pop()
			pop()
		# The corners attach to the cheek armour through two flexing rails.
		for s:float in [-1.,1.]:
			var yy:=23.973 if lower else 41.264
			for j in 3:
				var y:=yy+side*1.312*j
				var z:=11.764-3.814*j
				mask(22.148*s,y,z,5.472,7.314-j*.324,5.113,1.114,ENAMEL if j%2==0 else BURGUNDY,ARM)
				box(24.554*s,y,z,1.68,2.719,3.311,BRONZE,BR)
	# Raised steel lips under the launch ramp.
	joint(S.RAMP,JAW)
	for j in 5:
		slab(0,12.189+j*.63,19.676+j*2.14,26.231-j*2.16,4.173,5.644,2.121,NAVY,FE)
	for i in 9:
		push(Vector3(0,14.971,13.327),Vector3(0.,(i-4)*14.,0.))
		box(0,0,17.778,3.774,4.728,4.061,SLATE if i%2 else ARMOR,FE)
		box(0,-1.719,18.963,1.321,1.016,1.987,NIGHT)
		pop()
	joint(S.UPPER,GATE)
	for j in 6:
		var width:=30.718-2.691*j
		slab(0,49.472+j*.827,30.961-j*1.851,width,3.47,5.683,1.817,LACQUER if j%2==1 else ENAMEL,ARM)
	for s:float in [-1.,1.]:
		mask(5.413*s,53.663,27.883,5.779,1.782,5.723,.609,BURGUNDY)
		box(5.413*s,54.676,28.057,3.421,.773,3.917,NIGHT)
		box(5.413*s,55.137,27.497,2.524,.528,1.227,FLARE,LIT)

func _antenna()->void:
	joint(S.UPPER,GATE)
	slab(0,57.467,9.,12.428,3.886,12.217,3.074,NIGHT,FE)
	slab(0,59.861,9.,10.928,2.416,10.765,2.701,SLATE,FE)
	slab(0,61.178,9.,9.326,1.854,9.187,2.411,BRONZE,BR)
	joint(S.BAIT,CAST)
	var curve:Array[Vector3]=[
		Vector3(0,57.8,9.),Vector3(0,65.9,9.73),Vector3(0,71.391,14.674),
		Vector3(0,74.934,20.932),Vector3(0,76.215,28.41),Vector3(0,76.326,35.919),
		Vector3(0,74.579,42.628),Vector3(0,70.614,48.021),Vector3(0,64.727,50.734),
		Vector3(0,60.275,51.318)]
	for j in range(1,curve.size()):
		var a:=curve[j-1]
		var b:=curve[j]
		var width:=6.018-j*.343
		var dist:=a.distance_to(b)
		along(a,b)
		mask(0,0,0,width,width,dist+1.801,width*.213,NIGHT,FE)
		mask(0,.361,-.074,width+.344,width,dist*.827,width*.19,ARMOR,FE)
		mask(0,.591,-dist*.261,width+.57,width+.336,1.217,width*.198,GOLD if j%2 else SLATE,BR)
		box(0,-width*.47,.093,width*.56,width*.274,dist*.64,LAMP if j%3 else FLARE,LIT)
		for s:float in [-1.,1.]:
			box(width*.486*s,.31,.041,width*.338,width*.511,dist*.593,SLATE,FE)
		pop()
		if j in [2,4,6,8]:
			push(b,Vector3(0,90.,0.))
			mask(0,0,0,6.827,6.763,5.017,1.483,NAVY,FE)
			for s:float in [-1.,1.]:
				ring(0,0,s*2.664,2.927,.83,1.017,BRONZE,BR,10)
				mask(0,0,s*3.317,3.019,3.201,1.384,.766,LEAD,FE)
				box(0,0,s*4.04,1.619,1.514,.495,ARMOR,FE)
			pop()
	joint(S.BEACON,BULB)
	push(BULB)
	slab(0,7.67,0,6.288,3.889,6.313,1.732,NIGHT,FE)
	slab(0,6.561,0,8.172,1.893,8.169,1.996,BRONZE,BR)
	slab(0,5.377,0,10.637,1.788,10.787,2.414,ARMOR,FE)
	slab(0,4.337,0,11.464,1.168,11.831,2.885,NAVY,FE)
	for k in 6:
		var span:float=[11.213,13.278,13.581,12.387,9.614,6.057][k]
		var color:Color=[FLARE,SAFFRON,LAMP,SAFFRON,LAMP,STAR_LIGHT][k]
		slab(0,3.187-1.912*k,0,span,2.076,span,span*.267,color,HOT if k>0 else LIT)
	for i in 8:
		push(Vector3.ZERO,Vector3(0.,45.*i,0.))
		plume([Vector3(0,4.17,5.47),Vector3(0,1.43,7.37),Vector3(0,-2.41,7.04),Vector3(0,-5.31,5.35),Vector3(0,-7.32,2.31)],[Vector2(1.49,1.33),Vector2(.91,1.09),Vector2(.74,.97),Vector2(.71,.87),Vector2(.92,.89)],[BRONZE,GOLD,BRONZE,GOLD],BR)
		box(0,-2.13,7.81,1.35,1.37,.74,NAVY,FE,Vector3(0,0,45))
		box(0,-2.13,8.24,.81,.81,.53,LAMP,HOT,Vector3(0,0,45))
		box(0,3.911,6.153,2.083,1.623,1.613,SLATE,FE)
		box(0,-2.191,6.441,5.506,.741,1.016,GOLD,BR)
		pop()
	slab(0,-7.081,0,4.841,1.178,4.791,1.19,GOLD,BR)
	slab(0,-7.879,0,2.681,1.596,2.548,.719,STAR_LIGHT,HOT)
	pop()

const STAR_LIGHT:=Color("ffffd5")

func _motors()->void:
	joint(S.RUDDER,TAIL)
	mask(0,33.714,-32.689,25.27,24.168,11.775,5.714,NAVY,FE)
	mask(0,33.714,-36.427,22.369,21.046,10.366,5.124,ARMOR,FE)
	ring(0,33.714,-39.36,10.916,2.422,4.418,BRONZE,BR,14)
	mask(0,33.714,-43.772,15.976,14.635,8.924,3.341,NIGHT,FE)
	for s:float in [-1.,1.]:
		var j:=Vector3(0,33.604+10.68*s,-47.626)
		var tube:=Vector3(0,33.619+6.349*s,-36.662)
		along(tube,j)
		mask(0,0,0,11.122,10.913,16.814,2.319,ARMOR,FE)
		mask(0,0,-1.027,11.942,11.813,2.954,2.417,GOLD,BR)
		mask(0,0,2.596,12.176,12.092,1.573,3.136,BRONZE,BR)
		pop()
		push(j)
		for band in 3:
			var z:float=4.031-4.059*band
			var metal:Color=[SLATE,BURGUNDY,ENAMEL][band]
			ring(0,0,z,9.378,2.675,4.027,metal,ARM,16)
		ring(0,0,-6.204,9.687,2.14,1.458,SLATE,FE,16)
		ring(0,0,-5.906,8.289,1.021,1.697,NIGHT,FE,16)
		ring(0,0,-4.604,7.727,.893,2.361,FLARE,LIT,16)
		ring(0,0,-2.97,6.62,2.486,1.667,SAFFRON,HOT,12)
		mask(0,0,-2.336,15.047,15.007,1.227,3.517,NAVY,FE)
		for i in 8:
			push(Vector3.ZERO,Vector3(0.,0.,i*45.))
			box(0,10.092,.847,3.13,2.321,11.793,ARMOR if i%2 else LACQUER,ARM)
			box(0,10.61,-3.991,1.828,2.351,1.939,BRONZE,BR)
			pop()
		pop()
		joint(S.FAN,j)
		push(j)
		for k in 6:
			push(Vector3.ZERO,Vector3(0.,0.,k*60.))
			box(.434,4.413,-5.171,2.938,6.151,1.311,LEAD,FE,Vector3(0,29.,-8.4))
			box(-.139,5.819,-5.182,2.078,3.342,1.767,SHELL_BLUE,FE,Vector3(0,29.,-8.4))
			pop()
		mask(0,0,-5.277,7.236,7.087,3.773,1.885,ARMOR,FE)
		mask(0,.06,-7.239,4.034,4.054,1.427,1.061,BRONZE,BR)
		mask(0,.06,-8.143,2.572,2.633,1.328,.68,SEA,HOT)
		pop()
		joint(S.RUDDER,TAIL)
