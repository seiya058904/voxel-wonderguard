extends SceneTree
## Campaign play on the production layout, spending only what players earn.
## Run with godot --headless --path game --script res://sim/balance_test.gd
## Optional user args: -- --map=1 --all --details --endless=35 --stress --resume --tempo
## --lineup=002131 selects skins for bolt, mortar, frost, arc, sun and bloom.
## --shop compares the same strategy using three proposed store lineups.
## --placements=12 repeats both passive plans at random legal sites.
## --roles compares single-family standard defences and passive mixed progression.
## --candidates compares new guests with each other in a six-world catalog.
## Add --aim-only to --candidates or --shop to isolate priority changes.
## --six-worlds enables that catalog in this headless script only.
## --synthetic runs a separate deliberately overfunded wave 100 test.
## --orders follows the panorama camera plan through W20 at normal income.
## Add --standard for difficulty 1. Time zero is the start of W20.

const Battle := preload("res://sim/battle.gd")
const Layout := preload("res://world/layout.gd")
const Strategy := preload("res://sim/strategy.gd")
var layout: RefCounted
var bot: RefCounted
var details := false
var roles := false
var aim_only := false
var roster := Battle.SKIN_COUNT
var depth := 20
var failures := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--six-worlds") or args.has("--candidates"):
		roster = 6
	details = args.has("--details")
	var map_id := 0
	var lineup := ""
	var placements := 0
	for arg in args:
		if arg.begins_with("--map="):
			map_id = arg.get_slice("=", 1).to_int()
		elif arg.begins_with("--endless="):
			depth = clampi(arg.get_slice("=", 1).to_int(), 20, 120)
		elif arg.begins_with("--lineup="):
			lineup = arg.get_slice("=", 1)
		elif arg.begins_with("--placements="):
			placements = clampi(arg.get_slice("=", 1).to_int(), 1, 100)
	if map_id < 0 or map_id >= mini(Layout.MAP_COUNT, Battle.MAP_COUNT):
		push_error("Island %d is unavailable" % map_id)
		quit(1)
		return
	layout = Layout.new(map_id)
	bot = Strategy.new(layout)
	print("Map %d | route %.2f m | %d spread / %d high coverage sites" % [
		map_id, layout.length, bot.spread.size(), bot.bends.size()])
	if details:
		print("Spread: ", bot.spread)
		print("Bends: ", bot.bends)
		print("Opening: ", bot.opening)
	if not lineup.is_empty() and not _lineup(lineup):
		push_error("Invalid lineup")
		quit(1)
		return
	if placements > 0:
		_placements(placements)
	elif args.has("--roles"):
		roles = true
		if lineup.is_empty() and not _lineup(Battle.RECOMMENDED_LINEUP):
			quit(1)
			return
		depth = Battle.FINAL_WAVE
		for kind in Battle.Arsenal.TOWERS:
			_campaign(kind, 1)
		# Keep buying from the same roster until every spot is upgraded.
		# No active skills, retargeting, extra income or new endless sites.
		depth = 60
		for plan in ["six", "mixed"]:
			_campaign(plan, 0, true)
	elif args.has("--shop") or args.has("--candidates"):
		aim_only = args.has("--aim-only")
		var compare := [Battle.RECOMMENDED_LINEUP, "002121", "002123"]
		if args.has("--candidates"):
			compare = ["444444", "555555", "454545", "545454", "415032", "502143"]
		for choice in compare:
			if not _lineup(choice):
				failures += 1
				continue
			if aim_only:
				_campaign("guided", 1)
				continue
			_campaign("six", 0, true)
			_campaign("mixed", 1)
			_campaign("guided", 1, true)
			_campaign("tactical", 2, true)
	elif args.has("--stress") or args.has("--synthetic"):
		_stress(args.has("--synthetic"))
	elif args.has("--resume"):
		_resume()
	elif args.has("--orders"):
		_orders(1 if args.has("--standard") else 0)
	elif args.has("--tempo"):
		for mode in ["showcase", "mixed", "tactical"]:
			_tempo(mode)
	elif args.has("--tactical"):
		_campaign("tactical", 2, true)
	elif args.has("--showcase"):
		_campaign("showcase", 0, true)
	else:
		_campaign("showcase", 0, true)
		_campaign("mixed", 0, true)
		_campaign("six", 0, true)
		_campaign("mixed", 1)
		_campaign("guided", 1, true)
		_campaign("tactical", 1, true)
		_campaign("tactical", 2, true)
		_campaign("pair", 0)
		if args.has("--all"):
			_campaign("mixed", 2)
			_campaign("guided", 2)
			_campaign("six", 1)
			_campaign("tactical", 0)
			for kind in Battle.Arsenal.TOWERS:
				_campaign(kind, 1)
	quit(1 if failures else 0)


