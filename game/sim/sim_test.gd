extends SceneTree
## Run with godot --headless --path game --script res://sim/sim_test.gd
## Small controlled battle fixtures exercise combat, including paths the campaign
## balance tests deliberately cannot force (sold turrets, corrupted active saves).

const Battle := preload("res://sim/battle.gd")
const KINDS := ["bolt", "mortar", "frost", "arc", "sun", "bloom"]
var route := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT * 30.0, Vector2(30, 28)])
var failures := 0
var checks := 0


func _init() -> void:
	_catalog()
	_editions()
	_formations()
	_actions()
	_hit_feedback()
	_roles()
	_rally_cues()
	_summons()
	_commanders()
	_passing()
	_traits()
	_sold_frontier()
	_festival_combos()
	_save_replay()
	_outcomes()
	print("Combat checks: %d passed / %d total" % [checks - failures, checks])
	quit(1 if failures > 0 else 0)


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)


func _hit_feedback() -> void:
	var battle := Battle.new()
	battle.setup(route)
	battle.start_wave()
	battle._spawn("wisp")
	var target: Dictionary = battle.enemies.back()
	target.shield = 2.0
	battle.take_events()
	battle._hit(target, 1.0, "mortar", 0, true)
	target.burn = 0.2
	target.burn_rate = 5.0
	target.poison = 0.2
	target.poison_rate = 5.0
	target.dot_tick = Battle.TICK
	battle._tick_damage(target)
	var hits := battle.take_events()
	_check(hits.size() == 3, "one hit per damage source")
	if hits.size() == 3:
		_check(not hits[0].has("dot") and not hits[0].has("shield_break"), "partial shield absorbs direct hit")
		_check(hits[1].get("dot", false) and hits[1].get("shield_break", false), "burn breaks shield")
		_check(hits[2].get("dot", false) and not hits[2].has("shield_break"), "poison does not repeat break")


func _catalog() -> void:
	var battle := Battle.new()
	_check(Battle.MAP_COUNT <= Battle.Waves.HOME_SKINS.size(), "playable map registry")
	_check(Battle.SKIN_COUNT in [4, 6, 7, 8] and Battle.TOWER_COUNT == 16 and Battle.Arsenal.TRAITS.size() == Battle.TOWER_COUNT, "available trait registry")
	var recommended := {}
	for digit in Battle.RECOMMENDED_LINEUP:
		_check(digit.is_valid_int() and int(digit) < Battle.SKIN_COUNT, "supported preset")
		recommended[int(digit)] = true
	_check(Battle.RECOMMENDED_LINEUP.length() == KINDS.size() and recommended.size() >= 4,
		"preset includes a mix of at least four worlds")
	_check(battle.info("bolt", 1, 0, Battle.TOWER_COUNT).is_empty(), "shop stops at active catalog")
	for map_id in Battle.MAP_COUNT:
		battle.setup(route, 0, map_id)
		var leaders := {}
		var opening := {}
		_check(battle.home_skin == Battle.default_skin(map_id), "map theme mapping")
		for kind in KINDS:
			for form in [[1, 0], [2, 0], [3, 0], [4, 1], [4, 2]]:
				var row := battle.info(kind, form[0], form[1])
				var base := battle.info(kind, form[0], form[1], 0)
				_check(not row.name.is_empty() and row.label != "" and row.effect != "", "tower labels")
				for key in ["damage", "range", "price", "interval", "radius", "targets"]:
					_check(row[key] == base[key], "%s changed gameplay value %s" % [kind, key])
		for n in range(1, 61):
			var desc := battle.preview(n)
			_check(not desc.desc.contains("{"), "wave format placeholders")
			_check(desc.boss == (n % 5 == 0), "boss cadence %d" % n)
			var total := 0
			var seen := {}
			for kind in desc.counts:
				_check(battle.ENEMY_NAMES.has(kind), "unknown creature")
				var skin := battle.enemy_skin(kind, n)
				_check(skin == desc.skins[kind], "skin preview drift")
				for ordinal in desc.counts[kind]:
					var actual := battle.enemy_skin(kind, n, ordinal)
					_check(desc.variants[kind].has(actual), "mixed appearances stay in preview")
					seen[actual] = true
					if n <= 2:
						opening[actual] = true
				total += desc.counts[kind]
			_check(total > 0 and total < 220, "wave population")
			_check(seen.size() >= 2, "mixed appearances from the first wave")
			if n == 1:
				_check(desc.variants.mite.size() == 2 and desc.variants.mite.has(battle.home_skin), "opening pair")
			if desc.boss and n <= Battle.FINAL_WAVE:
				leaders[desc.skins.boss] = true
		_check(leaders.size() == 4, "four different campaign leaders")
		_check(opening.size() == Battle.SKIN_COUNT, "all active worlds by wave 2")
		_check(battle.preview(20).skins.boss == battle.home_skin, "native final boss")
	_check(battle.info("arc", 1, 0, 1).name == "盘龙柱", "valley tower")
	_check(battle.enemy_name("boss", 1) == "披甲巨将", "valley boss")
	_check(battle.info("bolt", 1, 0, 2).name == "极光鲸弩", "harbor tower")
	_check(battle.enemy_name("shell", 2) == "晶壳寄居蟹", "harbor shell")
	_check(battle.info("sun", 1, 0, 3).name == "太阳蜂鸟", "oddity tower")
	_check(battle.enemy_name("boss", 3) == "焦糖布丁蟹王", "oddity boss")
	_check(battle.info("bad").is_empty() and battle.info("arc", 4).is_empty(), "invalid catalog")
	_check(battle.info("arc", 3, 2).is_empty(), "premature branch")
	_check(battle.preview(1_000_000).counts.size() > 4, "bounded long horizon")


func _editions() -> void:
	# The source roster is independent of what is currently enabled in the
	# client. A new title for a visitor never changes this wave's timetable.
	var names := {}
	var enemies := {}
	var b := Battle.new()
	b._roster = 8
	for skin in Battle.TOWER_COUNT:
		for kind in KINDS:
			var card := b.info(kind, 1, 0, skin)
			if card.is_empty():
				_check(skin == 15 and kind not in ["bolt", "mortar"], "reserved seat")
				continue
			_check(not names.has(card.name), "distinct guardian " + card.name)
			names[card.name] = true
			var labels := {}
			for row in [[1, 0], [2, 0], [3, 0], [4, 1], [4, 2]]:
				var step := b.info(kind, row[0], row[1], skin)
				_check(not labels.has(step.label) and step.effect != "" and step.trait == card.trait,
					"evolution labels and signature " + card.name)
				labels[step.label] = true
		if skin >= b._roster: continue
		for kind in Battle.ENEMY_NAMES:
			var label := b.enemy_name(kind, skin)
			_check(label != kind and not enemies.has(label), "distinct enemy " + label)
			enemies[label] = true
	_check(names.size() == 92 and enemies.size() == 56, "complete catalogue")
	var last := ["熔炉巨螯", "披甲巨将", "风暴巨兽", "王冠蘑菇王", "星轨时龙", "焦糖布丁蟹王", "街机巨猩", "鮟鱇母港", "王冠蘑菇王", "熔炉巨螯", "星轨时龙", "披甲巨将", "鮟鱇母港", "王冠蘑菇王", "焦糖布丁蟹王", "街机巨猩"]
	for map_id in Battle.MAP_COUNT:
		b._setup(route, 1, map_id, 8)
		_check(b.enemy_name("boss") == last[map_id], "eight-world home registry")
		for count in [3, 4, 6, 7, 8]:
			var home := Battle.Waves.default_skin(map_id, count)
			_check(home >= 0 and home < count and Battle.Waves.skin("boss", 20, map_id, 0, count) == home,
				"native visitor within each available roster")
		var first := {}
		var leaders := {}
		for n in range(1, 61):
			var current := Battle.Waves.plan(n, map_id, 8)
			var earlier := Battle.Waves.plan(n, map_id, 7)
			_check(current.times == earlier.times and current.ordinals == earlier.ordinals
				and current.kinds == earlier.kinds, "roster-independent schedule")
			var seen := {}
			for i in current.kinds.size():
				var kind: String = current.kinds[i]
				var skin := b.enemy_skin(kind, n, current.ordinals[i])
				if n <= 2:
					first[skin] = true
				if n <= 20 and kind == "boss":
					leaders[skin] = true
				seen[skin] = true
				_check(current.variants[kind].has(skin), "new visitor preview")
			_check(seen.size() >= 2 and (n != 1 or seen.size() == 2), "new visitors mixed every wave")
		_check(first.size() == 8 and leaders.size() == 4, "complete opening and rotating bosses")
		_check(b.preview(20).skins.boss == b.home_skin, "unique home leader")


