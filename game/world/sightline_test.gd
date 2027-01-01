extends SceneTree
## Forward+ visibility census. A pair of depth-tested black/white probes
## measures actual camera pixels, including shader motion and translucency.
## --deep repeats the census during other phases of the animated landmarks.
## --verify uses all four views after the wave-start arrows have gone away,
## rejecting the same sample obscured in all four phases. --trace locates
## the nearest instanced cuboid. --verbose reports all transient contacts.
## --prototype 6 or --prototype 7 checks a stage before its battle catalogue opens.
## --map N limits an integrated run to one playable zero-based stage.
## --recipe checks freshly generated scenery before refreshing baked files.
const Main := preload("res://main.tscn")
const Ink := preload("res://ui/ink.gd")
const Strategy := preload("res://sim/strategy.gd")
const Island := preload("res://world/island.gd")
const Orbit := preload("res://core/orbit.gd")
const Lighting := preload("res://core/lighting.gd")
const Layout := preload("res://world/layout.gd")
const PITCH := 0.25
const GATE := 1.1
const PROBE := 0.16
var app: Node
var world: Island
var camera: Orbit
var lights: Lighting
var cover := MeshInstance3D.new()
var dots := MultiMeshInstance3D.new()
var marker := StandardMaterial3D.new()
var controls := PackedVector3Array()
var errors := 0
var verbose := false
var trace := false
var traced := {}
var repeated := {}
var total := {}
var occluded := {}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Visibility needs a real rendering backend.")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	if "--prototype" in args:
		await _prototype(args)
		return
	var ids := range(Layout.MAP_COUNT)
	if "--map" in args:
		var at := args.find("--map")+1
		if at>=args.size() or not args[at].is_valid_int() or int(args[at]) not in ids:
			push_error("Specify a playable map ID after --map")
			quit(1)
			return
		ids.assign([int(args[at])])
	app = Main.instantiate()
	app.qa = true
	root.add_child(app)
	current_scene = app
	for j in 5:
		await RenderingServer.frame_post_draw
	app.set_process(false)
	app.book.prefs.tutorial = false
	app.book.prefs.quality = 3
	app._apply_options()
	app.hud.pointer = Vector2(5,150)
	camera = app.cam
	lights = app.light
	var verify := "--verify" in args
	var active := verify or "--active" in args
	var moments := [1.84,6.671,13.873,23.497] if verify or "--deep" in args else [1.84]
	var views := ["bottom","right","panorama","atlas"] if verify or "--views" in args else ["bottom"]
	verbose = "--verbose" in args
	trace = "--trace" in args
	_setup()
	print("Visibility census: ",root.size," active=",active," gate allowance=",GATE,"m each end")
	print("Only route samples outside the gate allowance count towards the summary.")
	for m: int in ids:
		# The island cache swaps nodes. Keep pumping it while the host is
		# paused and sample the mounted map, not a stale hidden title island.
		app._maps(m)
		for tick in 600:
			if app._map==m: break
			app._pump_maps(1./60.)
			await RenderingServer.frame_post_draw
		if "--recipe" in args and app._map==m:
			app.island.build(m,app.book.prefs.quality)
		app._enter()
		world = app.island
		if world.layout.map_id!=m or app.page!="battle" or app.sim.map_id!=m:
			push_error("Visibility requires active map "+str(m))
			errors += 1
			break
		traced.clear()
		if active and not app.sim.start_wave():
			push_error("Cannot enter the first wave")
			errors += 1
		app.fade = 0.0
		var pilot := Strategy.new(world,"panorama")
		pilot._panorama(m)
		var seats := PackedVector2Array(pilot.panorama)
		var road := _route()
		var towers := _legal_centres()
		for view: String in views:
			repeated.clear()
			app.book.prefs.rightbar = view=="right"
			app._home(true)
			app.hud.screen_shown = view!="panorama"
			if view=="atlas":
				app._maps(m)
				app.fade = 0.0
			app.hud.queue_redraw()
			_reframe()
			print("Map ",m+1," ",Ink.NAMES[m]," | ",view," | ",camera.yaw," / ",camera.pitch," / ",camera.span)
			for moment: float in moments:
				var dt := moment-world.clock
				world.advance(dt)
				lights.advance(dt)
				await _probe("road",road,0.38)
				await _probe("road",road,0.76)
				await _probe("tower",towers,0.48)
				await _probe("tower",towers,1.07)
				await _probe("panorama",seats,1.07)
			if verify:
				_check_repeated(m,view,moments.size())
	print("Samples outside gate allowance by type: ", total)
	print("All contacts including transient overlaps: ", occluded)
	print("Visibility census finished. Failures: ",errors)
	# The active QA world uses a memory-only save.
	await app._quit_game()
	if errors>0:
		quit(1)

