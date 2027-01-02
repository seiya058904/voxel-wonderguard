extends Node3D
## A pair of fixed GPU rings carries geometry and soft energy. Real lights
## belong only to chosen impacts, with strict per-frame spatial budgets.
const Ammunition=preload("res://fx/ammunition.gd")
const Gardens=preload("res://fx/gardens.gd")
const Flourish=preload("res://fx/flourish.gd")
const Command=preload("res://fx/command.gd")
const FoeFx=preload("res://fx/foe_fx.gd")
const Rime=preload("res://fx/rime.gd")
const RimeShader=preload("res://fx/rime.gdshader")
const PlumeShader=preload("res://fx/puff.gdshader")
const Shape=preload("res://fx/puff.gd")
const Shadow=preload("res://fx/scorch.gdshader")
const Batch = preload("res://fx/batch.gd")
const DebrisShader = preload("res://fx/chips.gdshader")
const RibbonShader=preload("res://fx/ribbon.gdshader")
const PulseShader = preload("res://fx/ripple.gdshader")
const AMBER := Color(1.0,.29,.025)
const GOLD := Color(1.0,.66,.08)
const HOT := Color(1.0,.91,.42)
const WHITE := Color(1.,.98,.86)
const MINT := Color(.12,1.,.45)
const BLUE := Color(.025,.54,1.)
const ICE := Color(.32,.89,1.)
const PINK := Color(.92,.13,.42)
const LILAC := Color(.32,.15,1.)
const DARK := Color(.055,.043,.069)
const RED := Color(.64,.054,.034)
const INK := Color(.11,.12,.15)
const COLORS := {"bolt":GOLD,"mortar":AMBER,"arc":BLUE,"frost":ICE,"sun":HOT,"bloom":MINT,"skill":AMBER}
var bits := Batch.new()
var halos := Batch.new()
var volumes:=Batch.new()
var lances:=Batch.new()
var ribbons:=Batch.new()
var cinders:=Batch.new()
var clock := 0.0
var quality := 2
var calm := false
var motion := true
var freeze := 0.0
var commands:=Command.new()
var foes:=FoeFx.new(self)
var ammo:=Ammunition.new(self)
var gardens:=Gardens.new(self)
var style:=Flourish.new(self)
var frontier:=preload("res://fx/frontier.gd").new(self)
var _rng := RandomNumberGenerator.new()
var _next_puff := 0.
var _last_fx := 0.
var _lights: Array[OmniLight3D]=[]
var _light_age := PackedFloat32Array()
var _duration := PackedFloat32Array()
var _energy := PackedFloat32Array()
var actors
var camera
var audio

func _ready() -> void:
	_rng.seed=92599
	commands.attach(self)
	add_child(ribbons)
	ribbons.init(RibbonShader,Batch.ribbon_mesh(),512)
	add_child(bits)
	add_child(halos)
	add_child(volumes)
	add_child(lances)
	lances.init(RimeShader,Rime.bake(),384)
	add_child(cinders)
	volumes.init(PlumeShader,Shape.build(),196)
	cinders.init(Shadow,QuadMesh.new(),112)
	bits.init(DebrisShader,BoxMesh.new(),4096)
	halos.init(PulseShader,QuadMesh.new(),256)
	for i in 8:
		var lamp := OmniLight3D.new()
		lamp.omni_attenuation=1.2
		lamp.light_specular=.62
		lamp.light_volumetric_fog_energy=.0
		lamp.light_bake_mode=Light3D.BAKE_DISABLED
		lamp.visible=false
		add_child(lamp)
		_lights.append(lamp)
		_light_age.append(0.)
		_duration.append(1.0)
		_energy.append(0.0)

func configure(q: int, flash: bool, shake: bool) -> void:
	quality=q
	calm=not flash
	motion=shake
	ammo.configure(calm)
	commands.dim(calm)
	ribbons.mat.set_shader_parameter("flash_gain",.38 if calm else 1.)
	bits.mat.set_shader_parameter("flash_gain",.53 if calm else 1.0)
	lances.mat.set_shader_parameter("flash_gain",.53 if calm else 1.)
	volumes.mat.set_shader_parameter("flash_gain",.66 if calm else 1.0)
	halos.mat.set_shader_parameter("flash_gain",.43 if calm else 1.0)

func clear() -> void:
	foes.strikes.clear()
	commands.clear()
	foes.sprinting.clear()
	foes.gathering.clear()
	ammo.clear()
	clock=0.0
	freeze=0.0
	_next_puff=0.
	_last_fx=0.
	bits.reset()
	halos.reset()
	volumes.reset()
	cinders.reset()
	lances.reset()
	ribbons.reset()
	for i in _lights.size():
		_light_age[i]=0.0
		_lights[i].visible=false

func _lamp(p: Vector3, color: Color, radius: float, strength: float, hold: float) -> void:
	if calm or quality==0: return
	var low := INF
	var slot := -1
	for i in [0,2,5,8][quality]:
		var curr := _light_age[i]/_duration[i]*_energy[i]
		if curr>0.1 and _lights[i].position.distance_squared_to(p)<.4:
			if curr>strength:return
			slot=i
			break
		if curr<low:
			slot=i
			low=curr
	if slot<0 or low>strength and low<INF and _lights[slot].position.distance_squared_to(p)>.4: return
	var lamp := _lights[slot]
	lamp.visible=true
	lamp.position=p
	lamp.omni_range=radius
	lamp.light_color=color.linear_to_srgb()
	lamp.light_energy=strength
	_energy[slot]=strength
	_light_age[slot]=hold
	_duration[slot]=hold

func _rate(n: int) -> int:
	return maxi(1,roundi(n*[.28,.6,1.,1.32][quality]))

