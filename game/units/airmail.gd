extends "res://units/wonder_rig.gd"
## The cloud post. Turbines, control surfaces and exhaust ride the same heave.
const POST := Color("ef3531")
const AZURE := Color("2162bc")
const AQUA := Color("18b5cc")
const DENIM := Color("103872")
const OBSIDIAN := Color("201930")
const FACET := Color("493960")
const TEAL_GLASS := Color("087185")
const IOLITE := Color("7827bc")
const CYAN_EDGE := Color("09f5ff")
const VIOLET_EDGE := Color("da49ff")
const FLARE_EDGE := Color("ff0348")
const SUN_EDGE := Color("ff9216")
const KEEL := Color("162a47")
const ARMOUR := Color("526a83")
const ALUMINIUM := Color("bedcea")
const GEL := Color("1ee4ff")

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	if kind == "bolt":
		_rift()
		return
	match kind:
		"mortar": _balloon()
		"frost": _fan()
		"arc": _weathercock()
		"sun": _whale()
		"bloom": _inkwell()


# Split shroud, recessed intake, cold flame and a counter-rotating impeller.
func _turbine(at: Vector3, r: float, cover: Color, energy := GEL) -> void:
	push(at)
	joint(J.HULL)
	mask(0,0,0,r*2.11,r*2.11,r*3.13,r*.51,KEEL,FE)
	mask(0,0,-.31*r,r*2.21,r*2.21,1.41*r,.53*r,cover,ENAMEL)
	ring(0,0,1.38*r,r,.46*r,.79*r,ALUMINIUM,FE)
	mask(0,0,1.54*r,1.61*r,1.61*r,.24*r,.36*r,SOOT,FE)
	for j in SIDES:
		box(j*r,0,-.21*r,r*.37,r*.74,2.17*r,GILT,BR)
		box(j*r*1.19,0,-.21*r,.21*r,.31*r,1.74*r,energy,CUT)
		box(0,j*r,-.41*r,1.12*r,.37*r,2.14*r,ARMOUR,FE)
	mask(0,0,-1.67*r,1.84*r,1.84*r,.54*r,.43*r,GILT,BR)
	joint(J.NACELLE)
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,72*i))
		box(.11*r,.51*r,1.73*r,.36*r,.71*r,.27*r,ARMOUR,FE,Vector3(0,21,23))
		box(.07*r,.57*r,1.91*r,.16*r,.37*r,.14*r,energy,LIT,Vector3(0,0,23))
		pop()
	box(0,0,1.84*r,.71*r,.71*r,.64*r,GILT,BR,Vector3(0,0,45))
	box(0,0,2.17*r,.39*r,.39*r,.23*r,MILK,EYE,Vector3(0,0,45))
	joint(J.ION_WAKE,Vector3(0,0,-1.91*r))
	for i in 3:
		var width := (1.39-i*.44)*r
		box(0,0,-r*(2.26+.77*i),width,width,.87*r,ICE if i==0 else energy,LIT if i<2 else CUT,
			Vector3(0,0,45))
	pop()
	joint(J.HULL)

func _mail(at: Vector3, w: float, tint := POST) -> void:
	push(at)
	box(0,0,0,w,.66*w,.96,IVORY,GLAZE)
	for s in SIDES:
		link(Vector3(s*w*.47,.29*w,.62), Vector3(0,-.061*w,.62), .12*w,.12*w,tint)
	box(0,-.07*w,.84,.22*w,.19*w,.69,GILT,BR)
	pop()

func _wing(s: float, at: Vector3, length: float, cover: Color) -> void:
	push(at,Vector3(0,28*s,34*s))
	joint(J.AIRFOIL)
	for i in 4:
		var w := length-i*2.36
		box(s*w*.49,-i*.67,4.-i*2.6,w,2.8,2.84,MILK if i<3 else cover,GLAZE)
		box(s*w,-i*.67,4.-i*2.6,2.71,2.84,2.87,cover)
		if rank>=3:
			box(s*(w-2.11),1.43-i*.67,4.-i*2.6,1.14,.51,2.69,GILT,BR)
	box(s*3.6,1.26,0,7.8,2.31,7.1,cover,ENAMEL)
	box(s*6.87,1.91,0,1.37,1.74,6.42,GILT,BR)
	box(s*length*.54,.74,5.39,length*.89,1.51,1.44,KEEL,FE)
	box(s*length*.61,.94,6.11,length*.59,.81,.81,ALUMINIUM,FE)
	box(s*length,.14,5.67,1.87,1.74,2.14,POST if s>0 else MINT,LIT)
	_stud(3.61*s,.34,6.21,2.21)
	pop()
	joint(J.HULL)

# Two shear blades, a five-way iris, or one fused cleaver. Nothing under
# the aperture is load-bearing: the broken crown floats clear of the tips.
func _rift() -> void:
	var y := 26. + 1.27 * rank
	var reach := 15.71 + 1.41 * rank
	_rift_seal(y+reach+8.17)
	push(Vector3(0,y,0))
	_rift_gate(reach)
	if path == 1:
		_mirror_array(y)
	elif path == 2:
		_cleaver()
	else:
		push(Vector3.ZERO,Vector3(-8.,-11.,-11.))
		for s in SIDES: _rift_blade(s,reach)
		pop()
	pop()

func _rift_seal(height: float) -> void:
	joint(J.BASE)
	for s in SIDES:
		var edge := _rift_tint(s)
		for i in 3:
			push(Vector3.ZERO,Vector3(0,s*(26.+i*34.),0))
			box(0,.57,8.61,4.47,1.14,2.27,FACET,ENAMEL)
			box(0,.87,7.61,4.21,.97,.91,edge,LIT)
			pop()
		# Broken paired shadows mark the exit of the rift at ground level.
		for i in range(3+mini(rank,3)):
			push(Vector3.ZERO,Vector3(0,s*(12.+i*26.),0))
			box(0,.41,11.41,4.11,.81,1.37,OBSIDIAN,FE)
			box(0,.86,11.41,2.61,.21,.67,edge,CUT)
			pop()
	push(Vector3(0,height,0))
	joint(J.TURNTABLE)
	var r := 8.64+rank*.91
	for s in SIDES:
		var edge := _rift_tint(s)
		for i in 5:
			push(Vector3.ZERO,Vector3(0,s*(27.+i*31.5),0))
			box(0,0,r,r*.48,2.64,2.67,FACET if i%2 else OBSIDIAN,ENAMEL)
			box(0,-.73,r-1.23,r*.52,1.06,.84,edge,LIT)
			box(0,.97,r+1.34,r*.34,1.41,1.21,ARMOUR,FE)
			box(0,.11,r+1.94,1.44,1.41,.41,edge,LIT,Vector3(0,0,45))
			if rank>=2 and i in [0,4]:
				strip([Vector3(0,0,r),Vector3(0,-3.71,r+2.41),
					Vector3(0,-7.41,r+1.91)],1.74,2.17,GILT,BR,.41)
			if rank>=2 and i%2==0:
				box(0,.18,r,1.14,2.97,2.91,GILT,BR)
			if rank>=3:
				box(0,-.91,r+1.31,r*.37,.83,.47,edge,CUT)
			pop()
	box(0,.16,0,1.16,6.46,1.16,ICE,CORE)
	box(0,0,0,5.61,.79,.81,CYAN_EDGE,LIT)
	box(0,0,0,2.,2.,2.,VIOLET_EDGE,CUT,Vector3(0,45,45))
	pop()

func _rift_tint(s: float) -> Color:
	if path==2: return FLARE_EDGE if s<0. else SUN_EDGE
	return CYAN_EDGE if s<0. else VIOLET_EDGE

# The front and back gem points are the two telescoping launch ports.
# Keep them off the rotating equator of the gyroscope.
func _rift_gate(reach: float) -> void:
	joint(J.RIFT)
	tip(Vector3(0,0,6.64))
	tip(Vector3(0,0,-6.64))
	for s in SIDES:
		var edge := _rift_tint(-s)
		box(0,0,s*3.91,.71,.71,2.67,edge,CUT,Vector3(0,0,45))
		box(0,0,s*5.61,.41,.41,2.06,edge,LIT,Vector3(0,0,45))
		if path==1 or (path==2 and s>0.): continue
		push(Vector3.ZERO,Vector3(0,0,-64. if path==2 else -11.))
		var h := (reach-5.)*.32
		for i in 3:
			var w := 1.44-i*.46
			var x: float = (.29 if i==1 else -.11)*s
			var y: float = (3.54+(i+.5)*h)*s
			box(x,y,0,w,h+.14,w,edge,LIT)
			box(x,y,0,w*.36,h+.21,w+.23,ICE,CORE)
		pop()
	joint(J.TURNTABLE)
	push(Vector3.ZERO,Vector3(0,0,45.))
	for i in range(-2,3):
		var w := 4.56-1.61*absi(i)
		box(0,0,i*1.13,w,w,1.17,GILT if i<1 else BUTTER,BR)
	pop()
	if rank>=2:
		push(Vector3.ZERO,Vector3(72,0,0))
		ring(0,0,0,3.44,.74,.94,GILT,BR)
		for s in SIDES: box(s*3.43,0,0,1.64,1.64,1.37,BUTTER,BR,Vector3(0,0,45))
		pop()

