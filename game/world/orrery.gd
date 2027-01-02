extends "res://world/meridian.gd"
## An open clockwork planetarium. The floor dials are stationary, the shafts,
## wheels and verge beneath are driven by a common escapement.
const Face := preload("res://world/dial.gdshader")
const Celestial := preload("res://world/celestial.gdshader")
const Crystal := preload("res://world/crystal.gdshader")
const NAVY := Color("253158")
const BLUE := Color("344477")
const INK := Color("191833")
const STEEL := Color("6879a1")
const TEAL := Color("087f9a")
const AZURE := Color("6deaff")
const COPPER := Color("bd7549")
const CHAMPAGNE := Color("ffca67")
const BERRY := Color("ee147c")
const IVORY := Color("ffe6b5")
const LEMON := Color("fff08c")
const HUB := Vector3(-12.394,1.933,7.074)
const DOME := Vector3(13.328,2.69,-5.214)
const RADIANT := Vector3(9.314,-8.947,-25.867)

var _wheels: Array[Node3D] = []
var _rpm := PackedFloat32Array()
var _inclination: Array[Basis] = []
var _ships: Array[Node3D] = []
var _pendulum: Node3D
var _telescope: Node3D
var _armillary: Node3D

func _draw(_torrent: Material) -> void:
	var disk_faces := Faces.new()
	for j in layout.dials.size():
		_platform(j,disk_faces)
	var shell := _lit(Face)
	disk_faces.attach(root,"Gilded compass roses",shell)
	_rim()
	_verge()
	_counterweights()
	_sundial()
	_observatory()
	_armillary_globe()
	_skies()
	_carillon()
	_transit_circle()

func _lit(shader: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	_flows.append(mat)
	return mat

func _spin(wheel: Node3D, p: Vector3, rate: float, face := Basis.IDENTITY) -> void:
	_wheels.append(wheel)
	_rpm.append(rate)
	_inclination.append(face)
	wheel.position = p

func _platform(j: int, skin: Faces) -> void:
	var dial := layout.dials[j]
	var p := Vector3(dial.x,0,dial.y)
	var r := dial.z+0.315
	# The overlapping discs have a tiny offset to keep decals and foundations
	# distinct. The road itself spans the gaps without a height change.
	var centre := p - Vector3.UP*(0.0011*j+0.002)
	var tint := [BLUE,NAVY,Color("215371"),Color("275671"),TEAL,NAVY,Color("286176")][j%7] as Color
	tint.a = [0.0,0.65,0.34,1.0,0.65,0.34,0.34,0.0,1.0,0.0,0.65,0.65,0.0,1.0][j]
	var n := 40
	for i in n:
		var a := Vector2.from_angle(i*TAU/n)
		var b := Vector2.from_angle((i+1)*TAU/n)
		skin.triangle(centre,centre + r*Vector3(a.x,0,a.y),centre + r*Vector3(b.x,0,b.y),tint)
		skin.uv.append(Vector2.ZERO)
		skin.uv.append(a)
		skin.uv.append(b)
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	_collar(-0.181,r*0.993,0.311,0.287,COPPER,32)
	_collar(-0.069,r*0.996,0.066,0.08,CHAMPAGNE,32)
	_collar(-0.494,r-0.368,0.416,0.213,INK,20)
	_collar(-0.791,r-0.471,0.121,0.127,GOLD,20)
	_collar(-1.021,r*0.722,0.487,0.23,NAVY,20)
	_collar(-1.293,r*0.695,0.156,0.215,COPPER,20)
	_collar(-1.648,r*0.414,0.68,0.315,INK)
	_collar(-1.987,r*0.422,0.145,0.178,TEAL)
	disk(Vector3(0,-2.21,0),r*0.32,0.316,BLUE)
	disk(Vector3(0,-2.443,0),r*0.208,0.229,COPPER)
	for i in 16:
		var axis := Basis(Vector3.UP,i*TAU/16)
		var e := p + axis * Vector3(0,0,r+0.198)
		if _buried(j,Vector2(e.x,e.z)):
			continue
		blocks.frame = Transform3D(axis,p)
		blocks.put(0,-0.732,r-0.503,0.328,1.221,0.336,STEEL)
		blocks.put(0,-1.178,r-0.637,0.412,0.31,0.464,BLUE)
		blocks.put(0,-0.531,r-0.283,0.192,0.582,0.192,TEAL)
		blocks.put(0,-0.836,r-0.271,0.337,0.145,0.289,CHAMPAGNE)
		blocks.put(0,-0.148,r-0.051,0.307,0.265,0.213,GOLD)
		blocks.put(0,-0.156,r+0.073,0.108,0.107,0.089,IVORY)
		if layout.road_distance_squared(Vector2(e.x,e.z)) > 1.516:
			blocks.put(0,0.086,r-0.041,0.241,0.193,0.187,COPPER)
			blocks.put(0,0.199,r-0.041,0.26,0.077,0.215,CHAMPAGNE)
			blocks.put(0,0.242,r-0.041,0.13,0.082,0.129,TEAL,Basis(Vector3.UP,PI*0.25))
		blocks.glow = 1.77
		blocks.put(0,-0.582,r-0.174,0.072,0.255,0.042,AZURE)
		blocks.glow = 0.0
	blocks.frame = Transform3D.IDENTITY
	var count := 28 if r > 3.1 else 20
	_gear(p-Vector3.UP*(0.314+0.124*(j%2)),r+0.19,count,(-1.0 if j%2 else 1.0)*0.744/count,false)

func _buried(j: int, p: Vector2) -> bool:
	for k in layout.dials.size():
		if j == k:
			continue
		var d := layout.dials[k]
		if Vector2(d.x,d.y).distance_squared_to(p) < pow(d.z+0.19,2):
			return true
	return false

func _collar(y: float, r: float, h: float, w: float, tone: Color, n := 12) -> void:
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*y),r,h,w,tone,n)

