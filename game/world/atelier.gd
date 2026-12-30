extends "res://world/landmarks.gd"
## Shared workshop surfaces for the illustrated worlds. Connected faces
## trace a liquid's channel exactly, including its square ledges and spill.
const Faces := preload("res://world/faces.gd")
const Walnut := preload("res://world/walnut.gdshader")
const Liquid := preload("res://world/liquid.gdshader")
const Door := preload("res://world/door.gdshader")
const NEIGHBORS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var _flows: Array[ShaderMaterial] = []

func tabletop(y: float, maple: bool) -> void:
	var desk := Faces.new()
	desk.top(Vector3(0,y,0),128,128,Color.WHITE)
	var mat := ShaderMaterial.new()
	mat.shader = Walnut
	mat.set_shader_parameter("maple",maple)
	desk.attach(root,"Worktable",mat)

func glaze(kind: int) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = Liquid
	mat.set_shader_parameter("kind",kind)
	_flows.append(mat)
	return mat

func threshold(frame: Transform3D, w: float, h: float, cosmos := false) -> void:
	var entrance := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2(w,h)
	entrance.mesh = plane
	entrance.transform = frame * Transform3D(Basis.IDENTITY, Vector3.UP*h*0.5)
	var gate_mat := ShaderMaterial.new()
	gate_mat.shader = Door
	gate_mat.set_shader_parameter("cosmic",cosmos)
	_flows.append(gate_mat)
	entrance.material_override = gate_mat
	root.add_child(entrance)

func animate(t: float) -> void:
	for flow in _flows:
		flow.set_shader_parameter("moment",t)

func tube(basis: Transform3D, radius: float, height: float, wall: float, tint: Color, sides := 12) -> void:
	# Local +Y is the axis. The centre stays hollow, even in inclined spouts.
	var old := blocks.frame
	blocks.frame = old * basis
	var w := 2.0 * radius * tan(PI/sides) + 0.012
	for i in sides:
		var rot := Basis(Vector3.UP,TAU*i/sides)
		blocks.box(rot*Vector3(0,0,radius-wall*0.411),Vector3(w,height,wall),tint,rot)
	blocks.frame = old

func disk(p: Vector3, radius: float, h: float, tint: Color, sides := 12) -> void:
	# Crossed rectangular chords tile a regular prism without a centre seam.
	for i in sides/2:
		blocks.box(p,Vector3(2.0*radius*tan(PI/sides),h,2.0*radius),tint,Basis(Vector3.UP,i*TAU/sides))
	blocks.box(p,Vector3(1.347*radius,h*0.994,1.347*radius),tint)

func flat_star(p: Vector3, size: float, col: Color, axis := Basis.IDENTITY) -> void:
	for i in 4:
		var a := axis * Basis(Vector3.BACK,i*PI*0.25)
		blocks.box(p,Vector3(size*0.132,size*(0.709 if i%2 else 1.0),size*0.11),col,a)
	blocks.box(p,Vector3.ONE*size*0.259,col,axis*Basis(Vector3.BACK,PI*0.25))

func in_channel(p: Vector2) -> bool:
	return layout.surface(p) == Layout.BED

func support(x: float, z: float) -> Vector3:
	var p := Vector2(x,z)
	if layout.surface(p) != 0:
		push_warning("Scenery outside page at (%s, %s)" % [x,z])
	return Vector3(x,0,z)
