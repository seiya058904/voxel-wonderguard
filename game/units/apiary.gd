extends "res://units/wonder_rig.gd"
## An old stone beehive, a cider press and four living garden instruments.
const JET := Color("362235")
const NECTAR := Color("ffb109")
const POLLEN_GOLD := Color("ffce1c")
const OLIVE := Color("44862b")
const MOSS := Color("78bf27")
const FERN := Color("137644")
const PETAL := Color("fd4272")

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"bolt": _bee()
		"mortar": _barrel()
		"frost": _bells()
		"arc": _lantern()
		"sun": _dial()
		"bloom": _snapper()

# The comb, the daisies and the rotating cluster are real geometry. The
# gun's stationary cradle and bearing share the recoil of the firing pin.
func _daisy(p:Vector3,r:float,petal:=MILK,heart:=NECTAR) -> void:
	push(p,Vector3(-32,-21,7))
	for i in 6:
		push(Vector3.ZERO,Vector3(0,0,i*60))
		box(0,r*.64,0,r*.54,r*.74,r*.43,petal,GLAZE,Vector3(9,0,0))
		pop()
	mask(0,0,.16*r,r*.91,r*.91,.64*r,.21*r,heart,BR)
	pop()

func _drip(p:Vector3,d:float,w:float,tint:Color) -> void:
	push(p)
	joint(J.HONEY_PRESS)
	box(0,-.47*d,0,w*.79,d,w*.81,tint,Finish.TOFFEE)
	box(0,-.91*d,0,w*1.11,w*1.31,w*1.11,tint,Finish.TOFFEE)
	box(-.27*w,-.33*d,.41*w,w*.24,d*.47,w*.16,HONEY,EYE)
	pop()

func _honeycomb() -> void:
	joint(J.BASE)
	slab(0,1.21,0,25.71,2.41,25.71,6.31,MUSTARD)
	slab(0,5.31,0,20.14,7.41,20.14,5.01,COPPER)
	slab(0,9.31,0,16.71,3.14,16.71,4.11,MUSTARD)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		joint(J.BASE)
		push(Vector3(0,5.41,11.31),Vector3(-19,0,0))
		ring(0,0,0,4.71,1.31,3.31,Color("c8680a"),BR,6)
		ring(0,0,1.71,4.71,.91,.71,GILT,BR,6)
		mask(0,0,-.71,7.81,8.31,2.11,2.07,Color("a93e0b"))
		mask(0,-1.74,.39,5.41,3.51,1.14,.81,TANGERINE,Finish.TOFFEE)
		pop()
		push(Vector3(0,10.41,8.11),Vector3(-61,0,0))
		ring(0,0,0,3.41,1.16,2.71,GILT,BR,6)
		mask(0,0,.74,5.71,5.71,1.51,1.41,Color("b95b18"),Finish.TOFFEE)
		pop()
		if i%2==1:
			box(0,8.11,13.61,1.11,7.71,1.11,FERN)
			for s in SIDES:
				box(1.41*s,9.41,13.61,1.61,3.71,1.21,OLIVE,Finish.LACQUER,Vector3(0,0,-47*s))
			_daisy(Vector3(0,12.31,14.11),2.61)
		else:
			box(0,9.71,12.47,3.61,1.14,4.61,NECTAR,Finish.TOFFEE,Vector3(27,0,0))
			_drip(Vector3(-1.11,9.41,15.11),4.41,1.21,TANGERINE)
			_drip(Vector3(.87,9.31,15.21),2.67,.87,NECTAR)
		pop()

func _bee_wing(s:float,y:float,z:float,span:float,rise:float,tint:Color) -> void:
	push(Vector3(s*7.41,y,z),Vector3(0,-s*4,s*rise))
	joint(J.BUZZ)
	var steps:=10
	for i in steps:
		var u:=(i+.5)/steps
		var width:=span*(.074+.33*sin(PI*u))
		var x:=s*span*u
		var h:=span*(.14*u+.041*sin(PI*u))
		var d:=span/steps
		box(x,h,0,d+.14,width,1.31,tint,CUT)
		for v in SIDES: box(x,h+width*.47*v,0,d+.11,.67,1.61,ICE,GLAZE)
		if i==1 or i==4 or i==7:
			var vein:=Vector3(x,h,.71)
			for v in SIDES:
				for f in SIDES:
					vein.z=.71*f
					link(vein,vein+Vector3(2.47*s,v*.44*width,0),.41,.47,ICE,EYE)
	strip([Vector3(0,0,.74),Vector3(span*s*.61,span*.127,.74),
		Vector3(span*s*.97,span*.14,.74)],.76,.81,IVORY,GLAZE,.56)
	box(0,0,0,4.41,3.91,2.47,GOLD,BR)
	pop()

func _bee() -> void:
	var shell:=_choice(NECTAR,Color("fa8918"),POLLEN_GOLD)
	var stripe:=_choice(JET,Color("512443"),NIGHT)
	var wing:=_choice(Color("3986c5"),Color("ff9dbd"),Color("65dbf4"))
	_honeycomb()
	joint(J.BODY)
	var y:=29.21+.91*rank
	# Broad striped abdomen, tucked legs, and the hanging nectar drop.
	for i in 9:
		var w:float=[12.1,17.7,21.3,23.4,24.7,23.7,21.6,18.4,13.3][i]
		var tint:=shell if ((i+1)>>1)%2==0 else stripe
		slab(0,y-10.71+i*2.27,-5.71,w,2.31,w*1.13,w*.24,tint)
		for s in SIDES:
			box(s*(w*.44),y-10.71+i*2.27,-5.71,w*.17,2.23,w*.44,tint.lightened(.04))
	for i in 3:
		var w:=5.31-i*1.57
		slab(0,y-11.61-i*1.31,-3.41,w,1.41,w,w*.24,NECTAR,Finish.TOFFEE)
	_drip(Vector3(0,y-14.11,-3.41),2.74,.71,NECTAR)
	for s in SIDES:
		joint(J.BODY)
		for z:float in [-10.,2.]:
			push(Vector3(6.61*s,y-8.61,z),Vector3(0,0,21*s))
			box(0,-1.41,0,3.91,4.41,3.97,stripe)
			box(0,-3.91,0,2.61,2.31,2.71,GILT,BR)
			pop()
		_bee_wing(s,y+9.61,-6.41,18.+rank*1.69,31.,wing)
		_bee_wing(s,y+6.71,-7.61,14.+rank*1.91,-15.-rank*3.,wing.lightened(.17))
		if rank>=2:
			joint(J.BODY)
			_oval(Vector3(10.91*s,y-1.41,-8.61),Vector3(6.11,9.41,6.11),NECTAR,Finish.TOFFEE)
			for t in SIDES: slab(10.91*s,y-1.41+t*3.41,-8.61,6.47,1.37,6.47,1.41,COPPER,BR)
	joint(J.BODY)
	_oval(Vector3(0,y+10.11,.67),Vector3(23.71,16.67,20.41),stripe)
	_oval(Vector3(0,y+10.74,4.31),Vector3(22.41,15.11,17.91),shell)
	slab(0,y+18.31,3.11,12.67,1.11,10.71,2.71,POLLEN_GOLD)
	for i in 4:
		var w:=9.31-i*1.37
		for s in SIDES:
			box(s*w,y+13.61+i*1.27,5.41,2.27,1.67,9.71-i*.61,shell.lightened(.041*i))
		box(0,y+13.61+i*1.27,12.41-i*.71,12.61-i*1.44,1.67,2.01,shell.lightened(.041*i))
	for s in SIDES:
		joint(J.BODY)
		mask(8.61*s,y+8.11,10.71,5.31,4.11,3.41,1.11,TANGERINE)
		mask(8.41*s,y+7.71,12.61,3.11,1.87,1.44,.41,BLUSH,GLAZE)
		var eye:=Vector3(5.61*s,y+11.51,13.31)
		if rank>=3:
			ring(eye.x,eye.y,eye.z-.31,3.57,.89,1.41,WALNUT,BR,10)
			ring(eye.x,eye.y,eye.z+.51,3.41,.67,.91,GILT,BR,10)
		joint(J.BUTTON_EYE,eye)
		_bead_eye(eye.x,eye.y,eye.z,5.36,stripe)
		joint(J.FEELER,Vector3(s*3.31,y+17.31,1.41))
		strip([Vector3(s*3.31,y+17.31,1.41),Vector3(s*3.61,y+21.47,2.11),
			Vector3(s*5.11,y+23.31,2.11),Vector3(s*7.41,y+24.47,2.61)],1.91,1.87,stripe,Finish.LACQUER,.77)
		mask(7.87*s,y+24.11,2.61,3.61,3.41,3.11,.81,GILT,BR)
		if rank>=2: _stud(s*7.87,y+24.11,4.31,1.61)
		joint(J.BODY)
		strip([Vector3(s*8.41,y+3.11,5.11),Vector3(s*8.61,y+4.71,9.11),
			Vector3(s*6.41,y+4.71,14.61)],3.41,3.41,stripe)
		mask(s*8.41,y+4.14,9.71,4.47,4.41,4.11,.91,GILT,BR)
		mask(s*6.41,y+4.71,14.31,3.51,3.74,3.11,.87,stripe)
		box(s*7.61,y+9.11,11.11,3.71,3.31,2.97,shell)
	mask(0,y+4.41,15.71,9.61,1.47,1.71,.31,SLATE,FE)
	mask(0,y+8.47,13.41,3.67,2.91,1.11,.76,SOOT)
	box(0,y+9.41,13.67,4.11,.81,.91,SOOT)
	box(0,y+7.71,14.14,2.11,1.21,.61,PETAL)
	# Hexagonal ammunition links bridge the forelegs and the feed tray.
	for s in SIDES:
		for i in range(2+mini(rank,3)):
			var p:=Vector3(s*(9.71+sin(i*.94)*1.71),y+2.91-i*2.21,11.71+i*1.71)
			box(p.x,p.y,p.z,2.71,2.41,3.41,stripe)
			box(p.x,p.y,p.z+1.81,2.21,1.97,.87,NECTAR,Finish.TOFFEE)
			box(p.x,p.y+.44,p.z+2.31,1.31,.74,.41,BUTTER,BR)
		if rank>=2:
			_daisy(Vector3(9.91*s,y+14.71,9.71),2.11,MILK,NECTAR)
	if path==2:
		for i in 6:
			push(Vector3(0,y+19.11,6.41),Vector3(0,60*i,0))
			box(0,0,3.21,3.91,2.71,1.61,GOLD,BR)
			box(0,2.11,3.61,2.41,2.61,1.61,GILT,BR,Vector3(0,0,45))
			_stud(0,2.81,4.61,1.41)
			pop()
		_gem(Vector3(0,y+20.61,6.41),3.21,SKY)
	for x:float in ([-5.61,5.61] if path==1 else [0.]):
		push(Vector3(x,y-.47,10.41))
		_gatling(stripe)
		pop()

