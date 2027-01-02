extends "res://units/tower_rig.gd"
## Members of two travelling ensembles. Each performance has its own pose,
## attack pivot and follow-through rather than inheriting a generic recoil.
const FEATHER := Color("fffdf1")
const ALABASTER := Color("fdf1ce")
const PORCELAIN := Color("fff8f7")
const ICE_BLUE := Color("b1e5ff")
const CERULEAN := Color("28bcec")
const OPAL := Color("49fafa")
const TIDAL := Color("0cd5b3")
const VIRIDIAN := Color("098f76")
const BAY := Color("135359")
const LEAF := Color("73c81b")
const OLIVE := Color("478916")
const MOSS := Color("296934")
const YOLK := Color("ffc62d")
const LUSTRE := Color("ffe757")
const OCHRE := Color("cf6510")
const TANGERINE := Color("ff6e15")
const SCARLET := Color("ec182a")
const VERM := Color("cb1025")
const CRIMSON := Color("8e1331")
const BLUSH := Color("ff848c")
const ROSE := Color("ee2368")
const INK_BLUE := Color("212642")
const NIGHT := Color("111027")
const MIDNIGHT := Color("2d2047")
const DUSK := Color("38277a")
const IRIS := Color("7b51db")
const ORCHID := Color("db4efa")
const BURGUNDY := Color("681d3b")
const LAGOON := Color("1485bb")
const SAPPHIRE := Color("1246bc")
const MARINE := Color("1c2b63")
const SMOKE := Color("3c4254")
const BISCUIT := Color("e2b581")
const ALMOND := Color("f7dfb2")
const TOAST := Color("ae5b30")
const WALNUT := Color("7d3d2a")
const CACAO := Color("421e27")
const PELT := Finish.PLUSH
const GLASS := Finish.VITREOUS
const GEM := Finish.CRYSTAL
const TILE := Finish.PORCELAIN

func make(kind:String, level:int, branch:int) -> void:
	rank=level
	path=branch
	match kind:
		"bolt": _solar()
		"mortar": _shishi()
		"frost": _otter()
		"arc": _jazz()
		"sun": _zhulong()
		"bloom": _chameleon()

func _lozenge(p:Vector3,w:float,h:float,paint:Color,edge:=YOLK) -> void:
	push(p)
	for i in range(-3,4):
		var u:=1.-absf(i)*.244
		box(.0,i*.137*h,.0,w*u,.17*h,w*.37,CACAO,BR)
		box(.0,i*.131*h,.11*w,.94*w*u,.14*h,.29*w,edge,BR)
		box(.0,i*.094*h,.22*w,.71*w*u,.11*h,w*.23,paint,GLASS)
	strip([Vector3(.0,h*.33,w*.34),Vector3(-w*.27,h*.031,w*.34),
		Vector3(-w*.21,-.09*h,.33*w)],w*.071,w*.073,LEMON,LIT,.41)
	box(.0,.0,w*.36,w*.26,w*.26,w*.14,paint.lightened(.24),GLASS,Vector3(0,0,45))
	pop()

func _feather(a:Vector3,b:Vector3,w:float,c:Color,t:Color,depth:=1.44) -> void:
	along(a,b)
	var n:=a.distance_to(b)
	box(.0,.0,-.14*n,w,depth,.67*n,c,PELT)
	box(.0,.14*depth,.21*n,w*.84,depth,.31*n,c,PELT)
	box(.0,.19*depth,.36*n,w*.54,depth*.91,.19*n,t)
	box(.0,.21*depth,.46*n,w*.34,depth*.81,.16*n,t)
	box(.0,.53*depth,.11*n,w*.16,depth*.33,.49*n,t)
	pop()

func _disk(at:Vector3,r:float,deep:float,pigment:Color,edge:Color,shine:=false) -> void:
	push(at)
	mask(.0,.0,.0,r*2.,r*2.,deep,r*.47,INK)
	ring(.0,.0,.41*deep,.91*r,.29*r,.49*deep,edge,BR,10)
	mask(.0,.0,.56*deep,1.43*r,1.43*r,.51*deep,.31*r,pigment,LIT if shine else GEM)
	box(-.24*r,.31*r,.84*deep,.33*r,.23*r,.17*deep,FEATHER,Finish.EYE)
	pop()

func _solar() -> void:
	var tone:=TIDAL if path==0 else CERULEAN if path==1 else ORCHID
	var shade:=VIRIDIAN if path==0 else SAPPHIRE if path==1 else DUSK
	var panel:=PORCELAIN if path!=2 else INK_BLUE
	var flare:=OPAL if path==0 else ICE_BLUE if path==1 else ROSE
	var trim:=YOLK if path!=1 else ICE_BLUE
	var lift:=(rank-1)*1.41
	_dock(shade,flare,panel,trim)
	_drone_body(tone,shade,panel,trim,flare,lift)
	_glass_wings(tone,shade,panel,trim,flare,lift)
	_twin_pods(shade,panel,trim,flare,lift)
	_turboprop(tone,shade,panel,trim,flare,lift)

func _dock(shade:Color,flare:Color,panel:Color,trim:Color) -> void:
	joint(J.BASE)
	slab(.0,.67,.0,26.41,1.34,26.41,6.41,NIGHT,FE)
	slab(.0,2.17,.0,25.37,2.41,25.37,6.11,INK_BLUE,FE)
	slab(.0,3.67,.0,23.41,2.41,23.41,5.41,shade,FE)
	slab(.0,4.71,.0,19.41,1.41,19.41,4.77,STEEL,FE)
	slab(.0,5.41,.0,18.67,.81,18.67,4.47,NIGHT)
	for i in 8:
		push(Vector3.ZERO,Vector3(.0,i*45.,.0))
		push(Vector3(.0,3.31,11.71),Vector3(-29,0,0))
		box(.0,.0,.0,9.11,5.11,3.11,panel,TILE)
		box(.0,.0,1.61,5.71,4.61,1.61,BLUE_STEEL,FE)
		ring(.0,.0,2.41,1.67,.41,.54,flare,LIT,6)
		box(.0,.0,2.61,1.67,1.67,.77,flare,LIT,Vector3(.0,.0,45))
		box(4.11,.0,1.44,1.27,4.87,1.47,trim,BR)
		pop()
		pop()
	push(Vector3(.0,5.79,.0), Vector3(90,0,0))
	ring(.0,.0,.0,7.67,.61,.61,flare,LIT,8)
	ring(.0,.0,.0,4.11,.41,.67,flare,LIT,6)
	mask(.0,.0,.0,5.73,5.73,.67,1.31,flare,GEM)
	pop()
	for j in 3:
		var p:=Vector3(.0,7.01+j*3.13,.0)
		joint(J.DOCK,p)
		push(p, Vector3(90,0,0))
		ring(.0,.0,.0,4.14,.29,.31,flare,LIT,6)
		pop()

func _drone_body(tone:Color,shade:Color,panel:Color,trim:Color,flare:Color,lift:float) -> void:
	push(Vector3(0,26.84+lift,-.71),Vector3(-25,0,0))
	joint(J.ROVER)
	mask(.0,.0,-1.31,11.37,11.67,14.11,2.66,BLUE_STEEL,FE)
	mask(.0,-.41,.91,12.41,11.61,14.37,2.81,panel,TILE)
	mask(.0,.47,4.11,11.11,10.47,10.47,2.61,panel,TILE)
	mask(.0,1.61,1.47,10.17,11.37,9.74,2.44,tone,GEM)
	mask(.0,1.77,-4.67,10.74,11.91,7.37,2.47,CHROME,FE)
	mask(.0,.47,-6.67,9.77,11.84,4.73,2.38,panel,TILE)
	mask(.0,-.33,-8.47,7.11,9.61,4.87,1.81,panel,TILE)
	mask(.0,-1.77,-10.37,4.61,6.77,2.44,1.11,shade,FE)
	mask(.0,-3.77,5.71,11.11,10.11,10.11,2.37,panel,TILE)
	mask(.0,-3.14,8.33,9.91,8.81,8.84,2.17,trim,BR)
	mask(.0,-3.33,11.21,8.41,7.31,4.11,1.81,shade,BR)
	_disk(Vector3(.0,-3.41,13.41),3.41,2.61,flare,trim,true)
	for s:int in [-1,1]:
		push(Vector3(s*5.41,.33,-1.31),Vector3(.0,s*89,0))
		mask(.0,.0,.0,7.41,6.87,3.16,1.27,shade)
		_disk(Vector3(.0,.0,1.67),2.33,2.17,tone,trim)
		pop()
	# Inset charge grille between the engines, visible from the tail.
	push(Vector3(.0,2.61,-8.71),Vector3(.0,180,.0))
	mask(0,0,0,7.37,5.61,2.37,1.14,INK_BLUE,FE)
	for i in range(-1,2):
		box(.0,1.31*i,1.37,5.31-absf(i),.71,1.14,flare if i==0 else trim,BR,Vector3(-17,0,0))
	pop()
	pop()
	push(Vector3(.0,35.82+lift,7.77),Vector3(-9,0,0))
	joint(J.ROVER)
	slab(.0,.0,-1.61,14.33,11.83,13.67,3.14,STEEL,FE)
	slab(.0,.41,-.87,14.97,10.83,12.91,3.44,panel,TILE)
	slab(.0,5.14,-1.01,11.61,4.37,10.71,2.47,panel,TILE)
	slab(.0,-4.77,-.61,11.41,3.31,10.67,2.51,CHROME,FE)
	mask(.0,.0,3.11,14.16,13.34,6.61,3.21,trim,BR)
	mask(.0,.0,4.67,12.77,12.11,6.41,2.74,NIGHT,GEM)
	mask(.0,.0,6.34,11.33,10.17,4.11,2.41,Color("161864"),GEM)
	box(-1.61,4.11,8.11,4.61,.57,.74,SAPPHIRE,GEM)
	for s:int in [-1,1]:
		var p:=Vector3(s*2.86,1.17,8.41)
		joint(J.FACE_LED,p)
		motif([".###.","##.##","#...#"],p,.71,.71,flare,LIT)
		joint(J.ROVER)
		box(s*6.67,-.87,.36,2.67,3.16,3.17,tone,GEM)
		box(s*7.74,-.87,.36,.91,2.34,2.61,trim,BR)
		for i in 2:
			var v:=Vector3(s*(1.31+2.11*i),6.11-i*1.01,2.17)
			strip([v,v+Vector3(.0,1.31,-3.74),v+Vector3(.0,.84,-7.41),
				v+Vector3(.0,-1.47,-9.47)],2.46,1.91,tone if i==0 else shade,BR,.61)
	mask(.0,-.47,8.04,3.74,2.44,2.11,.61,OCHRE,BR)
	for i in 5:
		var w:=2.73-i*.54
		box(.0,-.51,10.04+i*3.21,w,w*.77,3.41,trim,BR)
		box(.0,-.47+w*.31,10.26+i*3.21,w*.44,.23,3.27,LEMON,BR)
	if rank>=3:
		_lozenge(Vector3(.0,5.87,5.61),2.74,4.43,flare,trim)
		for s:int in [-1,1]:
			var q:=Vector3(s*4.71,4.77,-1.44)
			strip([q,q+Vector3(s*1.61,2.71,-2.37),q+Vector3(s*2.47,5.41,-5.61)],1.46,1.61,trim,BR,.61)
	pop()

func _glass_wings(tone:Color,shade:Color,panel:Color,trim:Color,flare:Color,lift:float) -> void:
	# Feather strips fan out from a riveted elbow. The panel material carries
	# photovoltaic traces, filtered at range to avoid distant aliasing.
	var span:=10.84+1.91*rank+(1.41 if path==1 else .0)
	for s:int in [-1,1]:
		var shoulder:=Vector3(s*5.47,29.91+lift,-3.71)
		var elbow:=Vector3(s*(9.97+.61*rank),36.17+lift,-4.17)
		joint(J.AILERON,shoulder)
		strip([shoulder,shoulder+Vector3(s*3.11,.81,.13),elbow],3.17,3.74,BLUE_STEEL,FE,.81)
		strip([shoulder+Vector3(.0,.0,1.34),shoulder+Vector3(s*2.61,1.11,1.67),elbow+Vector3(.0,.0,1.11)],
			1.91,2.41,panel,TILE,.91)
		var tip_arm:=elbow+Vector3(s*.77,6.61,-1.14)
		strip([elbow,tip_arm],2.74,3.01,trim,BR)
		link(elbow+Vector3(0,1.47,1.21),tip_arm+Vector3(.0,.0,1.21),1.53,1.73,tone,GLASS)
		_disk(elbow+Vector3(.0,.0,.77),3.44,3.04,flare,trim)
		var n:=5 if rank==1 else 6 if rank<4 else 7
		for i in n:
			var u:=float(i)/(n-1)
			var start:=elbow+Vector3(s*.37,4.11-u*7.67,-1.17-.14*i)
			var dx:=span*(1.-.29*u)
			var dy:=5.84-12.86*u+rank*(1.81-2.11*u)
			var end:=start+Vector3(s*dx,dy,-2.11-2.74*u)
			joint(J.VANES,shoulder)
			along(start,end)
			var d:=start.distance_to(end)
			var w:=2.91+rank*.17
			box(.0,.0,-.11*d,1.21,w,d*.84,shade,BR)
			box(.0,.0,.37*d,1.17,w*.84,d*.23,shade,BR)
			box(.0,.0,.49*d,1.09,w*.57,d*.11,trim,BR)
			for k:int in [-1,1]:
				box(k*.61,.0,-.07*d,.47,w*.83,d*.83,tone,Finish.SOLAR)
				box(k*.61,.0,.37*d,.44,w*.71,d*.14,tone,Finish.SOLAR)
				box(.0,k*w*.47,-.04*d,1.41,.27,d*.89,flare,Finish.EYE)
			if i==0:
				# The outer spar catches a gold rim at grazing angles.
				box(.0,w*.61,-.04*d,1.31,.61,d*.91,trim,BR)
				box(.0,w*.54,d*.39,1.67,.74,d*.17,flare,LIT,Vector3(31,0,0))
			if rank>=2:
				box(.0,.0,-.31*d,1.91,w*1.03,.91,trim,BR)
				box(.0,.0,.31*d,1.87,w,.57,panel,TILE)
			if path==2:
				box(.0,.0,.09*d,1.93,w*.41,d*.61,flare,GEM)
			pop()

		# Two shorter vanes form a swept tail below the long solar blades.
		for i in (1 if rank<=2 else 2):
			var p:=elbow+Vector3(s*(1.79+i*2.11),-3.17+i*1.27,-1.41)
			var q:=p+Vector3(s*(3.11+rank*.61),-4.31-i*1.11,-1.71)
			var r:=q+Vector3(s*(2.41+rank),-1.74,-3.61)
			strip([p,q,r],2.47,2.77,trim,BR,.71)
			strip([p+Vector3(0,0,.94),q+Vector3(0,0,1.11),r],1.67,2.04,tone,Finish.SOLAR)
			box(r.x,r.y,r.z,1.14,1.37,1.77,flare,LIT)

