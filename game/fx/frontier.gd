extends RefCounted
## A material pair and a silhouette per workshop. Thin opaque cores keep the
## shot readable on Web without relying on wide transparent ribbons.
const Ammo=preload("res://fx/ammunition.gd")
const ENAMEL:=[Color("ff7806"),Color("09afa7"),Color("1dbeff"),Color("ff5b9e"),Color("ffaf18"),Color("ad40ff")]
const TRIM:=[Color("ffe55b"),Color("ff590b"),Color("ff3731"),Color("487bff"),Color("fa2655"),Color("28ffd5")]
const CREST:=[21,17,22,8,18,17]
const GLASS:=Color("baf6ff")
var fx

func _init(stage:Node3D)->void:
	fx=stage

func _tracer(a:Vector3,b:Vector3,width:float,hue:Color,duration:float,ribbon:int,wait:float=0.)->void:
	fx._line(a,b,width,hue,duration,1.42,wait)
	if fx.quality>0:fx._ribbon(a,b,width*7.6,hue,duration,ribbon,.86,wait)

func _petals(p:Vector3,hue:Color,radius:float,n:int,life:float,wait:float)->void:
	var count:int=fx._rate(n)
	for j in count:
		var dir:Vector3=fx._angle(TAU*j/count)
		fx._box(p+dir*radius*.32,dir*radius+Vector3.UP*1.94,Vector3(.086,.039,.185),hue,life,12,1.39,wait+.013*j)

func _stamp(p:Vector3,group:int,scale:float,wait:float)->void:
	if group==3:
		fx._halo(Vector3(p.x,.09,p.z),scale*1.85,ENAMEL[group],.47,8,1.14,wait)
	else:
		fx._halo(p,scale,TRIM[group],.34,CREST[group],1.31,wait,Vector3.UP*1.36)

func _rift_blade(p:Vector3,b:Vector3,size:float,hue:Color,echo:bool,wait:float)->void:
	var life:=clampf(.094+.018*p.distance_to(b),.106,.201)
	var beat:=wait+life/1.21
	fx.ammo.shoot(Ammo.ECHO_BLADE if echo else Ammo.RIFT,p,b,fx.clock+wait,life,size,0.,hue)
	_tracer(p,b,.023*size,hue,life,3,wait)
	# Follow the blade's final bank. A slash opens along the edge, then retracts.
	var dir:=p.direction_to(b)
	var right:=(Vector3.BACK if absf(dir.y)>.97 else Vector3.UP).cross(dir).normalized()
	if right.is_zero_approx():right=Vector3.RIGHT
	var cut:=(right*.796+dir.cross(right)*(-.605 if echo else .605))*.56*size
	fx._box(b-cut,cut*2.,Vector3(.058,.046,1.)*size,hue,.188,13,1.99,beat)
	fx._sparks(b,hue,4,3.4,.71,beat)

func _rift(p:Vector3,e:Dictionary,size:float)->void:
	size=minf(size,1.5)
	var edge:=Color("ff1766") if e.branch==2 else Color("10def9")
	fx._halo(p,.33*size,edge,.125,2,.82)
	for i in e.points.size():
		var target:Vector3=fx._ground(e.points[i],fx.actors.enemy_height(e.kinds[i]))
		_rift_blade(p,target,size if i==0 else size*.77,edge,false,.012*i)
	if not e.has("echo"):return
	var back:Vector3=fx.actors.muzzle(e.tower,1)
	if back.is_zero_approx():
		var facing:Vector2=e.pos.direction_to(e.to)
		back=fx._ground(e.pos-facing*.48,p.y)
	var opposite:Vector3=fx._ground(e.echo,fx.actors.enemy_height(e.echo_kind))
	var replay:=Color("ff9e1b") if e.branch==2 else Color("ae59ff")
	# Put the rim outside the moving shears, while leaving the blade itself
	# attached to the real back socket.
	var gate:=back.move_toward(opposite,minf(.53,back.distance_to(opposite)*.28))
	fx.ammo.shoot(Ammo.RIFT_GATE,gate,opposite,fx.clock,.224,size*.85,0.,replay)
	_rift_blade(back,opposite,size,replay,true,0.)

