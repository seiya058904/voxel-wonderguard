extends "res://units/foe_rig.gd"
## The woodland court. Each assembled toy is one skinned, breakable surface.
enum W {
	PIKE=96, SPROUT, WING, PLUME, TREAD, SCALE, CAP, HYPHA,
	SILK, SEED, WAND, ELDER, LICHEN, KING, CROOK, FIST,
	MARCH, MANTLE, BRIM, CROWN, BEARD, GLARE, SUN, SPORE
}
const FUR := Finish.PLUSH
const GEM := Finish.CRYSTAL
const GLAZE := Finish.TOFFEE
const MILK := Color("fff1d0")
const DAWN := Color("ffde91")
const HUSK := Color("eba242")
const TAWNY := Color("cf6923")
const BARK := Color("773325")
const ROOT := Color("42202a")
const RIND := Color("58272b")
const SAP := Color("ffcb3a")
const SPRUCE := Color("236443")
const MOSS := Color("588716")
const GREEN := Color("8fc623")
const LIME := Color("daed44")
const LAGOON := Color("066b86")
const SEA := Color("129eb4")
const JADE := Color("26d8bd")
const MIST := Color("bafff8")
const CORN := Color("f3c54a")
const IRIS := Color("6a55b7")
const FIG := Color("522167")
const PLUM := Color("822c8d")
const MULBERRY := Color("c14586")
const CRIMSON := Color("9b112f")
const APPLE := Color("e62335")
const BERRY := Color("fa4845")
const SNOW := Color("fffff2")

const ELBOW := Vector3(-16.72,26.631,1.362)
const KNUCKLE := Vector3(16.731,25.948,2.641)
const DIADEM := Vector3(-1.229,60.542,-2.934)
const STAFF_ORB := Vector3(-39.814,53.171,15.788)
const CROWN_JEWEL := Vector3(-1.831,67.302,7.364)
const PUNCH := Vector3(34.912,20.669,26.419)

# CPU effect ports use the same pendulum and wind-up as the skinned arm.
static func anchor(port: int, point: Vector3, t: float, stride: float, action: float) -> Vector3:
	var pivot := ELBOW
	var rot := Basis.IDENTITY
	match port:
		0:
			rot = Basis(Vector3.RIGHT,0.103*cos(stride+0.349)-0.364*action)
			rot *= Basis(Vector3.BACK,0.057*sin(stride*0.71)+0.089*action)
		1:
			pivot = DIADEM
			rot = Basis(Vector3.BACK,0.059*sin(t*3.27)+0.071*action)
		_:
			pivot = KNUCKLE
			rot = Basis(Vector3.RIGHT,-0.217*cos(stride+0.41)-0.684*action)
			rot *= Basis(Vector3.UP,0.113*sin(stride)-0.228*action)
	return pivot*STEP + rot*(point-pivot*STEP)

func make(kind: String) -> void:
	match kind:
		"mite": _acorn()
		"dash": _sunbird()
		"shell": _pinecone()
		"wisp": _lantern_cap()
		"bloom": _clock_seed()
		"ward": _hawthorn()
		"boss": _king()

# A leaf runs along local +Z. One inset vein, with its sides folded along it.
func _leaf(p: Vector3, angles: Vector3, length: float, width: float, dark: Color, light: Color) -> void:
	push(p,angles)
	var center:=Vector3(0,width*.21,length*.44)
	var tip_at:=Vector3(0,-.11*width,length)
	for s in [-1.,1.]:
		var bend:=Vector3(s*.53*width,-.04*width,length*.39)
		panel(Vector3.ZERO,bend,tip_at,center,width*.17,dark if s>0 else light)
	wedge(Vector3(0,.11,0),center,Vector2(.27,.34),Vector2(.41,.39),light)
	wedge(center,tip_at,Vector2(.41,.39),Vector2(.14,.14),light.lightened(.14))
	pop()

func _flower(at: Vector3, angles: Vector3, radius: float, petals := SNOW) -> void:
	push(at,angles)
	for i in 5:
		var a := i*TAU/5.0
		box(sin(a)*radius*0.59,cos(a)*radius*0.59,0,radius*0.638,radius*0.94,
			radius*0.42,petals,0,Vector3(0,0,-72*i))
	box(0,0,radius*0.237,radius*0.781,radius*0.764,radius*0.427,CORN,GLAZE,Vector3(0,0,18))
	pop()

func _acorn() -> void:
	# Little wooden feet beneath a golden nut and a scalloped cupule.
	for s in [-1.0,1.0]:
		joint(J.LEFT if s<0 else J.RIGHT,Vector3(2.48*s,3.4,0))
		link(Vector3(1.94*s,5.53,0),Vector3(2.61*s,1.26,0.11),1.68,1.77,RIND)
		slab(2.5*s,0.669,0.57,3.19,1.329,4.69,0.63,ROOT)
		box(s*2.543,1.299,1.246,2.914,1.072,2.94,BARK)
		box(s*2.482,2.051,0,2.529,0.77,2.223,CEDAR)
	joint(J.BODY)
	slab(0,4.702,-0.292,6.287,2.158,5.67,1.526,TAWNY)
	slab(0,6.581,-0.201,8.53,2.694,7.29,1.811,HUSK)
	slab(0,9.843,-0.183,10.711,5.814,8.91,2.361,DAWN)
	for i in range(2,13):
		push(Vector3(0,0,-0.354),Vector3(0,i*360.0/14.0,0))
		var h := 6.374+sin(i*3.72)*0.594
		box(0,9.024,4.591,2.461,h,1.741,HUSK if i%3 else OAK,0,Vector3(6,0,0))
		box(0,5.841,3.928,2.135,3.063,1.738,TAWNY if i%2 else CEDAR,0,Vector3(26,0,0))
		box(0.279,8.148,5.448,0.648,3.175,0.279,TAWNY,0,Vector3(6,0,0))
		pop()
	# Turn the face upwards for the steep battle view.
	push(Vector3(0,9.232,4.493),Vector3(-19,0,0))
	mask(0,0,0,7.903,6.413,1.459,1.093,DAWN)
	for s in [-1.0,1.0]:
		joint(J.EYE,Vector3(1.937*s,0.581,0.763))
		box(s*1.832,0.58,0.845,1.392,2.141,0.624,ROOT)
		box(s*1.923,0.611,1.173,0.779,1.144,0.219,INK)
		box(s*1.647,0.857,1.348,0.517,0.585,0.281,SNOW,GEM)
		joint(J.BODY)
		box(s*1.817,1.638,1.086,2.827,0.627,0.691,ROOT,0,Vector3(0,0,s*21))
		box(s*2.872,-0.849,0.758,1.164,0.514,0.318,TAWNY)
	box(0,-1.356,0.918,2.154,0.543,0.471,RIND)
	box(0.558,-1.517,1.193,0.647,0.573,0.336,MILK)
	pop()
	joint(W.SPROUT,Vector3(0,12.38,0))
	slab(0,12.763,-0.47,12.347,2.037,11.638,2.784,RIND)
	slab(0,14.351,-0.738,10.871,2.141,10.317,2.507,BARK)
	slab(0,15.812,-0.716,7.311,1.667,7.218,1.864,CEDAR)
	for i in 12:
		push(Vector3(0,maxf(0.0,cos(i*PI/6))*0.601,-0.407),Vector3(0,i*30,0))
		box(0,12.661,5.864,3.153,1.851,1.783,BARK if i%3 else WOOD,0,Vector3(-11,0,0))
		box(0.47,13.158,6.499,1.613,0.414,0.814,CEDAR)
		box(1.198,14.458,4.942,2.912,2.045,2.071,WOOD if i%2 else CEDAR,0,Vector3(-28,15,0))
		box(-0.263,15.679,3.161,2.105,1.442,1.821,CEDAR if i%3 else OAK,0,Vector3(-44,0,0))
		pop()
	link(Vector3(0,15.776,-0.813),Vector3(-0.917,18.432,-1.416),1.392,1.188,BARK)
	_leaf(Vector3(-0.694,17.671,-1.356),Vector3(-39,94,47),6.472,4.086,MOSS,GREEN)
	_leaf(Vector3(-0.509,17.328,-1.527),Vector3(-17,-113,-47),5.327,3.873,SPRUCE,GREEN)
	joint(W.PIKE,Vector3(0,6.311,4.496))
	for s in [-1.0,1.0]:
		var hand := Vector3(s*4.598,6.067+s*1.449,5.833)
		link(Vector3(s*4.491,8.391,0.833),hand,1.774,1.916,BARK)
		_leaf(Vector3(4.972*s,7.337,2.58),Vector3(31,s*69,0),3.081,2.433,MOSS,GREEN)
		box(hand.x,hand.y,hand.z,2.181,2.634,2.191,WOOD,0,Vector3(0,0,17))
		for f in [-1,1]:
			box(hand.x+f*0.513,hand.y,hand.z+1.079,0.943,1.496,0.781,CEDAR,0,Vector3(0,0,17))
	push(Vector3(0,6.063,5.813),Vector3(0,0,17.479))
	box(-0.616,0,0,16.853,0.841,0.841,RIND)
	box(-8.643,0,0,0.89,1.277,1.232,GOLD,BR)
	box(7.032,0,0,1.753,1.279,1.297,MOSS)
	box(7.918,0,0,0.749,1.794,1.49,HONEY,BR)
	for i in 5:
		box(8.864+i*1.047,0,0,1.081,3.953-i*0.857,1.58-i*0.261,IVORY if i%2 else PEARL)
	box(10.312,0,0.696,4.218,0.418,0.287,HONEY,BR)
	pop()

