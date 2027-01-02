extends SubViewport
## Live reference turntable. Uses the same MultiMesh motion and shaders as the map.
const Cast=preload("res://units/cast.gd")
const Plinth=preload("res://units/plinth.gd")
const Showcase=preload("res://units/showcase.gd")
const Spectacle=preload("res://fx/spectacle.gd")
var actors:=Cast.new()
var eye:=Camera3D.new()
var foe:=false
var index:=0
var row:=0
var skin:=0
var spin:=0.
var pitch:=23.
var zoom:=1.
var quiet:=false
var _unit:Dictionary={}
var _span:=1.
var _time:=0.
var _delay:=0.
var _plinth:=Node3D.new()
var _arena:=Node3D.new()
var _aim:=Vector3.ZERO
var _bounds:=AABB()
var _match:=Showcase.new()
var _effects:Spectacle
var _saved_view:=Vector3(-36.,23.,1.)
var _angle_bias:=0.
const STATIC_SIZE:=Vector2i(900,696)
const ACTION_SIZE:=Vector2i(1472,828)
var showcase:=false
var _sound
var _quality:=2
var _flash:=true

func _ready()->void:
	own_world_3d=true
	transparent_bg=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(eye)
	add_child(actors)
	add_child(_plinth)
	add_child(_arena)
	_arena.visible=false
	eye.current=true
	eye.projection=Camera3D.PROJECTION_ORTHOGONAL
	eye.far=30.
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("0e2336")
	# Blend the far edge of the arena into its surround when the view is
	# lowered towards the ground. The cast sits entirely before the fade.
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=17.4
	env.fog_depth_end=27.1
	env.fog_depth_curve=1.17
	env.fog_density=1.
	env.fog_light_color=env.background_color
	env.fog_light_energy=1.
	env.fog_sky_affect=1.
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b1ccff")
	env.ambient_light_energy=.338
	env.ssao_enabled=not OS.has_feature("web")
	env.ssao_light_affect=.78
	env.ssao_radius=.407
	env.ssao_intensity=3.75
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=6.51
	env.tonemap_exposure=.91
	env.adjustment_enabled=true
	env.adjustment_saturation=1.066
	env.adjustment_contrast=1.051
	env.glow_bloom=.014
	env.glow_intensity=.31
	env.glow_strength=.84
	eye.environment=env
	_light(Vector3(-49,-60,0),1.813,Color("ffe6c4"),true)
	_light(Vector3(-24,139,0),1.346,Color("9edfff"))
	_light(Vector3(-19,27,0),.308,Color("ffeae4"))
	Plinth.new().stand(_plinth)
	set_quality(0 if OS.has_feature("web") else 2)

func _light(turn:Vector3,power:float,color:Color,shadows:=false)->void:
	var key:=DirectionalLight3D.new()
	key.rotation_degrees=turn
	key.light_color=color
	key.light_energy=power
	key.light_specular=.68
	key.shadow_enabled=shadows and not OS.has_feature("web")
	key.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	key.shadow_bias=.012
	key.shadow_normal_bias=.26
	add_child(key)

func _size_for(action:bool)->Vector2i:
	if _quality==0 and OS.has_feature("web"):
		return Vector2i(832,468) if action else Vector2i(480,372)
	return ACTION_SIZE if action else STATIC_SIZE

func set_quality(quality:int)->void:
	_quality=clampi(quality,0,3)
	actors.set_quality(_quality)
	eye.environment.ssao_enabled=_quality>=2 and not OS.has_feature("web")
	msaa_3d=Viewport.MSAA_4X if _quality>=2 else Viewport.MSAA_2X if _quality>0 and not OS.has_feature("web") else Viewport.MSAA_DISABLED
	size=_size_for(showcase)

func set_showcase(on:bool,audio,quality:int,flash:bool)->void:
	_sound=audio
	if quality!=_quality:set_quality(quality)
	_flash=flash
	actors.set_flash(_flash)
	if _unit.is_empty():return
	if on and not showcase:
		_saved_view=Vector3(spin,pitch,zoom)
	elif showcase and not on:
		spin=_saved_view.x
		pitch=_saved_view.y
		zoom=_saved_view.z
	showcase=on
	size=_size_for(showcase)
	render_target_update_mode=SubViewport.UPDATE_ALWAYS
	if showcase:
		_open_stage()
	else:
		_display_one()

