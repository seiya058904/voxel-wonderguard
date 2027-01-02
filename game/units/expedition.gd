extends "res://units/tower_rig.gd"
## The expedition uses walnut, heavy brass and saturated enamel. The same
## scale and hinge contract keeps the crew interchangeable with all guardians.
const FUR := Color("fffff5")
const WARM := Color("ead4b1")
const VELVET := Color("79162c")
const SCARLET := Color("ec2940")
const SWEET := Color("ff9d9e")
const LIGHT_SKIN := Color("ffdbc1")
const SHADE_SKIN := Color("ed9c7e")
const UMBER := Color("472426")
const CHESTNUT := Color("804124")
const LEATHER := Color("a85736")
const RUSSET := Color("e35718")
const AMBER := Color("ffc12a")
const CITRUS := Color("ffea67")
const HULL := Color("23415a")
const PETROL := Color("176181")
const LAGOON := Color("208ca0")
const MINT := Color("7fe9c9")
const PINE := Color("136153")
const JADE := Color("139f79")
const SHAMROCK := Color("48c652")
const SMOKE := Color("373851")
const AZURE := Color("2ba9ff")
const LILAC := Color("b68eff")
const PLUM := Color("482963")
const MULBERRY := Color("923878")
const PINK := Color("ff6187")
const SILVER := Color("c4e7fc")
const SAPPHIRE := Color("073591")
const MAGENTA := Color("c952fa")
const PEACH := Color("ffb382")
const OPAL := Color("76f5ff")
const PELT := Finish.PLUSH
const GEM := Finish.CRYSTAL

func make(kind:String, level:int, branch:int) -> void:
	rank=level
	path=branch
	match kind:
		"bolt": _ranger()
		"mortar": _engineer()
		"frost": _stargazer()
		"arc": _professor()
		"sun": _eclipse()
		"bloom": _alchemist()

func _drop(p:Vector3, w:float, heart:Color, edge:=AMBER) -> void:
	push(p, Vector3(.0,.0,45))
	mask(.0,.0,.0,w,w,.41*w,.11*w,UMBER)
	box(.0,.0,.21*w,w*.91,w*.91,.23*w,edge,BR)
	box(.0,.0,.36*w,w*.61,w*.61,.24*w,heart,GEM)
	box(-.11*w,.11*w,.51*w,.19*w,.16*w,.11*w,FUR,LIT)
	pop()

func _star(p:Vector3, r:float, color:Color, luminous:=false) -> void:
	push(p)
	var finish := LIT if luminous else BR
	if r<1.97:
		# A legible glint at board scale. Reserve the five cut points
		# for medals and the large stars on the hat.
		box(.0,.0,.0,r*.37,r*1.97,r*.49,color,finish)
		box(.0,.0,.0,r*1.73,r*.41,r*.51,color,finish)
		box(.0,.0,.11*r,r*.94,r*.94,r*.57,HONEY,finish,Vector3(0,0,45))
		pop()
		return
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,i*72))
		taper(0,.62*r,0,Vector2(.67*r,.53*r),Vector2(.051*r,.11*r),.88*r,color,finish)
		wedge(Vector3(0,.18*r,.29*r),Vector3(0,.91*r,.13*r),
			Vector2(.18*r,.13*r),Vector2(.04*r,.03*r),HONEY,finish,Vector3.BACK)
		pop()
	mask(.0,.0,.0,r*.93,r*.94,r*.53,r*.21,color,finish)
	box(0,0,r*.27,r*.59,r*.59,r*.17,HONEY,finish,Vector3(0,0,45))
	pop()

func _gear(center:Vector3,r:float,depth:float,n:int,color:Color) -> void:
	push(center)
	ring(.0,.0,.0,r*.77,r*.27,depth,color,BR,n)
	for i in n:
		push(Vector3.ZERO, Vector3(.0,.0,i*360./n))
		box(.0,r*.94,.0,r*.27,r*.31,depth*.94,color,BR)
		if i%2==0: box(.0,r*.44,-depth*.09,r*.17,r*.74,depth*.74,HONEY,BR)
		pop()
	mask(0,0,0,r*.76,r*.77,depth*1.37,r*.14,color,BR)
	box(.0,.0,.66*depth,r*.34,r*.33,.63*depth,UMBER,0,Vector3(0,0,45))
	pop()

func _wheel(center:Vector3, side:int, r:float, pin:int, heavy:=false) -> void:
	joint(pin,center)
	push(center,Vector3(0,90*side,0))
	mask(.0,.0,.0,r*1.86,r*1.86,r*.69,r*.46,UMBER)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,i*30))
		box(0,r*.93,-.04*r,r*.43,r*.17,.81*r,GUN if heavy else CHESTNUT,FE if heavy else 0)
		box(0,r*.93,.37*r,r*.09,r*.19,.19*r,STEEL if heavy else OAK,FE if heavy else 0)
		pop()
	ring(.0,.0,.17*r,r*.81,r*.44,r*.59,CHESTNUT if not heavy else GUN,0,12)
	ring(.0,.0,.37*r,r*.79,r*.23,r*.36,LEATHER if not heavy else STEEL,0,12)
	if heavy:
		for i in 6:
			push(Vector3.ZERO,Vector3(0,0,i*60))
			box(.0,.37*r,.41*r,r*.19,r*.71,r*.29,GOLD,BR)
			box(.0,.77*r,.57*r,r*.19,r*.19,r*.19,CHROME,FE)
			pop()
		mask(0,0,.54*r,r*.67,r*.67,r*.31,r*.14,AMBER,BR)
		box(.0,.0,.74*r,r*.31,r*.31,r*.13,UMBER)
	else:
		_gear(Vector3(0,0,.54*r),r*.71,r*.21,8,AMBER)
	pop()

func _satchel(at:Vector3, yaw:float, cloth:=LEATHER) -> void:
	push(at, Vector3(0,yaw,8))
	slab(0.,0.,0.,8.67,7.83,5.74,1.37,UMBER)
	mask(.0,.13,1.31,8.74,7.44,3.77,1.41,cloth)
	mask(.0,1.96,2.31,9.34,4.43,2.77,.87,CHESTNUT)
	box(.0,-.17,3.67,2.91,3.33,1.17,GOLD,BR)
	box(.0,-.03,4.27,1.49,1.53,.37,UMBER)
	box(.0,-2.01,3.43,1.77,2.37,.74,CHESTNUT)
	for s: int in [-1,1]:
		box(s*3.41,-1.91,3.23,.47,2.31,.47,OAK)
		box(s*3.33,2.47,3.74,.79,.83,.41,HONEY,BR)
	pop()

func _goggles(y:float,z:float,side:float,hue:Color) -> void:
	slab(.0,y-.71,.0,side*2.07,3.31,z*2.16,3.11,UMBER)
	box(.0,y-.64,-z*1.076,4.31,3.39,1.33,GOLD,BR)
	box(.0,y-.64,-z*1.176,2.64,1.91,.67,UMBER)
	box(0.,y,z,.61+side*.71,1.61,2.41,CHESTNUT)
	for s: int in [-1,1]:
		push(Vector3(s*side*.43,y,z-.71),Vector3(-21,s*17,-s*7))
		mask(0,.0,-.41,7.87,7.67,3.17,1.77,UMBER)
		ring(.0,.0,.71,3.39,1.27,2.36,AMBER,BR,10)
		ring(.0,.0,1.96,2.91,.77,1.27,HONEY,BR,10)
		mask(.0,.0,1.77,5.47,5.47,1.37,1.24,NAVY)
		for i in 8:
			push(Vector3(0,0,2.17),Vector3(0,0,i*45))
			panel(Vector3(-1.06,2.54,0),Vector3(1.06,2.54,0),Vector3(.67,1.57,.81),Vector3(-.67,1.57,.81),
				.31,hue if i%2 else hue.darkened(.19),GEM)
			panel(Vector3(-.68,1.57,.81),Vector3(.68,1.57,.81),Vector3(0,0,1.26),Vector3(0,0,1.26),
				.37,hue.lightened(.14 if i%2 else .0),GEM)
			pop()
		box(-.87,.84,3.17,1.76,.63,.51,ICE,Finish.EYE,Vector3(.0,.0,29))
		box(s*3.84,-.11,.0,1.26,1.91,1.76,GOLD,BR)
		pop()
		box(s*side,y-.61,.0,1.41,2.71,1.93,AMBER,BR)
		strip([Vector3(s*side,y-.71,-4.13), Vector3(s*side,y-.11,4.37),
			Vector3(s*side*.63,y,z)],1.37,2.49,CHESTNUT)

func _vent(at:Vector3, size:float, color:Color) -> void:
	push(at)
	mask(.0,.0,.0,size*.91,size,size*.27,size*.14,CHESTNUT)
	for i in 3:
		box(.0,(i-1)*.24*size,.16*size,.74*size,.096*size,.16*size,color,BR)
	pop()

func _quill(a:Vector3,b:Vector3,width:float,hue:Color,tip_color:Color) -> void:
	var n:=a.distance_to(b)
	along(a,b)
	plume([Vector3(0,0,-n*.5),Vector3(.0,.14,-n*.09),Vector3(0,.27,n*.24),Vector3(.0,.0,n*.53)],
		[Vector2(.47*width,1.07),Vector2(width,1.29),Vector2(.81*width,1.11),Vector2(.11*width,.24)],
		[hue,hue,tip_color],PELT,Vector3.UP)
	wedge(Vector3(0,.57,-n*.34),Vector3(0,.81,n*.31),Vector2(.21*width,.51),Vector2(.06*width,.16),tip_color)
	pop()

func _glove(p:Vector3,s:int,paint:Color) -> void:
	push(p,Vector3(-13,s*21,7*s))
	mask(.0,.0,.0,4.11,4.43,4.37,1.03,paint)
	for i in 3:
		box(.0,(i-1)*1.19,1.96,3.47,1.13,1.94,paint.lightened(.063*i))
	box(-s*1.83,.14,2.17,1.41,2.61,1.41,paint.lightened(.13),0,Vector3(-21,0,s*17))
	pop()

func _ranger() -> void:
	var azure := SAPPHIRE if path==0 else PINE if path==1 else VELVET
	var bright := COBALT if path==0 else JADE if path==1 else SCARLET
	var bright_edge := AMBER if path!=1 else CITRUS
	var rise:= (rank-1)*1.14
	joint(J.BODY)
	slab(.0,3.67,-1.91,21.74,3.44,22.61,4.06,CHESTNUT)
	slab(.0,5.61,-1.91,22.37,1.44,23.11,4.21,GOLD,BR)
	slab(.0,6.53,-1.91,20.47,1.47,21.61,4.11,UMBER)
	mask(.0,4.63,10.47,7.73,5.77,1.33,1.17,azure)
	_gear(Vector3(.0,4.71,11.36),2.67,1.27,8,AMBER)
	for s:int in [-1,1]:
		_wheel(Vector3(s*11.02,6.43,-5.87),s,6.23,J.CRANK)
		_wheel(Vector3(s*9.74,4.37,7.81),s,4.13,J.CRANK)
		joint(J.BODY)
		box(s*6.41,4.63,8.81,2.47,3.47,2.37,AMBER,BR)
		_rivet(s*6.41,4.63,10.14,1.31,STEEL)
		slab(s*4.74,3.61,8.46,4.77,4.07,6.46,1.31,CHESTNUT)
		slab(s*4.74,1.11,8.73,4.86,1.87,6.63,1.44,SMOKE,FE)
		mask(s*4.16,9.43,3.71,6.94,6.11,8.17,1.47,WARM,PELT)
		mask(s*4.16,9.63,6.11,6.47,5.37,6.41,1.43,FUR,PELT)
		box(s*4.16,9.74,9.11,4.43,1.27,1.04,WARM)
		for i in range(-1,2): box(s*4.16+i*1.47,10.44,9.37,1.27,1.71,.81,PEARL,PELT)
		if rank>=3:
			var p:=Vector3(s*8.31,9.43,6.63)
			push(p,Vector3(.0,s*47.,.0))
			mask(.0,.0,.0,7.67,7.31,2.16,1.47,bright_edge,BR)
			mask(.0,.21,.89,6.33,6.11,1.31,1.31,bright)
			_drop(Vector3(.0,.0,1.51),3.31,HONEY)
			pop()
	joint(J.BOBTAIL,Vector3(5.61,10.71,-9.11))
	mask(6.71,11.11,-12.74,6.67,7.16,5.94,1.73,WARM,PELT)
	slab(7.13,12.21,-14.41,5.91,5.31,4.93,1.34,FUR,PELT)
	box(7.67,14.44,-14.11,3.73,2.03,3.71,PEARL,PELT,Vector3(.0,0,-14))
	joint(J.BODY)
	slab(0,14.01+rise*.51,-2.77,14.67,13.31+rise,14.11,3.81,azure)
	slab(0,17.67+rise,-2.41,14.37,7.67,13.94,3.63,bright)
	box(.0,15.47+rise*.5,4.11,6.21,7.91+rise,1.91,PEARL,PELT)
	slab(.0,13.41+rise*.31,-2.67,15.21,2.41,14.67,3.66,CHESTNUT)
	box(.0,13.41+rise*.31,5.11,3.76,2.67,1.37,AMBER,BR)
	box(.0,13.41+rise*.31,5.81,2.16,1.31,.34,UMBER)
	slab(.0,21.17+rise,-2.34,16.16,3.17,14.16,3.41,WARM,PELT)
	_drop(Vector3(.0,20.74+rise,5.21),3.13,bright)
	# Leave a gap beneath the two streamers for the winding drum and the
	# carrot insignia on the backrest.
	_reload_cart(rise,bright_edge,bright)
	for i:int in [0,1]:
		var p := Vector3(-2.03-1.91*i,22.41+rise,-6.91)
		joint(J.CAPE,p)
		var end:=p+Vector3(-6.33-i*2.71,-.54+i*4.41,-8.77-rank*.53)
		var tail:=end+Vector3(-4.17,-3.11+i*1.41,-6.11)
		var bend:=end.lerp(tail,.51)+Vector3(-.31,-1.17,.0)
		plume([p,p.lerp(end,.53)-Vector3.UP*.81,end,bend,tail,tail+Vector3(-1.74,.73,-1.94)],
			[Vector2(3.13,2.67),Vector2(4.01,2.41),Vector2(4.67,1.81),Vector2(3.93,1.51),Vector2(3.34,1.31),Vector2(1.67,.77)],
			[azure,bright if i%2 else azure,bright,bright,bright_edge],PELT,Vector3.UP)
	for s:int in [-1,1]:
		var shoulder:=Vector3(s*5.34,18.66+rise,-.67)
		var palm:=Vector3(s*(5.61 if path==1 else 3.77),18.31+rise,9.77+s*2.11)
		joint(J.CROSSBOW,shoulder)
		var elbow:=shoulder+Vector3(s*3.67,-1.06,4.41)
		plume([shoulder,elbow,palm],[Vector2(5.73,5.37),Vector2(5.36,5.23),Vector2(4.34,4.67)],
			[bright,azure],PELT,Vector3.UP)
		along(elbow,palm)
		mask(.0,.0,.0,5.67,5.41,2.17,1.07,AMBER,BR)
		mask(.0,.0,.0,5.87,5.61,1.07,1.31,bright)
		pop()
		_glove(palm,s,FUR)
		wedge(palm+Vector3(-s*.51,1.47,1.31),palm+Vector3(-s*2.11,2.44,.73),
			Vector2(1.84,1.83),Vector2(1.41,1.37),PEARL,PELT)
		wedge(palm+Vector3(-s*1.61,-.61,1.14),Vector3(s*1.03,17.31+rise,palm.z),
			Vector2(1.87,2.17),Vector2(1.77,2.23),CHESTNUT)
		push(shoulder+Vector3(s*2.61,.11,1.51),Vector3(0,s*61,s*11))
		_star(Vector3(.0,.0,1.61),1.91,bright_edge)
		pop()
	_rabbit_head(rise,bright,azure)
	_crossbow(rise,bright,bright_edge)