func _gear(p: Vector3, r: float, n: int, rate: float, open := true) -> void:
	var previous := blocks
	blocks = Voxels.new()
	var trim := CHAMPAGNE if open else COPPER
	var tooth := (1.62 if open else 2.11)*r/n
	_collar(0,r-tooth*0.79,0.148,tooth*1.354,trim,n)
	_collar(0.081,r-tooth*1.4,0.059,tooth*0.782,GOLD,n)
	for i in n:
		blocks.frame = Transform3D(Basis(Vector3.UP,i*TAU/n),Vector3.ZERO)
		blocks.put(0,0,r-tooth*0.383,tooth*1.68,.236 if open else .411,tooth*1.93,CHAMPAGNE if i%2==0 and open else (GOLD if open else COPPER))
		if not open:
			blocks.put(0,.174,r+tooth*.086,tooth*1.76,.071,tooth*.963,CHAMPAGNE)
			blocks.detail().put(.0,.0,r+.613*tooth,tooth*.617,.109,.043,GOLD)
		elif i%4==0:
			blocks.put(0,0.117,r-tooth*0.211,tooth*0.552,0.031,tooth*0.501,TEAL)
		if open and i%3 == 0:
			blocks.put(0,0,r*0.453,0.171,0.112,r*0.878,trim)
	blocks.frame = Transform3D.IDENTITY
	if open:
		disk(Vector3.ZERO,r*0.234,0.27,BRASS)
		disk(Vector3.UP*0.152,r*0.18,0.19,GOLD)
		disk(Vector3.UP*0.287,r*0.11,0.18,BERRY,8)
	_spin(blocks.attach(root,"Meshing gear",material),p,rate)
	blocks = previous

func _rim() -> void:
	# Join the hanging clocks with the engraved elliptical casing.
	var count := 116
	for i in count:
		var a := float(i)*TAU/count
		var b := float(i+1)*TAU/count
		var h := -1.503+0.68*cos(a+0.66) - 0.756*pow(maxf(0.0,sin(a)),7)
		var k := -1.503+0.68*cos(b+0.66) - 0.756*pow(maxf(0.0,sin(b)),7)
		var p := Vector3(16.23*cos(a),h,10.026*sin(a)-0.459)
		var q := Vector3(16.23*cos(b),k,10.026*sin(b)-0.459)
		var t := q-p
		var n := Vector3(cos(a)*0.618,0,sin(a)).normalized()
		var rot := Basis.looking_at(n)
		var m := (p+q)*0.5
		blocks.beam(p,q,0.532,0.714,BRASS if i%3==1 else COPPER)
		blocks.beam(p+Vector3.UP*0.284,q+Vector3.UP*0.284,0.562,0.079,CHAMPAGNE)
		blocks.beam(p+Vector3.DOWN*0.359,q+Vector3.DOWN*0.359,0.423,0.124,NAVY)
		blocks.beam(p+n*0.273,q+n*0.273,0.026,0.04,BRASS)
		blocks.beam(p+n*0.268+Vector3.UP*0.163,q+n*0.268+Vector3.UP*0.163,0.042,0.041,GOLD)
		blocks.box(p+n*0.251,Vector3(0.071,0.629,0.061),BRASS,rot)
		blocks.box(m+Vector3.UP*0.355,Vector3(t.length()*0.822,0.057,0.392),COPPER,rot)
		for side in [-1.0,1.0]:
			blocks.box(m+Vector3.UP*0.399+t*side*0.311,Vector3(0.071,0.044,0.071),CHAMPAGNE,rot)
		if i%3==1:
			blocks.box(m+n*0.276,Vector3(t.length()*0.625,0.59,0.186),GOLD,rot)
			blocks.box(m+n*0.383,Vector3(0.213,0.222,0.171),TEAL,rot*Basis(Vector3.BACK,PI*0.25))
		if i%6==1:
			blocks.beam(m-n*0.51,m-n*2.79,0.49,0.465,STEEL)
			blocks.box(m-n*0.642-Vector3.UP*0.558,Vector3(0.602,2.712,0.732),BLUE,rot)
			blocks.box(m-n*0.642-Vector3.UP*1.776,Vector3(0.666,0.209,0.78),COPPER,rot)
			blocks.box(m-n*0.642+Vector3.UP*0.651,Vector3(0.741,0.38,0.824),COPPER,rot)
			blocks.box(m-n*0.642-Vector3.UP*1.275,Vector3(0.627,0.651,0.753),TEAL,rot)
			blocks.box(m-n*0.642-Vector3.UP*2.182,Vector3(0.381,0.655,0.419),INK,rot)
			lantern(m-n*0.642+Vector3.UP*0.811,0.849,i%12==7)

