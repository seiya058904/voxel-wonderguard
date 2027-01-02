extends RefCounted
## Shared construction details. All dimensions are in local metres; +Z is front.
const Voxels := preload("res://world/voxels.gd")
const Layout := preload("res://world/layout.gd")

const WOOD := Color("814328")
const BARK := Color("512d27")
const OAK := Color("bb6e31")
const HONEY := Color("db9445")
const PALE := Color("f5d8a8")
const STONE := Color("c49d82")
const GOLD := Color("efab33")
const BRASS := Color("a75b1e")
const RED := Color("d83721")
const SLATE := Color("362d3c")
const IRON := Color("584857")
const LAMP := Color("ffbc39")

var blocks := Voxels.new()
var rng := RandomNumberGenerator.new()
var root: Node3D
var material: Material
var layout: Layout
var chimney_top := Vector3.ZERO
var _lights: Array[OmniLight3D] = []
var _threshold := PackedByteArray()

func framing(p: Vector3, yaw: float, scale: float = 1.) -> Transform3D:
	return Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale),p)

func build(host: Node3D, land: Layout, mat: Material, torrent: Material) -> void:
	begin(host, land, mat)
	_draw(torrent)
	finish()

func _draw(_torrent: Material) -> void:
	pass

func animate(_t: float) -> void:
	pass

func set_quality(q: int) -> void:
	for i in _lights.size():
		_lights[i].visible = q >= _threshold[i]

func accent(p: Vector3, energy: float, reach: float, tint: Color, threshold := 1) -> void:
	var source := OmniLight3D.new()
	source.position = p
	source.light_energy = energy
	source.omni_range = reach
	source.light_color = tint
	source.light_specular = 0.232
	source.shadow_enabled = false
	root.add_child(source)
	_lights.append(source)
	_threshold.append(threshold)

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	rng.seed = land.map_id * 783 + 13542
	root = host
	layout = land
	material = mat
	var start := land.path[0]
	var dir := start.direction_to(land.path[1])
	_portal(Vector3(start.x, 0, start.y), atan2(dir.x, dir.y))

func finish() -> void:
	blocks.attach(root, "Landmarks", material)
	# MultiMesh owns its buffers now. The moving pieces stay independently rigged.
	blocks = null

func _portal(base: Vector3, yaw: float) -> void:
	var frame := Transform3D(Basis(Vector3.UP, yaw - 0.26), base)
	blocks.frame = frame
	blocks.put(0, -0.13, -0.08, 2.57, 0.29, 1.52, SLATE)
	blocks.put(0, -0.32, -0.39, 2.27, 0.24, 1.19, IRON)
	blocks.put(0, 0.86, -0.53, 1.78, 1.74, 0.23, Color("201729"))
	blocks.put(0, 1.75, -0.5, 1.24, 0.36, 0.24, SLATE)
	for i in range(-4, 5):
		blocks.put(i * 0.176, 0.84, -0.392, 0.128, 1.5, 0.07, Color("372336"))
		blocks.glow = 1.45
		blocks.put(i * 0.176, 0.65, -0.35, 0.025, 1.27, 0.025, Color("e1242b"))
		blocks.glow = 0
	for side in [-1.0, 1.0]:
		var s := float(side)
		blocks.put(s * 0.981, 0.69, 0, 0.38, 1.43, 0.91, SLATE)
		blocks.put(s * 1.038, 0.287, 0, 0.5, 0.48, 1.07, IRON)
		blocks.put(s * 1.087, 0.78, 0, 0.29, 0.41, 0.98, Color("7b3038"))
		blocks.put(s * 0.94, 1.27, 0, 0.41, 0.25, 0.97, IRON)
		var diagonal := Basis(Vector3.BACK, s * PI * 0.25)
		blocks.put(s * 0.712, 1.594, 0, 0.382, 0.81, 0.91, SLATE, diagonal)
		blocks.put(s * 0.732, 1.61, 0.46, 0.29, 0.76, 0.12, IRON, diagonal)
		blocks.glow = 1.8
		blocks.put(s * 0.99, 0.877, 0.522, 0.078, 0.64, 0.047, Color("ff3229"))
		blocks.put(s * 1.247, 0.79, 0.0, 0.069, 0.094, 0.66, Color("ff412a"))
		blocks.put(s * 0.711, 1.6, 0.546, 0.081, 0.51, 0.055, Color("ff3029"), diagonal)
		blocks.glow = 0
		for j in 3:
			blocks.put(s * 1.28, 0.31, j * 0.275 - 0.29, 0.042, 0.16, 0.109,
				Color("f19b36"), Basis(Vector3.RIGHT, 0.41))
		blocks.put(s * 0.57, 1.965, -0.04, 0.16, 0.23, 0.15, IRON)
		blocks.put(s * 0.57, 2.123, -0.04, 0.12, 0.135, 0.12, RED)
	blocks.put(0, 1.86, 0, 1.025, 0.31, 0.99, IRON)
	blocks.put(0, 1.897, 0.37, 0.56, 0.365, 0.36, SLATE)
	blocks.glow = 2.1
	blocks.put(0, 1.882, 0.558, 0.35, 0.098, 0.074, Color("ff3926"))
	blocks.put(0, 2.033, 0.11, 0.28, 0.05, 0.45, Color("fd342a"))
	blocks.glow = 0
	blocks.frame = Transform3D.IDENTITY

