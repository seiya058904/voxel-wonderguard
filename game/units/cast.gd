extends Node3D
## Render bridge for the battle dictionaries. Each distinct silhouette is a single
## MultiMesh. Motion data is keyed by simulation ID, independent of the live slot.

const Guardians := preload("res://units/guardians.gd")
const Jade := preload("res://units/jade.gd")
const Aurora := preload("res://units/aurora.gd")
const Oddities := preload("res://units/oddities.gd")
const Grove := preload("res://units/grove.gd")
const Expedition := preload("res://units/expedition.gd")
const Toybox := preload("res://units/toybox.gd")
const Armada := preload("res://units/armada.gd")
const Apiary := preload("res://units/apiary.gd")
const Quarry := preload("res://units/quarry.gd")
const Airmail := preload("res://units/airmail.gd")
const Moonware := preload("res://units/moonware.gd")
const Orchestra := preload("res://units/orchestra.gd")
const Conjurers := preload("res://units/conjurers.gd")
const Observatory := preload("res://units/observatory.gd")
const Siege := preload("res://units/siege.gd")
const Celestial := preload("res://units/celestial.gd")
class Armor extends Siege:
	func make(kind: String, level: int, branch: int) -> void:
		make_armor(kind, level, branch)

const Threats := preload("res://units/threats.gd")
const Tideborn := preload("res://units/tideborn.gd")
const Yaoguai := preload("res://units/yaoguai.gd")
const Mischief := preload("res://units/mischief.gd")
const GroveFoes := preload("res://units/grove_foes.gd")
const AstralFoes := preload("res://units/astral_foes.gd")
const ToyFoes := preload("res://units/toy_foes.gd")
const AbyssFoes := preload("res://units/abyss_foes.gd")
const AbyssBoss := preload("res://units/abyss_boss.gd")
const TOWER_STYLES := [Guardians, Jade, Aurora, Oddities, Grove, Expedition, Toybox, Armada,
	Apiary, Quarry, Airmail, Moonware, Orchestra, Conjurers, Observatory, Armor]
const FOE_STYLES := [Threats, Yaoguai, Tideborn, Mischief, GroveFoes, AstralFoes, ToyFoes, AbyssFoes]
const BOSS_STYLES := [Threats, Yaoguai, Tideborn, Mischief, GroveFoes, AstralFoes, ToyFoes, AbyssBoss]
const Workshop := preload("res://units/workshop.gd")
const Surface := preload("res://units/figurine.gdshader")
const Sockets := preload("res://units/sockets.gd")
const TOWERS := ["bolt", "mortar", "frost", "arc", "sun", "bloom"]
const TOWER_INDEX := {"bolt": 0, "mortar": 1, "frost": 2, "arc": 3, "sun": 4, "bloom": 5}
const ENEMIES := ["mite", "dash", "shell", "wisp", "bloom", "ward", "boss"]
const ENEMY_INDEX := {"mite": 0, "dash": 1, "shell": 2, "wisp": 3, "bloom": 4, "ward": 5, "boss": 6}
const HEIGHTS := [0.40, 0.85, 0.52, 0.86, 0.65, 0.85, 1.5]
const STRIDES := [6.5, 5.5, 4.5, 3.0, 5.3, 4.4, 2.5]
const TURNS := [17.0, 13.5, 13.0, 14.5, 17.0, 12.5]
const RECOVERY := [0.15, 0.30, 0.21, 0.19, 0.14, 0.18]
const BREAK_TIMES := [0.215, 0.238, 0.278, 0.255, 0.275, 0.294, 0.706]
const BREAK_LIMITS := [8, 20, 42, 72]
const BREAK_DETAIL := [0.0, 0.34, 0.70, 1.0]
const FORMS := 5
const FOE_OFFSET := 30

class Figure:
	var mesh: ArrayMesh
	var ports: PackedVector3Array
	var sockets: PackedVector4Array
	var family: int

	func capture(builder: Workshop, material: Material) -> void:
		mesh = builder.bake(material)
		ports = builder.ports
		sockets = builder.sockets