func shot(p:Vector3,e:Dictionary,size:float)->void:
	if e.skin>=14:
		_battery_shot(p,e,size)
		return
	if e.skin==10 and e.kind=="bolt":
		_rift(p,e,size)
		return
	var group:int=e.skin-8
	var paint:Color=ENAMEL[group]
	var trim:Color=TRIM[group]
	if e.branch==1:paint=paint.lerp(Color("ffb15f"),.18)
	if e.branch==2:paint=paint.lerp(Color("88c7ff"),.29)
	var ground:Vector3=fx._ground(e.to)
	var ray:=p.direction_to(ground)
	var side:=ray.cross(Vector3.UP).normalized()
	if side.is_zero_approx():side=Vector3.RIGHT
	if e.kind=="mortar":
		lob(p,ground,e.duration,group,.9+e.level*.12,e.branch)
		return
	if e.kind=="frost":
		var r:float=e.radius
		var frost:=GLASS.lerp(paint,.33)
		if group==3:
			var tip:=ground+Vector3.UP*.59
			fx.ammo.shoot(Ammo.MOON,p,tip,fx.clock,.234,size*1.28,.293)
			_tracer(p,tip,.051*size,GLASS,.18,4)
			if fx.quality>0:
				fx._ribbon(p+side*.13,tip,.35,Color("4867ed"),.259,1,1.13,.018)
			_petals(tip,paint,.83,6,.48,.16)
		else:_tracer(p,ground,.041*size,frost,.22,[2,6,1,4,5,3][group])
		fx._halo(ground,r,frost,.52,0,1.14)
		var count:int=maxi(3,fx._rate(9))
		if group==2:
			fx.foes._curl(ground,frost,7,r*.72,.47,.34)
		elif group==5:
			fx._halo(ground+Vector3.UP*.53,.91,frost,.362,16,1.16)
		for j in count:
			var shift:float=TAU*j/count
			var dir:Vector3=fx._angle(shift)
			var end:Vector3=ground+dir*r*.69
			var stagger:=j*.014
			match group:
				0: # Two hanging bells and falling dew
					fx._box(end+Vector3.UP*.73,-Vector3.UP*1.9,Vector3(.125,.23,.125),frost,.4,9,1.36,stagger)
				1: # Mineral cluster
					var shard:=Vector3.UP*(.38+.27*(j%3))+.34*dir
					fx.lances.spawn(end,shard,Vector3(.154,0.,0.),Color("3d6cff"),fx.clock+stagger,.441,0,1.)
				2: # A sweeping windmill
					if j%2==0:fx._line(ground+Vector3.UP*.16,end+Vector3.UP*.3,.037,frost,.24,1.58,stagger)
				3:
					fx._box(end,dir*.52+Vector3.UP*2.,Vector3(.17,.072,.35),paint,.62,12,1.65,stagger)
				4:
					var x:float=(float(j)/(count-1)-.5)*1.41*r
					var pin:=ground+side*x
					fx._line(pin,pin+Vector3.UP*(.35+.85*sin(PI*j/count)),.041,GLASS,.31,1.64,stagger)
					if j%4==1:fx._halo(pin+Vector3.UP*.54,.31,trim if j%8==1 else paint,.4,18,1.34,stagger,Vector3.UP*1.61)
				5:
					fx._halo(end+Vector3.UP*.41,.28,frost,.34,17,1.34,stagger,Vector3.UP*.61)
		if group==2:fx._halo(ground,r*.73,frost,.37,5,1.11,.02)
		else:_stamp(ground+Vector3.UP*.28,group,.57,.02)
		fx._lamp(ground+Vector3.UP*.65,frost,2.6,.83,.23)
		return
	var a:=p
	for i:int in e.points.size():
		var b:Vector3=fx._ground(e.points[i],fx.actors.enemy_height(e.kinds[i]))
		var wait:=.012*i
		var hue:=paint if i%2==0 else trim
		match e.kind:
			"bolt","bloom":
				var poison:bool=e.kind=="bloom"
				var life:=clampf(.079+.017*p.distance_to(b),.085,.195)+(.062 if poison else .0)
				var beat:=life*.81+wait
				if poison:hue=hue.lerp(Color("5efa89"),.41)
				fx.ammo.shoot((Ammo.SEED if poison else Ammo.DART)+group,p,b,fx.clock+wait,life,size*.94,.24 if poison else .0)
				if poison:
					# Sample the parabola of the actual vial, seed or quill.
					var at:=p.lerp(b,.56)+Vector3.UP*.237
					if group==2:
						fx._box(at,Vector3.DOWN*.83,Vector3(.11,.18,.11),Color("491fc1"),.216,9,1.3,wait+life*.46)
						if e.get("proc",false):fx._halo(b,.59,Color("ff3138"),.31,13,1.52,beat)
					elif group in [1,4]:
						fx._halo(at,.23,hue,.284,16 if group==1 else 18,1.24,wait+life*.46,Vector3.UP*.82)
					else:_petals(b,hue,.56,4,.39,beat)
				else:
					_tracer(p,b,.033*size,hue,life,[3,6,2,4,5,3][group],wait)
				if i==0:
					fx._halo(p,.41*size,hue,.13,2,.96)
					if group==0 and not poison:
						var accent:bool=e.get("proc",false)
						var steps:=3 if accent and fx.quality>0 else 1
						for j in steps:
							var u:float=.46 if steps==1 else .2+.25*j
							var start:=p.lerp(b,u)
							fx.ammo.shoot(Ammo.COMB,start,start+(b-p)*.145,fx.clock+life*u*.68,.159,size*(.79+u*.73))
					if group==1:fx._box(p,side*2.3+Vector3.UP*2.,Vector3(.073,.078,.16),trim,.64,0)
					if group in [0,2,3]:_petals(p,trim,.35,3,.24,0.)
					if group in [4,5] or e.get("proc",false):_stamp(b,group,.38,beat)
				fx._sparks(b,hue,4,3.26,.69,beat)
			"arc":
				var thick:=.059*size/(1.+.09*i)
				if group in [1,2]:fx._arc(a,b,thick,hue,wait,2 if group==1 else 1)
				else:_tracer(a,b,thick,hue,.19,[2,0,0,1,5,4][group],wait)
				if group==0:
					fx._box(b,Vector3.UP*1.7,Vector3.ONE*.116,trim,.33,9,2.,wait)
					if i==e.points.size()-1:fx._halo(b,.58,paint,.43,12,1.61,wait,Vector3.UP*1.17)
				elif group==3:
					fx._halo(a,.47,trim,.22,20,1.21,wait,a.direction_to(b)*4.28)
				elif group==5 and i%3==2:
					fx._halo(Vector3(b.x,.07,b.z),.72,paint,.41,4,1.26,wait)
				if i==0 or i==e.points.size()-1:
					if group==2:fx._halo(b,.45,GLASS,.22,12,1.27,wait)
					else:_stamp(b,group,.47,wait)
				if i==0:fx._lamp(b,paint,1.81,.77,.14)
				a=b
			"sun":
				var heat:=minf(1.,float(e.heat)/8.)
				var width:=size*(.039+.026*heat)
				if group==1:hue=Color("ff5512").lerp(Color("ffc62c"),heat)
				var origin:Vector3=fx.actors.muzzle(e.tower,i) if group==2 and e.branch==2 else p
				if group==2:
					hue=Color("fff390") if i==0 else Color("76edff")
					if i>0:fx._halo(origin,.26,hue,.19,2,1.04)
				_tracer(origin,b,width,hue,.171,[1,6,8,4,5,4][group])
				if i==0:
					fx._halo(p,.31+.26*heat,hue,.16,2,.96)
					if group==1 and e.get("proc",false):
						fx._billow(b,Vector3.UP*.73,Vector3(.38,.66,.38),Color("ffda8a"),.205,0,.73,.0)
					if group==0 and e.heat%3==0:
						fx._halo(ground,.85,paint,.32,10,1.32)
					if group==2:
						var lift:=side*.16+Vector3.UP*.11
						fx.ammo.shoot(Ammo.LETTER,p+lift,b+lift,fx.clock,.193,size*.93,.11)
						if fx.quality>0 and e.heat%2==0:
							fx.ammo.shoot(Ammo.LETTER,p-lift,b-lift,fx.clock+.062,.181,size*.67,.08)
					if e.has("field"):fx._halo(ground,e.field,hue,.37,0,1.36)
					if fx.quality>0 and group in [2,3,5]:
						for signum in [-1.,1.]:
							fx._line(p+side*signum*(.11+.14*heat),b,.018,trim,.157,1.21)
					if e.heat%3==0 and group!=0:_stamp(b,group,.42,.014)
				fx._sparks(b,trim,3,2.13,.57)

