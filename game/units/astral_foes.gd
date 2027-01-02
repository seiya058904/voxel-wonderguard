extends "res://units/foe_rig.gd"
## The star pirates and the dragon guarding the calendar of the skies.
enum W {
	CUTLASS=120, TIE, SCREW, WINDUP, RUDDER, LID, TONGUE, FOOT,
	WAKE, LENS, NAUTILUS, FLIPPER, SATELLITE, HOOK, FEATHER, COAT,
	ORRERY, WHEEL, PEARL, PAW, JAW, MANE, FIN, ANTENNA, STAR, HEAD,
	SEGMENT, TAIL, EMBER, HALO
}
const NAVY := Color("172456")
const INDIGO := Color("2d3080")
const MUREX := Color("642777")
const GRAPE := Color("932d96")
const HELIO := Color("faac31")
const APRICOT := Color("ffe59a")
const PERIWINKLE := Color("7586cb")
const GOBLIN := Color("aac936")
const LIME := Color("d4ea55")
const PEA := Color("809c28")
const SWAMP := Color("4d6823")
const VERMILION_ROSE := Color("f43840")
const WINE := Color("7a173a")
const RASPBERRY := Color("cd153b")
const BOOT := Color("462033")
const WALNUT := Color("612732")
const CINNAMON := Color("924735")
const CARAMEL := Color("ce6a34")
const COFFEE := Color("32243a")
const FOG := Color("c0cce8")
const MILK := Color("ffebc2")
const SNOW := Color("fffff7")
const BAY := Color("1a689c")
const DEPTHS := Color("0a4d6a")
const AZURE := Color("3186d4")
const MINT := Color("49f7ce")
const REEF := Color("18c2c2")
const SEA := Color("149198")
const SKY := Color("97efff")
const FUCHSIA := Color("e64899")
const BRONZE := Color("cd752e")
const OCHRE := Color("905128")
const FABRIC := Finish.PLUSH
const GEM := Finish.CRYSTAL
const COSMOS := Finish.NEBULA
const BONE := Finish.PORCELAIN
const GLASS := Finish.JELLY
const SKULL := [".#####.","#######","#..#..#","#..#..#",".#####.",".#.#.#."]

const INDIGO_NIGHT := Color("201c5b")
const VELVET := Color("282866")
const LAPIS := Color("3443a4")
const NEPTUNE := Color("2473ba")
const ICE := Color("d3ebff")
const OPAL := Color("b5fff6")
const LILAC := Color("a49ada")
const HALO_CENTRE := Vector3(9.241,43.578,-27.619)
const HEAD_CENTRE := Vector3(-3.264,56.817,9.482)
const LODESTAR := Vector3(-20.361,39.718,37.414)

static func anchor(port: int, point: Vector3, t: float, stride: float, action: float) -> Vector3:
	if port == 0:
		return point+Vector3(0.069*sin(t*2.438),0.133*sin(t*2.738)+0.184*action,0.117*action)
	if port == 1:
		var swivel := Basis(Vector3.UP,0.112*sin(t*1.753)+0.043*cos(stride))
		swivel *= Basis(Vector3.RIGHT,0.063*sin(t*2.667)-0.174*action)
		var wave := Vector3(0.11*sin(t*2.319),0.082*cos(t*2.319)+0.184*action,0.078*sin(t*2.319+0.57))
		return HEAD_CENTRE*STEP+swivel*(point-HEAD_CENTRE*STEP)+wave
	return point

func make(kind: String) -> void:
	match kind:
		"mite": _bosun()
		"dash": _skiff()
		"shell": _mimic()
		"wisp": _navigator()
		"bloom": _nautilus()
		"ward": _captain()
		"boss": _time_dragon()

func _boots(scale: float) -> void:
	for s in [-1.0,1.0]:
		var x: float = 2.719*s*scale
		joint(J.LEFT if s<0 else J.RIGHT,Vector3(x,5.483*scale,0))
		box(x,4.169*scale,0,2.899*scale,4.176*scale,3.176*scale,WALNUT,0,Vector3(0,0,s*8))
		slab(x,0.849*scale,0.841*scale,3.67*scale,1.692*scale,5.598*scale,0.661*scale,COFFEE)
		box(x,1.47*scale,1.163*scale,3.258*scale,1.431*scale,3.879*scale,CINNAMON)
		box(x,2.41*scale,0.279*scale,3.486*scale,1.659*scale,3.723*scale,BOOT)
		box(x,3.047*scale,0.148*scale,3.581*scale,0.647*scale,3.974*scale,CARAMEL)
		box(x,2.483*scale,2.177*scale,1.727*scale,0.893*scale,0.481*scale,HELIO,BR)

func _ears(p: Vector3, s: float, size: float, earring: bool) -> void:
	push(p,Vector3(15,19*s,16*s))
	wedge(Vector3.ZERO,Vector3(5.14*s,.71,-.84)*size,Vector2(4.41,2.61)*size,Vector2(.31,.37)*size,GOBLIN,0,Vector3.BACK)
	wedge(Vector3(.31*s,0,1.27)*size,Vector3(4.81*s,.71,-.71)*size,Vector2(2.47,.47)*size,Vector2(.19,.21)*size,SWAMP,0,Vector3.BACK)
	if earring:
		ring(s*1.496*size,-1.562*size,1.323*size,1.207*size,0.517*size,0.733*size,HELIO,BR,7)
	pop()

func _bosun() -> void:
	_boots(0.868)
	joint(J.BODY)
	slab(0,6.482,0,7.543,5.73,5.736,1.447,MILK,FABRIC)
	for s in [-1,1]:
		box(s*2.976,6.638,0.073,2.417,5.649,6.038,WALNUT,0,Vector3(0,0,-s*8))
		box(s*1.802,6.443,2.993,0.574,4.423,0.669,CARAMEL,0,Vector3(0,0,-s*7))
		for i in 2:
			box(s*2.491,7.41-i*1.542,3.194,0.507,0.534,0.398,GOLD,BR)
	slab(0,5.299,0,8.831,1.541,6.643,1.124,BOOT)
	box(0,5.327,3.564,2.941,2.162,0.659,HELIO,BR)
	box(0,5.354,3.968,1.842,1.253,0.462,WALNUT)
	box(0,8.015,2.763,2.634,1.766,0.986,CINNAMON,0,Vector3(0,0,42))
	# Wide, high-contrast expression under the scalloped red kerchief.
	push(Vector3(0,12.367,0),Vector3(-17,0,-3))
	slab(0,0,0,11.781,7.137,9.563,2.321,GOBLIN)
	slab(0,-2.288,0.381,10.338,3.234,9.071,1.684,PEA)
	mask(0,-0.534,3.978,9.484,6.911,2.129,1.382,GOBLIN)
	for s in [-1.0,1.0]:
		_ears(Vector3(s*5.239,0.168,0.173),s,0.863,s>0)
		joint(J.EYE,Vector3(s*2.198,0.331,5.331))
		box(s*2.147,0.376,5.266,3.111,2.397,0.794,IVORY)
		box(s*1.996,0.284,5.767,1.473,2.053,0.673,COFFEE)
		box(s*1.764,0.656,6.137,0.617,0.672,0.366,SNOW,GEM)
		joint(J.BODY)
		box(s*2.213,1.606,5.781,3.686,0.723,0.892,TAR,0,Vector3(0,0,s*20))
		box(s*3.843,-1.135,4.982,1.188,0.768,0.581,CARAMEL)
	mask(0,-2.107,5.173,4.321,2.163,0.957,0.568,WINE)
	box(0.233,-2.754,5.664,2.783,0.813,0.598,VERMILION_ROSE)
	for j in [-1,1]:
		box(j*1.268,-1.463,5.816,0.784,0.964,0.455,PEARL)
	# Bandana seams follow the head instead of rotating as a floating ring.
	slab(0,3.393,-0.346,12.762,2.394,10.765,2.757,WINE,FABRIC)
	slab(0,4.583,-0.487,11.432,2.636,9.873,2.128,RASPBERRY,FABRIC)
	slab(0,6.197,-0.673,9.443,1.862,7.979,1.831,VERMILION_ROSE,FABRIC)
	slab(0,7.131,-0.711,6.346,0.847,5.482,1.385,SCARLET,FABRIC)
	for i in range(-4,5):
		push(Vector3(0,0,-0.158),Vector3(0,i*22.5,0))
		box(0,3.601,5.441,2.389,2.146,1.063,RASPBERRY if i%3 else SCARLET,FABRIC,Vector3(-6,0,0))
		box(0.419,5.229,4.777,2.203,1.919,0.937,VERMILION_ROSE if i%2 else RASPBERRY,FABRIC,Vector3(-23,0,0))
		pop()
	push(Vector3(0,4.389,5.986),Vector3(-18,0,0))
	motif(SKULL,Vector3.ZERO,0.554,0.446,IVORY)
	pop()
	box(4.063,4.178,-4.559,2.617,2.295,2.486,RASPBERRY,FABRIC,Vector3(0,0,21))
	joint(W.TIE,Vector3(4.273,3.931,-4.603))
	strip([Vector3(4.118,4.149,-4.62),Vector3(5.532,4.839,-6.481),Vector3(8.428,6.284,-7.97),
		Vector3(10.112,5.634,-8.612)],1.161,2.051,RASPBERRY,FABRIC,0.811)
	strip([Vector3(4.118,4.174,-4.736),Vector3(6.166,2.531,-6.338),
		Vector3(9.024,1.719,-7.546),Vector3(9.896,0.532,-8.361)],1.479,1.798,SCARLET,FABRIC,0.566)
	pop()
	joint(J.HAND_R,Vector3(3.991,7.483,0))
	link(Vector3(3.667,7.657,0),Vector3(6.243,6.102,-0.563),2.047,2.293,IVORY)
	box(6.687,5.658,-0.153,2.424,2.776,2.469,PEA)
	box(6.224,5.926,0.749,1.806,1.444,1.417,GOBLIN)
	joint(W.CUTLASS,Vector3(-3.837,7.746,0))
	link(Vector3(-3.611,7.13,0.147),Vector3(-6.061,7.916,2.267),2.134,2.691,IVORY)
	box(-6.764,7.693,2.983,2.73,2.693,2.698,GOBLIN)
	for i in 3:
		box(-6.862,6.881+i*0.819,4.124,2.167,0.748,1.292,PEA if i==0 else GOBLIN)
	push(Vector3(-6.839,7.683,3.151),Vector3(17,0,19))
	box(0,0,0,0.97,6.974,0.946,BOOT)
	box(0,-2.441,0,1.517,1.477,1.513,GOLD,BR)
	box(0,2.086,0,4.101,1.012,1.891,HELIO,BR)
	box(0,2.646,0,2.037,0.679,1.611,APRICOT,BR)
	plume([Vector3(0,2.41,0),Vector3(-.24,7.11,0),Vector3(-1.41,10.11,0),Vector3(-4.14,13.11,0)],
		[Vector2(1.41,1.17),Vector2(2.21,1.01),Vector2(2.71,.87),Vector2(.11,.24)],[CHROME,PEARL,CHROME],FE)
	strip([Vector3(.67,2.61,0),Vector3(.81,7.31,0),Vector3(-.21,11.11,0),Vector3(-4.14,13.11,0)],.51,1.14,SNOW,FE,.47)
	pop()