func _sunbird() -> void:
	joint(J.BODY)
	slab(0,14.223,0,8.065,6.576,9.078,1.697,SEA)
	slab(0,13.172,-3.933,6.429,5.381,5.552,1.463,LAGOON)
	slab(0,12.648,-6.059,4.548,3.836,3.269,0.914,BLUE)
	slab(0,11.783,-0.769,6.787,3.731,7.952,1.673,DAWN)
	for j in 3:
		slab(0,13.976-j*0.416,-1.976-j*1.984,8.271-j*1.469,6.579-j*1.057,1.034,
			0.367,GOLD if j%2==0 else TAR,GLAZE)
	slab(0,16.679,3.464,8.784,6.211,7.877,1.97,JADE)
	slab(0,19.743,3.352,7.22,1.691,6.571,1.67,SEA)
	slab(0,20.776,3.391,4.795,0.911,4.61,0.922,LAGOON)
	mask(0,14.147,6.276,5.731,3.689,2.138,1.194,APPLE,GLAZE)
	mask(0,13.154,6.724,3.197,2.191,1.708,0.872,BERRY,GLAZE)
	box(0,16.785,8.774,1.587,1.981,4.289,AMBER)
	box(0,16.547,11.607,0.979,1.218,2.687,COAL_FIRE)
	box(0,16.274,13.135,0.711,0.733,1.411,TAR)
	for s in [-1.0,1.0]:
		push(Vector3(s*2.968,17.522,5.918),Vector3(-16,s*27,s*6))
		mask(0,0,0,3.896,4.326,1.241,1.146,MIST)
		joint(J.EYE,Vector3.ZERO)
		mask(0,0,0.675,3.198,3.855,1.171,0.934,COAL)
		box(-0.548,0.696,1.38,1.014,0.937,0.341,SNOW)
		box(0.648,-0.72,1.319,0.553,0.511,0.267,CYAN,LIT)
		pop()
		joint(J.BODY)
		box(3.857*s,15.348,3.678,1.596,1.453,5.721,MIST,0,Vector3(-12,s*7,0))
		link(Vector3(1.5*s,20.23,4.814),Vector3(3.227*s,22.676,5.165),0.58,0.582,TAR)
		box(s*3.311,22.949,5.127,1.198,1.262,1.335,CORN,GLAZE)
		link(Vector3(1.99*s,10.94,-1.31),Vector3(2.579*s,9.524,-3.191),0.823,0.826,ROOT)
		for j in [-1,1]:
			box(2.53*s+j*0.437,9.271,-2.902,0.539,0.814,1.823,GOLD)
		push(Vector3(s*3.417,15.741,-1.328),Vector3(-7,s*12,s*17))
		joint(W.WING,Vector3.ZERO)
		for i in 5:
			var length := 11.49-i*0.819
			var tint := [JADE,MIST,SEA,CYAN,BLUE][i] as Color
			push(Vector3(s*0.426*i,0,1.717-i*0.911),Vector3(0,s*(i*12-4),0))
			plume([Vector3.ZERO,Vector3(s*length*.61,.41,0),Vector3(s*length*1.11,1.41,-.91)],
				[Vector2(1.21,1.74),Vector2(1.14,2.67),Vector2(.34,.21)],[tint,MIST],GEM)
			link(Vector3(0,0,.67),Vector3(s*length*.91,1.31,.61),.49,.41,CYAN,LIT)
			pop()
		_leaf(Vector3.ZERO,Vector3(-7,108*s,0),7.139,3.096,BLUE,SEA)
		pop()
	joint(W.PLUME,Vector3(0,12.457,-5.552))
	for i in range(-2,3):
		push(Vector3(i*1.017,12.579,-5.629),Vector3(12+i*i*4,180-i*11,-i*9))
		var length := 6.656+absf(i)*1.203
		box(0,0,length*0.49,1.393,0.891,length,LAGOON if i%2 else IRIS)
		box(0,0.216,length*0.861,1.751,0.938,2.461,SEA)
		box(0,0.388,length*1.024,1.138,0.983,1.832,MIST,GEM)
		pop()

