extends RefCounted
## Plumes and branching structures for the orchard and pressure-engine lineups.
## This helper shares all instance budgets with the rest of the battle.
const BARK:=Color(.25,.069,.019)
const WOOD:=Color(.74,.28,.046)
const LIME:=Color(.47,.91,.047)
const LEAF:=Color(.082,.46,.052)
const JADE:=Color(.027,.62,.19)
const SKY:=Color(.21,.71,1.)
const CLOUD:=Color(.74,.82,.9)
const ROSE:=Color(.99,.098,.24)
var fx

func _init(stage:Node3D)->void:
	fx=stage

func branch(base:Vector3,radial:Vector3,reach:float,wait:float,duration:float,flowers:bool=false)->void:
	var side:=radial.cross(Vector3.UP)
	var tip:=Vector3.UP*reach
	var stem:=radial*.38*reach+tip*.39
	var bark:=radial*.063*reach+tip*.34
	var end:=radial*.14*reach+tip*.31
	var bud:=base+stem+bark+end
	fx._box(base,stem,Vector3(.24,.24,1.)*reach,BARK,duration,13,1.12,wait)
	fx._box(base+radial*.094*reach+tip*.023,stem*.99,Vector3(.103,.08,1.)*reach,WOOD,duration*.96,13,1.32,wait+.024)
	fx._box(base+stem,bark,Vector3(.19,.19,1.)*reach,WOOD,duration*.83,13,1.12,wait+.052)
	fx._box(base+stem+side*.083*reach,bark*.89,Vector3(.09,.087,1.)*reach,BARK,duration*.76,13,1.16,wait+.078)
	fx._box(base+stem+bark,end,Vector3(.14,.14,1.)*reach,LEAF,duration*.69,13,1.23,wait+.102)
	for axis in [-1.,1.]:
		var grow:Vector3=side*axis*.36*reach+tip*(.17 if axis>0. else .31)+radial*.09
		var at:=bud-end*(1.11 if axis>0. else .59)
		fx._box(at,grow,Vector3(.224,.096,1.)*reach,LIME if axis>0. else LEAF,duration*.66,13,1.16,wait+.132)
		fx._box(at+tip*.028,grow*.92,Vector3(.066,.076,1.)*reach,fx.GOLD,duration*.62,13,1.18,wait+.154)
		fx._box(at+grow*.56,grow*.49+tip*.109,Vector3(.14,.079,1.)*reach,LIME,duration*.61,13,1.27,wait+.154)
	if flowers:
		for j in 4:
			var petal:Vector3=fx._angle(j*PI*.5)*.256*reach+tip*.061
			fx._box(bud,petal,Vector3(.21,.12,1.)*reach,ROSE if j%2 else fx.WHITE,duration*.57,13,1.33,wait+.176)
		fx._box(bud,tip*.157,Vector3(.162,.16,1.)*reach,fx.GOLD,duration*.57,13,1.84,wait+.173)
	else:
		fx._box(bud-end*.21,tip*.221,Vector3(.12,.128,1.)*reach,fx.HOT,duration*.56,13,2.,wait+.16)
	fx._halo(bud,.48*reach,fx.GOLD,.37,12,1.27,wait+.177)

