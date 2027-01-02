extends "res://units/wonder_rig.gd"
## The kiln court. White porcelain silhouettes, brush-blue reliefs, thin
## gilded joints and pink or translucent focal points, including the ears.
const BISQUE := Color("fff6e8")
const GLAZE_BLUE := Color("1d4c9f")
const INDIGO := Color("1e3167")
const AZURITE := Color("518de2")
const LOTUS_PINK := Color("ff80b9")
const JADE := Color("17a58d")

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt": _bow()
		"mortar": _kettle()
		"frost": _rabbit()
		"arc": _chimes()
		"sun": _shrine()
		"bloom": _vase()

func _flower(at: Vector3, pixel: float, tint: Color) -> void:
	motif(["..xx..","..xx..","xx..xx","xx..xx","..xx..","..xx.."],at,pixel,.47,tint,GLAZE)
	box(at.x,at.y,at.z+.17,pixel*1.63,pixel*1.63,.58,GILT,BR,Vector3(0,0,45))


func _pendant(at: Vector3, tint: Color) -> void:
	push(at)
	joint(J.PENDULUM)
	box(0,-2.,0,.81,4.,.81,GILT,BR)
	slab(0,-3.9,0,3.,2.1,3.,.77,tint,GLAZE)
	slab(0,-5.31,0,3.4,1.14,3.4,.87,GILT,BR)
	for i in 3: box(i-1,-7.67-i*.37,0,.79,4.,.87,tint)
	pop()

# A moon gate opens under the phoenix bow. The tea house uses the same
# cobalt glazing and moon motif on a shorter round pool.
func _moon_gate(tea: bool) -> void:
	joint(J.BASE)
	var h := 12.41 if tea else 17.47
	var width := 25.47 if tea else 23.47
	slab(0,1.31,0,width+3.,2.64,width+3.,5.71,BISQUE,GLAZE)
	slab(0,3.17,0,width+2.,1.47,width+2.,5.11,GILT,BR)
	slab(0,h*.51+2.,0,width-2.,h-2.,width-2.,6.11,BISQUE,GLAZE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.,0))
		var z := width*.5-.71
		for s in SIDES:
			box(s*6.17,h*.51+2.,z-1.41,1.91,h-2.,2.67,WOOD)
			box(s*6.17,4.61,z-1.31,2.37,2.37,3.11,GILT,BR)
		if i%2:
			box(0,h*.54+1.61,z,10.61,h-3.41,.84,GLAZE_BLUE,GLAZE)
			box(0,h*.54+1.61,z+.36,9.44,h-4.67,.69,BISQUE,GLAZE)
			motif(["..x...x..","x.x.x.x.x",".xxx.xxx.","..xxxxx..","....x....",".xxx.xxx.","...x.x..."],
				Vector3(0,h*.51+1.91,z+.81),1.,.61,GLAZE_BLUE,GLAZE)
		else:
			var r := h*.31
			mask(0,h*.51+1.47,z,r*2.11,r*2.11,1.47,r*.61,INDIGO,GLAZE)
			ring(0,h*.51+1.47,z+.56,r,1.34,1.61,GILT,BR,12)
			mask(0,h*.61+1.74,z+1.17,r*.96,r*.96,.91,r*.24,BUTTER,LIT)
			for s in SIDES: box(s*r*.51,h*.54+s,z+1.23,r*.77,.81,.67,BISQUE,GLAZE)
		pop()
	# Upswept eaves and suspended lanterns.
	slab(0,h+.31,0,width+1.,1.41,width+1.,2.11,WOOD)
	for i in 3:
		var w := width+5.-i*2.71
		slab(0,h+1.47+i*1.31,0,w,1.47,w,1.31,GLAZE_BLUE if i%2 else INDIGO,GLAZE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.,0))
		var x := width*.5+1.77
		link(Vector3(x-3.71,h+4.71,x-3.71),Vector3(x,h+1.41,x),1.41,1.71,GILT,BR)
		box(x,h+2.44,x,2.17,3.74,2.21,GILT,BR)
		box(x,h-.71,x,.67,3.74,.67,GILT,BR)
		mask(x,h-3.31,x,2.91,3.47,2.74,.61,BUTTER,LIT)
		box(x,h-5.11,x,3.11,.94,3.11,GILT,BR)
		box(x,h-6.71,x,1.14,2.37,1.17,RED)
		pop()
	if tea:
		slab(0,h+4.71,0,width+2.,1.11,width+2.,5.67,GILT,BR)
		slab(0,h+5.61,0,width+2.,1.36,width+2.,5.67,Color("19bde2"),CUT)
		box(0,3.,15.41,5.17,4.91,4.67,SKY,CUT)
		for s in SIDES: box(s*2.71,2.11,15.74,1.11,3.44,4.87,ICE,GLAZE)
	else:
		for i in 4:
			box(0,1.11+i*.91,18.11-i*1.94,9.67,2.17+i*1.47,2.17,GLAZE_BLUE,GLAZE)
			for s in SIDES:
				box(5.47*s,1.47+i*.87,18.11-i*1.94,2.47,2.91+i*1.71,2.17,BISQUE,GLAZE)
	for s in SIDES:
		mask(8.47*s,3.31,11.11,6.47,4.77,5.41,1.14,BISQUE,GLAZE)
		motif([".xxx.","x...x","x.xx.","xxxxx"],Vector3(8.47*s,3.31,13.94),1.,.81,Color("94c6b6"),GLAZE)
	joint(J.BODY)