func _rift_blade(s: float, reach: float) -> void:
	var edge := _rift_tint(s)
	var steel := TEAL_GLASS if s<0. else IOLITE
	var pin := 14.14+.93*rank
	push(Vector3(0,0,s*1.14))
	joint(J.RIFT_BLADE,Vector3(s*pin,0,0))
	# Stair-cut bevels and a missing tooth in the live edge. The longer
	# point of each half runs past the shorter point of the other.
	for end in SIDES:
		var h: float = (reach-1.61*end*s)/5.
		for i in 5:
			var inner := 5.16 - i*.21 + (1.21 if i==1 and end*s>0. else 0.)
			var w := (pin-1.87)*(1.-.197*i)
			var y: float = end*(i+.5)*h
			var d := 6.31-i*.71
			if i==4:
				box(s*(inner+w*.46),y,0,w,h-.84,d,steel,CUT)
				box(s*inner,y+end*.77,0,1.27,h+1.24,1.74,edge,LIT)
				box(s*(inner-.33),y+end*(h*.5+1.61),0,.81,1.46,1.14,edge,LIT)
				continue
			box(s*(inner+w*.5),y,0,w,h+.04,d,OBSIDIAN,FE)
			box(s*(inner+.41),y,0,1.67,h+.11,d+.24,edge,LIT)
			box(s*(inner+2.09),y,0,1.71,h+.16,d+.51,steel,CUT)
			box(s*(inner+w-.47),y,0,1.91,h+.14,d+.73,FACET,ENAMEL)
			if rank>=2 and i>=1:
				box(s*(inner+w-.51),y,0,1.44,h*.88,d+1.21,GILT,BR)
		if rank>=3:
			push(Vector3(s*(pin+.91),end*8.17,0),Vector3(0,0,s*end*31.))
			box(0,0,0,2.86,9.21,3.41,OBSIDIAN,FE)
			box(s*1.43,0,0,1.24,9.63,3.44,edge,LIT)
			box(0,end*4.87,0,2.37,2.37,3.14,GILT,BR,Vector3(0,0,45))
			pop()
	_rift_pin(s*pin,0,4.26,edge)
	joint(J.RIFT_CLAMP,Vector3(s*pin,0,0))
	for t in SIDES:
		box(s*(pin+3.51),t*3.67,0,5.37,2.11,5.87,GILT,BR)
		box(s*(pin+5.74),t*2.47,0,2.14,3.87,5.91,GILT,BR)
	box(s*(pin+5.74),0,0,2.91,3.41,6.64,BUTTER,BR)
	box(s*(pin+7.24),0,0,.76,1.39,4.66,edge,LIT)
	if rank>=2:
		for end in SIDES:
			box(s*(pin+5.16),end*5.37,0,2.17,3.47,4.64,OBSIDIAN,ENAMEL)
			box(s*(pin+5.74),end*6.91,0,1.46,1.46,4.86,edge,CUT,Vector3(0,0,45))
	pop()

func _rift_pin(x: float, y: float, r: float, edge: Color) -> void:
	mask(x,y,0,2.*r,2.*r,2.47*r,r*.59,OBSIDIAN,FE)
	for t in SIDES:
		ring(x,y,t*1.24*r,r*.81,r*.36,r*.49,GILT,BR)
		box(x,y,t*1.47*r,r*.97,r*.97,r*.94,BUTTER,BR)
		box(x,y,t*1.94*r,.48*r,.48*r,.19*r,edge,LIT,Vector3(0,0,45))

# The five knives precess together, each folding about its own brass pin.
func _mirror_array(height: float) -> void:
	for i in 5:
		var edge: Color = [CYAN_EDGE,COOL,Color("527bff"),VIOLET_EDGE,Color("b04eff")][i]
		var shell: Color = [TEAL_GLASS,Color("1260b8"),Color("314ad1"),IOLITE,Color("7412ac")][i]
		push(Vector3.ZERO,Vector3(0,0,31.+72.*i))
		push(Vector3(0,14.61,0))
		# Pivot.z carries the wheel centre for planar rotation.
		joint(J.RIFT_WHEEL,Vector3(0,0,height))
		for j in 5:
			var x := -(j+.68)*3.17
			var y := -.11+1.36*j-.41*j*j
			var h := 7.74-1.16*j
			var d := 4.84-.59*j
			box(x,y,0,3.34,h,d,shell,CUT)
			box(x,y+h*.26,0,3.4,h*.56,d+.61,OBSIDIAN,FE)
			box(x,y-h*.46,0,3.37,1.19,d+.21,edge,LIT)
			if j<4: box(x,y+h*.53,0,3.49,1.07,d+.94,GILT,BR)
		for j in 4:
			var x := 2.81+.76*j
			var y := -2.24-2.51*j
			box(x,y,0,4.71-.87*j,3.61,4.23-.49*j,OBSIDIAN,FE)
			box(x-.94,y-1.07,0,2.44-.37*j,1.83,4.41-.47*j,edge,LIT)
		_rift_pin(0,0,2.83,edge)
		pop()
		pop()

# One broad, oblique executioner blade, hinged at the heel. The cutting
# channel is open through both faces of the armour, including in profile.
func _cleaver() -> void:
	push(Vector3.ZERO,Vector3(0,0,26.))
	for s in SIDES:
		var edge := _rift_tint(-s)
		var trim := Color("e91f56") if s>0. else GILT
		joint(J.RIFT_CLEAVER,Vector3(13.37,0,s*.41))
		push(Vector3(0,s*1.17,0))
		for i in 9:
			var x := -24.37+i*4.91
			var h := minf(11.47,2.61+i*2.64) - (1.47 if i>=7 else 0.)
			var d := minf(7.84,2.91+i*1.34)
			box(x,s*(3.41+h*.5),0,4.96,h,d,OBSIDIAN,FE)
			box(x,s*3.47,0,5.04,1.24,d+.36,edge,LIT)
			if i==0:
				box(x-3.41,s*3.87,0,2.11,1.73,d-.61,trim,ENAMEL)
				box(x-4.87,s*3.47,0,1.61,.94,d-1.37,edge,LIT)
			box(x,s*(3.01+h),0,4.91,1.94,d+.81,FACET,ENAMEL)
			if i>1 and i<7:
				box(x-1.46,s*5.47,0,1.26,3.37,d+.44,trim,CUT)
				box(x-.73,s*5.74,0,.61,2.61,d+.64,edge,LIT)
			if i>2 and i<7:
				box(x,s*(1.91+h),0,4.98,3.71,d+1.46,trim,ENAMEL)
			if i in [3,6]:
				box(x,s*10.91,0,2.71,8.87,d+1.71,trim,BR,Vector3(0,0,-s*23))
		box(16.91,9.41*s,0,8.34,6.71,8.11,OBSIDIAN,FE)
		box(20.17,9.41*s,0,1.86,7.74,8.67,GILT,BR)
		box(15.41,13.27*s,0,11.46,2.11,8.86,GILT,BR)
		pop()
	joint(J.RIFT_CLEAVER,Vector3(13.37,0,0))
	mask(17.27,0,0,10.14,16.71,8.34,2.34,OBSIDIAN,FE)
	box(21.71,0,0,3.11,8.41,9.14,GILT,BR)
	box(7.47,0,0,4.67,2.11,6.61,GILT,BR)
	_rift_pin(13.37,0,5.31,FLARE_EDGE)
	pop()

# A ring of cloud curls keeps the ground readable below the cargo and hull.
func _cloud_bank(r: float) -> void:
	joint(J.BASE)
	for i in 7:
		push(Vector3.ZERO,Vector3(0,i*360./7.,0))
		_cloud_scroll(Vector3(0,3.61+(i%3)*1.11,r-.41*(i%2)),.87+(i%3)*.16)
		box(2.17,1.41,r,5.61,2.71,4.71,MILK,GLAZE)
		pop()