class Motion:
	var key: int
	var slot := 0
	var last := 0
	var position := Vector3.ZERO
	var yaw := 0.0
	var bank := 0.0
	var scale := 1.0
	var time := 0.0
	var impulse := 0.0
	var impact_lock := 0.0
	var action := 0.0
	var calls := -1
	var slam := 0.0
	var port := -1
	var retired := false
	var is_full := false
	var id_offset := 0.0
	var batch: Batch
	var data := Color(0, 0, 0, 0)

	func _init(id: int, angle: float) -> void:
		time = fposmod(id * 4.299, 29.0)
		yaw = angle
		id_offset = (id % 11) * 1.237

	func pose() -> Transform3D:
		var basis := Basis(Vector3.UP, yaw)
		var at := position
		if bank != 0.0:
			basis *= Basis(Vector3.BACK, bank)
			at += (Vector3.UP - basis.y) * (0.83 * scale)
		if scale != 1.0:
			basis = basis.scaled(Vector3.ONE * scale)
		return Transform3D(basis, at)

class Remnant:
	var actor: Motion
	var age := -1.0
	var lifetime: float
	var packet: int

class Batch:
	var geometry: Figure
	var node := MultiMeshInstance3D.new()
	var instances := MultiMesh.new()
	var actors: Array[Motion] = []
	var _use_colors := false
	var _can_bank := false
	var _stride := 16
	var _buf := PackedFloat32Array()

	func _init(asset: Figure) -> void:
		geometry = asset
		_use_colors = RenderingServer.get_current_rendering_method() == "gl_compatibility"
		_can_bank = geometry.family == 2
		_stride = 20 if _use_colors else 16
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.use_custom_data = true
		instances.use_colors = _use_colors
		instances.mesh = geometry.mesh
		node.multimesh = instances
		node.extra_cull_margin = 2.2 if geometry.family == 7 else 1.1

	func update(actor: Motion) -> void:
		instances.set_instance_transform(actor.slot, actor.pose())
		if _use_colors: instances.set_instance_color(actor.slot, Color.WHITE)
		instances.set_instance_custom_data(actor.slot, actor.data)

	func _ensure_buf(cap: int) -> void:
		var want := cap * _stride
		if _buf.size() == want:
			return
		var prev := _buf.size() / _stride
		_buf.resize(want)
		var stride := _stride
		var has_col := _use_colors
		for i in range(prev, cap):
			var base := i * stride
			_buf[base + 1] = 0.0
			_buf[base + 4] = 0.0
			_buf[base + 6] = 0.0
			_buf[base + 9] = 0.0
			if has_col:
				_buf[base + 12] = 1.0
				_buf[base + 13] = 1.0
				_buf[base + 14] = 1.0
				_buf[base + 15] = 1.0

	func flush() -> void:
		var count := actors.size()
		if count == 0:
			if instances.visible_instance_count != 0:
				instances.visible_instance_count = 0
			return
		var cap := instances.instance_count
		if count > cap:
			cap = maxi(4, nearest_po2(count))
			instances.instance_count = cap
		_ensure_buf(cap)
		var buf := _buf
		var stride := _stride
		var cd_off := 16 if _use_colors else 12
		if not _can_bank:
			for i in count:
				var a := actors[i]
				a.slot = i
				var base := i * stride
				var sc := a.scale
				var c := cos(a.yaw) * sc
				var s := sin(a.yaw) * sc
				var p := a.position
				buf[base] = c
				buf[base + 2] = s
				buf[base + 3] = p.x
				buf[base + 5] = sc
				buf[base + 7] = p.y
				buf[base + 8] = -s
				buf[base + 10] = c
				buf[base + 11] = p.z
				var d := a.data
				var off := base + cd_off
				buf[off] = d.r
				buf[off + 1] = d.g
				buf[off + 2] = d.b
				buf[off + 3] = d.a
		else:
			for i in count:
				var a := actors[i]
				a.slot = i
				var base := i * stride
				if a.bank == 0.0:
					var sc := a.scale
					var c := cos(a.yaw) * sc
					var s := sin(a.yaw) * sc
					var p := a.position
					buf[base] = c
					buf[base + 1] = 0.0
					buf[base + 2] = s
					buf[base + 3] = p.x
					buf[base + 4] = 0.0
					buf[base + 5] = sc
					buf[base + 6] = 0.0
					buf[base + 7] = p.y
					buf[base + 8] = -s
					buf[base + 9] = 0.0
					buf[base + 10] = c
					buf[base + 11] = p.z
				else:
					var xform := a.pose()
					var bx := xform.basis.x
					var by := xform.basis.y
					var bz := xform.basis.z
					var o := xform.origin
					buf[base] = bx.x
					buf[base + 1] = by.x
					buf[base + 2] = bz.x
					buf[base + 3] = o.x
					buf[base + 4] = bx.y
					buf[base + 5] = by.y
					buf[base + 6] = bz.y
					buf[base + 7] = o.y
					buf[base + 8] = bx.z
					buf[base + 9] = by.z
					buf[base + 10] = bz.z
					buf[base + 11] = o.z
				var d := a.data
				var off := base + cd_off
				buf[off] = d.r
				buf[off + 1] = d.g
				buf[off + 2] = d.b
				buf[off + 3] = d.a
		instances.buffer = buf
		if instances.visible_instance_count != count:
			instances.visible_instance_count = count
		actors.clear()

