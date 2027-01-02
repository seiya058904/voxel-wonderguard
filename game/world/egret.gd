extends RefCounted
## A heron in slow, deep flight. The upper wings, carpals, folding neck and
## trailing legs have separate pivots. The toe position drives the water wake.
const Voxels := preload("res://world/voxels.gd")
const Layout := preload("res://world/layout.gd")
const Drift := preload("res://world/drift.gdshader")
const IVORY := Color("fdfdf7")
const UNDER := Color("cbdaf5")
const TIP := Color("fff9ef")
const BEAK := Color("ffaf24")
const INK := Color("2c2237")
const SCALE := 1.174
const TOE := Vector3(1.064,-0.555,0.0)

var route := Curve3D.new()
var bird: Node3D
var neck: Node3D
var legs: Node3D
var shoulder: Array[Node3D] = []
var wrist: Array[Node3D] = []
var drops: MultiMeshInstance3D
var spray := ShaderMaterial.new()
var sea: ShaderMaterial

func build(host: Node3D, mat: Material, water: ShaderMaterial) -> void:
	bird = Node3D.new()
	sea = water
	_path()
	host.add_child(bird)
	bird.name = "Snowy egret"
	var body := Voxels.new()
	body.glow = 0.51
	body.put(0,0,0,0.559,0.17,0.219,UNDER)
	body.put(-0.048,0.034,0,0.413,0.203,0.239,IVORY)
	body.put(-0.118,0.086,0,0.382,0.174,0.178,TIP)
	body.put(0.205,0.043,0,0.327,0.126,0.15,IVORY)
	for i in range(-2,3):
		var feather := Basis(Vector3.UP,i * -0.092) * Basis(Vector3.BACK,0.053-i*0.023)
		body.put(0.337,0.052,0.044*i,0.386 - absf(i) * 0.048,0.042,0.051,TIP,feather)
	body.attach(bird, "Tail fan", mat)
	var plume := Voxels.new()
	plume.glow = 0.57
	var joints := PackedVector3Array([
		Vector3(0.01,0,0), Vector3(-0.163,-0.092,0), Vector3(-0.279,-0.086,0),
		Vector3(-0.353,0.029,0), Vector3(-0.333,0.196,0), Vector3(-0.44,0.327,0),
		Vector3(-0.599,0.326,0)
	])
	for i in range(1,joints.size()):
		var width := 0.153 - 0.01 * i
		plume.beam(joints[i-1],joints[i],width,width,IVORY)
		plume.box(joints[i],Vector3.ONE * width,IVORY)
	plume.put(-0.571,0.343,0,0.211,0.106,0.131,IVORY)
	plume.put(-0.585,0.393,0,0.153,0.057,0.112,TIP)
	plume.put(-0.373,0.393,0,0.285,0.022,0.023,TIP,Basis(Vector3.BACK,-0.146))
	plume.put(-0.424,0.358,0.029,0.187,0.021,0.017,UNDER,Basis(Vector3.BACK,-0.249))
	plume.put(-0.672,0.341,0,0.112,0.06,0.114,BEAK)
	plume.put(-0.806,0.346,0,0.271,0.056,0.064,BEAK,Basis(Vector3.BACK,0.052))
	plume.put(-0.997,0.335,0,0.175,0.037,0.039,BEAK,Basis(Vector3.BACK,0.067))
	plume.put(-1.089,0.326,0,0.046,0.026,0.028,Color("e77412"))
	plume.glow = 0.0
	for s in [-1.0,1.0]:
		plume.put(-0.611,0.363,s*0.069,0.054,0.054,0.019,BEAK)
		plume.put(-0.609,0.367,s*0.082,0.041,0.039,0.013,INK)
		plume.put(-0.617,0.373,s*0.09,0.014,0.012,0.006,TIP)
	neck = plume.attach(bird,"S-neck",mat)
	neck.position = Vector3(-0.171,0.027,0)
	var shanks := Voxels.new()
	for s in [-1.0,1.0]:
		var dz: float = s * 0.048
		var tarsus := Vector3(0.651,-0.238,dz)
		var end := TOE + Vector3(0,s*0.009,dz)
		shanks.beam(Vector3(0.145,-0.015,dz),Vector3(0.333,-0.094,dz),0.059,0.067,UNDER)
		shanks.beam(Vector3(0.311,-0.089,dz),tarsus,0.033,0.038,INK)
		shanks.box(tarsus,Vector3(0.069,0.056,0.041),INK)
		shanks.beam(tarsus,end,0.031,0.034,INK)
		shanks.glow = 0.52
		for digit in range(-1,2):
			shanks.beam(end,end + Vector3(0.105,-0.018,digit*0.034),0.016,0.019,BEAK)
		shanks.glow = 0
	legs = shanks.attach(bird,"Trailing legs",mat)
	_wing(mat, -1.0)
	_wing(mat, 1.0)
	var spray_blocks := Voxels.new()
	spray.shader = Drift
	for j in 21:
		spray_blocks.sway = 7
		spray_blocks.gradient = j / 21.0
		spray_blocks.put(0,0,0,0.051,0.062,0.046,IVORY)
	drops = spray_blocks.attach(host, "Toe spray",spray,false)
	drops.extra_cull_margin = 1.41

