extends Node3D
## Environment clock is explicitly driven by the host, including its pause mode.
const Layout := preload("res://world/layout.gd")
const Terrain := preload("res://world/terrain.gd")
const LegendRoad := preload("res://world/legend_road.gd")
const Streams := preload("res://world/streams.gd")
const Mill := preload("res://world/mill.gd")
const Pagoda := preload("res://world/pagoda.gd")
const Harbor := preload("res://world/harbor.gd")
const Folio := preload("res://world/folio.gd")
const Orrery := preload("res://world/orrery.gd")
const Fondant := preload("res://world/fondant.gd")
const Festival := preload("res://world/festival.gd")
const Reef := preload("res://world/reef.gd")
const Apiary := preload("res://world/apiary.gd")
const Canyon := preload("res://world/canyon.gd")
const Airmail := preload("res://world/sky_tide.gd")
const StormSails := preload("res://world/storm_sails.gd")
const Starport := preload("res://world/starport.gd")
const WhaleCity := preload("res://world/whale_city.gd")
const Lotus := preload("res://world/lotus.gd")
const AbyssMail := preload("res://world/abyss_mail.gd")
const Landmarks := preload("res://world/landmarks.gd")
const Flora := preload("res://world/flora.gd")
const Atmosphere := preload("res://world/atmosphere.gd")
const Egret := preload("res://world/egret.gd")
const VoxelShader := preload("res://world/voxel.gdshader")
const GroundShader := preload("res://world/ground.gdshader")

var layout: Layout
var path := PackedVector2Array()
var quality := 2
var clock := 0.0
var _voxel: ShaderMaterial
var _ground: ShaderMaterial
var _stage: Node3D
var _streams: Streams
var _buildings: Landmarks
var _sky: Atmosphere
var _egret: Egret
var _legend: LegendRoad
var _fine: Array[MultiMeshInstance3D] = []
var _soft_shadows: Array[MultiMeshInstance3D] = []

func build(map_id: int, q: int) -> void:
	if is_instance_valid(_stage):
		remove_child(_stage)
		_stage.queue_free()
	clock = 0.0
	layout = Layout.new(map_id)
	path = layout.path
	_stage = Node3D.new()
	_stage.name = "Diorama"
	add_child(_stage)
	_voxel = ShaderMaterial.new()
	if layout.map_id == Layout.REEF:
		_voxel.shader = Reef.ReefLight
	else:
		_voxel.shader = VoxelShader
		_voxel.set_shader_parameter("biome", layout.biome())
	_ground = null
	if layout.map_id < 3 or layout.map_id >= Layout.APIARY:
		_ground = ShaderMaterial.new()
		_ground.shader = GroundShader
		_ground.set_shader_parameter("biome", layout.biome())
		_ground.set_shader_parameter("island",layout.map_id)
		_voxel.set_shader_parameter("island",layout.map_id)
	var lamps := PackedVector3Array()
	_fine.clear()
	_soft_shadows.clear()
	_legend = null
	if layout.map_id >= 3:
		_legend = LegendRoad.new()
		_legend.build(_stage,layout,_voxel)
	else:
		var terrain := Terrain.new()
		lamps = terrain.build(_stage, layout, _voxel, _ground)
		_soft_shadows.append(terrain.trailing)
		if terrain.tendrils: _fine.append(terrain.tendrils)
	# Only the first three valleys and the koi use the shared cascade.
	# Other biomes own their fluids and keep their own animation clocks.
	_streams = null
	if layout.map_id < 3 or layout.map_id == Layout.CARP:
		_streams = Streams.new()
		_streams.build(_stage, layout, _voxel)
		if _streams.sea:
			_streams.quay_lights(_stage,lamps)
	match layout.map_id:
		1: _buildings = Pagoda.new()
		2: _buildings = Harbor.new()
		3: _buildings = Folio.new()
		4: _buildings = Orrery.new()
		5: _buildings = Fondant.new()
		6: _buildings = Festival.new()
		7: _buildings = Reef.new()
		Layout.APIARY: _buildings = Apiary.new()
		Layout.CANYON: _buildings = Canyon.new()
		Layout.AIRMAIL: _buildings = Airmail.new()
		Layout.LOTUS: _buildings = Lotus.new()
		Layout.ABYSS_MAIL: _buildings = AbyssMail.new()
		Layout.STARPORT: _buildings = Starport.new()
		Layout.WHALE_CITY: _buildings = WhaleCity.new()
		Layout.STORM_SAILS: _buildings = StormSails.new()
		0: _buildings = Mill.new()
		_: _buildings = Landmarks.new()
	_buildings.build(_stage, layout, _voxel, _streams.falls if _streams else _ground)
	_sky = null
	if layout.map_id < 3:
		var garden := Flora.new()
		garden.build(_stage, layout, _voxel)
		_fine.append(garden.tips)
		_fine.append(garden.grass)
		_soft_shadows.append(garden.blooms)
		_soft_shadows.append(garden.tips)
		_sky = Atmosphere.new()
		_sky.build(_stage, layout, _voxel, _buildings.chimney_top)
	if layout.map_id == Layout.CARP:
		_sky = Atmosphere.new()
		_sky.build(_stage,layout,_voxel,Vector3.ZERO)
	_egret = null
	if layout.map_id == 2:
		_egret = Egret.new()
		_egret.build(_stage, _voxel, _streams.sea)
	# Persist the same list of layered batches when baking or mounting.
	for child in _stage.get_children():
		if child is MultiMeshInstance3D and child.has_meta("base_instances"):
			_fine.append(child)
	set_quality(q)
	advance(0.0)