func _pinecone() -> void:
	joint(J.BODY)
	slab(0,6.382,-0.071,12.93,7.306,14.461,2.854,BARK)
	slab(0,9.976,-1.151,10.674,6.761,12.363,2.441,RIND)
	for i in 5:
		var ring_y := 5.256+2.269*i
		var r := [6.593,7.287,6.743,5.627,3.954][i] as float
		var sides := [12,12,12,10,8][i] as int
		for j in sides:
			var a := (j+0.5*(i%2))*360.0/sides
			if i<=2 and minf(a,360.0-a)<46:
				continue
			push(Vector3(0,ring_y,-1.516),Vector3(0,a,0))
			joint(W.SCALE,Vector3(0,-1,r-1))
			var tint := [TAWNY,CEDAR,WOOD][(i+2*j)%3] as Color
			plume([Vector3(0,-1.31,r-1.47),Vector3(0,.87,r+.41),Vector3(0,2.94,r+1.31)],
				[Vector2(3.14,2.11),Vector2(4.31,2.17),Vector2(1.47,.74)],[tint,OAK])
			wedge(Vector3(0,-.64,r+.41),Vector3(0,2.91,r+1.63),Vector2(.41,.71),Vector2(.61,.24),HUSK)
			pop()
	joint(J.BODY)
	slab(0,15.453,-1.58,6.771,2.057,6.679,1.361,TAWNY)
	_leaf(Vector3(0,16.378,-1.347),Vector3(-27,203,21),5.251,3.823,MOSS,LIME)
	for s in [-1.0,1.0]:
		for v in [-1.0,1.0]:
			var p := Vector3(s*4.464,2.841,v*4.421)
			joint(W.TREAD,p)
			push(p)
			box(0,0.814,0,3.146,4.356,3.264,WOOD)
			slab(0,-1.586,0.279,3.927,2.519,4.432,0.876,RIND)
			for j in [-1,1]:
				box(0.868*j,-2.236,2.476,1.214,1.042,1.76,DAWN,0,Vector3(7,0,0))
			pop()
	joint(J.BODY)
	push(Vector3(0,7.231,5.569),Vector3(-18,0,0))
	slab(0,0,0.667,9.73,6.834,6.241,2.019,HUSK)
	mask(0,-1.093,3.687,7.424,4.287,2.287,1.429,MILK)
	mask(0,-1.128,5.018,4.117,2.165,1.221,0.557,ROOT)
	for s in [-1.0,1.0]:
		joint(J.EYE,Vector3(2.881*s,0.919,3.22))
		box(2.817*s,1.297,3.464,2.479,2.177,1.39,TAR)
		box(2.614*s,1.115,4.182,1.244,1.383,0.443,CORN,HOT)
		joint(J.BODY)
		box(s*2.398,2.146,3.974,4.557,1.047,1.544,RIND,0,Vector3(0,0,s*22))
		box(s*3.216,-1.126,4.517,1.139,2.351,1.422,IVORY,0,Vector3(26,0,s*-18))
		box(s*3.673,-0.152,5.232,0.74,1.336,0.98,SNOW,0,Vector3(17,0,s*-18))
		box(s*4.717,0.829,1.062,2.378,3.682,2.883,RIND,0,Vector3(-14,0,s*-47))
		box(s*5.386,1.126,2.317,1.703,2.006,1.044,TAWNY,0,Vector3(-14,0,s*-47))
	box(0,4.076,1.059,4.183,1.643,4.587,TAWNY,0,Vector3(15,0,0))
	box(0,4.671,2.198,2.997,1.547,2.189,OAK)
	pop()

func _lantern_cap() -> void:
	# The smaller violet colony is feeding on the glowing blue host.
	joint(J.BODY)
	slab(0,12.387,-0.129,10.187,6.913,9.347,2.227,MILK,FUR)
	slab(0,9.611,0.203,8.434,3.164,7.671,2.374,IVORY,FUR)
	slab(0,8.403,0.233,5.118,2.612,5.463,1.371,SEA,GEM)
	slab(0,7.026,0.193,3.439,1.569,3.815,1.059,JADE,LIT)
	push(Vector3(0,12.528,4.183),Vector3(-13,0,0))
	mask(0,0,-0.061,7.689,6.477,2.247,1.22,MILK)
	for s in [-1.0,1.0]:
		joint(J.EYE,Vector3(s*1.99,1.219,1.253))
		mask(s*1.989,1.147,1.247,2.718,2.637,0.77,0.409,RIND)
		box(s*1.871,1.083,1.668,1.652,1.746,0.421,HONEY,HOT)
		box(s*1.594,1.074,1.874,0.519,0.817,0.174,ROOT)
		joint(J.BODY)
		box(s*1.823,2.203,1.722,3.751,0.724,0.75,ROOT,0,Vector3(0,0,24*s))
		box(s*2.889,-0.781,1.208,1.083,0.761,0.398,DAWN)
	mask(0,-1.393,1.108,4.279,2.029,0.987,0.518,ROOT)
	box(0.158,-1.993,1.717,1.632,0.549,0.299,BERRY)
	for i in [-1,1]:
		box(1.092*i,-0.749,1.731,0.671,0.819,0.4,PEARL)
	pop()
	for i in 7:
		push(Vector3.ZERO,Vector3(0,i*360.0/7.0,0))
		joint(W.HYPHA,Vector3(0,10.726,3.512))
		var d := 1.711*sin(i*2.669)
		var rootlet := [Vector3(0,11.036,3.253),Vector3(0.482,8.29,4.718),
			Vector3(0.079,6.359+d*0.418,5.086),Vector3(-0.863,4.721+d,4.313)]
		for k in 3:
			link(rootlet[k],rootlet[k+1],1.419-k*0.281,1.419-k*0.281,[DAWN,MILK,JADE][k],FUR)
			var q: Vector3 = rootlet[k+1]
			box(q.x,q.y,q.z,1.439-k*0.207,1.466-k*0.211,1.411-k*0.211,JADE if k>0 else MILK)
		box(-0.891,4.511+d,4.275,0.713,1.917,0.717,MIST,LIT)
		pop()
	push(Vector3(0,16.343,-0.651),Vector3(-14,0,-8))
	joint(W.CAP,Vector3.ZERO)
	casing(-.61,1.61,8.41,7.71,2.74,LAGOON,0,16)
	casing(1.61,4.31,7.71,5.31,2.67,SEA,0,16)
	casing(4.31,5.91,5.31,2.11,2.71,JADE,0,16)
	slab(0,5.17,0,4.61,1.74,4.71,1.17,MIST,GEM)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		box(0,-0.194,6.317,1.064,1.891,3.329,MIST if i%2 else JADE,0,Vector3(-12,0,0))
		box(0,0.791,7.684,3.113,1.924,1.434,LAGOON if i%3 else SEA,0,Vector3(-18,0,0))
		box(0,2.009,6.918,2.676,1.979,1.492,SEA if i%2 else JADE,0,Vector3(-32,0,0))
		if i%3==0:
			box(0,3.344,6.042,2.187,1.797,1.638,SNOW,0,Vector3(-34,0,0))
			box(0.346,4.058,5.466,1.612,1.961,1.355,SNOW,0,Vector3(-35,0,0))
		pop()
	for k in 2:
		push(Vector3(-3.382-k*1.646,4.841-k*1.294,-1.748+k*2.329),Vector3(8,0,22+k*9))
		box(0,1.282,0,1.298,3.463,1.227,PLUM)
		slab(0,2.954,0,4.474-k*1.04,1.047,4.367-k,0.853,FIG)
		slab(0,3.867,0,3.378-k,1.269,3.175-k,0.672,MULBERRY)
		box(0,4.684,0,1.837-k*0.556,0.671,1.724-k*0.379,PINK,GEM)
		pop()
	pop()
	for j in 7:
		var p := Vector3(sin(j*2.33)*6.746,19.174+sin(j)*1.679,cos(j*2.33)*5.29)
		joint(W.SPORE,p)
		box(p.x,p.y,p.z,1.157,1.144,1.064,JADE if j%2 else CYAN,LIT,Vector3(0,39,37))