func _bow() -> void:
	var ink := _choice(GLAZE_BLUE,JADE,PLUM)
	var arrow := _choice(SKY,MINT,LOTUS_PINK)
	_moon_gate(false)
	slab(0,22.74,0,20.41,2.11,20.41,4.41,BISQUE,GLAZE)
	slab(0,24.41,0,16.11,1.64,16.11,3.11,GILT,BR)
	for s in SIDES:
		box(s*5.31,28.41,0,3.17,7.31,14.41,WOOD)
		for z in SIDES:
			box(s*5.31,26.11,z*6.41,3.77,1.47,2.47,GILT,BR)
			box(s*5.31,31.67,z*6.41,3.77,1.47,2.47,GILT,BR)
		push(Vector3(7.41*s,31.11,-.71),Vector3(0,90*s,0))
		ring(0,0,0,3.71,1.41,1.67,GILT,BR)
		_stud(0,0,1.,3.84)
		pop()
	mask(0,34.11,0,9.71,6.77,26.41,1.71,WOOD)
	mask(0,34.11,8.,13.47,7.71,5.67,1.44,GILT,BR)
	box(0,37.17,0,7.41,1.14,26.47,ink,GLAZE)
	# A porcelain quiver on the aft rail shows exactly which colour is loaded.
	for s in ([-1.,1.] if rank>=3 else [-1.]):
		push(Vector3(s*9.,32.11,-10.),Vector3(-14,0,-s*11.))
		mask(0,0,0,7.17,12.31,6.17,1.41,ink,GLAZE)
		box(0,0,3.17,5.97,9.31,.71,BISQUE,GLAZE)
		_flower(Vector3(0,0,3.61),.77,ink)
		for y in SIDES: box(0,y*5.31,0,7.47,1.61,6.71,GILT,BR)
		for i in 3:
			box((i-1)*2.41,8.41,0,.74,6.11,.71,WOOD)
			_gem(Vector3((i-1)*2.41,11.71+(i%2)*1.71,0),1.44,arrow)
		pop()
	for s in SIDES:
		var hinge := Vector3((3.11 if path==1 else 2.)*s,35.,8.)
		joint(J.COWL,hinge)
		var span: Array[Vector3] = [hinge,Vector3(10.*s,35.,10.),Vector3(17.*s,36.,7.41),
			Vector3(21.*s,37.,1.14),Vector3(21.*s,38.,-4.41)]
		strip(span,4.14,3.11,GILT,BR,.87)
		for i in span.size(): span[i].y+=1.41
		strip(span,1.64,.91,BUTTER,BR,.77)
		for i in 4:
			var x: float = (10.+2.57*i)*s
			var z := 8.71-i*1.41
			var quill:=Vector3(x+s*(5.41+rank),32.+i*.44,z+1.14)
			strip([Vector3(x,35.,z),quill,quill+Vector3(s*1.91,1.71,-.41)],2.54,1.71,GOLD,BR,.51)
			link(Vector3(x,35.71,z+.81),quill+Vector3.UP*.71,1.37,1.17,BUTTER,BR)
			if rank>=3:
				link(quill,quill+Vector3(s*3.41,3.71,-.71),1.31,1.14,arrow,CUT)
		# Phoenix head, beak and swept head feathers at the bent limb.
		mask(21.*s,40.,-4.41,6.44,4.71,4.71,1.11,GILT,BR)
		box(s*19.17,39.91,-2.11,2.84,1.71,1.74,BUTTER,BR)
		box(20.64*s,40.47,-1.91,1.47,1.34,.97,INK)
		box(20.51*s,40.71,-1.31,.74,.71,.47,arrow,LIT)
		strip([Vector3(s*19.11,39.91,-2.11),Vector3(s*17.11,40.11,.41),
			Vector3(s*16.84,38.74,1.74)],1.47,1.47,GOLD,BR,.71)
		for i in 3:
			link(Vector3(22.*s,40.,-4.41),Vector3((25.+i*.73)*s,42.+i*1.71,-5.41+i*.71),
				1.77,1.67,GILT,BR)
			if rank>=2:
				link(Vector3(21.*s,38.,-4.41),Vector3((23.+i*1.74)*s,34.+i*1.41,-5.37),
					1.77,1.14,ink,GLAZE)
				link(Vector3(21.*s,41.,-5.31),Vector3((22.+i*1.91)*s,51.47-2.67*i,-10.41),
					2.14,1.77,ink if i%2==0 else arrow,GLAZE)
				box((22.+i*1.91)*s,51.47-2.67*i,-10.41,1.84,1.81,1.84,GILT,BR)
		if path==2:
			ring(20.31*s,41.,-7.,5.31,.91,1.44,arrow,CUT,12)
			_gem(Vector3(20.31*s,46.31,-7.),2.11,arrow)
		joint(J.MOON_CORD,hinge)
		link(Vector3(21*s,38.,-4.41),Vector3(3.41*s if path==1 else 0.,38.,-11.),.64,.64,BONE)
	for x in ([-3.41,3.41] if path==1 else [0.]):
		push(Vector3(x,38.,0))
		joint(J.LANCER)
		box(0,0,0,1.41,1.41,28.,ink,GLAZE)
		for s in SIDES:
			box(s,0,-11,1.11,3.41,6.,ink,GLAZE,Vector3(0,0,-27*s))
		for i in 4:
			var w := (7.31 if path==2 else 5.61)-1.17*i
			box(0,0,12.+1.77*i,w,w,1.89,arrow if i>0 else GILT,CUT,Vector3(0,0,45))
		tip(Vector3(0,0,18.47))
		pop()

func _bud(at: Vector3, r: float, blossom: Color) -> void:
	push(at)
	slab(0,0,0,7.47*r,1.41*r,7.47*r,1.84*r,JADE,GLAZE)
	for i in 5:
		push(Vector3.ZERO,Vector3(0,72.*i,0))
		mask(0,1.67*r,1.61*r,2.71*r,3.74*r,1.81*r,.77*r,blossom,GLAZE)
		box(0,3.37*r,2.11*r,1.74*r,1.47*r,1.57*r,BISQUE,GLAZE)
		pop()
	box(0,2.67*r,0,2.11*r,2.11*r,2.11*r,BUTTER,LIT)
	pop()

func _kettle() -> void:
	var color := _choice(Color("f64012"),Color("cf2338"),JADE)
	var fin := _choice(ORANGE,RED,SKY)
	_moon_gate(true)
	slab(0,20.,0,18.67,3.31,18.67,4.17,WOOD)
	slab(0,22.11,0,19.31,1.41,19.31,4.41,GILT,BR)
	for s in SIDES:
		_bud(Vector3(12.31*s,19.47,-4.),.94,LOTUS_PINK)
		_bud(Vector3(12.31*s,19.41,4.),.77,LOTUS_PINK)
		for i in 3:
			box(9.14*s+i*s*1.41,19.91,8.41-i*2.14,2.41,2.41+i*1.41,2.47,SKY,CUT)
			box(9.14*s+i*s*1.41,21.41+i*.71,8.41-i*2.14,2.51,1.71,2.61,ICE,GLAZE)
	# The teacups are on the rotating tray, just below the gilded lips.
	box(0,19.71,13.31,13.71,1.71,6.41,WOOD)
	for s in SIDES:
		slab(s*3.31,21.41,13.31,4.14,2.31,4.14,.91,BISQUE,GLAZE)
		slab(s*3.31,22.61,13.31,5.31,1.36,5.31,1.14,BISQUE,GLAZE)
		box(s*3.31,23.41,13.31,3.11,.47,3.11,GILT,CUT)
		_flower(Vector3(s*3.31,22.17,15.84),.47,GLAZE_BLUE)
	# Widened shoulders allow alternating glazed scale inlays on both flanks.
	for i in 8:
		var w: float = [11.17,17.41,21.31,24.,24.,22.41,19.41,13.11][i]
		var z := (i-3.5)*3.71
		mask(0,34.,z,w,w*.87,3.81,w*.19,BISQUE,GLAZE)
		if i in [1,3,4,6]:
			box(0,34.+w*.37,z,w*.61,3.11,3.91,color,GLAZE)
	for s in SIDES:
		joint(J.BODY)
		push(Vector3(s*11.61,34.,-1.71),Vector3(0,90*s,0))
		for i in 4:
			for j in 3:
				var x: float = (i-1.5)*3.41*s
				var y := (j-1)*3.41+(i%2)*1.11
				var z := .31-.67*absf(i-1.5)-absf(y)*.071
				box(x,y,z,3.41,3.47,1.77,GILT,BR)
				mask(x,y+.31,z+.71,3.21,3.17,1.14,.71,color if (i+j)%3 else BISQUE,GLAZE)
		pop()
		push(Vector3(7.71*s,35.17,10.77),Vector3(0,s*31.,0))
		box(0,.91,0,5.17,6.31,3.41,BISQUE,GLAZE)
		box(0,4.47,.14,4.77,2.71,3.11,color,GLAZE)
		box(s*1.64,-1.71,1.71,3.77,1.67,1.24,BLUSH,GLAZE)
		joint(J.BUTTON_EYE,Vector3(0,1.,1.81))
		_bead_eye(0,1.,1.81,4.77,INK)
		pop()
		joint(J.PETAL_L if s>0. else J.PETAL_R,Vector3(9.*s,30.,5.))
		for j in range(4+mini(rank,3)):
			var x: float = s*(9.61+j*1.71)
			box(x,29.-j*.77,4.71-j,2.11,2.44,7.71-j*.54,fin if j%2 else color,GLAZE,Vector3(11,0,0))
			box(x,28.41-j*.77,7.87-j*1.24,2.14,1.71,1.41,BISQUE,GLAZE)
	# The fish tail grows from a hollow porcelain handle.
	push(Vector3(0,36.,-15.31),Vector3(0,90,0))
	joint(J.BODY)
	ring(0,0,0,7.11,3.31,4.17,BISQUE,GLAZE,12)
	ring(0,0,0,5.41,1.31,4.61,GILT,BR,12)
	joint(J.PENDULUM,Vector3(6.41,0,0))
	for s in SIDES:
		for j in 5:
			var x := 6.31+j*1.71
			var y: float = s*(1.11+j*2.41)
			box(x,y,0,5.71,3.11,3.67,fin if j%2 else color,GLAZE)
			box(x+2.71,y,0,2.17,2.91,3.71,BISQUE,GLAZE)
			for t in SIDES:
				box(x,y,t*2.11,4.91,2.11,.91,fin,GLAZE,Vector3(0,0,s*21))
				if rank>=2:
					box(x-2.71,y,t*2.57,1.11,2.31,.71,GILT,BR)
		for i in range(2+mini(rank,3)):
			box(13.11-i*1.71,s*(12.11+i*.77),0,2.71,2.91,4.11,color if i%2 else fin,GLAZE)
			box(13.11-i*1.71,s*(13.71+i*.77),0,2.71,1.37,4.14,BISQUE,GLAZE)
	pop()
	joint(J.PUMP_ROD,Vector3(0,44.,0))
	slab(0,44.11,0,16.,1.64,16.,3.64,GILT,BR)
	slab(0,45.11,0,13.,1.31,13.,3.41,BUTTER,BR)
	_bud(Vector3(0,46.71,0),1.61+.14*rank,LOTUS_PINK)
	for x in ([-3.41,3.41] if path==1 else [0.]):
		push(Vector3(x,34.11,11.47),Vector3(-9.,0,0))
		joint(J.TRUNNION)
		mask(0,0,2.41,6.31,5.41,5.77,1.17,fin,GLAZE)
		_tube(8.41,2.41 if path==1 else 3.11,GOLD,GILT,fin,true)
		pop()
	if rank>=2:
		for s in SIDES:
			_pendant(Vector3(s*12.71,25.71,3.41),color)
			joint(J.PETAL_L if s>0. else J.PETAL_R,Vector3(9.11*s,32.,-6.))
			for i in 3:
				var tip_at := Vector3((15.31+i*.71)*s,34.41-i*2.17,-11.41-i*1.61)
				link(Vector3(9.11*s,32.,-6.),tip_at,2.17,2.64,fin,GLAZE)
				box(tip_at.x,tip_at.y,tip_at.z,2.67,2.47,2.81,BISQUE,GLAZE)
	if rank>=3:
		joint(J.BODY)
		for s in SIDES: _bud(Vector3(11.71*s,41.91,-8.),.87,MINT)
	if path==2:
		joint(J.TURNTABLE,Vector3(0,45.,0))
		for i in 3:
			push(Vector3(0,45.,0),Vector3(0,120*i,0))
			strip([Vector3(0,0,3.),Vector3(0,6.,7.),Vector3(0,7.,10.),Vector3(0,5.,12.)],
				1.47,1.77,SKY,CUT,.66)
			_gem(Vector3(0,4.,12.),1.44,ICE)
			pop()

