extends SceneTree
## Headless staging comparison. No production callers. Tests the same earned
## defence with separate boss summon formations, preserving spawn cadence.
## godot --headless --path game --script res://sim/boss_space_test.gd -- six

const Battle := preload("res://sim/battle.gd")
const Layout := preload("res://world/layout.gd")
const Strategy := preload("res://sim/strategy.gd")
const AIM_HEIGHT := {"mite": 0.40, "dash": 0.85, "shell": 0.52, "wisp": 0.86, "bloom": 0.65, "ward": 0.85}

class Trial:
	extends "res://sim/battle.gd"
	var formation := "live"

	func _rally(e: Dictionary) -> void:
		super._rally(e)
		if formation == "live":
			return
		# Retain normal offsets at the exit. Never spawn a unit directly over
		# the finish and never move a unit that has already arrived.
		var room := smoothstep(1.6, 5.5, path_length - float(e.dist))
		if formation == "original":
			_recruits[-2].dist = e.dist - 0.55
			_recruits[-1].dist = e.dist + 0.55
		elif formation == "wide":
			_recruits[-2].dist = e.dist - lerpf(0.55, 1.95, room)
			_recruits[-1].dist = e.dist + lerpf(0.55, 1.95, room)
		elif formation == "march":
			_recruits[-2].dist = e.dist + lerpf(-0.55, 1.75, room)
			_recruits[-1].dist = e.dist + lerpf(0.55, -1.75, room)


class Census:
	var frames := 0
	var close := 0
	var crowded := 0
	var overlaps := 0
	var bars := 0
	var max_foes := 0
	var shunted := 0

	func sample(sim) -> void:
		for leader in sim.enemies:
			if leader.kind != "boss":
				continue
			frames += 1
			var near := 0
			var blocked := 0
			var obscured := 0
			for e in sim.enemies:
				if e.id == leader.id:
					continue
				var relative: Vector2 = e.pos - leader.pos
				var distance := relative.length()
				if distance > 4.0:
					continue
				near += int(distance < 1.25)
				if distance < 0.80:
					blocked += 1
				# Estimate a modest visual-only shift within the road. No
				# simulated coordinates are changed by this calculation.
				var offset: float = clampf(1.0 - distance / 2.0, 0.0, 1.0) * e.lane * 0.80
				shunted += int((relative + e.dir.orthogonal() * offset).length() < 0.80)
				if e.kind == "boss" or (e.hp == e.max_hp and e.shield == 0.0):
					continue
				# Project each health bar at the default 7° yaw / 43° pitch.
				# A 2.4 x 1.8 m ellipse is a screening proxy, not a mesh test.
				var x := relative.x * 0.992546 - relative.y * 0.121869
				var y := (relative.x * 0.121869 + relative.y * 0.992546) * 0.681998
				y -= (AIM_HEIGHT[e.kind] * 1.66 + 0.36 - 1.5) * 0.731354
				obscured += int(x * x / 1.44 + y * y / 0.81 < 1.0)
			max_foes = maxi(max_foes, near)
			close += int(blocked > 0)
			overlaps += blocked
			crowded += int(near >= 3)
			bars += int(obscured > 0)

	func report() -> String:
		var percent := 100.0 / maxi(1, frames)
		return "samples=%d near=%.1f%% triple=%.1f%% peak=%d bars=%.1f%% tight=%d shift=%d" % [
			frames, close * percent, crowded * percent, max_foes, bars * percent, overlaps, shunted]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var plan := "six" if args.is_empty() else args[0]
	var difficulty := 0 if args.size() < 2 else clampi(int(args[1]), 0, 2)
	var layouts := []
	var pilots := []
	for i in Battle.MAP_COUNT:
		var land := Layout.new(i)
		var pilot := Strategy.new(land, plan)
		pilot.use_lineup(Battle.RECOMMENDED_LINEUP)
		layouts.append(land)
		pilots.append(pilot)
	print("Boss spacing defence=%s D%d" % [plan, difficulty])
	for test in ["original", "wide", "march", "live"]:
		var census := Census.new()
		var health := []
		var times := []
		var kills := []
		for i in Battle.MAP_COUNT:
			var sim := Trial.new()
			sim.setup(layouts[i].path, difficulty, i)
			sim.formation = test
			var pilot = pilots[i]
			for n in range(1, 21):
				if not pilot.begin(sim):
					break
				var ticks := 0
				while sim.phase == "active" and ticks < 1500:
					pilot.fight(sim)
					sim.step(0.10)
					sim.take_events()
					if n % 5 == 0:
						census.sample(sim)
					ticks += 1
				if ticks >= 1500:
					push_error("battle timeout")
					quit(1)
					return
			health.append(sim.lives)
			times.append(snappedf(sim.elapsed, 0.1))
			kills.append(sim.kills)
		print(test, " ", census.report(), " lives=", health, " elapsed=", times, " kills=", kills)
	quit()
