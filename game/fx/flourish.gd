extends RefCounted
## Flight, follow-through and impacts for the performers and emplacements.
## All geometry uses the main spectacle's fixed-size render pools.
const Ammo=preload("res://fx/ammunition.gd")
const RED:=Color(1.,.022,.063)
const FLAME:=Color(1.,.24,.016)
const GOLD:=Color(1.,.67,.036)
const STAR:=Color(1.,.947,.59)
const CYAN:=Color(.036,.998,.913)
const SKY:=Color(.029,.371,1.)
const GLASS:=Color(.537,.993,1.)
const VIOLET:=Color(.491,.066,1.)
const MAGENTA:=Color(1.,.041,.54)
const TEA:=Color(.013,.21,.071)
const LIME:=Color(.52,.971,.039)
const PLUM:=Color(.071,.028,.15)
var fx

func _init(stage:Node3D)->void:
	fx=stage

func bolt(p:Vector3,b:Vector3,e:Dictionary,i:int,size:float,life:float,wait:float)->void:
	var rail:bool=e.skin==7
	var charged:bool=e.get("proc",false)
	var hue:Color=(CYAN if charged else SKY) if rail else (GOLD if charged else CYAN)
	var ray:=p.direction_to(b)
	var side:=ray.cross(Vector3.UP).normalized()
	if side.is_zero_approx():side=Vector3.RIGHT
	var up:=side.cross(ray)
	var arrival:=life*.794+wait
	fx.ammo.shoot(Ammo.RAIL if rail else Ammo.SWIFT,p,b,fx.clock+wait,life,size*.91)
	fx._ribbon(p,b,(.424 if rail else .312)*size,hue,life,6 if rail else 2,1.234,wait)
	if fx.quality==0:fx._line(p,b,.032*size,hue,life*.86,1.61,wait)
	if i==0:
		fx._halo(p,.57*size,hue,.145,2,1.31)
		fx._halo(p,.296*size,STAR,.112,12,1.41)
		if rail:
			for j in 3:
				var axis:=side*cos(TAU*j/3.)+up*sin(TAU*j/3.)
				fx._box(p+axis*.131,axis*1.49-ray*.97,Vector3(.056,.06,.219),CYAN,.231,1,2.211)
			if charged:
				fx._halo(p+ray*.313,.45,CYAN,.163,7,1.18)
				fx._sparks(b,GLASS,4,4.71,.67,arrival)
		else:
			for s:float in [-1.,1.]:
				fx._box(p,(up+side*s*1.42)*1.15,Vector3(.061,.022,.244),GOLD,.284,12,1.78)
			if charged:
				fx._halo(b,.657,GOLD,.31,17,1.41,arrival,Vector3.UP*1.39)
				for j in 3:
					var origin:=p.lerp(b,.31+.224*j)
					fx._box(origin,up*1.43,Vector3.ONE*.083,STAR,.29,9,2.572,wait+j*.039)
	fx._sparks(b,hue,3,3.49,.638,arrival)
	fx._halo(b,.567,hue,.149,2,1.174,arrival)

