extends SceneTree
## Exhaustive art-contract and instancing checks. No campaign or save files are touched.
## Use --script res://units/atlas_test.gd. Optional -- stress 120 executes the live
## instance loop for that number of frames after all geometry has been checked.
## Pass -- guards 6 to isolate all 30 forms of the seventh tower style.
const Cast := preload("res://units/cast.gd")
const Arsenal := preload("res://sim/arsenal.gd")
const Towers := preload("res://units/tower_rig.gd")
const Foes := preload("res://units/foe_rig.gd")
var guard_skins := Cast.TOWER_STYLES.size()
var first_guard := 0
var foe_skins := Cast.FOE_STYLES.size()
const N_TOWERS := 160
const N_FOES := 512
var cast := Cast.new()
var errors: Array[String] = []
var geometry := {}
var complete := {}
var totals := [0, 0, 0]
var max_tris := [0, 0, 0]
var tallest := [0.0, 0.0, 0.0]
var widest := [0.0, 0.0, 0.0]
var forms: Array[Dictionary] = []
var creatures: Array[Dictionary] = []
var observed_joints := [{}, {}]
var observed_sockets := [{}, {}]

func _initialize() -> void:
	call_deferred("_run")

func _require(ok: bool, description: String) -> void:
	if not ok:
		errors.append(description)
		push_error(description)

func _run() -> void:
	root.add_child(cast)
	# A failed include leaves the material loadable but strips its uniforms.
	# Catch this before any portraits or verification images are captured.
	for surface: Shader in [Cast.Surface, Cast.FoeSurface]:
		var uniforms: Array[String] = []
		for property in surface.get_shader_uniform_list():
			uniforms.push_back(property.name)
		for uniform in ["family", "lineage", "bevel", "feedback", "fracture_detail"]:
			_require(uniforms.has(uniform), "Missing figurine shader uniform " + uniform)
	# These anchors cancel the turret yaw by part ID on both backends.
	for anchored in [Towers.J.BASE, Towers.J.TEMPLE_BELL, Towers.J.TEMPLE_SASH]:
		_require(not Towers.PORTABLE_DRIVES.has(anchored), "Fixed joint remapped to a tracking joint")
	_require(Towers.PORTABLE_DRIVES.get(Towers.J.TURNTABLE, Towers.J.TURNTABLE) in
		[Towers.J.TURNTABLE, Towers.J.ORBIT, Towers.J.COUNTER], "Turntables must rotate in the horizontal plane")
	_require(Towers.PORTABLE_DRIVES[Towers.J.TORUS] == Towers.PORTABLE_DRIVES[Towers.J.LIGHTNING],
		"The ring and its orb must share a moving center")
	for drive in Towers.PORTABLE_DRIVES.values():
		_require(not Towers.PORTABLE_DRIVES.has(drive), "A portable drive must resolve in one lookup")
	var args := OS.get_cmdline_user_args()
	if args.has("campaign"):
		guard_skins = mini(guard_skins, preload("res://sim/battle.gd").TOWER_COUNT)
		foe_skins = mini(foe_skins, preload("res://sim/battle.gd").SKIN_COUNT)
	if args.has("guards"):
		var slot := args.find("guards") + 1
		if slot < args.size() and args[slot].is_valid_int():
			first_guard = args[slot].to_int()
			if first_guard < 0 or first_guard >= guard_skins:
				push_error("Invalid guard skin " + args[slot])
				quit(1)
				return
			guard_skins = first_guard + 1
		foe_skins = 0
	var start := Time.get_ticks_usec()
	var begin_memory := OS.get_static_memory_usage()
	_catalogue()
	var generation_time := (Time.get_ticks_usec() - start) / 1000.0
	print("catalogue count=", cast._assets.size(), " tower_forms=", forms.size(), " creatures=", creatures.size(),
		" all_preview_pairs_ms=%.2f" % generation_time, " static_memory_delta_MiB=%.2f" %
		((OS.get_static_memory_usage() - begin_memory) / 1048576.0))
	start = Time.get_ticks_usec()
	for key in cast._assets:
		_audit(key)
	var total := cast._assets.size()
	var expected := 0
	for skin in range(first_guard, guard_skins):
		expected += Arsenal.TRAITS[skin].size() * Cast.FORMS
	_require(total == expected + foe_skins * Cast.ENEMIES.size(), "Some shape keys collided")
	_require(Cast.FOE_STYLES.size() == Cast.BOSS_STYLES.size(), "Missing boss builder")
	_require(complete.size() == total, "Identical art assets across gameplay variants")
	_require(geometry.size() == total, "Every upgrade and branch needs distinct 3D geometry")
	print("mesh_audit_ms=%.2f" % ((Time.get_ticks_usec() - start) / 1000.0),
		" unique_geometry=", geometry.size(), " unique_assets=", complete.size(),
		" animated_joints=", [observed_joints[0].size(), observed_joints[1].size()])
	print("groups=[tower,creature,boss] total_triangles=", totals, " max_triangles=", max_tris,
		" max_height=", tallest, " max_width=", widest)
	_check_facet()
	_sync_checks()
	if foe_skins > 0: _fracture_checks()
	if foe_skins > 0 and args.has("stress"):
		var frames := args[1].to_int() if args.size() > 1 else 120
		await _stress(clampi(frames, 5, 3600))
	cast.free()
	print("atlas_test_failures=", errors.size())
	if DisplayServer.get_name() != "headless":
		await preload("res://core/retirement.gd").drain(self)
	quit(0 if errors.is_empty() else 1)