func _lotus(at: Vector3, tint: Color, light: Color) -> void:
	push(at)
	joint(J.BODY)
	slab(0,-2.,0,11.,2.,11.,2.7,GILT,BR)
	for band in 2 if rank<3 else 3:
		var n:=8-band
		for i in n:
			push(Vector3.ZERO,Vector3(0,360.*i/n+band*24.,0))
			var root:=Vector3(0,-.77,2.91-band*.77)
			joint(J.LOTUS_CUP,root)
			var mid:=root+Vector3(0,1.97+band*.87,3.74-.96*band)
			var end:=root+Vector3(0,4.11+band*1.07,5.91-1.91*band)
			plume([root,mid,end],[Vector2(3.11,1.71),Vector2(4.61-band*.67,2.44),Vector2(.31,.57)],
				[tint.darkened(.21),tint.lightened(.27+band*.13)],CUT)
			wedge(mid+Vector3(0,-.81,.94),end,Vector2(1.24,.67),Vector2(.11,.31),tint,GLAZE)
			pop()
	joint(J.STAMEN,Vector3(0,3.,0))
	_oval(Vector3(0,3.,0),Vector3(6.,6.,6.),light,CUT)
	box(0,6.,0,2.44,1.77,2.44,LEMON,LIT)
	tip(Vector3(0,6.91,0))
	pop()

