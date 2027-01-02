extends "res://units/wonder_rig.gd"
## The midnight theatre. Cards and disappearing rabbits, a pocket snowstorm,
## linked rings, a cut-glass kaleidoscope and thorny roses.
const VELVET := Color("b71d42")
const CAPE := Color("3a2453")
const JADE := Color("13687b")
const ICE_BLUE := Color("88e5ff")
const PLUSH_RED := Color("f73246")
const POPPY := Color("ff5284")
const SUITS := [
	[".xx.xx.","xxxxxxx","xxxxxxx",".xxxxx.","..xxx..","...x..."],
	["...x...","..xxx..",".xxxxx.","xxxxxxx",".xxxxx.","..xxx..","...x..."],
	["..xxx..","..xxx..",".xxxxx.","xxxxxxx","xx.x.xx","...x...","..xxx.."],
	["...x...","..xxx..",".xxxxx.","xxxxxxx","xx.x.xx","...x...","..xxx.."]
]

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt": _cards()
		"mortar": _hat()
		"frost": _snow()
		"arc": _hoops()
		"sun": _kaleidoscope()
		"bloom": _roses()

func _card(at: Vector3, scale: float, suit: int) -> void:
	var tint := VELVET if suit<=1 else SOOT
	push(at)
	mask(0,0,0,9.*scale,12.*scale,1.14,.91*scale,MILK,GLAZE)
	# Thin foil on the reverse, shared by the fan and the orbiting cards.
	var back:=_choice(VELVET,Color("721856"),JADE)
	box(0,0,-.61,7.91*scale,10.91*scale,.17,GILT,BR)
	box(0,0,-.71,7.17*scale,10.17*scale,.14,back,ENAMEL)
	for i in 4:
		box(0,0,-.81,2.17*scale,5.71*scale,.11,GOLD,BR,Vector3(0,0,i*45.))
	box(0,0,-.89,2.91*scale,2.91*scale,.11,back,ENAMEL,Vector3(0,0,45))
	box(0,0,-.97,1.34*scale,1.34*scale,.11,BUTTER,BR,Vector3(0,0,45))
	for s in SIDES:
		for k in SIDES:box(s*2.51*scale,k*3.94*scale,-.81,scale,scale,.14,GILT,BR,Vector3(0,0,45))
	motif(SUITS[suit],Vector3(0,0,.61),scale*.91,.41,tint)
	for s in SIDES:
		box(s*3.*scale,-4.61*s*scale,.71,scale,scale,.36,tint,BR,Vector3(0,0,45))
	pop()

