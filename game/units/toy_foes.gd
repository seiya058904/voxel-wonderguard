extends "res://units/foe_rig.gd"
## An orchestra of wind-up and coin-operated toys. One indexed surface per actor,
## including the mechanical parts and individually detachable ceramic plates.
enum Toy {
	LEVER=150, PUNCH, HOOK, CHIN, SCREEN, WARNING, BUTTON, COIN, CABLE,
	BELLOWS, BASS, KEYS, TEETH, PUPIL, KNUCKLES, SHOE,
	HELICAL, HORSE, HORNET, MANE, DIE, FLAME,
	GLAZE, EAR, LID, POT, STEAM, TRAMPLE, SPOUT,
	SLIME, DUCK, SCREW, DUCK_BILL, SOAP,
	STRUT, EARS, BRAY, FRINGE, TWIST, CANDY,
	JACK, CARD, JEST, BELL, GLOVE, GRIN, CRANK
}
const POR := Finish.PORCELAIN
const FUR := Finish.PLUSH
const GEM := Finish.CRYSTAL
const GEL := Finish.JELLY
const EYE := Finish.EYE
const PORT := Color("58152a")
const RUBY := Color("b61e2a")
const CHERRY := Color("fb2544")
const CORAL := Color("ff534c")
const INFERNO := Color("ff2d08")
const DEPTH := Color("161125")
const ONYX := Color("262039")
const INDIGO := Color("48305e")
const AMETHYST := Color("733887")
const GRAPE := Color("983bab")
const ORCHID := Color("cc55cb")
const TULIP := Color("ef81ed")
const TEAL := Color("03a5ab")
const MINT := Color("00ffed")
const GLINT := Color("fffff2")
const SAP := Color("ffbf31")
const BONE := Color("ffd297")
const LEVER_PIVOT := Vector3(0.,60.9,1.27)
const NECK := Vector3(0.,39.137,.71)
const LIFT := Vector3(0.,4.187,0.)
const HEAD_TILT := -12.0
const LENS := Vector3(0.,27.31,16.215)
const FIST := Vector3(35.27,1.896,22.15)
const ARM := Vector3(23.22,38.64,1.972)
const KISS := Vector3(0.,44.48,15.03)

# Match the independent stick and right-arm transforms on CPU for VFX.
static func anchor(port:int, point:Vector3, t:float, stride:float, action:float)->Vector3:
	var rot := Basis.IDENTITY
	var pivot := Vector3.ZERO
	match port:
		0:
			pivot = NECK + Basis(Vector3.RIGHT,deg_to_rad(HEAD_TILT))*(LEVER_PIVOT-NECK)
			rot = Basis(Vector3.RIGHT,-.185-.207*sin(t*4.23)-.348*action)
			rot *= Basis(Vector3.BACK,.263*sin(t*3.18)+.16*action)
		2:
			pivot = ARM
			rot = Basis(Vector3.RIGHT,-.012-.114*cos(stride+.331)-1.573*smoothstep(.111,.895,action))
			rot *= Basis(Vector3.UP,.055*sin(stride)-.126*action)
	pivot+=LIFT
	return pivot*STEP + rot*(point-pivot*STEP)

func make(kind:String)->void:
	match kind:
		"boss": _gorilla()
		"mite": _squeeze()
		"dash": _knight()
		"wisp": _drifter()
		"shell": _teapot()
		"bloom": _pinata()
		"ward": _jack()
		_: push_error("Unknown fairground actor: " + kind)

# Each button has a metal stem, a printed bezel and a sprung top.
func _arcade_key(p:Vector3, color:Color, r:float, luminous:=false) -> void:
	push(p,Vector3(-90,0,0))
	mask(0,0,.314,r*2.36,r*2.36,.658,r*.5,DEPTH)
	ring(0,0,.75,r*1.038,r*.273,.55,GOLD,BR,10)
	joint(Toy.BUTTON)
	mask(0,0,1.042,r*1.904,r*1.904,1.247,.527*r,color.darkened(.24))
	mask(0,0,1.643,r*1.88,r*1.88,.491,.501*r,color,LIT if luminous else GEM)
	box(-.32*r,.497*r,1.951,.744*r,.195*r,.14,color.lightened(.49),LIT)
	pop()

func _gorilla()->void:
	# The screen, teeth and the knuckles must read even at the game camera.
	push(LIFT)
	push(NECK,Vector3(HEAD_TILT,0,0))
	push(-NECK)
	joint(Toy.LEVER, LEVER_PIVOT)
	tip(LEVER_PIVOT+Vector3.UP*10.44)
	pop()
	pop()
	joint(J.BODY)
	tip(LENS)
	joint(Toy.PUNCH, ARM)
	tip(FIST)
	_cabinet()
	push(NECK,Vector3(HEAD_TILT,0,0))
	push(-NECK)
	_silverback()
	_lever()
	pop()
	pop()
	for s:float in [-1.,1.]:
		_gauntlet(s)
	pop()
	for s:float in [-1.,1.]:
		_stomp(s)

func _cabinet()->void:
	joint(J.BODY)
	# Curved CRT recess in a sloped vermilion Bakelite cabinet.
	slab(0,23.176,-.629,36.12,27.134,27.96,4.22,PORT)
	slab(0,29.472,.127,38.401,17.352,28.228,3.231,RED)
	slab(0,36.496,-1.937,39.228,6.448,25.307,4.61,SCARLET)
	slab(0,38.471,-.321,35.413,5.147,22.36,4.709,RUBY)
	mask(0,26.536,12.038,34.216,23.87,4.63,3.551,RUBY)
	mask(0,26.485,13.376,30.773,19.55,4.273,2.578,MAHOGANY)
	mask(0,26.742,14.364,29.33,17.812,3.063,2.194,IRON,FE)
	mask(0,26.761,15.342,28.092,16.158,1.504,2.101,Color("062131"),GEM)
	# Blocks sit slightly proud of each cell of a turquoise dot-matrix face.
	var heart := [
		".....................",
		".....####...####.....",
		"....######.######....",
		"...###..##########...",
		"...##..###########...",
		"....#############....",
		".....###########.....",
		".......#######.......",
		".........###.........",
		"..........#..........",
		"....................."
	]
	var frenzy := [
		".....................",
		"....##..##.##..##....",
		".....####...####.....",
		".....####...####.....",
		"....##..##.##..##....",
		".....................",
		"..###############....",
		"...#.#.#.#.#.#.#.#...",
		"...#.#.#.#.#.#.#.#...",
		"....#############....",
		"....................."
	]
	const CELL:=1.228
	for row in 11:
		for x in 21:
			var at:=Vector3((x-10)*CELL,26.76+(5-row)*CELL,16.134)
			var steady:bool=heart[row][x]=="#"
			var mad:bool=frenzy[row][x]=="#"
			joint(Toy.SCREEN if steady else J.BODY,at)
			box(at.x,at.y,at.z,CELL-.117,CELL-.139,.211,MINT if steady else Color("062a39" if x+row>8 else "093447"),EYE)
			if mad:
				joint(Toy.WARNING,at)
				box(at.x,at.y,at.z+.069,CELL-.126,CELL-.149,.196,Color("ff5e29"),LIT)
	joint(J.BODY)
	for s:float in [-1.,1.]:
		mask(16.549*s,26.322,13.993,4.121,21.661,3.314,.946,SCARLET)
		mask(16.312*s,26.682,15.974,2.099,9.147,.731,.533,PORT)
		for i in 4:
			box(16.312*s,23.619+2.03*i,16.421,1.165,1.53,.396,COAL_FIRE if i%2 else LAVA,HOT)
		for y in [17.837,35.819]:
			_rivet(16.613*s,y,15.753,1.775,GOLD)
			box(s*16.627,y,16.415,1.316,.362,.255,BLACK_GOLD,FE,Vector3(0,0,-17*s))
		# Three conductors loop around the metal back into the hip.
		for cable_i in 2:
			var points:Array[Vector3]=[]
			for n in 15:
				var a:=PI*(n/14.0)
				var h:=33.681+2.065*cable_i-18.35*(n/14.)
				var p:=Vector3(s*(14.392+sin(a)*(10.66-cable_i*3.057)),h,-9.31-7.079*sin(a)-cable_i*3.74)
				points.append(p)
				if n:
					along(points[n-1],p)
					box(0,0,0,1.888,1.871,points[n-1].distance_to(p)+.41,[TEAL,RUBY,SAP,CHERRY][(n+cable_i*2)%4])
					if n%3==0: box(0,0,0,2.197,2.194,.441,IRON,FE)
					pop()
					if n in [1,14]:
						box(p.x,p.y,p.z,3.688,3.396,3.749,GOLD,BR)
		mask(s*18.245,27.017,-.14,2.63,19.13,16.12,.719,MAHOGANY)
		push(Vector3(19.821*s,25.68,-1.142),Vector3(0,s*90,0))
		mask(0,0,0,15.47,13.48,1.28,2.14,PORT)
		mask(0,0,.542,14.77,12.53,1.22,2.066,SCARLET)
		motif(["...##.","..##..",".####.","..##..",".##...","#....."],Vector3(0,0,1.448),1.602,.707,HONEY,BR)
		for z in [-1.,1.]:
			for y in [-1.,1.]:_rivet(6.08*z,4.197*y,1.171,.76,GOLD)
		pop()
	# Cantilevered button deck sits under the monitor.
	joint(J.BODY)
	slab(0,13.954,12.893,35.287,4.939,15.838,2.406,RUBY)
	slab(0,12.967,13.589,36.481,4.393,15.386,2.638,RED)
	slab(0,11.15,9.047,33.756,2.125,19.968,3.218,IRON,FE)
	push(Vector3(0.,17.395,16.315),Vector3(21,0,0))
	slab(0,-.867,0,35.719,1.998,10.186,1.531,SCARLET)
	box(0,.261,0,28.626,.78,8.31,INDIGO,FE)
	for s:float in [-1.,1.]:
		box(15.734*s,.016,0,1.205,1.379,8.493,GOLD,BR)
		box(17.434*s,.261,-1.569,1.54,1.168,8.607,CORAL)
	# One ivory directional pad, three individually sprung action keys.
	joint(J.BODY)
	box(-9.21,1.51,0,9.87,1.49,3.66,DEPTH)
	box(-9.21,2.39,0,9.16,1.03,3.14,IVORY)
	for sign_z in [-1,1]:
		box(-9.21,1.51,3.38*sign_z,3.66,1.49,3.11,DEPTH)
		box(-9.21,2.39,3.075*sign_z,3.14,1.03,3.01,IVORY)
	box(-9.21,2.91,0,1.88,.4,1.96,HONEY,BR,Vector3(0,45,0))
	for i in 3:
		joint(J.BODY)
		_arcade_key(Vector3(-1.54+6.31*i,.447,0.),[Color("84ee33"),SAP,FIRE][i],2.246)
	pop()
	joint(J.BODY)
	mask(0,13.408,21.252,12.379,3.941,1.081,.812,PORT)
	mask(0,13.474,21.761,10.639,2.676,.646,.411,BLACK_GOLD,BR)
	box(0,13.377,22.137,8.744,1.275,.476,TAR)
	box(0,13.477,22.413,7.583,.638,.317,YELLOW,HOT)
	for s:float in [-1.,1.]:
		_rivet(s*13.779,13.376,21.11,1.364,GOLD)
	# A second, readable composition from behind the unit.
	push(Vector3(0,24.65,-14.433),Vector3(0,180,0))
	mask(0,0,0,28.357,20.471,2.268,2.186,PORT)
	mask(0,0,.833,26.655,18.936,1.277,2.418,IRON,FE)
	mask(0,0,1.408,23.619,15.62,.781,1.956,ONYX)
	for i in 8:
		box(0,-6.02+1.641*i,1.921,21.79,.84,.432,INDIGO,FE)
	for x in [-1.,1.]:
		for y in [-1.,1.]:_rivet(x*11.084,y*7.603,1.706,1.025,CHROME)
	motif([".......##","......##.","......###",".....###.","...#####.","#######..",".#####..."],Vector3(-.29,.833,2.428),1.787,.587,SAP,BR)
	motif(["......#.",".....##.","....##..","...##...","..##....","###....."],Vector3(-.54,.026,2.759),1.433,.377,HONEY)
	mask(-6.186,-6.003,2.583,7.143,1.314,.678,.35,CHERRY,LIT)
	pop()

