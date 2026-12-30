extends SceneTree
## Real campaign rendered through the production scene, with deterministic
## strategy inputs. Skip idle frames only before the wave under review.
const Lighting = preload("res://core/lighting.gd")
const Orbit = preload("res://core/orbit.gd")
const Landscape = preload("res://world/island.gd")
const Battle = preload("res://sim/battle.gd")
const Pilot = preload("res://sim/strategy.gd")
const Actors = preload("res://units/cast.gd")
const FX = preload("res://fx/spectacle.gd")
const Audio = preload("res://core/mixer.gd")
const Profile = preload("res://core/archive.gd")
var cam := Orbit.new()
var world := Landscape.new()
var sim := Battle.new()
var actors := Actors.new()
var fx := FX.new()
var mixer := Audio.new()
var rig := Lighting.new()

func _initialize() -> void:
	call_deferred("run")

func take(name:String) -> void:
	var pic := root.get_texture().get_image()
	var filename := ProjectSettings.globalize_path("res://../evidence/"+name+".png")
	print(name," ",sim.wave," | ",sim.enemies.size()," creatures | ",sim.towers.size()," turrets | ",fx.bits._count," particles | ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," draws | ",pic.save_png(filename))

func run():
	var opts:=OS.get_cmdline_user_args()
	var label:=opts[0]
	var wave:=int(opts[1])
	var id:=int(opts[2])
	var quality:=int(opts[3])
	var stage:=Node3D.new()
	root.add_child(stage)
	for item in [rig,cam,world,actors,fx,mixer]:
		stage.add_child(item)
	rig.theme(id)
	rig.set_quality(quality)
	world.build(id,quality)
	actors.set_theme(id)
	actors.set_quality(quality)
	mixer.apply(Profile.Settings)
	mixer.location(id)
	fx.actors=actors
	fx.camera=cam
	fx.audio=mixer
	fx.configure(quality,true,false)
	cam.focus(Vector3(0,.0,.52),7,42,20.0,true)
	sim.setup(world.path,0,id)
	var bot=Pilot.new(world,"panorama" if opts.has("panorama") else "showcase")
	bot.mix_skins=opts.has("mix")
	while sim.wave < wave:
		if sim.phase == "ready": bot.begin(sim)
		elif sim.phase=="victory":sim.continue_endless()
		elif sim.phase=="defeat":
			push_error("Defeat before requested wave")
			quit(2)
			return
		else:
			bot.fight(sim)
			sim.step(.105)
		sim.take_events()
	world.advance(2.0)
	for i in 7: await RenderingServer.frame_post_draw
	var dt:=1./30.
	var wait:=0
	var boss_time:=-1
	var boom_time:=-1
	var arc_time:=-1
	var views:=0
	var time:=Time.get_ticks_msec()
	for i in 1350:
		if sim.phase != "active": break
		bot.fight(sim)
		sim.step(dt)
		world.advance(dt)
		var events:=sim.take_events()
		fx.retire(events)
		actors.sync(sim.towers,sim.enemies,dt)
		fx.advance(dt,sim.enemies)
		mixer.advance(dt)
		cam.advance(dt)
		fx.consume(events)
		for e in events:
			if e.type=="spawn" and e.kind=="boss": boss_time=i
			if e.type=="impact" and i>wait: boom_time=i
			if e.type=="shot" and e.kind=="arc" and e.points.size()>2 and i>wait: arc_time=i
		var boss:=boss_time>0 and i-boss_time in [60,150,258,360]
		if i%70==0 or boss or (i==boom_time+4 and boom_time>0) or (i==arc_time+2 and arc_time>0):
			if opts.has("close"):
				var p:=Vector2(-6,1.3)
				for en in sim.enemies:
					if en.kind=="boss": p=en.pos
				cam.focus(Vector3(p.x,.86,p.y),-18,34,8.,true)
			for j in 2: await RenderingServer.frame_post_draw
			if (i%210==0 and i!=0 or boss or (i==boom_time+4 and boom_time>0) or (i==arc_time+2 and arc_time>0)) and views<15:
				take(label+"-%04d" % i)
				views+=1
				wait=i+87
	print("LAB COMPLETE ",sim.phase," elapsed ", Time.get_ticks_msec()-time)
	mixer.silence()
	await create_timer(.18).timeout
	quit()