func _rabbit() -> void:
	var ink := _choice(JADE,IRIS_BLUE,GLAZE_BLUE)
	var light := _choice(Color("35ddee"),Color("b189ff"),MINT)
	var moon := _choice(BUTTER,Color("cab1ff"),ICE)
	# The lunar garden sits in a carved jade reliquary.
	joint(J.BASE)
	slab(0,1.11,0,26.64,2.22,23.74,3.31,Color("205449"),GLAZE)
	slab(0,5.71,0,24.61,8.17,21.91,2.77,ink,GLAZE)
	slab(0,9.91,0,26.41,1.47,23.41,3.17,MINT,GLAZE)
	for s in SIDES:
		for z in SIDES:
			box(11.74*s,5.14,10.14*z,3.14,9.11,3.41,SEA,GLAZE)
			box(11.74*s,9.41,10.14*z,3.77,2.77,3.81,GILT,BR)
			box(11.74*s,1.71,10.14*z,4.41,2.71,4.17,ink,GLAZE)
		motif(["..xxx.","xx...x","x.xx.x","x...x.","xxxxx."],Vector3(7.44*s,5.47,11.47),1.06,.91,BISQUE,GLAZE)
	push(Vector3(0,5.47,-11.03),Vector3(0,180,0))
	for s in SIDES:
		motif(["..xxx.","xx...x","x.xx.x","x...x.","xxxxx."],Vector3(6.71*s,0,.21),.91,.66,BISQUE,GLAZE)
		box(0,s*3.24,.17,20.13,.64,.71,GILT,BR)
	_flower(Vector3(0,0,.41),1.,LOTUS_PINK)
	pop()
	ring(0,5.47,11.41,3.47,1.37,1.47,GILT,BR)
	mask(0,5.47,11.61,5.47,5.47,1.34,1.31,INDIGO,GLAZE)
	mask(0,5.47,12.41,4.,4.,.74,1.11,moon,CUT)
	mask(.81,6.11,12.81,3.11,3.11,.64,.81,INDIGO,GLAZE)
	joint(J.BODY)
	slab(0,11.41,0,20.71,2.17,18.31,4.71,Color("4d994c"),GLAZE)
	for s in SIDES:
		joint(J.BODY)
		for i in 3:
			push(Vector3(s*10.41,11.41,-5.41+i*3.71),Vector3(7.,0,-s*(11.+i*11.)))
			taper(0,3.,0,Vector2(2.41,2.67),Vector2(3.11,2.71),6.11,light,CUT)
			taper(0,7.,0,Vector2(3.11,2.71),Vector2(.17,.34),2.17,ICE,CUT)
			pop()
		for j in range(2+mini(rank,3)):
			push(Vector3(s*8.71,11.71,3.11-j*2.41),Vector3(0,s*(41.+j*21.),0))
			slab(0,0,3.71,6.31,1.41,8.71,1.47,JADE,GLAZE)
			box(0,.71,3.71,.61,.41,7.71,MINT,GLAZE)
			pop()
		if rank>=2:
			_bud(Vector3(s*13.41,12.71,-1.71),1.41,LOTUS_PINK)
		_bud(Vector3(10.77*s,12.41,8.87),1.61,LOTUS_PINK)
		for i in 4:
			push(Vector3(9.81*s,12.11,8.21),Vector3(0,i*90+41.,0))
			plume([Vector3.ZERO,Vector3(0,.14,3.31),Vector3(0,1.61,5.41)],
				[Vector2(1.64,.67),Vector2(3.71,1.21),Vector2(.41,.54)],
				[JADE,MINT],GLAZE,Vector3.UP)
			pop()
		box(s*11.91,5.17,0,1.41,1.14,17.91,GILT,BR)
		push(Vector3(s*12.41,5.11,0),Vector3(0,s*90,0))
		mask(0,0,0,7.41,6.71,1.21,1.37,INDIGO,GLAZE)
		_flower(Vector3(0,0,.87),.81,GILT)
		pop()
		_pendant(Vector3(11.74*s,10.17,10.14),RED)
	# A separate luminous moon and orbit rim frame the lifted lotus.
	push(Vector3(16.27,46.47,-5.41),Vector3(-14.,-8.,0))
	joint(J.BODY)
	var limb:Array[Vector3]=[]
	for i in range(-6,7):
		var u:=i*1.91
		var half:=sqrt(11.61*11.61-u*u)
		limb.append(Vector3(-half,u,half))
	inlay(limb,0,4.41,moon,GLAZE)
	inlay(limb,2.11,1.44,moon,GLAZE)
	ring(0,0,2.71,11.54,.67,.87,GILT,BR,20)
	for k in 3:
		var x:=9.47-2.94*k
		var top:=-sqrt(11.61*11.61-x*x)
		var fall:=3.47+(2-k)*1.77
		joint(J.PENDULUM,Vector3(x,top,1.11))
		box(x,top-.5*fall,1.11,.44,fall,.47,GILT,BR)
		box(x,top-fall,1.11,1.61,1.61,1.41,BUTTER,BR,Vector3(0,0,45))
	joint(J.BODY)
	for i in 3:
		mask(4.71-3.11*(i%2),5.21-3.31*i,2.94,2.97-i*.47,2.11-i*.31,.57,.57,moon.darkened(.16),GLAZE)
	for i in mini(rank,3):
		var p:=Vector3(6.41+i*2.41,6.41-i*2.41,2.41)
		strip([p,p+Vector3(3.41,1.11,0),p+Vector3(6.41,.71,0)],1.91,1.61,MILK,GLAZE,.71)
	push(Vector3(0,0,-2.34),Vector3(0,180,0))
	ring(0,0,.11,8.38,.58,.71,GILT,BR,16)
	motif([".......xx","..xxx.x..",".x...x...",".x.xx.x..","..x...x..","xx...x...","..xxxxxxx"],Vector3(0,-2.77,.17),.93,.47,JADE,GLAZE)
	_flower(Vector3(-3.1,2.47,.31),.91,LOTUS_PINK)
	_flower(Vector3(2.84,4.21,.31),.64,LOTUS_PINK)
	pop()
	joint(J.PRISM_LENS)
	ring(0,0,-1.,13.31,.81,1.04,GILT,BR,20)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,0,90*i))
		_stud(0,13.31,-.81,2.41)
		pop()
	pop()
	push(Vector3(-3.71,3.11,-1.41))
	joint(J.BODY)
	_oval(Vector3(0,19.,-2.),Vector3(16.,19.,15.),BISQUE,GLAZE)
	_oval(Vector3(0,16.,-10.),Vector3(7.,8.,7.),MILK,GLAZE)
	for s in SIDES:
		box(s*2.46,25.24,-8.61,4.54,3.49,1.93,ink,GLAZE,Vector3(0,0,s*32))
		box(s*2.13,22.51,-9.01,1.71,4.41,1.27,ink,GLAZE,Vector3(0,0,s*19))
	_stud(0,25.31,-9.74,2.42)
	slab(0,25.31,-1.,15.,2.71,14.,3.41,ink,GLAZE)
	slab(0,26.41,-1.,14.41,1.41,13.41,3.,GILT,BR)
	_oval(Vector3(0,32.,-.61),Vector3(17.61,13.91,16.47),BISQUE,GLAZE)
	slab(0,30.31,4.11,13.,5.41,10.81,2.77,MILK,GLAZE)
	box(0,31.36,9.67,2.31,1.64,1.11,BLUSH,GLAZE)
	box(0,29.81,9.74,1.14,1.71,.77,COPPER,BR)
	box(0,29.31,10.17,1.17,.91,.44,LOTUS_PINK,GLAZE)
	for s in SIDES:
		joint(J.BODY)
		_oval(Vector3(s*6.,14.56,-.87),Vector3(9.,10.,12.),BISQUE,GLAZE)
		slab(s*6.,11.77,5.,7.,3.41,10.,1.61,BISQUE,GLAZE)
		for i in 3: box(4.26*s+i*1.71*s,11.77,9.86,1.47,2.01,1.31,MILK,GLAZE)
		strip([Vector3(s*7.,23.,-1.),Vector3(s*6.+2.,22.,5.),Vector3(s*5.+4.,26.,11.)],
			4.17,4.41,BISQUE,GLAZE,.84)
		box(s*5.+4.,26.,11.,4.41,3.44,4.14,MILK,GLAZE)
		box(s*5.31,33.11,5.81,4.11,4.81,3.17,BISQUE,GLAZE)
		var eye := Vector3(s*5.11,33.61,7.67)
		joint(J.BUTTON_EYE,eye)
		_bead_eye(eye.x,eye.y,eye.z,4.41,INDIGO)
		joint(J.BODY)
		mask(s*6.43,31.21,7.61,3.11,1.51,1.57,.41,BLUSH,GLAZE)
		box(s*.77,29.11,9.71,1.71,.41,.64,COPPER,BR,Vector3(0,0,19*s))
		push(Vector3(s*3.41,36.,-1.),Vector3(-17.,0,56. if s<0. else -9.))
		joint(J.PORCELAIN_EAR)
		var bend:=1.27 if s>0 else -3.41
		var end:=Vector3(1.91,19.77,-2.14) if s>0 else Vector3(-7.71,15.11,.74)
		var p:=Vector3(0,7.61,.0)
		var q:=Vector3(bend,13.11,-.47)
		plume([Vector3.ZERO,p,q,end],
			[Vector2(4.61,3.71),Vector2(7.17,4.67),Vector2(6.81,4.07),Vector2(2.11,2.17)],
			[BISQUE,MILK,BISQUE],GLAZE)
		var peak:=end.lerp(q,.26)+Vector3(0,0,1.31)
		plume([Vector3(0,1.71,2.04),p+Vector3(0,0,2.37),q+Vector3(0,0,2.01),peak],
			[Vector2(1.21,.57),Vector2(4.11,.87),Vector2(3.91,.71),Vector2(.31,.51)],
			[BLUSH,BLUSH.lightened(.31),BLUSH.lightened(.49)],GLAZE)
		_flower(Vector3(0,3.41,2.91),.71,GILT)
		pop()
		var knot:=Vector3(s*3,26,-6)
		joint(J.LUNAR_SILK,knot)
		var a:=Vector3(s*9,27,-12)
		var b:=Vector3(s*14,24,-16)
		var c:=Vector3(s*18,26,-14)
		var end_silk:=Vector3(s*(19.+rank),27.-rank,-9.)
		plume([knot,a,b,c,end_silk],[Vector2(1.11,2.31),Vector2(1.31,3.91),Vector2(1.27,3.31),
			Vector2(1.21,4.11),Vector2(.91,2.37)],[ink,ink.lightened(.16),ink,ink],GLAZE,Vector3.UP)
		wedge(c,end_silk,Vector2(1.41,.67),Vector2(.47,1.77),GILT,BR)
		if rank>=2:
			var v:=Vector3(0,-3.41,-1.41)
			strip([knot,a+v,b+v,c+v,end_silk+v],.91,1.47,ink,GLAZE,.67)
	joint(J.BODY)
	for i in range(-3,4):
		var a := i*.41
		box(sin(a)*3.11,40.71-3.11*cos(a),5.91,1.37,1.41,1.91,GILT,BR,Vector3(0,0,rad_to_deg(a)))
	if rank>=3:
		_pendant(Vector3(-17.41,40.47,-5.71),RED)
		mask(-17.41,36.,-5.71,3.91,4.11,3.71,.77,BUTTER,LIT)
	if path==1:
		joint(J.PRISM_LENS,Vector3(0,32.,-4.))
		for i in 6:
			push(Vector3(0,32.,-4.),Vector3(0,0,60*i))
			_gem(Vector3(0,19.31,0),2.71,light)
			pop()
	if path==2:
		joint(J.TURNTABLE,Vector3(0,29.,0))
		for s in SIDES: _gem(Vector3(s*17.,29.,0.),4.11,light)
	_lotus(Vector3(6.41,27.11,12.91),LOTUS_PINK if path==1 else light,light)
	pop()

