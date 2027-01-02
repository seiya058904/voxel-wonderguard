extends "res://units/wonder_rig.gd"
## The frost crypt and the singularity. Both fire through visible apertures.
const FOSSIL := Color("e0d1cb")
const CHALK := Color("fff6ed")
const MARROW := Color("765e61")
const CAVITY := Color("27304a")
const MAUSOLEUM := Color("48516d")
const RUNE := Color("228bff")
const GLACIER := Color("62c8ff")
const AURORA := Color("25e7ff")
const ABYSS := Color("0a0829")
const VEIL := Color("23184d")
const UMBRA := Color("492285")
const NOVA := Color("f440bc")
const SPINDLE := Vector3(0,39.,2.)
const SADDLE := Vector3(0,32.2,0)
const WELL := Vector3(0,13.74,8.31)

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	match kind:
		"frost": _frost_wyrm()
		"arc": _manta()

func _frost_wyrm() -> void:
	var ice := _choice(Color("479cea"),Color("728efa"),Color("27ccbb"))
	var glow := _choice(AURORA,Color("8a76ff"),MINT)
	_crypt(ice,glow)
	_spine(ice)
	push(SPINDLE)
	_skull(ice,glow)
	_lower_jaw(ice)
	_breath_stone(glow)
	pop()

# Four snowbound pylons protect the heart. A shorter pair at the front
# keeps the rib cage visible even at the low gallery camera angle.
func _crypt(ice: Color, glow: Color) -> void:
	joint(J.BASE)
	slab(0,1.21,0,31.17,2.41,29.71,6.17,CAVITY,FE)
	slab(0,2.71,0,30.41,1.61,29.11,6.31,MAUSOLEUM,FE)
	slab(0,4.91,0,22.47,4.74,20.71,4.71,CAVITY,FE)
	slab(0,7.11,0,23.11,1.31,21.41,4.71,GILT,BR)
	slab(0,8.31,0,24.71,1.67,21.71,4.67,STEEL,FE)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,30.*i,0))
		var h := 2.71+float((i*7)%5)*.61
		var z := 14.61+float(i%2)*1.41
		box(0,h*.5,z,5.71,h,4.71,MAUSOLEUM if i%3 else SLATE,FE)
		box(.47,h,z,5.14,.91,4.14,ICE,GLAZE)
		box(-2.11,h*.37,z+1.67,2.17,h*.74,3.31,STEEL,FE)
		box(2.11,h*.24,z+1.94,2.31,h*.47,2.77,SLATE,FE)
		if i%3:
			push(Vector3(0,h+.14,z),Vector3(-7.,0,11.-float(i%3)*7.))
			_crystal(1.41+.24*(i%3),4.71+float(i%4),ice)
			pop()
		pop()
	for s in SIDES:
		for t in SIDES:
			var h := 12.31 if t>0. else 17.11+rank
			push(Vector3(11.41*s,0,10.41*t))
			slab(0,h*.5,0,5.31,h,5.31,1.04,MAUSOLEUM,FE)
			for y in [3.71,h-1.31]:
				slab(0,y,0,6.11,1.31,6.11,1.31,GILT,BR)
			box(0,h-.11,0,4.71,1.31,4.71,STEEL,FE)
			box(0,h+.61,0,3.91,.77,3.91,ICE,GLAZE)
			for side in [0.,s*90.]:
				push(Vector3.ZERO,Vector3(0,side,0))
				box(0,h-5.17,2.77,3.91,6.17,.61,NAVY,CUT)
				for i in 3:
					box(0,h-5.17,3.14,.61,4.17,.41,ICE,LIT,Vector3(0,0,60*i))
				pop()
			if rank>=2:
				push(Vector3(0,h+.67,0))
				_crystal(1.44,4.31 if t>0. else 6.41,glow)
				pop()
			pop()
	# The breathing arch is fixed to the turntable above the foundation.
	joint(J.BODY)
	slab(0,10.71,0,17.41,4.71,16.71,3.77,NAVY,CUT)
	for i in 3:
		_gem(Vector3(0,13.71,(i-1)*5.41),4.47,RUNE if i else glow)
		mask(0,12.,(i-1)*5.41,15.47,6.47,4.71,2.41,NAVY,GLAZE)
		for s in SIDES:
			_gem(Vector3(s*7.61,14.41,(i-1)*5.41),1.81,glow)
	for i in 5:
		var z := (i-2)*4.31
		var r := 10.47-.71*absf(i-2.)
		var top := 20.71-.84*absf(i-2.)
		for s in SIDES:
			var foot := Vector3(s*r,9.11,z)
			joint(J.WYRM_RIB,foot)
			strip([foot,Vector3(s*(r+.61),13.71,z+.21),Vector3(s*r*.77,top-2.74,z-.67),
				Vector3(s*r*.41,top-.41,z-1.41),Vector3(0,top,z-1.91)],1.97,2.24,FOSSIL,GLAZE)
			box(foot.x,11.14,z,2.31,1.14,2.11,CHALK,GLAZE)
			box(foot.x,9.41,z,2.37,1.77,2.11,GILT,BR)
			if rank>=3:
				box(foot.x,13.74,z,1.94,1.91,2.21,CHALK,GLAZE)
		joint(J.BODY)
		mask(0,top-.41,z-1.71,4.41,3.14,3.67,.91,CAVITY,FE)
		box(0,top+.71,z-1.71,3.44,1.47,3.17,ice,CUT)
	for i in 9:
		var p := Vector3(9.17*sin(i*2.41),12.41+float(i%3),10.11*cos(i*2.41))
		joint(J.WYRM_RIME,p)
		box(p.x,p.y,p.z,.94,1.61,.91,ice,LIT,Vector3(0,0,45))

