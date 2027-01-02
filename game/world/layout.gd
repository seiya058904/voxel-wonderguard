extends RefCounted
## Pure world coordinates, shared by simulation tests, placement and rendering.
## x increases east, y in a Vector2 is z (south). All decks and roads lie at y=0.

const CELL := 0.5
const EXTENT := Vector2i(34, 21)
const STRIDE := 2 * EXTENT.x
const VOID := -100.0
const WATER := -0.35
const BED := -1.125
const SEA := -1.393
const ROAD := 0.79
const FOOT := 0.825
const MAP_COUNT := 16
const CARP := 6
const REEF := 7
const APIARY := 8
const CANYON := 9
const AIRMAIL := 10
const LOTUS := 11
const ABYSS_MAIL := 12
const STARPORT := 13
const WHALE_CITY := 14
const STORM_SAILS := 15
# Bridge origin, yaw, length, width, arch height and rise between banks.
# Only the west bridge carries the road. Both decks must stay clear of rocks.
const MILL_DECKS := [
	[Vector3(-11.03,.046,4.9),0.,3.59,2.17,0.,0.],
	[Vector3(10.91,.062,2.12),.16,3.92,.96,.283,.75]
]

var map_id: int
var path := PackedVector2Array()
var length := 0.0
var contour := PackedVector2Array()
var watercourse := PackedVector3Array() # x, z, half-width
var tributary := PackedVector3Array()
var terraces: Array[Vector4] = [] # x, z, width radius, depth radius
var levels := PackedFloat32Array()
var props := PackedVector3Array() # x, z, radius. Gameplay-relevant props only.
var dials := PackedVector3Array() # centre x, z, playable radius
var bridges: Array[Rect2] = []
var hills := PackedFloat32Array()
var _road2 := PackedFloat32Array()

func _init(id: int = 0, baked: Dictionary = {}) -> void:
	if not baked.is_empty():
		for field in baked:
			if get(field) is Array: get(field).assign(baked[field])
			else: set(field, baked[field])
		return
	map_id = clampi(id, 0, MAP_COUNT - 1)
	match map_id:
		1: _summit()
		2: _harbor()
		3: _storybook()
		4: _observatory()
		5: _confectionery()
		6: _festival()
		7: _reef()
		APIARY: _apiary()
		CANYON: _canyon()
		AIRMAIL: _airmail()
		LOTUS: _lotus()
		ABYSS_MAIL: _abyss_mail()
		STARPORT: _starport()
		WHALE_CITY: _whale_city()
		STORM_SAILS: _storm_sails()
		_: _meadow()
	for i in range(1, path.size()):
		length += path[i - 1].distance_to(path[i])
	_form_island()
	if map_id in [1,2]:
		_cut_passes()

func suspended() -> bool:
	return map_id > 0

func _cut_passes() -> void:
	# Each plateau is hand-carved independently from the winding bridge deck.
	# Smooth buildable centres are tested against the resulting voxel support.
	for z in range(-EXTENT.y, EXTENT.y):
		for x in range(-EXTENT.x, EXTENT.x):
			var k := index(x, z)
			if hills[k] <= BED:
				continue
			var p := centre(x, z)
			if hills[k] == 0.0 and ((map_id == 1 and not _monastery(p)) or (map_id == 2 and not _inlet(p))):
				hills[k] = VOID
			elif map_id == 1 and p.x > -11.13 and p.x < -1.31 and p.y > 6.0:
				# A lower shelf carries the pilgrims' way below the battle bridge.
				hills[k] -= 1.75

func _oval(p: Vector2, x: float, z: float, rx: float, rz: float) -> bool:
	var d := (p - Vector2(x, z)) / Vector2(rx, rz)
	return (d * d).length_squared() < 1.0

func _monastery(p: Vector2) -> bool:
	if p.x < -11.67 or p.y < -4.57 and p.x < -8.72:
		return true
	if p.y < -1.57 and p.x < -8.69 or p.y < -4.83 and p.x < -4.5:
		return true
	if p.x < -7.68 and p.y > 5.8 or p.x > 11 and (p.y < -3.35 or p.y > 6.21):
		return true
	if p.x > 10 and p.y < -4 or p.x > 14.5:
		return true
	return (
		_oval(p, -6.48, -1.75, 3.12, 3.64) or _oval(p, -5.57, 1.89, 4.31, 2.61)
		or _oval(p, -3.4, 2.1, 2.43, 1.93) or _oval(p, -7.92, 1.1, 1.91, 2.13)
		or _oval(p, 1.597, -2.17, 3.86, 2.51) or _oval(p, 2.29, 1.84, 1.71, 3.87)
		or _oval(p, 10.83, -0.37, 1.98, 3.62) or _oval(p, 10.86, -2.73, 1.76, 1.92)
		or _oval(p, 2.73, 6.09, 3.12, 2.17) or _oval(p, -4.54, 7.57, 4.04, 1.39)
		or _oval(p, -11.753, 4.74, 1.64, 1.591)
		or _oval(p, -12.50, 1.61, 1.46, 2.91)
		or _oval(p, 13.47, -4.12, 2.06, 2.43)
	)

func _inlet(p: Vector2) -> bool:
	if p.x < -9.42 and p.y < 1.25 or p.x < -11.25 and p.y < 2.83:
		return true
	if p.x > 10.09 and p.y < -2.15:
		return true
	return (
		_oval(p, -12.9, 3.76, 1.876, 1.877) or _oval(p, -8.14, 1.58, 3.47, 2.31)
		or _oval(p, -4.57, 2.53, 2.37, 2.01) or _oval(p, 3.51, 2.58, 2.734, 2.029)
		or _oval(p, -4.219, -2.6, 2.48, 2.131) or _oval(p, 3.178, -2.419, 2.53, 2.12)
		or _oval(p, 7.252, -2.427, 2.3, 2.07) or _oval(p, 9.65, -5.441, 1.72, 2.01)
		or _oval(p, 11.21, 2.124, 2.94, 3.24)
		or _oval(p, -0.217, -7.849, 4.944, 1.867)
		or _oval(p, -10.33, 6.74, 2.52, 1.18)
		or _oval(p, -4.97, 7.82, 3.71, 1.707)
	)