var _assets: Dictionary[int, Figure] = {}
var _materials: Dictionary[int, ShaderMaterial] = {}
var _layers: Dictionary[int, Batch] = {}
var _towers: Dictionary[int, Motion] = {}
var _enemies: Dictionary[int, Motion] = {}
var _quality := 2
var _frame := 0
var _theme := 0
var _flash := true
var _breakup := true
var _remnants: Array[Remnant] = []
var _queue: Array[int] = []
var _preparing: Workshop
var _preparing_key := -1
var _task := -1
var _discard_prefetch := false
var _turn_rates := PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
var _foe_yaw_rate := 0.0
var _foe_bank_rate := 0.0
var _foe_act_rate := 0.0

func _skin(skin: int) -> int:
	return mini(_theme if skin < 0 else skin, FOE_STYLES.size() - 1)

func _guard_id(kind: String, level: int, branch: int, skin: int = -1) -> int:
	var category: int = TOWER_INDEX.get(kind, 0)
	var variant := 2 + clampi(branch, 1, 2) if level >= 4 else clampi(level - 1, 0, 2)
	var style := mini(_theme if skin < 0 else skin, TOWER_STYLES.size() - 1)
	if style * TOWERS.size() + category >= preload("res://sim/arsenal.gd").UNIT_COUNT:
		style = 0
	return style * 64 + category * FORMS + variant

func _material(family: int, skin: int) -> ShaderMaterial:
	var key := skin * 16 + family
	if not _materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = Surface
		mat.set_shader_parameter("family", family)
		mat.set_shader_parameter("lineage", skin)
		mat.set_shader_parameter("bevel", _quality >= 2)
		mat.set_shader_parameter("feedback", _flash)
		mat.set_shader_parameter("fracture_detail", BREAK_DETAIL[_quality])
		_materials[key] = mat
	return _materials[key]

func _asset(address: int) -> Figure:
	if address == _preparing_key:
		_join()
	var key := address & 63
	var skin := address >> 6
	if not _assets.has(address):
		var figure := Figure.new()
		if key < FOE_OFFSET:
			@warning_ignore("integer_division")
			var index := key / FORMS
			var variant := key % FORMS
			var builder = _guard_builder(skin, index)
			builder.make(TOWERS[index], mini(4, variant + 1), maxi(0, variant - 2))
			figure.capture(builder, _material(0, skin))
		else:
			var index := key - FOE_OFFSET
			figure.family = index + 1
			var builder = _enemy_builder(skin, index)
			builder.make(ENEMIES[index])
			figure.capture(builder, _material(figure.family, skin))
		_assets[address] = figure
	return _assets[address]

func _guard_builder(skin: int, index: int) -> Workshop:
	if skin == 14:
		if index <= 1: return Siege.new()
		if index <= 3: return Celestial.new()
	return TOWER_STYLES[skin].new()

func _enemy_builder(skin: int, index: int) -> Workshop:
	return BOSS_STYLES[skin].new() if index == 6 else FOE_STYLES[skin].new()

## Build incoming enemies between waves. Only an isolated builder and its own
## packed arrays run on the worker. Surfaces, materials and nodes stay on the main thread.
func prepare_guard(kind:String,level:int,branch:int,skin:int)->void:
	var address:=_guard_id(kind,level,branch,skin)
	if address!=_preparing_key and not _assets.has(address) and not _queue.has(address):
		_queue.append(address)
		set_process(true)

