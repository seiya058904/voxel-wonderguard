extends "res://units/wonder_rig.gd"
## Clockwork concert hall. Each instrument has a mechanical source of sound.
## The keyboard hammers, valves, strings, record and bellows play in game time.
const PIANO := Color("b02638")
const BRONZE := Color("995130")
const PATINA := Color("146364")
const BRASS := Color("d48b3a")
const OXBLOOD := Color("751b30")
const JET := Color("171628")
const SPINEL := Color("d02e78")
const DENIM := Color("234f9b")
const REED := Color("265f47")
const HAZE := Color("8aabff")

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt": _piano()
		"mortar": _tuba()
		"frost": _harp()
		"arc": _guitar()
		"sun": _gramophone()
		"bloom": _accordion()

func _note(at: Vector3, r: float, tint: Color) -> void:
	push(at)
	box(-r,-.86*r,0,1.66*r,1.26*r,r,tint,BR)
	box(.87*r,-.51*r,0,1.66*r,1.26*r,r,tint,BR)
	box(-.41*r,.57*r,0,.56*r,3.31*r,.81*r,tint,BR)
	box(1.51*r,.89*r,0,.56*r,3.31*r,.81*r,tint,BR)
	box(.57*r,2.08*r,0,2.36*r,.64*r,.83*r,tint,BR,Vector3(0,0,11))
	pop()

# Manifold pipes are stepped in length by pitch. Paired ferrules enclose
# a narrow embouchure and a dark open end that remains legible from above.
func _pipe(at: Vector3, length: float, casing: Color, band: Color, tilt := 0.) -> void:
	push(at,Vector3(0.,0.,tilt))
	joint(J.PIPE_RANK)
	mask(0,length*.5,0,2.47,length,2.47,.4,casing,BR)
	box(.68,length*.48,1.21,.47,length*.83,.34,band,BR)
	box(0,length-1.,0,2.91,1.81,2.91,band,BR)
	box(0,length-.05,0,1.87,.31,1.87,JET,FE)
	box(0,length-3.,1.26,1.56,1.64,.37,JET,FE)
	box(0,length-4.,1.31,1.81,.48,.54,IVORY,BR)
	box(0,1.,0,2.87,1.67,2.74,BRONZE,BR)
	pop()

# Flared bore, with the bell divided into twelve individually cut sections.
func _horn(r: float, color: Color, rim: Color, light: Color) -> void:
	mask(0,0,0,r*.87,r*.87,3.,r*.21,SOOT,FE)
	ring(0,0,2.,r*.44,.96,4.,color,BR,12)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,i*30))
		var enamel := color.darkened(.24) if i%2 else color
		link(Vector3(0,r*.4,2.),Vector3(0,r*.76,8.),r*.41,1.26,enamel,BR)
		link(Vector3(0,r*.74,7.71),Vector3(0,r,9.54),r*.54,1.14,color,BR)
		if i%2==0:
			link(Vector3(0,r*.39,2.41),Vector3(0,r*.71,8.17),.71,1.31,rim,BR)
			box(0,r*.49,5.,r*.17,1.11,.91,light,CUT)
		box(0,r,9.81,r*.54,1.49,1.71,rim,BR)
		if rank>=3: box(0,r+.81,9.81,r*.16,.87,1.81,GILT,BR)
		pop()
	ring(0,0,1.54,r*.31,.96,1.36,light,CUT)
	box(0,0,1.71,r*.29,r*.29,.71,light,LIT,Vector3(0,0,45))
	tip(Vector3(0,0,10.43))

func _keyboard(n: int) -> void:
	for i in n:
		var x := (i-(n-1)*.5)*2.07
		joint(J.IVORIES,Vector3(x,0,0))
		box(x,0,3.41,1.97,2.47,7.,MILK,GLAZE)
		box(x,.13,6.84,1.83,2.,.61,IVORY,GLAZE)
		if i%7 not in [2,6] and i<n-1:
			joint(J.IVORIES,Vector3(x+1.06,0,0))
			box(x+1.06,1.76,1.87,1.11,1.64,4.44,JET,BR)

