extends RefCounted
## Clocked combat in the x/z plane. No scene nodes, physics, RNG or wall clock.
## The caller owns terrain legality, pause and speed. Drain events once per frame.

const Arsenal := preload("res://sim/arsenal.gd")
const Waves := preload("res://sim/waves.gd")
const Snapshot := preload("res://sim/snapshot.gd")
const Commanders := preload("res://sim/commanders.gd")

const FINAL_WAVE := Waves.FINAL_WAVE
const MAP_COUNT := Waves.MAP_COUNT
const SKIN_COUNT := Waves.SKIN_COUNT
const TOWER_COUNT := Arsenal.TOWER_COUNT
const RECOMMENDED_LINEUP := "002131"
const ENEMY_NAMES := Waves.NAMES
const PRIORITIES := ["最前", "最强", "最近"]
const SKILL_COOLDOWN := 24.0
const SKILL_RADIUS := 3.75
const SKILL_DELAY := 0.46
const RALLY_WINDUP := 1.65
const RALLY_LIMIT := 5
const BOSS_WINDOW := Commanders.WINDOW
const BREAK_HITS := Commanders.BREAK_HITS
const BREAK_TIME := Commanders.BREAK_TIME
const MIN_SPACING := 1.65
const TICK := 1.0 / 60.0
const EPSILON := 0.0000001
const MAX_TOWERS := 160
const MAX_ENEMIES := 512
enum HitMode { DIRECT, PERIODIC, DISPEL }
const TRACK := 0.39
const LIVES := [25, 18, 12]
const COINS := [445, 390, 345]
const HEALTH_MOD := [0.83, 1.0, 1.24]
const LATE_HEALTH := [0.72, 1.18, 1.85]
const SPEED_MOD := [0.96, 1.0, 1.075]
const WINDUP := {"bolt": 0.10, "mortar": 0.24, "frost": 0.18, "arc": 0.16, "sun": 0.14, "bloom": 0.13}
const CREATURES := {
	# Health, speed, reward, gate damage.
	"mite": [1.0, 1.90, 4, 1],
	"dash": [0.78, 2.45, 5, 1],
	"shell": [2.05, 1.47, 7, 2],
	"wisp": [0.92, 2.14, 6, 2],
	"bloom": [1.65, 1.78, 6, 3],
	"ward": [2.25, 1.59, 8, 3],
	"boss": [1.0, 0.97, 95, 4],
}

var towers: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var events: Array[Dictionary] = []
var map_id := 0
var home_skin := 0
var difficulty := 0
var wave := 0
var phase := "ready"
var endless := false
var gold := 0
var lives := 0
var max_lives := 0
var kills := 0
var elapsed := 0.0
var skill_cd := 0.0
var wave_total := 0
var spawned := 0
var path_length := 0.0

# The running build owns its catalog. A save can describe its source catalog
# but never override this one. Historical versions are also replayed in QA.
var _roster := SKIN_COUNT
var _legacy_rally := false
# Preserve the battle's ability table for the duration of an interrupted
# wave. Zero is the original ruleset with no signature action.
var _boss_roster := 0
var _pending_orders: Array[Dictionary] = []
var _path := PackedVector2Array()
var _route_id := 0
var _lengths := PackedFloat64Array()
var _inv_seg_len := PackedFloat64Array()
var _same_tan := PackedByteArray()
var _tangents := PackedVector2Array()
var _segments := PackedVector2Array()
var _schedule := {}
var _clock := 0.0
var _fraction := 0.0
var _tower_counter := 0
var _enemy_counter := 0
var _tower_index := {}
var _enemy_index := {}
# Positions stay fixed from the end of movement until compaction. Keep
# live HP, targeting priority and tie breaks on the canonical enemy list.
var _positions := PackedVector2Array()
var _query_count := -1
var _impacts: Array[Dictionary] = []
var _recruits: Array[Dictionary] = []
var _dirty := false
var _base_hp := 0.0
var _repaired := false
const _TICK_EPS := TICK + EPSILON


func setup(path: PackedVector2Array, mode: int = 0, island: int = 0) -> void:
	# A fresh game always gets the entire active catalog, including when the
	# scene reuses an object that just loaded an earlier edition.
	_setup(path, mode, island, SKIN_COUNT)


func _setup(path: PackedVector2Array, mode: int, island: int, roster: int) -> void:
	_roster = roster
	_legacy_rally = false
	_boss_roster = roster if roster >= 8 else 0
	_pending_orders.clear()
	_route(path)
	difficulty = clampi(mode, 0, 2)
	map_id = clampi(island, 0, MAP_COUNT - 1)
	home_skin = Waves.default_skin(map_id, _roster)
	max_lives = LIVES[difficulty]
	lives = max_lives
	gold = COINS[difficulty]
	wave = 0
	phase = "ready"
	endless = false
	kills = 0
	elapsed = 0.0
	skill_cd = 0.0
	wave_total = 0
	spawned = 0
	_clock = 0.0
	_fraction = 0.0
	_tower_counter = 0
	_enemy_counter = 0
	_dirty = false
	_repaired = false
	_schedule = {}
	_base_hp = 0.0
	for collection in [towers, enemies, events, _impacts, _recruits, _tower_index, _enemy_index]:
		collection.clear()


func _route(path: PackedVector2Array) -> void:
	_route_id = hash(path)
	path_length = 0.0
	_path.clear()
	_lengths.clear()
	_inv_seg_len.clear()
	_same_tan.clear()
	_tangents.clear()
	_segments.clear()
	for point in path:
		if not point.is_finite():
			_path.clear()
			path_length = 0.0
			return
		if not _path.is_empty():
			var segment := point - _path[-1]
			var size := segment.length()
			if size < 0.0001:
				continue
			path_length += size
			var inv := 1.0 / size
			_inv_seg_len.append(inv)
			var dir := segment * inv
			if _segments.is_empty():
				_tangents.append(dir)
			else:
				var middle := _segments[-1] + dir
				_tangents.append(dir if middle.is_zero_approx() else middle.normalized())
			_segments.append(dir)
		_lengths.append(path_length)
		_path.append(point)
	if not _segments.is_empty():
		_tangents.append(_segments[-1])
		var n := _segments.size()
		_same_tan.resize(n)
		for i in n:
			_same_tan[i] = 1 if _tangents[i].is_equal_approx(_tangents[i + 1]) else 0


static func default_skin(island: int) -> int:
	return Waves.default_skin(island)


static func boss_tip(skin: int) -> String:
	return Commanders.TIPS[skin] if skin >= 0 and skin < Commanders.TIPS.size() else "召唤援军，半血后加速冲锋。"


static func boss_cue(signature: int) -> String:
	return Commanders.CUES[signature] if signature >= 0 and signature < Commanders.CUES.size() else "援军将至"


static func boss_action(signature: int) -> String:
	return Commanders.ACTIONS[signature] if signature >= 0 and signature < Commanders.ACTIONS.size() else "援军抵达"


func info(kind: String, level: int = 1, branch: int = 0, skin: int = -1) -> Dictionary:
	if skin < -1 or skin >= (TOWER_COUNT if _roster == SKIN_COUNT else _roster):
		return {}
	return Arsenal.info(kind, level, branch, home_skin if skin == -1 else skin)


func enemy_name(kind: String, skin: int = -1) -> String:
	return Waves.enemy_name(kind, home_skin if skin == -1 else skin)


func enemy_skin(kind: String, wave_number: int = 0, ordinal: int = 0) -> int:
	return Waves.skin(kind, wave if wave_number == 0 else wave_number, map_id, ordinal, _roster)