func _formations() -> void:
	var debut := {"mite": 1, "dash": 2, "shell": 3, "boss": 5, "wisp": 6, "bloom": 7, "ward": 8}
	for map_id in Battle.MAP_COUNT:
		var seen := {}
		var titles := {}
		for n in range(1, Battle.FINAL_WAVE + 1):
			var plan := Battle.Waves.plan(n, map_id)
			_check(not plan.title.is_empty() and not titles.has(plan.title), "unique wave titles")
			_check(not plan.desc.is_empty() and not plan.desc.contains("{"), "wave copy")
			titles[plan.title] = true
			var counts := {}
			var sequential := true
			var time := -1.0
			for i in plan.kinds.size():
				var kind: String = plan.kinds[i]
				if not seen.has(kind):
					seen[kind] = n
				if plan.ordinals[i] != counts.get(kind, 0) or plan.times[i] <= time:
					sequential = false
				counts[kind] = int(counts.get(kind, 0)) + 1
				time = plan.times[i]
			_check(sequential and plan.times[0] == 0.0 and time < 40.0, "chronological formation")
			_check(plan.counts == counts and counts.get("boss", 0) == int(n % 5 == 0), "exact preview")
		_check(seen == debut, "threat introduction order")
	var pair := Battle.Waves.plan(1, 4)
	var train := Battle.Waves.plan(1, 5)
	_check(pair.times[1] < 0.5 and pair.times[2] - pair.times[1] > 1.0, "observatory pairs")
	_check(train.times[3] < 1.8 and train.times[4] - train.times[3] > 1.8, "express carriage")
	var book := Battle.Waves.plan(8, 3)
	_check(book.kinds[0] == "ward" and book.kinds[17] == "ward", "mirrored page guards")
	if Battle.MAP_COUNT >= 7:
		var drums := Battle.Waves.plan(1, 6)
		_check(drums.times[1] < 0.70 and drums.times[2] - drums.times[1] > 1.0
			and drums.times[4] - drums.times[2] < 1.25, "lantern double and triple beats")
	# The tide has its own rhythm and formations. Keep the exact same bounties.
	for n in range(1, 21):
		var tide := Battle.Waves.plan(n, 7, 8)
		var base := Battle.Waves.plan(n, 0, 8)
		_check(tide.counts == base.counts and absf(tide.times[-1] - base.times[-1]) < 0.4,
			"deep sea budget and duration")
		for i in range(1, tide.kinds.size()):
			_check(tide.times[i] > tide.times[i - 1], "deep sea chronological spawn %d" % n)


func _actions() -> void:
	var b := Battle.new()
	b.setup(PackedVector2Array([Vector2.ZERO, Vector2.ZERO]))
	_check(not b.start_wave() and b.build("bolt", Vector2.ZERO) == 0, "invalid route")
	b.setup(route)
	var gold := b.gold
	_check(b.build("bad", Vector2.ZERO) == 0 and b.build("bolt", Vector2.ZERO, Battle.TOWER_COUNT) == 0, "bad purchase")
	_check(not b.can_place(Vector2(NAN, INF)), "reject nonfinite coordinates")
	var id := b.build("bolt", Vector2(1.0, 2.0), 1)
	_check(id > 0 and b.tower(id).skin == 1, "custom skin")
	_check(not b.can_place(Vector2(2.64, 2.0)) and b.can_place(Vector2(2.65, 2.0)), "spacing")
	_check(not b.upgrade(id, 1) and b.upgrade(id) and b.upgrade(id), "upgrade order")
	_check(not b.upgrade(id) and not b.upgrade(id, 1), "branch required and priced")
	_check(b.refund(id) == gold - b.gold and b.sell(id) and b.gold == gold, "pre-wave refund")
	_check(not b.sell(id) and not b.upgrade(id), "no stale purchase")
	id = b.build("mortar", Vector2(1.0, 2.0), 1)
	_check(b.set_priority(id, 1) and not b.set_priority(id, 3), "priorities")
	_check(not b.cast(Vector2.ZERO) and b.start_wave() and not b.start_wave(), "manual wave start")
	_check(not b.cast(Vector2.ZERO), "no wasted empty cast")
	b.step(0.0)
	b.step(-3.0)
	b.step(NAN)
	_check(b.elapsed == 0.0, "pause and invalid delta")
	b.step(0.35)
	_check(b.refund(id) == floori(0.85 * b.info("mortar").price), "sale after wave")
	_check(b.sell(id), "sell while shell in flight")
	_check(b.restore(_json(b.snapshot()), route), "restore shell from a sold turret")
	var victim: Dictionary = b.enemies[0]
	b.step(0.55)
	var inherited := false
	for event in b.take_events():
		if event.type == "death" and event.source == "mortar":
			inherited = event.source_skin == 1 and event.skin == 0
			_check(event.id == victim.id and event.dir == victim.dir and victim.dir.is_normalized(),
				"inherit turning enemy direction for debris")
	_check(inherited, "sold shell credit")
	b.step(0.5)
	_check(b.cast(Vector2(1.5, 0.0)) and not b.cast(Vector2.ZERO), "skill cooldown")
	_check(b.take_events().size() > 0 and b.take_events().is_empty(), "drain once")


func _full(b, kind: String, pos: Vector2, branch: int, skin: int = -1) -> int:
	var id: int = b.build(kind, pos, skin)
	_check(id > 0 and b.upgrade(id) and b.upgrade(id) and b.upgrade(id, branch), "fixture upgrade")
	_check(b.tower(id).stats.name == b.info(kind, 4, branch, skin).name, "upgraded skin")
	return id


func _fixture(kind: String, branch: int) -> RefCounted:
	var b := Battle.new()
	b.setup(route)
	b.gold = 100_000
	_full(b, kind, Vector2(3.0, -2.0), branch, 1)
	b.wave = 19
	b.start_wave()
	return b


func _roles() -> void:
	for kind in KINDS:
		for branch in [1, 2]:
			var b := _fixture(kind, branch)
			for i in 12:
				b._spawn("wisp" if kind == "arc" else "shell", 0.5 + i * 0.26)
			var t: Dictionary = b.towers[0]
			var e: Dictionary = b.enemies[-1]
			b._aim(t)
			_check(t.cooldown > 0.0 and t.target == e.id and t.damage == 0.0, "weapon pre-aim " + kind)
			t.cooldown = 0.0
			b._aim(t)
			var shots := 0
			var shield_breaks := 0
			for ev in b.take_events():
				if ev.type == "hit" and ev.id == e.id and ev.get("shield_break", false):
					shield_breaks += 1
				if ev.type == "shot":
					shots += 1
					var normal: int = ev.relay if ev.relay > 0 else ev.points.size()
					_check(normal == t.stats.targets and ev.skin == 1, "target count " + kind)
					_check(ev.points.size() == ev.kinds.size() and ev.victim == ev.kinds[0], "shot rig " + kind)
					_check(ev.heat == 0, "initial shot heat " + kind)
			_check(shots == 1 and t.target == e.id, "front priority " + kind)
			match kind:
				"bolt":
					var effective: float = t.stats.damage * (0.65 if branch == 1 else 1.0)
					_check(is_equal_approx(e.max_hp - e.hp, effective), "armour bypass")
				"mortar":
					_check(e.hp == e.max_hp and b._impacts.size() == 1, "ballistic delay")
					b.step(0.45)
					if branch == 1:
						_check(e.burn > 0.0 and e.burn_skin == 1, "burn")
					else:
						_check(b._impacts.size() == 1 and b._impacts[0].echo, "secondary blast scheduled")
						b.step(0.30)
						_check(e.stun > 0.0, "echo stun")
				"frost":
					_check(e.slow > 0.0 and (e.stun > 0.0 if branch == 1 else e.fragile > 0.0), "frost branches")
				"arc":
					_check(e.shield > 0.0 if branch == 1 else e.shield == 0.0 and e.stun > 0.0, "chain dispel")
					_check(shield_breaks == int(branch == 2), "chain dispel triggers once even on a return arc")
				"sun":
					var first: float = e.max_hp - e.hp
					t.cooldown = 0.0
					b._aim(t)
					_check(t.heat == 1 and e.max_hp - e.hp > first * 2.0, "beam heat")
					_check(b.events[0].heat == 1, "report beam heat on the same shot")
				"bloom":
					_check(e.poison > 0.0 and (e.stun > 0.0 if branch == 1 else e.mark > 0.0), "vine branches")
					var before: int = b.gold
					b._hit(e, e.max_hp * 10, "skill", 0, true)
					_check(b.gold - before == e.value + (2 if branch == 2 else 0), "marked reward")
	var b := _fixture("bolt", 1)
	b._spawn("boss", 1.0)
	b._spawn("bloom", 2.0)
	b._spawn("mite", 3.0)
	b._spawn("ward", 4.0)
	_check(b._choose(Vector2(2.9, 0.0), 25.0, 1).kind == "boss", "strong priority")
	_check(b._choose(Vector2(2.9, 0.0), 25.0, 2).kind == "mite", "near priority")
	b._ward(b.enemies[3])
	_check(b.enemies[2].shield > 0.0, "ward shields allies")
	b._hit(b.enemies[1], 100_000.0, "skill", 0)
	b._compact()
	_check(b.enemies.size() == 5 and b.enemies[-1].child, "split into children")
	b.enemies[0].hp *= 0.45
	b.step(0.05)
	_check(b.enemies[0].rage and b.enemies[0].calls == 0, "rage precedes first rally")
	b.step(Battle.RALLY_WINDUP)
	_check(b.enemies[0].calls == 1, "one rally after windup")
	# Resume regressions from waves 33 and 40. Simulate last-digit JSON drift.
	var lanes := _fixture("bloom", 2)
	lanes._spawn("shell", 2.0)
	lanes._spawn("shell", 2.0 + 1e-12)
	_check(lanes._choose(Vector2.ZERO, 16.0, 0).id == 1, "stable equal-distance targeting")
	var target: Dictionary = lanes.enemies[0]
	target.poison = 0.2
	target.poison_rate = lanes.towers[0].stats.damage * 2.05 + 1e-12
	var chosen: Array[Dictionary] = [target]
	lanes._strike(lanes.towers[0], chosen)
	_check(target.poison == 2.4, "equal-strength toxin still refreshes on resume")