func _crystal(r: float, h: float, tint: Color) -> void:
	taper(0,.33*h,0,Vector2(1.17,1.17)*r,Vector2(1.61,1.61)*r,.67*h,tint,CUT,Vector3(0,45,0))
	taper(0,.83*h,0,Vector2(1.61,1.61)*r,Vector2(.13,.13)*r,.36*h,tint.lightened(.34),CUT,Vector3(0,45,0))
	taper(0,.99*h,0,Vector2(.31,.31)*r,Vector2(.11,.11)*r,.14*h,ICE,LIT,Vector3(0,45,0))

# A socket on every vertebra lets the head lift without sliding off the neck.
func _spine(ice: Color) -> void:
	var points: Array[Vector3] = [Vector3(0,17.71,-5.71),Vector3(0,21.71,-9.41),
		Vector3(0,26.41,-11.31),Vector3(0,30.91,-11.31),Vector3(0,34.91,-9.41),
		Vector3(0,37.71,-5.71),Vector3(0,39.,-1.77),Vector3(0,39.,2.71)]
	for i in range(1,points.size()):
		var p := points[i-1]
		var q := points[i]
		var center := (p+q)*.5
		var r := 4.41-.14*i
		joint(J.WYRM_SPINE,center)
		along(p,q)
		mask(0,0,0,r*1.79,r*1.79,p.distance_to(q)+2.17,r*.44,CAVITY,FE)
		mask(0,0,0,r*2.07,r*2.07,2.71,r*.54,FOSSIL,GLAZE)
		for s in SIDES:
			box(s*r,0,0,1.41,3.17,2.31,CHALK,GLAZE)
			box(0,s*r,0,3.11,1.44,2.31,FOSSIL,GLAZE)
			box(.67*r*s,-.64*r,.74,2.11,2.31,3.74,FOSSIL,GLAZE,Vector3(0,0,-s*41.))
		if i in [1,6]:
			ring(0,0,0,r*1.14,1.36,2.71,GILT,BR)
			for s in SIDES: box(s*r*1.31,0,0,1.14,1.64,1.17,STEEL,FE)
		pop()
		if i<=5:
			var out := Vector3(0,q.z-p.z,p.y-q.y).normalized()
			var a := center+out*3.17
			var b := center+out*6.31
			plume([a,b,b+Vector3(0,1.47,-4.51)],[Vector2(3.44,3.17),Vector2(2.77,2.17),Vector2(.23,.31)],
				[ice,GLACIER],CUT,Vector3.RIGHT)
			if rank>=3:
				box(b.x,b.y,b.z-2.61,1.14,1.11,2.31,ICE,LIT)
		if rank>=3 and i in [2,3,4]:
			for s in SIDES:
				var awl:=center+Vector3(s*(9.17+i),.17,-1.91)
				strip([center,awl,awl+Vector3(s*3.41,2.61,-3.74)],2.31,2.61,FOSSIL,GLAZE,.49)
				link(awl,awl+Vector3(s*2.41,1.31,-3.11),1.76,1.31,ice,CUT)
		if path==2 and i in [2,3,4]:
			for s in SIDES:
				strip([center,center+Vector3(s*6.,1.11,0),center+Vector3(s*10.47,4.17,-4.71)],
					3.77,3.41,ice,CUT,.41)