func _prototype(args: PackedStringArray) -> void:
	# During layout authoring, the new stage can exist before the battle,
	# save, HUD or strategy catalogues contain it. Measure geometry only.
	var index := args.find("--prototype")
	if index+1>=args.size() or not args[index+1].is_valid_int():
		push_error("Specify a map ID after --prototype")
		quit(1)
		return
	var id := int(args[index+1])
	camera = Orbit.new()
	lights = Lighting.new()
	world = Island.new()
	root.add_child(camera)
	root.add_child(lights)
	root.add_child(world)
	world.build(id,3)
	if world.layout.map_id!=id:
		push_error("Prototype not found")
		quit(1)
		return
	lights.theme(id)
	lights.set_quality(3)
	verbose = "--verbose" in args
	trace = "--trace" in args
	_setup()
	var road := _route()
	var towers := _legal_centres()
	var views := ["home","right","atlas","hero"]
	var phases := [1.84,6.671,13.873,23.497] if "--verify" in args else [1.84]
	print("Prototype only, no HUD or battle. Route samples exclude ",GATE," m on each end.")
	for view: String in views:
		if id == Layout.REEF:
			match view:
				"home": camera.focus(Vector3(0,.28,.42),6,38,20.5,true)
				"right": camera.focus(Vector3(2.2,.28,.56),6,38,21.8,true)
				"atlas": camera.atlas(id)
				"hero": camera.focus(Vector3(0,.183,.17),9,31,21.4,true)
		else:
			match view:
				"home": camera.focus(Vector3(1.211,-1.79,0),-18,32,24.07,true)
				"right": camera.focus(Vector3(3.612,-1.79,.14),-18,32,24.51,true)
				"atlas": camera.atlas(id)
				"hero": camera.focus(Vector3(1.294,-.989,0),-23,26,23.6,true)
		_reframe()
		repeated.clear()
		traced.clear()
		print("Map ",id+1," ",_name(id)," | ",view," | ",camera.yaw," / ",camera.pitch," / ",camera.span)
		for moment: float in phases:
			var dt := moment-world.clock
			world.advance(dt)
			lights.advance(dt)
			await _probe("road",road,.38)
			await _probe("road",road,.76)
			await _probe("tower",towers,.48)
			await _probe("tower",towers,1.07)
		if "--verify" in args:
			_check_repeated(id,view,phases.size())
	print("Geometry-only samples outside gate allowance: ",total)
	print("All contacts including transient overlaps: ",occluded)
	print("Prototype sightlines: ",errors," problems")
	await preload("res://core/retirement.gd").drain(self)
	quit(1 if errors else 0)

func _name(id: int) -> String:
	if id < Ink.NAMES.size():
		return Ink.NAMES[id]
	return "深海螺屋" if id==Layout.REEF else "Map " + str(id+1)

func _check_repeated(id: int,view: String,count: int) -> void:
	for mark: String in repeated:
		if repeated[mark]==count:
			push_error(_name(id)+" "+view+" persistent occlusion: "+mark)
			errors += 1

func _legal_centres() -> PackedVector2Array:
	var towers := PackedVector2Array()
	for x in range(-64,65):
		for z in range(-40,41):
			var p := Vector2(x,z)*PITCH
			if world.can_build(p):
				towers.push_back(p)
	return towers

func _setup() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE*PROBE
	dots.multimesh = MultiMesh.new()
	dots.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	dots.multimesh.mesh = quad
	marker.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.cull_mode = BaseMaterial3D.CULL_DISABLED
	dots.material_override = marker
	dots.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(dots)
	cover.mesh = quad
	cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(cover)

func _reframe() -> void:
	# A free reference square and a depth-occluded one, clear of all UI.
	controls.clear()
	var size := root.get_visible_rect().size
	controls.append(camera.project_position(size*Vector2(0.634,0.155),4))
	controls.append(camera.project_position(size*Vector2(0.674,0.155),4))
	cover.transform = Transform3D(camera.global_basis.scaled(Vector3.ONE*3.0),controls[1]+camera.global_basis.z*0.17)

func _route() -> PackedVector2Array:
	var points := PackedVector2Array()
	var cursor := 0.0
	for i in range(1,world.path.size()):
		var a := world.path[i-1]
		var b := world.path[i]
		var len := a.distance_to(b)
		while cursor<len:
			points.append(a.lerp(b,cursor/len))
			cursor += PITCH
		cursor -= len
	return points

