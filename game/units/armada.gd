extends "res://units/tower_rig.gd"
## The emplacements share a manufacturing vocabulary, but every weapon uses
## its own silhouette, kinematics and effect socket. Units remain in 5 cm steps.
const ENAMEL := Finish.ARMOUR
const GLASS := Finish.CRYSTAL
const SIGNAL := Finish.EYE
const CLAY := Color("fff5db")
const CREAM := Color("fff9f0")
const FOG := Color("e6e6ee")
const ZINC := Color("bac2d3")
const MANGANESE := Color("737287")
const ALLOY := Color("575d76")
const IRIDIUM := Color("293044")
const METAL := Color("363c55")
const CARBON := Color("18182b")
const GRAPHITE := Color("141426")
const MARINE := Color("1744a7")
const NICKEL := Color("5374af")
const LAPIS := Color("183471")
const CU_WIRE := Color("ff9433")
const BRONZE := Color("b45c21")
const GOLD_LEAF := Color("ffbf3a")
const GILT := Color("ffd569")
const SAFETY := Color("ffb52d")
const AMBER := Color("ff7814")
const CORAL := Color("ff4f27")
const OXIDE := Color("af2624")
const BRICK := Color("912837")
const MAROON := Color("681625")
const GARNET := Color("e41940")
const BLAZE := Color("ff2650")
const CHERRY := Color("fa4247")
const SUNSET := Color("ff69aa")
const VIOLET_RAY := Color("9e3eff")
const LILAC := Color("efa6ff")
const GRAPE := Color("5f2aa1")
const DEEP := Color("2d2051")
const SEA := Color("077373")
const ATLANTIC := Color("0cbde3")
const JADE := Color("09ddaa")
const HYDRA := Color("00ffff")
const AERO := Color("56bfff")
const ARCTIC := Color("b3faff")
const LENS := Color("215fff")
const HALO := Color("fff093")
const NEUTRON := Color("fffde9")

func make(kind:String,level:int,branch:int) -> void:
	rank=level
	path=branch
	match kind:
		"bolt": _gauss()
		"mortar": _silo()
		"frost": _cryostat()
		"arc": _tesla()
		"sun": _singularity()
		"bloom": _alchemist()

func _fastener(x:float,y:float,z:float,w:=.87,c:=ZINC) -> void:
	box(x,y,z,w,w,.53*w,c,FE,Vector3(0,0,45))

func _marked_plate(at:Vector3,w:float,h:float,d:float,coat:Color,rivet:=ALLOY) -> void:
	box(at.x,at.y,at.z,w,h,d,coat,ENAMEL)
	for s in [-1.,1.]:
		for u in [-1.,1.]:
			_fastener(at.x+s*(.5*w-.71),at.y+u*(.5*h-.71),at.z+.5*d,.64,rivet)

func _port(at:Vector3,r:float,frame:Color,light:Color) -> void:
	push(at)
	mask(.0,.0,.0,r*2.11,r*2.11,r*1.41,r*.49,IRIDIUM,FE)
	ring(.0,.0,.61*r,r*.94,r*.29,r*.57,frame,BR,8)
	mask(.0,.0,.67*r,1.47*r,1.47*r,r*.53,r*.37,light,GLASS)
	mask(.0,.0,.84*r,1.17*r,1.17*r,r*.51,r*.27,light,LIT)
	box(.0,.0,1.11*r,.56*r,.56*r,.17*r,NEUTRON,CORE,Vector3(0,0,45))
	pop()

func _stripe(at:Vector3,w:float,h:float,bg:Color,fg:=CARBON) -> void:
	push(at)
	box(.0,.0,.0,w,h,.71,bg,ENAMEL)
	for k in 3:
		box((k-1)*w*.31,.0,.34,w*.14,h*1.01,.34,fg,ENAMEL,Vector3(0,0,-24))
	pop()

func _slots(at:Vector3,n:int,pitch:float,height:float,lamp:Color,border:=IRIDIUM) -> void:
	push(at)
	box(.0,.0,.0,(n+.82)*pitch,height+1.21,.91,border,FE)
	box(.0,.0,.31,n*pitch,height+.24,.61,CARBON)
	for i in n:
		box((i-(n-1)*.5)*pitch,.0,.61,pitch*.61,height,.61,lamp,LIT)
	pop()

func _jack(start:Vector3,end:Vector3,r:float,paint:Color,coil:=false) -> void:
	along(start,end)
	var n:=start.distance_to(end)
	box(.0,.0,.0,r*1.41,r*1.41,n,ZINC,FE)
	box(.0,.0,-n*.21,r*1.87,r*1.84,n*.47,ALLOY,FE)
	for s in [-1.,1.]:
		mask(.0,.0,s*n*.41,r*2.23,r*2.27,r*1.61,r*.51,paint,ENAMEL)
	if coil:
		for i in 5:
			mask(.0,.0,(i-2)*n*.131,r*1.97,r*2.01,n*.089,r*.47,CU_WIRE,BR)
	pop()

func _braid(points:Array[Vector3],w:float,d:float,c:Color) -> void:
	for i in range(1,points.size()):
		along(points[i-1],points[i])
		var n:=points[i].distance_to(points[i-1])
		box(.0,.0,.0,w*.91,d*.91,n+.41,IRIDIUM,FE)
		var links:=maxi(1,roundi(n*1.27/w))
		for j in links:
			box(.0,.0,((j+.5)/links-.5)*n,w,d,n*.79/links,c,BR)
		pop()

func _socket_deck(coat:Color,lamp:Color,legs:int,r:float) -> void:
	joint(J.BASE)
	slab(.0,1.14,.0,r*1.94,2.28,r*1.94,r*.49,CARBON,FE)
	slab(.0,2.84,.0,r*1.87,2.21,r*1.87,r*.47,IRIDIUM,FE)
	slab(.0,3.84,.0,r*1.79,1.14,r*1.79,r*.41,MANGANESE,FE)
	var w:=2.*r*tan(PI/8.)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		box(.0,.87,r-.71,w-.57,1.74,1.61,METAL,FE)
		box(.0,2.17,r-.41,w-.74,.87,1.11,lamp,SIGNAL)
		box(.0,3.31,r-.41,w-.97,1.61,1.34,ALLOY,FE)
		if i%(8/legs)==0:
			box(.0,2.11,r-.11,w*.47,3.77,2.11,coat,FE)
			_slots(Vector3(.0,2.17,r+1.11),4,.91,1.11,lamp)
		box(w*.41,2.31,r-1.11,2.11,4.11,3.11,STEEL,FE,Vector3(0,19,0))
		_fastener(w*.41,2.84,r+.47,.91,CARBON)
		pop()

func _gauss() -> void:
	var armour:=CREAM if path!=2 else CARBON
	var stripe:=MARINE if path==0 else SEA if path==1 else BRICK
	var rim:=CU_WIRE if path==0 else GOLD_LEAF if path==1 else CHERRY
	var bolt:=AERO if path==0 else HYDRA if path==1 else BLAZE
	var coil:=AMBER if path==0 else JADE if path==1 else CORAL
	var y:=24.47+(rank-1)*2.97
	_socket_deck(ALLOY,AMBER,8,14.67)
	_ground_clamps(armour,stripe,coil)
	_gun_cradle(armour,stripe,coil,y)
	_gauss_wheel(armour,stripe,bolt,rim,y)
	_gauss_barrel(armour,stripe,bolt,rim,y)
	_rectifier(armour,stripe,bolt,rim,y)
	if rank>=3:
		_feedloop(armour,stripe,coil,y)

func _ground_clamps(armour:Color,stripe:Color,lamp:Color) -> void:
	joint(J.BASE)
	slab(.0,6.71,.0,21.91,5.17,21.91,5.71,IRIDIUM,FE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,45+90*i,0))
		mask(.0,5.31,12.74,7.91,3.11,7.11,.77,METAL,FE)
		for k in range(-1,2):
			box(k*2.37,5.17,15.41,2.11,2.44,2.73,ALLOY,FE)
		for s in [-1.,1.]:
			box(3.44*s,7.31,11.41,1.41,4.47,5.31,IRIDIUM,FE,Vector3(23,0,0))
			_fastener(3.41*s,7.41,14.11,.91,BRONZE)
		_jack(Vector3(.0,7.31,14.11),Vector3(.0,11.71,7.11),2.11,STEEL)
		push(Vector3(.0,10.41,12.11),Vector3(34,0,0))
		mask(.0,.0,.0,8.11,5.17,6.61,1.21,armour,ENAMEL)
		mask(.0,1.84,1.44,5.74,3.47,7.14,.81,stripe,ENAMEL)
		box(.0,3.61,1.37,3.77,.24,1.91,armour,ENAMEL)
		_slots(Vector3(.0,1.41,5.11),3,1.04,1.11,lamp)
		box(.0,-.77,3.51,2.47,.67,.31,SAFETY,BR)
		pop()
		pop()
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90*i,0))
		_slots(Vector3(.0,6.81,10.91),5,1.37,1.67,lamp)
		pop()
	# The rotating cradle is mechanically separate from the ground claws.
	joint(J.BEARING)
	slab(.0,9.67,.0,21.47,1.87,21.47,5.11,ALLOY,FE)
	slab(.0,10.44,.0,19.41,1.67,19.41,4.61,CARBON,FE)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,30*i,0))
		box(.0,10.14,10.11,4.77,1.17,1.21,BRONZE,BR)
		_fastener(.0,10.31,10.77)
		pop()

func _gun_cradle(armour:Color,stripe:Color,coil:Color,y:float) -> void:
	joint(J.TURRET)
	var h:=y-11.11
	slab(.0,11.61+h*.5,-.71,15.31,h,16.71,3.71,IRIDIUM,FE)
	slab(.0,13.71,-.71,17.74,6.17,17.87,4.47,stripe,ENAMEL)
	slab(.0,y-5.94,-.31,17.44,7.41,18.31,4.17,METAL,FE)
	mask(.0,15.17,7.61,13.11,8.71,6.41,2.17,stripe,ENAMEL)
	mask(.0,14.11,10.41,11.41,6.47,2.47,1.41,armour,ENAMEL)
	_slots(Vector3(.0,14.41,11.74),5,1.14,2.41,coil)
	mask(.0,18.31,9.11,8.47,4.87,5.11,1.14,IRIDIUM,FE)
	_port(Vector3(.0,18.74,11.84),2.61,BRONZE,coil)
	for s:int in [-1,1]:
		push(Vector3(s*6.61,15.14,7.61),Vector3(0,s*37,0))
		_marked_plate(Vector3.ZERO,4.71,6.74,4.47,armour)
		_stripe(Vector3(.0,-.41,2.47),3.77,1.61,stripe,CREAM)
		pop()
		_jack(Vector3(7.44*s,14.31,8.91),Vector3(s*6.91,y+1.11,.71),1.41,armour,true)
		if rank>=2:
			push(Vector3(s*9.41,y-7.17,-7.11),Vector3(.0,s*114,0))
			_slots(Vector3(.0,.0,.0),3,1.61,2.71,coil)
			pop()
	mask(.0,y-3.91,-8.61,12.77,10.71,5.74,2.71,METAL,FE)
	push(Vector3(.0,y-4.11,-11.67),Vector3(0,180,0))
	_marked_plate(Vector3.ZERO,11.41,8.91,2.44,armour)
	_slots(Vector3(.0,.0,1.61),6,1.11,3.14,coil)
	for s in [-1.,1.]:
		strip([Vector3(s*4.11,.0,1.41),Vector3(s*6.61,1.67,1.41),
			Vector3(s*6.61,5.41,1.41),Vector3(s*3.47,7.41,1.41)],1.31,1.11,CU_WIRE,BR,.71)
		box(s*6.61,3.17,1.41,1.71,1.41,1.74,IRIDIUM,FE)
	# The stator is fixed to the cradle. A small exhaust fan spins between
	# the flywheels and is most visible behind the tower.
	push(Vector3(.0,7.14,-.31))
	mask(0,0,0,9.41,8.77,4.71,2.04,stripe,ENAMEL)
	mask(0,0,2.11,7.67,7.67,1.11,1.87,GRAPHITE,FE)
	ring(0,0,2.61,3.61,.74,1.11,armour,FE,10)
	joint(J.GAUGE)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,60*i))
		box(.0,1.97,2.97,1.41,2.31,.71,ALLOY,FE,Vector3(0,0,19))
		box(.0,2.67,3.21,1.37,.61,.47,coil,SIGNAL,Vector3(0,0,19))
		pop()
	mask(.0,.0,3.07,2.77,2.77,1.41,.57,BRONZE,BR)
	box(.0,.0,3.77,1.47,1.47,.71,coil,LIT,Vector3(0,0,45))
	pop()
	pop()


