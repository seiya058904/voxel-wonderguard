extends RefCounted
## Actions driven by the simulation's exact spawn, reinforcement and death events.
## Sample the animated rig on the contact frame, even when the lane bends.
const Ammo:=preload("res://fx/ammunition.gd")
const KINDS := ["mite","dash","shell","wisp","bloom","ward","boss"]
const SHELLS := [
	["494559","ffd049","4f4b5e","4dc7f1","a03779","ae2731","c93032"],
	["f3c372","c52428","71949d","66dced","d83424","7151ae","bb1b2f"],
	["eb3773","00b6df","8c46b6","b06dfe","452578","1172bd","392584"],
	["55347b","eaa632","d7893a","653aa3","ef1144","f0dfb8","eda129"],
	["a2562f","21bac6","995532","08cbdd","f4ede1","5f9627","e7352a"],
	["62b740","ee423b","823820","30ccd5","5731a5","6530ab","184395"],
	["d81726","21233c","ffe5cc","96cc24","f52892","831934","772f97"],
	["152a46","fb6423","b32d28","315876","ec9b37","4353a6","18284b"]
]
const TRIM := [
	["fe4520","bc3927","ac2c2a","35315a","ff699d","f7b446","322e43"],
	["d34222","ffb149","e7a23f","fff3f4","e5a033","c2bdad","f3a344"],
	["fff6db","faf1cb","eb4a30","4cf0fc","e93093","f6cd72","88efff"],
	["201b3b","953524","fff2bd","fac263","ffced0","9e4231","fff1cf"],
	["99bf1f","fff3ef","ebba5c","fa4483","f7de64","f5ecbc","8bc539"],
	["c52a39","efb739","ffb735","e1fbff","30e4ff","f6b128","ffd35c"],
	["ffbf31","ff171f","234396","ff7421","24cede","ffca4f","ff1646"],
	["fa291b","f7e8a3","f9ad37","addde7","ffedc8","ea53b9","f77b16"]
]
const ESSENCE:=[Color(1.,.18,.022),Color(.027,.36,1.),Color(.045,.85,.91),Color(1.,.54,.065),Color(.44,.94,.072),Color(.083,.43,1.),Color(1.,.043,.237),Color(.02,.80,1.)]
const GLYPH:=[5,4,5,5,8,10,13,14]
const STATIONS:=[3,1,3,2,3,3,3,3]
const LANDING:=[.115,.115,.115,.221,.165,.142,.174,.113]
const WARNING:=[1.,.87,1.1,1.27,.79,1.11,1.,1.]
var sprinting:Dictionary={}
var gathering:Dictionary={}
var fx
var strikes := {}
var plates:Array[Color]=[]
var trim:Array[Color]=[]

func _init(stage) -> void:
	fx=stage
	for s in SHELLS.size():
		for i in 7:
			plates.append(Color(SHELLS[s][i]).srgb_to_linear())
			trim.append(Color(TRIM[s][i]).srgb_to_linear())

func _scatter(p:Vector3,dir:Vector2,key:int,frozen:bool,delay:float) -> void:
	var n:=key%7
	var shape:float=[.76,.75,1.08,.86,.92,.96,1.93][n]
	var chunks:int=fx._rate([4,4,7,4,6,6,26][n])
	var sail:=Vector3(dir.x,0.,dir.y)*(.62 if n!=1 else 1.7)
	for i in chunks:
		var angle:Vector3=fx._angle(i*2.399963+fx._rng.randf()*.26)
		var velocity:Vector3=angle*fx._rng.randf_range(.82,2.75)*shape+sail
		velocity.y=fx._rng.randf_range(1.12,4.92)*sqrt(shape)
		var s:float=fx._rng.randf_range(.089,.194)*shape
		var box:=Vector3(s,s*fx._rng.randf_range(.59,1.14),s*fx._rng.randf_range(.79,1.56))
		if i%3==1:
			box.y*=.46
			box.z*=1.44
		var pigment:Color=trim[key] if i%3==1 else plates[key]
		if frozen:pigment=pigment.lerp(fx.ICE,.36+.44*(i%2))
		var paper:=key in [7,32,33,46,47] or (n==1 and i<2)
		if paper:
			box=Vector3(.132,.022,.31)*shape
			velocity*=.6
		fx._box(p+angle*.15*shape,velocity,box,pigment,fx._rng.randf_range(.67,1.05),12 if paper else 0,1.1,delay)
	if n==3 or n==4:
		fx._halo(Vector3(p.x,.068,p.z),.96,trim[key],.33,0,1.16,delay)
	if n==2 or n==5:
		fx._sparks(p,trim[key],4,3.17,.85,delay)