func lob(p:Vector3,b:Vector3,life:float,group:int,size:float,branch:int=0)->void:
	if group>=6:
		_ordnance(p,b,life,group+8,size,-1)
		return
	var apex:=clampf(p.distance_to(b)*.46,.86,2.64)
	# Taller instruments already launch well above ground. Compensate for
	# the elevated port so the tops of the arcs stay inside the gallery.
	if group>=4:apex=maxf(.77,apex-maxf(.0,p.y-1.54)*.58)
	var hue:Color=ENAMEL[group]
	if group==4:
		# Stack pressure fronts along the first tangent of the real arc.
		hue=Color("55aaff") if branch==2 else Color("ff6718")
		var tangent:=(b-p+Vector3.UP*(apex*4.)).normalized()
		var count:=1 if fx.quality==0 else (3 if branch==2 else 2)
		for j in count:
			fx._halo(p,(.79-.13*j)*size,hue,.229,20,1.61,j*.041,tangent*3.94)
	fx.ammo.shoot(Ammo.SHELL+group,p,b,fx.clock,life,size,apex)
	fx._halo(p,.54*size,TRIM[group],.189,2,1.34)
	fx._sparks(p,hue,7,2.64,.83)
	var count:int=fx._rate(13)
	for j in count:
		var t:float=(j+.35)/count
		var at:=p.lerp(b,t)+Vector3.UP*apex*4.*t*(1.-t)
		fx._box(at,Vector3.UP*.27,Vector3.ONE*(.13-.045*t),hue if j%2 else TRIM[group],.225,9,1.68,t*life)
		if group in [2,4,5] and j%4==2:_stamp(at,group,.32,t*life)