func _gauss_wheel(armour:Color,stripe:Color,light:Color,rim:Color,y:float) -> void:
	for s:int in [-1,1]:
		var p:=Vector3(s*(8.11+.71*rank),y+1.31,-3.11)
		push(p,Vector3(0,90*s,0))
		joint(J.TURRET)
		if rank==1 and s==1:
			mask(.0,.0,.0,13.71,13.61,4.71,3.14,METAL,FE)
			_marked_plate(Vector3(.0,.0,2.47),11.31,11.41,2.61,stripe)
			_slots(Vector3(.0,1.14,4.11),5,1.41,4.81,light)
			_stripe(Vector3(.0,-3.11,3.91),8.41,1.87,SAFETY)
			pop()
			continue
		var r:=7.61+.47*rank
		mask(.0,.0,.0,r*1.91,r*1.91,4.11,r*.44,CARBON,FE)
		ring(.0,.0,.37,r,.97,5.31,BRONZE,BR,16)
		ring(.0,.0,1.61,r*.97,.94,4.71,IRIDIUM,FE,16)
		ring(.0,.0,1.17,r+.47,.73,3.71,rim,BR,16)
		joint(J.FLYWHEEL)
		for i in 16:
			push(Vector3.ZERO,Vector3(0,0,i*22.5))
			box(.0,r*.67,2.67,r*.24,r*.47,2.41,
				stripe if rank>1 else BRONZE,GLASS if rank>1 else BR)
			box(.0,r*.67,3.97,r*.17,r*.34,.57,
				light if rank>1 else rim,GLASS if i%3 else LIT)
			if i%2==0: box(.0,r*.89,3.44,.61,r*.23,1.51,ZINC,FE)
			pop()
		mask(.0,.0,3.14,r*.91,r*.91,2.61,r*.22,MANGANESE,FE)
		ring(.0,.0,4.17,r*.44,.77,.71,ZINC,FE)
		joint(J.TURRET)
		mask(.0,.0,4.41,4.61,4.67,1.67,1.04,IRIDIUM,FE)
		box(.0,.0,5.17,2.44,2.41,1.74,rim,BR,Vector3(0,0,45))
		_fastener(.0,.0,6.11,1.31,CARBON)
		# Vented brake blocks lock over the lower wheel rim.
		for k in [-1.,1.]:
			push(Vector3.ZERO,Vector3(0,0,k*126))
			box(0,r+.77,1.11,6.31,2.47,6.11,IRIDIUM,FE)
			box(0,r+1.11,3.77,6.71,3.11,1.91,armour,ENAMEL)
			box(0,r+1.11,4.71,5.61,1.97,.81,CARBON,FE)
			for i in rank+1:
				box((i-rank*.5)*1.11,r+1.11,5.17,.54,1.41,.47,light,SIGNAL,Vector3(0,0,-17))
			pop()
		for k in range(-2,3):
			push(Vector3.ZERO,Vector3(.0,.0,k*24.))
			box(.0,r+1.14,.0,r*.44,1.97,5.11,armour,ENAMEL)
			box(.0,r+.61,2.47,r*.44,2.41,1.71,armour,ENAMEL)
			_fastener(.0,r+.97,3.41,.81,BRONZE)
			if k==0: box(.0,r+.51,3.41,r*.29,1.44,.31,stripe,ENAMEL)
			pop()
		if rank>=2:
			for k in range(-1,2):
				push(Vector3.ZERO,Vector3(0,0,k*24))
				box(.0,-r-.74,.0,r*.44,1.34,4.41,stripe,ENAMEL)
				box(.0,-r+.51,2.41,r*.39,2.41,1.83,armour,ENAMEL)
				pop()
		if rank>=3:
			for k in [-1.,1.]:
				_braid([Vector3(-k*(r-.47),-.11,2.11),Vector3(-k*(r+.61),-4.71,1.61),
					Vector3(-k*(r-2.11),-r+.67,1.61),Vector3(-k*(r-3.11),-r-1.41,-2.61)],
					1.44,1.47,rim)
		if path==1:
			joint(J.DISK)
			for k in 6:
				push(Vector3.ZERO,Vector3(0,0,k*60))
				box(.0,r*.33,5.47,1.31,r*.54,1.37,stripe,ENAMEL,Vector3(.0,0,-17))
				box(.0,r*.61,5.44,.71,1.67,1.27,light,LIT)
				pop()
		elif path==2:
			joint(J.TURRET)
			for k in 3:
				push(Vector3(-k*2.67,9.11,.31),Vector3(0,0,23))
				mask(.0,2.74,.0,2.17,6.41,3.47,.54,stripe,ENAMEL)
				box(.0,6.11,.0,2.17,1.11,3.41,light,LIT)
				pop()
		pop()

func _gauss_barrel(armour:Color,stripe:Color,light:Color,rim:Color,y:float) -> void:
	push(Vector3(.0,y,.0),Vector3(-6.61,0,0))
	joint(J.GAUSS)
	mask(.0,.0,-.41,13.77,13.67,16.17,3.14,CARBON,FE)
	mask(.0,.0,5.17,14.71,14.61,5.17,3.41,stripe,ENAMEL)
	mask(.0,.0,7.31,13.67,13.61,3.81,3.11,armour,ENAMEL)
	mask(.0,.0,7.71,10.31,10.81,5.11,2.44,IRIDIUM,FE)
	mask(.0,.0,8.91,8.91,9.11,4.41,2.11,LENS if path!=2 else MAROON,GLASS)
	mask(.0,6.71,-2.81,9.41,4.77,9.71,1.11,armour,ENAMEL)
	_slots(Vector3(.0,7.11,2.11),3,1.41,1.61,AMBER)
	if path==1: mask(.0,.0,8.67,15.41,13.77,5.11,3.21,SEA,ENAMEL)
	if path==2: mask(.0,.0,9.17,13.11,14.71,5.47,2.41,OXIDE,ENAMEL)
	var n:=4+rank
	var length:=n*3.74
	var end:=10.41+length
	for s in [-1.,1.]:
		var tandems:=2 if rank>=3 else 1
		for k in tandems:
			joint(J.RAIL)
			var x:=(k-.5)*6.14 if tandems>1 else .0
			push(Vector3(x,(3.11+.17*rank)*s,.0))
			var w:=5.17 if tandems==1 else 4.71
			mask(.0,.0,10.11+length*.5,w,3.27,length+.71,.81,IRIDIUM,FE)
			box(.0,-s*1.61,10.14+length*.5,w-.41,.77,length-.41,stripe,GLASS)
			box(.0,-s*1.97,10.14+length*.5,w*.26,.34,length-.47,light,LIT)
			box(.0,-s*1.34,11.61+length*.5,w+.41,.47,length*.87,LENS if path==0 else stripe,GLASS)
			for j in n:
				var z:=12.17+j*3.74
				var tone:=armour if j>=2 or rank==1 else ALLOY
				box(.0,s*1.47,z,w+.57,.97,3.44,tone,ENAMEL)
				if j>=2 and j<n-1:
					box(.0,s*2.01,z,w-.81,.41,1.67,IRIDIUM,FE)
					box(.0,s*2.21,z,w-1.41,.37,.71,light,SIGNAL)
				for side in [-1.,1.]:
					box(side*w*.47,s*.47,z,.91,2.41,3.44,tone,ENAMEL)
					box(side*w*.54,s*.51,z+.67,.34,.47,.51,BRONZE,BR)
				if j==1 or j==n-2 and rank>=3:
					mask(.0,.0,z,w+1.77,4.71,1.71,.97,rim,BR)
					mask(.0,.0,z-.77,w+1.31,4.31,1.17,.94,BRONZE,BR)
			mask(.0,.0,end,w+.91,4.17,1.47,.87,armour,ENAMEL)
			mask(.0,.0,end+.74,w-.27,3.11,.91,.71,ALLOY,FE)
			box(.0,.0,end+1.14,w-.84,2.27,.47,GRAPHITE)
			box(.0,.0,end+1.41,w-1.71,1.24,.46,light,SIGNAL)
			box(.0,.0,end+1.73,.71,1.33,.46,NEUTRON,LIT)
			for side in [-1.,1.]:
				box(side*(w*.5-.24),.0,end+.84,1.17,2.77,3.37,rim,BR)
				box(side*(w*.5-.24),.0,end+2.54,1.07,1.81,.74,IRIDIUM,FE)
			if path==2:
				mask(.0,.0,end-1.84,w+1.67,5.21,4.11,.91,stripe,ENAMEL)
				_slots(Vector3(.0,.0,end+.17),3,.81,1.17,light)
				for i in 4:
					box((2*k-1)*3.31,s*(.17+i*.74),end-4.11-i*2.44,2.17,2.37,3.47,
						OXIDE,ENAMEL,Vector3(s*14,0,0))
					box((2*k-1)*4.44,s*(.17+i*.74),end-4.11-i*2.44,.61,1.31,2.77,light,LIT)
			elif path==1:
				var v:=(-1 if k==0 else 1)
				mask(3.41*v,.0,end-6.14,2.77,2.91,13.91,.71,SEA,ENAMEL)
				mask(3.41*v,.0,end+.31,2.71,2.74,3.11,.61,armour,ENAMEL)
				box(3.41*v,.0,end+1.91,1.61,1.61,.41,light,LIT)
			pop()
	# Pulse travels from the breech to the exit, leaving the bore clear on idle.
	joint(J.BUSBAR)
	var a:=Vector3(.0,.0,10.71)
	for i in 10:
		var b:=Vector3(.67*sin(i*4.61),.56*cos(i*2.41),10.71+(i+1)*length*.1)
		link(a,b,.47,.47,light,LIT)
		a=b
	joint(J.CAPACITOR,Vector3(.0,.0,end))
	mask(.0,.0,end,2.71,2.74,3.61,.63,light,LIT)
	box(.0,.0,end+.74,1.84,1.84,4.61,NEUTRON,CORE,Vector3(0,0,45))
	joint(J.GAUSS)
	tip(Vector3(.0,.0,end+3.14))
	pop()

func _feedloop(armour:Color,stripe:Color,lamp:Color,y:float) -> void:
	# Induction spool. Segments uncurl in sequence while the capacitors charge.
	var pivot:=Vector3(.0,y-1.61,-9.47)
	var prev:=pivot
	for i in 15:
		var a:=-.14+i*.42
		var r:=12.17-.57*i
		var p:=pivot+Vector3(.0,11.11-r*cos(a),-3.11-r*sin(a))
		joint(J.WINDING,p)
		along(prev,p)
		var size:=6.31-.21*i
		var d:=prev.distance_to(p)
		mask(.0,.0,.0,size,size*.81,d+.81,size*.17,METAL,FE)
		box(.0,-1.41,.0,size+.21,size*.41,d*.77,armour if i%3 else stripe,ENAMEL)
		box(.0,1.71,.0,size*.74,.87,d*.67,lamp,SIGNAL)
		for s in [-1.,1.]:
			box(s*size*.47,.0,.0,.77,size*.47,d*.77,BRONZE,BR)
			box(s*size*.54,.0,.0,.77,size*.27,d*.41,lamp,LIT)
		pop()
		prev=p
	push(prev,Vector3(.0,90,0))
	joint(J.WINDING)
	_port(Vector3.ZERO,2.47,armour,lamp)
	pop()

func _rectifier(armour:Color,stripe:Color,light:Color,rim:Color,y:float) -> void:
	joint(J.TURRET)
	for s:int in [-1,1]:
		push(Vector3(s*8.67,15.37,-.91),Vector3(0,s*90,0))
		mask(.0,.0,.0,10.71,6.11,2.71,1.37,ALLOY,FE)
		_slots(Vector3(.0,.0,1.47),5,1.31,2.47,AMBER)
		_braid([Vector3(5.74,.0,2.37),Vector3(5.31,-2.11,3.17),
			Vector3(2.31,-3.41,4.04),Vector3(-3.61,-3.61,4.01),
			Vector3(-6.31,-2.11,3.41),Vector3(-7.41,1.41,2.03)],1.74,1.57,rim)
		pop()
		push(Vector3(s*6.41,y+4.41,4.34),Vector3(.0,s*23,0))
		_marked_plate(Vector3.ZERO,4.17,5.91,3.67,armour)
		motif(["..#..",".###.","#####"],Vector3(.0,.0,1.91),.57,.47,rim,BR)
		pop()
		if rank>=2:
			joint(J.FEEDER,Vector3(s*12.41,16.41,2.11))
			push(Vector3(s*12.41,16.41,2.11),Vector3(0,s*77,-14*s))
			for i in 3:
				push(Vector3(0,i*2.47,i*.91),Vector3(11,0,0))
				mask(.0,.0,.0,9.61,2.04,4.17,.47,stripe if i==0 else armour,ENAMEL)
				box(.0,-.71,2.11,6.61,.61,.31,light,SIGNAL)
				pop()
			pop()
			joint(J.TURRET)
	# Traversing sight and thermal shroud above the receiver.
	joint(J.GAUSS,Vector3(.0,y,.0))
	push(Vector3(.0,y+9.37,-2.77),Vector3(-6.61,0,0))
	mask(.0,.0,-.11,7.14,2.34,7.67,.51,stripe,ENAMEL)
	for k in 4:
		box(.0,1.21,k*1.41-2.74,5.71,.81,.91,ALLOY,FE)
	if rank<3:
		mask(.0,.87,2.41,4.17,2.77,3.44,.61,IRIDIUM,FE)
		box(.0,.87,4.21,3.11,1.61,.47,rim,BR)
		box(.0,.87,4.61,2.37,.91,.47,light,SIGNAL)
	if rank>=3:
		for s:int in [-1,1]:
			box(s*2.31,1.04,2.61,1.71,1.71,2.67,rim,BR)
			box(s*2.31,1.11,4.17,1.11,1.11,.71,light,LIT)
	pop()

func _singularity() -> void:
	var plate:=FOG if path==0 else GRAPHITE if path==1 else CREAM
	var trim:=GOLD_LEAF if path==0 else VIOLET_RAY if path==1 else SEA
	var lamp:=AMBER if path==0 else LILAC if path==1 else ARCTIC
	var stripe:=LAPIS if path==0 else GRAPE if path==1 else ATLANTIC
	var orbit:=14.31+1.37*rank
	var center:=Vector3(.0,13.01+orbit,.0)
	_vacuum_chamber(plate,stripe,lamp,trim,center)
	_event_horizon(center,lamp,trim)
	_orbit_cage(center,orbit,plate,stripe,lamp,trim)
	_planetesimals(center,orbit,plate,stripe,lamp)