func prewarm(variants: Dictionary) -> void:
	for kind in variants:
		var index: int = ENEMY_INDEX.get(kind, -1)
		if index == -1:
			continue
		for skin: int in variants[kind]:
			var address := _skin(skin) * 64 + FOE_OFFSET + index
			if address != _preparing_key and not _assets.has(address) and not _queue.has(address):
				_queue.push_back(address)
	if not _queue.is_empty():
		set_process(true)

func _process(_dt: float) -> void:
	if _task != -1:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		_join(not _discard_prefetch)
	while not _queue.is_empty():
		var address: int = _queue.pop_front()
		if _assets.has(address):
			continue
		if OS.has_feature("web"):
			_asset(address)
			return
		var index := (address & 63) - FOE_OFFSET
		_preparing_key = address
		var job:Callable
		if index>=0:
			_preparing = _enemy_builder(address >> 6, index)
			job = Callable(_preparing, "make").bind(ENEMIES[index])
		else:
			var slot:=address & 63
			var variant:=slot%FORMS
			_preparing = _guard_builder(address >> 6, floori(float(slot)/FORMS))
			job=Callable(_preparing,"make").bind(TOWERS[floori(float(slot)/FORMS)],mini(4,variant+1),maxi(0,variant-2))
		_task = WorkerThreadPool.add_task(job, false, "VoxelWonderguard creature")
		return
	set_process(false)

func _join(keep := true) -> void:
	WorkerThreadPool.wait_for_task_completion(_task)
	if keep:
		var figure := Figure.new()
		figure.family = maxi(0,(_preparing_key & 63) - FOE_OFFSET + 1)
		figure.capture(_preparing, _material(figure.family, _preparing_key >> 6))
		_assets[_preparing_key] = figure
	_discard_prefetch = false
	_preparing = null
	_preparing_key = -1
	_task = -1

func _exit_tree() -> void:
	_queue.clear()
	if _task != -1:
		_join(false)

func _batch(key: int) -> Batch:
	if not _layers.has(key):
		var batch := Batch.new(_asset(key))
		batch.node.name = "Figure%d" % key
		add_child(batch.node)
		_layers[key] = batch
		_shadows(batch)
	return _layers[key]

func set_theme(map_id: int) -> void:
	var value := clampi(map_id, 0, maxi(FOE_STYLES.size(), TOWER_STYLES.size()) - 1)
	if value == _theme:
		return
	clear()
	for batch: Batch in _layers.values():
		batch.node.queue_free()
	_layers.clear()
	_theme = value

func _shadows(batch: Batch) -> void:
	var cast := _quality >= 2 or batch.geometry.family == 0 or batch.geometry.family == 7
	batch.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func set_quality(q: int) -> void:
	_quality = clampi(q, 0, 3)
	for mat: ShaderMaterial in _materials.values():
		mat.set_shader_parameter("bevel", _quality >= 2)
		mat.set_shader_parameter("fracture_detail", BREAK_DETAIL[_quality])
	for batch: Batch in _layers.values():
		_shadows(batch)

func set_flash(enabled: bool) -> void:
	_flash = enabled
	for mat: ShaderMaterial in _materials.values():
		mat.set_shader_parameter("feedback", enabled)

func set_breakup(enabled: bool) -> void:
	_breakup = enabled
	if not enabled:
		_remnants.clear()

## Call after the simulation retires the enemy, immediately before sync().
## Keep the pose from the last visible frame. No mesh or extra rendering layer
## is allocated. A leak, an unseen death or a repeated event is a no-op.
func break_apart(event: Dictionary) -> bool:
	if not _breakup or event.get("type", "") != "death":
		return false
	var id: int = event.get("id", 0)
	var source: Motion = _enemies.get(id)
	if source == null or source.retired:
		return false
	var family := (source.key & 63) - FOE_OFFSET
	if family != 6 and _remnants.size() >= BREAK_LIMITS[_quality]:
		return false
	source.retired = true
	var remnant := Remnant.new()
	var model := Motion.new(id, source.yaw)
	model.key = source.key
	model.scale = source.scale
	model.bank = source.bank
	model.position = source.position
	if event.has("pos"):
		var p: Vector2 = event.pos
		model.position = Vector3(p.x, 0.035, p.y)
	model.data = source.data
	remnant.actor = model
	remnant.lifetime = BREAK_TIMES[family]
	var origin: Motion = _towers.get(event.get("tower", -1))
	var azimuth := PI
	if origin != null:
		var delta := model.position - origin.position
		azimuth = atan2(delta.x, delta.z) - model.yaw
	var heading := posmod(roundi(azimuth * 32.0 / TAU), 32)
	var cause := 1 + TOWERS.find(event.get("source", ""))
	# Preserve the last stagger at 4-bit precision along with the exact pose.
	# Up to 4095 in a float leaves 12 fractional bits for shard timing.
	var stagger := roundi(clampf(source.data.b, 0.0, 1.0) * 15.0)
	remnant.packet = 1 + stagger * 256 + heading * 8 + cause
	_remnants.append(remnant)
	return true