func _lineup(code: String) -> bool:
	if not bot.use_lineup(code, roster):
		return false
	print("Shop: ", code)
	return true


func _battle() -> Battle:
	var sim := Battle.new()
	sim._roster = roster
	return sim


func _orders(difficulty: int) -> void:
	# Match qa/framing.gd. Strategy uses only build, upgrade, priority and cast.
	var sim := _battle()
	sim._setup(layout.path, difficulty, layout.map_id, roster)
	bot.mode = "panorama"
	bot.mix_skins = false
	for n in range(1, Battle.FINAL_WAVE + 1):
		if not bot.begin(sim):
			print("Panorama D%d ended at W%d with %d lives" % [difficulty, sim.wave, sim.lives])
			return
		var start := sim.elapsed
		var finale := n == Battle.FINAL_WAVE
		while sim.phase == "active" and sim.elapsed - start < 180.0:
			bot.fight(sim)
			sim.step(Battle.TICK if finale else 0.10)
			var events := sim.take_events()
			if not finale:
				continue
			for ev in events:
				if ev.type in ["spawn", "pulse"] and ev.kind == "boss":
					print("D%d W20 %s %d %.3fs at %s recipients=%d lives=%d" % [
						difficulty, ev.type, ev.skin, sim.elapsed - start, ev.pos, ev.get("targets", []).size(), sim.lives])
				if ev.get("breaker", false):
					print("D%d W20 short at %.3fs" % [difficulty, sim.elapsed - start])
	print("Panorama D%d %s W%d with %d lives" % [difficulty, sim.phase, sim.wave, sim.lives])


func _placements(samples: int) -> void:
	# Same shop, upgrade order and map. Isolate placement sensitivity by
	# ignoring all path-coverage scores. This is not a human playtest.
	depth = Battle.FINAL_WAVE
	var cells: Array[Vector2] = []
	for ix in range(-30, 31):
		for iz in range(-18, 19):
			var p := Vector2(ix, iz) * 0.5
			if layout.can_build(p):
				cells.append(p)
	var rng := RandomNumberGenerator.new()
	var scores := {"six": [], "mixed": []}
	for sample in samples:
		rng.seed = 470200 + sample
		var available := cells.duplicate()
		bot.spread.clear()
		while not available.is_empty() and bot.spread.size() < 12:
			var index := rng.randi_range(0, available.size() - 1)
			var pick: Vector2 = available[index]
			available[index] = available[-1]
			available.pop_back()
			var clear := true
			for other in bot.spread:
				if other.distance_squared_to(pick) < Battle.MIN_SPACING * Battle.MIN_SPACING:
					clear = false
					break
			if clear:
				bot.spread.append(pick)
		if bot.spread.size() < 12:
			push_error("Not enough legal sites for placement %d" % sample)
			failures += 1
			return
		for plan in scores:
			var result := _campaign(plan, 0, false, true)
			scores[plan].append(result.lives)
			if result.phase != "victory":
				print("  %s seed %d fell W%d, first leak W%d, sites %s" % [
					plan, 470200 + sample, result.wave, result.leak, bot.spread.slice(0, result.towers)])
	for plan in scores:
		var lives: Array = scores[plan]
		lives.sort()
		print("Random sites %s D0 %d/%d victories, %d full, HP min %d median %.1f" % [
			plan, samples - lives.count(0), samples, lives.count(Battle.LIVES[0]), lives[0],
			0.5 * (lives[floori(samples / 2.0)] + lives[floori((samples - 1) / 2.0)])])