func _skiff() -> void:
	# A winding key turns above an elliptical silk balloon. Twin screws sit
	# on their own horizontal shafts, outboard of the hanging gondola.
	joint(J.BODY)
	var radii := [1.846,3.479,4.673,5.367,5.879,6.077,6.142,6.087,5.917,5.469,4.719,3.271,1.779]
	for i in radii.size():
		var r := radii[i] as float
		var z := (i-6)*1.293
		var c := RASPBERRY if i%3 else VERMILION_ROSE
		var trim := i in [1,4,8,11]
		var w := r+0.283 if trim else r
		mask(0,19.657,z,w*2.06,w*1.884,1.317,w*0.49,HELIO if trim else c,BR if trim else FABRIC)
		box(0,19.723+w*0.736,z,w*1.427,w*0.589,1.324,APRICOT if trim else SCARLET)
		box(0,19.776-w*0.699,z,w*1.315,w*0.596,1.333,BRONZE if trim else WINE)
		for s in [-1.0,1.0]:
			box(s*w,19.327,z,1.117,1.664,1.341,BRONZE if trim else NAVY)
	for side in [-1.0,1.0]:
		for z in [-4.74,3.524]:
			link(Vector3(4.934*side,17.921,z),Vector3(3.241*side,11.113,z),0.413,0.431,BOOT)
		push(Vector3(0,19.952,0),Vector3(0,90*side,0))
		motif(SKULL,Vector3(0,0.116,6.782),0.619,0.281,IVORY)
		pop()
	box(0,19.723,8.179,3.447,3.52,2.287,OCHRE,BR)
	ring(0,19.681,9.371,1.877,0.829,0.741,HELIO,BR)
	box(0,19.713,9.546,2.136,2.137,0.916,MINT,LIT,Vector3(0,0,41))
	slab(0,9.757,0,6.987,4.258,11.046,1.334,NAVY)
	slab(0,11.784,0,7.748,0.917,11.638,1.887,GOLD,BR)
	slab(0,8.058,0,6.012,1.562,10.263,1.713,BAY)
	slab(0,6.964,0,4.283,1.182,7.174,1.221,BRONZE,BR)
	for s in [-1.0,1.0]:
		box(s*3.474,9.934,0,0.631,1.346,7.021,BOOT)
		for j in [-1,0,1]:
			box(s*3.759,9.872,j*2.411,0.471,1.281,1.211,HONEY,LIT)
		box(s*1.637,10.103,5.897,1.711,1.416,0.791,MINT,LIT,Vector3(0,0,s*17))
		link(Vector3(3.171*s,10.667,1.423),Vector3(7.933*s,13.267,2.191),0.832,0.923,BRONZE,BR)
		box(8.193*s,13.178,1.529,2.743,2.656,4.211,NAVY)
		box(8.193*s,13.173,3.417,2.911,2.964,0.743,HELIO,BR)
		joint(W.SCREW,Vector3(s*8.193,13.178,4.849))
		box(8.193*s,13.178,4.792,1.723,1.702,2.944,BRONZE,BR)
		for k in 3:
			push(Vector3(8.193*s,13.178,4.729),Vector3(0,0,k*120))
			box(0,2.178,0,1.287,3.073,0.517,HONEY,BR,Vector3(0,21,-15))
			box(0.413,3.761,0,1.413,1.569,0.672,MILK,0,Vector3(0,21,-15))
			pop()
		joint(J.BODY)
	joint(W.WINDUP,Vector3(0,25.294,-0.811))
	box(0,27.106,-0.811,0.877,4.174,1.019,BRONZE,BR)
	for s in [-1,1]:
		ring(1.679*s,29.766,-0.811,1.646,0.867,0.913,HELIO,BR,8)
	joint(W.RUDDER,Vector3(0,17.464,-7.132))
	panel(Vector3(0,14.47,-6.71),Vector3(0,20.41,-6.71),Vector3(0,24.71,-14.74),Vector3(0,18.21,-12.41),1.34,NAVY)
	link(Vector3(0,20.41,-6.71),Vector3(0,24.71,-14.74),1.47,.94,HELIO,BR)
	for s in [-1,1]:
		panel(Vector3(0,16.11,-6.61),Vector3(0,16.11,-10.41),Vector3(s*6.61,17.91,-13.41),
			Vector3(s*6.31,17.71,-11.17),.91,RASPBERRY)