func _balloon() -> void:
	var red := _choice(POST,Color("f85711"),VIOLET)
	var tail := _choice(SEA,RUBY,AZURE)
	var y := 44.31+rank*.97
	_cloud_bank(12.)
	joint(J.HULL)
	# A rigid keel runs through tapering bands of red and ivory canvas.
	for i in range(-6,7):
		var z := i*3.24
		var w: float = [24.41,24.11,23.41,21.77,18.77,14.71,9.31][absi(i)]
		var cloth := MILK if absi(i) in [1,4] else red
		mask(0,y,z,w,w*.91,3.31,w*.23,cloth,GLAZE)
		box(0,y+w*.45,z,1.44,1.07,3.41,GILT,BR)
		if i in [-5,-2,2,5]:
			ring(0,y,z,w*.47,1.31,1.24,GILT,BR)
		if absi(i)<=5:
			for side in SIDES:
				var x:float=side*w*.37
				box(x,y+w*.24,z,1.74,1.47,3.37,HONEY,BR)
				box(x,y+w*.24,z,1.51,1.51,.77,GILT,BR,Vector3(0,0,45))
	for s in SIDES:
		# Braided suspension shrouds run between the hoops and the gondola.
		for z in SIDES:
			link(Vector3(s*7.91,y-7.31,z*7.37),Vector3(s*6.31,23.,z*5.47),.71,.81,COPPER,BR)
			box(s*7.91,y-7.31,z*7.37,2.11,2.41,2.11,GILT,BR)
		push(Vector3(s*1.11,y,-17.71),Vector3(0,0,s*17.))
		for i in range(3+mini(rank,3)):
			box(s*(3.11+i*1.91),0,-2.41-i*1.24,2.21,2.41,11.41-i*1.11,tail,ENAMEL)
			box(s*(3.11+i*1.91),1.21,3.31-i*1.71,2.31,.94,1.71,GILT,BR)
		pop()
		mask(0,y,s*20.77,7.74,7.74,3.71,1.84,COPPER,BR)
		mask(0,y,s*22.47,5.71,5.71,2.71,1.31,GILT,BR)
		box(0,y,s*23.91,2.77,2.77,1.31,BUTTER,BR,Vector3(0,0,45))
		push(Vector3(s*12.,y,0),Vector3(0,90*s,0))
		mask(0,0,0,10.71,7.17,1.31,1.11,GILT,BR)
		_mail(Vector3(0,0,.77),9.47,RUBY)
		_stud(0,-.51,1.87,1.74,POST)
		for t in SIDES:
			for j in 3: box(t*(6.41-j*.57),1.21-j*1.34,0,3.61-j*.71,1.17,1.47,GILT,BR)
		pop()
		for z in SIDES:
			link(Vector3(s*8.17,y-5.41,z*11.),Vector3(s*6.61,24.,z*10.),.87,.91,HONEY,BR)
			box(s*8.17,y-5.41,z*11.,2.11,2.31,2.37,GILT,BR)
		for i in 4:
			box(0,y+s*(3.41+i*1.51),-19.-1.77*i,2.11,4.71,4.14,tail,ENAMEL)
			box(0,y+s*(5.71+i*1.51),-19.-1.77*i,2.47,1.14,4.37,GILT,BR)
		box(s*4.71,y,-21.71,9.17,1.77,5.71,tail,ENAMEL)
		box(s*9.41,y,-21.71,1.17,1.87,5.91,GILT,BR)
	for i in 4:
		slab(0,16.91+1.91*i,0,10.17+i*1.87,2.14,21.64+i*3.21,3.61,WOOD if i%2 else CEDAR)
	slab(0,23.74,0,16.31,1.31,31.41,3.64,GILT,BR)
	slab(0,26.91,-2.,12.41,5.71,9.31,1.74,WOOD)
	slab(0,30.17,-2.,14.31,1.66,10.77,2.31,tail,ENAMEL)
	for s in SIDES:
		for j in 3:
			box(s*6.17,27.47,-4.81+j*2.77,.81,3.47,1.91,BUTTER,LIT)
			box(s*7.47,21.17,5.17-j*4.91,1.31,2.11,3.14,GILT,BR)
			box(s*8.11,21.17,5.17-j*4.91,.71,1.44,2.11,BUTTER,LIT)
		box(2.67*s,27.47,2.67,3.31,3.47,.71,BUTTER,LIT)
		box(6.81*s,20.31,-8.41,2.11,6.61,1.46,GILT,BR)
	if rank>=2:
		link(Vector3(-4.71,23.,-12.),Vector3(-11.47,24.,-13.),1.37,1.44,GILT,BR)
		box(-11.47,28.71,-13.,.87,12.47,.91,GILT,BR)
		box(-14.44,32.71,-14.17,6.77,4.31,1.41,red,ENAMEL,Vector3(0,-17.,0))
		box(-18.11,32.44,-15.47,2.41,2.71,1.31,red)
		_stud(-11.47,35.31,-13.,1.91)
		box(0,28.14,-7.61,3.17,7.17,2.47,KEEL,FE)
		box(0,31.61,-7.61,3.71,1.11,3.31,GILT,BR)
	# A suspended parcel, its ropes and both propellers ride the same heave.
	for s in SIDES:
		for z in SIDES: link(Vector3(0,16.77,0),Vector3(5.71*s,11.77,4.71*z),.74,.76,HONEY,BR)
	slab(0,8.41,0,12.11,7.47,10.17,1.21,BONE)
	box(0,8.41,0,1.47,7.91,10.64,GILT,BR)
	box(0,8.41,0,12.37,1.26,10.74,GILT,BR)
	_stud(0,8.41,5.47,3.41,POST)
	for s in SIDES:
		joint(J.HULL)
		if rank>=2:
			_wing(s,Vector3(s*8.61,22.41,-5.71),8.11+rank*1.71,tail)
			joint(J.HULL)
		if rank>=3:
			for j in 3:
				box(s*(9.61+j*1.61),22.17,2.31-j,.91,2.11,5.41,POST,ENAMEL)
		mask(s*9.71,20.,-2.61,4.71,4.71,8.31,1.14,KEEL,FE)
		ring(s*9.71,20.,1.74,2.11,.91,1.77,GILT,BR)
		push(Vector3(s*9.71,20.,3.11))
		joint(J.NACELLE)
		for i in 3:
			push(Vector3.ZERO,Vector3(0,0,i*120))
			mask(0,2.74,0,1.91,4.61,1.37,.67,GILT,BR)
			box(0,4.67,0,2.11,.91,1.47,tail,ENAMEL)
			pop()
		_stud(0,0,0,2.47)
		pop()
		if rank>=3: _turbine(Vector3(s*10.47,24.,-11.61),2.31,tail)
		if path==2:
			joint(J.HULL)
			_oval(Vector3(s*14.41,y-10.,-4.),Vector3(9.,11.,15.),tail,ENAMEL)
			slab(s*14.41,y-10.,-4.,9.41,1.31,15.77,2.31,GILT,BR)
	for x in ([-3.14,3.14] if path==1 else [0.]):
		push(Vector3(x,24.41,7.71),Vector3(-23.,0,0))
		joint(J.HULL)
		_tube(9.17,2.67 if path==1 else 3.37,COPPER,GILT,RED,true)
		pop()