func _json(data: Dictionary) -> Dictionary:
	return JSON.parse_string(JSON.stringify(data, "", true, true))


func _rally_cues() -> void:
	var b := Battle.new()
	b.setup(route)
	b.wave = 4
	b.start_wave()
	b._spawn("boss", 4.0)
	var leader: Dictionary = b.enemies[0]
	leader.hp = leader.max_hp * 0.5
	var old := _json(b.snapshot())
	old.erase("rally_cue")
	old.erase("boss_roster")
	old.enemies[0].erase("act_left")
	old.enemies[0].erase("combo")
	var legacy := Battle.new()
	_check(legacy.restore(old, route) and legacy._legacy_rally, "existing battle keeps immediate summons")
	var reopened := Battle.new()
	_check(reopened.restore(_json(legacy.snapshot()), route) and reopened._legacy_rally,
		"second save before the old wave ends")
	reopened.step(b.TICK)
	_check(reopened.enemies[0].rage and reopened.enemies[0].calls == 1
		and reopened.enemies[0].signature == -1 and reopened.enemies[0].act_left == 0.0,
		"legacy call still fires immediately without adding a commander ability")
	reopened.gold = 2500
	_full(reopened, "bolt", Vector2(7.0, 2.0), 2)
	_full(reopened, "arc", Vector2(8.0, -2.0), 1)
	reopened.step(5.0)
	for _j in 14:
		if reopened.phase != "active":
			break
		reopened.step(5.0)
	_check(reopened.phase == "ready" and reopened.start_wave() and not reopened._legacy_rally
		and reopened._boss_roster == Battle.SKIN_COUNT,
		"new timing starts at a clean wave boundary")
	b.step(b.TICK)
	_check(leader.rage and leader.calls == 0 and leader.velocity > leader.speed, "half health accelerates now")
	_check(is_equal_approx(leader.pulse, b.RALLY_WINDUP - b.TICK), "rally has a visible warning")
	b._stun(leader, 0.6)
	var remaining: float = leader.pulse
	b.step(0.10)
	_check(leader.pulse == remaining, "stun pauses the charging action")
	b.take_events()
	var resumed := Battle.new()
	_check(resumed.restore(_json(b.snapshot()), route) and not resumed._legacy_rally,
		"new interrupted rally reopens")
	for _j in 135:
		b.step(b.TICK)
		resumed.step(b.TICK)
		_check(b.take_events() == resumed.take_events(), "cue restores with exact escort timing")
	_check(leader.calls == 1 and 0.0 < leader.pulse and leader.pulse < 5.4, "one call after stun")
	leader.rage = false
	leader.pulse = 0.1
	b.step(0.1)
	_check(leader.calls == 2 and is_equal_approx(leader.pulse, 5.4), "do not postpone an imminent rally")
	leader.rage = false
	leader.calls = b.RALLY_LIMIT
	b.step(0.5)
	_check(leader.rage and leader.calls == b.RALLY_LIMIT, "rage does not grant an extra wave")
	var malformed := b.snapshot()
	malformed.rally_cue = "bad"
	_reject(resumed, malformed, "invalid rally cue")


func _summons() -> void:
	# Verify both escort families, every default map skin, the transition
	# zone, and a final call at the gate. Capture before and after a call.
	for map_id in Battle.MAP_COUNT:
		for wave in [5, 20]:
			for distance in [9.0, 5.5, 3.55, 1.6, 0.15]:
				var b := Battle.new()
				b.setup(route, 0, map_id)
				b.wave = wave - 1
				b.start_wave()
				b._spawn("boss", b.path_length - distance, false, 0)
				var leader: Dictionary = b.enemies[0]
				leader.pulse = 0.001
				b.take_events()
				var before := Battle.new()
				_check(before.restore(_json(b.snapshot()), route), "checkpoint before escort")
				b.step(b.TICK)
				before.step(b.TICK)
				var events := b.take_events()
				_check(events == before.take_events(), "restoring a pending call keeps event order")
				var pulses := 0
				var arrivals := {}
				for event in events:
					if event.type == "pulse" and event.kind == "boss":
						pulses += 1
					if event.type == "spawn":
						arrivals[event.id] = event.pos
				var guard: Dictionary = b.enemies[-2]
				var runner: Dictionary = b.enemies[-1]
				_check(pulses == 1 and leader.calls == 1 and is_equal_approx(leader.pulse, 7.6),
					"one summon pulse, original cooldown")
				_check(guard.kind == ("mite" if wave == 5 else "shell") and runner.kind == "dash",
					"escort composition")
				_check(arrivals.get(guard.id) == guard.pos and arrivals.get(runner.id) == runner.pos,
					"spawn events identify actual escort positions")
				var start: float = b.path_length - distance
				var blend := 0.5 if distance == 3.55 else (1.0 if distance >= 5.5 else 0.0)
				_check(is_equal_approx(guard.dist, start + lerpf(-0.55, 1.60, blend)), "guard spawn easing")
				_check(is_equal_approx(runner.dist, minf(start + lerpf(0.55, 2.00, blend), b.path_length - 0.001)),
					"runner spawn easing")
				_check(b.lives == b.max_lives and runner.dist < b.path_length, "no direct gate leak")
				var after := Battle.new()
				_check(after.restore(_json(b.snapshot()), route), "checkpoint after escort")
				_check(after.take_events().is_empty() and _equivalent(after.snapshot(), b.snapshot()),
					"restoring escort never duplicates spawns")
				var gold := b.gold
				var candy := 4 if leader.signature == 3 else 0
				for unit in [runner, guard]:
					b._hit(unit, unit.max_hp * 3.0, "skill", 0, true)
					b._hit(unit, unit.max_hp * 3.0, "skill", 0, true)
				var deaths := 0
				for event in b.take_events():
					if event.type == "death":
						deaths += 1
				_check(deaths == 2 and b.kills == 2 and b.gold == gold + guard.value + runner.value + candy,
					"each escort gives one reward")
				# A live escort loaded from the original formation must stay
				# at its stored location. Reposition only future summons.
				if distance == 9.0:
					var old := _json(after.snapshot())
					old.enemies[-2].dist = start - 0.55
					old.enemies[-1].dist = start + 0.55
					_check(after.restore(old, route) and after.enemies[-2].dist == start - 0.55
						and after.enemies[-1].dist == start + 0.55, "preserve original escort positions")