func _curl(at:Vector3,hue:Color,count:int,rad:float,lift:float,life:float,delay:float=0.,reverse:bool=false) -> void:
	var n:int=fx._rate(count)
	for j in n:
		var d:Vector3=fx._angle(TAU*j/n)*rad*fx._rng.randf_range(.74,1.07)
		d.y=lift*fx._rng.randf_range(.27,1.3)
		var dim:float=fx._rng.randf_range(.031,.078)
		fx._box(at,d,Vector3(dim,dim*1.15,dim*fx._rng.randf_range(2.2,5.8)),hue if j%4 else fx.WHITE,life,11 if reverse else 10,2.05,delay+j*.002)

func status(e:Dictionary)->void:
	# One strike per real tick, including the final one that expires a status.
	var p:Vector3=fx._ground(e.pos,fx.actors.enemy_height(e.victim))
	var size:=1.87 if e.victim=="boss" else 1.
	if e.has("dot"):
		var side:Vector3=fx._angle(e.id*2.4+fx.clock*7.1)
		if e.source=="mortar":
			fx._box(p+side*.31*size,side*.29+Vector3.UP*1.93,Vector3(.133,.331,.133)*size,fx.AMBER,.28,3)
		else:
			# Blisters detach from the poisoned surface. Preserve the
			# conductive bubble and copper tell on their respective ticks.
			var hue:Color=fx.ICE if e.source_skin==6 else fx.GOLD if e.source_skin==9 else fx.MINT
			fx._box(p+side*.33*size,side*.57+Vector3.UP*1.27,Vector3.ONE*.107*size,hue,.41,9,1.51)
	if e.has("shield_break"):
		fx._halo(p,1.04*size,fx.ICE,.307,23,1.13)
		if fx.quality>=2:
			fx._halo(p,.47*size,fx.WHITE,.141,17,.88)
		var n:int=maxi(3,fx._rate(6))
		for j in n:
			var ray:Vector3=fx._angle(TAU*j/n+e.id*2.4)
			var velocity:=ray*2.28+Vector3.UP*(.91+float(j%3)*.67)
			fx._box(p+ray*.32*size,velocity,Vector3(.094,.194,.061)*size,fx.ICE if j%2 else fx.BLUE,.314,0)
		fx.voice("crack",2,p,1.38,-2.4)

func depart(id:int)->void:
	strikes.erase(id)
	sprinting.erase(id)
	gathering.erase(id)