func _vacuum_chamber(plate:Color,stripe:Color,lamp:Color,trim:Color,center:Vector3) -> void:
	joint(J.BASE)
	slab(.0,6.61,.0,23.61,6.74,23.61,5.74,IRIDIUM,FE)
	slab(.0,9.61,.0,21.74,3.31,21.74,5.41,ALLOY,FE)
	slab(.0,11.61,.0,17.11,2.61,17.11,4.31,stripe,ENAMEL)
	slab(.0,13.17,.0,11.71,3.47,11.71,2.91,CARBON,FE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		mask(.0,6.77,11.41,9.17,6.71,3.41,1.64,stripe,ENAMEL)
		_marked_plate(Vector3(.0,6.77,12.91),7.41,4.61,1.41,IRIDIUM)
		if i%2:
			_slots(Vector3(.0,6.81,14.01),4,1.21,2.71,lamp)
		else:
			box(.0,6.77,13.67,3.81,2.47,1.17,trim,BR)
			_slots(Vector3(.0,6.81,14.51),2,1.11,1.31,lamp)
			push(Vector3(.0,5.61,13.11),Vector3(34,0,0))
			mask(.0,.0,.0,5.17,4.31,9.74,.97,ALLOY,FE)
			mask(.0,1.61,.0,5.41,3.41,7.41,.81,plate,ENAMEL)
			box(.0,3.41,.0,.71,.67,6.37,trim,BR)
			pop()
			mask(.0,1.31,16.17,7.47,2.61,6.41,.61,plate,ENAMEL)
			box(.0,.44,16.21,8.11,.87,6.67,CARBON,FE)
			for s in [-1.,1.]:
				_fastener(s*2.81,1.31,19.41,.91,BRONZE)
				var pin:=Vector3(s*3.21,2.41,16.41)
				var hinge:=Vector3(s*4.11,6.61,11.31)
				link(pin,hinge,1.04,1.11,ZINC,FE)
				link(pin,pin.lerp(hinge,.57),1.47,1.41,stripe,ENAMEL)
				box(pin.x,pin.y,pin.z,1.61,1.47,1.74,trim,BR)
		box(.0,10.47,10.47,7.74,1.71,1.67,plate,ENAMEL)
		box(.0,11.17,10.77,1.87,2.11,2.04,trim,BR)
		pop()
	joint(J.CASING,center)
	push(Vector3(0,13.41,0),Vector3(-90,0,0))
	ring(.0,.0,.0,5.71,1.44,2.47,trim,BR,12)
	ring(.0,.0,1.17,4.41,.87,1.61,lamp,LIT,12)
	pop()

func _event_horizon(center:Vector3,lamp:Color,trim:Color) -> void:
	var r:=5.41+rank*.41
	joint(J.BLACK_HOLE,center)
	tip(center)
	# 3D stepped silhouette, with radial shading confined to this core.
	# Each column terminates on both sides of the corresponding great circle.
	var n:=7
	var unit:=r/n
	for i in range(-n,n+1):
		for j in range(-n,n+1):
			var d:=n*n-i*i-j*j
			if d<=0: continue
			var extent:=2.*unit*sqrt(d)
			box(center.x+i*unit,center.y+j*unit,.0,unit*1.01,unit*1.01,extent,lamp,Finish.HORIZON)
	# The light ring and the material falling into it have disjoint spin rates.
	joint(J.PHOTON,center)
	push(center,Vector3(73,0,17))
	ring(.0,.0,.0,r+.67,.71,.74,lamp,CORE,24)
	ring(.0,.0,.0,r+1.51,.47,.51,lamp,LIT,24)
	# Three progressively thinner crests interrupt the photon ring.
	for i in 3:
		push(Vector3.ZERO,Vector3(0,0,i*120))
		for j in 5:
			var a:=j*.23
			var radius:=r+1.51-.17*j
			box(radius*sin(a),radius*cos(a),.47,1.91-.13*j,1.51-.14*j,1.43-.14*j,
				NEUTRON if j==0 else lamp,LIT,Vector3(0,0,-rad_to_deg(a)))
		pop()
	pop()
	joint(J.ACCRETION,center)
	for i in 4:
		push(center,Vector3(73,0,17))
		var dist:=r+2.41+i*1.04
		for k in 32:
			if (k+i*7)%11 < i: continue
			var a:=TAU*k/32.
			var rise:=.24*sin(k*1.41+i*.91)
			box(dist*sin(a),dist*cos(a),rise,dist*.214,.61-i*.071,.47,
				lamp if (k+i)%5 else NEUTRON,CORE if i==0 else LIT,Vector3(0,0,-rad_to_deg(a)))
		pop()
	if rank>=2:
		joint(J.PHASE,center)
		for i in 3:
			push(center,Vector3(73,0,17))
			push(Vector3.ZERO,Vector3(0,0,i*120))
			var distance:=r+4.91
			var p:=Vector3(.0,distance,.0)
			for j in 12:
				var a:=.07*(j+1)
				var radius:=distance+.19*j
				var q:=Vector3(radius*sin(a),radius*cos(a),.11*j)
				link(p,q,.67-.031*j,.61-.034*j,trim,LIT)
				p=q
			pop()
			pop()

func _armillary(radius:float,n:int,wide:float,plate:Color,stripe:Color,lamp:Color,trim:Color) -> void:
	var w:=2.*radius*tan(PI/n)
	for i in n:
		push(Vector3.ZERO,Vector3(.0,.0,i*360./n))
		box(.0,radius,.0,w+.07,wide,wide*1.17,IRIDIUM,FE)
		box(.0,radius+wide*.47,.0,w-.41,wide*.41,wide*1.31,
			plate if (i%6)<4 else stripe,ENAMEL)
		for s in [-1.,1.]:
			box(.0,radius,s*wide*.54,w-.41,wide*1.11,.77,
				plate if (i%6)<4 else stripe,ENAMEL)
		if i%3==0:
			box(.0,radius-wide*.47,.0,w*.71,.77,wide*.77,lamp,SIGNAL)
			box(w*.34,radius,wide*.54,.47,wide*.84,.97,trim,BR)
			_fastener(-w*.31,radius,wide*.67,.61,COPPER)
			# Recessed sensor on the far face of the orbital rail.
			box(.0,radius,-wide*.73,w*.61,wide*.71,.47,IRIDIUM,FE)
			box(.0,radius,-wide*.81,w*.41,wide*.37,.41,lamp,SIGNAL)
		if i%6==5:
			box(.0,radius+wide*.61,.0,w-.47,1.71,wide*1.61,CARBON,FE)
			box(.0,radius+wide*.87,.0,w-.91,.61,wide*.91,lamp,LIT)
			if wide>2.5:
				# Polar sight prongs attached to the inner gyroscope.
				for side in [-1.,1.]:
					var hinge:=Vector3(side*w*.31,radius+.41,wide*.47)
					var end:=hinge+Vector3(side*(1.41+rank*.54),-.91,1.67)
					link(hinge,end,1.11,1.31,trim,BR)
					box(end.x,end.y,end.z,1.17,1.41,1.17,lamp,LIT,Vector3(0,0,45))
			_slots(Vector3(.0,radius+.11,wide*.71),3,.91,.74,lamp)
		pop()

func _orbit_cage(center:Vector3,r:float,plate:Color,stripe:Color,lamp:Color,trim:Color) -> void:
	joint(J.GIMBAL,center)
	push(center,Vector3(-31,34,6))
	_armillary(r,24,2.61,plate,stripe,lamp,trim)
	pop()
	joint(J.AZIMUTH,center)
	push(center,Vector3(31,-19,0))
	_armillary(r+3.11,24,2.41,plate,stripe,lamp,trim)
	pop()
	if rank>=2:
		joint(J.RELAY,center)
		push(center,Vector3(-27,-27,0))
		for s in [-1.,1.]:
			push(Vector3.ZERO,Vector3(.0,.0,s*90))
			for i in range(-3,4):
				push(Vector3.ZERO,Vector3(.0,.0,i*11.25))
				var radius:=r+5.61
				box(.0,radius,.0,radius*.191,2.11,1.74,trim,BR)
				box(.0,radius,.81,radius*.167,1.41,1.11,stripe,ENAMEL)
				if i%2==0: box(.0,radius,1.47,radius*.11,.81,.47,lamp,SIGNAL)
				pop()
			pop()
		pop()
	if rank>=3:
		joint(J.RINGLIGHT,center)
		for i in 4:
			push(center,Vector3(0,0,i*90+45))
			var radius:=r+5.31
			mask(.0,radius,.0,6.71,5.41,5.17,1.21,stripe,ENAMEL)
			_port(Vector3(.0,radius,1.47),2.41,trim,lamp)
			for s in [-1.,1.]:
				link(Vector3(2.67*s,radius,.0),Vector3(5.91*s,radius-1.61,.0),1.91,2.41,plate,ENAMEL)
				if path==1:
					link(Vector3(1.14*s,radius+1.41,.0),Vector3(3.41*s,radius+5.61,.0),
						1.67,1.67,trim,GLASS)
				elif path==2:
					box(4.71*s,radius+1.11,.0,2.11,5.41,4.47,plate,ENAMEL,Vector3(0,0,-27*s))
					box(5.71*s,radius+3.41,.0,1.67,2.47,4.61,lamp,SIGNAL,Vector3(0,0,-27*s))
			pop()

func _planetesimals(center:Vector3,r:float,plate:Color,stripe:Color,lamp:Color) -> void:
	for i in 8+rank*2:
		var a:=TAU*i/(8.+rank*2.)
		var orbit:=r+2.71+4.37*sin(i*3.71)
		var p:=center+Vector3(sin(a)*orbit,sin(1.91*i)*9.47,cos(a)*orbit)
		var w:=1.21+1.44*absf(sin(4.81*i))
		if i%3==1: w+=.81
		joint(J.DEBRIS,p)
		push(p,Vector3(i*17,i*23,i*31))
		box(.0,.0,.0,w,w,w,plate if i%3 else stripe,ENAMEL)
		box(.0,-w*.34,.0,w+.11,.31,w+.11,lamp,LIT)
		box(.0,w*.11,w*.5,.47*w,.47*w,.34,ALLOY,FE)
		if i%3==1:
			box(.0,w*.11,w*.57,.31*w,.31*w,.47,lamp,SIGNAL,Vector3(0,0,45))
			box(w*.47,w*.11,.0,.44,.57*w,.67*w,stripe,ENAMEL)
			box(.0,w*.47,.0,w*.54,.47,w*.54,ZINC,FE)
		pop()


# Variable-length launch cells. Four independent petals clear the central
# opening while the magazine feeder brings a single round to the firing plane.
func _silo() -> void:
	var paint:=LAPIS if path==0 else CORAL if path==1 else Color("476039")
	var rim:=CREAM if path!=2 else Color("c5cc75")
	var signal_color:=ATLANTIC if path==0 else AMBER if path==1 else LIME
	var y:=24.67+(rank-1)*1.17
	_silo_base(paint,rim,signal_color)
	_launch_cells(paint,rim,signal_color)
	_aperture(paint,rim,y)
	_missile(y,paint)
	if rank>=2: _telemetry(paint,rim,signal_color)

func _silo_base(paint:Color,rim:Color,lamp:Color) -> void:
	joint(J.BASE)
	slab(.0,1.41,.0,29.61,2.81,29.61,6.71,IRIDIUM,FE)
	slab(.0,5.17,.0,28.74,6.97,28.74,6.91,paint,ENAMEL)
	slab(.0,8.61,.0,27.47,2.11,27.47,6.67,MANGANESE,FE)
	slab(.0,10.14,.0,25.41,1.41,25.41,6.07,STEEL,FE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		var band:=rim if path==1 else paint
		mask(.0,5.44,13.41,10.11,7.84,2.41,1.91,band,ENAMEL)
		mask(.0,4.11,14.11,8.11,6.71,1.91,1.61,ALLOY,FE)
		if i%2==0:
			_slots(Vector3(.0,4.81,15.31),4,1.27,3.47,lamp)
			_stripe(Vector3(.0,8.44,13.91),6.31,1.71,SAFETY)
		else:
			push(Vector3(.0,4.61,15.17),Vector3(0,0,90))
			_slots(Vector3.ZERO,3,1.27,4.41,AMBER)
			pop()
			_marked_plate(Vector3(.0,8.47,13.91),5.91,1.91,1.47,rim)
		if path==1:
			box(.0,7.11,14.67,9.11,1.61,.71,OXIDE,ENAMEL)
		push(Vector3(5.31,4.41,12.74),Vector3(0,22.5,0))
		box(.0,.71,.0,3.71,7.44,3.61,rim,ENAMEL)
		box(.0,-3.47,.0,3.97,1.87,3.91,OXIDE,ENAMEL)
		box(.0,4.11,.0,3.71,2.41,3.61,rim,ENAMEL,Vector3(-24,0,0))
		_fastener(.0,.04,1.91,.91,BRONZE)
		if i%2==0:
			mask(.0,5.61,-.61,2.71,2.14,2.84,.67,CARBON,FE)
			mask(.0,7.31,-.61,2.34,2.01,2.41,.47,AMBER,LIT)
			box(.0,7.41,.37,1.11,1.47,.41,HALO,CORE)
		pop()
		pop()
	joint(J.BEARING)
	slab(.0,11.11,.0,23.74,1.97,23.74,5.91,METAL,FE)
	slab(.0,12.47,.0,21.91,1.31,21.91,5.41,BRONZE,BR)

func _launch_cells(paint:Color,rim:Color,lamp:Color) -> void:
	for i in 4:
		var a:=deg_to_rad(45.+i*90.)
		var port:=Vector3(sin(a)*12.67,12.11,cos(a)*12.67)
		var front:=port.z>0.
		var h:=17.47+(rank-1)*2.11+(1.17 if i%2 else .0)-(4.11 if front else .0)
		push(port,Vector3(.0,0,0))
		joint(J.BULKHEAD)
		mask(.0,2.41,.0,8.11,5.11,8.41,1.14,IRIDIUM,FE)
		slab(.0,h*.57,.0,6.11,h-.77,6.11,1.03,METAL,FE)
		slab(.0,h*.61,.0,6.44,h-1.41,6.41,1.11,paint,ENAMEL)
		for side in 4:
			push(Vector3.ZERO,Vector3(0,90*side,0))
			box(.0,h*.59,3.11,4.74,h*.84,1.14,paint,ENAMEL)
			for k in 2:
				box(.0,h*.57+k*2.41,3.81,5.71,1.21,.37,rim,ENAMEL,Vector3(0,0,31))
			box(.0,3.41,3.74,5.47,1.44,.77,ALLOY,FE)
			box(.0,h-.11,3.71,5.47,1.47,.77,ALLOY,FE)
			_fastener(-1.71,3.47,4.21,.74,BRONZE)
			_fastener(1.71,3.47,4.21,.74,BRONZE)
			pop()
		# External ram on the outboard corner of each silo.
		push(Vector3.ZERO,Vector3(0,45+90*i,0))
		var length:=h-4.61
		box(0,h*.54,4.41,2.17,length,2.31,IRIDIUM,FE)
		box(0,h*.54,5.47,1.61,length-.91,1.47,ALLOY,FE)
		for k in (3 if rank>2 else 2):
			var level:=h*.54+length*(k*.67/(2. if rank>2 else 1.)-.33)
			box(0,level,5.41,3.14,1.91,2.71,paint,ENAMEL)
			box(0,level,6.74,2.11,.84,.71,lamp,SIGNAL)
		pop()
		var cap:=Vector3(.0,h+1.11,.0)
		joint(J.CHAMBER,cap)
		slab(.0,h+1.41,.0,7.31,2.14,7.34,1.41,rim,ENAMEL)
		slab(.0,h+2.67,.0,5.41,1.41,5.47,1.07,STEEL,FE)
		slab(.0,h+3.41,.0,4.11,.71,4.11,.91,IRIDIUM,FE)
		if rank<3:
			slab(.0,h+3.87,.0,3.41,.71,3.41,.77,BRONZE,BR)
			slab(.0,h+4.61,.0,2.61,1.61,2.61,.61,AMBER,GLASS)
			box(.0,h+5.37,.0,1.41,.81,1.41,HALO,LIT)
		_marked_plate(Vector3(.0,h+.91,3.77),4.11,2.71,1.71,BRONZE)
		box(.0,h+.81,4.61,2.11,1.04,.41,lamp,SIGNAL)
		if rank>=3:
			mask(.0,h+4.21,.0,3.74,1.67,3.71,.77,paint,ENAMEL)
			box(.0,h+5.41,.0,2.31,1.47,2.31,lamp,GLASS)
		pop()

func _aperture(paint:Color,rim:Color,y:float) -> void:
	joint(J.BODY)
	slab(.0,15.41,.0,18.31,6.61,18.31,4.71,IRIDIUM,FE)
	for side in 4:
		push(Vector3.ZERO,Vector3(.0,side*90.,.0))
		var p:=Vector3(.0,15.37,8.77)
		joint(J.BODY)
		box(.0,17.47,6.47,12.41,11.31,2.47,METAL,FE)
		box(.0,y-1.17,6.11,12.61,3.91,1.94,IRIDIUM,FE)
		box(.0,y+.41,5.91,13.61,1.31,1.71,GOLD_LEAF,BR)
		box(.0,y-1.41,5.11,11.61,2.74,.41,AMBER,SIGNAL)
		_slots(Vector3(.0,17.47,8.11),4,1.27,2.41,AMBER)
		for s in [-1.,1.]:
			_jack(Vector3(4.37*s,12.74,10.31),Vector3(4.37*s,y-2.61,7.67),1.14,ZINC)
		joint(J.HATCH,p)
		push(p,Vector3(17,0,0))
		var length:=y-13.61
		mask(.0,length*.47,.0,8.74,length,2.61,1.67,rim,ENAMEL)
		box(.0,2.17,1.17,8.61,3.91,1.77,paint,ENAMEL)
		_stripe(Vector3(.0,2.67,2.11),7.11,2.17,SAFETY)
		# The inner heat shield becomes visible when the hatch folds down.
		box(.0,length*.53,-1.41,6.77,length*.61,.77,ALLOY,FE)
		for k in range(-1,2):
			box(1.91*k,length*.53,-1.84,1.11,length*.47,.61,CARBON,FE)
			box(1.91*k,length*.53,-2.11,.61,length*.37,.41,AMBER,SIGNAL)
		box(.0,length-1.44,-.11,7.37,2.41,3.44,ZINC,FE,Vector3(24,0,0))
		box(.0,length-.81,-.91,7.47,2.41,5.37,rim,ENAMEL,Vector3(24,0,0))
		push(Vector3(.0,length-.81,-.91),Vector3(24,0,0))
		box(.0,1.31,.0,5.44,.41,3.81,paint,ENAMEL)
		for j in range(-1,2):
			box(1.47*j,1.61,.0,.81,.34,2.61,IRIDIUM,FE,Vector3(0,17,0))
		pop()
		_fastener(.0,length-2.47,1.41,1.01,BRONZE)
		for s in [-1.,1.]:
			box(3.77*s,.0,.0,1.31,3.47,3.74,ALLOY,FE)
			box(4.44*s,.0,.0,.74,2.47,2.41,GOLD_LEAF,BR)
			_fastener(2.97*s,5.61,1.31,.71,ALLOY)
		pop()
		pop()

func _missile(y:float,paint:Color) -> void:
	var engine:=Vector3(.0,y-5.61,.0)
	push(engine)
	joint(J.SALVO)
	slab(.0,7.74,.0,5.41,14.17,5.41,1.31,CREAM,ENAMEL)
	slab(.0,1.31,.0,5.61,2.47,5.61,1.31,ALLOY,FE)
	slab(.0,2.47,.0,5.91,1.61,5.91,1.41,CHERRY,ENAMEL)
	slab(.0,9.31,.0,5.67,1.61,5.67,1.37,CHERRY,ENAMEL)
	slab(.0,14.11,.0,6.11,2.47,6.11,1.47,ZINC,FE)
	for i in 4:
		var w:=5.67-i*1.44
		slab(.0,15.81+1.41*i,.0,w,1.74,w,w*.23,CHERRY,ENAMEL)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		box(.0,3.71,3.41,1.17,5.17,1.61,GARNET,ENAMEL)
		box(.0,3.11,4.47,.97,4.11,1.74,CHERRY,ENAMEL,Vector3(-14,0,0))
		box(.0,1.37,4.93,1.06,1.31,1.34,GOLD_LEAF,BR)
		box(.0,7.11,2.61,1.74,1.74,.81,paint,ENAMEL,Vector3(0,0,45))
		box(.0,12.61,2.67,3.04,1.94,.84,IRIDIUM,FE)
		box(.0,12.61,3.13,2.11,1.01,.44,HYDRA,SIGNAL)
		_fastener(.0,14.41,3.11,.91,BRONZE)
		pop()
	box(.0,21.11,.0,.91,2.14,.91,GOLD_LEAF,BR)
	box(.0,22.14,.0,1.17,1.21,1.17,HALO,LIT,Vector3(0,0,45))
	tip(Vector3(.0,23.04,.0))
	joint(J.PISTON_A)
	slab(.0,-.37,.0,4.11,1.91,4.17,.97,HALO,CORE)
	slab(.0,-2.11,.0,3.71,3.11,3.77,.91,AMBER,LIT)
	box(.0,-4.71,.0,1.71,4.71,1.71,CHERRY,LIT)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		box(.0,-2.91,1.71,1.11,4.11,1.11,HALO,CORE,Vector3(-7,0,0))
		pop()
	pop()
	if not _portable:
		# Staggered steam escapes between the folded doors.
		for i in 12:
			var a:=i*TAU/12.
			var vent:=Vector3(6.11*sin(a),y-1.71+i%3,6.11*cos(a))
			joint(J.PISTON_B,vent)
			var w:=1.61+.61*(i%3)
			box(vent.x,vent.y,vent.z,w,w,w,ZINC if i%2 else CREAM,Finish.PORCELAIN,Vector3(13*i,7*i,19*i))

func _telemetry(paint:Color,rim:Color,lamp:Color) -> void:
	var height:=30.11+rank*3.77
	var p:=Vector3(.0,height,-10.77)
	joint(J.BODY)
	mask(.0,height*.61,-10.77,4.91,height*.71,4.71,1.11,METAL,FE)
	_jack(Vector3(.0,14.61,-14.71),Vector3(.0,height-4.11,-12.11),1.41,paint,true)
	for i in range(1,6):
		var h:=14.11+i*4.11
		box(.0,h,-10.77,5.31,1.17,5.31,paint,ENAMEL)
		box(.0,h+.71,-13.41,2.41,.91,.47,lamp,SIGNAL)
	if path==1:
		push(Vector3(.0,height-5.41,-10.77))
		slab(.0,.0,.0,10.11,9.41,9.47,2.11,rim,ENAMEL)
		slab(.0,.44,.0,10.37,2.81,9.71,2.14,CHERRY,ENAMEL)
		slab(.0,5.31,.0,12.11,1.61,12.44,2.44,METAL,FE)
		slab(.0,8.77,.0,7.31,6.11,7.61,1.81,AMBER,LIT)
		slab(.0,12.44,.0,9.41,2.11,9.37,2.14,rim,ENAMEL)
		slab(.0,13.84,.0,7.41,2.11,7.64,1.87,CHERRY,ENAMEL)
		slab(.0,15.21,.0,4.41,1.47,4.67,1.17,CHERRY,ENAMEL)
		box(.0,16.71,.0,1.41,3.31,1.41,GOLD_LEAF,BR)
		joint(J.MOTOR)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,90*i,0))
			box(2.71,8.74,2.91,1.04,7.01,1.04,ALLOY,FE)
			box(.0,7.41,5.61,6.41,.41,.41,GOLD_LEAF,BR)
			box(3.11,6.71,5.47,.47,2.31,.71,STEEL,FE)
			pop()
		_port(Vector3(.0,8.71,3.37),2.41,GOLD_LEAF,AMBER)
		pop()
	elif path==2:
		push(p,Vector3(-11,0,0))
		joint(J.MOTOR)
		mask(.0,.0,.0,21.47,11.31,4.11,2.41,paint,ENAMEL)
		_marked_plate(Vector3(.0,.0,-1.61),17.41,9.11,1.61,IRIDIUM)
		for i in range(-5,6):
			for j in range(-1,2):
				box(i*1.74,3.17*j,2.11,1.41,2.47,1.77,rim,ENAMEL)
				box(i*1.74,3.17*j,3.07,.61,1.81,.47,lamp if (i+j)%4==0 else paint,SIGNAL)
		pop()
	else:
		push(p)
		joint(J.MOTOR)
		slab(.0,.0,.0,6.77,3.47,7.47,1.67,paint,ENAMEL)
		_port(Vector3(.0,.0,3.71),2.11,rim,lamp)
		for s in [-1.,1.]:
			var n:=6.41 if rank==2 else 9.11
			box((n*.5+2.11)*s,.0,.0,n,1.87,2.91,rim,ENAMEL)
			box((n+1.31)*s,.0,.0,1.77,3.61,3.77,ALLOY,FE)
			box((n+1.31)*s,2.41,.0,1.11,1.47,1.11,AMBER,LIT)
		pop()
	if rank>=3:
		for s in [-1.,1.]:
			joint(J.BODY)
			push(Vector3(s*14.31,23.17,-1.47),Vector3(-43,s*31,0))
			mask(.0,.0,.0,7.47,8.41,12.41,1.81,paint,ENAMEL)
			mask(.0,.0,5.41,7.91,9.17,2.11,1.87,rim,ENAMEL)
			mask(.0,.0,6.14,6.91,7.41,1.61,1.67,CARBON,FE)
			joint(J.POD_L if s<0. else J.POD_R)
			for x in [-1.,1.]:
				for y in [-1.,1.]:
					mask(x*1.57,y*1.71,7.01,2.91,2.97,1.47,.71,ZINC,FE)
					mask(x*1.57,y*1.71,7.77,2.44,2.41,1.71,.57,OXIDE,ENAMEL)
					box(x*1.57,y*1.71,8.77,1.31,1.31,1.14,CHERRY,ENAMEL)
			var latch:=Vector3(.0,4.37,6.41)
			joint(J.VALVE,latch)
			push(latch,Vector3(-21,0,0))
			mask(.0,1.77,-1.61,8.11,1.81,9.17,.44,paint,ENAMEL)
			box(.0,2.71,-1.71,1.81,.61,8.11,rim,ENAMEL)
			pop()
			pop()


