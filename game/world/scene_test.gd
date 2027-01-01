extends SceneTree
## Exercise the same build, pause, resume and quality transitions used by
## the host. -- --geometry additionally samples placed scenery on a real GPU.
const Island := preload("res://world/island.gd")
const Layout := preload("res://world/layout.gd")
const Lighting := preload("res://core/lighting.gd")
const Orbit := preload("res://core/orbit.gd")
var world := Island.new()
var errors := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.add_child(world)
	var geometry := "--geometry" in OS.get_cmdline_user_args()
	if geometry and DisplayServer.get_name()=="headless":
		push_error("The geometry test reads the real MultiMesh buffers and needs a rendering backend.")
		quit(1)
		return
	var lights := Lighting.new()
	var camera := Orbit.new()
	root.add_child(lights)
	root.add_child(camera)
	var initial_total := 0
	var ids := range(Layout.MAP_COUNT)
	if "--carp" in OS.get_cmdline_user_args():
		ids.assign([Layout.CARP])
	if "--reef" in OS.get_cmdline_user_args():
		ids.assign([Layout.REEF])
	for sample in ids.size()+1:
		var id: int = ids[sample%ids.size()]
		lights.theme(id)
		var start := Time.get_ticks_usec()
		world.build(id,3)
		var elapsed := (Time.get_ticks_usec()-start)/1000.0
		await process_frame
		_check(world.get_child_count()==1,"Previous scenery not detached")
		_check(world.clock==0.0,"Environment clock not reset")
		_check(world.layout.map_id==id and world.path.size()>24,"Missing path")
		var nodes := world.find_children("*","Node3D",true,false)
		var total := 0
		for n: Node3D in nodes:
			if n is MultiMeshInstance3D:
				total += n.multimesh.instance_count
		_check(total > 3000 and nodes.size()<180,"Unexpected mesh assembly")
		if sample==0:
			initial_total = total
		if sample==ids.size():
			_check(total==initial_total,"Repeated builds must be deterministic")
		var updates := 0
		for q in [3,0,1,2,3]:
			var view := [Vector3(165,22,32),Vector3(-112,78,5),Vector3(93,32,18),Vector3(7,43,20.15)][q] as Vector3
			camera.focus(Vector3(0,0,0.45),view.x,view.y,view.z,true)
			for p: Vector2 in world.path:
				var sample_point := camera.terrain(camera.project(p))
				_check(p.distance_to(sample_point)<0.001,"Picking diverged from road after rotation")
			lights.set_quality(q)
			world.set_quality(q)
			var before := Time.get_ticks_usec()
			for step in 48:
				world.advance(0.0167)
			updates += Time.get_ticks_usec()-before
			lights.advance(48*0.0167)
			var frozen := _pose(nodes)
			world.advance(0)
			_check(frozen==_pose(nodes),"An animation advanced during pause")
			world.advance(0.5)
			lights.advance(0.5)
			_check(frozen!=_pose(nodes),"No moving landmark after resume")
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
		print("Map %d: %.1f ms build, %d spatial nodes, %d instanced elements, %.1f us mean advance" % [
			id,elapsed,nodes.size(),total,updates/240.0])
		if geometry and sample<ids.size():
			_footprints(nodes)
		world.advance(21600.0)
		_pose(nodes)
		_check(world.find_children("*","Node3D",true,false).size()==nodes.size(),"Orphaned animation nodes")
	print("Scene test: %d problems." % errors)
	if DisplayServer.get_name()!="headless":
		await preload("res://core/retirement.gd").drain(self)
	quit(1 if errors else 0)

func _pose(nodes: Array[Node]) -> Array[Transform3D]:
	var result: Array[Transform3D] = []
	for n: Node3D in nodes:
		if not n.transform.is_finite():
			_check(false,"Non-finite pose: " + n.name)
		result.append(n.transform)
	return result

func _footprints(nodes: Array[Node]) -> void:
	# Restrict this check to static, non-trivial scenery at the height of a
	# tower base. A grid is a reproducible sample, not a collision solver.
	var available := {}
	for ix in range(-64,65):
		for iz in range(-40,41):
			var cell := Vector2i(ix,iz)
			if world.can_build(Vector2(cell)*0.25):
				available[cell] = true
	var hits := {}
	for n: Node3D in nodes:
		if not n is MultiMeshInstance3D:
			continue
		if n.name=="Basalt" and world.layout.map_id==0:
			# Neither tower probes nor enemy markers catch a very low capstone
			# protruding through a timber deck. Check the two bridges directly.
			_bridge_stones(n)
		if n.name not in ["Landmarks","Orchard and firs","Leaf tips","Rock gardens","Flowering plum","Plum stamens",
			"Pearlescent shell","Reef outcrops","Staghorn and nematocysts","Kelp forest","Sunken arches","Sea temple lintels"]:
			continue
		var mm: MultiMesh = n.multimesh
		for i in mm.instance_count:
			var xf := n.global_transform * mm.get_instance_transform(i)
			# The scenery checked here is attached to the playable diorama.
			# Far scenery has its own nodes and is intentionally excluded.
			if not xf.is_finite() or xf.origin.length_squared() > 32.0*32.0:
				_check(false,"Scenery out of bounds: %s at %s" % [n.name,xf.origin])
				break
			if xf.origin.y<0.242 or xf.origin.y>1.309 or xf.basis.get_scale().length_squared()<0.051:
				continue
			var point := Vector2(xf.origin.x,xf.origin.z)
			var nearest := Vector2i((point*4.0).round())
			for dx in range(-2,3):
				for dy in range(-2,3):
					var cell := nearest+Vector2i(dx,dy)
					if available.has(cell) and point.distance_squared_to(Vector2(cell)*0.25)<0.451*0.451:
						hits[cell] = str(n.name," at ",xf.origin.snapped(Vector3.ONE*0.01))
	if not hits.is_empty():
		for cell: Vector2i in hits.keys().slice(0,48):
			print("  Sample %s: %s" % [Vector2(cell)*0.25,hits[cell]])
	_check(hits.is_empty(),"Scenery in %d tower centres on map %d" % [hits.size(),world.layout.map_id])

func _bridge_stones(node: MultiMeshInstance3D) -> void:
	var mm := node.multimesh
	for i in mm.instance_count:
		var xf := node.global_transform*mm.get_instance_transform(i)
		var p := xf.origin
		var extent := xf.basis.get_scale()*.5
		var top := p.y+extent.y
		if top<.046 or p.y-extent.y>.951:
			continue
		for x: int in [-1,0,1]:
			for z: int in [-1,0,1]:
				var point := Vector2(p.x+x*extent.x,p.z+z*extent.z)
				var deck := Layout.mill_deck_height(point,-.067)
				if deck!=Layout.VOID and top>deck+.009:
					_check(false,"Rock at %s rises to %.3f through bridge at %.3f" % [point,top,deck])
					return

func _check(condition: bool, message: String) -> void:
	if not condition:
		errors += 1
		push_error(message)