func _twin_pods(shade:Color,panel:Color,trim:Color,flare:Color,lift:float) -> void:
	for s:int in [-1,1]:
		var port:=Vector3(s*(7.47+.21*rank),23.91+lift,4.61)
		joint(J.RAILGUN,port)
		push(port)
		box(-s*2.17,1.11,-2.47,4.31,2.97,4.67,SMOKE,FE)
		mask(.0,.0,.0,6.44,6.41,10.47,1.36,panel,TILE)
		mask(.0,.0,-2.61,6.81,6.77,1.74,1.31,trim,BR)
		mask(.0,.0,4.61,5.71,5.77,5.11,1.31,INK_BLUE,FE)
		box(s*3.11,.0,1.17,1.61,1.47,6.93,BLUE_STEEL,FE)
		box(s*3.77,.0,1.11,.53,.64,5.47,shade,GEM)
		for j in 3:
			box(s*3.77,.0,2.71-1.71*j,.71,.87,.81,flare,LIT)
		push(Vector3(0,0,-5.17),Vector3(0,180,0))
		mask(0,0,.31,5.11,5.11,1.41,1.13,BLUE_STEEL,FE)
		mask(0,0,1.11,3.31,3.31,.41,.81,trim,BR)
		box(0,0,1.51,1.74,1.74,.74,flare,GEM,Vector3(0,0,45))
		pop()
		var z:=7.11
		if rank>=2:
			mask(.0,.0,6.81,5.94,5.97,4.73,1.37,shade)
			mask(.0,.0,8.44,6.13,6.11,1.13,1.47,trim,BR)
			z=9.17
		if rank>=3:
			for k in 4:
				push(Vector3.ZERO,Vector3(0,0,k*90))
				box(.0,3.11,5.44,1.87,1.44,7.41,panel,TILE)
				box(.0,3.87,5.81,.83,.57,4.37,flare,LIT)
				pop()
		if path==1:
			mask(.0,-4.11,4.11,4.31,4.31,9.11,.91,BLUE_STEEL,FE)
			_disk(Vector3(.0,-4.11,8.81),2.11,1.67,flare,trim,true)
		if path==2:
			mask(.0,.0,z+.71,7.67,7.67,4.57,1.71,shade,BR)
			z+=3.17
		mask(.0,.0,z,5.41,5.44,1.31,1.11,SMOKE,FE)
		mask(.0,.0,z+.61,4.37,4.37,1.26,.91,MARINE,GEM)
		mask(.0,.0,z+1.04,3.47,3.47,1.04,.66,flare,LIT)
		for wing in [-1,1]:
			box(2.21*wing,.0,z+.67,1.19,2.41,3.31,trim,BR,Vector3(0,-wing*11,0))
			box(2.06*wing,.0,z+2.37,.91,1.74,.81,panel,TILE)
		box(.0,.0,z+1.87,1.71,1.74,.94,PEARL,CORE,Vector3(0,0,45))
		tip(Vector3(.0,.0,z+2.47))
		pop()

func _turboprop(tone:Color,shade:Color,panel:Color,trim:Color,flare:Color,lift:float) -> void:
	for i in range(-1,2):
		var base:=Vector3(i*3.61,25.17+lift,-6.61)
		var end:=base+Vector3(i*2.31,-3.17,-9.71+absf(i)*1.36)
		joint(J.TAILFAN,base)
		link(base,end,3.11,2.87,panel,TILE)
		link(base+Vector3(.0,1.21,.0),end+Vector3(.0,1.21,.0),2.11,1.21,tone,GEM)
		along(base,end)
		var d:=base.distance_to(end)
		box(.0,.0,d*.34,3.11,3.17,1.27,trim,BR)
		box(.0,.0,d*.47,3.33,3.44,1.87,shade,FE)
		box(.0,.0,d*.53,2.63,2.77,.97,flare,LIT)
		pop()
		joint(J.THRUST,end)
		var flame_len:=7.41+rank*.71-absf(i)*1.21
		for k in 5:
			var v:=(k+.57)/5.
			var w:=2.67-.41*k
			box(end.x+v*i*1.11,end.y-v*flame_len*.91,end.z-v*flame_len*.81,w,w,flame_len*.31,
				[PEARL,LEMON,YOLK,TANGERINE,SCARLET][k],CORE if k<2 else LIT,Vector3(-47,-i*11,0))
		for k in 2:
			var v:=.84+.27*k
			box(end.x+i*1.87+1.67-k*3.41,end.y-v*flame_len,end.z-v*.71*flame_len,
				.81,.81,1.91,YOLK if k==0 else TANGERINE,LIT,Vector3(-47,-i*11,0))
		if rank>=2:
			joint(J.BOOSTER,base)
			_feather(base,base+Vector3(i*6.61,-.31,-12.67),3.77,shade,flare)
	if rank>=3:
		var p:=Vector3(.0,29.44+lift,-8.41)
		joint(J.TURBINE,p)
		push(p,Vector3(0,180,0))
		ring(.0,.0,.0,4.81,.91,1.11,trim,BR,10)
		for i in 6:
			push(Vector3.ZERO, Vector3(0,0,i*60))
			box(.0,2.47,.0,1.71,4.73,.91,tone,Finish.SOLAR,Vector3(0,21,0))
			pop()
		pop()


# The lions use layers of appliqué and short loops of wool on a red cloth.
func _tufts(from:Vector3,to:Vector3,n:int,size:float,c:=ALABASTER) -> void:
	for i in n:
		var p:=from.lerp(to,(i+.47)/n)
		var w:=size*(1.+.11*sin(i*3.41))
		var seed:=absf(sin(i*1.71+from.z*1.37))
		box(p.x,p.y+.27*seed,p.z,w,w*(.87+.23*seed),w*.91,c,PELT,Vector3(.0,0,i*11%27-13))
		box(p.x+.13,p.y-.73*seed-.31,p.z+w*.27,w*.61,w*.73,w*.61,
			c.lightened(.31),PELT,Vector3(13,0,i*23%37-19))

func _shishi() -> void:
	var fur:=ALABASTER if path!=2 else ICE_BLUE
	var cloth:=SCARLET if path==0 else TANGERINE if path==1 else SAPPHIRE
	var dark:=CRIMSON if path==0 else VERM if path==1 else MARINE
	var light:=TIDAL if path==0 else ROSE if path==1 else OPAL
	var y:=34.61+(rank-1)*1.01
	_lion_hide(cloth,dark,fur)
	_tabor(cloth,dark,fur,light)
	for s:int in [-1,1]: _strike(s,cloth,dark,fur)
	push(Vector3(0,y,1.31),Vector3(-11,0,0))
	_lion_face(cloth,dark,fur,light)
	_lion_mane(cloth,dark,fur,light)
	_lion_jaw(cloth,dark,fur)
	pop()

func _tabor(cloth:Color,dark:Color,fur:Color,light:Color) -> void:
	# One drum skin, coloured pegs, bands, two carrying rings and rising clouds.
	push(Vector3(0,0,13.81))
	joint(J.BODY)
	slab(.0,.81,.0,17.71,1.61,17.71,4.41,WOOD)
	slab(.0,2.14,.0,18.91,2.73,18.91,4.81,dark)
	slab(.0,6.11,.0,19.03,7.47,19.03,4.73,cloth)
	slab(.0,10.87,.0,18.07,2.81,18.07,4.44,fur,PELT)
	slab(.0,11.94,.0,18.67,1.61,18.67,4.71,ALMOND,PELT)
	for i in 16:
		push(Vector3.ZERO,Vector3(.0,i*22.5,.0))
		box(.0,5.93,9.13,3.87,6.97,1.77,
			cloth.lerp(dark,float(i%2)*.13),0,Vector3(.0,.0,.0))
		box(.0,1.61,9.33,3.94,1.47,1.63,YOLK,BR)
		box(.0,9.21,9.24,3.91,.56,1.31,GOLD,BR)
		box(.0,10.73,9.17,3.91,2.37,1.34,fur,PELT)
		_rivet(.0,10.77,10.01,1.17,YOLK)
		if i in [2,6,10,14]:
			box(.0,7.61,10.31,3.13,2.61,1.21,GOLD,BR)
			box(.0,7.63,10.87,1.77,1.77,1.37,LUSTRE,BR,Vector3(0,0,45))
			ring(.0,5.67,10.96,2.03,.81,.77,YOLK,BR)
		if i in [0,4,8,12]:
			motif(["...###..","..#...#.","..#.##.#","...#..#."],Vector3(.0,6.61,10.27),1.08,.79,YOLK,BR)
			for side:int in [-1,1]:
				motif(["..##.","##..#","..##."],Vector3(3.47*side,4.71,9.97),.81,.91,LUSTRE,BR)
		pop()
	joint(J.TABOR,Vector3(.0,12.37,.0))
	slab(.0,12.57,.0,17.27,1.27,17.27,4.11,ALABASTER,PELT)
	push(Vector3(.0,13.21,.0),Vector3(-90,0,0))
	ring(.0,.0,.0,6.11,.81,.61,YOLK,BR,12)
	mask(.0,.0,.0,9.91,9.91,.43,2.31,dark)
	mask(.0,.0,.41,4.07,4.07,.34,.91,light,GEM)
	for i in 3:
		push(Vector3.ZERO,Vector3(0,0,i*120))
		box(.0,3.51,.31,2.54,2.53,.51,YOLK,BR,Vector3(0,0,45))
		box(1.44,3.26,.33,2.73,1.31,.54,YOLK,BR,Vector3(0,0,-27))
		box(.0,3.51,.64,1.31,1.33,.33,light,LIT,Vector3(0,0,45))
		pop()
	pop()
	# Port order drives the alternating left and right strikes on the drum.
	for s:int in [-1,1]:
		tip(Vector3(5.74*s,14.09,.14))
	for i in 6+rank*2:
		var a:=TAU*i/(6.+rank*2.)
		var dst:=Vector3(6.47*sin(a),14.11+.71*sin(3*a),4.71*cos(a))
		joint(J.STRIKE,dst)
		box(dst.x,dst.y,dst.z,.81,2.47,.77,OPAL if path==2 else LUSTRE,CORE,Vector3(21*cos(a),.0,-37*sin(a)))
		box(dst.x,dst.y+2.47,dst.z,.77,.87,.73,ICE_BLUE if path==2 else TANGERINE,LIT)
	pop()

func _strike(s:int,cloth:Color,dark:Color,fur:Color) -> void:
	var p:=Vector3(s*8.37,20.11,-1.61)
	var end:=Vector3(s*5.74,16.33,12.41)
	joint(J.MALLET,p)
	along(p,end)
	mask(.0,.0,-2.61,8.31,8.61,11.91,2.01,dark)
	mask(.0,.0,-2.11,8.77,8.94,9.61,2.11,cloth,PELT)
	mask(.0,.0,-4.91,9.37,9.41,2.37,2.03,YOLK,BR)
	mask(.0,.0,1.11,8.41,7.91,4.87,1.87,cloth)
	mask(.0,.0,2.67,8.34,8.37,2.17,1.99,fur,PELT)
	mask(.0,.0,5.01,6.91,6.67,4.34,1.41,cloth)
	if rank>=2:
		mask(.0,.0,-.77,9.31,9.11,3.87,2.03,GOLD,BR)
		ring(.0,.0,1.27,4.21,.91,1.27,YOLK,BR)
		for i in 8:
			push(Vector3.ZERO,Vector3(.0,.0,i*45))
			box(.0,4.74,-.61,1.73,.81,1.74,dark,0,Vector3(0,45,0))
			pop()
	pop()
	push(end)
	mask(.0,.17,.0,7.84,6.11,6.61,1.64,cloth,PELT)
	for i in range(-1,2):
		box(i*2.33,-.57,2.11,2.61,4.31,3.91,fur,PELT)
		box(i*2.27,-.93,3.81,1.47,2.91,1.81,YOLK,BR,Vector3(-11,0,0))
	_tufts(Vector3(-3.4,1.81,2.47),Vector3(3.4,1.61,2.41),4,2.47,fur)
	pop()

func _lion_hide(cloth:Color,dark:Color,fur:Color) -> void:
	joint(J.BODY)
	for s:int in [-1,1]:
		push(Vector3(s*7.61,0,-7.41),Vector3(0,16*s,0))
		mask(.0,8.47,.0,8.91,12.31,11.77,2.27,dark)
		mask(.0,6.47,.41,9.47,6.77,9.41,1.67,cloth)
		mask(.0,2.47,.87,8.91,4.94,10.11,1.71,fur,PELT)
		for i in range(-1,2):
			box(i*2.47,1.71,6.14,1.74,2.94,2.17,YOLK,BR,Vector3(-9,0,0))
		_tufts(Vector3(-4.31,3.57,5.61),Vector3(4.31,3.41,5.47),4,2.77,fur)
		pop()
	slab(.0,15.61,-6.17,20.67,15.17,16.31,4.11,dark)
	joint(J.RUFF,Vector3(.0,22.47,-3.11))
	for i in 3:
		var w:=22.31-i*1.61
		var y:=10.67+5.11*i
		push(Vector3(.0,y,-6.71),Vector3(-12,0,0))
		slab(.0,.0,.0,w,3.73,16.74,3.37,fur,PELT)
		slab(.0,2.47,.0,w+.41,4.41,17.11,3.71,cloth)
		slab(.0,4.61,.0,w-.61,1.11,16.61,3.61,YOLK,BR)
		_tufts(Vector3(-w*.39,-1.11,-8.41),Vector3(w*.39,-1.11,-8.41),7,2.94,fur)
		for s:int in [-1,1]:
			_tufts(Vector3(s*w*.47,-.71,-6.11),Vector3(s*w*.47,.0,4.41),5,2.84,fur)
			push(Vector3(s*w*.51,2.81,-1.11),Vector3(0,s*90,0))
			motif(["..###..",".#...#.","#..##.#",".##..#."],Vector3.ZERO,.91,1.41,YOLK,BR)
			pop()
		pop()
	joint(J.PLUME_TAIL,Vector3(0,13.41,-11.81))
	strip([Vector3(0,13.41,-11.81),Vector3(0,14.67,-16.11),Vector3(0,18.97,-18.91),
		Vector3(0,22.41,-18.11)],4.77,4.73,fur,PELT,1.34)
	push(Vector3(.0,22.17,-16.84),Vector3(0,0,-14))
	slab(.0,.0,.0,8.61,8.11,9.71,2.11,cloth,PELT)
	for s:int in [-1,1]:
		push(Vector3(s*3.41,.0,.0),Vector3(.0,90*s,.0))
		ring(.0,.0,.0,4.61,1.74,1.91,fur,PELT)
		ring(.0,.0,.91,2.74,1.31,1.74,YOLK,BR)
		mask(.0,.0,.71,4.11,4.21,3.91,1.04,dark)
		pop()
	pop()


func _lion_face(cloth:Color,dark:Color,fur:Color,light:Color) -> void:
	joint(J.SHISHI)
	slab(.0,.0,-1.61,25.17,15.11,17.61,4.17,dark)
	slab(.0,1.71,-.61,25.41,12.67,20.91,4.41,cloth)
	slab(.0,7.37,-1.14,21.47,5.61,17.91,3.91,cloth,PELT)
	slab(.0,9.71,-1.47,14.44,3.81,11.11,3.71,cloth)
	mask(.0,2.11,8.67,10.47,13.37,5.37,2.17,cloth)
	_disk(Vector3(.0,7.44,9.81),3.16,2.71,light,YOLK)
	# A tapered unicorn horn is the central finial.
	push(Vector3(.0,10.61,1.71),Vector3(-17,0,0))
	for i in 4:
		var w:=6.14-1.27*i
		slab(.0,1.11+i*2.07,.0,w,2.71,w,w*.24,GOLD,BR)
		slab(.0,.21+i*2.07,.0,w+.54,.73,w+.54,w*.26,YOLK,BR)
	box(.0,8.91,.0,1.81,1.53,1.73,LUSTRE,BR)
	pop()
	for s:int in [-1,1]:
		# Outer ears with hand-sewn halves.
		joint(J.SHISHI)
		push(Vector3(11.81*s,7.91,-1.11),Vector3(-11,27*s,-24*s))
		mask(.0,.0,.0,8.67,9.27,6.41,2.07,cloth)
		mask(.0,.31,3.11,6.61,6.74,1.41,1.57,dark)
		ring(.0,.0,3.71,3.21,.91,1.44,YOLK,BR)
		for i in 10:
			var a:=TAU*i/10
			box(sin(a)*4.17,cos(a)*4.31,3.17,3.11,2.87,3.44,fur,PELT,Vector3(.0,.0,27*i))
		pop()
		# Brocade tails and a tiny bell below each ear.
		var tassel:=Vector3(s*16.87,2.51-rank,-1.81)
		strip([Vector3(s*12.11,6.41,-1.61),tassel,tassel+Vector3(s*1.11,-3.61,-2.37)],2.41,2.94,dark,PELT)
		for k in (2 if rank>1 else 1):
			var end:=tassel+Vector3(s*(1.11-k*2.61),-4.11-k*1.11,-2.11-k*2.41)
			link(tassel,end,1.87,1.31,cloth,PELT)
			box(end.x,end.y,end.z,2.07,2.17,2.27,YOLK,BR,Vector3(0,0,45))
			box(end.x,end.y-1.11,end.z,1.27,1.37,1.41,light,GEM)
		# The pupils look towards the drum, under thick scalloped eyebrows.
		push(Vector3(6.61*s,2.01,9.87),Vector3(-3,14*s,0))
		mask(.0,.0,.0,11.11,10.17,3.31,2.41,dark)
		ring(.0,.0,1.17,4.64,1.47,2.41,YOLK,BR,10)
		mask(.0,.0,1.53,8.77,8.41,2.47,1.94,NIGHT)
		joint(J.LION_EYE)
		mask(.0,.0,2.41,7.87,7.61,2.11,1.81,FEATHER,Finish.EYE)
		mask(-s*.47,-.34,3.24,6.44,6.37,1.71,1.57,
			[EMERALD,VERM,CERULEAN][path],GEM)
		mask(-s*.67,-.33,3.93,4.31,5.01,1.51,1.14,NIGHT,GEM)
		box(-.41,.51,4.77,1.56,1.61,.61,PORCELAIN,Finish.EYE)
		box(-s*.37,-2.41,4.27,2.71,.91,.91,LIME if path==0 else YOLK if path==1 else OPAL,Finish.EYE)
		joint(J.SHISHI)
		var brow:=Vector3(5.61*s,8.17,2.81)
		var nose:=Vector3(-4.41*s,2.87,3.93)
		strip([nose,Vector3(1.61*s,6.37,3.87),brow,Vector3(6.61*s,3.21,2.11)],3.91,3.87,fur,PELT)
		_tufts(nose,brow,6,3.74,fur)
		_tufts(brow,Vector3(6.61*s,2.97,2.17),3,2.97,fur)
		pop()
		push(Vector3(11.97*s,-2.17,3.01),Vector3(.0,s*79,0))
		ring(.0,.0,.0,3.61,1.67,3.11,cloth,PELT)
		mask(.0,.0,1.47,6.71,6.91,1.61,1.44,dark)
		motif([".####.","#....#","#.##.#","#..#.#",".##..#","....#."],Vector3(.0,.0,2.34),.93,.83,YOLK,BR)
		_tufts(Vector3(-4.77,-3.81,1.61),Vector3(4.77,-3.47,1.91),5,2.64,fur)
		pop()
		# Whiskers in a pair of sweeping curves.
		var b:=Vector3(s*.61,-1.61,15.11)
		var c:=Vector3(s*7.27,-2.41,14.34)
		var d:=Vector3(s*11.61,-4.61,11.31)
		strip([b,c,d,d+Vector3(s*1.11,-1.67,-2.41)],3.11,2.44,fur,PELT)
		_tufts(b,c,4,2.67,fur)
		_tufts(c,d,3,2.71,fur)
		box(3.81*s,-4.11,13.71,1.84,2.67,1.77,PORCELAIN,TILE,Vector3(0,0,-9*s))
		box(3.67*s,-5.91,13.66,1.04,1.47,1.21,PORCELAIN,TILE)
		mask(1.67*s,-.21,14.21,3.61,3.27,2.81,.71,light,GEM)
		box(1.71*s,-.39,15.61,1.84,1.47,1.37,SHADOW)
	mask(.0,-.21,15.14,1.91,3.17,2.31,.61,cloth)