func _catalogue() -> void:
	var id := 1
	for skin in range(first_guard, guard_skins):
		cast.set_theme(skin)
		for kind in Cast.TOWERS:
			if not Arsenal.TRAITS[skin].has(kind): continue
			for variant in Cast.FORMS:
				var level := mini(4, variant + 1)
				var branch := maxi(0, variant - 2)
				var first := cast.preview(kind, level, branch) as MeshInstance3D
				var second := cast.preview(kind, level, branch, skin) as MeshInstance3D
				_require(first.mesh == second.mesh, "Tower cache did not reuse the mesh")
				first.free()
				second.free()
				forms.append({"id": id, "skin": skin, "kind": kind, "level": level, "branch": branch,
					"pos": Vector2(id % 19, id % 7), "aim": Vector2(0, 1), "target": 0, "cooldown": 0.1, "heat": 0})
				id += 1
	for skin in foe_skins:
		cast.set_theme(skin)
		for kind in Cast.ENEMIES:
			var first := cast.enemy_preview(kind) as MeshInstance3D
			var second := cast.enemy_preview(kind, skin) as MeshInstance3D
			_require(first.mesh == second.mesh, "Creature cache did not reuse the mesh")
			first.free()
			second.free()
			creatures.append({"id": id, "skin": skin, "kind": kind,
				"pos": Vector2(id % 13, id % 11), "dir": Vector2(0, 1), "dist": 0.0,
				"slow": 0.0, "burn": 0.0, "stun": 0.0, "shield": 0.0, "hp": 1.0,
				"max_hp": 1.0, "calls": 0, "pulse": 1.0, "velocity": 1.0, "speed": 1.0})
			id += 1

func _describe(key: int) -> String:
	var idx := key & 63
	if idx >= Cast.FOE_OFFSET:
		return "skin%d/%s" % [key >> 6, Cast.ENEMIES[idx - Cast.FOE_OFFSET]]
	@warning_ignore("integer_division")
	return "skin%d/%s/%d" % [key >> 6, Cast.TOWERS[idx / Cast.FORMS], idx % Cast.FORMS + 1]