func _skull(ice: Color, glow: Color) -> void:
	joint(J.WYRM_CROWN)
	mask(0,2.71,2.11,13.14,11.17,8.41,2.71,CAVITY,FE)
	mask(0,5.11,3.71,12.14,7.41,9.17,2.11,FOSSIL,GLAZE)
	slab(0,5.31,10.71,8.41,3.74,11.41,1.67,FOSSIL,GLAZE)
	slab(0,4.31,16.11,8.17,3.71,7.81,1.77,CHALK,GLAZE)
	box(0,5.11,19.17,6.71,2.71,2.11,FOSSIL,GLAZE)
	box(0,7.71,4.17,2.47,2.77,7.77,CHALK,GLAZE,Vector3(11.,0,0))
	box(0,7.17,16.47,2.47,1.66,4.17,MARROW,FE)
	box(0,8.17,15.77,2.77,1.24,2.77,FOSSIL,GLAZE)
	for s in SIDES:
		# White maxilla against violet temples, with a long swept cheek spur.
		var cheek := Vector3(s*7.41,2.11,3.31)
		var horn := Vector3(s*(9.71+rank),.41,-3.41-rank)
		plume([cheek,horn,horn+Vector3(s*1.73,2.11,-3.11)],
			[Vector2(3.17,3.47),Vector2(2.81,2.11),Vector2(.21,.11)],[FOSSIL,CHALK],GLAZE,Vector3.UP)
		link(cheek+Vector3.DOWN,horn+Vector3.DOWN,.91,1.11,ice,CUT)
		if rank>=2:
			strip([cheek,Vector3(s*9.31,-2.41,3.71),Vector3(s*13.71,-5.11,-.81)],
				2.54,2.21,ice,CUT,.47)
		# Eye sockets lie under an overhanging brow and a broken cheekbone.
		push(Vector3(s*5.84,4.71,7.11),Vector3(0,s*43.,s*17.))
		mask(0,0,0,7.17,5.71,3.71,1.41,CAVITY,FE)
		box(0,0,1.87,4.49,2.81,1.14,RUNE,CUT)
		box(s*.17,.17,2.41,1.67,1.64,.61,glow,CORE,Vector3(0,0,45))
		box(s*.31,.11,2.71,.67,1.91,.17,ICE,LIT)
		plume([Vector3(-s*4.71,1.17,1.47),Vector3(s*1.61,2.61,1.71),Vector3(s*6.71,3.61,.21)],
			[Vector2(1.47,1.87),Vector2(2.67,2.11),Vector2(.44,.31)],[CHALK,FOSSIL],GLAZE)
		box(0,-2.47,1.11,7.31,1.44,2.44,FOSSIL,GLAZE)
		pop()
		strip([Vector3(6.41*s,2.47,1.31),Vector3(7.31*s,.71,4.71),
			Vector3(4.84*s,2.91,10.31),Vector3(4.17*s,3.17,17.74)],1.87,1.71,FOSSIL,GLAZE,.81)
		for j in 3:
			var start := Vector3(s*(6.47-j*.84),3.17+2.11*j,3.71)
			var end := start+Vector3(s*(4.41-j*.67),.17+j*1.44,-5.47)
			strip([start,start.lerp(end,.64),end],2.31,2.47,CHALK,GLAZE,.47)
		box(s*2.27,6.41,17.71,2.41,1.71,2.71,CAVITY,FE)
		box(s*2.47,7.31,17.14,2.71,1.37,2.67,FOSSIL,GLAZE,Vector3(9.,0,-s*39.))
		box(s*2.71,7.31,9.77,2.47,1.64,5.71,CHALK,GLAZE,Vector3(14.,s*11.,-s*11.))
		strip([Vector3(s*2.71,8.47,5.31),Vector3(s*4.71,10.17,2.41),
			Vector3(s*5.41,11.31,-1.71)],2.14,2.11,FOSSIL,GLAZE,.47)
		for j in 6:
			var z := 9.31+j*1.97
			var x: float = (4.41-.14*j)*s
			box(x,3.01,z,1.97,1.77,2.11,CHALK,GLAZE)
			_fang(Vector3(x,2.41,z),-1.,5.61 if j in [1,5] else 3.14+.51*(j%2))
		_fang(Vector3(s*1.41,3.71,19.41),-1.,1.77)
		_antler(s,ice)
	if rank>=2:
		for i in 3:
			box(0,8.41-i*.31,5.41+i*2.11,3.71-i*.91,1.34,2.24,GILT,BR)
		_gem(Vector3(0,9.17,5.17),1.77,glow)
	if path==2:
		for i in 5:
			push(Vector3((i-2)*1.77,9.,2.41),Vector3(-26.,0,22.*(2.-i)))
			_crystal(1.71,9.17-absf(i-2)*1.74,ice)
			pop()

func _fang(at: Vector3, up: float, length: float) -> void:
	var fang_tip:=at+Vector3(-signf(at.x)*.31,up*length,-length*.23)
	plume([at,at+Vector3(0,up*length*.49,-.03),fang_tip],
		[Vector2(1.57,1.87),Vector2(1.11,1.31),Vector2(.14,.19)],[CHALK,ICE],GLAZE)