func _silverback()->void:
	# Broad violet neck, tapered temples, coin headphones and swept mane.
	joint(J.BODY)
	slab(0,42.241,-2.407,32.339,12.162,24.089,5.826,INDIGO)
	mask(0,49.119,1.676,27.656,18.86,19.273,5.321,ONYX)
	slab(0,53.483,1.629,24.634,7.578,19.527,4.481,INDIGO)
	slab(0,57.26,.692,19.18,3.652,16.403,3.953,AMETHYST)
	slab(0,58.293,1.061,14.378,3.048,14.319,2.328,GRAPE)
	for s:float in [-1.,1.]:
		for n in 4:
			var row:=3-n
			push(Vector3(s*(10.424+1.023*row),40.874+4.12*n,-3.329),Vector3(21.-3*n,s*15,s*(37-8*n)))
			mask(0,.675,-.32,6.873,9.404,11.427,1.832,[ONYX,INDIGO,AMETHYST,GRAPE][n])
			box(0,4.949,-.32,3.697,1.413,9.577,[INDIGO,AMETHYST,GRAPE,ORCHID][n])
			box(0,1.18,5.377,5.733,3.339,2.467,[ONYX,INDIGO,AMETHYST,GRAPE][n])
			pop()
		push(Vector3(14.968*s,48.712,3.104),Vector3(0,90.*s,0))
		mask(0,0,0,9.786,10.401,4.732,2.301,IRON,FE)
		mask(0,0,1.277,8.824,8.891,3.859,2.423,COPPER,BR)
		ring(0,0,3.285,3.869,1.369,1.667,GOLD,BR,12)
		mask(0,0,3.247,6.036,6.035,1.328,1.581,PORT)
		mask(0,0,3.812,4.861,4.961,1.341,1.158,HONEY,BR)
		motif(["..#..","####.","..#..","..#..","#####"],Vector3(0,0,4.716),.739,.601,COPPER,BR)
		pop()
		# Deep eye sockets sit well inside a swept brow.
		for n in 3:
			box(s*(9.271+n*.758),44.723+n*1.504,11.317-n*.463,5.656,8.943,7.748,INDIGO,0,Vector3(-6.*n,21.*s,-s*(14.+3*n)))
			box(s*(8.114+n*1.766),45.644-n*2.619,13.642-n*.261,3.813,7.372,3.377,ONYX,0,Vector3(-6.,17*s,21*s))
		push(Vector3(s*6.312,51.524,12.746),Vector3(0,s*6.6,18*s))
		mask(0,0,0,11.792,6.154,4.093,1.506,DEPTH)
		mask(.131*s,0,1.457,8.443,3.988,1.904,.84,MAHOGANY)
		box(.142*s,0,2.563,6.347,2.437,1.718,INFERNO,LIT)
		box(-.261*s,.175,3.256,3.92,2.31,1.012,Color("ff9b0f"),HOT)
		box(-1.01*s,.438,3.825,.794,.939,.544,LEMON,LIT)
		box(.012*s,-1.615,2.817,8.397,1.044,1.771,INDIGO)
		box(0,2.358,1.225,11.192,2.408,6.757,ONYX)
		for n in 4:
			var x:=s*(-4.412+3.086*n)
			var color:Color=[AMETHYST,GRAPE,ORCHID,GRAPE][n]
			box(x,3.841+n*.233,1.373,3.148,3.621,6.669,color)
			box(x,5.661+n*.214,1.597,3.065,.537,4.947,color.lightened(.09))
			box(x,3.372+n*.266,4.519,3.014,2.548,.746,color.darkened(.126))
		pop()
	# Barrel muzzle. The cheeks overlap a red hinged jaw.
	var flesh := Color("d6845d")
	var muzzle := Color("ffb789")
	var lip:=Color("954452")
	mask(0,44.685,14.757,20.976,15.631,5.669,3.384,lip)
	mask(0,43.044,17.643,17.807,13.836,2.227,2.614,PORT)
	mask(0,43.379,18.569,16.448,10.724,1.248,1.979,Color("3b1023"))
	mask(0,50.789,16.678,8.673,4.479,5.445,1.183,flesh)
	mask(0,51.316,18.521,7.979,3.721,3.441,1.234,muzzle)
	for s:float in [-1.,1.]:
		mask(s*4.493,49.268,18.709,9.386,3.027,4.673,1.267,muzzle)
		box(1.641*s,51.172,20.561,2.254,1.306,1.028,DEPTH,0,Vector3(0,0,s*21.))
		box(8.831*s,47.261,18.493,3.836,5.591,4.188,flesh,0,Vector3(0,8.*s,26*s))
		box(9.273*s,46.115,18.716,2.611,5.04,3.731,muzzle,0,Vector3(0,9.*s,15*s))
		for n in 2:
			box(s*(1.135+2.28*n),46.671,19.771,2.204,2.689-.13*n,1.385,IVORY, POR)
		push(Vector3(6.026*s,47.158,20.074),Vector3(-6.,0.,s*9.))
		box(0,0,0,2.917,2.477,2.411,BONE,POR)
		box(0,-1.429,.083,2.519,1.916,2.183,IVORY,POR)
		box(0,-2.825,.084,1.916,1.167,1.67,PEARL,POR)
		box(0,-3.961,.026,1.103,1.192,.918,PEARL,POR)
		pop()
	joint(Toy.CHIN,KISS)
	push(Vector3(0,-.813,0))
	slab(0,38.414,16.579,16.918,3.817,10.015,2.139,lip)
	slab(0,39.684,17.049,15.682,1.474,7.639,1.649,PORT)
	slab(0,41.812,18.982,8.657,3.687,4.163,1.346,Color("c51a38"))
	mask(0,42.878,20.076,6.347,2.218,1.45,.596,CHERRY)
	box(-1.323,43.433,20.931,1.527,.424,.31,Color("ff8183"))
	mask(0,38.847,21.153,15.279,3.608,3.974,.887,flesh)
	mask(0,39.381,22.257,14.454,2.349,2.182,.757,muzzle)
	for s:float in [-1.,1.]:
		box(8.239*s,41.293,18.485,2.619,7.881,5.089,flesh,0,Vector3(18.,s*11.,-21.*s))
		for i in 2:
			box(s*(1.159+i*2.039),41.53,21.329,1.933,1.896,1.68,PEARL,POR)
		box(6.03*s,42.008,21.035,2.526,3.427,2.641,BONE,POR)
		box(6.19*s,43.494,21.102,1.98,2.996,1.847,IVORY,POR)
		box(6.417*s,45.036,21.514,1.101,1.327,1.093,PEARL,POR)
	pop()
	# The rear fan and service hatch are visible as he takes a hairpin.
	joint(J.BODY)
	for i in range(-3,4):
		var ratio:=1.-absf(i)*.189
		for j in 3:
			box(i*3.51,48.818-j*3.588+3.05*ratio,-9.37-.812*j,3.655,7.859+ratio*3,7.336,
				[GRAPE,INDIGO,ONYX][j],0,Vector3(26-j*5.,-i*6.,-i*7.04))