func death(e:Dictionary) -> void:
	var p:Vector3=fx._ground(e.pos,fx.actors.enemy_height(e.kind))
	var source:Color=fx.COLORS.get(e.source,fx.AMBER)
	var key:int=7*e.skin+maxi(0,KINDS.find(e.kind))
	if e.has("seed_to"):
		fx._box(p,fx._ground(e.seed_to,.6)-p,Vector3(.17,.17,.32),fx.MINT,.22,7,2.55)
	depart(e.id)
	if e.kind=="boss":
		if fx.motion:fx.freeze=.074
		fx.audio.play("slam",.86)
		var spot:=Vector3(p.x,.09,p.z)
		var hue:Color=ESSENCE[e.skin]
		if e.skin==0 or not e.get("disassembled",false):
			fx._shock(spot,3.17,true)
		else:
			fx._halo(spot,3.69,hue,.64,0,1.42)
			fx._lamp(p,hue,5.7,2.61,.43)
			fx._sparks(p,hue,24,6.35,.84,.066)
			if fx.motion:fx.camera.kick(.114)
		if not e.get("disassembled",false):
			_scatter(p,e.get("dir",Vector2.ZERO),key,e.source=="frost",.025)
		if e.skin==0:
			for j in 4:
				fx._shock(p+fx._angle(j*2.36)*1.21,fx._rng.randf_range(1.15,1.73),false,false,.14+j*.097)
		else:
			_curl(spot,hue,32,3.26,2.,.79,.065)
			fx._halo(spot,3.55,hue,.95,GLYPH[e.skin],1.6,.11)
			if e.skin==6:
				_arcade_over(p)
			elif e.skin==7:
				for j in 4:
					var vent:Vector3=p+fx._angle(j*2.41)*1.18
					fx._halo(vent,.87,fx.ICE,1.07,16,1.19,j*.131,Vector3.UP*2.17)
					fx._billow(vent,Vector3.UP*2.17,Vector3(.58,.86,.72),fx.BLUE,.61,2,.92,j*.131)
				fx._halo(spot,3.96,fx.MINT,.66,0,1.37,.081)
			elif e.skin==5:
				fx._halo(p,3.22,fx.GOLD,.82,7,1.64,.02)
				fx._halo(p,2.44,fx.ICE,.61,6,1.52,.029)
				_curl(p,fx.GOLD,21,3.36,1.97,.66,.0,true)
			for j in 10:
				var dir:Vector3=fx._angle(j*2.399963)
				var delay:float=.05+.26*fx._rng.randf()
				var speed:Vector3=dir*2.36+Vector3.UP*fx._rng.randf_range(1.36,3.37)
				if e.skin==2:
					fx.lances.spawn(spot+dir*1.12,speed*.77,Vector3(.274,0.,0.),fx.BLUE,fx.clock+delay,.66,0,1.)
				elif e.skin==4:
					if j%2==0:
						fx.gardens.branch(spot+dir*1.44,dir,1.21,delay,.93,true)
					for i in fx._rate(4):
						var flutter:Vector3=speed+fx._angle(i*2.4)*.97
						fx._box(p+dir*.71,flutter,Vector3(.176,.056,.28),fx.WHITE if i%2 else fx.PINK,1.32,12,1.38,delay)
					fx._billow(spot+dir*.49,speed*.53,Vector3(.93,.46,.86),Color(.582,.39,.16),.58,1,.08,delay)
				elif e.skin==5:
					var star:=p+dir*1.71
					fx._halo(star,1.09,fx.GOLD,.53,12,1.87,delay,speed*.81)
					fx._box(star,speed*1.46,Vector3(.123,.124,.217),fx.ICE,.93,1,2.,delay)
					fx._shatter(star,3,fx.GOLD,.69,delay)
				elif e.skin==6:
					var height:Vector3=Vector3.UP*fx._rng.randf_range(.27,2.81)
					fx._box(spot+height+dir*.57,speed*1.27,Vector3(.132,.123,.133),fx.BLUE if j%2 else hue,1.03,9,1.88,delay)
					fx._shatter(spot+height+dir*.67,2,fx.GOLD,.82,delay)
				elif e.skin==7:
					fx._halo(p+dir*.81,.4,fx.MINT,.96,16,1.15,delay,speed*.83)
					fx._sparks(p+dir*.88,fx.ICE,4,3.51,1.,delay)
				elif e.skin==1:
					fx._billow(p+dir*.65,speed,Vector3(.63,1.27,.67),hue,.5,2,1.21,delay)
				else:
					fx._billow(p+dir*.53,speed*.6,Vector3(.71,.59,.78),fx.WHITE,.61,1,.09,delay)
					fx._shatter(p+dir*.83,3,fx.PINK if j%2==0 else fx.GOLD,1.37,delay)
				fx._halo(p+dir*1.19,.98,hue,.36,2,1.6,delay)
		return
	fx.voice("crack",e.skin,p,.84 if e.kind=="shell" else 1.)
	fx._halo(p,.83,source,.207,2,1.26)
	if e.get("disassembled",false):
		fx._shatter(p,2 if e.kind=="shell" else 1,trim[key],.68,.042)
	else:
		_scatter(p,e.get("dir",Vector2.ZERO),key,e.source=="frost",0.)
	fx._sparks(p,source,4,3.9)
	if e.skin==6:
		if e.kind=="mite":
			fx._halo(p,.39,fx.GOLD,.43,18,1.23,.041,Vector3.UP*1.47)
		elif e.kind=="wisp":
			fx._halo(p,.62,fx.MINT,.42,16,1.29,.0,Vector3.UP*.94)
		elif e.kind=="shell":
			fx._billow(p,Vector3.UP*1.21,Vector3(.51,.49,.56),fx.ICE,.42,1,.08,.02)
			fx._shatter(p,4,fx.WHITE,.53,.024)
		elif e.kind=="bloom":
			for k in fx._rate(10):
				var paper:Color=[fx.MINT,fx.PINK,fx.GOLD,fx.BLUE][k%4]
				fx._box(p,fx._angle(k*2.4)*2.21+Vector3.UP*2.77,Vector3(.151,.042,.238),paper,.91,12,1.32,.025)
		elif e.kind=="ward":
			fx._halo(p,.78,fx.PINK,.54,17,1.46,.045,Vector3.UP*1.28)
	elif e.skin==7 and e.kind in ["ward","shell","wisp"]:
		fx._halo(p,.411,fx.ICE,.58,16,1.21,.011,Vector3.UP*1.12)
	match e.source:
		"mortar","sun","skill","burn":
			fx._billow(p,Vector3.UP*.91,Vector3.ONE*.44,fx.INK,.46,1,1.15,.035)
			if e.source!="mortar":
				fx._box(p,Vector3.UP*.97,Vector3(.22,.44,.29),fx.AMBER,.24,3)
		"frost":
			for j in fx._rate(4):
				var move:Vector3=fx._angle(2.4*j)*2.+Vector3.UP*fx._rng.randf_range(2.,4.28)
				fx._box(p,move,Vector3(.083,.095,.238),fx.ICE,.47,1,2.)
		"arc":
			if fx.quality>0:
				var at:=p+Vector3.UP*.2
				for k in 3:
					var d:Vector3=fx._angle(k*2.394)*.35
					fx._line(at,at+d,.036,fx.ICE,.153,2.1,.049)
					fx._line(at+d,p+d*.69+Vector3.UP*.58,.024,fx.BLUE,.13,2.6,.068)
		"bloom","poison":
			for k in fx._rate(4):
				var sail:Vector3=fx._angle(k*2.4)*1.16+Vector3.UP*1.44
				fx._box(p,sail,Vector3(.075,.027,.16),fx.MINT if k%2 else fx.PINK,.74,12,1.57)