# Forked crystal tines. The long lower spur ends in a hanging icicle.
func _antler(s: float, ice: Color) -> void:
	var arc: Array[Vector3] = [Vector3(s*5.11,4.91,1.14),Vector3(s*7.71,7.14,-3.71),
		Vector3(s*10.91,10.74,-8.41),Vector3(s*12.41,11.71,-13.17),
		Vector3(s*14.11,10.81,-17.74),Vector3(s*16.41,12.17,-22.41),
		Vector3(s*17.47,13.71,-25.41),Vector3(s*16.91,15.91,-26.17),
		Vector3(s*15.11,17.77,-25.11)]
	# A forked rack of antlers grows in three distinct sheds.
	var ends:=6 if rank==1 else 8 if rank==2 else arc.size()
	for i in range(1,ends):
		var a := arc[i-1]
		var b := arc[i]
		var w := 4.64-.373*i
		var middle := a.lerp(b,.56)
		wedge(a,middle,Vector2(w+.44,w),Vector2(w,w*.94),ice.darkened(.31),CUT,Vector3.RIGHT)
		wedge(middle,b,Vector2(w,w*.94),Vector2(w-.14,w*.84),ice,CUT,Vector3.RIGHT)
		mask(b.x,b.y,b.z,w*.91,w*.91,w,w*.19,ice,CUT)
		if i<7: link(a+Vector3.UP*w*.47,b+Vector3.UP*w*.47,w*.44,.61,GLACIER,CUT)
		if i in [2,4,5,6]:
			var length:=3.17+float((i*7+rank)%4)*1.51
			taper(b.x,b.y-length*.5,b.z,Vector2(.14,.14),Vector2(1.57,1.31),length,ice,CUT)
			taper(b.x,b.y-length*.91,b.z,Vector2(.11,.11),Vector2(.47,.44),length*.31,ICE,LIT)
		if i in [3,5] and i<ends-1:
			var tip_at := b+Vector3(s*2.37,6.17,-2.41)
			plume([b,b+Vector3(s*.61,2.71,.41),tip_at,tip_at+Vector3(-s*.41,1.77,-2.61)],
				[Vector2(w,w),Vector2(w*.84,w*.97),Vector2(w*.57,w*.74),Vector2(.14,.11)],
				[ice,ice,GLACIER],CUT,Vector3.RIGHT)
		if i==ends-1:
			strip([b,b+Vector3(s*.41,1.71,-2.87),b+Vector3(-s*1.13,2.47,-4.71)],
				w*.93,w*.87,GLACIER,CUT,.38)
		if rank>=2 and i in [2,5]:
			strip([b,b+Vector3(s*2.41,.41,-2.11),b+Vector3(s*3.41,1.77,-3.44)],1.47,1.67,ice,CUT,.54)
		if rank>=3 and i in [4,6]:
			strip([b,b+Vector3(s*1.31,-1.91,-2.74),b+Vector3(s*1.64,-.71,-5.31)],
				1.77,1.61,ice,CUT,.54)
	if path==1:
		strip([arc[2],arc[2]+Vector3(-s*2.,6.41,-3.41),arc[2]+Vector3(-s*1.11,10.71,-7.11)],
			2.61,2.47,ice,CUT,.51)
		for j in 3:
			var p := arc[3]+Vector3(-s*2.,4.71+2.41*j,-1.71*j)
			box(p.x,p.y,p.z,1.61,2.71,1.91,ice,CUT,Vector3(-21.,0,0))

func _lower_jaw(ice: Color) -> void:
	joint(J.WYRM_JAW)
	for s in SIDES:
		mask(s*5.71,-1.47,2.74,3.71,5.17,4.71,1.31,FOSSIL,GLAZE)
		var jaw: Array[Vector3] = [Vector3(s*5.74,-1.31,2.14),Vector3(s*5.47,-4.47,6.74),
			Vector3(s*4.71,-7.44,12.74),Vector3(s*3.44,-9.11,17.11),
			Vector3(s*2.41,-9.41,19.11)]
		plume(jaw,[Vector2(3.11,3.41),Vector2(2.91,2.77),Vector2(2.11,2.31),Vector2(1.81,2.41),
			Vector2(2.47,2.44)],[FOSSIL,FOSSIL,CHALK,FOSSIL],GLAZE,Vector3.UP)
		push(Vector3(s*7.51,-1.,2.84),Vector3(0,90*s,0))
		ring(0,0,0,1.91,.74,1.11,MARROW,FE,8)
		mask(0,0,.27,2.71,2.71,1.41,.61,ice,CUT)
		pop()
		for j in 6:
			var z := 8.11+2.07*j
			var x: float = (5.11-.37*j)*s
			var y := -4.77-.77*j
			_fang(Vector3(x,y,z),1.,2.41 if j%2==0 else 1.71)
			if j in [2,5]:
				taper(x,y-3.41,z,Vector2(.11,.11),Vector2(1.27,1.31),5.41,ice,CUT)
		if path==2:
			strip(jaw,3.31,1.14,GILT,BR)
			_gem(Vector3(s*6.91,-2.11,3.61),1.91,ice)
	mask(0,-9.44,18.71,6.41,3.17,3.41,.91,CHALK,GLAZE)
	_fang(Vector3(0,-8.17,19.41),1.,2.11)

