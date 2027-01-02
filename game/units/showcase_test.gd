extends SceneTree
## Exercise the same private battle and SubViewport used by the guide. No files
## are written unless a rendered shot is explicitly requested after '--'.
const Turntable := preload("res://ui/turntable.gd")
const Showcase := preload("res://units/showcase.gd")
const Cast := preload("res://units/cast.gd")
const OUT := "res://../evidence/units/"
class Listener:
	var calls := 0
	func play(_kind: String, _speed := 1., _pitch := 0.) -> void:
		calls += 1

var listener := Listener.new()
var issues: Array[String] = []
var stage := Turntable.new()
var demos := 0
var shots := 0
var impacts := 0
var kills := 0
var pulses := 0
var exact := 0
var longest := 0.0
var signatures := {}
var breakers := 0

func _initialize() -> void:
	call_deferred("_run")

func _require(good: bool, what: String) -> void:
	if not good:
		issues.append(what)
		if issues.size() < 14: push_error(what)

func _run() -> void:
	root.add_child(stage)
	var args := OS.get_cmdline_user_args()
	if args.has("framing"):
		await _framing()
	elif args.has("commanders"):
		await _commanders(args)
	elif args.has("ordnance"):
		await _ordnance()
	elif args.size() >= 6:
		await _capture(args)
	else:
		_full_repertoire()
		_check_effects()
		_check_player()
		print("demo_count=", demos, " shots=", shots, " impacts=", impacts,
			" kills=", kills, " pulses=", pulses, " signatures=", signatures, " breakers=", breakers,
			" all_cleared=", exact, " max_loop_s=%.2f" % longest)
	if DisplayServer.get_name() != "headless":
		await preload("res://core/retirement.gd").drain(self)
	stage.free()
	print("showcase_test_failures=", issues.size())
	quit(0 if issues.is_empty() else 1)

func _full_repertoire() -> void:
	var trial := Showcase.new()
	for skin in mini(Cast.TOWER_STYLES.size(), Showcase.TOWER_COUNT):
		for foe in [false, true]:
			if foe and skin >= Showcase.SKIN_COUNT: continue
			for kind in Cast.ENEMIES if foe else Cast.TOWERS:
				if not foe and not Showcase.Arsenal.TRAITS[skin].has(kind): continue
				for row in 1 if foe else 5:
					var card := {"kind": kind, "skin": skin, "level": mini(4, row + 1), "branch": maxi(0, row - 2)}
					var ident := "skin%d %s form%d" % [skin, kind, row + 1]
					trial.play(card, foe)
					var tally := {}
					var triggered := false
					var n := 0
					while not trial.repeat and n < 540:
						trial.advance(1. / 60.)
						for event in trial.take_events():
							tally[event.type] = tally.get(event.type, 0) + 1
							if event.type == "shot" and not foe:
								_require(event.skin == skin and event.level == card.level and event.branch == card.branch, ident + " wrong attack")
								triggered = triggered or event.get("proc", false)
							if foe and kind == "boss": _commander(trial, event, skin, ident)
						n += 1
					demos += 1
					longest = maxf(longest, trial.stage_time)
					shots += tally.get("shot", 0)
					kills += tally.get("death", 0)
					pulses += tally.get("pulse", 0)
					impacts += tally.get("impact", 0)
					if trial.enemies.is_empty() or (foe and kind == "bloom"): exact += 1
					else: print("survivors=", ident, " remaining=", trial.enemies.size())
					_require(trial.repeat and tally.has("shot") and tally.has("hit") and tally.has("death"), ident + " missing duel event " + str(tally))
					_require(not tally.has("leak") and not tally.has("wave") and not tally.has("clear"), ident + " escaped the arena")
					if foe and kind in ["ward", "boss"]:
						_require(tally.has("pulse") and tally.spawn >= 2, ident + " pulse did not summon or protect")
					if foe and kind == "bloom": _require(tally.spawn >= 3, ident + " did not split")
					if not foe and kind == "mortar": _require(tally.has("impact"), ident + " shell never landed")
					if not foe and trial.towers[0].stats.trait_id in ["salvo","umbra","rift","petals","pierce","ricochet",
							"auger","postmark","smelt","staccato","moonbow","lance","dyson","carrier"]:
						_require(triggered, ident + " failed to show " + trial.towers[0].stats.trait_id)
	_require(exact == demos, "A target survived in the showcase")
	_require(signatures.size() == mini(Cast.TOWER_STYLES.size(), Showcase.SKIN_COUNT), "Missing commander signature")
	_require(breakers == 1, "The arcade giant should be staggered exactly once")