func _reload_cart(rise:float,edge:Color,cloth:Color) -> void:
	joint(J.BODY)
	push(Vector3(.0,14.43+rise*.44,-11.11),Vector3(-7,180,0))
	mask(.0,.0,.0,14.31,13.11+rise,3.77,2.06,UMBER)
	mask(.0,.41,1.47,13.41,11.81+rise,1.71,1.79,CHESTNUT)
	mask(.0,.67,2.44,8.87,7.63,1.11,1.17,LEATHER)
	for s:int in [-1,1]:
		_rivet(s*5.07,4.43,2.41,1.16,edge)
		_rivet(s*5.07,-3.31,2.41,1.16,edge)
	push(Vector3(.0,.47,3.11),Vector3(.0,.0,-37))
	for i in 3:box(.0,.86-i*.99,.0,3.47-1.11*i,1.17,.77,ORANGE if i%2 else edge,BR)
	for s:int in [-1,1]:
		box(s*.46,2.21,.0,.94,1.91,.77,SHAMROCK,0,Vector3(0,0,-s*33))
	pop()
	pop()
	push(Vector3(.0,4.41,-14.07),Vector3(.0,180,0))
	mask(.0,.0,.0,13.21,4.91,3.14,1.31,UMBER)
	mask(.0,.0,1.51,9.44,3.13,1.61,.91,OPAL if path!=2 else SCARLET,GEM)
	box(.0,.57,2.37,6.74,.59,.39,PEARL,Finish.EYE)
	for s:int in [-1,1]:
		mask(s*5.16,.0,1.13,1.77,4.74,3.71,.67,edge,BR)
	pop()
	var pivot:=Vector3(.0,8.91,-15.37)
	joint(J.WIND_KEY if _portable else J.CRANK,pivot)
	push(pivot,Vector3(0,90,0))
	mask(.0,.0,.0,3.77,3.77,9.84,.91,LEATHER)
	for i in 5:
		box(.0,.0,(i-2)*1.34,4.07,4.11,1.19,IVORY if i%2 else WARM,PELT,Vector3(0,0,i*23))
	for s:int in [-1,1]:
		mask(.0,.0,s*4.31,5.21,5.21,1.47,1.11,CHESTNUT)
		box(.0,.0,s*5.11,2.41,2.41,1.11,edge,BR)
	pop()
	push(Vector3(-10.11,14.61+rise*.47,-9.37),Vector3(-17,-8,19))
	joint(J.PACK)
	slab(.0,.0,.0,6.41,9.31,6.11,1.61,UMBER)
	for y in [-4.,3.87]:slab(.0,y,.0,6.74,1.37,6.47,1.47,edge,BR)
	for i in (3 if rank>=2 else 2):
		var x:=2.91*(i%2)-1.41 if i!=2 else .0
		var z:=-.71 if i!=2 else 1.71
		var h:=6.47+i*1.36
		taper(x,h-2.31,z,Vector2(1.71,1.76),Vector2(3.16,3.06),4.87,RUSSET)
		taper(x,h+.57,z,Vector2(3.26,3.16),Vector2(2.41,2.74),1.31,ORANGE)
		for s:int in [-1,1]:
			wedge(Vector3(x,h+1,z),Vector3(x+1.34*s,h+3.71+i*.47,z-i*.11),
				Vector2(1.27,1.33),Vector2(.81,.73),SHAMROCK if s>0 else LIME,0,Vector3.BACK)
	pop()

func _rabbit_head(rise:float,cloth:Color,border:Color) -> void:
	push(Vector3(.0,29.41+rise,-1.91),Vector3(-6,5,-3))
	joint(J.HARE)
	slab(.0,.0,.0,17.83,12.74,15.71,3.71,WARM,PELT)
	slab(.0,.21,.81,18.11,10.47,15.91,3.67,FUR,PELT)
	slab(.0,5.61,-.31,14.74,5.14,13.01,2.53,PEARL,PELT)
	mask(.0,-1.64,7.81,13.36,7.81,3.11,1.81,FUR,PELT)
	for s:int in [-1,1]:
		joint(J.HARE)
		# Three fine tufts rise above a pink cheek, clear of the bowstring.
		for j in 3:
			strip([Vector3(s*6.41,-1.71-j,6.11), Vector3(s*9.11,-1.41-j,5.71),
				Vector3(s*(11.41-j*.74),-.71-j*1.71,5.11)],1.71,1.41,FUR,PELT,.41)
		box(s*7.41,-1.91,7.47,2.47,1.47,1.11,Color("f49798"),PELT)
		push(Vector3(s*8.91,.31,-1.41),Vector3(.0,s*90,0))
		mask(.0,.0,.0,6.71,4.71,1.17,1.31,FUR,PELT)
		strip([Vector3(.0,-1.11,.0),Vector3(s*3.16,-1.69,.26),
			Vector3(s*4.31,-1.47,-.47)],1.31,1.31,WARM,PELT,.51)
		pop()
		mask(s*5.61,-2.11,6.67,6.43,5.14,3.63,1.36,FUR,PELT)
		box(s*6.41,-2.43,8.64,2.61,1.53,.81,SWEET)
		box(s*6.81,-2.01,9.08,1.11,.44,.34,Color("ffded6"))
		joint(J.HARE_EYE,Vector3(s*4.21,.16,9.17))
		mask(s*4.21,.17,9.04,3.74,5.03,1.61,1.06,UMBER)
		mask(s*4.21,.47,9.87,2.93,3.87,.71,.63,TAR)
		box(s*4.21,-1.34,10.01,2.16,.93,.63,LEATHER)
		box(s*3.77,1.03,10.37,1.47,1.44,.41,FUR,Finish.EYE)
		box(s*4.76,-.61,10.23,.66,.61,.34,IVORY)
		joint(J.HARE)
		box(s*4.41,3.07,8.36,3.76,.79,.97,Color("d6b394"),0,Vector3(.0,0,s*14))
		mask(s*1.33,-2.37,9.48,3.61,2.23,1.74,.61,PEARL,PELT)
		box(s*.89,-2.96,10.41,1.97,.44,.53,UMBER,0,Vector3(.0,0,s*17))
		for i in 2:
			link(Vector3(s*6.33,-2.91-i*.53,8.74),Vector3(s*10.91,-2.41-i*1.81,9.11),.31,.37,WARM)

		var root:=Vector3(s*3.61,5.71,-.14)
		joint(J.HARE_EAR,root)
		push(root,Vector3(-12 if s>0 else -17,s*6,-s*(9 if s>0 else 24)))
		var h:=16.73+rank*.81+s*1.03
		var arc:=1.51 if s<0 else .0
		plume([Vector3(0,-1,0),Vector3(0,h*.26,.0),Vector3(0,h*.72,.21),
			Vector3(-s*.21,h*.94,.67+arc),Vector3(-s*.21,h*1.03,.91+arc*1.47)],
			[Vector2(4.11,3.77),Vector2(6.17,4.41),Vector2(6.74,4.71),Vector2(5.43,4.17),Vector2(3.77,3.11)],
			[WARM,FUR,FUR,PEARL],PELT)
		plume([Vector3(0,h*.1,1.74),Vector3(0,h*.36,2.14),Vector3(0,h*.72,2.51),Vector3(-s*.21,h*.93,2.83+arc)],
			[Vector2(2.07,.86),Vector2(3.47,.91),Vector2(3.33,.93),Vector2(2.43,.73)],[PEACH,SWEET],PELT)
		wedge(Vector3(-s*.91,h*.27,2.71),Vector3(-s*1.11,h*.76,3.04),
			Vector2(.77,.31),Vector2(.41,.33),Color("ffd3bc"),PELT,Vector3.BACK)
		if rank>=2:
			var y:=h*(.41 if s>0 else .31)
			slab(.0,y,.51,7.14,2.03,5.54,1.17,cloth)
			_drop(Vector3(.0,y,3.47),1.94,AMBER)
		if rank>=3:
			var p:=Vector3(s*2.71,h*.43,.31)
			for i in 2 if path!=1 else 4:
				var end:=p+Vector3(s*(4.71+i*.74),8.77-i*2.14,-2.91-i*.61)
				_quill(p,end,2.67,border,HONEY)
		pop()
	joint(J.HARE)
	taper(0,-2.07,10.41,Vector2(.61,.81),Vector2(2.31,1.06),1.43,SCARLET)
	inlay([Vector3(-.57,-5.03,.71),Vector3(-1.47,-4.41,1.57),Vector3(-1.71,-3.03,1.67)],
		10.03,.71,UMBER,PELT)
	taper(.0,-4.33,10.41,Vector2(1.26,.43),Vector2(2.27,.44),.94,PINK,PELT)
	box(.0,-3.46,10.47,1.41,.84,.54,FUR,PELT)
	_goggles(5.41,7.14,9.21,AZURE if path!=2 else ORANGE)
	if path==2:
		_star(Vector3(0,7.61,7.94),2.71,AMBER)
	pop()

func _crossbow(rise:float,paint:Color,edge:Color) -> void:
	var z:=15.34
	var h:=18.44+rise
	var span:=15.44+rank*1.31
	var n:=3 if path==1 else 1
	for j in n:
		var lane:=float([0,1,-1][j])
		push(Vector3(lane*4.17,h+absf(lane)*2.41,.0),Vector3(0,lane*9.,0))
		joint(J.CROSSBOW)
		wedge(Vector3(0,-1.11,3.44),Vector3(0,-1.03,20.41),Vector2(4.11,4.17),Vector2(3.77,2.73),UMBER)
		if j!=0:
			# Brass trusses and followers carry the two raised outer rails.
			wedge(Vector3(-lane*4.17,-5.31,11.93),Vector3(0,-1.17,12.34),
				Vector2(2.14,2.13),Vector2(2.76,1.93),AMBER,BR,Vector3.BACK)
			for k in [6.31,16.17]:
				mask(0,-.83,k,4.31,3.87,1.57,.61,paint)
				box(.0,1.04,k,1.41,1.11,1.36,AMBER,BR)
		for s:int in [-1,1]:
			box(s*1.31,.71,12.27,1.03,1.11,15.11,edge,BR)
		if j==0:
			mask(.0,-1.03,z+3.91,5.31,5.37,3.11,1.31,edge,BR)
			_drop(Vector3(.0,-1.27,z+5.47),2.51,paint)
			for s:int in [-1,1]:
				joint(J.CROSSBOW)
				var arm:Array[Vector3]=[Vector3(s*1.21,.0,z+.81),Vector3(s*span*.46,.0,z),
					Vector3(s*span*.81,.0,z-2.11),Vector3(s*span,.0,z-6.67)]
				plume(arm,[Vector2(3.31,3.27),Vector2(3.01,2.77),Vector2(2.43,2.74),Vector2(1.76,2.31)],
					[edge,GOLD,edge],BR,Vector3.UP)
				for k in 3:
					var v:=Vector3(.0,.0,-.87)
					link(arm[k]+v,arm[k+1]+v,1.44,2.91,paint)
				var tip_point:=arm[-1]
				push(tip_point,Vector3(90,0,0))
				ring(0,0,0,1.71,.74,2.81,AMBER,BR,8)
				box(0,0,0,1.37,1.34,3.53,UMBER)
				pop()
				if rank>=2:
					_quill(arm[2],arm[2]+Vector3(s*6.47,1.33,5.21),3.11,paint,HONEY)
					_gear(arm[2]+Vector3(.0,0,1.03),2.47,1.37,8,edge)
				if rank>=3:
					strip([arm[0]+Vector3(.0,-2.33,.0),arm[2]+Vector3(.0,-2.41,1.41),tip_point],
						2.11,2.37,paint,BR,.81)
				joint(J.BOWSTRING,tip_point)
				link(tip_point,Vector3(.0,1.41,6.71),.47,.53,PEARL)
		joint(J.CARROT)
		var front:=24.11+rank*.66
		var r:=1.53 if path==2 else 1.
		box(.0,1.44,14.33,1.41*r,1.47*r,15.74,OAK)
		box(.0,1.44,front-2.17,3.71*r,3.74*r,1.57,PINE,0,Vector3(0,0,45))
		push(Vector3(.0,1.44,front),Vector3(90,0,0))
		# The golden rings trace the grooves of a carrot instead of a square spear tip.
		casing(-2.36,-1.03,1.67*r,2.57*r,1.27*r,ORANGE,0,8)
		casing(-1.03,.21,2.57*r,2.47*r,1.11*r,Color("ff841b"),0,8)
		casing(.21,.67,2.31*r,2.24*r,1.17*r,RUSSET,0,8)
		casing(.67,2.04,2.34*r,1.91*r,1.17*r,ORANGE,0,8)
		casing(2.04,2.51,1.71*r,1.61*r,1.13*r,RUSSET,0,8)
		casing(2.51,3.71*r,1.68*r,.77*r,.71*r,ORANGE,0,8)
		taper(0,4.11*r,0,Vector2(1.64,1.67)*r,Vector2(.23,.27),1.39*r,ORANGE)
		if path==2:
			for i in 4:
				push(Vector3.ZERO,Vector3(0,i*90,0))
				wedge(Vector3(0,-.81,2.37*r),Vector3(0,4.11*r,.33),Vector2(.94,1.61),Vector2(.37,.47),AMBER,BR,Vector3.BACK)
				pop()
			taper(0,4.36*r,0,Vector2(1.53,1.57)*r,Vector2(.19,.21),1.64*r,HONEY,BR)
		pop()
		for s:int in [-1,1]:
			_quill(Vector3(.0,1.44,front-1.41),Vector3(s*4.31*r,3.77,front-6.31),2.27,PINE,SHAMROCK)
			_quill(Vector3(.0,1.44,front-1.41),Vector3(s*1.11*r,5.73,front-6.47),1.97,SHAMROCK,LIME)
			if path==2:
				strip([Vector3(.0,1.44,front+3.01),Vector3(s*3.61,1.44,front-2.11),
					Vector3(s*4.81,1.44,front-3.71)],1.41,1.13,HONEY,BR,.61)
				link(Vector3(.0,1.44,front-1.01),Vector3(s*3.61,1.44,front-2.11),1.61,1.36,RED)
		tip(Vector3(0,1.44,front+(5.17 if path==2 else 4.67)*r))
		pop()

# A compact pressure locomotive. The keys, crank, driver, main tube and
# individual steam cylinders are all separate joints on a single surface.
func _engineer() -> void:
	var plate := HULL if path==0 else VELVET if path==1 else NAVY
	var edge := PETROL if path==0 else SCARLET if path==1 else COBALT
	var polish := AMBER if path!=2 else SILVER
	var energy := CITRUS if path!=2 else OPAL
	var raise := 2.47+(rank-1)*1.11
	_locomotive(plate,edge,polish,energy)
	_gun(plate,polish,energy)
	_engineer_body(edge,polish,raise)
	_driver_head(raise,polish)