func detonate(p:Vector3,e:Dictionary)->void:
	if e.skin>=14:
		_barrage_impact(p,e)
		return
	var group:int=e.skin-8
	var r:float=e.radius
	var hue:Color=ENAMEL[group]
	var core:Vector3=p+Vector3.UP*.19
	fx._halo(p,r,hue,.44,0,1.36)
	fx._halo(core,.8*r,TRIM[group],.22,2,.97)
	fx._lamp(core+Vector3.UP*.6,hue,r*1.4,1.81,.21)
	_stamp(core,group,.79,.061)
	if group==0:
		fx._halo(p,r*.69,hue,.571,21,1.28,.052)
	elif group==1:
		fx._halo(p,r*.35,TRIM[group],.239,15,1.64)
	elif group==2:
		# The parcel does extra damage outside the half-radius.
		fx._halo(p,r*.5,TRIM[group],.36,0,1.48,.047)
	if group==1:fx._shatter(core,13,TRIM[group],1.35)
	elif group==4:fx._halo(p,r*.84,hue,.47,15,1.37,.062)
	elif group in [3,5]:_petals(core,hue,r,12,.57,.031)
	var count:int=fx._rate(14 if not e.echo else 7)
	for i in count:
		var dir:Vector3=fx._angle(2.39996*i)
		var v:=dir*(2.4+.7*(i%4))+Vector3.UP*(1.85+.86*(i%5))
		var tint:Color=hue if i%3 else TRIM[group]
		var dims:=Vector3(.13,.15,.32) if group in [1,4] else Vector3.ONE*.178
		fx._box(core+dir*r*.22,v,dims,tint,.54,0 if group in [0,2] else 1,1.7,.012*(i%4))
		if group in [0,2] and i%4==0:fx._halo(core+dir*r*.51,.39,tint,.34,12 if group==0 else 22,1.28,.034,Vector3.UP*1.28)

# Fleet artillery and atmospheric emitters. The second skin has only a
# railgun and a howitzer, so these never index the six-workshop palettes.
func _battery_shot(p:Vector3,e:Dictionary,size:float)->void:
	var contact:Vector3=fx._ground(e.to)
	var gain:=minf(size,1.63)
	if e.kind=="mortar":
		_ordnance(p,contact,e.duration,e.skin,.84+e.level*.12,e.tower)
		return
	if e.kind=="frost":
		_winter(p,contact,e.radius,gain)
		return
	var a:=p
	var first:=Vector3.ZERO
	for i in e.points.size():
		var b:Vector3=fx._ground(e.points[i],fx.actors.enemy_height(e.kinds[i]))
		if i==0:first=b
		match e.kind:
			"bolt":
				if e.skin==15:_rail(p,b,e,i,gain)
				else:_patrol(p,b,false,gain,.014*i)
			"arc":
				_storm(a,b,gain,i,i==e.points.size()-1)
				a=b
			"sun":_sunbeam(p,b,e,i,gain)
			"bloom":_void(p,b,gain,.027*i)
	if e.has("wing"):
		var second:Vector3=fx._ground(e.wing,fx.actors.enemy_height(e.wing_kind))
		_patrol(p,second,true,gain,.021)
		if fx.quality>0:fx._halo(first,.37,Color("f984ff"),.19,12,1.06,.044)