func _cards() -> void:
	var lacquer:=_choice(VELVET,Color("652689"),JADE)
	var suit:int=[0,1,2,1,3][rank-1 if path==0 else 2+path]
	# A roulette wheel and chip racks on a bank of three kick pedals.
	joint(J.BASE)
	slab(0,4.81,0,33.,9.41,22.,2.17,SOOT,ENAMEL)
	slab(0,9.61,0,34.,1.44,23.,1.74,WALNUT)
	push(Vector3(0,4.81,-11.),Vector3(0,180,0))
	mask(0,0,.34,24.41,7.,1.14,1.11,GOLD,BR)
	mask(0,0,.87,23.14,5.91,.77,1.,lacquer,ENAMEL)
	for s in SIDES:
		_stud(s*9.,0,1.54,1.81,GILT)
		box(s*4.,0,2.,1.17,1.47,2.47,GOLD,BR)
	box(0,0,3.,9.41,1.34,1.47,GILT,BR)
	pop()
	for s in SIDES:
		for k in SIDES:
			box(s*14.64,5.,k*9.37,2.74,9.74,2.77,GOLD,BR)
			for h in [1.34,9.17]:box(s*14.64,h,k*9.37,4.11,2.67,4.11,GILT,BR)
		box(10.11*s,5.,11.31,6.41,9.,1.21,lacquer)
		for i in 5:
			var x:float=s*(7.81+i*1.11)
			box(x,5.,11.94,.81,7.,.47,lacquer.darkened(.19 if i%2 else .01))
			box(x,7.54+.54*absf(i-2),12.44,1.21,.77,.77,GILT,BR)
	for j in range(-1,2):
		box(3.27*j,4.14,12.31,1.74,1.91,1.,GOLD,BR)
		link(Vector3(3.27*j,4.14,12.31),Vector3(3.27*j,2.14,15.61),1.,1.,COPPER,BR)
		box(3.27*j,2.14,15.61,2.71,1.31,3.17,GILT,BR,Vector3(23.,0,0))
	joint(J.BODY)
	slab(0,11.,0,30.61,2.71,21.,2.41,WALNUT)
	push(Vector3(0,12.77,6.34),Vector3(-90,0,0))
	joint(J.TURNTABLE)
	ring(0,0,0,7.94,1.14,2.11,WOOD,BR,16)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,0,22.5*i))
		box(0,5.94,.47,2.41,2.77,1.11,SOOT if i%2 else VELVET)
		pop()
	ring(0,0,1.,7.77,.71,.74,GILT,BR,16)
	box(0,0,.14,8.,8.,1.,WALNUT)
	box(0,0,2.,1.34,1.34,4.74,GOLD,BR)
	box(0,0,3.54,4.41,.87,1.,GILT,BR)
	pop()
	for s in SIDES:
		joint(J.BODY)
		for i in 2:
			var paint:Color=([BLUE,RED] if s<0 else [SEA,VIOLET])[i]
			for j in range(2+i+mini(rank,3)):
				var x:float=s*(10.+3.41*i)
				var z:=8.34-3.94*i
				var y:=12.67+j*.81
				slab(x,y,z,4.11,.79,4.11,.97,paint)
				box(x,y,z+2.04,.87,.61,.31,MILK,GLAZE)
				box(x+s*2.,y,z,.31,.61,.87,MILK,GLAZE)
	# The cam-driven feed mouth ejects the attack card. The four backs
	# stand in separate depth planes, with the sleeve pinned at the hinge.
	joint(J.BODY)
	mask(0,20.,-3.41,20.,17.,12.34,2.11,SOOT,ENAMEL)
	push(Vector3(0,20.,-9.61),Vector3(0,180,0))
	mask(0,0,.14,17.,13.71,1.,1.41,GOLD,BR)
	mask(0,0,.71,15.77,12.61,.91,1.47,lacquer,ENAMEL)
	mask(0,3.34,1.34,11.,3.41,1.21,.87,CHROME,FE)
	box(0,3.34,1.97,8.74,1.14,.47,SOOT,FE)
	for s in SIDES:
		box(-8.,s*3.77,1.,2.17,3.14,1.74,GILT,BR)
		_rivet(6.71,s*4.77,1.31,1.14,GILT)
	ring(0,-2.,1.31,3.17,.74,1.31,GOLD,BR)
	motif(SUITS[suit],Vector3(0,-2.,1.64),.64,.81,GILT,BR)
	pop()
	mask(0,24.47,1.77,20.31,10.41,3.21,2.71,lacquer,ENAMEL)
	mask(0,24.41,3.34,18.47,7.77,2.44,2.41,WALNUT)
	motif(SUITS[suit],Vector3(0,26.77,4.61),.89,.91,GILT,BR)
	motif(SUITS[suit],Vector3(0,26.77,5.24),.74,.81,lacquer,CUT)
	mask(0,20.11,4.41,15.17,6.31,3.,1.41,GILT,BR)
	mask(0,20.11,6.,13.91,5.44,1.,1.11,SOOT,FE)
	for s in SIDES:
		joint(J.BODY)
		box(8.14*s,20.71,5.,1.87,7.31,4.17,lacquer)
		for y in [17.41,24.17]:box(8.14*s,y,5.,3.11,2.11,4.71,GILT,BR)
		mask(s*12.31,18.31,-2.61,8.47,11.71,9.67,1.21,WALNUT)
		box(s*12.47,23.,-2.61,9.,1.37,10.61,GOLD,BR)
		for i in range(3+rank):
			box(s*12.47,24.+i*.71,-2.61,7.37,.61,9.,IVORY,GLAZE)
		box(s*12.47,23.81+(3+rank)*.71,-2.61,6.,.41,8.,lacquer)
		box(s*12.47,24.14+(3+rank)*.71,-2.61,2.,.41,2.,GILT,BR,Vector3(0,45,0))
		push(Vector3(s*16.31,18.,-3.),Vector3(0,s*90.,0))
		joint(J.WIND_KEY)
		ring(0,0,0,3.,.91,1.74,GOLD,BR)
		for i in 3:box(0,0,0,.84,6.,1.34,COPPER,BR,Vector3(0,0,60*i))
		pop()
	joint(J.BODY)
	# Rolling shutter and ornamental arch above the dealing slot.
	for s in SIDES:
		strip([Vector3(8.41*s,21.,4.11),Vector3(6.41*s,25.41,4.11),Vector3(0,27.41,4.11)],
			2.71,3.11,SOOT,FE)
		strip([Vector3(8.41*s,21.,5.71),Vector3(6.41*s,25.41,5.71),Vector3(0,27.41,5.71)],
			.94,1.11,GILT,BR)
		for j in range(1+mini(rank,3)):
			box(s*(8.11+j*1.41),24.71+j*.87,3.11,1.47,3.11,1.71,lacquer)
	motif([".xx.xx.","xxxxxxx","xxxxxxx",".xxxxx.","..xxx..","...x..."],Vector3(0,25.91,6.41),.84,1.31,RUBY,ENAMEL)
	joint(J.WIND_KEY,Vector3(0,21.17,6.34))
	for i in range(-3,4):
		var tint:=IVORY if i%2==0 else (lacquer if absi(i)==1 else SOOT)
		for j in 2:box(i*1.71,21.17,6.34,1.74,2.77,2.77,tint,BR,Vector3(45*j,0,0))
	for x in ([-3.,3.] if path==1 else [0.]):
		push(Vector3(x,18.67,9.11),Vector3(-73.,0,0))
		joint(J.LANCER)
		_card(Vector3.ZERO,.69 if path==1 else .94,suit)
		tip(Vector3(0,-5.74,0))
		pop()
	var n:=5 if path==1 else (3 if path==2 else 2+mini(rank,2))
	for i in n:
		var x:=i-(n-1)*.5
		var a:=x*(27. if path!=2 else 38.)
		var size:=1.04+rank*.137 if path!=2 else 1.91
		push(Vector3(x*2.17,25.31,-1.91+x*2.11),Vector3(0,0,-a))
		joint(J.SPELL_FAN)
		_card(Vector3(0,11.74,0),size,[2,0,3,1,0][i] if path!=2 else 3)
		for k in SIDES:
			box(k*3.91*size,11.74,.67,.31,10.74*size,.24,GOLD,BR)
			box(0,11.74+k*5.41*size,.67,7.81*size,.31,.24,GOLD,BR)
		box(0,4.,1.24,2.31,6.14,1.91,GOLD,BR)
		pop()
	if rank>=2:
		for s in SIDES:
			joint(J.PENDULUM,Vector3(16.*s,24.,0))
			box(s*17.47,22.,0,.81,5.41,.81,GILT,BR)
			_star(Vector3(s*17.47,19.41,0),.64,lacquer)
			if rank>=3:
				push(Vector3(s*17.41,12.,0),Vector3(0,s*90.,0))
				joint(J.WIND_KEY)
				ring(0,0,0,4.11,1.11,2.41,GOLD,BR)
				for k in 4:box(0,0,0,1.,7.31,1.,lacquer,ENAMEL,Vector3(0,0,k*45.))
				pop()
	if path==2:
		joint(J.PRISM_LENS,Vector3(0,32.,-5.))
		ring(0,32.,-5.,16.71,1.17,1.37,MINT,CUT,16)