func _breath_stone(glow: Color) -> void:
	push(Vector3(0,-2.71,14.71))
	joint(J.WYRM_BREATH)
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45,0))
		panel(Vector3(-1.77,0,4.11),Vector3(1.77,0,4.11),
			Vector3(.14,4.44,.31),Vector3(-.14,4.44,.31),.41,Color("0c77e9") if i%2 else RUNE,CUT)
		panel(Vector3(-1.77,0,4.11),Vector3(1.77,0,4.11),
			Vector3(.14,-4.44,.31),Vector3(-.14,-4.44,.31),.41,Color("132bc4"),CUT)
		pop()
	ring(0,0,3.81,3.41,.41,.61,glow,LIT,12)
	for i in 3:
		push(Vector3.ZERO,Vector3(0,90.*(i-1),0))
		mask(0,0,4.11,5.17,5.17,.77,1.14,glow if i==1 else RUNE,CUT)
		if i==1:
			box(0,0,4.71,.61,5.31,.37,ICE,CORE)
			box(0,0,4.71,5.31,.61,.41,ICE,LIT)
			box(0,0,4.81,2.14,2.14,.71,ICE,CORE,Vector3(0,0,45))
		else:
			box(0,0,4.47,3.91,3.91,.47,glow,CUT,Vector3(0,0,45))
			box(0,0,4.77,2.41,2.41,.41,ICE,LIT,Vector3(0,0,45))
		pop()
	tip(Vector3(0,0,5.34))
	pop()

# The manta has a genuinely open underside. Starlight outlines the
# swept wings while the horizon and its particle stream hang underneath.
func _manta() -> void:
	var glint := _choice(Color("b837fa"),Color("536cff"),Color("ff3990"))
	var seam := _choice(Color("5822b4"),Color("3443bf"),Color("b02072"))
	var fire := _choice(Color("ff6018"),Color("ff863a"),Color("ff3939"))
	_singularity(fire,glint)
	_mantle(glint,seam)
	_stinger(glint,seam)
	for s in SIDES: _fin(s,glint,seam)