# The two glass dewars are rigidly attached to the trunnions. Only the
# inner barrel recoils; the coolant feed pipes never tear off at full travel.
func _cryostat() -> void:
	var pale:=CREAM if path==0 else Color("eadcfe") if path==1 else Color("d6fff6")
	var paint:=Color("2868a1") if path==0 else GRAPE if path==1 else Color("056757")
	var gas:=Color("00c4de") if path==0 else Color("8778ff") if path==1 else Color("00d483")
	var lamp:=COOL if path==0 else LILAC if path==1 else Color("67ffcb")
	var y:=22.71+(rank-1)*2.17
	_cold_mount(pale,paint,lamp,y)
	_dewars(pale,paint,gas,lamp,y)
	_chiller(pale,paint,gas,lamp,y)
	_chimney(pale,paint,y)
	if rank>=2: _ice_wings(pale,paint,gas,lamp,y)

func _ice_scale(x:float,y:float,z:float,size:float,lamp:=ICE) -> void:
	var w:=size*.31
	box(x,y,z,w*1.47,w,w*1.17,FOG,Finish.PORCELAIN)
	box(x,y-size*.23,z,w,size*.49,w,lamp,Finish.VITREOUS)
	box(x,y-size*.59,z,w*.57,size*.31,w*.51,lamp,GLASS)
	box(x,y-size*.84,z,w*.31,size*.31,w*.37,ARCTIC,GLASS)