func _commander(trial: Showcase, event: Dictionary, skin: int, label: String) -> void:
	if event.type == "hit" and event.get("breaker", false):
		breakers += 1
		_require(skin == 6 and trial.enemies[0].stun > 0., label + " stagger")
	elif event.type == "pulse":
		_require(event.signature == skin and not signatures.has(skin), label + " mismatched or repeated signature")
		signatures[skin] = event.targets.size()
		_require(trial.enemies[0].act_left > 0., label + " inactive signature")
		if skin == 5: _require(is_equal_approx(float(event.skill_cut), 3.), label + " idle meteor")
		if skin not in Showcase.VANGUARD: return
		var runner := trial.enemies[1]
		_require(event.targets.any(func(target): return target.id == runner.id), label + " missed vanguard")
		match skin:
			1: _require(runner.shield > 0., label + " unshielded escort")
			2: _require(runner.push > 0., label + " unshifted escort")
			3: _require(runner.mark > 0., label + " unmarked escort")
			4: _require(runner.hp > runner.max_hp * .6, label + " unhealed escort")
			7: _require(runner.fragile > 0., label + " unlit escort")

func _check_effects() -> void:
	stage.choose(false, 0, 0)
	stage.set_showcase(true, listener, 0, true)
	var fx := stage._effects
	var tower := stage._match.towers[0]
	var layer := stage.actors._layers[0]
	var portable := layer.portable(Color(512.05, .3, -1., .4))
	_require(is_equal_approx(portable.r + (-1. - portable.b) * 8., 512.05) and portable.r < 8., "Portable joint clock")
	var foe := stage.actors._enemies[stage._match.enemies[0].id]
	var fracture := foe.batch.portable(Color(40., 1., -4095.66, 0.))
	_require((int(-fracture.b) - 1) % 8 == 6 and -fracture.b < 65. and fposmod(-fracture.b, 1.) > .6, "Portable fracture cause and age")
	fx.consume([{"type":"upgrade","id":tower.id,"kind":tower.kind,"pos":tower.pos,"level":4,"branch":2}])
	_require(fx.halos._count >= 3 and stage.actors._towers[tower.id].action > 0., "Missing assembly")
	fx.clear()
	fx.advance(512.05, [])
	for cycle in 2:
		fx._arc(Vector3.UP, Vector3.RIGHT, .06, fx.BLUE, 0.)
		_require(fx.ribbons._count == 1 and is_equal_approx(float(fx.ribbons.mat.get_shader_parameter("moment")), fx.clock), "Late first discharge")
		fx.advance(.31, [])
		_require(fx.ribbons._count == 0, "Expired discharge")
	fx.ammo.shoot(fx.Ammunition.THORN, Vector3.UP, Vector3.RIGHT, fx.clock, .2, 1.)
	var pool = fx.ammo.parts[fx.Ammunition.THORN]
	_require(is_equal_approx(float(pool.mat.get_shader_parameter("moment")), fx.clock), "Late first projectile")
	stage.set_showcase(false, listener, 0, true)
	stage.hide_model()

func _check_player() -> void:
	for foe in [false, true]:
		for idx in 7 if foe else 6:
			for skin in mini(Cast.TOWER_STYLES.size(), Showcase.TOWER_COUNT):
				if foe and skin >= Showcase.SKIN_COUNT: continue
				if not foe and not Showcase.Arsenal.TRAITS[skin].has(Cast.TOWERS[idx]): continue
				stage.choose(foe, idx, skin, 0 if foe else 4)
				stage.set_showcase(true, listener, skin % 4, skin % 2 == 0)
				_require(stage.showcase and stage.size == Turntable.ACTION_SIZE, "Action viewport size")
				if not foe:
					var pad: Vector2 = stage._match.towers[0].pos
					_require(stage._plinth.position.is_equal_approx(Vector3(pad.x, 0., pad.y)), "Tower is off the plinth")
				var before := listener.calls
				for frame in 148:
					stage.update(1.0 / 30.0)
				_require(listener.calls > before, "No combat audio")
				var clock := stage._effects.clock
				var elapsed := stage._match.stage_time
				var eye := stage.eye.position
				stage.drag(Vector2(32, 18))
				stage.magnify(.5)
				stage.update(0.)
				_require(stage.eye.position != eye and stage._effects.clock == clock and stage._match.stage_time == elapsed, "Pause/orbit contract")
				stage.set_showcase(true, listener, 1, false)
				_require(stage._effects.clock == 0. and stage._match.stage_time == 0., "Replay did not reset")
				stage.set_showcase(false, listener, 1, true)
				_require(not stage.showcase and stage.size == Turntable.STATIC_SIZE and stage.transparent_bg, "Failed to restore static view")
				stage.hide_model()
				_require(stage.render_target_update_mode == SubViewport.UPDATE_DISABLED, "Live hidden viewport")
				_require(stage.actors._assets.size() <= 8, "Hidden gallery kept more than eight models")