func lob(p:Vector3,b:Vector3,life:float,style:int,s:float,delay:float,apex:float)->void:
	var launch:bool=style==7
	var dir:=b-p
	var glow:=FLAME if launch else MAGENTA.lerp(RED,.73)
	if launch:apex=clampf(apex*1.082,.966,3.07)
	fx.ammo.shoot(Ammo.ROCKET if launch else Ammo.DRUM,p,b,fx.clock+delay,life,s*3.23,apex)
	fx._halo(p,s*2.31,glow,.154,2,1.171,delay)
	fx._sparks(p,GOLD,7,4.1,1.,delay)
	if delay==0.:fx._lamp(p,glow,2.24,1.21,.167)
	if launch:
		for j in fx._rate(4):
			var v:Vector3=fx._angle(2.41*j)
			fx._billow(p+v*.21,v*.98+Vector3.UP*.46,Vector3.ONE*.46,Color(.34,.48,.63),.48,1,.41,delay)
	else:
		fx._halo(p,.85,GOLD,.34,15,1.218,delay)
		fx._halo(p,.49,STAR,.386,18,1.17,.039+delay,Vector3.UP*1.412)
	var n:int=maxi(10,fx._rate(17 if launch else 11))
	for j in n:
		var f:=(j+.59)/n
		var at:=p+dir*(smoothstep(0.,1.,f) if launch else f)+Vector3.UP*(4.*apex*f*(1.-f))
		var tangent:=(dir*(6.*f*(1.-f) if launch else 1.)+Vector3.UP*(4.*apex*(1.-2.*f))).normalized()
		var wait:=delay+life*f
		var scatter:Vector3=fx._angle(float(j)*2.399963)*s*.48
		var stem:=at-tangent*s
		if launch:
			var plume:=stem-tangent*s*.45
			fx._box(plume,-tangent*2.36+scatter,Vector3(.091,.089,.425),STAR,.126,1,3.34,wait)
			fx._billow(plume,-tangent*.37+scatter,Vector3.ONE*s*.536,STAR,.167,0,.791,wait)
			if (j%2==0 or fx.quality==3) and fx.quality>0:
				fx._billow(plume,-tangent*.69+scatter+Vector3.UP*.711,Vector3.ONE*s*.721,Color(.53,.49,.59),.487,1,.426,wait+.054)
		else:
			var curl:Vector3=fx._angle(f*14.52)*s
			fx._box(at+curl*.4,curl*2.07+Vector3.UP*.68,Vector3(.094,.034,.234),GOLD if j%2 else RED,.64,12,1.739,wait)
			if j%4==0:fx._halo(at,.314,GOLD,.35,12,1.37,wait)
		if j%3==2:fx._halo(stem,s*1.596,glow,.184,2,.931,wait)

func detonate(p:Vector3,e:Dictionary)->void:
	var scale:=clampf(e.radius*.43,.571,1.37)*(.673 if e.echo else 1.)
	if e.skin==7:
		# The first charge opens vertically. The secondary ring catches up
		# with the ground dust, marking the actual cluster damage radius.
		var dense:bool=e.get("dense",false)
		var bright:=Color(1.,.741,.249) if dense else FLAME
		fx._shock(p,e.radius,false,e.echo,.0,0)
		var count:=6 if dense else 4
		for k in count:
			var radial:Vector3=fx._angle(float(k)*TAU/count+.31+.18*sin(k*2.37))
			var spur:=p+radial*scale*.323
			var wait:=.027+.019*(k%3)
			var v:=radial*(1.198+.14*cos(k*3.78))+Vector3.UP*(.868+1.179*(k%2))
			var extent:=1.83+.54*sin(7.97*k)+.37*(k%2)
			var width:=.431+.124*sin(15.67*k)
			fx._billow(spur,v,Vector3(width,extent,width)*scale,STAR,.319+.041*(k%2),7,.912,wait)
			if fx.quality>0:
				var detached:=v.normalized()*.67*extent*scale
				fx._billow(spur+detached*.834,v*.416,Vector3.ONE*(.66+.13*sin(k*9.309))*scale,Color(.162,.141,.179),.671,1,.716,wait+.139)
				for m in 3:
					var flight:Vector3=v*3.291+fx._angle(m*2.4)*1.128
					fx._box(spur+detached*.671,flight,Vector3(.045,.04,.481),STAR,.31,1,2.891,wait+.03+m*.021)
			fx._sparks(spur,bright,5,5.74,.784,wait+.028)
		if dense:
			fx._halo(p,e.radius*1.167,STAR,.436,15,1.594,.057)
			fx._halo(p+Vector3.UP*.84,1.19,bright,.19,2,1.43,.077)
		return
	var accent:bool=e.get("drum",false)
	var core:=p+Vector3.UP*.476*scale
	var radius:float=e.radius
	fx._lamp(p+Vector3.UP*.87,GOLD,3.567*scale,1.967,.347)
	fx._halo(p,radius*1.089,GOLD,.524,15,1.747)
	fx._halo(p,radius,RED,.584,0,1.077,.066)
	fx._halo(core,radius*.61,RED,.32,2,.857)
	fx._halo(core,.927,GOLD,.274,12,1.73)
	fx._billow(core,Vector3.UP*.431,Vector3.ONE*scale*1.121,STAR,.287,0,1.157,0.)
	for j in 8:
		var outward:Vector3=fx._angle(PI*.25*j+.371)
		var v:=outward*scale*.829+Vector3.UP*(.63 if j%2 else .237)*scale
		var wait:=.026*(j%2)
		var dye:=Color(.974,.21,.17) if j%2 else Color(1.,.671,.119)
		fx._billow(core+outward*.157,v,Vector3(.72,.614,.72)*scale,dye,.311,0,.816,wait)
		if j%2:
			fx._billow(core+outward*scale*.771,v*1.363,Vector3(.71,.38,.611)*scale,Color(.631,.136,.086),.591,1,.246,wait+.106)
		if accent:
			var tip:=p+outward*.747*radius
			var rip:Vector3=outward*.26+Vector3.UP*(.413+.567*(j%2))
			fx.lances.spawn(tip,rip,Vector3(.154,0.,0.),SKY,fx.clock+.101+wait,.423,0,1.)
			fx._halo(tip+Vector3.UP*.373,.574,GLASS,.292,12,1.36,.116+wait)
	for j in fx._rate(22):
		var radial:Vector3=fx._angle(j*2.4+.132)
		var flight:Vector3=radial*fx._rng.randf_range(1.4,3.84)+Vector3.UP*fx._rng.randf_range(1.6,3.17)
		var hue:Color=[GOLD,RED,STAR,RED,CYAN][j%5]
		fx._box(core+radial*.283,flight,Vector3(.093,.024,.242),hue,.856,12,1.536,.07+.011*(j%5))
		if j%3==0:fx._box(core+radial*.193,flight*1.731,Vector3(.061,.061,.423),GOLD,.295,1,2.867,.03)
	fx._sparks(core,STAR,19,6.784,1.08,.029)
	if fx.motion:fx.camera.kick(.024)