func _patrol(p:Vector3,b:Vector3,wing:bool,size:float,wait:float)->void:
	var life:=clampf(.087+.016*p.distance_to(b),.093,.18)+(.14 if wing else .0)
	var hue:=Color("ee45fa") if wing else Color("b52dff")
	var loft:=.61 if wing else .0
	fx.ammo.shoot(Ammo.INTERCEPTOR if wing else Ammo.CARRIER_DART,p,b,fx.clock+wait,life,size,loft)
	if wing:
		# A gold-tipped interceptor banks over the main shot. The wake is
		# sampled from the same parabola as the actual flying miniature.
		var count:int=maxi(4,fx._rate(10))
		for j in count:
			var u:float=(j+.34)/count
			var at:=p.lerp(b,u)+Vector3.UP*(loft*4.*u*(1.-u))
			fx._box(at,Vector3.UP*.24,Vector3(.061,.061,.09),hue,.146,9,2.16,wait+life*u/1.21)
		fx._halo(b,.63,hue,.247,12,1.56,wait+life/1.21)
	else:_tracer(p,b,.03*size,hue,life,3,wait)
	fx._sparks(b,hue,6 if wing else 3,3.47,.61,wait+life/1.21)

func _rail(p:Vector3,b:Vector3,e:Dictionary,i:int,size:float)->void:
	var pierce:int=e.get("relay",0)
	var beam:=Color("ff0932")
	var launch:=p
	var target:=b
	var width:=.047*size
	if pierce>0 and (i==0 or i>=pierce):
		# Relay entries are collisions on the same ray, not separate shots.
		var axis:Vector2=e.pos.direction_to(e.to)
		var far:Vector2=e.points[-1]
		var end:Vector2=e.to+axis*((far-e.to).dot(axis)+.23)
		target=fx._ground(end,fx.actors.enemy_height(e.kinds[0]))
		if i>=pierce:
			var touch:=Geometry3D.get_closest_point_to_segment(b,p,target)
			fx._line(touch,b,.035,beam,.101,2.21,.027)
			fx._sparks(b,beam,6,4.21,.63,.027)
			return
		width*=1.27
	fx.ammo.shoot(Ammo.LANCE,launch,target,fx.clock,.111,size)
	fx._line(launch,target,width,beam,.119,2.44)
	fx._ribbon(launch,target,width*6.41,beam,.149,6,1.14)
	if i==0:
		var velocity:=launch.direction_to(target)*6.47
		fx._halo(launch,width*4.17,beam,.167,20,1.91,0.,velocity)
		if pierce>0:fx._halo(launch.lerp(target,.41),width*4.31,beam,.133,20,1.41,.027,velocity)
		if fx.quality>0:
			fx._sparks(launch,beam,3,2.47,.41)
			fx._lamp(launch,beam,1.74,.84,.109)
	fx._sparks(b,Color("ff5851"),4,3.67,.61,.034)