# A raised concert grand. The lid opens to the left of the hammer fan.
func _piano() -> void:
	var scarlet := _choice(RUBY,SEA,DENIM)
	var trim := _choice(GILT,HONEY,CHROME)
	joint(J.BASE)
	slab(0,1.31,0,31.,2.62,22.,1.41,BLUE_STEEL,FE)
	slab(0,4.31,0,28.,5.41,19.,1.61,WALNUT)
	slab(0,7.71,0,30.,1.91,21.,1.61,IVORY,GLAZE)
	for s in SIDES:
		for k in SIDES:
			var x:float=12.31*s
			var z:float=8.46*k
			box(x,4.41,z,3.44,7.17,3.44,IVORY,GLAZE)
			box(x,2.,z,5.,1.94,5.,CHROME)
			box(x,6.74,z,4.74,1.07,4.74,trim,BR)
			box(x,4.34,z+k*2.,3.31,7.47,1.,scarlet)
			box(x,1.17,z+k*2.,2.64,.84,1.17,trim,BR)
			_stud(x,4.87,z+k*2.67,1.53,trim)
	# Hanging velvet scores, so the front reads as a miniature concert hall.
	for s in SIDES:
		box(s*7.61,5.11,10.41,5.31,7.71,1.21,scarlet)
		for j in 3:
			box(s*7.61,2.11-j*.51,10.41,5.71-j*1.41,.71,1.31,trim,BR)
		_note(Vector3(7.61*s,4.91,11.14),.74,trim)
	joint(J.WHEEL,Vector3(0,4.34,10.11))
	ring(0,4.34,10.11,3.,.84,1.31,trim,BR,10)
	for i in 4:box(0,4.34,10.11,.81,6.7,.81,BRASS,BR,Vector3(0,0,i*45))
	_stud(0,4.34,11.,2.,trim)
	joint(J.BODY)
	box(0,12.,-3.,15.,7.,9.,JET,ENAMEL)
	for i in range(-1,2):
		box(i*2.44,12.,1.1,1.11,7.41,1.3,BRASS,BR)
		box(i*2.44,9.54,4.,1.84,1.24,5.,trim,BR,Vector3(11.,0,0))
	for s in SIDES:
		for k in SIDES:
			box(s*11.,12.34,k*7.11,2.71,9.,2.71,BRASS,BR)
			for y in [9.41,15.4]:box(s*11.,y,k*7.11,3.67,1.77,3.67,trim,BR)
		# Pleated curtain and fringe.
		for j in 7:
			var x:float=(5.+1.4*j)*s
			var y:=12.71+absf(j-3)*.71
			box(x,(y+17.)*.5,8.77,1.51,17.41-y,1.34,scarlet if j%2 else scarlet.darkened(.23))
			box(x,y,8.77,1.54,.76,1.44,trim,BR)
	slab(0,17.43,0,30.,3.,20.,2.,JET,ENAMEL)
	mask(0,22.,-1.,29.,7.,14.,1.,JET,ENAMEL)
	box(0,22.41,6.27,27.,1.21,1.21,trim,BR)
	box(0,18.,9.44,30.,1.67,9.61,JET,ENAMEL)
	box(0,17.,11.71,30.,.81,4.47,trim,BR)
	for s in SIDES:
		mask(14.21*s,20.11,10.,2.61,4.84,9.,.91,JET,ENAMEL)
		_stud(14.21*s,19.71,14.74,1.61,trim)
	push(Vector3(0,19.94,6.64))
	_keyboard(13)
	pop()
	for s in SIDES:
		for i in range(1+mini(rank,3)):
			var h:=8.41+i*4.11
			var x:float=s*(14.14+i*1.71)
			box(x,16.74+h*.5,-5.31,1.91,h,4.41,JET,ENAMEL)
			box(x,16.74+h,-5.31,2.14,2.17,4.71,trim,BR)
			box(x,16.74+h*.5,-3.11,.91,h*.81,.71,scarlet)
	_key(-14.21,21.41,-1.71,2.44,trim)
	joint(J.BODY)
	for y in [17.4,22.5]:
		box(0,y,8.07 if y>20 else 14.,3.87,3.87,1.14,trim,BR,Vector3(0,0,45))
		box(0,y,8.67 if y>20 else 14.61,2.31,2.31,1.,scarlet,CUT,Vector3(0,0,45))
	var width:=30.61
	var angle:=34.+rank*2.
	push(Vector3(14.,25.,-3.),Vector3(0,0,-angle))
	box(-width*.5,0,0,width,2.11,16.,JET,ENAMEL)
	box(-width*.5,-1.11,0,width,.94,16.47,trim,BR)
	box(-width*.5,-1.91,0,width-3.,1.17,14.44,scarlet)
	for i in 5:box(-3.-6.*i,-2.17,0,1.41,1.,14.,OXBLOOD)
	pop()
	link(Vector3(-11.,24.,-1.),Vector3(14.-width*cos(deg_to_rad(angle)),23.+width*sin(deg_to_rad(angle)),-1.),.91,.91,trim,BR)
	# Each striker has its own fulcrum. The two nearest the centre supply
	# the projectile emitters, so the action follows the actual strike.
	var n:=3+mini(2,rank-1)
	for i in range(-n,n+1):
		var a:=deg_to_rad(64.*i/n)
		var x:=sin(a)
		var y:=cos(a)
		var hinge:=Vector3(4.74*x,25.+3.47*y,6.71)
		var head:=Vector3(12.07*x,25.+9.51*y,9.)
		if i<0:head.y+=i*.89
		joint(J.FLING,hinge)
		link(hinge,head,.86,.86,trim,BR)
		box(head.x,head.y,head.z,2.31,2.74,2.61,IVORY,GLAZE,Vector3(0,0,-rad_to_deg(a)))
		box(head.x,head.y,head.z+1.27,1.54,1.97,.91,scarlet,ENAMEL,Vector3(0,0,-rad_to_deg(a)))
		if absi(i)==1:tip(head+Vector3(0,0,1.71))
	joint(J.BODY)
	mask(0,25.,6.77,10.,5.84,3.11,1.64,JET,FE)
	for i in range(-4,5):
		var a:=PI*i/8.
		box(4.71*sin(a),25.+4.71*cos(a),8.31,1.97,.91,1.31,trim,BR,Vector3(0,0,-rad_to_deg(a)))
	_stud(0,25.,9.11,3.4,trim)
	# The pipe banks open outwards into two choirs on the chord branch.
	if rank>=2:
		for s in SIDES:
			joint(J.PENDULUM,Vector3(14.*s,18.,8.))
			box(14.*s,14.71,8.,.71,6.41,.71,trim,BR)
			mask(14.*s,11.74,8.,2.44,3.17,2.47,.71,scarlet)
	if rank>=3:
		joint(J.CONDUCTOR,Vector3(0,23.,10.))
		link(Vector3(0,23.,10.),Vector3(5.,31.,12.),.74,.74,trim,BR)
		box(5.,31.,12.,1.44,1.91,1.44,IVORY,GLAZE)
	var wing:=2+rank
	for i in range(-wing,wing+1):
		var h:=18.41+rank*4.31-absi(i)*1.54
		if path==1:h+=absi(i)*1.84-6.
		_pipe(Vector3(i*2.44-1.,21.,-9.71),h,BRASS if path!=2 else DENIM,trim,-i*(3.36 if path==1 else 1.11))
	joint(J.BODY)
	box(-1.,24.,-9.71,wing*4.94+3.,3.47,4.31,scarlet)
	if path==1:
		for s in SIDES:
			push(Vector3(s*15.,22.,-3.),Vector3(-23.,s*28.,0))
			joint(J.COWL)
			_horn(4.81,SEA,trim,MINT)
			pop()
	elif path==2:
		joint(J.PRISM_LENS,Vector3(-1.,39.,-12.))
		ring(-1.,39.,-12.,17.,1.74,1.64,trim,BR,16)
		for i in 16:
			push(Vector3(-1.,39.,-12.),Vector3(0,0,22.5*i))
			box(0,17.,0,1.47,3.71 if i%4==0 else 2.37,2.14,SKY,CUT)
			pop()