func preview(n: int = 0) -> Dictionary:
	var plan := Waves.plan(wave + 1 if n == 0 else n, map_id, _roster)
	plan.erase("times")
	plan.erase("kinds")
	plan.erase("ordinals")
	return plan


func take_events() -> Array[Dictionary]:
	var result := events
	events = []
	return result


func snapshot() -> Dictionary:
	return Snapshot.capture(self)


func restore(data: Dictionary, path: PackedVector2Array) -> bool:
	return Snapshot.restore(self, data, path)


func tower(id: int) -> Dictionary:
	return _tower_index.get(id, {})


func _playable() -> bool:
	return path_length > 0.0 and (phase == "ready" or phase == "active")


func can_place(pos: Vector2) -> bool:
	if not _playable() or not pos.is_finite() or towers.size() >= MAX_TOWERS:
		return false
	for t in towers:
		if pos.distance_squared_to(t.pos) < MIN_SPACING * MIN_SPACING - 0.000001:
			return false
	return true


func build(kind: String, pos: Vector2, skin: int = -1) -> int:
	var stats := info(kind, 1, 0, skin)
	if stats.is_empty() or gold < stats.price or not can_place(pos):
		return 0
	gold -= stats.price
	_tower_counter += 1
	var t := {
		"id": _tower_counter, "kind": kind, "level": 1, "branch": 0, "pos": pos,
		"aim": Vector2.DOWN, "target": 0, "priority": 0, "kills": 0, "damage": 0.0,
		"stats": stats, "spent": stats.price, "cooldown": 0.0, "heat": 0,
		"skin": home_skin if skin == -1 else skin, "idle": true, "focus": 0, "volley": 0,
	}
	towers.append(t)
	_tower_index[t.id] = t
	_tower_event("build", t)
	return t.id


func upgrade(id: int, branch: int = 0) -> bool:
	var t := tower(id)
	if t.is_empty() or not _playable():
		return false
	var stats := info(t.kind, t.level + 1, branch, t.skin)
	if stats.is_empty() or gold < stats.price:
		return false
	gold -= stats.price
	t.spent += stats.price
	t.level += 1
	t.branch = branch
	t.stats = stats
	t.cooldown = minf(t.cooldown, stats.interval)
	_tower_event("upgrade", t)
	return true


func refund(id: int) -> int:
	var t := tower(id)
	if t.is_empty():
		return 0
	return t.spent if wave == 0 else floori(t.spent * 0.85)


func sell(id: int) -> bool:
	var t := tower(id)
	if t.is_empty() or not _playable():
		return false
	gold += refund(id)
	_tower_event("sell", t)
	towers.erase(t)
	_tower_index.erase(id)
	return true


func _tower_event(action: String, t: Dictionary) -> void:
	events.append({
		"type": action, "id": t.id, "pos": t.pos, "kind": t.kind,
		"level": t.level, "branch": t.branch, "skin": t.skin,
	})


func set_priority(id: int, priority: int) -> bool:
	var t := tower(id)
	if t.is_empty() or not _playable() or priority < 0 or priority >= PRIORITIES.size():
		return false
	if t.priority != priority:
		t.priority = priority
		t.target = 0
		t.heat = 0
		t.focus = 0
	return true


func cast(pos: Vector2) -> bool:
	if phase != "active" or skill_cd > 0.0 or enemies.is_empty() or not pos.is_finite():
		return false
	skill_cd = SKILL_COOLDOWN
	events.append({"type": "cast", "pos": pos, "radius": SKILL_RADIUS, "duration": SKILL_DELAY, "skin": home_skin})
	_impacts.append({
		"kind": "skill", "pos": pos, "tower": 0, "branch": 0, "echo": false,
		"radius": SKILL_RADIUS, "damage": _base_hp * 5.25, "time": SKILL_DELAY, "skin": home_skin,
	})
	return true


func start_wave() -> bool:
	if phase != "ready" or path_length <= 0.0 or (wave >= FINAL_WAVE and not endless):
		return false
	wave += 1
	phase = "active"
	_legacy_rally = false
	_boss_roster = _roster if _roster >= 8 else 0
	_repaired = false
	_schedule = Waves.plan(wave, map_id, _roster)
	wave_total = _schedule.kinds.size()
	spawned = 0
	_base_hp = _health(wave)
	_clock = 0.0
	_fraction = 0.0
	events.append({"type": "wave", "wave": wave})
	return true


func continue_endless() -> bool:
	if phase != "victory" or endless:
		return false
	endless = true
	phase = "ready"
	return true


func _health(n: int) -> float:
	var w := mini(n, FINAL_WAVE)
	var depth := maxi(n - FINAL_WAVE, 0)
	var scale := pow(1.065, mini(depth, 140)) * (1.0 + 0.03 * maxi(0, depth - 140))
	# A gentle opening, followed by a distinct budget for upgraded weapons.
	var progress := clampf((w - 4) / 16.0, 0.0, 1.0)
	var hp: float = (17.0 + w * 4.0 + w * w * 0.50) * HEALTH_MOD[difficulty]
	return hp * (1.0 + LATE_HEALTH[difficulty] * progress * progress) * scale


func step(dt: float) -> void:
	if phase != "active" or dt <= 0.0 or not is_finite(dt):
		return
	# No runaway catch-up after resuming a suspended machine.
	_fraction += minf(dt, 5.0)
	while _fraction + 0.000000001 >= TICK and phase == "active":
		_fraction = maxf(0.0, _fraction - TICK)
		_tick()
	if phase != "active":
		_fraction = 0.0


func _tick() -> void:
	elapsed += TICK
	_clock += TICK
	skill_cd = _countdown(skill_cd)
	while spawned < wave_total and _schedule.times[spawned] <= _clock + EPSILON and enemies.size() < MAX_ENEMIES:
		_spawn(_schedule.kinds[spawned], 0.0, false, _schedule.ordinals[spawned])
		spawned += 1
	if enemies.size() > 1 and roundi(_clock / TICK) % 18 == 0:
		_overtake()
	for e in enemies:
		_walk(e)
		if lives <= 0:
			phase = "defeat"
			events.append({"type": "defeat", "wave": wave})
			_recruits.clear()
			_compact()
			return
	_query_count = 0 if enemies.size() >= 24 else -1
	# Traverse backwards so delayed secondary blasts never fire in their creation tick.
	for i in range(_impacts.size() - 1, -1, -1):
		_impacts[i].time -= TICK
		if _impacts[i].time <= 0.000001:
			_detonate(_impacts.pop_at(i))
	for t in towers:
		_aim(t)
	_query_count = -1
	_compact()
	if spawned == wave_total and enemies.is_empty() and _impacts.is_empty():
		_clear_wave()


func _clear_wave() -> void:
	var bonus := 80 + mini(wave, 40) * 6
	gold += bonus
	for t in towers:
		t.target = 0
		t.cooldown = 0.0
		t.heat = 0
		t.focus = 0
		t.idle = true
		t.volley = 0
	events.append({"type": "clear", "wave": wave, "gold": bonus})
	if wave == FINAL_WAVE and not endless:
		phase = "victory"
		events.append({"type": "victory", "wave": wave})
	else:
		phase = "ready"


