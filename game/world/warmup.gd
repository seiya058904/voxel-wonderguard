extends SubViewport
## Submit one small representative draw on alternating title frames. The view uses
## the same MSAA and environment as play. No island scene or texture is held.
var pending:Array[String]=[]
var sample:MultiMeshInstance3D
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
	sample=MultiMeshInstance3D.new()
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=true
	mm.use_custom_data=true
	mm.mesh=BoxMesh.new()
	mm.instance_count=1
	mm.set_instance_transform(0,Transform3D.IDENTITY)
	mm.set_instance_color(0,Color.WHITE)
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
		queue_free()
		return
	msaa_3d=get_parent().get_viewport().msaa_3d
	var mat:=ShaderMaterial.new()
	mat.shader=load(pending.pop_front())
	sample.material_override=mat
	render_target_update_mode=SubViewport.UPDATE_ONCE
	outstanding=true