func _framing() -> void:
	if DisplayServer.get_name() == "headless":
		_require(false, "Framing requires a rendered SubViewport")
		return
	stage.choose(false, 0, 0)
	stage.set_showcase(true, listener, 0, false)
	# Only the actor's actual animated silhouette can affect the alpha bounds.
	stage.size = Vector2i(704, 396)
	var min_headroom := 1.0
	var min_footroom := 1.0
	var captures := 0
	var args := OS.get_cmdline_user_args()
	var selected := args[1].to_int() if args.size()>1 and args[1].is_valid_int() else -1
	for skin in mini(Cast.TOWER_STYLES.size(), Showcase.TOWER_COUNT):
		if selected>=0 and selected!=skin: continue
		for monster in [false, true]:
			if monster and skin >= Showcase.SKIN_COUNT: continue
			for idx in 7 if monster else 6:
				var kind: String = Cast.ENEMIES[idx] if monster else Cast.TOWERS[idx]
				if not monster and not Showcase.Arsenal.TRAITS[skin].has(kind): continue
				for row in 1 if monster else 5:
					stage.choose(monster, idx, skin, row)
					stage.transparent_bg = true
					stage._arena.visible = false
					stage._effects.visible = false
					stage._plinth.visible = false
					var key := skin * 64 + (Cast.FOE_OFFSET + idx if monster else Cast.FORMS * idx + row)
					var top := 1.0
					var bottom := 1.0
					var ticks := 0
					var frames := [1, 29, 40, 41, 42, 45, 51, 57, 63, 71] if not monster else [1, 34, 81, 95, 106, 110, 117, 124, 156, 181]
					for time in frames:
						while ticks < time:
							stage.update(1. / 60.)
							ticks += 1
						for k in stage.actors._layers:
							stage.actors._layers[k].node.visible = k == key
						await RenderingServer.frame_post_draw
						var picture := stage.get_texture().get_image()
						var rect := picture.get_used_rect()
						captures += 1
						_require(rect.has_area(), "Missing silhouette")
						top = minf(top, float(rect.position.y) / stage.size.y)
						bottom = minf(bottom, 1. - float(rect.end.y) / stage.size.y)
					var note := "skin%d/%s/%d head=%.3f foot=%.3f" % [skin, kind, row + 1, top, bottom]
					if top < .069 or bottom < .046 or kind == "boss" or selected>=0: print(note)
					_require(top >= .067 and bottom > .013, note)
					min_headroom = minf(min_headroom, top)
					min_footroom = minf(min_footroom, bottom)
	_require(captures>0, "No active actor selected")
	print("framing captures=%d head=%.3f foot=%.3f" % [captures, min_headroom, min_footroom])