func _gatling(stripe:Color) -> void:
	joint(J.LANCER)
	var r:=4.81 if path==1 else 6.41
	var length:=14.61+rank*.71 if path!=2 else 20.41
	mask(0,0,2.11,r*2.31,r*1.84,10.11,r*.47,stripe,FE)
	mask(0,0,6.81,r*2.14,r*1.97,2.61,r*.51,BLUE_STEEL,FE)
	for s in SIDES:
		push(Vector3(s*(r+.74),0,1.91),Vector3(0,s*90,0))
		mask(0,0,0,7.41,5.71,1.81,1.11,SLATE,FE)
		for i in 3:
			ring(1.37*sin(i*TAU/3.),1.37*cos(i*TAU/3.),1.11,1.11,.61,.71,GILT,BR,6)
		for k in SIDES: _stud(k*2.71,1.97,1.11,.71)
		pop()
	# Wax cartridges loop around the barrel's left ejection port.
	for i in 10:
		var a:=PI*i/9.
		push(Vector3(-(r+1.71)*cos(a),-1.91-(r+1.91)*sin(a),2.47),Vector3(0,0,rad_to_deg(a)))
		box(0,0,0,2.11,2.91,2.41,COPPER,BR)
		mask(0,0,1.51,2.11,2.11,1.31,.49,TANGERINE,Finish.TOFFEE)
		box(-1.11,0,0,.51,1.94,2.17,GILT,BR)
		pop()
	tip(Vector3(0,0,length+.61))
	joint(J.HONEY_DRUM)
	var barrels:=3 if path==1 else 5
	for i in barrels:
		push(Vector3.ZERO,Vector3(0,0,360.*i/barrels))
		var radius:=1.67 if path==1 else 2.11
		var y:=r*.57
		ring(0,y,(length+6.)*.5,radius*.83,radius*.41,length-6.,GUN,FE,6)
		ring(0,y,length-.21,radius*.87,radius*.31,1.41,GILT if path==2 else STEEL,BR,6)
		mask(0,y,length-1.16,radius*1.51,radius*1.51,.51,.37*radius,SOOT)
		box(0,y,length-.81,1.21,1.21,.34,TANGERINE,LIT,Vector3(0,0,45))
		pop()
	ring(0,0,9.41,r,.91,3.11,GILT,BR,12)
	if rank>=2: ring(0,0,12.31,r-.21,.81,1.74,COPPER,BR,12)
	if path==2:
		ring(0,0,16.91,r+.11,1.11,1.41,SKY,CUT,12)
		for i in 6:
			push(Vector3.ZERO,Vector3(0,0,60*i))
			box(0,r+1.07,13.91,1.47,1.94,8.71,GILT,BR,Vector3(11,0,0))
			pop()

func _cog(center:Vector3,r:float,n:int,metal:Color) -> void:
	push(center)
	ring(0,0,0,r*.81,.31*r,.41*r,metal,BR,n)
	for i in n:
		push(Vector3.ZERO,Vector3(0,0,i*360./n))
		box(0,r,0,.27*r,.29*r,.37*r,metal,BR)
		if i%2==0: box(0,.44*r,0,.14*r,.71*r,.21*r,GOLD,BR)
		pop()
	mask(0,0,.17*r,.71*r,.71*r,.51*r,.17*r,COPPER,BR)
	_stud(0,0,.41*r,r*.37)
	pop()

func _wagon_wheel(r:float) -> void:
	ring(0,0,0,r,1.61,3.87,SLATE,FE,12)
	ring(0,0,1.61,r-.47,1.61,1.94,OAK,Finish.LACQUER,12)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45))
		box(0,r*.47,.47,1.67,r,1.94,CEDAR)
		box(.31,r*.47,1.31,.61,r,.53,OAK)
		_stud(0,r-.37,2.61,1.14,COPPER)
		pop()
	mask(0,0,1.37,5.91,5.91,3.81,1.41,GUN,FE)
	mask(0,0,3.11,4.67,4.67,1.71,1.11,GOLD,BR)
	mask(0,0,4.11,2.91,2.91,1.67,.71,CEDAR)

func _cask(w:float,h:float,paint:Color) -> void:
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		box(0,0,w*.74,w*.72,h,w*.41,paint.lightened(.06*(i%3)))
		pop()
	for s in SIDES:
		push(Vector3(0,s*h*.36,0),Vector3(-90,0,0))
		ring(0,0,0,w*.94,.21*w,.13*h,SLATE,FE,8)
		mask(0,0,h*.104*s,1.61*w,1.61*w,h*.061,w*.41,paint)
		pop()

