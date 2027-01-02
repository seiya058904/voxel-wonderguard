extends RefCounted
## Reproducible QA player. Only uses the same actions as a human player.
## Caller owns timing, event draining, replay capture and endless transitions.

const Battle := preload("res://sim/battle.gd")
const MIXED := ["bolt", "arc", "mortar", "frost", "sun", "bloom", "bolt", "arc", "mortar", "sun", "frost", "bolt"]
const TACTICAL := ["arc", "sun", "frost", "mortar", "bolt", "bloom", "sun", "arc", "frost", "mortar", "bolt", "sun"]
const SHOWCASE := ["bolt", "mortar", "arc", "frost", "sun", "bloom"]
const SKIN_OFFSETS := [0, 0, 1, 2, 3, 1, 2, 1, 3, 0, 2, 3]
const ROUTE_FRACTIONS := [0.15, 0.44, 0.65, 0.23, 0.79, 0.33, 0.81, 0.10, 0.60, 0.38, 0.76, 0.21]
const OPENING_BENDS := [0.10, 0.25, 0.35, 0.18, 0.45, 0.27, 0.53, 0.70, 0.65, 0.08, 0.58, 0.42]
const PANORAMA := ["bolt", "arc", "mortar", "sun", "frost", "bloom"]
const ANCHORS := [
	[Vector2(-4.5, -1), Vector2(1.5, 2.5), Vector2(3.5, -2), Vector2(8.5, -2), Vector2(5, 3.5), Vector2(-0.5, -6)],
	[Vector2(3.5, 5), Vector2(-3.5, 3), Vector2(-5, -1), Vector2(-8.5, 1.5), Vector2(2, -2.5), Vector2(10.5, 1)],
	[Vector2(-1.5, 3), Vector2(4, -1.5), Vector2(-3.5, -3), Vector2(8.5, -2), Vector2(1, -3), Vector2(-7, -2.5)],
	[Vector2(6, 2.5), Vector2(-5.5, 2.5), Vector2(2, -2), Vector2(-6.5, -2.5), Vector2(-11, -2.5), Vector2(1.5, 2.5)],
	[Vector2(0.5, -3.5), Vector2(-4, 2.5), Vector2(7, 2.5), Vector2(8.5, -2.5), Vector2(1.5, 4.5), Vector2(-7, -2.5)],
	[Vector2(-4, -1.5), Vector2(3, -0.5), Vector2(6.5, 2.5), Vector2(10.5, -2), Vector2(-0.5, 2.5), Vector2(-8.5, 1.5)],
	[Vector2(-6.5, -1.5), Vector2(-2, 1.5), Vector2(2.5, -2.0), Vector2(10, -0.5), Vector2(6.5, 1.5), Vector2(-10, -1)],
	[Vector2(-3.5, -3), Vector2(1.5, 2.5), Vector2(4, -1), Vector2(9, 0), Vector2(6, 3.5), Vector2(-5, 1.5)],
	[Vector2(-9.5, .5), Vector2(-4, -1), Vector2(3, 2), Vector2(8, -2.5), Vector2(6.5, 2), Vector2(2, -1)],
	[Vector2(4, -1), Vector2(-9, 1), Vector2(-2, -2), Vector2(9, 1), Vector2(6, -2.5), Vector2(-2, 3.8)],
	[Vector2(-7, 2), Vector2(8, -1), Vector2(-5.7, -2), Vector2(.4, -2), Vector2(.3, 3.7), Vector2(9, 2)],
	[Vector2(-9.5, 1.5), Vector2(0, -2.5), Vector2(1, 2.5), Vector2(8.5, -1), Vector2(8, 2), Vector2(-2.5, 2.5)],
	[Vector2(-7,2),Vector2(-3,0),Vector2(2,-1.5),Vector2(7,2.5),Vector2(3,2),Vector2(-8,-3)],
	[Vector2(-6.5,1.5),Vector2(0,-2),Vector2(4,0),Vector2(9,1.5),Vector2(4,3),Vector2(-9.5,3)],
	[Vector2(-7,-1),Vector2(-2.5,-2),Vector2(2,2),Vector2(6.5,-1),Vector2(7,3),Vector2(-4,4.5)],
	[Vector2(-9.5,2),Vector2(-4,0),Vector2(0,1),Vector2(9,-1),Vector2(5,1.5),Vector2(-11,-3.5)],
]
# Showcase sustained pressure along the whole road. Cover the rear first.
const PANORAMA_WAVES := {
	"bolt": [12, 21, 23], "arc": [9, 14, 20], "mortar": [10, 15, 20],
	"sun": [5, 9, 15], "frost": [12, 16, 20], "bloom": [12, 18, 23],
}