func _hat() -> void:
	var band:=_choice(PLUSH_RED,Color("ee5f24"),VIOLET)
	var silk:=_choice(SOOT,CAPE,NIGHT)
	# Velvet stage trunk, with two silver clasps and a propped-open lid.
	joint(J.BASE)
	slab(0,7.,0,26.,13.61,20.41,1.41,SOOT,ENAMEL)
	push(Vector3(0,7.,-10.31),Vector3(0,180,0))
	for s in SIDES:
		box(s*7.,0,.34,3.17,12.,.94,WALNUT)
		for k in SIDES:_stud(s*7.,k*3.67,1.,1.67,GILT)
		box(s*7.,5.71,.31,5.41,2.41,2.31,GOLD,BR)
		box(s*7.,5.71,.47,2.87,2.71,2.71,GILT,BR)
	mask(0,0,.31,6.11,6.67,1.,1.41,GOLD,BR)
	box(0,.71,.94,2.41,2.41,.47,SOOT,FE,Vector3(0,0,45))
	box(0,-1.34,.94,1.21,2.,.54,SOOT,FE)
	pop()
	for y in [1.54,12.74]:slab(0,y,0,27.,1.31,21.,1.71,GOLD,BR)
	for s in SIDES:
		for k in SIDES:
			box(11.71*s,7.,9.*k,2.44,13.91,2.41,WALNUT)
			for y in [1.61,12.67]:box(11.71*s,y,9.*k,4.,3.11,4.11,GILT,BR)
		for j in 8:
			var y:=8.67+absf(j-3.5)*1.11
			box(s*(1.21+1.36*j),.5*(14.+y),10.81,1.51,15.-y,1.74,VELVET if j%2 else RUBY)
			box(s*(1.21+1.36*j),y,11.11,1.47,.86,1.,GOLD,BR)
		for j in 5:
			var h:=8.+j*1.54
			box(s*(13.34+.24*j),14.61-h*.5,-7.61+j*2.51,2.44,h,2.71,RUBY if j%2 else VELVET)
			box(s*(13.34+.24*j),14.61-h,-7.61+j*2.51,2.71,1.31,2.81,GOLD,BR)
		box(7.*s,12.,12.,3.,2.91,2.,STEEL,FE)
		box(7.*s,12.,13.,1.46,1.64,.71,CHROME,FE)
	_star(Vector3(0,9.14,12.71),.94,GILT)
	joint(J.BODY)
	push(Vector3(0,13.,-8.),Vector3(-27.,0,0))
	mask(0,7.,0,24.,15.,3.,1.14,WOOD)
	push(Vector3(0,7.,-1.51),Vector3(0,180,0))
	mask(0,0,.31,21.71,13.31,1.,1.47,VELVET,ENAMEL)
	for s in SIDES:
		box(7.*s,-3.47,.94,3.17,7.71,1.31,GOLD,BR)
		_stud(7.*s,-1.,1.87,1.67,GILT)
		_stud(7.*s,4.14,1.,2.17,GILT)
	_star(Vector3(0,.71,1.21),1.17,GILT)
	pop()
	mask(0,7.,1.61,21.,12.77,1.51,1.24,RUBY)
	for s in SIDES:box(s*11.,13.71,0,3.,3.,3.61,GILT,BR)
	pop()
	joint(J.TUBA_SPRING,Vector3(0,13.,0))
	for i in 23:
		var a:=i*.82
		var b:=a+.82
		link(Vector3(3.47*cos(a),13.+i*.34,3.47*sin(a)),Vector3(3.47*cos(b),13.34+i*.34,3.47*sin(b)),1.,1.,CHROME,FE)
	push(Vector3(0,21.,0),Vector3(0,0,8.))
	joint(J.BODY)
	slab(0,1.,0,17.,2.47,17.,4.41,silk,BR)
	slab(0,6.,0,15.81,10.,15.81,4.11,silk,ENAMEL)
	slab(0,7.,0,16.71,3.11,16.71,4.34,band,ENAMEL)
	mask(0,7.,8.77,5.31,4.14,1.44,.64,GILT,BR)
	box(0,7.,9.44,3.41,2.21,.71,band)
	push(Vector3(0,11.17,0),Vector3(-90.,0,0))
	ring(0,0,0,9.17,4.71,2.31,silk,ENAMEL,16)
	ring(0,0,-.91,11.11,.94,1.31,CAPE,BR,16)
	pop()
	pop()
	# The wand is a live muzzle. The rabbit stays visible at all levels.
	joint(J.BODY)
	_oval(Vector3(0,34.,0),Vector3(9.11,11.,8.47),MILK,GLAZE)
	_oval(Vector3(0,40.,0),Vector3(14.41,11.,11.71),PEARL,GLAZE)
	mask(0,35.41,-5.34,5.41,5.31,3.77,1.31,IVORY,GLAZE)
	mask(0,35.71,-7.,4.14,4.11,2.17,1.,MILK,GLAZE)
	box(-.71,36.41,-8.11,1.71,1.67,.74,PEARL,GLAZE)
	for s in SIDES:
		joint(J.BUTTON_EYE,Vector3(s*3.41,40.81,5.41))
		_bead_eye(s*3.41,40.81,5.41,3.11,SOOT)
		joint(J.BODY)
		mask(s*4.41,38.71,5.67,2.47,1.17,.77,.41,BLUSH)
		box(s*1.87,35.41,5.,2.87,2.47,1.64,band,ENAMEL,Vector3(0,0,14.*s))
		push(Vector3(s*3.,43.,-1.),Vector3(-8.,0.,-s*(23.+rank*1.74)))
		joint(J.PORCELAIN_EAR)
		mask(0,6.,0,5.11,14.47,3.31,1.27,MILK,GLAZE)
		mask(0,12.11,0,4.41,4.91,3.11,1.11,PEARL,GLAZE)
		mask(0,11.71,1.61,2.41,3.11,.91,.71,BLUSH)
		mask(0,6.,1.71,2.87,10.41,.91,1.17,BLUSH)
		pop()
		joint(J.FLING,Vector3(3.*s,34.,2.))
		link(Vector3(3.*s,34.,2.),Vector3(7.*s,37.,5.),2.61,2.74,MILK,GLAZE)
		_oval(Vector3(7.*s,37.,5.),Vector3(3.44,3.11,3.74),PEARL,GLAZE)
		if rank>=2:
			box(5.61*s,35.41,3.11,3.71,3.71,3.91,band,ENAMEL,Vector3(0,0,s*21))
			_stud(5.61*s,35.74,5.11,1.71)
		if s>0 or path==1:
			link(Vector3(s*6.47,36.,5.),Vector3(s*11.,44.,7.),1.04,1.04,GOLD,BR)
			_star(Vector3(11.*s,44.,7.),.87,GILT,BR)
			_star(Vector3(11.*s,44.,7.51),.47,BUTTER,CUT)
			tip(Vector3(11.*s,44.,7.77))
	joint(J.BODY)
	box(0,39.67,6.31,1.61,.94,1.,BLUSH)
	mask(0,38.,5.91,1.77,1.81,1.,.47,RUBY)
	box(0,37.41,6.61,1.27,.71,.71,BLUSH)
	box(0,35.41,5.77,1.77,1.87,1.81,VELVET)
	if rank>=2:
		joint(J.MAGIC_ORBIT,Vector3(0,35.,0))
		for j in range(rank):
			push(Vector3(0,35.,0),Vector3(0,j*360./rank,0))
			push(Vector3(0,j*3.-4.,15.),Vector3(0,-17.,19.))
			_card(Vector3.ZERO,.64,j)
			pop()
			pop()
	if rank>=3:
		for s in SIDES:
			joint(J.PENDULUM,Vector3(s*12.,29.,0))
			strip([Vector3(s*11,29,0),Vector3(s*16,30,0),Vector3(s*17,33,0),Vector3(s*14,35,0)],.77,.81,GILT,BR,.44)
			_star(Vector3(s*15.,35.,0),.67,BUTTER)
		for s in SIDES:_sparkle(Vector3(s*12.,36.,0),GILT,1.47)
	if path==2:
		joint(J.SPLIT_RING,Vector3(0,39.,0))
		for i in 8:
			push(Vector3(0,39.,0),Vector3(0,0,i*45.))
			_star(Vector3(0,17.,0),.63,BUTTER,BR)
			pop()