func _verge() -> void:
	_gear(Vector3(-1.92,-1.021,6.218),1.821,24,0.142)
	_gear(Vector3(3.933,-1.424,7.872),1.712,24,-0.142)
	_gear(Vector3(-3.027,-1.412,8.510),0.941,15,-0.2272)
	_gear(Vector3(9.912,-1.275,6.988),1.574,21,0.139)
	blocks.put(0.98,-0.878,6.425,0.472,0.96,2.031,BRASS)
	blocks.put(0.98,-0.89,7.278,0.802,0.748,0.344,GOLD)
	blocks.put(0.98,-0.89,7.482,0.467,0.469,0.154,TEAL,Basis(Vector3.BACK,PI*0.25))
	var previous := blocks
	blocks = Voxels.new()
	blocks.put(0,-0.825,0,0.094,1.702,0.106,CHAMPAGNE)
	for h in [-0.153,-0.371,-0.51,-1.285,-1.462,-1.583]:
		blocks.put(0,h,0,0.21,0.073,0.201,GOLD)
	blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*0.5),Vector3(0,-2.439,0))
	_collar(0,0.899,0.16,0.078,GOLD,24)
	for i in 6:
		var rot := Basis(Vector3.UP,i*TAU/6)
		blocks.box(rot*Vector3(0,0,0.786),Vector3(0.056,0.047,0.134),CHAMPAGNE,rot)
	blocks.frame = Transform3D.IDENTITY
	for i in range(-4,5):
		var r := 0.437 - 0.077*absf(i)
		blocks.glow = 1.513 if i%2==0 else 0.888
		blocks.put(0,-2.438+i*0.139,0,r*1.52,0.147,r*1.52,BERRY,Basis(Vector3.UP,PI*0.25))
		blocks.put(-r*0.412,-2.39+i*0.139,r*0.517,0.062,0.093,0.065,Color("ffbded"))
	blocks.glow = 0.0
	blocks.put(0,-3.311,0,0.224,0.326,0.219,GOLD)
	_pendulum = blocks.attach(root,"Ruby pendulum",material)
	_pendulum.position = Vector3(0.98,-0.619,7.521)
	blocks = previous
	accent(Vector3(0.99,-2.75,7.541),2.511,4.212,BERRY,2)

func _counterweights() -> void:
	# Four stepped balance weights hang beneath the clock rim, each with
	# two chains and a light well cut through the dark metal casing.
	for mount: float in [.531,1.063,2.041,2.673]:
		var h := -1.503+.68*cos(mount+.66)-.756*pow(sin(mount),7)
		var p := Vector3(16.23*cos(mount),h,10.026*sin(mount)-.459)
		var n := Vector3(.618*cos(mount),0,sin(mount)).normalized()
		var drop := 1.376+.439*cos(mount*8.)
		blocks.frame = Transform3D(Basis.looking_at(-n),p+n*.311)
		for s: float in [-1.,1.]:
			blocks.put(.39*s,-.308,0,.198,.626,.371,COPPER)
			for i in 6:
				var y := -.401-(i+.5)*(drop-.4)/6.
				blocks.put(.39*s,y,0,.081 if i%2 else .149,(drop-.4)/6.+.035,.094,CHAMPAGNE)
			blocks.put(.394*s,-drop-.474,0,.148,.871,.414,GOLD)
		for k in 4:
			var y := -drop-.16*k
			var r := .52-.041*k
			blocks.put(0,y,0,r*2.,.151,r*1.52,COPPER if k==0 else NAVY)
		blocks.put(0,-drop-.63,0,.938,.164,.663,BRASS)
		blocks.put(0,-drop-.749,0,.956,.077,.671,CHAMPAGNE)
		blocks.put(0,-drop-.966,0,.516,.357,.556,TEAL)
		blocks.put(0,-drop-1.18,0,.411,.109,.438,GOLD)
		blocks.glow = 1.672
		flat_star(Vector3(0,-drop-.331,.421),.502,AZURE if mount<1.5 else BERRY)
		blocks.glow = 0.
	blocks.frame = Transform3D.IDENTITY

func _portal(base: Vector3, yaw: float) -> void:
	var turn := Basis(Vector3.UP,yaw-0.942)*Basis(Vector3.RIGHT,0.126)
	turn = turn.scaled(Vector3.ONE*.799)
	var frame := Transform3D(turn,base+Vector3(-.213,-.047,.301))
	threshold(frame,2.562,2.557,true)
	var hub := frame * Vector3(0,1.193,-0.227)
	var previous := blocks
	blocks = Voxels.new()
	_collar(0,1.699,0.502,0.297,GOLD,24)
	_collar(0.174,1.596,0.268,0.235,NAVY,24)
	blocks.glow = 1.55
	_collar(0.158,1.383,0.227,0.067,Color("c749ff"),24)
	blocks.glow = 0.0
	for i in 16:
		var a := Basis(Vector3.UP,i*TAU/16)
		blocks.box(a*Vector3(0,0,1.799),Vector3(0.412,0.563,0.464),COPPER,a)
		blocks.box(a*Vector3(0,0.29,1.864),Vector3(0.257,0.064,0.317),CHAMPAGNE,a)
		blocks.box(a*Vector3(0,0.343,1.869),Vector3(0.118,0.041,0.116),TEAL,a)
	_spin(blocks.attach(root,"Gate sprocket",material),hub,0.112,turn*Basis(Vector3.RIGHT,PI*0.5))
	blocks = previous
	blocks.frame = frame
	for s in [-1.0,1.0]:
		for j in 2:
			blocks.put(s*(1.663+j*.344),0.683-j*0.18,0.116,0.519,1.473-j*0.341,0.644,BLUE)
			blocks.put(s*(1.663+j*.344),1.4-j*0.34,0.116,0.598,0.207,0.734,GOLD)
		blocks.put(s*1.689,0.167,0.112,0.72,0.389,1.028,COPPER)
		blocks.put(s*1.712,0.879,0.461,0.307,0.782,0.092,TEAL)
		lantern(Vector3(s*1.709,1.519,0.12),0.965,true)
		flat_star(Vector3(s*1.712,0.899,0.52),0.324,CHAMPAGNE)
	blocks.frame = Transform3D.IDENTITY
	accent(frame*Vector3(0,1.229,0.711),5.8,4,Color("c767ff"))