func _tempo(mode: String) -> void:
	var sim := _battle()
	sim._setup(layout.path, 0, layout.map_id, roster)
	bot.mode = mode
	bot.mix_skins = mode == "showcase"
	for n in range(1, 6):
		bot.begin(sim)
		var start := sim.elapsed
		var first := -1.0
		var last := 0.0
		var gap := 0.0
		var shots := 0
		while sim.phase == "active" and sim.elapsed < start + 120.0:
			bot.fight(sim)
			sim.step(sim.TICK)
			for event in sim.take_events():
				if event.type in ["shot", "cast"]:
					var time := sim.elapsed - start
					if first == -1.0:
						first = time
					else:
						gap = maxf(gap, time - last)
					last = time
					shots += 1
		print("%8s W%d %5.2fs  first %4.2fs  max gap %4.2fs  tail %4.2fs  shots %3d" % [
			mode, n, sim.elapsed - start, first, gap, sim.elapsed - start - last, shots])
		if sim.phase != "ready" or shots == 0:
			failures += 1


func _campaign(plan: String, difficulty: int, must_win: bool = false, quiet: bool = false) -> Dictionary:
	var sim := _battle()
	sim._setup(layout.path, difficulty, layout.map_id, roster)
	bot.mode = plan
	bot.mix_skins = plan == "showcase"
	var run := Time.get_ticks_usec()
	var peak := 0
	var victory := false
	var first_leak := 0
	var total_events := 0
	var first_branch := 0
	var full_roster := 0
	var campaign_lives := 0
	for n in range(1, depth + 1):
		if not bot.begin(sim):
			break
		if roles and full_roster == 0:
			var upgraded := 0
			for tower in sim.towers:
				upgraded += int(tower.level == 4)
			if first_branch == 0 and upgraded > 0:
				first_branch = n
			if upgraded == (6 if plan == "six" else 12):
				full_roster = n
		var variants: Dictionary = sim.preview(n).variants
		var count := 0
		while sim.phase == "active" and count < 1500:
			if not aim_only:
				bot.fight(sim)
			sim.step(0.10)
			var batch := sim.take_events()
			total_events += batch.size()
			for event in batch:
				if event.type == "spawn" and not variants[event.kind].has(event.skin):
					failures += 1
					push_error("Unannounced model in wave %d: %s skin %d" % [n, event.kind, event.skin])
			peak = maxi(peak, sim.enemies.size())
			count += 1
		if sim.lives < sim.max_lives and first_leak == 0:
			first_leak = n
		if details:
			print("  wave %2d %s  %5.1fs  lives %2d  gold %4d  towers %d  kills %d" % [
				n, sim.phase, count * 0.10, sim.lives, sim.gold, sim.towers.size(), sim.kills])
		if sim.phase == "victory":
			victory = true
			campaign_lives = sim.lives
			if n < depth:
				sim.continue_endless()
		elif sim.phase != "ready":
			break
	if (must_win and not victory) or sim.phase == "active":
		failures += 1
	if not quiet:
		print("%8s  D%d  %-7s W%02d HP%02d leak%02d  %2d towers %4d gold  %4d kills peak%03d events%06d  %5.1fs / %.2fs wall" % [
			plan, difficulty, sim.phase, sim.wave, sim.lives, first_leak, sim.towers.size(), sim.gold,
			sim.kills, peak, total_events, sim.elapsed, (Time.get_ticks_usec() - run) * 0.000001])
	if details:
		for t in sim.towers:
			print("  %6s %d/%d  kills %4d  damage %8d" % [t.kind, t.level, t.branch, t.kills, roundi(t.damage)])
	if roles:
		print("  first branch W%d   full roster W%d   campaign HP%d" % [
			first_branch, full_roster, campaign_lives])
	return {"phase": sim.phase, "wave": sim.wave, "lives": sim.lives, "leak": first_leak, "towers": sim.towers.size()}