func _flake(at:Vector3,r:float)->void:
	push(at)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,i*60.))
		box(0,r*.47,0,r*.17,r,r*.214,ICE,GLAZE)
		for s in SIDES:box(r*.147*s,r*.71,0,.134*r,.41*r,.21*r,ICE,GLAZE,Vector3(0,0,-s*43.))
		pop()
	box(0,0,.14*r,r*.54,r*.54,.24*r,COOL,CUT,Vector3(0,0,45))
	pop()

func _snow() -> void:
	var paint:=_choice(COBALT,IRIS_BLUE,SEA)
	var glass:=_choice(ICE_BLUE,BLUSH,MINT)
	# Music-box carousel. Horses orbit on separate painted posts around
	# a warm clock tower, under snow-covered eaves.
	joint(J.BASE)
	for h in [1.61,9.41,18.61]:
		slab(0,h,0,29.,2.71,29.,7.41,WALNUT)
		slab(0,h+.71,0,29.31,.87,29.31,7.51,GOLD,BR)
		slab(0,h+1.21,0,29.51,.74,29.51,7.71,ICE,GLAZE)
	slab(0,6.,0,16.,7.,16.,4.11,SOOT,ENAMEL)
	slab(0,14.,0,24.,7.,24.,6.,WOOD)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		joint(J.BASE)
		mask(0,14.,12.14,5.44,6.74,2.14,1.54,WALNUT)
		mask(0,14.,13.21,4.27,5.31,.94,1.34,BUTTER,LIT)
		box(0,14.,13.71,.61,5.31,.41,WOOD)
		box(0,14.,13.71,4.51,.61,.41,WOOD)
		box(4.34,14.41,11.64,1.71,7.,1.91,COPPER,BR)
		box(4.34,13.47,12.44,1.17,5.47,.87,GILT,BR)
		pop()
	joint(J.SNOW_DOME,Vector3(0,5.,0))
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45.,0))
		box(0,5.71,12.,.56,6.,.56,GOLD,BR)
		box(0,5.31,12.,4.14,1.74,1.87,IVORY,GLAZE)
		box(1.71,6.67,12.,1.74,2.64,1.81,MILK,GLAZE,Vector3(0,0,-19))
		box(0,6.11,12.,1.67,1.17,2.14,paint)
		for s in SIDES:box(1.34*s,4.31,12.,.81,1.91,1.47,IVORY,GLAZE,Vector3(0,0,27*s))
		pop()
	joint(J.BODY)
	mask(0,16.41,14.47,8.,8.,1.51,2.11,GOLD,BR)
	mask(0,16.41,15.31,6.41,6.44,1.17,1.71,SOOT,FE)
	joint(J.PRISM_LENS,Vector3(0,16.41,16.))
	link(Vector3(0,16.41,16.),Vector3(1.77,18.41,16.),.61,.61,GILT,BR)
	link(Vector3(0,16.41,16.),Vector3(-1.77,16.77,16.),.61,.61,GILT,BR)
	# A dark rear hemisphere and bright cut-glass meridians keep the
	# illuminated castle visible, with no transparent shell or sorting.
	joint(J.BODY)
	push(Vector3(0,32.,0))
	for j in range(-4,6):
		var y:=j*2.74
		var r:=sqrt(15.71*15.71-y*y)
		for k in range(-3,3):
			var a:=k*.37+.21
			box(r*sin(a),y,-r*cos(a),r*.407,3.21,3.14,paint.darkened(.51-.027*j),ENAMEL,Vector3(0,-rad_to_deg(a),0))
	push(Vector3(0,1.,-16.97),Vector3(0,180,0))
	mask(0,0,-.87,13.77,13.77,4.14,4.,NIGHT,ENAMEL)
	ring(0,0,.47,6.91,1.11,2.47,GOLD,BR,12)
	ring(0,0,1.34,6.14,.71,1.04,glass,GLAZE,12)
	_flake(Vector3(0,0,1.74),5.41)
	for s in SIDES:
		joint(J.BODY)
		_stud(0,s*6.91,1.94,1.71,GILT)
		_sparkle(Vector3(s*9.,0,-1.41),glass,1.37)
	pop()
	joint(J.BODY)
	for i in range(-1,2):
		push(Vector3.ZERO,Vector3(0,i*32.-24.,0))
		for j in range(-6,10):
			var a:=j*PI/19.
			var x:=15.74*cos(a)
			var y:=15.74*sin(a)
			for s in SIDES:
				if (s<0. and i>0) or (s>0. and i<0):continue
				box(x*s,y,0,.94 if i else 1.31,2.87,1.21,glass if j%3 else ICE,GLAZE,Vector3(0,0,s*rad_to_deg(a)))
		pop()
	# Two meridians frame the city through a clear front opening. Their
	# highlights stay rigid while the snow moves freely inside.
	for s in SIDES:
		push(Vector3.ZERO,Vector3(0,-s*38.,0))
		var points:Array[Vector3]=[]
		for i in range(-5,11):
			var a:=PI*i/20.
			points.append(Vector3(15.81*s*cos(a),15.81*sin(a),0))
		strip(points,.97,1.07,glass,CUT,.57)
		for i in [1,6,11]:
			var q:=points[i]
			box(q.x,q.y,q.z,1.14,1.14,1.41,ICE,GLAZE,Vector3(0,0,45))
		pop()
		if rank>=2:
			var highlights:Array[Vector3]=[]
			for i in 7:
				var a:=.39+.14*i
				highlights.append(Vector3(s*11.71*cos(a),15.74*sin(a),10.41*cos(a)))
			strip(highlights,.91,1.11,MILK,EYE,.41)
	for i in range(2+rank):
		var a:=i*1.61
		var y:=12.11-i*2.47
		var r:=sqrt(14.71*14.71-y*y)
		box(sin(a)*r,y,cos(a)*r,1.11,1.24,1.11,MILK,EYE,Vector3(0,0,45))
	for i in range(rank+4):
		var a:=i*2.31
		_sparkle(Vector3(11.47*cos(a),-7.31+i*1.77,10.14*sin(a)),MILK,.77)
	pop()
	joint(J.BODY)
	slab(0,21.71,0,24.,3.41,23.,6.,CHROME,GLAZE)
	slab(0,23.34,0,24.41,1.14,23.41,6.,MILK,GLAZE)
	for i in 5:box(0,23.44-i*.51,6.+i*1.37,4.,1.07,1.47,ICE,GLAZE)
	for i in range(-mini(rank,2),mini(rank,2)+1):
		var x:=i*4.21
		var height:=11.21+1.41*mini(rank,3)-absf(i)*3.37
		var z:=(-.41 if i==0 else 1.71)
		mask(x,23.31+height*.5,z,5.31,height,5.11,1.21,CHROME,GLAZE)
		for s in SIDES:
			box(x+1.71*s,21.71+height*.61,z+2.37,.71,1.71,1.04,HONEY,LIT)
			box(x+1.71*s,22.11+height*.31,z+2.37,.71,1.71,1.04,HONEY,LIT)
		mask(x,21.41+height,z+2.61,1.81,3.34,.87,.51,HONEY,LIT)
		for j in 3:
			var d:=5.74-j*1.64
			slab(x,23.44+height+1.71*j,z,d,1.94,d,.47,paint if j>0 else MILK,GLAZE)
		box(x,28.61+height,z,.67,2.77,.64,GILT,BR)
	for s in SIDES:
		for i in mini(rank,3):
			var u:=Vector3(10.11*s,24.47,-i*3.31)
			box(u.x,u.y+i*.91,u.z,3.71,3.11+i*1.41,3.41,paint,GLAZE)
			box(u.x,u.y+1.71+i*1.61,u.z,3.81,1.17,3.61,ICE,GLAZE)
			box(u.x,u.y+2.91+i*1.61,u.z,1.91,1.61,1.87,MILK,GLAZE)
	mask(0,27.,5.,7.,7.47,4.31,1.44,ICE,GLAZE)
	mask(0,26.41,7.31,3.11,5.47,.77,1.,FIRE,CUT)
	for j in 5:box(0,23.71-.59*j,7.41+j*1.31,4.31,1.14,1.54,ICE,GLAZE)
	for s in SIDES:
		link(Vector3(0,33,5),Vector3(s*4,29,5),1.34,5.47,paint,GLAZE)
		for j in 3:
			var d:=4.87-j*1.17
			slab(s*8.,24.+j*1.81,6.,d,2.,d,.87,SEA if j<2 else ICE,GLAZE)
	if rank>=3:
		joint(J.PENDULUM,Vector3(12.,11.,1.))
		link(Vector3(12.,11.,1.),Vector3(18.,34.,1.),1.14,1.14,GOLD,BR)
		_flake(Vector3(18.,34.,1.),3.11)
	joint(J.SPELL_BALL,Vector3(0,48.,0))
	_flake(Vector3(0,49.41,0),4.47)
	tip(Vector3(0,49.41,1.))
	if path==1:
		joint(J.MAGIC_ORBIT,Vector3(0,31.,0))
		for i in 5:
			push(Vector3(0,31.,0),Vector3(0,i*72.,0))
			_flake(Vector3(0,3.*sin(i*4.),17.),2.74)
			pop()
	elif path==2:
		joint(J.PRISM_LENS,Vector3(0,32.,0))
		ring(0,32.,0,17.,1.34,1.47,GOLD,BR,16)
		for i in 8:
			push(Vector3(0,32.,0),Vector3(0,0,45.*i))
			box(0,17.,0,3.14,3.37,2.17,MINT,CUT,Vector3(0,0,45))
			pop()