func _spawn(kind: String, dist: float = 0.0, child: bool = false, ordinal: int = -1) -> void:
	_enemy_counter += 1
	# Split children and reinforcements reuse a previewed appearance. They
	# never consume a slot in the scheduled column or need an unseen model.
	if ordinal < 0:
		var choices := int(_schedule.counts.get(kind, 1))
		ordinal = (_enemy_counter - 1) % maxi(1, choices)
	var base: Array = CREATURES[kind]
	var hp_scale: float = base[0]
	if kind == "boss":
		hp_scale = 20.0 + mini(wave, FINAL_WAVE) * 1.2
	elif child:
		hp_scale *= 0.40
	var hp := ceilf(_base_hp * hp_scale)
	var shield := ceilf(hp * 0.85) if kind == "wisp" else 0.0
	var speed: float = base[1] * SPEED_MOD[difficulty]
	speed *= 1.0 + clampf((wave - 4) * 0.010, 0.0, 0.16) + clampf((wave - FINAL_WAVE) * 0.005, 0.0, 0.22)
	var loss: int = base[3]
	if kind == "boss":
		loss += difficulty + 2 * clampi(floori(wave / 5.0) - 1, 0, 3)
	var side := 0 if kind == "boss" else (1 if _enemy_counter % 2 else -1)
	var e := {
		"id": _enemy_counter, "kind": kind, "skin": enemy_skin(kind, wave, ordinal), "ordinal": ordinal,
		"pos": _path[0], "dir": _segments[0],
		"dist": clampf(dist, 0.0, path_length - 0.001), "segment": 0,
		"lane": side * TRACK, "side": side,
		"hp": hp, "max_hp": hp, "shield": shield, "max_shield": shield,
		"speed": speed, "velocity": speed, "age": 0.0, "rage": false, "calls": 0,
		"signature": Waves.skin(kind, wave, map_id, ordinal, _boss_roster) if kind == "boss" and _boss_roster > 0 else -1,
		"act_left": 0.0, "combo": 0,
		"pulse": 0.60 if kind == "ward" else 5.6,
		"slow": 0.0, "chill": 0.0, "stun": 0.0, "immunity": 0.0, "fragile": 0.0,
		"burn": 0.0, "burn_rate": 0.0, "burn_owner": 0, "burn_skin": home_skin,
		"poison": 0.0, "poison_rate": 0.0, "poison_owner": 0, "poison_skin": home_skin,
		"dot_tick": 0.20, "mark": 0.0, "seal": 0.0, "beacon": 0.0, "poison_stacks": 0,
		"push": 0.0, "push_lock": 0.0, "ink": 0,
		"value": 2 if child else int(base[2]) + int(difficulty == 0),
		"loss": loss, "child": child,
	}
	_locate(e)
	enemies.append(e)
	_enemy_index[e.id] = e
	events.append({"type": "spawn", "id": e.id, "pos": e.pos, "kind": kind, "skin": e.skin})


func _overtake() -> void:
	# Reserve the two tracks from front to back. Project one crossing ahead
	# so fast arrivals can pull out before they run into a slower column.
	# Ties resolve by spawn index. No speed changes or pairwise collision tests.
	var order: Array[Vector2i] = []
	for i in enemies.size():
		var e := enemies[i]
		if e.side != 0:
			var predicted: float = e.dist + e.velocity * 0.45
			order.append(Vector2i(-roundi((predicted + EPSILON) * 100.0), i))
	order.sort()
	var left := -10000
	var right := -10000
	for point in order:
		var e := enemies[point.y]
		var ahead := point.x - (left if e.side == -1 else right)
		var other := point.x - (right if e.side == -1 else left)
		if ahead < 75 and other > maxi(64, ahead + 42) and e.stun <= 0.0 and e.push <= 0.0:
			if absf(e.lane - e.side * TRACK) < EPSILON:
				e.side *= -1
		if e.side == -1:
			left = point.x
		else:
			right = point.x


func _locate(e: Dictionary) -> void:
	_place_on_lane(e, e.dist, e.side, e.lane)


func _place_on_lane(e: Dictionary, dist: float, side: int, lane: float) -> void:
	var seg: int = e.segment
	var seg_count := _segments.size()
	var prev_seg := seg
	while seg + 1 < seg_count and _lengths[seg + 1] <= dist:
		seg += 1
	if seg != prev_seg:
		e.segment = seg
	var along := dist - _lengths[seg]
	var heading: Vector2
	if _same_tan[seg]:
		heading = _tangents[seg]
	else:
		heading = _tangents[seg].lerp(_tangents[seg + 1], along * _inv_seg_len[seg]).normalized()
	var ortho := Vector2(-heading.y, heading.x)
	if side != 0 and absf(lane - side * TRACK) > EPSILON:
		var steering: float = side * (1.0 - absf(lane) / TRACK) * 0.55
		e.dir = (heading + ortho * steering).normalized()
	else:
		e.dir = heading
	e.pos = _path[seg] + _segments[seg] * along + ortho * lane


func _countdown(value: float) -> float:
	# A JSON round trip can move an exact expiry by a few units in the last place.
	return 0.0 if value <= _TICK_EPS else value - TICK


func _dash_active(e: Dictionary) -> bool:
	# Integer phase keeps all 50 burst ticks stable on reload, including under chill.
	return e.seal == 0.0 and (roundi(e.age / TICK) + int(e.id) % 4 * 12) % 216 < 50

func _walk(e: Dictionary) -> void:
	var age: float = e.age + TICK
	e.age = age
	var kind: String = e.kind
	if kind == "boss":
		var act: float = e.act_left
		if act > 0.0:
			if act <= _TICK_EPS:
				e.act_left = 0.0
				e.combo = 0
			else:
				e.act_left = act - TICK
	if e.burn > 0.0 or e.poison > 0.0:
		_tick_damage(e)
		if e.hp <= 0.0:
			return
	var v: float = e.immunity
	if v > 0.0:
		e.immunity = 0.0 if v <= _TICK_EPS else v - TICK
	v = e.fragile
	if v > 0.0:
		e.fragile = 0.0 if v <= _TICK_EPS else v - TICK
	v = e.mark
	if v > 0.0:
		e.mark = 0.0 if v <= _TICK_EPS else v - TICK
	v = e.seal
	if v > 0.0:
		e.seal = 0.0 if v <= _TICK_EPS else v - TICK
	v = e.beacon
	if v > 0.0:
		e.beacon = 0.0 if v <= _TICK_EPS else v - TICK
	v = e.push_lock
	if v > 0.0:
		e.push_lock = 0.0 if v <= _TICK_EPS else v - TICK
	var slow: float = e.slow
	if slow > 0.0:
		if slow <= _TICK_EPS:
			e.slow = 0.0
			e.chill = 0.0
			slow = 0.0
		else:
			e.slow = slow - TICK
	v = e.stun
	if v > 0.0:
		e.stun = 0.0 if v <= _TICK_EPS else v - TICK
		e.velocity = 0.0
		return
	v = e.push
	if v > 0.0:
		e.push = 0.0 if v <= _TICK_EPS else v - TICK
		e.velocity = 0.0
		var nd := maxf(0.0, float(e.dist) - 2.25 * TICK)
		e.dist = nd
		var s: int = e.segment
		while s > 0 and _lengths[s] > nd:
			s -= 1
		e.segment = s
		_locate(e)
		return
	var speed: float = e.speed
	if kind == "dash":
		if _dash_active(e):
			speed *= 1.72
	elif kind == "ward":
		var pulse: float = e.pulse - TICK
		e.pulse = pulse
		if pulse <= EPSILON and e.seal == 0.0:
			_ward(e)
	elif kind == "boss":
		var rage: bool = e.rage
		if not rage and e.hp <= e.max_hp * 0.5 + EPSILON:
			rage = true
			e.rage = true
			# Keep an imminent rally on time. A new charge is telegraphed
			# even at 3x. Older checkpoints finish this wave as recorded.
			e.pulse = 0.0 if _legacy_rally or e.calls >= RALLY_LIMIT else minf(e.pulse, RALLY_WINDUP)
		if rage:
			speed *= 1.36
		var pulse: float = e.pulse - TICK
		e.pulse = pulse
		if pulse <= EPSILON and e.calls < RALLY_LIMIT:
			_rally(e)
	var vel: float = speed if slow == 0.0 else speed * (1.0 - float(e.chill))
	e.velocity = vel
	var side: int = e.side
	var lane: float = e.lane
	var goal: float = side * TRACK
	if absf(lane - goal) > EPSILON:
		# Ease into the passing lane with a short turn.
		var curve := 1.0 - absf(lane) / TRACK
		lane = move_toward(lane, goal, TICK * (0.64 + 1.95 * curve))
		e.lane = lane
	var dist: float = float(e.dist) + vel * TICK
	e.dist = dist
	if dist + EPSILON >= path_length:
		lives = maxi(0, lives - int(e.loss))
		events.append({
			"type": "leak", "id": e.id, "kind": kind, "pos": _path[-1], "loss": e.loss, "skin": e.skin,
		})
		_retire(e)
	else:
		_place_on_lane(e, dist, side, lane)


