extends "res://qa/journey.gd"
## Play a complete campaign via legal strategy orders and check the post-match
## controls, then intentionally under-defend with one tower for the loss page.
const Strategy=preload("res://sim/strategy.gd")

func _finish(cleared:bool)->void:
	var sim=app.sim
	app._enter()
	app.fade=0.
	var pilot:=Strategy.new(app.island,"showcase")
	if not cleared:
		var post:Vector2=pilot.bends[0]
		check(app.island.can_build(post) and sim.build("bolt",post,0)>0,"one guard")
	while sim.phase not in ["victory","defeat"]:
		if sim.phase=="ready":
			var started:bool=pilot.begin(sim) if cleared else sim.start_wave()
			if not started:
				check(false,"starting wave")
				return
		if cleared:pilot.fight(sim)
		sim.step(.1)
		var events:Array=sim.take_events()
		if sim.phase in ["victory","defeat"]:
			app.actors.sync(sim.towers,sim.enemies,.016)
			app._events(events)
			break
	await time(1.58 if cleared else .74)
	await time(.057)
	check(app.page==("victory" if cleared else "defeat"),"corresponding results")
	await snap("opening" if cleared else "defeat")
	if cleared:
		await time(.294)
		await snap("medal")
		await time(.394)
		await snap("stars")
		await time(2.31)
		await snap("victory")
		check(app.stars==app.hud.star_cues or not app.book.prefs.motion,"stars announced")
		await tap("endless")
		check(app.sim.endless and app.page=="battle","continue to endless")
		await snap("endless")
	else:
		await tap("retry")
		check(app.page=="battle" and app.sim.wave==0,"retry")

func run()->void:
	folder=ProjectSettings.globalize_path("res://../evidence/"+cmds[0])
	DirAccess.make_dir_recursive_absolute(folder)
	await setup()
	app.book.prefs.motion=not cmds.has("calm")
	app.book.prefs.flashes=not cmds.has("calm")
	app.book.prefs.rightbar=cmds.has("right")
	app._apply_options()
	if cmds.size()>1 and cmds[1].is_valid_int():app.map_choice=int(cmds[1])
	await _finish(true)
	await _finish(false)
	print("AWARDS ","FAIL" if bad else "PASSED")
	app._quit_game()