func _fan() -> void:
	var color := _choice(Color("15b6ec"),Color("956dfe"),Color("26e9b7"))
	var y := 34.41+rank*1.17
	# Struts bite into a broken ice field above the working compass.
	joint(J.BASE)
	slab(0,1.17,0,27.71,2.34,22.61,4.71,DENIM,ENAMEL)
	for i in 13:
		push(Vector3.ZERO,Vector3(0,i*360./13,0))
		var h := 5.31+float((i*7)%5)*2.31
		box(0,h*.5,10.31,5.17,h,5.91,AZURE,ENAMEL)
		box(-.71,h*.61,11.91,2.77,h*.81,4.17,color,CUT)
		box(-.46,h,11.34,3.17,1.67,4.,ICE,GLAZE)
		box(.41,h+1.31,10.14,2.11,2.31,2.61,MILK,GLAZE)
		if i%2==1:
			strip([Vector3(-2.,1.31,12.),Vector3(.0,h*.47,14.11),Vector3(.91,h*.91,14.47),
				Vector3(.41,h+3.11,14.11)],2.11,2.77,ICE,CUT,.37)
			box(.17,h*.51,15.17,1.31,3.74,1.47,MILK,GLAZE,Vector3(.0,0,-13))
		if i%3==1: _cloud_scroll(Vector3(0,4.17,12.),.83)
		pop()
	joint(J.BODY)
	mask(0,9.17,13.11,14.17,14.17,3.71,3.47,KEEL,FE)
	ring(0,9.17,15.11,6.41,1.31,2.17,GILT,BR,12)
	mask(0,9.17,15.11,11.71,11.71,1.17,2.71,AZURE,CUT)
	for i in 4:
		push(Vector3(0,9.17,15.77),Vector3(0,0,i*90))
		box(0,3.67,0,1.71,1.71,.71,MILK,GLAZE,Vector3(0,0,45))
		pop()
	joint(J.PRISM_LENS,Vector3(0,9.17,16.31))
	for s in SIDES:
		box(s*1.41,9.17+s*1.77,16.31,1.41,5.41,.97,POST if s>0. else MILK,ENAMEL,Vector3(0,0,-39))
	_stud(0,9.17,16.91,2.11)
	joint(J.BODY)
	for s in SIDES:
		var base := Vector3(12.*s,14.41,1.17)
		var top := Vector3(8.*s,y-11.,-.77)
		link(Vector3(12.*s,6.,1.17),base,3.71,4.31,KEEL,FE)
		link(base,top,4.61,4.61,ARMOUR,FE)
		link(base+Vector3.BACK*2.21,top+Vector3.BACK*2.21,1.87,1.27,color,CUT)
		for p in [base,top]:
			mask(p.x,p.y,p.z,5.71,5.71,5.71,1.27,GILT,BR)
			_stud(p.x,p.y,p.z+2.91,3.11,KEEL)
	mask(0,y,-3.,26.,26.,13.31,6.11,KEEL,FE)
	ring(0,y,-2.,13.74,2.71,15.81,MILK,ENAMEL,12)
	for z in SIDES: ring(0,y,-2.+z*7.41,14.14,1.51,1.91,GILT,BR,12)
	ring(0,y,5.64,14.47,2.11,3.11,ALUMINIUM,FE,12)
	# Intake at the rear. A second impeller shares the drive axle, while
	# the protective grille and inspection cap stay fixed to the duct.
	push(Vector3(0,y,-9.73),Vector3(0,180,0))
	ring(0,0,.31,11.43,.81,1.86,ARMOUR,FE,12)
	ring(0,0,.58,9.63,.61,1.48,color,CUT,12)
	joint(J.FAN_BLADE)
	for i in 5:
		push(Vector3.ZERO,Vector3(0,0,i*72))
		box(.87,6.47,.82,2.77,7.31,1.01,AZURE,ENAMEL,Vector3(0,0,-16))
		box(2.23,6.47,1.01,.73,6.83,1.14,color,CUT,Vector3(0,0,-16))
		pop()
	joint(J.BODY)
	for i in 3:box(0,0,2.07,1.14,24.31,1.1,ALUMINIUM,FE,Vector3(0,0,i*60))
	ring(0,0,2.08,6.84,.63,1.21,ALUMINIUM,FE,12)
	mask(0,0,2.31,8.83,8.83,2.34,1.83,MILK,ENAMEL)
	ring(0,0,3.57,3.39,1.21,.91,GILT,BR)
	mask(0,0,3.6,5.7,5.7,.61,1.19,DENIM)
	motif(["x.x.x",".xxx.","xxxxx",".xxx.","x.x.x"],Vector3(0,0,4.08),.81,.53,color,CUT)
	pop()
	# Riveted straps run back across the housing, clear of the rotor.
	for s in SIDES:
		push(Vector3(0,y,0),Vector3(0,0,s*41.))
		box(0,15.31,-2.,2.17,1.31,15.61,ARMOUR,FE)
		for i in 3: box(0,16.11,-6.+4.31*i,1.21,.84,1.31,GILT,BR)
		pop()
	for i in 8:
		push(Vector3(0,y,0),Vector3(0,0,45*i))
		box(0,14.47,5.71,3.71,3.17,4.11,ARMOUR,FE)
		_stud(0,14.47,7.81,2.17)
		box(0,12.41,0,3.31,1.11,6.61,color,CUT)
		pop()
	for s in SIDES:
		push(Vector3(s*14.61,y,-2.),Vector3(0,s*16.,s*13.))
		box(5.17*s,0,0,11.71,2.71,8.41,MILK,ENAMEL)
		for i in 4:
			box(s*(1.34+i*2.71),1.41,1.47 if i%2 else -1.47,2.61,.67,2.91,AZURE,ENAMEL)
		box(10.71*s,.57,0,1.37,3.71,8.64,GILT,BR)
		box(10.71*s,3.11,0,1.71,2.11,2.71,BUTTER,LIT)
		pop()
		if rank>=2:
			push(Vector3(s*14.11,y+4.17,-2.),Vector3(0,s*90.,0))
			ring(0,0,0,3.11,.81,1.47,GILT,BR)
			_star(Vector3(0,0,1.),.77,GILT)
			pop()
	if rank>=2:
		mask(0,y+15.31,-1.41,8.41,4.71,8.71,1.41,MILK,ENAMEL)
		for i in 3: box((i-1)*2.11,y+15.31,3.,1.41,2.11,.91,GEL,CUT)
		for s in SIDES:
			push(Vector3(s*10.11,y+10.11,2.17),Vector3(0,0,-s*38.))
			box(0,2.74,0,4.31,5.77,5.14,ARMOUR,FE)
			box(0,4.71,0,4.74,1.24,5.47,GILT,BR)
			_gem(Vector3(0,6.91,0),2.11,color)
			pop()
	if rank>=3:
		box(0,y+20.17,-2.,1.31,6.37,1.41,KEEL,FE)
		_gem(Vector3(0,y+23.,-2.),1.94,BUTTER)
		for i in 5:
			box(4.67+i*1.77,y+19.17-i*.27,-3.,1.87,2.71-i*.21,1.71,MILK if i%2 else AZURE)
		box(3.77,y+17.71,-3.,.91,6.11,.91,GILT,BR)
	# Streamers twist in opposite directions around the outer rim.
	for s in SIDES:
		for j in mini(3,rank):
			var sweep:Array[Vector3]=[]
			for i in 8:
				var angle:float=s*(.14*i+.47+1.31*j)
				var radius:=15.14+sin(.41*i)*(2.41+j*.71)
				sweep.append(Vector3(sin(angle)*radius,y+cos(angle)*radius,-5.71+i*2.41))
			strip(sweep,2.37,2.11,MILK if j==0 else ICE,GLAZE,.27)
			_gem(sweep[-1],1.39,color)
		if rank>=2:
			link(Vector3(s*14.11,y,-1.41),Vector3(s*18.31,y-3.71,-2.41),2.51,4.61,ARMOUR,FE)
			push(Vector3(s*17.41,y-1.91,-2.41),Vector3(0,0,s*17))
			for j in range(2+mini(3,rank)):
				box(s*2.71*j,-2.14,-1.41,2.91,1.67,9.71-j,AZURE,ENAMEL)
				box(s*2.71*j,-2.14,3.41-j*.5,2.91,1.71,1.14,GILT,BR)
			pop()
	# Five curved, tapering vanes sweep air across the nose of the housing.
	joint(J.FAN_BLADE,Vector3(0,y,4.))
	for i in 5:
		push(Vector3(0,y,4.),Vector3(0,0,72*i))
		for j in 5:
			var x := 1.31-.24*j*j
			var width := 4.71-.41*j
			var angle := Vector3(0,19.,11.*j)
			box(x,4.11+j*1.87,0,width,2.71,3.71,color.lerp(MILK,j*.21),GLAZE,angle)
			box(x-1.41,4.11+j*1.87,1.14,1.26,2.81,2.14,ICE,GLAZE,angle)
		pop()
	ring(0,y,7.11,3.61,1.44,3.11,GILT,BR)
	mask(0,y,7.71,6.41,6.41,3.11,1.71,ARMOUR,FE)
	mask(0,y,9.14,4.11,4.11,1.41,1.11,color,CUT)
	box(0,y,9.91,1.71,1.71,.84,ICE,LIT,Vector3(0,0,45))
	tip(Vector3(0,y,10.41))
	if path==1:
		for i in 6:
			push(Vector3(0,y,2.),Vector3(0,0,i*60))
			strip([Vector3(-2.,16.,0),Vector3(3.,18.,0),Vector3(10.,15.,0),Vector3(13.,12.,0)],
				1.91,1.81,ICE,GLAZE,.46)
			pop()
	if path==2:
		for s in SIDES:
			push(Vector3(16.41*s,y,-3.41))
			joint(J.FAN_BLADE)
			ring(0,0,0,5.41,1.47,6.11,ARMOUR,FE)
			for i in 4:
				push(Vector3.ZERO,Vector3(0,0,90*i))
				box(.37,2.64,2.14,2.11,3.71,2.41,MINT,CUT,Vector3(0,0,19))
				pop()
			_stud(0,0,3.44,2.71)
			pop()