func _sundial() -> void:
	# The golden equatorial, ecliptic and polar rings use different
	# inclinations and speeds, with a common Sun at the centre.
	blocks.frame = Transform3D(Basis.IDENTITY,Vector3(HUB.x,0,HUB.z))
	# A cantilever from the western dial keeps the spinning hoops away
	# from occupied tiles. The bearings sit on their own lower terrace.
	disk(Vector3.DOWN*.511,1.551,.983,BLUE,16)
	disk(Vector3.DOWN*.039,1.59,.121,COPPER,16)
	disk(Vector3.DOWN*1.016,1.321,.223,GOLD,16)
	for i in 12:
		var axis:=Basis(Vector3.UP,i*PI/6.)
		blocks.box(axis*Vector3(.0,-.531,1.513),Vector3(.211,.91,.216),GOLD,axis)
		blocks.box(axis*Vector3(.0,-.491,1.437),Vector3(.344,.633,.219),NAVY,axis)
		blocks.box(axis*Vector3(.0,-.951,1.419),Vector3(.411,.149,.284),CHAMPAGNE,axis)
	disk(Vector3.UP*0.112,1.27,0.245,STEEL,16)
	disk(Vector3.UP*0.315,1.074,0.247,TEAL,12)
	_collar(0.443,1.08,0.073,0.11,CHAMPAGNE)
	disk(Vector3.UP*0.512,0.744,0.124,COPPER)
	for i in 12:
		var a := Basis(Vector3.UP,TAU*i/12)
		blocks.box(a*Vector3(0,0.323,1.079),Vector3(0.126,0.259,0.111),GOLD,a)
	blocks.frame = Transform3D.IDENTITY
	var previous := blocks
	for i in 3:
		blocks = Voxels.new()
		var r := 2.03-i*.233
		_collar(0,r,0.211,0.117,GOLD,40)
		_collar(0.103,r+0.019,0.046,0.134,CHAMPAGNE,40)
		_collar(-0.093,r+0.019,0.046,0.134,COPPER,40)
		for j in 40:
			blocks.frame = Transform3D(Basis(Vector3.UP,j*TAU/40),Vector3.ZERO)
			blocks.put(0,0,r+0.022,0.035,0.104,0.034,BRASS)
			if j%5==0:
				blocks.put(0,0,r-0.04,0.214,0.271,0.215,CHAMPAGNE)
				blocks.glow = 1.53
				blocks.put(0,0,r+0.098,0.105,0.095,0.062,AZURE)
				blocks.glow = 0.0
		blocks.frame = Transform3D.IDENTITY
		var tilt := Basis.from_euler([Vector3(0.2,0,-0.225),Vector3(1.293,-0.39,0),Vector3(1.29,1.13,0)][i])
		_spin(blocks.attach(root,"Armillary hoop",material),HUB,[0.136,-0.201,0.134][i],tilt)
	blocks = Voxels.new()
	blocks.glow = 2.17
	blocks.box(Vector3.ZERO,Vector3.ONE*0.657,CHAMPAGNE)
	blocks.glow = 2.436
	for i in 16:
		var axis := Basis(Vector3.UP,i*2.39996) * Basis(Vector3.RIGHT,asin(2.0*(i+0.5)/16-1.0))
		blocks.box(axis*Vector3(0,0,0.4),Vector3(0.124,0.123,0.428),LEMON,axis)
		blocks.box(axis*Vector3(0,0,0.694),Vector3.ONE*0.071,LEMON,axis)
	blocks.glow = 0.0
	_armillary = blocks.attach(root,"Corona",material,false)
	_armillary.position = HUB
	blocks = previous
	accent(HUB,5.713,4.839,Color("ffab18"))

func _helmet(p: Vector3, r: float, globe: bool) -> void:
	var bubble := MeshInstance3D.new()
	var glass := SphereMesh.new()
	glass.radial_segments = 48
	glass.rings = 14
	glass.radius = r
	glass.height = r
	glass.is_hemisphere = true
	bubble.mesh = glass
	bubble.position = p
	var mat := _lit(Crystal)
	mat.set_shader_parameter("globe",globe)
	bubble.material_override = mat
	bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(bubble)

