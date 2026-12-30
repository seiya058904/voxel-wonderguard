extends SceneTree
## Build once per release, with a rendering backend that preserves MultiMesh
## buffers. Keep the source recipes as the editor fallback and ground truth.
const Island=preload("res://world/island.gd")
const Voxels=preload("res://world/voxels.gd")
const Faces=preload("res://world/faces.gd")
var stage:Node3D
var failed:=false

func _initialize()->void:
	call_deferred("run")

func own(node:Node)->void:
	for child in node.get_children():
		child.owner=stage
		own(child)

func state(subject:Object)->Dictionary:
	var result:={}
	for prop in subject.get_property_list():
		if not (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE):continue
		var field:String=prop.name
		var value=subject.get(field)
		if value==null or value is Voxels or value is Faces or value is RandomNumberGenerator:continue
		if value is Island.Layout:continue
		if value is Node:
			result[field]=stage.get_path_to(value)
		elif value is Array:
			var list:=[]
			for item in value:list.append(stage.get_path_to(item) if item is Node else item)
			result[field]=list
		elif value is RefCounted and not value is Resource:
			result[field]={"factory":value.get_script(),"fields":state(value)}
		else:result[field]=value
	return result

func check(ok:bool,note:String)->void:
	if not ok:
		failed=true
		push_error(note)

func run()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://baked"))
	for id in Island.Layout.MAP_COUNT:
		var world:=Island.new()
		world.build(id,2)
		stage=world._stage
		own(stage)
		var packed:=PackedScene.new()
		stage.set_meta("board",state(world.layout))
		var fields:={}
		for key in ["_voxel","_ground","_streams","_buildings","_sky","_egret","_legend","_fine","_soft_shadows"]:
			fields[key]=state_field(world.get(key))
		stage.set_meta("animation",fields)
		var path:=Island.file(id)
		check(packed.pack(stage)==OK,"Pack failed")
		check(ResourceSaver.save(packed,path,ResourceSaver.FLAG_COMPRESS)==OK,"Save failed")
		var copy:=Island.new()
		copy.mount(ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE),2)
		check(copy.path==world.path and copy.layout.hills==world.layout.hills,"Changed board")
		var instances:=0
		for node in stage.find_children("*","MultiMeshInstance3D",true,false):
			var mm:MultiMesh=node.multimesh
			instances+=mm.instance_count
			var clone=copy._stage.get_node(stage.get_path_to(node))
			check(mm.buffer.size()>=mm.instance_count*12 and mm.buffer==clone.multimesh.buffer,"Instance buffer: "+str(node.name))
		for q in [0,3,2]:
			world.set_quality(q)
			copy.set_quality(q)
			world.advance(.671)
			copy.advance(.671)
			for node in stage.find_children("*","Node3D",true,false):
				var clone=copy._stage.get_node(stage.get_path_to(node))
				check(node.transform.is_equal_approx(clone.transform) and node.visible==clone.visible,"Animation: "+str(node.name))
		print("BAKE ",id," ",instances," instances ",FileAccess.open(path,FileAccess.READ).get_length()," bytes")
		copy.free()
		world.free()
		if failed:break
		await process_frame
	quit(1 if failed else 0)

func state_field(value:Variant)->Variant:
	if value==null or value is Resource:return value
	if value is Array:
		var paths:=[]
		for node in value:paths.append(stage.get_path_to(node) if node else null)
		return paths
	return {"factory":value.get_script(),"fields":state(value)}