func _summit() -> void:
	# The long approach from the east crosses a ravine and winds around two
	# opposing shelves before the final straight climb to the bell gate.
	_route([
		[13.55, -4.55], [13.21, -1.88], [12.74, 1.4], [11.76, 3.69],
		[10.18, 4.49], [8.28, 4.5], [6.49, 4.5], [4.83, 3.7],
		[4.11, 1.5], [4.85, -0.7], [6.15, -2.95], [5.3, -5.0],
		[2.5, -5.8], [-0.75, -5.4], [-3, -3.3], [-3.05, -1.3],
		[-1.4, 0.4], [0.1, 2.35], [-0.75, 4.45], [-3.35, 5.2],
		[-6.24, 5.25], [-8.9, 4.4], [-10.3, 2.5], [-10.75, 0.05],
		[-10.75, -2], [-10.75, -3.49]
	])
	_outline([
		[-15.75, -2.88], [-14.33, -5.97], [-11.47, -7.85], [-9.12, -8.46],
		[-7.65, -7.93], [-6.03, -8.93], [-3.88, -8.91], [-1.49, -8.06],
		[1.2, -8.58], [3.98, -8.78], [5.75, -7.79], [7.7, -8.82],
		[10.66, -9.24], [12.27, -7.65], [14.07, -7.32], [15.75, -5.86],
		[15.17, -2.52], [15.83, 0.41], [14.92, 2.65], [14.43, 5.41],
		[13.04, 7.32], [10.62, 7.9], [9.83, 8.77], [6.52, 8.77],
		[5.6, 7.91], [3.86, 8.26], [1.62, 8.12], [-0.36, 7.31], [-1.88, 7.59],
		[-3.61, 8.58], [-6.55, 9.12], [-8.67, 8.46], [-10.99, 8.68],
		[-12.04, 7.53], [-14.91, 6.49], [-15.47, 3.19], [-14.74, 1.37]
	])
	watercourse = PackedVector3Array([
		Vector3(8.96, -10.0, 1.01), Vector3(9.07, -7.9, 1.34),
		Vector3(9.21, -5.5, 1.31), Vector3(9.12, -4.1, 1.37),
		Vector3(8.63, -2.4, 1.183), Vector3(8.18, -1.35, 1.376),
		Vector3(8.04, 0.15, 1.483), Vector3(8.17, 1.88, 1.52),
		Vector3(8.25, 3.5, 1.833), Vector3(8.25, 5.5, 2.123),
		Vector3(8.37, 6.75, 2.708), Vector3(8.0, 8.11, 3.38),
		Vector3(8.0, 10.0, 4.15)
	])
	bridges = [Rect2(6.0, 3.25, 4.5, 2.47)]
	_hill(11.26, -7.12, 2.79, 2.91, 2.95)
	_hill(6.8, -7.36, 1.78, 1.65, 2.21)
	_hill(5.45, -7.88, 1.95, 1.37, 0.73)
	_hill(-5.21, -7.39, 3.66, 2.74, 2.21)
	_hill(-9.72, -7.33, 2.56, 1.46, 0.67)
	_hill(-13.89, -4.87, 1.94, 2.31, 1.41)
	_hill(-14.71, -0.671, 1.421, 2.81, 2.34)
	_hill(-14.56, 3.8, 1.36, 2.819, 0.96)
	_hill(-9.8, 8.53, 4.54, 1.39, 0.5)
	_hill(4.52, 7.82, 1.46, 1.24, 0.67)
	_hill(13.29, 5.84, 2.01, 1.85, 0.85)
	_hill(15.47, 1.81, 1.83, 3.41, 1.25)
	props = PackedVector3Array([
		Vector3(13.55, -4.55, 1.32), Vector3(-10.75, -4.23, 2.57),
		Vector3(-12.45, -1.82, 0.72), Vector3(-9.08, -1.87, 0.72),
		Vector3(-5.17, -5.44, 1.03), Vector3(-12.7, 6.27, 0.88),
		Vector3(-2.01, 7.28, 0.55), Vector3(-6.78, 8.05, 0.81),
		Vector3(4.45, 7.25, 0.85), Vector3(11.56, 7.37, 0.99),
		Vector3(11.68, 5.92, 0.29), Vector3(5.31, 6.5, 0.29),
		Vector3(-11.91, 4.847, 0.29), Vector3(-3.71, 7.48, 0.29),
		Vector3(10.77, -4.29, 0.29)
	])

func _harbor() -> void:
	# Three east-west bends follow the headland. The inlet and the piers
	# preserve a wide, unobstructed view of the beacon and its light beam.
	_route([
		[-13, 3.7], [-10.65, 4.5], [-7.65, 5.2], [-3.5, 5.38],
		[0.45, 4.9], [3.94, 5.55], [6.42, 4.7], [7.43, 2.71],
		[6.48, 0.85], [3.52, 0.4], [0, 0.24], [-3.66, 0.12],
		[-6.4, -0.38], [-7.5, -2.48], [-6.66, -4.52], [-4.38, -5.68],
		[-1.1, -5.41], [2.3, -4.87], [5.73, -5.65], [8.49, -5.39],
		[10.06, -4.73], [11.67, -4.73]
	])
	_outline([
		[-15.7, -4.59], [-15.15, -7.47], [-13.59, -8.61], [-11.77, -8.42],
		[-9.91, -9.07], [-7.44, -8.11], [-5.55, -8.38], [-3.74, -9.41],
		[-1.91, -9.53], [0.32, -9.41], [2.11, -9.63], [4.61, -9.338],
		[6.76, -8.56], [8.64, -7.62], [12.39, -8.48], [14.36, -7.02],
		[15.05, -4.57], [14.32, -3.12], [13.03, -1.3], [14.63, -0.38],
		[14.81, 2.36], [13.25, 5.21], [9.13, 5.12], [8.02, 6.36],
		[6.09, 9.22], [3.74, 8.98], [2.09, 9.39], [-0.31, 9.11],
		[-2.81, 9.31], [-4.51, 9.42], [-6.75, 9.12], [-8.49, 8.65],
		[-10.58, 7.53], [-12.88, 7.06], [-14.67, 5.62], [-14.84, 3.53],
		[-13.67, 2.34], [-12.57, 2.07], [-12.83, 0.29], [-14.51, -1.12]
	])
	watercourse = PackedVector3Array([
		Vector3(-10.05, -3.5, 0.73), Vector3(-10.19, -2.4, 0.88),
		Vector3(-10.91, -0.7, 1.02), Vector3(-11.88, 0.51, 1.05),
		Vector3(-13.13, 1.46, 0.81), Vector3(-14.68, 2.59, 0.47)
	])
	_hill(-12.73, -5.72, 4.19, 5.54, 2.64)
	_hill(-9.32, -7.74, 2.64, 3.48, 2.14)
	_hill(-6.94, -7.48, 2.54, 1.87, 0.73)
	_hill(11.98, -8, 2.82, 1.4, 0.52)
	_hill(14.5, -5.87, 1.37, 1.91, 0.76)
	_hill(-9.45, 7.83, 2.8, 1.45, 0.41)
	props = PackedVector3Array([
		Vector3(-13, 3.7, 1.37), Vector3(11.94, -4.73, 2.14),
		Vector3(-8.81, -6.38, 0.85), Vector3(-11.74, 6.25, 0.69),
		Vector3(8.92, -6.79, 0.72), Vector3(9.25, 1.413, 0.66),
		Vector3(8.73, 4.65, 0.72), Vector3(-0.77, 7.74, 0.52)
	])