# A low walnut organ case carries an isolated pressure chest. The return
# tube wraps around its left cheek before climbing to the elevated bell.
func _tuba() -> void:
	var blue := path==2
	var coal := Color("150f20")
	var fire := SKY if blue else Color("ff551e")
	var w := 18. if blue else 14.
	var rad:float=[0.,9.14,10.41,11.41,14.11][rank]
	if blue: rad=11.76
	joint(J.BASE)
	slab(0,3.41,0,w*2.,6.37,22.,1.77,WALNUT)
	slab(0,1.17,0,w*2.+1.,2.1,22.51,1.41,BRONZE)
	slab(0,6.31,0,w*2.+1.24,1.57,22.86,1.86,OXBLOOD)
	for s in SIDES:
		for k in SIDES:
			var x:float=s*(w-1.17)
			var z:float=k*9.37
			box(x,3.47,z,3.97,6.41,3.97,BRONZE)
			box(x,1.44,z,4.67,2.87,4.67,OXBLOOD)
			box(x,2.61,z,4.27,.86,4.31,BRASS,BR)
			box(x,6.47,z,4.31,1.76,4.31,GILT,BR)
		push(Vector3(s*(w+.13),3.45,0),Vector3(0,s*90.,0))
		mask(0,0,0,7.31,6.47,.94,1.57,GOLD,BR)
		mask(0,0,.47,6.11,5.61,.74,1.11,OXBLOOD)
		_note(Vector3(0,-.48,.93),1.07,BUTTER)
		pop()
	# Low flue pipes on the fixed plinth.
	mask(0,3.61,-11.27,16.47,5.27,1.17,1.11,BRASS,BR)
	box(0,3.61,-11.84,14.61,3.87,.67,coal,FE)
	for j in range(-4,5):
		box(j*1.61,3.44,-12.34,.86,3.17-.41*absi(j),.64,fire,LIT)
	for i in (2 if blue else 1):
		var x:=i*16.-8. if blue else 0.
		mask(x,3.36,11.47,11.17,5.81,1.77,1.47,BRASS,BR)
		mask(x,3.24,12.31,9.53,4.74,1.23,1.27,coal,FE)
		for j in range(-2,3):
			var h:=3.94-.68*absi(j)
			box(x+1.57*j,1.14+h*.5,13.,.99,h,.46,fire,CUT)
	joint(J.BODY)
	slab(0,8.11,0,18.,2.14,16.,4.,coal,FE)
	slab(0,9.47,0,19.,1.21,16.51,3.61,BRASS,BR)
	var wide:=13.37 if blue else 10.17
	mask(0,16.31,0,wide*2.,12.61,14.,2.81,OXBLOOD)
	box(0,22.44,0,wide*2.+1.1,1.94,14.41,WALNUT)
	for s in SIDES:
		# Spoked flywheels turn against two yokes under the pressure chest.
		for k in SIDES:
			push(Vector3(wide*s,14.51,k*4.11),Vector3(0,90.*s,0))
			joint(J.WIND_KEY)
			ring(0,0,.71,4.41,1.17,2.36,GOLD,BR,10)
			for i in 4: box(0,0,.77,.79,8.17,1.74,RUBY,BR,Vector3(0,0,i*45))
			_stud(0,0,1.67,2.61,HONEY)
			pop()
		joint(J.BODY)
		var foot:=Vector3(s*(wide-2.),7.1,10.17)
		var shoulder:=Vector3(s*(wide-3.81),14.14,7.31)
		box(foot.x,7.67,foot.z,3.71,1.77,3.61,GILT,BR)
		link(foot,shoulder,1.33,1.33,SLATE,FE)
		joint(J.TUBA_SPRING,foot)
		for j in 5:
			var p:=foot.lerp(shoulder,.18+.145*j)
			box(p.x,p.y,p.z,2.26,.78,2.47,CHROME,FE,Vector3(-22.,0.,s*9.))
	# Three return slides nest behind the valves. The wheel assembly is
	# mounted to the sides, leaving the rear service panel accessible.
	joint(J.BODY)
	push(Vector3(0,16.31,-7.07),Vector3(0,180.,0))
	mask(0,0,0,wide*1.74,10.17,1.21,1.81,BRONZE)
	mask(0,0,.51,wide*1.58,8.74,1.07,1.61,coal,FE)
	for k in SIDES:
		for j in SIDES:
			_stud(k*(wide-.94),j*4.67,.27,1.47,GILT)
	for i in 3:
		var x := 4.8*(i-1)
		var low := -1.84-i*.83
		var metal := GOLD if i!=1 else CHROME
		strip([Vector3(x-1.33,10.41,-1.27),Vector3(x-1.33,6.71,1.47),
			Vector3(x-1.33,low+1.,1.47),Vector3(x-.41,low,1.47),Vector3(x+.41,low,1.47),
			Vector3(x+1.33,low+1.,1.47),Vector3(x+1.33,6.71,1.47),Vector3(x+1.33,10.41,-1.27)],
			1.22,1.22,metal,BR)
		for j in SIDES:
			box(x+1.33*j,2.61,1.47,1.61,1.57,1.61,OXBLOOD)
			box(x+1.33*j,3.31,1.47,1.71,.41,1.71,BUTTER,BR)
		box(x,10.74,-1.34,4.47,1.31,1.87,BRASS,BR)
	pop()
	# Horizontal resonator with alternating glass and brass bands.
	joint(J.BODY)
	box(0,17.41,7.61,wide*2.,5.81,4.,coal,FE)
	for i in range(-4,5):
		var x:=i*(wide-.57)/4.
		box(x,17.41,9.31,wide*.245,4.36,2.61,fire if i%2 else (COBALT if blue else RUBY),CUT)
		if i%3==0:box(x,17.41,9.37,1.31,5.51,3.14,BRASS,BR)
	box(0,17.41,10.41,wide*2.,.87,1.1,WALNUT)
	# The valves go down in sequence on one shared manifold.
	mask(0,26.81,-1.,19.,9.61,8.77,1.64,WALNUT)
	var keys:=4 if rank>=2 else 3
	for i in keys:
		var x:float=(i-(keys-1)*.5)*3.46-1.
		joint(J.BODY)
		box(x,24.66,5.,2.77,8.17,3.17,BRASS,BR)
		box(x,28.37,5.,3.,1.17,3.47,GILT,BR)
		box(x,24.91,6.74,1.33,2.01,1.61,STEEL,FE)
		joint(J.TUBA_VALVE,Vector3(x,28.,5.))
		box(x,29.31,5.,1.21,6.41,1.31,CHROME,FE)
		box(x,32.1,5.,2.87,1.39,2.87,MILK,GLAZE)
		link(Vector3(x,25.41,6.),Vector3(x,23.17,9.),1.21,.91,CHROME,FE)
	joint(J.BODY)
	box(-1.,24.91,7.31,12.,.86,.94,TITAN,FE)
	push(Vector3(9.71,26.44,7.71))
	mask(0,0,0,6.71,6.71,3.17,1.71,BRASS,BR)
	mask(0,0,1.57,5.44,5.44,.86,1.31,IVORY,GLAZE)
	for i in range(-2,3):box(2.11*sin(i*.81),2.11*cos(i*.81),2.17,.47,.61,.41,JET)
	joint(J.PRESSURE_DIAL)
	box(0,1.06,2.41,.61,2.71,.41,RUBY)
	box(0,0,2.54,1.,1.,.57,JET,FE)
	pop()
	joint(J.BODY)
	strip([Vector3(-5,22,5),Vector3(-10,22,5),Vector3(-12,24,5),Vector3(-12,29,5),Vector3(-10,31,5),Vector3(-8,31,5),Vector3(-8,31,-3)],1.77,1.77,GOLD,BR)
	strip([Vector3(5,23,5),Vector3(6,21,6),Vector3(10,21,6),Vector3(11,23,5),Vector3(11,26,-2)],1.57,1.57,GOLD,BR)
	# A smaller U-bend sits inside the bass loop. Three brass clips lock
	# the telescoping sections to the body of the horn.
	for s in SIDES:
		var reach:float=s*(12.31+rank*1.71)
		if rank>=2:
			var apex:=32.47+mini(rank,3)*2.47
			strip([Vector3(reach,25.71,5.11),Vector3(reach,32.,5.11),
				Vector3(reach-1.41*s,apex,1.14),Vector3(s*10.31,apex,-2.71),
				Vector3(s*9.71,24.41,-3.41)],2.41,2.31,BRASS,BR)
			box(reach,31.11,5.11,3.14,1.31,3.14,CHROME,FE)
		strip([Vector3(5.61*s,18.,4.11),Vector3(reach,18.,4.11),Vector3(reach,22.,5.11),
			Vector3(reach,28.11,5.11),Vector3(s*11.,30.11,2.11)],1.71,2.14,BRASS,BR)
		for j in range(1+mini(rank,3)):
			box(reach,20.91+2.71*j,5.11,2.71,1.31,2.71,OXBLOOD)
			box(reach,21.41+2.71*j,6.47,1.41,.71,.47,fire,LIT)
	var y:=35.+rank*1.51
	if rank>=2:
		for s in SIDES:
			push(Vector3(s*13.47,28.71,-8.71),Vector3(0,s*17.,0))
			joint(J.PUMP_ROD)
			box(0,0,0,2.71,12.,2.71,BRASS,BR)
			for k in SIDES:box(0,k*5.7,0,3.47,1.61,3.47,RUBY)
			box(0,6.61,0,2.11,.74,2.11,coal,FE)
			pop()
		joint(J.BODY)
	var manifold:Array[Vector3]=[Vector3(-9.,21.,1.),Vector3(-11.,21.,-7.),Vector3(-11.,23.,-11.),Vector3(-11.,28.,-14.),Vector3(-10.,y-6.,-14.),Vector3(-7.,y-2.,-12.),Vector3(-3.,y,-9.),Vector3(0,y,-7.),Vector3(0,y,-3.81)]
	for i in range(1,manifold.size()):
		var a:=manifold[i-1]
		var b:=manifold[i]
		along(a,b)
		for j in 2:box(0,0,0,6.67,6.67,a.distance_to(b)+1.64,BRASS if j==1 else GOLD,BR,Vector3(0,0,45*j))
		if i in [2,5,8]:
			ring(0,0,0,3.87,1.27,2.31,RUBY,BR)
			for j in 4: box(4.51*sin(j*PI*.5),4.51*cos(j*PI*.5),0,1.,1.,1.,CHROME,FE)
		pop()
	if rank>=3:
		for s in SIDES:
			joint(J.BODY)
			link(Vector3(8.*s,21.,-3.),Vector3(3.*s,y-1.,-4.),2.17,2.17,BRONZE,BR)
			box(8.*s,29.,-3.,2.31,12.,2.44,GOLD,BR)
			box(8.*s,34.,-3.,3.,2.,3.,RUBY)
			strip([Vector3(s*11,22,-8),Vector3(s*16,26,-8),Vector3(s*16,34,-7),Vector3(s*13,38,-5),Vector3(s*7,38,-5)],1.84,1.84,GILT,BR)
	push(Vector3(0,y,-2.41),Vector3(-27.,0,0))
	joint(J.TRUNNION)
	_bell(rad,14.,blue,true)
	pop()
	if blue:
		for s in SIDES:
			joint(J.BODY)
			strip([Vector3(s*10.,20.,-2.),Vector3(s*15.,22.,-2.),Vector3(s*16.,25.,-2.),Vector3(s*16.,29.,1.)],2.81,2.81,BRASS,BR)
			push(Vector3(s*16.,29.,1.),Vector3(-23.,s*13.,0))
			joint(J.TRUNNION)
			_bell(4.97,9.47,true,false)
			pop()

