extends RefCounted
## Whitelist the persisted state. No object deserialization or executable variants.
## JSON numbers are decoded as floats, so restore exact integer types explicitly.
## Each array in a schema supplies [min, max], using the type of the first value.

const Arsenal := preload("res://sim/arsenal.gd")
const Waves := preload("res://sim/waves.gd")
const Commanders := preload("res://sim/commanders.gd")
const VERSION := 2
const LIMIT := [0, 9_000_000_000_000]
const POWER := [0.0, 1.0e21]
const TIMER := [0.0, 30.0]
const APPEARANCE := [0, Arsenal.TOWER_COUNT - 1]
const STATE := {
	"difficulty": [0, 2], "map_id": [0, Waves.MAP_COUNT - 1], "wave": [0, 1_000_000_000],
	"phase": "", "endless": false, "gold": LIMIT, "lives": [0, 100], "kills": LIMIT,
	"elapsed": [0.0, 1.0e13], "skill_cd": TIMER, "spawned": [0, 512],
	"_tower_counter": LIMIT, "_enemy_counter": LIMIT,
	"_clock": [0.0, 1.0e9], "_fraction": [0.0, 0.017],
	"_repaired": false,
}
const TOWER := {
	"id": LIMIT, "kind": "", "skin": APPEARANCE, "pos": Vector2.ZERO, "aim": Vector2.ZERO,
	"level": [1, 4], "branch": [0, 2], "priority": [0, 2], "target": LIMIT,
	"kills": LIMIT, "damage": POWER, "cooldown": TIMER, "heat": [0, 16], "idle": false, "focus": LIMIT,
	"volley": LIMIT,
}
const ENEMY := {
	"id": LIMIT, "kind": "", "skin": [0, Waves.SKIN_COUNT - 1], "ordinal": LIMIT, "dist": [0.0, 1.0e6], "lane": [-1.0, 1.0],
	"side": [-1, 1],
	"hp": POWER, "max_hp": POWER, "shield": POWER, "max_shield": POWER,
	"age": [0.0, 1.0e9], "speed": [0.01, 30.0], "velocity": [0.0, 30.0],
	"rage": false, "calls": [0, 5], "pulse": [-1.0e9, 30.0],
	"slow": TIMER, "chill": [0.0, 0.6], "stun": TIMER, "immunity": TIMER, "fragile": TIMER,
	"burn": TIMER, "burn_rate": POWER, "burn_owner": LIMIT, "burn_skin": APPEARANCE,
	"poison": TIMER, "poison_rate": POWER, "poison_owner": LIMIT, "poison_skin": APPEARANCE, "dot_tick": TIMER,
	"mark": TIMER, "seal": TIMER, "beacon": TIMER, "poison_stacks": [0, 3],
	"push": TIMER, "push_lock": TIMER, "ink": [0, 2],
	"value": [0, 999], "loss": [1, 100], "child": false,
}
const IMPACT := {
	"kind": "", "skin": APPEARANCE, "tower": LIMIT, "pos": Vector2.ZERO, "branch": [0, 2], "echo": false,
	"radius": [0.01, 10.0], "damage": POWER, "time": [0.0, 2.0],
}
const BOSS := {"act_left": TIMER, "combo": [0, Commanders.BREAK_HITS]}


static func _pack(src, schema: Dictionary) -> Dictionary:
	var packed := {}
	for key in schema:
		var value = src[key]
		packed[key] = [value.x, value.y] if value is Vector2 else value
	return packed


static func capture(battle) -> Dictionary:
	var data := _pack(battle, STATE)
	data.version = VERSION
	data.roster = battle._roster
	if battle._roster == Waves.SKIN_COUNT:
		data.defenders = battle.TOWER_COUNT
	data.rally_cue = not (battle.phase == "active" and battle._legacy_rally)
	data.boss_roster = battle._boss_roster
	data.route = battle._route_id
	data.towers = []
	data.enemies = []
	data.impacts = []
	for t in battle.towers:
		data.towers.append(_pack(t, TOWER))
	for e in battle.enemies:
		var packed := _pack(e, ENEMY)
		if e.kind == "boss" and battle._boss_roster > 0:
			packed.merge(_pack(e, BOSS))
		data.enemies.append(packed)
	for shot in battle._impacts:
		data.impacts.append(_pack(shot, IMPACT))
	return data


static func _number(value) -> bool:
	return (value is float or value is int) and is_finite(value)


