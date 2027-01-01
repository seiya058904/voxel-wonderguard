extends SceneTree
## Same six sites, same income rules, no active spells by default. Compare how players
## spend, when they see key upgrades, and what the different branches earn.
## godot --headless --path game --script res://sim/growth_test.gd -- 0 1 002131
## Append swap=7 to compare the base squad to each one-slot change to 7.
## For a full leave-one-out comparison use swap=01234567 and one plan.
## slot=2 limits swaps to frost. one-cast tries one meteor on the last wave.

const Battle := preload("res://sim/battle.gd")
const Layout := preload("res://world/layout.gd")
const Strategy := preload("res://sim/strategy.gd")
const KINDS := ["bolt", "arc", "mortar", "frost", "sun", "bloom"]
# A branch digit follows the purchase order above, not the shop order.
const PLANS := {
	"standard": ["111111", false, ""],
	"break": ["211111", false, ""],
	"focus": ["211111", true, ""],
	"early": ["211111", true, "bolt"],
	"mark": ["211112", true, ""],
	"harvest": ["211112", true, "bloom"],
	"fragile": ["211212", true, ""],
	"control": ["222111", true, ""],
	"shock": ["221111", true, ""],
	"shatter": ["211211", true, ""],
}

var profile := "standard"
var land: Layout
var pilot: Strategy
var level_start := 0
var level_end := 0
var broken := ""
var one_cast := false


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var map_id := int(args[0]) if not args.is_empty() else 0
	var mode := int(args[1]) if args.size() >= 2 else 0
	var lineup := args[2] if args.size() >= 3 else Battle.RECOMMENDED_LINEUP
	if map_id < 0 or map_id >= mini(Battle.MAP_COUNT, Layout.MAP_COUNT) or mode not in [0, 1, 2]:
		push_error("Invalid map or difficulty")
		quit(1)
		return
	land = Layout.new(map_id)
	pilot = Strategy.new(land, "six")
	if pilot.spread.size() < KINDS.size() or not pilot.use_lineup(lineup):
		push_error("Insufficient sites or invalid roster")
		quit(1)
		return
	print("Growth map %d D%d lineup %s" % [map_id, mode, lineup])
	var requested_plans := []
	var variants := [lineup]
	var only_slot := -1
	for requested in args.slice(3):
		if requested.begins_with("slot="):
			var token := requested.substr(5)
			if not token.is_valid_int() or int(token) < 0 or int(token) >= lineup.length():
				push_error("Invalid slot %s" % token)
				quit(1)
				return
			only_slot = int(token)
	for requested in args.slice(3):
		if requested == "one-cast":
			one_cast = true
		elif requested.begins_with("slot="):
			continue
		elif requested.begins_with("swap="):
			for digit in requested.substr(5):
				var family := "0123456789ABCDEF".find(digit.to_upper())
				if family < 0 or family >= Battle.TOWER_COUNT:
					push_error("Unavailable swap skin %s" % digit)
					quit(1)
					return
				for slot in lineup.length():
					if only_slot >= 0 and slot != only_slot:
						continue
					var code := lineup.left(slot) + digit + lineup.substr(slot + 1)
					if not variants.has(code):
						variants.append(code)
		elif PLANS.has(requested):
			requested_plans.append(requested)
		else:
			push_error("Unknown plan %s" % requested)
			quit(1)
			return
	for name in PLANS:
		if not requested_plans.is_empty() and not requested_plans.has(name):
			continue
		profile = name
		for code in variants:
			if not pilot.use_lineup(code):
				push_error("Invalid lineup " + code)
				quit(1)
				return
			_play(mode, code if variants.size() > 1 else "")
			if not broken.is_empty():
				push_error("%s: %s" % [profile, broken])
				quit(1)
				return
	quit()


func _level(b: Battle, unit: Dictionary, wave: int) -> bool:
	var rank: int = unit.level + 1
	var branch: int = int(PLANS[profile][0][KINDS.find(unit.kind)]) if rank == 4 else 0
	var price: int = b.info(unit.kind, rank, branch, unit.skin).price
	if b.gold < price:
		return false
	if not b.upgrade(unit.id, branch):
		broken = "paid upgrade failed"
		return false
	if branch != 0:
		if level_start == 0:
			level_start = wave
		level_end = wave
	return true