func _lion_mane(cloth:Color,dark:Color,fur:Color,light:Color) -> void:
	joint(J.SHISHI)
	for i in 3:
		_tufts(Vector3(-8.17,5.41-4.91*i,-10.61),Vector3(8.17,5.84-4.91*i,-10.61),6,3.43,fur)
		box(.0,6.77-4.91*i,-10.13,14.41,1.67,2.41,YOLK,BR)
	# Embroidered rosette and a pair of knotted gold cords at the nape.
	push(Vector3(0,1.31,-12.41),Vector3(0,180,0))
	for i in 8:
		push(Vector3.ZERO,Vector3(0,0,45*i))
		box(.0,3.77,.0,2.87,4.67,2.41,dark,PELT,Vector3(0,0,11))
		box(.0,3.71,.47,1.94,3.67,2.14,cloth,PELT,Vector3(0,0,11))
		box(.0,5.14,1.44,1.31,1.31,.81,YOLK,BR,Vector3(0,0,45))
		pop()
	_disk(Vector3(0,0,1.61),2.87,1.97,light,YOLK)
	pop()
	for s:int in [-1,1]:
		joint(J.SHISHI)
		strip([Vector3(2.17*s,4.11,-12.71),Vector3(6.41*s,6.11,-13.41),
			Vector3(9.11*s,4.61,-12.31),Vector3(8.71*s,1.41,-11.71),
			Vector3(4.74*s,-.71,-12.71)],.97,1.14,YOLK,BR,.31)
		push(Vector3(13.74*s,-4.11,3.61))
		joint(J.TASSEL)
		box(.0,-1.87,.0,1.11,5.37,1.31,dark)
		mask(.0,-2.03,.0,2.97,2.87,2.81,.67,YOLK,BR)
		mask(.0,-3.71,.0,2.37,1.67,2.41,.51,GOLD,BR)
		for i in range(-1,2):
			box(i*1.31,-6.41,.04,1.61,5.11,2.91,
				cloth if i!=0 else dark,PELT,Vector3(-6,.0,i*14.))
			box(i*1.77,-8.67,.33,1.57,1.61,2.77,YOLK,BR)
		pop()
		var p:=Vector3(s*6.17,8.31,-6.91)
		joint(J.STREAM,p)
		var n:=1 if rank==1 else 2 if rank<4 else 3
		for i in n:
			var extent:=5.11+rank-i*3.71
			var bend:=[Vector3(.0,.0,.0),Vector3(.41*s,extent*.67,-4.41),
				Vector3(s*2.61,extent,-10.47),Vector3(4.17*s,extent-.61,-14.11),
				Vector3(6.61*s,extent-4.74,-17.61),Vector3(9.41*s,extent-6.41,-18.41),
				Vector3(11.41*s,extent-7.61,-17.11),Vector3(11.91*s,extent-10.41,-14.11)]
			push(p+Vector3(1.47*s*i,-2.31*i,0),Vector3(0,i*s*-9,0))
			for k in range(1,bend.size()):
				var w:=3.11-k*.17
				link(bend[k-1],bend[k],w,1.61,cloth if i==0 else YOLK if i==1 else light,PELT)
				if i==0:
					var edge:=Vector3(s*.87,.37,.37)
					link(bend[k-1]+edge,bend[k]+edge,.61,.71,YOLK,BR)
			var q:Vector3=bend.back()
			mask(q.x,q.y,q.z,2.61,2.74,2.71,.64,YOLK,BR)
			for k in 3:
				link(q,q+Vector3(s*(1.+k),-4.11,-2.41+.7*k),1.31,1.37,cloth,PELT)
			pop()
		if rank>=2:
			joint(J.SHISHI)
			push(Vector3(s*6.41,12.81,.77),Vector3(-9,0,-s*17))
			link(Vector3(.0,-6.71,.0),Vector3.ZERO,3.21,3.61,YOLK,BR)
			_lozenge(Vector3.ZERO,5.44,8.37,light)
			if rank>=3:
				for k in 3:
					var to:=Vector3((.87+3.91*k)*s,10.73-k*1.94,-2.81-k*3.11)
					_feather(Vector3.ZERO,to,3.61,cloth,YOLK,2.17)
					if path!=0:
						var u:=to+Vector3(1.73*s,3.41,-2.61)
						_feather(to,u,2.47,YOLK if path==1 else light,FEATHER,1.61)
			pop()
		if path==1:
			joint(J.TASSEL,Vector3(s*13.31,-8.41,-5.87))
			push(Vector3(s*14.31,-11.47,-6.41),Vector3(-21,34*s,0))
			mask(.0,.0,.0,9.67,8.11,4.41,1.93,cloth)
			_tufts(Vector3(-4.61,-3.47,2.04),Vector3(4.61,-3.31,2.06),5,2.61,fur)
			_lozenge(Vector3(.0,.0,2.11),5.17,7.37,TANGERINE)
			_feather(Vector3.ZERO,Vector3(7.41*s,8.61,-3.91),3.81,YOLK,TANGERINE,2.27)
			pop()
		elif path==2:
			joint(J.TASSEL,Vector3(s*14.01,-7.31,-6.61))
			push(Vector3(s*15.91,-9.41,-6.61),Vector3(.0,s*27,s*11))
			_disk(Vector3.ZERO,5.61,3.44,BLUE_STEEL,YOLK)
			ring(.0,.0,2.71,3.41,.71,.81,OPAL,LIT)
			mask(.0,.0,3.11,5.11,5.27,2.77,1.17,YOLK,BR)
			pop()

func _lion_jaw(cloth:Color,dark:Color,fur:Color) -> void:
	joint(J.SHISHI)
	mask(.0,-4.61,9.41,15.47,9.84,6.41,2.41,CACAO)
	joint(J.LION_JAW,Vector3(.0,-5.47,4.71))
	mask(.0,-8.74,8.11,17.67,5.91,11.71,1.31,dark)
	mask(.0,-9.19,11.97,13.31,3.11,7.11,.83,cloth)
	slab(.0,-8.01,12.61,12.44,1.31,5.11,1.24,SCARLET)
	slab(.0,-7.17,13.11,7.81,2.07,4.91,1.14,BLUSH,PELT)
	_tufts(Vector3(-7.61,-10.11,15.11),Vector3(7.61,-10.11,15.11),7,3.93,fur)
	for s:int in [-1,1]:
		_tufts(Vector3(7.11*s,-9.91,13.81),Vector3(9.37*s,-5.74,10.61),4,2.84,fur)
		box(5.71*s,-7.47,14.41,1.71,2.11,1.67,PORCELAIN,TILE,Vector3(0,0,14*s))
		box(5.67*s,-6.44,14.36,1.07,1.47,1.11,PORCELAIN,TILE)


# Swordfish school. The sword, wrapping and both paws share a real hilt pivot.
const HILT := Vector3(6.21,20.61,11.37)

func _otter() -> void:
	var robe:=MARINE if path==0 else DUSK if path==1 else BAY
	var stitch:=SAPPHIRE if path==0 else IRIS if path==1 else VIRIDIAN
	var shine:=CERULEAN if path==0 else ORCHID if path==1 else YOLK
	var fish:=COBALT if path==0 else IRIS if path==1 else VERM
	var fin:=YOLK if path!=1 else OPAL
	var glint:=ICE_BLUE if path!=2 else LEMON
	_samurai(robe,stitch,shine)
	_muzzle(robe,stitch,shine)
	_bucket(glint,fish)
	_katana(robe,fish,fin,glint)

func _breakers(c:Vector3,scale:float,cloth:Color) -> void:
	motif([".....##.....","....#..#....","..###..###..","##...##...##",".####..####."],c,scale,.51,cloth,PELT)

func _samurai(robe:Color,stitch:Color,shine:Color) -> void:
	joint(J.BODY)
	for s:int in [-1,1]:
		push(Vector3(-.47+6.41*s,.0,-1.41*s),Vector3(0,19*s,0))
		slab(.0,4.87,.0,5.87,7.47,6.01,1.37,WALNUT,PELT)
		slab(.0,1.87,1.71,6.41,3.74,9.41,1.53,TOAST,PELT)
		for i in range(-1,2):
			mask(1.83*i,1.26,6.44,2.11,2.51,3.44,.51,WALNUT if i==1 else TOAST,PELT)
			box(1.81*i,1.74,7.87,1.07,.64,1.04,BISCUIT,PELT)
		pop()
	# Pleated skirt panels.
	slab(.0,9.61,-.67,19.31,10.44,14.73,3.61,robe,PELT)
	slab(.0,18.91,-1.61,16.61,15.31,12.91,3.17,stitch,PELT)
	for i in 12:
		var a:=30*i
		push(Vector3(.0,13.47,-.41),Vector3(.0,a,.0))
		push(Vector3(0,-4.31,8.37),Vector3(-17,0,0))
		box(.0,.0,.0,5.71,10.67,1.91,robe if i%2==0 else stitch,PELT)
		box(.0,-4.97,.0,6.11,1.04,2.21,stitch if rank==1 else YOLK,PELT if rank==1 else BR)
		if i%3==0: _breakers(Vector3(.0,-2.41,1.03),.71,FEATHER)
		else: motif(["..##.","##..#","..##."],Vector3(.0,-3.11,1.04),.91,1.1,ALABASTER,PELT)
		box(-2.19,.0,.91,.76,8.61,.47,robe,PELT)
		pop()
		pop()
	# Double-crossed lapels, sash and knotted rope.
	push(Vector3(0,19.81,-8.21),Vector3(0,180,0))
	mask(0,0,0,9.41,8.11,1.31,1.97,robe,PELT)
	_breakers(Vector3(0,0,.91),.74,FEATHER)
	for s:int in [-1,1]:
		strip([Vector3(.0,-4.41,.0),Vector3(4.11*s,-2.71,.0),Vector3(4.77*s,2.11,.0),
			Vector3(.0,4.37,.0)],.67,.91,shine,GLASS,.31)
	pop()
	for s:int in [-1,1]:
		push(Vector3(s*2.71,21.11,5.81-.31*s),Vector3(0,0,-s*34))
		box(.0,.0,.0,6.74,15.67,3.61,robe,PELT)
		box(-s*2.77,.07,1.41,1.31,15.67,1.34,ALABASTER,PELT)
		box(-s*1.61,.11,1.34,.67,15.41,1.41,stitch)
		if rank>=2:
			box(s*2.84,.0,1.67,.81,14.97,1.17,GOLD,BR)
		pop()
	slab(.0,14.44,-.27,19.91,3.91,16.11,4.11,INK_BLUE)
	slab(.0,14.47,-.11,20.41,2.37,16.31,4.61,ALMOND,PELT)
	for i in range(-4,5):
		box(i*1.67,14.41,8.11-.23*absf(i),2.47,2.31,1.61,ALABASTER,PELT,Vector3(0,0,23))
	joint(J.KNOT,Vector3(.0,14.47,8.47))
	for s:int in [-1,1]:
		push(Vector3(2.41*s,14.41,8.77),Vector3(0,0,23*s))
		ring(.0,.0,.0,1.54,1.07,1.57,FEATHER,PELT)
		pop()
		var tip_p:=Vector3(3.71*s,9.61+.74*s,10.67)
		strip([Vector3(.0,14.61,8.77),Vector3(s*2.41,12.67,9.21),tip_p],1.17,1.54,ALABASTER,PELT)
		box(tip_p.x,tip_p.y,tip_p.z,2.11,1.61,1.67,GOLD,BR)
		box(tip_p.x,tip_p.y-1.41,tip_p.z,2.41,2.11,1.97,ALABASTER,PELT)
	mask(.0,14.61,9.11,3.74,3.47,2.91,.81,FEATHER,PELT)
	# A scarf lined with embroidered foam curls.
	joint(J.DIVER,Vector3(.0,24.11,-4.41))
	for s:int in [-1,1]:
		push(Vector3(s*8.11,20.14,-3.61),Vector3(19,s*73,14*s))
		box(.0,.0,.0,10.71,12.31,4.37,robe,PELT)
		mask(.0,3.91,1.37,12.47,7.74,3.73,1.87,stitch,PELT)
		_breakers(Vector3(.0,-1.61,2.91),.87,FEATHER)
		if rank>=2:
			box(.0,4.87,2.11,12.71,2.61,4.11,robe,PELT)
			box(.0,5.77,3.61,11.17,.87,1.03,YOLK,BR)
			_lozenge(Vector3(.0,3.81,4.17),4.47,6.61,shine)
		pop()
		var p:=Vector3(5.77*s,22.87,-5.14)
		var end:=Vector3(s*(9.71+rank),12.74-.57*rank,-11.11-rank)
		along(p,end)
		var d:=p.distance_to(end)
		box(.0,.0,.0,9.74,3.14,d,robe,PELT)
		box(.0,-1.47,.0,8.91,1.21,d*.91,stitch,PELT)
		for i in range(-2,3):
			box(i*1.97,-1.73,d*.21-absf(i)*.77,1.17,1.41,d*.27,FEATHER,PELT)
			box(i*1.94,-1.77,d*.31,1.34,1.54,d*.07,YOLK if rank>1 else FEATHER,PELT)
		box(.0,.0,d*.41,10.11,3.73,1.61,ALABASTER,PELT)
		if rank>=3:
			box(.0,.71,d*.54,10.47,4.37,2.21,YOLK,BR)
			box(.0,.77,d*.71,10.67,3.61,d*.33,stitch,PELT)
		pop()
	if rank>=2:
		joint(J.SURF,Vector3(.0,24.11,-6.67))
		push(Vector3(.0,18.31,-10.61),Vector3(-13,180,0))
		mask(.0,.0,.0,12.47,15.11,3.71,2.71,robe,PELT)
		ring(.0,.0,2.07,4.11,.91,1.17,YOLK,BR,12)
		_breakers(Vector3(.0,.0,2.17),.63,FEATHER)
		if rank>=3:
			for s:int in [-1,1]:
				var p:=Vector3(7.41*s,-2.31,.0)
				for i in 3:
					_feather(p,Vector3((14.41+i*2.41)*s,(11-i*4.91),7.41),3.71,stitch,shine)
		pop()

