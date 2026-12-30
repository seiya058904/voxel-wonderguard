extends SceneTree

func _initialize()->void:
	var font:=load("res://fonts/NotoSansSC.ttf") as FontFile
	var tags:=font.get_supported_variation_list()
	print(tags)
	var src:=TextServerManager.get_primary_interface()
	print(src.name_to_tag("weight"),"  ",src.name_to_tag("wght"))
	for i in tags:
		print(src.tag_to_name(i))
	for id in ["wght","weight",src.name_to_tag("weight")]:
		for k in [200,540,730,900]:
			var a:=FontVariation.new()
			a.base_font=font
			a.variation_opentype={id:k}
			print(id," ",k," ",a.get_string_size("Guardians 1234")," ",a.get_rids()[0])
	quit()
