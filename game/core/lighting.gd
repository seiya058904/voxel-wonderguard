extends Node3D
## Distinct light rigs keep the navigable plane clear even in the night harbour.
var compatible:=RenderingServer.get_current_rendering_method()=="gl_compatibility"
var air:=FogVolume.new()
var rays:=ShaderMaterial.new()
var sky_clock:=0.
const SkyShader = preload("res://core/sky.gdshader")
var env := Environment.new()
var sky_mat := ShaderMaterial.new()
var sun := DirectionalLight3D.new()
var rim := DirectionalLight3D.new()
var scene_id := 0
var chosen := 0 if OS.has_feature("web") else 2
var calm := false
var _applied := -1
var contacts:MultiMesh
const RADII:={"boss":1.53,"ward":.76,"shell":.72,"wisp":.44,"dash":.48}

func _contact_layer()->void:
	var plane:=PlaneMesh.new()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://core/contact.gdshader")
	material.render_priority=-10
	plane.material=material
	contacts=MultiMesh.new()
	contacts.transform_format=MultiMesh.TRANSFORM_3D
	contacts.mesh=plane
	contacts.custom_aabb=AABB(Vector3(-23.,-1.,-14.),Vector3(46.,2.,28.))
	var layer:=MultiMeshInstance3D.new()
	layer.multimesh=contacts
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(layer)

func ground_figures(towers:Array,enemies:Array)->void:
	var count:=towers.size()+enemies.size()
	if count>contacts.instance_count:contacts.instance_count=nearest_po2(count)
	var i:=0
	for unit:Dictionary in towers:
		var p:Vector2=unit.pos
		contacts.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(p.x+.08,.025,p.y+.06)))
		i+=1
	for unit:Dictionary in enemies:
		var p:Vector2=unit.pos
		var r:float=.39 if unit.get("child",false) else RADII.get(unit.kind,.57)
		var basis:=Basis.from_scale(Vector3(r,1.,r*.88))
		contacts.set_instance_transform(i,Transform3D(basis,Vector3(p.x+.04,.079,p.y+.03)))
		i+=1
	contacts.visible_instance_count=count

func _ready() -> void:
	var zone := WorldEnvironment.new()
	add_child(zone)
	zone.environment = env
	sky_mat.shader = SkyShader
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 5.2
	env.ssao_radius = 0.67
	env.ssao_power = 1.88
	env.ssao_detail = 0.86
	env.ssao_sharpness = 0.92
	env.ssao_intensity = 2.65
	env.ssao_light_affect = 0.55
	env.ssil_radius = 2.1
	env.ssil_intensity = 1.2
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.glow_normalized = true
	env.glow_hdr_threshold = 1.26
	env.glow_hdr_scale = 1.75
	env.glow_hdr_luminance_cap = 7.0
	env.glow_bloom = 0.005
	env.set_glow_level(0,0.42)
	env.set_glow_level(1,0.9)
	env.set_glow_level(2,0.78)
	env.set_glow_level(3,0.52)
	env.set_glow_level(4,0.22)
	env.set_glow_level(5,0.1)
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 48.0
	env.fog_depth_end = 77.0
	env.fog_depth_curve = 1.78
	env.fog_density = 0.83
	env.fog_sky_affect = 0.0
	env.fog_sun_scatter = 0.04
	env.adjustment_enabled = true
	add_child(sun)
	add_child(rim)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 72.0
	sun.directional_shadow_pancake_size = 14.0
	sun.shadow_enabled = not OS.has_feature("web")
	sun.shadow_normal_bias = 0.38
	sun.shadow_bias = 0.024
	sun.shadow_blur = 1.45
	sun.light_angular_distance = 0.0
	sun.light_specular = 0.68
	rim.light_specular = 0.28
	rim.rotation_degrees = Vector3(-29,-160,0)
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	rim.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	env.volumetric_fog_density=0.
	env.volumetric_fog_sky_affect=0.
	env.volumetric_fog_ambient_inject=1.38
	env.volumetric_fog_anisotropy=.18
	env.volumetric_fog_length=76.
	env.volumetric_fog_detail_spread=.38
	env.volumetric_fog_temporal_reprojection_enabled=false
	sun.light_volumetric_fog_energy=2.31
	rim.light_volumetric_fog_energy=.17
	add_child(air)
	air.size=Vector3(52.,18.,39.)
	air.position.y=6.5
	if not compatible:
		rays.shader=load("res://core/shafts.gdshader")
		air.material=rays
	theme(0)
	set_quality(chosen,calm)