func choose(which:bool,n:int,theme:int,step:int=0)->void:
	render_target_update_mode=SubViewport.UPDATE_ALWAYS
	actors.clear()
	actors.trim_gallery()
	var change:=which!=foe or n!=index or theme!=skin or _unit.is_empty()
	foe=which
	index=n
	row=step
	skin=theme
	_time=0.
	if change:
		zoom=1.
		spin=-36.
		pitch=23.
		_delay=1.8
	var kind:String=Cast.ENEMIES[index] if foe else Cast.TOWERS[index]
	var branch:=maxi(0,step-2)
	var level:=mini(4,step+1)
	var mesh:MeshInstance3D
	if foe:mesh=actors.enemy_preview(kind,skin)
	else:mesh=actors.preview(kind,level,branch,skin)
	_bounds=mesh.get_aabb()
	mesh.free()
	if not foe and step<4:
		var next_step:=step+1
		actors.prepare_guard(kind,mini(4,next_step+1),maxi(0,next_step-2),skin)
	_unit={"kind":kind,"id":1,"pos":Vector2.ZERO,"aim":Vector2.DOWN,"level":level,
		"branch":branch,"skin":skin,"dir":Vector2.DOWN,"hp":100.,"max_hp":100.,
		"slow":0.,"stun":0.,"shield":0.,"burn":0.,"dist":0.}
	if showcase:
		if change:_saved_view=Vector3(-36.,23.,1.)
		_open_stage()
	else:
		_display_one()

func _display_one()->void:
	_time=0.
	_angle_bias=0.
	actors.clear()
	if _effects:
		_effects.clear()
		_effects.visible=false
	transparent_bg=true
	eye.environment.glow_enabled=false
	eye.environment.fog_enabled=false
	_arena.visible=false
	_plinth.visible=true
	var diameter:=maxf(_bounds.size.x,_bounds.size.z)
	var disk:=diameter*.69
	_plinth.scale=Vector3.ONE*disk
	_plinth.position=Vector3.ZERO
	_span=maxf(_bounds.end.y+.73*disk,diameter*1.13)
	_aim=Vector3(0,_bounds.end.y*.46,0)
	_unit.dist=0.
	update(0.)

func _open_stage()->void:
	if not _effects:
		Plinth.new().arena(_arena)
		_effects=Spectacle.new()
		_effects.actors=actors
		add_child(_effects)
	_effects.visible=true
	_effects.audio=_sound
	_effects.configure(_quality,_flash,false)
	transparent_bg=false
	eye.environment.glow_enabled=_quality>0 and _flash
	eye.environment.fog_enabled=true
	_arena.visible=true
	_plinth.visible=not foe
	_plinth.scale=Vector3.ONE
	zoom=1.
	_angle_bias=0.
	spin=-29. if foe else 12.
	pitch=21. if foe else 24.
	if foe and skin==7 and _unit.kind=="boss":
		spin=-34.
		pitch=14.
	_delay=0.
	_frame_action()
	var stage_radius:=_span*.96
	_arena.scale=Vector3(stage_radius,1.,stage_radius)
	_restart()
	update(0.)

