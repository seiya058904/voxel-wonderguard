extends SceneTree
## Art review harness. Run with --script res://units/showroom.gd -- bolt front.
## Capture uses the same shader, instancing path and input fields as battle.

const Cast := preload("res://units/cast.gd")
const Blocks := preload("res://core/blocks.gd")
const OUT := "res://../evidence/units/"

var stage := Node3D.new()
var cast := Cast.new()
var camera := Camera3D.new()
var towers := []
var foes := []
var subject := "bolt"
var angle := "front"
var shot := ""
var args := OS.get_cmdline_user_args()
var theme_index := 0

func _initialize() -> void:
	call_deferred("_start")

func _start() -> void:
	if args.has("hd") or (root.size.x==1920 and root.size.y>=1040 and root.size.y<=1080):
		# Recover the title-bar crop on 1080p Windows desktops. Godot
		# consumes --resolution before exposing user script arguments.
		root.borderless=true
		root.size=Vector2i(1920,1080)
	var capture:Viewport=root
	if args.has("sheet"):
		# The desktop window may be smaller than a six-by-five proof sheet.
		# Render a separate, uncropped viewport instead of stretching the PNG.
		var page:=SubViewport.new()
		page.size=Vector2i(2304,1920)
		page.msaa_3d=Viewport.MSAA_2X
		page.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		root.add_child(page)
		capture=page
	capture.add_child(stage)
	stage.add_child(camera)
	stage.add_child(cast)
	if args.size() > 0: subject = args[0]
	if args.size() > 1: angle = args[1]
	if args.size() > 2: shot = args[2].get_file().get_basename()
	if args.size() > 4:
		var styles := Cast.FOE_STYLES.size() if subject in Cast.ENEMIES and subject!="bloom" else Cast.TOWER_STYLES.size()
		theme_index = clampi(args[4].to_int(), 0, styles - 1)
	cast.set_theme(theme_index)
	var slots: int = preload("res://sim/arsenal.gd").TRAITS[theme_index].size()
	if shot.is_empty(): shot = subject + "-" + angle
	cast.set_quality(3)
	_lights()
	var span := 3.15
	var aim_height := 1.0
	if subject == "foundry":
		_guard(1, "mortar", -3.82, 1.42, 0.89, 1)
		_guard(2, "arc", -1.43, -0.81, 0.28, 1)
		_enemy(3, "boss", 2.07, -1.35, -0.69)
		_enemy(4, "mite", 0.11, 2.89, -0.71)
		_enemy(7, "dash", 2.81, 2.78, -0.69)
		span = 5.97
		aim_height = 1.18
	elif subject == "court":
		_guard(1, "bolt", -4.03, 1.89, 0.95, 3)
		_guard(2, "arc", -1.91, -0.06, 0.78, 1)
		_enemy(3, "boss", 2.56, -1.21, -0.22)
		_enemy(4, "mite", 0.18, 2.84, -0.48)
		_enemy(6, "dash", 1.92, 2.74, -0.51)
		span = 6.32
		aim_height = 1.46
	elif subject == "coast":
		_guard(1, "bolt", -4.06, 1.54, 0.91, 1)
		_guard(2, "frost", -1.81, 1.46, 0.58, 1)
		_enemy(3, "boss", 2.43, -1.31, -0.51)
		_enemy(4, "mite", 0.12, 2.83, -0.18)
		_enemy(7, "shell", 1.99, 2.56, -0.49)
		span = 6.07
		aim_height = 1.37
	elif subject == "grove":
		_guard(1, "bolt", -2.79, .26, 1.12, 2)
		_guard(2, "arc", -.18, -.41, .98, 2)
		_guard(3, "mortar", 2.39, .1, .58, 2)
		span = 5.07
		aim_height = 1.33
	elif subject == "mischief":
		for i in 6:
			var yaw: float = [0.53, -0.54, 0.19, -0.31, -0.26, -0.51][i]
			_enemy(i + 1, Cast.ENEMIES[i], (i % 3 - 1) * 2.01, -1.98 if i < 3 else 1.98, yaw)
		span = 3.94
		aim_height = 0.69
	elif subject == "actors":
		for i in 6:
			_enemy(i + 1, Cast.ENEMIES[i], (i % 3 - 1) * 2.51, -1.81 if i < 3 else 1.81, -0.45)
		span = 4.91
		aim_height = 0.71
	elif subject == "boss":
		var turn:float = [-0.51, -0.22, -0.51, 0.08, -0.38, -0.42, -0.38, -0.64][theme_index]
		if angle == "rear": turn += PI
		_enemy(1, "boss", 0, 0, turn)
		span = 5.85 if theme_index == 5 else 5.11
		aim_height = 1.35 if theme_index == 3 else 2.2 if theme_index == 5 else 1.85
		if theme_index == 7:
			span = 6.21
			aim_height = 1.89
	elif subject == "compare":
		for i in slots:
			for k in 3:
				_guard(k * 6 + i + 1, Cast.TOWERS[i], (i - (slots - 1)*.5) * 2.65,
					(k - 1) * 4.76, 0.54, k + 1)
		span = 10.16
		aim_height = 1.44
	elif subject == "catalog":
		for row in Cast.FORMS:
			for column in slots:
				_guard(row * Cast.TOWERS.size() + column + 1, Cast.TOWERS[column],
					(column - (slots - 1)*.5) * 3.84, (row - 2.) * 6.14, .57, row + 1)
		span = 19.21
		aim_height = 1.41
	elif subject == "oddities":
		for i in 6:
			var kind: String = ["mortar", "bloom", "bolt", "sun", "frost", "arc"][i]
			_guard(i + 1, kind, (i % 3 - 1) * 3.24, -3.11 if i < 3 else 3.11,
				[0.63, 0.47, 0.24, 0.89, 0.46, 0.47][i], [2, 3, 3, 2, 2, 3][i])
		span = 6.11
		aim_height = 1.36
	elif subject == "rank" or subject == "mixed":
		if subject == "mixed": slots = 6
		for i in slots:
			var form := clampi(args[3].to_int(), 1, 5) if args.size() > 3 else 1
			_guard(i + 1, Cast.TOWERS[i], (i % 3 - .5*(mini(3,slots)-1)) * 3.5, 0. if slots<=3 else -2.3 if i < 3 else 2.3, -0.54, form)
			if subject == "mixed":
				towers[-1]["skin"] = [0, 0, 2, 1, 2, 1][i]
		span = 7.75
		aim_height = 1.24
	elif subject in Cast.ENEMIES and (subject != "bloom" or angle == "foe"):
		for i in 3:
			_enemy(i + 1, subject, (i - 1) * 1.72, 0, [0.0, -0.7, 2.4][i])
		span = 3.1
		aim_height = 0.91 if subject=="ward" else 0.79 if subject in ["shell","dash","bloom","wisp"] else 0.55
	else:
		if angle == "progress" or angle == "rear":
			for i in 5:
				_guard(i + 1, subject, (i - 2) * 2.39, 0, -0.38 if angle == "progress" else 2.54, i + 1)
			span = 6.96
			aim_height = 1.18
		else:
			var form := clampi(args[3].to_int(), 1, 5) if args.size() > 3 else 1
			for i in 3:
				_guard(i + 1, subject, (i - 1) * 2.42, 0, [0.0, -0.64, 2.14][i], form)
			span = 4.47
			aim_height = 1.10
	if args.size() > 7:
		var yaw := deg_to_rad(args[7].to_float())
		for enemy in foes: enemy.dir = Vector2(sin(yaw), cos(yaw))
		for tower in towers: tower.aim = Vector2(sin(yaw), cos(yaw))
	if args.size() > 8: span = args[8].to_float()
	if args.size() > 9: aim_height = args[9].to_float()
	var start := Time.get_ticks_usec()
	cast.sync(towers, foes, 0.0)
	print("first_sync_ms=", (Time.get_ticks_usec() - start) / 1000.0)
	if args.size() > 5:
		var elapsed := args[5].to_float()
		while elapsed > 0.0:
			var step := minf(elapsed, 0.25)
			for enemy in foes:
				enemy.dist += step
			cast.sync(towers, foes, step)
			elapsed -= step
	if angle == "slam" or angle == "raise":
		for enemy in foes:
			enemy.calls = 0
			enemy.pulse = 0.0
		cast.sync(towers, foes, 0.29)
		if angle == "slam":
			for enemy in foes: enemy.calls = 1
			cast.sync(towers, foes, 0.01)
			cast.sync(towers, foes, 0.21)
		for enemy in foes:
			if enemy.kind == "boss":
				print("ports=", [cast.boss_stack(enemy.id, 0), cast.boss_stack(enemy.id, 1), cast.boss_stack(enemy.id, 2)])
	if angle == "impact":
		for enemy in foes:
			cast.hit(enemy.id)
		for tower in towers:
			cast.fire(tower.id)
	elif angle == "surge":
		for enemy in foes:
			enemy.speed=1.
			enemy.velocity=2.41
			enemy.pulse=.01
		cast.sync(towers,foes,.35)
	elif angle == "load":
		for tower in towers:
			tower.target=1
			tower.cooldown=.01
		cast.sync(towers,foes,.01)
	if angle == "shield":
		for enemy in foes:
			enemy.shield = 1.0
			enemy.slow = 1.0
			enemy.fragile = 1.0
		cast.sync(towers, foes, 0.0)
	if angle == "scatter":
		var step := args[6].to_float() if args.size() > 6 else 0.11
		for i in foes.size():
			var event: Dictionary = foes[i].duplicate()
			event.type = "death"
			event.source = Cast.TOWERS[i % Cast.TOWERS.size()]
			cast.break_apart(event)
		cast.sync(towers, [], 0.0)
		while step > 0.0:
			var elapsed := minf(step, 0.25)
			cast.sync(towers, [], elapsed)
			step -= elapsed
	for form in cast._assets:
		var mesh: ArrayMesh = cast._assets[form].mesh
		print("form=", form, " aabb=", mesh.get_aabb(), " triangles=", mesh.surface_get_array_index_len(0) / 3)
	_ground()
	var elevation := deg_to_rad(39.0 if subject in ["actors", "rank", "mixed", "compare"] else 45.0 if angle == "top" else 25.0)
	if subject == "grove": elevation = deg_to_rad(14.5)
	if subject == "catalog": elevation = deg_to_rad(36.)
	var focus := Vector3(0, aim_height, 0)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.25
	camera.far = 54.0 if subject == "catalog" else 28.0
	camera.size = span
	camera.position = focus + Vector3(0, sin(elevation), cos(elevation)) * (23. if subject == "catalog" else 14.0)
	camera.look_at(focus, Vector3.UP)
	camera.current = true
	if DisplayServer.get_name() == "headless":
		quit()
		return
	for i in 12:
		await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(dir)
	var result := capture.get_texture().get_image()
	var err := result.save_png(dir.path_join(shot + ".png"))
	print("showroom=", shot, " size=", result.get_size(), " result=", err)
	await preload("res://core/retirement.gd").drain(self)
	quit(err)

