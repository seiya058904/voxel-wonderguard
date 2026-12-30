extends "res://qa/review_player.gd"
## Boot, change options through live input, rebuild the application and verify
## applied settings. Keep all files in the inherited isolated QA folder.
## -- 0 options     -- 0 blocked close     -- 0 migrated foreign
## -- 0 visitor --light-guest       -- 0 visitor-regular --guest

const Archive := preload("res://core/archive.gd")
const MASTER := [0, 22, 57, 100]
const CHANNELS := ["volume", "music", "effects", "ambience"]
const CAPS := [30, 60, 120, 0]


func _run() -> void:
	if DirAccess.dir_exists_absolute(directory):
		push_error("QA folder already exists")
		quit(1)
		return
	if args.has("--guest") or args.has("--light-guest"):
		await _guest()
		return
	if args.has("foreign"):
		# An old build's out-of-range values in an otherwise valid envelope.
		# Bypass the current writer's type checks only in a new QA directory.
		_assert(DirAccess.make_dir_recursive_absolute(directory)==OK,"fixture directory",true)
		var options:=Archive.Settings.duplicate()
		options.merge({
			"quality": 17, "res": -1, "limit": 4, "fullscreen": "yes",
			"music": 101, "effects": 14.5, "ambience": -9, "volume": 0,
			"motion": false, "flashes": false, "slot1": 50, "slot2": 0,
		}, true)
		var data:=JSON.stringify({"prefs":options,"best":{}})
		var doc:=JSON.stringify({"v":1,"rev":1,"text":data,"check":("1|"+data).sha256_text()})
		var fixture:=FileAccess.open(directory.path_join("profile.1.json"),FileAccess.WRITE)
		_assert(fixture!=null and fixture.store_string(doc),"fixture",true)
		if retired:return
		fixture.close()
	await _launch()
	if retired:
		return
	if args.has("close"):
		await _close_conflict()
		return
	if args.has("foreign"):
		var want := Archive.Settings.duplicate()
		want.merge({"volume":0, "motion":false, "flashes":false, "slot2":0}, true)
		_assert(app.book.prefs == want, "invalid fields use defaults, valid fields survive")
		_assert(AudioServer.is_bus_mute(0) and app.light.calm and app.cam.calm,
			"muting and reduced motion are applied on boot")
	else:
		_assert(app.book.prefs == Archive.Settings, "first launch default settings")
	await _runtime()
	for q in 4:
		await _configure(q)
		var saved: Dictionary = app.book.prefs.duplicate()
		_assert(not app.book.has_save_warning(), "settings persisted")
		await _close()
		await _launch()
		if retired:
			return
		_assert(app.book.prefs == saved, "all choices restored after boot %d" % q)
		_assert(app.skins[2] == saved.slot2, "shortcut setup %d" % q)
		await _runtime()
	print("SYSTEM RESULT  ", checks, " checks, ", errors, " issues, ", snapshots, " captures")
	await _close()
	quit(int(errors > 0))


func _guest() -> void:
	var expected := Archive.Settings.duplicate()
	if args.has("--light-guest"):
		expected.merge({"quality":0,"res":0,"limit":0,"fullscreen":false,
			"motion":false,"flashes":false}, true)
	await _launch(true)
	if retired:
		return
	_assert(app.book.prefs == expected and app.book.last == -1, "guest boot preferences")
	_assert(app.cam.calm == not expected.motion and app.light.calm == not expected.flashes,
		"guest reduced motion and flashes")
	await _photo("guest-start")
	await _runtime()
	await _key(KEY_ENTER)
	await _press("map0")
	await _press("new")
	await _wait(6)
	await _key(KEY_1)
	await _tap(_spot(4))
	await _key(KEY_SPACE)
	await _wait(16)
	await _key(KEY_P)
	_assert(app.page == "pause" and app.sim.wave == 1 and app.sim.towers.size() == 1,
		"guest in active wave", true)
	if retired:
		return
	var stamp: float = app.sim.elapsed
	await _press("options")
	await _press("section1")
	await _press("minus_music")
	await _press("cancel")
	await _press("menu")
	_assert(app.page == "title" and app.book.last == 0 and app.book.prefs.music == expected.music - 5,
		"guest retains progress and settings in memory")
	await _press("continue")
	_assert(app.page == "pause" and app.sim.elapsed == stamp and app.sim.towers.size() == 1,
		"guest resumes during same session")
	_assert(not app.book.has_save_warning() and not app.book.persisted, "no guest write warning")
	await _key(KEY_SPACE)
	await _wait(4)
	await _photo("guest-battle")
	await _close()
	_assert(not DirAccess.dir_exists_absolute(directory), "guest created no archive files")
	await _launch(true)
	if retired:
		return
	_assert(app.book.last == -1 and app.book.prefs == expected and app.book.runs.is_empty(),
		"new guest session starts fresh")
	print("SYSTEM RESULT  ", checks, " checks, ", errors, " issues, ", snapshots, " captures")
	await _close()
	quit(int(errors > 0))


