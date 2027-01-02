extends "res://sim/battle.gd"
## A private, disposable sparring match for the catalogue. The regular combat
## clock, targeting, armour, talents, split/escort logic and projectile events
## run unmodified. Only the route, target durability and cue points are staged.

const PAD := Vector2(-1.57, -0.57)
const START := 11.0
const SHOTS := {"bolt": 4.19, "mortar": 1.31, "frost": 3.14, "arc": 2.16, "sun": 16.11, "bloom": 4.66}
const MARKS := [Vector2(1.65, .48), Vector2(2.99, .26), Vector2(1.44, -1.49), Vector2(2.93, -1.34)]
const AISLES := [4.26, 3.49, 2.92, 2.17]
const SPARRING_PARTNERS := [1, 0, 3, 2, 1, 0, 4, 0, 0, 6, 0, 0, 7, 4, 5, 7]
const VANGUARD := [1, 2, 3, 4, 7]
const LEAD := 3.14
const TARGET_BEATS := [1.29, 2.27, 3.41]
const BOSS_BEATS := [1.14, 1.69, 2.72, 3.86, 4.68]
const COMBO_BEATS := [1.14, 1.69, 2.09, 2.31, 2.53, 2.75, 2.97, 3.19, 4.68]

var subject := ""
var costume := 0
var specimen := false
var stage_time := 0.0
var repeat := false
var _deadline := 0.0
var _settle := 0.0
var _giant := false
var _cue := 0
var _marks := []

func play(unit: Dictionary, is_enemy: bool) -> void:
	subject = unit.kind
	costume = unit.skin
	specimen = is_enemy
	_giant = specimen and subject == "boss"
	var path := PackedVector2Array([Vector2(5.15, -1.7), Vector2(-4.45, 5.5)])
	if specimen:
		path = PackedVector2Array([Vector2(0, -START), Vector2(0, 32)])
	setup(path, 0, costume)
	stage_time = 0.0
	_settle = 0.0
	repeat = false
	_cue = 0
	wave = 8
	_base_hp = 84.0
	_schedule = {"counts": {}}
	if specimen:
		_deadline = 6.36 if _giant else 4.85
		_spawn(subject, START)
		var hero := enemies[0]
		hero.pulse = 1.83 if _giant else 1.48
		if _giant:
			# The guide selects a commander directly, outside the wave roster.
			hero.signature = costume
			if costume == 5:
				skill_cd = 9.0
			if costume in VANGUARD:
				_spawn("mite", START + LEAD)
				var runner := enemies[-1]
				runner.speed = .63 if costume == 2 else .46
				runner.velocity = runner.speed
				if costume == 4: runner.hp = runner.max_hp * .57
		elif subject == "ward":
			_spawn("mite", START + 0.21)
	else:
		_deadline = 7.2
		gold = 10000
		var id := build(subject, Vector2(-.19, -.57) if costume == 10 and subject == "bolt" else PAD, costume)
		for level in range(2, unit.level + 1):
			upgrade(id, unit.branch if level == 4 else 0)
		var guard := tower(id)
		guard.cooldown = 0.68
		guard.aim = Vector2(.69, .73)
		events.clear()
		_targets(guard.stats)
	phase = "active"

func enemy_skin(_kind: String, _wave_number: int = 0, _ordinal: int = 0) -> int:
	if specimen:
		return costume
	# Keep every target in the same small visual family throughout a volley.
	return SPARRING_PARTNERS[costume] if costume < SPARRING_PARTNERS.size() else 0

func _targets(stats: Dictionary) -> void:
	_marks = MARKS.duplicate()
	var count: int = mini(4, stats.targets)
	match subject:
		"mortar", "frost": count = 2
		"arc": count = 4
	var health: float = stats.damage * SHOTS[subject]
	# Give secondary shots a genuine target. The ordinary simulation still
	# selects the hit, splash and relay recipients on every combat tick.
	match stats.trait_id:
		"ricochet", "pierce", "umbra", "rift", "carrier", "lance":
			count = mini(4, count + 1)
			if stats.trait_id in ["pierce", "lance"]:
				if count == 4: _marks[1] = Vector2(2.93, -1.34)
				_marks[count-1] = Vector2(2.88, .92)
			elif stats.trait_id == "umbra":
				_marks[count-1] = Vector2(.08, -.12)
			elif stats.trait_id == "rift":
				_marks[count-1] = Vector2(-2.47, -.24)
		"retain", "seed", "brew", "bamboo", "thorn", "crescent", "deck", "dyson":
			count = maxi(2, count)
			if stats.trait_id == "bamboo": _marks[1] = Vector2(.43, .11)
		"petals", "splinter":
			_marks[1] = Vector2(1.74, .19 - stats.radius)
		"quarry":
			_marks[1] = Vector2(2.68, .29)
		"salvo":
			health = stats.damage * [2.17, 2.68, 3.81][towers[0].branch]
	for i in count:
		var kind := "mite"
		if i == 0 and subject in ["sun", "bolt"]: kind = "shell"
		if i == 3: kind = "wisp"
		if i == 2: kind = "dash"
		if i==0:
			match stats.trait_id:
				"quarry","brass":kind="shell"
				"searchlight","draft":kind="dash"
				"teapot","spectrum":kind="wisp"
				"hat":kind="bloom"
		_spawn(kind, AISLES[i], false, i)
		var target := enemies[-1]
		target.side = 0
		target.speed = .32 if i < 2 else .39
		target.velocity = target.speed
		target.hp = health * [1.0, .68, .51, .45][i]
		if stats.trait_id == "carrier" and count == 4 and i < 3:
			# Keep the three locked targets alive until the escort launches.
			target.hp = stats.damage * 4.07
		if stats.trait_id == "lance" and i == count - 1:
			target.hp = stats.damage * .69
		if stats.trait_id == "pierce" and i == count - 1:
			target.hp = stats.damage * 1.03
		if stats.trait_id == "umbra" and i > 0:
			target.hp = stats.damage * (9.21 if i < count - 1 else 4.11)
		if kind == "shell" and not (subject == "bolt" and towers[0].branch == 2):
			target.hp *= .65
		target.shield = .38 * health if kind == "wisp" else .0
		if stats.trait_id == "stardust" and i == 0: target.shield = .41 * health
		if i==0:
			match stats.trait_id:
				"jade_lotus","moonbow","deck","staccato":
					target.hp=maxf(target.hp,stats.damage*(3.3 if subject=="frost" else 5.4))
				"thorn","smelt":
					target.burn=2.6
					target.burn_rate=1.
				"crescent","postmark","harp":_chill(target,.24,2.45)
				"dew":_poison(target,1.,1.65,0,8)
				"globe":target.stun=1.35
				"draft":target.age=2.6
		target.max_shield = target.shield
		target.max_hp = target.hp