func _mimic() -> void:
	# A genuine rear hinge exposes the velvety interior and both rows of fangs.
	for s in [-1.0,1.0]:
		for k in [-1.0,1.0]:
			var p := Vector3(s*4.114,3.41,k*3.526)
			joint(W.FOOT,p)
			box(p.x,2.339,p.z,2.944,3.971,3.261,MUREX)
			slab(p.x,1.056,p.z+0.672,4.233,2.103,4.947,0.936,GRAPE)
			for digit in [-1,0,1]:
				box(p.x+digit*1.163,0.717,p.z+2.821,0.922,1.148,1.663,IVORY,0,Vector3(9,0,0))
	joint(J.BODY)
	slab(0,6.456,0,13.273,6.739,10.367,1.133,WALNUT)
	for i in 3:
		box(0,4.517+i*1.614,0,13.414,1.519,10.516,CINNAMON if i!=1 else CARAMEL)
	for y in [3.723,8.761]:
		slab(0,y,0,14.132,1.161,11.223,1.344,GOLD,BR)
	for side in [-1.0,1.0]:
		box(4.487*side,6.287,0,1.547,6.571,11.267,OCHRE,BR)
		box(4.478*side,6.352,5.83,0.71,5.894,0.653,HONEY,BR)
		for y in [4.321,7.647]:
			_rivet(4.484*side,y,6.112,0.856,APRICOT)
		push(Vector3(side*6.797,6.28,0),Vector3(0,90*side,0))
		ring(0,0,0.202,1.579,0.543,0.641,GOLD,BR)
		box(0,1.19,0.158,1.382,1.162,1.139,HELIO,BR)
		pop()
	mask(0,6.808,5.643,4.493,4.117,1.283,0.966,GOLD,BR)
	box(0,7.286,6.336,1.459,1.346,0.513,COFFEE)
	box(0,6.187,6.36,0.756,1.384,0.537,COFFEE)
	slab(0,9.194,-0.318,12.038,1.032,9.146,0.949,WINE)
	for i in range(-3,4):
		var x := i*1.717
		var h:=2.71 if absi(i)==2 else 1.87
		taper(x,9.71+h*.5,4.71,Vector2(1.61,1.74),Vector2(.17,.24),h,PEARL,BONE)
	for j in 7:
		var a := j*2.354
		box(cos(a)*3.444,9.646+j*0.184,sin(a)*2.454-1.191,2.822,0.757,2.612,
			HELIO if j%2 else HONEY,BR,Vector3(11,j*47,3))
	joint(W.TONGUE,Vector3(0,10.066,1.813))
	strip([Vector3(0,9.619,0),Vector3(0.343,11.433,3.056),
		Vector3(1.127,11.731,6.172),Vector3(1.688,11.391,8.369),
		Vector3(1.691,9.703,10.283),Vector3(1.676,8.981,11.073)],2.716,1.243,RASPBERRY,0,0.644)
	box(1.701,9.079,11.059,1.893,1.119,1.385,FUCHSIA)
	joint(W.LID,Vector3(0,9.376,-5.163))
	slab(0,10.989,0,14.131,2.538,11.211,1.38,WALNUT)
	slab(0,9.849,0,14.211,0.829,11.398,1.173,GOLD,BR)
	slab(0,9.327,-0.158,11.751,0.876,8.612,0.819,WINE)
	for i in range(-3,4):
		var x := i*1.711+0.363
		var h := 1.617+absf(i)*0.329
		taper(x,9.44-h*.61,4.61,Vector2(.17,.21),Vector2(1.57,1.41),h*1.31,IVORY,BONE)
	for i in range(-3,4):
		var h := 14.548-0.383*i*i
		box(0,h-1.194,i*1.442,13.012,3.164,1.47,CINNAMON if i%2 else CARAMEL)
		for s in [-1.0,1.0]:
			box(4.514*s,h-0.582,i*1.442,1.873,2.843,1.507,GOLD,BR)
			box(4.517*s,h+0.917,i*1.442,0.761,0.446,0.714,HONEY,BR,Vector3(0,45,0))
	for s in [-1.0,1.0]:
		box(s*3.149,12.059,5.628,4.697,2.426,1.184,COFFEE)
		box(s*2.855,12.123,6.313,2.882,1.594,0.673,HONEY,HOT)
		box(s*2.622,12.138,6.681,0.716,1.664,0.284,TAR)
		box(s*2.842,13.206,6.763,5.187,1.072,1.149,WALNUT,0,Vector3(0,0,s*22))

func _navigator() -> void:
	# A lost navigator in a double-breasted sailor's coat. The trailing tail
	# curls backwards in stepped tufts, almost transparent at the end.
	joint(J.BODY)
	slab(0,11.846,-0.884,8.073,6.939,7.648,1.891,DEPTHS)
	slab(0,9.058,-0.934,9.261,2.133,8.471,1.983,SEA,GEM)
	slab(0,8.018,-1.213,7.473,1.171,7.446,1.854,REEF,GEM)
	for i in range(-2,3):
		var p := Vector3(i*1.527,8.971,-1.221)
		joint(W.WAKE,p)
		push(p,Vector3(-7,-i*12,0))
		var depth := absf(i)*0.713
		box(0,-1.376,-0.219,2.257,3.863,5.267,REEF,GEM)
		box(0,-3.061,-2.844,2.083,3.427,5.253,MINT,GEM,Vector3(21,0,0))
		box(0,-3.964,-6.39,1.617,2.283,4.681,SKY,GEM,Vector3(2,0,0))
		box(0,-3.122,-8.968,1.163,1.878,2.877,CYAN,LIT,Vector3(32,0,0))
		box(0,-1.617+depth,-10.026,0.944,1.428,1.581,MINT,LIT)
		pop()
	joint(J.BODY)
	for s in [-1,1]:
		box(s*1.983,13.234,2.491,1.837,5.337,1.023,SKY,FABRIC,Vector3(0,0,-s*37))
		box(s*1.821,10.263,2.892,0.871,0.843,0.791,HELIO,BR)
	box(0,11.83,3.431,2.328,2.229,1.48,RASPBERRY,FABRIC,Vector3(0,0,42))
	joint(W.TIE,Vector3(-3.416,13.317,-3.469))
	strip([Vector3(-1.677,14.476,-2.441),Vector3(-4.719,13.639,-4.216),Vector3(-8.129,11.173,-6.277),
		Vector3(-9.686,11.776,-9.871)],1.391,2.716,RASPBERRY,FABRIC,0.731)
	joint(J.BODY)
	push(Vector3(0,18.161,0),Vector3(-16,0,3))
	slab(0,0,0,11.264,7.539,9.737,2.334,SEA,GEM)
	slab(0,-2.734,0.268,9.721,4.629,9.154,2.224,REEF,GEM)
	mask(0,-0.097,4.478,9.741,6.883,2.424,1.763,DEPTHS)
	mask(0,-0.156,5.45,8.757,5.841,1.209,1.424,NAVY,COSMOS)
	for s: float in [-1,1]:
		joint(J.EYE,Vector3(2.073*s,0.419,5.988))
		mask(2.166*s,0.427,6.179,1.381,3.051,0.829,0.472,MINT,LIT)
		box(1.964*s,0.979,6.514,0.776,0.987,0.586,SNOW)
		joint(J.BODY)
		box(3.374*s,-1.272,6.246,0.893,0.511,0.446,REEF,LIT)
	slab(0,3.312,-0.312,11.257,2.684,10.121,2.457,NAVY)
	slab(0,4.734,-0.542,13.94,1.477,12.132,2.807,IVORY)
	slab(0,5.841,-0.738,12.011,1.618,11.221,2.304,SNOW)
	slab(0,6.862,-0.769,9.583,1.481,8.436,2.217,FOG)
	mask(0,4.387,5.364,5.121,4.981,1.264,0.778,NAVY)
	motif([".###.","..#..",".###.","..#..","#.#.#",".###."],Vector3(0,4.352,6.103),0.647,0.533,HONEY,BR)
	pop()
	joint(J.HAND_L,Vector3(-3.523,12.518,0))
	link(Vector3(-3.189,13.832,0),Vector3(-6.468,10.834,1.922),2.761,2.449,BAY)
	box(-6.631,10.469,2.319,2.559,2.878,2.721,MINT,GEM)
	joint(W.LENS,Vector3(4.773,16.317,5.179))
	link(Vector3(4.171,13.116,0.117),Vector3(6.088,14.674,4.962),3.077,2.982,BAY)
	box(6.119,14.836,5.333,2.183,3.061,2.261,REEF,GEM)
	push(Vector3(5.826,16.576,5.339),Vector3(-7,22,0))
	push(Vector3.ZERO,Vector3(90,0,0))
	casing(-1.11,3.11,1.11,1.47,.76,OCHRE,BR,8)
	casing(2.94,6.31,1.47,2.11,.87,BAY,0,8)
	casing(6.11,6.97,2.11,2.27,.67,HELIO,BR,8)
	pop()
	mask(0,0,6.61,2.87,2.87,.57,.61,CYAN,GEM)
	box(-.57,.57,6.91,.81,.37,.21,SNOW,LIT)
	pop()