func _cold_mount(pale:Color,paint:Color,lamp:Color,y:float) -> void:
	_socket_deck(ALLOY,lamp,4,14.91)
	joint(J.BASE)
	slab(.0,5.74,.0,25.74,3.74,25.74,6.11,METAL,FE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		if i%2==0:
			box(.0,5.47,12.74,9.37,3.41,1.81,ZINC,FE)
			_slots(Vector3(.0,5.31,13.71),5,1.11,1.11,lamp,paint)
			for s in [-1.,1.]:
				_ice_scale(3.71*s,7.31,13.34,1.71+.41*s)
		else:
			mask(.0,4.41,13.41,7.41,7.47,6.47,1.77,ALLOY,FE)
			mask(.0,6.91,12.71,5.61,5.11,6.47,1.11,paint,ENAMEL)
			box(.0,9.17,12.41,6.11,1.31,6.67,pale,ENAMEL)
			_fastener(.0,5.31,16.74,1.47,BRONZE)
			_ice_scale(-1.91,9.17,15.71,3.41)
			_ice_scale(-.47,9.17,15.71,1.81)
			_ice_scale(1.61,9.17,15.71,4.41)
		pop()
	joint(J.BEARING)
	slab(.0,8.21,.0,23.41,1.47,23.41,5.41,IRIDIUM,FE)
	push(Vector3(.0,9.41,.0),Vector3(-90,0,0))
	ring(.0,.0,.0,10.81,2.47,1.47,CU_WIRE,BR,16)
	pop()
	joint(J.BODY)
	slab(.0,11.47,.0,20.41,3.71,20.41,4.71,METAL,FE)
	slab(.0,13.11,.0,18.41,2.11,19.41,4.17,STEEL,FE)
	for s in [-1.,1.]:
		push(Vector3(s*7.11,.0,.0))
		link(Vector3(.0,12.11,6.47),Vector3(.0,y,1.11),4.47,5.41,pale,ENAMEL)
		link(Vector3(.0,12.11,-6.47),Vector3(.0,y,-2.11),4.47,5.41,paint,ENAMEL)
		push(Vector3(1.31*s,y-2.11,.0),Vector3(0,90*s,0))
		mask(.0,.0,.0,9.11,8.37,3.67,1.91,paint,ENAMEL)
		_port(Vector3(.0,.0,1.41),2.61,CU_WIRE,lamp)
		pop()
		pop()
	_jack(Vector3(.0,11.11,6.61),Vector3(.0,y-3.71,11.41),2.41,pale,true)
	_jack(Vector3(.0,11.11,-6.61),Vector3(.0,y-3.71,-9.41),2.41,paint)

func _dewar_tank(pale:Color,paint:Color,gas:Color,lamp:Color,h:float) -> void:
	joint(J.FORK)
	slab(.0,.0,.0,10.67,3.41,10.67,2.11,IRIDIUM,FE)
	slab(.0,1.71,.0,10.47,2.11,10.47,1.94,ZINC,FE)
	slab(.0,3.17,.0,9.41,1.47,9.41,1.91,paint,ENAMEL)
	# The coolant appears darker at the top, as if viewed through tinted glass.
	slab(.0,h*.51,.0,8.41,h-4.11,8.41,1.67,gas,Finish.DISTILLATE)
	slab(.0,h-3.81,.0,8.54,2.71,8.54,1.71,paint,Finish.VITREOUS)
	slab(.0,h-4.97,.0,8.71,.51,8.71,1.77,lamp,SIGNAL)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		joint(J.FORK)
		box(-2.71,h*.51,3.94,.57,h-5.61,.61,lamp,LIT)
		box(.0,1.71,5.31,1.31,2.37,.71,BRONZE,BR)
		_fastener(.0,1.71,5.61,.67,ZINC)
		box(-1.74,h-6.41,4.31,.41,2.61,.44,ARCTIC,SIGNAL)
		# Tick marks against the coolant leave the middle of the tank clear.
		if i%2:
			for j in 5:
				box(1.94,5.31+j*1.71,4.31,1.47 if j%2==0 else .81,.34,.37,ARCTIC,SIGNAL)
		for j in 3:
			var q:=Vector3(-1.44+j*1.61,5.17+((i*5+j*3)%8),4.27)
			joint(J.COOLANT,q)
			var r:=.41+.14*((i+j)%3)
			box(q.x,q.y,q.z,r,r*1.31,.41,lamp,LIT,Vector3(0,0,29))
			box(q.x-.11,q.y+.17,q.z+.17,.37,.41,.21,ARCTIC,CORE)
		pop()
	joint(J.PUMP,Vector3(.0,h,.0))
	slab(.0,h-1.47,.0,9.61,2.31,9.61,1.97,IRIDIUM,FE)
	slab(.0,h+.31,.0,10.47,2.61,10.47,2.11,pale,ENAMEL)
	slab(.0,h+1.71,.0,8.41,1.61,8.41,1.91,pale,ENAMEL)
	slab(.0,h+2.71,.0,6.11,1.41,6.11,1.41,ALLOY,FE)
	slab(.0,h+3.47,.0,3.71,1.11,3.71,.91,CU_WIRE,BR)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		_fastener(.0,h+.31,5.31,.84,BRONZE)
		pop()

func _dewars(pale:Color,paint:Color,gas:Color,lamp:Color,y:float) -> void:
	for s in [-1.,1.]:
		push(Vector3(s*11.67,y-1.11,-7.41))
		_dewar_tank(pale,paint,gas,lamp,17.17+rank*1.27)
		joint(J.FORK)
		# Frost collecting on a second, exposed return pipe.
		var cap:=16.11+rank*1.27
		var bend:=Vector3(s*6.41,cap-1.41,0)
		strip([Vector3(s*2.11,cap,0),bend,Vector3(s*6.41,3.,0),Vector3(s*3.11,2.11,0)],1.57,1.61,ALLOY,FE,.91)
		for i in rank+1:
			var level:=cap-2.11-i*2.67
			box(s*6.41,level,0,2.41,1.11,2.41,pale,ENAMEL)
			link(Vector3(s*6.77,level,.71),Vector3(s*(7.71+.61*i),level-1.71,1.41),1.31,1.27,gas,GLASS)
		box(-4.47*s,1.71,.0,5.11,7.47,8.17,paint,ENAMEL)
		box(.0,-2.61,.0,7.11,3.47,7.41,ALLOY,FE)
		cable([Vector3(3.11*s,-.71,.0),Vector3(3.11*s,-5.31,.0),
			Vector3(3.11*s,-5.31,7.11),Vector3(.0,-5.31,7.11),
			Vector3(.0,-1.11,7.11)],1.67,CU_WIRE,COPPER)
		cable([Vector3(-1.67*s,-2.31,-1.11),Vector3(-1.67*s,-7.41,-1.11),
			Vector3(-7.11*s,-7.41,-1.11),Vector3(-7.11*s,-4.71,.0)],1.34,BRONZE,STEEL)
		_ice_scale(3.11*s,-5.11,5.41,4.71,lamp)
		_ice_scale(3.21*s,-5.11,3.91,2.67)
		_ice_scale(3.21*s,-5.11,.47,3.14)
		# Return manifold beneath the rear cap, with ice on the cold elbow.
		cable([Vector3(.0,.0,-4.61),Vector3(.0,.0,-7.17),
			Vector3(-3.67*s,-1.11,-7.17),Vector3(-6.87*s,-1.11,-7.17),
			Vector3(-7.67*s,3.41,-4.61)],1.31,CU_WIRE,BRONZE)
		_ice_scale(-2.41*s,-1.11,-7.17,2.71,lamp)
		_ice_scale(-4.41*s,-1.11,-7.17,4.11)
		_ice_scale(-6.47*s,-1.11,-7.17,2.14)
		pop()

func _chiller(pale:Color,paint:Color,gas:Color,lamp:Color,y:float) -> void:
	push(Vector3(.0,y,.0),Vector3(-8,0,0))
	joint(J.FORK)
	mask(.0,.0,-2.71,16.41,16.41,21.11,4.11,IRIDIUM,FE)
	mask(.0,.0,-11.41,17.47,17.41,4.11,4.11,paint,ENAMEL)
	mask(.0,.0,-13.61,13.47,13.41,2.67,3.17,STEEL,FE)
	for i in range(-2,3):
		box(.0,i*1.61,-15.17,8.41,1.04,1.81,ALLOY,FE)
		box(.0,i*1.61,-16.11,6.74,.57,.41,gas,SIGNAL)
	ring(.0,.0,.0,8.47,2.74,3.67,pale,ENAMEL,12)
	ring(.0,.0,-2.71,8.11,2.41,1.74,ALLOY,FE,12)
	for s in [-1.,1.]:
		push(Vector3(.0,.0,.0),Vector3(.0,90*s,0))
		_fastener(.0,5.47,7.71,.91,BRONZE)
		box(.0,.0,8.41,4.11,8.31,3.41,pale,ENAMEL)
		_port(Vector3(.0,.0,9.41),1.94,CU_WIRE,gas)
		pop()
	joint(J.ICE_CORE)
	mask(.0,.0,8.74,15.61,15.61,15.41,3.81,METAL,FE)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,i*30))
		box(.0,7.47,8.47,3.81,1.91,12.61,paint,ENAMEL)
		box(.0,8.31,8.47,2.71,.71,10.41,IRIDIUM,FE)
		box(.0,8.71,8.47,1.67,.71,9.67,gas,LIT)
		box(.0,9.04,8.47,.71,.41,7.47,lamp,CORE)
		pop()
	ring(.0,.0,14.41,8.41,2.67,2.74,pale,ENAMEL,12)
	ring(.0,.0,16.71,8.41,2.14,2.41,IRIDIUM,FE,12)
	ring(.0,.0,18.11,8.41,2.11,4.71,ALLOY,FE,12)
	ring(.0,.0,20.71,8.41,2.37,2.47,pale,ENAMEL,12)
	mask(.0,.0,16.11,14.71,14.71,1.41,3.71,paint,ENAMEL)
	mask(.0,.0,16.71,11.71,11.71,1.41,2.91,gas,Finish.DISTILLATE)
	mask(.0,.0,17.41,7.71,7.71,1.47,1.91,lamp,LIT)
	mask(.0,.0,18.11,3.71,3.71,1.61,.91,ARCTIC,CORE)
	tip(Vector3(.0,.0,22.47))
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,i*60))
		box(.0,9.31,20.21,4.13,2.84,4.07,pale,ENAMEL)
		_fastener(.0,9.14,22.34,1.67,IRIDIUM)
		_fastener(.0,9.14,22.76,.96,lamp)
		pop()
	if path==0:
		for s in [-1.,1.]:
			_ice_scale(s*5.11,-7.31,18.77,4.41,lamp)
			_ice_scale(s*4.11,-7.61,20.41,2.67)
	joint(J.HELIX)
	ring(.0,.0,18.74,6.91,.77,2.14,gas,LIT,12)
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,i*60))
		box(.0,5.81,18.71,3.41,1.67,2.71,IRIDIUM,FE,Vector3(0,0,23))
		box(.0,5.74,20.11,2.73,1.16,.94,lamp,CORE,Vector3(0,0,23))
		box(-1.44,4.16,20.11,1.31,3.77,1.11,gas,GLASS,Vector3(0,0,-31))
		pop()
	joint(J.HELIX_B)
	if path==1:
		ring(.0,.0,24.41,10.41,.91,1.47,lamp,LIT,16)
		for k in 8:
			push(Vector3.ZERO,Vector3(0,0,45*k))
			box(.0,10.71,24.41,3.11,4.11,2.11,gas,Finish.VITREOUS,Vector3(0,0,31))
			box(.0,12.11,24.41,2.67,4.67,1.71,pale,Finish.VITREOUS,Vector3(0,0,-17))
			box(.0,13.67,24.41,1.47,4.91,1.41,lamp,LIT,Vector3(0,0,-17))
			pop()
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,i*60))
		box(.0,7.11,21.17,2.71,1.11,2.11,gas,GLASS)
		box(.0,6.47,22.14,1.31,1.97,1.11,lamp,LIT,Vector3(0,0,-21))
		pop()
	for i in 9:
		var a:=i*2.4
		var p:=Vector3(sin(a)*4.71,cos(a)*4.71,20.47+fposmod(i*2.27,5.61))
		joint(J.CHILL,p)
		box(p.x,p.y,p.z,.71,.71,1.77,ARCTIC if i%2 else gas,LIT,Vector3(0,0,29*i))
	pop()

func _chimney(pale:Color,paint:Color,y:float) -> void:
	push(Vector3(.0,y+8.31,-5.61))
	joint(J.FORK)
	mask(.0,.0,.0,8.31,5.47,14.41,1.21,pale,ENAMEL)
	_marked_plate(Vector3(.0,1.61,.0),5.41,3.71,11.41,paint)
	slab(.0,4.14,-3.11,5.41,1.41,5.41,1.11,STEEL,FE)
	slab(.0,5.97,-3.11,2.41,4.31,2.41,.61,CU_WIRE,BR)
	slab(.0,8.11,-3.11,3.71,1.31,3.71,.71,BRONZE,BR)
	box(.0,8.74,-3.11,1.71,.61,1.71,CARBON)
	for i in 6:
		var p:=Vector3(sin(7.13*i),8.77+1.41*i,-3.47+cos(9.71*i))
		joint(J.EXHAUST,p)
		var d:=1.27+.31*i
		box(p.x,p.y,p.z,d,d,d,ARCTIC if i%2==0 else FOG,Finish.PORCELAIN,Vector3(7*i,i*13,i*29))
	pop()