func arrive(e:Dictionary) -> void:
	fx.audio.play("insert" if e.skin==6 else "foghorn" if e.skin==7 else "warning",WARNING[e.skin])
	var c:Color=ESSENCE[e.skin]
	var pos:Vector3=fx._ground(e.pos)
	fx._halo(pos,2.87,c,.76,0,1.32)
	_curl(pos,c,21,2.56,2.08,.71,.03,true)
	fx._halo(pos,2.22,c,.92,GLYPH[e.skin],1.14)
	fx._lamp(pos+Vector3.UP*1.08,c,5.,1.66,.76)

func pulse(e:Dictionary) -> void:
	var p:Vector3=fx._ground(e.pos,.088)
	var c:Color=ESSENCE[e.skin] if e.kind=="boss" else fx.LILAC.lerp(ESSENCE[e.skin],.39)
	fx._halo(p,e.radius*1.1,c,.62,0,.91)
	if e.kind=="boss":
		strikes[e.id]=[fx.clock+LANDING[e.skin],e.skin]
		if fx.quality>0:
			fx._halo(p,e.radius,c,LANDING[e.skin],24,.93)
		if e.skin==7:_sortie(e)
		fx._halo(p,e.radius*1.18,c,.83,GLYPH[e.skin],1.37)
		_curl(p,c,15,e.radius,.65,.64)
	else:
		# Shield pulses follow a radial front with a short cascade of blue facets.
		fx._halo(p+Vector3.UP*.63,.72,c,.38,16,1.17,.0,Vector3.UP*1.18)
		fx._sparks(p+Vector3.UP*.86,c,5,3.25)
		for j in fx._rate(9):
			var radial:Vector3=fx._angle(j*2.4)*fx._rng.randf_range(1.2,2.8)
			fx._box(p+radial,Vector3.UP*.99,Vector3(.105,.247,.08),fx.ICE,.39,9,1.55,radial.length()*.085)