func _muzzle(robe:Color,stitch:Color,shine:Color) -> void:
	push(Vector3(-1.87,33.17,-.11),Vector3(-11,-6,5))
	joint(J.OTTER)
	slab(.0,.0,-.81,20.41,13.67,15.87,3.74,WALNUT,PELT)
	slab(.0,.0,.0,19.67,14.41,17.61,3.84,TOAST,PELT)
	slab(.0,6.91,-.11,15.97,4.77,14.41,3.11,TOAST,PELT)
	slab(.0,8.71,-.77,11.61,3.77,11.91,2.77,WALNUT,PELT)
	slab(.0,-4.67,2.67,17.11,6.91,14.71,3.11,BISCUIT,PELT)
	slab(.0,-5.47,3.41,14.44,5.71,13.67,3.17,ALMOND,PELT)
	_tufts(Vector3(-5.61,-6.47,9.61),Vector3(5.61,-6.47,9.61),5,2.87,ALMOND)
	for k in 6:
		var side:=(-1 if k%2 else 1)
		box(side*(1.41+k*.71),9.71-k*.41,1.94-k,2.67,1.87,4.11,TOAST,PELT,Vector3(-13,0,-side*17))
	mask(.0,-3.91,10.61,7.31,2.91,1.41,.61,CACAO)
	mask(.0,-3.81,11.14,4.33,1.47,1.11,.41,BLUSH)
	for s:int in [-1,1]:
		# Rounded ears and angular ginger guard hairs.
		push(Vector3(9.77*s,4.91,1.14),Vector3(0,s*23,-s*17))
		mask(.0,.0,.0,6.67,6.34,5.47,1.47,WALNUT,PELT)
		mask(.0,.0,2.37,4.11,4.17,1.61,.97,CACAO,PELT)
		mask(.0,-.77,2.94,3.07,1.71,1.03,.44,TOAST,PELT)
		pop()
		for i in 4:
			box(s*(8.77-.37*i),-.41-i*1.71,4.61+.37*i,3.21,2.27,3.44,
				TOAST.lerp(BISCUIT,.19*i),PELT,Vector3(0,0,-s*(11+i*7)))
		for j in (2 if rank==1 else 3):
			var root:=Vector3(8.41*s,.21-1.74*j,5.17)
			var end:=root+Vector3((3.07+.44*rank-.47*j)*s,-1.41-j,-1.41)
			link(root,end,2.21,2.17,WALNUT if j<1 else BISCUIT,PELT)
			box(end.x,end.y,end.z,1.61,1.71,1.81,TOAST if j==0 else ALMOND,PELT,Vector3(0,0,s*39))
		push(Vector3(4.44*s,1.47,8.11),Vector3(.0,s*16,0))
		joint(J.OTTER_EYE)
		mask(.0,.0,.0,5.31,5.47,2.84,1.27,ALABASTER,PELT)
		mask(-.41*s,.21,.91,4.11,4.61,2.77,1.14,CACAO,GEM)
		mask(-.41*s,.33,1.84,3.61,3.67,1.97,.81,NIGHT,Finish.EYE)
		box(.21-.61*s,1.01,2.87,1.31,1.37,.61,FEATHER,Finish.EYE)
		box(-.77*s,-1.14,2.64,1.47,.61,.61,WALNUT)
		joint(J.OTTER)
		box(.0,2.27,2.11,6.41,1.41,2.11,CACAO,PELT,Vector3(0,0,s*19))
		pop()
		push(Vector3(3.14*s,-2.03,10.14),Vector3(0,s*11,0))
		mask(.0,.0,.0,7.11,5.47,5.87,1.34,ALABASTER,PELT)
		for i in 3:
			box(.67*s+i*.77*s,.61-.77*i,2.97,.57,.67,.47,BISCUIT,PELT)
		var p:=Vector3(2.41*s,.11,2.17)
		joint(J.WHISKER_TIP,p)
		for i in range(-1,2):
			strip([p,p+Vector3(3.01*s,i*1.41,.47),p+Vector3(s*6.11,i*2.11-.71,.66)],
				.54,.43,FEATHER,PELT,.51)
		pop()
		joint(J.OTTER)
	mask(.0,-.11,12.61,4.61,3.11,2.61,.77,CACAO,PELT)
	box(.0,.71,13.81,2.11,.74,.61,WALNUT)
	box(.0,-1.71,13.31,.79,1.91,.67,CACAO)
	slab(.0,6.74,-.31,20.41,3.81,17.41,3.47,FEATHER,PELT)
	mask(.0,6.34,7.47,13.77,4.31,3.41,1.07,ALABASTER,PELT)
	_breakers(Vector3(.0,6.37,9.17),.81,stitch)
	for s:int in [-1,1]:
		var knot:=Vector3(-6.47,6.41,-5.61)
		joint(J.OTTER)
		push(Vector3(0,0,-8.91),Vector3(0,180,0))
		_tufts(Vector3(.0,-4.71,.0),Vector3(s*7.71,-3.67,-1.87),4,2.57,WALNUT)
		box(2.11*s,6.67,.0,6.77,.81,1.61,stitch,PELT)
		if s==1: mask(5.41,6.17,.51,5.41,4.77,3.91,1.27,FEATHER,PELT)
		pop()
		joint(J.KNOT,knot)
		var a:=knot+Vector3(-2.11,3.84*s,-5.11)
		var b:=a+Vector3(-4.11,2.61,-4.41)
		var c:=b+Vector3(-3.81,-2.11*(2+s),-.87)
		strip([knot,a,b,c,c+Vector3(-3.21,-1.17*s,.87)],3.74,2.14,
			FEATHER if s==1 else ALABASTER,PELT,.87)
		link(c,c+Vector3(-1.07,-.41*s,.34),3.91,2.51,robe)
	if rank>=2:
		joint(J.OTTER)
		box(.0,9.04,8.81,7.37,.91,1.14,YOLK,BR)
		for s:int in [-1,1]:
			strip([Vector3(.0,8.41,8.74),Vector3(4.74*s,10.37,7.94),
				Vector3(6.71*s,14.11,6.17),Vector3(6.61*s,16.11,4.61)],
				1.67,1.87,YOLK,BR,.71)
		_lozenge(Vector3(.0,10.71,8.11),4.17,5.91,shine)
		if rank>=3:
			for i in range(-1,2):
				_feather(Vector3(.0,9.41,4.47),Vector3(i*5.71,17.71-absf(i)*2.11,-2.71),3.17,stitch,shine,2.11)
	pop()


func _bucket(glint:Color,fish:Color) -> void:
	joint(J.BODY)
	push(Vector3(-11.67,.0,5.11),Vector3(.0,-21,.0))
	slab(.0,4.41,.0,8.41,8.81,8.41,2.13,WALNUT,PELT)
	for i in 10:
		push(Vector3.ZERO,Vector3(0,36*i,0))
		box(.0,4.87,4.17,2.97,9.71,1.11,
			OAK if i%2==0 else CEDAR,PELT,Vector3(-4,0,0))
		for h:float in [1.47,7.47]:
			box(.0,h,4.77,3.44,1.07,.91,GOLD,BR)
			_rivet(.0,h,5.14,.71,LUSTRE)
		pop()
	box(.0,8.81,5.41,5.41,3.91,.64,ALABASTER,PELT)
	box(.0,9.77,3.77,5.41,.67,4.11,ALABASTER)
	_breakers(Vector3(.0,8.77,5.77),.37,SAPPHIRE)
	for i in range(-1,2):
		var p:=Vector3(i*2.07,7.11,-i*.91)
		joint(J.CATCH,p)
		push(p,Vector3(i*17,0,-i*21))
		mask(.0,1.44,.0,2.81,6.11,3.11,.71,fish)
		mask(.0,1.37,.61,1.97,5.91,2.31,.51,glint,GEM)
		for s:int in [-1,1]:
			box(s*.77,5.44,.0,1.41,3.77,1.61,YOLK,BR,Vector3(0,0,-34*s))
			box(s*1.11,2.41,.81,.81,1.47,1.41,FEATHER,GLASS,Vector3(0,0,14*s))
		pop()
	pop()

func _katana(robe:Color,fish:Color,fin:Color,glint:Color) -> void:
	joint(J.FISH,HILT)
	for s:int in [-1,1]:
		var from:=Vector3(7.11*s,22.61,4.74)
		var hand:=HILT+Vector3(s*1.47,s*2.41,s*.67)
		along(from,hand)
		var n:=from.distance_to(hand)
		mask(.0,.0,-.13*n,7.37,7.47,n*.91,1.44,robe,PELT)
		mask(.0,.0,.14*n,6.71,7.11,n*.37,1.47,ALABASTER,PELT)
		mask(.0,.0,.24*n,6.81,7.34,.77,1.67,robe)
		mask(.0,.0,.41*n,4.34,4.61,n*.47,1.07,TOAST,PELT)
		pop()
		push(from.lerp(hand,.14)+Vector3(-1.77,.0,3.84),Vector3(-3,17*s,-11*s))
		_breakers(Vector3.ZERO,.57,FEATHER)
		pop()
	push(HILT,Vector3(7,0,-23))
	mask(.0,.0,.0,2.41,16.41,2.61,.57,robe)
	for i in range(-3,4):
		box(.0,i*1.91,1.16,1.14,1.11,.77,ALABASTER,PELT,Vector3(0,0,45))
	mask(.0,-7.41,.0,3.74,2.47,3.71,.64,GOLD,BR)
	mask(.0,-7.47,1.61,1.81,1.41,.73,.31,fin,GEM)
	for s:int in [-1,1]:
		var y:=s*2.37
		mask(s*.41,y,.0,5.77,4.41,6.11,1.11,TOAST,PELT)
		for i in range(-1,2):
			box(.11*s,y+i*1.31,2.97,4.71,1.14,2.11,TOAST.lightened(.13),PELT)
			box(-1.97*s,y+i*1.31,3.71,.91,.77,1.14,BISCUIT,PELT)
		var end:=Vector3(s*7.11,6.91,0)
		strip([Vector3(.0,5.71,.0),Vector3(3.84*s,5.44,.0),Vector3(5.87*s,5.91,.0),end],
			3.37,1.91,YOLK,BR,.81)
	mask(.0,5.97,.0,4.41,4.41,4.73,1.04,GOLD,BR)
	_lozenge(Vector3(.0,6.31,2.17),3.41,4.61,glint)
	# Salmon-like silver scales step up towards an open mouth.
	var roles:=[2.11,2.61,3.47,4.44,5.11,5.74,5.84,5.31,4.71,3.71,2.11]
	var length:=2.11+.21*rank
	for i in roles.size():
		var w:float=roles[i]
		var y:=7.71+i*length
		var x:=-1.31*sin(.32*i)
		var h:=length*1.11
		box(x,y,-.27,w*1.94,h,w*1.41,fish,GEM)
		box(x+.34*w,y,.0,w*1.31,h,w*1.41,glint,GEM)
		box(x-.31*w,y,.0,w*.71,h,w*1.51,fish.lightened(.21),GLASS)
		for s:int in [-1,1]:
			box(x+.07*w,y,w*.74*s,w*.47,h*.71,.64,
				ICE_BLUE if i%2==0 else FEATHER,GLASS)
			if i>1 and i<7:
				box(x-.61*w,y+.24*length,.74*w*s,1.41,.61,.47,FEATHER,Finish.EYE)
			if rank>=2:
				box(x+.87*w,y-.31*length,.69*w*s,1.34,1.14,.84,YOLK,BR,Vector3(0,0,45))
		if i<9:
			box(x+w,y,.0,.67,h,1.47,glint,LIT)
		if i>=2 and i<=6:
			var end:=Vector3(x-w-.84*(i-2),y-3.87+.11*i,.0)
			link(Vector3(x-.74*w,y+.71,.0),end,1.41,1.91,fin,BR)
			box(end.x,end.y,.0,1.61,1.41,1.11,glint,LIT)
	var y:=7.71+length*9
	mask(.11,y+1.61,.0,6.41,4.11,5.41,1.01,fish,GEM)
	mask(2.47,y+3.71,.0,2.91,4.41,3.91,.64,glint,GEM)
	mask(-.37,y+3.41,.0,2.91,2.41,3.54,.54,INK_BLUE)
	mask(-1.67,y+4.77,.0,2.41,4.47,3.47,.71,fish,GEM)
	box(-1.67,y+6.97,.0,2.41,.97,3.41,glint,LIT)
	box(.71,y+4.44,.0,1.41,1.17,3.11,FEATHER,TILE,Vector3(0,0,33))
	for s:int in [-1,1]:
		link(Vector3(1.41,y+2.61,s*1.73),Vector3(3.41,y+.47,s*4.61),.81,.77,YOLK,BR)
		link(Vector3(3.41,y+.47,s*4.61),Vector3(2.47,y-3.81,s*5.11),.67,.63,glint,LIT)
	tip(Vector3(-.71,y+7.49,.0))
	for s:int in [-1,1]:
		joint(J.FISH)
		push(Vector3(-1.41,y-.37,2.61*s),Vector3(.0,90*(1-s),.0))
		mask(.0,.0,.0,3.71,3.71,2.41,.91,FEATHER,TILE)
		mask(.0,.21,.87,2.61,2.71,1.61,.64,NIGHT,GEM)
		box(-.47,.84,1.71,.91,.87,.71,FEATHER,Finish.EYE)
		pop()
		strip([Vector3(-4.61,y-2.71,3.47*s),Vector3(-1.71,y-4.81,4.11*s),
			Vector3(1.47,y-4.91,4.17*s),Vector3(3.11,y-3.87,3.11*s)],
			.81,.77,glint,Finish.EYE)
		joint(J.GILL)
		if path==2:
			var fin_tail:=Vector3(-1.11,11.41,s*1.31)
			for i in 3:
				_feather(fin_tail,fin_tail+Vector3(-2.11-1.87*i, -5.71-.31*i,s*(5.31-.51*i)),2.47,fin,SCARLET)
		if path==1:
			var brim:=Vector3(-1.61,y+1.67,s*1.31)
			for i in 4:
				_feather(brim,brim+Vector3(-6.41+i*1.41, 2.41+1.41*i,s*(2.31-.41*i)),1.77,fish,fin)
		var start:=Vector3(-1.11,y-5.81,s*2.61)
		_feather(start,start+Vector3(-3.17,-6.71,s*3.61),2.41,fin,glint,1.17)
		if rank>=2:
			_feather(start,start+Vector3(-6.71,-6.91,s*4.31),2.41,fish,fin,1.41)
		if rank>=3:
			for i in 3:
				var point:=Vector3(-3.91,y-2.71,s*1.14)
				var end:=point+Vector3(-9.47-i*1.01,-6.47+i*3.14,s*(3.41+i*.71))
				_feather(point,end,3.41,fish if rank==3 else fin,glint,1.77)
				if path!=0:
					_lozenge(end,2.44,4.37,fish,fin)
	joint(J.FIN_EDGE)
	# Bow spray trails back from the open fish mouth and follows the cut.
	var spray:=OPAL if path==0 else glint
	for i in 7:
		var u:=i/6.
		var drop:=Vector3(-.71-u*14.61,y+6.91+4.07*sin(PI*u)-u*4.11,sin(u*PI)*2.41)
		var size:=1.81-.74*u
		box(drop.x,drop.y,drop.z,1.81 if i<4 else size,size,size,spray if i%3 else FEATHER,
			Finish.EYE if i%3==0 else GLASS,Vector3(0,0,71*u-14))
		if i%2:
			box(drop.x-1.61,drop.y-2.11,drop.z+1.31,.81,1.61,.81,glint,GEM,Vector3(0,0,-27))
	for i in 5+rank:
		var p:=Vector3(roles[i+1]-.77*sin((i+1)*.31),8.31+(i+1)*length,.0)
		box(p.x,p.y,p.z,.67,1.14+.81*sin(.71*i),.74,glint,LIT,Vector3(0,0,9*i))
	if path!=0:
		for i in 7:
			var a:=TAU*i/7.
			box(4.11*sin(a),y+2.47+4.41*cos(a),.0,1.17,2.67,1.47,fin,LIT,Vector3(0,0,-rad_to_deg(a)))
	pop()