func _nautilus() -> void:
	# The last spiral chamber is open to the sky. Smaller conches accompany
	# the pearl ship, each trailing its own pair of tiny tentacles.
	joint(J.BODY)
	slab(0,11.531,0,12.691,8.619,10.391,3.19,MUREX)
	slab(0,8.816,0.237,11.539,6.441,10.367,2.491,GRAPE)
	slab(0,7.144,0.326,9.633,4.208,9.019,1.879,FUCHSIA)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		joint(W.FLIPPER,Vector3(0,6.96,3.51))
		var lean := 2.127*sin(i*1.674)
		plume([Vector3(0,7.873,3.117),Vector3(0,4.62,4.551),Vector3(.667,2.751,5.276),
			Vector3(1.476,1.962,7.447),Vector3(2.018,2.827,8.887+lean*.391)],
			[Vector2(2.61,2.77),Vector2(2.31,2.31),Vector2(1.83,1.77),Vector2(1.34,1.47),Vector2(.71,.84)],
			[MUREX,GRAPE,GRAPE,MINT],0,Vector3.RIGHT)
		box(1.411,2.258,7.872,1.089,1.372,2.122,MILK)
		box(2.026,3.016,8.946+lean*0.391,1.489,1.661,1.427,SKY,GEM)
		pop()
	joint(J.BODY)
	push(Vector3(0,10.667,5.028),Vector3(-22,0,0))
	mask(0,0,0,10.247,6.97,2.571,1.694,IVORY)
	mask(0,0.263,1.021,9.269,5.726,1.872,1.571,MUREX)
	for s: float in [-1,1]:
		joint(J.EYE,Vector3(s*2.471,0.328,1.781))
		box(s*2.475,0.568,2.234,2.252,2.134,0.784,MINT,LIT)
		box(s*2.73,0.779,2.682,0.881,0.903,0.239,SNOW)
		box(s*2.274,0.586,2.786,0.497,1.434,0.442,NAVY)
		joint(J.BODY)
		box(s*2.547,1.787,2.661,3.628,0.917,0.972,IVORY,0,Vector3(0,0,s*24))
	box(0,-0.939,2.233,1.686,1.866,1.694,HELIO,BR,Vector3(0,0,45))
	pop()
	push(Vector3(0,18.427,-1.99),Vector3(-12,0,7))
	joint(W.NAUTILUS,Vector3.ZERO)
	mask(0,0,-0.512,16.672,16.746,9.972,4.16,NAVY,COSMOS)
	mask(0,0,3.224,14.094,13.871,4.377,3.47,INDIGO,COSMOS)
	for i in 19:
		var a := 360.0*i/19.0
		push(Vector3.ZERO,Vector3(0,0,a))
		box(0,7.922,-0.391,2.847,1.914,8.888,GRAPE if i%3 else MUREX)
		box(0,8.198,0.371,1.019,2.117,9.629,HELIO if i%3==1 else PERIWINKLE,BR)
		box(0,7.811,4.759,1.672,1.867,1.646,IVORY,BR,Vector3(0,0,45))
		if i%4==0:
			box(0,9.481,-1.67,1.848,3.921,1.979,HONEY,BR)
			box(0,11.491,-1.67,1.311,2.173,1.576,CYAN,LIT)
		pop()
	var prev := Vector3(-1.163,0.118,6.116)
	for i in 27:
		var a := i*0.356+PI
		var r := 1.08+i*0.211
		var p := Vector3(cos(a)*r,sin(a)*r,6.081-i*0.021)
		link(prev,p,1.148,1.038,HONEY if i%3==1 else GOLD,BR)
		if i%4==2:
			box(p.x,p.y,p.z+0.562,0.891,0.926,0.862,MINT,LIT,Vector3(0,0,45))
		prev = p
	box(0,0,6.878,1.929,1.983,1.93,SNOW,GEM,Vector3(0,0,45))
	pop()
	for s: float in [-1,1]:
		joint(W.SATELLITE,Vector3(0,0,0))
		push(Vector3(10.727*s,10.291,-0.983),Vector3(-16,0,s*17))
		mask(0,0,0,4.686,5.323,4.192,1.149,AZURE)
		ring(0,0.45,2.096,1.736,0.714,0.892,APRICOT,BR)
		box(0,0.391,2.681,1.392,1.416,0.997,MINT,LIT,Vector3(0,0,45))
		for j in [-1,1]:
			box(j*0.748,-2.795,0.179,0.817,2.283,1.331,FUCHSIA,0,Vector3(-3,0,j*16))
		pop()

func _captain() -> void:
	_boots(1.537)
	joint(J.BODY)
	slab(0,11.107,-0.923,15.622,8.926,11.717,3.194,MUREX,FABRIC)
	slab(0,14.77,0,14.257,7.791,11.694,2.553,GOBLIN)
	slab(0,12.537,1.549,13.917,5.047,10.713,2.592,PEA)
	slab(0,16.791,-0.367,15.627,3.538,11.549,2.341,MILK,FABRIC)
	box(0,12.013,6.979,1.041,1.243,0.777,SWAMP)
	box(2.612,12.896,6.944,1.311,2.671,0.336,CARAMEL,0,Vector3(0,0,37))
	box(2.554,12.933,7.213,1.149,2.531,0.377,CARAMEL,0,Vector3(0,0,-39))
	for s: float in [-1,1]:
		joint(W.COAT,Vector3(s*7.011,16.091,0))
		push(Vector3(7.115*s,12.156,-0.168),Vector3(0,0,13*s))
		box(0,0,0,4.919,13.12,10.431,MUREX,FABRIC)
		box(0,0,4.424,5.241,13.753,3.352,GRAPE,FABRIC)
		box(-2.231*s,0,5.934,1.187,13.573,1.241,GOLD,BR)
		for j in range(-1,2):
			box(-0.612*s,2.611+j*3.216,6.137,2.127,1.034,1.214,HELIO,BR)
			_rivet(0.456*s,2.593+j*3.215,6.821,0.889,HONEY)
		box(0,-6.517,0.643,5.132,1.257,11.391,HELIO,BR)
		pop()
		joint(J.BODY)
		box(8.144*s,17.128,-0.216,6.079,3.373,8.146,MUREX)
		slab(8.376*s,18.148,0,6.269,2.058,8.084,1.425,BRONZE,BR)
		slab(8.377*s,19.259,0,5.526,0.869,7.173,1.14,HONEY,BR)
		for i in range(-2,3):
			box(8.292*s+i,17.358,3.749,0.787,2.156,0.934,HELIO,BR,Vector3(-19,0,i*6))
	box(0,9.28,5.753,11.873,3.774,3.149,WALNUT)
	box(0,9.306,7.574,5.557,4.473,1.113,HELIO,BR)
	box(0,9.241,8.175,3.786,2.637,0.79,BOOT)
	box(-0.827,9.243,8.782,2.341,0.741,0.527,HONEY,BR)
	box(0,14.001,6.577,1.971,12.677,1.041,CINNAMON,0,Vector3(0,0,-49))
	box(3.119,16.261,7.183,2.476,3.031,0.731,HELIO,BR,Vector3(0,0,-46))
	box(3.041,16.154,7.568,1.481,2.117,0.611,BOOT,0,Vector3(0,0,-46))
	# A locked coffer riding high behind the aubergine overcoat.
	push(Vector3(0,16.064,-6.812),Vector3(-7,0,0))
	slab(0,0,0,16.832,13.571,7.437,1.169,WALNUT)
	for i in range(-3,4):
		box(0,i*1.866,-3.571,16.189,1.671,0.923,CINNAMON if i%2 else WOOD)
	for s in [-1.0,1.0]:
		box(6.212*s,0,0,1.474,14.816,8.833,HELIO,BR)
		box(0,5.834*s,0,17.239,1.473,8.497,BRONZE,BR)
	box(0,1.625,-4.127,3.983,3.882,1.316,GOLD,BR)
	box(0,1.609,-5.017,2.021,1.968,1.137,RASPBERRY,GEM,Vector3(0,0,45))
	pop()
	_captain_face()
	_hook()

func _captain_face() -> void:
	joint(J.BODY)
	slab(0,19.512,0,15.877,4.253,11.471,2.973,NAVY,FABRIC)
	for i in range(-4,5):
		box(i*1.726,18.394+absf(i)*0.417,5.073-absf(i)*0.443,2.261,4.671,3.327,
			INDIGO if i%2 else NAVY,FABRIC,Vector3(-22,0,i*8))
	push(Vector3(0,22.933,0.543),Vector3(-19,0,-4))
	slab(0,-0.416,0,13.127,7.381,10.439,2.127,PEA)
	mask(0,0,4.148,11.328,8.062,2.528,1.63,GOBLIN)
	mask(0,-1.322,5.441,8.931,4.316,1.142,1.047,SWAMP)
	mask(0,-1.461,5.983,8.136,3.571,1.097,0.923,WINE)
	box(0.478,-2.354,6.491,4.717,1.214,0.72,VERMILION_ROSE)
	for j in range(-2,3):
		box(1.123*j,-0.302,6.493,1.019,1.411,0.684,IVORY)
	for s: float in [-1,1]:
		_ears(Vector3(5.851*s,0.358,1.046),s,1.163,s>0)
		box(3.438*s,-1.562,6.736,1.148,2.557,1.039,PEARL,0,Vector3(-9,0,s*17))
		box(3.182*s,-0.388,6.917,0.617,1.112,0.783,MILK,0,Vector3(-6,0,s*16))
	joint(J.EYE,Vector3(-2.472,1.877,5.564))
	box(-2.703,1.576,5.722,3.881,2.651,1.424,IVORY)
	box(-2.396,1.479,6.529,1.634,2.237,0.778,BOOT)
	box(-2.38,1.467,6.934,1.128,1.963,0.539,TAR)
	box(-2.037,1.791,7.119,0.591,0.693,0.414,SNOW,GEM)
	joint(J.BODY)
	box(-2.756,3.127,6.311,5.117,1.065,1.144,COFFEE,0,Vector3(0,0,-22))
	mask(2.032,1.898,6.213,4.373,3.673,1.033,0.986,TAR)
	box(2.531,2.519,5.891,6.743,0.791,0.969,BOOT,0,Vector3(0,0,-17))
	box(4.981,1.727,3.891,0.852,0.877,6.743,TAR,0,Vector3(0,-15,0))
	_rivet(2.216,1.986,6.819,1.441,GOLD)
	# A black tricorne, its gilded crest following a symmetric wave.
	slab(0,5.567,-0.754,14.869,4.096,11.567,3.137,COFFEE)
	slab(0,7.537,-0.463,10.927,2.657,9.897,2.476,BOOT)
	for i in range(-8,9):
		var h := 2.393+4.484*exp(-pow(absf(i)*0.276,2.0))+maxf(0,absf(i)-5.17)*0.557
		var p := absf(i)*0.501
		box(i*1.326,3.932+h*0.5,4.437-p,1.389,h,3.241,COFFEE)
		box(i*1.326,4.15+h,4.648-p,1.384,0.869,3.287,HELIO,BR)
		box(i*1.328,4.271,0.109,1.382,1.491,10.433-absf(i)*0.661,BOOT)
	motif(SKULL,Vector3(0,7.244,6.226),0.867,0.571,SNOW)
	joint(W.FEATHER,Vector3(4.768,7.197,1.632))
	for i in 9:
		var a := i*0.276
		box(4.829+i*1.007,7.327+3.784*sin(a),1.362-0.548*i,1.189,2.991+sin(a)*0.731,
			1.673,VERMILION_ROSE if i%3 else RASPBERRY,FABRIC,Vector3(-14,0,-i*3.63))
		box(4.847+i*1.016,6.268+3.788*sin(a),1.824-0.548*i,1.231,1.144,1.094,WINE)
	pop()

