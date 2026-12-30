extends SceneTree
## Find shots worth inspecting in the rendered combat lab, using live events only.
## godot --headless --path game --script res://sim/panorama_test.gd -- 0 20
## Optional user args: mix, lineup=002131, crowd.

const Battle := preload("res://sim/battle.gd")
const Layout := preload("res://world/layout.gd")
const Strategy := preload("res://sim/strategy.gd")
var sim := Battle.new()
var recent := {}
var best := {}
var best_boss := {}
var farthest := 0.0
var peak := 0
var first := -1
var peak_guns := 0
var observations := 0
var close := 0
var severe := 0
var last_side := {}
var switches := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var map_id := int(args[0]) if not args.is_empty() else 0
	var wave := int(args[1]) if args.size() > 1 else 0
	if map_id < 0 or map_id >= mini(Layout.MAP_COUNT, Battle.MAP_COUNT) or wave < 0:
		push_error("Invalid island or wave")
		quit(1)
		return
	var land := Layout.new(map_id)
	var pilot := Strategy.new(land, "panorama")
	pilot.mix_skins = args.has("mix")
	for arg in args:
		if arg.begins_with("lineup=") and not pilot.use_lineup(arg.get_slice("=", 1)):
			push_error("Invalid lineup")
			quit(1)
			return
	var spacing := args.has("crowd")
	sim.setup(land.path, 0, map_id)
	print("Map ", map_id)
	for n in range(1, maxi(20, wave) + 1):
		if sim.phase == "victory":
			sim.continue_endless()
		if not pilot.begin(sim):
			break
		if n == 1:
			print("sites: ", pilot.panorama)
		sim.take_events()
		recent.clear()
		best.clear()
		best_boss.clear()
		farthest = 0.0
		peak = 0
		first = -1
		peak_guns = 0
		var inspect := wave == 0 or n == wave
		for i in 4000:
			if sim.phase != "active":
				break
			pilot.fight(sim)
			sim.step(1.0 / 30.0 if inspect else 0.105)
			var batch := sim.take_events()
			if inspect:
				_frame(i, batch)
				if spacing and n >= 14 and i % 6 == 0:
					_crowd()
		if inspect:
			print("W%02d hp%02d first %.2f peak %d reach %.0f%% guns %d | %s | %s" % [
				n, sim.lives, first / 30.0, peak, farthest * 100.0, peak_guns, _desc(best), _desc(best_boss)])
		if n == wave:
			break
	if observations > 0:
		print("Crowd W14+ %d observations, within 0.70 m %.2f%%, within 0.35 m %.2f%%" % [
			observations, close * 100.0 / observations, severe * 100.0 / observations])
		print("%.2f track changes per enemy, %.2f per enemy-second" % [
			float(switches) / last_side.size(), switches * 5.0 / observations])
	print(sim.phase, " ", sim.wave, " HP ", sim.lives, " total time ", snappedf(sim.elapsed, 0.1))
	quit(1 if sim.phase == "defeat" else 0)


func _crowd() -> void:
	# Sample centre-to-centre distance. This flags possible overlaps for
	# visual inspection. Includes airborne units at the same x/z coordinate.
	for e in sim.enemies:
		if e.side != last_side.get(e.id, e.side):
			switches += 1
		last_side[e.id] = e.side
		var nearest := INF
		for other in sim.enemies:
			if other.id != e.id:
				nearest = minf(nearest, e.pos.distance_squared_to(other.pos))
		observations += 1
		close += int(nearest < 0.70 * 0.70)
		severe += int(nearest < 0.35 * 0.35)


func _desc(sample: Dictionary) -> String:
	if sample.is_empty():
		return ""
	return "F%04d %5.2fs %dFX spread%.1fm n%d front%.0f%% boss%.0f%%" % [
		sample.frame, sample.frame / 30.0, sample.fx, sample.span, sample.count,
		sample.progress * 100.0, sample.boss * 100.0]


func _frame(i: int, batch: Array[Dictionary]) -> void:
	for e in batch:
		if e.type == "shot" or e.type == "impact":
			if first < 0:
				first = i
			var expiry := 10 if e.kind in ["mortar", "skill", "frost"] else 5
			var left: float = e.pos.x
			var right: float = e.pos.x
			for p in e.get("points", []):
				left = minf(left, p.x)
				right = maxf(right, p.x)
			recent[e.tower] = [i + expiry, left, right]
	var span_start := INF
	var span_end := -INF
	var active := 0
	for row in recent.values():
		if row[0] >= i:
			active += 1
			span_start = minf(span_start, row[1])
			span_end = maxf(span_end, row[2])
	var progress := 0.0
	var boss := 0.0
	for foe in sim.enemies:
		progress = maxf(foe.dist / sim.path_length, progress)
		if foe.kind == "boss":
			boss = foe.dist / sim.path_length
	farthest = maxf(farthest, progress)
	peak = maxi(peak, sim.enemies.size())
	peak_guns = maxi(peak_guns, active)
	if i >= 1350 or active == 0:
		return
	var span := span_end - span_start
	var score := span + active * 3.0 + mini(40, sim.enemies.size()) * 0.15 + progress * 6.0
	var row := {"score": score, "frame": i, "fx": active, "count": sim.enemies.size(),
		"span": span, "progress": progress, "boss": boss}
	if best.is_empty() or score > best.score:
		best = row
	if boss > 0.16 and (best_boss.is_empty() or score > best_boss.score):
		best_boss = row