# Brass section. The cat works both key stacks of the saxophone as it swings.
func _jazz() -> void:
	var suit:=INK_BLUE if path==0 else DUSK if path==1 else CRIMSON
	var felt:=MARINE if path==0 else IRIS if path==1 else SCARLET
	var bow:=SCARLET if path==0 else ORCHID if path==1 else BAY
	var pulse:=CERULEAN if path==0 else OPAL if path==1 else TANGERINE
	var trim:=YOLK if path!=1 else ICE_BLUE
	_gramophone(trim,bow)
	_trousers(suit,trim)
	_fedora(felt,suit,bow,trim,pulse)
	_alto(trim,pulse,suit)
	_loudspeakers(suit,trim,pulse)

func _zigzag(center:Vector3,unit:float,tint:Color) -> void:
	motif(["...##","..##.",".##..","####.","..##.",".##..","#...."],center,unit,.67,tint,BR)

func _gramophone(trim:Color,bow:Color) -> void:
	joint(J.BASE)
	for i in 4:
		push(Vector3.ZERO,Vector3(0,45+i*90,0))
		box(.0,1.74,11.41,3.71,3.47,3.11,WALNUT,PELT)
		box(.0,.77,11.41,4.41,1.54,4.17,trim,BR)
		pop()
	slab(.0,4.21,.0,27.61,5.81,27.61,7.11,WALNUT)
	slab(.0,6.41,.0,26.91,2.11,26.91,6.41,TOAST)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		box(.0,4.41,13.61,5.77,4.97,1.61,TOAST if i%2==0 else WALNUT,PELT)
		box(.0,2.11,13.77,5.79,.67,1.47,trim,BR)
		box(.0,6.47,13.81,5.84,.77,1.44,GOLD,BR)
		if i%4==0: _zigzag(Vector3(.0,4.47,14.87),.67,trim)
		elif i%4==2:
			box(.0,4.41,14.31,2.31,5.41,1.83,trim,BR)
			_rivet(.0,4.61,15.44,1.47,INK_BLUE)
		if rank>=2:
			box(2.47,4.41,14.54,.67,2.47,.93,trim,BR)
		pop()
	push(Vector3(.0,7.31,.0),Vector3(-90,0,0))
	ring(.0,.0,.0,11.67,.74,.94,GOLD,BR,16)
	pop()
	joint(J.LP,Vector3(.0,7.41,.0))
	slab(.0,7.61,.0,21.41,.87,21.41,5.61,NIGHT)
	push(Vector3(.0,7.97,.0),Vector3(-90,0,0))
	for i in 4:
		ring(.0,.0,.0,5.11+i*1.67,1.44,.67,TAR if i%2 else NIGHT,FE,16)
	mask(.0,.0,.0,8.17,8.17,.67,1.87,bow)
	mask(.0,.0,.41,3.77,3.77,1.21,.81,trim,BR)
	box(.0,.0,.91,1.61,1.61,1.61,CHROME,FE)
	box(.0,2.67,.37,.71,1.61,.47,FEATHER)
	pop()
	joint(J.BASE)
	push(Vector3(12.71,8.44,1.11))
	mask(.0,.0,.0,3.41,3.04,3.61,.71,trim,BR)
	box(.0,1.17,.0,1.71,1.74,1.67,GOLD,BR)
	box(.0,1.91,-1.41,1.11,.87,4.91,CHROME,FE)
	mask(0,1.91,-3.61,3.11,3.11,2.77,.77,INK_BLUE,FE)
	mask(0,1.91,-4.61,3.31,3.31,.91,.81,trim,BR)
	box(.0,2.41,.0,.91,.47,1.61,bow,GEM)
	strip([Vector3(.0,1.61,.0),Vector3(-.61,1.47,4.91),Vector3(-3.61,1.11,8.41),
		Vector3(-7.71,.91,9.11)],.79,.87,trim,BR)
	box(-7.71,.91,9.11,2.91,1.47,1.77,GOLD,BR)
	box(-7.71,.11,9.11,1.31,1.67,1.11,NIGHT,FE)
	pop()

func _trousers(suit:Color,trim:Color) -> void:
	joint(J.BODY)
	for s:int in [-1,1]:
		var p:=Vector3(1.91*s,20.11,-1.31)
		var q:=Vector3(8.61*s,10.17,s*1.17)
		along(p,q)
		var d:=p.distance_to(q)
		mask(.0,.0,.0,6.41,6.71,d,1.57,INK_BLUE,PELT)
		mask(.0,.0,d*.27,6.97,7.11,2.47,1.57,suit,PELT)
		for k in [-1.,1.]:
			box(k*1.31,3.31,.0,.47,.27,d*.93,SMOKE,PELT)
			box(k*1.21,-3.31,.0,.47,.27,d*.93,SMOKE,PELT)
		pop()
		push(q,Vector3(0,s*19,0))
		mask(.0,.11,.47,5.31,3.77,5.91,.91,NIGHT,PELT)
		mask(.0,-.21,2.41,5.77,3.71,4.14,.84,FEATHER,PELT)
		for i in range(-1,2):
			box(1.67*i,-.47,4.14,1.61,2.61,1.61,ALABASTER,PELT)
		pop()
	slab(.0,20.14,-.47,13.91,5.81,11.71,2.74,suit,PELT)
	# The tail coils in the opposite direction to the bell.
	var anchor:=Vector3(-3.61,19.47,-3.61)
	var curl:=[anchor,Vector3(-9.67,16.44,-5.11),Vector3(-14.71,16.11,-6.31),
		Vector3(-18.61,17.81,-6.37),Vector3(-20.87,22.87,-6.11),
		Vector3(-20.37,27.61,-5.11),Vector3(-17.67,30.41,-3.61),
		Vector3(-13.74,30.61,-2.11),Vector3(-11.14,28.31,-.67),
		Vector3(-11.61,25.91,.87),Vector3(-14.71,25.67,1.41)]
	joint(J.BASS,anchor)
	for i in range(1,curl.size()):
		var extent:=2.31+sin(i*1.41)*.31
		var p:Vector3=curl[i]
		link(curl[i-1],p,extent,extent,NIGHT,PELT)
		box(p.x,p.y,p.z,extent,extent,extent,NIGHT,PELT)
		if i==7 or i==8:
			along(curl[i-1],p)
			box(.0,.0,.0,2.61,2.67,1.41,trim,BR)
			pop()

func _fedora(felt:Color,suit:Color,bow:Color,trim:Color,pulse:Color) -> void:
	joint(J.JAZZ)
	slab(.0,25.61,-.61,12.91,12.37,11.67,2.91,suit,PELT)
	slab(.0,27.77,-.61,15.71,6.61,11.11,3.17,ALABASTER,PELT)
	mask(.0,26.67,4.41,7.31,9.44,2.77,1.71,FEATHER,PELT)
	for s:int in [-1,1]:
		push(Vector3(s*4.17,25.11,4.77),Vector3(.0,s*13,s*24))
		box(.0,.0,.0,5.11,13.67,2.31,suit,PELT)
		box(-s*1.74,2.41,.77,2.77,7.81,1.47,felt,PELT)
		box(-s*2.11,2.47,1.53,.71,7.77,.97,trim,BR)
		pop()
		box(2.41*s,30.77,6.11,3.67,3.11,2.61,bow,PELT,Vector3(0,0,14*s))
		box(3.41*s,30.77,6.21,.87,3.87,2.41,bow,PELT)
		if rank>=3:
			var q:=Vector3(s*5.31,26.41,-4.61)
			_feather(q,Vector3(10.67*s,13.47,-10.11),6.11,felt,trim,2.47)
	mask(.0,30.77,7.41,2.94,2.47,2.87,.57,CRIMSON)
	for i in 3:
		_rivet(.0,21.47+i*2.41,6.37,1.14,trim)
	box(.0,22.41,-5.91,11.41,.74,1.41,trim,BR)
	push(Vector3(.0,24.97,-6.17),Vector3(0,180,0))
	_zigzag(Vector3.ZERO,.77,trim)
	pop()
	push(Vector3(-1.74,38.11,.0),Vector3(-13,-2,11))
	slab(.0,.77,-.47,18.73,12.11,14.74,3.41,NIGHT,PELT)
	slab(.0,.0,.77,19.44,10.11,15.31,3.31,TAR,PELT)
	slab(.0,-3.11,.61,16.74,6.34,13.91,3.01,NIGHT,PELT)
	for s:int in [-1,1]:
		joint(J.JAZZ)
		# Angular cat ears, not a conical hat silhouette.
		for i in 5:
			var w:=7.17-i*1.31
			var x:=s*(7.91+.81*i)
			box(x,4.77+i*1.54,1.71,w,2.34,w*.71,NIGHT,PELT)
			if i<4: box(x,4.61+i*1.47,1.71+w*.37,w*.64,1.87,1.61,BLUSH,PELT)
		push(Vector3(s*4.41,-.11,7.47),Vector3(.0,s*17,0))
		joint(J.JAZZ_EYE)
		mask(.0,.0,.0,6.37,4.91,3.47,1.21,FEATHER,Finish.EYE)
		mask(-.47*s,-.11,1.61,4.17,4.61,2.27,.94,pulse,GEM)
		box(-.41*s,.17,2.51,1.61,3.41,1.04,NIGHT,Finish.EYE)
		box(-.41*s+.51,.31,3.07,1.11,1.21,.74,PORCELAIN,Finish.EYE)
		joint(J.JAZZ)
		box(.0,2.04-s*.33,2.04,7.17,1.37,1.61,NIGHT,PELT,Vector3(.0,.0,s*7))
		box(.0,2.91,1.41,5.91,.57,1.31,ALMOND,PELT,Vector3(.0,.0,14*s))
		pop()
		mask(s*2.71,-3.47,8.11,6.31,4.03,5.61,.97,FEATHER,PELT)
		for i in range(-1,2):
			var v:=Vector3(s*4.71,-2.61,9.91)
			strip([v,v+Vector3(3.67*s,i*1.61,.71),v+Vector3(8.67*s,i*2.84-1.14,1.41)],
				.47,.41,ALABASTER,PELT,.61)
	mask(.0,-4.81,7.47,6.71,3.67,6.11,.91,ALABASTER,PELT)
	mask(.0,-1.71,10.71,2.47,1.81,1.33,.47,BLUSH,PELT)
	box(.0,-2.47,10.44,1.11,1.11,.91,ROSE)
	push(Vector3(-1.67,7.47,-1.67),Vector3(11,0,11))
	slab(.0,-1.41,.0,24.41,1.37,20.47,4.97,suit,PELT)
	slab(.0,-.67,.0,22.41,.71,18.61,4.34,felt,PELT)
	slab(.0,2.71,.0,16.67,7.67,14.91,3.41,felt,PELT)
	slab(.0,6.41,.0,14.41,2.81,13.84,3.41,suit,PELT)
	slab(.0,.91,.0,17.47,2.71,15.37,3.44,WALNUT,PELT)
	# A miniature quaver pinned over the velvet band.
	push(Vector3(5.14,3.11,7.17),Vector3(0,24,-13))
	var stem:=3.67+rank*.77
	box(0,stem*.5-1.47,0,.77,stem,.91,trim,BR)
	box(-.97,-1.47,0,2.61,1.77,1.11,pulse,GEM,Vector3(0,0,23))
	box(1.21,stem-1.97,0,3.11,1.27,1.11,trim,BR,Vector3(0,0,-21))
	if rank>=2:
		box(2.41,stem*.5-1.97,0,.77,stem,.91,trim,BR)
		box(1.67,-1.97,0,2.11,1.64,1.11,pulse,GEM,Vector3(0,0,23))
	pop()
	push(Vector3(-4.43,2.74,7.47),Vector3(0,-34,0))
	_zigzag(Vector3.ZERO,1.14,trim)
	pop()
	if rank>=2:
		for i in 3:
			_feather(Vector3(-6.61,.77,-1.67),Vector3(-9.61-i*2.47,11.41-i*.97,-3.11-2.11*i),
				3.71,bow if i%2==0 else felt,trim)
	if rank>=3:
		_lozenge(Vector3(.0,4.47,7.91),4.61,6.61,pulse,trim)
	pop()
	# Round amber shades rest above the brow.
	link(Vector3(-7.71,4.61,7.77),Vector3(7.71,4.61,7.77),.97,.87,trim,BR)
	for s:int in [-1,1]:
		push(Vector3(3.91*s,5.61,8.61),Vector3(-11,13*s,0))
		mask(.0,.0,.0,5.91,5.94,1.81,1.47,INK_BLUE,GEM)
		ring(.0,.0,.41,3.07,.79,1.21,trim,BR,12)
		box(-.84,1.14,.91,1.31,.77,.61,GOLD,BR)
		box(.67,-1.11,.91,2.41,.81,.17,CRIMSON,GEM,Vector3(0,0,-21))
		pop()
	pop()


const MOUTH := Vector3(-1.41,36.14,10.41)
func _alto(trim:Color,pulse:Color,suit:Color) -> void:
	joint(J.SAX,MOUTH)
	var neck:=Vector3(2.11,33.14,13.61)
	var lower:=Vector3(2.31,20.61,13.67)
	link(MOUTH,Vector3(-1.11,36.61,12.41),1.27,1.31,NIGHT,FE)
	strip([Vector3(-1.11,36.61,12.24),Vector3(.61,36.71,13.47),Vector3(1.91,35.61,13.74),neck],
		1.44,1.67,trim,BR)
	strip([neck,lower,Vector3(3.51,18.31,13.91),Vector3(6.37,17.91,14.17),
		Vector3(8.41,18.61,14.33),Vector3(9.81,21.11,14.71),Vector3(10.11,24.11,15.41)],
		2.61,2.91,GOLD,BR,1.51)
	link(neck+Vector3(.47,.0,.71),lower+Vector3(.47,.0,.71),1.67,1.71,trim,BR)
	link(neck+Vector3(-1.91,.0,.0),lower+Vector3(-1.74,.0,.0),.71,.67,YOLK,BR)
	for i in 5:
		box(2.17,21.11+i*3.07,13.74,3.44,.67,3.17,trim,BR)
	for k in 3:
		mask(7.37+k*.87,20.04+k*1.91,16.41,2.11,1.87,1.91,.44,trim,BR)
		box(7.37+k*.87,20.04+k*1.91,17.44,1.11,.91,.74,ALABASTER,TILE)
	# Bell flare. Every ring leaves the bore open.
	push(Vector3(10.17,23.87,15.41),Vector3(-57,17,-8))
	var count:=5+int(rank>=2)
	for k in count:
		var radius:=1.71+.11*k*k
		var z:=k*1.31
		ring(.0,.0,z,radius,1.11,1.67,
			trim if k==count-1 or k==1 else GOLD,BR,10)
		if k>=3: ring(.0,.0,z-.41,radius-.67,.77,1.31,WALNUT,BR,10)
	mask(.0,.0,2.11,4.11,4.31,1.41,.97,NIGHT)
	ring(.0,.0,3.71,1.91,.87,.76,pulse,LIT)
	# A rolled edge picked out against the dark mouth.
	var flare:=1.71+.11*(count-1)*(count-1)
	var lip:=1.31*(count-1)+.84
	for i in 5:
		push(Vector3.ZERO,Vector3(.0,.0,i*72+18))
		box(.0,flare,lip,2.17,1.31,.87,GOLD,BR)
		box(.0,flare,lip+.41,1.43,.77,.63,ALABASTER,TILE)
		pop()
	if rank>=2:
		for i in 8:
			push(Vector3.ZERO,Vector3(.0,.0,i*45))
			box(.0,4.61,5.77,1.04,1.61,2.17,trim,BR)
			box(.0,4.61,6.91,.84,.91,.87,pulse,LIT)
			pop()
	if rank>=3: ring(.0,.0,7.31,5.11,.77,.67,pulse,LIT,10)
	if path==2:
		for k in 4:
			push(Vector3.ZERO,Vector3(0,0,k*90+45))
			box(.0,6.34,6.17,2.61,3.91,3.87,suit,PELT)
			_lozenge(Vector3(.0,6.44,7.61),2.91,5.71,pulse,trim)
			pop()
	tip(Vector3(.0,.0,lip+.77))
	pop()
	for i in 9:
		var key:=Vector3(2.47+.37*(i%2),21.74+i*1.37,15.11)
		if _portable: joint(J.SAX,MOUTH)
		else: joint(J.SAX_KEY,key)
		box(key.x,key.y,key.z,1.11,1.11,1.47,trim,BR)
		box(key.x,key.y,key.z+.71,.74,.71,.84,FEATHER,TILE)
		link(key,Vector3(.37,key.y+.61,14.47),.44,.37,YOLK,BR)
	for s:int in [-1,1]:
		var arm:=Vector3(5.81*s,28.11,2.31)
		var bend:=Vector3(s*7.61,24.47+s*2.14,7.11)
		var paw:=Vector3(1.87+2.61*s,27.47+2.41*s,13.61)
		if _portable: joint(J.SAX,MOUTH)
		else: joint(J.PAW_ONE if s==-1 else J.PAW_TWO,paw)
		link(arm,bend,5.41,5.11,ALABASTER,PELT)
		along(bend,paw)
		var n:=bend.distance_to(paw)
		mask(.0,.0,-n*.24,5.74,5.41,n*.67,1.31,suit,PELT)
		box(.0,.0,-n*.07,5.41,5.11,1.17,trim,BR)
		mask(.0,.0,n*.14,4.61,4.74,n*.41,1.11,TAR,PELT)
		pop()
		push(paw,Vector3(.0,s*17,s*7))
		mask(.0,.0,.0,3.71,4.61,3.91,.87,ALABASTER,PELT)
		for i in range(-1,2):
			box(-s*.67,i*1.34,1.67,3.47,1.14,1.77,FEATHER,PELT)
		pop()