func _ward(e: Dictionary) -> void:
	e.pulse = 3.60
	for ally in enemies:
		if ally.hp <= 0.0 or ally.kind == "boss" or ally.id == e.id:
			continue
		if e.pos.distance_squared_to(ally.pos) <= 3.0 * 3.0:
			ally.shield = maxf(ally.shield, ceilf(ally.max_hp * 0.26))
			ally.max_shield = maxf(ally.max_shield, ally.shield)
	events.append({"type": "pulse", "kind": e.kind, "pos": e.pos, "id": e.id, "radius": 3.0, "skin": e.skin})


func _rally(e: Dictionary) -> void:
	e.calls += 1
	e.pulse = 5.4 if e.rage else 7.6
	var guard := "shell" if wave >= 15 else "mite"
	# Give the escort a clear lead so it does not materialize inside the
	# boss. Ease back into the close formation as the exit approaches.
	var room := smoothstep(1.6, 5.5, path_length - float(e.dist))
	_recruits.append({"kind": guard, "dist": e.dist + lerpf(-0.55, 1.60, room), "child": false})
	_recruits.append({"kind": "dash", "dist": e.dist + lerpf(0.55, 2.00, room), "child": false})
	var pulse := {"type": "pulse", "kind": e.kind, "pos": e.pos, "id": e.id, "radius": 2.45, "skin": e.skin,
		"signature": e.signature, "dir": e.dir, "dist": e.dist, "targets": [], "skill_cut": 0.0}
	Commanders.begin(e, pulse, skill_cd)
	if pulse.skill_cut > 0.0:
		skill_cd -= pulse.skill_cut
		if skill_cd < EPSILON:
			skill_cd = 0.0
	if e.signature in [1, 2, 3, 4, 7]:
		_pending_orders.append(pulse)
	events.append(pulse)


func _retire(e: Dictionary) -> void:
	e.hp = 0.0
	_enemy_index.erase(e.id)
	_dirty = true


func _compact() -> void:
	if _dirty:
		var live := 0
		for i in enemies.size():
			if enemies[i].hp > 0.0:
				if live != i:
					enemies[live] = enemies[i]
				live += 1
		enemies.resize(live)
		for t in towers:
			if t.target and not _enemy_index.has(t.target):
				_unlock(t)
		_dirty = false
	for recruit in _recruits:
		if enemies.size() >= MAX_ENEMIES:
			break
		_spawn(recruit.kind, recruit.dist, recruit.child)
	_recruits.clear()
	if not _pending_orders.is_empty():
		for pulse in _pending_orders:
			Commanders.resolve(pulse, enemies)
		_pending_orders.clear()


func _tick_damage(e: Dictionary) -> void:
	e.dot_tick -= TICK
	if e.dot_tick > 0.000001:
		return
	# Tick both elemental effects at 5 Hz, independently credited to their owners.
	e.dot_tick = 0.20
	if e.burn > 0.0:
		_hit(e, e.burn_rate * minf(0.20, e.burn), "mortar", e.burn_owner, true, e.burn_skin, HitMode.PERIODIC)
		e.burn = 0.0 if e.burn <= 0.20 + EPSILON else e.burn - 0.20
	if e.poison > 0.0 and e.hp > 0.0:
		var power: float = e.poison_rate * (1.0 + 0.15 * maxi(0, e.poison_stacks - 1))
		_hit(e, power * minf(0.20, e.poison), "bloom", e.poison_owner, true, e.poison_skin, HitMode.PERIODIC)
		e.poison = 0.0 if e.poison <= 0.20 + EPSILON else e.poison - 0.20
		if e.poison == 0.0:
			e.poison_stacks = 0


func _hit(e: Dictionary, amount: float, source: String, id: int, bypass: bool = false,
		skin: int = -1, mode: HitMode = HitMode.DIRECT) -> void:
	if e.hp <= 0.0:
		return
	# A conductive bubble shares the existing poison timer. Lightning from
	# any family benefits, including chain returns and secondary splashes.
	if e.poison > 0.0:
		if source == "arc" and e.poison_skin == 6:
			amount *= 1.35
		elif source == "mortar" and e.poison_skin == 9:
			amount *= 1.30
		elif source == "frost" and e.poison_skin == 11:
			amount *= 1.40
	if not bypass and e.kind == "shell":
		amount *= 0.825 if e.poison > 0.0 and e.poison_skin == 0 else 0.65
	if e.fragile > 0.0:
		amount *= 1.30
	if e.beacon > 0.0:
		amount *= 1.10
	if e.signature == 0 and e.act_left > 0.0:
		amount *= 1.25
	var absorbed := minf(e.shield, amount)
	e.shield -= absorbed
	var wound := minf(e.hp, amount - absorbed)
	e.hp -= wound
	var t := tower(id)
	var origin := int(t.get("skin", home_skin)) if skin == -1 else skin
	if not t.is_empty():
		t.damage += absorbed + wound
	var hit := {
		"type": "hit", "id": e.id, "source": source, "pos": e.pos, "amount": absorbed + wound,
		"skin": e.skin, "source_skin": origin, "victim": e.kind,
	}
	if mode == HitMode.PERIODIC:
		hit.dot = true
	if mode == HitMode.DISPEL or (absorbed > 0.0 and e.shield <= 0.0):
		hit.shield_break = true
	if e.signature == 6:
		Commanders.count_hit(e, hit)
	events.append(hit)
	if e.hp > EPSILON:
		return
	kills += 1
	if not t.is_empty():
		t.kills += 1
	var reward: int = e.value + (2 if e.mark > 0.0 else 0)
	gold += reward
	var death := {
		"type": "death", "kind": e.kind, "id": e.id, "pos": e.pos, "dir": e.dir,
		"source": source, "tower": id, "gold": reward, "skin": e.skin, "source_skin": origin,
	}
	if not _repaired and lives < max_lives and not t.is_empty() and t.stats.trait_id == "nectar":
		lives += 1
		death.repair = 1
		_repaired = true
	if skill_cd > 0.0 and not t.is_empty() and t.stats.trait_id == "remedy":
		death.skill_cut = minf(skill_cd, 0.4)
		skill_cd -= death.skill_cut
		if skill_cd < EPSILON:
			skill_cd = 0.0
	events.append(death)
	if e.kind == "bloom":
		for distance in [-0.38, 0.38]:
			_recruits.append({"kind": "mite", "dist": e.dist + distance, "child": true})
	_retire(e)
	if e.poison > 0.0 and e.poison_skin == 1:
		var next := _choose(e.pos, 2.5 * 2.5, 2)
		if not next.is_empty() and _poison(next, e.poison_rate * 0.65, 1.2, e.poison_owner, 1):
			death.seed_to = next.pos