func _commanders() -> void:
	var cues := {}
	var names := {}
	for island in Battle.MAP_COUNT:
		var b := Battle.new()
		b.setup(route, 0, island)
		b.wave = 19
		b.start_wave()
		b._spawn("boss", 9.0, false, 0)
		b._spawn("mite", 11.95)
		b._spawn("mite", 7.5)
		b._spawn("mite", 18.0)
		b._spawn("boss", 10.0, false, 1)
		b.take_events()
		var leader: Dictionary = b.enemies[0]
		var front: Dictionary = b.enemies[1]
		var rear: Dictionary = b.enemies[2]
		var far: Dictionary = b.enemies[3]
		var ally: Dictionary = b.enemies[4]
		var sig: int = leader.signature
		_check(sig == leader.skin and sig == b.home_skin and front.signature == -1, "commander uses home identity")
		_check(not Battle.boss_tip(sig).is_empty() and Battle.boss_cue(sig) != Battle.boss_action(sig),
			"tip, warning and active commander labels")
		cues[Battle.boss_cue(sig)] = true
		names[Battle.boss_action(sig)] = true
		for e in [front, rear, far, ally]:
			e.hp = e.max_hp * 0.5
		b.skill_cd = 8.0
		# Prior eight-world campaigns had the warning but not the new action.
		var prior := _json(b.snapshot())
		prior.erase("boss_roster")
		for old_unit in prior.enemies:
			old_unit.erase("act_left")
			old_unit.erase("combo")
		var old := Battle.new()
		var reloaded := Battle.new()
		_check(old.restore(prior, route) and reloaded.restore(_json(old.snapshot()), route)
			and not reloaded._legacy_rally and reloaded._boss_roster == 0, "legacy rules and modern warning coexist")
		reloaded._rally(reloaded.enemies[0])
		reloaded._compact()
		_check(reloaded.events[0].signature == -1 and reloaded.events[0].targets.is_empty()
			and reloaded.skill_cd == 8.0 and reloaded.enemies[0].act_left == 0.0, "no new effects on older wave")
		b._rally(leader)
		b._compact()
		var action: Dictionary = b.events[0]
		_check(action.type == "pulse" and action.signature == sig and action.dir == leader.dir
			and action.id == leader.id and leader.act_left == Battle.BOSS_WINDOW[sig], "commander event contract")
		_check(action.targets.size() <= 6 and b.enemies.size() == 7, "bounded effects and original two escorts")
		var seen := {}
		for target in action.targets:
			var e: Dictionary = b._enemy_index[target.id]
			_check(not seen.has(e.id) and e.pos == target.pos and e.dir == target.dir
				and e.skin == target.skin and e.kind == target.kind and e.kind != "boss", "actual live target in pulse")
			seen[e.id] = true
		_check(not seen.has(far.id) and ally.hp == ally.max_hp * 0.5 and ally.shield == 0.0,
			"no friendly boss effect or remote target")
		_check(seen.has(front.id) == (sig in [1, 2, 3, 4, 7])
			and seen.has(rear.id) == (sig in [1, 3, 4]), "front and rear coverage")
		match sig:
			0:
				var hp: float = leader.hp
				b._hit(leader, 100.0, "bolt", 0)
				_check(hp - leader.hp == 125.0, "exposed core increases actual damage")
			1:
				_check(front.shield == ceilf(front.max_hp * 0.08) and rear.shield == front.shield,
					"standard bearer gives one thin shield")
			2:
				var before: float = front.dist
				b._walk(front)
				_check(front.push > 0.0 and front.dist < before and rear.push == 0.0,
					"tide retreats smoothly toward the boss")
			3:
				_check(front.mark == Battle.BOSS_WINDOW[3] and rear.mark == front.mark,
					"candy covers nearby soldiers on both sides")
			4:
				_check(is_equal_approx(front.hp, front.max_hp * .56) and leader.stun == leader.act_left,
					"mushroom pauses and restores a small amount to injured allies")
			5:
				_check(action.skill_cut == 3.0 and b.skill_cd == 5.0, "dragon winds back the meteor")
			6:
				for _i in Battle.BREAK_HITS - 1:
					b._hit(leader, 1.0, "bolt", 0)
				_check(leader.combo == 5 and leader.stun == 0.0, "the fifth hit has not yet staggered the ape")
			7:
				_check(front.fragile == Battle.BOSS_WINDOW[7] and rear.fragile == 0.0,
					"carrier exposes only lit targets")
		var saved := b.snapshot()
		var resumed := Battle.new()
		_check(resumed.restore(_json(saved), route) and _equivalent(saved, resumed.snapshot())
			and resumed.enemies[0].signature == sig and resumed.take_events().is_empty(),
			"resume during a commander action without repeating it")
		var bad := saved.duplicate(true)
		bad.boss_roster = 7
		_reject(resumed, bad, "unsupported ability table")
		bad = saved.duplicate(true)
		bad.enemies[0].act_left = Battle.BOSS_WINDOW[sig] + 0.01
		_reject(resumed, bad, "invalid commander countdown")
		bad = saved.duplicate(true)
		bad.enemies[0].combo = 6 if sig == 6 else 1
		_reject(resumed, bad, "invalid action counter")
		bad = saved.duplicate(true)
		bad.enemies[1].act_left = 1.0
		_reject(resumed, bad, "ordinary enemy cannot have a signature")
		var boss: Dictionary = resumed.enemies[0]
		if sig == 3:
			var tagged: Dictionary = resumed.enemies[1]
			var bloom := {"id":0, "skin":1, "kind":"bloom", "branch":2,
				"stats":{"damage":1.0, "trait_id":"test"}}
			resumed._strike(bloom, [tagged])
			_check(tagged.mark == Battle.BOSS_WINDOW[3], "bounty cannot shorten candy")
			var gold: int = resumed.gold
			resumed._hit(tagged, tagged.max_hp, "bloom", 0)
			_check(resumed.gold - gold == tagged.value + 2, "candy and bounty never pay twice")
		if sig == 6:
			resumed._hit(boss, 1.0, "frost", 0)
			resumed._hit(boss, 1.0, "arc", 0)
			_check(resumed.events[0].get("breaker", false) and not resumed.events[1].get("breaker", false)
				and boss.combo == 6 and boss.stun == Battle.BREAK_TIME, "six hits stun once even after reopening")
		if sig in [4, 6]:
			var stop: float = boss.stun
			resumed._stun(boss, 0.22)
			_check(boss.stun == stop and boss.immunity == 0.0, "weaker stun does not wake a stopped commander")
		if sig == 5:
			for cd in [1.25, 0.0]:
				resumed.take_events()
				resumed.skill_cd = cd
				resumed._rally(boss)
				resumed._compact()
				_check(resumed.events[0].skill_cut == cd and resumed.skill_cd == 0.0,
					"cooldown reduction never banks a second meteor")
		for _j in 220:
			resumed._walk(boss)
		_check(boss.act_left == 0.0 and boss.combo == 0, "action and combo expire")
		# Old waves retain their roster until the next wave or a new game.
		reloaded.setup(route)
		_check(reloaded._boss_roster == Battle.SKIN_COUNT, "ability history does not leak into a restart")
	_check(cues.size() == Battle.SKIN_COUNT and names.size() == Battle.SKIN_COUNT,
		"unique cues and active labels")


func _passing() -> void:
	var b := Battle.new()
	var straight := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT * 50.0])
	b.setup(straight)
	b.start_wave()
	b._spawn("shell", 10.0)
	b._spawn("mite", 9.25)
	var front: Dictionary = b.enemies[0]
	var rear: Dictionary = b.enemies[1]
	rear.side = front.side
	rear.lane = front.lane
	b._overtake()
	_check(rear.side == -front.side, "faster follower pulls out")
	var turned := false
	for i in 45:
		var offset: float = rear.lane
		b._walk(rear)
		turned = turned or absf(rear.dir.y) > 0.30
		_check(absf(rear.lane) <= b.TRACK and absf(rear.lane - offset) < 0.05, "bounded lane motion")
		if i == 15:
			var resumed := Battle.new()
			_check(resumed.restore(_json(b.snapshot()), straight), "mid-pass resume")
			_check(resumed.enemies[1].pos == rear.pos and resumed.enemies[1].dir == rear.dir, "resume steering")
	_check(turned and rear.lane == rear.side * b.TRACK and rear.dir == Vector2.RIGHT, "eased turn")
	_check(is_equal_approx(rear.dist, 9.25 + 0.75 * rear.speed), "no speed penalty on pass")