func _roof(y: float, r: float, ink: Color) -> void:
	joint(J.BODY)
	slab(0,y,0,1.91*r,1.41,1.91*r,2.43,GILT,BR)
	for i in 4:
		var w := 2.*r - i*3.47
		slab(0,y+1.16+i*1.42,0,w,1.71,w,1.31,ink if i%2==0 else INDIGO,GLAZE)
	for i in 4:
		push(Vector3(0,y,0),Vector3(0,i*90,0))
		for x in 5:
			link(Vector3((x-2)*r*.17,6.,r*.34),Vector3((x-2)*r*.36,1.7,r),1.12,1.16,ink.lightened(.17),GLAZE)
		link(Vector3(.43*r,6.,.43*r),Vector3(r,2.,r),1.21,1.34,GILT,BR)
		box(r,3.17,r,1.63,3.71,1.61,GILT,BR)
		box(r,5.1,r,1.91,1.91,1.91,BUTTER,BR,Vector3(0,0,45))
		pop()
	slab(0,y+6.84,0,7.,1.51,7.,1.61,GILT,BR)

# A bronze thunder bell hangs from the top rail. Graduated chimes and
# their striker each move around a real suspension point.
func _chimes() -> void:
	var ink := _choice(Color("ab1e2b"),Color("5d2889"),Color("125464"))
	var glow := _choice(SKY,BLUSH,MINT)
	var bronze := _choice(Color("39736b"),Color("594975"),Color("8e471e"))
	joint(J.BODY)
	slab(0,1.36,0,41.17,2.71,15.41,3.14,Color("485767"),FE)
	slab(0,5.11,0,38.71,5.47,12.77,2.17,bronze,ENAMEL)
	slab(0,8.11,0,40.47,1.31,13.31,2.41,GILT,BR)
	slab(0,9.31,0,39.11,1.61,11.11,2.41,ink,ENAMEL)
	motif(["...xxx","..xxx.",".xxxx.","...x..","..x..."],Vector3(0,5.11,6.77),1.11,.84,GILT,BR)
	for s in SIDES:
		joint(J.BODY)
		motif(["..xxx.","xx...x","x.xx.x","xx..xx",".xxx.."],Vector3(7.71*s,5.11,6.44),.91,.71,GILT,BR)
		box(18.11*s,25.41,0,3.31,33.47,4.71,ink,ENAMEL,Vector3(0,0,3.*s))
		for j in 3: box((18.77-j*.71)*s,11.41+j*13.,0,4.31,2.41,5.71,GILT,BR)
		push(Vector3(8.74*s,5.22,-6.52),Vector3(0,180,0))
		for i in 2:
			motif([".xxxx.","x....x","x.xx.x","x..x.x",".xx..x"],Vector3(i*5.7*s,0,0),.82,.77,GILT,BR)
		pop()
		_guardian_lion(s,glow)
		joint(J.BODY)
		for i in range(1+mini(rank,3)):
			box(s*(15.11+i*2.21),41.31+i*1.41,0,2.91,2.71,7.71,ink,ENAMEL)
			box(s*(15.11+i*2.21),42.71+i*1.41,0,2.91,.91,7.91,GILT,BR)
		if rank>=3:
			_pendant(Vector3(s*22.11,43.71,1.41),glow)
		_roof_dragon(s)
		for j in 2:
			joint(J.BODY)
			var y := 23.71+j*11.77
			box(s*14.31,y,0,13.11,2.31,3.41,ink,ENAMEL)
			box(s*20.47,y,0,2.71,2.91,3.91,GILT,BR)
			for k in range(2 if rank==1 else 3):
				var x: float = s*(8.77+k*3.57)
				push(Vector3(x,y-1.11,0))
				joint(J.PENDULUM)
				var h := 4.31-k*.57+j*.47
				box(0,-1.,0,.67,2.41,.71,GILT,BR)
				box(0,-1.91-h*.5,0,2.61,h,2.91,bronze,ENAMEL)
				box(0,-1.91-h,0,3.41,.97,3.41,GILT,BR)
				box(0,-2.41,0,2.71,.94,2.97,COPPER,BR)
				box(0,-1.91-h*.54,1.51,2.71,.61,.41,GILT,BR)
				_stud(0,-2.11-h*.47,1.47,1.11)
				box(0,-2.47-h,0,1.,1.41,1.,glow,CUT)
				pop()
	joint(J.BODY)
	box(0,40.44,0,34.71,3.71,5.71,ink,ENAMEL)
	box(0,42.47,0,35.41,1.17,5.11,GILT,BR)
	for s in SIDES:
		link(Vector3(s*16.11,40.11,0),Vector3(s*21.31,43.41,0),3.71,5.47,ink,ENAMEL)
		box(21.31*s,43.41,0,2.71,4.11,5.71,GILT,BR)
		box(7.47*s,40.41,0,1.44,4.47,5.77,BUTTER,BR)
	ring(0,42.,2.71,3.37,1.31,1.91,GILT,BR)
	_stud(0,42.,3.71,3.71,ink)
	joint(J.PENDULUM,Vector3(0,39.,0))
	ring(0,36.47,0,2.37,1.37,1.41,GILT,BR)
	slab(0,32.64,0,8.71,3.41,8.71,2.31,GILT,BR)
	slab(0,26.31,0,12.41,11.41,12.41,3.41,bronze,ENAMEL)
	slab(0,21.41,0,13.71,5.11,13.71,3.41,bronze,ENAMEL)
	for i in 4:
		var w := 14.47-i*.91
		slab(0,18.71+i*4.31,0,w,1.31,w,w*.24,GILT,BR)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45.*i,0))
		_stud(0,29.31,6.41,1.41)
		pop()
	push(Vector3(0,25.26,-6.62),Vector3(0,180,0))
	ring(0,0,0,4.17,.89,1.21,GILT,BR)
	mask(0,0,.21,6.81,6.81,.83,1.41,INDIGO,FE)
	motif(["xxxxxx","x.x..x","xxx.xx","...x.x","xx.x.x","x..xxx"],Vector3(0,0,.76),.82,.47,glow,CUT)
	pop()
	mask(0,25.11,6.41,6.17,7.17,1.41,1.71,INDIGO,FE)
	motif(["..xxx",".xxx.",".xxxx","..xx.",".xx..","x...."],Vector3(0,25.11,7.17),1.,.77,glow,LIT)
	tip(Vector3(0,25.11,7.71))
	box(0,16.91,0,2.91,4.71,2.91,GILT,BR)
	if rank>=2:
		for s in SIDES: _pendant(Vector3(19.71*s,35.17,2.11),RED)
	if rank>=3:
		joint(J.FLING,Vector3(6.11,39.,12.47))
		link(Vector3(6.11,39.,12.47),Vector3(4.41,23.41,12.47),.91,.94,RED)
		mask(4.41,23.41,12.47,4.71,4.71,7.11,1.11,WOOD)
		ring(4.41,23.41,15.11,2.11,.91,1.77,GILT,BR)
		_stud(4.41,23.41,16.11,2.17)
	if path==1:
		joint(J.PRISM_LENS,Vector3(0,29.,-4.11))
		ring(0,29.,-4.11,17.,.87,1.17,GILT,BR,16)
		for i in 8:
			push(Vector3(0,29.,-4.11),Vector3(0,0,45*i))
			_gem(Vector3(0,17.,0),2.11,glow)
			pop()
	if path==2:
		for s in SIDES:
			push(Vector3(21.31*s,42.,0))
			joint(J.PENDULUM)
			box(0,-4.31,0,.91,8.71,.91,GILT,BR)
			slab(0,-11.41,0,5.71,7.31,5.71,1.47,bronze,ENAMEL)
			slab(0,-14.31,0,6.11,1.47,6.11,1.37,GILT,BR)
			_gem(Vector3(0,-16.,0),2.11,glow)
			pop()