static func _decode(row, schema: Dictionary) -> Dictionary:
	if row is not Dictionary:
		return {}
	var obj := {}
	for key in schema:
		var value = row.get(key)
		var rule = schema[key]
		if rule is Array:
			if not _number(value) or value < rule[0] or value > rule[1]:
				return {}
			if rule[0] is int:
				if value != int(value):
					return {}
				obj[key] = int(value)
			else:
				obj[key] = float(value)
		elif rule is Vector2:
			if value is not Array or value.size() != 2 or not _number(value[0]) or not _number(value[1]):
				return {}
			if absf(value[0]) > 1000.0 or absf(value[1]) > 1000.0:
				return {}
			obj[key] = Vector2(value[0], value[1])
		elif typeof(value) == typeof(rule):
			obj[key] = value
		else:
			return {}
	return obj


static func _valid_phase(state: Dictionary, plan: Dictionary) -> bool:
	if state.endless and state.wave < Waves.FINAL_WAVE:
		return false
	if state.endless and state.wave == Waves.FINAL_WAVE and state.phase != "ready":
		return false
	if not state.endless and state.wave > Waves.FINAL_WAVE:
		return false
	if (state.lives == 0) != (state.phase == "defeat"):
		return false
	var total := 0 if plan.is_empty() else int(plan.kinds.size())
	if state.spawned > total or state.spawned > state._enemy_counter or state._clock > state.elapsed + 0.0001:
		return false
	if state.spawned > 0 and state._clock + 0.0001 < plan.times[state.spawned - 1]:
		return false
	match state.phase:
		"active", "defeat":
			return state.wave > 0 and (state.endless or state.wave <= Waves.FINAL_WAVE)
		"ready":
			return state.spawned == total and (state.endless or state.wave < Waves.FINAL_WAVE)
		"victory":
			return not state.endless and state.wave == Waves.FINAL_WAVE and state.spawned == total
	return false


