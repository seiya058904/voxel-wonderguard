extends "res://qa/journey.gd"
## Input-level verification of the active boss animations inside the collection.
func run()->void:
	folder=ProjectSettings.globalize_path("res://../evidence/"+cmds[0])
	DirAccess.make_dir_recursive_absolute(folder)
	quick=cmds.has("fast")
	await setup()
	await tap("guide")
	await tap("show_foes")
	for skin in app.Battle.SKIN_COUNT:
		if cmds.size()>1 and not cmds.has(str(skin)) and not cmds.has("all"): continue
		await tap("view_6_%d"%skin)
		await tap("demo")
		var effects=app.display._effects
		var clock:=0.
		for step in [2.067,2.32,2.83,3.53,4.57]:
			await time(step-clock)
			clock=step
			if step==2.067:
				check(effects.commands.count>0,"No signature "+str(skin))
				print("Skin ",skin," strips ",effects.commands.count)
			if skin==6 and step==3.53:check(effects.commands.count==3,"No knockout stars")
			if step<2.4 or skin==6 or step==2.83 and skin in [1,3,7]:
				var file:="%d-%d"%[skin,roundi(step*60.)]
				await snap(file)
				if not quick:app.display.get_texture().get_image().save_png(folder.path_join("cast-"+file+".png"))
		await tap("cancel")
	await key(KEY_ESCAPE)
	check(app.page=="title","back to title")
	print("SIGNATURE CHECK ","FAIL" if bad else "PASSED")
	app._quit_game()