func _poison(e: Dictionary, rate: float, duration: float, owner: int, skin: int, alternating := false) -> bool:
	# The concertina alternates strength and duration even on one target.
	var retune: bool = alternating and owner == e.poison_owner and skin == e.poison_skin
	if not retune and e.poison > 0.0 and e.poison_rate > rate + EPSILON:
		return false
	var stacking: bool = skin == 2 and e.poison_skin == 2 and e.poison > 0.0
	e.poison_stacks = mini(3, e.poison_stacks + 1) if stacking else 1
	e.poison = duration
	e.poison_rate = rate
	e.poison_owner = owner
	e.poison_skin = skin
	return true


func _unlock(t: Dictionary) -> void:
	t.target = 0
	t.focus = 0
	if t.stats.trait_id != "retain":
		t.heat = 0


func _aim(t: Dictionary) -> void:
	t.cooldown -= TICK
	var stats: Dictionary = t.stats
	var reach: float = stats.range_sq
	if t.cooldown > EPSILON:
		if t.target != 0:
			var tracked = _enemy_index.get(t.target)
			if tracked != null and t.pos.distance_squared_to(tracked.pos) <= reach:
				_face(t, tracked)
				return
			_unlock(t)
		# During sustained fire, turn toward a replacement while reloading.
		if not t.idle and t.cooldown <= WINDUP[t.kind] + EPSILON:
			var next := _choose(t.pos, reach, t.priority)
			if next.is_empty():
				t.idle = true
			else:
				_face(t, next)
		return
	var primary := _choose(t.pos, reach, t.priority)
	if primary.is_empty():
		t.target = 0
		t.heat = 0
		t.focus = 0
		t.idle = true
		# Throttle idle searches and spread them over adjacent ticks.
		t.cooldown = (4 + t.id % 4) * TICK
		return
	if t.idle:
		# A cold start gets a distinct mechanical charge, never paid again per shot.
		t.idle = false
		t.cooldown = WINDUP[t.kind]
		_face(t, primary)
		return
	t.cooldown += stats.interval
	_fire(t, primary)


func _fire(t: Dictionary, primary: Dictionary) -> void:
	var stats: Dictionary = t.stats
	var trait_id: String = stats.trait_id
	var spinning: bool = trait_id == "flywheel" and t.focus == primary.id
	var changed: bool = t.focus != primary.id
	if t.kind == "sun":
		if not changed:
			# Sunflowers add three heat levels every two charge intervals.
			var gain := 2 if trait_id == "warmth" and t.volley % 2 == 0 else 1
			if trait_id == "smelt" and primary.burn > 0.0: gain += 1
			t.heat = mini(16, t.heat + gain)
		else:
			t.heat = floori(t.heat * 0.5) if trait_id == "retain" else 0
			t.volley = 0
	t.volley += 1
	t.focus = primary.id
	t.target = primary.id
	var duration := 0.0
	var radius: float = stats.radius
	var point: Vector2 = primary.pos
	var lotus: bool = trait_id == "lotus" and t.volley % 4 == 0
	var salvo := 0.0
	if t.kind == "mortar":
		var distance: float = t.pos.distance_to(point)
		duration = 0.26 + distance * 0.035
		point = _predict(primary, duration)
		if trait_id == "eruption":
			radius *= 1.0 + 0.20 * minf(1.0, distance / stats.range)
		var shell := {
			"kind": "mortar", "pos": point, "tower": t.id, "branch": t.branch, "echo": false,
			"radius": radius, "damage": stats.damage, "time": duration, "skin": t.skin,
		}
		_impacts.append(shell)
		if trait_id == "salvo" and t.volley % 3 == 0:
			salvo = 0.14
			# The small shell is kinetic. Only the main charge can ignite
			# enemies or produce a third (echo) blast.
			var secondary := shell.duplicate()
			secondary.time += salvo
			secondary.damage *= 0.55
			secondary.radius *= 0.70
			secondary.branch = 0
			_impacts.append(secondary)
	if lotus:
		point = t.pos
		radius = stats.range
	else:
		t.aim = t.pos.direction_to(point)
	var targets: Array[Dictionary] = [primary]
	var relay := _extend(t, targets)
	var points: Array[Vector2] = [point]
	var kinds: Array[String] = [primary.kind]
	for i in range(1, targets.size()):
		points.append(targets[i].pos)
		kinds.append(targets[i].kind)
	var splash := 0.0
	if trait_id == "deck" and t.volley % 4 == 0:
		splash = 1.35
	elif trait_id == "thorn" and primary.burn > 0.0:
		splash = 1.65
	elif trait_id == "crescent" and primary.slow > 0.0:
		splash = 1.45
	elif trait_id == "dyson" and t.volley % 6 == 0:
		splash = 1.92
	elif trait_id == "ripple":
		splash = 1.45
	elif trait_id == "flare" and t.volley % 5 == 0:
		splash = 1.75
	elif trait_id == "brew" and primary.poison > 0.0:
		splash = 1.50
	var special: bool = relay > 0 or splash > 0.0 or lotus or (trait_id == "heavy" and t.volley % 4 == 0)
	var shot := {
		"type": "shot", "kind": t.kind, "tower": t.id, "level": t.level, "branch": t.branch,
		"enemy": primary.id, "pos": t.pos, "to": point, "points": points,
		"victim": primary.kind, "victim_skin": primary.skin, "kinds": kinds,
		"duration": duration, "radius": radius, "skin": t.skin, "trait": trait_id,
		"relay": relay, "splash": splash, "proc": special, "heat": t.heat,
	}
	if trait_id == "honey" or trait_id == "staccato" or trait_id == "moonbow":
		var cycle := 3 if trait_id == "honey" else 4 if trait_id == "staccato" else 5
		shot.proc = t.volley % cycle == 0
	elif trait_id == "auger": shot.proc = primary.kind == "shell"
	elif trait_id == "postmark": shot.proc = primary.slow > 0.0
	elif trait_id == "gong": shot.proc = primary.kind == "boss" and primary.act_left > 0.0
	elif trait_id == "smelt": shot.proc = primary.burn > 0.0
	elif trait_id == "chorus" and t.volley % 8 == 0:
		shot.field = 1.65
		shot.proc = true
		for e in enemies:
			if e.hp > 0.0 and e.pos.distance_squared_to(point) <= 1.65 * 1.65:
				_stun(e, 0.23)
	elif trait_id == "sundial" and t.volley % 6 == 0:
		_serve(t, shot)
	elif trait_id == "sushi" and t.volley % 4 == 0:
		_serve(t, shot)
	if salvo > 0.0:
		shot.salvo = salvo
		shot.proc = true
	if trait_id == "petals":
		var follow := _petal_target(point, radius)
		if follow.is_finite():
			shot.petals = follow
			shot.proc = true
	if trait_id == "plume":
		shot.proc = primary.hp >= primary.max_hp
	elif trait_id == "concentrate":
		shot.proc = targets.size() < stats.targets
	elif trait_id == "eclipse":
		shot.proc = primary.hp < primary.max_hp * 0.30
	elif trait_id == "jazz":
		shot.proc = t.volley % 3 == 0
	elif spinning:
		t.cooldown = maxf(TICK, t.cooldown - stats.interval * 0.18)
		shot.proc = true
	elif trait_id == "bipolar":
		shot.proc = targets.size() >= 2
	elif trait_id == "horizon" and t.volley % 4 == 0:
		shot.field = 1.80
		shot.proc = true
		var field_sq := 1.80 * 1.80
		for e in enemies:
			if point.distance_squared_to(e.pos) <= field_sq and e.hp > 0.0:
				_chill(e, 0.25, 0.90)
	if t.kind == "arc":
		for e in targets:
			if e.poison > 0.0 and e.poison_skin == 6:
				shot.charged = true
				break
	events.append(shot)
	if t.kind == "frost":
		if _freeze(t, point, radius, shot.get("petals", Vector2.INF)):
			shot.proc = true
	elif t.kind != "mortar":
		var previous: int = t.kills
		_strike(t, targets, relay)
		if trait_id == "solar" and t.kills > previous:
			# One reload bonus per volley, even when its three shots all kill.
			t.cooldown = maxf(TICK, t.cooldown - 0.5 * stats.interval)
			shot.proc = true
		elif trait_id == "bamboo":
			_sweep(t, primary)
		elif trait_id == "carrier" and t.volley % 4 == 0:
			var active := {}
			for e in targets: active[e.id] = true
			var wing := _choose(primary.pos, 3.1 * 3.1, 2, active)
			if not wing.is_empty():
				shot.wing = wing.pos
				shot.wing_kind = wing.kind
				shot.proc = true
				_hit(wing, stats.damage, "bolt", t.id, t.branch == 2)
		elif trait_id == "rift":
			_rift(t, targets, shot)
		elif trait_id == "umbra" and t.volley >= 3:
			_umbra(t, targets, shot)
		if splash > 0.0:
			var ratio := 0.22 if trait_id == "ripple" else (0.60 if trait_id == "brew" else 0.80)
			if trait_id == "deck": ratio = 0.48
			elif trait_id == "thorn": ratio = 0.55
			elif trait_id == "crescent": ratio = 0.32
			elif trait_id == "dyson": ratio = 1.0
			var force: float = stats.damage * ratio
			var splash_sq := splash * splash
			var pid: int = primary.id
			for e in enemies:
				if point.distance_squared_to(e.pos) <= splash_sq and e.id != pid and e.hp > 0.0:
					_hit(e, force, t.kind, t.id)