func _lever()->void:
	joint(J.BODY)
	slab(0,59.593,1.27,13.658,2.917,12.078,2.176,IRON,FE)
	slab(0,60.844,1.27,13.321,.931,11.747,1.612,GOLD,BR)
	slab(0,61.143,1.27,10.059,1.332,8.846,1.989,ONYX)
	slab(0,62.149,1.27,7.833,1.52,6.877,1.619,IRON,FE)
	for x in [-1.,1.]:
		for z in [-1.,1.]:
			box(x*5.59,61.381,1.27+z*4.21,.906,.626,.977,CHROME,FE,Vector3(0,45,0))
	joint(Toy.LEVER,LEVER_PIVOT)
	push(LEVER_PIVOT)
	box(0,5.269,0,1.892,10.41,1.845,STEEL,BR)
	box(.648,5.307,.879,.379,7.743,.221,GLINT,FE)
	slab(0,7.633,0,4.773,2.426,4.781,1.101,RED)
	slab(0,9.276,0,6.802,2.115,6.836,1.662,SCARLET,POR)
	slab(0,10.833,0,7.792,2.291,7.818,1.904,CHERRY,POR)
	slab(0,12.571,0,6.718,1.821,6.692,1.757,CORAL,POR)
	slab(0,13.988,0,4.147,1.274,4.114,1.077,Color("ff7861"),POR)
	box(-1.684,12.653,3.367,1.842,.998,.589,GLINT,LIT)
	box(-2.813,11.372,2.729,.951,.773,.298,Color("ffa5ac"),LIT)
	pop()

func _gauntlet(s:float)->void:
	var home:=Vector3(ARM.x*s,ARM.y,ARM.z)
	joint(Toy.PUNCH if s>0 else Toy.HOOK,home)
	push(home)
	var a:=Vector3(2.22*s,-2.339,0.469)
	var b:=Vector3(9.819*s,-16.642,2.716)
	var c:=Vector3(12.05*s,-24.836,12.377)
	# A segmented bicep and a wound cable emerging from the back.
	along(a,b)
	for i in 5:
		var w:=12.5+2.74*sin(i*.913)
		mask(0,0,(i-2)*3.437,w,w*.986,3.697,3.244,[INDIGO,ONYX,INDIGO,ONYX,TAR][i])
		if i in [1,3]:ring(0,0,(i-2)*3.408,w*.47,1.256,1.236,INDIGO,0,8,PI/8.)
	pop()
	var start:=a+Vector3(6.81*s,1.42,5.24)
	var end:=b+Vector3(6.79*s,.17,3.51)
	link(start,end,2.79,2.44,CHROME,FE)
	wedge(start,start.lerp(end,.57),Vector2(4.84,4.91),Vector2(3.91,3.82),GOLD,BR)
	link(start.lerp(end,.47),start.lerp(end,.59),4.26,4.18,ONYX,FE)
	var pipe:Array[Vector3]=[]
	for i in 12:
		var u:=i/11.
		pipe.append(Vector3((2.34+9.48*u)*s,-1.86-u*15.387,-3.641-10.93*sin(u*PI)))
		if i>0:
			along(pipe[i-1],pipe[i])
			mask(0,0,0,2.863,2.864,pipe[i-1].distance_to(pipe[i])+.497,.676,[GOLD,RED,CORAL,TEAL][i%4])
			pop()
	slab(2.52*s,-.16,.673,22.504,13.962,21.867,6.066,ONYX)
	# Bright overlapping steel pauldrons edged in dark trim.
	for k in 3:
		var x:=s*(.909+k*4.379)
		push(Vector3(x,4.296-k*k*1.13,1.694),Vector3(-4.,0.,s*(-7.-k*13.)))
		mask(0,.4,0,11.731,9.22,20.989,2.526,INDIGO)
		slab(0,2.682,.246,11.546,6.637,22.811,2.246,[GRAPE,ORCHID,GRAPE][k])
		slab(0,5.864,.014,9.077,1.072,20.105,1.855,[ORCHID,TULIP,ORCHID][k])
		if k==2:
			for z in [-7.67,5.419]:
				box(1.323*s,6.418,z,4.256,1.128,4.049,COPPER,BR,Vector3(0,14,0))
				box(1.323*s,7.167,z,3.37,1.381,3.401,GOLD,BR,Vector3(0,14,0))
			_rivet(.7*s,2.038,11.497,2.677,GOLD)
		pop()
	# Forearm and bracer. Broad facets hold the dark hand together at a distance.
	slab(b.x,b.y,b.z,15.849,12.537,15.927,3.332,ONYX)
	along(b,c)
	for i in 4:
		var rad:float=[7.793,9.372,10.727,11.464][i]
		var depth:float=[4.266,4.381,4.741,4.939][i]
		var z:=i*3.537-5.038
		mask(0,0,z,rad*1.919,rad*1.93,depth,rad*.389,[INDIGO,AMETHYST,GRAPE,INDIGO][i])
		ring(0,0,z,rad,.981,depth-.43,[INDIGO,GRAPE,AMETHYST,GRAPE][i],0,10,PI*.1)
	ring(0,0,6.322,11.479,1.839,2.132,COPPER,BR,10,PI*.1)
	ring(0,0,6.871,11.611,2.152,1.272,GOLD,BR,10,PI*.1)
	for i in 10:
		var a1:=TAU*(i+.5)/10.
		box(sin(a1)*12.632,cos(a1)*12.632,6.911,1.532,.953,1.102,HONEY,BR,Vector3(0,0,-rad_to_deg(a1)))
	pop()
	push(c,Vector3(8.,s*6.,-s*3.2))
	mask(0,-2.404,3.72,23.42,18.872,11.858,4.514,ONYX)
	# Recessed impact driver. The view of the palm opens up at full wind-up.
	push(Vector3(0,-10.917,1.074),Vector3(90,0,0))
	mask(0,0,0,19.938,11.313,2.706,2.514,INDIGO)
	mask(0,0,1.277,17.86,9.741,1.434,2.346,ONYX)
	ring(0,0,2.206,4.098,1.199,1.367,GOLD,BR)
	ring(0,0,2.466,3.193,.968,1.046,AMETHYST)
	mask(0,0,2.756,5.129,5.176,1.166,1.309,TEAL,EYE)
	motif([".#.","###",".#."],Vector3(0,0,3.597),1.016,.724,MINT,LIT)
	for k:float in [-1.,1.]:
		for i in 3:
			box(6.402*k,1.9*i-1.97,2.124,2.051,.918,.773,ORCHID if i!=1 else SAP,BR)
	pop()
	for n in 4:
		var x:=s*(n-1.5)*5.259
		var y:float=[-.846,.172,.092,-1.103][n]
		var z:float=[-.724,1.083,.298,-1.193][n]
		push(Vector3(x,1.933+y,7.031+z),Vector3(-6.0,s*(n-1.5)*5.0,s*(n-1.5)*3.65))
		mask(0,.584,0,5.104,8.511,8.522,.866,GRAPE)
		taper(0,4.518,.238,Vector2(5.14,8.45),Vector2(4.21,4.91),2.16,ORCHID)
		wedge(Vector3(0,4.37,2.73),Vector3(0,.815,5.312),Vector2(4.841,2.14),Vector2(3.83,.98),AMETHYST,BR)
		wedge(Vector3(0,4.89,3.02),Vector3(0,1.42,5.744),Vector2(1.82,1.36),Vector2(.376,.53),HONEY,BR)
		box(0,5.261,1.041,3.81,.533,3.94,COPPER,BR)
		box(0,5.54,1.181,2.36,.717,2.52,HONEY,BR,Vector3(0,45,0))
		box(0,-.313,3.978,4.612,4.335,1.596,ONYX)
		box(0,.159,5.011,3.64,2.622,1.249,GOLD,BR)
		box(0,.978,5.573,2.86,.621,.388,HONEY,BR)
		mask(0,-5.773,2.729,5.141,7.769,6.742,1.038,ONYX)
		mask(0,-5.619,5.678,4.747,6.282,1.67,.824,AMETHYST)
		mask(0,-11.257,2.144,5.074,4.497,6.087,.828,AMETHYST)
		box(0,-10.818,5.026,4.148,2.89,.767,GRAPE)
		pop()
	push(Vector3(-s*10.793,-2.877,4.497),Vector3(13.,s*17.,-s*16.))
	mask(0,.461,0,7.958,9.174,9.789,1.051,ONYX)
	mask(-s*.396,.54,3.827,6.516,6.738,5.035,1.281,INDIGO)
	box(-s*.43,.773,6.411,4.913,4.66,1.154,AMETHYST)
	pop()
	pop()
	pop()

func _stomp(s:float)->void:
	joint(J.LEFT if s<0 else J.RIGHT,Vector3(s*11.77,14.726,3.37))
	push(Vector3(s*11.806,0.,4.936),Vector3(0.,s*13.,0.))
	slab(0,13.124,-3.609,13.941,11.327,16.713,3.896,INDIGO)
	slab(0,10.329,-2.036,14.977,4.731,17.854,3.134,IRON,FE)
	slab(0,9.439,-2.013,15.434,1.533,18.386,3.624,GOLD,BR)
	mask(0,8.427,6.738,11.859,8.549,5.389,2.369,INDIGO)
	mask(0,9.367,9.093,9.448,6.163,2.067,1.739,AMETHYST)
	_rivet(0,9.973,10.046,2.17,GOLD)
	slab(0,7.844,-.041,13.216,5.414,14.823,3.264,ONYX)
	slab(0,4.243,2.368,14.779,6.419,17.465,2.787,INDIGO)
	slab(0,1.58,2.734,15.749,3.064,19.36,2.237,ONYX)
	for j in 3:
		var x:=4.731*(j-1)
		var z:=12.63-absf(j-1)*.86
		mask(x,3.143,z,4.61,6.23,7.673,.904,INDIGO)
		mask(x,2.497,z+3.523,4.167,4.479,3.033,.861,Color("dd9989"),POR)
		box(x,2.668,z+5.011,3.526,2.695,.472,Color("ffc1a2"),POR)
	pop()