func _barrel() -> void:
	var wood:=_choice(WOOD,Color("aa2926"),Color("19788c"))
	var rim:=_choice(GILT,ORANGE,ICE)
	var syrup:=_choice(TANGERINE,FIRE,SKY)
	joint(J.BASE)
	slab(0,.67,0,35.71,1.34,36.11,7.41,LEAF_SHADE)
	for i in 20:
		push(Vector3.ZERO,Vector3(0,18*i,0))
		var r:=17.71+sin(2.41*i)
		box(0,1.31,r,5.97,2.01,5.81,OLIVE)
		for k in 3:
			box(1.94*(k-1),1.61,r+.44+cos(i*7.1+k),2.04,2.11+sin(i*7.1+k),4.01,LICHEN if k%2 else MOSS)
		if i%2==0:
			for s in SIDES:
				box(1.41*s,3.61,r+.41,1.41,3.14,1.41,FERN,Finish.LACQUER,Vector3(0,0,-s*51))
			box(0,3.71,r+.41,.81,3.61,.81,FERN)
			_daisy(Vector3(0,5.14,r+.47),2.47)
		pop()
	joint(J.BODY)
	slab(0,7.31,-1.61,24.71,6.71,30.71,2.91,WALNUT)
	for i in 3:
		box(0,7.31+i*3.11,-1.11,23.31,2.81,30.41,CEDAR if i%2 else OAK)
	for j in 6:
		box(-9.11+j*3.61,14.61,-.41,3.51,1.31,26.11,WOOD if j%2 else CEDAR)
	box(0,10.31,15.11,21.71,1.41,1.31,WOOD)
	for s in SIDES:
		joint(J.BODY)
		box(s*6.71,10.41,14.91,2.81,9.11,2.41,GUN,FE)
		for y:float in [7.61,12.47]: _stud(6.71*s,y,16.17,1.41,COPPER)
		strip([Vector3(1.41*s,16.11,5.41),Vector3(1.41*s,17.41,11.67),
			Vector3(2.41*s,17.41,12.61)],1.07,1.07,COPPER,BR)
		box(8.91*s,11.71,0,3.41,3.71,31.41,WOOD)
		for z:float in [-10.61,9.11]:
			box(8.91*s,10.61,z,4.71,8.31,3.11,GUN,FE)
			push(Vector3(s*12.11,9.11,z),Vector3(0,90*s,0))
			_wagon_wheel(7.61 if z>0 else 6.31)
			pop()
		# The inclined pressure cylinders ride the front axle.
		push(Vector3(6.71*s,13.47,12.71),Vector3(-27,0,0))
		box(0,0,0,4.74,2.41,4.11,SLATE,FE)
		joint(J.HONEY_PRESS)
		box(0,5.71,0,2.71,11.67,2.71,COPPER,BR)
		for i in 6:
			box(0,1.61+1.71*i,0,3.71,.87,3.71,HONEY if i%2 else STEEL,BR)
		box(0,11.41,0,4.11,2.67,4.11,SLATE,FE)
		pop()
		joint(J.BODY)
		strip([Vector3(s*10.41,15.41,-6.41),Vector3(s*10.41,26.61,0),
			Vector3(s*10.41,15.41,7.11)],3.71,3.61,GUN,FE)
		push(Vector3(11.41*s,26.61,0),Vector3(0,90*s,0))
		joint(J.WIND_KEY)
		_cog(Vector3.ZERO,5.67,12,SLATE)
		pop()
	joint(J.BODY)
	mask(0,10.41,15.41,8.71,6.31,1.67,1.31,CLOVE)
	for i in 3:
		ring(1.71*sin(i*TAU/3),10.41+1.71*cos(i*TAU/3),16.47,1.41,.71,.71,rim,BR,6)
	# The feed shed and honey boiler occupy the rear of the carriage.
	joint(J.BODY)
	push(Vector3(-3.61,17.31,-13.41))
	box(0,0,0,13.71,10.41,8.71,WOOD)
	for s in SIDES:
		box(s*6.41,0,0,1.41,11.41,9.41,CEDAR)
		box(s*7.21,1.41,0,1.37,3.91,4.71,syrup,Finish.TOFFEE)
		for j in 4:
			box(s*4.11,7.71,-4.11+2.71*j,10.11,1.71,2.61,GILT if j%2 else rim,BR,Vector3(0,0,-s*31))
	for i in 5: box(-4.91+2.47*i,0,-4.31,2.31,10.31,1.04,CEDAR if i%2 else WOOD)
	mask(0,1.41,-4.91,7.41,6.71,1.31,1.11,CLOVE)
	box(0,1.41,-5.61,6.41,5.71,.47,syrup,CUT)
	box(0,1.41,-6.11,.71,6.41,.67,WOOD)
	box(0,1.41,-6.11,7.11,.71,.67,WOOD)
	box(.71,12.41,0,.91,16.71,.91,SLATE,FE)
	box(4.81,16.41,0,8.31,7.71,.71,rim,Finish.PLUSH)
	for i in 3:
		ring(4.81+1.36*sin(i*TAU/3),16.41+1.36*cos(i*TAU/3),.41,1.24,.51,.51,WALNUT,BR,6)
	pop()
	push(Vector3(-11.91,18.61,-7.71))
	_oval(Vector3.ZERO,Vector3(7.31,8.61,7.31),syrup,Finish.DISTILLATE)
	for s in SIDES:
		slab(0,3.41*s,0,7.81,1.61,7.81,1.91,COPPER,BR)
		slab(0,4.71*s,0,5.41,1.41,5.41,1.41,GOLD,BR)
	strip([Vector3(0,4.71,0),Vector3(0,11.41,0),Vector3(2.71,14.41,0),
		Vector3(6.11,14.41,0),Vector3(6.11,10.41,-3.11)],2.41,2.41,COPPER,BR)
	for i in 3: slab(0,5.41+i*2.71,0,3.71,.91,3.71,.91,HONEY,BR)
	pop()
	if rank>=2:
		joint(J.BODY)
		# An exposed pump rises on the side opposite the crank.
		var h:=26.11+3.11*rank
		slab(-14.71,22.11,1.71,6.41,11.11,6.41,1.47,syrup,Finish.TOFFEE)
		for i in 3:
			slab(-14.71,17.11+i*5.11,1.71,7.11,1.71,7.11,1.71,COPPER,BR)
		strip([Vector3(-14.71,27.41,1.71),Vector3(-14.71,h,1.71),
			Vector3(-10.41,h+1.41,1.71),Vector3(-8.71,27.71,1.71)],1.61,1.61,GOLD,BR)
		strip([Vector3(10.41,18.11,9.41),Vector3(16.11,21.11,10.41),Vector3(17.11,29.11,10.41)],1.11,1.11,STEEL,FE)
		box(17.11,29.11,10.41,2.31,2.11,7.11,OAK)
		for s in SIDES:
			joint(J.BODY)
			push(Vector3(12.41*s,17.41,4.11))
			_cask(2.91,6.74,CEDAR)
			_drip(Vector3(1.41*s,3.11,2.61),2.41,.71,syrup)
			pop()
	if rank>=3:
		for i in 3: _scout(Vector3(-19.+19.*i,37.+i*2.71,-6.71+sin(i)*9.61))
	if path==2:
		for s in SIDES:
			push(Vector3(15.31*s,26.41,1.11))
			joint(J.FLING)
			box(0,7.11,0,1.67,14.41,2.11,COPPER,BR)
			mask(0,13.81,0,6.91,6.91,9.11,1.71,ICE,GLAZE)
			ring(0,13.81,0,3.61,1.11,2.61,SKY,CUT)
			pop()
	push(Vector3(0,26.61,0),Vector3(-43,0,0))
	joint(J.TRUNNION)
	var length:=17.61+rank
	for i in 16:
		push(Vector3.ZERO,Vector3(0,0,i*22.5))
		box(0,9.11,3.71,3.81,2.41,length+10.,wood.lightened(.061*(i%3)))
		box(1.11,10.31,4.61,.57,.41,length+8.,wood.lightened(.21))
		for z:float in [-7.41,5.71,length-4.71]:
			box(0,10.47,z,4.31,1.37,2.61,COPPER,BR)
			box(0,11.31,z,.94,.91,1.11,GOLD,BR)
		box(0,9.11,length,4.11,3.47,2.81,rim,BR)
		box(0,9.11,length+1.47,1.14,1.17,.51,HONEY,BR,Vector3(0,0,45))
		if path==1:
			box(0,10.31,length-1.71,2.71,1.74,11.41,RED,BR,Vector3(-19,0,0))
			box(0,12.11,length+3.41,2.61,1.67,2.31,FIRE,LIT)
		pop()
	mask(0,0,length-8.71,16.41,16.41,3.11,4.11,CLOVE)
	push(Vector3(0,0,length-4.11),Vector3(11,0,17))
	_cask(4.81,8.11,CEDAR)
	ring(0,0,4.61,1.71,.71,.77,GILT,BR,6)
	mask(0,0,4.61,2.41,2.41,.81,.41,syrup,LIT)
	pop()
	for i in 6:
		var a:=(i-2.5)*.34
		var l:=4.11+sin(4.17*i)*2.71
		push(Vector3(9.41*sin(a),-9.41*cos(a),length+1.41),Vector3(43,0,0))
		box(0,-.21,0,2.74,1.67,1.67,syrup,Finish.TOFFEE)
		box(0,-l*.5,0,1.11,l,1.11,syrup,Finish.TOFFEE)
		box(0,-l,0,1.41,1.74,1.47,syrup,Finish.TOFFEE)
		pop()
	for i in 10:
		push(Vector3.ZERO,Vector3(0,0,i*36))
		box(0,10.91,length-4.11,1.17,1.17,1.71,HONEY,BR,Vector3(0,0,45))
		pop()
	tip(Vector3(0,0,length+1.61))
	pop()

func _scout(p:Vector3) -> void:
	push(p)
	joint(J.LUCIOLE)
	for i in 4: box(0,0,-2.11+1.21*i,2.91,2.71,1.31,NECTAR if i%2 else JET)
	for s in SIDES:
		box(.74*s,.21,2.21,.47,.51,.54,SOOT)
		box(1.47*s,2.01,-.41,1.11,3.11,1.61,ICE,CUT,Vector3(0,0,-s*41))
	pop()

# Small irregular shelves of basalt hold moss, frost and independent roots.
const BASALT := Color("493d4b")
const LICHEN := Color("92b928")
const CLOVE := Color("3a1d27")
const RED_MAPLE := Color("cb1432")
const FROST := Color("e2eaff")
const PORPHYRY := Color("9c7186")
const LEAF_SHADE := Color("195725")

func _scree(snow:bool, cliff:=false) -> void:
	joint(J.BASE)
	var stone:=Color("85706c") if cliff else BASALT
	slab(0,1.77,0,24.,3.54,24.,5.91,stone)
	slab(0,3.97,0,23.,2.74,23.,5.81,LEAF_SHADE)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		var h:=3.31+fposmod(i*2.09,3.87 if cliff else 3.47)
		var grey:=stone.lightened(.047*(i%4))
		box(0,h*.5,11.67,5.51,h,5.51,grey)
		box(.87,h*.31,14.41,3.11,h*.61,2.14,grey.lightened(.13))
		box(-1.44,h*.26,14.21,1.76,h*.51,1.91,stone)
		box(0,h+.17,11.91,5.43,1.31,4.91,OLIVE if i%2 else LEAF_SHADE)
		for j in 3:
			var y:=h+.47-sin(3.71*i+1.71*j)*.37
			var z:=13.17+.61*cos(4.1*i+2.61*j)
			box(1.61*(j-1),y,z,1.91,1.57,2.64,LICHEN if j%2 else MOSS)
			if snow and (i+j)%6!=0:
				box(1.61*(j-1),y+.81,z-.41,1.97,1.11,3.31,FROST,GLAZE)
		box(-1.31,h-.51,14.11,1.31,2.61,1.31,FROST if snow else OLIVE)
		pop()