func _weathercock() -> void:
	var paint := _choice(POST,Color("9f45dd"),Color("0cb692"))
	var spark := _choice(GEL,Color("ce80ff"),LEMON)
	var h := 46. + rank*1.09
	joint(J.BASE)
	slab(0,1.11,0,20.71,2.22,19.81,4.67,KEEL,FE)
	slab(0,7.34,0,17.47,12.71,17.47,3.44,ARMOUR,FE)
	slab(0,13.41,0,18.11,2.37,18.11,3.51,KEEL,FE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.,0))
		box(0,8.,8.71,4.91,9.,.81,KEEL,FE)
		box(0,8.,9.17,2.17,6.81,.69,spark,CUT)
		box(0,11.61,9.41,2.21,2.21,.79,GILT,BR,Vector3(0,0,45))
		box(5.17,8.,7.91,2.31,12.71,2.87,KEEL,ENAMEL)
		box(5.21,10.57,8.81,2.84,1.14,3.21,GILT,BR)
		box(5.21,7.41,9.74,2.37,5.61,.74,paint)
		box(5.21,5.11,9.76,1.81,1.81,.87,GILT,BR,Vector3(0,0,45))
		_cloud_scroll(Vector3(-3.71,3.17,10.47),.87 if i%2 else 1.17)
		pop()
	for i in 5:
		var w := 22.31-i*3.34
		slab(0,15.41+i*1.67,0,w,1.89,w,1.91,DENIM if i%2 else KEEL,ENAMEL)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.,0))
		link(Vector3(2.4,22.31,2.4),Vector3(9.71,15.71,9.71),1.67,1.31,GILT,BR)
		mask(0,17.41,9.,6.11,6.31,4.61,1.66,KEEL,FE)
		box(0,17.41,11.34,3.41,3.91,.91,BUTTER,LIT)
		box(0,17.47,11.89,.57,4.27,.47,WOOD)
		box(0,17.91,11.89,3.81,.67,.51,WOOD)
		for s in SIDES:
			box(s*1.87,20.31,9.61,5.21,1.41,5.64,AZURE,ENAMEL,Vector3(0,0,-s*38.))
		pop()
	joint(J.BODY)
	slab(0,23.,0,8.,2.61,8.,2.11,GILT,BR)
	box(0,25.,0,4.,6.,4.,KEEL,FE)
	box(0,h+.41,0,3.,18.71,3.,KEEL,FE)
	for y in [26.71,h-6.,h+5.]:
		slab(0,y,0,5.84,1.74,5.84,1.31,GILT,BR)
	_storm_glass(Vector3(0,(h+19.)*.5,0),spark)
	if rank>=2: _windsock(Vector3(-13.,28.41,0),paint)
	if rank>=3:
		for s in SIDES:
			joint(J.BODY)
			push(Vector3(0,25.11,0),Vector3(0,45.+s*90.,0))
			box(0,0,5.61,1.46,1.47,11.31,GILT,BR)
			box(0,1.67,11.31,2.21,5.91,2.21,KEEL,FE)
			for i in 3: box(0,1.31+1.41*i,11.31,3.34,.91,3.34,spark,CUT)
			if path==2:
				box(0,11.77,11.31,1.41,16.46,1.41,GILT,BR)
				for i in 3: box(0,12.41+i*2.44,11.31,3.81,1.17,3.81,paint,ENAMEL)
				_gem(Vector3(0,20.,11.31),2.31,spark)
			pop()
	_eagle_vane(h,paint,spark)
	push(Vector3(0,h+9.,0))
	joint(J.ANEMOMETER)
	for i in (6 if path==1 else 3):
		push(Vector3.ZERO,Vector3(0,i*(60. if path==1 else 120.),0))
		box(0,0,3.41,.87,.91,7.17,GILT,BR)
		mask(0,0,6.71,3.11,3.11,2.71,.61,GILT,BR)
		box(1.51,0,6.71,.61,1.84,1.87,WOOD)
		if path==1: box(0,1.74,7.41,1.44,4.17,2.61,paint,ENAMEL,Vector3(-17,0,0))
		pop()
	box(0,1.74,0,1.61,5.14,1.61,GILT,BR)
	_gem(Vector3(0,3.64,0),1.91,spark)
	pop()

func _cloud_scroll(p: Vector3, scale: float) -> void:
	push(p)
	mask(0,0,0,9.*scale,6.44*scale,4.11*scale,1.87*scale,MILK,GLAZE)
	mask(4.61*scale,-1.26*scale,-.17,6.*scale,3.91*scale,3.61*scale,1.21*scale,ICE,GLAZE)
	motif(["..xxx.","xx...x","x.xx.x","x..xx.","xxxx.."],Vector3(0,0,2.17*scale),1.07*scale,.91*scale,ALUMINIUM,GLAZE)
	pop()

func _storm_glass(at: Vector3, spark: Color) -> void:
	push(at)
	joint(J.STORM_CLOUD)
	for i in 5:
		var x := (i-2)*2.21
		mask(x,3.51-absf(x)*.39,0,4.41,4.11,5.67,1.11,ARMOUR if i%2 else ALUMINIUM,GLAZE)
		box(x,.94-absf(x)*.21,0,3.71,1.89,5.44,KEEL,FE)
	for s in SIDES:
		strip([Vector3(s*1.71,.71,1.),Vector3(s*3.91,-2.,1.),Vector3(s*.94,-2.31,1.),
			Vector3(s*2.17,-5.31,1.)],1.14,1.17,spark,CORE,.57)
	for i in 2:
		joint(J.STAMEN if i==0 else J.TURNTABLE)
		push(Vector3.ZERO,Vector3(24 if i==0 else 72,0,0))
		ring(0,0,0,7.67+i,1.06,1.23,GILT,BR,12)
		for s in SIDES:
			box((7.67+i)*s,0,0,2.27,2.61,2.61,KEEL,FE)
			_stud((7.67+i)*s,0,1.41,1.67,spark)
		pop()
	pop()

func _windsock(p: Vector3, paint: Color) -> void:
	push(p)
	joint(J.BODY)
	box(6.71,-3.21,0,13.71,1.36,1.31,GILT,BR)
	box(0,.87,0,1.04,9.71,1.11,GILT,BR)
	_stud(0,5.41,0,1.87)
	joint(J.PENDULUM,Vector3(0,4.11,0))
	for i in 5:
		var w := 5.31-i*.77
		box(-1.21-i*2.11,4.37-.11*i*i,0,2.19,w,w,paint if i%2==0 else MILK)
	pop()

func _eagle_vane(h: float, paint: Color, spark: Color) -> void:
	push(Vector3(0,h,0))
	joint(J.THUNDER_VANE)
	box(0,0,0,1.31,1.47,38.,GILT,BR)
	for s in SIDES:
		for i in 2:
			mask(0,0,s*(3.14+1.91*i),4.77,4.77,1.21,.91,spark,CUT)
		# Split tail ribbons sweep aft from the exposed copper ring.
		push(Vector3(0,0,-11.),Vector3(0,90*s,0))
		if s>0.: ring(0,0,0,3.71,1.03,1.31,GILT,BR)
		for i in 2:
			var y: float = s*(1.44+2.14*i)
			strip([Vector3(2.71*s,y,0),Vector3(6.41*s,y*1.31,0),Vector3(9.71*s,y*1.19-1.,0),
				Vector3(12.41*s,y-3.17,0)],1.31,1.47,AZURE,ENAMEL,.69)
			box(6.41*s,y*1.31,0,1.67,1.77,1.97,GILT,BR)
			link(Vector3(9.71*s,y*1.19-1.,0),Vector3(13.71*s,y-4.11,0),1.47,1.71,paint)
		pop()
	# Layered flight feathers, a hooded eye and a hooked golden beak.
	box(0,3.11,10.,3.61,6.47,5.14,paint,ENAMEL)
	box(0,6.41,11.31,4.11,4.11,5.91,paint,ENAMEL)
	box(0,8.17,9.3,3.67,1.47,7.61,paint,ENAMEL)
	box(0,6.97,14.47,2.77,1.74,3.11,BUTTER,BR)
	box(0,6.11,15.91,1.84,1.64,1.31,GILT,BR)
	for s in SIDES:
		# Fan of flight feathers, pinned to the weather vane itself.
		for j in range(3+mini(rank,3)):
			var a:=Vector3(s*1.41,5.11,9.41-j*1.27)
			var b:=a+Vector3(s*(6.11+rank*1.77-j*.87),3.91-j*.81,-6.31)
			link(a,b,2.21,1.41,paint if j%2==0 else RUBY,ENAMEL)
			link(b,b+Vector3(s*1.94,.91,-2.74),1.47,1.21,GILT,BR)
		box(s*2.14,6.67,12.14,.81,1.61,3.41,KEEL,FE,Vector3(14,0,0))
		box(s*2.51,6.71,12.14,.81,.91,2.47,spark,LIT,Vector3(14,0,0))
		for i in 3:
			var length := 8.11-i*1.71
			box(s*(1.94+.31*i),3.77-i*1.17,7.11+i*.61,1.34,1.44,length,paint if i!=1 else RUBY,ENAMEL,Vector3(21,0,0))
		box(s*2.31,4.51,7.14,1.71,.83,9.61,GILT,BR,Vector3(21,0,0))
		box(0,-2.16,8.4+s*1.71,2.77,5.51,2.77,paint,ENAMEL,Vector3(27,0,0))
	for i in 4:
		var w := 7.31-1.97*i
		box(0,0,16.91+i*1.74,w*.64,w,1.87,GILT,BR)
	box(0,0,19.71,2.91,2.74,6.37,spark,LIT)
	tip(Vector3(0,0,22.91))
	pop()

