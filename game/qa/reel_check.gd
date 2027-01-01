extends "res://qa/journey.gd"
## Navigate the real catalogue, including replay, pausing, half speed and both evolutions.

func run()->void:
	folder=ProjectSettings.globalize_path("res://../evidence/"+cmds[0])
	DirAccess.make_dir_recursive_absolute(folder)
	quick=cmds.has("fast")
	app.qa=true
	root.add_child(app)
	current_scene=app
	await frames(6)
	app.set_process(false)
	await time(.88)
	await tap("guide")
	await tap("view_3_1")
	await tap("evolve3")
	await time(.42)
	await snap("01-gallery")
	await tap("demo")
	check(app.display.showcase,"open demo")
	await time(.884)
	await snap("02-lightning")
	await key(KEY_SPACE)
	var paused:float=app.display._time
	await time(.72)
	check(app.show_paused and app.display._time==paused,"pause demonstration")
	await tap("demo_slow")
	await tap("demo_play")
	await time(.52)
	check(app.show_slow and not app.show_paused and is_equal_approx(app.display._time-paused,31./120.),"play at half speed")
	await tap("demo_slow")
	await tap("evolve4")
	await time(.73)
	await snap("03-alt")
	check(app.display.showcase and app.display.row==4,"evolution within action")
	await tap("demo_prev")
	check(app.display.index==2 and app.display.row==4,"cycle to previous with form")
	await key(KEY_RIGHT)
	check(app.display.index==3 and app.display.row==4,"cycle with keyboard")
	await key(KEY_ESCAPE)
	check(app.page=="guide" and not app.display.showcase,"return to gallery")
	await tap("show_foes")
	await tap("view_6_3")
	await time(.12)
	await snap("04-monster")
	await key(KEY_ENTER)
	check(app.display.foe and app.display.showcase,"monster preview")
	await time(1.36)
	await snap("05-king")
	await tap("view_0_3")
	await time(.62)
	await snap("06-ink")
	await tap("demo")
	check(app.display.showcase and app.display._time<.024,"rewind")
	await tap("cancel")
	check(app.page=="guide" and not app.display.showcase,"back to monster list")
	if cmds.has("all"):
		for which in [false,true]:
			await tap("show_foes" if which else "show_allies")
			await tap("shelf0")
			await tap("view_0_0")
			await tap("demo")
			var width:int=7 if which else 6
			for family in (app.Battle.SKIN_COUNT if which else app.Battle.TOWER_COUNT):
				for role in width:
					if not which and app.stock[role][family].is_empty():continue
					for form in (1 if which else 5):
						if not which:await tap("evolve%d"%form)
						var keyname:="%s-%d-%d-%d"%["foe" if which else "guard",family,role,form]
						check(app.display.foe==which and app.display.index==role and app.display.skin==family,"role "+keyname)
						for moment in [1.12,2.13]:
							await time(moment)
							if (family+role+form)%7==0:await snap(keyname+"-"+str(moment))
					await tap("demo_next")
			await tap("cancel")
	await key(KEY_ESCAPE)
	check(app.page=="title","back to title")
	print("REEL CHECK ","FAIL" if bad else "PASSED")
	app._quit_game()