func _guardian_lion(s: float, glow: Color) -> void:
	push(Vector3(s*16.31,0,7.71),Vector3(0,-s*17.,0))
	slab(0,2.47,0,9.41,4.91,8.44,1.17,Color("485767"),FE)
	box(0,5.11,0,9.64,1.41,8.77,GILT,BR)
	mask(0,8.47,0,6.17,6.31,6.71,1.47,STEEL,FE)
	mask(0,13.11,.91,7.41,7.11,6.77,1.41,TITAN,FE)
	slab(0,10.41,1.,6.41,1.44,6.84,1.31,GILT,BR)
	mask(0,11.91,4.14,5.31,2.64,1.77,.67,WOOD)
	for side in SIDES:
		box(side*2.11,7.41,2.41,2.71,3.84,4.71,TITAN,FE)
		box(side*2.31,16.41,1.14,2.61,2.14,2.71,STEEL,FE)
		box(side*1.67,14.,4.31,1.47,1.04,.84,glow,LIT)
		box(side*1.71,12.17,5.11,.81,1.47,.77,BISQUE,GLAZE)
		box(side*1.77,15.17,4.31,3.71,1.14,1.47,STEEL,FE,Vector3(0,0,side*21))
	_stud(0,9.91,4.11,1.84)
	pop()

func _roof_dragon(s: float) -> void:
	push(Vector3(s*10.71,43.11,0))
	strip([Vector3(s*7.41,1.,0),Vector3(s*4.14,3.91,0),Vector3(s*.77,1.41,0),
		Vector3(-s*2.11,2.11,0),Vector3(-s*3.14,5.71,0)],2.77,2.71,GILT,BR)
	mask(-s*3.41,6.41,0,5.44,3.91,3.61,.81,GILT,BR)
	box(-s*6.14,5.67,0,2.77,1.47,2.91,BUTTER,BR)
	box(-s*4.47,6.74,1.84,1.21,1.21,.91,RUBY)
	for i in range(1+mini(rank,3)):
		var a:=Vector3(-s*(3.11-i*1.31),7.41,0)
		strip([a,a+Vector3(s*1.61,2.74,0),a+Vector3(s*5.71,3.94-i*.81,0)],1.61,1.71,GOLD,BR,.51)
	for i in 3: box(-s*1.71,5.71+i*1.47,0,4.71,1.11,2.11,BUTTER,BR,Vector3(0,0,s*27.))
	pop()

# Granite spurs break up the base. The curling tips rise independently
# of the tower as the lantern concentrates its light.
func _breakwater() -> void:
	joint(J.BASE)
	slab(0,1.36,0,29.44,2.71,27.74,6.77,INDIGO,FE)
	slab(0,2.81,0,28.71,1.47,28.47,6.14,GLAZE_BLUE,CUT)
	for i in 11:
		push(Vector3.ZERO,Vector3(0,32.73*i,0))
		var h := 4.31+((i*7)%5)*1.71
		var z := 11.47+1.41*(i%3)
		box(0,h*.44,z,5.74,h*.87,4.77,Color("424361"),FE)
		box(-1.11,h*.76,z+.37,3.91,h*.49,4.44,Color("777797"),FE)
		if i%3==0: box(-1.14,h+.37,z+.37,4.11,1.17,4.67,EMERALD)
		pop()
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90*i+17,0))
		joint(J.TIDAL_FOAM)
		for j in 6:
			var x := -5.71+j*1.91
			var h := 2.31+j*.61+j*j*.21+(i%2)*1.71
			var z := 15.91-j*.11
			box(x,h*.5,z,2.17,h,4.31,GLAZE_BLUE,CUT)
			box(x,h*.66,z+1.41,2.11,h*.63,2.37,Color("1b9ac1"),CUT)
			box(x,h,z+1.37,2.17,1.71,2.81,ICE,GLAZE)
		mask(6.47,10.61+(i%2)*1.71,15.71,6.31,4.11,4.74,1.11,BISQUE,GLAZE)
		var crest := 10.61+(i%2)*1.71
		box(9.14,crest-1.14,15.71,2.41,2.91,3.34,ICE,GLAZE)
		# Raised porcelain curls and falling spray on the crest.
		strip([Vector3(2.51,crest-1.94,17.81),Vector3(4.37,crest+1.24,17.71),
			Vector3(7.75,crest+1.11,17.67),Vector3(9.41,crest-.81,17.84),
			Vector3(8.64,crest-2.94,18.01),Vector3(6.97,crest-2.77,18.07)],
			1.81,1.41,BISQUE,GLAZE,.57)
		box(6.94,crest-.67,18.21,2.44,1.64,1.04,AZURITE,CUT)
		for k in 3:
			var r := 1.37-k*.27
			box(9.31+1.44*k,crest+2.31-k*.71,16.41,r,r,r,ICE,GLAZE,Vector3(0,0,41.))
		for j in 4:
			box(4.41+j*1.64,2.77+j*1.11,14.17,1.91,4.77+j,4.81,Color("1b90bd"),CUT)
			box(4.41+j*1.64,4.81+j*1.61,15.27,1.94,1.71,3.71,ICE,GLAZE)
		pop()