func _scatter(dt: float) -> void:
	for i in range(_remnants.size() - 1, -1, -1):
		var shard := _remnants[i]
		if shard.age < 0.0:
			shard.age = 0.0
		else:
			shard.age += dt
		if shard.age >= shard.lifetime:
			_remnants.remove_at(i)
			continue
		shard.actor.data.b = -(shard.packet + minf(0.999, shard.age / shard.lifetime))
		_layers[shard.actor.key].actors.append(shard.actor)

func preview(kind: String, level := 1, branch := 0, skin: int = -1) -> Node3D:
	var node := MeshInstance3D.new()
	node.mesh = _asset(_guard_id(kind, level, branch, skin)).mesh
	return node

func enemy_preview(kind: String, skin: int = -1) -> Node3D:
	var node := MeshInstance3D.new()
	node.mesh = _asset(_skin(skin) * 64 + FOE_OFFSET + int(ENEMY_INDEX.get(kind, 0))).mesh
	return node

func enemy_height(kind: String) -> float:
	return HEIGHTS[int(ENEMY_INDEX.get(kind, 0))]

func clear() -> void:
	_towers.clear()
	_enemies.clear()
	_remnants.clear()
	for batch: Batch in _layers.values():
		batch.actors.clear()
		batch.flush()

## The guide may visit every upgrade in one session. Trim only an empty
## reference display. A running builder may finish asynchronously without
## uploading a mesh. A direct request for that mesh still claims it in _asset.
func trim_gallery(limit: int = 16) -> void:
	if not _remnants.is_empty() or not _towers.is_empty() or not _enemies.is_empty():
		return
	_queue.clear()
	_discard_prefetch = _task != -1
	if _assets.size() <= limit:
		return
	for key: int in _assets.keys():
		if _assets.size() <= limit:
			break
		if _layers.has(key):
			_layers[key].node.queue_free()
			_layers.erase(key)
		_assets.erase(key)

## A Battle issues one ID per spawn. Gallery and staging clients may swap
## a figure or resize a child under an existing ID, so recheck by default.
func sync(towers: Array, enemies: Array, dt: float, stable_foes := false) -> void:
	_frame += 1
	var elapsed := clampf(dt, 0.0, 0.5)
	if not towers.is_empty():
		for k in 6:
			_turn_rates[k] = 1.0 - exp(-TURNS[k] * elapsed)
		for tower: Dictionary in towers:
			_guard(tower, elapsed)
	if not enemies.is_empty():
		_foe_yaw_rate = 1.0 - exp(-20.0 * elapsed)
		_foe_bank_rate = 1.0 - exp(-9.0 * elapsed)
		_foe_act_rate = 1.0 - exp(-12.0 * elapsed)
		for enemy: Dictionary in enemies:
			_threat(enemy, elapsed, stable_foes)
	if not _remnants.is_empty():
		_scatter(elapsed)
	for batch: Batch in _layers.values():
		batch.flush()
	if _towers.size() > towers.size():
		for id: int in _towers.keys():
			if _towers[id].last != _frame:
				_towers.erase(id)
	if _enemies.size() > enemies.size():
		for id: int in _enemies.keys():
			if _enemies[id].last != _frame:
				_enemies.erase(id)

