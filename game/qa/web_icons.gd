extends SceneTree
## Generate only the actual HUD resolution for the Web export. Retain the
## transparent gutters to prevent sampling adjacent portraits at fractional DPI.
const Battle=preload("res://sim/battle.gd")
const EDGE:=112

func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://baked"))
	for skin in Battle.TOWER_COUNT:
		var image:=Image.load_from_file(ProjectSettings.globalize_path("res://ui/lineup_%d.png"%skin))
		var grid:=Vector2i(7,6) if skin<Battle.SKIN_COUNT else Vector2i(6,5)
		if not image or image.get_size()!=grid*224:
			push_error("Invalid source sheet %d"%skin)
			quit(1)
			return
		image.resize(grid.x*EDGE,grid.y*EDGE,Image.INTERPOLATE_LANCZOS)
		var path:="res://baked/lite_%d.webp"%skin
		if image.save_webp(path,true,.91)!=OK:
			push_error("Web icon atlas write failed")
			quit(1)
			return
		var web:=Image.load_from_file(ProjectSettings.globalize_path(path))
		if not web or web.get_size()!=image.get_size() or web.detect_alpha()==Image.ALPHA_NONE:
			push_error("Web atlas did not round-trip")
			quit(1)
			return
		print("ATLAS ",skin," ",web.get_size())
	quit()