func _long_leaf(at:Vector3,yaw:float,h:float,reach:float,width:float,blade:Color,vein:Color,ice:=false) -> void:
	push(at,Vector3(0,yaw,0))
	joint(J.COROLLA)
	var p:=Vector3.ZERO
	for i in 7:
		var u:=(i+1.)/7.
		var q:=Vector3(0,h*(2.71*u-1.94*u*u),reach*(.26*u+.74*u*u))
		var w:=width*(.34+.66*sin(PI*pow(u,.87)))
		along(p,q)
		var d:=p.distance_to(q)+.91
		box(0,0,0,w,1.41,d,blade)
		box(0,.74,0,.19*w,.71,d,vein)
		for s in SIDES:
			box(.43*w*s,.39,0,.24*w,.94,d,FROST if ice and i>=3 else MOSS,
				GLAZE if ice else Finish.LACQUER,Vector3(0,0,s*31))
		pop()
		p=q
	pop()

func _chain(p:Vector3,n:int) -> void:
	push(p)
	for i in n:
		push(Vector3(0,-1.41*i,0),Vector3(0,90*(i%2),0))
		for s in SIDES:
			box(.71*s,0,0,.51,1.87,.51,GILT,BR)
			box(0,.91*s,0,1.81,.51,.57,HONEY,BR)
		pop()
	pop()

func _flower_clasp(p:Vector3,r:float,petal:Color) -> void:
	push(p)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,0,90*i))
		box(0,r*.59,0,.67*r,.67*r,.47*r,GILT,BR,Vector3(0,0,45))
		box(0,r*.59,r*.24,.46*r,.46*r,.21*r,petal,GLAZE,Vector3(0,0,45))
		pop()
	_stud(0,0,r*.21,.67*r,GOLD)
	pop()

func _bells() -> void:
	var tint:=_choice(Color("1958e5"),Color("763bea"),SEA)
	_scree(true)
	push(Vector3.ZERO,Vector3(0,-23,0))
	# Four warm metal heels contrast with uncut, cold rock crystals.
	for i in 4:
		joint(J.BODY)
		push(Vector3.ZERO,Vector3(0,i*90+11,0))
		strip([Vector3(-6,1,13.61),Vector3(-6,4.31,13.61),Vector3(-3.41,6.71,13.61),
			Vector3(0,7.41,13.61),Vector3(3.47,6.71,13.61),Vector3(6,4.31,13.61),
			Vector3(6,1,13.61)],.91,.87,GOLD,BR)
		_flower_clasp(Vector3(0,6.17,14.11),2.74,MILK)
		pop()
	for i in 12:
		var high:=i in [1,4,6,8,9]
		_long_leaf(Vector3(-2,5,-2),i*30.,(17. if high else 9.)+sin(i*4.71)*3.1,
			(13. if high else 17.)+cos(3.4*i)*2.,8.11 if high else 7.11,FERN if i%2 else LEAF_SHADE,MOSS,true)
	for i in 5:
		_long_leaf(Vector3(0,5.17,0),i*72.+21.,6.31,10.11,6.31,OLIVE,MOSS)
	for s in SIDES:
		joint(J.BODY)
		for i in 3:
			var root:=Vector3(s*(10.11+i*1.41),5.41,-1.+s*i*1.71)
			var h:=6.41+sin(i*4.1)*2.71+(4.61 if path==2 else 0.)
			_ice_spire(root,Vector3(s*(1.67+i*1.21),h,-1.11),1.24,tint)
		for i in 3:
			var tip_p:=Vector3(s*(8.41+i*1.41),11.11+sin(i*4.71)*1.41,7.41+2.11*i)
			strip([Vector3(7.41*s,5.41,6.71),tip_p-Vector3(0,1.61,0),tip_p],.51,.51,GOLD,BR,.76)
			_stud(tip_p.x,tip_p.y,tip_p.z,1.11)
	# One pitched stalk rises almost a full circle around its empty centre.
	var high:=51.51+rank*1.07
	var pin:=Vector3(10.61,high,1.97)
	var stem:Array[Vector3]=[Vector3(-1.1,5,-1),Vector3(-2.7,15,-2.1),
		Vector3(-6.4,21,-2.7),Vector3(-11.3,27,-3.4),Vector3(-14.4,33,-3.1),
		Vector3(-15.5,39,-2.6),Vector3(-13.4,45.4,-2.1),Vector3(-10.1,high-1.41,-1.61),
		Vector3(-5.4,high+2.71,-1.14),Vector3(.3,high+4.71,-.71),
		Vector3(5.7,high+4.3,.14),Vector3(9.3,high+3.31,1.11),pin]
	_lily_stem(stem,2.71)
	var second:=Vector3(3.61,31.41+rank*.61,6.31)
	_lily_stem([stem[2],Vector3(-7.61,27.71,1.61),Vector3(-6.14,32.41,4.11),
		Vector3(-3.11,34.61,5.31),Vector3(.81,34.11,6.11),second],1.94)
	_lily_bell(pin,1.+rank*.044,tint,true)
	_lily_bell(second,.55+rank*.069,tint,false)
	joint(J.BODY)
	link(stem[8],Vector3(-6.71,high-.11,-.91),.84,.84,GOLD,BR)
	_flower_clasp(stem[8]+Vector3.BACK*1.41,2.71,PETAL)
	_flower_clasp(stem[4]+Vector3.BACK*1.41,2.31,FROST)
	for i in mini(rank+1,4):
		var drop:=stem[5+i]+Vector3(-2.61,1.41,.21)
		link(stem[5+i],drop,1.21,1.21,MOSS)
		_gem(drop,1.47,tint)
	_silver_chimes(Vector3(-6.71,high-.11,-.91),3,10.1,1.)
	if rank>=2:
		_lily_stem([stem[1],Vector3(5.61,20.71,-4.61),Vector3(12.11,high-24.,-2.14),Vector3(18.71,high-22.61,1.97)],1.31)
		_silver_chimes(Vector3(18.71,high-22.61,1.97),3,8.47,1.07)
		joint(J.BODY)
		strip([Vector3(-14.4,33,-3.1),Vector3(-17.51,40,-4.1),Vector3(-17.11,44,-5.61),
			Vector3(-15.11,46,-6.11),Vector3(-13.11,45,-6.11)],1.31,1.31,MOSS,Finish.LACQUER,.61)
	if rank>=3:
		_lily_stem([stem[7],Vector3(-9.11,high+4.11,-2.31),Vector3(-4.11,high+7.11,-3.61),
			Vector3(1.31,high+7.71,-4.11),Vector3(5.31,high+6.11,-5.11)],1.44)
		_long_leaf(Vector3(-13.61,44.1,-1.61),-91,8.41,9.61,4.27,FERN,FROST,true)
	if path==1:
		_lily_stem([stem[4],Vector3(-19.41,39.71,-2.61),Vector3(-24.11,42.31,-2.61),
			Vector3(-27.61,42.31,-1.81)],2.07)
		_silver_chimes(Vector3(-23.11,40.71,-2.17),5,13.71,1.11)
	elif path==2:
		var third:=Vector3(-20.41,42.71,1.41)
		_lily_stem([stem[6],Vector3(-16.31,47.71,-1.41),Vector3(-19.41,46.41,0),third],1.67)
		_lily_bell(third,.71,tint,false)
		for i in 5: _sparkle(Vector3(14.*cos(i*2.),19.+3.1*i,10.*sin(i*2.)),ICE,.91)
	pop()

func _ice_spire(at:Vector3,delta:Vector3,w:float,tint:Color) -> void:
	along(at,at+delta)
	var d:=delta.length()
	box(0,0,-d*.06,w*1.41,w*1.41,d*.87,tint,CUT,Vector3(0,0,45))
	box(0,0,d*.39,w,w,d*.24,ICE,CUT,Vector3(0,0,45))
	box(.44*w,.41*w,0,.31*w,.31*w,d*.81,ICE,LIT)
	pop()

func _lily_stem(points:Array[Vector3],w:float) -> void:
	joint(J.BODY)
	for i in range(1,points.size()):
		var p:=points[i-1]
		var q:=points[i]
		var taper:=w*(1.09-.39*i/points.size())
		along(p,q,Vector3.BACK)
		var d:=p.distance_to(q)+.57
		box(0,0,0,taper*1.21,taper,d,LEAF_SHADE)
		box(-.17*taper,.39*taper,0,taper*.91,.54*taper,d+.16,OLIVE)
		box(.41*taper,.47*taper,0,taper*.31,.41*taper,d+.26,MOSS)
		if i==4 or i==8:
			for s in SIDES: box(0,0,s*.71,taper*1.54,taper*1.41,.84,GOLD,BR)
		pop()
		if i==4 or i==8: _flower_clasp(p.lerp(q,.5)+Vector3(0,0,taper*.71),w*1.13,MILK)