func _locomotive(plate:Color,edge:Color,polish:Color,energy:Color) -> void:
	joint(J.BODY)
	slab(.0,5.61,.0,21.11,5.31,28.41,3.47,UMBER)
	slab(.0,7.41,.0,22.11,2.67,29.31,3.47,STEEL,FE)
	slab(.0,10.67,-.64,21.77,6.11,27.81,3.11,plate)
	slab(.0,10.13,-.61,22.41,1.31,28.14,3.14,polish,BR)
	slab(.0,15.44,-2.61,19.73,5.71,22.91,3.61,plate)
	slab(.0,19.14,-3.41,21.93,3.31,22.91,3.46,polish,BR)
	slab(.0,20.14,-4.31,20.41,3.33,22.44,3.61,UMBER)
	slab(.0,20.91,-4.11,18.41,2.76,20.41,3.31,edge)
	for s:int in [-1,1]:
		_wheel(Vector3(s*10.91,6.87,-7.11),s,6.37,J.TRACK)
		_wheel(Vector3(s*10.73,4.73,8.31),s,4.41,J.TRACK,true)
		# Equal throws on the two wheels. The shader follows those pins throughout recoil.
		var aft:=Vector3(s*15.41,6.87,-7.11)
		var fore:=Vector3(s*15.41,4.73,8.31)
		var pin:=Vector3(.0,-1.35,1.81)
		for seat in [aft,fore]:
			joint(J.TRACK,seat)
			var cap:Vector3=seat+pin
			var arm:Vector3=seat-Vector3(s*1.31,0,0)
			link(arm,cap,1.47,1.44,STEEL,FE)
			box(cap.x,cap.y,cap.z,3.74,1.31,1.31,polish,BR)
		joint(J.ENGINE_ROD,aft)
		var rail:=pin+Vector3(s*.77,.0,.0)
		link(aft+rail,fore+rail,1.11,1.36,COPPER,BR)
		link(aft+rail+Vector3(s*.41,.0,.0),fore+rail+Vector3(s*.41,.0,.0),.54,.66,polish,BR)
		for seat in [aft,fore]:
			push(seat+rail,Vector3(0,s*90,0))
			ring(0,0,.0,1.13,.67,1.64,polish,BR,8)
			box(0,0,1.17,1.14,1.14,.74,SMOKE,FE,Vector3(0,0,45))
			pop()
		joint(J.BODY)
		for i in 3:
			var z:=2.81 + i*2.97
			var x:=s*11.24
			push(Vector3(x,15.31,z))
			casing(-2.77,2.11,1.39,1.39,.66,SCARLET,0,8)
			casing(1.97,2.91,1.37,1.03,.67,RED,0,8)
			pop()
			for y in [13.01,17.36]:
				box(x,y,z,3.01,.91,2.46,polish,BR)
			box(x,18.31,z,1.96,1.17,1.83,SMOKE,FE)
			box(x,19.17,z,1.21,.71,1.14,AMBER,BR)
		var exhaust:=Vector3(s*9.44,12.61,-12.31)
		push(exhaust)
		var h:=11.31+rank*1.27
		casing(.0,h-2.11,2.37,2.11,.74,SMOKE,FE,10)
		casing(h-2.17,h+.81,2.14,3.03,.83,plate,FE,10)
		casing(h+.71,h+1.47,3.04,3.17,1.01,polish,BR,10)
		for y in [2.31,h-2.31]:
			casing(y-.41,y+.41,2.41,2.41,.91,GOLD,BR,10)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,i*90,0))
			box(0,h-4.31,2.11,.61,2.21,.51,energy,GEM)
			pop()
		for i in 4:
			joint(J.VAPOUR,Vector3(.0,h+1.37+.071*i,.0))
			mask(.0,h+1.37,.0,3.31,3.21,3.13,.61,IVORY if i%2==0 else SILVER,PELT)
			box(s*1.17,h+2.14,.81,1.87,1.61,1.71,PEARL,PELT)
		pop()
		joint(J.BODY)
		push(Vector3(s*8.47,10.11,12.37),Vector3(.0,s*29,0))
		mask(.0,.0,.0,4.91,4.87,3.14,.87,UMBER)
		mask(.0,.0,1.31,4.13,4.37,2.74,.67,polish,BR)
		mask(.0,.0,2.37,3.33,3.41,1.77,.63,energy,LIT)
		box(.0,.0,3.37,3.94,.66,.67,UMBER)
		pop()
		# Recessed iron service hatches behind the flight of pressure cylinders.
		push(Vector3(s*10.47,15.07,-3.47),Vector3(0,s*90,0))
		mask(0,0,0,10.13,7.47,1.33,1.13,PETROL if path==0 else plate,FE)
		for k in 5:
			box(-3.11+k*1.61,-.33,.73,.91,3.46,.61,SMOKE,FE,Vector3(.0,.0,17))
			box(-3.16+k*1.61,-.13,.93,.34,3.03,.57,energy if k%2 else edge,GEM,Vector3(.0,.0,17))
		pop()
		if rank>=2:
			push(Vector3(s*11.31,16.11,-3.74),Vector3(0,s*90,0))
			mask(.0,.0,.0,9.46,8.81,2.74,2.14,plate)
			joint(J.KEY)
			_gear(Vector3(.0,.0,1.84),4.21,1.14,10,polish)
			pop()
		if rank>=3:
			var p:=Vector3(s*9.87,17.31,-9.14)
			joint(J.PISTON,p)
			for i in 3:
				var b:=p+Vector3(s*i*1.74,i*1.67,-i*.87)
				var v:=b+Vector3(s*4.71,7.11+i*2.11,-4.11)
				along(b,v)
				mask(.0,.0,.0,3.37,3.43,b.distance_to(v),.74,edge,BR)
				box(.0,.0,b.distance_to(v)*.43,3.61,3.67,1.44,polish,BR)
				box(.0,.0,b.distance_to(v)*.51,2.11,2.13,.91,energy,LIT)
				pop()
	# Grille and brass pilot under the barrel.
	joint(J.BODY)
	_gear(Vector3(0,10.31,14.11),3.83,1.44,10,polish)
	for i in range(-4,5):
		var z:=15.11-absf(i)*.61
		box(i*1.84,4.41,z,1.41,6.11,1.47,plate,FE,Vector3(-26,0,i*3.11))
		box(i*1.84,1.94,z+1.31,1.67,1.11,1.37,polish,BR)
	link(Vector3(-8.41,2.11,13.41),Vector3(.0,2.11,16.41),.91,1.11,STEEL,FE)
	link(Vector3(8.41,2.11,13.41),Vector3(.0,2.11,16.41),.91,1.11,STEEL,FE)
	_vent(Vector3(.0,12.67,-14.61),6.61,COPPER)
	# A pressure line runs up from each side of the keyed boiler to
	# a single gauge on the back of the locomotive.
	for s:int in [-1,1]:
		strip([Vector3(s*8.41,13.81,-12.41), Vector3(s*6.11,15.11,-15.44),
			Vector3(s*6.11,20.41,-15.44),Vector3(s*2.41,20.41,-15.44)],1.44,1.41,COPPER,BR,.47)
		box(s*6.11,17.31,-15.47,2.11,1.41,2.17,polish,BR)
	push(Vector3(.0,21.04,-15.24),Vector3(-17,180,0))
	mask(.0,.0,.0,8.41,8.11,3.21,1.71,plate,FE)
	ring(.0,.0,1.66,3.47,1.11,1.76,polish,BR,10)
	mask(.0,.0,1.87,6.31,6.31,.67,1.57,PEARL)
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,-72+36*i))
		box(.0,2.36,2.31,.61,.97,.47,SCARLET if i==0 else UMBER)
		pop()
	joint(J.PRESSURE_DIAL if _portable else J.PISTON)
	box(.0,.97,2.71,.57,2.96,.51,SCARLET)
	box(.0,.0,2.87,1.21,1.21,.53,SMOKE,FE,Vector3(.0,.0,45))
	pop()
	joint(J.KEY,Vector3(.0,12.41,-16.87))
	box(.0,12.41,-16.47,2.11,2.11,6.41,CHESTNUT)
	box(.0,12.41,-18.91,3.87,3.87,2.21,polish,BR)
	for s:int in [-1,1]:
		ring(s*3.87,12.41,-20.31,3.36,1.77,2.31,polish,BR)

func _gun(plate:Color,polish:Color,energy:Color) -> void:
	var bore:=5.17+.31*rank
	push(Vector3(0,17.11,6.11),Vector3(-16,.0,.0))
	joint(J.BODY)
	mask(0.,.0,-1.21,bore*2.61,bore*2.41,7.61,bore*.56,polish,BR)
	mask(0.,.0,.71,bore*2.14,bore*2.14,7.67,bore*.53,SMOKE,FE)
	var n:=12 if rank>=2 else 10
	var length:=17.77+1.37*rank
	joint(J.HOWITZER)
	for s:int in [-1,1]:
		var a:=Vector3(s*bore,.0,2.41)
		var b:=Vector3(s*(bore+1.74),1.71,length*.71)
		strip([a,a+Vector3(s*1.91,1.71,1.71),b,b+Vector3(-s*1.74,0,2.11)],
			1.47,1.74,polish,BR)
		for j in range(1+mini(rank,3)):
			var p:=a.lerp(b,.31+j*.21)
			box(b.x,b.y,p.z,1.91,2.74,1.47,plate,FE)
			box(b.x+s*1.11,b.y,p.z,.47,1.31,.74,energy,LIT)
	# The main tube is turned, with a recessed liner and a flared bronze lip.
	push(Vector3.ZERO,Vector3(90,0,0))
	casing(.11,length*.31,bore+1.37,bore+.33,1.87,GUN,FE,n)
	casing(length*.29,length*.86,bore+.33,bore-.13,1.71,SMOKE,FE,n)
	casing(length*.83,length*1.04,bore-.17,bore+.91,1.67,CHESTNUT,BR,n)
	casing(length*.93,length+1.84,bore+.87,bore+1.27,1.97,polish,BR,n)
	casing(length+1.74,length+2.23,bore+1.27,bore+.97,2.11,HONEY if path!=2 else SILVER,BR,n)
	casing(length*.37,length*.97,bore-1.31,bore-1.14,.61,TAR,FE,n)
	casing(length*.31-.47,length*.31+1.31,bore+.91,bore+.91,1.16,polish,BR,n)
	casing(length*.71-.47,length*.71+1.16,bore+.41,bore+.53,1.11,plate,BR,n)
	pop()
	mask(0,0,length*.41,2.*bore,2.*bore,1.11,bore*.47,INK,FE)
	for i in 5:
		push(Vector3.ZERO,Vector3(.0,.0,i*72+18))
		box(.0,bore*.71,length*.79,.81,.87,length*.31,plate,FE)
		box(.0,bore*.71,length*.91,.91,1.11,.67,polish,BR)
		pop()
	ring(0,0,length*.76,.67*bore,.19*bore,1.31,ORANGE if path!=2 else COOL,GEM,8)
	push(Vector3(0,0,length*.47))
	ring(0,0,0,bore*.51,.81,1.13,energy,LIT,8)
	box(0,0,.54,.39*bore,.39*bore,1.14,ORANGE if path!=2 else AZURE,GEM,Vector3(0,0,45))
	pop()
	tip(Vector3(0,0,length+2.51))
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,i*60))
		var y:=bore+.84
		box(0,y,length*.54,1.66,.84,5.87,EDGE,FE)
		box(0,y+.37,length*.67,1.26,.71,1.21,polish,BR)
		if rank>=2:
			box(.0,y+.11,length*.51,1.63,1.41,6.11,COPPER,BR)
			box(.0,y+.84,length*.51,.63,.47,4.11,energy,Finish.EYE)
			box(.0,bore,length+1.96,1.87,2.48,.84,CHESTNUT,BR)
			box(.0,bore,length+2.44,1.16,1.16,.71,HONEY,BR,Vector3(0,0,45))
		if rank>=3:
			box(.0,y+.87,length*.87,2.11,2.21,4.43,plate,FE)
			box(.0,y+1.74,length*.87,1.43,1.11,1.41,polish,BR)
		if path==1:
			plume([Vector3(.0,y+.47,length*.41),Vector3(.0,y+2.17,length*.83),Vector3(.0,y+4.91,length*1.13)],
				[Vector2(3.61,2.36),Vector2(4.17,1.91),Vector2(.41,.63)],[SCARLET,ORANGE],0,Vector3.UP)
			wedge(Vector3(0,y+2.94,length*.79),Vector3(.0,y+4.97,length*1.07),Vector2(1.47,1.13),Vector2(.17,.31),HONEY,LIT)
		if path==2:
			wedge(Vector3(.0,y+.41,length*.31),Vector3(.0,y+2.31,length*.94),Vector2(4.31,3.71),Vector2(3.23,3.31),SMOKE,FE)
			box(.0,y+3.11,length*.67,1.47,1.14,8.71,COOL,LIT,Vector3(-7,0,0))
			box(.0,y+2.31,length*.94,3.47,3.47,1.87,polish,BR)
			box(.0,y+2.31,length*1.02,2.31,2.37,1.47,OPAL,LIT)
		pop()
	pop()

func _engineer_body(edge: Color,polish: Color,rise:float) -> void:
	joint(J.BODY)
	slab(.0,23.44+rise*.51,-4.41,13.41,10.74+rise,11.11,2.61,edge)
	slab(.0,22.77,-4.41,13.87,2.31,11.61,2.81,CHESTNUT)
	box(.0,22.61,1.41,4.13,2.43,1.31,polish,BR)
	box(.0,22.61,2.11,2.11,1.23,.47,UMBER)
	for s:int in [-1,1]:
		strip([Vector3(s*4.41,23.31,1.61),Vector3(s*3.41,29.11+rise,1.71),
			Vector3(s*4.36,30.11+rise,-6.77),Vector3(s*3.86,22.77,-10.41)],1.43,1.31,UMBER)
		box(s*3.84,25.44,2.44,1.61,1.81,.91,polish,BR)
		var shoulder:=Vector3(s*5.74,27.31+rise,-4.31)
		var bent:=s>0
		var elbow:=shoulder+Vector3(s*5.61,1.63 if bent else -3.31,2.61)
		var wrist:=elbow+Vector3(s*4.11,6.13 if bent else -.44,4.37)
		joint(J.MITTEN,shoulder)
		strip([shoulder,elbow,wrist],5.11,5.47,edge,0,.83)
		along(elbow,wrist)
		mask(.0,.0,.47,5.41,5.31,2.47,1.11,PEARL,PELT)
		mask(.0,.0,1.77,5.16,5.11,1.03,1.11,WARM,PELT)
		pop()
		if bent:
			push(wrist,Vector3(-31,s*24,-13))
			mask(0,0,0,5.47,5.41,5.71,1.17,UMBER)
			for k in 4:
				var x:=(k-1.5)*1.26
				var y:=.91-.14*k
				mask(x,y,1.41,1.23,4.13,3.61,.27,CHESTNUT if k<3 else LEATHER)
				box(x,y+1.24,3.21,1.01,1.01,.27,LEATHER)
			box(-1.89,-.67,3.43,2.91,1.63,1.46,LEATHER,0,Vector3(0,0,17))
			pop()
		else:
			_glove(wrist,s,UMBER)
			var foot:=Vector3(-10.87,13.31,1.67)
			joint(J.BODY)
			push(foot,Vector3(0,-90,0))
			mask(0,0,0,4.47,4.13,3.11,.91,STEEL,FE)
			ring(0,0,1.77,1.37,.76,.87,polish,BR)
			pop()
			joint(J.BRAKE,shoulder)
			wedge(foot+Vector3(-1.18,0,0),wrist,Vector2(2.44,2.36),Vector2(1.16,1.23),STEEL,FE)
			link(wrist,wrist+Vector3(.0,3.17,.43),1.41,1.44,polish,BR)
			mask(wrist.x,wrist.y+3.01,wrist.z+.46,2.97,2.97,2.91,.61,SCARLET)
			joint(J.MITTEN,shoulder)
		push(shoulder+Vector3(s*2.07,.0,1.47),Vector3(0,s*67,0))
		_gear(Vector3(.0,.0,2.03),1.77,.67,8,polish)
		pop()
	joint(J.PACK,Vector3(-6.16,22.41,-6.47))
	_satchel(Vector3(-11.16,21.31,-8.91),-103.)
	joint(J.BODY)
	slab(.0,29.41+rise,-3.77,15.11,3.76,13.74,2.77,VELVET,PELT)
	slab(.0,30.11+rise,-3.67,15.31,2.47,14.17,2.91,SCARLET,PELT)
	for s:int in [-1,1]:
		var p:=Vector3(-5.47,30.11+rise,-9.33)
		joint(J.SCARLET,p)
		var tail:Array[Vector3]=[p]
		for i in 8:
			var k:=i+1.
			tail.append(p+Vector3(-k*(.97+s*.19), k*.24+sin(k*.91+s*.41)*2.71+s*k*.47,-k*1.91))
		strip(tail,1.71,3.71,SCARLET if s>0 else RED,PELT,.84)
		if rank>=3:
			var edge_line:Array[Vector3]=[]
			for v in tail: edge_line.append(v+Vector3(.0,1.51,.0))
			strip(edge_line,1.81,.61,polish,BR,.74)
		var tip_sash:=tail[-1]
		for j in 3:
			box(tip_sash.x,tip_sash.y+(j-1)*1.14,tip_sash.z-1.11,1.47,1.21,3.91 if j==1 else 3.07,VELVET,PELT)