func _shrine() -> void:
	var ink := _choice(GLAZE_BLUE,Color("442b83"),Color("256688"))
	var glow := _choice(Color("07e2ce"),Color("c645ff"),SKY)
	_breakwater()
	joint(J.BODY)
	for tier in 2:
		var y := 5.41+tier*15.31
		var r := 10.31-tier*3.71
		for i in 4:
			var w := 2.*r-i*.87
			slab(0,y+i*3.37,0,w,3.47,w,w*.21,BISQUE if tier==0 else INDIGO,GLAZE)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,90*i,0))
			mask(0,y+6.91,r-.41,4.41,7.71,1.27,.91,WOOD)
			box(0,y+6.91,r+.31,2.97,5.91,.77,BUTTER,LIT)
			box(0,y+6.91,r+.77,.74,6.67,.51,GILT,BR)
			box(r*.64,y+5.41,r-1.,1.67,12.31,1.77,INDIGO,GLAZE,Vector3(-7,0,0))
			if tier==0:
				motif(["...xx.",".xx..x","x.xxx.","xxxxx.","..x..."],Vector3(-5.21,y+5.11,r-.16),.84,.56,ink,GLAZE)
			pop()
		var roof_y := 16.44+tier*12.31
		var roof_r := 13.11-tier*2.71
		_roof(roof_y,roof_r,ink)
		for side in SIDES:
			push(Vector3(side*roof_r,roof_y+1.67,roof_r))
			joint(J.LUNAR_CHARM)
			box(0,-1.77,0,.81,3.71,.81,GILT,BR)
			slab(0,-4.41,0,2.91,2.77,2.91,.61,GILT,BR)
			box(0,-5.71,0,3.47,.94,3.47,BUTTER,BR)
			box(0,-6.41,0,1.04,1.67,1.04,GILT,BR)
			pop()
		joint(J.BODY)
	# The moon wraps around a miniature tiled pavilion. Its optical heart
	# is the only point used for the beam, including the eclipse form.
	push(Vector3(0,47.91,0),Vector3(-6.,-17.,0))
	slab(0,-12.31,0,8.31,1.91,8.31,1.71,ink,GLAZE)
	for i in range(-9,10):
		var a := i*.251-.31
		var w := 7.91-absf(i)*.71
		push(Vector3(-11.71*cos(a),11.71*sin(a),0),Vector3(0,0,-rad_to_deg(a)))
		box(0,0,0,w,3.71,5.41,GILT,BR)
		box(w*.34,0,0,w*.34,3.41,5.91,BUTTER,BR)
		box(-w*.41,0,0,w*.19,3.81,4.87,GOLD,BR)
		pop()
	motif(["...xxx..","..x...x.","xx.xxx.x","x.x.x..x","x..xxxx.",".xxx...."],Vector3(-10.71,-2.41,3.07),.96,.81,BUTTER,BR)
	motif(["...xx.","..x..x","xx.xx.","x.x...","..xxx."],Vector3(-6.47,-7.37,3.14),.94,.81,BUTTER,BR)
	# Chamfered lunar rim and staggered cloud curls.
	for s in SIDES:
		for i in range(1,3+mini(rank,3)):
			var a:float=s*.31*i
			box(-13.84*cos(a),13.84*sin(a),2.71,1.71,3.41,1.54,GOLD,BR,Vector3(0,0,-rad_to_deg(a)))
		# The cloud bank follows the eaves, with the taller curl on the windward side.
		var height:float=-23.11+s*1.97
		push(Vector3(9.11*s,height,7.67),Vector3(0,13*s,3*s))
		for i in mini(rank+1,4):
			var q:=Vector3(s*(i*3.11+1.11),1.61*sin(i*2.47),1.11-i*.71)
			var size:=5.74-.51*i
			mask(q.x,q.y,q.z,size,size,3.11,size*.23,BISQUE,GLAZE)
			mask(q.x,q.y+.47,q.z+.81,size-.67,size-.67,2.91,size*.21,MILK,GLAZE)
			if i==1 or i==3:
				motif([".xxx.","x...x","x.xxx",".xx.."],q+Vector3(0,.47,2.41),.74,.61,HONEY,BR)
		pop()
	_bell_lantern(ink,glow)
	if rank>=2:
		for s in SIDES: _pendant(Vector3(s*11.11,-21.91,4.),glow)
	push(Vector3(4.41,9.67,0),Vector3(71.,0,-17.))
	joint(J.TURNTABLE)
	ring(0,0,0,7.31,.71,.81,GILT,BR,12)
	box(7.31,0,0,1.17,1.11,6.81,BUTTER,BR)
	box(7.31,0,0,5.61,1.21,1.21,GILT,BR)
	_gem(Vector3(7.31,0,0),1.87,glow)
	pop()
	if rank>=3:
		joint(J.PRISM_LENS)
		ring(0,0,-2.11,13.41,.81,1.07,GILT,BR,16)
		for i in 4:
			push(Vector3(0,0,-2.11),Vector3(0,0,i*90))
			_gem(Vector3(0,13.41,0),1.81,glow)
			pop()
	if path==1:
		joint(J.BODY)
		mask(0,0,-5.11,28.71,28.71,2.71,6.74,Color("170f36"),Finish.NEBULA)
		ring(0,0,-4.41,14.11,1.17,1.71,glow,CUT,12)
		for s in SIDES:
			_gem(Vector3(s*14.11,0,-3.41),2.44,glow)
	if path==2:
		joint(J.PRISM_LENS)
		for i in 8:
			push(Vector3.ZERO,Vector3(0,0,i*45.))
			box(0,15.41,0,1.51,5.31,1.51,GILT,BR)
			box(0,16.41,0,4.47,1.14,1.17,BUTTER,BR)
			box(0,16.41,0,2.,2.,2.,glow,CUT,Vector3(0,0,45))
			pop()
	pop()

func _bell_lantern(ink: Color, glow: Color) -> void:
	joint(J.BODY)
	box(-.41,8.11,0,10.31,.86,1.21,GILT,BR)
	box(4.27,7.17,0,1.21,2.77,1.37,GILT,BR)
	push(Vector3(4.27,0,0))
	joint(J.BEACON)
	for i in 3:
		var w := 10.31-i*2.71
		slab(0,4.11+i*1.11,0,w,1.31,w,1.31,ink if i!=1 else INDIGO,GLAZE)
	for s in SIDES:
		slab(0,s*3.41,0,7.41,1.17,7.41,1.84,GILT,BR)
		box(s*5.11,4.71,0,1.31,2.27,1.31,GILT,BR)
		box(s*5.11,1.91,0,.81,3.31,.81,GILT,BR)
		box(s*5.11,.17,0,1.17,1.67,1.17,glow,CUT)
	slab(0,0,0,6.91,6.17,6.91,1.71,glow,CUT)
	_flower(Vector3(0,0,3.57),.77,ICE)
	box(0,0,3.97,1.71,1.71,.81,ICE,CORE,Vector3(0,0,45))
	box(0,-4.71,0,2.64,2.64,2.64,GILT,BR,Vector3(0,0,45))
	tip(Vector3(0,0,4.41))
	pop()