func _observatory() -> void:
	var p := Vector3(DOME.x,0,DOME.z)
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	# The observatory is cantilevered from the hour dial, keeping the
	# approach visible until the last metre of the luminous track.
	disk(Vector3.DOWN*0.237,2.649,0.381,BLUE,20)
	_collar(-0.112,2.673,0.123,0.107,CHAMPAGNE,20)
	_collar(-0.42,2.593,0.087,0.173,COPPER,20)
	for i in range(-4,5):
		var angle := PI*0.5+TAU*i/20.0
		var radial := Basis(Vector3.UP,angle)
		blocks.beam(radial*Vector3(0,-0.414,2.548),radial*Vector3(0,-1.817,1.083),0.239,0.267,STEEL)
		blocks.box(radial*Vector3(0,-0.367,2.64),Vector3(0.291,0.411,0.257),GOLD,radial)
	disk(Vector3.UP*0.156,2.547,0.343,STEEL,16)
	disk(Vector3.UP*0.404,2.376,0.261,NAVY,16)
	_collar(0.49,2.423,0.087,0.122,GOLD,16)
	disk(Vector3.UP*1.399,2.119,1.926,BLUE,16)
	_collar(2.28,2.231,0.157,0.268,COPPER,16)
	disk(Vector3.UP*2.483,2.492,0.257,STEEL,16)
	_collar(2.607,2.512,0.086,0.197,CHAMPAGNE,16)
	disk(Vector3.UP*2.636,2.352,0.095,NAVY,16)
	var bore := -1.343
	for i in 16:
		var yaw := bore + i*TAU/16
		var door := i == 0 or i == 3
		blocks.frame = Transform3D(Basis(Vector3.UP,yaw),p)
		blocks.put(0,1.324,2.13,0.685,1.53,0.424,INK)
		blocks.put(0,1.941,2.168,0.491,0.436,0.479,BRASS)
		blocks.put(0,1.862,2.36,0.624,0.223,0.123,GOLD)
		var h := 1.329 if door else 0.793
		var y := 1.747-h*0.5
		blocks.glow = 1.779
		blocks.put(0,y,2.367,0.529,h,0.052,LEMON if door else Color("ff9e3b"))
		blocks.put(0,1.773,2.367,0.355,0.15,0.055,LEMON if door else LAMP)
		blocks.glow = 0.0
		blocks.put(0,1.523,2.403,0.544,0.051,0.069,COPPER)
		for s in [-1.0,1.0]:
			blocks.put(s*0.144,y,2.396,0.044,h+0.011,0.042,BRASS)
			blocks.put(s*0.294,y+0.009,2.401,0.064,h+0.119,0.076,CHAMPAGNE)
		blocks.put(0.434,1.399,2.261,0.188,1.783,0.366,STEEL)
		blocks.put(0.434,1.417,2.458,0.061,1.55,0.056,IVORY)
		blocks.put(0.451,2.173,2.292,0.268,0.227,0.466,COPPER)
		blocks.put(0.453,0.604,2.333,0.267,0.221,0.461,GOLD)
		if door:
			bell(Vector3(0,2.045,2.522),0.677)
			for j in 5:
				blocks.put(0,0.276-0.063*j,2.467+j*0.121,0.907,0.128,0.431,STEEL)
		elif i%2==0:
			blocks.put(0,1.332,2.444,0.457,1.485,0.081,TEAL)
			blocks.put(0,0.709,2.43,0.327,0.425,0.118,TEAL,Basis(Vector3.BACK,PI*0.25))
			blocks.put(0,1.988,2.502,0.571,0.087,0.08,CHAMPAGNE)
			flat_star(Vector3(0,1.552,2.501),0.43,CHAMPAGNE)
		if i%2:
			lantern(Vector3(0,2.647,2.361),0.823)
		blocks.frame = Transform3D(Basis(Vector3.UP,yaw),DOME)
		for j in 10:
			var arc := (j+0.5)*PI/20.0
			var axis := Basis(Vector3.RIGHT,-arc)
			blocks.box(axis*Vector3(0,0,2.143),Vector3(0.063,0.357,0.099),GOLD,axis)
			if j%3==0:
				blocks.box(axis*Vector3(0,0,2.191),Vector3(0.079,0.083,0.056),CHAMPAGNE,axis)
	blocks.frame = Transform3D(Basis.IDENTITY,DOME)
	for j in 4:
		var a := (j*3+0.55)*PI/20.0
		_collar(sin(a)*2.138,cos(a)*2.138,0.047,0.054,COPPER,32)
	_collar(0.019,2.214,0.12,0.126,COPPER,32)
	disk(Vector3.UP*2.097,0.631,0.143,NAVY)
	disk(Vector3.UP*2.156,0.547,0.126,GOLD)
	disk(Vector3.UP*2.261,0.312,0.159,BRASS)
	blocks.put(0,2.608,0,0.119,0.689,0.119,CHAMPAGNE)
	blocks.glow = 1.166
	flat_star(Vector3(0,2.977,0),0.664,LEMON)
	blocks.glow = 0.0
	# A physical rotating chart is visible through the observatory dome.
	disk(Vector3.UP*0.169,0.839,0.271,TEAL)
	blocks.put(0,0.494,0,0.115,0.764,0.127,GOLD)
	blocks.glow = 2.871
	blocks.put(0,0.899,0,0.44,0.441,0.44,AZURE,Basis(Vector3.BACK,PI*0.25))
	blocks.glow = 0.0
	blocks.frame = Transform3D.IDENTITY
	_helmet(DOME,2.147,false)
	_orbit(DOME+Vector3.UP*0.648,1.434,0.359,0.29,CHAMPAGNE)
	accent(DOME+Vector3.UP,6.177,4.613,Color("74d5ff"))
	accent(p+Vector3(-2.363,1.411,1.543),3.292,3.774,LAMP)
	_scope()