# Tapered louvers overlap at the outer radius. A second stepped liner gives
# the throat depth and carries a hot-to-cold gradient down to the diaphragm.
func _bell(radius:float,length:float,blue:bool,main:bool)->void:
	var lining:=[Color("101563"),Color("173aba"),COBALT,SKY,BRASS] if blue else [Color("4c0f13"),RUBY,Color("db3212"),ORANGE,BRASS]
	var sides:=16 if main else 9
	var depths:=[0.,.28,.51,.69,.86,1.]
	var radii:=[.25,.313,.402,.535,.727,1.]
	var gauge:=1.23 if main else .74
	mask(0,0,.41,radius*.61,radius*.61,1.74,radius*.14,NIGHT if blue else OXBLOOD,FE)
	box(0,0,1.71,radius*.247,radius*.247,.71,SKY if blue else FIRE,LIT,Vector3(0,0,45))
	for j in sides:
		push(Vector3.ZERO,Vector3(0,0,360.*j/sides))
		for i in 5:
			var rear:=Vector3(0,radius*radii[i],length*depths[i])
			var front:=Vector3(0,radius*radii[i+1],length*depths[i+1])
			var chord:=2.02*front.y*tan(PI/sides)+.06
			var middle:Vector3=rear.lerp(front,.5)
			var tilt:=-rad_to_deg(atan2(front.y-rear.y,front.z-rear.z))
			var span:=rear.distance_to(front)+.53
			box(0,middle.y,middle.z,chord,gauge,span,GOLD if j%2 else BRASS,BR,Vector3(tilt,0,0))
			if i<4:
				var inset:=Vector3(0,-.52*gauge,0).rotated(Vector3.RIGHT,deg_to_rad(tilt))
				box(0,middle.y+inset.y,middle.z+inset.z,chord*.964,.41,span-.27,lining[i],CUT if i<3 else BR,Vector3(tilt,0,0))
		box(0,radius,length,2.*radius*tan(PI/sides)+.06,gauge*1.27,gauge*1.51,HONEY if j%2 else GILT,BR)
		pop()
	if main:
		ring(0,0,length*.19,radius*.32,1.66,1.91,OXBLOOD,BR,12)
		tip(Vector3(0,0,length+.71))

func _snowflake(x:float,y:float,z:float,r:float)->void:
	push(Vector3(x,y,z))
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,60*i))
		box(0,.47*r,0,.19*r,r,.21*r,MILK,GLAZE)
		for s in SIDES:box(s*.12*r,.67*r,0,.147*r,.44*r,.211*r,ICE,GLAZE,Vector3(0,0,-s*39.))
		pop()
	box(0,0,.11*r,.73*r,.73*r,.28*r,SKY,CUT,Vector3(0,0,45))
	pop()

func _ice_spire(origin:Vector3,height:float,tint:Color,tilt:float)->void:
	push(origin,Vector3(0,0,tilt))
	mask(0,height*.4,0,2.74,height*.8,2.91,1.01,tint,CUT)
	box(-.63,height*.49,1.24,.76,height*.71,.71,ICE,GLAZE)
	box(0,height*.84,0,1.84,height*.21,1.8,ICE,CUT)
	box(0,height*.97,0,.81,height*.11,.88,MILK,EYE)
	pop()