func _jewel(p:Vector3,r:float,tint:Color)->void:
	push(p)
	box(0,0,0,r*1.47,r*1.47,r*.84,GOLD,BR,Vector3(0,0,45))
	box(0,0,r*.44,r,r,r*.71,tint,CUT,Vector3(0,0,45))
	box(-.16*r,.21*r,r*.81,.41*r,.41*r,.24*r,tint.lightened(.47),GLAZE,Vector3(0,0,45))
	pop()

# Broken obsidian spire with a screw of purple enamel. Different ring axes
# and counter-rotating gem pins leave a clear view through to the focus.
func _hoops() -> void:
	var bright:=_choice(Color("945bff"),Color("55d8ff"),Color("f950b8"))
	var navy:=Color("161632")
	var ruby:=Color("cc113d")
	joint(J.BASE)
	for j in 3:slab(0,1.34+j*1.91,0,27.-j*3.,2.67,27.-j*3.,6.-j*.67,navy if j%2==0 else CAPE,ENAMEL)
	joint(J.BODY)
	slab(0,10.,0,14.41,12.,14.41,3.,navy,ENAMEL)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,60*i,0))
		joint(J.BODY)
		var h:=10.11+3.41*(i%3)
		mask(0,2.41+.5*h,6.41,5.47,h,4.14,1.34,navy if i%2 else SOOT,ENAMEL)
		box(0,4.+h*.41,8.61,1.,h*.81,.61,GOLD,BR)
		mask(0,3.,11.,5.41,5.91,3.11,1.47,GOLD,BR)
		mask(0,4.,11.81,3.71,6.91,2.11,1.31,CAPE)
		_jewel(Vector3(0,5.61,12.94),1.91,bright)
		if i%2==0:
			joint(J.VINE_SWAY,Vector3(0,10,7))
			strip([Vector3(0,11,7),Vector3(0,18,9),Vector3(0,21,13),Vector3(0,25,14),Vector3(0,28,11)],2.47,2.47,GOLD,BR,.53)
			_jewel(Vector3(0,21,11),2.44,COBALT)
		pop()
	joint(J.MAGIC_ORBIT,Vector3(0,10.,0))
	for s in SIDES:
		var prev:=Vector3(0,3.,10.*s)
		for j in range(1,19):
			var r:=11.-j*.18
			var pos:=Vector3(r*sin(j*.31)*s,3.+.91*j,r*cos(j*.31)*s)
			link(prev,pos,1.54,1.71,bright if j%5==0 else VIOLET,ENAMEL)
			prev=pos
	var y:=34.71+rank
	for i in (3 if rank>=2 else 2):
		push(Vector3(0,y,0),Vector3(0,0,0) if i==0 else Vector3(48. if i==1 else -58.,-11.*i,-31.*i))
		joint([J.PRISM_LENS,J.SPLIT_RING,J.MAGIC_ORBIT][i])
		var r:=12.41-i*2.11+rank*.81
		var pigment:Color=[BLUE,ruby,bright][i]
		ring(0,0,0,r,1.84,2.27,pigment,ENAMEL,16)
		for k in SIDES:ring(0,0,k*1.16,r,.91,.81,GILT,BR,16)
		for j in 8:
			push(Vector3.ZERO,Vector3(0,0,45.*j))
			if j%2==0:
				_jewel(Vector3(0,r,1.44),3.37 if i==0 else 2.27,ruby if j%4 or i else COBALT)
				box(0,r,0,3.14,3.17,3.47,GOLD,BR)
			else:
				box(0,r,0,1.41,2.87,3.11,GOLD,BR)
			if i==0:
				box(0,r+1.11,0,2.91,1.71,2.71,GILT,BR)
				if rank>=2 and j%2==0:
					box(0,r+3.11,0,3.74,3.71,2.71,GOLD,BR,Vector3(0,0,45))
					box(0,r+3.11,1.41,2.61,2.61,1.31,ruby,CUT,Vector3(0,0,45))
				if rank>=3 and j%2:
					for s in SIDES:
						link(Vector3(s*2.61,r,0),Vector3(0,r+4.11,0),.97,1.31,GILT,BR)
			if rank>=3 and i==0:box(0,r+1.77,0,1.64,1.74,1.71,bright,CUT,Vector3(0,0,45))
			pop()
		pop()
	joint(J.SPELL_BALL,Vector3(0,y,0))
	_gem(Vector3(0,y,0),3.94,bright)
	box(0,y,3.11,2.11,2.11,1.14,ICE,CUT,Vector3(0,0,45))
	tip(Vector3(0,y,3.81))
	if rank>=3:
		joint(J.TURNTABLE,Vector3(0,y,0))
		for j in 12:
			push(Vector3(0,y,0),Vector3(0,30.*j,0))
			box(0,0,6.41,1.44,1.44,1.41,bright,CUT,Vector3(0,0,45.))
			pop()
	if path==1:
		joint(J.PRISM_LENS,Vector3(0,y,0))
		for i in 4:
			push(Vector3(0,y,0),Vector3(0,0,90.*i))
			ring(0,17.61,0,3.47,1.47,1.37,GOLD,BR)
			box(0,17.61,0,2.41,2.41,1.21,bright,CUT,Vector3(0,0,45))
			pop()
	if path==2:
		joint(J.MAGIC_ORBIT,Vector3(0,y,0))
		for i in 7:
			push(Vector3(0,y,0),Vector3(0,360.*i/7.,0))
			_jewel(Vector3(0,0,18.),2.74,bright)
			pop()