func _clock_seed() -> void:
	# Fine windblown seeds fan around the warm seed pod, a clear face peeking
	# through the lowest layer. Three tiny offshoots travel under the fluff.
	joint(J.BODY)
	slab(0,7.183,0,9.552,7.627,8.464,1.938,HUSK)
	slab(0,9.963,0,11.368,5.327,10.347,2.681,CORN)
	slab(0,13.392,-0.371,9.348,2.116,8.897,2.136,DAWN)
	for i in 7:
		var a := i*TAU/7.0
		var p := Vector3(3.575*sin(a),5.741,3.575*cos(a))
		joint(W.LICHEN,p)
		_leaf(p,Vector3(17,rad_to_deg(a),3),5.157,4.231,MOSS,GREEN)
	for side in [-1.0,1.0]:
		joint(J.LEFT if side<0 else J.RIGHT,Vector3(side*2.414,4.173,0))
		box(side*2.416,2.492,-0.077,2.464,3.586,2.589,MOSS)
		slab(side*2.471,1.019,0.684,3.661,2.037,4.513,0.911,SPRUCE)
		box(side*2.542,1.233,2.316,2.776,1.193,1.614,GREEN)
	joint(J.BODY)
	push(Vector3(0,9.847,4.931),Vector3(-21,0,0))
	mask(0,0,0,9.267,6.434,1.491,1.783,DAWN)
	for side in [-1.0,1.0]:
		joint(J.EYE,Vector3(side*2.224,0.584,0.487))
		mask(side*2.229,0.586,0.866,2.295,2.819,0.722,0.636,RIND)
		box(side*2.024,0.977,1.258,0.713,0.812,0.253,SNOW)
		joint(J.BODY)
		box(side*3.269,-0.89,0.747,1.521,0.916,0.499,CEDAR)
	mask(0,-0.998,0.929,1.711,2.046,0.754,0.508,ROOT)
	box(0,-1.519,1.401,0.848,0.746,0.276,BERRY)
	pop()
	joint(W.SILK,Vector3(0,12.917,-0.87))
	slab(0,14.361,-0.87,12.475,4.513,12.32,2.611,IVORY,FUR)
	slab(0,17.432,-0.87,8.773,3.071,8.521,1.893,MILK,FUR)
	for i in 29:
		var u := (i+0.375)/29.0
		var a := i*137.508
		var radius := 10.174+0.791*sin(i*1.782)
		var tilt := lerpf(9,79,u)
		push(Vector3(0,12.917,-0.87),Vector3(-tilt,a,0))
		var r := 4.166-1.116*u
		box(0,0,radius*0.607,0.417,0.438,radius*0.664,CORN)
		box(0,0,radius*0.817,0.886,0.846,radius*0.278,PEARL)
		for k in 4:
			var angle:=TAU*k*.25+i*1.745
			wedge(Vector3(0,0,radius-.84),Vector3(cos(angle)*r*.67,sin(angle)*r*.67,radius+1.31),
				Vector2(.74,.71),Vector2(1.87,1.21),IVORY if i%3==0 else MILK,FUR)
		box(.21,.11,radius+.57,2.31,2.41,1.51,PEARL if i%2 else SNOW,FUR,Vector3(0,0,31))
		pop()
	for j in 3:
		push(Vector3.ZERO,Vector3(0,67+121*j,0))
		joint(W.SEED,Vector3(0,8.447,5.081))
		box(0,8.467,5.848,0.888,0.917,4.247,MOSS)
		slab(0,8.344,8.404,3.823,3.056,3.177,0.729,HUSK)
		box(0,10.023,8.632,2.817,1.663,3.101,MILK)
		for s in [-1,1]:
			box(0.896*s,8.596,9.999,0.567,1.017,0.478,ROOT)
		pop()

func _hawthorn() -> void:
	# Bark cuirass, antler branches, tangled pale lichen and a sun in a crook.
	joint(J.BODY)
	slab(0,9.576,-1.353,12.768,12.922,10.897,2.618,ROOT)
	slab(0,16.747,-0.078,13.04,8.317,11.774,2.821,WOOD)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,i*30,0))
		box(0,8.882,5.937,3.678,10.719,2.061,BARK if i%2 else WOOD,0,Vector3(-13,0,0))
		box(0.238,5.253,6.998,2.051,6.031,1.771,CEDAR if i%3 else RIND,0,Vector3(-26,0,0))
		box(-0.779,11.992,6.384,1.341,5.661,1.433,OAK if i%2 else WOOD)
		if i>1 and i<11:
			_leaf(Vector3(0,17.166,5.184),Vector3(43,0,0),7.237,4.193,SPRUCE,MOSS)
		pop()
	for s in [-1.0,1.0]:
		joint(J.LEFT if s<0 else J.RIGHT,Vector3(s*3.641,4.27,0.87))
		box(s*3.646,3.404,0.103,3.944,5.739,4.197,BARK)
		slab(s*3.576,1.172,1.311,5.183,2.341,7.153,1.239,ROOT)
		for k in [-1,0,1]:
			box(s*3.686+k*1.459,1.491,4.394,1.397,1.317,2.044,WOOD,0,Vector3(16,k*8,0))
		joint(W.ELDER,Vector3(0,16.391,0))
		push(Vector3(s*4.129,19.134,-1.063),Vector3(0,0,-s*19))
		strip([Vector3.ZERO,Vector3(s*1.872,4.324,0),Vector3(2.271*s,7.441,-1.31),
			Vector3(1.392*s,9.221,-1.713)],2.046,2.091,WOOD,0,0.529)
		link(Vector3(1.781*s,4.378,-0.428),Vector3(4.911*s,6.548,0),1.271,1.162,CEDAR)
		_leaf(Vector3(4.023*s,5.787,-0.145),Vector3(-29,90*s,s*48),4.016,3.057,MOSS,GREEN)
		_leaf(Vector3(1.732*s,8.449,-1.266),Vector3(-31,-105*s,-s*51),3.647,2.713,SPRUCE,GREEN)
		pop()
	joint(W.ELDER,Vector3(0,16.391,0))
	slab(0,20.118,-0.117,12.821,5.931,10.937,2.764,BARK)
	slab(0,22.181,-1.134,13.618,4.267,9.213,2.411,MOSS)
	for i in range(-3,4):
		box(i*1.863,23.028+cos(i*1.785)*1.269,-0.517,2.667,4.23,7.063,
			GREEN if i%3 else MOSS,0,Vector3(1,0,-i*9))
	for s in [-1.0,1.0]:
		box(2.963*s,17.797,5.961,4.099,3.201,1.214,ROOT)
		box(2.676*s,17.843,6.549,2.467,1.796,0.99,CORN,HOT)
		box(2.609*s,17.727,7.032,0.637,1.652,0.268,ROOT)
		box(3.348*s,19.117,6.391,6.364,1.614,2.009,IVORY,0,Vector3(-8,0,18*s))
		box(4.254*s,19.967,6.103,4.57,0.979,1.739,MILK,0,Vector3(-8,0,24*s))
		_flower(Vector3(4.847*s,22.736,4.094),Vector3(-34,11*s,0),1.53)
	box(0,16.671,6.684,2.399,3.027,2.311,OAK,0,Vector3(-19,0,0))
	for i in range(-3,4):
		var p := Vector3(i*1.371,15.448,6.884-absf(i)*0.373)
		joint(W.LICHEN,p)
		var length := 10.187-absf(i)*1.929
		plume([p,p+Vector3(i*.47,-length*.61,1.47),p+Vector3(i*.31,-length,3.47)],
			[Vector2(2.31,3.11),Vector2(1.91,2.41),Vector2(.38,.73)],[IVORY if i%2 else KNIFE,MILK],FUR)
	joint(W.WAND,Vector3(-5.11,14.016,0.32))
	link(Vector3(-5.121,14.135,0.143),Vector3(-10.745,12.147,5.178),3.644,3.391,BARK)
	box(-10.776,12.13,5.39,3.886,4.672,3.83,WOOD)
	for i in 3:
		box(-10.812,10.802+i*1.411,7.372,3.67,1.292,1.332,OAK)
	box(-11.116,12.442,6.491,1.327,21.83,1.427,WOOD)
	for y in [2.613,9.387,15.28,22.158]:
		box(-11.116,y,6.491,2.176,1.008,2.258,HONEY,BR)
	ring(-11.114,25.157,6.522,3.23,1.053,1.327,GOLD,BR,9)
	box(-11.114,25.156,6.526,2.629,2.614,2.656,SAP,HOT,Vector3(0,8,43))
	_leaf(Vector3(-11,21.96,6.436),Vector3(-21,-94,-51),4.551,2.899,MOSS,GREEN)
	joint(J.HAND_R,Vector3(5.583,14.948,-0.419))
	link(Vector3(5.634,14.247,-0.131),Vector3(9.731,9.119,2.379),4.283,4.369,BARK)
	box(9.528,8.263,3.669,4.521,4.711,5.164,WOOD)
	for i in [-1,0,1]:
		box(9.527+i*1.446,8.122,5.851,1.298,3.441,1.902,OAK)

