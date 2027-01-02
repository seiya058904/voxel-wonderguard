extends SubViewport
## Submit one small representative draw on alternating title frames. The view uses
## the same MSAA, environment and MultiMesh vertex formats as play. No island scene is held.
const PuffShape = preload("res://fx/puff.gd")
const RimeShape = preload("res://fx/rime.gd")
const CommandFx = preload("res://fx/command.gd")
const AmmoFx = preload("res://fx/ammunition.gd")
var pending:Array[String]=[]
var sample:MultiMeshInstance3D
var _meshes:Dictionary={}
var outstanding:=false

func prepare(light)->void:
	size=Vector2i(32,32)
	own_world_3d=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	msaa_3d=get_parent().get_viewport().msaa_3d
	var eye:=Camera3D.new()
	eye.environment=light.env
	eye.position=Vector3(0.,1.,3.)
	eye.rotation.x=-.32
	add_child(eye)
	var key:=DirectionalLight3D.new()
	key.rotation=light.sun.rotation
	add_child(key)
	var quad:=QuadMesh.new()
	var box:=BoxMesh.new()
	_meshes = {
		"res://fx/puff.gdshader": PuffShape.build(),
		"res://fx/rime.gdshader": RimeShape.bake(),
		"res://fx/command.gdshader": CommandFx._grid(),
		"res://fx/ammunition.gdshader": AmmoFx.new(null)._mesh(0),
		"res://fx/ripple.gdshader": quad,
		"res://fx/ribbon.gdshader": preload("res://fx/batch.gd").ribbon_mesh(),
		"res://fx/scorch.gdshader": quad,
		"res://fx/chips.gdshader": box,
	}
	sample=MultiMeshInstance3D.new()
	sample.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=false
	mm.use_custom_data=true
	mm.mesh=box
	mm.instance_count=1
	mm.set_instance_transform(0,Transform3D.IDENTITY)
	mm.set_instance_custom_data(0,Color(.1,.1,.1,1.))
	sample.multimesh=mm
	add_child(sample)
	for file in ResourceLoader.list_directory("res://fx/"):
		if file.ends_with(".gdshader"):pending.append("res://fx/"+file)
	pending.sort()
	# No ongoing processing once the queue has drained.
	set_process(false)

func step()->void:
	if is_queued_for_deletion():return
	if outstanding:
		outstanding=false
		return
	if pending.is_empty():
		_meshes.clear()
		queue_free()
		return
	msaa_3d=get_parent().get_viewport().msaa_3d
	var path:String=pending.pop_front()
	sample.multimesh.mesh=_meshes.get(path, sample.multimesh.mesh)
	var mat:=ShaderMaterial.new()
	mat.shader=load(path)
	sample.material_override=mat
	render_target_update_mode=SubViewport.UPDATE_ONCE
	outstanding=true