func _harp() -> void:
	var tint:=_choice(SKY,Color("d29bff"),MINT)
	var sapphire:=_choice(BLUE,Color("7738ae"),Color("036687"))
	var rim:=_choice(GILT,IVORY,HONEY)
	# Open frost arch on four ice feet. A single blue pillar takes the
	# load of the neck. The far end curls back into a hanging ice charm.
	joint(J.BASE)
	for s in SIDES:
		box(s*10.,3.71,0,8.,7.17,14.,sapphire,GLAZE)
		slab(s*10.,1.,0,11.,2.,17.,2.11,HAZE,GLAZE)
		for k in SIDES:
			_ice_spire(Vector3(12.*s,1.,6.*k),7.+rank*1.34,tint,-s*22.)
			_ice_spire(Vector3(9.*s,.41,7.*k),6.17,tint,s*13.)
		for j in 5:
			var y:=7.-.21*j*j
			box(s*(j*2.+1.),y,0,2.17,2.87,14.37,HAZE,GLAZE)
			box(s*(j*2.+1.),y-1.46,7.37,2.17,1.41,1.34,ICE,CUT)
	slab(0,8.91,0,29.,2.31,15.37,3.,rim,BR)
	slab(0,10.31,0,30.,1.47,16.,3.,ICE,GLAZE)
	_snowflake(0,8.,8.47,4.71)
	joint(J.BODY)
	box(-11.,23.,0,5.61,25.17,5.61,sapphire,GLAZE)
	for i in 3:box(-12.84+i*1.87,23.,2.84,1.21,24.,.71,DENIM if i%2 else sapphire,CUT)
	for y in [12.,18.,35.]:
		slab(-11.,y,0,7.,1.51,7.,1.44,rim,BR)
		_stud(-11.,y,3.71,1.84,rim)
	var last:=Vector3(-11.,14.,3.14)
	for i in range(1,22):
		var a:=i*.53
		var point:=Vector3(-11.+3.37*sin(a),14.+i*.98,3.37*cos(a))
		link(last,point,1.34,1.21,ICE,GLAZE)
		last=point
	# The gold feather vanes echo the curves of the swan neck.
	for j in range(2+mini(rank,3)):
		var a:=Vector3(-12.,13.41+j*3.41,-.71)
		var b:=a+Vector3(-3.41-j*.81,2.14,-.71)
		var c:=b+Vector3(-2.71,4.61+j*.91,0)
		strip([a,b,c],2.74,2.47,tint,CUT,.57)
		link(b+Vector3.BACK*1.21,c+Vector3.BACK*.71,.77,.77,rim,BR)
		_stud(a.x,a.y,a.z+4.11,1.97,rim)
	# Swan head, curled neck, swept crest and the ice-blue crown.
	var neck:Array[Vector3]=[Vector3(-11,35,0),Vector3(-10,39,0),Vector3(-5,43,0),Vector3(-4,46,0),Vector3(-6,49,0),Vector3(-10,50,0),Vector3(-14,48,0)]
	strip(neck,5.61,5.61,HAZE,GLAZE,.71)
	for i in range(1,neck.size()):
		link(neck[i-1]+Vector3(-.84,.77,2.11),neck[i]+Vector3(-.84,.77,2.11),2.31,1.38,ICE,GLAZE)
	mask(-14.,47.81,0,7.17,5.17,5.31,1.21,MILK,GLAZE)
	for s in SIDES:
		box(-15.,47.77,s*2.47,1.47,1.51,.94,sapphire,CUT,Vector3(0,0,45))
		box(-13.61,50.83,s*1.81,4.76,1.17,1.76,GILT,BR,Vector3(0,0,11))
	link(Vector3(-16,47,0),Vector3(-20,43,0),2.04,1.74,rim,BR)
	box(-14.,52.17,0,2.91,2.91,2.94,sapphire,CUT,Vector3(0,0,45))
	for j in range(2+rank):
		joint(J.VINE_SWAY,Vector3(-10.+j*1.73,50.-.74*j,0))
		_ice_spire(Vector3(-10.+j*1.73,50.-.74*j,0),6.7+rank*.51,tint,-24.-j*11.)
	# The staircase bridge sets both ends of each vibrating string.
	var n:=8+rank
	for i in n:
		var u:=float(i)/(n-1)
		var x:=-7.71+20.31*u
		var y:=42.74-6.41*u-1.61*sin(u*PI)
		var low:=13.+u*u*17.37
		joint(J.BODY)
		box(x,y,0,2.87,4.11,4.11,HAZE,GLAZE)
		box(x,y+.74,1.81,2.87,1.64,1.21,ICE,GLAZE)
		box(x,y-2.41,0,1.71,1.36,2.44,rim,BR)
		mask(x,low-1.,0,3.11,4.71,5.,1.21,IVORY,GLAZE)
		box(x,low-2.31,2.71,1.21,1.24,.71,sapphire,CUT,Vector3(0,0,45))
		if i%2==1:
			box(x,y+2.44,0,1.17,2.47,1.4,rim,BR)
			box(x,y+4.,0,1.66,1.67,1.66,tint,CUT,Vector3(0,0,45))
		joint(J.MUSIC_STRING,Vector3(x,(y+low)*.5,0))
		for j in 6:box(x,low+(j+.5)*(y-low-2.)/6.,0,.46,(y-low-2.)/6.+.04,.47,rim,BR)
	joint(J.BODY)
	strip([Vector3(-12,11,0),Vector3(0,12,0),Vector3(6,15,0),Vector3(12,25,0),Vector3(16,36,0),Vector3(19,38,0),Vector3(18,41,0),Vector3(15,41,0),Vector3(14,39,0)],2.87,3.47,HAZE,GLAZE,.77)
	strip([Vector3(-7,11,3),Vector3(2,12,3),Vector3(8,17,3),Vector3(12,16,3),Vector3(13,14,3),Vector3(11,13,3)],2.67,2.41,ICE,GLAZE,.64)
	joint(J.PENDULUM,Vector3(18.,39.,0))
	box(18.,34.71,0,.61,8.54,.61,rim,BR)
	_snowflake(18.,29.84,0,2.87)
	joint(J.HARP_PICK,Vector3(.5,25.,2.41))
	box(.5,25.,2.41,2.74,2.74,1.41,tint,CUT,Vector3(0,0,45))
	joint(J.SPELL_BALL,Vector3(-11.,35.,3.41))
	_gem(Vector3(-11.,35.,3.41),2.71,sapphire)
	tip(Vector3(-11.,35.,5.91))
	for s in SIDES:
		if rank>=2:
			joint(J.COWL,Vector3(11.*s,11.,-4.))
			for j in rank-1:_ice_spire(Vector3(s*(10.+1.27*j),10.,-4.),12.71+j*3.47,tint,-s*(18.+j*17.))
	if path==1:
		joint(J.MAGIC_ORBIT,Vector3(0,28.,0))
		for i in 3:
			push(Vector3(0,28.,0),Vector3(0,120.*i,0))
			_snowflake(0,0,14.,3.17)
			pop()
	if path==2:
		joint(J.PRISM_LENS,Vector3(0,28.,-5.))
		ring(0,28.,-5.,18.,1.21,1.26,tint,CUT,16)
		for j in 6:
			push(Vector3(0,28.,-5.),Vector3(0,0,60.*j))
			_ice_spire(Vector3(0,17.,0),6.14,tint,0.)
			pop()

func _lightning(at:Vector3,s:float,tint:Color)->void:
	push(at)
	strip([Vector3(-.47*s,s,0),Vector3(-.94*s,-.04*s,0),Vector3(.67*s,.17*s,0),Vector3(.11*s,-s,0)],.34*s,.41*s,tint,LIT,.61)
	pop()

