extends RefCounted
## One reusable voxel shell for rolling combustion and smoke. Only exposed
## faces survive, and their local centres form a stable heat/noise field.
const NORMALS = [Vector3i.RIGHT, Vector3i.LEFT, Vector3i.UP, Vector3i.DOWN, Vector3i.BACK, Vector3i.FORWARD]
const U = [Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD, Vector3.RIGHT, Vector3.LEFT]
const V = [Vector3.BACK, Vector3.BACK, Vector3.RIGHT, Vector3.RIGHT, Vector3.UP, Vector3.UP]
static var cached:ArrayMesh

static func build()->ArrayMesh:
	if cached:return cached
	var positions:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var samples:=PackedFloat32Array()
	var indices:=PackedInt32Array()
	var voxels:={}
	var source:=RandomNumberGenerator.new()
	source.seed=49
	for z in range(-5,6):
		for y in range(-5,6):
			for x in range(-5,6):
				var v:=Vector3i(x,y,z)
				var r:=3.97+.28*sin(x+z*.65)+.18*cos(y*1.43-x)-.13*sin(z*2.7-y)
				if Vector3(v).length()<=r+source.randf_range(-.48,.52):
					voxels[v]=source.randf_range(.0,1.)
	for v:Vector3i in voxels:
		for i in 6:
			var n:Vector3i=NORMALS[i]
			if voxels.has(v+n):continue
			var c:=Vector3(v)*.125
			var cp:=c+Vector3(n)*.0625
			var u:Vector3=U[i]*.0625
			var d:Vector3=V[i]*.0625
			var j:=positions.size()
			positions.append_array(PackedVector3Array([cp-u-d,cp+u-d,cp+u+d,cp-u+d]))
			for k in 4:
				normals.append(Vector3(n))
				samples.append_array(PackedFloat32Array([c.x,c.y,c.z,voxels[v]]))
			indices.append_array(PackedInt32Array([j,j+2,j+1,j,j+3,j+2]))
	var raw:=[]
	raw.resize(Mesh.ARRAY_MAX)
	raw[Mesh.ARRAY_VERTEX]=positions
	raw[Mesh.ARRAY_NORMAL]=normals
	raw[Mesh.ARRAY_CUSTOM0]=samples
	raw[Mesh.ARRAY_INDEX]=indices
	cached=ArrayMesh.new()
	cached.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,raw,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	return cached