func _sortie(e:Dictionary)->void:
	# Launch both scouts from the animated lifts and burst bubbles along their
	# path. They reveal the lane and never deal damage to the player.
	var ramp:Vector3=fx.actors.boss_stack(e.id,1)
	var wake:Vector3=fx.actors.boss_stack(e.id,2)
	if ramp.is_zero_approx() or wake.is_zero_approx():return
	var fore:=ramp-wake
	fore.y=.0
	if fore.length_squared()<.01:return
	fore=fore.normalized()
	var side:=Vector3.UP.cross(fore)
	for k in 2:
		var start:Vector3=fx.actors.boss_stack(e.id,3+k)
		start+=fore*maxf(.0,(ramp-start).dot(fore)-.154)
		var direction:=float(2*k-1)
		var stop:=start+fore*(2.984+.74*k)+side*direction*1.34
		stop.y=.43
		var delay:=.044*(1-k)
		var duration:=.681+.06*k
		var loft:=.621+.23*k
		fx.ammo.shoot(Ammo.TUG,start,stop,fx.clock+delay,duration,1.,loft)
		fx._halo(start,.42,fx.GOLD,.27,4,1.47,delay)
		var n:int=fx._rate(17)
		for j in n:
			var t:=float(j)/n
			var center:=start.lerp(stop,t)+Vector3.UP*(4.*loft*t*(1.-t))
			var swim:Vector3=side*fx._rng.randf_range(-.119,.119)+Vector3.UP*fx._rng.randf_range(.24,.69)
			fx._halo(center+swim*.13,.093+fx._rng.randf()*.164,fx.ICE,.433,16,1.27,delay+t*duration,swim)
			if not (j%2):
				fx._box(center,-fore*.48,Vector3(.061,.042,.073),fx.MINT,.29,9,1.68,delay+t*duration)
		fx._halo(stop,.93,fx.ICE,.378,14,1.61,delay+duration*.936)
		fx._sparks(stop,fx.ICE,6,2.12,.61,delay+duration*.965)