func _guitar() -> void:
	var coat:=_choice(Color("d20e3b"),Color("098eab"),Color("7821bc"))
	var trim:=_choice(RUBY,SEA,Color("48156c"))
	var glow:=_choice(SKY,MINT,BLUSH)
	# Paired cabinets bolt directly to the earthed amplifier chassis.
	joint(J.BASE)
	slab(0,3.37,0,33.,6.41,20.,2.,GUN,FE)
	slab(0,6.74,0,34.,1.61,21.,2.,SLATE,FE)
	mask(0,3.94,10.54,9.14,7.,2.37,2.11,STEEL,FE)
	mask(0,3.94,11.34,7.71,5.67,1.31,1.67,JET,FE)
	_lightning(Vector3(.47,4.11,12.31),2.11,GILT)
	for s in SIDES:
		for k in SIDES:
			box(s*14.71,3.71,k*8.61,3.74,7.37,3.77,BLUE_STEEL,FE)
			box(s*14.71,7.11,k*8.61,4.,1.37,4.,STEEL,FE)
			box(s*14.71,8.61,k*8.61,2.57,2.57,2.57,TITAN,FE,Vector3(0,0,45))
		mask(8.51*s,3.24,10.,7.81,5.51,1.21,.81,JET,FE)
		for k in range(-1,2):box(8.51*s,3.47+k*1.37,10.61,5.77,.66,.47,glow,CUT)
		joint(J.BODY)
		push(Vector3(s*6.17,13.47,0))
		mask(0,0,0,12.21,12.14,15.61,1.07,JET,FE)
		push(Vector3(0,0,-7.81),Vector3(0,180,0))
		mask(0,0,.17,10.51,10.71,1.,.94,BLUE_STEEL,FE)
		box(0,1.87,.77,7.17,4.91,.67,JET,FE)
		for i in 4:box(0,.17+1.17*i,1.11,7.74,.54,.71,TITAN,FE,Vector3(-19,0,0))
		for k in SIDES:
			for j in SIDES:_rivet(k*4.44,j*4.27,.87,1.,CHROME)
		ring(0,-2.71,1.,1.54,.77,1.47,CHROME,FE)
		box(0,-2.71,1.74,2.11,2.11,2.47,coat,ENAMEL)
		box(2.71,-2.71,.87,1.,1.,.61,glow,CUT)
		cable([Vector3(0,-2.71,2.71),Vector3(0,-3.47,4.61),Vector3(s*2,-6,5),Vector3(s*4,-7,3),Vector3(s*4,-7,0)],.91,JET,coat)
		pop()
		for k in SIDES:
			box(k*5.44,0,7.94,1.11,11.74,1.41,STEEL,FE)
			box(0,k*5.54,7.94,11.,1.,1.41,STEEL,FE)
			for j in SIDES:box(k*4.87,j*4.87,8.67,1.54,1.54,1.11,TITAN,FE)
		joint(J.SOUND_CONE)
		ring(0,0,7.81,4.17,.86,1.8,SLATE,FE,12)
		ring(0,0,8.51,3.24,.84,.97,glow,CUT,12)
		mask(0,0,8.47,4.61,4.61,1.47,1.14,GUN,FE)
		mask(0,0,9.11,3.,3.,1.37,.94,SOOT,FE)
		pop()
		joint(J.BODY)
		box(s*13.51,14.47,-.77,4.,13.64,8.,GUN,FE)
		box(s*13.51,21.44,-.77,3.77,7.41,4.,BLUE,CUT)
		for y in [18.,24.71]:slab(s*13.51,y,-.77,5.47,1.21,5.47,1.11,TITAN,FE)
		if rank>=2:
			for i in range(mini(rank,3)+1):
				var h:=5.41+i*2.11
				box(s*(14.41+i*1.41),20.71-h*.31,2.71,1.71,h,2.11,JET,FE)
				box(s*(14.41+i*1.41),20.71-h*.31,3.81,1.17,h-.71,.71,glow if i%2 else coat,CUT)
		_lightning(Vector3(s*13.51,21.41,1.34),2.41,glow)
		cable([Vector3(s*13,25,0),Vector3(s*17,24,0),Vector3(s*18,19,1),Vector3(s*16,17,2),Vector3(s*16,12,0)],.91,JET,coat)
		joint(J.BASE)
	joint(J.BODY)
	mask(0,21.3,0,21.71,4.41,13.,1.,BLUE_STEEL,FE)
	box(0,21.31,6.64,19.,3.11,1.,JET,FE)
	for i in 4:
		box(-8.+1.44*i,21.31,7.13,.81,1.81,.51,TITAN,FE)
		box(1.71+2.17*i,21.37,7.41,1.34,1.34,1.11,CHROME,FE,Vector3(0,0,45))
	for s in SIDES:box(9.*s,21.17,7.41,.77,.94,.61,SPINEL,LIT)
	slab(0,25.,0,11.37,5.,9.,2.17,COBALT,CUT)
	for y in [23.7,26.91]:slab(0,y,0,13.,1.37,11.,2.51,TITAN,FE)
	# Serrated red V body, floating bridge and a lever above the volume knobs.
	push(Vector3(-4.,34.,.71),Vector3(0,0,-46.))
	joint(J.STRUM)
	mask(0,0,0,13.,15.,5.,3.17,trim,ENAMEL)
	push(Vector3(0,0,-2.61),Vector3(0,180,0))
	mask(0,0,.21,7.,10.11,.91,1.14,JET,FE)
	_lightning(Vector3(0,0,.91),3.14,glow)
	for k in SIDES:
		for j in SIDES:_rivet(k*2.47,j*3.77,.87,1.11,CHROME)
	pop()
	for s in SIDES:
		for j in 6:
			var x:float=s*(4.51+j*1.77)
			var h:=13.47-1.94*j
			box(x,-3.4-j*.93,0,2.14,h,5.07,trim,ENAMEL)
			box(x,-3.4-j*.93,2.46,2.14,h-.67,1.,coat,ENAMEL)
			box(s*(5.41+j*.94),1.+j*1.41,0,5.7-j*.84,2.44,4.94,coat,ENAMEL)
		# The two lightning tips are part of the moving guitar.
		strip([Vector3(s*7.71,-5.41,0),Vector3(s*14.11,-8.11,0),Vector3(s*17.91,-11.11,0)],
			4.31,3.91,coat,ENAMEL,.27)
		link(Vector3(s*10.,-6.11,2.21),Vector3(s*16.41,-9.71,.71),1.31,1.17,GILT,BR)
		if rank>=2:
			strip([Vector3(s*7.31,4.31,0),Vector3(s*11.11,7.31,0),
				Vector3(s*(11.71+rank),9.11+rank,0)],3.11,2.71,coat,ENAMEL,.41)
		strip([Vector3(s*3,-3,3),Vector3(s*8,-6,3),Vector3(s*7,-4,3),Vector3(s*11,-7,3)],.77,.79,GILT,LIT)
	box(0,-.61,2.67,6.,14.,1.11,JET,FE)
	for i in 3:
		box(-3.11+i*3.17,-4.51,3.74,1.31,1.31,1.27,CHROME,FE,Vector3(0,0,45))
	strip([Vector3(3,-5,4),Vector3(6,-5,5),Vector3(8,-1,5)],.71,.71,TITAN,FE)
	for j in 2:
		var n:=1.+j*3.
		box(0,n,3.47,6.,2.47,1.,GUN,FE)
		box(0,n,4.11,5.71,1.81,.64,IVORY,GLAZE)
	for j in (2 if path==1 else 1):
		var x:=float(j)*-6.
		box(x,13.,0,4.74,24.,3.61,WALNUT)
		box(x,14.,1.94,4.71,21.,1.41,JET,FE)
		for i in 10:box(x,6.+i*1.84,2.91,4.81,.37,.64,IVORY,BR)
		for i in 4:box(x+(i-1.5)*.94,11.,3.77,.31,29.,.47,CHROME if i%2 else MILK,FE)
		for i in 5:
			box(x+i*.48,24.+i*1.84,0,7.46-i*1.31,2.,4.,coat,ENAMEL)
			if i<4:
				box(x+i*.48-2.76,24.+i*1.84,0,3.31,1.07,1.34,TITAN,FE)
				box(x+i*.48-3.97,24.+i*1.84,0,1.,1.37,1.81,CHROME,BR)
		# The pickup remains close to its hinge while the headstock rocks.
		box(x*.41,4.,4.51,1.71,1.34,.47,glow,CUT)
		tip(Vector3(x*.41,4.,4.81))
	pop()
	if rank>=2:
		for s in SIDES:
			joint(J.COWL,Vector3(s*11.,22.,-5.))
			strip([Vector3(s*11,22,-5),Vector3(s*16,31,-5),Vector3(s*12,30,-5),Vector3(s*18,38,-5)],2.17,1.71,coat,ENAMEL,.47)
			if rank>=3:
				_lightning(Vector3(s*15.,32.,-4.),4.71,glow)
	if path==2:
		joint(J.PRISM_LENS,Vector3(0,36.,-6.))
		for k in 10:
			push(Vector3(0,36.,-6.),Vector3(0,0,36.*k))
			box(0,15.,0,8.71,1.57,1.64,trim,ENAMEL)
			box(0,15.,.71,8.61,.86,.66,glow,CUT)
			if k%2==0:box(0,17.77,0,2.11,4.61,2.14,TITAN,FE)
			pop()

func _bud(p:Vector3,scale:float,tint:Color)->void:
	push(p)
	for j in 5:
		var a:=TAU*j/5.
		box(sin(a)*scale,cos(a)*scale,0,1.56*scale,scale,2.*scale,tint,ENAMEL,Vector3(0,0,-rad_to_deg(a)))
	box(0,0,.79*scale,1.44*scale,1.47*scale,scale,PIANO)
	box(0,.31*scale,1.21*scale,.67*scale,.74*scale,.54*scale,BLUSH)
	for s in SIDES:box(s*1.54*scale,-.61*scale,0,scale,2.34*scale,scale,REED,ENAMEL,Vector3(0,0,-39*s))
	pop()