func _guard(id: int, kind: String, x: float, z: float, yaw: float, form: int) -> void:
	towers.append({
		"id": id, "kind": kind, "level": mini(form, 4), "branch": maxi(0, form - 3),
		"pos": Vector2(x, z), "aim": Vector2(sin(yaw), cos(yaw)), "target": 0, "cooldown": 0.0
	})

func _enemy(id: int, kind: String, x: float, z: float, yaw: float) -> void:
	foes.append({
		"id": id, "kind": kind, "pos": Vector2(x, z), "dir": Vector2(sin(yaw), cos(yaw)),
		"dist": id * 0.18, "slow": 0.0, "burn": 0.0, "stun": 0.0, "shield": 0.0, "hp": 100.0, "max_hp": 100.0
	})

func _lights() -> void:
	var rig := preload("res://core/lighting.gd").new()
	stage.add_child(rig)
	rig.theme(2 if subject == "coast" else 5 if theme_index == 3 else 0)
	rig.set_quality(3)
	rig.sun.directional_shadow_max_distance = 27.0
	if subject == "catalog":
		rig.sun.directional_shadow_max_distance=41.
		rig.env.fog_enabled=false
		rig.env.volumetric_fog_enabled=false
	if theme_index == 3:
		rig.env.volumetric_fog_enabled = false
		rig.sun.rotation_degrees = Vector3(-49, -34, 0)
		rig.rim.rotation_degrees = Vector3(-19, 153, 0)
		rig.rim.light_energy = 1.06
		rig.env.ambient_light_color = Color("908ddb")
		rig.env.adjustment_contrast = 1.14
		rig.env.glow_bloom = 0.006
		rig.env.tonemap_exposure = 0.79
	if subject == "grove":
		rig.env.volumetric_fog_enabled = false
		rig.env.fog_depth_begin = 15.7
		rig.env.fog_depth_end = 24.3
		rig.env.fog_density = .91
		rig.env.fog_depth_curve = .87
		rig.env.fog_light_color = Color("dcf1ff")
		rig.env.fog_light_energy = 1.1
		rig.sun.rotation_degrees = Vector3(-44, -51, 0)
		rig.rim.rotation_degrees = Vector3(-28, 157, 0)
		rig.rim.light_color = Color("ffdc95")
		rig.rim.light_energy = 1.32
		var optics := CameraAttributesPractical.new()
		optics.dof_blur_far_enabled = true
		optics.dof_blur_far_distance = 15.62
		optics.dof_blur_far_transition = 4.18
		optics.dof_blur_near_enabled = true
		optics.dof_blur_near_distance = 11.92
		optics.dof_blur_near_transition = 1.53
		optics.dof_blur_amount = .097
		camera.attributes = optics
	if subject == "coast":
		rig.env.fog_depth_begin = 15.1
		rig.env.fog_depth_end = 23.1
		rig.env.fog_density = 0.71
		rig.env.fog_depth_curve = 1.47
		var lamp := DirectionalLight3D.new()
		lamp.light_color = Color("ffd8ad")
		lamp.light_energy = 0.71
		lamp.rotation_degrees = Vector3(-17, 39, 0)
		stage.add_child(lamp)