func _audit(key: int) -> void:
	var model: Cast.Figure = cast._assets[key]
	var mesh: ArrayMesh = model.mesh
	var label := _describe(key)
	var group := 2 if model.family == 7 else 1 if model.family else 0
	var bounds := mesh.get_aabb()
	_require(mesh.get_surface_count() == 1, label + " must stay in one batch")
	_require(bounds.is_finite() and bounds.has_volume(), label + " invalid bounds")
	_require(bounds.position.y > -0.26, label + " sinks underground " + str(bounds.position.y))
	_require(bounds.end.y < [3.4, 2.2, 5.0][group], label + " too high " + str(bounds.end.y))
	var material := mesh.surface_get_material(0) as ShaderMaterial
	_require(material.shader == (Cast.Surface if model.family == 0 else Cast.FoeSurface), label + " wrong shader")
	_require(material.get_shader_parameter("family") == model.family, label + " wrong rig")
	_require(material.get_shader_parameter("lineage") == key >> 6, label + " wrong skin")
	if group != 1:
		_require(not model.ports.is_empty(), label + " missing hardpoints")
		_require(model.ports.size() == model.sockets.size(), label + " missing socket rig")
		for socket in model.sockets:
			var list: Dictionary = observed_sockets[mini(1, group)]
			var id := int(socket.w)
			if not list.has(id) and OS.get_cmdline_user_args().has("sockets"):
				print(label, " socket=", socket, " tips=", model.ports)
			list[id] = true
		for p in model.ports:
			_require(p.is_finite() and bounds.grow(0.48).has_point(p), label + " invalid port " + str(p))
	var arrays := mesh.surface_get_arrays(0)
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var joints: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var pivots: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var face_data: PackedByteArray = arrays[Mesh.ARRAY_CUSTOM0]
	var centres := PackedByteArray()
	if model.family:
		centres = arrays[Mesh.ARRAY_CUSTOM1]
		_require(centres.size() == positions.size() * 4, label + " missing fracture data")
	else:
		_require(arrays[Mesh.ARRAY_CUSTOM1] == null, label + " non-breakable tower carries fracture data")
	var count := positions.size()
	_require(count != 0 and count % 24 == 0, label + " incomplete box")
	_require(count == colours.size() and count == joints.size() and count == pivots.size() and count == normals.size(),
		label + " missing surface channel")
	_require(face_data.size() == count * 4, label + " missing per-face bevel data")
	var hash_geom := hash(positions)
	var hash_all := hash([hash_geom, hash(colours), hash(joints)])
	if geometry.has(hash_geom):
		print("identical_mesh_positions=", [label, geometry[hash_geom]])
	geometry[hash_geom] = label
	complete[hash_all] = label
	@warning_ignore("integer_division")
	var tris := mesh.surface_get_array_index_len(0) / 3
	totals[group] += tris
	max_tris[group] = maxi(max_tris[group], tris)
	tallest[group] = maxf(tallest[group], bounds.end.y)
	widest[group] = maxf(widest[group], bounds.size.x)
	var max_id := Towers.J.size() if group == 0 else Foes.J.size()
	var bad := 0
	var sample := Vector3.ZERO
	var rigs: Dictionary = observed_joints[mini(1, group)]
	for i in range(0, count, 24):
		var j := roundi(joints[i].x)
		rigs[j] = true
		var lineage := key >> 6
		var wild := group != 0 and ((lineage in [4, 5] and j >= 96 and j <= 149)
			or (lineage == 6 and j >= 150 and j < 200)
			or (lineage == 7 and group == 1 and j >= 280 and j < 320)
			or (lineage == 7 and group == 2 and j >= 320 and j < 336))
		if not joints[i].is_finite() or not pivots[i].is_finite() or j < 0 or (j >= max_id and not wild):
			_require(false, label + " invalid joint id or pivot")
			break
		# Check all three principal edge lengths and handedness from the first
		# face and its opposite. Catches negative box dimensions and bad cutouts.
		var a := positions[i]
		var b := positions[i + 1]
		var c := positions[i + 3]
		var opposite := positions[i + 4]
		if group == 0 and j == Towers.J.CORAL_PEARL:
			var anchor:=Vector3(pivots[i].x,joints[i].y,pivots[i].y)
			var middle:=(a+positions[i+2]+opposite+positions[i+6])*.25
			_require(anchor.distance_to(middle)<.129,label+" detached mesh on palm pearl")
		if centres.size() == count * 4:
			var k := i * 4
			var encoded := Vector3(centres[k] - 128, centres[k + 1] - 8, centres[k + 2] - 128) * 0.025
			var center := (a + positions[i + 2] + opposite + positions[i + 6]) * 0.25
			var delta := (center - encoded).abs()
			if delta[delta.max_axis_index()] > 0.01251:
				_require(false, "%s inaccurate block centre near %s" % [label, center])
				break
			var signature := centres.decode_u32(k)
			for v in range(1, 24):
				if centres.decode_u32(k + v * 4) != signature:
					_require(false, label + " fracture would split a block face")
					break
		# A tightly curled tip can fold back on the inside of a bend even
		# when the first corner is right-handed. Test both triangles per face.
		var inverted := (b-a).cross(c-a).dot(a-opposite) <= 0.
		for f in range(i, i + 24, 4):
			var p := positions[f]
			var n := normals[f]
			var diagonal := positions[f + 2] - p
			if (positions[f + 1] - p).cross(diagonal).dot(n) <= 0. \
					or diagonal.cross(positions[f + 3] - p).dot(n) <= 0.:
				inverted = true
				break
		if inverted:
			bad += 1
			sample = (a + opposite) * 0.5
	_require(bad == 0, "%s has %d inverted or degenerate parts near %s" % [label, bad, sample])