func _configure(q: int) -> void:
	await _press("options")
	await _press("section0")
	await _press("set_quality_%d" % q)
	await _press("set_limit_%d" % q)
	await _press("set_res_%d" % q)
	_assert(app.book.prefs.res == q and not app.book.prefs.fullscreen, "window size exits fullscreen")
	if q % 2 == 1:
		await _key(KEY_F11)
	_assert(app.book.prefs.fullscreen == (q % 2 == 1), "fullscreen preference %d" % q)
	_assert(app.book.prefs.quality == q and app.book.prefs.limit == q, "graphics options %d" % q)
	if q in [0, 3]:
		await _photo("quality-%d" % q)
	await _press("section1")
	for i in CHANNELS.size():
		var key: String = CHANNELS[i]
		var level: int = MASTER[(q+i)%4]
		var slider: Rect2 = app.hud.bounds("slide_"+key).grow(-13.)
		var point := Vector2(slider.position.x + slider.size.x * level * .01, slider.get_center().y)
		await _tap(point)
		_assert(app.book.prefs[key] == level, "set %s to %d" % [key, level])
	if q == 0:
		await _photo("sound")
	await _press("cancel")


func _runtime() -> void:
	var prefs: Dictionary = app.book.prefs
	var q: int = prefs.quality
	_assert(app.island.quality == q and app.actors._quality == q and app.fx.quality == q and app.light.chosen == q,
		"world, cast, effects and light quality")
	_assert(root.msaa_3d == [Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][q],
		"applied MSAA")
	_assert(app.light.env.volumetric_fog_enabled == (q == 3) and app.light.env.ssao_enabled == (q >= 1),
		"applied environment quality")
	_assert(AudioServer.is_bus_mute(0) == (prefs.volume == 0), "master mute state")
	_assert(is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(maxf(.00001,prefs.volume*.01))),
		"master gain")
	for channel in CHANNELS:
		_assert(app.sound._settings[channel] == prefs[channel], "mixer restores "+channel)
	if prefs.effects==0:
		for voice in app.sound.pool:
			_assert(not voice.playing, "effects stop when disabled")
	# The QA scene intentionally skips changing the real window and frame
	# pacing. Apply only the production pacing code after its private archive
	# is loaded. Restore the process test controls before the next input.
	var limit:=Engine.max_fps
	var vsync:=DisplayServer.window_get_vsync_mode()
	app.qa=false
	app._apply_options()
	app.qa=true
	await _wait(3)
	_assert(Engine.max_fps == CAPS[prefs.limit], "runtime frame cap")
	var actual:=DisplayServer.window_get_vsync_mode()
	print("SYSTEM quality=",q," cap=",Engine.max_fps," vsync=",actual," volume=",prefs.volume,
		" effects=",prefs.effects," music=",prefs.music," ambience=",prefs.ambience,
		" window=",root.size," fullscreen pref=",prefs.fullscreen)
	if DisplayServer.get_name()!="headless":
		_assert(actual == (DisplayServer.VSYNC_ENABLED if prefs.limit == 1 else DisplayServer.VSYNC_DISABLED),
			"runtime vertical sync")
	Engine.max_fps=limit
	DisplayServer.window_set_vsync_mode(vsync)


func _close_conflict() -> void:
	await _key(KEY_ENTER)
	await _press("map0")
	await _press("new")
	await _wait(6)
	var peer := Archive.new(directory)
	var sim := Archive.Battle.new()
	_assert(peer.resume(sim,app.island,0), "opened current slot in second instance",true)
	if retired:
		return
	_assert(peer.checkpoint(sim), "peer saves more recent generation",true)
	var order: int=peer.runs[0].order
	app.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await _wait(5)
	_assert(not app._closing and app.page=="quit" and app.book.has_save_warning(),
		"an OS close is stopped on the first save failure",true)
	if retired:
		return
	await _photo("close")
	await _press("cancel")
	_assert(app.page=="battle", "cancel returns to the current game")
	await _wait(50)
	_assert(app.book.has_save_warning(), "warning survives ordinary toast expiry")
	await _photo("battle-warning")
	await _key(KEY_P)
	await _press("options")
	await _press("section1")
	await _press("minus_music")
	await _press("cancel")
	_assert(app.page=="pause" and app.book.has_save_warning(), "settings success keeps the slot warning")
	await _photo("pause-warning")
	await _press("menu")
	await _photo("title-warning")
	var disk := Archive.new(directory)
	_assert(disk.runs[0].order==order and disk.prefs.music==Archive.Settings.music-5, "peer run and local music retained")
	await _press("quit")
	_assert(app.page=="quit","confirm exit after warning")
	print("SYSTEM RESULT  ",checks," checks, ",errors," issues, ",snapshots," captures")
	if errors:
		await _close()
		quit(1)
		return
	await _press("confirm")
	_assert(app._closing,"still exit after explicit confirmation")
	print("SYSTEM confirmed shutdown=",app._closing)