func _winter(p:Vector3,b:Vector3,r:float,size:float)->void:
	var frost:=Color("61dfff")
	var updraft:=b+Vector3.UP*.31
	var side:=p.direction_to(b).cross(Vector3.UP).normalized()
	if side.is_zero_approx():side=Vector3.RIGHT
	# The fan terminates inside the actual freeze disc. Keep the central
	# half-radius visually distinct from the outer slow zone.
	var count:int=maxi(3,fx._rate(8))
	for j in count:
		var u:=float(j)/(count-1)-.5
		var tip:=updraft+side*(u*r*.91)
		var wait:=.013*(j%4)
		fx.ammo.shoot(Ammo.RIME,p,tip,fx.clock+wait,.181,size*(.67+.16*(j%3)),.12*(j%3))
	fx._line(p,updraft,.067*size,frost,.187,1.47)
	fx._ribbon(p,updraft,.91*size,frost,.241,8,1.27)
	if fx.quality>0:
		var axis:=p.direction_to(updraft)
		var normal:=side.cross(axis)
		for k in 3:
			var phase:float=k*TAU/3.+fx.clock*2.41
			var wake:Vector3=(normal*cos(phase)+side*sin(phase))*.17*size
			fx._ribbon(p+wake*.3,updraft+wake,.28*size,GLASS,.187,4,1.13,k*.016)
			fx._halo(p.lerp(updraft,.23+k*.21),(.28+k*.084)*size,frost,.201,20,1.17,.034*k,axis*2.41)
	fx._halo(p,.41*size,GLASS,.177,12,1.21)
	fx._halo(b,r,frost,.48,0,1.47)
	fx._halo(b,r*.5,GLASS,.37,0,1.36,.03)
	for i in count:
		var dir:Vector3=fx._angle(TAU*i/count)
		var tip:=dir*.19+Vector3.UP*(.34+.19*(i%3))
		fx._box(b+dir*r*.39,tip,Vector3(.121,.081,1.),frost if i%2 else GLASS,.35,8,1.91,.06+.013*(i%3))
	fx._lamp(updraft,frost,r,.82,.23)

func _storm(a:Vector3,b:Vector3,size:float,i:int,last:bool)->void:
	var shock:=Color("de45ff")
	var spark:=Color("ffad39")
	var wait:=.017*i
	var thickness:=.049*size/(1.+.074*i)
	# One forked, serrated bolt per real hop, with a gold plasma channel.
	fx._arc(a,b,thickness,shock,wait)
	if i==0:
		fx._line(a,b,thickness*.47,spark,.137,2.11)
		fx._halo(a,.47*size,spark,.21,12,1.61)
		if fx.quality>0:
			var cut:=a.direction_to(b)
			for k in 3:
				var crest:=a.lerp(b,.22+.18*k)
				fx._halo(crest,(.27-.047*k)*size,shock,.157,20,1.27,k*.026,cut*3.44)
	if last:
		fx.foes._curl(b,shock,7,.71,.36,.29,wait,true)
		fx._halo(b,.47*size,spark,.21,6,1.14,wait)

func _sunbeam(p:Vector3,b:Vector3,e:Dictionary,i:int,size:float)->void:
	var heat:=clampf(e.get("heat",0)/12.,0.,1.) if i==0 else .0
	var width:=size*(.061+.036*heat)*(.77 if e.branch==2 else 1.)
	var gold:=Color("ff9814")
	var sun:=Color("fff293")
	fx._line(p,b,width,gold,.191,2.73)
	fx._ribbon(p,b,width*5.47,gold,.216,1,1.36)
	fx._halo(b,.39*size,gold,.167,2,.94)
	if i!=0:return
	fx._halo(p,.31+.24*heat,sun,.193,12,1.06)
	fx._sparks(b,gold,3,2.47,.63)
	if e.get("splash",0.)>0.:
		fx._halo(b,.87*size,sun,.241,2,1.44)
		fx._lamp(b,gold,2.37,1.44,.263)
		var count:int=maxi(4,fx._rate(10))
		for j in count:
			var dir:Vector3=fx._angle(TAU*j/count)
			fx._box(b,dir*e.splash*.84,Vector3(.04,.053,1.),gold,.21,13,2.41)

func _void(p:Vector3,b:Vector3,size:float,wait:float)->void:
	var hue:=Color("c637ff")
	fx.ammo.shoot(Ammo.VOID_LASH,p,b,fx.clock+wait,.342,size)
	# Loose violet cubes spiral towards the knot just as the cords recoil.
	fx.foes._curl(b,hue,5,.59,.47,.27,wait+.073,true)
	fx._halo(b,.33*size,hue,.204,17,.94,wait+.087)