func _loudspeakers(suit:Color,trim:Color,pulse:Color) -> void:
	var number:=3 if rank==1 else 4 if rank==2 else 5
	for i in number:
		var p:Vector3=[Vector3(19.61,46.81,-4.71),Vector3(16.41,34.61,-3.71),
			Vector3(-17.41,50.47,-8.11),Vector3(-19.41,37.61,-8.77),Vector3(6.11,55.11,-5.41)][i]
		var u:float=[5.17,3.31,3.71,4.71,4.47][i]+.14*rank
		joint(J.SPEAKER,p)
		push(p,Vector3(-14,11*sign(p.x),[17,-31,34,-14,24][i]))
		var w:=2.*u
		box(.0,.0,-.77,w,w,5.17,WALNUT,PELT)
		box(.0,.0,.44,w+.34,w+.34,1.47,trim,BR)
		box(.0,.0,.81,w-.84,w-.84,1.77,suit,FE)
		mask(.0,.0,-3.37,w-.61,w-.61,1.11,1.07,suit,PELT)
		# Vented backs with glowing voice coils, one per cabinet.
		push(Vector3(0,0,-3.97),Vector3(0,180,0))
		mask(0,0,.0,w*.77,w*.77,.77,u*.41,NIGHT,FE)
		for k in range(-1,2):
			box(.0,k*u*.36,.41,w*(.57-.11*absf(k)),.57,.57,pulse,LIT)
		for s:int in [-1,1]:
			box(s*u*.87,.0,.0,.77,w*.71,.91,trim,BR)
			box(.0,s*u*.87,.0,w*.71,.77,.91,GOLD,BR)
		pop()
		mask(.0,.0,1.44,w*.81,w*.81,1.61,w*.17,NIGHT,FE)
		ring(.0,.0,2.11,u*.73,.51,.67,STEEL,FE,10)
		for k in 4:
			push(Vector3.ZERO,Vector3(.0,.0,90*k))
			box(u*.73,u*.73,1.41,1.11,1.14,1.47,pulse,LIT)
			if k==0 or k==3:
				strip([Vector3(0,u*.77,.0),Vector3(1.47,u+1.14,.0),Vector3(-.47,u+1.31,.0),
					Vector3(1.87,u+3.41,.0)],.89,.91,pulse,LIT,.21)
			if rank>=3: box(u*.77,.0,-1.31,.87,w*.73,6.47,trim,BR)
			pop()
		if path==1:
			for k in 3:
				_feather(Vector3(u*.67,.0,.0),Vector3(u+3.11+k*1.11,k*2.91-2.61,-4.91),
					2.11,suit,pulse)
		elif path==2:
			for k in range(-1,2):
				box(k*1.91,u,-.81,1.61,k*1.11+6.41,1.61,trim,BR)
				box(k*1.91,u+2.61+k*.55,-.81,1.97,1.41,2.11,pulse,GEM)
		joint(J.TREBLE)
		mask(.0,.0,2.07,u*1.24,u*1.24,1.11,u*.31,BLUE_STEEL,FE)
		mask(.0,.0,2.87,u*.54,u*.54,1.91,u*.11,GOLD,BR)
		if rank>=2: ring(.0,.0,2.74,u*.44,.41,.41,pulse,LIT)
		pop()
	# Two angular eighth notes.
	for i in range(rank+1):
		var m:=Vector3(-10.01+i*7.11,53.21+(i%3)*1.33+rank,-3.71-.71*i)
		joint(J.SPEAKER,m)
		push(m,Vector3(-14,0,i*11-13))
		mask(.0,.0,.0,2.41,1.74,1.17,.41,pulse,LIT)
		box(1.04,1.81,.0,.71,3.74,.87,pulse,LIT)
		box(1.87,3.34,.0,1.97,1.07,.87,pulse,LIT,Vector3(0,0,-31))
		pop()


func _kite(p:Vector3,w:float,colour:Color,rim:Color) -> void:
	push(p,Vector3(.0,.0,45))
	box(.0,.0,.0,.74*w,.74*w,.39*w,CACAO,BR)
	box(.0,.0,.13*w,.69*w,.69*w,.29*w,rim,BR)
	box(.0,.0,.21*w,.51*w,.51*w,.27*w,colour,GLASS)
	box(.0,.0,.34*w,.31*w,.31*w,.11*w,colour.lightened(.21),GLASS)
	box(-.21*w,.0,.34*w,.057*w,.34*w,.037*w,LEMON,Finish.EYE)
	pop()

# The two bends carry opposing rows of ivory belly plates. Each course keeps
# its own tangent and pivot so the scales overlap while the neck draws back.
const JADE_INK := Color("102036")
const LAPIS := Color("18446e")
const REEF := Color("08686c")
const PINE := Color("08414c")
const KILN := Color("174aae")
const EMBER_RED := Color("ea3515")
const SUNSET := Color("ff811b")
const DRAGON_MOUTH := Vector3(0,46,0)

func _zhulong() -> void:
	var plate:=Color("263e56") if path==0 else Color("4a2740") if path==1 else LAPIS
	var crest:=TIDAL if path==0 else SUNSET if path==1 else CERULEAN
	var flame:=SUNSET if path!=2 else OPAL
	var size:float=[0.,4.2,4.65,5.17,6.67 if path==1 else 4.91][rank]
	_ink_pool()
	_coiling_spine(plate,crest)
	push(DRAGON_MOUTH)
	if rank>=3: _sun_crown(crest)
	_dragon_skull(plate,crest,size)
	_eclipse(size,flame)
	pop()

func _ink_pool() -> void:
	joint(J.BASE)
	slab(0,.61,0,28.1,1.22,28.1,7.,JADE_INK,FE)
	slab(0,1.42,0,25.4,.69,25.4,6.3,LAPIS,GEM)
	push(Vector3(0,1.27,0),Vector3(-90,0,0))
	# Broken ink strokes with a raised, gilded lip.
	for layer in 3:
		var r:=12.2+2.61*layer
		for i in 24:
			if layer>0 and (i+layer*3)%11<layer: continue
			push(Vector3.ZERO,Vector3(0,0,15*i+layer*35))
			box(0,r,.13-layer*.19,r*.268,1.94-layer*.41,1.61-layer*.26,JADE_INK,FE)
			box(0,r+.43,.94-layer*.3,r*.26,.43,.24,GOLD if layer==0 else LAPIS,BR)
			if (i+layer)%5==0:
				box(.41,r-.31,1.11-layer*.3,2.41,.57,.36,OPAL,GLASS)
			pop()
	pop()
	for i in 8:
		push(Vector3.ZERO,Vector3(0,i*45+18,0))
		box(0,1.61,13.36,1.91,1.91,.87,GOLD,BR,Vector3(0,0,45))
		box(0,1.61,13.89,1.11,1.11,.61,SCARLET if i%2 else HONEY,LIT,Vector3(0,0,45))
		pop()

func _coiling_spine(plate:Color,crest:Color) -> void:
	var spine:Array[Vector3]=[
		Vector3(1,2,-4),Vector3(-4,2.7,-6),Vector3(-8,3.7,-4),
		Vector3(-9,4.7,.6),Vector3(-6,5.5,5),Vector3(-1,6.1,8),
		Vector3(4,7.1,9),Vector3(8,9.6,8),Vector3(10.2,13,6),
		Vector3(9.7,16.5,3.5),Vector3(6.7,19.2,1.3),Vector3(2.7,20.4,-.3),
		Vector3(-1.7,21.3,-2.4),Vector3(-5.9,22.4,-4.7),Vector3(-9.6,24.6,-7.1),
		Vector3(-12.5,28.1,-9.6),Vector3(-13.7,32,-11.9),Vector3(-13.7,36.4,-12.7),
		Vector3(-12.5,40.2,-11.6),Vector3(-9.7,43.1,-9.4),Vector3(-6.4,45.2,-6.4),
		Vector3(-3.1,45.8,-3.8),DRAGON_MOUTH]
	for i in spine.size()-1:
		var a:=spine[i]
		var b:=spine[i+1]
		var mid:=(a+b)*.5
		var tangent:=(b-a).normalized()
		var side:=Vector3(.77,0,-.64)
		var dorsal:=tangent.cross(side).normalized()
		if i<=4: dorsal=Vector3.UP
		elif i<13: dorsal=dorsal.rotated(tangent,PI*minf(1.,(13.-i)*.25))
		var r:=minf(4.86,1.6+.51*i)+maxf(0.,i-17.)*.32
		var d:=a.distance_to(b)
		joint(J.COILS,mid)
		along(a,b,dorsal)
		mask(0,0,0,1.91*r,1.91*r,d+1.47,r*.52,JADE_INK)
		var cuff:=i in [4,10,17]
		for k in range(-3,5):
			push(Vector3.ZERO,Vector3(0,0,45*k))
			var front:=absi(k)==2
			var colour:Color=plate if front or (i+k)%3==0 else JADE_INK
			if k==4: colour=PORCELAIN
			elif absi(k)==3: colour=ALMOND if i%2 else IVORY
			var tile:=absi(k)>=3
			var w:=r*.86
			box(0,r,-.31,w,r*.32,d+1.51,colour,TILE if tile else Finish.ARMOUR,Vector3(7,0,0))
			if cuff:
				box(0,1.17*r,.44,w*1.11,.41,1.07,GOLD,BR)
			if front:
				box(0,r*1.153,-.16,w*.94,.46,d*.81,
					[REEF,JADE_INK,LAPIS,PINE][i%4] if path!=1 else CRIMSON,GLASS,Vector3(7,0,0))
				box(0,r*1.22,-d*.46,w*.43,.49,w*.43,HONEY if cuff else GOLD,BR,Vector3(0,45,0))
				if cuff or rank>=2 and i%3==1:
					box(0,r*1.27,-d*.46,w*.31,.71,w*.31,EMBER_RED if i%2 else crest,GEM,Vector3(0,45,0))
				box(-w*.27,r*1.24,.11,.52,.39,d*.71,GOLD,BR,Vector3(0,-23,0))
				box(-w*.14,r*1.24,d*.34,1.47,.36,.47,HONEY,BR,Vector3(0,-11,0))
			elif absi(k)==1:
				box(0,1.15*r,-d*.31,w*.81,.64,d*.81,
					plate if i%3 else REEF,Finish.ARMOUR,Vector3(11,19*signi(k),0))
			elif absi(k)==3 and i%2==1:
				box(.27,1.18*r,-1.31,.71,.27,1.76,KILN,TILE,Vector3(0,47*k,0))
				box(-.43,1.17*r,-1.47,.61,.29,.71,KILN,TILE)
			pop()
		if i>=7 and i<21:
			joint(J.DORSAL,Vector3(0,r,0))
			var h:=(2.91 if i%2 else 4.71)+.56*rank
			_jade_flame(Vector3(0,r-.71,1.31),Vector3(0,r+h*.81,-h),r*.57,crest)
		pop()

func _jade_flame(a:Vector3,b:Vector3,w:float,tint:Color) -> void:
	along(a,b)
	var d:=a.distance_to(b)
	box(0,0,-.29*d,w*1.13,w*.94,.41*d,GOLD,BR)
	box(0,.17,-.04*d,w,w*.91,.61*d,REEF if path!=1 else CRIMSON,GLASS)
	box(0,.41,.14*d,.79*w,w*.69,.47*d,tint,GLASS)
	box(0,.71,.37*d,.51*w,.49*w,.29*d,tint.lightened(.34),GEM)
	box(-.21*w,.91,.04*d,.16*w,.31*w,.61*d,ICE if path!=1 else LEMON,LIT)
	pop()

func _sun_crown(crest:Color) -> void:
	joint(J.ZHULONG)
	push(Vector3(0,-.61,-6),Vector3(-6,0,0))
	var r:=13.77 if rank==3 else 15.64
	ring(0,0,0,r,.91,1.27,GOLD,BR,20)
	ring(0,0,.61,r-.74,.37,.61,crest,LIT,20)
	for i in 10:
		push(Vector3.ZERO,Vector3(0,0,i*36))
		box(0,r,0,2.17,2.17,1.94,HONEY,BR,Vector3(0,0,45))
		box(0,r,1.11,1.27,1.27,.71,SCARLET if path!=2 else IRIS,GLASS,Vector3(0,0,45))
		if path==1:
			_jade_flame(Vector3(-.43,r,0),Vector3(3.11,r+5.31,-1.41),2.81,crest)
		pop()
	pop()

func _dragon_skull(plate:Color,crest:Color,r:float) -> void:
	joint(J.ZHULONG)
	slab(0,.51,1.17,15.11,11.67,15.41,3.91,JADE_INK,Finish.ARMOUR)
	slab(0,4.44,1.87,13.61,6.91,14.41,3.41,plate,Finish.ARMOUR)
	slab(0,5.97,4.11,12.11,4.91,13.61,3.14,PORCELAIN,TILE)
	mask(0,-.34,8.31,9.71,8.61,2.07,2.11,CRIMSON)
	mask(0,-.47,9.37,7.74,6.61,1.41,1.41,NIGHT)
	# Inlaid porcelain bridge, curling down at the tip of the snout.
	var lip:=r+2.01
	for i in 5:
		var h:=lip-.21*(i-2)*(i-2)
		var w:=10.41-.54*i
		var z:=8.17+i*2.31
		box(0,h,z,w,3.67,2.91,PORCELAIN,TILE,Vector3(i*9-18,0,0))
		box(0,h-1.73,z,w+.39,.91,2.94,GOLD,BR,Vector3(i*9-18,0,0))
		box(0,h+1.89,z,1.31,.37,2.61,KILN,TILE,Vector3(i*9-18,0,0))
		for s:int in [-1,1]:
			box(s*.51*w,h+.16,z,.46,1.14,1.11,KILN,TILE,Vector3(i*9-18,0,45))
			box(s*w*.31,h+1.89,z,.87,.49,1.47,KILN,TILE,Vector3(i*9-18,0,43*s))
	box(0,lip-.14,17.71,9.67,3.61,2.91,GOLD,BR,Vector3(16,0,0))
	for s:int in [-1,1]:
		box(s*2.67,lip+.94,18.71,2.31,1.61,1.94,JADE_INK,FE,Vector3(24,0,s*-14))
		box(s*2.67,lip+1.81,18.39,2.67,.74,1.46,HONEY,BR,Vector3(14,0,s*-14))
		_dragon_eye(s)
		_antler(s,crest)
		_barbel(s,crest)
		joint(J.ZHULONG)
		for i in 4:
			var a:=Vector3(s*5.37,4.61-i*2.41,-.14)
			var b:=a+Vector3(s*(5.61+rank),3.41-1.67*i,-7.61-i*1.21)
			_jade_flame(a,b,3.07,crest if i%2==0 else plate)
		# Raised golden cheek scales rake up towards the antlers.
		for k in mini(rank+1,4):
			var u:=Vector3(s*(5.91+.41*k),3.17-2.11*k,5.41)
			var v:=u+Vector3(s*(3.11+rank*.37),3.47-.71*k,-3.74)
			var w:=v+Vector3(s*1.61,2.61,-3.17)
			strip([u,v,w],1.74,2.27,GOLD,BR,.54)
			link(u+Vector3(s*.44,0,.61),v+Vector3(s*.47,0,.71),.87,1.11,crest,GEM)
		for i in 3:
			var length:=4.11 if i==2 else 2.21
			var z:=9.61+1.97*i
			var x:=s*(4.31-.19*i)
			box(x,lip-2.17,z,1.31,length*.83,1.67,IVORY,TILE,Vector3(21,0,-s*11))
			box(x+.11*s,lip-2.11-length*.49,z-.43,.81,.57*length,1.04,FEATHER,TILE,Vector3(11,0,0))
	# Golden brow set over a red, lozenge-shaped third eye.
	push(Vector3(0,7.61,7.74),Vector3(-41,0,0))
	_kite(Vector3.ZERO,5.61,SCARLET,HONEY)
	pop()
	joint(J.MANDIBLE,Vector3(0,-2.37,3.11))
	for i in 6:
		var w:=11.61-i*.91
		var z:=5.61+i*2.51
		var y:=-lip+.34*(i-3)*(i-3)
		box(0,y,z,w,3.41,3.61,REEF if path!=1 else CRIMSON,GLASS,Vector3(29-10*i,0,0))
		box(0,y+1.31,z,w+.41,1.07,3.61,GOLD,BR,Vector3(29-10*i,0,0))
		box(0,y+1.91,z,w*.64,.81,3.61,VERM,TILE,Vector3(29-10*i,0,0))
		for s:int in [-1,1]:
			box(s*w*.51,y-.24,z,.57,1.21,1.21,HONEY,BR,Vector3(45,0,0))
			if i==2 or i==4:
				box(s*w*.41,y+1.97,z,1.07,2.31,1.21,FEATHER,TILE,Vector3(-21,0,0))
	for i in range(-1,2):
		_jade_flame(Vector3(1.41*i,-lip-.41,14.43),Vector3(2.71*i,-lip-4.41,6.11+absf(i)*1.44),2.31,crest)