func _commanders(args: PackedStringArray) -> void:
	if DisplayServer.get_name() == "headless":
		_require(false, "Commander review requires a rendered SubViewport")
		return
	var when := args[1].to_float() if args.size() > 1 else 2.14
	var pages := SubViewport.new()
	pages.size = Vector2i(2048, 576)
	pages.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(pages)
	var count := mini(Cast.FOE_STYLES.size(), Showcase.SKIN_COUNT)
	var gallery: Array[Turntable] = []
	for skin in count:
		var booth := Turntable.new()
		gallery.append(booth)
		root.add_child(booth)
		booth.choose(true, 6, skin)
		booth.set_showcase(true, listener, 2, true)
		booth.size = Vector2i(512, 288)
		var tile := TextureRect.new()
		tile.texture = booth.get_texture()
		tile.position = Vector2((skin % 4) * 512, floori(skin / 4.) * 288)
		tile.size = Vector2(booth.size)
		pages.add_child(tile)
		for frame in roundi(60. * when): booth.update(1. / 60.)
	for i in 12: await RenderingServer.frame_post_draw
	var shot := args[2].get_file().get_basename() if args.size() > 2 else "commanders"
	var dest := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(dest)
	var result := pages.get_texture().get_image().save_png(dest.path_join(shot + ".png"))
	print("commanders=", shot, " at=", when, " result=", result)
	_require(result == OK, "Commander gallery capture")
	# Then isolate the escort silhouettes without particle effects or floor.
	var margin := 1.
	for booth in gallery:
		booth._effects.visible = false
		booth._arena.visible = false
		booth.transparent_bg = true
		for key in booth.actors._layers:
			booth.actors._layers[key].node.visible = (key & 63) != Cast.FOE_OFFSET + 6
	for i in 2: await RenderingServer.frame_post_draw
	for booth in gallery:
		var rect := booth.get_texture().get_image().get_used_rect()
		_require(rect.has_area(), "Missing escorts " + str(booth.skin))
		var gap := minf(mini(rect.position.y, booth.size.y - rect.end.y) / float(booth.size.y),
			mini(rect.position.x, booth.size.x - rect.end.x) / float(booth.size.x))
		_require(gap >= .019, "Escort crop skin%d %.3f" % [booth.skin, gap])
		margin = minf(margin, gap)
	print("escort_margin=", margin)
	pages.queue_free()
	for booth in gallery: booth.queue_free()

func _ordnance() -> void:
	if DisplayServer.get_name() == "headless":
		_require(false, "Projectile framing requires a rendered SubViewport")
		return
	var args:=OS.get_cmdline_user_args()
	var selected:=args[1].to_int() if args.size()>1 and args[1].is_valid_int() else -1
	var samples:=0
	for skin in mini(Cast.TOWER_STYLES.size(), Showcase.TOWER_COUNT):
		if selected>=0 and selected!=skin: continue
		for row in 5:
			stage.choose(false,1,skin,row)
			stage.set_showcase(true,listener,3,true)
			stage.size=Vector2i(704,396)
			stage.transparent_bg=true
			stage._arena.visible=false
			stage._plinth.visible=false
			stage.actors.visible=false
			var top:=1.
			var apex:=0.
			for frame in 84:
				stage.update(1./60.)
				if frame<41: continue
				await RenderingServer.frame_post_draw
				var rect:=stage.get_texture().get_image().get_used_rect()
				samples+=1
				if rect.has_area() and float(rect.position.y)/stage.size.y < top:
					top=float(rect.position.y)/stage.size.y
					apex=stage._match.stage_time
			var note:="ordnance skin%d/%d top=%.3f at=%.3f" % [skin,row+1,top,apex]
			print(note)
			_require(top<1. and top>.025,note)
	_require(samples>0,"No active missile selected")
	print("ordnance captures=",samples)

func _capture(args: PackedStringArray) -> void:
	var foe := args[0] == "foe"
	var skin := args[1].to_int()
	var idx := (Cast.ENEMIES if foe else Cast.TOWERS).find(args[2])
	var row := args[3].to_int()
	var at := args[4].to_float()
	stage.choose(foe, idx, skin, row)
	if at >= 0.:
		stage.set_showcase(true, listener, 3, true)
		for i in roundi(at * 60.):
			stage.update(1. / 60.)
	if args.size() > 6:
		stage.spin = args[6].to_float()
		if args.size() > 7: stage.pitch = args[7].to_float()
		if args.size() > 8: stage.zoom = args[8].to_float()
		stage.update(0.)
	print("guide_action=", stage.showcase, " elapsed=", stage._match.stage_time, " sounds=", listener.calls)
	if DisplayServer.get_name() == "headless": return
	for i in 8:
		await RenderingServer.frame_post_draw
	var image := stage.get_texture().get_image()
	var path := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(path)
	var filename := args[5].get_file().get_basename() + ".png"
	var result := image.save_png(path.path_join(filename))
	print("guide=", filename, " size=", image.get_size(), " result=", result)
	_require(result == OK, "Could not save capture")