func _king() -> void:
	# Three animated hardpoints are read by the combat effects layer.
	joint(W.CROOK,ELBOW)
	tip(STAFF_ORB)
	joint(W.CROWN,DIADEM)
	push(CROWN_JEWEL,Vector3(-8,-3,0))
	tip(Vector3(0,0,3.962))
	pop()
	joint(W.FIST,KNUCKLE)
	tip(PUNCH)
	joint(W.KING)
	slab(0,19.179,-1.142,33.26,17.328,28.766,7.616,BARK)
	slab(0,13.117,-1.713,27.96,11.662,25.931,6.473,WOOD)
	slab(0,27.491,0,38.679,12.386,29.651,7.575,FIG)
	slab(0,32.26,0,31.886,12.442,24.933,6.038,MOSS)
	for i in 17:
		push(Vector3(0,0,-0.857),Vector3(0,i*360.0/17.0,0))
		var h := 14.91 + 2.096*sin(i*7.762)
		box(0,18.383,14.412,5.751,h,4.642,WOOD if i%3 else BARK,0,Vector3(9,0,0))
		box(-0.438,14.764,15.336,3.141,7.162,2.191,CEDAR if i%2 else WOOD,0,Vector3(11,0,0))
		pop()
	for s in [-1,1]:
		_king_boot(s)
	_cape()
	_lichen_face()
	_royal_arm(-1)
	_royal_arm(1)
	_staff()
	_parasol()
	_diadem()

func _king_boot(s: float) -> void:
	var origin := Vector3(9.837*s,0,3.572)
	joint(W.MARCH,origin+Vector3.UP*12.044)
	push(origin,Vector3(0,s*12,0))
	slab(0,8.438,-1.563,12.351,13.751,13.077,3.176,BARK)
	slab(0,1.392,1.771,14.726,2.783,19.484,3.662,ROOT)
	slab(0,3.368,1.411,15.219,2.178,19.387,3.368,WOOD)
	slab(0,5.584,1.833,14.491,3.513,17.484,3.628,CEDAR)
	slab(0,7.296,1.138,13.476,2.272,14.951,3.105,OAK)
	for j in 11:
		push(Vector3(0,0,-1.331),Vector3(0,j*360.0/11.0,0))
		box(0,10.296,5.162,3.559,8.132,3.447,CEDAR if j%2 else WOOD,0,Vector3(-6,0,0))
		box(0,13.781,6.261,3.768,2.938,2.677,HUSK if j%2 else OAK)
		box(0,12.517,7.247,2.851,1.737,2.067,MOSS if j%3 else GREEN)
		pop()
	for i in range(-2,3):
		box(i*2.437,4.879,10.174-absf(i)*0.868,2.354,3.616,2.799,DAWN if i%2 else HUSK,0,Vector3(7,i*8,0))
		box(i*2.279,2.232,10.678-absf(i)*0.69,2.236,1.89,2.011,BARK)
	pop()

func _cape() -> void:
	# The cloak consists of three staggered whorls of violet petals. The
	# back row reaches the heel, the two shoulder rows frame the face.
	for row in 3:
		var count := [17,19,15][row] as int
		for i in count:
			var a := (i+row*0.478)*360.0/count
			var front := cos(deg_to_rad(a))
			if front>0.71 and row==0:
				continue
			if front>0.796 and row>0:
				continue
			var u := sin(2.863*i+row*3.12)
			var dark := [FIG,PLUM,PLUM][row] as Color
			var bright := [PLUM,MULBERRY,Color("bd4eba")][row] as Color
			var tint := dark.lerp(bright,0.29+0.251*u)
			push(Vector3(0,[22.2,27.3,32.78][row],-1.247),Vector3(0,a,0))
			joint(W.MANTLE,Vector3(0,0,11.537))
			var r := (16.836 if row==0 else 15.939 if row==1 else 13.672)-front*0.69
			var drop := [11.969,8.134,4.128][row] as float
			drop += sin(a*0.28)*2.048
			var far: float = r+[11.517,12.361,13.844][row] + u*1.838
			var w := [8.938,8.917,8.417][row] as float
			link(Vector3(0,1.079,r-4.09),Vector3(0,-drop*0.623,far-3.081),w,4.388,tint,FUR)
			link(Vector3(0,-drop*0.48,far-5.49),Vector3(0,-drop,far+0.531),w*0.733,3.019,tint.lightened(0.082),FUR)
			box(0,-drop-0.07,far,4.184,2.241,3.861,bright,FUR,Vector3(13,0,0))
			box(0,-drop-0.479,far+1.792,3.745,1.141,1.583,DAWN if row==2 else Color("d373cc"),FUR)
			link(Vector3(0,2.791,r-1),Vector3(0,-drop+1.199,far+0.284),0.891,1.472,bright,FUR)
			if i%3==0 and row==2:
				_flower(Vector3(0,-drop*0.511+2.378,far-2.662),Vector3(-51,0,i*72),2.624)
			pop()
	# A layered epaulette and a daisy brooch on each shoulder.
	for s: float in [-1,1]:
		push(Vector3(13.637*s,35.746,3.418),Vector3(0,15*s,-6*s))
		joint(W.MANTLE,Vector3.ZERO)
		for j in range(-2,3):
			var p := Vector3(3.832*s,0.297,2.647*j)
			var q := Vector3(10.734*s,1.449,3.716*j+3.027)
			var end := Vector3(s*(17.679-absf(j)*1.774),-0.937-absf(j)*0.335,j*4.479+4.847)
			wedge(p,q,Vector2(5.61,2.73),Vector2(6.17,3.17),PLUM if j%2 else MULBERRY,FUR)
			wedge(q,end,Vector2(6.41,3.24),Vector2(.71,.44),PLUM if j%2 else MULBERRY,FUR)
			link(q+Vector3.UP*1.391,end,0.914,0.747,Color("ed95bc"),FUR)
			box(end.x,end.y,end.z,2.169,1.136,2.283,DAWN,BR,Vector3(13,0,21*s))
		_flower(Vector3(s*6.828,0.313,12.618),Vector3(-29,22*s,15),3.487)
		pop()
		# Matched acorn clasps swing from the projecting corners of the cape.
		push(Vector3(s*14.37,28.09,16.76),Vector3(-4,11*s,-8*s))
		joint(W.MANTLE)
		link(Vector3(0,1,-2),Vector3(0,-4.18,1.2),1.81,1.64,GOLD,BR)
		slab(0,-5.75,1.31,6.36,2.91,6.44,1.36,BARK)
		slab(0,-6.03,1.31,6.57,1.09,6.61,1.31,GOLD,BR)
		mask(0,-9.11,1.31,5.31,5.6,5.19,1.29,HUSK,GLAZE)
		box(0,-11.96,1.44,2.86,2.31,2.87,TAWNY,GLAZE,Vector3(0,0,45))
		box(-1.09,-8.48,3.91,1.36,1.63,.62,DAWN,GLAZE)
		pop()