func theme(id: int) -> void:
	scene_id = id
	sky_clock=0.
	var sky_colors := [
		["2572db","89bbea","fef2db","86aeed"],
		["c06980","ffc894","ffe7ad","f9d2ce"],
		["101d58","3861ad","64eaeb","42629e"],
		["6f4c46","e7a95e","ffd38f","614040"],
		["060720","181132","705ec5","31265c"],
		["ce936d","ffdaa4","ffe4c4","f6ceb9"],
		["2561d1","89acef","fffde5","81b2fc"],
		["057e98","021937","52d7d9","16739d"],
		["104a48","cde977","ffdf86","a9c95d"],
		["1d1034","b63537","ffad60","904168"],
		["191557","fc9a7b","ffda9e","947abc"],
		["080e33","152c68","7889cf","293b6d"],
		["173774","030d32","458ddc","125089"],
		["4e2b7e","ff9d71","ffc17f","ae7fa8"],
		["0c0d3e","f7a490","ffc397","cb8fbc"],
		["11205f","2882a8","fde1ad","6684b7"]
	][id] as Array
	sky_mat.set_shader_parameter("upper",Color(sky_colors[0]))
	sky_mat.set_shader_parameter("lower",Color(sky_colors[1]))
	sky_mat.set_shader_parameter("haze",Color(sky_colors[2]))
	sky_mat.set_shader_parameter("dusk",[0.,.71,1.,0.,2.2,0.,0.,3.,0.,4.,2.,5.,3.4,2.,2.,0.][id])
	env.ambient_light_color = Color(["bdd5ff","c1c8fc","9cbfff","b5dbfb","9eb5ff","c8c6ff","c4d8ff","9fbcff","d0edff","ac99e3","c1b6ff","a5bdf5","9fbcff","c1b6ff","c1b6ff","9cbfff"][id])
	env.ambient_light_energy = [.313,.326,.289,.338,.341,.321,.344,.311,.303,.268,.315,.293,.292,.274,.276,.277][id]
	env.fog_light_color = Color(sky_colors[3])
	env.fog_light_energy = [0.99,0.95,0.67,0.68,0.54,0.88,1.07,.66,.91,.81,1.02,.65,0.78,1.02,1.02,0.67][id]
	env.tonemap_exposure = [.983,.998,.925,.959,.981,.973,.923,.931,.993,.981,1.014,.979,1.022,1.045,.972,1.029][id]
	env.adjustment_saturation = [1.133,1.134,1.164,1.151,1.121,1.118,1.131,1.199,1.125,1.068,1.146,1.149,1.177,1.174,1.131,1.173][id]
	env.adjustment_contrast = [1.172,1.169,1.147,1.161,1.189,1.162,1.174,1.143,1.193,1.172,1.163,1.188,1.184,1.179,1.17,1.184][id]
	sun.light_color = Color(["ffebc6","ffcf91","abcaff","ffd197","ffdfaf","ffe3ba","ffe1ad","ffe2b0","ffefbe","ffc486","ffcc9b","ffe1be","ffe2b0","ffcc9b","ffcc9b","ffdbab"][id])
	sun.light_energy = [2.391,2.135,1.813,2.15,2.276,2.279,2.107,2.399,2.224,2.472,2.28,2.196,2.493,2.463,2.386,2.319][id]
	sun.rotation_degrees = [Vector3(-33,-123,0),Vector3(-28,127,0),Vector3(-32,-52,0),Vector3(-34,-114,0),Vector3(-32,-121,0),Vector3(-33,-121,0),Vector3(-39,-109,0),Vector3(-42,-109,0),Vector3(-36,-125,0),Vector3(-36,126,0),Vector3(-37,-54,0),Vector3(-39,129,0),Vector3(-33,-128,0),Vector3(-34,-46,0),Vector3(-31,-122,0),Vector3(-33,-46,0)][id]
	rim.light_color = Color(["fff1da","ff8570","52ffec","a1f2ff","9baaff","ffcc96","f4fbff","a3e6ff","fff4cd","bf9cff","ffa5cb","78c6ff","a3e6ff","ffa5cb","ffa5cb","52ffec"][id])
	rim.light_energy = [.781,.814,.674,.544,.917,.679,.604,.626,.656,.839,.85,.996,.794,.923,.814,.921][id]
	rim.rotation_degrees=Vector3(-26,29,0) if id in [0,3,4,5,8,10,13,14,15] else Vector3(-29,-160,0)
	rim.light_specular=.28
	if id in [10,13,15]:
		rim.light_specular=.439
		rim.light_color=Color("ffc0ae") if id!=15 else Color("ffdfa2")
		rim.rotation_degrees=Vector3(-19.,-162.,.0)
	if id in [11,14]:
		rim.light_color=Color("f59aff" if id==14 else "b5d9ff")
		rim.rotation_degrees=Vector3(-19.,41.,0.)
		rim.light_specular=.493
	if id==6:rim.rotation_degrees=Vector3(-8.,157.,0.)
	if id in [7,12]:rim.rotation_degrees=Vector3(-20.,38.,0.)
	env.fog_depth_begin=47.5 if id==7 else (50.5 if id>=8 else 48.)
	env.fog_depth_end=69. if id in [7,12] else 77.
	env.fog_depth_curve=1.43 if id==7 else (2.16 if id>=8 else 1.78)
	if compatible:
		# The LDR path has neither indirect illumination nor the volumetric
		# return from the sky. Lift the shade, not the clipped highlights.
		var dark:=id in [2,4,7,8,9,11,12,14]
		var copper:=id in [8,9,10,13,14,15]
		env.ambient_light_energy*=1.921 if dark else 1.485
		env.ambient_light_color=env.ambient_light_color.lerp(Color("efedff"),.431)
		sun.light_energy*=.793 if copper else .861
		env.tonemap_exposure*=.979 if copper else 1.031
		env.adjustment_contrast=1.034 if dark else 1.062
		env.adjustment_saturation=1.027 if copper else 1.056
	rays.set_shader_parameter("underwater",id in [7,12])
	rays.set_shader_parameter("sun_vector",sun.global_transform.basis.z)
	rays.set_shader_parameter("halo",Color(["ffda87","ffae71","86caff","ffd295","806fb1","ffce74","ffe7b8","89efed","ffe9a1","ff966c","ffeeac","abdfff","89efed","ffeeac","ffeeac","86caff"][id]))
	rays.set_shader_parameter("density",[.034,.014,.011,.019,.013,.015,.018,.016,.016,.021,.018,.010,.016,.018,.018,.011][id])
	rays.set_shader_parameter("offset",[0.,2.,-2.,1.2,0.,2.,1.7,1.24,1.,-1.8,1.2,-1.,1.24,1.2,1.2,-2.][id])
	_glow()