var layout
var mode: String
var mix_skins: bool
var lineup := {} # Optional shop defaults, keyed by weapon family.
var spread: Array[Vector2] = []
var bends: Array[Vector2] = []
var opening: Array[Vector2] = []
var panorama: Array[Vector2] = []
var _candidates: Array[Vector3] = []


func _init(land, plan: String = "showcase") -> void:
	layout = land
	mode = plan
	mix_skins = mode == "showcase"
	_pick_sites()


func use_lineup(code: String, roster: int = Battle.SKIN_COUNT) -> bool:
	var kinds := ["bolt", "mortar", "frost", "arc", "sun", "bloom"]
	if code.length() != kinds.size() or not Battle.Waves.HOMES.has(roster):
		return false
	var next := {}
	for i in kinds.size():
		var family := "0123456789ABCDEF".find(code[i].to_upper())
		if family < 0 or family >= (Battle.TOWER_COUNT if roster == Battle.SKIN_COUNT else roster):
			return false
		if not Battle.Arsenal.TRAITS[family].has(kinds[i]):
			return false
		next[kinds[i]] = family
	lineup = next
	return true


func _pick_sites() -> void:
	# The spread player aims near different route segments. The tactical player
	# seeks the most road within a 4.8 m attack radius. Both use legal sites.
	var road := PackedVector2Array()
	for i in range(1, layout.path.size()):
		var a: Vector2 = layout.path[i - 1]
		var b: Vector2 = layout.path[i]
		var samples := ceili(a.distance_to(b) * 2.0)
		for j in samples:
			road.append(a.lerp(b, float(j) / samples))
	if road.is_empty():
		return
	var all: Array[Vector3] = []
	for ix in range(-30, 31):
		for iz in range(-18, 19):
			var p := Vector2(ix, iz) * 0.5
			if not layout.can_build(p):
				continue
			var coverage := 0
			for node in road:
				coverage += int(p.distance_squared_to(node) < 4.8 * 4.8)
			if coverage > 0:
				all.append(Vector3(p.x, p.y, coverage))
	all.sort_custom(func(a: Vector3, b: Vector3): return a.z > b.z)
	_candidates = all
	for tile in all:
		var p := Vector2(tile.x, tile.y)
		if _spaced(bends, p):
			bends.append(p)
	_distribute(all, road, ROUTE_FRACTIONS, spread)
	_distribute(all, road, OPENING_BENDS, opening)


func _distribute(all: Array[Vector3], road: PackedVector2Array, ratios: Array, seats: Array[Vector2]) -> void:
	for ratio in ratios:
		var goal := road[floori(ratio * road.size())]
		var best := -INF
		var choice := Vector2.ZERO
		for tile in all:
			var p := Vector2(tile.x, tile.y)
			if not _spaced(seats, p):
				continue
			var score := tile.z * 0.08 - p.distance_squared_to(goal)
			if score > best:
				best = score
				choice = p
		if best > -INF:
			seats.append(choice)


func _spaced(used: Array[Vector2], p: Vector2) -> bool:
	for other in used:
		if p.distance_squared_to(other) < Battle.MIN_SPACING * Battle.MIN_SPACING:
			return false
	return true


func _branch(t: Dictionary) -> int:
	if mode == "panorama":
		return 1 if t.kind in ["sun", "arc", "frost"] else 2
	if mode == "tactical":
		return 1 if t.kind in ["arc", "sun"] or t.id == 9 else 2
	if mode == "showcase":
		var first := 2 if t.kind == "mortar" else 1
		return first if t.id <= 6 else 3 - first
	return 1 if t.id % 2 == 1 else 2


func _panorama(map_id: int) -> void:
	for goal in ANCHORS[map_id]:
		var best := INF
		var choice := Vector2.ZERO
		for tile in _candidates:
			var p := Vector2(tile.x, tile.y)
			if not _spaced(panorama, p):
				continue
			var score := p.distance_squared_to(goal)
			for placed in panorama:
				score += maxf(0.0, 11.5 - p.distance_squared_to(placed)) * 3.0
			if score < best:
				best = score
				choice = p
		if best < INF:
			panorama.append(choice)


