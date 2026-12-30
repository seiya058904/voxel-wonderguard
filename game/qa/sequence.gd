extends SceneTree
## Miniature camera study of genuine battles. No combat values are injected.
const Rig=preload("res://core/lighting.gd")
const Camera=preload("res://core/orbit.gd")
const Island=preload("res://world/island.gd")
const Battle=preload("res://sim/battle.gd")
const Strategy=preload("res://sim/strategy.gd")
const Cast=preload("res://units/cast.gd")
const FX=preload("res://fx/spectacle.gd")
const Mixer=preload("res://core/mixer.gd")
const Profile=preload("res://core/archive.gd")
const FORM={"bolt":0,"arc":1,"mortar":0,"frost":2,"bloom":1,"sun":2}
var cam:=Camera.new()
var island:=Island.new()
var actors:=Cast.new()
var light:=Rig.new()
var sound:=Mixer.new()
var fx:=FX.new()
var sim:=Battle.new()
var guide
var opts:=OS.get_cmdline_user_args()

func _initialize()->void:
	call_deferred("run")

func purchase()->void:
	for _i in 80:
		var action:Dictionary=guide.next_order(sim)
		if action.is_empty(): break
		if action.type=="build": action.skin=FORM[action.kind]
		if not guide.execute(sim,action):break
	sim.start_wave()

func frame(delta:float,show:bool)->void:
	guide.fight(sim)
	sim.step(delta)
	var events:=sim.take_events()
	if not show: return
	island.advance(delta)
	light.advance(delta)
	fx.retire(events)
	actors.sync(sim.towers,sim.enemies,delta)
	fx.advance(delta,sim.enemies)
	sound.advance(delta)
	fx.consume(events)
	cam.advance(delta)

func run()->void:
	var target:=int(opts[0])
	var offset:=float(opts[1])
	var duration:=float(opts[2])
	var rate:=int(opts[3])
	var map_id:=int(opts[4])
	var stage:=Node3D.new()
	root.add_child(stage)
	for part in [light,cam,island,actors,fx,sound]: stage.add_child(part)
	light.theme(map_id)
	light.set_quality(3)
	island.build(map_id,3)
	actors.set_theme(Battle.default_skin(map_id))
	actors.set_quality(3)
	fx.actors=actors
	fx.audio=sound
	fx.camera=cam
	fx.configure(3,true,true)
	sim.setup(island.path,0,map_id)
	guide=Strategy.new(island,"panorama")
	while sim.wave<target:
		if sim.phase=="ready":purchase()
		elif sim.phase=="defeat" or sim.phase=="victory":
			push_error("Campaign ended before sequence")
			quit(1)
			return
		else: frame(.1,false)
	for j in roundi(offset*30):frame(1./30.,false)
	sound.apply(Profile.Settings)
	sound.location(map_id)
	if target%5==0:sound.play_song(Mixer.THEMES[sim.preview(target).skins.boss])
	cam.lens(true)
	island.advance(offset)
	for j in roundi(duration*rate):
		var t:=float(j)/rate
		if opts.has("sweep"):
			var s:=smoothstep(.1,7.,t)
			var s2:=smoothstep(6.7,12.4,t)
			cam.focus(Vector3(-5.5+5.*s+3.*s2,.76,.31),-24.+32.*s+4.*s2,31.+12.*s2,8.+3.2*s+7.3*s2,j==0)
		else:
			cam.focus(Vector3(0,.86,0),9.,41.,19.68,j==0)
		var delta:=1./float(rate)
		if fx.freeze>0.:
			fx.freeze-=delta
			delta*=.18
		frame(delta,true)
		await RenderingServer.frame_post_draw
		if j%rate==0:
			print("Shot ",j," | ",sim.wave," active ", sim.enemies.size(), " kills ",sim.kills)
			if opts.has("stills"):
				var out:=ProjectSettings.globalize_path("res://../evidence/")
				root.get_texture().get_image().save_png(out+"take-%d-%04d.png" % [target,j])
	sound.silence()
	for i in 5:await process_frame
	await preload("res://core/retirement.gd").drain(self)
	quit()