func _lichen_face() -> void:
	joint(W.KING)
	slab(0,39.147,1.63,28.733,18.531,24.828,6.017,Color("cf9161"))
	slab(0,37.281,7.144,28.653,13.92,21.581,6.021,Color("eeb780"))
	for i in range(2,15):
		push(Vector3(0,0,1.72),Vector3(0,i*22.5,0))
		box(0,37.846,12.593,5.912,14.036,6.376,MOSS if i%3 else SPRUCE,FUR)
		for j in [-1,1]:
			var a := 41.684+1.451*sin(i*3.379+j)
			_leaf(Vector3(1.394*j,a,14.819),Vector3(57,j*21,7*i),8.354,4.252,MOSS,GREEN)
		if i%3==2:
			_flower(Vector3(1.174,35.419,19.571),Vector3(-26,13,21),1.988)
		pop()
	push(Vector3(0,38.01,15.389),Vector3(-17,0,0))
	mask(0,0,0,23.618,17.853,7.782,4.814,Color("efbb87"))
	for s: float in [-1,1]:
		push(Vector3(s*5.237,2.487,3.15),Vector3(0,11*s,0))
		joint(W.KING)
		mask(0,0,0,10.709,8.141,3.281,2.132,Color("b16b4d"))
		mask(0,0,0.889,9.362,6.913,2.472,1.843,ROOT)
		joint(W.GLARE,Vector3(0,0.38,1.071))
		mask(0,0.258,2.254,7.936,5.667,1.436,1.766,DAWN,GLAZE)
		mask(-0.347*s,0.294,2.879,5.138,5.193,1.079,1.247,AMBER,GLAZE)
		mask(-0.764*s,0.621,3.328,3.543,4.711,0.947,0.988,TAR)
		box(-1.349*s,1.481,3.976,1.264,1.446,0.718,PEARL,LIT)
		box(0.272*s,-0.632,3.897,0.688,0.774,0.588,IVORY)
		joint(W.KING)
		box(0,2.777,3.389,11.184,2.316,2.473,WOOD,0,Vector3(0,0,s*21))
		for i in 5:
			var x := (-3.182+i*1.991)*s
			var y := 2.196+i*0.666
			box(x,y,4.648-i*0.187,2.81,2.719,2.819,
				PEARL if i%2 else IVORY,FUR,Vector3(-11,0,s*(29-i*4)))
			box(x-0.349*s,y+1.294,4.534-i*0.238,2.123,1.677,2.461,MILK,FUR,Vector3(-12,0,s*27))
		pop()
		for j in 5:
			var cheek := Vector3(s*(8.972+0.785*j),-2.347-j*0.617,3.371-j*0.971)
			box(cheek.x,cheek.y,cheek.z,3.116,5.274-j*0.438,3.272,
				DAWN if j%2 else IVORY,FUR,Vector3(-21,s*13,s*(18+j*4)))
		box(s*11.673,0.736,1.074,2.542,1.117,2.239,WOOD,0,Vector3(0,-s*19,s*13))
		box(s*12.388,-0.471,0.721,2.441,0.579,2.091,BARK,0,Vector3(0,-s*21,s*8))
	mask(0,-3.572,4.071,9.313,4.817,2.663,1.271,ROOT)
	box(0,-4.432,5.319,5.876,1.833,1.111,CRIMSON)
	mask(0,0.052,5.369,4.462,7.054,4.712,1.353,Color("eaaa72"))
	slab(0,-0.677,7.069,5.461,3.141,3.761,0.891,Color("ffce8d"))
	for s in [-1,1]:
		box(s*1.538,-1.531,8.709,1.129,0.973,0.777,WOOD)
	pop()
	# Twisting lichen below the face. Its tips react independently to motion.
	for i in range(-6,7):
		var u := i/6.0
		var q := Vector3(u*13.653,32.337-absf(u)*1.091,18.388-u*u*4.674)
		joint(W.BEARD,q)
		var length := 21.022-11.757*absf(u)+sin(i*1.614)*1.219
		var tint := MOSS.lerp(SPRUCE,0.229+0.257*sin(i*4.35))
		var a := q+Vector3(1.761*u,-length*0.374,2.952)
		var b := q+Vector3(1.892*u+1.137*sin(i),-length*0.766,3.011)
		var c := q+Vector3(1.374*u+1.357*sin(i+0.327),-length,1.296)
		plume([q+Vector3.UP*2.371,a,b,c+Vector3(0,-2.37,1.11)],
			[Vector2(4.61,5.61),Vector2(4.34,4.91),Vector2(3.71,3.17),Vector2(.44,.71)],
			[tint,tint.lightened(.09),GREEN if i%2 else MOSS],FUR)
		box(b.x+0.212,b.y+1.871,b.z+1.874,1.291,length*0.348,1.237,GREEN,FUR,Vector3(-6,0,i*2))
		if i%3==0:
			_leaf(a+Vector3(0,1.349,1.572),Vector3(56,29*i,-i*17),length*0.374,3.993,MOSS,GREEN)
		if i in [-4,1,5]:
			_flower(a+Vector3(0,1.013,3.146),Vector3(-23,21*u,i*16),2.389 if i==1 else 1.987)
	for s: float in [-1,1]:
		var base := Vector3(s*0.61,35.417,21.678)
		joint(W.BEARD,base)
		for j in 6:
			var a := base+Vector3(s*j*1.926,-0.171*j*j,1.988*sin(j*0.553))
			box(a.x,a.y,a.z,3.211,4.112+sin(j*0.811)*2.253,3.763,
				GREEN if j%2 else MOSS,FUR,Vector3(-7,0,-s*(13+j*4)))
			box(a.x+0.237,a.y+0.763,a.z+1.958,1.423,3.179,1.167,LIME.lerp(GREEN,0.731),FUR,
				Vector3(-19,0,s*11))