func contact() -> void:
	if strikes.is_empty():return
	for id in strikes.keys():
		var data:Array=strikes[id]
		if fx.clock<data[0]:continue
		strikes.erase(id)
		var skin:int=data[1]
		var hue:Color=ESSENCE[skin]
		for j in STATIONS[skin]:
			var p:Vector3=fx.actors.boss_stack(id,j)
			if p.is_zero_approx():continue
			fx._halo(p,1.24,hue,.29,2,1.32)
			if j==0:fx._lamp(p,hue,3.12,1.52,.31)
			match skin:
				0:
					fx._billow(p,Vector3.UP*.72,Vector3(.36,.79,.42),fx.WHITE,.32,0,.86,.0)
					fx._sparks(p,fx.GOLD,9,5.48,.81)
					if j==0:fx.audio.play("mortar",.76,-2.)
				1:
					_curl(p,hue,21,1.32,1.63,.5)
					fx._billow(p,Vector3.UP*1.65,Vector3(.86,1.57,.91),hue,.39,2,1.62,0.)
					fx._sparks(p,fx.ICE,13,4.8,.92)
					fx.audio.play("blade",.65,2.)
				2:
					fx._sparks(p,fx.ICE,8,4.93,.82)
					fx._halo(p,.67,fx.ICE,.48,3,1.82)
					_curl(p,hue,6,.76,1.2,.59)
					if j==0:fx.audio.play("frost",.61,2.)
				3:
					# The pincers meet the tabletop at 29–44% through a 690 ms slam.
					var floor_pos:=Vector3(p.x,.086,p.z)
					fx._halo(floor_pos,1.26,fx.GOLD,.32,0,1.27)
					fx._shatter(p,7,fx.GOLD,1.07)
					fx._shatter(p,4,fx.PINK,.57)
					fx._sparks(p,fx.HOT,13,5.64,.86)
					for k in 5:
						var trajectory:Vector3=fx._angle(2.4*k)*1.4+Vector3.UP*.6
						fx._billow(floor_pos,trajectory,Vector3(.33,.24,.35),fx.WHITE,.46,1,.0,.011*k)
					if j==0:
						if fx.motion:fx.camera.kick(.039)
						fx.audio.play("impact",1.19,-1.)

				4:
					if j==0:
						var soil:=Vector3(p.x,.092,p.z)
						_curl(p,fx.GOLD,17,1.11,1.33,.61)
						fx._halo(p,1.14,fx.HOT,.42,12,1.57)
						fx._halo(soil,1.52,hue,.57,8,1.29)
						fx.audio.play("bloom",.63,2.)
						for k in 4:
							var axis:Vector3=fx._angle(PI*.5*k)
							fx.gardens.branch(soil+axis*.76,axis,.75,.095+k*.023,.73,true)
					elif j==1:
						fx._halo(p,.68,fx.PINK,.52,12,1.49)
					else:
						fx._sparks(p,hue,7,3.77)
						fx._shatter(p,4,Color(.41,.17,.044),.83)
				5:
					if j==0:
						fx._halo(p,1.43,fx.HOT,.48,12,1.52)
						fx._halo(p,1.52,hue,.54,7,1.57)
						_curl(p,fx.ICE,14,1.53,1.36,.49,.0,true)
						fx.audio.play("arc",.66,3.)
					elif j==1:
						fx._sparks(p,fx.GOLD,7,4.38)
					else:
						var dial:=Vector3(p.x,.084,p.z)
						fx._halo(dial,2.37,fx.GOLD,.82,10,1.64)
						for k in 12:
							var radial:Vector3=fx._angle(k*PI/6.)
							var at:Vector3=dial+radial*1.83
							fx._box(at,Vector3.UP*(1.1 if k%3 else 2.14),Vector3(.08,.21,.09),fx.GOLD,.57,9,2.1,.021*k)
							if k%3==0:fx._halo(at+Vector3.UP*.51,.73,fx.ICE,.57,12,1.36,.021*k)

				6:
					match j:
						0:
							fx._halo(p,.82,fx.GOLD,.44,19,1.44,.0,Vector3.UP*1.23)
							_curl(p,hue,8,1.08,.89,.55)
						1:
							# Horizontal rows fly out of the screen along its local front.
							fx._sparks(p,fx.ICE,11,4.74,.74)
							fx._halo(p,.77,hue,.29,17,1.49)
						2:
							var spot:=Vector3(p.x,.114,p.z)
							fx._halo(spot,2.44,hue,.52,13,1.31)
							fx._halo(spot,2.76,fx.ICE,.46,0,1.15,.042)
							fx._lamp(spot+Vector3.UP*.71,hue,3.54,1.86,.22)
							for i in 8:
								var outward:Vector3=fx._angle(i*PI*.25)
								fx._billow(spot+outward*.29,outward*2.71+Vector3.UP*.27,Vector3(.61,.28,.47),fx.WHITE,.511,1,.21,.011*i)
								fx._box(spot+outward*.28,outward*4.184+Vector3.UP*3.282,Vector3(.17,.169,.17),fx.GOLD if i%2 else hue,.781,0,1.24)
							fx._shatter(spot,9,fx.DARK,1.43)
							fx.audio.play("smash")
							if fx.motion:fx.camera.kick(.055)
				7:
					if j==0:
						fx._halo(p,.83,fx.HOT,.51,12,1.78)
						fx._halo(p,1.36,hue,.44,6,1.6)
						_curl(p,hue,16,1.42,.97,.5,.0,true)
						fx.audio.play("sonar")
					elif j==1:
						fx._halo(Vector3(p.x,.114,p.z),2.21,hue,.54,14,1.71)
						for i in fx._rate(13):
							var spray:Vector3=fx._angle(2.415*i)*fx._rng.randf_range(.48,2.32)+Vector3.UP*fx._rng.randf_range(1.,2.75)
							fx._halo(p,.27+fx._rng.randf()*.23,fx.ICE,.85,16,1.21,i*.017,spray)
					else:
						fx._sparks(p,fx.MINT,11,4.9,.73)
						fx._billow(p,Vector3.UP*1.09,Vector3(.58,.98,.813),fx.ICE,.59,2,.86,.043)