func bridge(base: Vector3, yaw: float, length: float, width: float, hump: float, vermilion := false, rise := 0.) -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis(Vector3.UP, yaw), base)
	var oak := Color("ba2422") if vermilion else OAK
	var rail := Color("d93820") if vermilion else HONEY
	var cross := width * 0.5
	var span := length * 0.5
	var pieces := maxi(8, roundi(length / 0.21))
	var step := length / pieces
	for j in pieces:
		var x := step * (j + 0.5) - span
		var y := rise*(x/length+.5) + hump * (1.0 - pow(x / span, 2.0))
		var pitch := atan(rise/length - 2.0 * hump * x / (span * span))
		var tilt := Basis(Vector3.BACK, pitch)
		blocks.put(x, y - 0.063, 0, step / cos(pitch) - 0.006, 0.126, width,
			Color("9b532a").lerp(Color("dd9541"), rng.randf()), tilt)
		if layout.map_id==0:
			blocks.box(Vector3(x,y,0)+tilt*Vector3(-step*.411,.004,0),Vector3(.029,.013,width-.139),HONEY,tilt)
			blocks.box(Vector3(x,y,0)+tilt*Vector3(step*.454,.005,0),Vector3(.017,.014,width-.118),WOOD,tilt)
			var knot := (sin(j*.487)*.416)*width
			blocks.put(x+.023,y+.008,knot,.031,.012,.107+.069*sin(2.161*j),OAK,tilt)
		for s in [-1.0, 1.0]:
			blocks.put(x, y + 0.005, s * (cross - 0.127), 0.046, 0.017, 0.046, BARK, tilt)
	for s in [-1.0, 1.0]:
		var z: float = s * cross
		for j in 8:
			var a := span * (j * 0.25 - 1.0)
			var b := a + span * 0.25
			var ascent_a := rise*(a/length+.5)
			var ascent_b := rise*(b/length+.5)
			var h0 := 1.0 - pow(a / span, 2.0)
			var h1 := 1.0 - pow(b / span, 2.0)
			blocks.beam(Vector3(a, ascent_a+h0 * (hump + 0.24) - 0.4, z),
				Vector3(b, ascent_b+h1 * (hump + 0.24) - 0.4, z), 0.125, 0.195, WOOD)
			var rail_h := 0.271 if width > 2.0 else 0.39
			blocks.beam(Vector3(a, ascent_a+h0 * (hump + 0.093) + rail_h, z),
				Vector3(b, ascent_b+h1 * (hump + 0.093) + rail_h, z), 0.12, 0.112, rail)
			blocks.beam(Vector3(a, ascent_a+h0 * hump + 0.088, z),
				Vector3(b, ascent_b+h1 * hump + 0.088, z), 0.14, 0.17, oak)
			if layout.map_id==0:
				var a0 := Vector3(a,ascent_a+h0*(hump+.093)+rail_h+.059,z)
				var b0 := Vector3(b,ascent_b+h1*(hump+.093)+rail_h+.059,z)
				blocks.beam(a0,b0,.146,.041,Color("ecac4e"))
				blocks.beam(a0+Vector3.DOWN*.11,b0+Vector3.DOWN*.11,.109,.06,WOOD)
			if j in [2, 4, 6]:
				blocks.put(a, ascent_a+h0 * (hump + 0.06) + rail_h * 0.5, z, 0.099, rail_h + 0.012, 0.112, oak)
				if layout.map_id==0:
					blocks.put(a,ascent_a+h0*(hump+.09)+rail_h,z+s*.068,.061,.062,.038,BRASS)
		var deck_frame := blocks.frame
		for k in [-1.0,1.0]:
			var x: float = k*(span-.077)
			blocks.frame = deck_frame.translated_local(Vector3.UP*rise*(x/length+.5))
			blocks.put(x, -0.415, z, 0.348, 0.94, 0.34, STONE)
			blocks.put(x, 0.32, z, 0.182, 0.636, 0.182, oak)
			blocks.put(x, 0.54, z, 0.21, 0.076, 0.21, BARK)
			if layout.map_id==0:
				blocks.put(x,.073,z,.283,.148,.279,BARK)
				blocks.put(x,.169,z,.242,.068,.246,OAK)
				blocks.put(x,.474,z,.241,.052,.244,BRASS)
				blocks.put(x,.553,z,.283,.091,.293,WOOD)
				blocks.put(x,.623,z,.299,.057,.296,HONEY)
				var lamp := Vector3(x,.682,z)
				var scale := 1.093 if s<0 else .893
				# Keep the near, wide bridge posts below enemies even at
				# the shallower atlas camera angle.
				if s>0. and width>2.: scale = .685
				lantern(lamp,scale)
				blocks.box(lamp+Vector3.UP*(.539*scale),Vector3(.113,.127,.107),GOLD,Basis(Vector3.BACK,.784))
				if s<0:
					accent(blocks.frame*(lamp+Vector3(0,.194,.095)),.429,1.432,Color("ffd78e"),3)
			else:
				lantern(Vector3(x, 0.625, z), .309 if layout.map_id==1 and s>0. else .74)
		blocks.frame = deck_frame
	blocks.frame = prev