func _flower_horn(r:float,rose:Color,tone:Color)->void:
	ring(0,0,.51,r*.31,1.74,4.47,BRASS,BR)
	mask(0,0,.21,r*.51,r*.51,1.44,r*.11,OXBLOOD)
	var layers:=[OXBLOOD,rose,PIANO if path!=2 else DENIM,VERMILION if path!=2 else tone,tone]
	# The alternating lips form a scalloped, six-lobed blossom.
	for j in 18:
		push(Vector3.ZERO,Vector3(0,0,20.*j))
		var open:=j%3==0
		var last:=Vector3(0,r*.24,1.44)
		for i in 5:
			var u:=(i+1.)/5.
			var point:=Vector3(0,r*(.24+.71*u*u+.14*u),1.4+10.81*u)
			if i==4 and not open:point.y-=r*.19
			var mid:=point.lerp(last,.5)
			var angle:=-rad_to_deg(atan2(point.y-last.y,point.z-last.z))
			box(0,mid.y,mid.z,point.y*.366,1.17,point.distance_to(last)+.57,layers[i],BR,Vector3(angle,0,0))
			if not open and j%3==1:link(last+Vector3(0,0,.74),point+Vector3(0,0,.74),.71,1.11,GILT,BR)
			if open and i==3:
				for s in SIDES:
					strip([point+Vector3(0,0,.47),point+Vector3(1.71*s,-.81,.91),
						point+Vector3(2.41*s,.91,1.74)],.67,.87,BUTTER,BR,.77)
			last=point
		box(0,last.y,last.z,last.y*.39,1.14,1.71,HONEY,BR)
		if open:
			for s in SIDES:box(s*last.y*.17,last.y-r*.067,last.z+.11,last.y*.09,r*.143,1.47,GILT,BR)
		if open:
			if rank>=2:
				box(0,last.y+.47,last.z,2.71,2.71,2.11,tone,ENAMEL,Vector3(0,0,45))
				_stud(0,last.y+.47,last.z+1.11,1.41)
			for s in SIDES:box(.84*s,r*.777,11.71,.71,2.74,.86,GILT,BR,Vector3(0,0,-31*s))
		pop()
	tip(Vector3(0,0,12.44))

func _gramophone() -> void:
	var tone:=_choice(GOLD,Color("ff8728"),Color("50b4dc"))
	var rose:=_choice(RUBY,SPINEL,Color("3a89e0"))
	# The whole phonograph turns on a brass race above four claw feet.
	joint(J.BASE)
	for s in SIDES:
		for k in SIDES:
			link(Vector3(10.*s,5.,8.*k),Vector3(12.*s,1.31,10.*k),3.,3.,BRASS,BR)
			for j in range(-1,2):box(12.*s+1.21*j,1.11,10.61*k,1.34,2.11,3.17,GOLD,BR)
	slab(0,4.81,0,28.,2.61,22.,2.14,OXBLOOD)
	joint(J.BODY)
	slab(0,12.31,0,26.,12.37,20.,1.37,WALNUT)
	push(Vector3(0,12.31,-10.),Vector3(0,180,0))
	mask(0,0,.17,20.,8.71,.81,1.47,BRASS,BR)
	mask(0,0,.47,18.71,7.71,.74,1.11,OXBLOOD)
	for s in SIDES:
		push(Vector3(s*4.14,0,1.21),Vector3(0,0,22.5*s))
		joint(J.PRISM_LENS)
		ring(0,0,0,3.,.91,.87,tone,BR)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,0,45.*i))
			box(0,0,0,.61,6.,.84,GOLD,BR)
			for k in SIDES:box(0,3.51*k,0,1.11,.91,1.07,GILT,BR)
			pop()
		_stud(0,0,.47,2.14,GILT)
		pop()
	pop()
	joint(J.BODY)
	for y in [6.67,18.14]:
		slab(0,y,0,28.41,2.17,22.47,1.77,WOOD)
		slab(0,y+.81,0,28.47,.81,22.51,1.71,BRASS,BR)
	for s in SIDES:
		for k in SIDES:
			box(12.*s,12.,9.*k,2.14,12.,2.41,GOLD,BR)
			for y in [6.47,18.34]:box(12.*s,y,9.*k,3.77,2.17,3.77,GILT,BR)
		strip([Vector3(0,8,10.34),Vector3(s*6,8,10.34),Vector3(s*9,11,10.34),Vector3(s*9,15,10.34),Vector3(s*7,16,10.34),Vector3(0,16,10.34)],.74,.74,BRASS,BR)
		strip([Vector3(0,8,11),Vector3(s*2,11,11),Vector3(s*6,12,11),Vector3(s*5,14,11)],.86,.86,GILT,BR,.61)
		for i in 3:box(s*(.47+i*.97),13.-i*.14,10.84,.77,4.-i*.71,.82,GILT,BR,Vector3(0,0,-s*(9.+18.*i)))
		strip([Vector3(s*11,17,11),Vector3(s*9,15,11),Vector3(s*10,11,11),Vector3(s*8,9,11)],.77,.77,REED)
		_bud(Vector3(s*10.71,17.47,11.11),1.54,rose)
		if rank>=2:_bud(Vector3(s*9.,10.,11.17),1.27,rose)
		if rank>=3:_bud(Vector3(s*11.,19.,-9.44),1.77,rose)
	joint(J.WIND_KEY,Vector3(-13.,12.,0))
	strip([Vector3(-13,12,0),Vector3(-17,12,0),Vector3(-17,8,0),Vector3(-20,8,0)],1.14,1.14,GILT,BR)
	box(-20.,8.,0,4.17,2.41,2.41,OXBLOOD)
	joint(J.BODY)
	for s in SIDES:
		if rank>=2:
			strip([Vector3(s*13,16,-5),Vector3(s*14,12,-2),Vector3(s*14,14,3),Vector3(s*13,17,7)],1.,1.,REED)
			_bud(Vector3(s*14.,14.,3.),1.43,rose)
		if rank>=3:
			strip([Vector3(s*12,7,-3),Vector3(s*16,13,-2),Vector3(s*16,21,-6),Vector3(s*14,24,-7)],1.11,1.11,REED)
			_bud(Vector3(s*14.,24.,-7.),2.71,rose)
	push(Vector3(0,20.,1.44))
	joint(J.TURNTABLE)
	slab(0,-.34,0,22.14,1.91,22.14,5.41,GOLD,BR)
	slab(0,.84,0,21.74,1.07,21.74,5.11,JET,FE)
	push(Vector3.ZERO,Vector3(-90,0,0))
	for i in 3:ring(0,0,1.31,9.61-i*2.07,.54,.26,GUN,FE,16)
	pop()
	slab(0,1.47,0,7.77,.56,7.77,1.91,PIANO)
	box(0,2.07,2.31,3.11,.41,.97,MILK)
	box(0,2.11,0,1.34,1.74,1.34,TITAN,FE)
	pop()
	# A single bent tone arm feeds the flower and follows the groove.
	joint(J.BODY)
	box(10.,22.,-7.,3.17,6.,3.17,BRONZE,BR)
	joint(J.CONDUCTOR,Vector3(10.,25.,-7.))
	strip([Vector3(10,25,-7),Vector3(9,25,1),Vector3(4,25,5),Vector3(4,23,5)],1.44,1.44,GOLD,BR)
	_gem(Vector3(4.,23.61,5.),1.47,DENIM)
	joint(J.BODY)
	strip([Vector3(9,17,-8),Vector3(12,23,-8),Vector3(13,27,-8),Vector3(11,31,-8),Vector3(7,33,-8),Vector3(3,35,-8)],3.17,3.17,GOLD,BR)
	for j in 3:box(12.41-j*1.57,27.71+j*2.14,-8.,4.14,1.11,4.11,BRASS,BR,Vector3(0,0,j*24.))
	push(Vector3(3.,35.,-8.),Vector3(-28,-16,8))
	joint(J.TRUNNION)
	_flower_horn(10.64+rank*1.06,rose,tone)
	pop()
	if path==1:
		joint(J.PRISM_LENS,Vector3(3.,37.,-11.))
		for j in 12:
			push(Vector3(3.,37.,-11.),Vector3(0,0,j*30.))
			mask(0,14.,0,5.11,12.,1.41,1.67,rose,ENAMEL)
			box(0,19.,.71,2.61,3.47,1.31,tone,BR)
			pop()
	elif path==2:
		for s in SIDES:
			push(Vector3(s*11.,21.,-2.),Vector3(-23.,s*21.,0))
			joint(J.TRUNNION)
			_horn(4.47,tone,HONEY,SKY)
			pop()

