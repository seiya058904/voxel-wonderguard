extends SceneTree
## Art build step. Every thumbnail is a portrait of the live, lit 3D geometry.
## Rows 0..4 are the five evolutions, row 5 the seven enemies. No UI mock art.
const Cast := preload("res://units/cast.gd")
const N := 224
var cam := Camera3D.new()
var actor := Cast.new()
var stage := SubViewport.new()

func _initialize() -> void:
	call_deferred("run")

func lamp(power:float, turn:Vector3, tint:String, shadow:bool=false)->void:
	var light:=DirectionalLight3D.new()
	light.light_color=Color(tint)
	light.light_energy=power
	light.light_specular=.60
	light.rotation_degrees=turn
	light.shadow_enabled=shadow
	light.shadow_normal_bias=.3
	light.shadow_bias=.02
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	stage.add_child(light)

func run()->void:
	stage.size=Vector2i(640,640)
	stage.transparent_bg=true
	stage.own_world_3d=true
	stage.msaa_3d=Viewport.MSAA_4X
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	stage.add_child(actor)
	stage.add_child(cam)
	cam.environment=Environment.new()
	var env:=cam.environment
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e1eeff")
	env.ambient_light_energy=.41
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=5.4
	env.adjustment_enabled=true
	env.adjustment_saturation=1.13
	env.adjustment_contrast=1.08
	env.ssao_enabled=true
	env.ssao_radius=.34
	env.ssao_intensity=3.0
	env.ssao_light_affect=.5
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.far=16.
	cam.current=true
	lamp(1.98,Vector3(-44,-48,0),"ffebc5",true)
	lamp(.48,Vector3(-20,68,0),"b2f4ff")
	lamp(1.4,Vector3(-54,156,0),"ffeddc")
	var series:=OS.get_cmdline_user_args()
	if series.is_empty():
		for i in preload("res://sim/battle.gd").TOWER_COUNT:series.append(str(i))
	for s in series:
		var skin:=int(s)
		var has_foes:=skin<Cast.FOE_STYLES.size()
		var atlas:=Image.create_empty(N*(7 if has_foes else 6),N*(6 if has_foes else 5),false,Image.FORMAT_RGBA8)
		for y in (6 if has_foes else 5):
			for x in (7 if y==5 else 6):
				if y<5 and not preload("res://sim/arsenal.gd").TRAITS[skin].has(Cast.TOWERS[x]):continue
				var prop: MeshInstance3D
				if y==5:
					prop=actor.enemy_preview(Cast.ENEMIES[x],skin)
				else:
					prop=actor.preview(Cast.TOWERS[x],mini(4,y+1),maxi(0,y-2),skin)
				prop.rotation_degrees.y= -34. if y==5 else 37.
				stage.add_child(prop)
				var bounds:AABB=prop.transform*prop.get_aabb()
				var p:=bounds.get_center()
				cam.look_at_from_position(p+Vector3(0,3.2,7.0),p)
				cam.size=maxf(bounds.size.x,bounds.size.y+.46*bounds.size.z)*1.12
				await RenderingServer.frame_post_draw
				var image:=stage.get_texture().get_image()
				var rect:=image.get_used_rect()
				if rect.size.x<=1 or rect.size.y<=1:
					push_error("Thumbnail empty  %d / %d / %d" % [skin,x,y])
					quit(2)
					return
				var trimmed:=image.get_region(rect)
				var ratio:float=(N-12.)/maxi(trimmed.get_width(),trimmed.get_height())
				trimmed.resize(roundi(rect.size.x*ratio),roundi(rect.size.y*ratio),Image.INTERPOLATE_LANCZOS)
				var cell:=Vector2i(x,y)*N+((Vector2i(N,N)-trimmed.get_size())/2)
				atlas.blit_rect(trimmed,Rect2i(Vector2i.ZERO,trimmed.get_size()),cell)
				prop.queue_free()
		var code:=atlas.save_png("res://ui/lineup_%d.png" % skin)
		print("Cast ",skin," | ",37 if has_foes else 5*preload("res://sim/arsenal.gd").TRAITS[skin].size()," icons | ",error_string(code))
		if code!=OK:
			quit(2)
			return
	await preload("res://core/retirement.gd").drain(self)
	quit()