func _ice_wings(pale:Color,paint:Color,gas:Color,lamp:Color,y:float) -> void:
	for s in [-1.,1.]:
		var p:=Vector3(8.11*s,y+4.41,4.61)
		joint(J.ICICLE,p)
		push(p,Vector3(-11,0,-s*39))
		link(Vector3(.0,.0,.0),Vector3(.0,8.41,-1.47),3.41,5.41,paint,ENAMEL)
		mask(.0,6.74,-1.47,5.11,9.17,7.11,1.21,pale,ENAMEL)
		_slots(Vector3(.0,7.71,2.11),3,.91,4.71,lamp)
		box(.0,10.71,-1.61,3.41,2.11,5.11,ALLOY,FE)
		var blades:=1 if rank==2 else 3 if path!=2 else 2
		for j in blades:
			var k:=j-(blades-1)*.5
			push(Vector3(k*3.,9.47,-1.61),Vector3(-11,0,-k*14))
			var length:=6.61 if rank==2 else (15.41 if path==1 else 11.41)-absf(k)*3.47
			mask(.0,length*.37,.0,3.71,length*.81,4.11,1.11,gas,Finish.VITREOUS)
			mask(.0,length*.81,.0,2.47,length*.47,3.41,.71,lamp,Finish.VITREOUS)
			box(.0,length*.57,1.77,1.11,length*.71,1.21,ARCTIC,LIT)
			box(.0,length*1.11,.0,1.41,length*.41,1.91,pale,Finish.VITREOUS)
			pop()
		pop()
		if rank>=3:
			joint(J.ICE_CORE,Vector3(.0,y,.0))
			push(Vector3(10.67*s,y,9.61),Vector3(-8,0,0))
			mask(.0,.0,.0,4.41,5.47,15.11,1.11,paint,ENAMEL)
			mask(.0,.0,6.41,5.11,6.41,3.71,1.27,pale,ENAMEL)
			mask(.0,.0,8.31,3.74,4.71,1.91,.91,ALLOY,FE)
			_port(Vector3(.0,.0,8.47),1.71,BRONZE,lamp)
			if path==2:
				for k in [-1.,1.]:
					link(Vector3(1.11*s,1.71*k,4.11),Vector3(3.77*s,4.71*k,10.41),2.41,2.41,pale,ENAMEL)
					link(Vector3(3.77*s,4.71*k,10.41),Vector3(3.77*s,4.71*k,18.47),2.41,2.41,gas,Finish.VITREOUS)
					link(Vector3(3.77*s,4.71*k,18.47),Vector3(2.14*s,3.37*k,23.41),1.31,1.41,lamp,LIT)
			pop()


# Splayed bipolar coils, with independent yokes and winding motors. The
# discharge bridges follow both live joints in armada_motion.gdshaderinc.
func _tesla() -> void:
	var metal:=METAL if path==0 else LAPIS if path==1 else Color("3e2541")
	var ceramic:=FOG if path!=2 else CLAY
	var field:=VIOLET_RAY if path==0 else LENS if path==1 else BLAZE
	var pole:=LILAC if path==0 else HYDRA if path==1 else HALO
	var rim:=GOLD_LEAF if path==0 else ATLANTIC if path==1 else GOLD_LEAF
	var y:=17.41+(rank-1)*1.37
	var neck:=20.47+(rank-1)*2.41
	var crystal:=Vector3(.0,y+neck*.94+maxf(.0,3.41-rank),.0)
	_transformer(metal,field,pole,rim,y)
	_distributor(metal,ceramic,field,pole,rim,y)
	for s in [-1.,1.]:
		var p:=Vector3(7.67*s,y,.0)
		var axis:=Vector3(.325568*s,.945519,.0)
		var joint_id:=J.AERIAL_L if s<0 else J.AERIAL_R
		push(p,Vector3(0,0,-19.*s))
		_tesla_coil(joint_id,neck,metal,ceramic,field,pole,rim)
		pop()
		_induction_arc(p,p+axis*(neck+1.67),crystal,field,pole,s,0)
		_induction_arc(p,p+axis*(neck-4.11),crystal-Vector3(.0,1.11,.0),field,pole,s,1)
	joint(J.DIODE,crystal)
	_diamond(crystal,4.11+.34*rank,field,pole)
	tip(crystal)
	if rank>=2:
		_tesla_screen(crystal,metal,ceramic,field,pole,rim,y)

func _transformer(metal:Color,field:Color,pole:Color,rim:Color,y:float) -> void:
	joint(J.BASE)
	slab(.0,1.17,.0,29.91,2.34,29.91,4.47,CARBON,FE)
	slab(.0,5.71,.0,29.47,6.91,29.47,4.47,metal,FE)
	slab(.0,9.17,.0,27.41,1.74,27.41,4.11,ALLOY,FE)
	slab(.0,10.41,.0,22.47,1.41,22.47,5.11,IRIDIUM,FE)
	for i in 4:
		push(Vector3.ZERO,Vector3(.0,i*90.,.0))
		_marked_plate(Vector3(.0,5.71,14.11),17.11,7.47,3.17,metal,STEEL)
		mask(.0,4.71,15.71,12.67,4.71,1.41,1.11,ALLOY,FE)
		_slots(Vector3(.0,4.71,16.31),6,1.67,2.41,field)
		box(.0,8.17,15.71,8.11,1.11,1.04,CARBON,FE)
		box(.0,8.17,16.31,7.41,.61,.61,AMBER,LIT)
		for s in [-1.,1.]:
			box(9.41*s,5.41,13.91,2.11,8.47,3.41,MANGANESE,FE)
			box(9.41*s,5.47,15.47,1.11,5.71,1.41,metal,FE)
		push(Vector3(12.11,.0,12.11),Vector3(0,45,0))
		mask(.0,5.11,.0,7.41,9.91,4.41,1.41,metal,ENAMEL)
		box(.0,2.11,2.11,6.71,3.71,1.71,ALLOY,FE)
		box(.0,7.41,2.11,4.61,6.71,1.61,rim,BR)
		box(.0,10.41,.0,4.61,1.77,5.11,rim,BR)
		box(.0,10.41,-3.17,4.61,1.91,2.41,rim,BR,Vector3(-26,0,0))
		_fastener(.0,7.47,3.11,1.21,BRONZE)
		_fastener(.0,2.11,3.11,1.11,METAL)
		pop()
		pop()
	joint(J.BEARING)
	slab(.0,11.47,.0,23.11,1.67,23.11,5.91,BRONZE,BR)
	joint(J.BODY)
	slab(.0,13.41,.0,21.71,2.47,21.71,5.41,METAL,FE)
	slab(.0,15.47,.0,19.11,3.71,19.41,4.47,metal,FE)
	box(.0,y-1.41,.0,17.41,5.14,9.41,IRIDIUM,FE)
	for i in 2:
		push(Vector3.ZERO,Vector3(.0,i*180.,.0))
		_marked_plate(Vector3(.0,y-2.41,9.41),8.41,7.47,3.11,rim,BRONZE)
		box(.0,y-3.11,11.17,6.41,6.14,2.11,CARBON,FE)
		for j in 4:
			box((j-1.5)*1.67,y-3.11,12.11,.91,5.71,1.41,CU_WIRE,BR)
			box((j-1.5)*1.67,y-3.11,12.84,.41,3.41,.41,pole,SIGNAL)
		box(.0,y+.61,11.11,8.41,1.61,3.71,rim,BR)
		pop()

func _distributor(metal:Color,ceramic:Color,field:Color,pole:Color,rim:Color,y:float) -> void:
	joint(J.BODY)
	slab(.0,y+1.47,.0,12.11,11.67,13.41,2.89,metal,FE)
	slab(.0,y+7.11,.0,9.11,10.41,9.71,2.41,IRIDIUM,FE)
	slab(.0,y+12.41,.0,9.41,2.41,9.41,2.11,STEEL,FE)
	slab(.0,y+13.77,.0,6.47,1.41,6.47,1.54,rim,BR)
	slab(.0,y+14.47,.0,4.11,1.31,4.11,.97,field,LIT)
	for s in [-1.,1.]:
		push(Vector3.ZERO,Vector3(0,90.-90.*s,0))
		_marked_plate(Vector3(.0,y+4.61,7.11),9.41,6.47,2.41,metal)
		mask(.0,y+8.47,5.81,7.11,9.41,3.71,1.71,ALLOY,FE)
		mask(.0,y+7.97,7.47,4.77,8.41,2.11,1.11,IRIDIUM,FE)
		box(.0,y+7.71,8.41,2.81,7.41,1.41,field,LIT)
		box(.0,y+7.71,9.11,.71,6.41,.47,pole,CORE)
		box(.0,y+3.41,9.27,6.11,2.11,3.41,STEEL,FE)
		box(.0,y+1.97,9.41,4.77,.91,2.11,AMBER,SIGNAL)
		pop()
	for s in [-1.,1.]:
		joint(J.BODY)
		cable([Vector3(s*3.11,y+4.11,4.61),Vector3(s*7.11,y+4.11,4.61),
			Vector3(s*8.11,y+4.11,6.11),Vector3(s*8.11,y+4.11,9.11),
			Vector3(s*8.11,y+1.41,9.11)],1.31,CU_WIRE,BRONZE)
		cable([Vector3(s*4.41,y+3.11,-4.61),Vector3(s*8.71,y+3.11,-5.41),
			Vector3(s*8.71,13.41,-7.11)],1.41,CU_WIRE,STEEL)
		push(Vector3(7.91*s,y+1.71,-8.71))
		slab(0,-1.71,0,4.11,7.41,4.11,.84,metal,FE)
		for i in 3:
			slab(0,.37+i*1.67,0,4.41,1.11,4.41,1.07,ceramic,ENAMEL)
			slab(0,1.11+i*1.67,0,3.11,.71,3.11,.77,field,LIT)
		slab(0,5.47,0,3.11,1.71,3.11,.77,rim,BR)
		strip([Vector3(0,5.41,0),Vector3(0,7.71,0),Vector3(-2.47*s,9.41,0),
			Vector3(-4.61*s,9.41,1.67),Vector3(-4.61*s,9.41,5.41)],1.11,1.31,CU_WIRE,BR,.47)
		pop()
		push(Vector3(s*8.11,y-1.41,9.11))
		slab(.0,-2.71,.0,7.47,2.47,7.47,1.47,metal,FE)
		slab(.0,.0,.0,6.11,5.11,6.11,1.41,field,Finish.VITREOUS)
		slab(.0,3.11,.0,7.47,1.61,7.47,1.47,ALLOY,FE)
		slab(.0,4.11,.0,5.41,1.27,5.41,1.31,ceramic,ENAMEL)
		for k in range(-1,2):
			slab(.0,.41+1.41*k,.0,6.71,.77,6.71,1.61,pole,LIT)
		for k in [-1.,1.]:
			box(k*2.84,.0,2.84,1.11,5.71,1.11,metal,FE)
		pop()