func _check_facet() -> void:
	var piece := Towers.new()
	var start := Vector3(-4, 3, 1)
	var end := Vector3(9, 5, 11)
	piece.wedge(start, end, Vector2(4, 6), Vector2(.4, 1), Color.WHITE)
	_require(piece._pos.size() == 24, "A tapered block must retain all six faces")
	for face in 6:
		var i := face * 4
		var n := piece._nrm[i]
		var tangent := piece._tangents[i]
		var axis := Vector3(tangent.x, tangent.y, tangent.z)
		_require(n.is_normalized() and axis.is_normalized() and absf(axis.dot(n)) < .00001, "Bad bevel orientation")
		for j in 4:
			var edge := piece._pos[i+(j+1)%4] - piece._pos[i+j]
			_require(absf(n.dot(edge)) < .00001 and n.dot(piece._pos[i+j] - (start+end)*Towers.STEP*.5) > 0., "Inverted cut")
	var near := (piece._pos[12] + piece._pos[14]) * .5
	var far := (piece._pos[8] + piece._pos[10]) * .5
	_require(near.is_equal_approx(start * Towers.STEP) and far.is_equal_approx(end * Towers.STEP), "Wedge endpoints drifted")
	var plaque:=Towers.new()
	plaque.inlay([Vector3(-4,-3,1),Vector3(-5,0,5),Vector3(0,3,4)],0.,1.,Color.WHITE,Towers.Finish.PORCELAIN)
	for face in [16,20]:
		for k in 2:
			var i:int=face+3-k
			var j:int=face+24+k
			_require(plaque._pos[i].is_equal_approx(plaque._pos[j]) and plaque._face[i]==plaque._face[j], "Seam along an inlay")

func _live_count() -> int:
	var total := 0
	for child in cast.get_children():
		if child is MultiMeshInstance3D:
			total += child.multimesh.visible_instance_count
	return total