func _kaleidoscope() -> void:
	var tint:=_choice(Color("231f68"),CAPE,NIGHT)
	var rainbow:=[Color("eb1453"),ORANGE,LEMON,Color("49db70"),SKY,Color("895cff"),Color("eb35be"),Color("e45dff")]
	# A telescope tripod with open space between three splayed crystal legs.
	joint(J.BASE)
	slab(0,7.71,0,10.,4.31,10.,2.47,tint,ENAMEL)
	slab(0,9.11,0,11.,1.41,11.,2.54,GOLD,BR)
	for i in 3:
		var hue:Color=rainbow[2*i+1]
		push(Vector3.ZERO,Vector3(0,60.+120.*i,0))
		slab(0,2.14,14.,9.11,4.17,8.74,1.77,tint,ENAMEL)
		slab(0,1.14,14.,9.81,1.77,9.51,1.47,GOLD,BR)
		slab(0,4.17,14.,8.47,1.21,8.17,1.44,GOLD,BR)
		mask(0,6.,14.,5.44,5.77,6.74,1.34,tint)
		_jewel(Vector3(0,6.,17.34),2.41,hue)
		link(Vector3(0,7,14),Vector3(0,19,5),4.61,4.14,tint,ENAMEL)
		link(Vector3(0,8,16),Vector3(0,20,7),3.44,1.71,hue,CUT)
		for s in SIDES:link(Vector3(s*2,7,15),Vector3(s*2,19,6),1.,2.74,GOLD,BR)
		link(Vector3(0,7,1),Vector3(0,5,13),2.74,2.61,tint,ENAMEL)
		pop()
	box(0,13.14,0,5.74,7.14,5.74,SKY,CUT)
	for j in [10.,16.,18.]:slab(0,j,0,14.,1.71,14.,3.71,GOLD,BR)
	joint(J.BEARING,Vector3(0,18.,0))
	for j in 16:
		push(Vector3(0,18.,0),Vector3(0,22.5*j,0))
		box(0,0,7.,1.64,2.11,1.47,GILT,BR)
		pop()
	for s in SIDES:
		joint(J.BODY)
		link(Vector3(3.11*s,19.,0),Vector3(8.*s,29.,0),4.71,5.17,tint,ENAMEL)
		link(Vector3(3.17*s,19.,2.41),Vector3(8.*s,29.,2.41),1.44,1.,GILT,BR)
		push(Vector3(s*8.61,28.71,0),Vector3(0,s*90.,0))
		joint(J.WIND_KEY)
		mask(0,0,0,8.,8.,4.,1.71,tint,BR)
		ring(0,0,1.41,4.41,1.17,2.31,GOLD,BR,12)
		box(0,0,3.11,2.04,2.14,4.71,COPPER,BR)
		ring(0,0,5.,4.17,1.11,1.44,GILT,BR,12)
		for j in 3:box(0,0,5.,.87,8.,1.11,GOLD,BR,Vector3(0,0,60.*j))
		box(0,4.,6.,1.51,1.51,2.47,VELVET)
		pop()
	push(Vector3(0,31.,0),Vector3(-12.,0,0))
	joint(J.BODY)
	mask(0,0,-12.,10.41,10.41,11.41,2.61,tint,ENAMEL)
	for z in [-17.31,-13.11]:ring(0,0,z,5.11,1.47,1.87,GOLD,BR,8)
	mask(0,0,-1,15.,15.,19.,3.41,tint,ENAMEL)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45.))
		box(0,7.41,-2.,6.31,1.07,14.41,tint,ENAMEL)
		for j in range(2):
			box(j*1.17,8.,-7.+j*4.,1.71,.61,.71,GOLD,BR)
			box(j*1.17,8.,-7.+j*4.,.61,.71,2.14,GOLD,BR)
		for j in 3:box(0,8.31,3.74+j*3.21,6.84,2.+j*.51,3.44,rainbow[(i+j)%8],CUT)
		box(0,9.47,6.77,.77,1.,10.,GOLD,BR)
		pop()
	for z in [-9.,.41,6.41,11.]:
		ring(0,0,z,7.91 if z<1. else 9.47,1.77,1.71,GILT,BR,8)
	if rank>=2:
		box(0,9.,-7.,2.71,4.,2.71,GOLD,BR)
		mask(0,12.,-7.,4.11,4.11,12.,1.11,tint)
		for z in [-11.71,-6.11,-1.47]:ring(0,12.,z,2.44,1.,1.41,GOLD,BR)
		box(0,12.,-.91,2.47,2.47,1.14,SKY,CUT)
	# Faceted sight rails carried over the two shoulders of the rotating drum.
	for s in SIDES:
		strip([Vector3(6.71*s,3.71,-8.41),Vector3(9.41*s,7.11,-4.11),Vector3(9.41*s,7.11,6.41),
			Vector3(s*6.71,4.11,11.71)],1.71,1.61,GILT,BR)
		for i in range(1+mini(rank,3)):
			var p:=Vector3(s*9.41,7.11,-3.41+i*3.41)
			_jewel(p,1.81,rainbow[i])
	var radius:=9.17+rank*.61
	mask(0,0,12.,radius*1.91,radius*1.91,3.47,radius*.47,tint,BR)
	ring(0,0,14.,radius,2.11,3.11,GOLD,BR,8)
	ring(0,0,15.14,radius,.81,1.14,HONEY,BR,8)
	joint(J.KALEIDOSCOPE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45.))
		var hue:Color=rainbow[(i+(2 if path==1 else 0))%8]
		for j in 5:
			var size:=1.21+j*1.31
			box(0,(j+.67)*radius*.174,14.,size,2.11,.87,hue.darkened(.51),GLAZE)
			var petal:=minf(6.11,1.27*(1+j))
			box(0,(j+.61)*radius*.174,14.61,petal,2.11,1.17,hue,CUT)
			box(-.25*petal,(j+.61)*radius*.174,15.21,.41*petal,2.11,.41,hue.lightened(.14),GLAZE)
			if j>0:box(.51*petal,(j+.61)*radius*.174,15.21,.47,2.31,.57,SOOT,FE,Vector3(0,0,-17))
		if i%2==0 or rank>=3:_jewel(Vector3(0,radius,15.14),2.17 if i%2==0 else 1.44,hue)
		if path==1:box(0,radius+2.,13.41,3.,4.,2.,hue,CUT,Vector3(0,0,45))
		pop()
	box(0,0,15.44,2.47,2.47,1.,MILK,CUT,Vector3(0,0,45))
	tip(Vector3(0,0,16.))
	pop()
	if path==2:
		for s in SIDES:
			push(Vector3(s*11.,30.,0),Vector3(-22.,s*24.,0.))
			joint(J.COWL)
			_tube(14.71,4.,tint,GILT,SKY)
			pop()