func _dragon_eye(s:int) -> void:
	push(Vector3(s*5.61,3.61,6.14),Vector3(0,s*42,0))
	mask(0,0,0,7.61,5.91,2.41,1.41,JADE_INK)
	joint(J.SUN_PUPIL,Vector3(0,0,1.44))
	push(Vector3.ZERO,Vector3(0,0,19*s))
	mask(0,0,1.31,6.41,3.41,1.21,.77,EMBER_RED,GEM)
	mask(0,.17,1.87,5.14,2.74,.84,.67,HONEY,LIT)
	box(-s*.27,.14,2.36,1.26,2.81,.81,NIGHT,GEM)
	box(.14,.67,2.87,.71,.74,.51,FEATHER,Finish.EYE)
	pop()
	joint(J.ZHULONG)
	strip([Vector3(-2.91*s,1.41,1.87),Vector3(1.91*s,3.17,2.41),
		Vector3(4.61*s,3.24,1.61),Vector3(6.91*s,5.17,.41)],1.74,1.61,GOLD,BR,.49)
	box(-.37*s,2.81,1.91,6.41,1.01,1.41,HONEY,BR,Vector3(0,0,19*s))
	box(.61*s,-1.74,1.61,4.14,.71,1.31,GOLD,BR,Vector3(0,0,21*s))
	if rank>=2:
		strip([Vector3(-1.71*s,3.31,1.61),Vector3(3.41*s,4.31,1.41),
			Vector3(7.61*s,6.61,-1.21)],1.31,1.51,SCARLET,GLASS,.57)
	pop()

func _antler(s:int,crest:Color) -> void:
	var root:=Vector3(s*4.11,5.87,-.31)
	var fork:=Vector3(s*7.31,10.11,-5.61)
	var elbow:=Vector3(s*9.61,10.74,-10.11)
	var tip_y:=12.61+rank*1.07
	var tip_x:=s*(11.31+rank*.91)
	var tip_z:=-12.11-rank*1.31
	var prong:=Vector3(tip_x,tip_y,tip_z)
	strip([root,fork,elbow,prong,prong+Vector3(s*.91,1.61,-2.71)],3.14,3.31,GOLD,BR,.27)
	strip([root+Vector3(0,1.11,0),fork+Vector3(0,1.17,0),
		elbow+Vector3(0,.74,0),prong+Vector3(0,.47,0)],1.31,1.14,HONEY,BR,.39)
	along(root,fork)
	ring(0,0,-1.41,2.01,.91,1.14,GOLD,BR,8)
	ring(0,0,-.39,1.91,.74,.91,crest,GLASS,8)
	pop()
	if rank>=2:
		strip([fork,fork+Vector3(.27*s,3.67,-.47),fork+Vector3(1.11*s,6.31,-4.11)],
			2.41,2.31,HONEY,BR,.47)
	if rank>=3:
		strip([elbow,elbow+Vector3(s*4.31,.27,-.11),elbow+Vector3(s*8.31,3.11,-2.74)],
			2.14,2.01,GOLD,BR,.44)

func _barbel(s:int,crest:Color) -> void:
	var base:=Vector3(s*4.61,3.67,15.41)
	var end:=Vector3(s*(15.61+rank),-1.61,-4.31)
	joint(J.BARBEL,base)
	strip([base,Vector3(s*7.61,.21,16.61),Vector3(s*9.11,-3.11,14.11),
		Vector3(s*13.41,-5.67,9.91),Vector3(s*16.74,-5.61,5.61),
		Vector3(s*18.41,-1.61,1.71),Vector3(s*18.61,.61,-1.41),end],.94,.97,HONEY,BR,.53)
	box(base.x,base.y,base.z,2.11,2.11,2.11,GOLD,BR,Vector3(0,0,45))
	if rank>=2:
		var hook:=Vector3(s*9.11,-3.14,1.41)
		joint(J.LANTERNS,hook)
		push(hook)
		box(0,-1.67,0,.61,3.61,.61,GOLD,BR)
		slab(0,-4.71,0,3.51,3.67,3.51,.91,SCARLET if path!=2 else IRIS,GLASS)
		for i in 4:
			push(Vector3.ZERO,Vector3(0,90*i,0))
			box(0,-4.71,1.81,1.31,3.31,.41,SUNSET if path!=2 else OPAL,LIT)
			pop()
		for t:int in [-1,1]:
			box(0,-4.71+t*1.94,0,3.31,.77,3.31,GOLD,BR)
		box(0,-7.31,0,1.44,1.44,1.44,crest,GEM,Vector3(0,0,45))
		for i in range(-1,2):
			box(.54*i,-9.11,0,.49,3.31-absf(i),.61,SCARLET if path!=2 else CERULEAN,Finish.PLUSH)
		pop()

func _eclipse(r:float,flame:Color) -> void:
	var center:=Vector3(0,0,18.31+r*.39)
	joint(J.UMBRA,center)
	tip(center)
	push(center)
	# Radial normals on a stepped volume keep the corona visible edge-on.
	var steps:=6 if path!=1 else 8
	var pitch:=r/steps
	for i in range(1-steps,steps):
		for j in range(1-steps,steps):
			var d:=steps*steps-i*i-j*j
			if d>0:
				box(i*pitch,j*pitch,0,pitch*1.01,pitch*1.01,2.*pitch*sqrt(d),flame,Finish.HORIZON)
	joint(J.CORONA)
	ring(0,0,-.21,r+.46,.91,.94,flame,CORE,20)
	ring(0,0,.31,r+.01,.37,.47,LEMON if path!=2 else ICE,CORE,20)
	for i in 12:
		push(Vector3.ZERO,Vector3(0,0,30*i))
		var h:=(2.11 if i%2 else 3.11)+(1.91 if path==1 else .0)
		box(0,r+.67,0,1.14,h,2.31,flame,LIT,Vector3(0,0,-21))
		box(.61,r+.57+h*.51,.07,.61,h*.67,.61,EMBER_RED if path!=2 else IRIS,GLASS,Vector3(0,0,-34))
		pop()
	if path==2:
		for s:int in [-1,1]:
			push(Vector3(s*10.41,-2.41,-1.61),Vector3(0,s*21,0))
			joint(J.CELESTIALS)
			ring(0,0,0,3.01,.67,1.21,HONEY,BR,12)
			ring(0,0,.11,2.51,.44,1.61,OPAL,LIT,12)
			mask(0,0,0,4.31,4.31,3.41,1.11,IRIS,Finish.NEBULA)
			box(0,0,1.67,1.67,1.67,.61,OPAL,CORE,Vector3(0,0,45))
			for a in 4:
				push(Vector3(0,0,1.67),Vector3(0,0,45+90*a))
				box(0,1.19,0,.47,1.94,.37,ICE,LIT)
				pop()
			for i in [-1.,1.]:
				box(0,i*3.61,0,1.61,1.61,1.41,HONEY,BR,Vector3(0,0,45))
			pop()
	pop()


# A spore collector and a tiny garden. The bubbles use coloured, segmented
# caustics around open centres, so the seeds can actually rotate inside.
func _chameleon() -> void:
	var skin:=LEAF if path==0 else TIDAL if path==1 else ORCHID
	var stripe:=EMERALD if path==0 else COBALT if path==1 else DUSK
	var light:=LIME if path==0 else ICE_BLUE if path==1 else BLUSH
	var spore:=ROSE if path==0 else ORCHID if path==1 else YOLK
	var tincture:=ORCHID if path==0 else SAPPHIRE if path==1 else TANGERINE
	var scarf:=TANGERINE if path==0 else CRIMSON if path==1 else BAY
	_terrarium()
	_keg(tincture,spore)
	_lizard(skin,stripe,light,scarf)
	_collector(spore,tincture)
	_lizard_head(skin,stripe,light)
	_wand(spore,tincture)

func _terrarium() -> void:
	joint(J.BASE)
	slab(.0,.77,.0,29.17,1.54,29.17,7.17,GOLD,BR)
	slab(.0,2.17,.0,28.41,2.41,28.41,6.91,BISCUIT,PELT)
	slab(.0,3.41,.0,26.44,1.91,26.44,6.37,MOSS,PELT)
	for i in 16:
		push(Vector3.ZERO,Vector3(0,i*22.5,0))
		box(.0,.97,14.11,5.94,1.44,1.74,GOLD,BR)
		box(.0,2.47,13.67,5.51,2.41,2.41,
			[ALMOND,OAK,BISCUIT,BISCUIT][i%4],PELT)
		for j in 3:
			var h:=3.84+.31*sin(4.11*i+j)
			box(j*1.97-1.97,h,13.61-j*.31,2.11,1.74,2.41,
				[LEAF,OLIVE,MOSS][(i+j)%3],PELT)
		if i%2==0:
			for j in [-1.,1.]:
				var p:=Vector3(1.41*j,5.47,12.71)
				box(p.x,p.y,p.z,2.17,.81,.67,ALABASTER,PELT,Vector3(0,0,24*j))
				box(p.x,p.y,p.z,.81,2.17,.67,FEATHER,PELT,Vector3(0,0,24*j))
				box(p.x,p.y,p.z+.34,.77,.81,.87,YOLK)
		pop()
	# Crimson caps and spotted baby mushrooms near the coil.
	for i in 3:
		var p:=Vector3(-10.61+2.71*i,4.41,8.47+i*1.17)
		var h:float=[3.11,5.41,2.41][i]
		push(p,Vector3(0,7*i,(1-i)*13))
		mask(.0,.47*h,.0,1.97,h,2.17,.47,ALABASTER,PELT)
		slab(.0,h,.0,h+1.31,1.67,h+1.31,1.11,VERM,PELT)
		slab(.0,h+.84,.0,h+.31,2.11,h+.31,.91,SCARLET,PELT)
		for j in 4:
			push(Vector3.ZERO,Vector3(0,90*j+21*i,0))
			box(.0,h+1.41,h*.41,.91,1.34,1.41,FEATHER,PELT)
			pop()
		pop()
	for i in 3:
		var p:=Vector3(5.81+2.61*i,6.77+sin(3.91*i),11.41-i*1.37)
		push(p,Vector3(0,14*i,-21*i))
		slab(.0,.0,.0,4.44,3.41,4.44,1.07,TANGERINE)
		slab(.0,.61,.0,3.87,3.71,3.87,.94,YOLK)
		box(.0,2.11,.0,.91,1.71,.77,WALNUT)
		box(1.34,2.41,.0,2.91,.77,1.84,LEAF,PELT,Vector3(0,0,24))
		pop()
	for s:int in [-1,1]:
		for i in 2:
			var p:=Vector3(s*11.77,4.17,6.61-i*13.71)
			var tip_p:=Vector3(s*(18.91+i*1.74),11.47+4.11*i,4.91-i*10.27)
			link(p,tip_p,.67,.79,OLIVE)
			for k in 4:
				var b:=p.lerp(tip_p,(k+1)*.24)
				for j in [-1.,1.]:
					link(b,b+Vector3(1.34*s,2.34-k*.31,j*(3.41-k*.44)),1.71,1.14,
						LEAF if k%2 else OLIVE,PELT)

func _pollen(at:Vector3,r:float,tint:Color) -> void:
	push(at)
	mask(.0,.0,.0,r*1.34,r*1.31,r*1.24,r*.31,tint,GLASS)
	for i in 7:
		var a:=TAU*i/7.
		var v:=Vector3(sin(a),cos(a),sin(a*2.)*.61)*r
		var q:=v*.81
		box(q.x,q.y,q.z,.37*r,.74*r,.44*r,tint,GLASS,Vector3(.0,0,-rad_to_deg(a)))
		box(v.x,v.y,v.z,.31*r,.31*r,.34*r,tint.lightened(.24),LIT)
	pop()

func _keg(tincture:Color,spore:Color) -> void:
	push(Vector3(.0,11.77,.0),Vector3(0,90,0))
	joint(J.BODY)
	mask(.0,.0,.0,13.47,13.47,24.41,3.17,WALNUT,PELT)
	for i in 16:
		push(Vector3.ZERO,Vector3(.0,.0,i*22.5))
		box(.0,6.67,.0,2.91,1.41,23.61,TOAST if i%2 else WALNUT,PELT)
		box(.0,7.47,.0,2.94,1.34,15.74,WALNUT if i%2 else CEDAR,PELT)
		for s:int in [-1,1]:
			box(.0,7.74,s*6.61,3.41,1.41,2.47,GOLD,BR)
			box(.0,8.41,s*6.61,1.07,1.31,1.17,YOLK,BR,Vector3(0,45,0))
			box(.0,6.81,s*11.71,2.97,.91,1.47,YOLK,BR)
		pop()
	for s:int in [-1,1]:
		push(Vector3(.0,.0,s*12.41),Vector3(.0,90*(1-s),0))
		ring(.0,.0,.0,5.74,1.44,1.31,GOLD,BR,12)
		mask(.0,.0,.91,7.37,7.37,2.11,1.67,WOOD,PELT)
		ring(.0,.0,1.71,3.17,.73,.61,YOLK,BR)
		mask(.0,.0,2.11,4.87,4.87,1.77,1.14,tincture,GLASS)
		pop()
	# Bow-front inspection window with a sealed liquid cell.
	push(Vector3(-7.41,.0,.0),Vector3(0,-90,0))
	mask(.0,.0,.0,11.11,10.71,2.77,2.17,GOLD,BR)
	mask(.0,.0,.84,10.77,9.41,2.61,2.04,BURGUNDY)
	mask(.0,.0,1.47,9.87,8.67,2.11,1.67,tincture,GLASS)
	mask(.0,-1.41,2.31,9.01,4.71,1.41,1.01,spore,Finish.JELLY)
	box(.0,.77,2.11,9.34,.41,1.11,BLUSH,LIT)
	box(-2.71,2.71,2.61,1.47,.87,.67,FEATHER,Finish.EYE)
	box(-1.47,3.21,2.74,.81,.67,.87,ICE_BLUE,LIT)
	for i in 3:
		var p:=Vector3(-2.61+i*2.61,-1.31+.47*sin(2.11*i),2.97)
		joint(J.VIOL,p)
		_pollen(p,1.37+sin(1.87*i)*.17,spore)
	pop()
	pop()

