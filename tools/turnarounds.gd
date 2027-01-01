extends SceneTree
## Renders actual tower meshes for art direction. Usage from repository root
## godot --path game --script ../tools/turnarounds.gd -- 1 12
## Pass "selected" for the eight numbered concept finalists.
const Cast := preload("res://units/cast.gd")
class Page extends Control:
	var pictures:Array[Texture2D]=[]
	var labels:Array[String]=[]
	var units:Array[String]=[]
	var font:=FontVariation.new()
	func _ready()->void:
		font.base_font=load("res://fonts/NotoSansSC.ttf")
		font.variation_opentype={"weight":740}
	func text(t:String,x:float,y:float,w:float,pt:int,col:Color)->void:
		draw_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,w,pt,col)
	func _draw()->void:
		var ink:=Color("f3f8fc")
		var gold:=Color("ffce74")
		var mint:=Color("7ae6d6")
		draw_rect(Rect2(0,0,2304,2112),Color("081222"))
		var poses:=["正面","侧面","后方","终极  A","终极  B"]
		for i in poses.size():
			text(poses[i],78.+i*454.,76.,420,37,mint)
		for i in pictures.size():
			var row:=floori(i/5.)
			var px:=18+454*(i%5)
			var py:=112+498*row
			draw_rect(Rect2(px,py,451,493),Color("11263a") if row%2==0 else Color("142d43"))
			var pic:=pictures[i]
			var pos:=Vector2(px+226.,py+225.)-pic.get_size()*.5
			draw_texture(pic,pos+Vector2(3,6),Color(.0,.03,.12,.47))
			draw_texture(pic,pos)
			if i%5==0:
				text(labels[row],px+28,py+466,90,36,gold)
				text(units[row],px+122,py+466,315,35,ink)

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
	stage.size=Vector2i(928,928)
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
	var viewport:=SubViewport.new()
	viewport.size=Vector2i(2304,2112)
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var board:=Page.new()
	board.size=viewport.size
	viewport.add_child(board)
	var roster:Array=JSON.parse_string(FileAccess.get_file_as_string("res://../docs/roster.json"))
	var args:=OS.get_cmdline_user_args()
	var selected:=args.has("selected")
	var ids:=[]
	var labels:=[]
	if selected:
		ids=[86,85,87,89,88,91,92,90]
		labels=[86,87,97,103,104,133,134,138]
	else:
		var first:=int(args[0]) if args.size()>0 else 1
		var last:=int(args[1]) if args.size()>1 else first+3
		ids=range(maxi(1,first),mini(last,84)+1)
		labels=ids
	var dir:=ProjectSettings.globalize_path("res://../evidence/")
	DirAccess.make_dir_recursive_absolute(dir)
	for begin in range(0,ids.size(),4):
		board.pictures.clear()
		board.labels.clear()
		board.units.clear()
		var end:=mini(begin+4,ids.size())
		for slot in range(begin,end):
			var i:int=ids[slot]-1
			var skin:=floori(i/6.)
			board.labels.append("%02d"%labels[slot])
			board.units.append(roster[skin].guards[i%6].name)
			for view in 5:
				var prop:=actor.preview(Cast.TOWERS[i%6],1 if view<3 else 4,maxi(0,view-2),skin)
				prop.rotation_degrees.y=58. if i==63 and view==4 else [21.,82.,-149.,39.,-35.][view]
				stage.add_child(prop)
				var bounds:AABB=prop.transform*prop.get_aabb()
				var point:=bounds.get_center()
				var h:float=[2.4,1.,4.6,2.9,3.5][view]
				cam.look_at_from_position(point+Vector3(0,h,7.0),point)
				cam.size=maxf(bounds.size.x,bounds.size.y+(h/7.)*bounds.size.z)*1.12
				await RenderingServer.frame_post_draw
				var frame:=stage.get_texture().get_image()
				var region:=frame.get_used_rect()
				if region.size.x<10 or region.size.y<10:
					push_error("Missing figure")
					quit(1)
					return
				var obj:=frame.get_region(region)
				var scale:=392./maxi(region.size.x,region.size.y)
				obj.resize(roundi(region.size.x*scale),roundi(region.size.y*scale),Image.INTERPOLATE_LANCZOS)
				board.pictures.append(ImageTexture.create_from_image(obj))
				prop.queue_free()
		board.queue_redraw()
		viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		for j in 2:await RenderingServer.frame_post_draw
		var out:=viewport.get_texture().get_image()
		var file:=("selected" if selected else "study")+"-%02d-%02d.jpg"%[labels[begin],labels[end-1]]
		var result:=out.save_jpg(dir.path_join(file),.94)
		if result!=OK:
			push_error(error_string(result))
			quit(1)
			return
		print(file," ",result," ",out.get_size())
		viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	await preload("res://core/retirement.gd").drain(self)
	quit()