func can_build(p: Vector2) -> bool:
	return layout != null and layout.can_build(p)

func set_quality(q: int) -> void:
	quality = clampi(q, 0, 3)
	# Small silhouette accents can skip the shadow pass without losing the
	# canopy or the main shadows. Keep switching cheap and reversible.
	for shape in _soft_shadows:
		if shape:
			shape.cast_shadow = (GeometryInstance3D.SHADOW_CASTING_SETTING_ON if quality>=2
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	for shape in _fine:
		if not shape:continue
		if shape.has_meta("base_instances"):
			shape.multimesh.visible_instance_count = -1 if quality>0 else int(shape.get_meta("base_instances"))
		else:
			shape.visible = quality>0
	if _streams:
		_streams.set_quality(quality)
	if _legend and layout.map_id == Layout.REEF:
		_legend.material.set_shader_parameter("detail",quality)
	if _buildings:
		_buildings.set_quality(quality)
	if _sky:
		_sky.set_quality(quality)

func advance(dt: float) -> void:
	if not _voxel:
		return
	clock += dt
	_voxel.set_shader_parameter("moment", clock)
	if _ground:
		_ground.set_shader_parameter("moment", clock)
	if _streams:
		_streams.animate(clock)
	_buildings.animate(clock)
	if _sky:
		_sky.animate(clock)
	if _legend:
		_legend.animate(clock)
	if _egret:
		_egret.animate(clock)

static func file(id:int)->String:
	return "res://baked/v22_isle%d.scn"%id

func mount(scene:PackedScene,q:int)->void:
	_stage=scene.instantiate()
	layout=Layout.new(0,_stage.get_meta("board"))
	path=layout.path
	_bind(self,_stage.get_meta("animation"))
	if _legend:_legend.land=layout
	_buildings.layout=layout
	add_child(_stage)
	set_quality(q)
	advance(0.)

# Rebind the procedural animation controllers to their exact baked nodes
# and shared materials. Only build-time, project-owned scenes are accepted.
func _bind(subject:Object,fields:Dictionary)->void:
	for field in fields:
		var value=fields[field]
		if value is Dictionary:
			var part:RefCounted=subject.get(field)
			if part==null:part=value.factory.new()
			_bind(part,value.fields)
			subject.set(field,part)
		elif value is Array:
			var target:Array=subject.get(field)
			target.clear()
			for item in value:target.append(_stage.get_node(item) if item is NodePath else item)
		elif value is NodePath:subject.set(field,_stage.get_node(value))
		else:subject.set(field,value)