func _royal_arm(s: float) -> void:
	var gripping := s<0
	var base := ELBOW if gripping else KNUCKLE
	var bend := Vector3(-26.771,24.209,3.713) if gripping else Vector3(27.185,19.473,4.129)
	var palm := Vector3(-35.311,24.781,15.399) if gripping else Vector3(34.143,20.294,18.993)
	joint(W.CROOK if gripping else W.FIST,base)
	link(base,bend,13.166,13.687,BARK)
	link(bend,palm,12.117,11.736,WOOD)
	for j in 2:
		along(base if j==0 else bend,bend if j==0 else palm)
		var depth := (base.distance_to(bend) if j==0 else bend.distance_to(palm))+4.47
		for i in 11:
			var angle := i*360.0/11.0
			push(Vector3.ZERO,Vector3(0,0,angle))
			var r := 6.433 if j==1 else 7.39
			box(0,r,0,4.154,2.677,depth,WOOD if i%2 else CEDAR)
			box(0.257,r+1.217,1.193,1.373,0.969,depth*0.69,BARK if i%2 else OAK)
			if j==1:
				box(0,r+0.711,depth*0.127,4.472,3.049,2.319,TAWNY if i%2 else OAK)
				box(0,r+1.936,depth*0.127,4.551,1.996,1.431,HUSK if i%2 else DAWN)
				box(0.481,r+2.161,depth*0.046,3.196,2.891,2.639,MOSS if i%2 else GREEN)
				if i%3==0:
					_leaf(Vector3(0,r+2.637,1.744),Vector3(-26,13,0),5.127,3.595,SPRUCE,GREEN)
			pop()
		pop()
	push(palm,Vector3(0,0,12 if gripping else -13))
	var glove := Color("d18a5f")
	var skin := Color("f2b982")
	slab(0,0,0,13.511,10.694,11.74,3.527,glove)
	slab(0,3.733,0,11.371,5.114,10.021,2.226,skin)
	if gripping:
		for i in 4:
			var y := 4.926-3.337*i
			var w := 9.083+sin(i*0.876)*2.043
			box(-2.134,y,3.341,w,3.249,5.286,skin,0,Vector3(0,0,-3))
			box(1.889,y-0.111,4.81,5.61,3.113,4.713,glove,0,Vector3(0,16,0))
			box(2.924,y-0.114,5.869,2.877,2.531,3.169,DAWN,0,Vector3(0,17,0))
			box(-5.389,y,-0.049,4.017,3.162,5.821,glove)
		box(4.017,3.417,2.716,4.364,4.492,7.278,skin,0,Vector3(-31,0,-3))
		box(3.614,4.721,5.216,3.841,3.714,3.856,DAWN)
	else:
		for i in 4:
			var x := -4.896+i*3.23
			var z := 5.043+1.182*sin(i*1.081)
			box(x,1.216,z,3.141,6.215,6.156,skin,0,Vector3(14,0,i*3))
			box(x,3.717,z-2.187,3.224,3.027,5.357,glove,0,Vector3(14,0,0))
			box(x,-1.913,z+0.171,3.118,3.667,4.843,glove,0,Vector3(-15,0,i*3))
			box(x,-3.712,z-1.376,2.936,2.631,3.371,skin,0,Vector3(-14,0,i*3))
			box(x-0.074,1.023,z+2.747,2.463,2.529,1.024,Color("ffd4a4"),0,Vector3(13,0,0))
		box(-6.263,0.14,2.003,4.721,4.743,7.318,glove,0,Vector3(0,-19,0))
		box(-5.131,-2.841,4.598,4.876,4.226,6.021,skin,0,Vector3(0,17,34))
	pop()

func _staff() -> void:
	joint(W.CROOK,ELBOW)
	var base := Vector3(-31.826,0.879,13.826)
	var top := Vector3(-43.36,47.098,15.833)
	strip([base,Vector3(-34.117,16.391,14.413),Vector3(-35.721,26.347,15.452),
		Vector3(-38.828,39.73,15.641),top],4.174,4.329,BARK,0,0.876)
	for s in [-1.0,1.0]:
		var delta := Vector3(1.321*s,0,1.683)
		link(base+delta,top+delta,1.127,1.337,CEDAR if s<0 else WOOD)
	var last := base
	for i in range(1,33):
		var f := i/32.0
		var a := 21.04*f
		var q := base.lerp(top,f)+Vector3(cos(a)*2.214,0,sin(a)*2.274)
		link(last,q,1.146,1.291,MOSS if i%2 else GREEN)
		box(q.x,q.y,q.z,1.446,1.391,1.432,MOSS)
		last = q
		if i in [4,7,25,28]:
			_leaf(q,Vector3(37,74 if i%2 else -103,21),5.491,3.463,MOSS,GREEN)
	for f in [0.063,0.326,0.669,0.891]:
		var p := base.lerp(top,f)
		box(p.x,p.y,p.z,5.186,1.821,5.216,COPPER,BR,Vector3(0,0,14))
		box(p.x,p.y+0.621,p.z,5.319,0.613,5.362,HONEY,BR,Vector3(0,0,14))
	# The crook spirals back towards the captured sun. Pale light glows
	# along its inside edge and catches in the green leaves.
	push(STAFF_ORB)
	var prev := top-STAFF_ORB
	var point := Vector3.ZERO
	for j in 31:
		var a := -2.192-j*0.243
		var r := 9.071-j*0.214
		point = Vector3(cos(a)*r,sin(a)*r,0.013*j)
		var rot := Vector3(0,0,rad_to_deg(a))
		var thickness := 3.967-j*0.077
		link(prev,point,thickness,thickness,WOOD)
		box(point.x,point.y,point.z,thickness,thickness,thickness+0.177,
			TAWNY if j%2 else OAK,0,rot)
		box(point.x*0.869,point.y*0.869,point.z+thickness*0.414,thickness*0.51,
			maxf(0.942,thickness*0.612),1.087,SAP if j>9 else HONEY,HOT if j>12 else BR,rot)
		prev = point
	_leaf(Vector3(-6,5.11,1.8),Vector3(6,-81,23),6.9,4.5,MOSS,GREEN)
	_flower(Vector3(-5.78,5.37,2.21),Vector3(-24,-13,0),3.98,Color("ff6da2"))
	_flower(Vector3(-9.36,.22,2.47),Vector3(-18,-18,14),2.21)
	joint(W.SUN,Vector3.ZERO)
	box(0,0,0.789,2.437,2.428,2.247,LEMON,HOT,Vector3(0,19,45))
	for k in 6:
		push(Vector3.ZERO,Vector3(0,0,k*60))
		box(0,4.176,0.496,0.657,2.332,0.693,LEMON,LIT)
		pop()
	pop()

func _cap_point(a: float, r: float) -> Vector3:
	# Radial folds only develop near the rim, leaving a level crown seat.
	var wave := 4.063*sin(3.0*a+0.747)+1.626*sin(5.0*a-0.18)
	var y := 60.331-16.385*r*r+wave*r*r*r+6.261*r*cos(a)
	y += 3.571*r*r*pow(maxf(0.0,cos(a)),2.0)
	var flute := 1.0+0.053*cos(3.0*a+1.411)*r
	return Vector3(-1.203+34.721*r*sin(a)*flute,y,-2.934+27.961*r*cos(a)*flute)

func _cap_frame(a: float, r: float) -> Basis:
	var right := _cap_point(a-0.001,r).direction_to(_cap_point(a+0.001,r))
	var forward := _cap_point(a,r-0.001).direction_to(_cap_point(a,r+0.001))
	var up := forward.cross(right).normalized()
	return Basis(right,up,right.cross(up).normalized())