func _lizard(skin:Color,stripe:Color,light:Color,scarf:Color) -> void:
	joint(J.LICK)
	slab(.0,23.67,-1.87,15.44,12.44,15.67,3.47,stripe,PELT)
	slab(.0,23.47,-.77,15.71,10.77,15.74,3.61,skin,PELT)
	slab(.0,26.11,.47,12.87,11.47,13.91,3.17,light,PELT)
	for i in 5:
		box(.0,21.67+1.41*i,6.71,6.41+.71*i,1.17,2.11,ALMOND,PELT)
	for s:int in [-1,1]:
		mask(7.31*s,19.61,-3.61,6.47,7.11,8.74,1.34,skin,PELT)
		link(Vector3(7.31*s,19.61,-3.61),Vector3(s*10.41,16.11,3.11),4.11,4.41,stripe,PELT)
		mask(s*10.61,16.67,3.67,4.91,4.61,5.44,1.17,skin,PELT)
		var p:=Vector3(5.61*s,25.71,.67)
		var elbow:=Vector3(s*7.37,23.84,3.71)
		var toes:=Vector3(s*6.71,19.47,6.67)
		strip([p,elbow,toes],3.47,4.11,skin,PELT,.81)
		link(p,elbow,3.87,2.11,stripe,PELT)
		mask(toes.x,toes.y,toes.z,5.47,3.41,3.87,.81,skin,PELT)
		for i in range(-1,2):
			var q:=toes+Vector3(i*1.91,-1.37,1.41)
			link(q+Vector3(.0,1.61,-.74),q,1.87,1.71,light,PELT)
			box(q.x,q.y-.47,q.z,1.77,1.31,1.71,light,PELT)
			box((10.67*s)+i*1.44,15.61,5.91,1.37,2.31,1.67,light,PELT,Vector3(-17,0,0))
	# Long spiral gripping tail with alternating stripes.
	var tail:=Vector3(-5.11,19.74,-5.41)
	joint(J.SPIRAL,tail)
	var last:=tail
	for i in 27:
		var a:=deg_to_rad(-44.+i*23)
		var r:=9.21-.31*i
		var p:=Vector3(-14.61+r*cos(a),23.47+r*sin(a),-5.11+.13*i)
		var w:=4.44-.061*i
		var c:=stripe if i%5 in [0,1] else skin if i%5 in [2,4] else light
		link(last,p,w,w,c,PELT)
		box(p.x,p.y,p.z,w,w,w,c,PELT)
		last=p
	joint(J.LICK)
	slab(.0,28.71,1.11,17.61,3.91,15.11,3.87,scarf,PELT)
	slab(.0,27.17,1.41,18.61,3.11,17.61,3.74,scarf.darkened(.21),PELT)
	strip([Vector3(-8.11,28.74,5.41),Vector3(-5.17,26.61,9.71),Vector3(.0,25.74,10.41),Vector3(6.61,26.71,9.37),Vector3(7.91,28.11,5.11)],
		2.11,2.77,scarf,PELT)
	for i in 2:
		var q:=Vector3(-6.11,28.61,-3.17)
		joint(J.CLOAK,q)
		strip([q,Vector3(-10.61,30.71,-6.17),Vector3(-16.71,30.31+2.61*i,-8.41),
			Vector3(-21.47,31.11+3.41*i,-10.11),Vector3(-23.61,30.41+4.71*i,-9.11)],
			2.17,3.11,scarf,PELT,.87)


func _collector(spore:Color,tincture:Color) -> void:
	push(Vector3(.0,28.11,-10.31),Vector3(-13,0,0))
	joint(J.SACK)
	mask(.0,.0,.0,16.31,14.47,8.71,2.11,WALNUT,PELT)
	for i in range(-3,4):
		box(i*2.41,.0,-4.31,2.21,13.77,1.91,CEDAR if i%2 else TOAST,PELT)
		for j in range(-2,3):
			if (i+j)%2==0:
				box(i*2.41,j*1.91,-5.21,3.41,1.31,.67,OAK,PELT,Vector3(0,0,7))
			else:
				box(i*2.41,j*1.91,-5.21,1.37,2.41,.61,TOAST,PELT)
	for s:int in [-1,1]:
		box(.0,5.47*s,-4.87,17.67,1.77,1.61,OAK,PELT)
		box(s*6.11,.0,-5.37,2.17,14.71,1.47,GOLD,BR)
		box(s*7.11,.0,.0,2.17,14.44,9.77,OAK,PELT)
		for j in range(-3,4):
			box(s*8.17,j*1.91,.0,1.41,1.57,8.91,CEDAR if j%2 else TOAST,PELT)
		box(s*8.77,.0,.0,1.31,13.71,2.31,WALNUT,PELT)
		for k in [-1.,1.]:
			box(s*8.91,k*5.41,.0,1.31,1.94,9.67,GOLD,BR)
			box(s*9.61,k*5.41,.0,.71,1.37,1.47,YOLK,BR,Vector3(45,0,0))
		strip([Vector3(5.41*s,6.11,3.77),Vector3(7.31*s,5.41,6.11),
			Vector3(7.17*s,.0,7.11),Vector3(5.11*s,-5.17,4.11)],2.31,1.84,WALNUT,PELT,.67)
		for j in 3:
			var stem:=Vector3(6.87*s,6.81,j*1.77-1.71)
			var sprout:=stem+Vector3(s*(2.87+j*1.37),5.17-j*1.31,-3.74+j*2.47)
			link(stem,sprout,1.81,1.11,LEAF if j==1 else VIRIDIAN,PELT)
			box(sprout.x,sprout.y,sprout.z,1.44,1.31,1.37,LEAF,PELT)
		if rank>=2:
			push(Vector3(11.74*s,.41,.0),Vector3(.0,s*91,0))
			box(.0,-.77,-2.47,3.71,4.41,4.31,GOLD,BR)
			mask(.0,.0,.0,5.17,6.47,5.17,1.31,tincture,GLASS)
			mask(.0,3.11,.0,2.61,2.61,2.71,.77,spore,GEM)
			box(.0,4.11,.0,3.01,1.61,2.77,OAK,PELT)
			box(.0,.0,.0,5.61,1.41,5.61,YOLK,BR)
			pop()
	push(Vector3(.0,.0,-5.41),Vector3(0,180,0))
	_kite(Vector3.ZERO,6.74,spore,YOLK)
	pop()
	for i in range(-2,3):
		var p:=Vector3(i*3.11,5.17,.0)
		push(p,Vector3(i*7,0,-i*14))
		var h:=7.61+rank*1.67-absf(i)*1.77
		mask(.0,h*.47,.0,3.41,h,3.91,1.31,
			spore if i%2==0 else tincture,GLASS)
		box(.0,h-.67,.0,2.37,2.41,2.87,spore,GLASS,Vector3(0,0,45))
		box(.0,h+.31,.0,1.14,2.41,1.17,BLUSH,LIT)
		pop()
	if rank>=3:
		for s:int in [-1,1]:
			push(Vector3(s*9.67,6.71,-1.41),Vector3(0,0,-23*s))
			for i in 4:
				var z:=i*2.44
				slab(.0,z,.0,3.61,2.77,3.61,.87,spore if i%2 else WALNUT,PELT)
				slab(.0,z+.91,.0,4.77,1.03,4.77,1.11,YOLK,BR)
			if path==1:
				for i in 7:
					var a:=TAU*i/7.
					_feather(Vector3(.0,8.11,.0),Vector3(sin(a)*5.41,12.11,cos(a)*5.41),
						2.77,EMERALD,LEAF)
				_pollen(Vector3(.0,12.74,.0),3.41,spore)
			elif path==2:
				mask(.0,11.31,.0,5.31,5.77,5.11,1.17,spore,GEM)
				for s2:int in [-1,1]:
					strip([Vector3(.0,13.47,.0),Vector3(s2*2.11,15.71,.0),
						Vector3(s2*.61,16.71,.0),Vector3(s2*2.17,19.11,.0)],.81,1.07,YOLK,LIT)
			pop()
	pop()

func _lizard_head(skin:Color,stripe:Color,light:Color) -> void:
	push(Vector3(.0,35.11,3.11),Vector3(-11,0,0))
	joint(J.LICK)
	slab(.0,.0,.0,19.44,13.61,16.87,4.21,stripe,PELT)
	slab(.0,.11,1.87,18.41,13.74,16.74,4.21,skin,PELT)
	slab(.0,-1.11,5.71,16.61,8.77,14.44,3.77,skin,PELT)
	slab(.0,-4.47,8.11,13.61,5.11,10.47,2.91,ALMOND,PELT)
	slab(.0,-2.47,9.47,12.81,3.04,8.47,1.97,light,PELT)
	slab(.0,-1.47,9.91,12.11,2.17,8.11,1.81,BURGUNDY,PELT)
	slab(.0,.61,8.91,12.47,2.91,10.31,2.47,skin,PELT)
	slab(.0,1.67,8.11,7.11,2.67,9.11,1.71,light,PELT)
	for s:int in [-1,1]:
		joint(J.LICK)
		mask(s*1.83,1.47,13.34,1.34,1.44,1.03,.37,MOSS)
		push(Vector3(s*9.81,.0,-1.61),Vector3(0,90*s,0))
		for j in range(-1,2):
			box(j*2.11,1.17-j*j,0,1.91,3.11,1.14,skin,PELT,Vector3(0,0,j*19))
			box(j*2.11,1.17-j*j,.57,1.34,1.47,.77,light,PELT,Vector3(0,0,45))
			box(j*2.11,-2.31-j*.21,.0,1.47,1.41,.97,light,PELT,Vector3(0,0,45))
		pop()
		for i in 4:
			box(s*(8.41+i*.21),-1.41+i*.91,-3.11+i*1.81,2.41,2.37,2.44,
				light if i%2==0 else skin,PELT,Vector3(.0,11*s,45))
		# Flush of colour under the eyes, breaking up the green cheek.
		for k in mini(rank+1,4):
			var p:=Vector3(s*(7.47+k*.87),-2.41+.11*k,8.17-k*1.14)
			box(p.x,p.y,p.z,1.77,1.47,1.91,BLUSH if k%2==0 else light,PELT,Vector3(0,-32*s,45))
		box(s*7.11,-1.97,9.21,1.14,.67,1.37,FEATHER,Finish.EYE)
		push(Vector3(6.71*s,2.17,6.67),Vector3(.0,27*s,0))
		mask(.0,.0,.0,8.74,8.61,6.41,2.11,stripe,PELT)
		mask(.0,.0,1.11,8.11,7.91,6.11,1.87,skin,PELT)
		mask(.0,.0,3.74,6.61,6.27,2.41,1.47,FEATHER,PELT)
		joint(J.LIZARD_EYE)
		mask(.0,.11,4.91,4.77,4.84,1.87,1.01,TIDAL,GEM)
		mask(.0,.21,5.61,2.97,3.14,1.44,.67,NIGHT,GEM)
		box(.47,.77,6.47,1.17,1.11,.41,FEATHER,Finish.EYE)
		joint(J.LASH,Vector3(.0,2.11,4.11))
		box(.0,2.14,4.31,7.37,2.77,2.47,skin,PELT,Vector3(.0,.0,s*14))
		box(.0,1.01,4.89,7.41,.77,1.37,BAY,PELT,Vector3(.0,.0,s*14))
		pop()
	joint(J.LICK)
	for i in 5:
		var w:=4.71-i*.57
		box(.0,7.11-i*.87,-3.17-i*1.47,w,w,w,light,PELT,Vector3(45,0,0))
	slab(.0,5.01,-.41,20.11,2.81,18.11,4.41,WALNUT,PELT)
	box(.0,7.74,6.31,6.11,1.67,1.73,YOLK,BR)
	for s:int in [-1,1]:
		box(s*10.11,5.07,-1.61,1.11,3.47,3.91,GOLD,BR)
		box(s*10.74,5.07,-1.61,.51,1.77,2.47,WALNUT,PELT)
		box(s*11.17,5.07,-1.61,.57,1.07,1.11,YOLK,BR,Vector3(45,0,0))
		push(Vector3(4.87*s,7.74,5.61),Vector3(-36,s*17,11*s))
		_disk(Vector3.ZERO,4.17,4.17,BLUE_STEEL,YOLK)
		ring(.0,.0,-1.11,4.11,.94,1.11,GOLD,BR,10)
		box(.21,-.71,3.34,3.61,.71,.41,CERULEAN,GEM,Vector3(0,0,23))
		pop()
		if rank>=2:
			strip([Vector3(8.81*s,4.74,-1.47),Vector3(s*11.41,8.41,-4.11),
				Vector3(s*12.11,12.87,-5.71)],1.17,1.61,YOLK,BR)
			_kite(Vector3(s*12.11,12.87,-5.71),4.61,light,YOLK)
			for i in 3:
				var p:=Vector3(9.41*s,7.11,-4.11)
				_feather(p,p+Vector3((4.11+i*2.11)*s,6.61-i*2.47,-3.44),2.47,light,stripe,1.67)
	pop()

func _wand(spore:Color,tincture:Color) -> void:
	var p:=Vector3(.0,36.81,16.41)
	joint(J.BLOWPIPE,p)
	mask(.0,36.81,16.61,3.11,1.34,2.91,.31,BLUSH,PELT)
	var center:=Vector3(14.47,37.37,19.41)
	var r:=3.67+.27*rank
	var rim:=center+Vector3(-.93*r,-.34*r,.0)
	strip([p,Vector3(2.41,36.97,18.47),rim],1.17,1.17,YOLK,BR)
	strip([center+Vector3(.0,-r,.0),Vector3(13.41,29.61,18.41),
		Vector3(7.71,25.31,15.71),Vector3(9.44,21.67,10.77),
		Vector3(11.31,19.61,4.87)],1.14,1.31,WALNUT,PELT)
	ring(center.x,center.y,center.z,r,.93,1.41,GOLD,BR,12)
	ring(center.x,center.y,center.z+.61,r+.17,.67,.91,YOLK,BR,12)
	for i in 4:
		var a:=TAU*i/4.
		box(center.x+r*sin(a),center.y+r*cos(a),center.z+.41,1.44,1.61,1.87,
			spore if rank>=2 else YOLK,BR)
	if rank>=2: ring(center.x,center.y,center.z,r+1.17,.41,.84,tincture,GLASS,12)
	# Two arcs of soap clinging to the hoop leave the centre open.
	for i in [-3,-2,-1,2,3]:
		push(center,Vector3(0,0,30*i))
		box(.0,r-.87,1.01,.49*r,.74,.89,OPAL if i<0 else BLUSH,GLASS)
		if i==-2 or i==2:
			box(.0,r-1.61,1.31,1.39,1.47,1.31,FEATHER,Finish.EYE,Vector3(0,0,45))
		pop()
	tip(center+Vector3(.0,.0,1.97))
	for i in range(2+rank):
		var q:Vector3=[Vector3(21.31,44.81,14.71),Vector3(13.41,50.41,11.67),
			Vector3(21.71,54.61,6.31),Vector3(-1.11,49.71,4.41),
			Vector3(-12.41,49.11,2.61),Vector3(-18.17,41.41,-5.41)][i]
		var size:=2.71+1.11*absf(cos(i*1.41))
		joint(J.BUBBLE,q)
		push(q,Vector3(-14,i*17-27,11*i))
		for k in 12:
			var tint:Color=[FEATHER,ICE_BLUE,OPAL,BLUSH,ORCHID,CERULEAN][k>>1]
			var a:=TAU*k/12
			var b:=TAU*(k+1)/12
			link(Vector3(size*sin(a),size*cos(a),.0),Vector3(size*sin(b),size*cos(b),.0),
				.47,.44,tint,GLASS)
			if k%3==1:
				box(.87*size*sin(a),.91*size*cos(a),.44,1.01,.61,.61,FEATHER,Finish.EYE,
					Vector3(.0,.0,-rad_to_deg(a)))
		push(Vector3.ZERO,Vector3(.0,74,0))
		for k:int in [0,1,5,6,7]:
			var a:=TAU*k/12
			var b:=TAU*(k+1)/12
			link(Vector3(size*sin(a),size*cos(a),.0),Vector3(size*sin(b),size*cos(b),.0),
				.41,.44,ICE_BLUE,GLASS)
		pop()
		joint(J.SPARKLES)
		_pollen(Vector3.ZERO,size*.61,spore if i%2==0 else tincture)
		pop()