func _whale() -> void:
	var blue := _choice(Color("154ca9"),Color("145798"),Color("27398e"))
	var enamel := _choice(AQUA,Color("4ec8e6"),Color("3b9ada"))
	var stripe := POST if path!=2 else AZURE
	var ray := _choice(BUTTER,LEMON,SKY)
	_cloud_bank(8.41)
	joint(J.HULL)
	# Continuous stations keep the white keel and crown on a single waterline.
	var stations: Array[Vector3] = [
		Vector3(-16.41,27,5.71),Vector3(-12.11,25.27,9.47),Vector3(-6.74,24.54,13.31),
		Vector3(-1,24.16,15.17),Vector3(5,24.07,15.31),Vector3(10.47,24,13.81),
		Vector3(14.14,24.13,11.31),Vector3(16.71,24.17,7.41)]
	for i in range(1,stations.size()):
		var a:=stations[i-1]
		var b:=stations[i]
		for k in 16:
			var theta:=TAU*k/16.
			var phi:=TAU*(k+1)/16.
			var low:=Vector3(cos(theta),.93*sin(theta),0)
			var high:=Vector3(cos(phi),.93*sin(phi),0)
			var bow:=Vector3(0,a.y,a.x)
			var stern:=Vector3(0,b.y,b.x)
			var paint:=blue if k<8 else MILK
			if k in [0,7] and i<6: paint=enamel
			panel(bow+a.z*low,bow+a.z*high,stern+b.z*high,stern+b.z*low,
				.94,paint,ENAMEL if k<8 else GLAZE)
	mask(0,27.,15.11,15.77,8.47,3.44,2.17,blue,ENAMEL)
	mask(0,21.41,15.37,15.27,7.77,3.36,2.24,MILK,GLAZE)
	mask(0,26.47,-16.,10.91,9.71,2.13,2.71,blue,ENAMEL)
	# The corners of the smile and the bright cheeks stay with the hull.
	inlay([Vector3(-1.91,20.47,1.91),Vector3(-3.17,21.47,3.17),Vector3(-3.64,22.51,3.64)],17.21,.94,SOOT,0)
	inlay([Vector3(-1.67,20.59,1.67),Vector3(-2.47,21.23,2.47),Vector3(-1.07,21.57,1.07)],17.74,.24,RUBY,0)
	for s in SIDES:
		joint(J.HULL)
		box(s*3.14,22.41,16.87,1.44,1.66,1.27,SOOT)
		box(s*3.77,23.11,16.67,.84,1.11,.84,SOOT)
		push(Vector3(7.41*s,25.71,14.14),Vector3(0,31.*s,0))
		mask(0,.91,.31,7.31,8.31,4.14,1.44,blue,ENAMEL)
		mask(2.14*s,-2.51,2.41,3.81,2.47,1.41,.71,BLUSH,GLAZE)
		joint(J.HULL_BLINK)
		_bead_eye(0,.41,2.71,5.31,KEEL)
		pop()
		joint(J.HULL)
		for i in 3:
			box(s*(11.77+i*1.41),30.-i*1.47,8.-i*3.17,1.71,4.41,3.24,blue,ENAMEL)
		push(Vector3(14.61*s,26.,-2.41),Vector3(0,s*90.,0))
		ring(0,1.81,.47,3.17,.61,.91,GILT,BR,10)
		mask(0,1.81,.31,6.47,6.47,1.17,1.41,blue,ENAMEL)
		_star(Vector3(0,1.81,1.11),.71,GILT)
		pop()
		# Gold-edged paddle fins and a working propeller at the shoulder.
		joint(J.AIRFOIL,Vector3(s*12.71,22.11,4.71))
		push(Vector3(s*12.71,22.11,4.71),Vector3(0,14.*s,-28.*s))
		var span:=9.+rank*1.27
		for i in 3:
			var a:=Vector3(s*.41,i*.19,3.41-3.23*i)
			var mid:=Vector3(s*span*.59,-1.31+i*.41,.41-3.06*i)
			var b:=Vector3(s*(span-1.21*i),-1.91+i*.74,-5.73-1.71*i)
			plume([a,mid,b],[Vector2(2.74,3.86),Vector2(2.37,3.47),Vector2(.97,.76)],
				[GILT if i==0 else enamel, BUTTER if i==0 else blue],ENAMEL)
		pop()
		joint(J.HULL)
		mask(13.71*s,22.51,4.71,5.74,5.71,7.1,1.31,KEEL,FE)
		ring(13.71*s,22.51,7.31,2.71,1.17,2.11,GILT,BR)
		push(Vector3(s*13.71,22.51,9.14))
		joint(J.NACELLE)
		for i in 3:
			push(Vector3.ZERO,Vector3(0,0,i*120))
			mask(.41,2.31,0,1.87,3.31,1.41,.61,BUTTER,BR)
			pop()
		_stud(0,0,.41,2.17)
		pop()
		if path==2:
			_wing(s,Vector3(s*13.47,26.61,-5.31),12.11,blue)
			_turbine(Vector3(15.17*s,23.14,-6.47),2.17,blue,BUTTER)
	# Forked flukes ripple around a shared rudder pin.
	joint(J.RUDDER,Vector3(0,27.,-14.41))
	plume([Vector3(0,27,-13),Vector3(0,30,-18.41),Vector3(0,36,-21),Vector3(0,40,-21.71)],
		[Vector2(9.87,8.61),Vector2(7.31,6.17),Vector2(5.41,5.31),Vector2(6.81,4.11)],
		[blue,blue,enamel],ENAMEL)
	for s in SIDES:
		var a:=Vector3(0,39.31,-21.71)
		var b:=Vector3(5.41*s,41.47,-22.31)
		var c:=Vector3(10.61*s,44.61,-22.91)
		var d:=Vector3(14.41*s,51.31,-23.51)
		plume([a,b,c,d],[Vector2(4.41,4.71),Vector2(9.31,5.11),Vector2(8.76,4.21),
			Vector2(.54,1.37)],[blue,blue,enamel],ENAMEL)
		strip([a+Vector3(0,2.01,0),b+Vector3(-s*1.61,4.11,0),
			c+Vector3(-s*3.11,3.24,0),d],1.17,4.54,GILT,BR,.47)
		strip([a+Vector3(0,1.11,0),b+Vector3(-s*1.41,2.91,0),
			c+Vector3(-s*2.31,2.31,0),d],2.31,5.27,enamel,ENAMEL,.57)
	joint(J.HULL)
	for s in SIDES:
		# Ribbed baleen under the smile and a bell hung below each fin.
		for i in 3:
			var theta:=-PI*.5+.157+.317*i
			var seam:Array[Vector3]=[]
			for j in range(1,8):
				var section:=stations[j]
				seam.append(Vector3(s*cos(theta)*(section.z+.27),section.y+.93*sin(theta)*(section.z+.27),section.x))
			strip(seam,.44,.51,Color("dfc4a5"),GLAZE,.93)
		if rank>=2:
			link(Vector3(s*13.11,20.,3.41),Vector3(s*14.71,14.,2.61),.77,.74,GILT,BR)
			mask(s*14.71,13.71,2.61,3.61,3.47,3.47,.97,GILT,BR)
			box(s*14.71,12.41,2.61,4.71,.91,4.71,BUTTER,BR)
		strip([Vector3(13.*s,21.,2.),Vector3(10.*s,16.,7.),Vector3(6.*s,14.,10.),
			Vector3(0,13.14,10.77)],1.41,1.41,GILT,BR)
	joint(J.CETUS_BELL,Vector3(0,13.47,10.71))
	push(Vector3(0,12.14,10.71))
	casing(-2.71,-1.31,2.41,1.64,.83,GILT,BR,8)
	casing(-1.34,.91,1.67,1.23,.73,BUTTER,BR,8)
	box(0,-1.14,0,1.13,4.71,1.14,GILT,BR)
	pop()
	joint(J.HULL)
	if path==2:
		for s in SIDES:
			plume([Vector3(0,15.11,13.41),Vector3(8.31*s,16.31,11.71),Vector3(14.71*s,18.,3.41),
				Vector3(19.41*s,17.14,-4.),Vector3(22.71*s,19.17,-12.),Vector3(25.71*s,17.41,-18.41)],
				[Vector2(2.61,3.47),Vector2(2.77,3.71),Vector2(1.77,3.41),Vector2(1.41,3.47),
				Vector2(1.47,4.31),Vector2(.91,3.67)],[POST,POST,RUBY,POST,POST],ENAMEL,Vector3.UP)
		_star(Vector3(0,15.17,13.41),.87,GILT)
	_optics(blue,ray)
	if path==2: _escorts(blue,enamel)
	_bridge(blue,stripe,ray)

