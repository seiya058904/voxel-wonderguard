extends MultiMeshInstance3D
## Dynamic-watermark ring buffer. Reuses expired slots before growing the active
## draw range and shrinks visible_instance_count as tail slots expire.
var mat := ShaderMaterial.new()
var _cursor := 0
var _count := 0
var _capacity := 0
var _edge := 0.0
var _now := 0.0
var _end := PackedFloat32Array()

func init(shader: Shader, mesh: Mesh, capacity: int) -> void:
	_capacity = capacity
	_end.resize(capacity)
	_end.fill(0.0)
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
	_now=0.0
	_end.fill(0.0)
	multimesh.visible_instance_count=0

func step(time:float) -> void:
	_now=time
	if _count==0:
		return
	if time>=_edge:
		reset()
		return
	var shrunk := _count
	while shrunk > 0 and _end[shrunk - 1] <= time:
		shrunk -= 1
	if shrunk != _count:
		_count = shrunk
		multimesh.visible_instance_count = shrunk
		if _cursor >= shrunk:
			_cursor = 0
		if shrunk == 0:
			_edge = 0.0
			return
	mat.set_shader_parameter("moment",time)

func spawn(at:Vector3, v:Vector3, size:Vector3, rgb:Color, start:float, life:float, mode:int, param:float) -> void:
	var finish := start + life
	_edge = maxf(_edge, finish)
	var slot := -1
	if _count > 0:
		var tries := mini(8, _count)
		var idx := _cursor % _count
		for _k in tries:
			if _end[idx] <= _now:
				slot = idx
				_cursor = (idx + 1) % _count
				break
			idx += 1
			if idx >= _count:
				idx = 0
	if slot < 0:
		if _count < _capacity:
			slot = _count
			_count += 1
			multimesh.visible_instance_count = _count
			_cursor = slot
		else:
			slot = _cursor
			_cursor = (_cursor + 1) % _capacity
	_end[slot] = finish
	var record := Transform3D(Basis(v,size,Vector3(rgb.r,rgb.g,rgb.b)),at)
	multimesh.set_instance_transform(slot,record)
	multimesh.set_instance_custom_data(slot,Color(start,1.0/life,float(mode),param))