func _glow()->void:
	env.glow_intensity = (0.25 if calm else 0.74) * (1.28 if scene_id in [2,4] else 1.0)
	env.glow_bloom=.028 if scene_id in [0,1,3,5,6] else .008
	env.glow_hdr_threshold=1.26
	if scene_id in [10,13,14,15]:
		env.glow_intensity=.251 if calm else .937
		env.glow_hdr_threshold=1.073
		env.glow_bloom=.013 if calm else .033

func set_quality(q: int, dim: bool = false) -> void:
	chosen = q
	calm = dim
	_glow()
	if _applied==q:return
	_applied=q
	var viewport := get_viewport()
	# Medium raises resolution and scene detail but reuses the Web lighting
	# variants already compiled on Low. Real shadows begin at High.
	var lightweight:=q<2 and OS.has_feature("web")
	sun.shadow_enabled=not lightweight
	if lightweight and not contacts:_contact_layer()
	if contacts and not lightweight:contacts.visible_instance_count=0
	viewport.msaa_3d = [Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][q]
	viewport.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q < 2 and not compatible else Viewport.SCREEN_SPACE_AA_DISABLED
	viewport.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if q == 0 and not compatible else Viewport.SCALING_3D_MODE_BILINEAR
	viewport.scaling_3d_scale = 0.72 if q == 0 else 1.0
	viewport.use_debanding = q >= 2 and not compatible
	env.ssao_enabled = q >= 1 and not compatible
	env.ssil_enabled = q >= 3 and not compatible
	env.volumetric_fog_enabled=q>=3 and not compatible
	air.visible=env.volumetric_fog_enabled
	env.glow_enabled = q >= 1 and not lightweight
	env.glow_strength = 0.96 if q >= 2 else 0.75
	rim.visible = q > 0 and not lightweight
	sun.shadow_normal_bias = [.76,.51,.38,.38][q]
	sun.shadow_bias = [.09,.052,.024,.024][q]
	sun.shadow_blur = 1.32 if q < 2 else 1.82
	if DisplayServer.get_name() != "headless":
		var budget:=[512,1024,2048,2048] if OS.has_feature("web") else [1024,2048,4096,4096]
		RenderingServer.directional_shadow_atlas_set_size(budget[q],true)
		RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW,RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,RenderingServer.SHADOW_QUALITY_SOFT_HIGH][q])

func advance(dt:float)->void:
	sky_clock+=dt
	if air.visible:rays.set_shader_parameter("moment",sky_clock)
	if scene_id in [2,4,7,9,10,11,12,13,14]:sky_mat.set_shader_parameter("moment",sky_clock)