func slice(a:Vector3,b:Vector3,e:Dictionary)->void:
	var ray:=a.direction_to(b)
	var side:=ray.cross(Vector3.UP).normalized()
	if side.is_zero_approx():side=Vector3.RIGHT
	if e.skin==6:
		fx.ammo.shoot(Ammo.FIN,a,b,fx.clock,.195,1.+e.level*.096)
		fx._ribbon(a,b,1.079,GLASS,.221,2,1.456)
		fx._line(a,b,.046,SKY,.251,2.331)
		for s:float in [-1.,1.]:
			var prev:=a
			for k in 8:
				var u:=(k+1.)/8.
				var edge:=a.lerp(b,u)+side*(.774*s*sin(PI*u))+Vector3.UP*.22*sin(u*PI)
				fx._line(prev,edge,.052,GLASS,.212,2.179,k*.0104)
				fx._ribbon(prev,edge,.177,SKY,.238,0,1.12,k*.009)
				prev=edge
		var lane:=Vector3(a.x,.081,a.z).distance_to(b)
		var steps:=clampi(int(lane*1.21),2,8)
		for k in steps:
			var base:=Vector3(a.x,.082,a.z).lerp(b,(k+.31)/steps)
			var outward:=side*(1. if k%2 else -1.)
			var v:=Vector3.UP*.411+outward*.527+ray*.165
			fx.lances.spawn(base,v,Vector3(.116,0,0),SKY,fx.clock+.017*k,.363,0,1.)
			fx._box(base,outward*1.262+Vector3.UP*.77,Vector3(.081,.033,.144),GLASS,.29,1,1.918,.021*k)
	else:
		var shock:bool=e.get("proc",false)
		var n:int=fx._rate(9)
		for k in n:
			var scatter:=side*sin(k*2.418)*.567+Vector3.UP*cos(k*2.417)*.322
			var arrive:=a.lerp(b,(k+.811)/n)
			fx._billow(arrive,scatter*1.813+Vector3.UP*.76,Vector3(.513,.456,.565),Color(.472,.759,.95),.47,1,.084,.0121*k)
			fx._box(a+scatter*.24,b-a+scatter,Vector3(.118,.151,.416),GLASS,.289,14,1.361,.0074*k)
		fx._ribbon(a,b,.53,SKY,.26,1,.96)
		if shock:
			fx._halo(b,e.radius,FLAME,.486,15,1.51,.061)
			for k in fx._rate(10):
				var steam:Vector3=fx._angle(2.4*k)
				var vent:Vector3=b+steam*.771
				fx._billow(vent,Vector3.UP*2.363+steam*.77,Vector3(.513,.973,.481),GLASS,.493,1,.172,k*.0068+.031)
				fx._box(vent,Vector3.UP*2.563+steam*2.,Vector3(.071,.076,.292),FLAME,.304,1,2.374,.047)