func _driver_head(rise:float,polish:Color) -> void:
	push(Vector3(.0,37.17+rise,-3.91), Vector3(-3,-6,1))
	joint(J.ENGINEER)
	_chibi_face(J.ENGINEER,J.MECHANIC_EYE,PETROL,OPAL)
	var hair:=RUSSET
	slab(.0,1.03,-3.47,17.87,12.41,11.11,2.16,CHESTNUT)
	slab(.0,6.37,-.91,18.27,6.77,16.37,3.61,hair)
	slab(-.43,9.41,-1.74,13.77,3.31,11.61,2.61,ORANGE_STEEL)
	for i in range(-2,3):
		var p:=Vector3(i*2.74,6.77,-1.73)
		var q:=p+Vector3(i*.41,3.17,-3.74)
		strip([p,q,q+Vector3(i*.84,-.73,-4.61),q+Vector3(.31,-3.14,-7.11),
			q+Vector3(-.67,-4.61,-7.87)],3.07,3.61,RUSSET if i%2==0 else LEATHER,0,.57)
	strip([Vector3(3.67,8.63,1.43),Vector3(1.01,11.87,-.87),
		Vector3(-1.44,12.11,-3.91),Vector3(-2.17,11.14,-6.73)],2.74,2.83,ORANGE_STEEL,0,.37)
	for s:int in [-1,1]:
		for i in 4:
			var p:=Vector3(s*(7.34-.61*(i%2)),6.61,-i*2.97+5.11)
			joint(J.LOCKS,p)
			var q:=p+Vector3(s*(1.47+i*.31),-5.77-i*.97,-.31-i*.77)
			var end:=q+Vector3(s*(.37+i*.39),-2.31,-1.61-i*1.17)
			strip([p,p.lerp(q,.57)+Vector3(s*1.33,.0,.87),q,end,
				end+Vector3(s*.87,1.31,-1.67)],3.21,3.81,hair if i%2==0 else LEATHER,0,.46)
		joint(J.ENGINEER)
		box(s*6.71,3.77,6.37,3.33,5.47,3.44,hair,0,Vector3(0,0,-s*13))
	for i in range(-2,3):
		var v:=Vector3(i*2.47,8.71,-.47)
		strip([v,v+Vector3(-.77,2.13,2.67), v+Vector3(1.21,.67,5.11),v+Vector3(1.61,-1.61,7.11)],
			3.11,3.34,hair if i%2 else ORANGE_STEEL,0,.81)
	strip([Vector3(-3.71,8.43,5.41),Vector3(-1.03,5.47,7.17), Vector3(.31,2.74,8.87)],3.33,3.67,hair,0,.59)
	for i in range(-2,3):
		var p:=Vector3(3.27*i,6.81,-6.31)
		joint(J.LOCKS,p)
		plume([p,p+Vector3(.47, -2.47,-3.57),p+Vector3(.87,-6.27,-4.43),
				p+Vector3(1.41,-10.47+absf(i)*.84,-3.07)],
			[Vector2(3.31,3.91),Vector2(4.17,4.57),Vector2(3.86,3.11),Vector2(.44,.84)],
			[LEATHER,hair if i%2==0 else LEATHER,CHESTNUT],0,Vector3.RIGHT)
	joint(J.ENGINEER)
	slab(0,5.74,-.23,19.37,2.93,19.67,3.54,UMBER)
	box(0,6.51,9.74,4.33,1.57,2.14,LEATHER)
	for s:int in [-1,1]:
		push(Vector3(s*4.44,6.97,8.51),Vector3(-21,13*s,-4*s))
		mask(0,0,0,8.41,7.42,3.11,1.21,UMBER)
		mask(0,0,1.34,7.83,7.13,2.31,1.11,polish,BR)
		mask(0,0,2.53,6.43,5.61,1.27,.87,HONEY,BR)
		mask(0,0,3.01,5.17,4.47,.71,.64,VELVET if path==1 else NAVY)
		mask(0,0,3.34,4.63,3.94,.41,.54,ORANGE if path==1 else AZURE,GEM)
		box(-.87,.62,3.63,2.23,.67,.27,PEARL,Finish.EYE,Vector3(0,0,41))
		box(s*4.04,0,.71,1.44,2.76,2.17,polish,BR)
		pop()
	if rank>=2:
		for s:int in [-1,1]:
			push(Vector3(s*9.11,1.91,-1.74),Vector3(.0,s*90,0))
			mask(.0,.0,.0,7.67,7.74,3.71,1.47,HULL,FE)
			_gear(Vector3(.0,.0,2.17),3.11,1.63,8,polish)
			if rank>=3:
				for i in 3:
					var p:=Vector3(s*1.11,i*1.44,.71)
					_quill(p,p+Vector3(s*(5.11+i*.73),4.67+i*1.01,3.34),2.44,SCARLET,polish)
			pop()
	if rank>=3:
		var p:=Vector3(.0,9.37,-4.11)
		joint(J.LOCKS,p)
		strip([p,p+Vector3(2.47,3.47,-2.11),p+Vector3(3.91,3.67,-6.73),p+Vector3(6.71,1.77,-9.37)],
			4.17,4.74,hair,0,.44)
		box(.0,10.41,-5.11,5.61,2.71,5.33,SCARLET)
	pop()

func _chibi_face(head:int,eye:int,iris:Color,glint:Color) -> void:
	joint(head)
	slab(.0,.0,.0,16.41,12.37,14.67,3.11,SHADE_SKIN)
	slab(.0,-.61,1.14,16.77,10.31,14.41,3.31,LIGHT_SKIN)
	slab(.0,-5.01,1.43,13.94,3.73,12.91,2.71,LIGHT_SKIN)
	for s:int in [-1,1]:
		joint(head)
		box(s*7.86,-1.31,1.84,3.21,3.91,3.43,LIGHT_SKIN)
		box(s*6.21,-2.81,7.54,2.74,1.11,1.37,SWEET)
		joint(eye,Vector3(s*4.41,.0,8.34))
		box(s*4.41,.03,8.13,3.47,4.21,1.01,FUR)
		box(s*4.14,.34,8.59,2.91,4.41,.77,INK)
		box(s*4.06,-.36,9.11,2.47,3.01,.66,iris)
		box(s*3.97,-1.41,9.41,2.11,.83,.41,glint,GEM)
		box(s*3.84,.67,9.51,1.03,1.16,.46,PEARL,Finish.EYE)
		box(s*4.61,2.11,8.87,4.31,.86,1.17,INK,0,Vector3(.0,0,s*11))
		joint(head)
		box(s*4.14,3.61,8.31,4.67,.86,1.11,CHESTNUT,0,Vector3(.0,0,s*23))
	joint(J.DRIVER_JAW if head==J.ENGINEER else J.MAGE_JAW,Vector3(0,-1.91,8.13))
	inlay([Vector3(-1.34,-5.11,1.47),Vector3(-2.17,-4.33,2.03),
		Vector3(-2.61,-1.83,2.61)],8.61,1.21,VELVET,0)
	inlay([Vector3(-1.11,-4.86,1.37),Vector3(-1.83,-4.21,1.81),
		Vector3(-1.21,-3.69,.94)],9.23,.36,PINK,0)
	box(-.37,-2.11,9.23,3.61,.53,.46,BONE)
	joint(head)

func _stargazer() -> void:
	var cloth:=Color("31245c") if path==0 else Color("162352") if path==1 else Color("43204f")
	var braid:=Color("823997") if path==0 else Color("4158b0") if path==1 else MULBERRY
	var silk:=Color("7252b3") if path==0 else Color("355dcb") if path==1 else Color("af3884")
	var cape:=Color("328a71") if path==0 else Color("2184a6") if path==1 else Color("713954")
	var snap:=OPAL if path!=2 else Color("ff89ec")
	var rise:=1.04*(rank-1)
	_dais(snap)
	_spellcaster([cloth,silk,cape],rise)
	_witch_hat(cloth,braid,silk,snap,rise)
	_wand(cloth,braid,snap,rise)
	_book(Vector3(-10.14,23.67+rise,12.61),Vector3(-27,29,-6),cloth,AMBER,J.GRIMOIRE,J.SPELL_PAGE)
	var n:=3 if rank==1 else 4 if rank==2 else 6 if path!=2 else 9
	for i in n:
		var a:=TAU*i/n
		var p:=Vector3(sin(a)*15.41,26.61+rise+cos(a*2.)*7.61,cos(a)*14.87)
		if _portable:joint(J.MAGIC_ORBIT,Vector3(.0,p.y,.0))
		else:joint(J.ORBS,p)
		var w:=1.11 if path!=2 else 1.61
		_ice(p,w,snap,AZURE if path!=2 else MAGENTA)
		if path==1:
			_star(p+Vector3(1.11,3.81,1.21),1.34,AMBER,true)

func _dais(snap:Color) -> void:
	joint(J.BASE)
	slab(.0,.77,.0,25.47,1.54,25.41,5.41,SMOKE)
	slab(.0,1.66,.0,26.11,1.19,26.11,5.71,WARM)
	slab(.0,4.16,.0,23.37,4.33,23.37,5.31,Color("8b7f85"))
	slab(.0,5.71,.0,25.31,1.37,25.31,5.41,Color("d9ae82"))
	slab(.0,6.67,.0,25.71,1.16,25.71,5.61,Color("ffe7b5"))
	slab(.0,7.14,.0,19.41,.77,19.41,4.26,SMOKE)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,i*45.,.0))
		box(.0,4.01,11.41,8.53,3.87,.97,WARM)
		_drop(Vector3(.0,4.01,12.11),2.57,snap,AMBER)
		box(.0,7.61,8.41,6.77,.51,.81,GOLD,BR)
		if i%2==0:
			box(5.41,6.71,10.87,2.44,1.77,3.61,PINE)
			box(5.67,7.77,11.34,2.61,1.06,2.47,SHAMROCK)
			box(5.61,4.11,11.91,1.31,4.11,1.17,JADE)
		if rank>=3:
			var p:=Vector3(-4.11,7.44,11.31)
			_ice(p+Vector3(.0,2.61,.0),1.43,snap,AZURE if path!=2 else MAGENTA)
		pop()

func _spellcaster(colors:Array,rise:float) -> void:
	var cloth:Color=colors[0]
	var silk:Color=colors[1]
	var cape:Color=colors[2]
	joint(J.BODY)
	for s:int in [-1,1]:
		push(Vector3(s*3.87,8.41,s*2.11),Vector3(0,s*21,0))
		slab(.0,.61,1.11,5.31,3.14,8.14,1.34,UMBER)
		slab(.0,1.37,1.17,5.14,2.31,8.44,1.31,cloth)
		slab(.0,4.11,.0,4.61,6.41,4.83,1.27,cloth)
		slab(.0,7.31,.0,3.67,4.61,3.73,.77,LIGHT_SKIN)
		slab(.0,4.51,.0,5.17,1.51,5.41,1.07,CHESTNUT)
		_drop(Vector3(.0,4.61,2.67),1.94,AMBER)
		pop()
	slab(.0,20.11+rise*.44,.0,10.87,11.31+rise,9.41,2.11,cloth)
	for i in 11:
		push(Vector3.ZERO, Vector3(0,i*360./11.,0))
		var p:=Vector3(.0,21.14+rise*.4,3.41)
		var end:=Vector3(.0,15.61+sin(i*1.71)*.57,8.17)
		along(p,end)
		var d:=p.distance_to(end)
		box(.0,.0,.0,4.61,1.91,d+.31,cloth if i%2 else silk)
		box(.0,.11,d*.43,4.73,2.16,1.41,PEARL)
		box(.0,.17,d*.34,4.71,2.21,.67,WARM)
		pop()
		pop()
	slab(.0,20.21+rise*.44,.0,12.37,2.41,11.34,2.41,UMBER)
	box(.0,20.41+rise*.44,5.91,4.11,3.11,1.61,AMBER,BR)
	box(.0,20.41+rise*.44,6.81,2.37,1.41,.61,UMBER)
	for i in 3:
		var p:=Vector3(-5.44+i*1.71,19.71+rise*.43,4.63+i*.71)
		box(p.x,p.y,p.z,1.53,2.31,1.57,LEATHER)
		box(p.x,p.y-1.11,p.z,1.66,2.47,1.61,[OPAL,LILAC,GOLD][i],GEM)
		box(p.x,p.y+.17,p.z,1.87,.67,1.83,GOLD,BR)
	for i in range(-4,5):
		var p:=Vector3(i*1.41,26.47+rise,-2.67)
		var end:=Vector3(i*3.11,12.87+absf(i)*1.14,-11.33+absf(i)*1.61)
		joint(J.MANTLE,p)
		var middle:=p.lerp(end,.44)+Vector3(i*.57,.0,-1.67)
		var corner:=end+Vector3(i*.16,-.44,-2.71)
		strip([p,middle,end,corner],3.37,3.11,cape.lightened(.06*(absi(i)%3)),PELT,1.11)
		link(corner,corner+Vector3(.0,-.73,-1.27),3.63,3.54,PEARL,PELT)
		if absi(i)==4:
			strip([p+Vector3(.37*i,.0,.41),middle+Vector3(.39*i,.0,.47),
				end+Vector3(.39*i,.0,.17)],1.17,1.53,PEARL,PELT)
	joint(J.BODY)
	slab(.0,25.81+rise,.0,15.67,3.37,11.74,3.11,cape,PELT)
	slab(.0,26.87+rise,.0,15.14,1.21,11.97,2.67,WARM,PELT)
	_drop(Vector3(.0,25.41+rise,6.01),3.41,COOL)
	var shoulder:=Vector3(-5.91,24.41+rise,.11)
	var wrist:=Vector3(-9.67,22.01+rise,7.41)
	strip([shoulder,shoulder.lerp(wrist,.43)+Vector3(-2.44,-2.11,.0),wrist],4.11,4.17,PEARL)
	_glove(wrist,-1,LIGHT_SKIN)