func _scope() -> void:
	var anchor := DOME+Vector3(-0.925,0,2.139)
	blocks.frame = Transform3D(Basis.IDENTITY,anchor)
	disk(Vector3.DOWN*0.022,0.612,0.212,BLUE)
	disk(Vector3.UP*0.144,0.513,0.148,GOLD)
	disk(Vector3.UP*0.274,0.336,0.18,BRASS)
	var turn := Basis(Vector3.UP,-1.079)
	blocks.frame = Transform3D(turn,anchor)
	for s in [-1.0,1.0]:
		blocks.put(s*0.314,0.621,0,0.131,0.835,0.396,NAVY)
		blocks.put(s*0.391,0.931,0,0.088,0.286,0.282,CHAMPAGNE,Basis(Vector3.RIGHT,PI*0.25))
	blocks.frame = Transform3D.IDENTITY
	var prev := blocks
	blocks = Voxels.new()
	disk(Vector3.UP*0.731,0.322,2.236,GOLD,12)
	disk(Vector3.UP*1.489,0.371,0.927,COPPER,12)
	disk(Vector3.UP*1.529,0.379,0.579,GOLD,12)
	for i in [-0.443,-0.241,0.21,0.839,1.126,1.843,2.061]:
		var r := 0.367 if i < 1 else 0.439
		_collar(i,r,0.078,0.138,NAVY)
		_collar(i+0.05,r+0.012,0.041,0.142,CHAMPAGNE)
	disk(Vector3.UP*1.951,0.371,0.064,INK)
	blocks.glow = 1.713
	disk(Vector3.UP*1.985,0.263,0.042,Color("447dfa"))
	disk(Vector3(-0.104,2.022,-0.086),0.053,0.024,AZURE,8)
	blocks.glow = 0.0
	_telescope = blocks.attach(root,"Meridian telescope",material)
	_telescope.position = anchor+Vector3.UP*0.947
	blocks = prev

func _orbit(p: Vector3, r: float, angle: float, speed: float, col: Color) -> void:
	var prev := blocks
	blocks = Voxels.new()
	_collar(0,r,0.026,0.025,CHAMPAGNE,32)
	blocks.glow = 0.618
	blocks.put(0,0,r,r*0.211,r*0.21,r*0.211,col)
	blocks.glow = 0.0
	blocks.put(0,0,-r,r*0.107,r*0.107,r*0.107,GOLD)
	_spin(blocks.attach(root,"Meridian planet",material),p,speed,Basis(Vector3.BACK,angle))
	blocks = prev

func _armillary_globe() -> void:
	for idx in [3,4,5]:
		var zone := layout.props[idx]
		var r := zone.z-0.039
		var p := Vector3(zone.x,0,zone.y)
		blocks.frame = Transform3D(Basis.IDENTITY,p)
		disk(Vector3.UP*0.082,r,0.191,COPPER)
		disk(Vector3.UP*0.214,r*0.948,0.139,NAVY)
		for j in 12:
			var a := Basis(Vector3.UP,j*TAU/12)
			blocks.box(a*Vector3(0,0.217,r*0.959),Vector3(0.105,0.242,0.129),CHAMPAGNE,a)
		blocks.put(0,0.431,0,0.106,0.394,0.109,BRASS)
		blocks.frame = Transform3D.IDENTITY
		var c := p+Vector3.UP*0.299
		var core := c+Vector3.UP*(0.288*r)
		_helmet(c,r*0.917,true)
		_orbit(core,r*0.684,-0.287,0.641,CHAMPAGNE)
		_orbit(core,r*0.466,0.358,-0.79,AZURE)
		blocks.glow = 1.511
		blocks.box(core,Vector3.ONE*r*0.233,LEMON,Basis(Vector3.UP,0.476))
		blocks.glow = 0.0