func _squeeze()->void:
	# Bellows are a real set of folded reed plates; keys move with the case
	# while the mouth stretches between the two metal end stops.
	joint(Toy.BELLOWS,Vector3(0,9.36,0))
	box(0,8.986,-.15,9.626,7.33,4.846,PORT)
	for i in range(-4,5):
		var x:=i*.991
		box(x,9.144,.097,.445,7.929,5.172,Color("812535") if i%2 else Color("a63f42"))
		box(x,9.328,2.569,.253,6.77,.538,Color("ef9e81"))
	for s:float in [-1.,1.]:
		var x:=s*5.683
		joint(Toy.KEYS,Vector3(x,9.266,0))
		push(Vector3(x,9.266,0.),Vector3(0,0,-s*8.))
		mask(0,0,0,3.822,9.662,6.164,.959,RED)
		mask(0,.053,1.751,3.86,9.387,3.199,.612,SCARLET)
		mask(0,0,3.218,3.105,8.373,.592,.431,PORT)
		for j in [-1.,1.]:
			box(0,4.284*j,2.996,2.841,.62,1.042,CHERRY)
			_rivet(s*1.38,j*3.902,3.296,.515,HONEY)
			box(0,j*4.285,-2.13,2.72,.694,1.705,COPPER,BR)
		if s<0:
			for j in 8:
				box(-.241,3.209-.928*j,3.652,2.42,.846,.554,PEARL,POR)
				if j in [0,1,3,4,5]:
					box(.373,2.714-.928*j,4.089,1.294,.476,.447,ONYX,FE)
		else:
			for k in range(-1,2):
				box(0,1.61*k,3.626,.117,5.642,.244,COPPER,BR,Vector3(0,0,24.))
				box(0,1.61*k,3.641,.135,5.642,.248,COPPER,BR,Vector3(0,0,-24.))
				_rivet(0,k*1.763,3.811,.719,SAP)
		for j in 3:
			box(0,-2.036+2.151*j,-3.085,2.471,.762,.673,DEPTH)
			box(0,-2.036+2.151*j,-3.477,1.993,.421,.193,GOLD,BR)
		pop()
		joint(Toy.KNUCKLES,Vector3(6.439*s,9.316,0))
		link(Vector3(s*6.749,9.253,-.167),Vector3(8.649*s,8.385,.938),1.128,1.273,RUBY)
		link(Vector3(8.622*s,8.416,.948),Vector3(9.238*s,10.892,1.977),1.226,1.118,SCARLET)
		mask(9.29*s,10.464,1.868,2.729,1.182,2.445,.298,PORT)
		mask(9.375*s,11.636,2.187,3.03,2.846,2.97,.684,YELLOW)
		for k in 3:
			box(s*(8.444+.911*k),12.336,3.202,.839,1.624,1.214,SAP)
		box(7.947*s,11.674,3.074,1.216,1.633,1.452,YELLOW,0,Vector3(0,0,25*s))
		joint(Toy.PUPIL,Vector3(2.131*s,13.83,2.437))
		push(Vector3(1.993*s,13.811,2.384),Vector3(0,0,16.514*s))
		mask(0,0,0,4.407,2.592,2.778,.562,ONYX)
		mask(0,0,.858,3.183,1.64,1.423,.51,INFERNO,LIT)
		box(-.253*s,0,1.612,1.149,1.163,.611,YELLOW,HOT)
		box(0,1.134,.279,4.773,.823,3.101,SCARLET)
		box(.234*s,1.652,.467,3.684,.329,2.611,CORAL)
		pop()
		joint(J.LEFT if s<0 else J.RIGHT,Vector3(s*2.631,3.846,.11))
		link(Vector3(1.829*s,6.592,-.261),Vector3(3.047*s,2.776,.389),1.189,1.465,SCARLET)
		slab(3.101*s,2.771,.341,3.064,1.738,3.129,.657,IRON)
		slab(3.148*s,2.278,.427,3.381,.588,3.391,.646,GOLD,BR)
		slab(3.26*s,1.342,1.224,3.719,1.637,5.281,.659,ONYX)
		slab(3.333*s,.398,1.356,4.011,.685,5.412,.556,BLACK_GOLD)
		box(3.1*s,2.02,2.883,2.578,.554,.705,INDIGO)
	# Ivory keyteeth shear in contrary motion to the bellows.
	for j in 2:
		var y0:=6.013 if j else 12.447
		var sign_y:float= -1.0 if j else 1.
		joint(Toy.TEETH,Vector3(0,y0,2.922))
		box(0,y0,2.436,8.794,1.007,1.67,RED)
		for i in 5:
			var x:float=(i-2)*1.689
			var l:=1.414-.079*absf(x)+sin(i*2.189)*.301
			box(x,y0,3.413,1.521,l,1.357,BONE,POR)
			var root:=Vector3(x,y0,3.449)
			var cusp:=root+Vector3(-x*.084,-sign_y*(l+.82),.46)
			wedge(root,cusp,Vector2(1.54,1.25),Vector2(.29,.39),IVORY,POR,Vector3.BACK)
			wedge(root+Vector3(-.349,0,.67),cusp,Vector2(.38,.19),Vector2(.14,.18),GLINT,POR,Vector3.BACK)

func _coil(origin:Vector3,radius:float,height:float,loops:float,gauge:float,color:Color,n:int)->void:
	# A continuous helix. Neighbouring strokes overlap below the bevel line.
	var prev:=origin+Vector3(0,0,radius)
	for i in range(1,n+1):
		var a:=i*TAU*loops/n
		var end:=origin+Vector3(radius*sin(a),i*height/n,radius*cos(a))
		var overlap:=(end-prev).normalized()*gauge*.276
		link(prev-overlap,end+overlap,gauge,gauge,color,BR)
		prev=end

func _knight()->void:
	const ARMOR:=Color("21233c")
	const EDGE:=Color("394376")
	const VELVET:=Color("900f39")
	const GEMSTONE:=Color("e71052")
	const MIDNIGHT:=Color("111127")
	# Chess-piece plinth. A pair of visible springs carries the entire figurine.
	joint(J.BODY)
	for tier:Vector4 in [Vector4(2.38,6.34,1.209,1),Vector4(3.259,6.871,.747,0),Vector4(4.286,6.11,1.479,1),Vector4(5.073,4.968,.533,0)]:
		push(Vector3(0,tier.x,0),Vector3(-90.,0.,0.))
		mask(0,0,0,tier.y*1.8,tier.y*1.8,tier.z,tier.y*.44,ARMOR if tier.w>0 else GOLD,FE if tier.w>0 else BR)
		ring(0,0,0,tier.y,.859,tier.z+.018,ARMOR if tier.w>0 else HONEY,FE if tier.w>0 else BR,14)
		pop()
	for s:float in [-1.,1.]:
		joint(Toy.HELICAL,Vector3(2.938*s,5.217,0))
		_coil(Vector3(2.938*s,5.019,0),1.584,6.41,3.086,.471,SAP,33)
		for end in [0.,5.991]:
			slab(s*2.938,5.467+end,0,4.131,.978,4.122,1.066,GOLD,BR)
		box(s*2.938,8.261,0,1.467,6.667,1.458,BLACK_GOLD,FE)
	joint(Toy.HORSE,Vector3(0,11.388,0))
	slab(0,11.816,0,11.809,1.619,10.92,2.13,GOLD,BR)
	slab(0,12.942,0,11.714,1.366,10.717,2.717,ARMOR)
	slab(0,14.864,-.153,10.25,2.579,9.237,2.139,ARMOR)
	slab(0,16.612,-.892,8.857,2.048,8.273,2.089,MIDNIGHT)
	slab(0,17.939,-1.119,8.416,1.041,8.124,1.981,GOLD,BR)
	for i in 5:
		var u:=i*.25
		slab(0,19.004+i*1.156,-1.039+1.174*u*u,7.987-.846*u,1.436,8.612-2.031*u,1.682,ARMOR)
	# Parade breastplate and the layered stepped profile of the knight.
	for s:float in [-1.,1.]:
		push(Vector3(4.283*s,16.304,-.059),Vector3(0,90*s,18*s))
		box(0,0,0,5.031,5.382,1.267,COPPER,BR,Vector3(0,0,45))
		box(0,0,.595,4.722,4.735,.756,HONEY,BR,Vector3(0,0,45))
		box(0,0,1.153,3.881,3.968,.723,INDIGO,FE,Vector3(0,0,45))
		box(0,0,1.701,2.595,2.591,1.424,GEMSTONE,GEM,Vector3(0,0,45))
		_rivet(0,.411,2.429,.917,Color("ffafbe"))
		pop()
		link(Vector3(s*3.333,18.083,1.811),Vector3(s*.383,16.716,4.709),.72,.719,GOLD,BR)
	box(0,16.759,4.481,2.115,2.127,1.048,HONEY,BR,Vector3(0,0,45))
	box(0,16.759,5.144,1.253,1.267,.67,GEMSTONE,GEM,Vector3(0,0,45))
	push(Vector3(0,24.346,2.728),Vector3(22.,0.,0.))
	slab(0,0,-.766,8.913,6.522,8.878,2.004,ARMOR)
	slab(0,-.932,3.19,6.628,4.436,7.791,1.462,ARMOR)
	slab(0,-1.648,6.693,5.504,3.638,4.692,1.051,MIDNIGHT)
	slab(0,-3.386,5.728,5.139,1.236,5.482,.876,ARMOR)
	slab(0,-1.437,5.549,5.987,4.36,1.115,.544,GOLD,BR)
	for s:float in [-1.,1.]:
		box(1.84*s,-1.454,8.811,1.321,1.291,.896,TAR,0,Vector3(8.,s*27.,s*13.))
		push(Vector3(3.213*s,.481,1.729),Vector3(-.57,59.038*s,17*s))
		mask(0,0,0,4.479,2.642,2.097,.594,MIDNIGHT)
		mask(.139*s,.031,1.143,3.109,1.382,1.041,.282,CHERRY,LIT)
		box(0,.009,1.704,1.672,.741,.461,INFERNO,HOT)
		box(0,1.241,.616,5.526,.883,2.249,EDGE,FE)
		pop()
		push(Vector3(2.92*s,3.191,-2.817),Vector3(-36.,0.,-16*s))
		box(0,.961,-.097,2.375,3.878,1.848,MIDNIGHT)
		box(.214*s,3.384,-.193,1.567,1.73,1.421,ARMOR)
		box(.409*s,4.428,-.113,.856,.948,1.123,EDGE)
		box(0,1.677,.896,1.187,2.923,.255,GEMSTONE)
		pop()
		link(Vector3(3.904*s,-1.035,-1.634),Vector3(2.596*s,-1.671,5.62),.506,.571,BLACK_GOLD,BR)
		_rivet(s*3.477,-1.087,2.694,.932,HONEY)
	joint(Toy.HORNET,Vector3(0,2.186,2.327))
	push(Vector3(0,2.187,2.682),Vector3(21.,0.,0.))
	for j in 7:
		var w:=3.611-.477*j
		taper(0,1.113+j*1.13,0,Vector2(w,w),Vector2(w-.557,w-.557),1.344,HONEY if j%2 else GOLD,BR,Vector3(0,24*j,0))
	taper(0,8.971,0,Vector2(.57,.57),Vector2(.086,.086),1.963,LEMON,LIT)
	pop()
	pop()
	for j in 7:
		var origin:=Vector3(0,28.147-j*1.55,-1.915-j*.537)
		joint(Toy.MANE,origin)
		var tail: Array[Vector3]=[origin]
		for i in 6:
			tail.append(origin+Vector3(.74*sin(j*.957+i*.597),sin(i*.918-j*.37)*1.26-(i*.186)-i*j*.116,-(1.87-.093*j)*(i+1)-j*.074))
		var sections:Array[Vector2]=[]
		for k in 7: sections.append(Vector2(4.41-.25*j-.071*k*k,2.63-.062*k*k))
		plume(tail,sections,[PORT,RUBY,CHERRY if j%2 else VELVET,CORAL if j%2 else RUBY,BONE if j==0 else CHERRY if j%2 else PORT,CHERRY if j%2 else RUBY],0,Vector3.UP)
		box(0,origin.y+.161,origin.z+.73,4.711-j*.246,1.927,2.534,[RUBY,CHERRY,SCARLET,VELVET][j%4])