func _witch_hat(cloth:Color,braid:Color,silk:Color,snap:Color,rise:float) -> void:
	push(Vector3(.0,33.61+rise,.0),Vector3(-1,5,1))
	_chibi_face(J.WIZARD,J.WIZARD_EYE,braid,MAGENTA)
	slab(.0,2.43,-3.61,18.11,11.41,11.61,3.61,PLUM)
	for s:int in [-1,1]:
		joint(J.WIZARD)
		box(s*8.37,-3.36,3.31,1.37,3.11,1.07,AMBER,BR)
		_star(Vector3(s*8.37,-5.47,3.47),1.83,HONEY)
		for i in 5:
			var p:=Vector3(s*(4.16+i*.93),4.61-i*.27,5.41-i*2.31)
			joint(J.LOCKLET,p)
			var end:=Vector3(s*(8.41+i*.49),-4.31-1.81*i,3.67-4.41*i)
			var bend:=p.lerp(end,.5)+Vector3(s*2.17,-.19,2.61)
			var curl:=end+Vector3(s*1.81,1.14,-1.47)
			strip([p,bend,end,curl,curl+Vector3(-.61,1.11,-1.41)],
				4.31,4.41,braid if i%2 else silk,0,.44)
			link(bend+Vector3(.0,.0,1.41),end+Vector3(.0,.0,1.31),1.11,1.11,LILAC)
	for i in range(-2,3):
		var p:=Vector3(i*3.11,5.61,-4.31)
		joint(J.LOCKLET,p)
		strip([p,p+Vector3(-1.14,-6.74,-4.17),p+Vector3(-2.61,-11.71,-5.91),
			p+Vector3(-.76,-15.41,-8.61),p+Vector3(2.11,-16.77,-9.61)],4.16,4.24,silk if i%2 else PLUM,0,.47)
	joint(J.WIZARD)
	for i in range(-2,3):
		var p:=Vector3(i*2.11,6.41,7.74)
		strip([p,p+Vector3(-.61,-1.31,.37),p+Vector3(-1.41,-3.37-.87*(i%2),1.11)],2.61,2.73,braid,0,.73)
	push(Vector3(.0,5.67,-1.61),Vector3(-11,0,-4))
	joint(J.BRIM)
	var r:=14.36+rank*.67
	slab(.0,.0,.0,r*1.94,1.71,r*1.87,r*.46,cloth)
	for i in 16:
		push(Vector3.ZERO,Vector3(.0,22.5*i,.0))
		var w:=r*.41
		var h:=sin(i*.81-.47)*1.47
		link(Vector3(.0,.0,r*.71),Vector3(.0,h+.37,r),w,1.74,cloth)
		box(.0,h+.36,r,w*.94,2.17,1.33,silk)
		box(.0,h-.61,r+.14,w*.91,.74,1.31,AMBER if rank>=2 else PLUM,BR)
		if i in [3,5,10,14]:
			var p:=Vector3(.0,h-.37,r)
			joint(J.TRINKET,p)
			box(.0,h-2.61,r,.81,4.43,.81,GOLD,BR)
			_star(Vector3(.0,h-5.61,r),2.11,AMBER)
			joint(J.BRIM)
		pop()
	# A feathered clasp follows the brim, separate from the swaying pendants.
	joint(J.BRIM)
	for j in range(1+mini(rank,3)):
		var q:=Vector3(9.11,3.11,6.11)
		_quill(q,q+Vector3(5.41+j*1.71,7.11-j*1.31,-2.41-j),2.37,silk,snap)
	_star(Vector3(9.61,3.11,7.41),2.11,HONEY)
	var hood:Array[Vector3]=[Vector3(.0,1.41,.0),Vector3(-.17,6.61,.0),Vector3(-1.67,10.47,-.84),
		Vector3(-4.71,13.41,-1.77),Vector3(-8.31,14.44,-2.34),Vector3(-12.61,13.77,-3.37),
		Vector3(-15.61,11.31,-3.44),Vector3(-16.11,8.37,-3.01)]
	for i in range(1,hood.size()):
		var a:=hood[i-1]
		var b:=hood[i]
		var w:=18.63-i*2.26
		along(a,b,Vector3.BACK)
		mask(.0,.0,.0,w,w,a.distance_to(b)+w*.27,w*.23,cloth)
		pop()
	slab(.0,4.01,.0,17.11,2.73,17.11,4.13,UMBER)
	slab(.0,2.87,.0,17.44,.91,17.44,4.21,AMBER,BR)
	# Model a chain and four stars on the back of the hat. The chain is
	# attached to the brim and swings with the whole head.
	var chain:Array[Vector3]=[Vector3(-10.81,3.14,-3.73),Vector3(-6.01,1.81,-8.07),
		Vector3(-.0,1.17,-9.61),Vector3(6.01,2.47,-7.61),Vector3(9.81,4.11,-3.81)]
	strip(chain,.61,.67,AMBER,BR,.31)
	for i in range(1,4):
		_star(chain[i]+Vector3(.0,.0,-.73),1.81,HONEY)
	push(Vector3(.0,4.23,-9.17),Vector3(0,180,0))
	_drop(Vector3.ZERO,3.41,snap,AMBER)
	pop()
	_star(Vector3(.0,5.01,9.11),4.61,AMBER)
	_drop(Vector3(.0,5.11,10.34),1.88,snap)
	for i in 5:
		var a := i*TAU/5
		push(Vector3(sin(a)*5.87-2.,9.41+sin(2*a)*1.31,cos(a)*5.87),Vector3(0,rad_to_deg(a),0))
		_star(Vector3.ZERO,1.37,HONEY)
		pop()
	for i in 3:
		var p:=Vector3(-7.21+i*3.21,12.37+1.63*(i%2),4.31+i*.86)
		_star(p,1.63-.21*i,HONEY)
	var tip_cap:=hood[-1]
	joint(J.TRINKET,tip_cap)
	link(tip_cap,tip_cap-Vector3.UP*2.71,.87,.93,GOLD,BR)
	_star(tip_cap-Vector3.UP*4.67,2.91,AMBER)
	if rank>=3:
		for i in 3 if path!=2 else 5:
			var p:=Vector3(6.31,3.37,2.61-i*1.37)
			joint(J.BRIM)
			_quill(p,p+Vector3(5.67+i*1.11,9.36-i*1.37,-4.71),3.11,silk,snap)
	pop()
	pop()

func _ice(p:Vector3,r:float,light:Color,base:Color) -> void:
	push(p,Vector3(0,33,-7))
	for i in range(-3,4):
		var w:=r*(1.94-.47*absi(i))
		slab(.0,r*.56*i,.0,w,r*.59,w,w*.23,base.lerp(light,.57+i*.13),GEM)
	box(.0,r*.19,r*.87,r*.41,r*1.47,.33*r,PEARL,LIT,Vector3(0,0,-11))
	pop()

func _wand(cloth:Color,braid:Color,snap:Color,rise:float) -> void:
	var shoulder:=Vector3(5.41,24.41+rise,.0)
	var hand:=Vector3(11.11,28.91+rise,7.11)
	joint(J.SPELL,shoulder)
	var elbow:=Vector3(8.41,24.87+rise,3.37)
	strip([shoulder,elbow,hand],4.67,4.71,PEARL,PELT,.81)
	along(elbow,hand)
	mask(.0,.0,1.07,4.61,4.63,3.47,.91,cloth)
	pop()
	_glove(hand,1,LIGHT_SKIN)
	push(hand,Vector3(11,0,-19))
	box(.0,.31,1.71,1.83,21.44,1.81,UMBER)
	for i in [-9,-3,3,8]:
		box(.0,i,1.71,2.41,1.57,2.43,AMBER,BR)
	box(.0,10.31,1.71,4.31,2.33,4.34,GOLD,BR)
	for s:int in [-1,1]:
		strip([Vector3(.0,10.11,1.71),Vector3(s*3.61,12.41,1.71),
			Vector3(s*4.14,15.61,1.71),Vector3(s*3.77,16.74,1.71)],1.44,1.63,AMBER,BR,.67)
	var end:=Vector3(.0,15.71,1.71)
	_ice(end,3.16+rank*.16,snap,AZURE if path!=2 else braid)
	for s:int in [-1,1]:
		var mote:=end+Vector3(s*4.81,3.61+s*1.47,-1.17)
		box(mote.x,mote.y,mote.z,1.54,3.31,1.67,snap,GEM,Vector3(.0,0,s*32))
		box(mote.x-.41,mote.y+.41,mote.z+.73,.67,1.74,.63,PEARL,GEM,Vector3(.0,0,s*32))
	for s:int in [-1,1]:
		link(Vector3(s*3.41,12.41,1.71),Vector3(s*2.17,15.41,4.79),1.34,1.31,GOLD,BR)
		link(Vector3(s*2.17,15.41,4.79),Vector3(.0,16.81,5.41),.96,1.11,AMBER,BR)
	_drop(Vector3(.0,16.41,5.31),2.87,snap)
	if rank>=2:
		ring(.0,15.67,1.71,5.17,.73,.88,HONEY,BR,10)
		for s:int in [-1,1]:
			_ice(Vector3(s*4.63,15.67,1.74),1.37,snap,AZURE)
	if rank>=3:
		for i in 5:
			var a:=(i-2)*.77
			var p:=Vector3(sin(a)*5.91,15.67+cos(a)*5.91,1.81)
			var shard:=p+Vector3(sin(a)*4.47,cos(a)*4.41,.64)
			link(p,shard,1.11,1.11,AMBER,BR)
			_ice(shard,1.11 if path!=2 else 1.77,snap,braid if path==2 else COBALT)
	if path==1:
		for i in 7:
			var a:=-.7+.55*i
			var p:=Vector3(cos(a)*7.47,15.67+sin(a)*7.47,1.77)
			box(p.x,p.y,p.z,1.71,4.43,1.31,HONEY,BR,Vector3(.0,.0,rad_to_deg(a)))
	tip(Vector3(.0,16.41,6.81))
	pop()

func _book(p:Vector3,turn:Vector3,cloth:Color,edge:Color,book_joint:int,page_joint:int) -> void:
	push(p,turn)
	joint(book_joint)
	box(.0,.0,.0,1.67,8.61,2.14,UMBER)
	for s:int in [-1,1]:
		push(Vector3(s*.16,.0,.0),Vector3(.0,-s*27,0))
		joint(book_joint)
		box(s*3.67,.0,.0,7.41,8.77,1.47,cloth)
		box(s*3.67,.0,-1.11,6.91,8.43,1.63,PEARL)
		for y in [-3.71,3.71]:
			box(s*6.43,y,.13,2.11,1.54,1.77,edge,BR)
			box(s*3.41,y,.0,6.14,.61,1.66,edge,BR)
		_star(Vector3(s*3.71,.0,.84),2.06,edge)
		box(s*6.74,.0,.31,.63,7.03,1.16,edge,BR)
		for i in 4:
			box(s*3.41,(i-1.47)*1.31,-1.91,4.61-(i%2)*1.44,.37,.24,GOLD)
		pop()
	joint(page_joint,Vector3(.0,.0,-2.07))
	box(3.41,.0,-2.07,6.77,8.11,.34,IVORY)
	for j in 3: box(3.47,(j-1)*1.41,-2.29,4.31-j*.41,.41,.31,GOLD)
	pop()

func _professor() -> void:
	var shadow:=HULL if path==0 else SAPPHIRE if path==1 else Color("503450")
	var mantle:=PETROL if path==0 else COBALT if path==1 else VELVET
	var plume:=LAGOON if path==0 else AZURE if path==1 else SCARLET
	var feather:=OPAL if path!=2 else HONEY
	var pulse:=COOL if path!=2 else GOLD
	var height:=33.01+.97*rank
	_storm_perch(shadow,pulse,feather)
	_owl_body(shadow,mantle,plume,feather,height)
	_field_notes(shadow,plume,pulse,height)
	_owl_head(shadow,mantle,plume,feather,height)
	_voltaic_glyph(pulse,feather,height)
	_book(Vector3(.0,20.11,12.11),Vector3(-31,0,0),shadow,AMBER,J.VOLUME,J.LEAF)
	var nib:=Vector3(-5.61,24.73,11.41)
	joint(J.QUILL,nib)
	strip([nib,nib+Vector3(-3.17,3.11,1.41),nib+Vector3(-9.71,5.71,1.14)],.79,.81,GOLD,BR)
	for i in 4:
		var p:=nib+Vector3(-2.73-i*1.13,2.43+i*.76,1.17)
		_quill(p,p+Vector3(-4.67,4.41-i*.47,.37),1.71,plume,PEARL)
	if rank>=2:
		for s:int in [-1,1]:
			var at:=Vector3(s*13.71,22.16,5.71)
			joint(J.SCROLL,at)
			push(at,Vector3(.0,s*29,-s*9))
			for i in 2:
				var y:=i*-8.61
				box(.0,y,.0,6.33,1.64,1.74,WARM)
				for k:int in [-1,1]:
					box(k*3.21,y,.0,1.11,1.94,1.91,GOLD,BR)
			box(.0,-4.11,-.43,5.31,8.41,.91,PEARL)
			motif(["..###",".###.","#####","..##.",".##..",".#..."],Vector3(.0,-4.11,.04),.81,.44,mantle)
			pop()

func _storm_perch(shadow:Color,pulse:Color,feather:Color) -> void:
	joint(J.BASE)
	slab(.0,.86,.0,25.93,1.71,25.94,6.44,UMBER)
	slab(.0,2.17,.0,27.37,1.31,27.37,6.51,GOLD,BR)
	slab(.0,3.47,.0,23.41,1.87,23.41,5.71,shadow)
	slab(.0,4.71,.0,20.21,1.21,20.21,4.74,AMBER,BR)
	slab(.0,8.43,.0,13.77,6.41,13.77,3.17,pulse,GEM)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,i*45.,.0))
		strip([Vector3(.0,4.21,7.47),Vector3(.0,8.44,5.61),Vector3(.0,12.37,7.11)],1.31,1.31,UMBER)
		if i%2:
			var p:=Vector3(.0,4.47,12.31)
			box(p.x,3.67,p.z,5.71,4.67,6.11,shadow)
			mask(p.x,5.61,p.z,6.17,2.11,6.17,.74,AMBER,BR)
			box(.0,10.01,p.z,2.76,8.07,2.76,pulse,LIT)
			for j in 4:
				box(.0,7.31+j*1.66,p.z,3.97,.87,4.03,GOLD,BR)
			_ice(p+Vector3(.0,10.44,.0),1.34,feather,pulse)
		else:
			box(.0,2.67,12.11,3.11,3.21,2.41,UMBER)
			_drop(Vector3(.0,3.04,13.47),2.14,feather)
		pop()
	joint(J.BODY)
	slab(.0,12.31,.0,17.11,1.91,17.11,3.71,UMBER)
	slab(.0,13.41,.0,18.11,1.43,18.11,4.11,GOLD,BR)
	box(.0,15.11,-.11,21.11,3.67,4.16,CHESTNUT)
	for s:int in [-1,1]:
		box(s*9.77,15.11,-.11,2.31,4.36,4.47,AMBER,BR)
		for i in 3:
			var x:=s*4.16+(i-1)*1.31
			strip([Vector3(x,19.11,-1.11),Vector3(x,16.91,1.71),Vector3(x,15.61,3.71),
				Vector3(x,14.37,2.87)],1.36,1.47,GOLD,BR,.51)