func _skies() -> void:
	# Both planet and rings are three-dimensional. They remain well below the
	# play surface even when the player turns the camera through 180 degrees.
	var sky := _lit(Celestial)
	var planet := SphereMesh.new()
	planet.radius = 4.032
	planet.height = planet.radius*2
	planet.radial_segments = 72
	planet.rings = 34
	var body := MeshInstance3D.new()
	body.name = "Viridian"
	body.mesh = planet
	var orbit := Basis(Vector3.BACK,-.347)*Basis(Vector3.RIGHT,-.333)
	body.transform = Transform3D(orbit,RADIANT)
	body.material_override = sky
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(body)
	var rings := Faces.new()
	rings.top(Vector3.ZERO,17.42,17.42,Color.WHITE)
	var patina := _lit(Celestial)
	patina.set_shader_parameter("form",1)
	var halo := rings.attach(root,"Frozen main belt",patina)
	halo.transform = body.transform
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var previous := blocks
	blocks = Voxels.new()
	# This shattered field has its own asymmetric silhouette and satellites.
	for i in 34:
		var a := i*TAU/34+rng.randf_range(-0.056,0.051)
		var r := rng.randf_range(18.178,23.8)
		var p := Vector3(r*cos(a),rng.randf_range(-10.157,-3.746),r*sin(a))
		if p.distance_to(RADIANT) < 10.453 or absf(p.z) < 3.621:
			continue
		var size := rng.randf_range(.671,1.717)
		blocks.frame = Transform3D(Basis.from_euler(Vector3(0.14,a,0.123)).scaled(Vector3.ONE*size),p)
		for j in 16:
			var angle := j*2.39996
			var d := sqrt((j+0.5)/16.0)*0.737
			var h := rng.randf_range(0.927,1.791)*(1.182-d)
			var x := cos(angle)*d
			var z := sin(angle)*d
			var tint := Color("433866").lerp(Color("aa97c3"),rng.randf())
			blocks.put(x,0.15-h*0.5,z,0.352,h,0.325,tint)
			if j%4==1:
				blocks.put(x,0.217-h,z,0.172,0.488,0.221,NAVY)
		for j in 3:
			var axis := Basis(Vector3.BACK,(j-1)*0.29)
			var shard := Color("7b41f6") if i%3 else Color("3496ee")
			blocks.glow = 1.662 if j!=1 else 2.272
			blocks.put((1-j)*0.229,0.247,(j-1)*0.137,0.164,0.841-j*0.1,0.143,shard,axis)
			blocks.put((1-j)*0.321,0.594-j*0.053,(j-1)*0.137,0.097,0.224,0.098,Color("dda2ff"),axis)
		blocks.glow = 0.0
	blocks.attach(root,"Amethyst shoals",material,false)
	blocks = previous
	for j in 3:
		_clip_ship(j)

func _clip_ship(idx: int) -> void:
	# Rigid clinker hull, pennants and square-rigged solar sails.
	var previous := blocks
	blocks = Voxels.new()
	var sail := [Color("fc561c"),Color("1b9aff"),Color("de3ddc")][idx] as Color
	for i in range(-6,8):
		var x := i*0.2
		var aft := absf(x)
		var y := 0.153*aft*aft
		var beam := 0.817-0.271*aft
		blocks.put(x,y-0.115,0,0.219,0.121,beam*0.759,BRASS)
		blocks.put(x,y,0,0.215,0.221,beam,NAVY)
		blocks.put(x,y+0.174,0,0.222,0.107,beam*1.014,CHAMPAGNE)
		blocks.glow = 2.898
		for s in [-1.0,1.0]:
			blocks.put(x,y+0.027,s*beam*0.5,0.089,0.116,0.072,LAMP)
		blocks.glow = 0.0
	for i in 3:
		var x := -0.741+i*0.721
		var h := 1.937-i*0.189
		blocks.put(x,h*0.54,0,0.055,h,0.067,GOLD)
		blocks.beam(Vector3(x,h,0),Vector3(x-0.297,h+0.062,0),0.083,0.101,LEMON)
		for j in 8:
			var u := j/7.0
			var y := 0.517+u*(h-0.58)
			var width := 0.618-0.492*u
			var shift := 0.271*sin(u*PI)
			blocks.glow = 0.861+u*0.511
			blocks.put(x+shift-0.039,y,0,width,0.212,0.131,sail.lerp(LEMON,u*0.28))
			blocks.glow = 1.626
			blocks.put(x+shift+width*0.495-0.039,y,0,0.038,0.211,0.164,CHAMPAGNE)
			blocks.glow = 0.0
	blocks.beam(Vector3(1.153,0.29,0),Vector3(1.83,0.585,0),0.073,0.108,GOLD)
	for k in 34:
		var r := rng.randf_range(0.026,0.074)
		blocks.glow = 3.714
		blocks.put(-1.281-k*0.059,rng.randf_range(-0.168,0.163),rng.randf_range(-0.178,0.178),0.121,r,r,sail.lerp(LEMON,0.251))
	_ships.append(blocks.attach(root,"Starlight clipper",material,false))
	blocks = previous

func animate(t: float) -> void:
	super.animate(t)
	_calibrate(t)
	for i in _wheels.size():
		_wheels[i].basis = _inclination[i] * Basis(Vector3.UP,_rpm[i]*t)
	_pendulum.basis = Basis(Vector3.RIGHT,0.299)*Basis(Vector3.BACK,sin(t*1.72)*0.413)
	_armillary.basis = Basis(Vector3.UP,0.448*t)*Basis(Vector3.BACK,0.467+0.15*sin(t))
	_telescope.basis = Basis(Vector3.UP,-1.079)*Basis(Vector3.RIGHT,0.842+sin(t*0.268)*0.247)
	for i in _ships.size():
		var a := t*.0381-.106+i*.181
		var radius := 19.816 + 0.978*sin(i*2.271)
		var p := Vector3(radius*sin(a),-4.009+0.411*sin(0.781*t+i)-0.188*i,-radius*cos(a))
		var axis := Basis(Vector3.UP,-a)*Basis(Vector3.RIGHT,0.115*sin(t*1.113+i))
		_ships[i].transform = Transform3D(axis.scaled(Vector3.ONE*(1.088-i*0.172)),p)