func _storybook() -> void:
	_route([
		[10.57,-4.89],[12.34,-3.21],[12.8,-0.96],[11.15,1.3],[9.56,4.4],
		[7.2,5.12],[4.2,4.63],[0,4.82],[-4.54,5.72],[-8.4,5.16],
		[-10.77,3.08],[-10.34,0.77],[-7.87,-0.31],[-4.34,0.23],
		[0,0.45],[4.67,0.28],[7.16,-1.42],[6.16,-3.41],[3.2,-4.14],
		[-0.65,-4.686],[-4.8,-4.42],[-7.68,-4.92]
	])
	_outline([
		[-14.63,-7.87],[-12.51,-8.19],[-9.41,-8.263],[-5.96,-8.86],
		[-3.21,-8.687],[0,-7.911],[3.137,-8.694],[7.664,-8.89],
		[10.948,-8.319],[14.438,-8.124],[14.795,-7.5],[14.823,7.391],
		[14.103,8.194],[11.13,8.318],[7.235,8.807],[4.33,8.866],
		[0,8.313],[-3.267,8.791],[-7.343,8.663],[-11.4,8.147],
		[-14.679,8.035],[-14.863,7.35],[-14.844,-6.983]
	])
	watercourse = PackedVector3Array([
		Vector3(4.791,-10.0,0.856),Vector3(4.317,-8.233,0.894),
		Vector3(2.681,-7.622,0.761),Vector3(1.386,-6.924,0.971),
		Vector3(0.375,-5.31,0.816),Vector3(-0.13,-4.141,0.91),
		Vector3(-0.483,-2.963,0.941),Vector3(-0.077,-1.039,0.812),
		Vector3(0.576,1.347,0.858),Vector3(0.449,2.641,0.973),
		Vector3(-0.078,3.991,0.789),Vector3(-0.421,5.414,0.85),
		Vector3(-0.124,7.83,0.943),Vector3(0.0,10.0,0.833)
	])
	props = PackedVector3Array([
		Vector3(10.39,-5.33,2.429), Vector3(-8.353,-6.141,2.953),
		Vector3(-12.77,-6.334,1.721), Vector3(-3.644,-7.272,1.526),
		Vector3(5.485,-7.494,1.916), Vector3(-13.315,4.924,1.571),
		Vector3(13.234,4.514,1.478), Vector3(10.537,7.139,1.427),
		Vector3(5.559,7.86,0.93), Vector3(-13.73,-0.72,1.026),
		Vector3(-6.584,7.962,0.836), Vector3(13.782,-3.131,0.69)
	])

func _observatory() -> void:
	_route([
		[-11.58,-4.32],[-7.72,-4.72],[-4.39,-5.7],[-1.89,-4.4],
		[-1.76,-2.0],[-3.77,-0.77],[-6.61,0.17],[-7.08,2.34],[-5.7,4.67],
		[-3.17,5.19],[-0.932,3.89],[0.2,1.15],[2.32,0.49],
		[4.2,2.28],[4.91,4.81],[7.04,5.66],[9.78,4.65],[10.79,2.03],
		[9.44,0.105],[6.39,-0.48],[4.22,-1.68],[4.31,-4.35],
		[6.86,-5.36],[9.4,-4.8],[11.82,-4.48]
	])
	_outline([[-16.85,-10.27],[16.85,-10.27],[16.85,10.23],[-16.85,10.23]])
	dials = PackedVector3Array([
		Vector3(-11.64,-4.733,3.27),Vector3(-11.71,-0.122,3.19),
		Vector3(-7.163,-2.476,3.191),Vector3(-4.122,2.233,3.023),
		Vector3(-3.685,-6.077,2.156),Vector3(0.848,-3.365,3.476),
		Vector3(1.994,4.423,3.011),Vector3(7.537,2.391,3.521),
		Vector3(7.159,-2.684,2.631),Vector3(11.793,-5.021,3.374),
		Vector3(12.08,1.531,3.063),Vector3(-11.213,4.814,3.108),
		Vector3(-6.511,6.604,1.872),Vector3(7.314,6.349,2.146)
	])
	props = PackedVector3Array([
		Vector3(-11.586,-4.463,1.724),Vector3(12.023,-5.028,2.879),
		Vector3(-11.284,4.816,2.493),Vector3(-6.511,6.604,1.292),
		Vector3(-3.674,-6.851,0.624),Vector3(12.981,3.719,0.706)
	])

func _confectionery() -> void:
	_route([
		[-12.444,5.883],[-9.519,5.147],[-6.84,4.0],[-5.3,2.3],[-6.5,0.48],
		[-8.13,-1.21],[-7.55,-3.51],[-5.14,-4.21],[-2.22,-3.14],[0.6,-2.41],
		[3.17,-3.633],[4.21,-5.489],[6,-5.69],[8,-4.08],[8.11,-1.677],
		[6.11,-0.52],[4.41,0.77],[3.23,3.17],[4.18,5.55],[7.31,5.88],
		[10.49,4.971],[12.45,2.78],[11.98,0.102],[12.23,-2.81],[12.13,-4.88]
	])
	_outline([
		[-15.342,-6.899],[-13.931,-8.047],[-9.617,-8.887],[-3.372,-8.181],
		[0.023,-8.772],[5.115,-8.378],[11.646,-8.702],[14.529,-7.367],
		[15.368,-5.525],[14.991,-1.929],[15.363,3.198],[14.468,5.889],
		[11.893,7.547],[9.787,8.371],[5.608,8.336],[2.811,7.926],
		[-0.614,8.862],[-5.922,8.218],[-10.815,8.791],[-13.629,8.153],
		[-15.339,6.78],[-15.763,3.231],[-15.769,-3.418]
	])
	watercourse = PackedVector3Array([
		Vector3(-13.004,-10.0,1.278),Vector3(-12.611,-7.78,1.422),
		Vector3(-12.721,-5.04,1.667),Vector3(-11.814,-2.755,1.591),
		Vector3(-11.882,0.23,1.855),Vector3(-12.641,2.327,1.722),
		Vector3(-14.316,4.767,1.039),Vector3(-15.827,6.113,1.272),
		Vector3(-16.431,8.843,0.786)
	])
	tributary = PackedVector3Array([
		Vector3(-0.393,4.813,1.027),Vector3(0.103,5.449,1.576),
		Vector3(0.527,6.994,1.732),Vector3(0.329,8.678,1.392),
		Vector3(0.891,10,1.311)
	])
	props = PackedVector3Array([
		Vector3(-12.49,5.918,1.44),Vector3(12.01,-5.566,2.619),
		Vector3(-13.166,-5.499,2.348),Vector3(-14.232,-0.133,2.373),
		Vector3(-9.739,-6.831,1.631),Vector3(-5.66,-7.606,1.271),
		Vector3(0.058,-6.448,1.397),Vector3(8.637,-7.565,1.034),
		Vector3(14.271,1.812,0.823),Vector3(12.052,6.336,1.194),
		Vector3(4.529,7.678,0.972),Vector3(-5.311,7.231,1.124),
		Vector3(-10.451,7.629,0.798),Vector3(-10.54,2.179,0.785)
	])