func _accordion() -> void:
	var coat:=_choice(PIANO,Color("69309d"),Color("006566"))
	var fold:=_choice(PATINA,Color("6b2467"),DENIM)
	var poison:=_choice(LIME,BLUSH,MINT)
	joint(J.BASE)
	slab(0,8.41,0,28.,11.,17.,1.77,WALNUT)
	slab(0,13.91,0,30.,2.14,19.,1.87,fold,ENAMEL)
	for s in SIDES:
		for k in SIDES:
			box(12.71*s,9.,7.61*k,2.,11.,2.,OXBLOOD)
			box(12.71*s,13.11,7.61*k,3.,2.14,3.07,GILT,BR)
			push(Vector3(9.71*s,5.71,8.91*k),Vector3(0,90.*(1.-k),0))
			joint(J.WHEEL)
			ring(0,0,0,4.94,1.34,2.14,BRASS,BR,10)
			for j in 4:box(0,0,0,.94,9.17,1.87,GILT,BR,Vector3(0,0,j*45))
			_stud(0,0,1.21,2.86,GILT)
			box(0,0,2.41,1.77,1.77,.91,MINT,CUT,Vector3(0,0,45))
			pop()
			joint(J.BASE)
		for j in 7:
			var y:=11.71+absf(j-3)*.71
			box((3.31+j*1.61)*s,y,9.31,1.74,2.47,1.27,coat)
			box((3.31+j*1.61)*s,y-1.34,9.31,1.7,1.11,1.31,MILK,GLAZE)
		joint(J.PENDULUM,Vector3(s*14.,13.,9.74))
		box(s*14.,10.,9.74,.71,6.,.71,BRASS,BR)
		box(s*14.,7.11,9.74,1.41,2.47,1.41,coat)
		joint(J.BASE)
	mask(0,8.71,9.77,7.27,11.77,1.41,1.64,coat)
	_note(Vector3(0,8.77,10.61),1.51,GILT)
	push(Vector3(0,8.41,-8.61),Vector3(0,180,0))
	mask(0,0,.24,7.17,8.81,1.11,1.31,BRASS,BR)
	mask(0,0,.84,6.,7.71,.77,1.17,coat,ENAMEL)
	_note(Vector3(0,0,1.61),1.31,GILT)
	pop()
	joint(J.BODY)
	mask(0,17.,0,12.,5.,11.,1.41,JET,FE)
	for s in SIDES:
		link(Vector3(7.*s,16.,3.),Vector3(3.*s,20.,3.),1.36,1.36,GILT,BR)
		_stud(6.*s,16.,4.,2.,GILT)
		box(11.47*s,17.11,6.,3.17,4.47,3.14,poison,CUT)
		for h in [15.,19.31]:slab(s*11.47,h,6.,4.11,1.21,4.11,1.,GILT,BR)
	# Hinged reed banks spread from one pin. Deep leather folds remain
	# joined at full extension, with ivory ridges set at regular intervals.
	var half:=2+mini(rank,3)
	for j in range(-half,half+1):
		var x:=j*1.14
		var u:=float(j)/half
		push(Vector3(x,20.,0),Vector3(0,0,-u*15.))
		joint(J.BELLOWS)
		box(0,10.,0,2.54,20.,10.31,JET)
		var shade:=fold if j%3!=0 else IVORY
		box(0,10.41,0,1.34,21.31,12.,shade,GLAZE)
		box(0,11.47,6.17,.84,18.71,.71,shade.lightened(.16))
		box(0,.44,6.,1.07,1.64,.84,BRASS,BR)
		pop()
	for s in SIDES:
		push(Vector3((half*1.14+3.74)*s,20.,0),Vector3(0,0,-s*15.))
		joint(J.BELLOWS)
		mask(0,10.,0,7.17,23.,14.,1.34,coat,ENAMEL)
		for k in SIDES:
			box(k*3.41,10.,6.71,1.11,20.91,1.21,GILT,BR)
			box(k*3.41,10.,7.31,.61,14.11,.41,OXBLOOD)
			for j in range(1+mini(rank,3)):
				_stud(k*3.41,3.41+j*4.31,7.71,1.41)
		if rank>=2:
			push(Vector3(s*3.41,18.,.31),Vector3(0,0,-s*21.))
			_pipe(Vector3.ZERO,5.11+rank*1.77,BRASS,GILT)
			pop()
		push(Vector3(0,10.,-7.),Vector3(0,180,0))
		strip([Vector3(0,-9.,0),Vector3(0,-5.,3.61),Vector3(0,5.,3.61),Vector3(0,9.,0)],2.71,1.11,OXBLOOD)
		for k in SIDES:
			box(0,k*8.61,.67,3.77,2.14,1.77,GOLD,BR)
			_rivet(0,k*8.61,1.61,1.21,GILT)
			box(k*1.54,-2.,3.67,.74,3.81,1.87,GILT,BR)
			box(0,-2.+k*1.54,3.67,3.41,.77,1.87,GILT,BR)
		for j in 3:box(0,.91+1.47*j,4.17,.81,.77,.47,BRASS,BR)
		pop()
		for y in [0.,20.61]:box(0,y,0,7.47,1.34,14.37,GILT,BR)
		if s<0.:
			push(Vector3(-3.51,9.81,0),Vector3(0,-90.,0))
			box(0,0,0,11.74,20.,4.,OXBLOOD)
			for j in 10:
				box(0,-8.44+j*1.87,2.,10.,1.77,2.87,MILK,GLAZE)
				if j%7 not in [2,6]:box(2.,-7.54+j*1.87,3.64,6.,.94,1.34,JET,BR)
			pop()
			mask(0,10.14,7.21,5.71,16.71,.87,1.47,GILT,BR)
			mask(0,10.14,7.66,4.67,15.47,.81,1.37,JET,FE)
			motif(["..x.",".x.x",".x.x",".xx.",".x..","xxx.","x.xx","xxx.","..x.",".xx."],Vector3(0,10.,8.17),1.01,.74,GILT,BR)
		else:
			for j in 5:
				for k in 2:_stud(k*2.71-1.37,3.44+j*3.24+k*1.11,7.41,1.64,MILK)
			push(Vector3(3.47,10.,0),Vector3(0,90,0))
			mask(0,0,.37,10.74,15.71,1.14,1.74,BRASS,BR)
			mask(0,0,.91,9.37,14.47,.74,1.51,JET,FE)
			for j in range(-3,4):box(0,j*1.77,1.31,8.-absf(j)*.74,.81,.94,IVORY,GLAZE)
			pop()
		pop()
	joint(J.SPELL_BALL,Vector3(0,19.91,7.31))
	_gem(Vector3(0,19.91,7.31),2.71,poison)
	tip(Vector3(0,19.91,10.07))
	# Feathered stop lever above the bass register.
	for s in (SIDES if path==1 else [-1.]):
		var x:float=(half*1.14+8.61)*s
		joint(J.PENDULUM,Vector3(x,40.,0))
		box(x,42.,0,2.31,4.,2.31,GILT,BR)
		for j in range(6+rank):
			var y:=44.41+sin(j*.37)*3.67
			box(x+s*j*1.27,y,0,1.61,5.-j*.37,2.14,IVORY if j>1 else coat,GLAZE,Vector3(0,0,s*14.))
	if rank>=2:
		for s in SIDES:
			for i in rank-1:
				_pipe(Vector3(s*(8.11+i*2.64),22.,-6.31),24.+i*3.37,BRASS,GILT,-s*(13.+i*6.))
	if path==2:
		for s in SIDES:
			push(Vector3(s*12.,39.,-1.41),Vector3(-29.,s*17.,0))
			joint(J.TRUNNION)
			_horn(5.17,fold,GILT,poison)
			pop()