func _leaf(at:Vector3,tilt:float,r:float)->void:
	push(at,Vector3(0,0,tilt))
	mask(0,0,0,2.17*r,1.24*r,.57*r,.44*r,Color("135942"),ENAMEL)
	box(0,0,.37*r,1.91*r,.27*r,.34*r,EMERALD)
	for s in SIDES:box(.19*r,s*.19*r,.31*r,.21*r,.57*r,.31*r,EMERALD,ENAMEL,Vector3(0,0,s*43.))
	pop()

func _rose(r:float,tint:Color,thorn:bool)->void:
	push(Vector3(0,0,-.17*r),Vector3(0,180,0))
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,i*72.))
		box(0,.34*r,0,.51*r,.87*r,.41*r,Color("135942"),ENAMEL,Vector3(-17,0,0))
		box(0,.41*r,.14*r,.14*r,.71*r,.17*r,EMERALD,ENAMEL,Vector3(-17,0,0))
		pop()
	pop()
	# Three offset spirals, from the curled crimson lip into a dark heart.
	for tier in 3:
		var n:=7-tier
		var pigment:=tint.darkened(.19*tier)
		if thorn and tier==2:pigment=SOOT
		var width:=r*(.91-.23*tier)
		for i in n:
			push(Vector3.ZERO,Vector3(0,0,360.*i/n+29.*tier))
			var y:=r*(.77-.247*tier)
			push(Vector3(0,y,.31*tier*r),Vector3(29.-11.*tier,0,-12.))
			box(0,0,0,width,r*.63,r*.39,pigment,ENAMEL)
			box(0,.23*r,.17*r,.91*width,.37*r,.23*r,pigment.lightened(.09),ENAMEL)
			box(0,.41*r,.27*r,.64*width,.14*r,.17*r,pigment.lightened(.17),GLAZE)
			box(width*.34,.17*r,.24*r,.27*width,.47*r,.17*r,pigment.darkened(.16),ENAMEL,Vector3(0,0,17))
			pop()
			pop()
	_gem(Vector3(0,0,.84*r),.14*r,POPPY if thorn else GILT)
	tip(Vector3(0,0,r))

func _bramble(p:Vector3,s:float,scale:float)->void:
	push(p)
	var a:=Vector3.ZERO
	for i in 9:
		var b:=Vector3(s*sin(i*.57)*scale,scale*(1.-cos(i*.57)),0)
		if i>0:
			link(a,b,1.67,1.74,GOLD if path else SOOT,BR)
			if i%2:
				var thorn:=Vector3(s*sin(i*.57),-cos(i*.57),0)
				link(b,b+1.91*thorn,.94,1.,GILT,BR)
				link(b+1.91*thorn,b+3.14*thorn,.44,.51,HONEY,BR)
		a=b
	pop()