func _sync_checks() -> void:
	cast.sync(forms, creatures, 0.1)
	var total := cast._assets.size()
	_require(_live_count() == total and cast.get_child_count() == total, "Unexpected node or instance count")
	cast.set_flash(false)
	for enemy in creatures:
		cast.hit(enemy.id)
		_require(cast._enemies[enemy.id].data.b == 0.0, "Flash suppression failed")
	cast.set_flash(true)
	cast.set_quality(0)
	for batch in cast._layers.values():
		if batch.geometry.family > 0 and batch.geometry.family < 7:
			_require(batch.node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"Low quality creature shadows")
	cast.set_quality(3)
	for tower in forms:
		var port := cast.fire(tower.id, tower.pos + Vector2(0.83, -0.47))
		_require(port.is_finite() and port.y > 0.0, "Bad tower fire endpoint")
		_require(port.is_equal_approx(cast.muzzle(tower.id)), "Public port mismatch")
		if (tower.skin in [0,3] and tower.kind=="bloom" and tower.level==4) \
				or (tower.skin in [0,3,4,5] and tower.kind=="bolt" and tower.branch==1) \
				or (tower.skin in [0,2,3,4,5,10] and tower.kind=="sun" and tower.branch==2):
			var tips := [cast.muzzle(tower.id,0),cast.muzzle(tower.id,1),cast.muzzle(tower.id,2)]
			for k in 3:
				_require(tips[k].distance_to(tips[(k+1)%3])>.08, "Overlapping outlets for "+tower.kind)
	if creatures.is_empty():
		for i in 24:
			cast.sync(forms, [], 1./60.)
			for tower in forms:
				var p := cast.muzzle(tower.id)
				_require(p.is_finite() and p.y > 0., "Invalid moving socket for " + tower.kind)
		cast.clear()
		_require(_live_count()==0,"Tower preview left stale instances")
		return
	for enemy in creatures:
		cast.hit(enemy.id)
		_require(cast._enemies[enemy.id].data.b == 1.0, "Hit did not reach actor")
		enemy.seal = .9
		enemy.pulse = .73 if enemy.kind == "boss" else 0.0
	cast.sync(forms, creatures, 0.31)
	for enemy in creatures:
		var action := cast._enemies[enemy.id].action
		if enemy.kind == "boss":
			_require(action > .1, "Seal incorrectly cancelled boss windup")
		if enemy.kind == "ward":
			_require(action < .01, "Sealed ward charged a shield")
		enemy.seal = 0.
		enemy.pulse = 0.
	cast.sync(forms, creatures, 0.31)
	var t0 := cast._towers[1].data
	var e0 := cast._enemies[creatures[0].id].data
	cast.sync(forms, creatures, 0.0)
	_require(cast._towers[1].data == t0 and cast._enemies[creatures[0].id].data == e0, "Pose drift on pause")
	for enemy in creatures:
		enemy.calls = 1
		enemy.pulse = 1.0
	cast.sync(forms, creatures, 0.01)
	cast.sync(forms, creatures, 0.21)
	for enemy in creatures:
		if enemy.kind == "boss":
			var ports:=cast._assets[cast._enemies[enemy.id].key].ports
			_require(ports.size()>= (3 if enemy.skin>=6 else 2), "Missing boss hardpoint")
			for i in ports.size():
				var p := cast.boss_stack(enemy.id, i)
				_require(p.is_finite() and p != Vector3.ZERO, "Missing boss hardpoint")
				if enemy.skin == 3 and i < 2:
					_require(absf(p.y - 0.035) < 0.055, "Caramel claw missed ground " + str(p))
	cast.sync([forms[0]], [creatures[0]], 0.0)
	_require(_live_count() == 2, "Stale instances after wave change")
	_require(cast.fire(forms[1].id) == Vector3.ZERO, "Removed tower retained active port")
	cast.clear()
	_require(_live_count() == 0 and cast._towers.is_empty() and cast._enemies.is_empty(), "Clear left stale keys")
	var first := forms[0].duplicate()
	var foe := creatures[0].duplicate()
	cast.sync([first], [foe], 0.01)
	first.skin = 2
	first.level = 4
	first.branch = 2
	foe.skin = 1
	foe.child = true
	cast.sync([first], [foe], 0.01)
	_require(cast._towers[first.id].key == 2 * 64 + 4, "Skin or branch was ignored on upgrade")
	_require(cast._enemies[foe.id].key == 64 + Cast.FOE_OFFSET and cast._enemies[foe.id].scale < 1.0,
		"Child or skin was ignored")
	var live := cast._enemies[foe.id]
	var batch := live.batch
	foe.pos = Vector2(1.5, 1.)
	foe.slow = 1.
	cast.sync([first], [foe], .02, true)
	_require(cast._enemies[foe.id] == live and live.batch == batch and live.position.x == 1.5
		and (int(live.data.a) & 1) == 1, "Cached battle identity dropped animation state")
	cast.clear()