func _drifter()->void:
	const JAM:=Color("6fc900")
	const MELON:=Color("a6eb14")
	const LIME:=Color("ccff31")
	const PUMPKIN:=Color("ff7622")
	const APRICOT:=Color("ff9e1c")
	# A rotund propeller jelly in a hollow, radially striped swimming ring.
	joint(Toy.DUCK,Vector3(0,11.69,0))
	for i in 24:
		var a:=i*15.
		var stripe:Color= [APRICOT,PUMPKIN,PUMPKIN,PEARL][i%4]
		push(Vector3.ZERO, Vector3(0.,a,0.))
		box(0,9.745,7.814,2.247,1.478,3.279,stripe.darkened(.19),POR)
		box(0,10.792,8.227,2.681,1.396,4.214,stripe,POR)
		box(0,11.796,8.173,2.762,1.437,4.176,stripe,POR)
		box(0,12.783,8.122,2.511,1.117,3.283,stripe.lightened(.096),POR)
		box(0,13.347,8.074,2.234,.499,1.923,stripe.lightened(.202),POR)
		if i in [2,3,4,13,14]:box(0,12.974,9.419,1.641,.253,.942,GLINT,LIT,Vector3(-33.,0.,0.))
		pop()
	slab(0,9.833,0,14.41,2.525,14.398,3.247,GOLD)
	# Molded yellow duck prow and its two tiny wings.
	joint(Toy.DUCK_BILL,Vector3(0,10.679,8.614))
	push(Vector3(0,14.316,9.144),Vector3(-8.,-11.,0.))
	slab(0,-1.653,-.144,4.452,4.514,4.417,.917,YELLOW,POR)
	slab(0,.438,.684,5.361,3.698,5.218,1.473,SAP,POR)
	slab(0,2.328,.673,4.513,1.351,4.219,1.164,SAP,POR)
	slab(0,2.834,.718,2.929,.808,2.71,.711,HONEY,POR)
	for s:float in [-1.,1.]:
		box(s*1.983,.798,2.72,1.02,1.373,.917,DEPTH,EYE,Vector3(0,s*25.,0))
		box(s*1.868,1.204,3.158,.433,.427,.341,GLINT,LIT)
		box(s*2.362,-.052,2.083,.843,.54,.718,CORAL)
	wedge(Vector3(0,.04,2.31),Vector3(0,-.13,5.33),Vector2(3.24,1.16),Vector2(5.26,.64),PUMPKIN,POR)
	for s:float in [-1.,1.]:box(.84*s,.478,3.723,.33,.16,.54,PORT)
	slab(0,-.774,3.464,4.087,.606,2.436,.551,RUBY)
	slab(0,-1.237,3.304,4.559,.536,2.387,.624,APRICOT,POR)
	pop()
	for s:float in [-1.,1.]:
		box(s*9.77,11.853,-.133,1.833,1.808,4.69,YELLOW,POR,Vector3(22.,0.,0.))
		box(s*10.25,12.577,-1.586,1.421,1.632,3.96,SAP,POR,Vector3(29.,0.,0.))
	joint(Toy.SLIME,Vector3(0,12.489,0))
	var layers: Array[Vector3]=[
		Vector3(12.224,12.977,2.981),Vector3(14.632,15.279,3.693),
		Vector3(17.362,14.173,2.744),Vector3(19.718,11.962,2.326),
		Vector3(21.167,8.918,1.343),Vector3(21.939,5.576,1.151)]
	for i in layers.size():
		var r:=layers[i]
		slab(0,r.x,-.794,r.y,r.z,r.y*.882,r.y*.228,[Color("3aa300"),Color("60b900"),JAM,JAM,MELON,MELON][i],GEL)
	for s:float in [-1.,1.]:
		push(Vector3(3.416*s,17.013,4.894),Vector3(-4.6,s*19.361,s*23.18))
		mask(0,0,.117,4.694,2.377,1.672,.468,Color("24233a"))
		box(0,-.133,.861,1.684,1.487,1.096,INFERNO,LIT)
		box(-.23,.209,1.462,.689,.654,.288,YELLOW,HOT)
		box(.172*s,1.378,.438,5.287,.877,1.692,Color("56aa07"),GEL)
		pop()
		for i in 3:
			var y:=14.828+i*1.126
			box(s*(6.949-i*.279),y,2.216-i*.18,1.287,.924,1.033,MELON if i%2 else LIME,GEL)
	mask(0,14.366,5.997,6.413,2.619,1.318,.568,DEPTH)
	mask(.421,13.854,6.753,3.816,.936,.843,.38,CORAL)
	for x:float in [-2.38,1.97]: box(x,15.018,6.827,.919,1.1,.573,PEARL,POR)
	box(-3.038,20.583,3.593,2.286,.654,1.168,GLINT,LIT,Vector3(-23.,-13.,0))
	box(-4.914,19.486,3.235,1.027,.693,.82,LIME,LIT)
	slab(0,22.84,-.82,5.034,1.016,4.987,1.39,COPPER,BR)
	slab(0,23.408,-.82,4.394,.94,4.513,1.21,HONEY,BR)
	joint(Toy.SCREW,Vector3(0,25.645,-.82))
	box(0,24.457,-.82,1.27,2.881,1.248,IRON,FE)
	slab(0,25.736,-.82,3.471,1.641,3.218,.788,GOLD,BR)
	slab(0,26.834,-.82,2.16,.845,2.03,.507,CHROME,FE)
	for s:float in [-1.,1.]:
		push(Vector3(1.417*s,25.873,-.82),Vector3(s*17.,0.,0.))
		wedge(Vector3.ZERO,Vector3(6.521*s,.02,0),Vector2(.98,1.22),Vector2(3.19,.91),SAP,BR)
		box(6.639*s,.02,0.,1.721,.928,3.19,PEARL)
		box(8.1*s,.123,0.,1.297,.825,3.137,YELLOW)
		pop()
	# A staggered chain of specular beads trails the bobbing duck.
	for i in 4:
		var at:=Vector3((-1.+(i%2)*2.)*(6.437+i*.49),11.242+i*1.877,-9.296-i*1.159)
		var size:=1.273-.108*i
		joint(Toy.SOAP,at)
		mask(at.x,at.y,at.z,size*1.464,size*1.442,size,.291*size,Color("86f2ee"),GEM)
		box(at.x-.3,at.y+.413,at.z+.484,.598,.373,.277,GLINT,LIT)

const BISQUE := Color("ffdabe")
const KILN := Color("b84c2e")
const TERRACOTTA := Color("da6b3f")
const GLAZE := Color("fff5e6")
const INKBLUE := Color("203c91")
const COBALT := Color("2957be")
const PEWTER := Color("5170b4")
const WAVES := ["...##.....","..#..#....",".#.##...#.","##.#...#.#","##..###.##","..##...##."]
func _china_cup(side:float)->void:
	push(Vector3(side*9.571,14.763,6.78),Vector3(5.15,side*23.,side*-4.7))
	slab(0,-2.746,0,4.215,1.067,4.123,1.074,INKBLUE,POR)
	slab(0,-2.028,0,4.892,.656,4.761,1.165,GOLD,BR)
	slab(0,-1.158,0,5.781,1.786,5.447,1.408,GLAZE,POR)
	slab(0,.147,0,6.019,1.57,5.991,1.25,GLAZE,POR)
	push(Vector3(0,1.265,0),Vector3(-90,0,0))
	ring(0,0,0,2.915,.467,.693,HONEY,BR,12)
	mask(0,0,-.049,5.664,5.719,.377,.994,AMBER,POR)
	mask(.327,0,.157,4.347,4.462,.291,.828,Color("de6909"),POR)
	box(-1.61,1.04,.23,1.301,.422,.328,SAP,LIT)
	pop()
	for q in 2:
		push(Vector3.ZERO,Vector3(0,q*90.*side,0))
		motif(["..##..",".#..#.","#.##.#",".#...#"],Vector3(0,-.514,2.853),.521,.46,COBALT,POR)
		pop()
	pop()