func _tesla_coil(joint_id:int,neck:float,metal:Color,ceramic:Color,field:Color,pole:Color,rim:Color) -> void:
	joint(joint_id)
	slab(.0,.0,.0,9.47,6.71,9.47,2.14,IRIDIUM,FE)
	slab(.0,3.11,.0,11.91,3.11,11.91,2.81,rim,BR)
	slab(.0,5.71,.0,11.11,2.47,11.11,2.71,metal,ENAMEL)
	slab(.0,7.11,.0,10.61,1.67,10.61,2.37,ZINC,FE)
	for i in 4:
		push(Vector3.ZERO,Vector3(.0,i*90.,.0))
		box(.0,3.41,5.71,3.11,3.41,1.37,rim,BR)
		_fastener(.0,3.47,6.61,1.11,BRONZE)
		box(.0,5.71,5.61,3.71,.81,.31,field,LIT)
		pop()
	var n:=rank+4
	var span:=neck-10.31
	slab(.0,8.11+span*.47,.0,7.11,span+1.71,7.11,1.71,Color("662c31"),BR)
	joint(J.ANODE if joint_id==J.AERIAL_L else J.CATHODE)
	for i in n:
		var h:=8.47+span*i/n
		push(Vector3(.0,h,.0),Vector3(-90,0,0))
		ring(.0,.0,.0,3.97,1.67,.97,CU_WIRE,BR,8,PI/8.)
		ring(.0,.0,-.51,4.11,1.31,.31,BRONZE,BR,8,PI/8.)
		ring(.0,.0,.57,3.47,.84,.34,field if path==1 else COPPER,SIGNAL,8,PI/8.)
		pop()
		if i!=n-1:
			link(Vector3(-.41,h,4.37),Vector3(.41,h+span/n,4.37),1.17,1.11,CU_WIRE,BR)
	joint(joint_id)
	# Insulated bus bars bridge the two porcelain shoulders.
	for s in [-1.,1.]:
		strip([Vector3(s*4.47,5.67,.0),Vector3(s*6.14,8.41,.0),Vector3(s*6.14,neck-4.47,.0),
			Vector3(s*4.47,neck-2.41,.0)],1.11,1.47,rim,BR,.91)
		box(s*6.31,8.11+span*.41,.0,.97,span*.77,1.04,field,SIGNAL)
		for k in mini(rank+1,4):
			box(s*6.14,8.11+span*(.11+.21*k),.0,2.31,1.21,2.41,ceramic,ENAMEL)
	slab(.0,neck-2.11,.0,9.11,2.41,9.11,2.11,ceramic,ENAMEL)
	slab(.0,neck-.41,.0,7.91,2.11,7.91,1.91,metal,FE)
	slab(.0,neck+.74,.0,10.41,1.41,10.41,2.41,field,LIT)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,i*45.,.0))
		box(.0,neck+.71,5.17,2.11,1.41,1.31,pole,LIT)
		_fastener(.0,neck-2.11,4.61,.67,BRONZE)
		pop()
	push(Vector3(.0,neck+3.77,.0),Vector3(-90,0,0))
	ring(.0,.0,-1.41,5.77,2.11,2.41,ALLOY,FE,12)
	ring(.0,.0,.0,6.31,2.41,3.77,ceramic,ENAMEL,12)
	ring(.0,.0,2.11,5.77,1.77,1.67,STEEL,FE,12)
	mask(.0,.0,2.71,10.41,10.41,3.41,2.41,metal,ENAMEL)
	mask(.0,.0,4.41,6.41,6.41,1.91,1.41,rim,BR)
	mask(.0,.0,5.11,4.41,4.41,1.91,1.04,field,LIT)
	# Six notches let the discharge show between the ceramic plates.
	for i in 6:
		push(Vector3.ZERO,Vector3(.0,.0,60*i))
		box(.0,5.47,3.11,2.41,2.71,1.41,ceramic,ENAMEL)
		_fastener(.0,5.47,3.77,.71,BRONZE)
		box(.0,7.41,.0,1.11,1.11,1.11,ZINC,FE)
		box(.0,4.11,4.27,.84,1.71,.77,field,SIGNAL)
		box(.0,3.61,4.61,.71,.74,.61,pole,LIT)
		pop()
	pop()
	if rank>=3:
		for k in 4:
			push(Vector3(.0,neck+6.41,.0),Vector3(0,k*90,0))
			if path==2:
				link(Vector3(.0,-.67,3.71),Vector3(.0,1.71,7.47),2.41,2.17,metal,FE)
				link(Vector3(.0,1.47,7.47),Vector3(.0,6.31,7.47),2.47,2.47,rim,BR)
				link(Vector3(.0,5.77,7.47),Vector3(.0,8.41,6.41),1.67,1.91,field,Finish.VITREOUS)
				box(.0,8.47,6.41,1.11,2.11,1.11,pole,LIT)
			else:
				link(Vector3(.0,.0,3.71),Vector3(.0,2.71,4.71),1.11,1.41,metal,FE)
				box(.0,3.41,4.71,1.41,2.71,1.41,rim,BR)
				box(.0,4.71,4.71,1.11,1.41,1.11,pole,LIT)
			pop()
		if path==1:
			push(Vector3(.0,neck+2.11,.0),Vector3(-90,0,0))
			ring(.0,.0,.0,9.17,.71,1.11,pole,LIT,16)
			ring(.0,.0,4.71,8.17,.57,.97,field,LIT,16)
			for i in 4:
				push(Vector3.ZERO,Vector3(0,0,90*i))
				box(.0,9.11,.0,2.81,2.91,1.61,metal,FE)
				box(.0,9.11,1.41,1.67,1.77,1.67,pole,CORE)
				pop()
			pop()

func _diamond(p:Vector3,r:float,field:Color,pole:Color) -> void:
	push(p,Vector3(.0,45,.0))
	for s in [-1.,1.]:
		for i in 6:
			var d:=r*(1.41-.217*i)
			box(.0,s*(i+.5)*r*.21,.0,d,r*.24,d,field.darkened(.24),Finish.VITREOUS)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,90*i,0))
			link(Vector3(.77*r*s,.0,.77*r),Vector3(.0,1.41*r*s,.0),.11*r,.11*r,pole,LIT)
			pop()
	box(.0,.0,.0,1.51*r,.107*r,1.51*r,pole,CORE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90,0))
		box(.0,.0,.76*r,.91*r,.91*r,.23*r,IRIDIUM,FE,Vector3(0,0,45))
		box(.0,.0,.89*r,.63*r,.63*r,.19*r,field,Finish.VITREOUS,Vector3(0,0,45))
		box(.0,.0,.99*r,.37*r,.37*r,.14*r,pole,CORE,Vector3(0,0,45))
		pop()
	pop()

func _induction_arc(p:Vector3,start:Vector3,end:Vector3,field:Color,pole:Color,s:float,channel:int) -> void:
	joint(J.COUPLER,p)
	var n:=9
	var points:Array[Vector3]=[start]
	for i in range(1,n):
		var u:=float(i)/n
		var q:=start.lerp(end,u)
		q.y+=sin(PI*u)*(1.47*sin(2.87*i+s*3.11)+2.91-5.91*channel)
		q.z+=sin(PI*u)*(sin(2.61*i+.91*s)+1.91-3.11*channel)
		points.append(q)
	points.append(end)
	strip(points,.51 if channel else .67,.51 if channel else .71,field if channel else pole,LIT if channel else CORE)
	strip([points[6],points[6]+Vector3(-.97*s,1.11,.47),points[6]+Vector3(-2.41*s,.41,.61)],
		.47,.47,field,LIT,.67)
	if channel==0:
		strip([points[3],points[3]+Vector3(1.17*s,1.81,-1.11),points[3]+Vector3(-.74*s,2.41,-.71),
			points[3]+Vector3(.67*s,4.11,.37)],.47,.47,field,LIT,.37)

func _tesla_screen(center:Vector3,metal:Color,ceramic:Color,field:Color,pole:Color,rim:Color,y:float) -> void:
	joint(J.BODY)
	for s in [-1.,1.]:
		cable([Vector3(s*5.41,y,.0),Vector3(s*5.41,y,-8.41),
			Vector3(s*5.41,center.y-8.47,-8.41)],1.61,CU_WIRE,ALLOY)
		_jack(Vector3(s*7.11,y-4.11,-7.11),Vector3(s*5.41,center.y-5.17,-7.41),1.97,metal,true)
	push(center-Vector3(.0,.0,7.11))
	joint(J.DISH)
	var radius:=8.77 if rank==2 else 10.11
	ring(.0,.0,.0,radius,1.71,2.71,rim,BR,16)
	ring(.0,.0,.0,radius-.97,.71,1.41,field,LIT,16)
	for i in 4:
		push(Vector3.ZERO,Vector3(.0,.0,90*i))
		mask(.0,radius,.0,5.11,3.41,4.41,.81,metal,ENAMEL)
		box(.0,radius,2.11,3.41,1.11,.71,pole,LIT)
		if path==2:
			mask(.0,radius+2.11,.0,4.41,4.41,4.11,1.11,rim,BR)
			mask(.0,radius+4.11,.0,2.71,3.41,2.71,.71,field,LIT)
			box(.0,radius+6.71,.0,1.14,3.71,1.41,pole,CORE)
		pop()
	pop()
	if rank>=3:
		for s in [-1.,1.]:
			var q:=Vector3(s*12.91,y-1.41,4.41)
			joint(J.CONTACT,q)
			push(q,Vector3(.0,.0,-51*s))
			slab(.0,6.61,.0,5.71,13.41,5.71,1.17,metal,ENAMEL)
			for i in 5:
				slab(.0,4.71+1.71*i,.0,6.67,1.11,6.67,1.47,CU_WIRE,BR)
			slab(.0,13.11,.0,8.17,2.17,8.17,1.97,ceramic,ENAMEL)
			slab(.0,14.71,.0,7.37,1.41,7.37,1.71,rim,BR)
			slab(.0,16.11,.0,4.11,1.71,4.11,1.01,field,LIT)
			pop()
	if path==1:
		joint(J.CONDENSER,center)
		for i in 3:
			push(center,Vector3(.0,i*120.,.0))
			_diamond(Vector3(.0,4.41,8.41),2.41,field,pole)
			pop()


# A pressure-driven retort with a moving Bourdon gauge and a caged glass
# reagent flask. Opacity is deliberate: even the distillate uses one draw.
func _alchemist() -> void:
	var case:=Color("882d49") if path==0 else Color("194f43") if path==1 else Color("582872")
	var trim:=Color("eda245") if path!=2 else Color("ff8961")
	var drink:=Color("9dde01") if path==0 else Color("00ee84") if path==1 else Color("f364ae")
	var lime:=Color("dbfc07") if path==0 else Color("85ffa7") if path==1 else Color("ff91cc")
	var y:=19.11+(rank-1)*2.34
	var pivot:=Vector3(1.71,y,2.31)
	var tank:=Vector3(-5.11,y+5.71,-7.31)
	_alchemical_base(case,trim,drink,lime,y)
	_siphons(case,trim,drink,lime,y)
	_journal(case,trim,drink,lime,pivot)
	_retort(tank,8.77,case,trim,drink,lime)
	_nozzle(pivot,case,trim,drink,lime)
	_feed_tube(tank,pivot,trim,drink,lime)
	if rank>=2: _condenser(y,case,trim,drink,lime)
	if rank>=3: _refinery(pivot,case,trim,drink,lime)

func _alchemical_base(case:Color,trim:Color,drink:Color,lime:Color,y:float) -> void:
	joint(J.BASE)
	slab(.0,1.11,.0,30.41,2.21,30.41,7.47,SHADOW,FE)
	slab(.0,2.61,.0,29.71,1.41,29.71,7.11,COPPER,BR)
	slab(.0,4.11,.0,27.41,1.74,27.41,6.61,SHADOW,FE)
	slab(.0,6.11,.0,21.41,4.71,21.41,5.17,BRONZE,BR)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,45*i,.0))
		box(.0,1.71,14.71,10.41,3.41,1.41,case,ENAMEL)
		_fastener(.0,1.71,15.61,1.14,trim)
		box(5.41,3.41,12.41,2.11,6.71,2.11,BRONZE,BR)
		box(5.41,6.17,12.41,2.47,1.61,2.47,trim,BR)
		box(.0,6.11,13.11,11.47,1.11,1.11,trim,BR)
		if i%2==0:
			box(.0,8.11,10.47,8.37,6.21,2.41,DARK,FE)
			for j in range(-1,2):
				box(j*2.67,8.11,11.67,2.31,5.41,1.41,drink,Finish.DISTILLATE)
				box(j*2.67,8.11,12.41,.77,3.71,.41,lime,LIT)
			box(.0,10.91,11.67,8.41,1.41,1.91,trim,BR)
		else:
			mask(.0,7.31,10.47,6.47,7.41,6.11,1.41,case,ENAMEL)
			box(.0,7.11,13.61,5.61,5.41,1.41,case,ENAMEL)
			box(.0,5.31,13.67,5.81,1.41,2.31,trim,BR)
			box(.0,10.74,11.11,5.61,5.71,3.41,case,ENAMEL,Vector3(-38,0,0))
			_fastener(.0,8.31,14.47,1.41,trim)
		pop()
	joint(J.BEARING)
	slab(.0,11.41,.0,22.31,1.41,22.31,5.41,DARK,FE)
	push(Vector3(.0,12.14,.0),Vector3(-90,0,0))
	ring(.0,.0,.0,10.71,1.67,1.74,trim,BR,12)
	pop()
	joint(J.BODY)
	slab(.0,13.61,.0,20.41,2.47,20.41,5.11,SHADOW,FE)
	slab(.0,14.71,.0,16.11,2.41,18.41,4.11,case,ENAMEL)
	box(.0,(y+14.71)*.5,.0,13.41,y-13.11,11.41,DARK,FE)
	for s in [-1.,1.]:
		link(Vector3(5.41*s,13.41,6.61),Vector3(5.41*s,y,2.41),4.11,5.11,case,ENAMEL)
		link(Vector3(5.41*s,13.41,-6.61),Vector3(5.41*s,y,-4.11),4.11,5.11,COPPER,BR)
	_jack(Vector3(.0,12.71,8.11),Vector3(.0,y+2.41,11.67),1.67,case,true)

func _siphons(case:Color,trim:Color,drink:Color,lime:Color,y:float) -> void:
	joint(J.BODY)
	for s in [-1.,1.]:
		cable([Vector3(6.41*s,13.41,-6.11),Vector3(11.71*s,13.41,-6.11),
			Vector3(11.71*s,13.41,5.47),Vector3(11.71*s,y-2.47,5.47),
			Vector3(7.67*s,y-1.47,4.41)],1.31,CU_WIRE,trim)
		push(Vector3(11.71*s,14.11,-3.77))
		slab(.0,.0,.0,4.71,3.11,4.71,.97,case,ENAMEL)
		slab(.0,3.11,.0,3.71,5.11,3.71,.91,STEEL,FE)
		slab(.0,5.11,.0,4.77,1.41,4.77,.97,trim,BR)
		for k in 4:
			push(Vector3.ZERO,Vector3(0,k*90,0))
			box(.0,3.11,1.91,1.17,3.71,.71,drink,Finish.DISTILLATE)
			pop()
		joint(J.COMPRESSOR)
		box(.0,6.71,.0,2.41,3.11,2.41,ALLOY,FE)
		slab(.0,8.41,.0,4.14,1.41,4.14,.77,BRONZE,BR)
		slab(.0,9.41,.0,2.41,1.41,2.41,.61,lime,SIGNAL)
		pop()
		joint(J.BODY)