func _fracture_checks() -> void:
	var tower := forms[0].duplicate()
	tower.pos = Vector2.ZERO
	var foe := creatures[0].duplicate()
	foe.child = true
	foe.shield = 73.0
	foe.pos = Vector2(3.0, 0.0)
	var death := {"id": foe.id, "type": "death", "pos": foe.pos, "source": "bolt", "tower": tower.id}
	cast.sync([tower], [foe], 0.04)
	var batch_count := cast.get_child_count()
	_require(not cast.break_apart({"id": foe.id, "type": "leak"}), "Leak disassembled")
	_require(not cast.break_apart({"id": -1, "type": "death"}), "Unseen death disassembled")
	cast.set_breakup(false)
	_require(not cast.break_apart(death), "Disabled breakup disassembled")
	cast.set_breakup(true)
	cast.hit(foe.id)
	var actor: Cast.Motion = cast._enemies[foe.id]
	_require(cast.break_apart(death), "Visible actor refused to fracture")
	_require(not cast.break_apart(death), "Duplicate death produced a second actor")
	cast.sync([], [], 0.03)
	_require(cast._remnants.size() == 1 and _live_count() == 1, "Lost or duplicated live remnant")
	_require(cast._enemies.is_empty() and cast.get_child_count() == batch_count, "Death allocated a batch or leaked an ID")
	var shard: Cast.Motion = cast._remnants[0].actor
	_require(actor.pose() == shard.pose() and shard.data.r == actor.data.r and shard.data.g == actor.data.g
		and shard.data.a == actor.data.a, "Last articulated pose changed on death")
	var packet := int(-shard.data.b) - 1
	_require(packet >> 8 == 15 and ((packet >> 3) & 31) == 8 and (packet & 7) == 1, "Death direction, stagger or cause lost")
	var frozen := shard.data
	cast.sync([], [], 0.0)
	_require(frozen == shard.data, "Pause advanced a remnant")
	cast.sync([], [foe], Cast.BREAK_TIMES[0] - 0.001)
	_require(_live_count() == 2 and not cast._enemies[foe.id].retired, "Reused ID collided with remnant")
	_require(int(-shard.data.b) - 1 == packet and fposmod(-shard.data.b, 1.0) > .99, "Packet precision lost")
	cast.sync([], [foe], 0.002)
	_require(cast._remnants.is_empty() and _live_count() == 1, "Expired remnant is still visible")
	cast.clear()
	for quality in Cast.BREAK_LIMITS.size():
		cast.set_quality(quality)
		var crowd: Array[Dictionary] = []
		for i in Cast.BREAK_LIMITS[quality] + 1:
			var copy: Dictionary = creatures[0].duplicate()
			copy.id = 8000 + i
			crowd.append(copy)
		var boss := creatures[-1].duplicate()
		crowd.append(boss)
		cast.sync([], crowd, 0.04)
		for i in crowd.size():
			death.id = crowd[i].id
			var accept: bool = i != Cast.BREAK_LIMITS[quality]
			_require(cast.break_apart(death) == accept, "Quality budget or boss priority failed")
		cast.sync([], [], 0.0)
		_require(_live_count() == Cast.BREAK_LIMITS[quality] + 1, "Remnant budget was not enforced")
		cast.sync([], [], 0.31)
		_require(_live_count() == 1, "Only boss should remain")
		cast.sync([], [], Cast.BREAK_TIMES[6] - 0.311)
		_require(_live_count() == 1, "Boss expired early")
		cast.sync([], [], 0.003)
		_require(_live_count() == 0, "Boss did not expire")
	death.id = foe.id
	for i in 2:
		cast.sync([], [foe], 0.01)
		cast.break_apart(death)
		cast.sync([], [], 0.01)
		if i == 0:
			cast.set_breakup(false)
			cast.sync([], [], 0.0)
			cast.set_breakup(true)
		else:
			cast.clear()
		_require(cast._remnants.is_empty() and _live_count() == 0, "Cancelled fragments still visible")
	_require(cast.get_child_count() == batch_count, "Fracture leaked render nodes")
	print("fracture_cases=pass" if errors.is_empty() else "fracture_cases=inspect_errors")