func _stress(synthetic: bool) -> void:
	var sim := _battle()
	sim._setup(layout.path, 2 if synthetic else 0, layout.map_id, roster)
	if synthetic:
		sim.wave = 99
		sim.endless = true
		sim.gold = 100_000
	bot.mode = "tactical"
	bot.mix_skins = false
	var samples: Array[int] = []
	var peak := 0
	var peak_wave := 0
	var total := 0
	var events := 0
	var max_events := 0
	while sim.wave < 100 and bot.begin(sim):
		var start := sim.elapsed
		while sim.phase == "active" and sim.elapsed - start < 160.0:
			if not synthetic:
				bot.fight(sim)
			var run := Time.get_ticks_usec()
			sim.step(sim.TICK)
			var batch := sim.take_events()
			var micros := Time.get_ticks_usec() - run
			if sim.wave >= 35:
				samples.append(micros)
				total += micros
				events += batch.size()
				max_events = maxi(max_events, batch.size())
				if peak < sim.enemies.size():
					peak = sim.enemies.size()
					peak_wave = sim.wave
		if sim.phase == "victory":
			sim.continue_endless()
		elif sim.phase != "ready":
			break
	if samples.is_empty():
		push_error("Stress profile never reached wave 35")
		failures += 1
		return
	samples.sort()
	print("%s  %s  %d towers, peak %d enemies W%d, %d events (max %d/tick), %d ticks" % [
		"Synthetic W100" if synthetic else "Earned W35-%d" % sim.wave, sim.phase, sim.towers.size(),
		peak, peak_wave, events, max_events, samples.size()])
	print("60 Hz simulation only (ms) mean %.3f p95 %.3f p99 %.3f max %.3f" % [
		total * 0.001 / samples.size(), samples[floori(samples.size() * 0.95)] * 0.001,
		samples[floori(samples.size() * 0.99)] * 0.001, samples[-1] * 0.001])
	if sim.phase == "active" or peak > sim.MAX_ENEMIES:
		failures += 1


func _resume() -> void:
	# Run the same campaign uninterrupted and with frequent mid-wave save/reload.
	# Compare combat decisions, not wall-clock execution or JSON's last decimal.
	bot.mode = "tactical"
	bot.mix_skins = false
	var live := _battle()
	var resumed := _battle()
	live._setup(layout.path, 1, layout.map_id, roster)
	resumed._setup(layout.path, 1, layout.map_id, roster)
	var saves := 0
	var max_bytes := 0
	var total_events := 0
	for n in range(1, depth + 1):
		for run in [live, resumed]:
			if not bot.begin(run):
				failures += 1
				push_error("Could not start replay wave %d" % n)
				return
		var frame := 0
		while live.phase == "active" and frame < 1500:
			for run in [live, resumed]:
				bot.fight(run)
				run.step(0.10)
			var a := live.take_events()
			var b := resumed.take_events()
			if not _same_decisions(a, b):
				failures += 1
				push_error("Replay diverged at wave %d frame %d, %d vs %d events" % [n, frame, a.size(), b.size()])
				return
			total_events += a.size()
			if frame % 13 == 0 or live.phase != "active":
				var text := JSON.stringify(resumed.snapshot(), "", true, true)
				max_bytes = maxi(max_bytes, text.to_utf8_buffer().size())
				saves += 1
				resumed = _battle()
				if not resumed.restore(JSON.parse_string(text), layout.path):
					failures += 1
					push_error("Invalid genuine save at wave %d frame %d" % [n, frame])
					return
			frame += 1
		if live.phase == "active" or live.phase != resumed.phase or live.gold != resumed.gold or live.lives != resumed.lives or live.kills != resumed.kills:
			failures += 1
			push_error("Replay state mismatch at wave %d" % n)
			return
		if live.phase == "victory" and depth > 20:
			live.continue_endless()
			resumed.continue_endless()
		elif live.phase == "defeat":
			break
	print("Replay W%d %s: %d JSON round trips, %d events, peak %d bytes" % [
		live.wave, live.phase, saves, total_events, max_bytes])


func _same_decisions(a: Array[Dictionary], b: Array[Dictionary]) -> bool:
	for i in mini(a.size(), b.size()):
		if a[i].size() != b[i].size():
			print("field count mismatch A: ", a[i], " B: ", b[i])
			return false
		for key in a[i]:
			var left = a[i][key]
			var right = b[i].get(key)
			if typeof(left) == typeof(right):
				if left is Vector2 and left.distance_to(right) <= 0.0001:
					continue
				if left is float and absf(left - right) <= 0.0001:
					continue
				if key in ["points", "fragments"] and left.size() == right.size():
					var close := true
					for k in left.size():
						if left[k].distance_to(right[k]) > 0.0001:
							close = false
							break
					if close:
						continue
			if typeof(left) != typeof(right) or left != right:
				print("event ", i, " A: ", a.slice(i, i + 2), " B: ", b.slice(i, i + 2))
				return false
	if a.size() != b.size():
		print("extra events A: ", a.slice(b.size()), " B: ", b.slice(a.size()))
		return false
	return true