func lantern(p: Vector3, scale: float, cool := false) -> void:
	var prev := blocks.frame
	blocks.frame = prev * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), p)
	blocks.put(0, 0.008, 0, 0.34, 0.064, 0.34, BARK)
	blocks.put(0, 0.066, 0, 0.288, 0.058, 0.288, BRASS)
	blocks.glow = 3.18
	blocks.put(0, 0.224, 0, 0.25, 0.262, 0.25, Color("8cfefe") if cool else Color("ffc442"))
	blocks.glow = 0
	for x in [-0.127, 0.127]:
		for z in [-0.127, 0.127]:
			blocks.put(x, 0.216, z, 0.036, 0.294, 0.036, BARK)
	blocks.put(0, 0.383, 0, 0.38, 0.074, 0.38, BARK)
	blocks.put(0, 0.44, 0, 0.26, 0.057, 0.26, BRASS)
	blocks.put(0, 0.501, 0, 0.108, 0.085, 0.108, GOLD)
	blocks.frame = prev

func bell(p: Vector3, scale: float) -> void:
	var prev := blocks.frame
	blocks.frame = prev * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * scale), p)
	blocks.put(0, 0.334, 0, 0.105, 0.18, 0.1, BRASS)
	blocks.put(0, 0.241, 0, 0.24, 0.095, 0.24, GOLD)
	blocks.put(0, 0.111, 0, 0.354, 0.184, 0.35, GOLD)
	blocks.put(0, 0.001, 0, 0.386, 0.072, 0.386, BRASS)
	blocks.put(0, -0.069, 0, 0.448, 0.098, 0.448, GOLD)
	blocks.put(0, -0.156, 0, 0.54, 0.087, 0.54, Color("ffc641"))
	blocks.put(0, -0.214, 0, 0.414, 0.03, 0.412, BARK)
	blocks.put(0, -0.258, 0, 0.104, 0.143, 0.11, WOOD)
	blocks.glow = 0.51
	blocks.put(0, -0.344, 0, 0.171, 0.14, 0.17, GOLD)
	blocks.put(-0.095, 0.09, 0.18, 0.053, 0.117, 0.024, Color("fff4ad"))
	blocks.glow = 0
	blocks.frame = prev

func crate(p: Vector3, size: float, yaw: float) -> void:
	var prev := blocks.frame
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * size)
	blocks.frame = prev * Transform3D(basis, p)
	blocks.put(0, 0.485, 0, 0.91, 0.935, 0.91, OAK)
	for s in [-1.0, 1.0]:
		for h in [0.09, 0.91]:
			blocks.put(0, h, s * 0.445, 1.0, 0.17, 0.103, HONEY)
			blocks.put(s * 0.445, h, 0, 0.103, 0.17, 0.88, WOOD)
		blocks.put(0, 0.5, s * 0.475, 0.901, 0.128, 0.066, WOOD, Basis(Vector3.BACK, s * 0.732))
		blocks.put(s * 0.469, 0.5, 0, 0.061, 0.126, 0.901, HONEY, Basis(Vector3.RIGHT, 0.74))
		for k in [-1.0, 1.0]:
			blocks.put(s * 0.416, 0.49, k * 0.424, 0.135, 0.671, 0.135, HONEY)
	blocks.frame = prev

func fence(a: Vector3, b: Vector3, count: int, red := false) -> void:
	for i in count + 1:
		var p := a.lerp(b, float(i) / count)
		blocks.box(p + Vector3.UP * 0.263, Vector3(0.13, 0.59, 0.13), RED if red else OAK)
		blocks.box(p + Vector3.UP * 0.583, Vector3(0.165, 0.072, 0.165), GOLD if red else HONEY)
	for y in [0.183, 0.406]:
		var up: Vector3 = Vector3.UP * y
		blocks.beam(a + up, b + up, 0.081, 0.1, RED if red else WOOD)