func _silver_chimes(at:Vector3,n:int,h:float,w:float) -> void:
	joint(J.BODY)
	push(at)
	box(0,0,0,n*2.67*w,1.04*w,1.03*w,GOLD,BR)
	for i in n:
		var x:=(i-(n-1)*.5)*2.61*w
		var length:=h*(1.16-.16*(i%3))
		push(Vector3(x,0,0))
		joint(J.SILVER_PIPE)
		box(0,-1.17,0,.47,2.41,.47,COPPER,BR)
		box(0,-2.11-length*.5,0,1.67*w,length,1.67*w,CHROME,FE)
		box(-.49*w,-2.14-length*.5,.83*w,.43*w,length,.37*w,ICE,GLAZE)
		for z:float in [2.11,2.11+length]:
			box(0,-z,0,1.79*w,.66*w,1.79*w,GILT,BR)
		pop()
	pop()

func _lily_bell(pin:Vector3,u:float,tint:Color,main:bool) -> void:
	push(pin,Vector3(-17,0,0))
	joint(J.LILY_BELL)
	slab(0,-.61*u,0,4.51*u,1.61*u,4.51*u,1.11*u,GOLD,BR)
	slab(0,-1.61*u,0,7.31*u,1.27*u,7.31*u,1.71*u,GILT,BR)
	# Scalloped porcelain skirt. Alternate petals overhang the illuminated throat.
	for i in 16:
		push(Vector3.ZERO,Vector3(0,22.5*i,0))
		var phase:=cos(i*PI*.5)
		var r:=7.37+.39*phase
		box(0,-2.67*u,3.31*u,2.47*u,1.71*u,4.94*u,MILK,GLAZE,Vector3(19,0,0))
		box(0,-4.41*u,5.44*u,2.64*u,3.71*u,3.51*u,FROST,GLAZE,Vector3(27,0,0))
		box(0,-7.31*u,6.31*u,2.87*u,4.61*u,2.81*u,MILK if i%2 else FROST,GLAZE)
		box(0,-8.57*u,7.61*u,2.67*u,1.21*u,.67*u,FROST if path==0 else tint.lightened(.41),GLAZE)
		box(0,(-9.71-.91*phase)*u,r*u,3.61*u,2.11*u,4.47*u,FROST,GLAZE,Vector3(17,0,0))
		box(0,(-9.61-1.27*phase)*u,(r+1.61)*u,3.97*u,1.56*u,2.61*u,MILK,GLAZE,Vector3(-17,0,0))
		box(0,-8.71*u,5.51*u,2.42*u,2.71*u,1.37*u,HONEY,LIT,Vector3(21,0,0))
		if i%4==0:
			box(0,-2.31*u,4.11*u,1.16*u,1.27*u,2.71*u,GOLD,BR,Vector3(27,0,0))
			box(0,-12.81*u,8.07*u,.37*u,4.61*u,.37*u,GILT,BR)
			_gem(Vector3(0,-15.31*u,8.07*u),1.04*u,tint)
		if rank>=3 and i%2:
			box(0,-6.41*u,7.61*u,.74*u,1.31*u,.31*u,tint,CUT,Vector3(0,0,45))
		pop()
	pop()
	push(pin+Vector3(0,0,2.81*u))
	joint(J.LILY_DROP)
	box(0,-7.71*u,0,.91*u,14.71*u,.91*u,GILT,BR)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		box(0,-13.31*u,1.61*u,2.11*u,4.01*u,1.71*u,tint,CUT,Vector3(-23,0,0))
		box(0,-16.37*u,1.41*u,1.91*u,3.31*u,1.86*u,tint.lightened(.17*(i%2)),CUT,Vector3(31,0,0))
		box(0,-14.91*u,2.94*u,2.41*u,.29*u,.43*u,ICE,EYE)
		pop()
	_ice_spire(Vector3(0,-15.74*u,0),Vector3(0,-2.61*u,0),1.31*u,tint)
	if main:
		tip(Vector3(0,-15.31*u,0))
		_chain(Vector3(0,-18.71*u,0),2)
		_gem(Vector3(0,-18.71*u-3.1,0),1.01*u,tint)
	pop()

func _roots(p:Vector3,bark:Color) -> void:
	for i in 8:
		var a:=deg_to_rad(45.*i+11.)
		var q:=Vector3(sin(a),0,cos(a))
		var around:=Vector3(-q.z,0,q.x)
		var bob:=sin(i*4.71)
		var points:Array[Vector3]=[p,p*.71+q*6.+around*bob*2.71,
			q*10.31+Vector3(0,8.11+bob,0),q*13.71+around*1.91+Vector3(0,6.91,0),
			q*16.41+around*1.71+Vector3(0,3.41,0),q*17.31+around+Vector3(0,.71,0)]
		strip(points,4.71,4.67,bark,Finish.LACQUER,.31)
		for j in range(1,points.size()):
			points[j]+=Vector3(0,2.47-.37*j,.47)
		strip(points,1.91,1.41,WOOD,Finish.LACQUER,.37)

func _bark(points:Array[Vector3],r:float,bark:Color) -> void:
	joint(J.BODY)
	for i in range(1,points.size()):
		var a:=points[i-1]
		var b:=points[i]
		var w:=r*(1.07-.87*i/points.size())
		var d:=a.distance_to(b)
		along(a,b,Vector3.BACK)
		mask(0,0,0,w*1.94,w*1.94,d+1.67,w*.47,bark)
		for k in 6:
			push(Vector3.ZERO,Vector3(0,0,k*60+i*17))
			box(0,w*.87,0,w*.69,w*.49,d+1.81,WOOD if (i+k)%3==0 else WALNUT,Finish.LACQUER,Vector3(7,0,3))
			if (k+i)%4==1:
				box(.21*w,w*1.14,0,w*.37,.21*w,d*.87,CEDAR)
			pop()
		pop()

func _lantern() -> void:
	var light:=_choice(Color("ffbc11"),Color("ff5422"),Color("7bd9ff"))
	var red:=_choice(RED_MAPLE,Color("e92818"),Color("8a285a"))
	var accent:=_choice(Color("fe4f18"),Color("ff8c13"),Color("e24b7d"))
	_scree(false)
	push(Vector3.ZERO,Vector3(0,-21,0))
	joint(J.BODY)
	_roots(Vector3(-3,15,0),CLOVE)
	var tree:Array[Vector3]=[Vector3(-1,5,-1),Vector3(-2,12.61,-2),Vector3(-5.41,18.1,-2.41),
		Vector3(-10,23,-3.41),Vector3(-14.31,28.67,-3.1),Vector3(-16.31,35.11,-1.61),
		Vector3(-15.91,41.74,-.81),Vector3(-12.91,47.71,-.31),Vector3(-7.71,53.11,.71),
		Vector3(-1.31,58.71,1.41),Vector3(6.31,60.11,1.94),Vector3(13.41,58.61,1.61),
		Vector3(19.41,53.71,1.11),Vector3(24.31,48.31,0)]
	_bark(tree,5.91,CLOVE)
	for i:int in [2,4,7,9,11,12]:
		var a:Vector3=tree[i]
		var s:float=-1. if i<10 else 1.
		var b:=a+Vector3(6.41*s,2.74,-4.61)
		_bark([a,a+Vector3(s*3.47,.21,-1.91),b],1.79,CLOVE)
		_maple_leaf(b,4.91 if i!=9 else 5.87,red,-34*s)
	for i:int in [2,3,5,7]:
		joint(J.BODY)
		var p:=tree[i]+Vector3(-1.,1.1,6.31-.41*i)
		for j in 4:
			box(p.x-2.71+j*1.21,p.y+sin(j*2.31)*1.31,p.z,1.81,1.91,1.84,OLIVE if j%2 else LEAF_SHADE)
			box(p.x-2.71+j*1.21,p.y+sin(j*2.31)*1.31+.81,p.z,1.67,.81,1.84,LICHEN)
	_maple_leaf(Vector3(-9.11,10.31,11.61),5.41,red,19.)
	_maple_leaf(Vector3(3.61,10.41,12.31),4.71,accent,-23.)
	for i in range(4,tree.size()):
		if i==5 or i==10: continue
		var w:=7.11 if i%3==1 else 6.31
		_maple_leaf(tree[i]+Vector3(cos(i*2.1),1.41,maxf(2.41,10.-i*.71)),w,accent if i%3==2 else red,23.*sin(i*9.11))
	for i in 4:
		var p:=Vector3(12.11-i*1.91,5.81,-1.4+3.11*i)
		_toadstool(p,1.24 if i==1 else .67,red)
	_toadstool(Vector3(-12.71,4.71,5.14),.91,accent)
	# A miniature offering shrine nested below the first arch.
	joint(J.BODY)
	push(Vector3(-5.41,9.71,6.11))
	box(0,0,0,6.61,5.31,4.71,CLOVE)
	box(0,2.61,0,7.11,.71,5.11,GILT,BR)
	_flower_clasp(Vector3(0,0,2.47),2.37,red)
	slab(0,4.41,0,3.41,3.11,3.41,.87,MILK,GLAZE)
	box(0,6.41,0,1.91,1.11,1.91,GOLD,BR)
	pop()
	if rank>=2:
		_bark([tree[6],Vector3(-21.61,42.71,0),Vector3(-25.71,41.11,0)],1.87,CLOVE)
		_maple_leaf(Vector3(-22.61,43.11,.61),4.71,accent,21.)
		_charm(Vector3(-25.71,41.11,0),light)
	if rank>=3:
		_charm(Vector3(23.71,47.61,.61),light)
		_maple_leaf(Vector3(-3.61,59.31,6.41),6.41,red,47.)
		_maple_leaf(Vector3(13.61,60.31,3.61),6.71,accent,-57.)
	# Twisted offshoots frame the flame, leaving the centre open.
	for i in mini(rank+1,4):
		var a:Vector3=tree[4+i]
		var b:=a+Vector3(-4.11-i,1.61-i*.41,-2.11)
		_bark([a,b,b+Vector3(-3.71,-2.11,1.41)],1.41,CLOVE)
		_maple_leaf(b+Vector3(-3.71,-2.11,1.41),4.91,accent if i%2==0 else red,21.*i)
	if rank>=3:
		_bark([Vector3(20.41,52.11,0),Vector3(25.41,48.11,0),Vector3(25.11,41.11,0)],1.81,CLOVE)
		_maple_leaf(Vector3(25.11,41.11,0),5.11,red,31.)
		_charm(Vector3(25.11,41.11,0),light,.91)
	_hanging_lamp(Vector3(6.31,57.61,1.94),light,red)
	for i in 4+rank:
		var a:=TAU*i/(4.+rank)
		_glow_bug(Vector3(6.31+cos(a)*14.11,32.+sin(a)*10.71,7.41+sin(a*3.11)*5.41),MINT if path==2 else LIME)
	if path==2:
		_charm(Vector3(21.71,46.61,-3.61),SKY,2.)
		_charm(Vector3(-23.11,39.71,-4.11),SKY,3.)
	pop()