func _transit_circle()->void:
	# A second observing pier holds the transit lens. The luminous spot
	# travels from the hanging objective onto a fixed, ruled brass plate.
	var centre:=Vector3(5.661,.0,-9.437)
	_dais(centre,1.86,BLUE)
	blocks.frame=framing(centre,.0)
	disk(Vector3.UP*.42,1.091,.311,STEEL,20)
	disk(Vector3.UP*.574,1.039,.143,NAVY,20)
	_collar(.62,.938,.126,.118,CHAMPAGNE,20)
	disk(Vector3.UP*.675,.693,.074,TEAL,20)
	blocks.glow=2.137
	disk(Vector3.UP*.741,.57,.061,AZURE,20)
	blocks.glow=.0
	for i in 16:
		var rot:=Basis(Vector3.UP,i*TAU/16)
		blocks.box(rot*Vector3(.0,.439,1.531),Vector3(.341,.096,.377),INK if i%2 else STEEL,rot)
		blocks.box(rot*Vector3(.0,.478,1.525),Vector3(.176,.083,.193),CHAMPAGNE,rot*Basis(Vector3.UP,.782))
	blocks.put(-1.271,1.148,.0,.427,1.541,.497,NAVY)
	for s:float in [-1.,1.]:
		blocks.put(-1.271,1.14,.267*s,.16,1.477,.104,CHAMPAGNE)
	var cap:=Vector3(-1.271,1.79,.0)
	for i in 18:
		var u:=i/17.
		var top:=Vector3(-1.27*cos(u*PI*.5),1.816+1.238*sin(u*PI*.5),.0)
		blocks.beam(cap,top,.372,.318,ALLOY)
		for s:float in [-1.,1.]:
			var strip:=Vector3(.0,.0,s*.191)
			blocks.beam(cap+strip,top+strip,.063,.163,CHAMPAGNE)
		cap=top
	blocks.put(.0,2.678,.0,.341,1.216,.352,INK)
	for h in [.581,1.871,2.476,3.062]:
		var x:=-1.271 if h<2. else .0
		disk(Vector3(x,h,.0),.421,.17,NAVY,12)
		disk(Vector3(x,h+.091,.0),.47,.133,GOLD,12)
		disk(Vector3(x,h+.162,.0),.451,.047,CHAMPAGNE,12)
	disk(Vector3.UP*3.38,.142,.414,TEAL,8)
	blocks.frame=Transform3D.IDENTITY
	var prev:=blocks
	blocks=Voxels.new()
	blocks.glow=1.793
	for h in [.0,.167]:
		_collar(h,.716,.061,.091,AZURE,24)
	for i in 12:
		var axis:=Basis(Vector3.UP,TAU*i/12.)
		blocks.glow=1.111
		blocks.box(axis*Vector3(.0,.087,.669),Vector3(.116,.178,.127),LEMON if i%3==1 else AZURE,axis)
		blocks.glow=.731
		blocks.detail().box(axis*Vector3(.0,-.514,.334),Vector3(.019,.941,.021),AZURE,axis)
	_spin(blocks.attach(root,"Meridian reticle",material,false),centre+Vector3.UP*1.914,1.17)
	blocks=prev
	accent(centre+Vector3.UP*1.314,1.696,2.49,AZURE,2)
	# Layered plates stop the back rim reading as a thin, empty oval.
	for j in 11:
		var theta:=PI+.1+.294*j
		var axis:=Basis(Vector3.UP,atan2(.63*cos(theta),sin(theta)))
		var p:=Vector3(16.23*cos(theta),.0,10.026*sin(theta)-.459)
		if j==2: p+=Vector3(-.237,-.36,-.681)
		blocks.frame=Transform3D(axis,p)
		var h:=.491+.317*cos(2.733*j)
		blocks.put(.0,(h-2.)*.5,.0,.663,2.+h,.6,BLUE)
		blocks.put(.0,h-.36,.0,.684,.219,.653,COPPER)
		blocks.put(.0,h,.0,.769,.143,.742,CHAMPAGNE)
		blocks.put(.0,h+.071,.0,.593,.132,.564,NAVY)
		blocks.glow=1.848
		blocks.put(.0,h+.176,.0,.267,.171,.269,AZURE)
		blocks.put(.0,h-.911,-.317,.213,.593,.115,TEAL)
		blocks.glow=.0
		for s:float in [-1.,1.]:
			blocks.put(.29*s,(h-2.)*.5,-.314,.084,2.+h,.137,ALLOY)
	blocks.frame=Transform3D.IDENTITY
	for j in 25:
		var theta:=PI+.083+.122*j
		var axis:=Basis(Vector3.UP,atan2(.63*cos(theta),sin(theta)))
		var p:=Vector3(16.23*cos(theta),-.624,10.026*sin(theta)-.459)
		var next:=theta+.123
		var end:=Vector3(16.23*cos(next),-.624,10.026*sin(next)-.459)
		blocks.beam(p,end,.376,.794,NAVY)
		blocks.beam(p+Vector3.UP*.373,end+Vector3.UP*.373,.489,.132,COPPER)
		blocks.box(p+axis*Vector3(.0,.146,.0),Vector3(.313,.79,.454),BRASS,axis)
		blocks.box(p+axis*Vector3(.0,.46,.0),Vector3(.339,.114,.526),GOLD,axis)