# Double-gourd celadon, gilded carp feet and a continuous gold repair
# across the actual waist and shoulder of the pot.
func _vase() -> void:
	var orchid := _choice(Color("ba3ed8"),Color("e44174"),Color("25b6d2"))
	var dew := _choice(Color("e336fd"),LOTUS_PINK,MINT)
	var porcelain := Color("b0e5d8") if rank==1 or path==2 else BISQUE
	joint(J.BODY)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.+45.,0))
		box(0,.87,10.77,4.41,1.74,4.67,COPPER,BR)
		strip([Vector3(0,1.,10.94),Vector3(0,4.,10.94),Vector3(0,6.,8.41),Vector3(0,10.,8.41)],
			2.81,2.11,GILT,BR)
		mask(0,5.44,11.11,5.17,3.91,4.64,1.21,GOLD,BR)
		for s in SIDES:
			box(s*1.31,5.97,13.27,1.14,1.14,.94,SEA,CUT,Vector3(0,0,45))
			box(s*2.44,7.11,10.61,1.67,3.31,2.77,BUTTER,BR,Vector3(0,0,-s*31.))
		box(0,4.61,13.41,3.47,.94,.77,COPPER,BR)
		pop()
	slab(0,8.41,0,20.41,2.71,20.41,4.61,COPPER,BR)
	slab(0,9.41,0,21.11,1.24,21.11,4.91,GILT,BR)
	var radius := [9.67,11.64,12.71,12.71,11.91,9.47,7.34,8.46,8.14,6.11,5.87]
	var gild := [-4.61,-5.71,-5.37,-5.86,-4.17,-2.74,-.77,1.41,2.37,1.17,1.74]
	var last := Vector3.ZERO
	for i in radius.size():
		var r: float = radius[i]
		var y := 11.11+i*2.14
		slab(0,y,0,2.*r,2.17,2.*r,r*.44,porcelain,GLAZE)
		for s in SIDES:
			for t in SIDES:
				box(s*r*.705,y,t*r*.705,r*.63,2.18,r*.42,porcelain,GLAZE,Vector3(0,s*t*45.,0))
		if i in [1,5,9]:
			push(Vector3(0,y-.81,0),Vector3(90,0,0))
			ring(0,0,0,r+.17,.91,.57,GILT if i==9 else GLAZE_BLUE,BR if i==9 else GLAZE,8)
			pop()
		var crack := Vector3(gild[i],y,r+.26)
		if i>0:
			# Follow the horizontal step before climbing the next band.
			var elbow := Vector3(last.x,y-1.07,last.z)
			var lip := Vector3(crack.x,y-1.07,crack.z)
			strip([last,elbow,lip,crack],.61,.51,GILT,BR)
		last=crack
	for i in 4:
		push(Vector3.ZERO,Vector3(0,90.*i,0))
		motif(["..xx......x","xxxxx....xx","xxxxxxx.xxx",".xxxxxxxx..","..xxxxx.xx.","....xx...xx","...xx.....x"],
			Vector3(0,16.61,12.71),.94,.47,GLAZE_BLUE,GLAZE)
		box(-3.11,17.64,13.04,1.21,1.21,.44,BISQUE,GLAZE)
		box(-3.11,17.71,13.27,.64,.64,.37,INDIGO)
		box(2.71,19.44,12.04,3.64,.67,.61,GLAZE_BLUE,GLAZE)
		motif([".xx..x","x..xx.","..x.xx"],Vector3(0,26.77,8.37),.81,.49,GLAZE_BLUE,GLAZE)
		if rank>=3:
			push(Vector3.ZERO,Vector3(0,45,0))
			_flower(Vector3(0,16.61,13.97),1.24,GLAZE_BLUE)
			pop()
		pop()
	slab(0,30.11,0,12.71,.81,12.71,2.61,GLAZE_BLUE,GLAZE)
	slab(0,33.91,0,15.61,1.87,15.61,3.47,GILT,BR)
	slab(0,34.81,0,11.71,.91,11.71,2.41,INDIGO,GLAZE)
	for s in SIDES:
		joint(J.BODY)
		strip([Vector3(6.*s,33.,1.),Vector3(10.71*s,33.,1.),Vector3(12.41*s,31.31,1.),
			Vector3(12.41*s,29.,1.),Vector3(10.71*s,29.,1.)],1.47,1.61,GILT,BR)
		if s>0. or rank>=2: _jade_knot(Vector3(12.47*s,30.61,1.14))
	# Leaves unfurl outwards in arches; the buds hold their own droplets.
	for i in 5:
		push(Vector3(0,34.41,0),Vector3(0,i*72.+27.,0))
		joint(J.COROLLA,Vector3(0,0,1.14))
		var reach := 13.71+float(i%2)*4.+rank*1.31
		var leaf: Array[Vector3] = [Vector3.ZERO, Vector3(0,5.,4.), Vector3(0,7.11,reach*.54),
			Vector3(0,6.81,reach*.81), Vector3(0,4.11,reach), Vector3(0,-.41,reach),
			Vector3(0,-2.64,reach-2.44), Vector3(0,-1.61,reach-4.71)]
		strip(leaf,4.24,1.71,Color("12545b"),GLAZE,.47)
		for j in leaf.size(): leaf[j].y+=.67
		strip(leaf,.94,.91,JADE,GLAZE,.47)
		if i%2: _dew_bead(Vector3(0,-3.,reach-2.41),dew,1.06)
		pop()
	joint(J.BODY)
	var bloom := Vector3(-6.41,49.14,1.)
	var second := Vector3(11.61,44.31,-1.91)
	strip([Vector3(0,34.,0),Vector3(-2.31,42.,-.41),bloom],1.84,1.91,SEA,GLAZE,.74)
	strip([Vector3(1.,34.,0),Vector3(4.14,40.11,-.37),second,
		Vector3(12.,49.41,-3.11),Vector3(17.31,53.,-3.74)],1.66,1.47,WOOD,BR,.56)
	if rank==1:
		_gem(Vector3(17.31,53.,-3.74),2.71,orchid)
	else:
		for i in 3:
			push(Vector3(11.61+i*3.41,49.11+i*1.77,-3.41),Vector3(0,0,-i*24))
			joint(J.COROLLA)
			mask(0,1.71,0,3.77,5.31,3.61,.91,orchid,GLAZE)
			box(0,-.14,0,3.61,1.71,3.77,GILT,BR)
			pop()
	if rank>=3:
		strip([Vector3(-2.31,42.,-.41),Vector3(-10.71,46.11,-4.11),
			Vector3(-17.47,53.71,-3.71)],1.71,1.71,SEA,GLAZE,.77)
		for i in 3:
			push(Vector3(-11.11-i*3.11,46.71+i*3.17,-3.71),Vector3(0,0,23.))
			mask(0,1.61,0,4.14,6.71,4.11,1.14,orchid,GLAZE)
			box(0,-.71,0,3.41,1.41,4.21,GILT,BR)
			pop()
	_orchid(bloom,Vector3(-25.,-33.,17.),1.17,orchid,dew)
	_orchid(second,Vector3(-27.,-7.,-7.),.89,orchid,dew)
	if path==1:
		joint(J.TURNTABLE,Vector3(0,31.71,0))
		for i in 2:
			push(Vector3(0,31.71,0),Vector3(0,180*i,0))
			strip([Vector3(0,0,8.),Vector3(-11.,-3.,10.11),Vector3(-15.,-9.,2.),Vector3(-12.,-14.,-7.)],
				1.71,1.31,JADE,GLAZE,.57)
			for j in 3: _gem(Vector3(-13.,-6.-j*2.81,7.-j*5.21),2.74-j*.41,dew)
			pop()
	if path==2:
		joint(J.PRISM_LENS,Vector3(0,46.,-7.))
		ring(0,46.,-7.,15.27,.91,1.11,GILT,BR,16)
		for i in 8:
			push(Vector3(0,46.,-7.),Vector3(0,0,i*45.))
			box(0,15.31,0,3.67,3.67,2.17,dew,CUT,Vector3(0,0,45))
			pop()

func _jade_knot(at: Vector3) -> void:
	push(at)
	joint(J.VESSEL)
	box(0,-6.41,0,.61,12.71,.71,RUBY)
	for i in 4:
		push(Vector3(0,-2.71,0),Vector3(0,0,i*90+45.))
		box(.84,.84,0,1.91,1.91,1.31,RED,ENAMEL)
		pop()
	_stud(0,-2.71,.71,1.44)
	ring(0,-7.41,0,1.91,1.21,1.51,MINT,CUT)
	box(0,-10.31,0,2.11,1.14,2.,GILT,BR)
	for i in 3: box(i-1.,-12.67-i*.24,0,.76,4.41,1.17,RED)
	pop()

func _dew_bead(at: Vector3, tint: Color, r: float) -> void:
	joint(J.JADE_DEW,at)
	box(at.x,at.y,at.z,1.64*r,1.64*r,1.67*r,tint,CUT,Vector3(0,0,45))
	box(at.x,at.y+r,at.z,.71*r,1.64*r,.71*r,tint,LIT)

func _orchid(at: Vector3, tilt: Vector3, r: float, tint: Color, dew: Color) -> void:
	push(at,tilt)
	joint(J.ORCHID)
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,72.*i))
		var w := (7.74 if i in [1,4] else 5.71)*r
		for j in 4:
			var y := (2.47+j*1.84)*r
			var z := (.71+.24*j*j)*r
			var width: float = w*[.61,.94,1.,.67][j]
			box(0,y,z,width,2.11*r,1.71*r,tint.lightened(.113*j),GLAZE,Vector3(17.,0,0))
			if j<3: box(0,y,z+.84*r,width*.34,2.11*r,.31*r,tint.darkened(.26),GLAZE,Vector3(17.,0,0))
			else: box(0,y+.96*r,z+.41*r,width,.69*r,1.17*r,GILT,BR)
		pop()
	mask(0,0,1.91*r,5.47*r,5.71*r,3.11*r,1.64*r,tint.darkened(.36),GLAZE)
	for i in 3:
		var pollen := Vector3((i-1)*2.14,1.74+sin(i*1.41),5.11)*r
		link(Vector3(0,0,2.41*r),pollen,.74*r,.71*r,GILT,BR)
		box(pollen.x,pollen.y,pollen.z,1.17*r,1.37*r,1.41*r,BUTTER,LIT)
	tip(Vector3(0,1.87*r,5.94*r))
	for s in SIDES:
		_dew_bead(Vector3(s*4.61*r,-7.27*r,3.21*r),dew,r)
	pop()