func _teapot()->void:
	joint(Toy.POT,Vector3(0,6.903,-1.576))
	slab(0,8.289,-1.427,15.817,7.678,17.787,3.102,WOOD)
	slab(0,9.636,-1.643,17.435,6.269,18.481,3.458,KILN)
	# Sculpted faceted lid. Gilded seams sit proud of the blue glaze.
	slab(0,11.01,-1.627,19.224,4.232,19.966,4.279,INKBLUE,POR)
	slab(0,12.536,-1.588,19.789,.866,20.33,4.532,GOLD,BR)
	slab(0,15.669,-1.579,19.523,5.653,20.003,4.637,GLAZE,POR)
	slab(0,18.756,-1.589,17.323,1.901,17.951,4.651,GLAZE,POR)
	slab(0,19.971,-1.61,14.279,1.285,15.774,3.779,BISQUE,POR)
	slab(0,20.775,-1.634,15.892,.802,16.099,3.912,INKBLUE,POR)
	for s:float in [-1.,1.]:
		push(Vector3(s*9.761,15.298,-1.96),Vector3(0,s*90.,0))
		motif(WAVES,Vector3(-.266,0,.029),.883,.222,INKBLUE,POR)
		motif([".##....#.#","#..#..#..."],Vector3(-.266,2.535,.049),.849,.218,PEWTER,POR)
		pop()
		for f:float in [-1.,1.]:
			push(Vector3(s*7.304,15.503,-1.587+f*7.327),Vector3(0.,s*(45. if f>0 else 135.),0.))
			box(0,.113,-.023,6.643,5.675,1.046,GLAZE,POR)
			box(0,-2.658,.078,6.698,.864,1.092,GOLD,BR)
			motif(WAVES,Vector3(.075,-.549,.537),.602,.206,COBALT,POR)
			strip([Vector3(-2.,2.962,.56),Vector3(-.713,1.778,.56),Vector3(-.948,1.235,.56),Vector3(.321,.409,.56)],.223,.249,GOLD,BR)
			pop()
		push(Vector3(s*5.715,16.314,-10.534),Vector3(0,180,0))
		motif(WAVES,Vector3(2.748*s,-1.273,1.016),.518,.197,COBALT,POR)
		pop()
		_china_cup(s)
	# A double crescent handle, rising above the hind legs.
	push(Vector3(0,17.528,-11.731),Vector3(0.,90.,0.))
	ring(0,0,0,4.187,1.846,2.037,INKBLUE,POR,16)
	ring(0,0,0,3.395,.624,2.263,HONEY,BR,16)
	ring(0,0,0,5.009,.601,1.738,GOLD,BR,16)
	for f:float in [-1.,1.]:
		box(4.822,0,f*1.081,1.923,2.487,.714,HONEY,BR)
	pop()
	joint(Toy.LID,Vector3(0,21.103,-1.62))
	slab(0,21.349,-1.62,16.197,.79,16.359,4.024,HONEY,BR)
	slab(0,21.983,-1.627,15.712,.918,15.917,3.843,GLAZE,POR)
	slab(0,22.741,-1.64,13.604,1.067,13.752,3.349,GLAZE,POR)
	slab(0,23.396,-1.647,10.929,.919,11.287,2.921,GLAZE,POR)
	for i in 8:
		push(Vector3(0,23.438,-1.62),Vector3(0,45.*i,0))
		box(0,-.513,5.44,2.437,.456,1.887,COBALT,POR,Vector3(29.4,0,0))
		box(-.591,.031,4.21,1.227,.634,1.673,INKBLUE,POR,Vector3(18.,0,0))
		pop()
	slab(0,24.142,-1.64,5.534,.954,5.574,1.349,GOLD,BR)
	slab(0,24.81,-1.64,3.294,1.734,3.495,.922,BLACK_GOLD,BR)
	slab(0,25.69,-1.64,4.807,.736,4.817,1.131,HONEY,BR)
	slab(0,26.612,-1.64,4.266,1.325,4.138,1.067,INKBLUE,POR)
	slab(0,27.431,-1.64,2.687,.782,2.748,.511,COBALT,POR)
	# Four jointed clay pistons and articulated hoof plates.
	for s:float in [-1.,1.]:
		for f:float in [-1.,1.]:
			push(Vector3(s*6.558,8.907,-1.418+f*6.061))
			joint(Toy.TRAMPLE)
			slab(0,-.717,.017,6.853,6.661,6.952,1.951,TERRACOTTA)
			slab(0,-3.728,.187,6.115,2.756,6.401,1.427,KILN)
			slab(0,-5.793,.518,5.822,2.701,6.452,1.254,TERRACOTTA)
			slab(0,-7.493,.684,6.309,2.197,6.731,1.421,WOOD)
			for j in 3:
				box((j-1)*1.752,-7.838,3.846-absf(j-1)*.562,1.661,1.958,2.574,BISQUE,POR,Vector3(-7.53,0,0))
			for toe in 2: box(s*2.911,-7.92,2.07-toe*1.896,1.064,1.587,1.65,BISQUE,POR)
			box(s*2.884,-5.473,.372,.454,.926,3.864,COPPER)
			push(Vector3(s*3.143,.897,.022),Vector3(0,90.*s,0))
			for i in 2:
				push(Vector3(0.,-2.955+2.509*i,.156+.328*i),Vector3(-18.,0.,0.))
				mask(0,0,0,6.599,3.549,1.837,.75,INKBLUE,POR)
				box(0,-1.184,.962,5.483,.722,.539,GLAZE,POR)
				for j:float in [-1.,1.]: box(j*2.162,.488,.913,.797,.823,.637,HONEY,BR)
				pop()
			pop()
			pop()
	# Pugnacious snout with the pouring spout where the horn should be.
	joint(Toy.GLAZE,Vector3(0,10.011,5.501))
	push(Vector3(0,10.382,9.515),Vector3(5.,0.,0.))
	slab(0,.912,-.491,12.658,8.391,10.425,2.812,KILN)
	slab(0,.107,1.067,11.276,6.677,10.262,2.42,TERRACOTTA)
	slab(0,4.415,-.747,9.791,2.448,9.72,2.413,TERRACOTTA)
	slab(0,5.967,-.748,7.326,1.279,7.667,1.796,KILN)
	mask(0,-2.494,6.367,8.743,4.639,3.316,1.188,WOOD)
	mask(0,-2.665,7.921,6.987,3.068,1.116,.613,PORT)
	mask(0,-3.613,8.58,4.315,1.467,.909,.524,CORAL)
	box(0,-4.376,7.883,7.998,1.289,2.779,KILN)
	slab(0,-.416,5.171,10.384,3.543,7.213,1.834,TERRACOTTA)
	for s:float in [-1.,1.]:
		box(3.219*s,-.326,8.414,1.719,1.081,1.126,WOOD)
		box(s*2.456,-3.119,8.373,1.17,1.44,1.076,IVORY,POR)
		push(Vector3(3.993*s,2.554,4.984),Vector3(1.23,29.554*s,0))
		mask(0,-.172,.018,4.546,3.298,1.713,.627,WOOD)
		box(0,-.067,.986,3.446,2.315,.481,PEARL,EYE)
		box(-.163*s,.021,1.344,1.637,2.145,.615,DEPTH,EYE)
		box(-.36*s,-.137,1.631,.593,1.071,.497,INFERNO,LIT)
		box(0,1.554,.88,5.083,1.618,1.753,KILN,0,Vector3(0.,0.,s*22.8))
		pop()
		joint(Toy.EAR,Vector3(4.388*s,4.461,.619))
		push(Vector3(4.515*s,5.422,.831),Vector3(-13.,s*18.,s*-24.27))
		mask(0,0,0,2.29,4.789,1.691,.722,KILN)
		mask(0,.267,.751,1.259,3.453,.688,.514,WOOD)
		pop()
	joint(Toy.SPOUT,Vector3(0,.281,5.44))
	slab(0,1.433,6.875,5.193,1.957,5.321,1.045,GOLD,BR)
	var neck:Array[Vector3]=[Vector3(0,1.8,6.61),Vector3(0,2.96,8.54),Vector3(0,3.78,10.91),Vector3(0,5.34,12.52),Vector3(0,7.46,13.14)]
	plume(neck,[Vector2(5.13,4.61),Vector2(4.42,3.76),Vector2(3.17,3.45),Vector2(2.44,2.69),Vector2(3.22,3.29)],[GLAZE,GLAZE,GLAZE,GOLD],POR,Vector3.RIGHT)
	for s:float in [-1.,1.]:
		plume([Vector3(s*2.16,1.9,6.61),Vector3(s*1.86,2.96,8.54),Vector3(s*1.74,3.78,10.91),Vector3(s*1.31,5.34,12.52),Vector3(s*1.56,7.46,13.14)],[Vector2(.51,.34),Vector2(1.11,.39),Vector2(.62,.39),Vector2(.52,.37),Vector2(.17,.36)],[COBALT],POR,Vector3.RIGHT)
	push(Vector3(0,7.249,13.026),Vector3(-74.,0.,0.))
	mask(0,0,.119,3.291,3.419,2.525,.72,GLAZE,POR)
	ring(0,0,1.385,1.709,.587,.757,GOLD,BR,10)
	mask(0,0,1.532,2.883,2.921,.495,.723,DARK)
	for i in 6:
		joint(Toy.STEAM,Vector3(0.,0.,1.921+i*.723))
		box(.34*sin(i*.91),0.,1.899+i*.722,.891+i*.124,.892+i*.115,1.035+i*.144,Color("e4faf6"),GEL,Vector3(i*16.,i*38.,0.))
	pop()
	pop()

const PARTY: Array[Color]=[Color("7527a8"),Color("ff9c05"),Color("ef136f"),Color("18c8cc"),Color("f62b86"),Color("7829aa"),Color("ff7314")]
const CANDY_PAPER: Array[Color]=[Color("ff3376"),Color("ffb125"),Color("05ccd7"),Color("9c4cff")]
const INDIGO_PAPER:=Color("452584")
func _sweet(c:int)->void:
	var candy:Color=CANDY_PAPER[c%4]
	mask(0,0,0,2.815,2.151,2.192,.515,candy,GEM)
	for s:float in [-1.,1.]:
		box(s*.639,0,0,.467,2.184,2.244,PEARL,POR,Vector3(0.,16.,-18.))
		box(s*1.547,0,0,.732,1.061,1.074,PEARL,POR)
		box(s*2.138,0,0,.981,1.684,1.526,candy.lightened(.42),POR,Vector3(27.,0.,0.))
		box(s*2.734,0,0,.524,2.33,1.917,PEARL,POR,Vector3(57.,0.,0.))
	box(.271,.397,1.14,1.186,.291,.172,GLINT,LIT)