func _serve(t: Dictionary, shot: Dictionary) -> void:
	# Share the fourth serving with the busiest nearby ally, never a self-loop.
	var ally := {}
	var remaining := 0.05
	for other in towers:
		if other.id == t.id or other.idle or other.cooldown <= remaining:
			continue
		if t.pos.distance_squared_to(other.pos) < 4.5 * 4.5:
			remaining = other.cooldown
			ally = other
	if not ally.is_empty():
		ally.cooldown = maxf(TICK, remaining - 0.14)
		shot.support_to = ally.pos
		shot.proc = true


func _sweep(t: Dictionary, primary: Dictionary) -> void:
	var axis: Vector2 = t.pos.direction_to(primary.pos)
	var distance: float = t.pos.distance_to(primary.pos)
	for e in enemies:
		if e.id == primary.id or e.hp <= 0.0:
			continue
		var offset: Vector2 = e.pos - t.pos
		var depth := offset.dot(axis)
		if depth > 0.0 and depth < distance and absf(offset.cross(axis)) < 0.68:
			_hit(e, t.stats.damage * 0.36, t.kind, t.id)


# Each echo gets its own socket and hit event. Direct multishot recipients
# cannot also be an echo, even if the main volley already killed one of them.
func _rift(t: Dictionary, targets: Array[Dictionary], shot: Dictionary) -> void:
	var other := {}
	var best := -INF
	for e in enemies:
		if e.hp <= .0 or e.dist <= best + EPSILON:
			continue
		var delta: Vector2 = e.pos - t.pos
		if delta.length_squared() > t.stats.range_sq or delta.dot(t.aim) >= -EPSILON or e in targets:
			continue
		best = e.dist
		other = e
	if not other.is_empty():
		shot.echo = other.pos
		shot.echo_kind = other.kind
		shot.proc = true
		_hit(other, t.stats.damage * .45, "bolt", t.id, t.branch == 2)


func _umbra(t: Dictionary, targets: Array[Dictionary], shot: Dictionary) -> void:
	var distance: float = t.pos.distance_to(shot.to)
	var burns: Array[Vector2] = []
	for e in enemies:
		if e.hp <= .0:
			continue
		var offset: Vector2 = e.pos - t.pos
		var depth := offset.dot(t.aim)
		if depth <= .0 or depth >= distance or absf(offset.cross(t.aim)) > .62 or e in targets:
			continue
		burns.append(e.pos)
		_hit(e, t.stats.damage * .35, "sun", t.id)
		if burns.size() == 2:
			break
	if not burns.is_empty():
		shot.umbra = burns
		shot.proc = true


func _extend(t: Dictionary, targets: Array[Dictionary]) -> int:
	var stats: Dictionary = t.stats
	var trait_id: String = stats.trait_id
	if stats.targets == 1 and trait_id not in ["ricochet", "pierce", "lance"]:
		return 0
	var primary := targets[0]
	var used := {}
	used[primary.id] = true
	for _i in range(1, stats.targets):
		var enemy: Dictionary
		if t.kind == "arc":
			var hop: float = stats.radius * (1.35 if trait_id == "singularity" else 1.0)
			if trait_id == "bridge" and _i % 2 == 1:
				hop *= 1.75
			enemy = _choose(targets[-1].pos, hop * hop, 2, used)
		else:
			enemy = _choose(t.pos, stats.range * stats.range, t.priority, used)
		if enemy.is_empty():
			break
		used[enemy.id] = true
		targets.append(enemy)
	var regular := targets.size()
	match trait_id:
		"return":
			if regular > 1:
				targets.append(primary)
		"ricochet":
			var extra := _choose(primary.pos, 2.65 * 2.65, 2, used)
			if not extra.is_empty():
				targets.append(extra)
		"pierce", "lance":
			if trait_id == "lance" and t.volley % 3 != 0: return 0
			# Continue the primary ray through a narrow corridor behind the victim.
			var axis: Vector2 = t.pos.direction_to(primary.pos)
			for _i in 2:
				var nearest := 3.65
				var extra := {}
				for e in enemies:
					if e.hp <= 0.0 or used.has(e.id):
						continue
					var offset: Vector2 = e.pos - primary.pos
					var depth := offset.dot(axis)
					if depth > 0.0 and depth < nearest and absf(offset.cross(axis)) <= 0.72:
						nearest = depth
						extra = e
				if extra.is_empty():
					break
				used[extra.id] = true
				targets.append(extra)
	return regular if targets.size() > regular else 0


func _face(t: Dictionary, enemy: Dictionary) -> void:
	t.target = enemy.id
	var point: Vector2 = enemy.pos
	if t.kind == "mortar" and t.cooldown <= WINDUP.mortar + EPSILON:
		point = _predict(enemy, t.cooldown + 0.26 + t.pos.distance_to(point) * 0.035)
	t.aim = t.pos.direction_to(point)