func _wing(mat: Material, s: float) -> void:
	var arm := Voxels.new()
	arm.glow = 0.414
	arm.put(-0.021,0.011,s*0.269,0.207,0.092,0.568,IVORY)
	arm.put(-0.127,0.008,s*0.351,0.132,0.083,0.457,TIP)
	for i in 8:
		var f := (i + 0.5) / 8.0
		var flight := Basis(Vector3.UP, -s*0.152) * Basis(Vector3.BACK,-0.114)
		arm.put(0.152, -0.031, s * f * 0.611,0.312 + f * 0.116,0.045,0.092,UNDER,flight)
		arm.put(0.083,0.007,s * f * 0.602,0.348,0.046,0.086,IVORY,flight)
		arm.put(-0.032,0.047,s * f * 0.588,0.209,0.036,0.079,TIP,flight)
	var upper := arm.attach(bird, "Scapulars", mat)
	upper.position = Vector3(-0.029,0.061,s*0.059)
	shoulder.append(upper)
	var pen := Voxels.new()
	pen.glow = 0.53
	pen.put(-0.073,0.004,s*0.151,0.201,0.074,0.332,TIP)
	for i in 9:
		var f := i / 8.0
		var base := Vector3(-0.143 + f * 0.225,0.004,s * (0.163-f*0.167))
		var tip := Vector3(-0.093 + f*0.626,-0.02,s * (0.657 - 0.604 * f * f))
		var end := tip.lerp(base,0.271)
		pen.beam(base,end,0.097,0.071,IVORY if i % 2 == 0 else UNDER)
		pen.beam(end.lerp(base,0.043), tip,0.062,0.052,TIP)
		pen.beam(base + Vector3.UP * 0.026,base.lerp(tip,0.58) + Vector3.UP * 0.022,0.061,0.047,TIP)
	var hand := pen.attach(upper, "Flight feathers", mat)
	hand.position = Vector3(-0.016,0.015,s*0.558)
	wrist.append(hand)

func _path() -> void:
	# A closed Bézier circuit stays outside the occupied ice, skims the inlet
	# and climbs clear of the sailing ship before the bird banks north.
	var track := PackedVector3Array([
		Vector3(11,-0.332,10.669), Vector3(6.87,-0.734,9.281), Vector3(2.04,-0.768,9.61),
		Vector3(-5.12,-0.41,11.383), Vector3(-11.86,-0.031,10.766), Vector3(-19.294,2.871,6.943),
		Vector3(-21.443,5.611,-3.825), Vector3(-16.378,7.937,-13.586),
		Vector3(-3.811,4.713,-16.791), Vector3(8.213,5.191,-14.783),
		Vector3(16.263,4.379,-10.121), Vector3(19.467,3.946,-3.115), Vector3(19.073,2.617,6.636)
	])
	for i in track.size() + 1:
		var u := i % track.size()
		var prev := track[u - 1]
		var next := track[(u + 1) % track.size()]
		var tangent := prev.direction_to(next) / 3.0
		route.add_point(track[u],-tangent * prev.distance_to(track[u]),tangent * next.distance_to(track[u]))

func animate(t: float) -> void:
	var length := route.get_baked_length()
	var distance := fposmod(t * 3.546, length)
	var p := route.sample_baked(distance,true)
	var v := route.sample_baked(fposmod(distance - 0.061,length),true).direction_to(
		route.sample_baked(fposmod(distance + 0.061,length),true))
	var turn := v.cross(p.direction_to(route.sample_baked(fposmod(distance + 1.716,length),true))).y
	var yaw := atan2(v.z,-v.x)
	var near := 1.0 - smoothstep(-0.727,-0.286,p.y)
	var glide := 0.43 + 0.57 * smoothstep(-0.248,0.721,sin(t * 1.237))
	var beat := t * 10.186 + 0.384 * sin(t * 2.344)
	var tilt := -asin(clampf(v.y,-1.0,1.0))
	var bank := Basis(Vector3.UP,yaw) * Basis(Vector3.RIGHT,clampf(-turn * 1.51,-0.487,0.487)) * Basis(Vector3.BACK,tilt)
	bird.transform = Transform3D(bank.scaled(Vector3.ONE * SCALE),p + Vector3.UP * sin(beat - 1.686) * 0.031)
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var angle := 0.413 + near * 0.15 + sin(beat) * 0.61 * glide
		shoulder[i].rotation.x = -s * angle
		wrist[i].rotation.x = s * (0.237 - cos(beat + 3.409) * 0.498 * glide)
	neck.rotation.z = 0.044 * sin(t * 3.17) - tilt
	legs.rotation.z = -tilt + 0.207 * (1.0 - near) + 0.019 * sin(t*3.02)
	var toe := bird.transform * (legs.transform * TOE)
	var heading := Vector2(v.x,v.z).normalized()
	var dip := 1.0 - smoothstep(Layout.SEA + 0.03, Layout.SEA + 0.137, toe.y)
	sea.set_shader_parameter("wake",Vector4(toe.x,toe.z,heading.x,heading.y))
	sea.set_shader_parameter("lift",dip)
	drops.visible = dip > 0.018
	drops.position = Vector3(toe.x,Layout.SEA,toe.z)
	drops.rotation.y = yaw
	spray.set_shader_parameter("moment",t)