func _eclipse(p:Vector3,b:Vector3,e:Dictionary,i:int,gain:float,heat:float)->void:
	# One dark shaft with two opaque incandescent lips, even without ribbons.
	var rim:=STAR if e.branch==2 else GOLD
	var width:=minf(gain,1.74)
	fx._line(p,b,.104*width,Color("0b050d"),.204,1.)
	for side in [-1.,1.]:
		var lip:Color=rim if side>0. else FLAME
		fx._box(p,b-p,Vector3(.039,.061*side,1.)*width,lip,.204,15,2.37)
	fx._ribbon(p,b,.506*width,Color(1.,.098,.008),.204,7,1.14)
	fx._halo(b,.525*width,FLAME,.17,2,1.22)
	if i!=0:return
	fx._lamp(b,FLAME,2.11,.78+.66*heat,.22)
	fx._sparks(b,rim,4,3.12,.64)
	if fx.quality>0:
		var ray:=p.direction_to(b)
		var side:=ray.cross(Vector3.UP).normalized()
		var up:=side.cross(ray)
		var count:int=fx._rate(6)
		for j in count:
			var phase:float=TAU*j/count+fx.clock*4.
			var radial:=side*cos(phase)+up*sin(phase)
			fx._box(p+radial*.21,radial*1.46+ray*2.11,Vector3(.044,.026,.15),rim,.19,1,2.13)
	if not e.has("umbra"):return
	# Only the primary shaft pierces. Trace each actual burn back to its
	# nearest point on that shaft, regardless of the order of enemy ids.
	var chord:=Vector2(b.x-p.x,b.z-p.z)
	for point:Vector2 in e.umbra:
		var t:=clampf((point-Vector2(p.x,p.z)).dot(chord)/maxf(.0001,chord.length_squared()),0.,1.)
		var hit:Vector3=fx._ground(point,.54)
		var cut:=p.lerp(b,t)
		fx._line(cut,hit,.026,FLAME,.16,2.14)
		fx._box(hit,Vector3.UP*.47,Vector3(.149,.216,.149),rim,.146,4,1.96)
		fx._sparks(hit,rim,5,2.98,.7)
		if fx.quality>0:fx._halo(hit,.37,rim,.219,12,1.03)

func focus(p:Vector3,b:Vector3,e:Dictionary,i:int,size:float)->void:
	var heat:=clampf(e.get("heat",0)/14.,0.,1.)
	var gain:=size*(.873+.291*heat)*(.789 if e.branch==2 else 1.)
	if e.skin==6:
		_eclipse(p,b,e,i,gain,heat)
	else:
		var tint:=VIOLET.lerp(MAGENTA,.28) if e.branch!=2 else SKY
		var field:float=e.get("field",0.)
		var core:=b.lerp(p,.07)
		fx._ribbon(p,b,.412*gain,tint,.233,1,.934)
		fx._line(p,b,.066*gain,STAR,.171,1.974)
		fx._halo(p,.61*gain,GOLD,.174,7,1.07)
		fx._halo(core,.661*gain,tint,.195,2,.982)
		if i==0:
			fx._lamp(b,tint,1.93,.723+.49*heat,.219)
			if field>0.:
				var ground:=Vector3(b.x,.107,b.z)
				fx._halo(ground,field,tint,.51,1,1.349)
				fx._halo(core,1.04*gain,GOLD,.41,6,1.439)
				fx._halo(core,.879*gain,tint,.496,7,1.314,.047)
				fx._billow(core,Vector3.ZERO,Vector3.ONE*.633*gain,PLUM,.46,6,1.0,0.)
				fx.foes._curl(core,tint,12,field,.79,.444,.0,true)
				fx.foes._curl(core,STAR,7,field*.79,.554,.312,.027,true)
			else:
				var side:Vector3=p.direction_to(b).cross(Vector3.UP)
				fx._box(core+side*.418,-side*1.979,Vector3(.079,.077,.129),GOLD,.242,9,2.143)