func _parasol() -> void:
	joint(W.BRIM,DIADEM)
	slab(-1.128,49.126,-1.358,33.829,11.317,23.348,7.801,IVORY)
	slab(-1.146,54.248,-1.831,24.938,5.479,19.851,5.979,CRIMSON)
	slab(-1.19,59.973,-2.931,12.112,3.674,11.486,2.311,APPLE)
	# A continuous double shell. The upper courses run across the grain,
	# the gills under the lip radiate out from the stipe.
	for row in range(1,11):
		var f := (row-0.083)*0.098
		var count := 9+row*4
		for i in count:
			var a := (i+0.371*(row%2))*TAU/count
			var delta := PI/count
			var p := _cap_point(a,f)
			var frame := _cap_frame(a,f)
			var width := _cap_point(a-delta,f+0.052).distance_to(_cap_point(a+delta,f+0.052))
			var depth := _cap_point(a,f-0.051).distance_to(_cap_point(a,f+0.051))
			var tone := CRIMSON.lerp(BERRY,0.443+0.178*sin(i*3.439+row*1.722))
			if row>8:
				tone = tone.lerp(APPLE,0.362)
			_cuboid(p,Vector3(width+0.181,3.741,depth+0.647),tone,0,frame)
			if (i+row*3)%5==1:
				var chip := p+frame*Vector3(0.289,1.879,-0.111)
				_cuboid(chip,Vector3(width*0.573,0.352,depth*0.616),tone.lightened(0.067),0,frame)
			if row==10:
				var lip := _cap_point(a,1.005)
				var axis := _cap_frame(a,0.996)
				_cuboid(lip,Vector3(width+0.427,3.259,3.082),APPLE if i%3 else BERRY,0,axis)
				_cuboid(lip+axis*Vector3(0,-1.7,0.19),Vector3(width+0.466,1.692,2.619),SCARLET,0,axis)
				_cuboid(lip+axis*Vector3(0.079,-2.891,-1.011),Vector3(width+0.225,1.891,3.443),DAWN,0,axis)
	for i in 38:
		var a := i*TAU/38.0
		var last := Vector3(10.262*sin(a),45.182+cos(a)*1.977,9.487*cos(a)-2.121)
		for j in 5:
			var r := 0.39+j*0.137
			var v := _cap_point(a,r)
			v.y -= 4.056+pow(1.0-r,1.337)*11.27
			var tone := Color("d88553").lerp(IVORY,0.114*j+(0.213 if i%2 else 0.094))
			link(last.lerp(v,-0.16),last.lerp(v,1.13),2.824+0.634*j,3.124,tone)
			if j>1:
				link(last+Vector3.DOWN*1.484,v+Vector3.DOWN*1.482,
					0.978+0.079*j,1.617,DAWN if i%2 else Color("f7ca97"))
			last = v
	# Cream spots lie flush with the curved cap, each made of staggered tiles.
	for spot: Vector3 in [
		Vector3(-6,0.843,2.79),Vector3(21,0.628,2.338),Vector3(46,0.829,2.232),
		Vector3(61,0.527,2.888),Vector3(79,0.753,1.84),Vector3(91,0.909,1.446),
		Vector3(107,0.563,2.773),Vector3(127,0.852,2.838),Vector3(151,0.654,2.123),
		Vector3(171,0.883,2.344),Vector3(182,0.512,1.641),Vector3(202,0.768,2.35),
		Vector3(216,0.911,1.421),Vector3(234,0.59,3.024),Vector3(254,0.817,2.143),
		Vector3(278,0.702,2.787),Vector3(303,0.884,2.051),
		Vector3(321,0.534,2.738),Vector3(331,0.786,1.987),Vector3(349,0.448,1.371)
	]:
		var a := deg_to_rad(spot.x)
		var frame := _cap_frame(a,spot.y)
		var r := spot.z
		var p := _cap_point(a,spot.y)+frame.y*2.191
		for j in range(-2,3):
			var width: float = r*[1.073,1.733,2.073,1.813,1.24][j+2] as float
			var q := p+frame*Vector3(0.135*sin(spot.x+j),-0.136*j*j,j*r*0.403)
			_cuboid(q,Vector3(width,1.743,r*0.411),MILK if j%2 else PEARL,0,frame)
		_cuboid(p+frame.y*0.896,Vector3(r*1.021,0.483,r*0.772),SNOW,0,frame)

func _diadem() -> void:
	joint(W.CROWN,DIADEM)
	# A circlet of hammered brass rises into eight pierced leaf points.
	push(DIADEM,Vector3(0,-3,4))
	slab(0,0.379,0,18.533,6.291,18.368,4.412,CRIMSON,FUR)
	slab(0,3.446,0,16.217,1.851,16.427,3.992,APPLE,FUR)
	slab(0,4.663,0,12.136,1.267,12.184,3.214,BERRY,FUR)
	# A gold rosette on red velvet, also visible from the tactical camera.
	for j in 8:
		push(Vector3.ZERO,Vector3(0,j*45,0))
		box(0,5.136,3.468,0.978,0.853,4.871,HONEY,BR,Vector3(4,0,0))
		box(0,5.167,5.338,1.816,0.717,1.831,DAWN if j%2 else GOLD,BR,Vector3(0,45,0))
		pop()
	slab(0,5.878,0,4.614,1.446,4.713,1.287,GOLD,BR)
	box(0,6.836,0,2.611,1.198,2.691,APPLE,GEM,Vector3(0,45,0))
	box(0.427,7.494,0.516,1.271,0.562,0.653,Color("ffd6e1"),LIT,Vector3(0,45,0))
	for i in 24:
		push(Vector3.ZERO,Vector3(0,i*15,0))
		var color := GOLD if i%2 else Color("ffbe3e")
		box(0,-0.761,9.016,2.621,3.967,1.462,COPPER,BR,Vector3(13,0,0))
		box(0,-0.854,9.717,2.711,1.009,1.008,GOLD,BR)
		box(0,3.423,9.321,2.682,6.014,1.719,color,BR,Vector3(6,0,0))
		box(0,1.478,9.403,2.768,1.536,2.593,COPPER,BR)
		box(0,2.274,9.713,2.853,1.012,2.233,HONEY,BR)
		box(0,6.27,9.767,2.883,1.083,1.662,HONEY,BR)
		if i%3:
			box(0,4.454,10.227,1.399,1.538,1.041,COPPER,BR,Vector3(0,0,45))
			box(0,4.478,10.781,0.963,0.968,0.743,PEARL,GEM,Vector3(0,0,45))
		else:
			var h := 14.31 if i%6==0 else 11.368
			wedge(Vector3(0,5.74,9.71),Vector3(0,h-1.,11.17),Vector2(6.47,1.31),Vector2(.61,1.11),CRIMSON,GEM)
			for s in [-1,1]:
				link(Vector3(s*3.29,5.666,9.722),Vector3(s*0.637,h,11.294),1.469,1.538,GOLD,BR)
				link(Vector3(s*2.699,5.766,10.219),Vector3(s*0.513,h-0.359,11.888),0.611,0.871,HONEY,BR)
			box(0,h,11.499,2.778,2.788,2.471,HONEY,BR,Vector3(0,0,45))
			box(0,h,12.859,1.742,1.746,1.461,APPLE,GEM,Vector3(0,0,45))
		pop()
	pop()
	push(CROWN_JEWEL,Vector3(-8,-3,0))
	box(0,0,0.677,5.61,5.611,2.176,COPPER,BR,Vector3(0,0,45))
	box(0,0,1.439,5.292,5.291,2.316,HONEY,BR,Vector3(0,0,45))
	box(0,0,2.376,4.114,4.114,2.756,CRIMSON,GEM,Vector3(0,0,45))
	box(0,0,3.587,2.773,2.771,1.214,APPLE,GEM,Vector3(0,0,45))
	box(-0.862,0.936,4.257,1.254,0.449,0.439,Color("ffbdc4"),LIT,Vector3(0,0,45))
	pop()
	for s: float in [-1,1]:
		var root := Vector3(11.146*s-1.207,60.729,1.671)
		joint(W.BRIM,DIADEM)
		for j in 6:
			_leaf(root,Vector3(-13+j*4,93*s+(j-3)*31,s*22),8.916-j*0.473,4.566,MOSS,GREEN)
		for j in 8:
			var p := root+Vector3(s*(1.281+j%3*1.641),0.479+sin(j*3.714)*0.973,1.083+floorf(j/3.0)*1.707)
			box(p.x,p.y,p.z,2.627,2.731,2.659,FIG if j%2 else PLUM,GEM,Vector3(17,j*31,22))
			box(p.x-0.472,p.y+1.197,p.z+0.699,1.184,0.934,1.124,MULBERRY,GEM)
		_flower(root+Vector3(1.183*s,1.891,5.427),Vector3(-39,s*18,0),3.52,Color("ff8598"))
		_flower(root+Vector3(5.737*s,.86,4.286),Vector3(-47,s*26,10),2.57)
		_flower(root+Vector3(4.671*s,1.62,-1.74),Vector3(-44,s*77,-14),3.12,Color("ff6da2"))