func _festival() -> void:
	# The shrines, fish and decking meet at the same sculpted waterline.
	# The middle turn doubles back beside the mill race before descending
	# through a second, tighter set of bends to the bell at the tail.
	_route([
		[-13.588,-0.751],[-12.551,0.978],[-10.677,2.025],[-8.988,1.134],
		[-8.484,-0.418],[-8.142,-2.403],[-6.868,-3.867],[-5.183,-3.627],
		[-3.859,-2.214],[-3.936,0.375],[-4.572,2.547],[-3.502,4.184],
		[-1.523,4.619],[0.451,3.428],[0.866,1.514],[0.258,-1.046],
		[0.748,-3.152],[2.504,-4.268],[4.461,-3.879],[5.982,-2.053],
		[5.844,0.119],[5.367,2.234],[6.602,3.541],[8.435,2.944],
		[9.351,1.445],[9.498,-0.686],[10.45,-1.773],[11.873,-1.367]
	])
	_outline([
		[-14.832,0.384],[-14.711,-2.088],[-13.457,-4.979],[-11.306,-6.914],
		[-8.612,-8.061],[-5.012,-9.08],[-0.775,-9.612],[2.497,-9.125],
		[6.791,-8.282],[9.117,-7.112],[11.492,-5.514],[13.573,-2.978],
		[13.881,-1.216],[13.449,1.372],[11.354,4.041],[8.697,6.228],
		[6.349,7.511],[2.496,8.477],[-1.112,8.616],[-4.348,8.307],
		[-7.722,7.566],[-10.446,6.807],[-12.795,5.279],[-14.545,3.224]
	])
	watercourse = PackedVector3Array([
		Vector3(-2.432,-5.752,0.567),Vector3(-2.083,-4.236,0.613),
		Vector3(-2.136,-3.612,0.733),Vector3(-1.979,-2.836,0.529),
		Vector3(-1.874,-2.659,0.126)
	])
	tributary = PackedVector3Array([
		Vector3(7.38,3.644,0.428),Vector3(7.542,4.187,0.618),
		Vector3(7.871,5.482,0.708),Vector3(8.278,7.151,0.781)
	])
	props = PackedVector3Array([
		Vector3(-13.575,-0.967,1.646),Vector3(11.918,-1.424,1.718),
		Vector3(-12.267,-4.101,1.12),Vector3(-10.413,-5.532,1.316),
		Vector3(-7.12,-7.041,1.413),Vector3(-4.034,-7.388,1.539),
		Vector3(-1.891,-6.088,1.847),Vector3(0.037,-7.674,1.298),
		Vector3(2.854,-7.798,1.011),Vector3(1.004,-6.955,0.743),Vector3(5.751,-6.651,1.118),
		Vector3(7.932,-5.614,1.38),Vector3(10.964,-4.456,0.618),
		Vector3(-9.52,6.242,0.59),Vector3(-6.42,7.137,0.54),
		Vector3(0.601,7.832,0.74),Vector3(5.456,7.128,0.616)
	])

func _reef() -> void:
	# The road passes over a flooded chasm, keeping the entire combat deck
	# on the same picking plane. Only the fish take the crossing below.
	_route([
		[-13.038,-0.786],[-11.935,0.736],[-10.318,1.143],[-8.891,0.046],
		[-8.607,-2.386],[-7.436,-4.154],[-4.782,-5.381],[-1.884,-5.587],
		[0.626,-4.967],[1.723,-3.257],[1.323,-1.855],[-0.083,-0.789],
		[-1.935,0.655],[-2.476,2.368],[-1.883,4.072],[0.181,5.532],
		[3.427,6.211],[6.981,5.998],[9.387,4.767],[9.884,3.523],
		[8.91,2.054],[6.237,1.478],[5.272,-.547],[6.26,-2.347],
		[8.95,-2.425],[10.965,-1.341],[11.873,1.311],[13.526,2.107]
	])
	_outline([
		[-15.681,-.154],[-15.354,-2.126],[-13.492,-3.632],[-10.741,-4.546],
		[-8.556,-6.514],[-5.189,-7.924],[-1.429,-8.447],[.972,-9.821],
		[5.021,-9.441],[8.454,-9.928],[12.383,-9.394],[14.914,-7.786],
		[15.384,-4.142],[14.421,-2.154],[15.435,.759],[15.732,3.121],
		[14.653,5.384],[12.242,6.942],[8.393,8.638],[6.436,9.419],
		[1.826,9.638],[-1.137,8.787],[-4.118,6.632],[-6.521,6.103],
		[-8.786,5.889],[-10.928,4.552],[-13.616,4.247],[-15.246,2.276]
	])
	watercourse = PackedVector3Array([
		Vector3(-3.542,-2.914,.342),Vector3(-3.018,-2.44,1.014),
		Vector3(-2.36,-1.621,1.776),Vector3(-1.146,-.067,1.938),
		Vector3(.078,1.377,1.817),Vector3(.828,2.527,1.167),
		Vector3(1.326,3.241,.611), Vector3(1.453,3.461,.217)
	])
	props = PackedVector3Array([
		Vector3(-13.328,-1.056,1.627),Vector3(-12.283,-2.534,1.148),
		Vector3(-10.674,-3.214,.681),Vector3(13.978,2.067,1.803),
		Vector3(13.726,-6.196,1.623),Vector3(10.413,-6.647,3.289),
		Vector3(7.748,-5.574,1.338),Vector3(5.886,-5.211,.822),
		Vector3(3.231,-8.444,1.381),Vector3(1.182,-8.94,.933),
		Vector3(13.486,5.357,.646),Vector3(4.826,8.934,.533),
		Vector3(-5.611,5.378,.551),Vector3(-13.477,3.439,.63)
	])