func _choose(center: Vector2, radius_sq: float, priority: int, used: Dictionary = {}) -> Dictionary:
	var chosen := {}
	var best := -INF
	var has_used := not used.is_empty()
	if _query_count >= 0:
		_query_count += 1
		if _query_count == 2:
			if _positions.size() < enemies.size():
				_positions.resize(nearest_po2(enemies.size()))
			for i in enemies.size():
				_positions[i] = enemies[i].pos
	var cached := _query_count >= 2
	for i in enemies.size():
		var distance := center.distance_squared_to(_positions[i] if cached else enemies[i].pos)
		if distance > radius_sq:
			continue
		var e := enemies[i]
		if e.hp <= 0.0 or (has_used and used.has(e.id)):
			continue
		var score: float
		if priority == 0:
			score = e.dist
		elif priority == 1:
			score = e.max_hp + e.max_shield
		else:
			score = -distance
		# Two lanes often reach the same metre after a stun. Keep spawn order
		# for ties instead of letting a JSON rounding bit change the chosen lane.
		if score > best + EPSILON:
			chosen = e
			best = score
	return chosen


func _predict(e: Dictionary, duration: float) -> Vector2:
	var dist := minf(path_length, e.dist + e.velocity * duration)
	var i: int = e.segment
	while i + 1 < _segments.size() and _lengths[i + 1] <= dist:
		i += 1
	return _path[i] + _segments[i] * (dist - _lengths[i]) + _segments[i].orthogonal() * e.lane


func _strike(t: Dictionary, targets: Array[Dictionary], relay: int = 0) -> void:
	var branch: int = t.branch
	var damage: float = t.stats.damage
	var trait_id: String = t.stats.trait_id
	for i in targets.size():
		var e := targets[i]
		match t.kind:
			"bolt":
				var heavy: bool = trait_id == "heavy" and t.volley % 4 == 0
				var force := damage * (1.45 if heavy else 1.0)
				if trait_id == "honey" and t.volley % 3 == 0:
					_chill(e, 0.25, 1.0)
				elif trait_id == "auger" and e.kind == "shell":
					force *= 1.15
				elif trait_id == "moonbow" and t.volley % 5 == 0:
					e.fragile = maxf(e.fragile, 0.55)
				elif trait_id == "staccato" and t.volley % 4 == 0:
					_stun(e, 0.17)
				elif trait_id == "plume" and e.hp >= e.max_hp:
					force *= 1.45
				elif trait_id == "longbow":
					force *= 1.0 + 0.25 * minf(1.0, t.pos.distance_to(e.pos) / t.stats.range)
				if branch == 2 and e.kind == "boss":
					force *= 1.50
				if relay > 0 and i >= relay:
					force *= 0.35 if trait_id == "ricochet" else (0.70 if trait_id == "lance" else 0.30)
				_hit(e, force, "bolt", t.id, branch == 2 or heavy or trait_id == "auger")
			"arc":
				var force := damage
				if trait_id == "firefly" and i == targets.size() - 1:
					e.beacon = maxf(e.beacon, 1.6)
				elif trait_id in ["magnet", "singularity"] and i == targets.size() - 1 and e.kind != "boss" and e.push_lock <= 0.0:
					e.push = .09 if trait_id == "singularity" else .19
					e.push_lock = 1.75
				elif trait_id == "tailwind" and e.dist >= path_length * 0.5:
					force *= 1.40
				elif trait_id == "gong" and i == 0 and e.kind == "boss" and e.act_left > 0.0:
					force *= 2.0
				elif trait_id == "riff" and i > 0:
					force += t.stats.damage * 0.08 * i
				elif trait_id == "rings" and (i + 1) % 3 == 0:
					e.seal = maxf(e.seal, 1.25)
				elif trait_id == "surge" and e.shield > 0.0:
					force *= 1.35
				elif trait_id == "tide":
					_chill(e, 0.18, 0.80)
				elif trait_id == "concentrate" and i == 0:
					force *= 1.0 + minf(0.60, 0.15 * (t.stats.targets - targets.size()))
				elif trait_id == "bipolar" and i % 2 == 1:
					force *= 1.45
				if relay > 0 and i >= relay:
					force = t.stats.damage * 0.42
				var dispel: bool = branch == 2 and e.shield > 0.0
				if branch == 2:
					_stun(e, 0.22)
					# Dispel the entire shield before applying the lightning damage.
					t.damage += e.shield
					e.shield = 0.0
				_hit(e, force, "arc", t.id, false, -1, HitMode.DISPEL if dispel else HitMode.DIRECT)
				if trait_id != "jazz" or t.volley % 3 != 0:
					damage *= 0.94 if branch == 1 else 0.86
			"sun":
				if trait_id == "beacon":
					e.beacon = maxf(e.beacon, 0.70)
				elif trait_id == "searchlight" and i == 0 and t.volley >= 3:
					e.seal = maxf(e.seal, 0.5)
				elif trait_id == "spectrum" and t.volley % 5 == 0:
					t.damage += e.shield * 0.25
					e.shield *= 0.75
				var charge := minf(2.0 if branch == 1 else 1.0, t.heat * 0.15) if i == 0 else 0.0
				var finisher := 1.4 if trait_id == "eclipse" and e.hp < e.max_hp * 0.30 else 1.0
				_hit(e, damage * (1.0 + charge) * finisher, "sun", t.id)
			"bloom":
				var rate := damage * 2.05
				var life := 2.4
				if trait_id == "voidgate" and e.poison > 0.0 and e.kind != "boss" and e.push_lock <= 0.0:
					e.push = .23
					e.push_lock = 1.75
				elif trait_id == "bellows":
					if t.volley % 2 == 1: life = 3.6
					else: rate *= 1.22
				elif trait_id == "postmark" and e.slow > 0.0:
					e.mark = maxf(e.mark, 1.65)
				_poison(e, rate, life, t.id, t.skin, trait_id == "bellows")
				if branch == 1:
					_stun(e, 0.46)
				elif branch == 2:
					e.mark = maxf(e.mark, 2.4)
				var snap: bool = trait_id == "snap" and e.hp < e.max_hp * 0.4
				_hit(e, damage * (2.0 if snap else 1.0), "bloom", t.id)


func _petal_target(center: Vector2, radius: float) -> Vector2:
	var nearest := (radius + 2.0) * (radius + 2.0)
	var min_sq := radius * radius
	var result := Vector2.INF
	for e in enemies:
		var distance := center.distance_squared_to(e.pos)
		if distance > min_sq and distance < nearest and e.hp > 0.0:
			nearest = distance
			result = e.pos
	return result


func _chill(e: Dictionary, strength: float, duration: float) -> void:
	var effect := strength * (0.5 if e.kind == "boss" else 1.0)
	if effect + EPSILON >= e.chill:
		e.slow = maxf(e.slow, duration) if is_equal_approx(effect, e.chill) else duration
		e.chill = effect