func _toadstool(p:Vector3,w:float,red:Color) -> void:
	joint(J.BODY)
	push(p)
	box(0,1.81*w,0,1.61*w,4.17*w,1.61*w,IVORY,GLAZE)
	slab(0,3.41*w,0,4.61*w,.77*w,4.61*w,1.11*w,IVORY,GLAZE)
	slab(0,4.01*w,0,4.91*w,1.11*w,4.91*w,1.21*w,red)
	slab(0,4.91*w,0,3.67*w,1.11*w,3.67*w,.91*w,red)
	for i in 3:
		box(1.17*w*sin(i*2.11),5.47*w,1.11*w*cos(i*2.11),.97*w,.27*w,.74*w,MILK)
	pop()

func _maple_leaf(p:Vector3,r:float,red:Color,a:float) -> void:
	push(p,Vector3(24,a,7))
	joint(J.COROLLA)
	for i in range(-2,3):
		push(Vector3.ZERO,Vector3(0,52*i,0))
		var l:=r*(1.11-.13*absi(i))
		box(0,0,.34*l,.39*r,.67,l*.81,red,Finish.LACQUER,Vector3(7,0,0))
		box(0,-.11,.43*l,.5*r,.54,.36*l,red,Finish.LACQUER,Vector3(8,0,0))
		box(0,-.47,.71*l,.26*r,.64,l*.49,red.lightened(.071),Finish.LACQUER,Vector3(21,0,0))
		box(0,-.79,l,.13*r,.53,l*.26,red,Finish.LACQUER,Vector3(31,0,0))
		box(0,.27,.31*l,.086*r,.29,.77*l,red.lightened(.21),Finish.LACQUER,Vector3(11,0,0))
		pop()
	pop()

func _charm(at:Vector3,light:Color,stretch:=1.) -> void:
	joint(J.BODY)
	push(at)
	joint(J.PENDULUM)
	_chain(Vector3.ZERO,roundi(4*stretch))
	push(Vector3(0,-5.61*stretch,0))
	box(0,0,0,3.11,.71,3.11,HONEY,BR)
	slab(0,-1.94,0,4.31,3.41,4.31,1.07,light,Finish.TOFFEE)
	box(0,-3.91,0,3.11,.71,3.11,GOLD,BR)
	for s in SIDES:
		box(1.67*s,-1.94,1.67,1.11,3.41,.91,COPPER,BR)
		box(.47*s,-6.,0,.61,4.17,.63,RED_MAPLE)
	pop()
	pop()

func _hanging_lamp(pin:Vector3,light:Color,red:Color) -> void:
	push(pin)
	joint(J.MAPLE_LAMP)
	_chain(Vector3(0,-1.17,0),6)
	slab(0,-9.31,0,5.71,2.17,5.71,1.41,GOLD,BR)
	slab(0,-10.41,0,7.41,1.41,7.41,1.81,CLOVE)
	# Layered curved roofing tiles and four upturned brass corners.
	for i in 16:
		push(Vector3.ZERO,Vector3(0,22.5*i,0))
		for j in 4:
			var r:=3.67+j*1.94
			var y:=-11.41-2.64*j+.41*j*j
			box(0,y,r,r*.43,1.74,3.47,red if i%2 else RED,Finish.LACQUER,Vector3(47-14*j,0,0))
			box(0,y+.74,r,r*.21,.61,3.61,red.lightened(.11),Finish.LACQUER,Vector3(47-14*j,0,0))
		box(0,-16.17,9.47,3.97,.91,2.91,GOLD,BR)
		if i%4==0:
			strip([Vector3(0,-9.91,2.91),Vector3(0,-13.31,5.61),Vector3(0,-15.11,9.91),
				Vector3(0,-14.61,12.61),Vector3(0,-12.91,14.31),Vector3(0,-11.61,13.41)],
				1.41,1.47,GILT,BR,.64)
			box(0,-16.11,11.91,.43,3.61,.44,HONEY,BR)
			slab(0,-18.61,11.91,2.11,1.97,2.11,.47,GILT,BR)
			box(0,-19.61,11.91,2.81,.61,2.81,GOLD,BR)
		if path==1:
			box(0,-11.47,6.41,2.87,1.74,4.47,RED,Finish.LACQUER,Vector3(17,0,0))
			box(0,-12.17,8.11,3.61,.71,1.74,HONEY,BR)
		pop()
	if path==1:
		for i in 8:
			push(Vector3.ZERO,Vector3(0,i*45,0))
			box(0,-9.11,7.21,1.41,6.71,1.91,FIRE,CUT,Vector3(-31,0,0))
			pop()
	for i in 8:
		push(Vector3.ZERO,Vector3(0,45*i,0))
		box(0,-19.41,7.13,6.41,7.31,1.11,light,Finish.DISTILLATE,Vector3(-17,0,0))
		box(0,-25.41,6.87,6.67,7.71,1.11,light,Finish.DISTILLATE,Vector3(27,0,0))
		box(0,-22.17,8.61,7.11,.74,1.11,GOLD,BR)
		strip([Vector3(-2.57,-16.67,6.31),Vector3(-3.47,-22.17,8.41),
			Vector3(-1.81,-29.11,4.47)],1.11,1.04,COPPER,BR)
		if i%2==0: _flower_clasp(Vector3(0,-22.17,8.91),2.47,red)
		else:
			box(0,-19.67,8.16,1.41,1.41,.47,ICE if path==2 else LEMON,CORE,Vector3(-17,0,45))
			box(.67,-24.61,8.27,.91,.91,.41,ICE if path==2 else LEMON,CORE,Vector3(27,0,45))
		pop()
	slab(0,-28.61,0,10.71,1.41,10.71,2.71,WALNUT)
	slab(0,-29.51,0,9.11,.81,9.11,2.31,GILT,BR)
	slab(0,-30.41,0,6.71,1.11,6.71,1.61,COPPER,BR)
	tip(Vector3(0,-22.17,9.71))
	joint(J.MAPLE_TASSEL)
	box(0,-32.11,0,1.31,3.61,1.31,GILT,BR)
	_flower_clasp(Vector3(0,-34,0),2.61,red)
	for i in 7:
		push(Vector3.ZERO,Vector3(0,51.43*i,0))
		box(0,-39.11,1.31,1.44,7.11,1.21,red if i%2 else RED,Finish.PLUSH,Vector3(-11,0,0))
		pop()
	box(0,-36.91,0,3.47,.91,3.41,GOLD,BR)
	pop()

func _glow_bug(p:Vector3,light:Color) -> void:
	push(p)
	joint(J.LUCIOLE)
	box(0,0,0,1.67,1.81,1.47,light,CORE,Vector3(0,0,45))
	box(0,.81,0,1.47,.87,1.47,WALNUT)
	box(0,1.41,0,1.09,.74,1.11,CLOVE)
	for s in SIDES:
		box(1.17*s,1.71,0,2.07,.87,.79,IVORY,EYE,Vector3(0,0,41*s))
	pop()