func _owl_body(shadow:Color,mantle:Color,plume:Color,feather:Color,h:float) -> void:
	joint(J.BODY)
	slab(.0,23.31,-1.16,16.43,13.11,15.11,3.17,shadow,PELT)
	mask(.0,23.06,3.61,15.11,12.31,7.11,3.11,WARM,PELT)
	for i in 3:
		var n:=4-i
		for k in n:
			var x:=(k-(n-1)*.5)*3.07
			var p:=Vector3(x,28.61-3.11*i,6.31)
			_quill(p,p-Vector3(.0,5.44,-2.31),3.71,WARM if i%2==0 else PEARL,FUR)
	slab(.0,h-5.11,-1.71,17.67,4.67,15.41,3.61,mantle)
	_drop(Vector3(.0,h-6.84,7.71),3.61,feather)
	for s:int in [-1,1]:
		var p:=Vector3(s*5.71,h-6.61,-1.87)
		joint(J.FLIGHT,p)
		var reach:=4.41+rank*1.77
		var lift:=-7.47+rank*1.77 + (5.11 if path==1 else .0)
		var elbow:=p+Vector3(s*reach,lift,-3.74)
		strip([p,elbow,elbow+Vector3(s*2.41,-4.71,-3.41)],4.47,5.01,mantle,PELT,.61)
		for k in 7:
			var u:=k/6.
			var v:=p.lerp(elbow,u)+Vector3(.0,-1.33,2.74-u*1.61)
			var end:=v+Vector3(s*(1.94+u*4.11),-9.33+rank*.67+u*5.11,-6.11-u*5.67)
			var tip_feather:=end + Vector3(.0,-1.67,-1.71)
			strip([v,v.lerp(end,.51)+Vector3(.0,-.77,.81),end,tip_feather],3.11,3.03,
				shadow if k%2 else mantle,PELT,.53)
			link(end,tip_feather,3.14,3.07,HONEY,BR)
			var front:=v+Vector3(s*.37,.71,1.11)
			strip([front,v.lerp(end,.51)+Vector3(s*.31,.61,2.11),
				v.lerp(end,.73)+Vector3(s*.63,.37,1.34)],2.97,2.91,plume if k%2 else mantle,PELT,.66)
			_quill(v+Vector3(.0,1.04,1.14),v.lerp(end,.46)+Vector3(s*.77,1.61,1.47),3.17,mantle,feather)
		strip([p+Vector3(.0,.0,3.47),elbow+Vector3(.0,.41,2.31),elbow+Vector3(s*1.44,-.77,.11)],
			1.54,1.67,AMBER,BR,.57)
		if rank>=3:
			for i in 4:
				var root:=elbow+Vector3(.0,-i*1.31,.71-i*1.33)
				var end:=root+Vector3(s*(6.61-i*.71),9.61+lift-i*2.31,-4.41)
				_quill(root,end,3.01,plume,feather)
				strip([root,end,end+Vector3(s*.67,-.17,-1.37)],.57,.61,feather,LIT,.41)
	for i in range(-2,3):
		var start:=Vector3(i*2.71,21.47,-6.11)
		joint(J.FLIGHT,start)
		var end:=start+Vector3(i*1.34,-6.71,-9.41+absf(i)*1.47)
		_quill(start,end,4.17,mantle if i%2 else shadow,plume)
		link(end,end+Vector3(i*.17,-.57,-1.31),3.44,1.31,HONEY,BR)

func _field_notes(shadow:Color,plume:Color,pulse:Color,h:float) -> void:
	# Weather charts hang from a cross-body strap. Both feathers in the
	# inkwell flex with the buckle instead of following the flapping wing.
	joint(J.BODY)
	push(Vector3(.0,23.67,-9.21),Vector3(.0,180,-19))
	box(.0,1.04,.31,2.44,11.31,1.31,UMBER)
	box(.0,2.47,.97,3.64,3.37,1.17,AMBER,BR)
	box(.0,2.47,1.67,2.01,1.94,.64,CHESTNUT)
	push(Vector3(.0,-2.57,1.97),Vector3(.0,90,0))
	mask(.0,.0,.0,4.21,4.21,12.04,1.11,PEARL,PELT)
	box(.0,.0,.0,4.41,4.41,2.17,LEATHER)
	box(.0,.0,-2.17,2.03,2.24,.74,AMBER,BR)
	for s:int in [-1,1]:
		box(.0,.0,s*6.14,2.41,2.47,.47,WARM)
		box(.0,.0,s*6.47,1.17,1.14,.44,CHESTNUT)
	pop()
	pop()
	push(Vector3(-9.41,22.41,-8.31),Vector3(-23,0,19))
	joint(J.BODY)
	box(1.41,.0,1.61,4.14,1.81,4.14,CHESTNUT)
	slab(.0,.0,.0,4.71,7.11,4.67,1.16,shadow)
	slab(.0,3.33,.0,5.34,1.41,5.41,1.13,AMBER,BR)
	for s:int in [-1,1]:
		var nib:=Vector3(s*.83,2.91,.0)
		joint(J.PENDULUM,nib)
		var end:=nib+Vector3(s*3.21,9.71+s*1.71,-2.67)
		_quill(nib,end,2.41,PEARL,WARM)
		link(nib,end+Vector3(.0,-1.47,-.47),.61,.74,GOLD,BR)
	pop()
	# A secondary storm globe is supported by its own brass bracket.
	var globe:=Vector3(15.41,h-3.11,4.41)
	joint(J.BODY)
	strip([Vector3(6.41,h-8.61,.31),globe+Vector3(-3.61,-6.41,-1.74),
		globe+Vector3(.0,-5.47,.0),globe],.93,1.07,AMBER,BR,.36)
	push(globe)
	mask(.0,.0,.0,5.37,5.31,4.43,1.31,plume,GEM)
	mask(.0,.0,1.47,4.47,4.61,2.74,1.17,pulse,GEM)
	box(-.77,.84,2.87,1.17,1.17,.81,PEARL,Finish.EYE)
	joint(J.TURNTABLE)
	ring(.0,.0,.0,4.57,.61,.81,AMBER,BR,10)
	push(Vector3.ZERO,Vector3(74,0,27))
	ring(.0,.0,.0,4.33,.71,.91,HONEY,BR,10)
	pop()
	pop()

func _owl_head(shadow:Color,mantle:Color,plume:Color,feather:Color,h:float) -> void:
	push(Vector3(.0,h,.0))
	joint(J.PROFESSOR)
	slab(.0,.0,.0,21.73,13.71,17.61,4.11,shadow,PELT)
	slab(.0,4.31,-.11,21.17,9.34,17.44,3.71,mantle,PELT)
	slab(.0,8.11,-.31,16.44,3.73,14.41,3.47,plume)
	for s:int in [-1,1]:
		for i in range(2+mini(rank,3)):
			var p:=Vector3(8.71*s,3.74-i*1.47,4.71)
			var q:=p+Vector3(s*(4.11+i*.71),2.47-i*.91,-1.41)
			_quill(p,q,2.47,mantle,feather)
			link(p+Vector3.BACK,q+Vector3.BACK,.61,.71,AMBER,BR)
	slab(.0,8.97,-.31,11.31,3.87,11.43,2.61,AMBER,BR)
	for i in range(-3,4):
		var p:=Vector3(i*2.47,7.47,-4.74+absf(i)*.44)
		strip([p,p+Vector3(i*.21,-1.76,-3.71),p+Vector3(i*.31,-6.67,-5.11),
			p+Vector3(.0,-11.61+absf(i)*1.14,-4.41)],
			3.33,3.31,plume if i%2 else mantle,PELT,.41)
		var mid:=p+Vector3(i*.23,-3.71,-5.57)
		strip([mid,mid+Vector3(.0,-2.19,-.74),mid+Vector3(.0,-4.93,.17)],1.37,1.66,shadow,PELT,.46)
		box(mid.x,mid.y-5.01,mid.z+.11,2.74,1.24,2.14,AMBER,BR)
	strip([Vector3(-10.77,5.71,-4.67),Vector3(-6.61,5.71,-10.01),
		Vector3(6.61,5.71,-10.01),Vector3(10.77,5.71,-4.67)],1.14,1.31,AMBER,BR,.57)
	for s:int in [-1,1]:
		joint(J.PROFESSOR)
		push(Vector3(s*5.41,.17,7.67), Vector3(-7,s*14,-s*3))
		mask(.0,.0,.0,12.74,12.11,4.11,2.81,WARM,PELT)
		mask(.0,.17,1.73,11.84,11.31,2.41,2.71,PEARL,PELT)
		ring(.0,.19,2.41,5.11,1.47,2.14,AMBER,BR,12)
		ring(.0,.19,3.04,4.37,.71,1.17,CHESTNUT,BR,12)
		joint(J.PROFESSOR_EYE)
		mask(-s*.61,.17,2.47,6.97,7.41,2.61,1.76,TAR)
		mask(-s*.61,.11,3.47,5.64,6.11,1.66,1.43,plume,GEM)
		mask(-s*.77,.37,4.11,3.97,4.67,1.44,1.01,TAR)
		box(-s*1.34,1.36,4.91,1.63,1.81,.71,FUR,LIT)
		box(s*.47,-1.17,4.91,1.03,1.11,.71,feather,Finish.EYE)
		pop()
		var crest:=Vector3(s*1.13,3.67,10.47)
		joint(J.TUFT,crest)
		var tip_quill:=Vector3(s*15.31,8.41,2.67)
		var mid:=Vector3(s*6.11,6.31,11.41)
		strip([crest,mid,Vector3(s*11.61,7.11,7.74),tip_quill],2.83,2.87,AMBER,BR,.54)
		strip([crest+Vector3(.0,.91,.0),mid+Vector3(.0,1.11,.0),
			tip_quill+Vector3(.0,1.41,.0)],2.04,2.54,plume,PELT,.34)
		for k in 3:
			var p:=Vector3(s*8.71,3.31-k*2.67,5.11)
			_quill(p,p+Vector3(s*(5.11-k),-3.61-k*1.36,-5.11),3.47,mantle,plume)
		if rank>=2:
			for i in 2 if rank==2 else 3:
				var p:=Vector3(s*7.81,6.34,1.38-i*1.31)
				_quill(p,p+Vector3(s*(5.61+i*1.16),6.67+rank-i*2.21,-4.16-i*1.31),3.11,mantle,HONEY)
	joint(J.PROFESSOR)
	box(.0,1.41,10.41,3.43,1.01,2.17,AMBER,BR)
	mask(.0,-1.37,11.11,4.17,4.47,4.31,1.01,GOLD)
	box(.0,-2.61,12.87,2.74,3.24,3.71,AMBER,BR, Vector3(-11,0,0))
	box(.0,-4.41,13.47,1.47,1.71,1.71,UMBER)
	_drop(Vector3(.0,6.47,8.83),3.16,feather)
	pop()

func _voltaic_glyph(pulse:Color,feather:Color,h:float) -> void:
	var p:=Vector3(.0,h+16.31,.0)
	var r:=3.41+rank*.44
	joint(J.LIGHTNING,p)
	for i in range(-2,3):
		var w:=r*(2.-.24*absi(i)-.11*i*i)
		slab(.0,p.y+i*r*.39,.0,w,.41*r,w,w*.24,feather if i==0 else pulse,LIT if absi(i)<2 else GEM)
	for i in 4:
		push(p,Vector3(0,i*90,0))
		box(.0,.0,r,1.11*r,1.11*r,.86,SAPPHIRE,GEM,Vector3(0,0,45))
		box(.0,.0,r+.61,.67*r,.67*r,.74,AMBER,BR,Vector3(0,0,45))
		box(.0,.0,r+1.17,.36*r,.36*r,.54,feather,CORE,Vector3(0,0,45))
		pop()
	tip(p)
	joint(J.TORUS,p)
	push(p,Vector3(67,0,-21))
	ring(0,0,0,r+1.11,.61,.77,feather,LIT,12)
	for i in 4:
		var a:=TAU*i/4.
		box(cos(a)*(r+1.11),sin(a)*(r+1.11),0.,1.17,1.31,1.24,PEARL,CORE)
	if rank>=3:
		pop()
		push(p,Vector3(31,0,24))
		ring(.0,.0,.0,r+2.16,.73,.87,HONEY,BR,12)
	if path!=0:
		for i in 6:
			var a:=TAU*i/6.
			var point:=Vector3(sin(a)*10.31,cos(a)*10.31,.0)
			strip([point*.57,point+Vector3(1.17,-1.11,1.61),point*.94+Vector3(-1.11,1.11,-1.63)],
				.61,.73,feather,LIT,.51)
	pop()

# The telescope uses a coaxial mask with a bright sliver of corona,
# an equatorial mount and two fold-out, articulated photovoltaic panels.
func _eclipse() -> void:
	var paint:=Color("f27113") if path==0 else SCARLET if path==1 else VIOLET
	var metal:=AMBER if path!=2 else SILVER
	var glass:=AMBER if path==0 else Color("ff6b2c") if path==1 else MAGENTA
	var core:=CITRUS if path!=2 else OPAL
	var h:=24.67+(rank-1)*1.46
	_starmap(paint,metal)
	_surveyor(paint,metal,h)
	_planetarium(h,paint,metal,glass,core)
	_telescope(Vector3(6.37,h,1.67),6.31+rank*.34,paint,metal,glass,core,true)
	if path==2:
		for s:int in [-1,1]:
			var p:=Vector3(6.37+s*7.67,h+6.21,8.71)
			joint(J.BODY)
			link(p,Vector3(6.37,h,1.67),2.47,2.43,SMOKE,FE)
			_telescope(p,3.11,paint,metal,glass,core,false)

func _starmap(paint:Color,metal:Color) -> void:
	joint(J.BODY)
	slab(.0,5.61,.0,22.77,7.11,22.71,5.44,NAVY,FE)
	slab(.0,8.41,.0,24.41,2.67,24.47,5.91,metal,BR)
	slab(.0,9.91,.0,23.74,1.76,23.74,5.71,PEARL)
	slab(.0,10.87,.0,20.77,1.41,20.71,4.36,HULL)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45.,0))
		joint(J.BODY)
		if i%2==0:
			mask(.0,5.41,10.91,8.11,5.36,2.34,1.31,SILVER)
			box(.0,5.37,12.37,6.67,3.41,1.24,SMOKE)
			for k in 5:
				box(-2.57+k*1.26,5.37,13.11,.69,1.83,.31,
					OPAL if k<rank else EDGE, Finish.EYE if k<rank else FE)
		else:
			push(Vector3(.0,6.67,11.67),Vector3(-31,0,0))
			mask(.0,.0,.0,6.71,11.17,4.37,1.11,PEARL)
			box(.0,-1.14,1.67,6.91,2.77,1.47,paint)
			box(.0,2.11,2.31,2.41,2.37,1.37,GUN,FE,Vector3(0,0,45))
			pop()
			slab(.0,1.16,14.31,7.11,2.31,6.67,1.37,SMOKE,FE)
			slab(.0,2.67,14.31,6.77,1.37,6.47,1.24,STEEL,FE)
		pop()
	for s:int in [-1,1]:
		var root:=Vector3(s*8.74,13.61,-6.41)
		joint(J.SAILPLANE,root)
		push(root,Vector3(34,-s*24,s*13))
		box(s*3.36,.0,.0,7.41,1.31,1.31,STEEL,FE)
		var n:=2 if rank<3 else 3
		for i in n:
			var x:=s*(7.31+i*3.87)
			box(x,.0,.0,3.67,1.11,12.47,metal,BR)
			for k in 4:
				var z:=(k-1.5)*3.01
				box(x,.16,z,3.31,1.47,2.74,SAPPHIRE if (i+k)%2 else Color("37198f"),GEM)
				box(x,.97,z,2.97,.21,.17,COOL,GEM)
		pop()
	joint(J.BODY)
	slab(5.91,15.31,.0,11.01,8.44,10.61,2.33,PEARL)
	slab(5.91,13.11,.0,11.71,1.74,11.33,2.41,paint)
	for s:int in [-1,1]:
		box(6.17+s*3.81,19.41,.31,2.31,9.67,4.61,HULL,FE)
		# Rails connect the pivot carriage to the focuser. The sliding
		# collars below sit on the same axis as the optical group.
		box(6.17+s*4.41,17.61,3.11,1.31,1.37,13.41,metal,BR)
		box(6.17+s*4.41,17.61,9.11,1.74,2.37,1.61,SMOKE,FE)
	push(Vector3(11.61,18.11,.41),Vector3(0,90,0))
	_gear(Vector3.ZERO,3.71,1.74,8,metal)
	pop()