func _frame_action()->void:
	# The orthographic height includes the longitudinal projection of the
	# podium, the highest moving parts, and an allowance for a shell in flight.
	# Fit once per card. The camera must never pump as an enemy is destroyed.
	var pitch_rad:=deg_to_rad(pitch)
	var c:=cos(pitch_rad)
	var s:=sin(pitch_rad)
	var diameter:=maxf(_bounds.size.x,_bounds.size.z)
	var peak:=_bounds.end.y
	var top:float
	var bottom:float
	var width:float
	if foe:
		var boss:bool=_unit.kind=="boss"
		peak+=.27 if boss else .37 if _unit.kind=="dash" else .19
		if boss and skin==0:peak+=.79 # Furnace flame clears the top edge.
		if boss and skin==2:peak+=.58 # Spray over the ice castle.
		if skin==4 and _unit.kind=="wisp":peak+=.26 # Rising dandelion seeds.
		if skin==7 and _unit.kind=="ward":peak+=.17 # Lanterns unfurl above the arcade.
		top=peak*c+s*(.52+diameter*.17)
		bottom=-(.43 if boss else .29)-s*diameter*.36
		width=maxf(5.78 if boss else 2.44,diameter*1.06)
	else:
		peak+=[.13,.18,.11,.16,.11,.13][index]
		if skin==2 and _unit.kind=="arc":peak+=.23 # Manta's outer fin rises over the body.
		if skin==4 and _unit.kind=="frost":peak+=.31 # Lifting spirit and wing curl.
		if skin==5 and _unit.kind=="sun":peak+=.11 # Top of the orbiting probe.
		if skin==6 and _unit.kind=="bolt":peak+=.23+.079*mini(row,3) # Raised solar vanes.
		# The vertical battery's missile rises above its launch cell before
		# turning towards the target. Reserve the apex and the trailing flame.
		if skin==7 and _unit.kind=="mortar":peak=maxf(peak,3.83+.127*_unit.level)
		if skin==7 and _unit.kind=="frost" and row==3:peak+=.14 # Violet ice vanes.
		if skin==9 and _unit.kind=="sun":peak+=.34 # Twin stacks vent above the housing.
		if _unit.kind=="mortar":
			peak=maxf(peak,2.86)
			# Embers over the volcanic crab and the orbital cat's stardust
			# travel above the ballistic centreline on the two final branches.
			if skin in [2,3] and row>=2:peak+=.13+.072*(row-2)
		var yaw:=deg_to_rad(spin+6.2)
		var depth:float=-Showcase.PAD.dot(Vector2(sin(yaw),cos(yaw)))
		# Tall silhouettes need clearance for their moving tips. Offset the
		# camera centre as well as the span, keeping the pad in the frame.
		top=peak*c+s*(depth+diameter*.21)
		if skin>=8 or (skin==6 and _unit.kind=="sun"):
			top+=.21+.14*clampf((peak-2.16)*.91,0.,1.)
			bottom=-.88
		else: bottom=-1.03
		width=4.69
	var height:=maxf(width,(top-bottom)/.828)
	_span=height/1.16
	_aim=Vector3(0.,(top+bottom)*.5/c,0.)

func _restart()->void:
	_time=0.
	_effects.clear()
	actors.clear()
	_match.play(_unit,foe)
	if not foe:
		# A two-sided weapon needs a different lane for its rear shot.
		var pad:Vector2=_match.towers[0].pos
		_plinth.position=Vector3(pad.x,0.,pad.y)
	actors.sync(_match.towers,_match.enemies,0.)

func _action(dt:float)->void:
	if dt<=0.:return
	if _match.repeat:_restart()
	_match.advance(dt)
	var feed:=_match.take_events()
	_effects.retire(feed)
	actors.sync(_match.towers,_match.enemies,dt)
	_effects.advance(dt,_match.enemies)
	_effects.consume(feed)

func update(dt:float)->void:
	if render_target_update_mode==SubViewport.UPDATE_DISABLED:return
	_time+=dt
	_delay=maxf(0.,_delay-dt)
	if showcase:
		_action(dt)
		if _delay==0. and not quiet:
			_angle_bias=lerpf(_angle_bias,6.2*sin(_time*1.26),1.-exp(-dt*3.1))
	elif _delay==0. and not quiet:
		spin-=dt*8.2
	var y:=deg_to_rad(pitch)
	var a:=deg_to_rad(spin+_angle_bias)
	eye.look_at_from_position(_aim+Vector3(sin(a)*cos(y),sin(y),cos(a)*cos(y))*13.,_aim)
	eye.size=_span*1.16*zoom
	if showcase:return
	if foe:
		_unit.dist+=dt*.68
		_unit.pulse=4.2-fposmod(_time,4.2)
		_unit.calls=floori(_time/4.2)
		_unit.speed=1.
		_unit.velocity=1.88 if index==1 and _unit.pulse<.75 else 1.
		actors.sync([],[_unit],dt)
	else:
		actors.sync([_unit],[],dt)

func drag(rel:Vector2)->void:
	spin-=rel.x*.48
	pitch=clampf(pitch+rel.y*.32,3.,76.)
	_delay=7.

func magnify(by:float)->void:
	zoom=clampf(zoom*pow(1.14,by),.42,1.39)
	_delay=4.

func hide_model()->void:
	if showcase:
		spin=_saved_view.x
		pitch=_saved_view.y
		zoom=_saved_view.z
	if _effects:
		_effects.clear()
		_effects.audio=null
	_sound=null
	showcase=false
	size=_size_for(false)
	transparent_bg=true
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	actors.clear()
	actors.trim_gallery(8)