func _traits() -> void:
	var codes := {}
	for skin in Battle.Arsenal.TRAITS.size():
		for kind in KINDS:
			if not Battle.Arsenal.TRAITS[skin].has(kind): continue
			var b := Battle.new()
			b.setup(route)
			b.build(kind, Vector2.ZERO, skin)
			b.wave = 19
			b.start_wave()
			for distance in [2.2, 2.95, 3.7, 5.0]:
				b._spawn("shell", distance)
			b.take_events()
			var t: Dictionary = b.towers[0]
			var first: Dictionary = b.enemies[0]
			var second: Dictionary = b.enemies[1]
			var code: String = t.stats.trait_id
			if code in ["pierce", "bamboo", "lance"]:
				# A true straight column, independent of the road's passing lanes.
				for e in b.enemies:
					e.lane = 0.0
					b._locate(e)
			_check(not codes.has(code) and not t.stats.trait.is_empty(), "unique trait " + code)
			codes[code] = true
			if kind == "arc":
				first.shield = 100.0
				first.max_shield = 100.0
			b._fire(t, first)
			var shot: Dictionary = b.events[0]
			_check(shot.trait == code and shot.skin == skin, "shot trait identity")
			var shot_count: int = shot.points.size()
			var lost: float = first.max_hp - first.hp
			if kind == "mortar":
				var shell: Dictionary = b._impacts.pop_front()
				shell.pos = first.pos
				b._detonate(shell)
			match code:
				"heavy":
					t.volley = 3
					var before: float = first.hp
					b._fire(t, first)
					_check(before - first.hp > lost * 2.0, "industrial armour-piercing cadence")
				"core":
					_check(first.max_hp - first.hp > t.stats.damage, "industrial centre ignores armour")
				"flash":
					_check(first.stun > 0.0, "industrial initial freeze")
				"surge":
					_check(is_equal_approx(100.0 - first.shield, t.stats.damage * 1.35 * 0.65), "industrial shield surge")
				"retain":
					t.heat = 10
					b._unlock(t)
					b._fire(t, second)
					_check(t.heat == 5, "industrial retained heat")
				"corrode":
					_check(is_equal_approx(lost, t.stats.damage * 0.825), "industrial softened armour")
				"ricochet":
					_check(shot_count == 2 and shot.relay == 1 and second.hp < second.max_hp, "valley ricochet")
				"splinter":
					_check(b.enemies[-1].hp < b.enemies[-1].max_hp and b.events[1].fragments.size() == 1,
						"valley fragments outside impact radius")
				"lotus":
					t.volley = 3
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].radius == t.stats.range and b.events[0].to == t.pos, "valley tower-centred lotus")
				"return":
					_check(shot.relay == 4 and shot.points[0] == shot.points[-1], "valley looped arc")
				"flare":
					var before: float = second.hp
					for _i in 4:
						b._fire(t, first)
					_check(second.hp < before, "valley five-shot burst")
				"seed":
					b._hit(first, first.max_hp * 2.0, "skill", 0)
					_check(second.poison > 0.0 and b.events[-1].has("seed_to"), "valley contagion")
				"pierce":
					_check(shot_count == 3 and shot.relay == 1 and b.enemies[2].hp < b.enemies[2].max_hp,
						"harbor forward ray")
				"eruption":
					_check(shot.radius > t.stats.radius, "harbor ballistic radius")
				"seal":
					_check(first.seal > 0.0, "harbor charge suppression")
					b._spawn("ward", 2.0)
					var ward: Dictionary = b.enemies[-1]
					ward.pulse = 0.01
					ward.seal = 1.0
					b._walk(ward)
					_check(first.shield == 0.0, "sealed ward cannot shield")
				"ripple":
					_check(shot.splash > 0.0 and second.max_hp - second.hp > 100.0 - first.shield,
						"harbor first-link splash")
				"beacon":
					_check(first.beacon > 0.0 and is_equal_approx(lost, t.stats.damage * 0.65 * 1.10),
						"harbor illumination")
				"venom":
					for _i in 4:
						b._fire(t, first)
					_check(first.poison_stacks == 3, "harbor toxin stack cap")
				"sushi":
					var other := b.build("mortar", Vector2(2.0, 2.0))
					var ally := b.tower(other)
					ally.cooldown = 0.6
					ally.idle = false
					t.volley = 3
					b.take_events()
					b._fire(t, first)
					_check(is_equal_approx(ally.cooldown, 0.46) and b.events[0].support_to == ally.pos,
						"oddity serving speeds a neighbour")
				"gravity":
					var before: float = first.dist
					b._walk(first)
					_check(first.dist < before and first.push_lock > 0.0, "oddity recoil")
				"fold":
					b._fire(t, first)
					var before: float = first.hp
					b._fire(t, first)
					_check(first.ink == 0 and before - first.hp > t.stats.damage, "oddity paper seal")
				"bridge":
					for i in range(1, b.enemies.size()):
						b._retire(b.enemies[i])
					b._compact()
					b._spawn("shell", 6.45)
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].points.size() == 2 and b.enemies[-1].hp < b.enemies[-1].max_hp,
						"oddity chain bridge")
				"nectar":
					b.lives = b.max_lives - 2
					b._hit(first, first.max_hp * 2.0, "sun", t.id)
					_check(b.events[-1].repair == 1, "oddity repair event")
					b._hit(second, second.max_hp * 2.0, "sun", t.id)
					_check(b.lives == b.max_lives - 1, "oddity team repair limit")
				"bamboo":
					b._fire(t, b.enemies[2])
					_check(second.hp < second.max_hp and second.poison == 0.0, "oddity bamboo sweep")
				"plume":
					var hp: float = first.hp
					b._fire(t, first)
					_check(shot.proc and is_equal_approx(lost, (hp - first.hp) * 1.45),
						"grove full-health arrow only once")
				"ember":
					_check(first.burn == 1.0 and first.burn_owner == t.id and first.burn_skin == 4,
						"grove acorn ignition")
					b.gold = 10000
					_check(b.upgrade(t.id) and b.upgrade(t.id) and b.upgrade(t.id, 1), "grove ignition branch")
					b._fire(t, first)
					var enhanced: Dictionary = b._impacts.pop_front()
					b._detonate(enhanced)
					_check(first.burn == 3.0 and first.burn_rate > 70.0, "grove three-second fire")
				"petals":
					_check(shot.petals == b.enemies[-1].pos and b.enemies[-1].slow > 0.0,
						"grove petals outside main cloud")
					_check(is_equal_approx(lost, second.max_hp - second.hp), "grove cloud one hit per enemy")
				"tide":
					_check(first.chill == 0.18 and second.chill == 0.18, "grove slows the chain")
					b._chill(first, 0.44, 1.35)
					b._fire(t, first)
					_check(first.chill == 0.44 and first.slow == 1.35, "weaker chain keeps stronger frost")
				"warmth":
					for _j in 4:
						b._fire(t, first)
					_check(t.heat == 6, "grove increased charge rate")
					b._fire(t, second)
					_check(t.heat == 0, "grove resets on new focus")
				"remedy":
					b.skill_cd = 0.65
					b._hit(first, first.hp * 3.0, "bloom", t.id)
					_check(is_equal_approx(b.skill_cd, 0.25) and b.events[-1].skill_cut == 0.4,
						"grove cooldown reduction")
					b._hit(second, second.hp * 3.0, "bloom", t.id)
					_check(b.skill_cd == 0.0 and is_equal_approx(b.events[-1].skill_cut, 0.25),
						"grove cannot overfill a ready spell")
				"longbow":
					b._fire(t, b.enemies[2])
					_check(b.enemies[2].max_hp - b.enemies[2].hp > lost, "expedition long-range bolt")
				"salvo":
					t.volley = 2
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].salvo == 0.14 and b._impacts.size() == 2, "expedition bonus shell")
					var main: Dictionary = b._impacts[0]
					var extra: Dictionary = b._impacts[1]
					_check(main.pos == extra.pos and is_equal_approx(extra.time - main.time, 0.14)
						and is_equal_approx(extra.damage, main.damage * 0.55) and extra.branch == 0,
						"expedition delayed small kinetic shell")
				"stardust":
					first.shield = 100.0
					first.max_shield = 100.0
					b._fire(t, first)
					_check(is_equal_approx(first.shield, 60.0 - lost), "expedition shield reduction before frost")
				"concentrate":
					for i in range(1, b.enemies.size()):
						b._retire(b.enemies[i])
					b._compact()
					var before: float = first.shield
					b._fire(t, first)
					_check(is_equal_approx(before - first.shield, t.stats.damage * 0.65 * 1.45),
						"expedition isolated enemy bonus")
				"eclipse":
					first.hp = first.max_hp * 0.29
					var hp: float = first.hp
					b._unlock(t)
					b._fire(t, first)
					_check(is_equal_approx(hp - first.hp, lost * 1.4), "expedition finisher at low health")
				"brew":
					_check(shot.splash == 0.0 and second.hp == second.max_hp, "expedition fresh poison")
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].splash == 1.50 and second.hp < second.max_hp and second.poison == 0.0,
						"expedition flask splashes only after poisoning")
				"solar":
					t.cooldown = t.stats.interval
					first.hp = 1.0
					b.take_events()
					b._fire(t, first)
					_check(t.kills == 1 and b.events[0].proc and is_equal_approx(t.cooldown, t.stats.interval * 0.5),
						"festival kill shortens one reload")
				"drum":
					var baseline: float = first.max_hp - first.hp
					b._chill(first, 0.34, 1.35)
					b.take_events()
					b._fire(t, first)
					# Compare the same distance from each blast centre.
					var echo: Dictionary = b._impacts.pop_front()
					echo.pos = first.pos
					b._detonate(echo)
					_check(b.events[1].get("drum", false) and is_equal_approx(first.max_hp - first.hp, baseline * 2.35),
						"festival drum bonus against chilled enemies")
				"blade":
					b._spawn("shell", 0.2)
					var guard: Dictionary = b.enemies[-1]
					b._fire(t, first)
					_check(guard.chill == 0.34 and guard.hp == guard.max_hp, "festival blade slows outside the impact")
				"jazz":
					t.volley = 2
					b.take_events()
					var before: float = second.hp
					b._fire(t, first)
					_check(b.events[0].proc and is_equal_approx(before - second.hp, t.stats.damage * 0.65),
						"festival third beat keeps full strength")
				"umbra":
					first.pos = Vector2(4, 0)
					second.pos = Vector2(2, .2)
					b.enemies[2].pos = Vector2(3, .7)
					b.enemies[3].pos = Vector2(4.1, 0)
					b._fire(t, first)
					_check(t.heat == 1 and second.hp == second.max_hp, "umbra needs three consecutive beams")
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].get("umbra", []) == [second.pos] and b.events[0].proc and
						is_equal_approx(second.max_hp - second.hp, lost * .35), "umbra burns only inside segment")
				"bubble":
					var id := b.build("arc", Vector2(2.0, -2.0), 0)
					var ally := b.tower(id)
					var before: float = first.hp
					b.take_events()
					b._fire(ally, first)
					_check(b.events[0].get("charged", false) and is_equal_approx(before - first.hp, ally.stats.damage * 0.65 * 1.35),
						"festival bubbles conduct another world's electricity")
				"flywheel":
					_check(not shot.proc, "flywheel starts cold")
					b.take_events()
					t.cooldown = t.stats.interval
					b._fire(t, first)
					_check(b.events[0].proc and is_equal_approx(t.cooldown, t.stats.interval * 0.82),
						"flywheel reloads sooner on a held target")
					b.take_events()
					t.cooldown = t.stats.interval
					b._fire(t, second)
					_check(not b.events[0].proc and t.cooldown == t.stats.interval, "flywheel resets on retarget")
				"barrage":
					var raw: float = t.stats.damage * 0.65
					_check(b.events[1].get("dense", false) and is_equal_approx(first.max_hp - first.hp, raw * 1.25),
						"missile scales once when three targets are alive")
					b.take_events()
					b._fire(t, first)
					var lone: Dictionary = b._impacts.pop_front()
					lone.pos = first.pos
					lone.radius = 0.4
					var before: float = first.hp
					b._detonate(lone)
					_check(not b.events[1].has("dense") and is_equal_approx(before - first.hp, raw),
						"isolated targets do not trigger the missile bonus")
				"thermal":
					_check(not shot.proc, "thermal needs burning enemies")
					second.burn = 1.0
					second.burn_rate = 10.0
					var before: float = second.hp
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].proc and is_equal_approx(before - second.hp, lost * 2.0)
						and is_equal_approx(first.max_hp - first.hp, lost * 2.0) and second.burn == 1.0,
						"only burning targets take double frost damage, without extinguishing them")
				"bipolar":
					var base: float = t.stats.damage * 0.65
					var third: Dictionary = b.enemies[2]
					var fourth: Dictionary = b.enemies[3]
					_check(shot.proc and shot_count == 4 and is_equal_approx(100.0 - first.shield, base)
						and is_equal_approx(second.max_hp - second.hp, base * 0.86 * 1.45)
						and is_equal_approx(third.max_hp - third.hp, base * 0.86 * 0.86)
						and is_equal_approx(fourth.max_hp - fourth.hp, base * pow(0.86, 3) * 1.45),
						"alternating current boosts even targets only")
				"horizon":
					for _j in 2:
						b._fire(t, first)
					_check(second.chill == 0.0, "gravity field waits for the fourth beam")
					b.take_events()
					b._chill(first, 0.34, 1.35)
					b._fire(t, first)
					_check(b.events[0].get("field", 0.0) == 1.8 and b.events[0].proc
						and first.chill == 0.34 and second.chill == 0.25 and second.slow == 0.9
						and b.enemies[3].chill == 0.0, "local gravity field respects stronger chills")
					b.take_events()
					b._fire(t, second)
					_check(t.volley == 1 and not b.events[0].has("field"), "field cadence resets on target change")
				"solvent":
					b._stun(first, 0.5)
					b._stun(second, 0.5)
					_check(is_equal_approx(first.stun, 0.7) and second.stun == 0.5, "acid extends one actual stun")
					b._stun(first, 1.05)
					_check(is_equal_approx(first.stun, 0.7) and is_equal_approx(first.immunity, 1.28),
						"acid never bypasses stun immunity")
					# A new stun can begin only after both previous timers expire.
					first.stun = 0.0
					first.immunity = 0.0
					b._poison(first, 50.0, 2.4, t.id, 6)
					b._stun(first, 0.5)
					_check(first.stun == 0.5, "a stronger foreign poison replaces the acid bonus")
				"honey", "moonbow", "staccato":
					t.volley = {"honey": 2, "moonbow": 4, "staccato": 3}[code]
					b._fire(t, first)
					_check(first[{"honey": "slow", "moonbow": "fragile", "staccato": "stun"}[code]] > 0.0, code)
				"wax":
					_check(first.chill == 0.20 and first.slow == 1.0, code)
				"dew":
					b._poison(first, 20., 1., 0, 8)
					b._fire(t, first)
					_check(is_equal_approx(first.poison, 1.4), code)
				"firefly", "magnet", "rings":
					var index := 2 if code == "rings" else shot_count - 1
					_check(b.enemies[index][{"firefly": "beacon", "magnet": "push", "rings": "seal"}[code]] > 0., code)
				"sundial":
					b.gold = 1000
					var ally := b.tower(b.build("mortar", Vector2(0, 2), 0))
					ally.idle = false
					ally.cooldown = 1.
					t.volley = 5
					b._fire(t, first)
					_check(is_equal_approx(ally.cooldown, .86), code)
				"snap":
					first.hp = first.max_hp * .3
					var old: float = first.hp
					b._fire(t, first)
					_check(is_equal_approx(old - first.hp, lost * 2.), code)
				"auger":
					_check(is_equal_approx(lost, t.stats.damage * 1.15), code)
				"hammer":
					_check(first.stun == .24 and b.enemies[3].stun == 0., code)
				"quarry":
					_check(first.fragile > 0. and lost > t.stats.damage, code)
				"smelt":
					first.burn = 1.
					b._fire(t, first)
					_check(t.heat == 2, code)
				"verdigris", "orchid":
					var old: float = first.hp
					b._hit(first, 100., "mortar" if code == "verdigris" else "frost", 0, true)
					_check(is_equal_approx(old - first.hp, 130. if code == "verdigris" else 140.), code)
				"rift":
					first.pos = Vector2(3, 0)
					second.pos = Vector2(1, 0)
					b.enemies[2].pos = Vector2(0, 2)
					b.enemies[3].pos = Vector2(-5, 0)
					b.take_events()
					b._fire(t, first)
					_check(not b.events[0].has("echo"), "no rift on near side, boundary or out of range")
					second.pos = Vector2(-1, 0)
					b.enemies[2].pos = Vector2(-1, 2)
					b.take_events()
					b._fire(t, first)
					var victim: Dictionary = b.enemies[2]
					_check(b.events[0].get("echo") == victim.pos and b.events[0].echo_kind == victim.kind and
						b.events[0].proc and is_equal_approx(victim.max_hp - victim.hp, lost * .45) and
						second.hp == second.max_hp, "rift chooses the opposite side's leading enemy once")
					b.gold = 10000
					for level in [2, 3, 4]: b.upgrade(t.id, 1 if level == 4 else 0)
					b.enemies[3].pos = Vector2(-6, 0)
					b.take_events()
					b._fire(t, first)
					_check(not b.events[0].has("echo") and b.events[0].points.size() == 3, "rift excludes direct multishot")
				"parcel":
					var edge := b.enemies[2]
					_check(edge.max_hp - edge.hp > first.max_hp - first.hp, code)
				"draft":
					b._spawn("dash", 2.2)
					var runner := b.enemies[-1]
					b._chill(runner, .44, 1.35)
					b._walk(runner)
					_check(runner.velocity < runner.speed and b._dash_active(runner), "chilled dash")
					runner.seal = 1.
					_check(not b._dash_active(runner), "sealed dash")
					runner.seal = 0.
					b._fire(t, runner)
					_check(runner.push > 0. and runner.seal > 0., code)
				"tailwind":
					b._spawn("shell", b.path_length * .7)
					var late := b.enemies[-1]
					b._fire(t, late)
					_check(is_equal_approx(late.max_hp - late.hp, t.stats.damage * .65 * 1.4), code)
				"searchlight":
					b._fire(t, first)
					_check(first.seal == 0., "searchlight charge")
					b._fire(t, first)
					_check(first.seal > 0., code)
				"postmark":
					b._chill(first, .2, 1.)
					b._fire(t, first)
					_check(first.mark > 0., code)
				"teapot", "hat":
					if code == "hat": b._spawn("bloom", 2.2)
					var victim := first if code == "teapot" else b.enemies[-1]
					victim.shield = 500.
					victim.max_shield = 500.
					b._fire(t, victim)
					var blast: Dictionary = b._impacts.pop_front()
					blast.pos = victim.pos
					b._detonate(blast)
					_check(is_equal_approx(victim.shield, 350. - t.stats.damage * .65 if code == "teapot" else 500. - t.stats.damage * 2.), code)
				"jade_lotus":
					t.volley = 2
					b._fire(t, first)
					_check(first.slow == 2.7, code)
				"gong":
					b._spawn("boss", 2.)
					var boss := b.enemies[-1]
					boss.calls = 1
					boss.act_left = .5
					b._fire(t, boss)
					_check(is_equal_approx(boss.max_hp - boss.hp, t.stats.damage * 2. * 1.25), code)
				"crescent", "deck", "thorn":
					if code == "deck": t.volley = 3
					elif code == "thorn": first.burn = .5
					else: b._chill(first, .15, 1.)
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].splash > 0. and second.hp < second.max_hp, code)
				"brass":
					_check(is_equal_approx(first.max_hp - first.hp, t.stats.damage * 1.2), code)
				"harp", "globe":
					if code == "globe": b._stun(first, .25)
					var old: float = first.hp
					b._fire(t, first)
					_check(old - first.hp > lost, code)
				"riff":
					_check(is_equal_approx(second.max_hp - second.hp, t.stats.damage * .94 * .65), code)
				"chorus":
					t.volley = 7
					b._fire(t, first)
					_check(second.stun > 0. and b.enemies[-1].stun == 0., code)
				"bellows":
					var rate: float = first.poison_rate
					_check(first.poison == 3.6, "bellows sustained tone")
					b._fire(t, first)
					_check(first.poison == 2.4 and first.poison_rate > rate, code)
					b._fire(t, first)
					_check(first.poison == 3.6 and first.poison_rate == rate, "bellows returns to the sustained note")
					b._fire(t, first)
					_check(first.poison == 2.4 and first.poison_rate > rate, "bellows fourth accent")
					b._poison(first, rate * 2., 2., 0, t.skin)
					b._fire(t, first)
					_check(first.poison == 2. and first.poison_rate == rate * 2., "another concertina keeps its stronger poison")
				"spectrum":
					first.shield = 100.
					first.max_shield = 100.
					t.volley = 4
					b._fire(t, first)
					_check(first.shield < 75. and first.shield > 60., code)
				"carrier":
					_check(not shot.has("wing") and second.hp == second.max_hp, "escort cadence")
					t.volley = 3
					b.take_events()
					b._fire(t, first)
					var wing: Dictionary = b.events[0]
					_check(wing.has("wing") and wing.proc and wing.wing == second.pos and second.hp < second.max_hp, code)
				"cluster":
					_check(b._impacts.size() == 1, "one delayed submunition")
					var echo := b._impacts[0]
					_check(echo.echo and echo.branch == 0 and echo.time == .14 and is_equal_approx(echo.damage, t.stats.damage * .4)
						and is_equal_approx(echo.radius, t.stats.radius * .52), code)
				"lance":
					_check(shot_count == 1 and not shot.proc, "piercing rounds reserved")
					t.volley = 2
					b.take_events()
					b._fire(t, first)
					_check(b.events[0].relay == 1 and b.events[0].points.size() == 3
						and is_equal_approx(second.max_hp - second.hp, lost * .7), code)
				"siege":
					var hit: float = first.max_hp - first.hp
					b._fire(t, first)
					var shell: Dictionary = b._impacts.pop_front()
					shell.pos = Vector2(-2., 0.)
					first.pos = shell.pos
					var old: float = first.hp
					b._detonate(shell)
					_check(is_equal_approx(old - first.hp, hit * 2.), code)
					b._locate(first)
				"rimebone":
					_check(is_equal_approx(first.stun, .30) and b.enemies[-1].stun == 0., code)
				"singularity":
					for i in b.enemies.size():
						var e := b.enemies[i]
						e.pos = first.pos + Vector2(float(i) * t.stats.radius * 1.2, 0.)
						e.push = 0.
						e.push_lock = 0.
					b.take_events()
					b._fire(t, first)
					var length: int = b.events[0].points.size()
					_check(length == mini(4, t.stats.targets) and b.enemies[length-1].push == .09, code)
					for e in b.enemies: b._locate(e)
				"dyson":
					t.volley = 5
					b.take_events()
					b._fire(t, first)
					_check(shot.splash == 0. and b.events[0].splash == 1.92 and second.hp < second.max_hp, code)
				"voidgate":
					_check(first.poison > 0. and first.push == 0., "vortex primes first")
					b._fire(t, first)
					_check(first.push == .23 and first.push_lock == 1.75, code)
				_:
					_check(false, "untested trait " + code)
			b._compact()
			var loaded := Battle.new()
			loaded._roster = b._roster
			_check(loaded.restore(_json(b.snapshot()), route), "trait restore " + code)
			_check(_equivalent(b.snapshot(), loaded.snapshot()), "trait snapshot equality " + code)