func _apiary() -> void:
	# A pair of broad, asymmetric petals. The open left bend rewards an
	# early defence while the stems meet again next to the last straight.
	_route([
		[-13.42,-2.31],[-12.8,0.24],[-11.48,3.31],[-9.36,4.63],
		[-6.93,4.49],[-5.58,2.35],[-6.45,-0.12],[-7.67,-2.42],
		[-6.26,-4.74],[-3.61,-4.86],[-1.73,-3.31],[-0.74,-0.48],
		[0.31,2.57],[2.25,4.61],[5.15,5.12],[8.24,4.61],
		[10.12,2.48],[9.21,0.26],[6.99,-0.49],[4.92,-0.84],
		[3.91,-2.69],[5.37,-4.54],[8.17,-4.81],[10.28,-4.86],
		[11.97,-4.86]
	])
	_outline([
		[-15.8,-3.3],[-14.7,-7.1],[-11.6,-9.1],[-7.8,-9.1],[-5.7,-7.9],
		[-2.2,-8.7],[1.2,-8.7],[3.8,-7.2],[6.9,-8.7],[11.7,-9.2],
		[14.7,-7.4],[15.9,-4.8],[14.9,-.9],[15.3,2.1],[13.8,5.4],
		[11.5,6.8],[9.6,8.4],[5,9.3],[1.8,8.7],[-.45,7.39],
		[-3.9,8.6],[-7.4,8.23],[-10,8.7],[-13.7,6.6],[-15.6,3.8],[-15.1,.5]
	])
	watercourse = PackedVector3Array([
		Vector3(.35,-10,.67),Vector3(.87,-7.37,.71),Vector3(1.53,-5.2,1.14),
		Vector3(1.32,-3.45,.87),Vector3(-.08,-.86,.65),Vector3(-2.6,1.87,.8),
		Vector3(-3.26,3.9,.71),Vector3(-2.67,6.3,1.16),Vector3(-3.18,10,1.31)
	])
	props = PackedVector3Array([
		Vector3(-13.42,-2.31,1.64),Vector3(12.37,-5.33,2.59),
		Vector3(-10.89,-6.49,2.94),Vector3(-6.61,-7.49,1.15),
		Vector3(-2.26,-7.22,1.34),Vector3(5.05,-7.28,1.17),Vector3(8.55,-7.1,1.33),
		Vector3(13.58,.89,1.61),Vector3(-13.74,3.83,.97),Vector3(-8.72,7.08,1.02),
		Vector3(2.53,7.42,.82),Vector3(10.87,6.21,.92)
	])

func _canyon() -> void:
	# Two faults break the long diagonal into a pair of bridgeheads.
	# The high rail and the quarry lift are both north of the combat plane.
	_route([
		[13.51,1.51],[11.06,2.88],[10.09,4.29],[7.69,5.28],
		[5.13,4.17],[4.87,1.84],[6.56,-0.06],[8.67,-2.06],
		[8.39,-4.26],[5.72,-5.07],[3.11,-3.89],[0.04,-1.51],
		[-3.29,1.14],[-6.28,3.69],[-9.67,4.73],[-12.27,3.42],
		[-13.06,0.5],[-12.18,-1.86],[-9.52,-2.36],[-6.91,-1.98],
		[-4.94,-3.21],[-4.21,-5.55]
	])
	_outline([
		[-15.9,-4.67],[-13.28,-8.62],[-10.13,-9.77],[-6.53,-9.34],
		[-4.14,-9.65],[-.6,-8.18],[2.84,-8.88],[6.32,-7.79],[11.35,-9.59],
		[15.34,-8.11],[14.51,-5.66],[15.83,-3.41],[15.56,2.94],[14.56,5.44],
		[11.1,6.13],[10.13,8.26],[6.75,8.94],[4.11,8.12],[1.77,9.65],
		[-2.41,8.41],[-4.5,8.96],[-7.52,7.62],[-10.65,8.41],[-14.19,6.31],
		[-15.71,3.59],[-15.45,.28],[-16.41,-2.03]
	])
	watercourse = PackedVector3Array([
		Vector3(-8.46,-10,.60),Vector3(-8.19,-6.17,.85),Vector3(-8.51,-3.21,.98),
		Vector3(-7.33,-1.05,.91),Vector3(-5.82,1.26,.80),Vector3(-5.53,3.29,.82),
		Vector3(-4.08,5.62,.61),Vector3(-5.1,10,1.32)
	])
	tributary = PackedVector3Array([
		Vector3(-.18,-10,.81),Vector3(.83,-7.11,.89),Vector3(1.52,-4.73,.74),
		Vector3(.81,-2.51,.78),Vector3(1.26,-.22,.92),Vector3(1.08,3.35,1.06),
		Vector3(2.31,6.48,.68),Vector3(4.32,10,1.37)
	])
	props = PackedVector3Array([
		Vector3(13.51,1.51,1.69),Vector3(-4.21,-6.05,2.16),
		Vector3(-12.58,-6.24,2.91),Vector3(12.11,-5.32,3.04),
		Vector3(5.78,-7.48,1.34),Vector3(-13.37,5.3,1.01),Vector3(-8.08,6.91,.65),
		Vector3(-1.47,7.83,.81),Vector3(13.11,4.53,.95)
	])

func _airmail() -> void:
	# Stepping-stone islands. A defender on the middle quay fires at the
	# outbound parade and catches it again after the long eastern turn.
	_route([
		[-13.31,3.54],[-10.86,4.45],[-7.11,5.3],[-3.45,5.48],
		[0.13,5.94],[4.14,5.31],[8.05,4.69],[11.3,3.15],
		[12.8,0.65],[12.25,-2.22],[10.38,-4.77],[7.25,-5.15],
		[4.92,-3.37],[4.81,-0.79],[3.23,0.79],[0.66,1.32],
		[-1.86,0.77],[-2.86,-1.22],[-2.62,-3.59],[-4.28,-5.57],
		[-7.08,-4.83],[-8.43,-2.61],[-9.38,-0.45],[-11.631,-1.598]
	])
	_outline([[-16.9,-10.28],[16.9,-10.28],[16.9,10.28],[-16.9,10.28]])
	dials = PackedVector3Array([
		Vector3(-13.15,3.79,2.99),Vector3(-10.71,-1.71,3.89),Vector3(-13.08,-5.01,2.81),
		Vector3(-6.07,-2.91,3.19),Vector3(-6.83,2.59,3.43),Vector3(-5.11,6.61,1.68),
		Vector3(.24,3.28,3.39),Vector3(.12,-3.58,3.37),Vector3(3.46,-6.67,2.17),
		Vector3(7.97,-1.54,3.93),Vector3(8.22,3.82,3.12),Vector3(5.91,6.41,2.07),
		Vector3(13.04,1.18,2.69),Vector3(12.05,-4.88,3.46)
	])
	props = PackedVector3Array([
		Vector3(-13.31,3.54,1.72),Vector3(-12.09,-2.87,2.71),
		Vector3(-13.36,-5.32,1.74),Vector3(12.71,-5.83,1.71),
		Vector3(2.93,-6.74,1.06),Vector3(5.75,6.82,.69),
		Vector3(-5.43,6.93,.79),Vector3(14.78,1.42,.53)
	])