func _hook() -> void:
	joint(W.HOOK,Vector3(-8.183,15.432,1.448))
	strip([Vector3(-7.761,15.517,1.477),Vector3(-10.383,13.768,2.211),
		Vector3(-12.019,15.073,6.313)],5.227,5.737,GRAPE,FABRIC)
	mask(-12.037,15.694,7.339,6.671,6.131,4.223,1.433,STEEL,FE)
	box(-12.033,18.547,7.377,5.091,1.366,3.774,HELIO,BR)
	for s in [-1,1]:
		_rivet(-12.028+s*1.867,16.168,9.511,1.144,HONEY)
	plume([Vector3(-12.282,18.546,7.473),Vector3(-14.31,21.21,7.11),Vector3(-14.14,24.11,7.14),
		Vector3(-11.81,25.74,7.61),Vector3(-9.47,24.11,7.77),Vector3(-10.61,21.61,7.74)],
		[Vector2(2.41,2.27),Vector2(1.97,2.01),Vector2(1.57,1.87),Vector2(1.33,1.34),Vector2(1.07,1.21),
			Vector2(.14,.21)],[CHROME,CHROME,PEARL,CHROME,IVORY],FE)
	for i in 3:
		box(-12.113-i*0.351,18.816+i*0.647,7.463,2.369,0.423,2.334,HELIO if i%2 else HONEY,BR,Vector3(0,0,31))
	joint(J.HAND_R,Vector3(8.042,15.874,0))
	link(Vector3(7.778,15.839,-0.304),Vector3(11.916,12.344,3.571),5.173,5.943,GRAPE,FABRIC)
	slab(11.384,12.296,4.627,5.768,5.943,4.513,0.939,BOOT)
	slab(11.146,11.788,6.331,5.519,5.463,4.023,0.862,GOBLIN)
	for j in range(-1,2):
		box(11.353,11.639+j*1.417,8.063,4.312,1.273,1.653,PEA)
	box(9.336,12.943,8.776,1.74,3.541,1.991,LIME,0,Vector3(0,0,-39))

func _time_dragon() -> void:
	joint(W.PEARL,LODESTAR)
	tip(LODESTAR)
	_coil()
	_great_clock()
	_lodestar()
	_talons()
	_dragon_head()
	joint(W.ORRERY,HALO_CENTRE)
	tip(HALO_CENTRE)

func _coil() -> void:
	# Transport the transverse axes along the curve. A separate belly axis
	# controls the sweep of the lapis scales without a frame flip at the bend.
	var centreline := Curve3D.new()
	centreline.bake_interval = 0.469
	var spine := PackedVector3Array([
		HEAD_CENTRE,Vector3(10.197,55.186,4.261),Vector3(22.843,50.391,1.739),
		Vector3(27.464,41.962,3.614),Vector3(22.21,32.671,8.674),
		Vector3(9.246,26.284,11.784),Vector3(-2.925,21.428,12.402),
		Vector3(-10.617,14.403,7.906),Vector3(-9.932,10.433,-3.843),
		Vector3(2.476,9.571,-9.383),Vector3(17.726,10.172,-9.294),
		Vector3(33.732,12.128,-14.721),Vector3(42.613,17.179,-12.289),
		Vector3(45.881,22.771,-4.246),Vector3(48.371,25.931,4.372)
	])
	for i in spine.size():
		var p := spine[i]
		var a := spine[maxi(i-1,0)]
		var b := spine[mini(i+1,spine.size()-1)]
		var tangent := a.direction_to(b)
		centreline.add_point(p,-tangent*p.distance_to(a)*0.343,tangent*p.distance_to(b)*0.343)
	var n := 41
	var ds := centreline.get_baked_length()/float(n)
	var belly := Vector3(-0.47,0.11,1.0).normalized()
	var last_stars: Array[Vector3] = []
	for i in n:
		var t := (i+0.5)/n
		var p := centreline.sample_baked(ds*(i+0.5),true)
		var a := centreline.sample_baked(ds*i,true)
		var b := centreline.sample_baked(ds*(i+1),true)
		var tangent := a.direction_to(b)
		var desired := Vector3(-0.557,0.11,1.0).normalized()
		if t>0.463:
			desired = Vector3(0.127,0.842,0.467).normalized()
		belly = belly.lerp(desired,0.123)
		var right := belly.cross(tangent).normalized()
		belly = tangent.cross(right).normalized()
		var frame := Basis(right,belly,tangent)
		var radius := 8.679+1.251*sin(t*PI*2.017)-5.011*pow(t,4.477)
		var corner := maxf(0.0,1.0-a.direction_to(p).dot(p.direction_to(b)))
		var d := ds+0.932+radius*sqrt(2.0*corner)
		# For a bending body joint, the Y pivot is its arc coordinate in [0,1].
		# No rotation about the origin is applied to these joints.
		joint(W.SEGMENT,Vector3(0,t/STEP,0))
		_frames.push_back(_frame)
		_frame = Transform3D(frame,p)
		_vertebra(i,radius,d)
		pop()
		if i in [5,6,7,8,9,11,12,13,14,15,16,19,20,21,22,25,26,27,28,29,32,33,34,35,37,38,39]:
			joint(W.EMBER,Vector3(0,t/STEP,0))
			var angle := deg_to_rad(75.28+13.117*sin(i*1.814))
			var next: Array[Vector3] = []
			for j in 2:
				var side := 1 if j==0 else -1
				var heading := Vector3(side*sin(angle),cos(angle),0)
				var mark := p+frame*heading*radius*1.195
				if not last_stars.is_empty():
					_star_thread(mark,last_stars[j],t-1.0/n)
				if i%2==1 or i in [6,16,28,34]:
					_frames.push_back(_frame)
					_frame = Transform3D(frame*Basis(Vector3.BACK,-side*angle),mark)
					_chart_star(0,0,0,0.918 if i%3 else 0.672)
					pop()
				next.append(mark)
			last_stars = next
		else:
			last_stars = []
	joint(W.TAIL,spine[-1])
	# The comet follows the last bend and fans out into a luminous tail.
	for j in range(-2,3):
		var p := spine[-1]+Vector3(j*0.641,j*0.772,0)
		var mid := p+Vector3(2.118+j*0.648,3.197-j*0.891,5.173)
		var tip_pos := p+Vector3(0.941+j*1.817,13.336-absf(j)*2.021,8.927+j*0.853)
		var strand: Array[Vector3] = [p,p+Vector3(0.747+j*0.652,0.981,2.817),mid,
			mid+Vector3(-0.269,3.649,2.741),tip_pos]
		strip(strand,3.139,2.811,ICE if j%2 else SKY,FABRIC,0.35)
		if j%2==0:
			var glint := Vector3(0.761,0.572,0.941)
			strip([strand[1]+glint,mid+glint,strand[3]+glint,tip_pos],1.517,1.826,MINT,GEM,0.409)
		box(tip_pos.x,tip_pos.y,tip_pos.z,1.527,2.223,1.582,MINT,LIT,Vector3(7,0,19))