func _stress(frames: int) -> void:
	var towers: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	for i in N_TOWERS:
		var row := forms[(i * 17) % forms.size()].duplicate()
		row.id = 1 + i
		row.pos = Vector2((i % 16 - 7.5) * 2.21, (floori(i / 16.0) - 4.5) * 2.01)
		row.target = 1000 + i
		towers.append(row)
	for i in N_FOES:
		var key := (i % foe_skins) * 7 + (6 if i < foe_skins else floori(i / float(foe_skins)) % 6)
		var row := creatures[key].duplicate()
		row.id = 1000 + i
		row.pos = Vector2((i % 32 - 15.5) * 1.11, floori(i / 32.0) - 7.5)
		row.velocity = 1.91 if i % 2 else 1.0
		enemies.append(row)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 25.0
	camera.position = Vector3(0, 30, 21)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -35, 0)
	key_light.light_energy = 1.26
	key_light.shadow_enabled = true
	key_light.directional_shadow_max_distance = 59.0
	root.add_child(key_light)
	cast.sync(towers, enemies, 0.0)
	var real := DisplayServer.get_name() != "headless"
	if real:
		for i in 8:
			await RenderingServer.frame_post_draw
	var samples: Array[float] = []
	var start := Time.get_ticks_usec()
	var total := 0.0
	for k in frames:
		for tower in towers:
			tower.aim = Vector2.from_angle(k * 0.042 + tower.id)
			tower.cooldown = fposmod(k / 60.0 + tower.id * 0.013, 0.41)
		for enemy in enemies:
			enemy.dist += enemy.velocity / 60.0
			enemy.pos.x = wrapf(enemy.pos.x + enemy.velocity / 60.0, -17.5, 17.5)
		var before := Time.get_ticks_usec()
		cast.sync(towers, enemies, 1.0 / 60.0)
		for i in range(k % 12, N_TOWERS, 12):
			cast.fire(towers[i].id)
		for i in range(k % 4, N_FOES, 4):
			cast.hit(enemies[i].id)
		var duration := (Time.get_ticks_usec() - before) / 1000.0
		samples.append(duration)
		total += duration
		if real: await RenderingServer.frame_post_draw
	var wall := (Time.get_ticks_usec() - start) / 1000.0
	samples.sort()
	_require(_live_count() == N_TOWERS + N_FOES, "Stress lost actors")
	_require(cast.get_child_count() == cast._assets.size(), "Instancing node leak")
	var triangle_count := 0
	var active_batches := 0
	for batch in cast._layers.values():
		if batch.instances.visible_instance_count > 0: active_batches += 1
		triangle_count += batch.instances.visible_instance_count * batch.geometry.mesh.surface_get_array_index_len(0)
	print("stress frames=%d instances=%d active_batches=%d cached=%d triangles=%d CPU_sync_plus_events_ms mean=%.3f p95=%.3f max=%.3f" % [
		frames, _live_count(), active_batches, cast.get_child_count(), int(triangle_count / 3.0),
		total / frames, samples[ceili(0.95 * frames) - 1], samples[-1]])
	if real:
		print("isolated_units_only one_sun_shadow resolution=", root.size, " rendered_fps=%.2f" % (1000.0 * frames / wall))
	key_light.free()
	camera.free()