func _arcade_over(p:Vector3)->void:
	var eye:=fx.get_viewport().get_camera_3d() as Camera3D
	var screen:=eye.global_basis if eye else Basis.IDENTITY
	for j in 3:
		var vel:=screen.y*(2.38-.274*absf(j-1))+screen.x*(j-1)*.518
		fx._halo(p+screen.x*(j-1)*.819,.542,fx.PINK if j!=1 else fx.GOLD,.829,19,1.29,.127*j,vel)
	# A final glitch travels up the falling cabinet.
	if fx.quality<1:return
	for i in 12:
		var at:Vector3=p+Vector3.UP*(.192*i-.917)
		var dir:=screen.x*(.69+sin(i*.728)*.46)
		fx._line(at-dir,at+dir,.106,fx.BLUE if i%2 else fx.PINK,.221,1.436,.043+.019*i)
		fx._box(at+dir,dir*2.274+Vector3.UP*.693,Vector3(.222,.056,.089),fx.WHITE,.432,9,2.17,.059+.022*i)

func idle(e:Dictionary) -> void:
	# Gather into the actual moving emitter once per command. The release
	# stays tied to the pulse event if crowd control delays the cast.
	if e.get("pulse",1.)<.56 and e.get("calls",5)<5 and gathering.get(e.id,-1)!=e.calls:
		gathering[e.id]=e.calls
		var origin:Vector3=fx.actors.boss_stack(e.id,0)
		if not origin.is_zero_approx():
			_curl(origin,ESSENCE[e.skin],8,.78,.47,clampf(e.pulse,.16,.52),.0,true)
	if e.get("rage",false) and not sprinting.has(e.id):
		sprinting[e.id]=true
		var pos:Vector3=fx._ground(e.pos,.105)
		fx._halo(pos,2.14,fx.AMBER,.477,15,1.219)
		fx._sparks(pos+Vector3.UP*.65,fx.GOLD,13,4.96,.774)
	var drift:=Vector3(-e.dir.x,0.,-e.dir.y)
	for j in [3,1,3,3,3,3,3,3][e.skin]:
		var p:Vector3=fx.actors.boss_stack(e.id,j)
		if p.is_zero_approx():continue
		match e.skin:
			0:
				var smoke:Color=fx.INK.lerp(fx.DARK,fx._rng.randf())
				var jet:=drift*.96+Vector3(.34,1.59,0.)
				fx._billow(p,jet,Vector3.ONE*fx._rng.randf_range(.285,.506),smoke,fx._rng.randf_range(.81,1.27),1,.18,0.)
				if j==1 and fx._rng.randf()<.39:fx._sparks(p,fx.GOLD,2,2.7,.64)
			1:
				var motion:Vector3=drift*.65+Vector3.UP*fx._rng.randf_range(1.45,2.63)
				p+=fx._angle(4.*fx.clock)*.082
				fx._billow(p,motion,Vector3(.168,.41,.201),ESSENCE[1],.421,2,1.42,0.)
				fx._box(p,motion*1.34,Vector3(.054,.116,.059),fx.ICE,.49,9,1.84)
				fx._halo(p,.674,fx.BLUE,.27,3,.91)
			2:
				if j==0 or fx._rng.randf()<.39:
					fx._box(p,drift*.56+Vector3.UP*fx._rng.randf_range(.84,1.7),Vector3(.067,.137,.061),fx.ICE,.51,9,2.)
				var crest:=Vector3(e.dir.y,0.,-e.dir.x)*(1.29 if j==1 else -1.29)
				if j!=0:
					var pos:Vector3=fx._ground(e.pos,.16)+crest+drift*.43
					fx._box(pos,crest*.68+drift*1.27+Vector3.UP*1.72,Vector3(.104,.113,.142),fx.ICE,.46,0,1.)
			3:
				if j==2:
					var rise:Vector3=drift*.18+Vector3.UP*1.14
					var orb:Vector3=fx._angle(fx.clock*5.6)*.31
					fx._box(p+orb,rise,Vector3.ONE*.083,fx.GOLD,.447,9,2.53)
					fx._halo(p,.47,fx.AMBER,.27,3,.81)
				elif fx._rng.randf()<.14:
					fx._box(p,Vector3.DOWN*.37,Vector3(.081,.16,.093),fx.AMBER,.54,0,1.)
			4:
				if j==0:
					var slip:Vector3=fx._angle(fx.clock*4.72)*.29
					fx._halo(p,.43,fx.HOT,.36,3,.91)
					fx._box(p+slip,drift*.56+Vector3.UP*1.17,Vector3.ONE*.076,fx.GOLD,.65,9,1.91)
				elif fx._rng.randf()<.24:
					var tumble:Vector3=drift*.67+fx._angle(fx.clock)*.34+Vector3.UP*.52
					fx._box(p,tumble,Vector3(.105,.04,.175),fx.WHITE if j==1 else ESSENCE[4],.91,12,1.14)
			5:
				if j==0:
					fx._halo(p,.55,fx.GOLD,.28,3,.92)
					var orbit:Vector3=fx._angle(fx.clock*6.39)*.36+Vector3.UP*.145*sin(fx.clock*7.71)
					fx._box(p+orbit,drift*.36+Vector3.UP*.71,Vector3.ONE*.071,fx.HOT,.41,9,2.23)
				elif j==1 and fx._rng.randf()<.21:
					fx._halo(p,.43,fx.ICE,.45,12,1.27,.0,drift*.82)
				elif j==2:
					var tail:Vector3=fx._angle(fx.clock*5.33)*.57
					fx._box(p+tail,drift*1.61,Vector3(.068,.074,.16),ESSENCE[5],.71,9,1.99)
			6:
				if j==0:
					fx._halo(p,.469,fx.PINK,.271,3,.84)
					var trail:Vector3=drift*.184+Vector3.UP*.75
					fx._box(p,trail,Vector3.ONE*.064,fx.GOLD,.375,9,1.96)
				elif j==1 and fx._rng.randf()<.18:
					fx._halo(p,.52,fx.ICE,.311,2,.87)
				elif j==2 and p.y<.41 and fx._rng.randf()<.26:
					fx._box(p,drift*1.16+Vector3.UP*1.74,Vector3(.134,.093,.126),fx.DARK,.49,0)
			7:
				if j==0:
					fx._halo(p,.738,fx.ICE,.321,3,1.019)
				elif j==2 and fx._rng.randf()<.71:
					var vel:Vector3=drift*1.184+Vector3.UP*fx._rng.randf_range(.73,1.73)
					fx._halo(p+fx._angle(fx.clock*14.71)*.34,fx._rng.randf_range(.097,.274),fx.MINT,.97,16,.947,.013,vel)