func _sold_frontier() -> void:
	var b := Battle.new()
	b.setup(route, 0, 11)
	b.gold = 3000
	var barrel := b.build("mortar", Vector2.ZERO, 13)
	var thorns := b.build("bloom", Vector2(2., 2.), 12)
	b.wave = 19
	b.start_wave()
	b._spawn("shell", 2.)
	var victim := b.enemies[0]
	b._fire(b.tower(barrel), victim)
	b._fire(b.tower(thorns), victim)
	b.sell(barrel)
	b.sell(thorns)
	_check(b._impacts.size() == 1 and victim.poison_skin == 12, "sold projectile and poison")
	var saved := _json(b.snapshot())
	var replay := Battle.new()
	_check(replay.restore(saved, route), "sold frontier checkpoint")
	_check(replay.enemies[0].poison_skin == 12 and replay._impacts[0].skin == 13, "sold sources survived")
	saved.erase("defenders")
	_reject(replay, saved, "old build cannot contain frontier sources")
	b.step(.65)
	replay.step(.65)
	_check(_equivalent(b.snapshot(), replay.snapshot()), "deterministic sold projectile and poison")
	b.setup(route)
	b.gold = 100_000
	_full(b, "mortar", Vector2.ZERO, 2, 14)
	b.wave = 19
	b.start_wave()
	b._spawn("shell", 2.)
	b._fire(b.towers[0], b.enemies[0])
	b.sell(b.towers[0].id)
	var salvo: Dictionary = b._impacts.pop_front()
	b._detonate(salvo)
	_check(b._impacts.size() == 2, "independent concussion and submunition")
	var checkpoint := _json(b.snapshot())
	_check(replay.restore(checkpoint, route), "restore paired echoes after sale")
	checkpoint.defenders = 14
	_reject(replay, checkpoint, "legacy roster cannot request new ordnance")
	b.step(.35)
	replay.step(.35)
	_check(b._impacts.is_empty() and _equivalent(b.snapshot(), replay.snapshot()), "no recursive explosion")