func _place_on_lane(e: Dictionary, dist: float, track: int, lane: float) -> void:
	super._place_on_lane(e, dist, track, lane)
	if not specimen:
		# Four short parallel aisles keep secondary beams and chain links in
		# view. Forward distance and all status effects still use battle ticks.
		var i: int = e.ordinal % MARKS.size()
		e.dir = Vector2(-.61, .79).normalized()
		e.pos = _marks[i] + e.dir * (e.dist - AISLES[i])
		return
	# The moving tread shortens travel without changing stride or special
	# action cadence. Escorts emerge at the sides, leaving the face unobstructed.
	if e.id == 1:
		var step: float = e.dist - START
		e.pos = Vector2(0., -.59 + step * (.22 if _giant else .143))
		e.dir = Vector2.DOWN
	elif _giant and e.id == 2 and costume in VANGUARD:
		# A separate near-side lane leaves both the mouth and the escort
		# landing pads clear. The real retreat distance drives tidal motion.
		var forward: float = e.dist - START - LEAD
		e.pos = Vector2(3.04 + forward * .17, 1.02 + forward * .69).rotated(.47)
		e.dir = Vector2(-.27, .96).normalized()
	else:
		var side := 1.0 if e.id % 2 == 0 else -1.0
		var x := 3.17 if _giant else 1.16 if subject == "ward" else .31
		var t: float = e.age
		var span := x + t * (.25 if _giant else .17 if subject == "ward" else .64)
		var depth := -.17 + t * .32
		if _giant and costume in VANGUARD and side > 0.:
			depth = -1.79 + t * .17
		e.pos = Vector2(span * side, depth if _giant else -.74 + t * .18 if subject == "ward" else .27 + .54 * t).rotated(.47)
		e.dir = Vector2(side * .69, 1.).normalized()

func _predict(e: Dictionary, duration: float) -> Vector2:
	# The four aisles are straight for the entire mortar flight.
	return e.pos + e.dir * e.velocity * duration

func _clear_wave() -> void:
	phase = "ready"

func advance(delta: float) -> void:
	if delta <= 0.0: return
	stage_time += delta
	if specimen:
		_duel()
	step(delta)
	if enemies.is_empty():
		_settle += delta
	repeat = stage_time > _deadline or _settle > 1.26

func _duel() -> void:
	# Unseen range cannon fires a standard travelling bolt. Leave a clear
	# anticipation window before the creature flinches or breaks into pieces.
	var combo := _giant and costume == 6
	var beats := COMBO_BEATS if combo else BOSS_BEATS if _giant else TARGET_BEATS
	while _cue < beats.size() * 2:
		var impact := (_cue & 1) == 1
		var beat := _cue >> 1
		var when: float = beats[beat] + (.13 if impact else .0)
		if stage_time < when: break
		_cue += 1
		if not _enemy_index.has(1): break
		var hero: Dictionary = _enemy_index[1]
		if not impact:
			var source: Vector2 = hero.pos + Vector2(5.2 if _giant else 3.81, .68)
			events.append({"type": "shot", "kind": "bolt", "tower": 0, "skin": 0,
				"pos": source, "level": 3 if _giant else 1, "branch": 0,
				"to": hero.pos, "points": [hero.pos], "kinds": [hero.kind]})
			continue
		var force: float
		if combo:
			force = .15 if beat == 0 else .39 if beat == 1 else .037
		else:
			force = [.15, .39, .11, .14, 1.0][beat] if _giant else [.39, .39, 1.83][beat]
		if beat == beats.size() - 1:
			if _giant: force = 1.
			for escort in enemies:
				if escort.id != 1:
					_hit(escort, escort.hp + escort.shield + 1., "arc", 0, true, 0)
		_hit(hero, hero.max_hp * force, "bolt", 0, true, 0)
		_compact()