func _ruin(at:Vector3,turn:float,h:float) -> void:
	push(at,Vector3(0,turn,0))
	for s in SIDES:
		for i in 3:
			box(s*4.47,h*(.17+.33*i),0,2.61,h*.32,3.41,IVORY if i%2 else Color("d8ba95"))
		box(4.47*s,h-.11,0,3.71,1.47,4.27,MILK)
		box(4.11*s,h+1.41,0,2.41,2.61,3.71,IVORY,Finish.LACQUER,Vector3(0,0,21*s))
		box(2.47*s,h+2.91,0,2.41,2.61,3.71,Color("d8ba95"),Finish.LACQUER,Vector3(0,0,51*s))
	box(0,h+3.47,0,2.61,3.71,4.11,MILK)
	pop()

func _dial() -> void:
	var petal:=_choice(Color("ef970d"),Color("f35418"),Color("ffb131"))
	var glow:=_choice(NECTAR,FIRE,SKY)
	_scree(false,true)
	joint(J.BODY)
	_ruin(Vector3(-11.61,4.47,2.61),-74.,8.71)
	_ruin(Vector3(3.61,4.61,11.71),9.,6.11)
	_ruin(Vector3(10.91,4.61,-4.61),76.,9.11)
	for i in 9:
		push(Vector3.ZERO,Vector3(0,40*i,0))
		for j in 2:
			var y:=7.71+1.61*j
			box(-1.61+j*2.71,y-.91,13.61,.71,4.41,.81,FERN)
			_daisy(Vector3(-1.61+j*2.71,y+1.41,13.61),1.81,PETAL if i%3==1 else GILT,WALNUT)
		pop()
	var h:=39.61+rank*.91
	# Twisting roots pass behind three exposed, interlocking brass wheels.
	for i in 4:
		var stem:Array[Vector3]=[]
		for j in 10:
			var a:=i*PI*.5+.57*j
			var r:=(5.61-2.11*sin(j*.47))*(1.-.91*smoothstep(4.,9.,j))
			stem.append(Vector3(sin(a)*r,5.11+j*(h-6.)/9.,cos(a)*r-2.74-3.71*smoothstep(4.,9.,j)))
		strip(stem,4.61,4.61,OLIVE if i%2 else LEAF_SHADE,Finish.LACQUER,.76)
		for j in stem.size(): stem[j]+=Vector3(1.21,.31,1.17)
		strip(stem,1.41,1.41,MOSS,Finish.LACQUER,.76)
	for i in 3:
		push(Vector3(-2.61+3.11*i,12.71+i*6.11,5.61-i*.61),Vector3(0,-27,0))
		joint(J.WIND_KEY)
		_cog(Vector3.ZERO,4.11-.51*i,10,GILT)
		pop()
	for i in 7:
		_long_leaf(Vector3(0,13.61+(i%2)*4.11,-3.61),i*51.43,9.11+sin(i*2.71)*3.71,17.61,7.41,
			OLIVE if i%2 else FERN,LICHEN)
	for s in SIDES:
		joint(J.BODY)
		var pin:=Vector3(s*20.71,26.61,7.41)
		strip([Vector3(s*3.71,14.71,-1.41),Vector3(s*10.41,18.11,1.41),
			Vector3(s*14.47,19.71,1.91),pin],2.11,2.11,OLIVE)
		strip([Vector3(s*5.71,14.71,-1.41),Vector3(s*11.11,17.61,2.41),
			Vector3(s*15.11,19.11,2.61),pin],1.11,1.11,GOLD,BR)
		push(pin,Vector3(-39,-s*31,0))
		joint(J.PETAL_L if s<0 else J.PETAL_R)
		mask(0,0,0,8.71,8.71,2.11,2.17,WOOD)
		mask(0,0,1.11,7.61,7.61,1.31,1.91,ICE if path!=1 else HONEY,CUT)
		ring(0,0,1.14,4.11,.97,1.81,GILT,BR,12)
		_stud(0,-4.14,2.11,1.67)
		if path==2: _sunpetals(.56,BLUSH)
		pop()
	push(Vector3(0,h,-2.71),Vector3(-31,0,0))
	joint(J.PETAL_BEAM)
	_sunpetals(1.,petal)
	joint(J.BODY)
	mask(0,0,-.51,23.61,23.61,4.71,5.91,WALNUT)
	mask(0,0,1.81,22.31,22.31,1.41,5.61,Color("925928"),ENAMEL)
	ring(0,0,1.61,11.71,1.71,2.71,GOLD,BR,20)
	ring(0,0,2.71,10.61,.61,1.11,HONEY,BR,20)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,30*i))
		var major:=i%3==0
		box(0,8.41,2.97,1.41 if major else .81,3.11 if major else 2.41,.79,HONEY,BR)
		if major:
			for s in SIDES: box(s*1.14,8.41,2.97,.47,2.91,.81,HONEY,BR)
		if i%3==0:
			box(0,11.31,3.41,2.61,2.47,1.71,GOLD,BR)
			_stud(0,11.31,4.11,1.71,WOOD)
		pop()
	# A stepped triangular gnomon, raised above the face and the moving sun.
	joint(J.SUNDIAL)
	push(Vector3.ZERO,Vector3(0,0,-59))
	for i in 8:
		var d:=13.71-1.47*i
		box(0,i*1.21,2.61+d*.5,1.71-.16*i,1.41,d,GOLD if i%2 else OAK,BR)
	link(Vector3(0,0,16.31),Vector3(0,9.41,5.01),.71,.74,IVORY,BR)
	pop()
	tip(Vector3(0,0,16.31))
	for i in 2:
		var span:=9.1+i*1.41
		var arc:Array[Vector3]=[]
		for j in 13:
			var a:=j*PI/12.
			arc.append(Vector3(cos(a)*span,sin(a)*span*(.51+i*.31),3.11+sin(a)*(3.41+2.41*i)))
		strip(arc,.67,.71,GILT,BR)
	_gem(Vector3(0,8.11,8.41),2.47,glow)
	if rank>=2:
		ring(0,8.11,8.41,3.11,.61,.91,HONEY,BR,10)
		for i in 8:
			push(Vector3(0,8.11,8.41),Vector3(0,0,45*i))
			box(0,3.67,0,.81,1.61,.87,glow,LIT)
			pop()
	if rank>=3:
		joint(J.BODY)
		ring(0,0,-2.41,18.71,.61,1.31,GILT,BR,24)
		for i in 8:
			push(Vector3.ZERO,Vector3(0,0,i*45))
			_stud(0,18.61,-.71,2.71)
			pop()
	pop()

func _sunpetals(u:float,petal:Color) -> void:
	var count:=10 if rank==1 else 12 if rank==2 else 14
	for i in count:
		push(Vector3.ZERO,Vector3(0,0,i*360./count))
		var tint:=petal if i%2 else petal.lightened(.34)
		box(0,12.61*u,-1.31,6.11*u,7.71*u,3.11*u,tint)
		box(0,16.41*u,-1.11,4.71*u,5.71*u,2.71*u,tint)
		box(0,19.41*u,-.81,2.61*u,2.41*u,2.31*u,tint)
		box(0,20.71*u,-.71,1.31*u,1.17*u,1.67*u,tint)
		box(0,14.41*u,.47*u,1.47*u,6.71*u,1.31*u,tint.lightened(.11))
		for s in SIDES:
			box(s*1.91*u,15.11*u,.17*u,1.61*u,5.41*u,1.31*u,tint,Finish.LACQUER,Vector3(0,0,s*11))
		if path==1:
			box(0,20.61*u,0,1.41,7.61,1.91,FIRE,GLAZE)
			box(0,23.41*u,0,1.91,1.91,1.41,GILT,BR,Vector3(0,0,45))
		pop()

