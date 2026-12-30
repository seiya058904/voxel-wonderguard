extends RefCounted
## Each commander acts on the existing summon beat. No extra bodies, towers
## disabled or compulsory skills. The simulation owns the effect and sends
## the presentation layer the exact affected units.

const WINDOW := [1.65, 1.40, 0.65, 3.25, 0.65, 1.20, 2.40, 2.20]
const BREAK_HITS := 6
const BREAK_TIME := 0.80
const CUES := [
	"开炉在即", "举旗列阵", "回潮将至", "糖雨将至",
	"即将扎根", "星轨回拨", "准备连击", "探灯将亮",
]
const ACTIONS := [
	"开炉易伤", "部下护盾", "回潮聚敌", "糖珠赏金",
	"扎根治疗", "陨星回能", "连击挑战", "弱点照明",
]
const TIPS := [
	"开炉时多受 25% 伤害，趁机集火。",
	"举旗为部下架盾，用连锁驱盾。",
	"回潮卷回前排敌人，适合集中轰炸。",
	"击破挂糖的小兵，多得 2 金。",
	"扎根为部下回血，趁它停步集火。",
	"星轨回拨，陨星冷却缩短 3 秒。",
	"拍胸时连击 6 次，让它短路停步。",
	"探灯照亮前方小兵，使其多受 30% 伤害。",
]


static func begin(e: Dictionary, pulse: Dictionary, cooldown: float) -> void:
	var signature: int = e.signature
	if signature < 0:
		return
	e.act_left = WINDOW[signature]
	e.combo = 0
	match signature:
		4:
			# Rooting is voluntary. Enemy control resistance doesn't suppress it.
			e.stun = maxf(e.stun, e.act_left)
		5:
			pulse.skill_cut = minf(cooldown, 3.0)


static func resolve(pulse: Dictionary, enemies: Array[Dictionary]) -> void:
	# Run once after normal reinforcements enter. A dead soldier is never a
	# target, and a support effect never restores or shields another boss.
	var signature: int = pulse.signature
	for unit in enemies:
		if unit.kind == "boss" or unit.hp <= 0.0:
			continue
		var delta: Vector2 = unit.pos - pulse.pos
		var reach := 5.8 if signature in [2, 7] else 4.25
		if delta.length_squared() > reach * reach:
			continue
		match signature:
			1:
				var guard := ceilf(unit.max_hp * 0.08)
				if unit.shield >= guard:
					continue
				unit.shield = guard
				unit.max_shield = maxf(unit.max_shield, guard)
			2:
				# Leave a gap for the two escorts and a moving boss. Follow
				# the actual path backwards rather than teleport across a bend.
				var room: float = unit.dist - pulse.dist - 1.6
				if room < 0.35 or unit.push_lock > 0.0:
					continue
				unit.push = minf(0.42, room / 4.1)
				unit.push_lock = 1.75
			3:
				unit.mark = maxf(unit.mark, WINDOW[signature])
			4:
				if unit.hp >= unit.max_hp:
					continue
				unit.hp = minf(unit.max_hp, unit.hp + unit.max_hp * 0.06)
			7:
				# A 120-degree search cone in world space follows the vessel.
				if delta.dot(pulse.dir) <= delta.length() * 0.5:
					continue
				unit.fragile = maxf(unit.fragile, WINDOW[signature])
			_:
				return
		pulse.targets.append({"id":unit.id, "kind":unit.kind, "skin":unit.skin,
			"pos":unit.pos, "dir":unit.dir})
		if pulse.targets.size() >= 6:
			break


static func count_hit(e: Dictionary, event: Dictionary) -> void:
	if e.act_left <= 0.0 or e.combo >= BREAK_HITS or e.hp <= 0.0:
		return
	e.combo += 1
	if e.combo == BREAK_HITS:
		e.act_left = BREAK_TIME
		e.stun = maxf(e.stun, BREAK_TIME)
		event.breaker = true
		event.dir = e.dir
