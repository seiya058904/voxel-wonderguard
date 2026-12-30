extends MultiMeshInstance3D
## Fixed ring buffer. Per-instance transform columns reused by the vertex shader:
## motion vector, scale, linear RGB, world-space origin.
var mat := ShaderMaterial.new()
var _cursor := 0
var _count := 0
var _capacity := 0
var _edge := 0.0

func init(shader: Shader, mesh: Mesh, capacity: int) -> void:
	_capacity = capacity
	mat.shader=shader
	material_override=mat
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=mesh
	multimesh.instance_count=capacity
	multimesh.visible_instance_count=0
	multimesh.custom_aabb=AABB(Vector3(-28,-5,-25),Vector3(56,32,50))

func reset() -> void:
	_count=0
	_cursor=0
	_edge=0.0
	multimesh.visible_instance_count=0

func step(time:float) -> void:
	if _count>0 and time>=_edge:
		reset()
	mat.set_shader_parameter("moment",time)

func spawn(at:Vector3, v:Vector3, size:Vector3, rgb:Color, start:float, life:float, mode:int, param:float) -> void:
	_edge=maxf(_edge,start+life)
	var record := Transform3D(Basis(v,size,Vector3(rgb.r,rgb.g,rgb.b)),at)
	multimesh.set_instance_transform(_cursor,record)
	multimesh.set_instance_custom_data(_cursor,Color(start,1.0/life,float(mode),param))
	_cursor=(_cursor+1)%_capacity
	if _count<_capacity:
		_count+=1
		multimesh.visible_instance_count=_count