func _mantle(glint: Color, seam: Color) -> void:
	joint(J.RAY_MANTLE,SADDLE)
	# The centreline arches down to the beak. Exposed bevels form the
	# luminous cutting edge of the underside without a transparent surface.
	for i in 12:
		var w: float = [6.71,10.47,14.71,18.41,21.31,21.47,19.71,16.41,12.31,8.41,4.71,2.11][i]
		var z := -14.41+i*2.91
		var y := 32.74-.117*(i-4.)*(i-4.)
		var h := 2.41+w*.27
		box(0,y,z,w,h,3.01,ABYSS,Finish.NEBULA)
		box(0,y+.41*h,z,w*.71,h*.36,3.11,VEIL,Finish.NEBULA)
		box(0,y-.41*h,z,w*.91,1.41,3.17,seam,CUT)
		if i<9: box(0,y+.54*h,z,w*.44+h*.11,1.31,2.97,ABYSS,Finish.NEBULA)
	for s in SIDES:
		# Angled eyelids make the face readable from in front and in profile.
		strip([Vector3(s*.41,25.91,18.74),Vector3(s*2.71,28.41,15.41),
			Vector3(s*6.31,31.17,11.74),Vector3(s*10.41,31.47,8.47)],1.71,1.44,VEIL,Finish.NEBULA,.84)
		strip([Vector3(s*.21,25.47,18.71),Vector3(s*2.41,27.71,15.71),
			Vector3(s*5.41,29.41,12.11)],.61,.74,glint,LIT,.77)
		push(Vector3(s*5.31,29.94,11.61),Vector3(-14.,s*33.,s*21.))
		mask(0,0,0,8.31,4.14,2.91,1.14,VEIL,Finish.NEBULA)
		mask(0,-.37,1.74,6.77,2.17,1.31,.71,glint,LIT)
		box(s*3.67,.21,1.71,1.87,.91,.67,glint,LIT,Vector3(0,0,s*24.))
		box(-s*3.47,-.71,1.71,1.87,.91,.67,glint,LIT,Vector3(0,0,s*24.))
		box(0,-.31,2.41,3.11,.91,.71,MILK,CORE)
		box(.17,1.17,1.,7.41,1.11,1.74,ABYSS,Finish.NEBULA)
		pop()
		strip([Vector3(s*1.14,31.17,13.11),Vector3(s*2.41,35.11,9.11),
			Vector3(s*5.31,36.71,5.71),Vector3(s*7.31,36.91,2.31)],1.47,1.34,GILT,BR,.46)
		for i in 3:
			box(s*(3.11+i*1.27),35.67-i*.41,-3.74+i*3.11,1.31,1.14,2.71,BUTTER,BR,Vector3(-14.,-s*21.,0))
		if rank>=2:
			strip([Vector3(s*6.41,30.11,9.),Vector3(s*7.47,28.,13.41),
				Vector3(s*6.74,25.77,17.14)],1.66,1.74,GILT,BR,.47)
	for i in mini(3,rank):
		var z := 1.31-i*6.11
		var y := 36.47-i*1.41
		box(0,y,z,2.41,2.17,4.71,VEIL,Finish.NEBULA)
		plume([Vector3(0,y-.41,z+1.77),Vector3(0,y+2.41,z-1.11),Vector3(0,y+3.87,z-5.31)],
			[Vector2(2.44,2.11),Vector2(1.81,2.41),Vector2(.17,.34)],[GILT,BUTTER],BR,Vector3.UP)
	if path==2:
		for s in SIDES:
			mask(4.37*s,37.71,0,2.61,4.41,4.71,.71,UMBRA,CUT)
			box(s*4.37,40.41,0,1.91,2.47,2.47,glint,LIT)
	# Each stream curves from the lower plane of the mantle into the well.
	joint(J.RAY_STREAM,SADDLE)
	# Converging ribbons spiral behind the emitter. The bright edge is
	# offset toward the outside of each fold to survive the board camera.
	for i in 12:
		var a := TAU*i/12.
		var radial := Vector3(sin(a),0,cos(a))
		var bend := Vector3(sin(a+.32),0,cos(a+.32))
		var lower := Vector3(sin(a+.49),0,cos(a+.49))
		var p := Vector3(0,30.61,1.74)+radial*Vector3(12.5,0,8.4)
		var q := Vector3(0,25.21,2.94)+bend*Vector3(8.51,0,6.37)
		var v := Vector3(0,19.74,4.71)+lower*Vector3(6.17,0,3.81)
		var end := WELL + Vector3(0,0,-3.54)+lower*Vector3(4.47,0,2.54)
		plume([p,q,v,end],[Vector2(5.71,3.41),Vector2(4.71,2.71),Vector2(3.11,1.61),
			Vector2(1.74,1.21)],[VEIL,Color("762464") if i%2 else UMBRA,Color("b93753")],CUT,radial)
		var edge := [p+radial*2.64,q+bend*2.34,v+lower*1.87,end+lower*1.41]
		link(edge[0],edge[1],.84,.71,NOVA if i%2 else glint,LIT)
		link(edge[1],edge[2],.76,.71,ORANGE if i%2 else NOVA,LIT)
		wedge(edge[2],edge[3],Vector2(.91,.71),Vector2(.47,.36),ORANGE if i%3 else BUTTER,LIT)