func _lotus() -> void:
	# Long outer horseshoe and inner return. Two flooded channels prevent
	# the entire defence clustering on the double-coverage centreline.
	_route([
		[-13.22,-2.52],[-12.09,1.17],[-11.36,3.81],[-9.86,5.23],
		[-7.24,5.61],[-3.84,4.85],[0.07,4.61],[4.78,5.31],
		[8,5.48],[10.51,4.19],[11.47,1.76],[11.03,-1.71],
		[9.22,-4.55],[6.99,-5.22],[4.34,-4.76],[0.58,-4.47],
		[-2.74,-5.16],[-6.18,-4.67],[-7.82,-2.32],[-7.11,-0.5],
		[-4.94,0.11],[-2.62,-0.12],[0.86,-0.14],[2.66,0.18],
		[3.73,0.12]
	])
	_outline([
		[-15.66,-1.46],[-14.51,-5.74],[-12.27,-8.64],[-8.31,-9.37],
		[-5.61,-8.76],[-.5,-9.42],[4.62,-8.73],[10.47,-9.26],[13.55,-7.31],
		[15.13,-4.36],[15.73,.55],[14.8,4.79],[12.07,7.46],[8.53,9.51],[6.53,9.06],
		[4.84,7.45],[2.64,8.51],[.34,9.71],[-2.79,9.26],[-5.33,7.52],[-7.92,9.41],
		[-10.12,8.86],[-13.47,6.34],[-15.11,3.1]
	])
	watercourse = PackedVector3Array([
		Vector3(-5.37,-10,.61),Vector3(-4.4,-7.58,.83),Vector3(-3.73,-5.18,.90),
		Vector3(-3.3,-2.63,.59),Vector3(-4.61,-.18,.78),Vector3(-5.41,2.41,.78),
		Vector3(-4.48,4.8,.91),Vector3(-5.26,7.26,.97),Vector3(-6.93,10,.69)
	])
	tributary = PackedVector3Array([
		Vector3(4.71,-10,1.03),Vector3(3.49,-7.17,.68),Vector3(4.27,-4.21,.72),
		Vector3(5.06,-2.08,1.19),Vector3(5.73,.31,1.49),Vector3(5.43,2.32,1.00),
		Vector3(4.69,4.97,.82),Vector3(5.42,7.21,.78),Vector3(4.01,10,1.19)
	])
	props = PackedVector3Array([
		Vector3(-13.22,-2.52,1.68),Vector3(4.67,-.07,2.35),
		Vector3(-10.73,-6.68,2.64),Vector3(10.86,-6.71,2.37),
		Vector3(-.48,-7.82,1.65),Vector3(-13.71,3.62,.81),Vector3(13.61,.75,.91),
		Vector3(10.63,6.56,.91),Vector3(-9.42,7.67,.74),Vector3(.23,7.56,.79),
		Vector3(-3.23,-8.17,1.19),Vector3(2.27,-7.72,1.14)
	])

# The newer postal routes share the air-mail road material and crest.
func biome() -> int:
	return AIRMAIL if map_id >= ABYSS_MAIL else map_id

func _abyss_mail() -> void:
	_route([
		[-12,-2.5],[-9.8,-2.18],[-8.53,-.7],[-9.42,1.58],[-10.26,3.43],
		[-8.34,4.78],[-5.93,4.21],[-4.86,1.97],[-5.46,-.81],[-5.19,-3.21],
		[-2.73,-4.15],[-.91,-2.71],[.09,-.16],[-.26,2.53],[1.24,4.51],
		[4.15,4.56],[5.36,2.32],[4.24,-.25],[3.79,-2.64],[5.34,-4.11],
		[7.36,-3.46],[7.91,-1.12],[8.71,1.36],[10.91,1.75],[12.13,.03],[12,-2]
	])
	_outline([[-15,-3.99],[-12.3,-6.92],[-7,-7.64],[7,-7.64],[11.58,-6.93],
		[14.27,-5],[15.46,-1.68],[15.46,1.79],[13.6,5.3],[9.8,6.9],
		[5.68,7.56],[-9,7.55],[-12.91,6.43],[-15.1,3.62]])
	props = PackedVector3Array([
		Vector3(-12,-2.5,2.1),Vector3(12,-2,2.4),Vector3(0,-6.2,2.12),
		Vector3(-8.4,-5.7,1.22),Vector3(8.71,-5.87,1.24),
		Vector3(-12.14,4.48,1.15),Vector3(11.37,4.39,1.16),
		Vector3(-11.631,-5.72,1.21),Vector3(11.52,-5.571,1.161)
	])

func _starport() -> void:
	# A tight loop on the observatory side, then a wide turn over the railway.
	_route([
		[-11,-5],[-9,-3.86],[-8.11,-1.52],[-10.69,.89],[-11.3,3.57],
		[-9.15,5.12],[-5.18,4.56],[-3.17,2.49],[-3.72,.09],[-5.38,-1.87],
		[-4.56,-4.55],[-1.05,-5.49],[1.68,-4.08],[2.03,-1.56],[.37,.26],
		[.27,2.84],[2.98,5.26],[6.27,5.21],[7.66,2.65],[6.54,.03],
		[5.88,-2.64],[7.8,-4.78],[10.14,-4.48],[11.22,-2.42],[13,0]
	])
	_outline([[-15.6,-4.4],[-14,-7.36],[-10,-8.43],[-4.7,-7.49],[.1,-9.63],
		[4.63,-7.54],[10.83,-7.66],[14.4,-5.82],[15.6,-2.51],[15.21,3.22],
		[11.48,6.9],[6,7.98],[.05,7.53],[-7.9,7.96],[-13.26,6.63],[-15.46,3.29]])
	props = PackedVector3Array([
		Vector3(-11,-5,3.58),Vector3(13,0,2.05),Vector3(0,-8.5,3.2),
		Vector3(11.91,-5.84,1.47),Vector3(10.52,5.51,1.11),
		Vector3(-13.24,2.61,1.07),Vector3(-4.94,6.53,.78)
	])