func _surveyor(paint:Color,metal:Color,h:float) -> void:
	push(Vector3(-6.71,h-7.74,-2.31))
	joint(J.BODY)
	for s:int in [-1,1]:
		var x:=s*2.87
		mask(x,-2.77,.0,4.47,8.41,5.47,1.14,FUR)
		mask(x,-4.63,1.33,4.47,4.67,8.47,1.11,CHROME,FE)
		mask(x,-5.71,1.81,4.67,2.41,8.71,.67,SMOKE)
		box(x,-3.61,4.41,4.43,1.47,2.47,paint)
	slab(.0,2.41,.0,11.11,9.21,10.61,2.43,SILVER)
	slab(.0,3.31,.0,11.87,7.41,10.14,2.47,FUR)
	slab(.0,6.74,.0,12.67,1.81,11.41,2.67,metal,BR)
	box(.0,2.47,5.47,7.41,4.21,1.74,STEEL)
	box(.0,2.47,6.47,6.71,3.44,1.11,TAR)
	box(-1.41,2.76,7.11,2.91,2.17,.77,AZURE,GEM)
	for i in 3:
		box(1.17+i*.77,2.67,7.11,.61,1.37,.71,[SCARLET,AMBER,OPAL][i],LIT)
	mask(.0,3.17,-6.91,12.71,14.77,5.41,1.84,STEEL)
	mask(.0,3.71,-8.41,12.36,13.17,3.67,1.74,FUR)
	for s:int in [-1,1]:
		var x:=s*4.31
		box(x,3.74,-10.44,2.14,10.37,1.37,paint)
		box(x,-2.73,-9.03,3.14,1.47,2.73,SMOKE,FE)
	push(Vector3(.0,4.71,-10.14),Vector3(.0,180,0))
	_vent(Vector3.ZERO,5.91,STEEL)
	pop()
	for s:int in [-1,1]:
		var plug:=Vector3(s*6.17,11.71,-6.11)
		cable([plug,plug+Vector3(s*.61,-2.41,-4.81),Vector3(s*6.34,3.81,-12.03),
			Vector3(s*4.17,1.31,-11.71),Vector3(s*3.41,-.47,-9.67)],1.21,paint,SMOKE)
		box(s*5.73,9.31,-10.77,1.74,1.63,1.91,metal,BR)
	var screen:=Vector3(.0,-.67,8.47)
	mask(screen.x,screen.y,screen.z,11.33,6.41,3.91,1.31,SMOKE)
	push(screen,Vector3(-27,0,0))
	box(.0,1.03,2.21,10.87,3.11,1.71,STEEL)
	for k in 5:
		box((k-2)*1.91,1.44,3.17,1.61,1.33,.61,[AZURE,OPAL,COOL,AMBER,RED][k],GEM)
	pop()
	for s:int in [-1,1]:
		var shoulder:=Vector3(s*4.61,4.16,.31)
		var elbow:=Vector3(s*7.44,1.11,3.14)
		var hand:=Vector3(s*4.41,2.37,8.61)
		joint(J.CABLE,shoulder)
		strip([shoulder,elbow,hand],4.11,4.41,PEARL,0,.81)
		along(elbow,hand)
		mask(.0,.0,.47,4.11,4.14,2.21,1.11,paint)
		pop()
		_glove(hand,s,SMOKE)
	# A reflection motif in the dark glass keeps the astronaut legible from afar.
	push(Vector3(.0,14.67,.0),Vector3(-7,11,-3))
	joint(J.PILOT)
	slab(.0,.0,.0,18.41,12.87,16.61,3.41,FUR)
	slab(.0,5.67,.0,15.11,5.47,13.74,3.11,SILVER)
	slab(.0,7.47,.0,11.71,3.33,11.47,2.34,FUR)
	push(Vector3(.0,.44,-8.34),Vector3(0,180,0))
	mask(.0,.0,.0,11.47,10.84,1.81,1.97,HULL,FE)
	ring(.0,.0,1.41,4.16,1.16,2.41,paint,BR,10)
	ring(.0,.0,2.47,3.94,.77,.87,metal,BR,10)
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,i*72))
		box(.0,2.44,1.97,.87,2.74,1.14,metal,BR,Vector3(.0,0,14))
		pop()
	mask(.0,.0,2.41,3.21,3.27,1.61,.84,metal,BR)
	box(.0,.0,3.31,1.41,1.44,.51,OPAL,GEM,Vector3(0,0,45))
	pop()
	mask(.0,.0,5.47,17.74,13.71,5.47,3.11,paint)
	mask(.0,.0,6.71,16.41,12.47,5.21,2.83,metal,BR)
	mask(.0,.0,8.17,15.37,11.74,3.67,2.43,INK)
	mask(.0,.0,9.41,13.74,10.41,2.41,2.27,Color("131342"),Finish.NEBULA)
	box(.0,-3.67,10.66,9.14,1.47,.57,SAPPHIRE,GEM)
	box(1.17,-2.71,10.66,5.11,.71,.61,AZURE,GEM)
	for s:int in [-1,1]:
		box(s*2.77,.41,10.84,1.31,3.61,.67,OPAL,LIT)
		push(Vector3(s*8.67,.61,.31),Vector3(.0,s*90,.0))
		mask(.0,.0,.0,7.67,7.63,2.31,1.71,HULL)
		mask(.0,.0,1.43,6.47,6.47,2.14,1.46,paint)
		ring(.0,.0,2.61,2.17,.97,.84,metal,BR,8)
		pop()
	box(-3.67,3.67,10.76,3.77,.84,.61,PEARL,LIT,Vector3(.0,.0,17))
	box(-5.61,2.61,10.81,1.17,1.41,.74,PEARL,Finish.EYE)
	_star(Vector3(4.11,2.77,10.67),1.14,CITRUS,true)
	var antenna:=Vector3(-8.91,3.17,.57)
	joint(J.AERIAL,antenna)
	box(-8.91,7.47,.57,1.11,9.41,1.11,STEEL,FE)
	box(-8.91,12.47,.57,2.11,2.36,2.17,RED,LIT)
	pop()
	pop()

func _planetarium(h:float,paint:Color,metal:Color,glass:Color,core:Color) -> void:
	var axis:=Vector3(11.34,h+13.31,-4.71)
	for i in 2 if rank<3 else 3:
		joint(J.GYRO,axis)
		push(axis,Vector3(-31+i*26,31+i*11,0))
		ring(0,0,0,6.71+i*1.17,.91,1.11,metal,BR,16)
		for j in 4:
			var a:=j*TAU/4.
			var p:=Vector3(sin(a), cos(a), .0)*(6.71+i*1.17)
			box(p.x,p.y,p.z,1.27,1.47,1.31,core,Finish.EYE)
		pop()
	var sun:=Vector3(11.34,h+13.31,-4.71)
	joint(J.SPHERE,sun)
	var r:=3.61+rank*.51
	for i in range(-2,3):
		var d:=r*(1.97-.19*i*i)
		slab(sun.x,sun.y+i*r*.39,sun.z,d,r*.41,d,d*.23,glass if i%2 else core,LIT)
	push(sun,Vector3(71,0,-31))
	ring(0,0,0,r+1.63,.87,1.41,metal,BR,12)
	pop()
	if rank>=2:
		for i in 3 if rank==2 else 5:
			var a:=i*TAU/(3. if rank==2 else 5.)
			var p:=axis+Vector3(8.11*cos(a),2.71+4.77*sin(a*1.51),8.11*sin(a))
			joint(J.PLANET,p)
			var w:=3.61+i%3
			mask(p.x,p.y,p.z,w,w,w,w*.22,[paint,VIOLET,AZURE,COOL,glass][i],GEM)
			box(p.x,p.y+.14,p.z,.91*w,.61,w*1.14,FUR)
			if i==0:
				push(p,Vector3(-64,0,17))
				ring(.0,.0,.0,w*.71,.51,.77,metal,BR)
				pop()
	if rank>=3:
		var probe:=Vector3(-15.11,h+17.47,-7.61)
		joint(J.PROBE,probe)
		push(probe,Vector3(0,7,-21))
		mask(.0,.0,.0,5.47,5.41,5.31,1.27,FUR)
		ring(.0,.0,2.47,1.66,.81,1.37,metal,BR,8)
		box(.0,.0,3.11,2.16,2.11,1.34,AZURE,LIT)
		for s:int in [-1,1]:
			box(s*5.71,.0,.0,6.41,4.11,.91,metal,BR)
			for k in 3:
				box(s*(3.67+k*2.01),.0,.0,1.67,3.47,1.31,SAPPHIRE,GEM)
		pop()

func _telescope(p:Vector3,r:float,paint:Color,metal:Color,glass:Color,core:Color,main:bool) -> void:
	push(p,Vector3(-11,0,0))
	var d:=22.31+1.41*rank if main else 12.41
	var w:=r*.56 if main else r*.76
	joint(J.FOCUSER)
	# Nested sliding tubes with an open brass flare and a graduated focus collar.
	push(Vector3.ZERO,Vector3(90,0,0))
	var back:=-d*.38
	casing(back,.12*d,w*1.31,w*1.31,w*.67,HULL,FE,12)
	casing(.09*d,.42*d,w*1.17,w*1.14,w*.51,PEARL,0,12)
	casing(.39*d,.78*d,w,w,w*.44,SMOKE,FE,12)
	casing(.69*d,.87*d,w*.97,r*.94,w*.39,paint,BR,12)
	casing(.85*d,d,r,r,w*.57,HULL,FE,12)
	for j in 6:
		var h:float=d*[-.31,-.04,.16,.39,.63,.84][j]
		var ring_r:float=w*[1.41,1.44,1.27,1.26,1.16,1.11][j] if j<5 else r*1.03
		casing(h-w*.21,h+w*.21,ring_r,ring_r,w*.36,metal,BR,12)
	pop()
	for s:int in [-1,1]:
		box(s*w*.91,-w*.76,.14*d,1.11,1.47,d*.88,metal,BR)
		if main:
			box(s*w*1.16,0,-.14*d,1.67,3.31,d*.24,paint)
			for i in 5:
				box(s*w*1.18,.13,.205*d+i*.97,.63,1.84 if i%2==0 else 1.11,.37,HULL,FE)
			box(s*w*.87,1.41,.511*d,.87,1.11,.14*d,core,LIT)
	if main:
		push(Vector3(.0,.0,-d*.38),Vector3(0,180,0))
		mask(.0,.0,.0,10.71,10.67,2.14,2.47,TAR,FE)
		ring(.0,.0,1.47,4.43,1.44,2.31,metal,BR,10)
		mask(.0,.0,1.77,6.41,6.41,2.17,1.67,paint,GEM)
		_drop(Vector3(.0,.0,2.71),3.91,OPAL,metal)
		pop()
	ring(0,0,d*.94,r*.86,r*.36,r*.67,HULL,FE,12)
	mask(.0,.0,d,r*1.81,r*1.81,r*.41,r*.39,glass,GEM)
	ring(0,0,d+r*.13,r*.91,r*.21,r*.41,metal,BR,12)
	ring(0,0,d+r*.31,r*.74,r*.13,r*.14,core,LIT,12)
	joint(J.ECLIPSE,Vector3(.0,.0,d+r*.34))
	mask(.0,.0,d+r*.34,r*1.24,r*1.24,.19*r,r*.27,SAPPHIRE if path==0 else INK,Finish.NEBULA)
	ring(.0,.0,d+r*.41,r*.61,.084*r,.16*r,AZURE if path==0 else glass,LIT,12)
	mask(.0,.0,d+r*.51,r*.51,r*.51,.13*r,r*.11,AZURE if path==0 else core,GEM if path==0 else LIT)
	if path==0:
		box(-.04*r,.04*r,d+.59*r,.31*r,.31*r,.076*r,OPAL,LIT,Vector3(.0,.0,45))
	box(-.31*r,.34*r,d+.49*r,.36*r,.14*r,.11*r,SILVER,GEM,Vector3(0,0,43))
	box(.21*r,-.33*r,d+.49*r,.14*r,.14*r,.11*r,OPAL,LIT,Vector3(0,0,45))
	tip(Vector3(.0,.0,d+r*.61))
	if main:
		for i in 8:
			push(Vector3(.0,.0,d+r*.34),Vector3(.0,.0,i*45))
			box(.0,r*.91,.0,1.67,1.93,1.71,metal,BR)
			if i%2==0 and rank>=2:
				box(.0,r*.66,.14*r,.91,r*.61,1.21,SMOKE,FE)
				box(.0,r*.47,.23*r,.83,.81,.64,core,LIT,Vector3(0,0,45))
			if path==1:
				_quill(Vector3(.0,r*.96,.0),Vector3(.0,r*1.56,-1.41),2.47,ORANGE,HONEY)
			pop()
	pop()

# Vials and a brass armillary sail mark the ship's travelling apothecary.
func _alchemist() -> void:
	var navy:=Color("242348") if path==0 else PINE if path==1 else Color("4a255b")
	var jacket:=SAPPHIRE if path==0 else JADE if path==1 else MULBERRY
	var dye:=SCARLET if path==0 else LAGOON if path==1 else ORANGE
	var brew:=Color("69ee65") if path==0 else OPAL if path==1 else MAGENTA
	var h:=31.31+(rank-1)*1.34
	_clipper(navy,dye)
	_quarterdeck(navy,brew)
	_seafarer(navy,jacket,dye,brew,h)
	_macaw(Vector3(-12.71,h-6.41,-.13))
	_cordial(jacket,brew,h)

func _clipper(navy:Color,dye:Color) -> void:
	for i in 13:
		var a:=TAU*i/13.
		var p:=Vector3(sin(a)*11.37,.61,cos(a)*14.11)
		joint(J.WAVE,p)
		push(p,Vector3(0,rad_to_deg(a),0))
		box(.0,.47,.0,6.71,2.03,5.91,PETROL)
		box(.0,1.41,1.47,6.11,1.76,3.61,LAGOON,GEM)
		box(-.74,1.84,2.67,3.11,1.61,2.17,COOL,GEM)
		box(.74,2.17,1.74,1.91,1.74,2.47,ICE)
		pop()
	joint(J.BODY)
	for i in 5:
		var w:=16.61+i*1.77
		var d:=24.37+i*1.13
		slab(.0,2.61+i*1.67,-1.11,w,1.81,d,4.37,[UMBER,LEATHER,navy,CHESTNUT,AMBER][i])
		var reach:=d*.5+1.61
		box(.0,2.61+i*1.67,reach,9.14,1.86,9.17,AMBER if i==4 else CHESTNUT,0,Vector3(.0,45,0))
	slab(.0,10.41,-1.11,23.41,1.21,27.41,4.37,OAK)
	for s:int in [-1,1]:
		for i in 4:
			var p:=Vector3(s*11.67,6.67,(i-1.47)*5.17)
			push(p,Vector3(.0,90*s,.0))
			mask(.0,.0,.0,4.61,4.67,1.41,1.03,UMBER)
			ring(.0,.0,.47,1.77,.83,.87,GOLD,BR)
			mask(.0,.0,.77,2.54,2.54,.97,.61,COOL,GEM)
			pop()
		strip([Vector3(s*9.61,6.41,11.74),Vector3(s*7.14,7.61,14.94),Vector3(.0,11.61,19.41)],
			1.33,1.47,GOLD,BR)
		# A raised stern with a carved scroll above the rail.
		var mast:=Vector3(s*8.41,10.71,-11.71)
		var h:=8.31+rank*2.41
		link(mast,mast+Vector3.UP*h,1.41,1.41,CHESTNUT)
		box(mast.x,mast.y+h,mast.z,2.14,2.47,2.11,AMBER,BR)
		for i in range(2+mini(rank,3)):
			box(mast.x+s*(1.71+2.11*i),mast.y+h-2.11+sin(i*1.71)*.77,mast.z-i*.71,
				2.31,4.41-.41*i,1.31,dye if i!=1 else HONEY)
		link(mast+Vector3.UP*h,Vector3(s*11.41,11.71,4.71),.61,.67,HONEY,BR)
		var aft:=Vector3(s*8.16,11.41,-11.67)
		slab(aft.x,12.41,aft.z,5.67,4.71,5.71,1.01,CHESTNUT)
		mask(aft.x,15.31,aft.z,4.06,4.33,4.17,1.21,HONEY,GEM)
		box(aft.x,17.17,aft.z,4.71,1.11,4.77,AMBER,BR)
	box(.0,9.33,19.67,2.47,8.47,2.61,UMBER)
	_drop(Vector3(.0,10.71,21.11),3.41,OPAL)
	for s:int in [-1,1]:
		strip([Vector3(.0,7.31,20.61),Vector3(s*2.61,7.67,20.47),Vector3(s*4.13,9.74,19.31)],.91,1.07,HONEY,BR)
	var pivot:=Vector3(-4.37,15.71,11.67)
	joint(J.HELM,pivot)
	push(pivot,Vector3(14,0,0))
	_gear(Vector3.ZERO,5.94,1.44,8,CHESTNUT)
	ring(0,0,.71,4.43,.66,.91,HONEY,BR)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,.0,i*45))
		box(.0,6.11,.0,1.24,3.71,1.31,LEATHER)
		box(.0,7.41,.0,1.71,1.67,1.61,AMBER,BR)
		pop()
	_drop(Vector3(.0,.0,1.21),2.71,dye)
	pop()
	if rank>=2:
		for s:int in [-1,1]:
			var p:=Vector3(s*9.71,13.71,-8.74)
			var d:=12.71+rank*2.11
			joint(J.BODY)
			link(p,p+Vector3(s*4.14,d,.0),1.57,1.63,CHESTNUT)
			box(p.x+s*4.21,p.y+d,p.z,2.41,2.33,2.46,AMBER,BR)
			joint(J.RIGGING,p+Vector3(s*4.11,d-1.41,.0))
			push(p+Vector3(s*4.11,d-1.41,.0),Vector3(0,s*27,11*s))
			for i in 5:
				box(s*(1.11+i*1.91),-2.11+sin(i)*.57,-i*.87,2.07,6.61-i*.67,1.14,dye)
				box(s*(1.11+i*1.91),-.37+sin(i)*.57,-i*.87,2.11,.81,1.33,HONEY)
			pop()