func _pinata()->void:
	joint(Toy.FRINGE,Vector3(0,15.881,-.391))
	slab(0,13.613,-1.497,11.453,10.719,17.826,2.879,INDIGO_PAPER,FUR)
	# Stagger the folded paper and the shade on alternate strips.
	for row in 4:
		for i in 20:
			var a:=TAU*(i+.5*(row%2))/20.
			var x:float=signf(sin(a))*pow(absf(sin(a)),.78)*[4.801,6.373,6.327,4.836][row]
			var z:float=signf(cos(a))*pow(absf(cos(a)),.731)*[7.4,8.731,8.765,7.762][row]-1.447
			var ctr:=Vector3(x,8.956+row*2.77+cos(7.*a)*.241,z)
			var paper:=PARTY[3+row].lightened([.081,.0,.143][i%3])
			push(ctr,Vector3(-21.8-cos(a*3.2)*6.2,rad_to_deg(a),3.214*cos(a*5.818)))
			box(0,0,0,3.441-absf(cos(a))*.454,4.379,1.967,paper,FUR)
			if i%3!=1:box(-.373,-.947,1.046,.417,2.015,.211,paper.darkened(.144))
			pop()
		slab(0,9.177+row*2.72,-1.412,[10.772,12.412,12.375,10.096][row],3.461,[15.871,17.645,17.517,16.015][row],3.066,PARTY[3+row],FUR)
	slab(0,19.03,-1.569,8.058,1.528,12.231,2.464,PINK,FUR)
	for i in 6:
		box(0,19.859,-6.162+1.9*i,1.208,.473,1.183,HONEY)
	# Stitched window over a hollow filled with sweets.
	for s:float in [-1.,1.]:
		push(Vector3(s*7.016,13.081,-3.053),Vector3(0.,s*87.,s*-5.51))
		mask(0,0,0,7.258,7.007,2.048,1.624,INDIGO_PAPER,FUR)
		mask(0,0,1.129,5.864,5.698,1.129,1.387,DEPTH)
		for i in 12:
			var a:=i*TAU/12.
			box(3.518*sin(a),3.523*cos(a),1.217,.737,2.507,.733,BISQUE,FUR,Vector3(-10.,0.,-i*30.+26.))
		push(Vector3(.58,-.235,2.167),Vector3(4.,-28.,s*36.))
		_sweet(1 if s>0 else 2)
		pop()
		pop()
		for f:float in [-1.,1.]:
			push(Vector3(s*4.417,10.568,-1.328+f*5.729),Vector3(f*-11.,0.,6.*s))
			joint(Toy.STRUT)
			for k in 4:
				var sz:=4.873-.741*minf(1,k)
				slab(0,-1.128-2.421*k,0,sz,3.117,sz+.138,1.039,PARTY[3-k],FUR)
				for b in 4:
					push(Vector3(0,-1.097-2.394*k,0),Vector3(0.,b*90.,0.))
					box(.217,.182,2.049,3.961,2.894,1.378,PARTY[3-k].lightened(.075*(b%2)),FUR,Vector3(-11.,0.,0.))
					box(1.044,-.424,2.632,.373,1.859,.463,PARTY[3-k].darkened(.253),FUR)
					pop()
			slab(0,-9.285,.128,4.784,2.004,5.067,1.271,INDIGO_PAPER,FUR)
			slab(0,-10.077,.127,4.134,.799,4.377,1.097,INDIGO)
			pop()
	# A tasselled tail has five different flutter phases.
	for i in 5:
		var root:=Vector3((i-2)*.724,16.989+(i%3)*.676,-8.767)
		joint(Toy.TWIST,root)
		var tuft:Array[Vector3]=[root]
		for k in 6:
			tuft.append(root+Vector3((i-2)*.327*k,1.021+(4.836+i*.655)*sin((k+1)*.467+i*.082),-1.679*(k+1)))
		plume(tuft,[Vector2(1.32,1.72),Vector2(1.26,1.64),Vector2(1.13,1.56),Vector2(1.12,1.51),Vector2(1.36,2.1),Vector2(1.61,3.29),Vector2(.51,2.46)],[PARTY[1+i],PARTY[1+i],PARTY[1+i],HONEY,PARTY[1+i],PARTY[1+i].lightened(.16)],FUR,Vector3.RIGHT)
	# Accordion mane with a wide open hinged muzzle, two stitched button eyes.
	joint(Toy.BRAY,Vector3(0.,14.148,4.357))
	push(Vector3(0,20.305,5.462),Vector3(-10.,0.,0.))
	for row in 5:
		var z:float=1.357+.341*row
		var w:float=[12.784,12.893,12.015,11.434,9.737][row]
		var y:float=-6.697+row*2.875
		slab(0,y,z,w,3.114,9.774,2.016,PARTY[row+1],FUR)
		for s:float in [-1.,1.]:
			for k in 4:
				box(s*(w*.5-.429),y-.466,z-4.287+k*2.347,1.661,3.992,2.297,PARTY[row+1].lightened(.073*(k%2)),FUR,Vector3(-9.,0.,s*12.173))
	slab(0,6.361,2.219,8.063,1.667,8.217,1.783,PARTY[4],FUR)
	slab(0,7.458,2.798,5.294,1.127,5.857,1.126,PARTY[2],FUR)
	# Tooth comb and red tongue.
	slab(0,-1.023,9.741,9.98,5.733,6.219,1.238,WOOD)
	mask(0,-1.689,12.893,9.385,5.773,1.649,1.127,PORT)
	mask(0,-1.831,13.346,7.794,4.857,1.018,1.282,DEPTH)
	slab(0,-4.86,10.323,9.161,1.917,8.275,1.576,BISQUE,FUR)
	slab(0,2.722,10.197,10.881,5.515,8.414,1.771,BISQUE,FUR)
	slab(0,5.537,10.009,8.417,1.613,6.349,1.414,BONE,FUR)
	for x in 6:
		box(-3.361+x*1.329,.013,14.223,1.395,1.403,1.01,PEARL,POR)
	for s:float in [-1.,1.]:
		box(s*2.247,3.913,14.361,1.764,2.563,1.17,WOOD,0,Vector3(-.9,0.,-s*15.))
		box(s*2.421,3.883,14.944,.87,1.681,.296,INDIGO)
		box(s*4.36,-2.195,12.256,1.145,3.023,2.638,BISQUE,FUR)
		push(Vector3(s*5.082,3.284,6.995),Vector3(-9.,s*49.,s*18.))
		mask(0,0,0,5.652,5.734,1.751,1.369,INDIGO)
		ring(0,0,.837,2.537,.704,1.176,HONEY,BR,12)
		mask(0,0,1.132,4.642,4.707,.987,.898,BISQUE,FUR)
		for f:float in [-1.,1.]:
			box(0,0,1.737,3.729,.759,.716,DEPTH,FUR,Vector3(0,0,45.*f))
		pop()
		joint(Toy.EARS,Vector3(s*3.367,5.373,1.08))
		push(Vector3(3.438*s,5.734,1.45),Vector3(-13.64,s*15.817,s*-24.73))
		for i in 4:
			var wid:=3.313+sin(i*1.214)*1.23
			mask(0,1.77+i*2.347,0,wid,3.942,3.341,.774,PARTY[1+i],FUR)
			box(0,1.761+i*2.347,1.613,1.684,2.518,.913,CHERRY if i==3 else INDIGO_PAPER,FUR)
		box(0,10.411,0,1.982,1.745,2.493,PINK,FUR)
		pop()
	joint(Toy.BRAY,Vector3(0,-2.702,13.952))
	for k in 6:
		var y:float=-3.461-maxf(0,k-2)*.782
		var z:float=13.165+k*.918
		box(-.214,y,z,5.034-maxi(0,k-4)*1.016,1.63,1.721,[RUBY,CHERRY,CORAL,PINK,PINK,CORAL][k],GEL,Vector3(k*10.,0.,0.))
		if k>1:box(.016,y+.734,z+.411,.371,.46,1.159,RUBY,0,Vector3(k*10.,0.,0.))
	pop()
	# Candy drops that spin as they tumble from the back pocket.
	for n in 2:
		var p:=Vector3((n*2-1)*5.611,12.143-n*3.94,-12.231-n*3.369)
		joint(Toy.CANDY,p)
		push(p,Vector3(33.,21.,35.))
		_sweet(n*3)
		pop()

const CARMINE:=Color("950535")
const VELVET_RED:=Color("bb0f41")
const COBALT_VELVET:=Color("261d68")
const DEEP_VELVET:=Color("43112c")
const CRIMSON_STAR:=["..#..","..#..","#####","..#..","..#.."]
const SUITS: Array=[
	["...#...","..###..",".#####.","#######",".#####.","..###..","...#..."],
	["..###..","..###..",".#.#.#.","#######","##.#.##","...#...","..###.."],
	[".......",".##.##.","#######","#######",".#####.","..###..","...#..."],
	["...#...","..###..",".#####.","#######","##.#.##","...#...","..###.."]]

func _court_card(index:int)->void:
	var a:=deg_to_rad(index*90.+26.)
	var at:=Vector3(14.091*sin(a),16.714+4.761*cos(2.*a),14.091*cos(a))
	joint(Toy.CARD,at)
	push(at,Vector3(-8.,12.*sin(a),12.*cos(a)))
	mask(0,0,0,5.839,8.544,.619,.773,GOLD,HOT)
	var suit:=VELVET_RED if index%2==0 else COBALT_VELVET
	for face in 2:
		push(Vector3.ZERO,Vector3(0.,face*180.,0.))
		mask(0,0,.309,5.383,8.018,.36,.57,GLAZE,POR)
		motif(SUITS[index],Vector3(0,0,.498),.56,.213,suit)
		for j:float in [-1.,1.]:
			box(j*1.811,-j*3.057,.543,.837,.854,.223,suit,0,Vector3(0.,0.,45.))
			box(-j*1.811,-j*3.057,.531,1.324,.286,.24,HONEY,LIT)
		pop()
	pop()