func _whale_city() -> void:
	_route([
		[-9,-4],[-10.65,-2.74],[-11.46,-.46],[-10.12,2.28],[-7.33,3.06],
		[-4.6,2.16],[-3.83,-.49],[-5.02,-2.56],[-4.12,-4.47],[-1.67,-4.84],
		[.14,-3.46],[.58,-.81],[-.73,1.7],[-1.47,4.01],[.01,5.43],
		[2.84,5.39],[4.42,3.1],[4.34,.65],[3.66,-1.96],[4.37,-4.23],
		[6.68,-4.79],[9.14,-3.59],[9.12,-1.17],[8.82,.58],[9.69,1.61],[11,1]
	])
	_outline([[-15,-1.77],[-13.06,-5.82],[-8.78,-7.9],[-3.94,-8.44],[3.34,-8.4],
		[9,-7.5],[12.97,-5.39],[15.31,-2.1],[15.62,1.49],[13,4.54],
		[7.19,7.49],[2,8.54],[-4.87,7.99],[-10.56,6.2],[-14.13,3.91]])
	props = PackedVector3Array([
		Vector3(-9,-4,2.9),Vector3(11,1,2.1),Vector3(-12.81,-2.92,1.57),
		Vector3(.61,-6.29,1.03),Vector3(10.81,-4.36,1.27),
		Vector3(-7.44,5.24,.94),Vector3(6.19,5.28,.85)
	])

func _storm_sails() -> void:
	# Each of the tied ships holds its own turn. Two narrow gangways
	# separate the broad decks, leaving clear sightlines to both crossings.
	_route([
		[-12,-1.5],[-11.73,1.38],[-10.72,3.88],[-8.06,4.61],[-6.19,3.34],
		[-6.04,1.16],[-7.96,-1.14],[-8.5,-3.18],[-6.78,-4.57],[-4.73,-3.97],
		[-2.68,-2.58],[-2,-.26],[-2.54,2.16],[-1.46,4.76],[1.22,5.12],
		[3.12,3.51],[3.01,1.22],[1.62,-1.08],[1.84,-3.57],[3.85,-4.29],
		[5.79,-2.67],[6.65,-.51],[6.81,2.21],[8.71,3.64],[10.93,2.77],[11.96,.38],[12,-3.5]
	])
	_outline([[-16.2,-2.73],[-13.9,-7.32],[-8.93,-9.01],[-5.57,-7.87],
		[-4.64,-5.81],[-3.51,-8.47],[0.72,-9.49],[4.49,-8.22],[5.57,-5.55],
		[6.6,-7.8],[11.57,-8.34],[14.84,-6.02],[15.9,-1.99],[14.84,4.83],
		[12.22,7.71],[8.53,8.23],[5.59,5.55],[3.3,8.76],[-0.07,9.37],
		[-3.19,8.59],[-4.91,4.73],[-6.6,7.75],[-9.77,8.57],[-13.88,6.37],[-16.26,2.71]])
	props = PackedVector3Array([
		Vector3(-12,-1.5,2),Vector3(12,-3.5,2.6),Vector3(-10.64,-5.67,1.85),
		Vector3(.14,-6.31,1.86),Vector3(8.19,-5.55,1.54),
		Vector3(-13.23,3.88,.94),Vector3(12.44,4.02,1.13)
	])

func _meadow() -> void:
	_route([
		[-14.65, 4.9], [-12.1, 4.9], [-9.8, 4.9], [-7.35, 4.15],
		[-5.9, 2.2], [-6.35, 0.1], [-7.85, -2.1], [-7.35, -4.4],
		[-5, -5.55], [-2.2, -5.2], [-0.45, -3], [-0.5, -0.4],
		[-1.8, 2.4], [-1, 4.55], [1.6, 5.65], [4.75, 5.15],
		[6.75, 3.35], [7.45, 1.05], [6.55, -1.3], [5, -3.05],
		[5.59, -4.92], [8.49, -4.69], [9.62, -5.65], [10.14, -6.442]
	])
	_outline([
		[-15.6, -4], [-14.35, -7.5], [-10.9, -8.6], [-9.4, -8.8], [-6.8, -9.5],
		[-4.4, -9], [-2.8, -8.2], [0.4, -9], [3, -8.8], [4.9, -8.2], [7.8, -9],
		[10.7, -8.7], [12, -8.45], [14.4, -7.5], [15.35, -4.4], [15.35, -2.3],
		[14.4, 0.9], [14.8, 2.7], [13.4, 5.4], [12.7, 6.8], [9.6, 7.6], [7.5, 7.8],
		[6.7, 8.8], [3, 8.7], [0.75, 8.2], [-3.6, 9.6], [-5.5, 9], [-8, 9],
		[-9.3, 8.25], [-10.6, 8.5], [-12.8, 8.5], [-14.6, 7.2], [-15.65, 5.4],
		[-15.6, 3.75], [-14.8, 2], [-15.4, 0.65]
	])
	watercourse = PackedVector3Array([
		Vector3(-11.25, -5.1, 0.95), Vector3(-11.2, -3.85, 1.4),
		Vector3(-11.55, -2.25, 1.85), Vector3(-11.45, -0.8, 2.08),
		Vector3(-11.1, 0.9, 1.6), Vector3(-10.7, 2.1, 1.35),
		Vector3(-11, 4.0, 1.0), Vector3(-11, 5.75, 1.0),
		Vector3(-11.65, 7.25, 1.3), Vector3(-11.5, 8.1, 1), Vector3(-11.5, 10, 1)
	])
	tributary = PackedVector3Array([
		Vector3(13.3, -4.85, 0.85), Vector3(13.35, -3.5, 1.05),
		Vector3(12.75, -2.3, 1.42), Vector3(11.45, -0.65, 1.5),
		Vector3(11.0, 0.6, 1.25), Vector3(10.9, 2.7, 1.45),
		Vector3(10.3, 4.35, 1.75), Vector3(9.2, 5.55, 1.5),
		Vector3(8.7, 7, 1.1), Vector3(8.7, 9, 1.1)
	])
	bridges = [Rect2(-12.6, 3.8, 3.2, 2.2)]
	_hill(-11.85, -6.5, 3.9, 3.7, 3.5)
	_hill(-13.95, -3.1, 2.1, 3.2, 1.5)
	_hill(-8.55, -7.5, 2.2, 2.45, 2.4)
	_hill(-5.7, -8.15, 3.6, 1.85, 1.05)
	_hill(-0.9, -8.65, 3.45, 1.4, 0.65)
	_hill(9.95, -8.3, 2.6, 1.15, 0.85)
	_hill(14.6, -6.1, 1.3, 2.9, 1.15)
	_hill(13.8, 2.05, 1.65, 3.6, 0.85)
	_hill(-14.4, 1.1, 1.5, 2.6, 0.85)
	_hill(-7.85, 7.9, 2.5, 1.1, 0.45)
	_hill(4.5, 8.7, 3.35, 1.0, 0.4)
	props = PackedVector3Array([
		Vector3(-14.65, 4.9, 1.35), Vector3(11.55, -5.9, 2.45),
		Vector3(12.75, -3.15, 1.15), Vector3(12.3, 5.35, 1.4),
		Vector3(-13.75, 6.5, 0.87), Vector3(-1.6, 8.55, 0.85),
		Vector3(6.63, -7.85, 1.22), Vector3(10.36, -2.45, 0.77),
		Vector3(9.13, 2.41, 0.57), Vector3(-9.21, 3.38, 0.52),
		Vector3(2.94, -8.32, 0.73), Vector3(1.37, 8.22, 0.57),
		Vector3(-5.73, 7.37, 0.73)
	])