func _roses() -> void:
	var bloom:=_choice(PLUSH_RED,Color("c71360"),Color("dc1951"))
	var pot:=WALNUT if path else SOOT
	joint(J.BASE)
	slab(0,5.31,0,26.,10.44,20.,2.87,pot,ENAMEL)
	slab(0,10.74,0,28.,2.71,21.17,3.41,GOLD if path else RUBY)
	slab(0,7.87,0,26.74,1.11,20.61,2.84,GOLD,BR)
	push(Vector3(0,5.17,-10.44),Vector3(0,180,0))
	for s in SIDES:
		strip([Vector3(0,0,0),Vector3(4.*s,-2.41,0),Vector3(8.*s,-2.41,0),Vector3(10.*s,1.,0),Vector3(8.*s,3.,0)],.97,1.11,EMERALD)
		_leaf(Vector3(5.17*s,.47,.44),s*41.,2.11)
		_leaf(Vector3(9.61*s,-1.41,.61),-s*24.,1.77)
	_jewel(Vector3(0,0,.37),3.17,bloom)
	pop()
	for s in SIDES:
		for k in SIDES:
			box(11.71*s,4.81,8.11*k,2.44,9.44,2.61,GOLD if path else VELVET,BR)
			box(11.71*s,1.11,8.11*k,3.71,2.14,4.37,COPPER,BR)
		_bramble(Vector3(8.*s,1.61,10.77),s,4.74)
		_leaf(Vector3(11.47*s,8.71,11.),s*18.,2.71)
		_leaf(Vector3(8.41*s,2.41,10.61),-s*27.,2.21)
		if path:
			for i in 3:_leaf(Vector3(s*(5.+i*3.),11.71,7.31),s*(54.-i*24.),3.71)
		else:
			push(Vector3(2.77*s,9.41,11.),Vector3(0,0,23.*s))
			mask(0,0,0,6.41,3.61,2.41,1.27,VELVET)
			box(0,.54,1.27,3.71,.77,.71,POPPY)
			pop()
			strip([Vector3(s,9,11),Vector3(s*3,4,12),Vector3(s*4,1.41,15)],3.11,1.14,RUBY)
	_jewel(Vector3(0,9.,12.61),3.71,bloom)
	joint(J.BODY)
	if not path:
		# Open grimoire with stacked gilt page edges and red ink sigils.
		for s in SIDES:
			push(Vector3(s*5.61,13.71,0),Vector3(11.,0,6.71*s))
			box(0,-.87,0,11.71,1.71,17.31,WOOD)
			for i in 3:box(0,i*.61,0,10.47,.57,16.,IVORY if i%2==0 else HONEY,GLAZE)
			for i in 3:box(0,1.61,4.-1.17*i,7.61-1.17*i,.37,.61,VELVET)
			push(Vector3(0,1.61,-3.47),Vector3(-90,0,0))
			ring(0,0,0,2.47,.54,.31,VELVET)
			box(0,0,0,2.,2.,.34,RUBY,BR,Vector3(0,0,45))
			pop()
			pop()
	for s in SIDES:
		joint(J.VINE_SWAY,Vector3(11.*s,9.,0))
		_bramble(Vector3(11.*s,9.,0),s,5.14)
		_leaf(Vector3(14.41*s,15.,0),s*47.,3.11)
		if rank>=2:
			_gem(Vector3(13.*s,20.,0),2.41,bloom)
			box(13.*s,18.44,0,2.87,1.77,2.74,EMERALD)
	# Original hovering wand, paired apprentices or a single thorn sceptre.
	var count:=2 if rank in [2,3] else 1
	for j in count:
		var s:=float(j)*2.-1.
		var origin:=Vector3(3.11*s if count==2 else (-7. if path==0 else 0.),14.11 if path else 19.71,0)
		var tilt:float=-s*14. if count==2 else (-31. if path==0 else .0)
		push(origin,Vector3(0,0,tilt))
		joint(J.STRUM)
		var height:=28. if path else (21.71 if count==1 else 18.41+rank)
		box(0,height*.5,0,2.94,height,2.87,SOOT,ENAMEL)
		for y in [1.44,height*.34,height-.77]:slab(0,y,0,4.44,1.41,4.41,.91,GOLD,BR)
		_jewel(Vector3(0,height*.34,1.77),2.44,bloom)
		if not path:_gem(Vector3(0,-.41,0),1.94,bloom)
		var prev:=Vector3(0,height*.34,2.14)
		for k in range(1,17):
			var point:=Vector3(sin(k*.77)*2.14,height*(.34+k*.041),cos(k*.77)*2.14)
			link(prev,point,.77,.87,GILT,BR)
			prev=point
		for k in SIDES:
			var p:=Vector3(0,height*.57,0)
			var tip_at:=Vector3(k*6.71,height*.81,0)
			strip([p,Vector3(3.71*k,height*.61,0),tip_at],1.31,1.11,GILT,BR,.37)
			_leaf(tip_at,k*41.,3.74)
			if rank>=3:
				link(tip_at,tip_at+Vector3(k*1.47,3.41,0),1.11,.74,GILT,BR)
				mask(7.71*k,height*.81+3.11,0,3.11,4.11,2.71,.91,bloom,ENAMEL)
		for k in SIDES:_leaf(Vector3(k*3.17,height-2.,0),k*27.,2.97)
		push(Vector3(0,height+4.11,1.),Vector3(-34.,0,0))
		_rose(8.41 if path else (6.71 if count==1 else 5.41),bloom,path!=0)
		pop()
		pop()
	if path:
		for s in SIDES:
			joint(J.VINE_SWAY,Vector3(0,23.,0))
			strip([Vector3(0,22,0),Vector3(s*5,27,0),Vector3(s*11,28,0),Vector3(s*14,33,0)],1.47,1.61,GOLD,BR)
			_gem(Vector3(s*14.,34.,0),2.64,bloom)
			_leaf(Vector3(s*15.,31.,1.),s*27.,2.41)
			strip([Vector3(s*10,28,1),Vector3(s*12,21,1),Vector3(s*17,22,1)],2.44,1.71,RUBY)
			if path==1:
				_bramble(Vector3(7.51*s,38.,0),s,8.47)
				link(Vector3(0,34,1),Vector3(8.*s,38.,0),1.81,1.71,GOLD,BR)
			else:
				for k in 3:
					push(Vector3(9.*s,31.,-4.),Vector3(0,0,-s*(5.+14.*k)))
					box(0,7.,0,2.37,14.,2.14,GOLD,BR)
					_gem(Vector3(0,15.,0),1.97,bloom)
					pop()
	if rank>=3:
		joint(J.MAGIC_ORBIT,Vector3(0,28.,0))
		for i in 8:
			push(Vector3(0,28.,0),Vector3(0,45*i,0))
			box(0,2.*sin(i*1.14),15.,1.74,1.44,.61,bloom,ENAMEL,Vector3(0,0,38.))
			pop()
	for i in range(2+rank):_sparkle(Vector3(13.*sin(i*2.47),23.+i*3.71,8.),bloom)