func _star_thread(a: Vector3,b: Vector3,u: float) -> void:
	# A rigid thread would pull free when the two scales are out of phase.
	# Assign its far four corners to the other scale's place on the spine.
	var first := _pos.size()
	link(a.lerp(b,-0.061),b.lerp(a,-0.061),0.389,0.447,MINT,LIT)
	for k in range(first,_pos.size()):
		if (_pos[k]-(a+b)*0.5*STEP).dot(b-a)>0.0:
			_tags[k] = Vector2(W.EMBER,u)

func _vertebra(index: int, r: float, d: float) -> void:
	var band := index in [4,10,17,23,30,36,40]
	var dark := VELVET if index%2 else INDIGO_NIGHT
	mask(0,0,0,1.906*r,1.879*r,d,r*0.481,dark)
	# Glowing jade and opal ventral plates, with a narrow bronze edge.
	if band:
		ring(0,0,0,r*1.031,r*0.244,d*0.671,BRONZE,BR,10)
		ring(0,0,0,r*1.131,r*0.163,d*0.328,HONEY,BR,10)
	else:
		for k in range(2,9):
			var ang := 36*k + (2.78 if index%2 else -2.78)
			var c := dark.lerp(LAPIS,0.19+0.348*(0.5+0.5*sin(index*2.77+k*3.69)))
			push(Vector3.ZERO,Vector3(0,0,ang))
			box(0,0.912*r,0.116,r*0.664,r*0.312,d*1.074,c,0,Vector3(-6,0,0))
			box(0,r*1.032,d*0.167,r*0.419,r*0.167,d*0.584,
				NEPTUNE if (k+index*3)%7==0 else c.lightened(0.071))
			if k==5 and index<36:
				box(0,r*1.136,d*0.231,r*0.271,r*0.472,d*0.913,
					PERIWINKLE if index%3 else SKY,0,Vector3(31,0,0))
			pop()
	box(0,r*0.879,-0.021,r*0.857,r*0.343,d*0.929,SEA,GEM)
	box(0,r*1.023,0.067,r*0.728,r*0.172,d*0.823,MINT if index%2 else REEF,GEM)
	box(-r*0.049,r*1.111,0.097,r*0.173,r*0.045,d*0.713,OPAL,LIT if index%5==1 else GEM)
	for side: float in [-1,1]:
		push(Vector3.ZERO,Vector3(0,0,side*31))
		box(0,r*0.904,0,r*0.482,r*0.308,d*0.929,REEF if index%2 else SEA,GEM)
		box(-r*0.128*side,r*1.059,0,r*0.191,r*0.173,d*0.987,HONEY if band else BRONZE,BR)
		if index%3==1:
			box(-r*0.158*side,r*1.16,0,r*0.236,r*0.268,d*0.442,APRICOT,BR,Vector3(0,41,0))
		pop()

func _chart_star(x: float,y: float,z: float,s: float) -> void:
	box(x,y,z,0.504*s,0.628,3.731*s,MINT,LIT)
	box(x,y+0.024,z,2.928*s,0.601,0.549*s,MINT,LIT)
	box(x,y+0.182,z,1.241*s,0.887,1.271*s,SNOW,LIT,Vector3(0,41,0))

func _great_clock() -> void:
	# The wheel turns behind the dragon. The two trains of teeth have
	# different pitches, with a star marking each quarter-hour.
	joint(W.WHEEL,HALO_CENTRE)
	push(HALO_CENTRE)
	for i in 48:
		push(Vector3.ZERO,Vector3(0,0,7.5*i))
		box(0,28.417,0,3.974,3.481,3.078,BRONZE,BR)
		box(0,29.652,0.424,4.011,1.396,3.741,HELIO,BR)
		box(0,26.583,0.683,3.588,1.097,3.181,HONEY,BR)
		if i%2==0:
			box(0,31.62,0,3.363,4.887,3.926,GOLD,BR)
			box(0,32.197,1.986,1.914,2.198,0.553,HONEY,BR)
		box(0,25.112,0.211,0.777,3.278 if i%4==0 else 1.863,1.617,APRICOT,BR)
		if i%6==0:
			box(0,14.84,-0.719,2.179,23.997,1.668,BRONZE,BR)
			box(0,14.072,0.109,1.176,22.611,0.683,HONEY,BR)
			box(0,25.862,1.512,3.092,3.204,2.401,HELIO,BR,Vector3(0,0,45))
			box(0,25.903,2.714,1.851,1.826,1.321,MINT,GEM,Vector3(0,0,45))
		pop()
	pop()
	joint(W.ORRERY,HALO_CENTRE)
	push(HALO_CENTRE)
	ring(0,0,0,18.946,0.816,0.931,HONEY,BR,24)
	ring(0,0,0,7.443,1.221,2.117,HELIO,BR,14)
	mask(0,0,-0.486,12.884,12.792,3.297,3.544,INDIGO,COSMOS)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,60*i))
		box(0,4.017,1.748,1.327,7.547,1.599,HONEY,BR)
		box(0,7.473,1.814,2.172,2.173,1.672,APRICOT,BR,Vector3(0,0,45))
		pop()
	box(0,0,1.991,4.173,4.117,2.773,OPAL,LIT,Vector3(0,0,45))
	for signum in [-1,1]:
		box(8.719*signum,8.719,0.076,2.437,2.437,2.437,MINT,GEM,Vector3(0,0,45))
	# The counter-rotating rear dial stays visible when the monster rounds a bend.
	ring(0,0,-2.351,7.177,1.528,2.591,BRONZE,BR,18)
	ring(0,0,-3.853,6.573,0.734,1.447,APRICOT,BR,18)
	mask(0,0,-2.817,13.037,13.036,1.978,3.418,VELVET)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,30*i))
		box(0,8.617,-2.644,1.174,2.778,1.479,HELIO,BR)
		box(0,4.847,-3.713,0.613,1.493,0.741,HONEY,BR)
		box(0,18.883,-0.574,1.617,1.619,1.718,APRICOT,BR,Vector3(0,0,45))
		pop()
	pop()
	joint(W.STAR,HALO_CENTRE)
	push(HALO_CENTRE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,0,i*90))
		box(0,4.839,-4.123,1.173,8.316,0.962,HELIO,BR)
		box(0,9.317,-4.174,1.923,1.923,0.917,HONEY,BR,Vector3(0,0,45))
		if i%2==0:
			box(0,12.172,-4.121,0.837,6.942,0.563,APRICOT,BR)
		pop()
	box(0,0,-4.266,4.138,4.117,2.174,HELIO,BR,Vector3(0,0,45))
	box(0,0,-5.431,2.717,2.719,1.736,MINT,GEM,Vector3(0,0,45))
	pop()

func _lodestar() -> void:
	joint(W.PEARL,LODESTAR)
	push(LODESTAR)
	mask(0,0,0,5.291,5.296,3.912,1.373,LEMON,HOT)
	slab(0,0,0,4.274,3.919,5.876,1.249,HELIO,LIT)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,i*30))
		box(0,3.479,0,0.543,3.847 if i%2 else 5.449,0.576,LEMON,LIT)
		box(0,2.178,0,1.144,3.851,1.216,GOLD,LIT)
		pop()
	pop()
	joint(W.HALO,LODESTAR)
	push(LODESTAR)
	# A rotating chapter ring and four cardinal stars frame the core.
	ring(0,0,0,8.08,.79,.93,BRONZE,BR,24)
	for j in 12:
		push(Vector3.ZERO,Vector3(0,0,j*30))
		if j%3==0:
			box(0,8.16,0,3.44,3.43,1.48,LAPIS,GEM,Vector3(0,0,45))
			box(0,8.16,.97,2.36,2.32,1.14,OPAL,Finish.EYE,Vector3(0,0,45))
		else:
			box(0,7.91,0,.83,2.12,1.19,HONEY,BR)
		pop()
	pop()