func orchard(p:Vector3,r:float,echo:bool)->void:
	var scale:=clampf(r*.42,.5,1.17)*(.79 if echo else 1.)
	var belly:=p+Vector3.UP*.37*scale
	var count:int=[3,4,6,7][fx.quality]
	var start:float=fx._rng.randf_range(0.,PI)
	fx._halo(p,r*1.1,LIME,.52,0,1.36)
	fx._halo(p,r,Color(.65,.89,.14),.68,11,1.12,.052)
	fx._halo(belly,r*.87,fx.GOLD,.47,2,1.33)
	fx._billow(belly,Vector3.UP*.27,Vector3(1.42,1.13,1.4)*scale,fx.HOT,.36,0,1.22,.0)
	fx._sparks(belly,fx.GOLD,19,8.19,1.23)
	fx._lamp(belly+Vector3.UP*.72,fx.GOLD,r*1.39,1.91,.33)
	if fx.motion:fx.camera.kick(.032)
	for j in count:
		var radial:Vector3=fx._angle(TAU*j/count+start)
		var v:=radial*scale*(.68 if j%2 else .9)
		var rise:=.63+.27*sin(j*2.399)
		fx._billow(belly+v*.13,v*.74+Vector3.UP*rise*.62,Vector3(.72,.93,.72)*scale,Color(1.05,1.07,.54),.317,0,.84,.026*j/count)
		fx._billow(p+v*.58,v*2.5+Vector3.UP*.82,Vector3(.72,.52,.8)*scale,Color(.38,.201,.057),.51,1,.68,.077)
		var loc:=p+radial*(r*.537)
		branch(loc,radial,scale*(.99+.18*cos(j*3.14)),.049+j*.008,.71,j%3==0)
		if j%2==0:fx._shatter(loc+Vector3.UP*.18,4,WOOD,.77,.083)
	for j in fx._rate(18):
		var radial:Vector3=fx._angle(j*2.4)
		var vel:Vector3=radial*fx._rng.randf_range(1.8,4.82)+Vector3.UP*fx._rng.randf_range(1.87,3.8)
		var tint:Color=[LIME,fx.GOLD,fx.AMBER][j%3]
		fx._box(belly+radial*.4,vel,Vector3(.164,.058,.31),tint,.95,12,1.31,.091)

func pressure(p:Vector3,r:float,echo:bool)->void:
	var scale:=clampf(r*.431,.52,1.47)*(.79 if echo else 1.)
	var core:=p+Vector3.UP*.38*scale
	var count:int=[3,4,5,6][fx.quality]
	var angle:float=fx._rng.randf_range(0.,TAU)
	fx._halo(p,r*1.16,CLOUD,.43,0,1.56)
	fx._halo(p,r*.91,fx.GOLD,.36,0,1.09,.097)
	fx._halo(core,1.81*scale,fx.WHITE,.316,2,1.08)
	fx._billow(core,Vector3.UP*.16,Vector3(1.44,1.49,1.44)*scale,Color(.72,.92,1.35),.275,0,1.09,.0)
	fx._sparks(core,fx.GOLD,24,9.71,1.13)
	fx._shatter(core,6,fx.INK,.94,.057)
	fx._lamp(core+Vector3.UP*.81,fx.AMBER,r*1.64,2.14,.34)
	if fx.motion:fx.camera.kick(.037)
	for j in count:
		var radial:Vector3=fx._angle(angle+TAU*j/count)
		var v:=radial*1.41*scale+Vector3.UP*(1.06 if j%2 else 1.78)*scale
		var at:=p+radial*.22
		var delay:float=.043+fx._rng.randf()*.047
		fx._billow(core+radial*.1,radial*.68+Vector3.UP*.18,Vector3(.78,.69,.78)*scale,Color(1.,.96,.81),.277,0,.81,delay*.36)
		fx._box(at,v,Vector3(.087,.081,.72)*scale,fx.WHITE,.391,14,2.22,delay)
		fx._box(at+radial*.15,v*.76,Vector3(.064,.064,1.12)*scale,SKY,.37,14,1.81,delay+.052)
		for i in 3:
			var t:=float(i+1)*.234
			fx._box(at,v*(.9+t*.29)+radial.cross(Vector3.UP)*(.43-t),Vector3(.06,.06,.39)*scale,fx.WHITE,.43,14,1.88,delay+t*.14)
			var cloud:=p+v*t
			var spread:=1.01+.62*t
			fx._billow(cloud,v*.62,Vector3(.41,.44,.38)*spread*scale,CLOUD,.43+.062*i,1,.056,delay+t*.146)
		fx._sparks(at,fx.GOLD,4,4.3,.8,delay+.041)
		fx._halo(at+v*.85,.47,SKY,.27,12,1.18,delay+.077)