func _fin(s: float, glint: Color, seam: Color) -> void:
	joint(J.RAY_WING,Vector3(s*7.11,SADDLE.y,0))
	var front:=Vector3(s*6.91,32.91,11.31)
	var back:=Vector3(s*6.91,32.91,-9.14)
	for i in 9:
		var x := (8.11+2.41*i)*s
		var y: float = 32.41+[.41,.21,-.17,-1.11,-2.71,-3.71,-3.41,-1.74,1.11][i]
		var d: float = [20.71,19.41,18.41,17.71,16.71,15.41,14.41,11.41,7.71][i]
		var z := 1.64-i*1.11
		var h := 5.31-i*.41
		var a:=Vector3(x,y,z+.5*d)
		var b:=Vector3(x,y,z-.5*d)
		var upper:=Vector3.UP*h*.54
		var mid:=a.lerp(b,.47)+upper
		var root:=front.lerp(back,.47)+Vector3.UP*(h+.41)*.54
		panel(front,root,mid,a,1.61,ABYSS,Finish.NEBULA)
		panel(root,back,b,mid,1.61,VEIL,Finish.NEBULA)
		panel(front,back,b,a,1.31,seam,CUT)
		link(front,a,1.21,1.14,glint,LIT)
		link(back,b,1.17,.91,glint,LIT)
		front=a
		back=b
		# Small white, pink and electric-blue lights form a constellation.
		for j in 2:
			var px := x+.81*sin(i*2.17+j*4.71)
			var pz := z+d*.33*sin(i*3.47+j*2.11+s)
			var star := .37+.21*float((i+j)%3)
			box(px,y+.41*h+.84,pz,star,.47,star,ICE if j==0 else glint if i%2 else RUNE,LIT)
		if i == (2 if s < 0. else 4):
			var oy := y+.41*h+1.
			box(x,oy,z,.78,.71,6.28,glint,LIT)
			box(x,oy,z,5.17,.67,.86,glint,LIT)
			box(x,oy+.11,z,1.78,1.28,1.78,ICE,CORE,Vector3(0,45,0))
	var tip_at:=Vector3(s*30.17,38.31,-9.41)
	panel(front,back,tip_at,tip_at,1.76,VEIL,Finish.NEBULA)
	wedge(front,tip_at,Vector2(1.41,1.67),Vector2(.31,.27),glint,LIT)
	# The curling wingtip carries an inset angular spiral on both faces.
	strip([Vector3(s*8.11,32.41,10.47),Vector3(s*12.71,32.11,8.91),
		Vector3(s*17.71,30.11,5.91),Vector3(s*22.11,29.11,2.91),
		Vector3(s*25.41,32.11,.74)],1.41,1.74,UMBRA,CUT,.91)
	push(Vector3(s*25.47,31.17,-.17),Vector3(-21.,s*31.,s*24.))
	box(0,0,0,8.11,4.71,3.41,VEIL,Finish.NEBULA)
	motif(["xxxxxxx","x.....x","x.xxx.x","x.x.x.x","x...xxx","xxxxx.."],Vector3(0,.11,1.84),.84,.44,glint,LIT)
	box(s*4.27,.91,0,1.11,5.41,3.91,seam,CUT)
	box(s*5.11,2.71,0,1.17,3.71,2.71,glint,LIT)
	if rank>=2:
		# Crescent pinion folds over the orbital glyph.
		var pin:=Vector3(s*5.11,3.41,-.74)
		var end:=Vector3(s*5.74,6.11+rank,-5.71)
		strip([pin,end,end+Vector3(-s*3.17,.97,-3.17)],2.91,2.37,VEIL,Finish.NEBULA,.41)
		link(pin+Vector3.BACK*1.34,end+Vector3.BACK*1.13,.94,1.17,GILT,BR)
		box(end.x,end.y,end.z,1.21,1.21,1.61,glint,LIT)
	pop()
	for j in 3:
		box(s*(26.41+.94*j),33.47+1.17*j,-7.11-.67*j,2.17-.44*j,2.91,
			4.74-1.11*j,glint if j==2 else UMBRA,CUT)
	if rank>=3:
		for i in 3:
			var a := Vector3(s*(12.11+i*3.17),34.41-i*.84,-1.41-i*1.17)
			link(a,a+Vector3(s*2.77,1.67,-6.41),1.11,1.61,GILT,BR)
			box(a.x+s*2.77,a.y+1.67,a.z-6.41,1.14,1.14,1.77,BUTTER,BR)
	if path==1:
		for i in 4:
			var p := Vector3(s*(11.41+3.11*i),31.-.74*i,-8.41-i*.71)
			strip([p,p+Vector3(0,-2.41,-4.41),p+Vector3(2.74*s,.11,-8.41)],
				3.11,1.91,UMBRA,Finish.NEBULA,.47)
			var thorn:=p+Vector3(s*2.74,.11,-8.41)
			strip([thorn,thorn+Vector3(s*1.11,4.21,-3.31),thorn+Vector3(s*1.74,9.74-i,-4.91)],
				2.74,2.61,glint,CUT,.29)
			link(p,p+Vector3(2.74*s,.11,-8.41),.91,.87,glint,LIT)

