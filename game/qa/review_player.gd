extends SceneTree
## Independent local-input walkthrough. Uses the live scene, HUD hit targets,
## camera projection, game speed controls and an isolated archive on disk.
## godot --path game --audio-driver Dummy --disable-vsync --fixed-fps 8
##       --script res://qa/review_player.gd -- 1 first
## The first user argument is the island, the second is a filename label.
## Add loss for a failed run and a fresh start, or smoke for the first store.
## Add no-images or brief to reduce the number of evidence files.
## casual keeps the default targeting and skips the meteor. gallery opens
## every available guardian form and enemy using the live guide controls.
## lineup=454545 picks each replacement in the live shop and checks persistence.
## Add focus to casual to change only bolt and sun priority at the final wave.
## Add breaker to casual to change only the bolt tower's ultimate branch.
## escort captures the leader, the first overlap hotspot, victory and resume.
## planning tests the tactical pause, building, menus and a suspended meteor.
## signals samples live boss actions and captures the final transition.
## Add one-speed to samples to see the final wave at native 1x speed.
## Add orders to signals to inspect the special action of each live boss.
## Use checkpoint with signals orders one-speed to reopen during the final action.
## next-map leaves the results page, visits another map and restores victory.
## conflict simulates a second writer changing music in the isolated QA folder.

const Main := preload("res://main.tscn")
const ORDER := [0, 3, 1, 2, 4, 5]
const RATIOS := [0.14, 0.47, 0.68, 0.26, 0.76, 0.36]
var app
var island := 1
var label := "first"
var directory := ""
var errors := 0
var checks := 0
var active_boss := false
var snapshots := 0
var retired := false
var frames := 0
var last_pointer := Vector2.ZERO
var args := OS.get_cmdline_user_args()
var casual := args.has("casual")
var final_focus := args.has("focus")
var breaker := args.has("breaker")
var leaders := {}
var dense_frames := 0
var leader_frames := 0
var peak_bars := 0
var lineup := ""
var first_branch := 0
var final_branch := 0


func _initialize() -> void:
	if not args.is_empty():
		island = args[0].to_int()
	if args.size() > 1:
		label = args[1].validate_filename()
	for arg in args:
		if arg.begins_with("lineup="):
			lineup = arg.get_slice("=", 1)
	directory = ProjectSettings.globalize_path("res://../scratch/review_%d_%d" % [
		Time.get_unix_time_from_system(), OS.get_process_id()])
	print("REVIEW ", label, " archive ", directory)
	call_deferred("_run")


func _assert(value: bool, message: String, fatal := false) -> void:
	checks += 1
	if value:
		return
	errors += 1
	print("REVIEW ISSUE  ", message, "  page=", app.page, "  wave=", app.sim.wave,
		"  t=", snappedf(app.sim.elapsed, 0.01))
	if fatal:
		retired = true
		quit(2)


func _wait(n := 1) -> void:
	for i in n:
		await process_frame
		frames += 1
		if frames > 15000:
			_assert(false, "walkthrough timeout", true)
			return


func _photo(name: String) -> void:
	if args.has("no-images") or retired:
		return
	if args.has("signals") and not name.begins_with("signals-") and not (name == "victory" and args.has("conflict")):
		return
	if args.has("brief") and name not in ["map", "branches", "final-boss", "victory", "resumed", "defeat"]:
		return
	if args.has("escort") and name not in ["final-boss", "escort", "victory", "resumed"]:
		return
	# The encounter loop wakes at process_frame, with the last game frame
	# already presented. Another tick at 3x can miss a 0.65 s action entirely.
	if not name.begins_with("signals-order-") and name != "signals-short":
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := ProjectSettings.globalize_path("res://../evidence/review-%s-%s.png" % [label, name])
	_assert(image != null and image.save_png(path) == OK, "could not capture " + name)
	snapshots += 1
	print("REVIEW PHOTO ", name, "  page=", app.page, "  frame=", frames, "  wave=", app.sim.wave,
		"  t=", snappedf(app.sim.elapsed, 0.01), "  size=", image.get_size())


func _launch(guest_checks := false) -> void:
	app = Main.instantiate()
	if not app.get_script() or not app.get_script().can_instantiate():
		push_error("Review cannot start because the main scene failed to load")
		retired = true
		app.free()
		quit(2)
		return
	app.qa = true
	app.qa_folder = directory
	root.add_child(app)
	await _wait(12)
	if guest_checks:
		_assert(app.page == "title" and app.qa and app.guest and not app.book.persisted
			and app.book.runs.is_empty() and app.book.best.is_empty(), "fresh guest title", true)
		if retired:
			return
		# Keep an accidental future write inside the isolated test directory.
		app.book.folder = directory
	else:
		_assert(app.page == "title" and app.qa and app.book.folder == directory, "fresh isolated title", true)
	_assert(island >= 0 and island < app.OPEN_MAPS, "requested map unavailable", true)
	_assert(not app.book.incomplete and app.book.fault == "", "unexpected archive warning")


func _close() -> void:
	app.sound.silence()
	app.queue_free()
	var drained := Time.get_ticks_msec() + 350
	while Time.get_ticks_msec() < drained:
		await _wait()


func _key(code: Key) -> void:
	for state in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = state
		root.push_input(event, true)
	await _wait(2)