func _escorts(blue: Color, enamel: Color) -> void:
	for s in SIDES:
		push(Vector3(20.91*s,12.71,10.41),Vector3(-5,-9*s,0))
		joint(J.CALF)
		mask(0,0,0,10.71,7.11,11.61,2.17,blue,ENAMEL)
		mask(0,-2.,0,10.17,4.71,11.77,1.11,MILK,GLAZE)
		for t in SIDES:
			box(3.14*t,.47,5.81,1.11,1.31,.71,SOOT)
			box(5.14*t,-1.71,.67,3.41,1.11,3.17,enamel,ENAMEL,Vector3(0,0,-t*17))
			box(1.77*t,3.11,-5.71,4.11,2.77,1.47,enamel,ENAMEL,Vector3(0,0,t*24))
		mask(0,2.11,6.11,3.17,3.17,1.61,.77,GILT,BR)
		box(0,2.11,7.17,1.77,1.77,.91,BUTTER,LIT)
		tip(Vector3(0,2.11,7.71))
		pop()

func _optics(blue: Color, ray: Color) -> void:
	push(Vector3(0,32.41,15.14))
	joint(J.HULL)
	mask(0,1.,-2.21,13.,11.,10.,2.61,KEEL,FE)
	ring(0,0,1.63,5.67,1.84,4.31,GILT,BR,12)
	ring(0,0,3.17,4.83,1.41,2.61,ARMOUR,FE,12)
	mask(0,0,3.14,8.14,8.14,2.17,1.94,blue,CUT)
	mask(0,0,4.41,6.21,6.21,1.57,1.41,ray,CUT)
	box(0,0,5.17,3.21,3.21,.77,ICE,CORE,Vector3(0,0,45))
	tip(Vector3(0,0,5.61))
	joint(J.NACELLE)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,i*45))
		box(.0,4.31,4.27,3.17,1.37,1.11,KEEL,FE,Vector3(0,0,23))
		box(.0,4.41,4.91,2.71,.83,.79,ray if i%2==0 else GILT,BR,Vector3(0,0,23))
		pop()
	for s in SIDES:
		joint(J.OPTIC_HATCH,Vector3(s*6.61,3.41,1.31))
		mask(s*6.14,.17,5.64,2.81,10.37,2.11,1.14,blue,ENAMEL)
		box(s*5.17,.17,6.81,1.11,8.61,.97,GILT,BR)
		for i in 3:
			box(s*6.31,2.71-2.41*i,6.83,2.41,1.37,1.11,KEEL,FE)
			box(s*6.31,2.71-2.41*i,7.44,1.63,.67,.67,ray,EYE)
		link(Vector3(s*6.61,3.41,1.31),Vector3(s*6.61,2.41,5.11),1.71,1.66,ALUMINIUM,FE)
		if rank>=3: box(s*6.61,-2.71,5.41,2.13,4.91,3.41,MILK,ENAMEL)
		if path==1:
			ring(s*6.17,.41,8.31,2.14,.97,2.31,GILT,BR)
			mask(s*6.17,.41,8.11,3.11,3.11,1.36,.73,ray,CUT)
	pop()

func _bridge(blue: Color, stripe: Color, ray: Color) -> void:
	joint(J.HULL)
	slab(0,36.91,-2.,17.41,2.17,16.11,3.31,KEEL,FE)
	slab(0,38.17,-2.,17.74,1.04,16.74,3.41,GILT,BR)
	push(Vector3(0,38.47,-4))
	for i in 4:
		casing(2.41*i,2.41*(i+1),4.61-i*.31,4.3-i*.31,1.31,stripe if i%2==0 else MILK,ENAMEL,8)
		if i>0:
			mask(0,2.41*i+.81,4.53-i*.31,1.87,2.07,.81,.43,KEEL)
			box(0,2.41*i+.91,4.94-i*.31,.87,1.11,.24,ray,LIT)
	casing(8.77,9.91,4.01,5.31,1.17,KEEL,FE)
	casing(9.91,10.63,5.46,5.46,2.47,GILT,BR)
	slab(0,12.41,0,7.14,4.11,7.14,2.11,ray,LIT)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		box(0,12.31,3.71,.76,4.27,.76,COPPER,BR)
		box(0,11.47,5.16,.53,2.11,.51,GILT,BR)
		pop()
	casing(12.21,12.64,5.41,5.41,.47,GILT,BR,8)
	casing(14.31,15.01,5.31,5.31,2.47,stripe,ENAMEL)
	casing(15.,18.41,5.17,1.11,.91,stripe,ENAMEL)
	box(0,18.47,0,2.14,1.31,2.14,GILT,BR)
	pop()
	if rank>=2:
		box(0,58.31,-4.,.81,7.,.91,GILT,BR)
		joint(J.CETUS_FLAG,Vector3(0,59.47,-4))
		for k in 6:
			box(.81+k*1.47,59.71-.23*k,-4.,1.57,4.41-.34*k,.81,stripe,ENAMEL)
		joint(J.HULL)
		mask(-4.,41.,3.,7.17,5.17,6.11,1.21,WOOD)
		box(-4.,41.,6.14,4.91,3.11,.81,BUTTER,LIT)
		box(-4.,41.,6.67,.61,3.41,.41,COPPER,BR)
		for s in SIDES: box(-4.+s*2.,44.,3.,5.61,1.67,7.11,AQUA,ENAMEL,Vector3(0,0,-s*34))
		mask(5.17,41.17,3.,4.71,5.71,5.31,1.11,POST,ENAMEL)
		_mail(Vector3(5.17,41.,5.71),3.91)
	if rank>=3:
		for s in SIDES:
			strip([Vector3(-5.71,39.,.31),Vector3(-9.,46.,.31),
				Vector3(-11.41+s*1.71,51.71,1.71),Vector3(-14.31+s*5.41,49.71,3.67)],
				2.41,2.11,GEL,CUT,.54)
			box(-14.31+s*5.41,49.71,3.67,2.71,2.31,2.37,ICE,GLAZE)
			box(-15.31+s*5.41,46.47,3.67,1.31,1.91,1.47,GEL,CUT)
			strip([Vector3(5.71,39.,3.31),Vector3(8.71,44.,5.41),
				Vector3(10.77+s*1.77,47.,7.11),Vector3(10.91+s*4.,46.31,7.47)],1.84,1.74,GEL,CUT,.67)
			box(10.91+s*4.,46.31,7.47,2.11,2.14,2.17,ICE,GLAZE)
		for j in 4:
			for s in SIDES:
				var bead:=Vector3(-11.41+s*(1.47+.33*j),51.37,1.77+.64*j)
				joint(J.CETUS_SPRAY,bead)
				mask(bead.x,bead.y,bead.z,1.41,2.11,1.47,.41,ICE,CUT)
		joint(J.HULL)
	if path==1:
		for s in SIDES:
			push(Vector3(8.71*s,41.,-4.),Vector3(-17.,17*s,0))
			box(0,-1.47,0,3.41,6.11,3.41,blue,ENAMEL)
			mask(0,1.47,0,4.71,4.71,8.77,1.14,KEEL,FE)
			ring(0,1.47,4.31,2.47,.97,1.91,GILT,BR)
			box(0,1.47,4.91,3.41,3.41,1.11,ray,LIT)
			pop()

# The lock, page edges and spine all belong to the stationary pile of books.
func _grimoire(at: Vector3, turn: float, leather: Color, w: float, d: float) -> void:
	push(at,Vector3(0,turn,0))
	box(0,0,0,w-.71,4.81,d-.81,BONE)
	for s in SIDES:
		box(0,s*2.74,0,w+.71,1.14,d+.91,leather)
		box(0,s*.86,0,w-.47,.47,d-.71,COPPER,BR)
		for z in SIDES:
			box(s*(w*.5-1.31),z*2.71,d*.5,3.71,1.39,1.71,GILT,BR)
			box(s*w*.5,z*2.71,d*.5-1.31,1.31,1.44,3.84,GILT,BR)
	# Gilded fore-edge, folded bookmark and the back edge of the clasps.
	for s in SIDES:
		for k in SIDES:
			box(s*(w*.5-1.56),k*2.71,-d*.5,3.61,1.41,1.53,GILT,BR)
		box(s*w*.31,0,-d*.5,1.27,6.31,1.11,leather)
		box(s*w*.31,0,-d*.5-.64,.83,2.43,.51,GILT,BR)
	box(1.26,.14,-d*.5-.71,3.44,5.57,.81,POST,ENAMEL)
	box(1.26,-1.12,-d*.5-1.17,1.56,1.56,.37,GILT,BR,Vector3(0,0,45))
	box(0,0,d*.5,w,5.61,2.71,leather)
	for s in SIDES:
		for x in [w*.24,w*.44]:
			box(x*s,0,d*.5,1.67,6.77,3.13,GILT,BR)
		_stud(s*w*.34,.11,d*.5+1.41,1.71)
	box(0,0,d*.5+1.61,4.71,5.44,1.47,GILT,BR)
	box(0,.57,d*.5+2.44,1.37,1.37,.46,SOOT,FE,Vector3(0,0,45))
	box(0,-.41,d*.5+2.43,.84,1.64,.47,SOOT,FE)
	box(-w*.5-.17,-.74,-1.71,1.11,4.97,3.37,POST)
	box(-w*.5-.41,-3.11,-1.71,1.06,.77,3.51,GILT,BR)
	pop()