func _quarterdeck(navy:Color,brew:Color) -> void:
	push(Vector3(.0,.0,-14.11),Vector3(0,180,0))
	joint(J.BODY)
	box(.0,10.47,.0,17.74,4.11,3.17,CHESTNUT)
	for i in range(-3,4):
		box(i*2.27,14.21,1.17,1.11,4.11,1.33,LEATHER)
	box(.0,16.24,1.17,17.71,1.53,2.14,AMBER,BR)
	box(.0,12.17,1.17,17.71,1.17,2.11,GOLD,BR)
	for s:int in [-1,1]:
		box(s*8.14,14.21,1.11,1.71,6.01,2.17,AMBER,BR)
		box(s*8.14,17.47,1.11,2.61,1.17,2.47,HONEY,BR)
	# A quarterdeck wheel pivots in sympathy with the helm at the bow.
	var pivot:=Vector3(.0,7.11,2.41)
	joint(J.HELM,pivot)
	ring(.0,7.11,2.41,3.41,1.11,1.67,AMBER,BR,8)
	for i in 3:
		box(.0,7.11,2.41,1.11,10.71,.87,GOLD,BR,Vector3(.0,0,i*60))
	_drop(pivot+Vector3(.0,.0,.57),3.11,navy,HONEY)
	joint(J.BODY)
	push(Vector3(-9.47,15.81,-1.47),Vector3(0,-54,0))
	mask(.0,1.47,1.87,7.41,5.71,4.11,.91,UMBER)
	box(.0,1.47,3.97,1.17,3.71,.54,HONEY,BR)
	box(.0,1.47,4.04,3.71,1.17,.57,HONEY,BR)
	for i in 3:
		var y:=4.31+.47*(i%2)
		box((i-1)*2.11,y,1.91,1.83,2.36,2.11,[OPAL,brew,AZURE][i],GEM)
		box((i-1)*2.11,y+1.41,1.91,1.31,1.31,1.41,PEARL)
		box((i-1)*2.11,y+2.14,1.91,1.61,.73,1.77,SCARLET if i%2 else GOLD,BR)
	pop()
	strip([Vector3(-6.11,14.67,.0),Vector3(-6.47,16.91,1.47),Vector3(-6.41,15.71,3.21),
		Vector3(-6.91,10.31,3.14),Vector3(-8.34,9.33,2.47),Vector3(-10.61,11.31,1.47),
		Vector3(-10.44,15.37,-.71),Vector3(-11.47,11.41,-2.74),Vector3(-10.41,7.11,-1.47)],.97,1.07,WARM,PELT,.37)
	pop()

func _seafarer(navy:Color,jacket:Color,dye:Color,brew:Color,h:float) -> void:
	joint(J.BODY)
	for s:int in [-1,1]:
		slab(s*4.41,12.41,.0,7.41,4.41,10.77,1.43,UMBER)
		box(s*4.41,12.11,5.34,4.47,2.11,1.37,GOLD,BR)
	slab(.0,h-13.17,-1.74,14.71,14.41,14.11,2.81,navy)
	mask(.0,h-11.67,3.47,11.71,9.37,4.11,2.31,WARM)
	slab(.0,16.61,-1.83,16.41,2.61,14.61,3.11,UMBER)
	box(.0,16.71,5.11,4.73,3.11,2.31,AMBER,BR)
	for s:int in [-1,1]:
		strip([Vector3(s*4.31,h-6.21,.13),Vector3(s*6.11,h-10.11,2.11),
			Vector3(s*7.34,14.41,1.71)],4.71,5.41,jacket)
		strip([Vector3(s*3.11,h-6.71,5.11),Vector3(s*4.41,h-10.61,5.41),
			Vector3(s*5.41,14.31,4.11)],1.04,1.21,AMBER,BR)
		mask(s*7.41,h-7.91,.31,6.61,3.37,6.41,1.11,AMBER,BR)
		for i in 4:
			box(s*9.61,h-9.77,-1.87+i*1.47,1.33,3.11,.86,GOLD,BR)
	var wrist:=Vector3(-6.11,20.21,10.37)
	strip([Vector3(-7.41,h-7.71,.31),Vector3(-11.67,20.17,3.71),wrist],4.67,4.71,jacket)
	_glove(wrist,-1,PEACH)
	joint(J.PACK,Vector3(.0,22.11,-7.41))
	_satchel(Vector3(-5.71,20.41,-10.81),-157)
	_satchel(Vector3(4.76,20.41,-10.81),157)
	for i in 3:
		var p:=Vector3(-4.31+i*3.41,21.37,-13.61)
		box(p.x,p.y,p.z,2.47,5.41,2.37,[COOL,MAGENTA,brew][i],GEM)
		box(p.x,p.y+2.83,p.z,2.73,.84,2.73,AMBER,BR)
		box(p.x,p.y+3.61,p.z,1.61,1.01,1.67,CHESTNUT)
	push(Vector3(.0,h,-1.47),Vector3(-3,7,0))
	joint(J.BUCCANEER)
	slab(.0,.14,.0,16.67,13.37,15.14,3.17,Color("ae583e"))
	slab(.0,.31,.93,16.11,11.61,15.61,3.31,PEACH)
	slab(.0,4.31,-1.07,17.41,5.17,15.31,3.01,dye,PELT)
	# Continue the beard into layered silver curls beneath the tricorn.
	for i in range(-3,4):
		var root:=Vector3(i*2.16,4.71,-6.87+absf(i)*.81)
		var bend:=root+Vector3(i*.41,-6.47,-1.57)
		var curl:=bend+Vector3(.91,-5.14+.41*absf(i),-.67)
		strip([root,bend,curl,curl+Vector3(.61,.74,-1.21)],2.81,3.17,WARM if i%2 else PEARL,PELT,.66)
	for s:int in [-1,1]:
		box(s*7.41,-.41,3.41,2.87,3.77,3.31,SHADE_SKIN)
		ring(s*8.61,-2.61,5.31,1.33,.87,1.11,HONEY,BR)
		strip([Vector3(s*1.71,-2.11,8.67),Vector3(s*4.11,-2.41,9.11),
			Vector3(s*6.41,-3.61,8.33),Vector3(s*7.31,-2.11,7.61)],1.84,2.17,PEARL,PELT,.61)
	for i in range(-3,4):
		var p:=Vector3(i*1.91,-3.61,7.41-absf(i)*.44)
		var end:=p+Vector3(.0,-6.34+absf(i)*1.13,.64)
		strip([p,p.lerp(end,.53)+Vector3(.11,.0,.74),end,end+Vector3(.31,-.64,1.01)],2.36,2.61,
			PEARL if i%2 else WARM,PELT,.51)
	box(.0,-1.61,9.11,3.01,2.41,2.31,SHADE_SKIN)
	box(.0,-3.37,9.61,3.41,1.34,.81,VELVET)
	mask(-3.61,.47,8.47,6.41,5.74,2.33,1.14,INK)
	strip([Vector3(-4.16,.0,8.71),Vector3(.0,2.41,9.04),Vector3(6.61,4.81,7.61)],1.11,1.21,TAR)
	_star(Vector3(-3.61,.47,9.71),1.47,AMBER)
	box(3.81,3.11,8.47,5.11,1.11,1.11,PEARL,PELT,Vector3(.0,0,14))
	joint(J.PATCH,Vector3(3.94,.47,8.34))
	mask(3.94,.47,8.31,3.77,4.31,1.87,.87,PEARL)
	box(3.91,.41,9.34,2.31,3.67,.91,INK)
	box(3.61,.94,9.91,.97,1.11,.31,FUR,LIT)
	joint(J.BUCCANEER)
	slab(.0,7.71,-1.61,19.67,7.44,17.47,3.81,navy)
	slab(.0,7.31,-.41,25.41,3.11,21.37,4.71,UMBER)
	slab(.0,6.41,-.41,25.83,1.41,21.64,4.74,AMBER,BR)
	mask(.0,8.67,-10.77,17.31,5.11,2.31,1.14,navy)
	strip([Vector3(-8.67,9.71,-10.97),Vector3(-4.61,10.37,-11.31),
		Vector3(.0,11.67,-11.31),Vector3(4.61,10.37,-11.31),Vector3(8.67,9.71,-10.97)],1.07,.91,GOLD,BR,.54)
	_star(Vector3(.0,8.67,-12.17),1.93,HONEY)
	for i in range(-6,7):
		var x:=i*2.11
		var y:=14.31-1.34*mini(absi(i),4)+maxi(0,absi(i)-4)*.87
		var z:=9.61-.11*x*x*.31
		box(x,(y+5.61)*.5,z,2.36,y-5.61,3.11,navy)
		box(x,y,z,2.51,1.47,3.27,HONEY,BR)
		box(x,5.67,z,2.51,1.31,3.31,AMBER,BR)
	motif([".###.","..#..","..#..",".###.","#...#","#####",".###."],Vector3(.0,9.71,11.34),.89,.77,PEARL)
	box(.0,8.41,11.84,2.37,1.33,.51,brew,LIT)
	if rank>=2:
		for i in 2 if rank==2 else 4:
			var p:=Vector3(7.31,9.41-i*.67,2.11-i*.81)
			joint(J.PEN,p)
			var end:=p+Vector3(6.11+i*1.61,9.81-i*1.66,-8.71)
			_quill(p,end,4.11,dye,HONEY)
			_quill(end,end+Vector3(2.11,-1.74,-4.11),2.81,dye,dye)
	if path==2:
		joint(J.BUCCANEER)
		for i in range(-2,3):
			var x:=i*3.41
			var p:=Vector3(x,11.61,1.17)
			var end:=Vector3(x*1.31,20.61-absi(i)*1.41,-.44)
			link(p,end,2.47,2.63,AMBER,BR)
			_drop(end,2.67,brew)
	pop()

func _macaw(pos:Vector3) -> void:
	push(pos,Vector3(-3,-26,9))
	joint(J.PARROT)
	for s:int in [-1,1]:
		box(s*1.34,.0,.0,1.33,1.61,3.01,AMBER)
	slab(.0,3.14,.0,6.61,6.41,6.44,1.41,RED,PELT)
	slab(.0,6.67,1.41,7.41,6.11,6.74,1.71,SCARLET,PELT)
	for s:int in [-1,1]:
		mask(s*2.07,6.61,3.91,3.11,3.76,2.11,.67,FUR)
		box(s*2.17,6.77,5.01,1.27,1.87,.67,TAR)
		box(s*1.97,7.11,5.41,.61,.71,.33,FUR)
	_quill(Vector3(.0,8.11,1.41),Vector3(.0,10.87,-2.11),2.77,VELVET,RED)
	box(.0,5.41,4.71,3.11,2.37,3.14,AMBER)
	box(.0,4.37,5.91,1.67,2.11,1.74,TAR)
	for i in range(-1,2):
		_quill(Vector3(i*1.41,2.91,-2.17),Vector3(i*2.11,-2.71,-8.47),2.17,SAPPHIRE,AZURE)
	for s:int in [-1,1]:
		var root:=Vector3(s*2.71,5.17,.0)
		joint(J.SQUAWK,root)
		for i in 3:
			var end:=root+Vector3(s*(2.14+i*.81),-4.44+i*.61,-4.41-i*.61)
			_quill(root,end,2.47,SHAMROCK if i==1 else AMBER,AZURE)
	pop()

func _cordial(robe:Color,brew:Color,h:float) -> void:
	var root:=Vector3(6.67,h-7.37,.0)
	var elbow:=root+Vector3(4.44,-2.47,4.61)
	var palm:=root+Vector3(6.81,2.11,11.41)
	joint(J.FLASK,root)
	strip([root,elbow,palm],5.37,5.36,robe)
	along(elbow,palm)
	mask(.0,.0,1.31,5.87,5.94,2.11,1.14,WARM)
	mask(.0,.0,2.44,5.94,6.11,.94,1.31,AMBER,BR)
	pop()
	_glove(palm,1,PEACH)
	var vial:=palm+Vector3(.71,4.41,1.31)
	push(vial,Vector3(-13,-7,-13))
	var f:=1.+.087*(rank-1)
	slab(.0,.0,.0,7.61*f,6.47*f,7.41*f,1.67*f,brew,GEM)
	slab(.0,-1.91*f,.0,7.87*f,2.67*f,7.77*f,1.81*f,JADE if path!=2 else VIOLET,GEM)
	slab(.0,-3.51*f,.0,6.41*f,1.17*f,6.37*f,1.41*f,AMBER,BR)
	slab(.0,2.41*f,.0,6.87*f,2.11*f,6.91*f,1.51*f,ICE,GEM)
	mask(.0,4.61*f,.0,3.31*f,4.47*f,3.31*f,.74*f,brew,GEM)
	box(.0,6.11*f,.0,4.71*f,1.21*f,4.71*f,HONEY,BR)
	box(-2.24*f,.67*f,3.76*f,1.12,2.76,1.17,PEARL,LIT)
	# A stamped brass anchor clasp also makes the liquid level easier to see.
	for s:int in [-1,1]:
		box(3.76*s*f,-.37*f,.0,.87*f,5.87*f,1.01*f,AMBER,BR)
		link(Vector3(.0,-2.21*f,4.01*f),Vector3(s*1.74*f,-1.23*f,4.01*f),1.03*f,.91*f,HONEY,BR)
	box(.0,-.53*f,4.01*f,.79*f,3.87*f,.91*f,GOLD,BR)
	box(.0,.41*f,4.07*f,2.61*f,.71*f,.93*f,HONEY,BR)
	box(.0,1.47*f,4.11*f,1.47*f,1.46*f,.94*f,AMBER,BR,Vector3(.0,.0,45))
	tip(Vector3(.0,6.77*f,.0))
	if path==1:
		for i in 6:
			push(Vector3.ZERO,Vector3(.0,60*i,.0))
			_quill(Vector3(.0,1.31,3.71*f),Vector3(.0,7.41,6.21*f),2.77,JADE,LIME)
			pop()
	joint(J.CORK,Basis.from_euler(Vector3(-13,-7,-13)*(PI/180.)).inverse()*(root-vial))
	box(.0,7.41*f,.0,3.31*f,2.47*f,3.31*f,CHESTNUT)
	box(.0,8.33*f,.0,3.67*f,.74*f,3.67*f,OAK)
	pop()