static func restore(battle, data: Dictionary, path: PackedVector2Array) -> bool:
	if not _number(data.get("version")) or (data.version != 1 and data.version != VERSION):
		return false
	var roster = data.get("roster", 3 if data.version == 1 else null)
	var cue = data.get("rally_cue", false)
	if cue is not bool:
		return false
	if not _number(roster) or roster < 3 or roster > battle._roster or roster != int(roster) or not Waves.HOMES.has(int(roster)):
		return false
	# Old checkpoints used one catalogue for both sides. Never let a source
	# claim a tower, sold shell or lingering effect that it could not own.
	var defenders = data.get("defenders", roster)
	if not _number(defenders) or (defenders != roster and not (roster == Waves.SKIN_COUNT and (defenders == 14 or defenders == battle.TOWER_COUNT))):
		return false
	var table = data.get("boss_roster", 0)
	if not _number(table) or table < 0 or table > roster or table != int(table):
		return false
	if table != 0 and (table < 8 or not Waves.HOMES.has(int(table))):
		return false
	if not _number(data.get("route")) or data.route != hash(path):
		return false
	var length := 0.0
	for i in path.size():
		if not path[i].is_finite():
			return false
		if i > 0:
			var size := path[i].distance_to(path[i - 1])
			if size >= 0.0001:
				length += size
	if length <= 0.0:
		return false
	var state := _decode(data, STATE)
	if state.is_empty() or state.lives > battle.LIVES[state.difficulty]:
		return false
	if state.skill_cd > battle.SKILL_COOLDOWN or state._fraction > battle.TICK:
		return false
	var plan := Waves.plan(state.wave, state.map_id, battle._roster)
	if not _valid_phase(state, plan):
		return false
	if data.get("towers") is not Array or data.towers.size() > battle.MAX_TOWERS:
		return false
	if data.get("enemies") is not Array or data.enemies.size() > battle.MAX_ENEMIES:
		return false
	if state.kills + data.enemies.size() > state._enemy_counter:
		return false
	if data.get("impacts") is not Array or data.impacts.size() > battle.MAX_TOWERS * 2 + 1:
		return false
	if state.phase in ["victory", "ready"] and (not data.enemies.is_empty() or not data.impacts.is_empty()):
		return false
	var towers: Array[Dictionary] = []
	var enemies: Array[Dictionary] = []
	var impacts: Array[Dictionary] = []
	var tower_ids := {}
	var enemy_ids := {}
	for raw in data.towers:
		var t := _decode(raw, TOWER)
		if t.is_empty() or t.skin >= defenders or t.id == 0 or t.id > state._tower_counter or tower_ids.has(t.id):
			return false
		if t.target > state._enemy_counter or t.focus > state._enemy_counter or t.kills > state.kills:
			return false
		for other in towers:
			if t.pos.distance_squared_to(other.pos) < battle.MIN_SPACING * battle.MIN_SPACING - 0.000001:
				return false
		t.stats = Arsenal.info(t.kind, t.level, t.branch, t.skin)
		if t.stats.is_empty():
			return false
		t.spent = t.stats.price
		for prior in range(1, t.level):
			t.spent += Arsenal.info(t.kind, prior).price
		towers.append(t)
		tower_ids[t.id] = t
	for raw in data.enemies:
		if data.version == 1 and raw is Dictionary and _number(raw.get("lane")):
			raw = raw.duplicate()
			raw.side = 0 if raw.get("kind") == "boss" else (1 if raw.lane >= 0.0 else -1)
		var e := _decode(raw, ENEMY)
		if e.is_empty() or e.id == 0 or e.id > state._enemy_counter or enemy_ids.has(e.id):
			return false
		if e.dist >= length or not Waves.NAMES.has(e.kind) or e.hp <= 0.0 or e.hp > e.max_hp:
			return false
		if (e.kind == "boss") != (e.side == 0) or absf(e.lane) > battle.TRACK + battle.EPSILON:
			return false
		if e.side == 0 and e.lane != 0.0:
			return false
		if e.child and e.kind != "mite":
			return false
		if e.ordinal >= e.id or e.skin != Waves.skin(e.kind, state.wave, state.map_id, e.ordinal, int(roster)):
			return false
		e.signature = -1
		e.act_left = 0.0
		e.combo = 0
		if e.kind == "boss" and table > 0:
			var action := _decode(raw, BOSS)
			if action.is_empty():
				return false
			var signature := Waves.skin(e.kind, state.wave, state.map_id, e.ordinal, int(table))
			if signature >= Commanders.WINDOW.size() or action.act_left > Commanders.WINDOW[signature] + battle.EPSILON:
				return false
			if action.combo != 0 and (signature != 6 or action.act_left <= 0.0):
				return false
			if action.act_left > 0.0 and e.calls == 0:
				return false
			if action.combo == Commanders.BREAK_HITS and action.act_left > Commanders.BREAK_TIME + battle.EPSILON:
				return false
			e.signature = signature
			e.act_left = action.act_left
			e.combo = action.combo
		elif raw.has("act_left") or raw.has("combo"):
			return false
		# Changing a visitor's look never changes its species, timers or health.
		if roster != battle._roster:
			e.skin = Waves.skin(e.kind, state.wave, state.map_id, e.ordinal, battle._roster)
		if e.burn_skin >= defenders or e.poison_skin >= defenders or not Arsenal.TRAITS[e.poison_skin].has("bloom"):
			return false
		if e.shield > e.max_shield or e.burn_owner > state._tower_counter or e.poison_owner > state._tower_counter:
			return false
		e.segment = 0
		enemies.append(e)
		enemy_ids[e.id] = e
	for t in towers:
		if t.target != 0 and not enemy_ids.has(t.target):
			return false
	for raw in data.impacts:
		var shot := _decode(raw, IMPACT)
		if shot.is_empty() or shot.skin >= defenders or shot.tower > state._tower_counter or shot.time <= 0.0:
			return false
		if shot.kind == "skill":
			if shot.tower != 0 or shot.branch != 0 or shot.echo:
				return false
		elif shot.kind != "mortar" or shot.tower == 0 or (shot.echo and shot.branch != 2 and not (shot.skin == 14 and shot.branch == 0)):
			return false
		elif tower_ids.has(shot.tower):
			var owner: Dictionary = tower_ids[shot.tower]
			if owner.kind != shot.kind or owner.skin != shot.skin:
				return false
		impacts.append(shot)

	# Commit only after every row and cross-reference has passed validation.
	battle._setup(path, state.difficulty, state.map_id, battle._roster)
	battle._legacy_rally = state.phase == "active" and not cue
	battle._boss_roster = int(table)
	for key in state:
		battle[key] = state[key]
	battle.towers = towers
	battle.enemies = enemies
	battle._tower_index = tower_ids
	battle._enemy_index = enemy_ids
	battle._impacts = impacts
	battle._schedule = plan
	battle.wave_total = 0 if plan.is_empty() else plan.kinds.size()
	battle._base_hp = 0.0 if state.wave == 0 else battle._health(state.wave)
	for e in enemies:
		battle._locate(e)
	return true