func _inkwell() -> void:
	var ink := _choice(Color("5517b5"),Color("046e8c"),Color("942158"))
	var lustre := _choice(Color("2884dc"),MINT,Color("f279b1"))
	joint(J.BASE)
	_grimoire(Vector3(0,3.31,0),31.,KEEL,30.,21.)
	_grimoire(Vector3(.77,9.81,.66),13.,Color("77152b"),28.,19.)
	joint(J.BODY)
	slab(0,15.31,0,20.67,2.74,20.67,5.44,KEEL,FE)
	slab(0,20.77,0,20.71,9.71,20.71,5.14,ink,Finish.DISTILLATE)
	for y in [16.41,24.41]:
		slab(0,y,0,21.47,1.41,21.47,5.34,GILT,BR)
	slab(0,25.91,0,17.47,2.41,17.47,4.51,ink,Finish.DISTILLATE)
	slab(0,27.57,0,13.,1.81,13.,3.31,KEEL,FE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,i*90.+45.,0))
		box(0,20.31,10.66,1.64,8.17,2.41,GILT,BR)
		box(0,24.34,10.77,2.71,2.31,2.64,BUTTER,BR)
		link(Vector3(0,24.64,10.84),Vector3(0,27.57,6.64),1.37,1.64,GILT,BR)
		for s in SIDES:
			box(s*1.26,14.97,10.91,1.41,3.51,3.64,GILT,BR,Vector3(-29,0,0))
			box(s*1.26,13.93,12.34,1.36,1.41,1.71,BUTTER,BR)
		pop()
	for i in 2: slab(0,28.41+2.11*i,0,14.,1.27,14.,3.41,GILT,BR)
	slab(0,29.51,0,13.71,1.87,13.71,3.31,COPPER,BR)
	slab(0,31.17,0,10.64,1.16,10.64,2.61,ink,CUT)
	for s in SIDES:
		box(s*1.44,16.74,11.21,2.51,6.64,1.41,POST,ENAMEL,Vector3(0,0,s*14))
		box(s*2.11,14.01,11.27,2.64,.97,1.51,GILT,BR,Vector3(0,0,s*14))
	mask(0,21.,11.27,8.11,8.11,2.41,2.,RUBY,ENAMEL)
	ring(0,21.,12.54,3.74,.94,.91,POST,ENAMEL)
	motif(["..x..","x.x.x",".xxx.","x.x.x","..x.."],Vector3(0,21.,12.81),.91,.64,GILT,BR)
	push(Vector3(0,20.34,-10.51),Vector3(0,180,0))
	mask(0,0,0,10.11,6.87,1.06,.96,GILT,BR)
	mask(0,0,.47,9.14,5.97,.84,.77,KEEL,ENAMEL)
	_mail(Vector3(0,0,1.01),7.51)
	pop()
	# Articulated ferrule holds the pen clear of the ink.
	strip([Vector3(0,31.,0),Vector3(1.47,34.,0),Vector3(6.,35.41,0),
		Vector3(6.67,39.,0),Vector3(3.74,41.,0),Vector3(-4.,39.,0)],1.47,1.61,GILT,BR)
	_stud(5.74,35.67,.71,2.47)
	_sky_quill(Vector3(-4.11,39.11,1.),-1.,1.,ink,lustre)
	_scroll(Vector3(14.47,31.41,-4.),1.,12.)
	joint(J.BODY)
	# Suspended droplets describe the nib's curve.
	for j in range(2+mini(rank,3)):
		var p:=Vector3(-12.11-j*1.71,34.11+j*2.41,5.17-j*1.71)
		joint(J.FIREFLY,p)
		box(p.x,p.y,p.z,1.91,2.47,1.71,ink,CUT,Vector3(0,0,31))
		box(p.x-.41,p.y+.77,p.z+.81,.71,.71,.71,lustre,LIT)
	if rank>=2: _sky_quill(Vector3(1.17,36.,-2.71),1.,.69,ink,lustre)
	if rank>=3: _scroll(Vector3(-15.,28.71,-5.),-1.,-11.)
	if path==1:
		joint(J.TURNTABLE,Vector3(0,30.,0))
		for side in SIDES:
			push(Vector3(0,30.,0),Vector3(74.,0,side*25.))
			ring(0,0,0,16.31,.81,1.07,GILT,BR,12)
			for s in SIDES: _gem(Vector3(s*16.31,0,0),2.11,MINT)
			pop()
	if path==2:
		for i in 3:
			push(Vector3(0,32.,0),Vector3(0,120*i,0))
			joint(J.TURNTABLE)
			push(Vector3(0,1.11,16.),Vector3(-17,0,11))
			mask(0,0,0,7.44,8.67,1.11,.86,BONE,GLAZE)
			box(0,2.47,.67,5.41,.96,.47,RUBY)
			for j in 3: box(0,.66-j*1.41,.67,4.41-j*.77,.57,.51,ink)
			_stud(1.17,-2.14,1.11,2.51,POST)
			pop()
			pop()

func _sky_quill(at: Vector3, s: float, r: float, ink: Color, lustre: Color) -> void:
	push(at,Vector3(-13.,-19.,41.*s))
	joint(J.INK_QUILL)
	# A split gold nib, ink vent and setting for the blue cabochon.
	for i in 4:
		var w := (6.36-1.61*i)*r
		box(0,-(4.26+1.91*i)*r,0,w,2.16*r,1.94*r,GILT,BR)
		box(0,-(4.26+1.91*i)*r,1.04*r,.64*r,2.16*r,.36*r,ink)
	box(0,-5.67*r,1.21*r,1.71*r,1.71*r,.61*r,KEEL,FE,Vector3(0,0,45))
	mask(0,0,0,6.17*r,7.31*r,3.87*r,1.67*r,GILT,BR)
	for side in SIDES: box(0,side*2.71*r,0,7.41*r,1.26*r,4.14*r,BUTTER,BR)
	_gem(Vector3(0,.11,1.91*r),2.14*r,GEL)
	# The split vanes turn from violet to peacock blue near the shaft.
	for i in 11:
		var t := i/10.
		var x := -s*4.17*t*t*t
		var y := 4.41+i*2.41
		var width := 1.77+sin(t*PI)*6.31
		for side in SIDES:
			var w: float = width*(1.17 if side*s<0. else .83)
			var tip := Vector3(x+side*w,y+1.47+3.11*sin(t*PI),-.91)*r
			var root := Vector3(x,y,0)*r
			link(root,tip,1.74*r,2.61*r,KEEL,ENAMEL)
			if i%2==0:
				strip([tip,tip+Vector3(0,1.61,-.47)*r,tip+Vector3(-side*1.11,2.47,-.71)*r],
					1.31*r,1.17*r,lustre,CUT,.44)
			var barb := root.lerp(tip,.57)
			link(barb,tip,2.27*r,2.34*r,ink if i%3 else lustre,CUT)
			link(root+Vector3.BACK*.91*r,barb+Vector3.BACK*.91*r,.97*r,1.91*r,
				lustre if (i+int(side))%4 else ink,CUT)
		box(x*r,y*r,1.03*r,1.21*r,3.11*r,1.31*r,GILT if i%3==0 else ARMOUR,BR,Vector3(0,0,s*21*t*t))
	box(-s*5.71*r,29.51*r,0,3.71*r,1.91*r,1.47*r,ink,CUT)
	var nib := Vector3(0,-11.17*r,0)
	tip(nib)
	for i in 3:
		var drop := nib+Vector3((i-1)*1.41,-i*1.11,1.71*i)
		joint(J.INK_DROP,drop)
		_gem(drop,(1.36-i*.26)*r,ink)
	pop()

func _scroll(at: Vector3, s: float, turn: float) -> void:
	push(at,Vector3(-11.,turn,s*11.))
	joint(J.FOLIO)
	box(0,0,0,10.41,2.67,2.91,BONE,GLAZE)
	for side in SIDES:
		box(side*5.61,0,0,1.47,3.31,3.31,GILT,BR)
		box(side*6.47,0,0,1.41,1.61,1.61,COPPER,BR)
	box(s*5.77,-3.11,0,.67,6.17,.71,RUBY)
	box(s*5.77,-6.71,0,1.37,3.37,1.44,POST)
	strip([Vector3(0,0,-.71),Vector3(0,-4.,-.77),Vector3(0,-6.,2.),Vector3(0,-5.,6.),
		Vector3(0,-6.,8.),Vector3(0,-8.41,7.)],8.47,.94,BONE,GLAZE)
	for i in 3: box(0,-2.11-i*.91,-.27,5.14-i*.61,.41,.44,COPPER,BR)
	pop()