func _journal(case:Color,trim:Color,drink:Color,lime:Color,pivot:Vector3) -> void:
	for s in [-1.,1.]:
		joint(J.BODY)
		push(pivot+Vector3(7.71*s,.0,.0),Vector3(0,90*s,0))
		mask(.0,.0,.0,8.41,8.41,4.41,1.97,case,ENAMEL)
		ring(.0,.0,2.41,4.41,1.74,1.74,COPPER,BR,12)
		mask(.0,.0,2.41,7.47,7.47,1.74,1.77,DARK,FE)
		joint(J.CRADLE)
		for i in 10:
			push(Vector3.ZERO,Vector3(0,0,i*36))
			box(.0,5.17,3.41,1.71,2.41,1.71,trim,BR)
			if i%2==0: box(.0,2.41,3.71,.97,3.41,1.31,BRONZE,BR)
			pop()
		ring(.0,.0,3.41,4.11,1.67,2.11,trim,BR,10)
		mask(.0,.0,3.91,4.11,4.11,2.11,.91,trim,BR)
		_fastener(.0,.0,5.11,1.77,SHADOW)
		pop()
		joint(J.BODY)
		var g:=pivot+Vector3(s*7.91,-3.77,7.71)
		cable([Vector3(g.x,11.41,7.71),Vector3(g.x,13.41,10.11),g],1.41,CU_WIRE,BRONZE)
		push(g,Vector3(-11,39*s,0))
		mask(.0,.0,.0,6.71,6.71,2.47,1.67,SHADOW,FE)
		ring(.0,.0,1.41,2.91,.91,1.61,trim,BR,12)
		mask(.0,.0,1.47,5.11,5.11,1.41,1.11,CLAY,Finish.PORCELAIN)
		for j in range(-3,4):
			push(Vector3.ZERO,Vector3(.0,.0,31*j))
			box(.0,1.91,2.21,.31,.74,.41,OXIDE if j<=-2 else CARBON)
			pop()
		joint(J.NEEDLE)
		box(.0,.67,2.41,.31,2.47,.47,CARBON,FE)
		_fastener(.0,.0,2.61,.71,BRONZE)
		pop()
	if rank>=2:
		joint(J.BODY)
		push(pivot+Vector3(1.71,2.71,-10.41),Vector3(0,180,0))
		_port(Vector3.ZERO,2.11,trim,drink)
		box(.0,-2.17,1.61,4.11,.91,1.11,lime,LIT)
		pop()

func _retort(p:Vector3,r:float,case:Color,trim:Color,drink:Color,lime:Color) -> void:
	push(p)
	joint(J.BLADDER)
	for i in range(-4,5):
		var y:=i*.194*r
		var d:=sqrt(r*r-y*y)*2.
		var body:=drink if i<3 else drink.darkened(.34)
		slab(.0,y,.0,d,r*.22,d,d*.234,body,Finish.DISTILLATE)
	slab(.0,.473*r,.0,1.84*r,.061*r,1.84*r,.447*r,lime,SIGNAL)
	push(Vector3.ZERO,Vector3(-90,0,0))
	ring(.0,.0,.0,r+.31,1.11,1.27,trim,BR,12)
	ring(.0,.0,-r*.67,r*.81,1.71,1.41,BRONZE,BR,12)
	ring(.0,.0,r*.81,r*.61,1.67,1.71,trim,BR,12)
	pop()
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,45*i,.0))
		joint(J.BLADDER)
		strip([Vector3(.0,-r*.71,r*.81),Vector3(.0,-r*.41,r),
			Vector3(.0,r*.31,r*1.04),Vector3(.0,r*.61,r*.91),
			Vector3(.0,r*.81,r*.61)],.97,1.11,trim if i%2==0 else BRONZE,BR)
		box(.0,.0,r+.71,1.61,1.67,.97,BRONZE,BR)
		_fastener(.0,.0,r+1.27,.61,trim)
		if i%2:
			var q:=Vector3(r*.23,r*.21,r*.96)
			joint(J.REAGENT,q)
			box(q.x,q.y,q.z,.91,.91,.91,lime,LIT,Vector3(17,19,31))
			box(q.x-.41,q.y+.31,q.z+.11,.47,.47,.47,LEMON,CORE)
			box(q.x*.41,q.y+1.41,q.z-.47,.47,.47,.47,lime,SIGNAL)
		pop()
	joint(J.BLADDER)
	slab(.0,r*.91,.0,r*.97,2.41,r*.97,r*.21,case,ENAMEL)
	slab(.0,r*1.03,.0,r*.91,1.41,r*.91,r*.17,trim,BR)
	slab(.0,r*1.17,.0,r*.74,1.61,r*.74,r*.17,BRONZE,BR)
	slab(.0,r*1.31,.0,r*.47,2.11,r*.47,r*.11,DARK,FE)
	slab(.0,r*1.41,.0,r*.61,1.31,r*.61,r*.14,trim,BR)
	if r>7.:
		# Manual shutoff on the rear of the large flask.
		push(Vector3(.0,-1.11,-r-1.11),Vector3(0,180,0))
		mask(.0,.0,.0,4.11,4.11,3.61,.91,BRONZE,BR)
		ring(.0,.0,1.91,3.41,.91,1.31,case,ENAMEL,10)
		for j in 3:
			box(.0,.0,1.91,.74,6.41,.97,trim,BR,Vector3(0,0,60*j))
		box(.0,.0,2.61,1.67,1.67,.91,lime,GLASS,Vector3(0,0,45))
		pop()
	pop()

func _nozzle(p:Vector3,case:Color,trim:Color,drink:Color,lime:Color) -> void:
	push(p,Vector3(-48,0,0))
	joint(J.NOZZLE)
	mask(.0,.0,7.41,13.41,13.41,21.11,3.14,SHADOW,FE)
	mask(.0,.0,-3.41,14.41,14.41,4.91,3.47,BRONZE,BR)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,30*i))
		box(.0,6.11,10.11,3.47,2.41,21.31,case,ENAMEL)
		box(.0,6.41,20.11,3.71,2.11,8.71,case.darkened(.31),ENAMEL)
		box(.0,6.17,24.77,3.41,1.81,2.41,COPPER,BR)
		pop()
	for z in [3.41,13.61,23.41]:
		ring(.0,.0,z,7.47,1.71,2.61,trim,BR,12)
		ring(.0,.0,z-1.61,7.11,1.67,.91,BRONZE,BR,12)
		for i in 6:
			push(Vector3.ZERO,Vector3(0,0,60*i))
			box(.0,8.11,z,2.11,1.41,4.11,trim,BR)
			box(.0,8.91,z,.91,.61,.91,BRONZE,BR,Vector3(0,45,0))
			pop()
	# Metering ampoules nest between the barrel hoops.
	for i in 3:
		push(Vector3.ZERO,Vector3(0,0,120*i+30))
		var z:=17.94
		box(0,7.91,z,2.87,2.31,9.41,BRONZE,BR)
		box(0,8.91,z,2.11,2.17,8.11,drink,Finish.DISTILLATE)
		box(-.41,9.91,z,.61,.47,7.47,lime,SIGNAL)
		for k in (3 if rank>=3 else 2):
			box(0,8.91,z-3.61+k*(3.61 if rank>=3 else 7.22),2.91,2.77,1.04,trim,BR)
		pop()
	ring(.0,.0,25.61,7.47,2.41,2.11,trim,BR,12)
	ring(.0,.0,26.47,6.41,.81,1.41,GILT,BR,12)
	ring(.0,.0,23.61,5.91,1.11,5.41,SHADOW,FE,12)
	mask(.0,.0,19.11,11.41,11.41,3.71,2.41,drink,Finish.DISTILLATE)
	mask(.0,.0,21.47,10.47,10.47,2.11,2.41,drink,LIT)
	# Individual brass metering valves sit just outside the liquid.
	for i in 3:
		push(Vector3.ZERO,Vector3(0,0,120*i+60))
		box(.0,6.34,26.61,2.71,3.14,2.47,BRONZE,BR)
		box(.0,5.11,27.51,2.11,2.11,1.74,trim,BR,Vector3(0,0,45))
		box(.0,4.81,28.41,1.41,1.47,.71,lime,Finish.DISTILLATE,Vector3(0,0,45))
		pop()
	tip(Vector3(.0,.0,28.81))
	# A bead of pressure-fed reagent rises clear of the brass collar.
	joint(J.DOSER)
	var radius:=2.94+.14*rank
	mask(.0,.0,25.91,1.77,1.71,7.47,.37,drink,Finish.DISTILLATE)
	for i in range(-2,3):
		var width:=2.*radius*sqrt(1.-.17*i*i)
		mask(.0,.0,36.11+radius*.41*i,width,width,radius*.47,width*.21,drink if i<0 else lime,Finish.DISTILLATE)
	box(-.91,1.11,36.11+radius*.81,1.04,1.04,.71,LEMON,SIGNAL,Vector3(0,0,45))
	for s in [-1.,1.]:
		box(3.71*s,1.61*s,31.67+s,1.67,1.67,1.67,drink,Finish.DISTILLATE,Vector3(23,17,41))
		box(3.71*s,1.61*s+.31,32.41+s,.61,.61,.51,LEMON,SIGNAL)
	for j in 8:
		var a:=j*TAU/8.
		var q:=Vector3(sin(a)*3.71,cos(a)*3.71,22.47+fposmod(j*3.11,4.17))
		joint(J.DOSER)
		var size:=1.11+.41*(j%3)
		mask(q.x,q.y,q.z,size,size,size,size*.21,lime,Finish.DISTILLATE)
		box(q.x-.11,q.y+.21,q.z+size*.41,size*.37,size*.37,size*.29,LEMON,SIGNAL)
	joint(J.NOZZLE)
	if path==1:
		for j in 6:
			push(Vector3.ZERO,Vector3(0,0,j*60))
			strip([Vector3(.0,7.77,20.71),Vector3(.0,10.11,25.41),
				Vector3(.0,9.47,29.61),Vector3(.0,6.47,32.41)],2.71,2.41,case,ENAMEL,.41)
			link(Vector3(.0,10.61,25.41),Vector3(.0,9.67,29.67),1.61,1.61,drink,LIT)
			box(.0,6.47,32.41,1.61,1.61,1.47,lime,LIT)
			pop()
	elif path==2:
		for j in 3:
			push(Vector3.ZERO,Vector3(0,0,j*120))
			mask(.0,9.41,19.71,5.17,5.91,13.67,1.27,case,ENAMEL)
			for z in [14.71,24.47]:
				mask(.0,9.41,z,5.71,6.41,1.97,1.41,trim,BR)
			_port(Vector3(.0,9.41,25.71),2.11,trim,drink)
			pop()
	pop()

func _feed_tube(tank:Vector3,p:Vector3,trim:Color,drink:Color,lime:Color) -> void:
	var start:=tank+Vector3(.0,12.47,.0)
	var end:=p+Vector3(-2.11,15.41,7.41)
	joint(J.PLUG,start)
	var q:=start
	for j in range(1,15):
		var u:=float(j)/14.
		var next:=start.lerp(end,u)+Vector3(-1.41,8.41,.0)*sin(u*PI)
		along(q,next)
		var depth:=q.distance_to(next)
		mask(.0,.0,.0,2.41,2.41,depth+.41,.47,drink,Finish.DISTILLATE)
		mask(.0,.0,depth*.47,2.71,2.71,.31,.61,trim if j%3==1 else lime,BR)
		pop()
		q=next
	_marked_plate(end,4.11,3.11,4.41,trim)
	push(end)
	slab(.0,-1.41,.0,5.47,1.41,5.47,1.14,BRONZE,BR)
	slab(.0,-3.11,.0,4.11,3.47,4.11,.91,ALLOY,FE)
	pop()

func _condenser(y:float,case:Color,trim:Color,drink:Color,lime:Color) -> void:
	var p:=Vector3(9.17,y+5.77,-6.91)
	joint(J.BODY)
	cable([Vector3(9.11,14.41,-6.41),Vector3(9.11,y-1.47,-6.41),p],2.47,CU_WIRE,BRONZE)
	_retort(p,5.11,case,trim,drink,lime)
	push(p)
	joint(J.FIXTURE)
	box(.0,9.47,.0,2.47,6.11,2.47,COPPER,BR)
	for i in 5:
		slab(.0,10.47+2.14*i,.0,6.11,1.37,6.11,1.41,trim,BR)
		slab(.0,11.47+2.14*i,.0,4.41,1.41,4.41,1.11,drink,Finish.DISTILLATE)
	slab(.0,20.81,.0,5.41,2.11,5.41,1.11,case,ENAMEL)
	slab(.0,22.11,.0,4.47,1.31,4.47,1.11,trim,BR)
	for i in 5:
		var q:=Vector3(sin(4.17*i)*1.41,23.71+1.47*i,cos(7.14*i)*1.41)
		joint(J.WASTE,q)
		box(q.x,q.y,q.z,1.11,1.11,1.11,lime if i%2 else drink,Finish.DISTILLATE,Vector3(7*i,14*i,29*i))
	pop()

func _refinery(p:Vector3,case:Color,trim:Color,drink:Color,lime:Color) -> void:
	for s in [-1.,1.]:
		var q:=p+Vector3(s*12.11,5.47,2.41)
		joint(J.FIXTURE)
		cable([Vector3(8.11*s,13.41,6.71),Vector3(15.41*s,13.41,6.71),
			Vector3(15.41*s,q.y-4.41,6.71),q],1.41,CU_WIRE,trim)
		_retort(q,4.67,case,trim,drink,lime)
		push(q)
		joint(J.COMPRESSOR)
		slab(.0,8.41,.0,4.41,4.61,4.41,1.11,STEEL,FE)
		slab(.0,11.11,.0,6.41,1.47,6.41,1.31,trim,BR)
		slab(.0,13.41,.0,5.41,4.41,5.41,1.31,drink,Finish.DISTILLATE)
		slab(.0,15.71,.0,6.41,1.41,6.41,1.61,trim,BR)
		slab(.0,16.91,.0,4.41,1.61,4.41,1.11,case,ENAMEL)
		for j in 4:
			push(Vector3.ZERO,Vector3(0,j*90,0))
			box(2.17,13.41,2.14,1.11,5.41,1.11,case,ENAMEL)
			pop()
		pop()