func _guard(t: Dictionary, dt: float) -> void:
	var key := _guard_id(t.kind, t.level, t.branch, t.get("skin", -1))
	@warning_ignore("integer_division")
	var index := (key & 63) / FORMS
	var id: int = t.id
	var aim: Vector2 = t.aim
	var angle := atan2(aim.x, aim.y)
	var actor: Motion = _towers.get(id)
	if actor == null:
		actor = Motion.new(id, angle)
		_towers[id] = actor
	actor.last = _frame
	if actor.key != key:
		actor.port = -1
	actor.key = key
	actor.time += dt
	var pos: Vector2 = t.pos
	actor.position = Vector3(pos.x, 0.0, pos.y)
	var target: int = t.get("target", 0)
	if target == 0:
		angle += sin(actor.time * 0.85) * 0.108
	actor.yaw = lerp_angle(actor.yaw, angle, _turn_rates[index])
	if actor.impulse > 0.0:
		actor.impulse = maxf(0.0, actor.impulse - dt / RECOVERY[index])
	var strength := actor.impulse * actor.impulse * (-1.0 if actor.port == 1 else 1.0)
	var charge := 0.0
	if target != 0:
		charge = 1.0 - smoothstep(0.0, 0.17, t.get("cooldown", 0.0))
	actor.data = Color(actor.time, strength, actor.yaw, charge + 2.0 * t.get("heat", 0))
	var batch: Batch = _layers.get(key)
	if batch == null: batch = _batch(key)
	batch.actors.append(actor)

func _threat(e: Dictionary, dt: float, stable: bool) -> void:
	var id: int = e.id
	var dir: Vector2 = e.dir
	var angle := atan2(dir.x, dir.y)
	var actor: Motion = _enemies.get(id)
	if actor == null or not stable:
		var species: int = ENEMY_INDEX.get(e.kind, 0)
		var address := _skin(e.get("skin", -1)) * 64 + FOE_OFFSET + species
		if actor == null or actor.key != address:
			actor = Motion.new(id, angle)
			actor.key = address
			actor.batch = _batch(address)
			actor.is_full = e.has("poison") and e.has("fragile") and e.has("seal") and e.has("calls") and e.has("pulse") and e.has("velocity") and e.has("speed")
			_enemies[id] = actor
		actor.scale = 0.71 if e.get("child", false) else 1.0
	var key := actor.key
	var index := (key & 63) - FOE_OFFSET
	var batch := actor.batch
	actor.last = _frame
	actor.time += dt
	var pos: Vector2 = e.pos
	actor.position = Vector3(pos.x, 0.035, pos.y)
	if index == 1:
		# Bank about the wing roots in the direction of an actual lane change.
		var lean := -clampf(angle_difference(actor.yaw, angle) * 1.85, -.39, .39)
		actor.bank = lerpf(actor.bank, lean, _foe_bank_rate)
		if absf(actor.bank) < .0001: actor.bank = 0.0
	actor.yaw = lerp_angle(actor.yaw, angle, _foe_yaw_rate)
	if actor.impulse > 0.0:
		actor.impulse = maxf(0.0, actor.impulse - dt * 11.5)
	if actor.impact_lock > 0.0:
		actor.impact_lock = maxf(0.0, actor.impact_lock - dt)
	var flags := 0
	if e.slow > 0.0: flags |= 1
	if e.burn > 0.0: flags |= 2
	if e.stun > 0.0: flags |= 4
	if e.shield > 0.0: flags |= 8
	var effort := 0.0
	if actor.is_full:
		if index == 6 and e.rage: flags |= 16
		if e.poison > 0.0: flags |= 32
		if e.fragile > 0.0: flags |= 64
		if index == 1:
			effort = smoothstep(1.1, 1.61, float(e.velocity) / maxf(0.01, float(e.speed)))
		elif index == 5:
			if e.seal <= 0.0:
				effort = 1.0 - smoothstep(0.0, 0.58, float(e.pulse))
		elif index == 6 and e.calls < 5:
			effort = 1.0 - smoothstep(0.0, 1.05, float(e.pulse))
	else:
		if index == 6 and e.get("rage", e.hp < e.max_hp * 0.5): flags |= 16
		if e.get("poison", 0.0) > 0.0: flags |= 32
		if e.get("fragile", 0.0) > 0.0: flags |= 64
		if index == 1:
			effort = smoothstep(1.1, 1.61, e.get("velocity", 0.0) / maxf(0.01, e.get("speed", 1.0)))
		elif index == 5 or (index == 6 and e.get("calls", 0) < 5):
			var pulse: float = e.get("pulse", 1.0)
			if index == 6 or e.get("seal", 0.0) <= 0.0:
				effort = 1.0 - smoothstep(0.0, 1.05 if index == 6 else 0.58, pulse)
	var stride: float = float(e.dist) * STRIDES[index] + actor.id_offset
	if effort != 0.0 or actor.action != 0.0:
		actor.action = lerpf(actor.action, effort, _foe_act_rate)
	var action := actor.action
	if index == 6:
		var skin := key >> 6
		if skin == 3:
			var calls: int = e.calls if actor.is_full else e.get("calls", 0)
			actor.slam = maxf(0.0, actor.slam - dt / 0.69)
			if actor.calls >= 0 and calls > actor.calls:
				actor.slam = 1.0
			actor.calls = calls
			if actor.slam > 0.0:
				flags |= 128
				action = actor.slam
		elif skin == 7:
			# Release both shuttles into the effect pool and retract the deck lifts.
			var calls: int = e.calls if actor.is_full else e.get("calls", 0)
			actor.slam = maxf(0.,actor.slam - dt)
			if actor.calls >= 0 and calls > actor.calls: actor.slam = .68
			actor.calls = calls
			if actor.slam > .0: flags |= 128
	actor.data = Color(actor.time, stride, actor.impulse * actor.impulse, flags + action * 0.49)
	batch.actors.append(actor)