func _motion(p: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = p
	event.global_position = p
	event.relative = p - last_pointer
	root.push_input(event, true)
	last_pointer = p


func _button(p: Vector2, button: MouseButton, down: bool, shift := false) -> void:
	var event := InputEventMouseButton.new()
	event.position = p
	event.global_position = p
	event.button_index = button
	event.pressed = down
	event.shift_pressed = shift
	root.push_input(event, true)


func _tap(p: Vector2, button := MOUSE_BUTTON_LEFT, shift := false) -> void:
	_motion(p)
	_button(p, button, true, shift)
	_button(p, button, false, shift)
	await _wait(2)


func _drag(start: Vector2, end: Vector2, button: MouseButton) -> void:
	_motion(start)
	_button(start, button, true)
	for i in range(1, 6):
		_motion(start.lerp(end, i / 5.0))
		await _wait()
	_button(end, button, false)
	await _wait(3)


func _page_for(action: String) -> void:
	if app.hud.bounds(action).has_area(): return
	if action.begins_with("view_"):
		var span: int = 4 if app.display.foe else app.hud.PAGE_ROWS
		var skin := int(action.get_slice("_", 2))
		await _press("shelf%d" % (skin - skin % span))
	elif action.begins_with("shop_"):
		await _press("rack%d" % floori(float(action.get_slice("_", 2)) / app.hud.PAGE_ROWS))
	elif action.begins_with("map") and action.substr(3).is_valid_int():
		await _press("isles%d" % floori(float(action.substr(3)) / 6.))


func _press(action: String) -> void:
	await _page_for(action)
	var box: Rect2 = app.hud.bounds(action)
	var center := box.get_center()
	if not box.has_area() or app.hud.at(center) != action:
		await _photo("blocked-" + action)
		_assert(false, "missing or obscured hit target " + action + " (found " + app.hud.at(center) + ")", true)
		return
	await _tap(center)
	if action in ["continue","confirm","new","resume"]:
		# A threaded load runs on wall time even when 120 fixed frames play
		# in a fraction of a second. Record the delay separately.
		var started:=Time.get_ticks_msec()
		while app._launch>=0 and Time.get_ticks_msec()-started<4500 and not retired:
			await _wait()
		if Time.get_ticks_msec()-started>100:
			print("MAP WAIT ",app.map_choice," ms ",Time.get_ticks_msec()-started," pending ",app._in_flight)
		_assert(app._launch<0,"deferred entry timed out",true)


func _grid(prefix: String, width: int) -> void:
	for row in (app.Battle.SKIN_COUNT if width == 7 else app.Battle.TOWER_COUNT):
		await _page_for("%s_0_%d" % [prefix, row])
		for i in width:
			if width == 6 and app.stock[i][row].is_empty(): continue
			var name := "%s_%d_%d" % [prefix, i, row]
			var box: Rect2 = app.hud.bounds(name)
			_assert(box.has_area() and root.get_visible_rect().encloses(box)
				and app.hud.at(box.get_center()) == name, "visible and accessible " + name)


func _gallery(foes: bool) -> void:
	var width := 7 if foes else 6
	await _grid("view", width)
	if not args.has("gallery"):
		return
	for row in (app.Battle.SKIN_COUNT if width == 7 else app.Battle.TOWER_COUNT):
		await _page_for("view_0_%d" % row)
		for i in width:
			if not foes and app.stock[i][row].is_empty(): continue
			await _press("view_%d_%d" % [i, row])
			_assert(app.display.skin == row and app.display.index == i and app.display.foe == foes,
				"switch guide item")
			if foes:
				continue
			for form in 5:
				await _press("evolve%d" % form)
				_assert(app.display.row == form, "switch guide form")


func _menu_checks() -> void:
	await _photo("title")
	await _press("guide")
	await _gallery(false)
	var last: int = app.Battle.SKIN_COUNT - 1
	await _press("view_1_%d" % (app.Battle.TOWER_COUNT - 1))
	await _key(KEY_RIGHT)
	_assert(app.display.skin == 0 and app.display.index == 0, "wrap last defender to first")
	await _key(KEY_LEFT)
	_assert(app.display.skin == app.Battle.TOWER_COUNT - 1 and app.display.index == 1, "wrap first defender to last")
	await _press("evolve4")
	_assert(app.display.skin == app.Battle.TOWER_COUNT - 1 and app.display.row == 4, "guide evolution")
	var orbit: Vector2 = app.hud.bounds("orbit").get_center()
	var spin: float = app.display.spin
	await _drag(orbit, orbit + Vector2(139, -27), MOUSE_BUTTON_LEFT)
	await _tap(orbit, MOUSE_BUTTON_WHEEL_UP)
	_assert(absf(spin - app.display.spin) > 10.0 and app.display.zoom != 1.0, "guide drag and zoom")
	await _photo("guide")
	await _press("show_foes")
	await _gallery(true)
	await _press("view_6_%d" % last)
	_assert(app.display.skin == last and app.display.index == 6 and app.display.foe, "last boss guide")
	await _key(KEY_RIGHT)
	_assert(app.display.skin == 0 and app.display.index == 0, "wrap last enemy to first")
	await _key(KEY_LEFT)
	_assert(app.display.skin == last and app.display.index == 6, "wrap first enemy to last")
	await _photo("boss-guide")
	await _key(KEY_ESCAPE)
	await _press("options")
	await _press("set_rightbar_1")
	await _press("section1")
	var slider: Rect2 = app.hud.bounds("slide_music").grow(-13.0)
	var at_half := slider.get_center()
	var start: int = app.book.prefs.music
	await _tap(at_half, MOUSE_BUTTON_RIGHT)
	_assert(app.book.prefs.music == start, "right click on sound slider changed music volume")
	if app.page != "options":
		await _press("options")
		await _press("section1")
	await _drag(slider.position + slider.size * 0.25, slider.position + slider.size * 0.75, MOUSE_BUTTON_LEFT)
	_assert(app.book.prefs.music == 75, "dragging the slider to 75 percent")
	await _press("minus_music")
	_assert(app.book.prefs.music == 70, "incremental music adjustment")
	await _photo("sound")
	await _press("section2")
	await _press("toggle_motion")
	await _press("toggle_flashes")
	_assert(not app.book.prefs.motion and not app.book.prefs.flashes, "accessibility toggles")
	await _press("cancel")
	await _press("help")
	await _photo("help")
	await _key(KEY_ESCAPE)
	await _press("quit")
	await _press("cancel")
	_assert(app.page == "title", "cancel quit")
	await _key(KEY_ENTER)
	_assert(app.page == "maps", "one Enter from title skipped map choice")
	if app.page == "battle":
		await _photo("enter-skip")
		await _key(KEY_P)
		await _press("menu")
	if app.page == "title":
		await _press("maps")
	_assert(app.page == "maps", "map menu", true)
	await _page_for("map%d" % (app.OPEN_MAPS - 1))
	var last_row: Rect2 = app.hud.bounds("map%d" % (app.OPEN_MAPS - 1))
	for option in 3:
		var button: Rect2 = app.hud.bounds("difficulty%d" % option)
		_assert(button.has_area() and last_row.has_area() and not last_row.intersects(button),
			"difficulty %d clear of final map" % option)
	var previous: int = app.map_choice
	await _key(KEY_RIGHT)
	_assert(app.map_choice == (previous + 1) % app.OPEN_MAPS, "keyboard next map")
	await _key(KEY_LEFT)
	_assert(app.map_choice == previous, "keyboard previous map")
	await _press("difficulty2")
	_assert(app.difficulty == 2, "challenge button")
	await _press("difficulty0")
	await _press("map%d" % island)
	for i in 120:
		await _wait()
		if app._map==island:break
	await _wait(5)
	await _photo("map")
	await _press("new")
	if app.page == "replace":
		await _press("confirm")
	await _wait(6)
	_assert(app.page == "battle" and app.sim.map_id == island and app.sim.gold == 445, "start selected game", true)
	await _photo("rightbar")


func _spot(index: int, margin := 0.) -> Vector2:
	var path: PackedVector2Array = app.island.path
	var focus := path[floori(path.size() * RATIOS[index])]
	var best := INF
	var chosen := Vector2.ZERO
	for ix in range(-29, 30):
		for iz in range(-17, 18):
			var aim := Vector2(ix, iz) * 0.5
			var score := focus.distance_squared_to(aim)
			if score >= best:
				continue
			var p: Vector2 = app.cam.project(aim)
			var ground: Vector2 = app.cam.terrain(p)
			if app.hud.at(p) != "" or not root.get_visible_rect().has_point(p):
				continue
			if app.island.can_build(ground) and app.sim.can_place(ground):
				if margin>0.:
					var clear:=true
					for i in 8:
						var q:Vector2=app.cam.terrain(p+Vector2.from_angle(TAU*i/8.)*margin)
						if not app.island.can_build(q) or not app.sim.can_place(q):
							clear=false
							break
					if not clear:continue
				best = score
				chosen = p
	_assert(best < INF, "legal visible ground", true)
	return chosen


func _target(unit: Dictionary) -> void:
	if app.selected == unit.id:
		return
	if app.selected or not app.tool.is_empty():
		await _key(KEY_ESCAPE)
	var p: Vector2 = app.cam.project(unit.pos, 0.20)
	await _tap(p)
	_assert(app.selected == unit.id, "could not select tower %d" % unit.id, true)


func _placement_checks() -> void:
	var center: Vector2 = app.hud.mid
	var yaw: float = app.cam.yaw
	var home_span: float = app.cam.goal_span
	await _drag(center, center + Vector2(-105, 59), MOUSE_BUTTON_RIGHT)
	_assert(absf(app.cam.yaw - yaw) > 12.0, "right drag orbit")
	await _tap(center, MOUSE_BUTTON_WHEEL_UP)
	_assert(app.cam.goal_span < home_span and app.cam.span < home_span, "wheel zoom")
	var view: Vector3 = app.cam.centre
	await _drag(center, center + Vector2(146, -95), MOUSE_BUTTON_MIDDLE)
	_assert(app.cam.centre.distance_to(view) > 0.8, "middle drag pan")
	await _key(KEY_R)
	await _wait(8)
	_assert(absf(app.cam.yaw - yaw) < 0.1 and absf(app.cam.span - home_span) < 0.1, "restore camera")
	await _key(KEY_H)
	await _key(KEY_1)
	await _tap(center)
	_assert(not app.hud.screen_shown and app.sim.towers.is_empty() and app.tool == "", "hidden interface ignores purchase")
	await _key(KEY_H)
	await _key(KEY_SPACE)
	_assert(app.sim.phase == "ready", "start requires a tower")
	await _key(KEY_F)
	_assert(app.tool == "", "no empty meteor")
	await _key(KEY_1)
	var road: Vector2 = app.cam.project(app.island.path[10])
	await _tap(road)
	_assert(app.tool == "bolt" and app.sim.gold == 445 and app.sim.towers.is_empty(), "road rejected, no charge")
	await _photo("blocked")
	await _tap(road, MOUSE_BUTTON_RIGHT)
	_assert(app.tool == "", "right click cancel")
	await _key(KEY_TAB)
	_assert(app.hud.toast_left <= 0.0 or app.hud.toast == "", "placement warning remained over shop")
	await _grid("shop", 6)
	await _page_for("shop_0_0")
	var preset := ""
	for skin in app.skins:
		preset += str(skin)
	_assert(preset == app.Battle.RECOMMENDED_LINEUP, "recommended lineup " + preset)
	await _tap(app.hud.bounds("shop_4_3").get_center(), MOUSE_BUTTON_WHEEL_UP)
	await _photo("shop")
	await _press("shop_0_3")
	_assert(app.page == "battle" and app.tool == "bolt" and app.skins[0] == 3, "oddity quick-bar selection")
	await _key(KEY_ESCAPE)
	await _press("shop")
	await _press("shop_0_1")
	_assert(app.page == "battle" and app.tool == "bolt" and app.skins[0] == 1, "shop replacement")
	var chosen := _spot(0)
	await _tap(chosen, MOUSE_BUTTON_LEFT, true)
	_assert(app.sim.towers.size() == 1 and app.tool == "bolt" and app.sim.towers[0].skin == 1, "shift purchase", true)
	await _tap(chosen)
	_assert(app.sim.gold == 335 and app.sim.towers.size() == 1, "tower overlap rejected")
	await _key(KEY_ESCAPE)
	await _target(app.sim.towers[0])
	await _key(KEY_U)
	await _key(KEY_DELETE)
	_assert(app.selling and app.sim.towers[0].level == 2, "keyboard upgrade and sell preview")
	await _photo("sell")
	await _key(KEY_ESCAPE)
	_assert(not app.selling and app.selected != 0, "cancel sale without losing selection")
	await _press("sell")
	await _press("confirm_sell")
	_assert(app.sim.gold == 445 and app.sim.towers.is_empty(), "refund before first wave")
	await _press("shop")
	await _press("shop_0_0")
	await _key(KEY_ESCAPE)
	if not lineup.is_empty():
		if lineup.length() != 6:
			_assert(false, "six replacement digits required", true)
			return
		for i in 6:
			var skin := "0123456789ABCDEF".find(lineup[i].to_upper())
			if skin < 0 or skin >= app.Battle.TOWER_COUNT:
				_assert(false, "unavailable shop replacement", true)
				return
			if app.skins[i] == skin:
				continue
			await _press("shop")
			await _press("shop_%d_%d" % [i, skin])
			_assert(app.skins[i] == skin, "quick bar changes to " + lineup)
			await _key(KEY_ESCAPE)
		await _photo("custom")
	await _press("forecast")
	_assert(app.hud.preview_open and app.next_wave.variants.mite.size() == 2, "mixed opening preview")
	await _photo("forecast")
	await _key(KEY_ESCAPE)


func _prepare() -> void:
	# Only read the live cash, visible unit data, and public geometry.
	# Actions go through the displayed controls, not simulation commands.
	var cap := mini(6, app.sim.wave + 2)
	var actions := 0
	while app.sim.towers.size() < cap:
		var i: int = app.sim.towers.size()
		var slot: int = ORDER[i]
		var card: Dictionary = app.stock[slot][app.skins[slot]]
		if app.sim.gold < card.price:
			break
		if i % 2:
			await _press("pick%d" % slot)
		else:
			await _key(KEY_1 + slot)
		await _tap(_spot(i))
		actions += 1
		_assert(app.sim.towers.size() == i + 1, "build %d via live shop" % i, true)
		if retired:
			return
		_assert(app.sim.towers[i].skin == app.skins[slot], "bought the displayed character")
	for t in app.sim.towers:
		if (not casual or (final_focus and app.sim.wave == 19)) and t.kind in ["bolt", "sun"] and t.priority != 1:
			await _target(t)
			await _press("aim1")
			_assert(t.priority == 1, "strongest target")
			await _key(KEY_ESCAPE)
	for rank in range(2, 5):
		for unit in app.sim.towers:
			if casual and app.sim.wave > 0 and actions >= 2:
				return
			if unit.level != rank - 1:
				continue
			var branch := 0
			if rank == 4:
				branch = 1 if casual or unit.kind in ["sun", "arc", "mortar"] else 2
				if breaker and unit.kind == "bolt":
					branch = 2
			var next: Dictionary = app.sim.info(unit.kind, rank, branch, unit.skin)
			if app.sim.gold < next.price:
				continue
			await _target(unit)
			if rank == 4 and unit.kind == "bolt":
				await _photo("branches")
			await _press("upgrade%d" % branch)
			actions += 1
			_assert(unit.level == rank and unit.branch == branch, "upgrade step", true)
			if rank == 4:
				if first_branch == 0:
					first_branch = app.sim.wave + 1
				final_branch = app.sim.wave + 1
			await _key(KEY_ESCAPE)
	if app.sim.wave == 0:
		_assert(app.sim.gold == 45, "first wave budget")
		await _key(KEY_5)
		_assert(app.sim.gold == 45 and app.tool == "" and app.sim.towers.size() == 2,
			"unaffordable purchase did not deduct gold or activate placement")


func _resume_checks(endless: bool, action: Dictionary = {}) -> void:
	await _key(KEY_P)
	_assert(app.page == "pause", "P pauses the game", true)
	var time: float = app.sim.elapsed
	var cooldown: float = app.sim.skill_cd
	var gold: int = app.sim.gold
	var lives: int = app.sim.lives
	var count: int = app.sim.enemies.size()
	var previous: Array = Array(app.skins).duplicate()
	var wave: int = app.sim.wave
	var label_text := ("无尽 " if endless else "") + "第 %d 波" % wave
	_assert(app.Interface.run_title(app.sim) == label_text, "pause matches the active wave")
	await _wait(4)
	_assert(app.sim.elapsed == time, "pause does not advance combat")
	if not endless:
		await _photo("pause")
		await _press("restart")
		await _press("cancel")
		_assert(app.page == "pause" and app.sim.gold == gold, "cancel restart")
		await _press("options")
		await _press("section0")
		await _press("set_rightbar_0")
		await _press("cancel")
	await _press("menu")
	await _wait(5)
	_assert(app.page == "title" and app.book.last == island * 3, "save and return to menu")
	await _close()
	await _launch()
	if retired:
		return
	_assert(app.book.prefs.music == 70 and not app.book.prefs.rightbar, "persist settings")
	_assert(Array(app.skins) == previous, "all six shop selections persist")
	var saved: Dictionary = app.book.runs[app.book.last].state
	_assert(app.Interface.run_title(saved) == label_text
		and app.Interface.run_title(saved, true) == "继续" + label_text, "home and map match active pause")
	if endless:
		await _photo("continue")
		await _press("maps")
		await _press("map%d" % island)
		await _press("difficulty1")
		_assert(not app.hud.bounds("resume").has_area(), "different difficulty isolated")
		await _press("difficulty0")
		await _press("new")
		_assert(app.page == "replace", "overwrite asks confirmation")
		await _press("cancel")
		await _press("resume")
	else:
		await _press("continue")
	await _wait(5)
	_assert(app.page == "pause" and app.sim.wave == wave and app.sim.endless == endless, "resume paused at the saved wave", true)
	_assert(absf(app.sim.elapsed - time) < 0.00001 and app.sim.enemies.size() == count
		and app.sim.gold == gold and app.sim.lives == lives, "resume preserves time, attackers, cash and health")
	if not action.is_empty():
		var restored: Dictionary = {}
		for e in app.sim.enemies:
			if e.id == action.id:
				restored = e
				break
		_assert(not restored.is_empty() and restored.signature == action.signature
			and restored.combo == action.combo and restored.calls == action.calls
			and is_equal_approx(restored.act_left, action.act_left)
			and is_equal_approx(restored.stun, action.stun)
			and is_equal_approx(app.sim.skill_cd, cooldown), "resume preserves the action exactly", true)
		print("ORDER RESUME skin=", action.signature, " calls=", action.calls,
			" combo=", action.combo, " remaining=", action.act_left, " cd=", cooldown)
		if retired:
			return
	await _key(KEY_SPACE)
	_assert(app.page == "battle" and app.sim.phase == "active", "space resumes")
	if not action.is_empty():
		_assert(app.speed == 1 and app.boss.get("id", 0) == action.id
			and app.boss.calls == action.calls, "resume without summoning twice")
		await _photo("signals-reopened")
		return
	await _key(KEY_X)
	await _press("speed")
	_assert(app.speed == 3, "keyboard and button speed changes")


func _near_boss() -> int:
	# Count projected health-bar centres that would cover the boss without
	# the HUD exclusion. Check the rendered hotspot separately by eye.
	var rect: Rect2 = app.hud.boss_bounds()
	var count := 0
	for enemy in app.sim.enemies:
		if enemy.kind == "boss" or (enemy.hp == enemy.max_hp and enemy.shield <= 0.0):
			continue
		var h: float = app.actors.enemy_height(enemy.kind) * 1.66 + 0.36
		if rect.has_point(app.cam.project(enemy.pos, h)):
			count += 1
	leader_frames += 1
	peak_bars = maxi(peak_bars, count)
	dense_frames += int(count > 0)
	return count


# Observe presented gameplay independently of the input driver. Casting a
# meteor awaits four frames for keyboard and mouse events. Those frames still
# show the telegraph, but are not iterations of the walkthrough loop.
var _windups: Dictionary = {}

func _sample_warning() -> void:
	if retired or not is_instance_valid(app) or app.page != "battle" or app.planning:
		return
	if app.boss.is_empty() or not app.hud.screen_shown:
		return
	var e: Dictionary = app.boss
	if e.calls >= app.Battle.RALLY_LIMIT or e.pulse > app.Battle.RALLY_WINDUP:
		return
	var key := Vector3i(app.sim.wave, e.id, e.calls + 1)
	var sample: Vector2i = _windups.get(key, Vector2i.ZERO)
	_windups[key] = sample + Vector2i(1, int(e.pulse <= 1.05))

func _campaign() -> void:
	if args.has("signals"):
		RenderingServer.frame_post_draw.connect(_sample_warning)
	for n in range(1, 21):
		if retired:
			return
		_assert(app.page == "battle" and app.sim.phase == "ready", "ready for wave %d" % n, true)
		await _prepare()
		if n == 20 and args.has("one-speed"):
			await _press("speed")
			_assert(app.speed == 1, "native speed for the finale")
		if n == 20 and args.has("conflict"):
			# The only independent writer in this test touches our own new
			# QA profile. It never writes a campaign or mutates a live battle.
			_assert(app.qa and app.book.folder == directory and not directory.is_empty(), "QA folder", true)
			if retired:
				return
			var peer = app.Archive.new(directory)
			peer.prefs.music = 41
			_assert(peer.save_profile(), "second instance saves its settings", true)
		if n == 1:
			await _key(KEY_SPACE)
			var lower: Rect2 = app.hud.bounds("pause_battle")
			_assert(lower.has_area() and lower.get_center().y > app.hud.mid.y, "separate bottom pause hotspot")
			if lower.has_area():
				await _press("pause_battle")
				_assert(app.page == "battle" and app.planning, "lower button pauses for planning")
				var frozen: float = app.sim.elapsed
				await _wait(3)
				_assert(app.sim.elapsed == frozen, "planning freezes combat")
				await _key(KEY_SPACE)
				_assert(app.page == "battle" and not app.planning and app.sim.elapsed > frozen,
					"space resumes planning")
			await _wait(24)
			await _resume_checks(false)
		else:
			await _press("start")
		var cast := false
		var photographed := false
		var checked_boss := false
		var escort := false
		var calls := 0
		var first_rage := 0.0
		var photographed_cue := false
		var advancing := 0
		var summons := []
		var boss_time := 0.0
		var generation := -1
		var act_frames := 0
		var overlap := 0
		var best_combo := 0
		var seen_action := false
		var breaker_photo := false
		var reopened := false
		for tick in 1200:
			if app.sim.phase != "active":
				break
			if not app.boss.is_empty() and not leaders.has(n):
				leaders[n] = app.boss.skin
				_assert(app.boss.skin == app.sim.preview(n).skins.boss, "live boss matches forecast")
				var rect: Rect2 = app.hud.boss_bounds()
				_assert(rect.has_area() and rect.has_point(app.cam.project(app.boss.pos, 1.5)),
					"HUD excludes the boss body")
			if not app.boss.is_empty():
				var crowded := _near_boss()
				if args.has("signals"):
					var e: Dictionary = app.boss.duplicate()
					boss_time = e.age
					if args.has("orders"):
						if generation < 0:
							generation = e.signature
							_assert(generation == e.skin and not app.Battle.boss_tip(generation).is_empty(),
								"new boss uses the correct action")
						if e.act_left > 0.0:
							act_frames += 1
							best_combo = maxi(best_combo, e.combo)
							overlap += int(e.calls < app.Battle.RALLY_LIMIT and e.pulse <= app.Battle.RALLY_WINDUP)
							if not seen_action:
								seen_action = true
								await _photo("signals-order-%d" % generation)
							elif generation == 6 and not breaker_photo and e.combo == app.Battle.BREAK_HITS:
								breaker_photo = true
								await _photo("signals-short")
							if n == 20 and args.has("checkpoint") and not reopened and app.speed == 1:
								if generation != 6 or (e.combo > 0 and e.combo < app.Battle.BREAK_HITS):
									reopened = true
									await _resume_checks(false, e)
									if retired:
										return
					if not photographed_cue and n == 20 and calls == 0 and e.pulse > .7 and e.pulse <= 1.1:
						photographed_cue = true
						await _photo("signals-windup")
					if e.rage and first_rage == 0.0:
						first_rage = e.age
						if n == 20:
							await _photo("signals-rage")
					if e.calls > calls:
						calls = e.calls
						var sample: Vector2i = _windups.get(Vector3i(n, e.id, calls), Vector2i.ZERO)
						var telegraph := sample.x
						var gesture := sample.y
						summons.append([snappedf(e.age, .01), roundi(100.0 * e.dist / app.sim.path_length),
							telegraph, crowded, app.sim.enemies.size(), gesture])
						var readable: bool = telegraph >= 3 and gesture >= 2
						if app.speed == 1:
							readable = telegraph >= 12 and gesture >= 7
						_assert(readable, "summon %d in wave %d had a full warning" % [calls, n])
						if n == 20 and calls == 1 and not args.has("orders"):
							await _photo("signals-call")
					advancing += int(e.rage and e.velocity > e.speed)
				if not escort and n == 20 and crowded >= 4 and app.boss.calls > 0:
					escort = true
					await _photo("escort")
			if n in [5, 20] and not app.boss.is_empty() and not checked_boss and app.boss.dist > 4.0:
				checked_boss = true
				if n == 20:
					await _photo("final-boss")
				if not casual:
					await _key(KEY_F)
					if app.tool == "meteor" and not app.boss.is_empty():
						await _tap(app.cam.project(app.boss.pos))
						cast = app.sim.skill_cd > 0.0
						active_boss = active_boss or cast
			if n in [7, 17] and not photographed and app.sim.enemies.size() >= 9:
				photographed = true
				await _photo("wave-%d" % n)
			await _wait()
		if args.has("signals") and boss_time > 0.0:
			print("SIGNAL W", n, " skin=", leaders[n], " last=", snappedf(boss_time, .01),
				" rage=", snappedf(first_rage, .01), " fast_frames=", advancing,
				" [time,route%,warning,hidden_bars,live,gesture] ", summons)
			if args.has("orders"):
				_assert(seen_action and act_frames > 0, "live signature action on wave %d" % n)
				if n == 20 and args.has("checkpoint"):
					_assert(reopened, "checked recovery during a live commander action")
				print("ORDER W", n, " id=", generation, " actions=", calls, " frames=", act_frames,
					" overlap=", overlap, " combo=", best_combo)
		print("REVIEW WAVE ", n, "  phase=", app.sim.phase, "  lives=", app.sim.lives,
			"  gold=", app.sim.gold, "  kills=", app.sim.kills, "  towers=", app.sim.towers.size())
		_assert(app.sim.phase == ("victory" if n == 20 else "ready"), "failed wave %d" % n, true)
		_assert(not app.hud.boss_bounds().has_area(), "HUD exclusion cleared after wave %d" % n)
		await _wait(2)
	print("REVIEW LEADERS ", leaders, "  casual=", casual, "  boss frames=", leader_frames,
		"  potential occlusion=", dense_frames, "  peak hidden bars=", peak_bars,
		"  first and last branch W", first_branch, "-", final_branch)
	_assert(leaders.size() == 4 and leaders.get(20, -1) == app.sim.home_skin, "four leaders and home finale")
	var distinct := {}
	for wave in [5, 10, 15, 20]:
		var skin: int = leaders.get(wave, -1)
		_assert(skin >= 0 and skin < app.Battle.SKIN_COUNT and not distinct.has(skin),
			"different boss on wave %d" % wave)
		distinct[skin] = true
	if casual:
		_assert(not active_boss and app.sim.skill_cd == 0.0, "no skill used")
		for unit in app.sim.towers:
			var expected := 1 if final_focus and unit.kind in ["bolt", "sun"] else 0
			var choice := 2 if breaker and unit.kind == "bolt" else 1
			_assert(unit.priority == expected and unit.branch == choice, "target priority and branches")
	else:
		_assert(active_boss, "cast a meteor at a live boss")
	await _wait(20)
	_assert(app.page == "victory" and app.stars >= 1, "victory screen", true)
	_assert(app.Interface.run_title(app.sim) == "已通关"
		and app.Interface.run_title(app.sim, true) == "查看通关结算", "victory resume label")
	await _photo("victory")
	if args.has("next-map"):
		var stars: int = app.stars
		var kills: int = app.sim.kills
		var coins: int = app.sim.gold
		await _press("next")
		await _wait(5)
		_assert(app.page == "maps" and app.map_choice == (island + 1) % app.OPEN_MAPS
			and not app.hud.bounds("resume").has_area(), "advance to next map without opening a new slot", true)
		if retired:
			return
		await _photo("next-map")
		await _press("map%d" % island)
		await _press("difficulty0")
		await _press("new")
		_assert(app.page == "replace", "completed map also asks before replacement")
		await _press("cancel")
		await _press("cancel")
		_assert(app.page == "title", "return from map selection to title")
		await _close()
		await _launch()
		if retired:
			return
		_assert(app.book.last == island * 3 and app.book.runs.size() == 1,
			"checking the next map never discards the won slot")
		await _press("continue")
		await _wait(5)
		_assert(app.page == "victory" and app.sim.phase == "victory" and app.stars == stars
			and app.sim.kills == kills and app.sim.gold == coins and app.sim.map_id == island,
			"reopening a victory preserves the result", true)
		if retired:
			return
		await _photo("reopened-win")
	if args.has("conflict"):
		print("CONFLICT victory stars=", app.stars, " fault=", app.book.fault,
			" warning=", app.book.has_save_warning(), " toast_seconds=", app.hud.toast_left)
	await _press("endless")
	_assert(app.page == "battle" and app.sim.endless and app.next_wave.wave == 21, "continue into endless", true)
	_assert(app.Interface.run_title(app.sim) == "无尽 第 21 波", "endless preparation shows next wave")
	if args.has("conflict"):
		var fresh = app.Archive.new(directory)
		var score: Dictionary = fresh.score(island * 3)
		var saved: Dictionary = fresh.runs[island * 3].state
		print("CONFLICT reopen stars=", score.stars, " best=", score.wave, " music=", fresh.prefs.music,
			" run=", app.Interface.run_title(saved), " warning=", app.book.has_save_warning())
		_assert(fresh.prefs.music == 41, "other instance's settings are preserved")
		_assert(score.stars == app.stars and score.wave == 20 and not app.book.has_save_warning(),
			"milestone persisted together with the other instance's settings")
		return
	await _press("auto")
	await _wait(22)
	_assert(app.sim.wave == 21 and app.sim.phase == "active", "automatic wave 21", true)
	await _press("auto")
	await _wait(26)
	await _photo("endless")
	await _resume_checks(true)
	await _photo("resumed")
	for i in 1200:
		if app.sim.phase != "active":
			break
		await _wait()
	_assert(app.sim.wave == 21 and app.sim.phase == "ready" and app.book.score(island * 3).wave == 21,
		"wave 21 completed after reopening")
	_assert(app.book.score(island * 3).stars > 0 and app.book.fault == "", "endless retains stars and archive health")
	await _key(KEY_P)
	_assert(app.Interface.run_title(app.sim) == "无尽 第 22 波", "pause between endless waves")
	await _photo("endless-pause")


func _loss() -> void:
	# Place a tower very far from the entrance and sell it before the first
	# target appears in range. This exercises loss without changing game state.
	var slot := island * 3 + 2
	await _press("maps")
	await _press("map%d" % island)
	await _press("difficulty2")
	await _press("new")
	await _wait(6)
	_assert(app.page == "battle" and app.sim.lives == 12 and app.sim.gold == 345,
		"start challenge", true)
	await _key(KEY_1)
	await _tap(_spot(4))
	_assert(app.sim.towers.size() == 1, "challenge tower placement", true)
	await _target(app.sim.towers[0])
	await _key(KEY_SPACE)
	_assert(app.sim.phase == "active", "challenge in progress", true)
	await _key(KEY_DELETE)
	await _press("confirm_sell")
	_assert(app.sim.gold == 328 and app.sim.towers.is_empty(), "active refund rounds down to 93", true)
	await _key(KEY_X)
	await _press("speed")
	for i in 300:
		if app.page == "defeat":
			break
		await _wait()
	_assert(app.page == "defeat" and app.sim.lives == 0 and app.sim.kills == 0,
		"failure at zero health", true)
	_assert(app.book.last == -1 and not app.book.runs.has(slot), "no defeated checkpoint")
	await _wait(5)
	await _photo("defeat")
	await _press("retry")
	await _wait(5)
	_assert(app.page == "battle" and app.sim.phase == "ready" and app.sim.wave == 0
		and app.sim.difficulty == 2 and app.sim.lives == 12 and app.sim.gold == 345
		and app.sim.towers.is_empty() and app.book.last == slot, "retry restores starting conditions")
	await _key(KEY_1)
	await _tap(_spot(0))
	await _key(KEY_P)
	await _press("restart")
	await _press("confirm")
	_assert(app.page == "battle" and app.sim.wave == 0 and app.sim.towers.is_empty()
		and app.sim.gold == 345 and app.book.last == slot, "confirm restart")
	await _key(KEY_P)
	await _press("menu")
	await _press("maps")
	await _press("map%d" % island)
	await _press("difficulty0")
	await _press("new")
	await _wait(6)
	await _key(KEY_1)
	await _tap(_spot(0))
	await _key(KEY_4)
	await _tap(_spot(1))
	await _key(KEY_SPACE)
	await _key(KEY_X)
	await _press("speed")
	for i in 300:
		if app.sim.phase == "ready" and app.sim.wave == 1:
			break
		await _wait()
	_assert(app.sim.phase == "ready" and app.sim.wave == 1 and app.next_wave.wave == 2,
		"wave two shown between waves", true)
	await _key(KEY_P)
	_assert(app.Interface.run_title(app.sim) == "第 2 波", "pause reflects the next playable wave")
	await _photo("between-waves")
	await _press("menu")
	await _close()
	await _launch()
	if retired:
		return
	_assert(app.book.runs.size() == 2 and app.book.last == island * 3 and app.book.runs.has(slot),
		"new difficulty preserved previous slot on disk")
	var state: Dictionary = app.book.runs[app.book.last].state
	_assert(app.Interface.run_title(state) == "第 2 波", "title reflects the next playable wave")
	await _photo("after-one")
	await _press("maps")
	await _press("map%d" % island)
	await _press("difficulty0")
	_assert(app.Interface.run_title(state, true) == "继续第 2 波", "map button matches next wave")
	await _photo("after-one-maps")
	await _press("resume")
	await _wait(5)
	_assert(app.page == "battle" and app.sim.phase == "ready" and app.next_wave.wave == 2,
		"resume between waves skips no action")
	await _photo("after-one-resumed")


func _planning() -> void:
	await _press("maps")
	await _press("map%d" % island)
	await _press("difficulty0")
	await _press("new")
	await _wait(5)
	await _key(KEY_1)
	await _tap(_spot(4))
	await _key(KEY_SPACE)
	await _wait(12)
	_assert(app.sim.phase == "active" and not app.planning and not app.sim.enemies.is_empty(),
		"start with an enemy on the road", true)
	await _key(KEY_SPACE)
	var now: float = app.sim.elapsed
	var state: Dictionary = app.sim.snapshot()
	_assert(app.page == "battle" and app.planning, "active space enters planning", true)
	await _wait(12)
	_assert(app.sim.snapshot() == state, "planning preserves all timers and targets")
	await _photo("plan")
	await _press("shop")
	await _press("shop_2_3")
	await _tap(_spot(2))
	_assert(app.page == "battle" and app.planning and app.sim.towers.size() == 2
		and app.sim.towers[1].skin == 3 and app.sim.gold == 205, "build in planning", true)
	await _target(app.sim.towers[0])
	await _key(KEY_U)
	_assert(app.sim.towers[0].level == 2 and app.sim.gold == 90, "upgrade in planning")
	await _photo("upgrade")
	await _key(KEY_ESCAPE)
	_assert(app.page == "battle" and not app.selected and app.planning, "escape cancels selection first")
	await _key(KEY_ESCAPE)
	_assert(app.page == "pause" and app.planning, "escape opens pause over planning")
	await _press("cancel")
	_assert(app.page == "battle" and app.planning, "menu return preserves planning")
	await _press("pause")
	_assert(app.page == "pause" and app.planning, "top button opens menu")
	await _key(KEY_SPACE)
	_assert(app.page == "battle" and app.planning, "space dismisses menu first")
	await _key(KEY_F)
	var point: Vector2 = app.cam.project(app.sim.enemies[0].pos)
	_motion(point)
	await _wait(3)
	_assert(app.tool == "meteor" and app.planning and app.allowed, "aim meteor in planning")
	await _photo("aim")
	await _tap(point)
	var pending: Dictionary = app.sim.snapshot()
	_assert(app.tool == "" and pending.impacts.size() == 1 and pending.impacts[0].kind == "skill"
		and pending.elapsed == now and pending.enemies == state.enemies, "cast suspended meteor", true)
	await _key(KEY_F)
	_assert(app.tool == "" and app.sim.snapshot() == pending, "cooldown blocks a second cast")
	await _key(KEY_P)
	_assert(app.page == "pause" and app.planning, "P opens pause over planning")
	await _key(KEY_ESCAPE)
	await _wait(5)
	_assert(app.page == "battle" and app.planning and app.sim.snapshot() == pending,
		"menu and wait preserve the meteor")
	await _press("pause_battle")
	await _wait(8)
	_assert(not app.planning and app.sim.elapsed > now and app.sim.kills > 0
		and app.sim.snapshot().impacts.is_empty(), "resume executes the stored meteor")
	await _key(KEY_P)
	await _press("menu")
	await _close()
	await _launch()
	if retired:
		return
	await _press("continue")
	_assert(app.page == "pause" and app.sim.towers.size() == 2 and app.sim.towers[0].level == 2
		and app.sim.towers[1].skin == 3 and app.sim.skill_cd > 0.0, "planned actions persist")
	await _key(KEY_SPACE)
	var resumed: float = app.sim.elapsed
	await _wait(4)
	_assert(app.page == "battle" and not app.planning and app.sim.elapsed > resumed, "resume disk game")


func _run() -> void:
	await _launch()
	if retired:
		return
	if args.has("loss"):
		await _loss()
	elif args.has("planning"):
		await _planning()
	else:
		await _menu_checks()
		await _placement_checks()
		if not args.has("smoke"):
			await _campaign()
	if retired:
		return
	print("REVIEW RESULT  ", checks, " checks, ", errors, " issues, ", snapshots,
		" captures, ", frames, " wait frames, archive ", directory)
	await _close()
	quit(1 if errors else 0)