func next_order(sim) -> Dictionary:
	if sim.phase != "ready":
		return {}
	if mode in ["tactical", "guided", "showcase", "panorama"]:
		for t in sim.towers:
			if (t.kind == "sun" or (t.kind == "bolt" and mode != "showcase")) and t.priority != 1:
				return {"type": "priority", "kind": t.kind, "pos": t.pos, "skin": t.skin,
					"id": t.id, "priority": 1, "price": 0}
	var seats := spread
	var choices := MIXED
	var cap := 3 + floori(sim.wave / 2.0)
	match mode:
		"pair":
			seats = bends
			cap = 2
		"six":
			cap = mini(6, cap)
		"tactical":
			seats = bends
			choices = TACTICAL
			# Finish core weapon branches before adding less valuable rear sites.
			cap = 2 + floori(mini(sim.wave, 20) / 3.0) + maxi(0, sim.wave - 20)
		"showcase":
			seats = opening
			choices = SHOWCASE
			cap = mini(6, sim.wave + 2) + maxi(0, sim.wave - 13)
			if sim.towers.size() >= 6:
				for slot in 6:
					if sim.towers[slot].level < 4:
						cap = mini(6, cap)
						break
		"panorama":
			if panorama.is_empty():
				_panorama(sim.map_id)
			seats = panorama
			choices = PANORAMA
			cap = mini(6, sim.wave + 2)
	var i: int = sim.towers.size()
	if i < mini(cap, seats.size()):
		var kind: String = mode if sim.Arsenal.TOWERS.has(mode) else choices[i % choices.size()]
		var skin: int = sim.home_skin
		if lineup.has(kind):
			skin = lineup[kind]
		elif mix_skins:
			skin = (sim.home_skin + SKIN_OFFSETS[i % SKIN_OFFSETS.size()]) % sim._roster
		var cost: int = sim.info(kind, 1, 0, skin).price
		if sim.gold >= cost:
			for p in seats:
				if sim.can_place(p) and layout.can_build(p):
					return {"type": "build", "kind": kind, "pos": p, "skin": skin, "price": cost}
	if mode == "showcase" and i < 6:
		# Reserve the first payouts so all six weapon families can join the opening.
		return {}
	for rank in range(2, 5):
		for t in sim.towers:
			if t.level != rank - 1:
				continue
			if mode == "panorama" and sim.wave + 1 < PANORAMA_WAVES[t.kind][rank - 2]:
				continue
			var branch := 0 if rank < 4 else _branch(t)
			var cost: int = sim.info(t.kind, rank, branch, t.skin).price
			if cost <= sim.gold:
				return {"type": "upgrade", "kind": t.kind, "pos": t.pos, "skin": t.skin,
					"id": t.id, "level": rank, "branch": branch, "price": cost}
	return {}


func execute(sim, order: Dictionary) -> bool:
	if sim.phase != "ready":
		return false
	match order.get("type", ""):
		"build":
			return layout.can_build(order.pos) and sim.build(order.kind, order.pos, order.skin) > 0
		"upgrade":
			var t: Dictionary = sim.tower(order.id)
			return not t.is_empty() and t.level + 1 == order.level and sim.upgrade(order.id, order.branch)
		"priority":
			return sim.set_priority(order.id, order.priority)
	return false


func prepare(sim) -> int:
	var count := 0
	while true:
		var order := next_order(sim)
		if order.is_empty() or not execute(sim, order):
			break
		count += 1
	return count


func begin(sim) -> bool:
	if sim.phase != "ready":
		return false
	prepare(sim)
	return not sim.towers.is_empty() and sim.start_wave()


func fight(sim) -> bool:
	if sim.phase != "active" or sim.skill_cd > 0.0 or sim.enemies.is_empty():
		return false
	if mode == "panorama":
		var group := 0
		for e in sim.enemies:
			if e.dist >= sim.path_length * 0.78:
				group += 1
				if e.kind == "boss" or group >= 3:
					return sim.cast(e.pos + e.dir * e.velocity * sim.SKILL_DELAY)
		return false
	if mode not in ["tactical", "guided", "showcase"]:
		return false
	var target: Dictionary = sim.enemies[floori(sim.enemies.size() * 0.5)]
	for e in sim.enemies:
		if e.kind == "boss":
			target = e
			break
	if target.kind == "boss" or sim.enemies.size() >= 9:
		return sim.cast(target.pos + target.dir * target.velocity * sim.SKILL_DELAY)
	return false