func fire(id: int, to := Vector2.INF) -> Vector3:
	var actor: Motion = _towers.get(id)
	if actor == null:
		return Vector3.ZERO
	if to.is_finite():
		var delta := to - Vector2(actor.position.x, actor.position.z)
		if not delta.is_zero_approx():
			actor.yaw = atan2(delta.x, delta.y)
	var batch := _layers[actor.key]
	actor.impulse = 1.0
	var socket := int(batch.geometry.sockets[0].w) if not batch.geometry.sockets.is_empty() else -1
	# Rift blades fire together. Port 1 is the mirror of the primary shot.
	actor.port = 0 if socket == Sockets.J.RIFT else (actor.port + 1) % maxi(1, batch.geometry.ports.size())
	# Choose the nearest of the orbiting swords at its release angle.
	if socket == Sockets.J.SWORD:
		var front := -INF
		var ring := Basis(Vector3.UP, actor.time * .96 + .32)
		for k in batch.geometry.ports.size():
			var z := (ring * batch.geometry.ports[k]).z
			if z > front:
				front = z
				actor.port = k
	actor.data = Color(actor.time, -1.0 if actor.port == 1 else 1.0, actor.yaw, floorf(actor.data.a * 0.5) * 2.0)
	batch.update(actor)
	return muzzle(id, actor.port)

func muzzle(id: int, port := -1) -> Vector3:
	var actor: Motion = _towers.get(id)
	if actor == null:
		return Vector3.ZERO
	var figure := _layers[actor.key].geometry
	var tip := Vector3.UP
	if not figure.ports.is_empty():
		var k := posmod(port if port >= 0 else maxi(0, actor.port), figure.ports.size())
		tip = Sockets.tower(figure.ports[k], figure.sockets[k], actor.data)
	return _world(actor.pose() * tip)

func boss_stack(id: int, port := 0) -> Vector3:
	var actor: Motion = _enemies.get(id)
	if actor == null or (actor.key & 63) != FOE_OFFSET + 6:
		return Vector3.ZERO
	var figure := _layers[actor.key].geometry
	if figure.ports.is_empty():
		return Vector3.ZERO
	var k := posmod(port, figure.ports.size())
	var point := figure.ports[k]
	if (actor.key >> 6) >= 4:
		point = BOSS_STYLES[actor.key >> 6].anchor(k, point, actor.time, actor.data.g, actor.action)
	point = Sockets.boss(point, figure.sockets[k], actor.data, _flash)
	return _world(actor.pose() * point)

func _world(point: Vector3) -> Vector3:
	return global_transform * point if is_inside_tree() else transform * point

func hit(id: int) -> void:
	var actor: Motion = _enemies.get(id)
	if _flash and actor != null and actor.impact_lock <= 0.0:
		actor.impulse = 1.0
		actor.impact_lock = 0.25 if (actor.key & 63) == FOE_OFFSET + 6 else 0.17
		actor.data.b = 1.0
		_layers[actor.key].instances.set_instance_custom_data(actor.slot, actor.data)