func _buy(b: Battle, i: int) -> bool:
	var kind: String = KINDS[i]
	var skin: int = pilot.lineup[kind]
	var p := pilot.spread[i]
	if b.gold < b.info(kind, 1, 0, skin).price:
		return false
	if not land.can_build(p) or not b.can_place(p):
		broken = "illegal site"
		return false
	var id := b.build(kind, p, skin)
	if id == 0:
		broken = "purchase failed"
		return false
	if PLANS[profile][1] and kind in ["sun", "bolt"] and not b.set_priority(id, 1):
		broken = "cannot set priority"
		return false
	return true


func _prepare(b: Battle, wave: int) -> void:
	var turns := 3 if wave == 1 else 2
	var order := [0, 1, 2, 3, 4, 5]
	var rush: String = PLANS[profile][2]
	if rush == "bloom":
		# Keep each weapon at its original site, only change the buy order.
		order = [0, 5, 1, 2, 3, 4]
	while turns > 0 and broken.is_empty():
		if not rush.is_empty() and b.towers.size() >= 2:
			var focus: Dictionary = b.towers[0 if rush == "bolt" else 1]
			if focus.level < 4:
				if not _level(b, focus, wave):
					return
				turns -= 1
				continue
		if b.towers.size() < mini(KINDS.size(), wave + 1) and _buy(b, order[b.towers.size()]):
			turns -= 1
			continue
		var bought := false
		for rank in range(1, 4):
			for t in b.towers:
				if t.level == rank and _level(b, t, wave):
					bought = true
					break
			if bought:
				break
		if not bought:
			break
		turns -= 1


func _play(mode: int, swap: String) -> void:
	var b := Battle.new()
	b.setup(land.path, mode, land.map_id)
	level_start = 0
	level_end = 0
	var leak := 0
	var procs := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	var final_distance := 0.0
	var cast_once := false
	var paid := 0
	for n in range(1, b.FINAL_WAVE + 1):
		_prepare(b, n)
		if not broken.is_empty():
			return
		if b.towers.is_empty() or not b.start_wave():
			broken = "could not start wave %d" % n
			return
		var start := b.elapsed
		while b.phase == "active" and b.elapsed - start < 150.0:
			b.step(0.1)
			if n == 20:
				for e in b.enemies:
					if e.kind == "boss":
						final_distance = maxf(final_distance, e.dist / b.path_length)
						break
				# A single late rescue. Use the first group that passes half
				# the road, so the player keeps the same aim rule everywhere.
				if one_cast and not cast_once:
					for e in b.enemies:
						if e.kind != "boss" and e.dist >= b.path_length * 0.50 and b.enemies.size() >= 8:
							cast_once = b.cast(e.pos + e.dir * e.velocity * b.SKILL_DELAY)
							break
			for event in b.take_events():
				if event.type == "leak" and not leak:
					leak = n
				elif event.type == "impact" and event.get("drum", false):
					procs[1] += 1
				elif event.type == "impact" and event.get("dense", false):
					procs[6] += 1
				elif event.type == "shot":
					if event.get("charged", false):
						procs[4] += 1
					if event.proc:
						match event.trait:
							"solar": procs[0] += 1
							"jazz": procs[2] += 1
							"umbra": procs[3] += 1
							"flywheel": procs[5] += 1
							"thermal": procs[7] += 1
							"bipolar": procs[8] += 1
							"horizon": procs[9] += 1
		if b.phase == "active":
			broken = "wave timeout"
			return
		if b.phase != "ready":
			break
	var maxed := 0
	for tower in b.towers:
		paid += tower.spent
		maxed += int(tower.level == 4)
	if b.phase == "victory" and (maxed != 6 or level_start <= 0):
		broken = "victory without six complete branches"
		return
	var prefix := swap + " " if not swap.is_empty() else ""
	print("%s%9s W%02d hp%02d leak%02d first%02d full%02d  earned%5d   %5.1fs   %d kills   proc%s  boss%04.1f cast%d" % [
		prefix, profile, b.wave, b.lives, leak, level_start, level_end if maxed == 6 else 0,
		paid + b.gold - b.COINS[mode], b.elapsed, b.kills, procs, final_distance * 100.0, int(cast_once)])