func _talons() -> void:
	# Two independent serpentine forearms frame the spinning pearl. Each
	# curved claw has a gilded knuckle, two bony joints and an ivory tip.
	for s: float in [-1,1]:
		var root := Vector3(-1.617,23.574,8.764) if s<0 else Vector3(23.749,39.123,8.021)
		var elbow := Vector3(-35.126,25.772,18.939) if s<0 else Vector3(29.167,34.779,24.947)
		var wrist := LODESTAR+Vector3(s*18.367,-0.739,-0.526)
		joint(W.PAW,root)
		for k in 2:
			var a := root if k==0 else elbow
			var b := elbow if k==0 else wrist
			var len := a.distance_to(b)
			along(a,b)
			mask(0,0,0,9.793,8.561,len+4.113,2.265,INDIGO_NIGHT)
			for j in 5:
				push(Vector3(0,0,len*(j*0.251-0.503)),Vector3(0,0,j*17))
				mask(0,0,0,10.126,9.714,len*0.26,2.157,
					INDIGO if j%2==0 else VELVET)
				if j in [1,4]:
					ring(0,0,0,5.282,1.228,1.859,HELIO,BR,8)
					ring(0,0,0.619,5.878,0.578,0.527,APRICOT,BR,8)
				else:
					box(0,4.896,0,3.682,1.637,len*0.249,LAPIS)
					box(0,5.711,0,1.337,0.912,1.373,GOLD,BR,Vector3(0,45,0))
				pop()
			push(Vector3.ZERO,Vector3(0,0,-s*61))
			var aster := Vector3(0,5.838,-0.169*len)
			for m in 4:
				var p := Vector3(sin(m*2.627+0.31)*1.726,5.691,(m*0.173-0.129)*len)
				link(aster,p,0.371,0.323,MINT,LIT)
				_chart_star(p.x,p.y,p.z,0.687 if m%2 else 0.487)
				aster = p
			pop()
			pop()
		push(wrist,Vector3(-13,0,s*5))
		mask(0,0,0,8.217,10.697,7.652,2.173,LAPIS)
		mask(0,0,3.056,7.012,8.137,3.422,2.067,VELVET)
		for j in [-1,0,1]:
			var high: bool = j>0
			var start := Vector3(-1.71*s,j*3.276,0.67)
			var knuckle := Vector3(-3.666*s,j*6.071,2.034)
			var mid := Vector3(-6.877*s,j*6.496,3.121)
			var toe := Vector3(-9.218*s,j*5.487,2.983)
			var end := Vector3(-10.773*s,j*3.267,2.529)
			if j==0:
				mid.y = 1.136
				mid.z = 6.173
				toe.y = 1.539
				toe.z = 5.977
				end = Vector3(-10.366*s,0.826,4.018)
			link(start,knuckle,3.572,3.761,BRONZE,BR)
			box(knuckle.x,knuckle.y,knuckle.z,3.653,3.63,3.274,HELIO,BR,Vector3(0,0,27*s))
			strip([knuckle,mid,toe,end],2.752,2.664,PEARL if high else IVORY,BONE,0.357)
			box(mid.x,mid.y,mid.z,2.597,2.461,2.357,SNOW,0,Vector3(13,0,s*18))
			box(end.x,end.y,end.z,0.662,1.228,0.916,APRICOT,BR,Vector3(0,0,s*32))
		pop()

func _dragon_head() -> void:
	joint(W.HEAD,HEAD_CENTRE)
	push(HEAD_CENTRE,Vector3(-6,-17,-3))
	# The broad bridge, narrow muzzle and hinged jaw are readable even when
	# the procession turns and the face is seen from the side.
	slab(0,1.346,-0.816,22.466,14.879,22.836,5.129,INDIGO_NIGHT)
	slab(0,5.147,0.773,20.926,11.026,20.238,4.819,INDIGO)
	slab(0,9.661,-0.722,14.426,5.113,15.047,3.561,LAPIS)
	slab(0,-2.231,5.32,18.741,8.997,18.538,4.128,VELVET)
	slab(0,0.248,12.391,12.718,6.071,13.682,2.917,LAPIS)
	slab(0,-1.594,13.963,14.979,4.637,13.279,2.723,ICE)
	slab(0,-3.414,13.781,14.192,2.063,13.147,2.761,IVORY)
	slab(0,-4.531,13.087,11.773,1.318,12.833,2.468,WINE)
	box(0,1.782,14.164,5.946,3.124,10.139,INDIGO,0,Vector3(23,0,0))
	for j in 5:
		var p := Vector3(0,1.417+j*0.781,16.642-j*1.577)
		box(0,p.y,p.z,5.729-j*0.331,2.837,3.109,
			LAPIS if j%2 else PERIWINKLE,0,Vector3(19,0,0))
		box(0,p.y+1.373,p.z,1.723,0.947,2.341,HELIO if j%2 else HONEY,BR,Vector3(21,0,0))
	slab(0,0.564,18.871,12.64,4.173,6.331,1.841,PERIWINKLE)
	slab(0,1.896,19.389,10.761,2.361,5.429,1.428,LAPIS)
	for s: float in [-1,1]:
		box(3.737*s,1.762,21.311,3.283,2.183,2.051,VELVET,0,Vector3(28,s*11,s*17))
		box(3.642*s,1.891,22.016,1.957,1.499,1.612,TAR,0,Vector3(29,s*8,s*14))
		box(3.619*s,2.836,21.359,2.973,0.612,1.272,LILAC,0,Vector3(23,0,s*17))
		box(5.411*s,-0.672,20.017,3.244,2.136,3.519,ICE,0,Vector3(13,14*s,9*s))
		_fang(Vector3(s*4.471,-4.357,17.768),4.316,1.817,true)
		for j in 4:
			_fang(Vector3(s*5.714,-4.209,8.364+j*2.164),1.631+0.263*j,1.387,true)
		_orbit_eye(s)
		_temple(s)
		_antler(s)
		_mane(s)
		_moustache(s)
	joint(W.HEAD,Vector3.ZERO)
	# The raised central scale carries a luminous star between the horns.
	push(Vector3(0,9.641,10.583),Vector3(-26,0,0))
	tip(Vector3(0,0,3.412))
	box(0,0,0,5.3,5.3,2.747,INDIGO_NIGHT,0,Vector3(0,0,45))
	box(0,0,1.441,4.243,4.243,1.683,GOLD,BR,Vector3(0,0,45))
	box(0,0,2.469,3.184,3.184,1.442,MINT,GEM,Vector3(0,0,45))
	box(0,0,3.172,0.63,4.037,0.511,SNOW,LIT)
	box(0,0,3.174,3.083,0.699,0.524,SNOW,LIT)
	pop()
	_jaws()
	pop()

func _fang(p: Vector3, length: float, width: float, down: bool) -> void:
	var d := -1.0 if down else 1.0
	plume([p,p+Vector3(0,d*length*.57,-.17),p+Vector3(-.23*signf(p.x),d*length*1.17,-.77)],
		[Vector2.ONE*width*1.17,Vector2.ONE*width*.81,Vector2(.17,.14)],[PEARL,SNOW],BONE)

func _jaws() -> void:
	joint(W.JAW,Vector3(0,-4.133,4.694))
	push(Vector3(0,-4.133,4.694),Vector3(19,0,0))
	slab(0,-3.866,6.031,12.91,4.719,16.683,2.93,LAPIS)
	slab(0,-4.127,9.632,12.036,3.461,15.939,2.797,ICE)
	slab(0,-2.772,9.821,11.71,2.596,15.911,2.443,MILK)
	slab(0,-1.441,9.851,10.038,1.716,12.214,1.857,WINE)
	slab(0,-0.779,11.043,7.648,1.192,9.142,2.166,VERMILION_ROSE)
	for s in [-1,1]:
		_fang(Vector3(3.619*s,-2.027,15.371),2.684,1.328,false)
		for j in 3:
			_fang(Vector3(5.137*s,-1.911,7.467+j*2.721),1.873,1.297,false)
	for i in range(-3,4):
		var p := Vector3(i*1.314,-4.893,14.421-absf(i)*0.917)
		var end := p+Vector3(i*0.669,-6.687+absf(i)*1.339,-1.441)
		strip([p,p+Vector3(i*0.348,-3.111,0.387),end],1.937,2.421,ICE,FABRIC,0.317)
	pop()

func _orbit_eye(s: float) -> void:
	joint(W.HEAD,Vector3.ZERO)
	push(Vector3(s*7.576,3.327,9.383),Vector3(-21,38*s,0))
	mask(0,0,-0.716,10.837,7.982,4.628,2.428,VELVET)
	mask(0,0,0.941,9.299,6.439,2.96,1.461,NAVY)
	mask(0,0.133,1.727,8.357,5.617,2.573,1.159,TAR)
	mask(0.111*s,0.188,2.946,6.961,4.318,1.477,1.149,SEA,GEM)
	mask(-0.209*s,0.141,3.456,5.681,3.744,1.278,0.984,MINT,LIT)
	box(-0.461*s,0.096,4.183,1.77,3.39,.83,DEPTHS)
	box(-1.016*s,0.764,4.578,1.286,1.053,0.739,SNOW,LIT)
	box(1.619*s,-0.676,4.231,0.849,0.941,0.624,SKY,GEM)
	box(0,2.013,4.104,10.692,1.561,1.843,VELVET,0,Vector3(0,0,21*s))
	box(0,-2.128,3.123,8.877,1.037,1.544,HONEY,BR,Vector3(0,0,s*4))
	strip([Vector3(-4.417*s,1.036,4.623),Vector3(-1.426*s,2.841,4.711),
		Vector3(2.376*s,3.871,3.937),Vector3(5.261*s,5.667,3.314),
		Vector3(8.537*s,7.621,1.517)],2.663,2.478,SNOW,FABRIC,0.398)
	strip([Vector3(-2.132*s,3.142,3.356),Vector3(0.173,5.289,3.141),
		Vector3(3.267*s,6.426,2.816),Vector3(4.827*s,8.771,1.168)],1.867,2.637,ICE,FABRIC,0.378)
	pop()