func chord(a:Vector3,b:Vector3,e:Dictionary,i:int,size:float)->Color:
	var accent:bool=e.get("proc",false)
	if e.skin==6:
		var hue:=GOLD if accent else Color(.074,.59,1.)
		var wait:=i*.023
		var width:float=size*(.817 if accent else .489)/(1.+.132*i)
		fx._ribbon(a,b,width,hue,.262,5,1.416,wait)
		fx._arc(a,b,.041*size/(1.+.08*i),hue,wait)
		if i==0 or (accent and i%2==1):
			var u:=a.lerp(b,.628)
			var note:=Vector3.UP*1.233+(b-a).normalized()*.44
			fx._halo(u,.413*size,hue,.462,18,1.448,wait,note)
			if accent and i==0:
				fx._halo(a,.842,GOLD,.377,7,1.341)
				fx._halo(a,.381,MAGENTA,.421,18,1.455,.067,Vector3.UP*2.42)
		return hue
	var positive:=i%2==0
	var tint:=VIOLET if positive else CYAN
	var middle:=a.lerp(b,.56)
	var reverb:=(b-a).cross(Vector3.UP).normalized()
	var width:=.063*size/(1.+i*.073)
	fx._arc(a,b,width,tint,i*.012)
	if i==0 and accent:
		fx._halo(a,1.086,VIOLET,.271,6,1.312)
		fx._halo(a,.913,CYAN,.254,7,1.321,.026)
	if not positive:
		fx._ribbon(a,middle+reverb*.192,width*3.7,CYAN,.228,0,1.68,i*.018)
		fx._ribbon(middle+reverb*.192,b,width*3.7,GLASS,.228,0,1.58,i*.018)
		fx._halo(b,.731,CYAN,.274,17,1.572,i*.026)
		fx._sparks(b,CYAN,5,4.74,.84,i*.029)
	return tint

func leaf(p:Vector3,b:Vector3,e:Dictionary,index:int,size:float)->void:
	var side:=(b-p).cross(Vector3.UP).normalized()
	var flight:=.196
	var n:=6 if fx.quality>0 else 3
	if e.skin==6:
		var travel:=(b-p)/flight
		fx._halo(p,.287*size,CYAN,flight,16,1.49,.0,travel)
		fx._halo(p,.196*size,CYAN,flight,3,1.021,.0,travel)
		for j in n:
			var at:=p.lerp(b,(j+.471)/n)
			var vel:=Vector3.UP*(.79+.18*(j%2))+side*sin(j*4.174)*.644
			var hue:=LIME if j%3==0 else MAGENTA if j%3==1 else CYAN
			fx._halo(at,(.089+.053*(j%3))*size,hue,.381,16,1.197,j*flight/n,vel)
		fx._halo(b,.634*size,CYAN,.442,16,1.384,.112,Vector3.UP*.351)
		fx._sparks(b,LIME,5,3.51,.673,.151)
		if e.branch==1:fx._halo(Vector3(b.x,.079,b.z),.861,CYAN,.342,15,1.18,.133)
		if index==0:fx._lamp(b,LIME,1.86,.637,.214)
	else:
		fx.ammo.shoot(Ammo.ACID,p,b,fx.clock,.253,size,.411)
		for j in n:
			var u:=(j+.424)/n
			var at:=p.lerp(b,u)+Vector3.UP*(1.644*u*(1.-u))
			var v:=side*sin(j*2.446)*.767+Vector3.UP*.648
			fx._box(at,v,Vector3.ONE*.071*size,LIME,.293,9,1.863,u*.201)
		var spot:=Vector3(b.x,.083,b.z)
		fx._halo(spot,.913,LIME,.388,15,1.147,.144)
		fx._shatter(b,3,TEA,.56,.17)
		fx._billow(b,Vector3.UP*.62,Vector3.ONE*.412,LIME,.389,2,.824,.163)
		for j in fx._rate(5):
			var v:Vector3=fx._angle(j*2.446)*1.871+Vector3.UP*fx._rng.randf_range(1.04,2.61)
			fx._box(b,v,Vector3(.123,.113,.18),LIME if j%2==0 else CYAN,.426,1,1.931,.171)
		if e.branch==2:fx._halo(b,.614,GOLD,.316,3,1.361,.19)