func _probe(kind: String, points: PackedVector2Array, y: float) -> void:
	var mm := dots.multimesh
	mm.instance_count = points.size()+2
	for i in 2:
		mm.set_instance_transform(i,Transform3D(camera.global_basis,controls[i]))
	for i in points.size():
		var at := Vector3(points[i].x,y,points[i].y)
		mm.set_instance_transform(2+i,Transform3D(camera.global_basis,at))
	var black := await _sample(Color.BLACK)
	var white := await _sample(Color.WHITE)
	var scale := Vector2(black.get_size())/root.get_visible_rect().size
	var clear := _contrast(black,white,camera.unproject_position(controls[0])*scale)
	var covered := _contrast(black,white,camera.unproject_position(controls[1])*scale)
	if clear<0.39 or covered>0.13 or points.is_empty() or (kind=="panorama" and points.size()!=6):
		push_error("Invalid controls: %s / %s, %d probes" % [clear,covered,points.size()])
		errors += 1
		return
	var hits := 0
	var gates := 0
	var eligible := 0
	var worst := 0
	var run := 0
	for i in points.size():
		var px := camera.project(points[i],y)*scale
		var gate := kind=="road" and mini(i,points.size()-1-i)*PITCH<GATE
		if not gate:
			eligible += 1
		if _contrast(black,white,px)<clear*0.35:
			if gate:
				gates += 1
				continue
			if verbose or hits==0:
				print("    hidden ",kind," sample ",i," at ",points[i].snapped(Vector2.ONE*0.01))
			var mark := str(kind," height ",y," at ",points[i])
			repeated[mark] = int(repeated.get(mark,0))+1
			if trace:
				_trace(Vector3(points[i].x,y,points[i].y))
			hits += 1
			run += 1
			worst = maxi(run,worst)
		else:
			run = 0
	total[kind] = int(total.get(kind,0))+eligible
	occluded[kind] = int(occluded.get(kind,0))+hits
	var suffix := ", longest %.2fm, gate samples %d" % [worst*PITCH,gates] if kind=="road" else ""
	print("  %.2fs %s y %.2f hidden %d/%d%s" % [world.clock,kind,y,hits,eligible,suffix])

func _sample(c: Color) -> Image:
	marker.albedo_color = c
	for j in 2:
		await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _contrast(a: Image,b: Image,screen: Vector2) -> float:
	var p := Vector2i(screen.floor())
	if not Rect2i(Vector2i.ONE,a.get_size()-Vector2i(2,2)).has_point(p):
		return 0.0
	# In a wide selection shot a 16cm square may be less than 4 pixels
	# across. Avoid averaging the antialiased fringes into its centre.
	if PROBE*a.get_height()/camera.size < 4.0:
		return b.get_pixelv(p).get_luminance()-a.get_pixelv(p).get_luminance()
	var delta := 0.0
	for dy in range(-1,2):
		for dx in range(-1,2):
			var q := p+Vector2i(dx,dy)
			delta += b.get_pixelv(q).get_luminance()-a.get_pixelv(q).get_luminance()
	return delta/9.0

func _trace(at: Vector3) -> void:
	# Debug aid. Find the nearest instanced cuboid along this ray, ignoring
	# wind deformations and non-cuboid assets. Pixel probes stay authoritative.
	var cell := at.snapped(Vector3(0.75,0.25,0.75))
	if traced.has(cell):
		return
	traced[cell] = true
	var dir := camera.global_basis.z
	var front := 0.0
	var label := "overlay / moving particle / non-voxel surface"
	for node: MultiMeshInstance3D in world.find_children("*","MultiMeshInstance3D",true,false):
		var mm := node.multimesh
		if not node.is_visible_in_tree() or not mm.mesh is BoxMesh:
			continue
		var origin := node.global_transform
		var bounds := mm.mesh.get_aabb()
		for i in mm.instance_count:
			var xform := origin*mm.get_instance_transform(i)
			var delta := xform.origin-at
			var extent := xform.basis.get_scale().length_squared()*0.25
			if delta.cross(dir).length_squared()>extent or absf(xform.basis.determinant())<0.0000001:
				continue
			var inv := xform.affine_inverse()
			var hit: Variant = bounds.intersects_ray(inv*at,inv.basis*dir)
			if hit is Vector3:
				var distance := at.distance_to(xform*Vector3(hit))
				if distance>front:
					front = distance
					label = str(node.name," at ",xform.origin.snapped(Vector3.ONE*0.01))
	print("    near ",at.snapped(Vector3.ONE*0.01)," -> ",label)