func _hill(x: float, z: float, rx: float, rz: float, level: float) -> void:
	terraces.append(Vector4(x, z, rx, rz))
	levels.append(level)

func _outline(points: Array) -> void:
	for p in points:
		contour.append(Vector2(p[0], p[1]))

func _route(points: Array) -> void:
	# Place cubic knots by hand and sample in world metres for constant speed.
	var raw := PackedVector2Array()
	for p in points:
		raw.append(Vector2(p[0], p[1]))
	for i in range(0, raw.size() - 1):
		var steps := maxi(2, roundi(raw[i].distance_to(raw[i + 1]) / 0.48))
		for k in steps:
			var t := k / float(steps)
			path.append(raw[i].cubic_interpolate(raw[i + 1], raw[maxi(i - 1, 0)],
				raw[mini(i + 2, raw.size() - 1)], t))
	path.append(raw[-1])

func _form_island() -> void:
	hills.resize(STRIDE * EXTENT.y * 2)
	hills.fill(VOID)
	_road2.resize(hills.size())
	_road2.fill(INF)
	for iz in range(-EXTENT.y, EXTENT.y):
		for ix in range(-EXTENT.x, EXTENT.x):
			var p := centre(ix, iz)
			if not Geometry2D.is_point_in_polygon(p, contour):
				continue
			var k := index(ix, iz)
			_road2[k] = road_distance_squared(p)
			if not dials.is_empty():
				for dial in dials:
					if p.distance_squared_to(Vector2(dial.x,dial.y)) <= dial.z * dial.z:
						hills[k] = 0.0
						break
				continue
			var spring := headwater(p)
			if spring > 0:
				hills[k] = spring - 0.5
				continue
			if map_id == 0 and Rect2(-12.5, -4.5, 0.5, 3.0).has_point(p):
				hills[k] = 1.75 if p.y < -2.5 else 1.5
				continue
			if is_river(p):
				# The east approach to the temple spans open air. The lower
				# river occupies another elevation, under the mountain fog.
				hills[k] = VOID if map_id in [1, CANYON] else BED
				continue
			var elevation := 0.0
			if _road2[k] > 2.25:
				for j in terraces.size():
					var h := terraces[j]
					var dx := (p.x - h.x) / h.z
					var dz := (p.y - h.y) / h.w
					var r2 := dx*dx + dz*dz
					if r2 < 1.0:
						elevation = maxf(elevation, levels[j] * minf(1.0, (1.0 - r2) * 1.8))
			hills[k] = snappedf(elevation, 0.25)

func headwater(p: Vector2) -> float:
	if map_id != 0 and map_id != 2:
		return VOID
	if map_id == 2:
		return 2.44 if Rect2(-10.5, -6.5, 1.0, 3.0).has_point(p) else VOID
	if Rect2(-12.0, -8.0, 1.5, 3.0).has_point(p) or Rect2(-13.5, -6.5, 1.5, 1.0).has_point(p):
		return 3.44
	if Rect2(-13.5, -5.5, 1.0, 1.0).has_point(p):
		return 3.44
	if Rect2(-13.5, -4.5, 1.0, 3.0).has_point(p):
		return 1.44
	return VOID

func is_river(p: Vector2) -> bool:
	return in_channel(p, watercourse) or in_channel(p, tributary)

func in_channel(p: Vector2, stream: PackedVector3Array) -> bool:
	for j in range(1, stream.size()):
		var a := stream[j - 1]
		var b := stream[j]
		if p.y >= a.y and p.y < b.y:
			var c := a.lerp(b, (p.y - a.y) / (b.y - a.y))
			return absf(p.x - c.x) <= c.z
	return false

static func mill_deck_height(p: Vector2, margin := 0.) -> float:
	for deck: Array in MILL_DECKS:
		var origin: Vector3 = deck[0]
		var offset := (p-Vector2(origin.x,origin.z)).rotated(deck[1])
		var span := float(deck[2])*.5
		if absf(offset.x)<span+margin and absf(offset.y)<float(deck[3])*.5+margin:
			var rise := float(deck[5])*clampf(.5+.5*offset.x/span,0.,1.)
			return origin.y+rise+float(deck[4])*maxf(0.,1.-offset.x*offset.x/(span*span))
	return VOID

func on_bridge(p: Vector2) -> bool:
	for b in bridges:
		if b.has_point(p):
			return true
	return false

static func index(ix: int, iz: int) -> int:
	return (iz + EXTENT.y) * STRIDE + (ix + EXTENT.x)

static func centre(ix: int, iz: int) -> Vector2:
	return (Vector2(ix, iz) + Vector2(0.5, 0.5)) * CELL

func tile(ix: int, iz: int) -> float:
	if ix < -EXTENT.x or iz < -EXTENT.y or ix >= EXTENT.x or iz >= EXTENT.y:
		return VOID
	return hills[index(ix, iz)]

func surface(p: Vector2) -> float:
	return tile(floori(p.x / CELL), floori(p.y / CELL))

func road_distance_squared(p: Vector2) -> float:
	var d2 := INF
	for i in range(1, path.size()):
		var q := Geometry2D.get_closest_point_to_segment(p, path[i - 1], path[i])
		d2 = minf(d2, p.distance_squared_to(q))
	return d2

func road2_at(ix: int, iz: int) -> float:
	return _road2[index(ix, iz)]

func can_build(p: Vector2) -> bool:
	if not p.is_finite() or absf(p.x) > 16 or absf(p.y) > 10:
		return false
	if surface(p) != 0.0 or road_distance_squared(p) < (FOOT + ROAD) * (FOOT + ROAD):
		return false
	return _fits(p)

func _fits(p: Vector2) -> bool:
	for s in props:
		if p.distance_squared_to(Vector2(s.x, s.y)) < (FOOT + s.z) * (FOOT + s.z):
			return false
	# Test the actual footprint against the voxel cells. No overhang above water,
	# clipped terrace or hidden exclusion when the map is rotated.
	for iz in range(floori((p.y - FOOT) / CELL), floori((p.y + FOOT) / CELL) + 1):
		for ix in range(floori((p.x - FOOT) / CELL), floori((p.x + FOOT) / CELL) + 1):
			if tile(ix, iz) != 0.0:
				var delta := (centre(ix, iz) - p).abs() - Vector2.ONE * (CELL * 0.5)
				if delta.max(Vector2.ZERO).length_squared() < FOOT * FOOT:
					return false
	return true