func _ordnance(p:Vector3,b:Vector3,life:float,skin:int,size:float,tower:int)->void:
	var rocket:=skin==14
	var hue:=Color("ff561f") if rocket else Color("ffb62c")
	var other:=p
	if rocket:
		if tower>=0:
			# fire() has already selected one moving shoulder. Take the
			# remaining shoulder without firing (or recoiling) a second time.
			var left:Vector3=fx.actors.muzzle(tower,0)
			var right:Vector3=fx.actors.muzzle(tower,1)
			other=left if p.distance_squared_to(left)>p.distance_squared_to(right) else right
		if other.is_zero_approx() or other.is_equal_approx(p):
			other=p+p.direction_to(b).cross(Vector3.UP).normalized()*.19
	for i in (2 if rocket else 1):
		var origin:=other if i else p
		var delay:=.024*i
		var flight:=maxf(.01,life-delay)
		var span:=b-origin
		var apex:=clampf(span.length()*.38-maxf(.0,origin.y-1.5)*.56,.64,2.22)*(1.-.17*i)
		var tangent:=(span+Vector3.UP*4.*apex).normalized()
		fx.ammo.shoot(Ammo.CRAB_ROCKET if rocket else Ammo.SIEGE_SHELL,origin,b,fx.clock+delay,flight,size,apex)
		fx._halo(origin,.41*size,hue,.128,2,1.06,delay)
		if rocket:
			# Time the motor flare and cold exhaust to the actual ballistic arc.
			var count:int=maxi(3,fx._rate(9))
			for j in count:
				var u:float=(j+.39)/count
				var at:=origin.lerp(b,u)+Vector3.UP*4.*apex*u*(1.-u)
				var dir:=(span+Vector3.UP*4.*apex*(1.-2.*u)).normalized()
				var stem:=at-dir*.23*size
				var wait:=delay+u*flight
				fx._box(stem,-dir*.83,Vector3(.091,.091,.187)*size,hue,.128,1,2.41,wait)
				if fx.quality>0:
					fx._billow(stem,Vector3.UP*.34,Vector3.ONE*.19*size,Color("59555f"),.28,1,.6,wait)
		else:
			var side:=tangent.cross(Vector3.UP).normalized()
			fx._box(origin-tangent*.41,side*2.1+Vector3.UP*1.7,Vector3(.102,.102,.277),Color("cc893e"),.79,0)
			fx._box(origin+tangent*.26,tangent*1.47,Vector3(.47,.36,.47)*size,hue,.161,3)
			fx._halo(origin,.56*size,hue,.203,20,1.22,.0,tangent*3.24)
			fx._sparks(origin,hue,7,3.8,.77)
			if fx.quality>0:
				fx._billow(origin,tangent*1.13,Vector3.ONE*.67*size,Color("5c5048"),.37,1,.58,.039)
	fx._lamp(p,hue,2.13,1.16,.173)

func _barrage_impact(p:Vector3,e:Dictionary)->void:
	var rocket:bool=e.skin==14
	var isolated:bool=e.get("isolated",false)
	var hue:=Color("ff4c19") if rocket else Color("ffb52e")
	var r:float=e.radius
	var core:=p+Vector3.UP*.28
	var size:=clampf(r*.44,.39,1.13)*(.83 if e.echo else 1.)
	if rocket and not e.echo:
		# Submunition returns to the centre at the simulation's second blast.
		fx.ammo.shoot(Ammo.CRAB_ROCKET,core,p,fx.clock,.14,.53,.51)
	if isolated:
		fx._box(p,Vector3.UP*1.81,Vector3(.194,.194,1.),Color("ffdc78"),.28,8,2.3)
		fx.foes._curl(core,hue,9,r*.73,.86,.28,.0,true)
	fx._halo(p,r,hue,.31 if e.echo else .44,0,1.36)
	fx._halo(core,.64*r,hue,.229,2,1.13)
	# The charge drives a compact hot column, leaving both edges of
	# the formation visible. Even Low gets a shaded plume here.
	fx._billow(core,Vector3.UP*.73,Vector3(.69,.96,.69)*size,Color("ffe7bc"),.246,0,1.12,.0)
	fx._sparks(core,hue,6 if e.echo else 12,5.14,size)
	if fx.quality==0:return
	fx._lamp(core,hue,r*1.4,1.62,.23)
	var count:int=fx._rate(3 if e.echo else 5)
	for j in count:
		var dir:Vector3=fx._angle(2.39996*j)
		var v:=dir*1.12+Vector3.UP*(.49+.42*(j%3))
		var ash:=j%3==2
		var tint:=Color("514849") if ash else hue
		var plume:=Vector3(.53,.67,.53) if ash else Vector3(.43,.64,.43)
		fx._billow(core+dir*.27*size,v,plume*size,tint,.53 if ash else .29,1 if ash else 0,.91,.03*j)