func _king_jewel(p:Vector3,size:float)->void:
	push(p,Vector3(0,0,45))
	box(0,0,0,3.088*size,3.088*size,1.196*size,HONEY,BR)
	box(0,0,.536*size,2.489*size,2.489*size,1.116*size,RUBY,GEM)
	box(.024*size,.01*size,.964*size,1.817*size,1.859*size,.951*size,CHERRY,GEM)
	box(-.338*size,.512*size,1.456*size,.628*size,1.439*size,.263*size,PEARL,LIT)
	pop()

func _jack()->void:
	# Winding key on an open box, with chased corner plates and lining.
	joint(J.BODY)
	slab(0,1.352,0,14.42,1.427,13.573,1.295,BLACK_GOLD,BR)
	slab(0,4.245,0,14.841,5.784,13.644,1.568,CARMINE,FUR)
	slab(0,7.647,0,15.463,1.293,14.184,1.538,HONEY,BR)
	slab(0,8.138,0,13.797,.861,12.274,1.217,DEEP_VELVET,FUR)
	slab(0,8.464,0,11.896,.731,10.928,2.714,DEPTH)
	_king_jewel(Vector3(0,4.324,6.977),1.153)
	_king_jewel(Vector3(0,4.324,-6.997),1.056)
	for s:float in [-1.,1.]:
		for f:float in [-1.,1.]:
			var x:=s*6.748
			var z:=f*6.284
			mask(x,1.122,z,2.891,2.177,2.787,.511,GOLD,BR)
			box(x,4.414,z,1.372,6.64,1.393,HONEY,BR)
			for i in 2:
				var y:=2.151+i*4.414
				box(x,y,z,2.381,1.315,2.389,GOLD,BR)
				box(x-s*1.534,y,z,2.286,.681,1.716,HONEY,BR)
				box(x,y,z-f*1.681,1.772,.634,2.758,HONEY,BR)
				box(x-s*1.946,y+.59*(1.-2.*i),z,.558,1.493,1.653,HONEY,BR)
		box(0,1.716,6.732*s,11.871,.661,.795,HONEY,BR)
		box(s*7.413,1.716,0,.679,.681,10.497,HONEY,BR)
	push(Vector3(0,7.694,-6.36),Vector3(-36.,0.,0.))
	mask(0,5.263,0,14.847,11.683,1.711,1.346,GOLD,BR)
	mask(0,5.443,.283,13.548,10.498,1.916,1.174,CARMINE,FUR)
	mask(0,5.387,1.188,11.844,8.845,.551,.958,DEEP_VELVET,FUR)
	mask(0,5.387,-1.008,12.551,9.394,1.038,1.089,COBALT_VELVET,FUR)
	push(Vector3(0,5.316,-1.654),Vector3(0.,180.,0.))
	_king_jewel(Vector3.ZERO,1.491)
	pop()
	for s:float in [-1.,1.]:
		box(s*4.439,.157,.756,3.197,2.169,2.182,GOLD,BR)
		motif(CRIMSON_STAR,Vector3(s*4.62,8.418,1.531),.561,.254,HONEY,BR)
	pop()
	push(Vector3(7.171,4.563,.2),Vector3(0,90.,0.))
	joint(Toy.CRANK)
	ring(0,0,0,1.594,.896,1.641,HONEY,BR)
	box(0,0,1.211,1.611,1.575,3.494,GOLD,BR)
	for s:float in [-1.,1.]: ring(1.484*s,0,3.084,1.56,.891,.966,HONEY,BR)
	pop()
	joint(Toy.JACK,Vector3(0,8.97,0))
	_coil(Vector3(0,8.648,0),2.894,9.701,3.507,1.302,GOLD,51)
	for i in 4: _court_card(i)
	# The clown's back and lapels read at a 3/4 overhead camera.
	joint(Toy.JEST,Vector3(0,18.139,0))
	slab(0,17.848,0,8.936,1.487,7.683,2.192,BLACK_GOLD,BR)
	slab(0,19.381,0,9.461,2.553,7.374,1.691,DEEP_VELVET,FUR)
	slab(0,21.274,0,8.887,3.426,7.248,1.74,CARMINE,FUR)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,i*30.,0.))
		push(Vector3(0,19.063,4.283),Vector3(-25.7,0.,0.))
		taper(0,0,0,Vector2(3.761,1.82),Vector2(1.94,.92),6.537,VELVET_RED if i in [1,2,5,6,7,10,11] else COBALT_VELVET,FUR)
		taper(0,-3.219,.041,Vector2(4.09,2.16),Vector2(3.65,1.98),.831,HONEY,BR)
		taper(0,-3.936,.045,Vector2(.84,1.11),Vector2(3.76,2.01),1.06,GLAZE,FUR)
		box(0,-2.018,.741,.731,.773,.332,GOLD,BR,Vector3(0,0,45.))
		pop()
		pop()
	for s:float in [-1.,1.]:
		joint(Toy.GLOVE,Vector3(s*3.279,21.421,-.014))
		push(Vector3(s*3.141,21.628,.027),Vector3(8.716,-17.241*s,23.62*s))
		for j in 4:
			mask((j*1.34+1.353)*s,0,0,1.924,3.427,3.465,.637,CARMINE if j%2==0 else DEEP_VELVET,FUR)
		box(s*6.528,0,0,2.681,4.729,4.676,VELVET_RED,FUR)
		for f:float in [-1.,1.]:box(s*6.532+f*1.089,0,0,.665,5.047,5.038,HONEY,BR)
		mask(s*8.822,0,0,3.573,3.641,2.281,.613,GLAZE,FUR)
		for finger in 3:
			push(Vector3(s*10.09,(finger-1)*.987,0),Vector3(0.,1.93,(finger-1)*17.8*s))
			mask(s*1.239,0.,0.,2.883-.346*absf(finger-1),1.12,1.274,.323,GLAZE,FUR)
			pop()
		box(s*8.85,2.012,.426,1.173,2.889,1.568,GLAZE,FUR,Vector3(0.,0.,-19.*s))
		pop()
	joint(Toy.JEST,Vector3(0,18.139,0))
	for i in 16:
		push(Vector3(0,23.519,0),Vector3(0.,22.5*i,0.))
		box(0,.346,4.164,2.072,1.753,3.22,BISQUE,FUR,Vector3(21.,0,0))
		box(0,.818,4.664,1.658,1.546+1.047*(i%2),3.171,GLAZE,FUR,Vector3(-27.418,0,0))
		pop()
	_king_jewel(Vector3(0,22.668,5.364),1.012)
	# One luminous cat eye, crescent grin and two flopping tips with bells.
	slab(0,28.539,.22,10.086,7.765,8.68,2.241,DEPTH,FUR)
	slab(0,28.454,.36,11.342,4.827,9.221,2.341,DEEP_VELVET,FUR)
	for s:float in [-1.,1.]:
		box(s*4.588,29.067,3.825,2.099,4.438,3.149,DEEP_VELVET,FUR,Vector3(0,s*22.,0))
	mask(0,28.319,4.218,9.241,5.463,2.945,1.408,DEPTH)
	mask(0,29.188,5.629,8.874,4.493,1.413,1.378,Color("ff8200"),HOT)
	mask(0,29.267,6.126,5.631,4.431,1.139,1.267,HONEY,LIT)
	joint(Toy.GRIN,Vector3(0,29.146,6.863))
	mask(0,29.207,6.783,1.972,4.067,.772,.614,DEPTH,EYE)
	box(-.641,30.193,7.357,.873,.923,.549,GLINT,LIT)
	joint(Toy.JEST,Vector3(0,18.139,0))
	for j in 9:
		var f:float=j-4.
		var y:=25.886+pow(f*.284,2.)
		box(f*.943,y,5.374-absf(f)*.083,.975,1.235-.131*(j%2),1.184,IVORY,POR,Vector3(.0,0,7.8*f))
	slab(0,31.932,0,14.563,1.042,13.788,3.512,CARMINE,FUR)
	slab(0,32.679,0,14.741,.791,13.931,3.602,HONEY,BR)
	for s:float in [-1.,1.]:
		push(Vector3(s*7.147,31.767,0),Vector3(0,0.,s*-16.))
		box(0,-.854,0,1.592,3.287,4.553,CARMINE,FUR)
		mask(0,-2.979,0,2.718,2.817,2.626,.703,HONEY,BR)
		pop()
		joint(Toy.BELL,Vector3(s*2.281,33.212,.163))
		var dye:=COBALT_VELVET if s<0 else VELVET_RED
		var points:Array[Vector3]=[Vector3(2.619,34.,.08),Vector3(3.671,35.928,-.414),Vector3(5.136,37.467,-1.097),Vector3(7.231,38.159,-1.635),Vector3(9.356,37.038,-1.236),Vector3(10.881,35.187,-.695),Vector3(11.287,33.289,-.312)]
		for k in points.size():
			var p:=points[k]
			var w:=6.812-k*.872
			var d:=9.813-k*1.329
			slab(p.x*s,p.y,p.z,w,3.783-k*.348,d,w*.191,dye,FUR)
			if k in [1,3]:
				motif(CRIMSON_STAR,Vector3(p.x*s,p.y+.067,p.z+d*.512),.555,.381,HONEY,BR)
				box(p.x*s,p.y+1.794,p.z,.997,.48,2.555,GOLD,BR,Vector3(0,31.,0.))
				box(p.x*s,p.y+1.763,p.z,2.414,.457,.938,HONEY,BR,Vector3(0,31.,0.))
		mask(11.28*s,31.712,-.27,3.443,3.712,3.296,.736,GOLD,BR)
		box(11.28*s,31.464,-.141,3.673,.631,3.511,HONEY,BR)
		box(11.28*s,30.795,1.371,.642,1.156,.52,WOOD)