func _stinger(glint: Color, seam: Color) -> void:
	joint(J.MANTA_STINGER,SADDLE)
	var path_points: Array[Vector3] = [Vector3(0,32.,-11.),Vector3(1.41,31.71,-15.91),
		Vector3(5.31,32.71,-19.41),Vector3(8.74,35.11,-21.47),Vector3(9.71,38.,-24.31),
		Vector3(7.71,40.31,-26.31),Vector3(2.41,41.31,-27.47),Vector3(-2.71,42.41,-28.47),
		Vector3(-5.47,44.41,-30.17),Vector3(-4.11,46.74,-32.11),Vector3(.47,47.74,-33.31),
		Vector3(4.71,48.71,-33.91),Vector3(7.41,50.47,-34.71)]
	var tail_end:=8 if rank==1 else 11 if rank==2 else path_points.size()
	for i in range(1,tail_end):
		var a := path_points[i-1]
		var b := path_points[i]
		var w := 5.41-.31*i
		var tip := glint if i>=8 else seam
		wedge(a,b,Vector2(w+.37,w*.87),Vector2(w-.21,w*.74),ABYSS if i<7 else UMBRA,Finish.NEBULA)
		box(b.x,b.y,b.z,w,w*.76,w,UMBRA if i>6 else VEIL,Finish.NEBULA)
		link(a-Vector3.UP*w*.37,b-Vector3.UP*w*.37,w*.77,.71,tip,CUT)
		box(b.x,b.y+w*.41,b.z,.91,.61,.94,glint,LIT)
		if i==tail_end-1:
			var dir:=(b-a).normalized()
			wedge(b,b+dir*5.61,Vector2(w*.91,w*.67),Vector2(.17,.14),seam,CUT)
			for s in SIDES:
				strip([b,b+dir*2.11+Vector3.UP*s*2.,b+dir*5.47],
					1.34,1.39,glint,LIT,.37)
		if i%3==0:
			link(b,b+Vector3(-.91,1.71,-2.67),.94,1.11,GILT if rank>=3 else seam,BR)
		if i<9:
			link(a+Vector3.UP*w*.36,b+Vector3.UP*w*.36,.64,.74,seam,CUT)
	if path==2:
		strip([path_points[2],Vector3(1.,35.,-23.),Vector3(-6.,38.,-24.),Vector3(-12.,39.,-28.),
			Vector3(-13.,36.,-32.)],3.41,2.61,seam,CUT,.24)
		strip([Vector3(-12.,39.,-28.),Vector3(-16.,44.,-27.),Vector3(-17.,48.,-23.11),
			Vector3(-13.,50.,-19.71)],2.71,2.84,UMBRA,Finish.NEBULA,.47)
		strip([Vector3(-16.,44.,-27.),Vector3(-17.,48.,-23.11),Vector3(-13.,50.,-19.71)],
			1.11,1.11,glint,LIT,.67)

func _singularity(fire: Color, glint: Color) -> void:
	push(WELL)
	joint(J.RAY_WELL)
	for i in range(-4,5):
		var w := 2.*sqrt(4.71*4.71-i*i*1.14)
		box(0,i*1.07,0,w*.47,1.14,w,fire,Finish.HORIZON)
		for s in SIDES:
			box(w*.33*s,i*1.07,0,w*.21,1.14,w*.81,fire,Finish.HORIZON)
			box(w*.47*s,i*1.07,0,w*.11,1.14,w*.44,fire,Finish.HORIZON)
	ring(0,0,-1.71,4.91,.64,1.17,BUTTER,LIT,16)
	tip(Vector3(0,0,4.77))
	joint(J.RAY_DISK)
	for i in 18:
		push(Vector3.ZERO,Vector3(0,20.*i,0))
		var a := i*TAU/18.
		box(0,-.77,5.14,1.94,.84,1.37,BUTTER,CORE)
		box(0,-.81,7.41,2.97,.91,2.97,fire if i%3 else GILT,LIT)
		box(0,-.61,9.47+.81*sin(3.*a),3.71,.47,.61,GOLD,LIT)
		if i%5!=0: box(.47,-1.11,10.77,4.11,.97,1.47,NOVA,CUT)
		pop()
	joint(J.RAY_CORONA)
	for i in 14:
		push(Vector3.ZERO,Vector3(0,i*360./14,0))
		var r := 12.71+sin(i*2.71)
		box(0,-1.37,r,r*.44,.91,1.14,UMBRA,Finish.NEBULA)
		if i%3:
			box(0,-1.26,r+1.11,r*.41,.67,.87,glint,CUT)
			box(1.17,-.67,r,1.11,.74,1.11,fire,LIT)
		pop()
	if path==2:
		push(Vector3.ZERO,Vector3(31.,0,0))
		for i in 12:
			push(Vector3.ZERO,Vector3(0,30.*i,0))
			box(0,-.77,16.11,7.77,1.14,1.41,glint,CUT)
			box(0,-.74,16.11,1.91,1.97,1.91,BUTTER,LIT,Vector3(0,45,0))
			pop()
		pop()
	joint(J.RAY_DEBRIS)
	for i in 17:
		push(Vector3.ZERO,Vector3(0,360.*i/17.,0))
		var h := -3.74+1.74*sin(i*4.11)
		var d := 15.31+2.91*sin(i*2.71)
		var w := 1.11+.57*(i%3)
		box(0,h,d,1.47*w,w,w,MAUSOLEUM if i%3 else TITAN,FE,Vector3(i*24.,i*17.,31.))
		if i%3==0: box(1.71,h+.77,d,1.74,1.47,1.51,SLATE,FE)
		if rank>=2 and i%2: box(-1.77,h+.41,d,1.31,1.44,1.71,glint,CUT,Vector3(0,0,45))
		pop()
	pop()