func _temple(s: float) -> void:
	joint(W.HEAD,Vector3.ZERO)
	# Head fins and little escapement wheels both point to the same cheek.
	for i in 3:
		var start := Vector3(9.091*s,6.327-i*0.536,2.314)
		strip([start,Vector3(15.6*s,7.816+i*0.886,-2.784),
			Vector3(20.668*s,10.573+i*1.456,-7.228)],3.263,3.477,
			LAPIS if i!=1 else INDIGO_NIGHT,0,0.439)
	strip([Vector3(9.993*s,6.732,2.739),Vector3(16.382*s,8.777,-1.913),
		Vector3(19.868*s,11.521,-5.746)],1.972,1.693,BRONZE,BR,0.366)
	var p := Vector3(s*12.241,3.748,4.337)
	joint(W.FIN,p)
	push(p,Vector3(-13,57*s,0))
	mask(0,0,0,8.358,8.386,2.301,2.451,NAVY)
	ring(0,0,0.936,4.513,1.081,1.734,HELIO,BR,13)
	ring(0,0,1.924,3.643,0.567,1.138,HONEY,BR,13)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,i*30))
		box(0,5.044,1.16,1.134,2.011,1.543,APRICOT,BR)
		if i%2==0:
			box(0,2.074,1.311,0.773,3.749,0.918,GOLD,BR)
		pop()
	box(0,0,1.634,2.674,2.671,1.936,HELIO,BR,Vector3(0,0,45))
	box(0,0,2.762,1.647,1.648,0.936,OPAL,GEM,Vector3(0,0,45))
	pop()

func _antler(s: float) -> void:
	joint(W.HEAD,Vector3.ZERO)
	var points: Array[Vector3] = [
		Vector3(s*5.079,8.141,1.133),Vector3(s*7.431,13.497,-0.118),
		Vector3(s*8.178,17.857,-4.791),Vector3(s*11.114,20.511,-7.216),
		Vector3(s*12.517,24.238,-9.854),Vector3(s*14.926,27.738,-10.261)
	]
	plume(points,[Vector2(4.47,4.11),Vector2(3.81,3.61),Vector2(3.17,3.24),Vector2(2.71,2.91),
		Vector2(1.91,1.87),Vector2(.31,.41)],[BRONZE,HELIO,BRONZE,HONEY],BR,Vector3.RIGHT)
	for j in range(1,points.size()):
		var a := points[j-1]+Vector3(0.046,0.683,0.926)
		var b := points[j]+Vector3(0,0.597,0.816)
		link(a,b,1.692-j*0.139,1.426-j*0.161,HONEY,BR)
		box(b.x,b.y,b.z,2.461-j*0.237,2.412-j*0.229,2.287-j*0.212,HELIO,BR,Vector3(0,j*13,39*s))
	strip([points[1],Vector3(4.836*s,16.671,2.177),Vector3(3.944*s,21.379,0.613),
		Vector3(4.417*s,24.819,1.279)],2.139,2.054,GOLD,BR,0.281)
	strip([points[2],Vector3(13.276*s,18.264,-4.342),
		Vector3(16.739*s,21.721,-5.367)],1.827,1.991,HELIO,BR,0.343)
	for tip_pos: Vector3 in [points[-1],Vector3(4.417*s,24.819,1.279),Vector3(16.739*s,21.721,-5.367)]:
		push(tip_pos,Vector3(0,s*18,-s*9))
		box(0,0.53,0,2.461,2.481,2.234,HONEY,BR,Vector3(0,0,45))
		box(0,0.99,0.673,1.629,1.671,1.447,ICE,GEM,Vector3(0,0,45))
		box(0,2.277,0,0.697,3.487,0.737,APRICOT,BR)
		pop()
	push(Vector3(6.073*s,11.994,1.971),Vector3(-18,s*14,0))
	ring(0,0,0,2.776,1.226,1.644,HELIO,BR,8)
	box(0,0,0,3.382,3.391,2.219,INDIGO,0,Vector3(0,0,45))
	box(0,0,1.163,2.038,2.047,1.144,HONEY,BR,Vector3(0,0,45))
	pop()

func _mane(s: float) -> void:
	# Ivory locks interleave with pearl blue shadow tufts. The roots follow
	# the skull, then the tips unfurl with a phase lag in the airstream.
	for j in 12:
		var u := j/11.0
		var curl := sin(2.378*j)
		var rise := 21.31-30.17*u
		var x := lerpf(1.526,12.714,minf(u*2.29,1.0))
		var z := lerpf(4.337,-2.611,u)
		var p := Vector3(s*x,8.742-u*11.979,z)
		var a := Vector3(s*(x+1.263),rise*0.517+3.522,-6.531+2.017*curl)
		var b := Vector3(s*(x+3.243),rise*0.757+1.876,-11.748+2.258*curl)
		var c := Vector3(s*(x+2.678+curl*2.748),rise*0.874-1.729,-17.342)
		var d := Vector3(s*(x+5.748+2.497*curl),rise+0.832,-23.237+2.948*cos(j*1.371))
		var e := d+Vector3(s*(1.548+2.934*curl),3.674+curl*2.379,-5.121)
		joint(W.MANE,p)
		var shade := ICE.lerp(LILAC,0.117+0.257*u)
		plume([p,a,b,c,d,e],[Vector2(6.71,5.31),Vector2(6.21,5.47),Vector2(5.17,4.41),
			Vector2(3.91,3.47),Vector2(2.77,2.71),Vector2(.23,.41)],[shade,shade,ICE,shade,SNOW],FABRIC,Vector3.RIGHT)
		var n := Vector3(0.617*s,1.487,1.017)
		strip([p+n,a+n,b+n,c+n,d+n,e],3.159,3.517,SNOW if j%2 else ICE,FABRIC,0.21)
		if j%3==1:
			var strand := Vector3(s*1.017,2.042,1.349)
			strip([a+strand,b+strand,c+strand,d+strand],1.073,1.463,SKY,GEM,0.277)
	for j in 4:
		var q := Vector3(s*4.572,-0.443-j*1.636,12.011)
		joint(W.MANE,q)
		strip([q,Vector3(s*10.691,-2.171-j*0.871,8.812),
			Vector3(s*13.744,-1.268-j*1.573,6.222),
			Vector3(s*18.263,0.276-j*1.976,1.317),
			Vector3(s*20.119,3.964-j*1.746,-4.162)],2.697,2.666,ICE if j%2 else SNOW,FABRIC,0.268)

func _moustache(s: float) -> void:
	var p := Vector3(s*5.032,-0.779,19.861)
	joint(W.ANTENNA,p)
	var last := p
	for j in 25:
		var u := (j+1)/25.0
		var a := 1.772*PI*u
		var x := 5.098+21.722*sin(1.719*u)+0.91*u+5.614*sin(a)
		var y := -1.039+10.483*u+4.966*sin(a-0.817)
		var z := 20.069+8.437*sin(u*PI*1.474)
		var next := Vector3(x*s,y,z)
		var radius := 0.837-u*0.426
		link(last.lerp(next,-0.163),next.lerp(last,-0.162),radius,radius,HONEY,BR)
		last = next
		if j%6==1:
			box(last.x,last.y,last.z,1.242,1.246,1.241,APRICOT,LIT,Vector3(0,27,45))
	_star(last,2.746)
	last = p
	for j in 13:
		var u := (j+1)/13.0
		var next := Vector3(s*(5.047+16.642*u),-0.478-3.871*sin(u*PI),19.221-11.869*u)
		link(last,next,0.693,0.793,APRICOT,BR)
		last = next
	_star(last,1.481)

func _star(p: Vector3, r: float) -> void:
	push(p)
	box(0,0,0,r*0.847,r*0.791,r*0.546,HONEY,BR,Vector3(0,0,45))
	box(0,0,0,r*0.264,r*2.141,r*0.273,LEMON,LIT)
	box(0,0,0,r*1.917,r*0.287,r*0.298,LEMON,LIT)
	pop()