func _ground() -> void:
	var blocks := Blocks.new()
	if subject == "grove":
		var set_piece := preload("res://units/verdant_stage.gd").new()
		set_piece.arrange(towers, stage)
		for key in cast._layers:
			if (key & 63) < Cast.FORMS: cast._layers[key].node.position.y = -.305
		return
	if subject == "oddities":
		blocks.add(Vector3(0, -0.3, 0), Vector3(38, 0.6, 42), Color("83cdba"))
		blocks.attach(stage)
		return
	if subject == "mischief":
		blocks.add(Vector3(0, -0.3, 0), Vector3(38, 0.6, 42), Color("ebbd94"))
		blocks.attach(stage)
		return
	if subject == "coast":
		blocks.add(Vector3(0, -0.21, 0), Vector3(32, 0.39, 32), Color("b5c5df"))
		for x in range(-15, 17):
			for z in range(-24, 15):
				var k := posmod(x * 31 + z * 13 + z * z * 7 + x * z * 3, 61)
				var shade := Color("cdc3e8").darkened(0.0043 * (k % 10))
				shade = shade.lerp(Color("647cb4"), smoothstep(4, 19, -z + sin(x * 0.35)))
				var at := Vector3((x + (z & 1) * 0.5) * 0.67, -0.168 - 0.001 * (k % 7), z * 0.47)
				blocks.add(at, Vector3(0.67, 0.35, 0.47), shade)
				if z < -4 and (k % 5) == 3:
					var h := 0.063 + 0.029 * (k % 4)
					blocks.add(at + Vector3.UP * 0.19, Vector3(0.16, h, 0.15), shade.lightened(0.086))
					blocks.add(at + Vector3(0.07, 0.18, -0.06), Vector3(0.13, h, 0.14), shade.lightened(0.13))
		for t in towers:
			var p := Vector3(t.pos.x, 0, t.pos.y)
			for i in 24:
				var a := i * TAU / 24.0
				var d := Vector3(cos(a), 0, sin(a))
				var h := 0.19 + (i * 7 % 13) * 0.006
				var run := 0.56 + (i % 4) * 0.04
				blocks.add(p + d * run + Vector3.UP * (h * 0.5), Vector3(0.38, h, 0.41), Color("454474"))
				blocks.add(p + d * run + Vector3.UP * h, Vector3(0.39, 0.081, 0.42), Color("f9fbff"))
				if i % 4 == 1:
					blocks.add(p + d * 0.87 + Vector3(0, 0.071, 0), Vector3(0.23, 0.14, 0.22), Color("93abe6"))
					blocks.add(p + d * 0.87 + Vector3(0, 0.152, 0), Vector3(0.23, 0.054, 0.23), Color("f9fbff"))
			blocks.add(p + Vector3.UP * 0.14, Vector3(1.08, 0.28, 1.08), Color("394469"))
		for key in cast._layers:
			if (key & 63) < Cast.FOE_OFFSET:
				cast._layers[key].node.position.y = 0.283
		blocks.attach(stage)
		return
	if subject in ["foundry", "court"]:
		blocks.add(Vector3(0, -0.33, 2.54), Vector3(14.62, 0.6, 12.18), Color("bfa891"))
		for x in range(-8, 9):
			for z in range(-17 if subject == "court" else -5, 12):
				var shade := Color("eddecb").darkened(0.018 * posmod(x * 7 + z * 11 + z * z, 6))
				if subject == "court":
					shade = shade.lerp(Color("92b0d3"), smoothstep(1.0, 12.0, -z))
				blocks.add(Vector3(x * 0.9 + (z & 1) * 0.45, -0.265, z * 0.64), Vector3(0.893, 0.57, 0.631), shade)
		for key in cast._layers:
			if (key & 63) < Cast.FOE_OFFSET:
				cast._layers[key].node.position.y = 0.43
		for t in towers:
			var p := Vector3(t.pos.x, 0, t.pos.y)
			for x in 6:
				for z in 6:
					var cell := p + Vector3((x - 2.5) * 0.37, 0, (z - 2.5) * 0.37)
					var shade := Color("797889").darkened(0.069 * posmod(x * 3 + z * 7, 5))
					blocks.add(cell + Vector3.UP * 0.203, Vector3(0.368, 0.371, 0.368), shade)
			for x in range(-8, 9):
				for z in range(-8, 9):
					var spot := p + Vector3(x * 0.136, 0.368, z * 0.136)
					var hash := posmod(x * 7 + z * 13 + z * z * 11 + x * z * 13 + t.id, 47)
					var hue := Color("a3ce34").darkened(0.021 * (hash % 9))
					blocks.add(spot, Vector3(0.136, 0.125, 0.136), hue)
					if maxi(absi(x), absi(z)) >= 7 and hash % 4 == 0:
						blocks.add(spot + Vector3(0, 0.085, 0.018), Vector3(0.057, 0.16, 0.06), hue.lightened(0.1))
						blocks.add(spot + Vector3(0.05, 0.087, -0.031), Vector3(0.035, 0.102, 0.04), Color("b9dc26"))
						if hash % 3 == 0:
							blocks.add(spot + Vector3(0, 0.169, 0.02), Vector3(0.082, 0.065, 0.08), Color("fff0ae"))
					if z == 8:
						blocks.add(spot + Vector3(0, -0.051, 0.009), Vector3(0.132, 0.11 + 0.031 * (hash % 6), 0.128), hue.darkened(0.11))
		blocks.attach(stage)
		return
	blocks.add(Vector3(0, -0.3, 0), Vector3(38, 0.6, 42), Color("547786"))
	blocks.attach(stage)