func _festival_combos() -> void:
	for branch in [1, 2]:
		var b := Battle.new()
		b._setup(route, 0, 0, 7)
		b.gold = 100_000
		_full(b, "sun", Vector2(2, -2), branch, 6)
		_full(b, "bolt", Vector2(4, -2), 1, 6)
		_full(b, "arc", Vector2(0, -2), 1, 6)
		b.wave = 19
		b.start_wave()
		b._spawn("boss", 2.8)
		for i in 3:
			b._spawn("shell", 3.2 + 0.40 * i)
		b.take_events()
		var dragon: Dictionary = b.towers[0]
		var primary: Dictionary = b.enemies[0]
		primary.pos = Vector2(2, 2)
		for i in range(1, 4):
			b.enemies[i].pos = Vector2(2, i - 2)
		b._fire(dragon, primary)
		b._fire(dragon, primary)
		_check(not b.events[0].has("umbra") and b.events[0].points.size() == dragon.stats.targets,
			"no early eclipse in either branch")
		b.take_events()
		b._fire(dragon, primary)
		var points: Array = b.events[0].points
		var burns: Array = b.events[0].get("umbra", [])
		_check(burns.size() == (2 if branch == 1 else 1) and burns.all(func(p): return p not in points),
			"dragon burns up to two distinct enemies and excludes all main rays")
		b.take_events()
		b._fire(dragon, b.enemies[1])
		_check(dragon.heat == 0 and not b.events[0].has("umbra"), "new target drops eclipse")
		for e in b.enemies: b._locate(e)
		# A weak conductive bubble must not replace a stronger foreign toxin.
		b._poison(primary, 80.0, 2.4, 0, 4)
		_check(not b._poison(primary, 25.0, 2.4, 0, 6), "weak bubble cannot overwrite poison")
		b.take_events()
		var musician: Dictionary = b.towers[2]
		var hp: float = primary.hp
		b._fire(musician, primary)
		_check(not b.events[0].get("charged", false) and is_equal_approx(hp - primary.hp, musician.stats.damage),
			"no phantom conductivity on a stronger unrelated poison")
		# Three lethal projectiles are a single volley, never three stacked reloads.
		var solar: Dictionary = b.towers[1]
		solar.cooldown = solar.stats.interval
		for i in range(1, 4):
			b.enemies[i].hp = 1.0
		b.take_events()
		b._fire(solar, b.enemies[3])
		_check(solar.kills == 3 and b.events[0].proc and is_equal_approx(solar.cooldown, solar.stats.interval * .5),
			"solar triple kill awards one half reload")