func _snapper() -> void:
	var tint:=_choice(Color("dc1432"),Color("7130ae"),Color("147865"))
	var mouth:=_choice(Color("ff3c42"),Color("e2499f"),Color("e14a17"))
	var sap:=_choice(Color("ec2282"),MINT,Color("ff7e17"))
	_scree(false,true)
	joint(J.BODY)
	_roots(Vector3(0,14,0),WALNUT)
	var h:=37.31+rank*1.37
	var stalk:Array[Vector3]=[Vector3(0,4.61,-1),Vector3(2.61,12.41,-.91),Vector3(3.41,17.41,-.61),
		Vector3(1.31,22.41,-1.41),Vector3(-4.41,26.41,-2.91),Vector3(-7.41,30.41,-5.41),
		Vector3(-6.11,34.41,-7.41),Vector3(-2.71,h-2.61,-8.41),Vector3(0,h,-6.41)]
	_bark(stalk,6.71,CLOVE)
	for s in SIDES:
		joint(J.BODY)
		# Two helixes twist up the woody spine and break into individual thorns.
		var vine:Array[Vector3]=[]
		for i in stalk.size():
			var a:=i*1.31
			var q:=Vector3(s*cos(a),.11,s*sin(a))
			var p:=stalk[i]+q*(5.93-.31*i)
			vine.append(p)
			if i%2==1: _fang(p,p+q*4.71+Vector3(0,1.21,0),2.11,HONEY)
		strip(vine,2.47,2.41,LEAF_SHADE if s>0 else WOOD,Finish.LACQUER,.71)
		for i in 3:
			_long_leaf(stalk[2+2*i],s*(87.+i*19.),9.71+i*1.71,20.61-i,9.41,
				OLIVE if i%2 else LEAF_SHADE,RED_MAPLE)
		_long_leaf(stalk[6],s*141.,21.61,13.11,9.71,FERN,RED_MAPLE)
	for i in 7:
		joint(J.BODY)
		push(Vector3.ZERO,Vector3(0,51.43*i,0))
		for s in SIDES:
			box(1.14*s,7.41,11.31,.91,5.71,.91,FERN)
			_daisy(Vector3(1.11*s,9.91+1.31*s,12.11),1.37,PETAL if i%2 else MILK)
		pop()
	_seedling(Vector3(-10.71,6.41,8.31),1.,tint,0.)
	if rank>=2: _seedling(Vector3(10.71,6.41,3.61),1.24,tint,41.)
	if rank>=3:
		for s in SIDES:
			joint(J.BODY)
			var bud:=Vector3(14.61*s,26.41,-2.71)
			strip([stalk[3],Vector3(9.61*s,21.31,-4.71),bud],2.71,2.61,FERN)
			joint(J.PENDULUM,bud)
			_oval(bud,Vector3(7.71,9.11,7.71),tint)
			slab(bud.x,bud.y,bud.z,8.11,1.31,8.41,1.91,mouth)
			if path==2:
				_oval(bud+Vector3(0,4.61,0),Vector3(7.41,7.71,7.67),TANGERINE,Finish.TOFFEE)
				box(bud.x,bud.y+8.71,bud.z,1.21,3.41,1.11,WOOD)
				box(bud.x+1.31,bud.y+9.41,bud.z,3.61,1.41,1.71,OLIVE,Finish.LACQUER,Vector3(0,0,21))
	if path==1:
		for s in SIDES:
			var whip:Array[Vector3]=[stalk[3],Vector3(15.11*s,20.11,-4),Vector3(20.61*s,25.41,-2),
				Vector3(22.41*s,32.71,0),Vector3(21.41*s,38.91,3.71),Vector3(18.41*s,41.41,5.11),
				Vector3(15.61*s,39.41,6.71),Vector3(16.41*s,36.71,6.71)]
			joint(J.PENDULUM,whip[1])
			strip(whip,3.41,3.41,OLIVE,Finish.LACQUER,.47)
			for i in range(2,6):
				_fang(whip[i],whip[i]+Vector3(s*3.41,1.91,1.11),1.87,LICHEN)
	# The bite starts at the same pin as the tongue's extension.
	joint(J.BODY)
	_oval(Vector3(0,h,-6.41),Vector3(21.11,15.11,13.41),tint)
	var hinge:=Vector3(0,h,-5.71)
	for s in SIDES:
		push(hinge,Vector3(-s*23,0,0))
		joint(J.UPPER_JAW if s>0 else J.LOWER_JAW)
		_trap_jaw(s,tint,mouth,sap)
		pop()
	push(hinge)
	joint(J.TRAP_LURE)
	for i in 9:
		var y:=-3.61+2.71*sin(i*.44)
		slab(0,y,1.11+i*2.81,7.11-i*.13,2.67,3.91,.91,sap)
		for s in SIDES:
			box(s*1.31,y+1.11,1.11+i*2.81,2.11,.81,3.67,sap.lightened(.14),GLAZE)
	mask(0,-3.61,24.61,5.41,2.67,2.91,.61,sap,Finish.DISTILLATE)
	box(0,-5.91,25.41,.76,4.31,.81,sap,CUT)
	box(0,-8.31,25.41,1.21,1.37,1.11,sap,CUT)
	tip(Vector3(0,-3.61,26.11))
	pop()
	_glow_bug(Vector3(-1.61,h+3.41,27.71),RED)

func _fang(p:Vector3,q:Vector3,w:float,tint:Color) -> void:
	along(p,q)
	var d:=p.distance_to(q)
	box(0,0,-d*.31,w,w,d*.39,tint,GLAZE)
	box(0,0,0,w*.71,w*.71,d*.41,tint,GLAZE)
	box(0,0,d*.31,w*.39,w*.37,d*.39,tint.lightened(.17),GLAZE)
	pop()

func _trap_jaw(s:float,tint:Color,mouth:Color,sap:Color) -> void:
	var upper:=s>0
	var back:=11.11
	var depth:=8.41 if upper else 6.11
	for i in 6:
		var w:float=[25.71,25.11,24.11,21.61,18.61,12.71][i]
		var d:float=[27.41,27.11,26.41,23.61,19.61,13.41][i]
		var y:=s*(1.71+depth*i/6.)
		slab(0,y,back-.71*i,w,depth*.17+.21,d,w*.24,tint.darkened(i*.036))
		if i%2==0:
			for k in SIDES:
				box(k*w*.49,y,back,1.41,1.31,3.74,mouth,Finish.LACQUER,Vector3(17,0,0))
	slab(0,s*1.09,back,26.41,2.11,28.11,6.11,mouth)
	slab(0,s*.21,back,22.74,1.61,24.11,5.71,PLUM)
	slab(0,-s*.31,back,17.41,.91,18.41,4.71,CLOVE)
	# Stagger the lower fangs so the rows interlock at the end of a bite.
	for i in range(-5,6):
		var a:=deg_to_rad(i*17.+(.0 if upper else 8.5))
		var p:=Vector3(10.71*sin(a),0,back+12.61*cos(a))
		var d:=4.51+.71*cos(i*PI)+.23*rank
		_fang(p,p+Vector3(-.71*sin(a),-s*d,-.71*cos(a)),2.27,IVORY)
		if upper and i in [-4,-1,3]:
			box(p.x,-d-1.61,p.z-.41,.51,3.71,.47,sap,CUT)
			box(p.x,-d-3.61,p.z-.41,.91,1.27,.91,sap,CUT)
		box(12.61*sin(a),s*1.11,back+13.41*cos(a),4.11,2.47,2.17,mouth,
			Finish.LACQUER,Vector3(0,rad_to_deg(a),0))
	for i in 12:
		var a:=TAU*i/12.
		var p:=Vector3(9.71*sin(a),s*(depth*.74),back+9.71*cos(a)-2.11)
		var v:=Vector3(.44*sin(a),s,.47*cos(a)).normalized()
		if upper and i%2==0:
			_fang(p,p+v*(4.61+rank*.71),2.31,LICHEN)
			if rank>=2:
				var spur:=p+Vector3(sin(a)*5.11,rank*1.47,cos(a)*5.11)
				_fang(p,spur,2.81,LEAF_SHADE)
		elif upper:
			box(p.x,p.y+.71,p.z,2.41,2.41,2.11,HONEY if path else PETAL,GLAZE)
		else: box(p.x,p.y,p.z,2.31,1.67,2.61,LEAF_SHADE if i%3 else sap,Finish.LACQUER,Vector3(0,31*i,0))
	if upper:
		for i in 7:
			var a:=TAU*i/7.
			box(5.41*sin(a),depth+1.11,back+5.61*cos(a)-3.61,2.91,1.17,2.47,
				mouth if i%2 else PLUM,Finish.LACQUER,Vector3(0,31*i,0))

func _seedling(at:Vector3,u:float,tint:Color,turn:float) -> void:
	push(at,Vector3(0,turn,0))
	joint(J.BODY)
	for i in 3:
		var w:=(5.41+i*.81)*u
		slab(0,(i*1.91+.71)*u,0,w,2.11*u,w,w*.24,CEDAR)
	slab(0,5.91*u,0,8.41*u,1.81*u,8.41*u,1.91*u,OAK)
	slab(0,6.81*u,0,7.11*u,.71*u,7.11*u,1.67*u,CLOVE)
	for i in 4:
		push(Vector3(0,7.47*u,0),Vector3(0,i*90,0))
		box(0,1.41*u,2.41*u,1.71*u,1.31*u,5.61*u,OLIVE,Finish.LACQUER,Vector3(-31,0,0))
		pop()
	box(0,8.91*u,0,1.67*u,5.61*u,1.61*u,FERN)
	for s in SIDES:
		push(Vector3(0,11.61*u,-.71*u),Vector3(-s*21,0,0))
		joint(J.UPPER_JAW if s>0 else J.LOWER_JAW)
		slab(0,s*1.31*u,1.91*u,6.11*u,2.41*u,5.91*u,1.41*u,tint)
		slab(0,s*1.94*u,1.61*u,4.11*u,1.61*u,4.41*u,1.11*u,tint)
		for i in range(-1,2): box(i*1.61*u,-s*.31*u,4.11*u,.74*u,1.61*u,.87*u,IVORY)
		pop()
	pop()