func _freeze(t: Dictionary, center: Vector2, radius: float, petals: Vector2 = Vector2.INF) -> bool:
	var thermal_shock := false
	var radius_sq := radius * radius
	var petals_sq := radius_sq * 0.36
	var strength := 0.52 if t.branch == 1 else 0.34 + 0.05 * mini(2, t.level - 1)
	var extra := petals.is_finite()
	var trait_id: String = t.stats.trait_id
	var blade: bool = trait_id == "blade"
	var damage: float = t.stats.damage
	var branch: int = t.branch
	var tid: int = t.id
	var tpos: Vector2 = t.pos
	var axis: Vector2 = tpos.direction_to(center) if blade else Vector2.ZERO
	var length: float = tpos.distance_to(center) if blade else 0.0
	for e in enemies:
		var epos: Vector2 = e.pos
		# A target in both clouds takes exactly one hit.
		if center.distance_squared_to(epos) > radius_sq and (not extra or petals.distance_squared_to(epos) > petals_sq):
			# Along the sword's path apply chill only. A foe in the impact
			# area still takes the same single frost hit as other families.
			if blade and e.hp > 0.0:
				var delta: Vector2 = epos - tpos
				var depth := axis.dot(delta)
				if depth > 0.0 and depth < length and absf(axis.cross(delta)) < 0.8:
					_chill(e, strength, 1.35)
			continue
		if e.hp <= 0.0:
			continue
		var flash: bool = trait_id == "flash" and e.slow == 0.0
		var extra_damage := 0.0
		var bypass := false
		var duration := 1.35
		if trait_id == "dew" and e.poison > 0.0:
			e.poison = maxf(e.poison, minf(4.0, e.poison + 0.4))
		elif trait_id == "quarry" and e.kind == "shell":
			bypass = true
			e.fragile = maxf(e.fragile, 0.45)
		elif trait_id == "draft" and e.kind == "dash" and e.velocity > 0.0 and e.push_lock <= 0.0 and _dash_active(e):
			e.push = 0.22
			e.push_lock = 1.75
			e.seal = maxf(e.seal, 0.85)
		elif trait_id == "jade_lotus" and t.volley % 3 == 0:
			duration = 2.70
		elif trait_id == "harp" and e.slow > 0.0:
			extra_damage = damage * 0.34
		elif trait_id == "globe" and e.stun > 0.0:
			extra_damage = damage * 0.85
		if trait_id == "seal":
			e.seal = 1.35
		elif trait_id == "stardust" and e.shield > 0.0:
			var removed: float = e.shield * 0.40
			t.damage += removed
			e.shield -= removed
		_chill(e, strength, duration)
		if extra_damage > 0.0:
			_hit(e, extra_damage, "frost", tid, true)
		var frozen: bool = trait_id == "rimebone" and center.distance_squared_to(epos) <= radius_sq * .25
		if flash or branch == 1 or frozen:
			_stun(e, (0.16 if flash else 0.0) + (0.32 if branch == 1 else 0.0) + (.30 if frozen else .0))
		if branch == 2:
			e.fragile = maxf(e.fragile, 1.35)
		if trait_id == "fold":
			e.ink = (e.ink + 1) % 3
			if e.ink == 0:
				_hit(e, damage * 1.85, "frost", tid, true)
				continue
		if trait_id == "thermal" and e.burn > 0.0:
			thermal_shock = true
			_hit(e, damage * 2.0, "frost", tid)
		else:
			_hit(e, damage, "frost", tid, bypass)
	return thermal_shock


func _stun(e: Dictionary, duration: float) -> void:
	if e.immunity <= 0.0:
		if e.poison > 0.0 and e.poison_skin == 7:
			duration *= 1.40
		# A smaller tower stun must never cancel rooting or a won combo.
		var applied := duration * (0.35 if e.kind == "boss" else 1.0)
		if applied <= e.stun:
			return
		e.stun = applied
		# Multiple control towers can extend a fight, never freeze it forever.
		e.immunity = e.stun + (1.8 if e.kind == "boss" else 0.58)


func _detonate(impact: Dictionary) -> void:
	var fragments: Array[Vector2] = []
	var blast := {
		"type": "impact", "kind": impact.kind, "pos": impact.pos, "tower": impact.tower,
		"radius": impact.radius, "branch": impact.branch, "echo": impact.echo, "skin": impact.skin,
		"fragments": fragments,
	}
	events.append(blast)
	var ipos: Vector2 = impact.pos
	var irad: float = impact.radius
	var area: float = irad * irad
	var splinter: bool = impact.kind == "mortar" and impact.skin == 1 and not impact.echo
	var outer_sq := (irad + 1.75) * (irad + 1.75)
	var dense := false
	var alone := false
	if impact.kind == "mortar" and impact.skin in [7, 15]:
		# Check the live crowd before the first hit can remove a target.
		var inside := 0
		for e in enemies:
			if ipos.distance_squared_to(e.pos) <= area and e.hp > 0.0:
				inside += 1
				if inside == 2 and impact.skin == 15: break
				if inside == 3:
					dense = true
					blast.dense = true
					break
		alone = impact.skin == 15 and inside == 1
		if alone: blast.isolated = true
	var fringe: Array[Dictionary] = []
	for e in enemies:
		var distance: float = ipos.distance_squared_to(e.pos)
		if distance > area:
			if splinter and fringe.size() < 2 and distance < outer_sq and e.hp > 0.0:
				fringe.append(e)
			continue
		if e.hp <= 0.0:
			continue
		if impact.kind == "skill":
			_stun(e, 1.05)
			_hit(e, impact.damage, "skill", 0, true)
			continue
		if impact.skin == 3 and not impact.echo and e.kind != "boss" and e.push_lock <= 0.0:
			e.push = 0.16
			e.push_lock = 1.75
		if impact.branch == 1:
			e.burn = 3.0 if impact.skin == 4 else 2.0
			e.burn_rate = impact.damage * 0.42
			e.burn_owner = impact.tower
			e.burn_skin = impact.skin
		elif impact.skin == 4 and not impact.echo and (e.burn == 0.0 or e.burn_rate <= impact.damage * 0.23 + EPSILON):
			e.burn = 1.0
			e.burn_rate = impact.damage * 0.23
			e.burn_owner = impact.tower
			e.burn_skin = impact.skin
		elif impact.echo and impact.branch == 2:
			_stun(e, 0.42)
		var power: float = impact.damage * (1.0 - 0.26 * distance / area)
		var pierce := false
		if impact.skin == 8:
			_chill(e, 0.20, 1.0)
		elif impact.skin == 9 and distance <= area * 0.35:
			_stun(e, 0.24)
		elif impact.skin == 10 and distance >= area * 0.5:
			power *= 1.35
		elif impact.skin == 11:
			var removed: float = e.shield * 0.30
			e.shield -= removed
			var owner := tower(impact.tower)
			if not owner.is_empty(): owner.damage += removed
		elif impact.skin == 12 and e.kind in ["shell", "boss"]:
			pierce = true
			power *= 1.20
		elif alone:
			power *= 2.0
		elif impact.skin == 13 and e.kind == "bloom":
			power *= 2.0
		elif impact.skin == 6 and e.slow > 0.0:
			power *= 1.35
			blast.drum = true
		elif dense:
			power *= 1.25
		var core: bool = impact.skin == 0 and distance <= area * 0.20
		_hit(e, power * (1.15 if core else 1.0), "mortar", impact.tower, core or pierce, impact.skin)
	for e in fringe:
		fragments.append(e.pos)
		_hit(e, impact.damage * 0.32, "mortar", impact.tower, false, impact.skin)
	# One delayed central warhead. Its damage and radius are independent
	# of the branch-two concussion, including when the launcher is sold.
	if impact.skin == 14 and impact.kind == "mortar" and not impact.echo:
		var submunition := impact.duplicate()
		submunition.echo = true
		submunition.branch = 0
		submunition.time = .14
		submunition.damage *= .40
		submunition.radius *= .52
		_impacts.append(submunition)
	if impact.branch == 2 and not impact.echo:
		impact.echo = true
		impact.time = 0.30
		impact.radius *= 1.08
		impact.damage *= 0.72
		_impacts.append(impact)