func _equivalent(a, b) -> bool:
	# Godot JSON parsing may round the last digit of timers. Require exact integer,
	# enum and vector equality, with <1 ns tolerance on scalar floating point.
	if typeof(a) != typeof(b):
		return false
	if a == b:
		return true
	if a is float:
		return absf(a - b) < 1e-9
	if a is Dictionary or a is Array:
		if a.size() != b.size():
			return false
		for key in (a.keys() if a is Dictionary else range(a.size())):
			if a is Dictionary and not b.has(key):
				return false
			if not _equivalent(a[key], b[key]):
				return false
		return true
	return false


func _reject(b, invalid: Dictionary, label: String) -> void:
	var before: Dictionary = b.snapshot()
	_check(not b.restore(invalid, route), "malformed " + label)
	_check(b.snapshot() == before, "transactional " + label)


func _save_replay() -> void:
	var b := Battle.new()
	b.setup(route, 1, 1)
	var loaded := Battle.new()
	_check(loaded.restore(_json(b.snapshot()), route), "new game snapshot")
	b.gold = 100_000
	for i in KINDS.size():
		_full(b, KINDS[i], Vector2(1.0 + i * 2, 2.0), 1 + i % 2, i % Battle.SKIN_COUNT)
	b.wave = 19
	b.start_wave()
	b.step(0.287)
	_check(b.cast(Vector2(1.0, 0.0)), "skill pending")
	b.take_events()
	var save := _json(b.snapshot())
	_check(loaded.restore(save, route), "active snapshot")
	_check(_equivalent(b.snapshot(), loaded.snapshot()), "active snapshot equivalence")
	_check(loaded.take_events().is_empty(), "no duplicate events on resume")
	_check(not loaded.restore(save, PackedVector2Array([Vector2.ZERO, Vector2.ONE])), "layout mismatch")
	for pair in [["phase", "broken"], ["version", 999], ["roster", 2.5], ["gold", -1], ["gold", NAN], ["wave", 1.25], ["_clock", {}], ["towers", null], ["spawned", 9999]]:
		var invalid := save.duplicate(true)
		invalid[pair[0]] = pair[1]
		_reject(loaded, invalid, pair[0])
	for edit in [["towers", "skin", -1], ["towers", "pos", ["bad", 0]], ["towers", "branch", 0], ["enemies", "hp", -1], ["enemies", "kind", "unknown"], ["enemies", "side", 0], ["enemies", "lane", -0.9], ["impacts", "time", 0.0]]:
		var invalid := save.duplicate(true)
		invalid[edit[0]][0][edit[1]] = edit[2]
		_reject(loaded, invalid, edit[1])
	var duplicate := save.duplicate(true)
	duplicate.towers.append(duplicate.towers[0])
	_reject(loaded, duplicate, "duplicate id")
	var absent := save.duplicate(true)
	absent._enemy_counter += 1
	absent.towers[0].target = absent._enemy_counter
	_reject(loaded, absent, "missing target")
	var future := save.duplicate(true)
	future._enemy_counter += 1
	future.spawned += 1
	_reject(loaded, future, "formation ahead of its clock")
	var mismatch := save.duplicate(true)
	mismatch.impacts[0].kind = "mortar"
	mismatch.impacts[0].tower = mismatch.towers[0].id
	_reject(loaded, mismatch, "projectile from the wrong tower")
	var wrong_skin := save.duplicate(true)
	wrong_skin.enemies[0].skin = (int(wrong_skin.enemies[0].skin) + 1) % Battle.SKIN_COUNT
	_reject(loaded, wrong_skin, "visitor from wrong formation")
	var early := Battle.new()
	early.setup(route, 0, 1)
	early.wave = 1
	early.start_wave()
	early.step(2.0)
	var old := _json(early.snapshot())
	old.version = 1
	old.erase("roster")
	old.erase("defenders")
	old.erase("boss_roster")
	for e in old.enemies:
		e.erase("side")
		e.skin = Battle.Waves.skin(e.kind, 2, 1, e.ordinal, 3)
	var migrated := Battle.new()
	_check(migrated.restore(old, route), "early roster migration")
	var expected_early := early.snapshot()
	expected_early.boss_roster = 0
	_check(_equivalent(migrated.snapshot(), expected_early), "old visitors keep combat state")
	# Version 2 already stored passing lanes. Book, clock and train saves
	# used three and then four worlds. Never rebuild or reprice their towers.
	for map_id in Battle.MAP_COUNT:
		for edition in [3, 4, 6, 7]:
			var stage := Battle.new()
			stage._setup(route, 1, map_id, edition)
			stage.wave = 19
			stage.start_wave()
			stage.step(5.0)
			stage.step(5.0)
			stage.step(3.0)
			var buy := stage.build("mortar", Vector2(1, 2), edition - 1)
			_check(buy == 1 and stage.upgrade(buy), "legacy purchases")
			# One tick to acquire a target, then the 0.24 second wind-up.
			stage.step(0.30)
			_check(stage.cast(Vector2(4.0, 0.0)), "legacy suspended meteor")
			var legacy := _json(stage.snapshot())
			var expected := stage.snapshot()
			var has_leader := false
			for enemy in expected.enemies:
				enemy.skin = Battle.Waves.skin(enemy.kind, 20, map_id, enemy.ordinal, 8)
				if enemy.kind == "boss":
					has_leader = true
			expected.roster = 8
			expected.defenders = Battle.TOWER_COUNT
			_check(has_leader and expected.impacts.size() == 2, "migration includes leader, shell and spell")
			migrated._roster = 8
			_check(migrated.restore(legacy, route), "earlier three-, four-, six- or seven-world checkpoint")
			_check(_equivalent(migrated.snapshot(), expected), "only update visitor skins and catalog")
			_check(migrated.take_events().is_empty(), "no repeat purchase or spell on migration")
			var bad := legacy.duplicate(true)
			bad.enemies[0].skin = edition
			_reject(migrated, bad, "unannounced legacy visitor")
			bad = legacy.duplicate(true)
			bad.towers[0].skin = edition
			_reject(migrated, bad, "guardian newer than source catalog")
			bad = legacy.duplicate(true)
			bad.impacts[-1].skin = edition
			_reject(migrated, bad, "projectile newer than source catalog")
			bad = legacy.duplicate(true)
			bad.roster = 5
			_reject(migrated, bad, "unreleased catalog")
			for _j in 14:
				stage.step(0.25)
				migrated.step(0.25)
				_check(stage.gold == migrated.gold and stage.kills == migrated.kills and stage.lives == migrated.lives
					and stage.enemies.size() == migrated.enemies.size() and stage.skill_cd == migrated.skill_cd,
					"legacy economy, damage and clock continue")
			# Reuse the same object for a live restart. Neither an earlier
			# loaded save nor a test-only catalog can leak into a new game.
			migrated.setup(route, 0, map_id)
			_check(migrated._roster == Battle.SKIN_COUNT and migrated.home_skin == Battle.default_skin(map_id)
				and migrated.gold == Battle.COINS[0] and migrated.wave == 0 and migrated.towers.is_empty(),
				"new game restores live catalog and initial state")
			for skin in Battle.TOWER_COUNT:
				for kind in KINDS:
					if not Battle.Arsenal.TRAITS[skin].has(kind):
						_check(not migrated.build(kind, Vector2(2., 2.), skin), "no phantom purchase")
						continue
					var id := migrated.build(kind, Vector2(2.0, 2.0), skin)
					_check(id > 0 and migrated.tower(id).skin == skin and migrated.sell(id)
						and migrated.gold == Battle.COINS[0], "fresh catalog purchase after restore")
	for _i in 50:
		b.step(0.5)
		for _j in 30:
			loaded.step(1.0 / 60.0)
		_check(b.take_events() == loaded.take_events(), "partition-independent event replay")
	_check(_equivalent(b.snapshot(), loaded.snapshot()), "partition-independent snapshot")


func _outcomes() -> void:
	var b := Battle.new()
	b.setup(route)
	for _wave in 3:
		if not b.start_wave():
			break
		for _i in 20:
			b.step(5.0)
			if b.phase != "active":
				break
	_check(b.phase == "defeat" and b.lives == 0 and not b.continue_endless(), "empty defence loses")
	_check(not b.start_wave() and not b.cast(Vector2.ZERO) and not b.build("arc", Vector2.ONE), "terminal lock")
	_check(b.restore(_json(b.snapshot()), route) and b.phase == "defeat", "restore terminal loss")
	b.setup(route)
	b.wave = 19
	b.gold = 100_000
	for i in 14:
		_full(b, KINDS[i % KINDS.size()], Vector2(1.0 + i * 2, 2.0), 1 + i % 2)
	b.start_wave()
	for _i in 30:
		b.step(5.0)
		if b.phase != "active":
			break
	_check(b.phase == "victory" and not b.start_wave(), "victory boundary")
	_check(b.restore(_json(b.snapshot()), route) and b.phase == "victory", "restore victory")
	_check(b.continue_endless() and not b.continue_endless() and b.phase == "ready", "endless transition")
	_check(b.start_wave() and b.wave == 21 and b.endless, "wave 21")
	b.step(1.317)
	_check(b.restore(_json(b.snapshot()), route) and b.endless, "restore endless")