func _angle(a: float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func _ground(p: Vector2, h: float = .09) -> Vector3:
	return Vector3(p.x,h,p.y)

func _box(p: Vector3,v: Vector3,s: Vector3,c: Color,d: float,k: int,param: float=1.,delay: float=0.) -> void:
	bits.spawn(p,v,s,c,clock+delay,d,k,param)
	_last_fx=clock

func _halo(p:Vector3,rad:float,c:Color,life:float,style:int=2,power:float=1.,delay:float=0.,vel:Vector3=Vector3.ZERO) -> void:
	halos.spawn(p,vel,Vector3.ONE*rad,c,clock+delay,life,style,power)

func _line(a:Vector3,b:Vector3,width:float,c:Color,d:float=.14,power:float=2.6,delay:float=0.) -> void:
	_box(a,b-a,Vector3(width,width,1.),c,d,6,power,delay)

func _sparks(p:Vector3,c:Color,n:int,speed:float,scale:float=1.,delay:float=0.) -> void:
	var count := _rate(n)
	for i in count:
		var force := _rng.randf_range(.35,1.)
		var v := _angle(TAU*i/count+_rng.randf_range(-.32,.32))*force
		v.y=_rng.randf_range(.05,.95)
		var w:= _rng.randf_range(.018,.052)*scale
		_box(p,v*speed,Vector3(w,w,w*_rng.randf_range(2.,5.7)),c.lerp(WHITE,_rng.randf_range(.0,.46)),_rng.randf_range(.13,.4),1,3.1,delay)

func _shatter(p:Vector3,n:int,c:Color,scale:float,delay:float=0.) -> void:
	for i in _rate(n):
		var v := _angle(i*2.3999+_rng.randf())*_rng.randf_range(.8,2.85)
		v.y=_rng.randf_range(1.2,4.9)
		var s := _rng.randf_range(.067,.193)*scale
		_box(p+v*.04,v*sqrt(scale),Vector3(s,s*_rng.randf_range(.5,1.4),s*_rng.randf_range(.78,1.9)),c.lightened(_rng.randf_range(0.,.13)),_rng.randf_range(.61,1.02),0,1.,delay)

func _shock(p:Vector3,r:float,large:bool,echo:bool=false,delay:float=0.,family:int=0) -> void:
	var scale:=clampf(r*.404,.51,1.54)*(.77 if echo else 1.)
	var centre:=p+Vector3.UP*.36*scale
	var intensity:=1.31 if large else 1.
	var profile:=scale*intensity
	var light_color:Color=[AMBER,Color(1.,.081,.128),Color(1.,.14,.006)][family]
	var hot_tint:Color=[Color(1.,.92,.87),Color(1.,.48,1.7),Color(1.12,.79,.36)][family]
	var floor_mark:=Vector3(p.x,.044,p.z)
	if p.y<.5:
		cinders.spawn(floor_mark,Vector3.ZERO,Vector3(r*.81,1.,1.),Color(.045,.022,.028),clock+delay,1.35,1,.68)
	_halo(p,r*1.12,light_color.lerp(GOLD,.32),.47,0,1.02,delay)
	_halo(centre,r*.86,light_color,.37,2,.84,delay)
	if large:_halo(p,r*1.22,AMBER,.54,0,.85,delay+.095)
	# Stagger the hot core, rolling lobes, cool smoke and lingering embers.
	_billow(centre,Vector3.UP*.23*profile,Vector3(1.23,1.15,1.23)*scale,HOT.lerp(WHITE,.88),.35,0,1.22,delay)
	var count:=maxi(4,_rate(11 if large else 8))
	for i in count:
		var radial:=_angle(i*2.39996)
		var ring:=i%3
		var speed:=_rng.randf_range(.86,1.15)
		var extent:=scale*_rng.randf_range(.64,1.04)
		var v:Vector3=radial*[.69,.61,.26][ring]*scale*speed
		v.y=profile*[.12,.53,.88][ring]*speed
		var timing:=delay+_rng.randf_range(.0,.031)+.025*ring
		var life:=_rng.randf_range(.265,.335)+.03*ring
		_billow(centre+radial*.08*scale,v,Vector3(1.,.85+ring*.15,1.)*extent,hot_tint,life,0,_rng.randf_range(.54,.87),timing)
		if quality>0 and i%4!=3:
			var drift:=radial*scale*_rng.randf_range(.25,1.21)
			drift.y=profile*_rng.randf_range(.85,2.2)
			var ash:=Color(.16,.126,.13).lerp(Color(.28,.255,.25),_rng.randf()*.85)
			if family==1:ash=Color(.43,.098,.18)
			_billow(centre+v*.58,drift,Vector3.ONE*extent*_rng.randf_range(.62,1.19),ash,life*2.14,1,1.48,timing+.122)
	# A fan of incandescent needles cuts across the first expanding sphere.
	for i in _rate(23 if large else 13):
		var along:=_angle(i*2.4)*_rng.randf_range(.6,1.)
		along.y=_rng.randf_range(.05,1.23)
		var diam:=_rng.randf_range(.02,.044)*scale
		var len:=_rng.randf_range(.22,.64)*profile
		_box(centre+along*.27*scale,along*_rng.randf_range(6.,11.)*scale,Vector3(diam,diam,len),GOLD.lerp(WHITE,.26),_rng.randf_range(.136,.27),1,3.15,delay+.012)
	_sparks(centre,GOLD,48 if large else 23,9.05*sqrt(scale),intensity,delay+.043)
	_shatter(centre,14 if large else 6,INK,scale*.81,delay+.054)
	for i in _rate(27 if large else 11):
		var dir:=_angle(i*2.4)
		var v:=dir*_rng.randf_range(.86,2.7)
		v.y=_rng.randf_range(1.2,3.65)
		_box(centre+dir*.48*scale,v,Vector3.ONE*_rng.randf_range(.031,.086)*scale,GOLD if i%3==0 else AMBER,.57,9,2.,delay+_rng.randf_range(.085,.28))
	if delay==0.:
		_lamp(p+Vector3.UP*1.43,light_color,r*1.71,2.2*intensity,.36)
		if motion:camera.kick(.135 if large else .032)

func _billow(p:Vector3,v:Vector3,dims:Vector3,c:Color,life:float,k:int,heat:float,delay:float)->void:
	if not volumes.visible:return
	volumes.spawn(p,v,dims,c,clock+delay,life,k,heat)

func _ribbon(a:Vector3,b:Vector3,width:float,c:Color,d:float,style:int,power:float,delay:float=0.)->void:
	if quality==0:return
	ribbons.spawn(a,b-a,Vector3(width,1.,1.),c,clock+delay,d,style,power)

func _arc(from:Vector3,to:Vector3,breadth:float,hue:Color,delay:float,curve:int=0)->void:
	var span:=to-from
	var dist:=span.length()
	if dist<.042:
		_sparks(to,hue,3,2.7,.69,delay)
		return
	var bend:=minf(.296,dist*.153)
	var diameter:=breadth*(6.4 if quality>0 else 6.9)
	# The strip carries the main conductor and both forks in one instance.
	# All modes keep the opaque-looking core even with reduced flashes.
	ribbons.spawn(from,span,Vector3(diameter,bend,curve),hue,clock+delay,.197,9,1.18)
	_halo(to,.62,hue,.194,2,1.17,delay)
	_sparks(to,hue.lerp(ICE,.68),3,3.58,.77,delay)

func _focus(p:Vector3,b:Vector3,e:Dictionary,i:int,size:float)->void:
	if e.skin in [6,7]:
		style.focus(p,b,e,i,size)
		return
	var heat:=clampf(e.get("heat",0)/16.,0.,1.)
	var hue:Color=[Color(1.,.09,.016),Color(1.,.38,.044),Color(1.,.24,.095),Color(1.,.56,.071),Color(1.,.69,.052),Color(.27,.28,1.)][e.skin]
	if e.skin==5:
		hue=Color(1.,.29,.043) if e.branch==1 else Color(.073,.56,1.)
	if e.branch==2:
		hue=[BLUE,PINK,Color(.45,1.,.07)][i%3] if e.skin==0 else [PINK,BLUE,AMBER][(i+e.skin)%3]
	var focus:=size*(.78+heat*.46)*(.85 if e.branch==2 else 1.)
	_line(p,b,.076*focus,hue,.198,2.06)
	# Prism, sun mirror, harbor lantern, hummingbird, sunflower and eclipse.
	_ribbon(p,b,[.52,.44,.67,.39,.49,.58][e.skin]*focus,hue,.212,[1,4,8,6,1,7][e.skin],1.24)
	_line(p+Vector3.UP*.021*focus,b+Vector3.UP*.021*focus,.036*focus,HOT,.145,3.41)
	_halo(b,.81*focus,hue,.22,2,1.36)
	_halo(p,.56*focus,HOT,.14,2,1.05)
	if i==0:
		_lamp(b,hue,2.11,.68+.72*heat,.24)
		_sparks(b,hue,2 if heat<.6 else 4,2.84,.62)
		if e.skin==1 and e.get("splash",0.)>0.:
			_halo(Vector3(b.x,.071,b.z),e.splash,AMBER,.43,4,1.23)
			_billow(b,Vector3.UP*.21,Vector3.ONE*.79,WHITE,.264,0,1.04,.0)
			_sparks(b,HOT,9,4.47,.81)
		if e.skin==0 and heat>.35:
			_halo(p,.38*focus,hue,.146,20,.98,.0,p.direction_to(b)*4.7)
		elif e.skin==2 and (e.get("heat",0)%4)==0:
			_halo(Vector3(b.x,.064,b.z),.86,hue,.42,14,1.11)
		elif e.skin==4:
			var ray:=p.direction_to(b)
			var side:=ray.cross(Vector3.UP).normalized()
			if side.is_zero_approx():side=Vector3.LEFT
			var local_up:=side.cross(ray)
			for j in 5:
				var theta:=TAU*j/5.+clock*4.6
				var loose:=side*cos(theta)+local_up*sin(theta)
				_box(p+loose*.168,loose*1.24+ray*.29,Vector3(.088,.04,.19)*focus,HOT,.318,12,2.23)
			if heat>.48:_halo(Vector3(b.x,.075,b.z),1.21*focus,hue,.38,11,1.1)
		elif e.skin==5:
			_halo(p,.63*focus,GOLD,.28,12,1.16)
			if e.get("proc",false):
				_halo(b,1.09*focus,hue,.25,6,1.48)
				foes._curl(b,HOT,9,1.32,.66,.29,.0,true)
		elif e.skin==3:
			var drift:=(b-p).cross(Vector3.UP).normalized()
			for j in 2:
				_box(p,Vector3.UP*.43+drift*(1.18 if j==0 else -1.18),Vector3(.045,.04,.138),GOLD,.33,12,1.74)

func _leaf(p:Vector3,b:Vector3,e:Dictionary,index:int,size:float)->void:
	if e.skin in [6,7]:
		style.leaf(p,b,e,index,size)
		return
	var tone:Color=[MINT,Color(.42,.95,.15),Color(.049,.93,.81),Color(.29,.91,.072),Color(.94,.067,.173),Color(.49,.066,1.)][e.skin]
	var bloom:Color=[Color(.75,1.,.09),PINK,Color(1.,.28,.36),Color(.89,.99,.13),Color(1.,.84,.28),Color(.044,.85,.72)][e.skin]
	var wing:=(b-p).cross(Vector3.UP).normalized()
	if e.skin>=4:
		var flask:bool=e.skin==5
		var loft:=.47 if flask else .38
		ammo.shoot(Ammunition.BOTTLE if flask else Ammunition.MUSHROOM,p,b,clock,.209,size,loft)
		for j in 5:
			var u:=float(j+1)/6.
			var point:=p.lerp(b,u)+Vector3.UP*(4.*loft*u*(1.-u))
			_box(point,wing*sin(j*2.4)*.74+Vector3.UP*.36,Vector3.ONE*.103,tone if j%2 else bloom,.209,9,1.91,u*.164)
		if flask:
			var spread:=float(e.get("splash",0.))
			if spread>0.:
				_halo(Vector3(b.x,.086,b.z),spread,tone,.47,0,1.14,.119)
				for j in _rate(5):
					var spray:=_angle(j*2.4)
					_billow(b+spray*.31,spray*2.+Vector3.UP*.64,Vector3(.43,.52,.43),tone,.54,2,.84,.14+.011*j)
			_shatter(b,4,ICE,.41,.15)
		else:
			var spores:=MINT if e.branch==1 else HOT
			foes._curl(b,spores,5,.54,.88,.52,.156,e.branch==2)
			_halo(b,.76,spores if e.branch else bloom,.31,8 if e.branch==1 else 12,1.21,.11)
			if quality>=2 and index==0 and e.branch:
				var soil:=Vector3(b.x,.079,b.z)
				for k in 3:
					var side:=_angle(k*TAU/3.)*.61
					if e.branch==1:
						_line(soil,soil+side,.049,spores,.347,1.58,.17+k*.021)
						_halo(soil+side,.37,spores,.314,8,1.03,.23+k*.021)
					else:
						_halo(b+side,.31,spores,.358,12,1.16,.17+k*.031,Vector3.UP*1.31-side)
	elif e.skin==3:
		_ribbon(p,b,.67*size,tone,.217,2,1.2)
		for j in 3:
			var off:=float(j-1)*.153
			if j==1:ammo.shoot(Ammunition.BAMBOO,p,b,clock,.16,size)
			else:_box(p+wing*off,b-p,Vector3(.086,.046,.349)*size,tone,.19+.014*j,7,1.72)
		if index==0:
			for j in 5:
				var a:Vector3=p.lerp(b,(j+1.)*.174)
				_box(a,wing*(-1.8 if j%2 else 1.8)+Vector3.UP*1.27,Vector3(.089,.024,.23),tone,.43,12,1.31,j*.024)
	else:
		ammo.shoot(Ammunition.THORN+e.skin,p,b,clock,.158,size*1.09)
		if e.skin==0:
			_ribbon(p,b,.22*size,tone,.158,3,.84)
		elif e.skin==1:
			_halo(b,.58*size,bloom,.33,8,1.18,.067)
		else:
			for j in 4:
				_halo(p.lerp(b,j*.24),.165,tone,.24,16,.86,j*.029,Vector3.UP*.68)
	_halo(b,.88,tone,.31,2,.95,.071)
	for j in _rate(5):
		var delta:=_angle(j*2.4)
		var v:=delta*_rng.randf_range(.6,1.58)+Vector3.UP*_rng.randf_range(1.25,2.31)
		if e.skin==0 or e.skin==2:
			_box(b+delta*.07,v*.7,Vector3.ONE*_rng.randf_range(.074,.132),tone,.41,9,1.51,.06)
		else:
			_box(b+delta*.08,v,Vector3(.088,.038,.184),tone if j%2==1 else bloom,.61,12,1.46,.068)

func _bind(e:Dictionary)->void:
	# Every poison lineage shares a real .46 s root or the bounty mark.
	# Keep the centre open, including when three enemies are locked together.
	var count:=2 if quality==0 else 3
	var hue:=LILAC if e.skin==14 else MINT
	for k in e.points.size():
		var base:=_ground(e.points[k])
		if e.branch==2:
			_halo(base, .61,GOLD,.42,15,1.13)
			continue
		for j in count:
			var v:=_angle(TAU*j/count+.71*k)
			var tendril:=v.cross(Vector3.UP)*.37+Vector3.UP*.72-v*.21
			_box(base+v*.43,tendril,Vector3(.066,.087,.18),hue,.46,13,1.57)

func _launch(p:Vector3,target:Vector3,life:float,skill:bool,level:int,skin:int,delay:float=0.) -> void:
	# Mortar fuses, shell size and apex stay locked to the simulated landing.
	var d:=target-p
	var apex:=.0 if skill else clampf(d.length()*.49,.83,2.95)
	var s:=.98 if skill else .226+level*.049
	var family:=2 if skill else skin
	if delay>0.:
		s*=.73
		apex*=.82
	if family>=8:
		frontier.lob(p,target,life,family-8,s*3.)
		return
	if family in [6,7]:
		style.lob(p,target,life,family,s,delay,apex)
		return
	var hue:Color=[AMBER,Color(1.,.085,.177),Color(1.,.125,.018),Color(.445,.067,1.),Color(1.,.61,.025),Color(.99,.29,.025)][family]
	var edge:Color=[GOLD,HOT,GOLD,Color(.07,.78,1.),Color(.29,1.,.073),Color(.63,.91,1.)][family]
	if family>=4:
		ammo.shoot(Ammunition.ACORN if family==4 else Ammunition.STEAM,p,target,clock+delay,life,s*3.1,apex)
	elif family==0:
		_box(p,d,Vector3(.64,.64,1.32)*s,INK,life,5,apex)
		_box(p,d,Vector3(.67,.67,.19)*s,GOLD,life,5,apex)
		_box(p-d.normalized()*.089,d,Vector3(.71,.71,.147)*s,RED,life,5,apex)
	else:
		_billow(p,d,Vector3.ONE*s,edge if family==1 else hue,life,[3,5,3,4][family],apex,0.)
	_halo(p,s*2.87,hue,.163,2,1.23,delay)
	_sparks(p,edge,8,4.7,1.,delay)
	if delay==0.:_lamp(p,hue,2.6,1.4,.14)
	var segments:=maxi(9,_rate(22 if skill else 12))
	for i in segments:
		var f:=(i+.48)/segments
		var at:=p+d*f+Vector3.UP*4.*apex*f*(1.-f)
		var along:=(d+Vector3.UP*4.*apex*(1.-2.*f)).normalized()
		var offset:=_angle(3.71*i)*s*.34
		var when:=life*f+delay
		var scatter:=offset+Vector3.UP*.39
		var strength:=.53 if not skill else .89
		if family==4:
			var curl:=_angle(f*17.)*s*.48
			_box(at+curl,curl*3.+Vector3.UP*.74,Vector3(.118,.035,.236),edge if i%3 else hue,.47,12,1.59,when)
			_box(at+offset,-along*1.27+offset,Vector3.ONE*.092,HOT,.23,9,2.6,when)
		elif family==5:
			var wake:=at-along*s*.81
			_box(wake,-along*2.8+offset,Vector3(.086,.086,.41),HOT,.119,1,3.39,when)
			if i%2==1:
				_billow(wake,-along+scatter*.81,Vector3.ONE*s*.72,Color(.61,.71,.82),.37,1,.52,when)
		elif family==3:
			_box(at+offset,offset*2.,Vector3(.086,.084,.117),edge if i%3 else LILAC,.31,9,2.64,when)
			_billow(at,offset,Vector3.ONE*s*.84,hue,.29,2,.9,when)
			if i%4==0:
				_halo(at,s*1.84,edge,.33,3,.87,when)
		elif family==1:
			_box(at,scatter,Vector3.ONE*s*.43,GOLD if i%2==0 else PINK,.14,4,2.14,when)
			_box(at,offset*3.,Vector3(.047,.031,.116),hue if i%2==0 else GOLD,.37,12,2.35,when)
		elif family==2:
			# Ignite behind the moving rock. An irregular taper leaves its front edge readable.
			var at_tail:=at-along*s*.39+offset*.59
			_billow(at_tail,offset*1.48-along*.44,Vector3.ONE*s*_rng.randf_range(.48,.83),WHITE,.162 if skill else .13,0,strength,when)
			_box(at+offset,-along*3.+offset*3.,Vector3(.043,.043,.25)*(.98 if skill else .61),GOLD,.16,1,3.4,when)
			if quality>=1 and i%3==1:
				_billow(at_tail,scatter*.93,Vector3.ONE*s*.66,INK,.36,1,1.,when+.051)
		else:
			_box(at,offset,Vector3.ONE*s*.37,edge if i%2==0 else hue,.13,4,2.73,when)
			if quality>=1 and i%3==1:
				_billow(at,scatter,Vector3.ONE*s*.58,INK,.31,1,.37,when+.021)
		if i%2==1:
			_halo(at,s*1.67,hue,.18,2,.69,when)
	if skill:
		_halo(target,3.8,AMBER,life,1,1.4)
		_halo(target,2.47,GOLD,life,4,1.35)

func _gravity(p:Vector3,r:float,echo:bool)->void:
	var mid:=p+Vector3.UP*.63
	var violet:=Color(.345,.052,1.)
	var size:=clampf(r*.63,.86,1.66)*(.76 if echo else 1.)
	_billow(mid,Vector3.ZERO,Vector3.ONE*size,violet,.55,6,1.,.0)
	_halo(mid,1.39*size,violet,.54,6,1.71)
	_halo(mid,1.22*size,Color(.036,.42,1.),.46,7,1.64,.034)
	_halo(p,1.11*r,LILAC,.55,0,1.21)
	_halo(p,1.12*r,ICE,.36,0,.91,.095)
	_halo(mid,r,violet,.57,3,1.22)
	_lamp(mid+Vector3.UP*.38,LILAC,r*1.62,1.92,.45)
	foes._curl(mid,violet,18,r*.91,1.12,.5)
	foes._curl(p,ICE,12,r*.7,.64,.35,.02,true)
	_sparks(mid,LILAC,8,4.41,.8)
	# Expanding dust at foot level shows the actual direction of displacement.
	for j in _rate(9):
		var d:=_angle(j*2.4)
		var v:=d*_rng.randf_range(2.81,4.99)+Vector3.UP*.853
		_billow(p+d*.56,v,Vector3(.58,.36,.58),Color(.241,.17,.49),.46,1,.0,.048)
	if motion:camera.kick(.026)

func voice(kind:String,skin:int,p:Vector3,tone:float=1.,gain:float=0.)->void:
	if not audio.has_method("spatial"):
		# The headless showcase listener is intentionally silent.
		audio.play(kind,tone,gain)
		return
	var view:=get_viewport()
	var eye:=view.get_camera_3d()
	var pan:=0.
	if eye:
		pan=2.*eye.unproject_position(p).x/maxf(1.,view.get_visible_rect().size.x)-1.
	audio.spatial(kind,skin,tone,gain,pan)

func _impact(e:Dictionary)->void:
	var p:=_ground(e.pos)
	var big:bool=e.kind=="skill"
	var skin:int=e.get("skin",0)
	if not big and not e.echo and e.get("branch",0)==2:
		# The secondary fuse is a real delayed hit. Contract into its
		# centre during the .30 s between blasts, even at triple speed.
		_halo(p,e.radius*1.08,ICE,.30,1,.85)
	if skin==3 and not big:
		_gravity(p,e.radius,e.echo)
		voice("impact",skin,p,.92)
		return
	if not big and skin>=8:frontier.detonate(p,e)
	elif not big and skin==4:
		gardens.orchard(p,e.radius,e.echo)
		if quality>=2 and e.get("branch",0)==2:
			# The shell splits on the first hit and sheds leaves on the echo.
			for k in 6:
				var axis:=_angle(k*TAU/6.+(.51 if e.echo else .0))
				var thrust:=axis*(1.47 if e.echo else 2.93)+Vector3.UP*(2.3 if e.echo else 3.27)
				_box(p+axis*.29,thrust,Vector3(.13,.055,.27),MINT if e.echo else GOLD,.54,12 if e.echo else 0,1.28,k*.009)
	elif not big and skin==5:gardens.pressure(p,e.radius,e.echo)
	elif not big and skin in [6,7]:style.detonate(p,e)
	else:_shock(p,e.radius,big,e.echo,.0,0 if big else skin)
	if big:audio.play("slam")
	else:voice("impact",skin,p,.87 if e.echo else 1.)
	if big:
		if motion:freeze=.034
		return
	if skin==1:
		var centre:=p+Vector3.UP*.61
		_halo(p,e.radius,PINK,.51,4,.97)
		if not e.echo:
			for j in 8:
				var ray:=_angle(j*PI*.25)
				var tone:Color=Color(1.,.027,.22) if j%2 else GOLD
				for branch in 3:
					var f:=(branch+1.)*.286
					var pos:Vector3=centre+ray*e.radius*f+Vector3.UP*(.17+.69*sin(PI*f))
					_box(pos,ray*.82+Vector3.UP*.44,Vector3.ONE*(.148-.025*branch),tone,.313,9,2.46,.06+.037*branch)
					if branch==2:
						_sparks(pos,tone,4,2.71,.91,.178)
						_halo(pos,.59,tone,.314,12,1.36,.174)
		for to in e.get("fragments",[]):
			_line(centre,_ground(to,.64),.066,GOLD,.184,3.)
			_sparks(_ground(to,.57),GOLD,6,3.2)
		for j in _rate(19):
			var radial:=_angle(j*2.39996)
			var power:=_rng.randf_range(.81,1.27)
			var v:=radial*power*4.12+Vector3.UP*power*_rng.randf_range(1.31,3.14)
			var hue:=PINK if j%3!=1 else HOT
			_box(centre+radial*.36,v,Vector3(.055,.048,.29),hue,.36,1,2.76,.042)
			_box(centre+radial*.56,v*.56,Vector3(.07,.018,.172),hue,.79,12,1.67,.117)
		audio.play("blade",1.5,-4.8)
	elif skin==2:
		for j in _rate(9):
			var dir:=_angle(j*2.39996)
			var v:=dir*_rng.randf_range(1.2,2.87)+Vector3.UP*_rng.randf_range(2.8,6.45)
			var pale:Color=GOLD if j%2==0 else AMBER
			_box(p+dir*.31,v,Vector3.ONE*_rng.randf_range(.118,.191),pale,.78,0,1.,.081)
			_box(p+dir*.31,v,Vector3(.064,.064,.44),pale,.6,1,2.62,.082)
			if j%3==1:
				_billow(p+dir*.56,dir*.26+Vector3.UP*1.28,Vector3(.5,1.34,.5),WHITE,.32,0,.72,.109)
	if e.get("branch",0)==1:
		for j in _rate(7):
			var pos:Vector3=p+_angle(j*2.4)*e.radius*_rng.randf_range(.46,.91)
			_box(pos,Vector3.UP*1.74,Vector3(.18,.51,.18),AMBER,_rng.randf_range(.35,.62),3,1.,.17+.018*j)

func _freeze(a:Vector3,b:Vector3,e:Dictionary) -> void:
	var count:=_rate(6 if e.get("secondary",false) else (14 if e.level==4 else 9))
	var skin:int=e.skin
	var power:=.70+float(e.level)*.087
	var c:Color=[Color(.015,.37,.95),Color(.035,.44,1.),Color(.025,.52,1.),Color(.14,.25,.84),Color(.67,.21,.87),Color(.22,.076,.92),Color(.022,.591,1.),Color(.087,.821,.996)][skin]
	if e.branch==2:c=c.lerp(Color(.31,.083,.99),.37)
	var volume:float=e.radius*.82
	_halo(b,e.radius*1.1,ICE,.45,0,.94)
	_halo(b+Vector3.UP*.3,1.34,c,.41,2,.7)
	_lamp(b+Vector3.UP*1.03,c,3.7,1.1,.31)
	cinders.spawn(Vector3(b.x,.045,b.z),Vector3.ZERO,Vector3(e.radius*.88,1.,1.),Color(.025,.265,.69),clock,.69,0,.51)
	if skin==1:
		_halo(b,e.radius,Color(.105,.78,1.),.674,8,1.64,.052)
		if e.get("proc",false):
			foes._curl(b,Color(.99,.39,.66),14,e.radius*.77,1.23,.62,.073)
	elif skin==4:
		_halo(b,e.radius*1.024,Color(1.,.26,.591),.567,8,1.41,.071)
		for j in _rate(11):
			var radial:=_angle(j*2.4)
			_box(b+radial*.35+Vector3.UP*.26,radial*2.22+Vector3.UP*2.,Vector3(.117,.044,.246),PINK if j%2 else WHITE,.73,12,1.79,.071)
	elif skin==5:
		_halo(b,e.radius*1.031,LILAC,.54,9,1.76,.033)
		for j in 6:
			var star:Vector3=b+_angle(j*PI/3.)*e.radius*.82+Vector3.UP*.22
			_halo(star,.69,HOT,.38,12,1.41,j*.03,Vector3.UP*1.87)
			_box(star,Vector3.UP*1.8,Vector3.ONE*.113,ICE,.46,9,1.74,j*.03)
	if skin in [6,7]:
		style.slice(a,b,e)
	elif skin==0:
		_line(a,b,.173,c,.23,1.4)
		_line(a+Vector3.UP*.05,b+Vector3.UP*.05,.088,ICE,.17,3.3)
		_ribbon(a,b,.83*power,c,.243,8,.94)
	else:
		var wing:=(a-b).cross(Vector3.UP).normalized()
		if wing.is_zero_approx():wing=Vector3.RIGHT
		var shaft:=a.direction_to(b)
		match skin:
			1: # A pair of lotus petals opens around the axis.
				ribbons.spawn(a,b-a,Vector3(.21,.0,.0),ICE,clock,.22,10,1.36)
				ribbons.spawn(a,b-a,Vector3(.21,.0,.0),c,clock,.22,11,1.81)
			2: # The tide races between the antlers.
				_line(a,b,.059,ICE,.211,1.99)
				_ribbon(a,b,.75,c,.237,8,1.48)
				_halo(a,.42,c,.203,20,1.48,.0,shaft*3.2)
			3: # Paper slips leave the folded book one by one.
				_line(a,b,.048,c,.242,2.36)
				for j in _rate(7):
					var u:=.116*j
					_box(a.lerp(b,u),wing*(.76 if j%2 else -.76)+Vector3.UP*.81,Vector3(.139,.025,.237),ICE if j%2 else WHITE,.33,12,1.61,.124*u)
			4:
				_line(a,b,.057,ICE,.216,1.79)
				_ribbon(a,b,.64,c,.227,2,1.19)
			5:
				_line(a,b,.057,c,.194,2.31)
				_ribbon(a,b,.53,c,.24,4,1.25)
				_halo(a.lerp(b,.41),.46,HOT,.25,12,1.57,.021,shaft*2.6)
	for i in count:
		var phase:=i*2.399963 if skin!=1 else TAU*i/count
		if skin==4 and e.branch==1:phase=TAU*floorf(i*.5)/ceilf(count*.5)+(i%2)*.24
		var angle:=_angle(phase)
		var f:float=(float(i)+.45)/count
		var radius:=.12+f*volume*.85
		if skin==1:radius=volume*(.33+.22*(i%2))
		var dir:=angle*_rng.randf_range(.13,.86)
		var at:Vector3=b+angle*radius
		at.y=.046
		var height:=power*lerpf(1.62,.33,f)*_rng.randf_range(.66,1.24)
		if skin==1:height=power*(1.24-.53*(i%2))
		if skin==4 and e.branch==1:
			at=b+angle*volume*(.23+.31*(i%2))
			at.y=.046
			height=power*(1.17-.58*(i%2))
			dir=angle*(.47+.79*(i%2))
		elif skin==4 and e.branch==2 and i%2==0:
			dir=angle*1.42
			height*=.73
		var lift:=Vector3.UP*height+dir*height*.69
		var width:=clampf(height*.201,.108,.267)
		var wait:=.037+f*.099
		var life:=_rng.randf_range(.385,.655)
		lances.spawn(at,lift,Vector3(width,0,0),c,clock+wait,life,0,1.)
		_halo(at+lift*.8,.44,ICE,.21,2,.76,wait+.065)
		if quality>=1:
			var tip:=at+lift*.64
			var side:=angle.cross(Vector3.UP)
			lances.spawn(at+angle*.11,lift*.55+side*.25,Vector3(width*.63,0,0),c,clock+wait+.024,life*.87,0,1.)
			_line(at+angle*.01,at+angle*.48,.045,ICE,.31,1.81,wait+.028)
			if skin==2 and i<4:
				lances.spawn(at+lift*.45,dir*.33+side*.224+lift*.38,Vector3(width*.52,0,0),c,clock+wait+.046,life*.73,0,1.)
			_box(tip,dir*1.66+Vector3.UP*1.21,Vector3(.081,.107,.073),ICE,.36,0,1.,wait+life*.5)
		if i%3==1:
			_billow(at,dir*.87+Vector3.UP*.36,Vector3(.55,.33,.59),Color(.52,.87,.99),.48,1,.0,wait)
	_sparks(b,ICE,17,4.4)

func _shot(e:Dictionary) -> void:
	var p:Vector3=actors.fire(e.tower,e.to)
	if p.is_zero_approx(): p=_ground(e.pos,1.33)
	var size:float=1.+(e.level-1)*.16
	if e.get("proc",false): size*=1.18
	if e.kind=="bloom" and e.branch!=0:_bind(e)
	if e.has("support_to"):
		var recipient:=_ground(e.support_to,1.27)
		if e.skin==8: # The sundial winds an allied movement.
			_line(p,recipient,.034,GOLD,.169,1.37)
			_ribbon(p,recipient,.41,HOT,.22,1,1.13)
			_halo(_ground(e.support_to),1.04,GOLD,.49,10,1.74)
		else:_deliver(p,recipient,true)
	if e.get("splash",0.)>0. and e.get("trait","")!="brew":
		_halo(_ground(e.to),e.splash,COLORS[e.kind],.34,0,1.35)
	voice(e.kind,e.skin,p,1.0-(e.level-1)*.026)
	if e.kind=="arc" and e.get("charged",false) and not e.points.is_empty():
		var charged:=_ground(e.points[0],actors.enemy_height(e.kinds[0]))
		_halo(charged,.813,COLORS.bloom,.342,16,1.59)
		_sparks(charged,MINT,5,4.13,.73)
	if e.skin>=8:
		frontier.shot(p,e,size)
		return
	if e.kind=="mortar":
		_launch(p,_ground(e.to),e.duration,false,e.level,e.skin)
		if e.has("salvo"):
			_launch(p,_ground(e.to),e.duration,false,e.level,e.skin,e.salvo)
		return
	if e.kind=="frost":
		_freeze(p,_ground(e.to),e)
		if e.has("petals"):
			var second:=e.duplicate()
			second.radius*=.6
			second.level=1
			second.secondary=true
			_freeze(_ground(e.to,.53),_ground(e.petals),second)
		return
	var a:=p
	for i in e.points.size():
		var h:float=actors.enemy_height(e.kinds[i])
		var b:=_ground(e.points[i],h)
		match e.kind:
			"arc":
				if e.skin in [6,7]:
					var glow:=style.chord(a,b,e,i,size)
					if i<2:_lamp(b+Vector3.UP*.21,glow,2.133,1.126,.197)
					a=b
					continue
				var hue:Color=[BLUE,Color(.015,.71,.93),Color(.21,.29,1.),Color(.47,.113,.99),Color(.026,.89,.55),Color(1.,.41,.039)][e.skin]
				if e.branch==2:hue=hue.lerp(LILAC,.65)
				_arc(a,b,.064*size/(1.+.07*i),hue,i*.007,[0,2,1,0,2,1][e.skin])
				if e.skin==4:
					_halo(Vector3(b.x,.067,b.z),.89,hue,.41,0,.94,i*.013)
					if i==0:foes._curl(b,ICE,6,.74,.39,.39)
				elif e.skin==5 and i==0 and e.get("proc",false):
					_halo(b,1.35,GOLD,.31,12,1.72)
					_sparks(b,HOT,6,3.4,1.1)
				if i<2: _lamp(b+Vector3.UP*.21,hue,2.35,1.12,.18)
				a=b
			"bolt":
				var bore:Vector3=actors.muzzle(e.tower,i) if e.skin in [0,3,4,5] and e.branch==1 else p
				_bolt(bore if not bore.is_zero_approx() else p,b,e,i,size)
			"sun":
				var prism:Vector3=actors.muzzle(e.tower,i) if e.skin in [0,2,3,4,5] and e.branch==2 else p
				_focus(prism if not prism.is_zero_approx() else p,b,e,i,size)
			"bloom":
				var seed:Vector3=actors.muzzle(e.tower,i) if e.skin in [0,3] and e.points.size()>1 else p
				_leaf(seed if not seed.is_zero_approx() else p,b,e,i,size)

func retire(events:Array)->void:
	# Capture the last articulated pose before syncing the live list.
	for e in events:
		if e.type=="death":e.disassembled=actors.break_apart(e)

func consume(events: Array) -> void:
	for e in events:
		match e.type:
			"shot": _shot(e)
			"hit":
				actors.hit(e.id)
				if e.has("dot") or e.has("shield_break"):foes.status(e)
				if e.get("breaker",false):commands.overload(e)
			"impact": _impact(e)
			"death": foes.death(e)
			"cast":
				var p:=_ground(e.pos)
				_launch(p+Vector3(-3.6,11.4,-3.25),p,e.duration,true,4,e.skin)
				audio.play("cast")
			"build","upgrade","sell":
				var p:=_ground(e.pos)
				var c:Color=GOLD if e.type!="sell" else MINT
				_halo(p,1.49,c,.5,0,1.5)
				_lamp(p+Vector3.UP*1.1,c,2.75,1.5,.43)
				for j in _rate(10):
					var r:=_angle(j*2.3999)
					_box(p+r*.77,Vector3.UP*_rng.randf_range(1.2,4.1),Vector3(.05,.186,.05),c,.71,9,2.87,j*.01)
				if e.type=="upgrade":
					var height:float=actors.assemble(e.id)
					if height>0.:
						var tone:Color=COLORS[e.kind]
						var lift:=Vector3.UP*height
						_halo(p,1.52,tone,.49,20,1.13,.0,lift/.39)
						if e.level==4:_crown(p,e,height)
						else:_halo(p+lift,.61,tone,.24,12,1.08,.33)
				audio.play(e.type,1.09 if e.level==4 else 1.)
			"leak":
				foes.depart(e.id)
				var p:=_ground(e.pos)
				_halo(p,2.4,RED,.44,0,1.2)
				_lamp(p+Vector3.UP,PINK,3.,1.85,.29)
				audio.play("leak")
			"spawn":
				if e.kind=="boss":foes.arrive(e)
			"pulse":
				foes.pulse(e)
				if e.kind=="boss":commands.begin(e)
			"wave","clear","victory","defeat": audio.play(e.type)

func advance(dt:float,enemies:Array) -> void:
	clock+=dt
	foes.contact()
	commands.advance(enemies)
	if clock>1800. and clock-_last_fx>2.5 and commands.alive.is_empty() and foes.strikes.is_empty():
		bits.reset()
		halos.reset()
		volumes.reset()
		cinders.reset()
		lances.reset()
		ribbons.reset()
		ammo.clear()
		clock=0.
		_last_fx=0.
		_next_puff=0.
	bits.step(clock)
	halos.step(clock)
	volumes.step(clock)
	cinders.step(clock)
	lances.step(clock)
	ribbons.step(clock)
	ammo.step(clock)
	for i in _lights.size():
		if _light_age[i]<=0.: continue
		_light_age[i]=maxf(0.,_light_age[i]-dt)
		_lights[i].light_energy=_energy[i]*pow(_light_age[i]/_duration[i],1.6)
		_lights[i].visible=_light_age[i]>0.
	if clock<_next_puff or enemies.is_empty(): return
	_next_puff=clock+(.082 if quality>=2 else .147)
	for e in enemies:
		if e.kind=="boss":foes.idle(e)

func _bolt(p:Vector3,b:Vector3,e:Dictionary,i:int,size:float)->void:
	var family:int=e.skin
	if family==3:
		_deliver(p,b,false)
		return
	var delay:=0.
	var relay:int=e.get("relay",0)
	# Each shot starts at its assigned port. A ricochet jumps from the
	# primary victim, and a piercing shot continues from there in depth order.
	if relay>0 and i>=relay:
		var prev:=0 if i==relay else i-1
		p=_ground(e.points[prev],actors.enemy_height(e.kinds[prev]))
		size*=.79
		delay=.079+.041*(i-relay)
	var range_to:=p.distance_to(b)
	var dir:=p.direction_to(b)
	var life:=clampf(.074+range_to*.016,.09,.174) if delay==0. else .079
	if family in [6,7]:
		style.bolt(p,b,e,i,size,life*(.811 if family==7 else 1.),delay)
		return
	var tint:Color=[GOLD,Color(.45,1.,.69),Color(.056,.48,1.),PINK,Color(.52,.96,.86),Color(1.,.29,.04)][family]
	if family==0:life*=.76
	var proc:bool=e.get("proc",false)
	var scale:float=size*[1.,.92,1.,1.,.96,1.19][family]
	ammo.shoot(family,p,b,clock+delay,life,scale)
	_ribbon(p,b,(.23 if family==0 else .38)*size,tint,life,3,1.13,delay)
	if quality==0 or family==0:
		_line(p,b,.018*size,tint,life*.74,1.67,delay)
	if i==0:
		_halo(p,.73*size,tint,.128,2,1.47)
		if family==0:
			_line(p,p+dir*.48*size,.116*size,HOT,.073,3.5)
			var port:=dir.cross(Vector3.UP)
			_box(p-dir*.52+port*.34,port*2.+Vector3.UP*1.57,Vector3(.056,.052,.111),GOLD,.68,0)
		elif family==1:
			_halo(p,.49*size,HOT,.173,12,1.49)
		elif family==4:
			for j in 3:
				var wind:=_angle(j*2.4)*1.4+Vector3.UP*.49
				_box(p,wind,Vector3(.089,.021,.243),WHITE if j else PINK,.51,12,1.31)
		elif family==5:
			_sparks(p,GOLD,4,1.98,.67)
	if family==2 and delay==0.:
		for j in 3:
			var off:=(j+1.)*.224
			_box(p.lerp(b,off),Vector3.UP*1.63,Vector3(.063,.133,.132),ICE,.279,9,1.57,life*off)
	if family==4 and proc:
		_halo(b,.99,GOLD,.28,12,1.64,life*.67+delay)
		_halo(Vector3(b.x,.071,b.z),1.2,tint,.27,0,1.33,life*.69+delay)
	_sparks(b,tint,4,3.8,size*.71,life*.59+delay)

func _deliver(p:Vector3,to:Vector3,support:bool) -> void:
	var col:=MINT if support else Color(1.,.17,.052)
	ammo.shoot(Ammunition.TEA if support else Ammunition.SALMON,p,to,clock,.203,1.09,.44)
	_halo(to,.78,col,.31,3,1.42,.107)
	if support:
		foes._curl(to,col,6,.52,.66,.45,.164)
		_halo(Vector3(to.x,.063,to.z),1.18,col,.49,0,1.27,.156)
	else:
		for j in 3:
			var v:=_angle(j*2.4)
			_box(to,v*.82+Vector3.UP*.8,Vector3(.055,.074,.096),WHITE if j else col,.44,0,1.,.125)

func _crown(p:Vector3,e:Dictionary,height:float)->void:
	# Two different final silhouettes. Branch one blooms outward, the
	# second folds two orbiting arcs into a vertical crest.
	var tone:Color=COLORS[e.kind]
	var spread:bool=e.branch==1
	var count:=maxi(5,_rate(14))
	var lift:=p+Vector3.UP*height*.74
	_halo(p,1.53,tone,.66,15 if spread else 13,1.27)
	for i in count:
		var f:=float(i)/count
		var v:=_angle(TAU*f)
		var delay:=.04+.18*f
		if spread:
			_box(p+v*.55,Vector3.UP*3.65+v*1.07,Vector3(.095,.245,.095),tone,.55,9,1.83,delay)
			_box(lift+v*.58,v*2.+Vector3.UP*1.32,Vector3(.105,.05,.27),GOLD,.51,12,1.47,delay+.18)
		else:
			var radial:=_angle(f*TAU*1.25)
			var at:=p+radial*(1.05-.6*f)+Vector3.UP*height*(.14+f*.86)
			_box(at,Vector3.UP*1.6-radial,Vector3.ONE*.114,tone,.42,9,1.83,f*.34)
			_box(at-radial*(2.1-1.2*f),Vector3.UP*1.6+radial,Vector3.ONE*.104,GOLD,.42,9,1.65,f*.34)
	_halo(p+Vector3.UP*height,.71,tone,.43,12 if spread else 17,1.47,.32,Vector3.UP*.87)
