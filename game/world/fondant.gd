extends "res://world/sugar_works.gd"
## Confectionery railway. The sponge, fillings and two liquids are made
## from the same support cells the simulation uses for placement.
const SugarRail := preload("res://world/sugar_rail.gd")
const Crust := preload("res://world/shortcake.gdshader")
const WindowShader := preload("res://world/pastry_window.gdshader")
var _train := SugarRail.new()
var _wheel: Node3D
var _fan: Node3D
var _clock_hand: Node3D
var _clock_frame: Transform3D
var _swirl_frame: Transform3D
var _swirl: Node3D
var _chocolate := Faces.new()
var _jelly := Voxels.new()

func _draw(_torrent: Material) -> void:
	tabletop(TABLE,true)
	_board()
	_cask()
	_cake()
	_waffle_wheel()
	_station()
	_peppermint()
	_garnish()
	_train.build(root,material)
	_bakery()
	_production()

func animate(t: float) -> void:
	super.animate(t)
	_train.animate(t)
	_work(t,_train.locomotive())
	if _wheel:
		_wheel.basis = Basis(Vector3.UP,.481)*Basis(Vector3.BACK,-t*.487)
	if _fan:
		_fan.rotation.z = t*0.851
	if _swirl:
		_swirl.transform = _swirl_frame*Transform3D(Basis(Vector3.UP,t*.758),Vector3.ZERO)
	if _clock_hand:
		_clock_hand.transform = _clock_frame*Transform3D(Basis(Vector3.UP,2.02-0.363*t),Vector3.ZERO)

func _board() -> void:
	# A glazed serving slab, visible between the cake and its railway.
	blocks.put(0,-2.862,0,29.833,0.474,17.436,PISTACHIO)
	blocks.put(0,-2.706,0,29.926,0.127,17.52,BRASS)
	blocks.put(0,-2.566,0,30.014,0.163,17.511,CREAM)
	blocks.put(0,-2.836,0,31.612,0.649,13.058,MINT)
	blocks.put(0,-2.654,0,31.719,0.088,13.141,BRASS)
	blocks.put(0,-2.554,0,31.767,0.129,13.236,CREAM)

func _cake() -> void:
	var sponge := Faces.new()
	var cocoa := Faces.new()
	var mint := Faces.new()
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			var h := layout.tile(x,z)
			if h == Layout.VOID:
				continue
			var xy := Layout.centre(x,z)
			var bed := h == Layout.BED
			var brown := x < -9
			var y := (COCOA_Y if brown else MINT_Y) if bed else 0.0
			var p := Vector3(xy.x,y,xy.y)
			var sheet := (cocoa if brown else mint) if bed else sponge
			sheet.top(p,0.5,0.5,Color.WHITE)
			if not bed:
				for corner in range(sheet.vertices.size()-4,sheet.vertices.size()):
					var point := sheet.vertices[corner]
					var shade := 1.0
					for prop in layout.props:
						var dist := Vector2(point.x-prop.x,point.z-prop.y).length()/prop.z
						shade = minf(shade,0.519+0.481*smoothstep(0.262,1.182,dist))
					sheet.colors[corner] = Color(shade,shade,shade)
			var edge := false
			for d: Vector2i in NEIGHBORS:
				var other := layout.tile(x+d.x,z+d.y)
				if other >= h:
					continue
				edge = true
				var n := Vector3(d.x,0,d.y)
				var a := p+n*0.25
				var l := n.cross(Vector3.UP)*0.25
				var depth := (BASE-y) if other == Layout.VOID else -0.969
				var dy := Vector3.UP*depth
				sheet.quad(a+l,a-l,a-l+dy,a+l+dy,Color.WHITE)
				if bed:
					continue
				if other == Layout.VOID and layout.road2_at(x,z)>1.91:
					_pipe_edge(a,n)
				var drip := rng.randf_range(0.153,0.395)
				blocks.box(a-n*0.041-Vector3.UP*drip*0.5,Vector3(0.196 if d.x else 0.482,drip,0.196 if d.y else 0.482),CREAM)
				if rng.randf() < 0.261:
					blocks.box(a-n*0.018-Vector3.UP*drip,Vector3(0.151,0.173,0.151),CREAM)
			if bed:
				if rng.randf()<0.136:
					var size := rng.randf_range(0.115,0.321)
					var tint: Color = (CREAM if brown else [CHERRY,MINT,ROSE][rng.randi()%3])
					blocks.box(p,Vector3.ONE*size,tint,Basis(Vector3.UP,rng.randf()))
				continue
			if layout.road2_at(x,z) < 1.116:
				continue
			if edge and rng.randf()<0.593:
				_mint_sprig(p,rng.randf_range(0.179,0.371),rng.randf()<0.234)
			elif rng.randf() < 0.146:
				for j in rng.randi_range(1,3):
					var dot := p+Vector3(rng.randf_range(-0.24,0.24),0.011,rng.randf_range(-0.24,0.24))
					blocks.box(dot,Vector3(0.101,0.021,0.034),SPRINKLES[rng.randi()%6],Basis(Vector3.UP,rng.randf_range(0,TAU)))
	var shortcake := ShaderMaterial.new()
	shortcake.shader = Crust
	sponge.attach(root,"Strawberry shortcake",shortcake)
	var chocolate := glaze(1)
	var cordial := glaze(2)
	cocoa.attach(root,"Milk chocolate river",chocolate)
	mint.attach(root,"Mint lagoon",cordial)
	_chocolate.attach(root,"Tempered chocolate falls",chocolate)
	_chocolate = null
	_wafer_bridge()
	_jelly.attach(root,"Peppermint drops",cordial)
	_jelly = null

func _pipe_edge(edge: Vector3,n: Vector3) -> void:
	# A fluted ribbon goes around the exposed upper lip. It projects out
	# from the cake, well inside the moving train's sweep on the viaduct.
	var along := n.cross(Vector3.UP)
	var tilt := Basis(Vector3.UP,atan2(n.x,n.z))
	var phase := edge.x*1.61+edge.z*1.517
	var icing := ROSE.lerp(CREAM,.52+.38*cos(phase))
	var p := edge+n*.084
	blocks.box(p-Vector3.UP*.147,Vector3(.512,.19,.144),JAM,tilt)
	blocks.box(p-Vector3.UP*.042,Vector3(.477,.184,.218),icing,tilt)
	for j in range(-1,2):
		var rib := p+along*(j*.146)+Vector3.UP*(.059-.043*absi(j))
		blocks.detail().box(rib,Vector3(.157,.142,.206),CREAM,tilt*Basis(Vector3.BACK,.37))
	if cos(phase)>.71:
		blocks.box(p+Vector3.UP*.171,Vector3(.267,.179,.251),CHERRY,tilt)
		blocks.box(p+Vector3.UP*.27,Vector3(.198,.071,.182),ROSE,tilt)
		blocks.box(p+tilt*Vector3(.107,.337,0),Vector3(.239,.071,.125),LEAF,tilt*Basis(Vector3.BACK,.419))
	elif sin(phase*3.51)>.436:
		blocks.box(p+n*.047+Vector3.DOWN*.237,Vector3(.162,.253,.134),icing,tilt)
	if n.z>.5 and edge.z>5.82:
		# Scalloped icing swags follow the real exposed face, so they stop at
		# the two mint spillways instead of spanning their open channels.
		for i in 4:
			var q := p+Vector3(.126*(i-1.5),0,.079)
			var a := q.x*PI*.986
			var axis := Basis(Vector3.BACK,-.526*sin(a))
			q.y -= .308+.261*(1.-cos(a))
			blocks.box(q,Vector3(.148,.153,.141),CREAM,axis)
			blocks.detail().box(q+Vector3(0,-.13,.018),Vector3(.146,.067,.117),ROSE,axis)
			if absf(sin(a*.5))<.095:
				blocks.box(q+Vector3.BACK*.086,Vector3(.266,.244,.194),JAM,Basis(Vector3.BACK,.785))
				blocks.box(q+Vector3(.024,.036,.193),Vector3(.137,.129,.073),CUSTARD,Basis(Vector3.BACK,.785))

func _wafer_bridge() -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis(Vector3.UP,-0.12),Vector3(0.469,-0.027,6.493))
	for i in range(-8,9):
		var x := i*0.226
		var y := 0.275-0.073*x*x
		var rot := Basis(Vector3.BACK,-0.146*x)
		blocks.put(x,y,0,0.245,0.154,0.838,CARAMEL,rot)
		blocks.put(x,y+0.064,0,0.047,0.099,0.84,COOKIE,rot)
		for j in range(-2,3):
			blocks.put(x,y+0.065,j*0.195,0.232,0.098,0.042,COOKIE,rot)
		if i%5==0:
			for s in [-1.0,1.0]:
				blocks.put(x,-0.407,s*0.321,0.13,1.152,0.129,CARAMEL)
				blocks.put(x,y+0.089,s*0.375,0.152,0.451,0.133,COOKIE)
				blocks.put(x,y+0.301,s*0.374,0.158,0.078,0.142,CREAM)
	for i in 18:
		var x := rng.randf_range(-0.811,1.439)
		var z := rng.randf_range(5.443,8.255)
		var r := rng.randf_range(0.079,0.245)
		_jelly.put(x,MINT_Y+0.05,z,r,r*0.806,r,MINT)
	blocks.frame = prev

func _mint_sprig(p: Vector3, r: float, flower: bool) -> void:
	var a := rng.randf_range(0.0,TAU)
	for i in 4:
		var n := Basis(Vector3.UP,a+1.57*i)
		var h := r*rng.randf_range(0.228,0.546)
		var loc := p+n*Vector3(0,h*0.412,r*0.461)
		var leaf := n*Basis(Vector3.RIGHT,-0.364)
		blocks.box(loc,Vector3(r*.548,h,r*.659),LEAF.lerp(MELON,rng.randf()),leaf)
		if r>.294:
			blocks.box(loc+leaf*Vector3(0,.026,r*.353),Vector3(r*.294,h*.721,r*.321),MELON,leaf)
			blocks.box(loc+leaf*Vector3(0,h*.503,r*.069),Vector3(r*.088,r*.036,r*.63),Color("dce65c"),leaf)
	if flower:
		var middle := p+Vector3.UP*r*0.753
		blocks.box(middle,Vector3.ONE*r*0.349,COOKIE)
		for j in 5:
			var n := Basis(Vector3.UP,a+j*TAU/5)
			blocks.box(middle+n*Vector3(0,-0.036,r*0.317),Vector3(r*0.294,r*0.215,r*0.337),CREAM,n)

func _cask() -> void:
	# Barrel staves follow the pouring axis. The same tempered glaze flows
	# along the curved lip, down the fall and out into the lower channel.
	var tap := Vector3(-12.743,2.401,-4.525)
	var bearing := Vector3(-0.455,0.252,-0.887).normalized()
	var axle := bearing.cross(Vector3.UP).normalized()
	var axis := Basis(axle,bearing,axle.cross(bearing))
	blocks.frame = Transform3D(axis,tap)
	for j in 12:
		var radius := 1.078+sin(j*PI/11.0)*0.248
		for i in 24:
			var turn := Basis(Vector3.UP,TAU*i/24)
			var warmth := 0.48+0.273*sin(i*41.83)+rng.randf_range(-0.133,0.133)
			var mat := CHOCOLATE.lerp(Color("bd562d"),warmth)
			blocks.box(turn*Vector3(0,0.207*j,radius-0.065),Vector3(radius*0.27,0.219,0.139),mat,turn)
			if j==0:
				blocks.box(turn*Vector3(0,-0.077,radius-0.034),Vector3(radius*0.247,0.093,0.209),HONEY,turn)
			if j in [2,6,10] and i%2==0:
				blocks.box(turn*Vector3(0,0.207*j,radius+0.063),Vector3(0.074,0.076,0.067),CUSTARD,turn)
		if j in [2,6,10]:
			tube(Transform3D(Basis.IDENTITY,Vector3.UP*0.207*j),radius+0.044,0.149,0.098,GOLD,24)
	disk(Vector3.UP*2.261,1.102,0.148,CHOCOLATE,16)
	disk(Vector3.UP*1.973,1.089,0.294,COCOA,16)
	blocks.put(0,1.19,1.596,0.442,0.821,0.191,GOLD)
	for s in [-1.0,1.0]:
		blocks.put(0,1.193+s*0.381,1.439,0.434,0.196,0.43,BRASS)
		blocks.put(0,1.193+s*0.39,1.571,0.463,0.108,0.274,GOLD)
	blocks.frame = Transform3D.IDENTITY
	var pivot := tap+bearing*1.213
	for s in [-1.0,1.0]:
		var v: Vector3 = pivot+axle*s*1.389
		blocks.box(Vector3(v.x,0.972,v.z),Vector3(0.408,3.591,0.429),CHOCOLATE)
		blocks.box(v+Vector3.UP*0.112,Vector3(0.491,0.571,0.496),BRASS)
		blocks.beam(pivot,v+axle*s*0.528,0.251,0.251,GOLD)
		for h in [-0.232,0.771,1.756,2.624]:
			blocks.put(v.x,h,v.z,0.507,0.145,0.511,GOLD)
		blocks.put(v.x,0.029,v.z,0.569,0.443,0.622,COOKIE)
		blocks.put(v.x,1.601,v.z+0.209,0.236,2.543,0.094,MOCHA)
		blocks.beam(v+Vector3.DOWN*1.25,Vector3(v.x,0.09,v.z+0.963),0.163,0.162,CHOCOLATE)
		blocks.beam(v+Vector3.DOWN*1.25,Vector3(v.x,0.09,v.z-0.817),0.164,0.161,CHOCOLATE)
		blocks.frame = Transform3D(Basis(axle.cross(Vector3.UP),axle,Vector3.UP),v)
		disk(Vector3.UP*s*0.277,0.281,0.131,MOCHA)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*s*0.299),0.272,0.113,0.055,COOKIE)
		disk(Vector3.UP*s*0.471,0.139,0.223,BRASS,8)
		blocks.frame = Transform3D.IDENTITY
	# Continuous rings keep the glossy sheet closed when seen side-on.
	var loops: Array[PackedVector3Array] = []
	var origin := tap+Vector3.DOWN*0.441
	var guide := PackedVector3Array([
		origin+bearing*1.37,origin+bearing*0.442,origin,
		origin+Vector3(0.123,-0.035,0.289),origin+Vector3(0.217,-0.213,0.488),
		origin+Vector3(0.287,-0.471,0.589),Vector3(-12.373,COCOA_Y+0.17,-3.756),
		Vector3(-12.364,COCOA_Y-0.13,-3.751)])
	for k in guide.size():
		var path := guide[mini(k+1,guide.size()-1)]-guide[maxi(0,k-1)]
		var norm := path.cross(axle).normalized()
		var outline := PackedVector3Array()
		for j in 32:
			var a := TAU*j/32.0
			var breadth := 0.809 if k<6 else (0.657 if k==6 else 0.929)
			var drape := sin(a)*(0.307+0.031*cos(13.0*a))
			outline.append(guide[k]+axle*(cos(a)*breadth)+norm*drape)
		loops.append(outline)
		if k == 0:
			continue
		for j in 32:
			var m := (j+1)%32
			_chocolate.quad(loops[k-1][j],loops[k][j],loops[k][m],loops[k-1][m],CHOCOLATE)
	for j in 12:
		var a := TAU*j/12
		var p := guide[-1]+Vector3(0.759*cos(a),0.184,0.291*sin(a))
		blocks.box(p,Vector3.ONE*rng.randf_range(0.076,0.149),ALMOND if j%3==1 else MOCHA)

	var spray := Voxels.new()
	for j in 41:
		var a := TAU*j/41
		var r := rng.randf_range(0.047,0.128)
		var source := guide[-1]+Vector3(0.516*cos(a),0.021,0.229*sin(a))
		spray.sway = a/TAU
		spray.glow = rng.randf()
		spray.gradient = rng.randf()
		spray.box(source,Vector3(r,r*1.473,r),[MOCHA,CHOCOLATE,COCOA,ALMOND][j%4],Basis(Vector3.BACK,a))
	var splash := ShaderMaterial.new()
	splash.shader = preload("res://world/cocoa_splash.gdshader")
	_flows.append(splash)
	spray.attach(root,"Cocoa pearls",splash,false).extra_cull_margin = 1.41

func _wafer(p:Vector3,size:Vector3)->void:
	# Raised biscuit lattice on all six faces. Full-height interlocking
	# slabs used to cover up the recesses when seen along a normal.
	blocks.box(p,size,BRONZE)
	for axis in 3:
		var across:=(axis+1)%3
		var count:=maxi(2,roundi(size[axis]/.126))
		for i in count+1:
			var base:=Vector3.ZERO
			base[axis]=(float(i)/count-.5)*size[axis]
			for face in [across,(axis+2)%3]:
				var cross:=Vector3.ONE*.034
				cross[3-axis-face]=size[3-axis-face]+.031
				for s:float in [-1.,1.]:
					var offset:=base
					offset[face]=s*(size[face]*.5+.012)
					blocks.box(p+offset,cross,COOKIE if axis!=1 else TOFFEE)

func _waffle_wheel() -> void:
	var hub := Vector3(-12.58,.973,-.527)
	var side := Basis(Vector3.UP,.481)
	var prev := blocks
	blocks = Voxels.new()
	tube(Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3.ZERO),1.101,0.477,0.142,CHOCOLATE,24)
	for i in 10:
		var a := Basis(Vector3.BACK,i*TAU/10)
		blocks.frame = Transform3D(a,Vector3.ZERO)
		blocks.put(0,0.682,0,0.168,1.312,0.182,BRASS)
		blocks.put(0,0.696,0.158,0.115,1.189,0.151,COOKIE)
		blocks.put(0,1.03,0.249,0.183,0.183,0.069,GOLD,Basis(Vector3.BACK,0.785))
		blocks.put(0,1.029,0.288,0.08,0.08,0.046,COCOA)
		blocks.put(.0,1.183,.0,.279,.248,.337,CHOCOLATE)
		blocks.put(.0,1.274,.0,.413,.061,.449,TOFFEE)
		_wafer(Vector3(.0,1.48,.0),Vector3(.577,.443,.761))
	blocks.frame = Transform3D.IDENTITY
	tube(Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(0,0,0.166)),0.341,0.638,0.201,GOLD)
	for s in [-1.0,1.0]:
		tube(Transform3D(Basis(Vector3.RIGHT,PI/2),Vector3(0,0,s*0.214)),1.113,0.087,0.049,COOKIE,24)
	_wheel = blocks.attach(root,"Waffle paddle wheel",material)
	_wheel.position = hub
	blocks = prev
	blocks.frame = Transform3D(side,hub)
	blocks.put(0,0,0,0.319,0.314,1.913,CHOCOLATE)
	for s in [-1.0,1.0]:
		blocks.put(.0,-.821,s*.673,.263,2.247,.286,CHOCOLATE)
		var foot:=Vector3(.0,-1.717,.669*s)
		blocks.beam(foot+Vector3.LEFT*1.647,foot+Vector3.RIGHT*1.647,.267,.357,COCOA)
		blocks.beam(foot+Vector3.LEFT*1.553,Vector3(.0,-.068,.673*s),.189,.193,MOCHA)
		blocks.beam(foot+Vector3.RIGHT*1.553,Vector3(.0,-.068,.673*s),.189,.193,MOCHA)
		blocks.put(.0,.0,s*.867,.258,.274,.168,CHOCOLATE)
		blocks.put(.0,.0,s*.946,.139,.164,.074,COOKIE)
		blocks.put(0,-0.619,s*0.673,0.292,0.106,0.322,BRASS)
		blocks.put(0,-1.051,s*0.673,0.361,0.331,0.378,MOCHA)
		blocks.put(0,0,s*0.713,0.395,0.392,0.257,BRASS,Basis(Vector3.BACK,PI*0.25))
		for x:float in [-1.596,1.596]:
			blocks.put(x,-1.691,s*.669,.284,.359,.393,CARAMEL)
			blocks.put(x,-1.531,s*.669,.339,.068,.425,COOKIE)
	blocks.frame = Transform3D.IDENTITY

func _window(x: float, y: float, z: float, w: float, h: float) -> void:
	blocks.put(x,y,z,w+0.179,h+0.149,0.161,COCOA)
	blocks.glow = 1.696
	blocks.put(x,y,z+0.072,w,h,0.063,LAMP)
	blocks.glow = 0.0
	for j in range(-1,2):
		blocks.put(x+w*0.5*j,y,z+0.126,0.054,h,0.119,MOCHA)
		blocks.put(x,y+h*0.5*j,z+0.116,w+0.093,0.069,0.092,MOCHA)
	blocks.put(x,y-h*0.5-0.103,z+0.051,w+0.211,0.117,0.267,CREAM)
	for j in range(-3,4):
		blocks.put(x+j*w*0.152,y+h*0.5+0.089-0.011*j*j,z+0.06,w*0.182,0.123,0.158,CREAM)

func _whip(p: Vector3, r: float) -> void:
	# Each ridge follows the twist of the pastry tip. The centre curls over at the peak.
	var prev := blocks.frame
	blocks.frame *= Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*r),p)
	var bands := 9 if r>0.464 else 6
	var flutes := 9 if r>0.464 else 6
	for j in bands:
		var v := float(j)/(bands-1)
		var radius := 0.492*pow(1.0-v,0.627)+0.029
		var height := 0.093+0.788*v
		var drift := Vector3(0.136*v*v*v,height,-0.057*v*v)
		disk(drift,radius*0.846,1.16/bands,CREAM,8)
		for side in flutes:
			var turn := Basis(Vector3.UP,side*TAU/flutes+v*2.518)
			var tint := CREAM.lerp(ALMOND,0.11+0.097*sin(side*1.98))
			var center := drift+turn*Vector3(0,0,radius*0.748)
			var size := Vector3(radius*0.491+0.024,1.224/bands,radius*0.559)
			blocks.detail().box(center,size,tint,turn*Basis(Vector3.BACK,-0.48))
	blocks.put(0.144,0.971,-0.047,0.09,0.176,0.079,CREAM,Basis(Vector3.BACK,-0.339))
	blocks.frame = prev

func _station() -> void:
	var p := Vector3(12.01,0,-5.566)
	var home := Transform3D(Basis(Vector3.UP,-0.123),p)
	blocks.frame = home
	# Two spiral wafer chimneys sit on the far slope. Their ridges and
	# chocolate cores share the shadow batch with the rest of the station.
	for s: float in [-1.,1.]:
		var top := 4.316 if s>0 else 3.961
		var stem := Vector3(1.114*s,top,-.931)
		disk(stem-Vector3.UP*.849,.267,1.695,ALMOND,8)
		for j in 27:
			var a := Basis(Vector3.UP,j*TAU/11.)
			var q := stem+a*Vector3(0,-.112-j*.054,.253)
			blocks.box(q,Vector3(.177,.164,.069),CHERRY if s>0 else CHOCOLATE,a*Basis(Vector3.BACK,-.33))
		disk(stem,.327,.13,CHOCOLATE,8)
		tube(Transform3D(Basis.IDENTITY,stem+Vector3.UP*.082),.354,.091,.129,CREAM,12)
	# Split the station around an open oven. The path meets a hot hearth
	# below the clock instead of running into a luminous front panel.
	blocks.put(.0,1.006,-1.249,4.334,1.93,.617,CARAMEL)
	for s:float in [-1.,1.]:
		blocks.put(s*1.618,.181,.0,1.357,.424,3.151,MOCHA)
		blocks.put(s*1.639,.276,.0,1.369,.115,3.204,CREAM)
		blocks.put(s*1.545,1.162,.0,1.263,1.726,2.963,CARAMEL)
		for j in 7:
			for i in 4:
				blocks.put(.884*s,.176+j*.215,-.864+.649*i+.083*(j%2),
					.166,.198,.633,CHOCOLATE if (j+i)%3 else MOCHA)
		for j in 16:
			blocks.put(s*.793,.128,j*.163-.945,.078,.159,.136,BRASS)
			blocks.put(s*.811,.216,j*.163-.945,.126,.049,.149,TOFFEE)
	for i in 16:
		blocks.put(.0,.024,i*.164-.911,1.637,.065,.159,CHOCOLATE if i%3 else COCOA)
	for j in 13:
		var a:=(j+.5)*PI/13
		var spin:=Basis(Vector3.BACK,a)
		var v:=Vector3(.0,1.119,.0)+spin*Vector3(.911,.0,.0)
		blocks.box(v,Vector3(.172,.211,3.134),CHOCOLATE if j%2 else BRONZE,spin)
		blocks.box(v+Vector3.BACK*1.57,Vector3(.211,.208,.249),CARAMEL,spin)
		blocks.glow=.529
		blocks.box(v+Vector3.BACK*1.661,Vector3(.211,.168,.122),COOKIE,spin)
		blocks.glow=.0
	var fire:=ShaderMaterial.new()
	fire.shader=preload("res://world/bread_oven.gdshader")
	_flows.append(fire)
	var wall:=Faces.new()
	wall.quad(home*Vector3(-.973,2.11,-.89),home*Vector3(.973,2.11,-.89),
		home*Vector3(.973,.054,-.89),home*Vector3(-.973,.054,-.89),CREAM)
	wall.uv=PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN])
	wall.attach(root,"Firebox",fire)
	accent(home*Vector3(.0,.846,.131),3.453,2.874,Color("ff8328"),1)
	for i in 7:
		var shade:=Color("ff8531") if i%2 else Color("ffcf33")
		blocks.glow=2.17
		blocks.put((i-3.)*.217,.124,-.675+.163*sin(i),.311,.193,.311,shade,Basis(Vector3.RIGHT,.187*i))
		blocks.glow=.0
	blocks.put(0,1.929,0,4.387,0.243,3.058,MOCHA)
	for s in [-1.0,1.0]:
		for j in 7:
			blocks.put(s*2.128,0.441+j*0.218,1.472,0.171,0.207,0.174,CREAM if j%2==0 else ALMOND)
		_window(s*1.521,1.09,1.518,0.554,0.831)
		blocks.frame = home*Transform3D(Basis(Vector3.UP,s*PI*0.5),Vector3(s*2.153,0,0))
		_window(-0.627,1.09,0,0.623,0.813)
		_window(0.627,1.09,0,0.623,0.813)
		blocks.frame = home
		for j in 3:
			blocks.put(s*1.631,0.203,j*0.421+1.361,0.829-j*0.112,0.494-j*0.117,0.476,COOKIE)
		_whip(Vector3(s*1.493,0.368,1.862),0.533)
		blocks.put(s*1.192,1.944,1.523,0.234,0.267,0.226,CHERRY)
		blocks.put(s*1.192,1.944,1.621,0.14,0.142,0.126,ROSE,Basis(Vector3.BACK,PI*0.25))
	for s in [-1.0,1.0]:
		for j in 7:
			blocks.put(s*0.899,0.137+j*0.176,1.691,0.196,0.192,0.259,CREAM if j%2==0 else ROSE)
		for j in 5:
			blocks.put(s*0.899,1.207+j*0.034,1.704,0.234,0.044,0.311,ALMOND)
	for j in range(-7,8):
		blocks.put(j*0.124,1.946-0.01*j*j,1.683,0.148,0.193,0.255,CREAM)
	for j in range(-10,11):
		var h := 1.393-absf(j)*0.131
		blocks.put(j*0.208,2.006+h*0.5,0,0.216,h,3.016,CARAMEL)
		blocks.put(j*0.221,2.092+h,0,0.242,0.17,3.644,PISTACHIO)
		for k in 8:
			blocks.put(j*0.221,2.207+h,k*0.441-1.527,0.235,0.108,0.431,MINT.lerp(PISTACHIO,rng.randf()))
			if j!=0:
				blocks.put(j*0.221,2.253+h,k*0.441-1.556,0.242,0.069,0.064,Color("5ecea1"))
		for s in [-1.0,1.0]:
			blocks.put(j*0.221,2.076+h,s*1.795,0.238,0.267,0.192,CREAM)
			blocks.put(j*0.221,2.151+h,s*1.806,0.175,0.229,0.236,CREAM,Basis(Vector3.BACK,0.523))
			blocks.put(j*0.221,1.964+h,s*1.774,0.157,0.137 if j%3 else 0.249,0.162,CREAM)
	for s in [-1.0,1.0]:
		for j in range(-6,7):
			blocks.put(s*2.212,2.084,j*0.269,0.259,rng.randf_range(0.209,0.451),0.278,CREAM)
			if s>0:
				blocks.put(0,3.593,j*0.265,0.374,0.23,0.243,CREAM)
				blocks.put(0,3.71,j*0.265,0.212,0.155,0.157,CREAM,Basis(Vector3.RIGHT,0.541))
		_station_tower(s)
		_station_display(s,home)
	var dial := home*Transform3D(Basis(Vector3.RIGHT,PI*0.5),Vector3(0,2.595,1.548))
	blocks.frame = dial
	disk(Vector3.ZERO,0.482,0.108,MOCHA,12)
	disk(Vector3.UP*0.072,0.404,0.102,CUSTARD,12)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*0.122),0.453,0.149,0.078,CREAM,16)
	for j in 12:
		var a := Basis(Vector3.UP,TAU*j/12)
		blocks.box(a*Vector3(0,0.134,0.334),Vector3(0.032,0.054,0.041),BRASS,a)
	_clock_frame = dial.translated_local(Vector3(0,0.195,0))
	var pointer := Voxels.new()
	pointer.put(0,0,0.128,0.059,0.058,0.307,CHOCOLATE)
	pointer.put(0,0,0.26,0.087,0.078,0.084,CHERRY,Basis(Vector3.UP,0.785))
	pointer.put(0,0.044,0,0.118,0.086,0.116,GOLD,Basis(Vector3.UP,0.785))
	_clock_hand = pointer.attach(root,"Last train for the pâtisserie",material,false)
	blocks.beam(Vector3(0,0.151,0),Vector3(-0.112,0.153,-0.143),0.065,0.057,CHOCOLATE)
	blocks.frame = home
	blocks.put(-1.091,3.207,-0.827,0.483,1.287,0.503,CHOCOLATE)
	for row in 6:
		blocks.put(-1.091,3.011+row*0.126,-0.827,0.511,0.108,0.527,MOCHA if row%2 else CARAMEL)
	for j in range(-5,6):
		blocks.put(j*0.126,1.891-0.011*j*j,1.824,0.088,0.176,0.081,CREAM,Basis(Vector3.BACK,.347))
	for s in [-1.0,1.0]:
		for j in 5:
			var turn := Basis(Vector3.BACK,j*TAU/5.0)
			blocks.box(Vector3(s*.887,2.318,1.553)+turn*Vector3.UP*.143,Vector3(.154,.151,.119),CREAM,turn)
		blocks.put(s*.887,2.318,1.606,.157,.158,.119,CHERRY,Basis(Vector3.BACK,0.785))
	blocks.put(-1.09,3.881,-0.827,0.571,0.225,0.546,COOKIE)
	_whip(Vector3(-1.09,3.981,-0.827),0.551)
	bell(Vector3(0,2.042,1.818),0.791)
	blocks.frame = Transform3D.IDENTITY
	accent(home*Vector3(0,0.874,2.062),1.64,3.211,LAMP)

func _station_tower(s: float) -> void:
	var prev := blocks.frame
	blocks.frame *= Transform3D(Basis.IDENTITY,Vector3(s*2.008,0,1.277))
	blocks.put(0,1.382,0,0.606,2.401,0.537,MOCHA)
	for row in 13:
		var y := 0.436+row*0.154
		var tone := [ALMOND,CREAM,CUSTARD][row%3] as Color
		blocks.put(s*0.256,y,0.122,0.167,0.161,0.482,tone)
		if row%2==1:
			blocks.put(s*0.144,y,0.299,0.289,0.16,0.139,CREAM)
	blocks.put(0,2.327,0,0.787,0.177,0.707,PISTACHIO)
	blocks.put(0,2.444,0,0.824,0.161,0.773,MINT)
	for i in range(-2,3):
		blocks.put(i*0.163,2.521,0.324,0.18,0.231 if i%2==0 else .154,0.172,CREAM)
		blocks.put(s*.351,2.501,i*.151,.157,.146 if i%2 else .204,.16,CREAM)
	disk(Vector3.UP*2.593,0.361,0.132,COOKIE)
	_whip(Vector3.UP*2.639,0.748)
	blocks.put(.074,3.423,-.029,.054,.339,.046,GOLD)
	blocks.put(.074,3.637,-.029,.173,.173,.152,CHERRY,Basis(Vector3.BACK,.785))
	blocks.put(.054,3.65,.055,.082,.079,.054,ROSE)
	blocks.frame = prev

func _station_display(s: float, home: Transform3D) -> void:
	# Serving hatches with striped awnings, pastries and hanging brass rails.
	blocks.frame = home*Transform3D(Basis(Vector3.UP,s*PI*.5),Vector3(s*2.17,0,0))
	blocks.put(0,0.533,0.18,2.441,.165,.531,MOCHA)
	blocks.put(0,0.613,0.181,2.47,.079,.542,ALMOND)
	for i in range(-6,7):
		var x := i*0.188
		var stripe := CHERRY if i%2 else CREAM
		blocks.put(x,1.918,.263,.192,.095,.737,stripe,Basis(Vector3.RIGHT,.392))
		blocks.put(x,1.713,.587,.194,.227,.089,stripe)
		blocks.put(x,1.598,.587,.144,.078,.095,stripe)
		if i%3==0:
			blocks.put(x,.698,.233,.226,.088,.251,COOKIE)
			blocks.put(x,.756,.233,.222,.059,.252,JAM)
			_whip(Vector3(x,.773,.225),.215)
			blocks.put(x+.03,1.002,.233,.091,.092,.094,CHERRY)
	for side in [-1.0,1.0]:
		blocks.put(side*1.173,1.19,.369,.068,1.212,.068,BRASS)
		blocks.put(side*1.171,.799,.37,.095,.278,.096,GOLD)
	blocks.frame = home

func _peppermint() -> void:
	var base := Vector3(0.056,0,-6.455)
	blocks.frame = Transform3D(Basis.IDENTITY,base)
	disk(Vector3.UP*0.211,1.231,0.431,COOKIE)
	disk(Vector3.UP*0.463,1.162,0.209,CREAM)
	disk(Vector3.UP*0.647,0.884,0.271,PISTACHIO)
	for j in 11:
		disk(Vector3.UP*(0.844+j*0.183),0.671-j*0.024,0.187,CHERRY if j%2 else CREAM)
	disk(Vector3.UP*2.838,0.535,0.218,PISTACHIO)
	_whip(Vector3.UP*2.927,0.631)
	blocks.put(0,2.484,0.459,0.237,0.237,1.036,CHOCOLATE)
	blocks.frame = Transform3D.IDENTITY
	var prev := blocks
	blocks = Voxels.new()
	for i in 4:
		blocks.frame = Transform3D(Basis(Vector3.BACK,i*PI*0.5),Vector3.ZERO)
		for j in 6:
			blocks.put(0.039*j,0.473+j*0.175,0,0.203+j*0.046,0.193,0.171,CHERRY if j%3==1 else CREAM)
	blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*0.5),Vector3(0,0,0.151))
	disk(Vector3.ZERO,0.656,0.241,CREAM,16)
	for i in 16:
		if i%2==0:
			continue
		for j in 4:
			var a := Basis(Vector3.UP,i*TAU/16+j*0.086)
			blocks.box(a*Vector3(0,0.149,0.142+j*0.149),Vector3(0.064+j*0.063,0.089,0.177),CHERRY,a)
	disk(Vector3.UP*0.195,0.119,0.114,GOLD,8)
	_fan = blocks.attach(root,"Peppermint pinwheel",material)
	_fan.position = base+Vector3(0,2.487,0.97)
	blocks = prev

func _pastry(p: Vector3, radius: float, height: float, filling: Color) -> void:
	# Individually piped tartlets share a fluted shell, with a visible
	# sponge, cream and fruit layer above a thin gilded plate.
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis.IDENTITY.scaled(Vector3(radius,height,radius)),p)
	disk(Vector3.UP*.054,1.121,.119,COOKIE,16)
	disk(Vector3.UP*.126,1.057,.071,CREAM,16)
	disk(Vector3.UP*.257,.893,.242,CARAMEL,16)
	disk(Vector3.UP*.472,.906,.236,CREAM,16)
	disk(Vector3.UP*.655,.895,.202,filling,16)
	disk(Vector3.UP*.833,.906,.181,ALMOND,16)
	disk(Vector3.UP*.947,.884,.156,CREAM,16)
	for i in 20:
		var a := Basis(Vector3.UP,TAU*i/20)
		blocks.box(a*Vector3(0,.304,.891),Vector3(.209,.32,.144),COOKIE,a)
		blocks.box(a*Vector3(0,.948,.858),Vector3(.216,.154,.143),CREAM,a)
		if i%2==0:
			blocks.box(a*Vector3(0,.652,.903),Vector3(.148,.267,.116),filling.lerp(CREAM,.293),a*Basis(Vector3.BACK,.786))
			blocks.box(a*Vector3(0,.993,.749),Vector3(.144,.129,.137),CREAM,a)
	blocks.frame = prev

func _macaron(p: Vector3, r: float, tint: Color, roll := .0) -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis(Vector3.BACK,roll).scaled(Vector3.ONE*r),p)
	disk(Vector3.ZERO,.921,.334,CREAM)
	for s in [-1.,1.]:
		disk(Vector3.UP*s*.201,1.009,.138,tint.darkened(.116))
		disk(Vector3.UP*s*.384,.994,.287,tint)
		disk(Vector3.UP*s*.557,.806,.109,tint.lightened(.064))
		disk(Vector3.UP*s*.636,.563,.061,tint.lightened(.116))
		for i in 13:
			var turn := Basis(Vector3.UP,TAU*i/13)
			blocks.box(turn*Vector3(0,s*.221,.963),Vector3(.163,.137,.159),tint.lightened(.026),turn)
	blocks.frame = prev

func _tuiles(p: Vector3, yaw: float, r: float) -> void:
	var prev := blocks.frame
	for i in 2:
		var axis := Basis(Vector3.UP,yaw+i*.98)*Basis(Vector3.BACK,-.324+.597*i)
		blocks.frame = Transform3D(axis.scaled(Vector3.ONE*r),p+Vector3(-.081*i,0,.17*i))
		_wafer(Vector3(0,.651,0),Vector3(.376,1.299+.327*i,.193))
		blocks.put(0,1.246+.16*i,0,.424,.223,.243,CHOCOLATE)
		for j in 3:
			blocks.put((j-1)*.13,1.212+.16*i,.112,.124,.246+j*.094,.047,CHOCOLATE)
			blocks.put((j-1)*.122,1.244+.16*i,.132,.062,.092,.032,SPRINKLES[(j+i*2)%5],Basis(Vector3.BACK,2.176*j))
	blocks.frame = prev

func _slice_orange(p: Vector3, r: float, yaw: float) -> void:
	var prev := blocks.frame
	var axis := Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,1.06)
	blocks.frame = Transform3D(axis.scaled(Vector3.ONE*r),p)
	disk(Vector3.ZERO,1.041,.218,CARAMEL,16)
	disk(Vector3.UP*.066,.923,.159,CREAM,16)
	disk(Vector3.UP*.106,.859,.133,Color("ff9c29"),16)
	for i in 10:
		var a := Basis(Vector3.UP,TAU*i/10)
		blocks.box(a*Vector3(0,.156,.487),Vector3(.04,.071,.797),ALMOND,a)
		blocks.box(a*Vector3(.121,.183,.641),Vector3(.116,.034,.248),Color("ffcc46"),a)
	blocks.frame = prev

func _garnish() -> void:
	_strawberry(Vector3(-9.743,0,-6.823),1.473,0.346)
	_tuiles(Vector3(-10.625,0,-7.609),.548,1.213)
	_slice_orange(Vector3(-8.779,.429,-6.793),.632,-.884)
	_pastry(Vector3(-5.621,0,-7.621),1.033,.829,JAM)
	_tuiles(Vector3(-5.961,.792,-7.971),.079,1.161)
	_whip(Vector3(-5.008,.814,-7.634),.789)
	for j in 5:
		var x:=-2.72+j*.716
		var p:=Vector3(x,.0,7.43+.114*cos(j))
		if layout.surface(Vector2(p.x,p.z))!=0. or layout.can_build(Vector2(p.x,p.z)):continue
		if j%2:
			_whip(p,.533)
		else:
			_mint_sprig(p,.61,true)
	_pastry(Vector3(12.132,0,6.311),.894,.523,CHOCOLATE)
	_strawberry(Vector3(12.248,.512,6.691),.68,-.276)
	_slice_orange(Vector3(12.864,.816,6.488),.468,.862)
	_tuiles(Vector3(12.473,.497,6.134),.624,.957)
	_macaron(Vector3(-5.671,.31,7.527),.539,ROSE,-.09)
	_macaron(Vector3(-5.667,.901,7.613),.501,Color("77cfbb"),.204)
	_macaron(Vector3(-4.813,.384,7.537),.478,Color("ffd571"),-1.16)
	_whip(Vector3(-5.678,1.198,7.627),.299)
	_strawberry(Vector3(-10.462,0,2.149),.832,-.531)
	_pastry(Vector3(8.629,0,-7.51),.791,.914,JAM)
	_whip(Vector3(8.452,.93,-7.537),.961)
	_strawberry(Vector3(8.95,.922,-7.43),.454,-.869)
	_tuiles(Vector3(8.766,.883,-7.78),.663,1.074)
	_macaron(Vector3(4.076,.291,7.858),.432,ROSE)
	_macaron(Vector3(4.034,.859,7.871),.422,Color("60c3b9"),-.14)
	_tuiles(Vector3(-10.894,0,7.92),-.559,.901)
	_slice_orange(Vector3(-10.195,.286,7.853),.406,.561)
	for idx in [5,8,10,12]:
		var s := layout.props[idx]
		var size := minf(1.143,s.z*1.116)
		if s.y>0.0:
			size *= 0.795
		if idx==10 or idx==12:
			# Lower the candy shades so they clear the inside bends.
			size*=.493 if idx==10 else .559
		_fondant_lamp(Vector3(s.x,.816 if idx==5 else 0.0,s.y),size)
	for i in [4,5,7,8,9,10,11,12,13]:
		var h := layout.props[i]
		for j in 9:
			var d := Vector2.from_angle(j*TAU/9)
			var xz := Vector2(h.x,h.y)+d*h.z*0.924
			if layout.surface(xz) != 0.0:
				continue
			var p := Vector3(xz.x,0,xz.y)
			if j%3==2:
				_whip(p,rng.randf_range(0.339,0.579))
			elif j%4==1:
				blocks.box(p+Vector3.UP*0.14,Vector3.ONE*0.274,CREAM,Basis(Vector3.UP,j*2.41))
				blocks.box(p+Vector3(0.167,0.184,0.176),Vector3.ONE*0.372,ROSE if j==5 else CREAM)
			else:
				_mint_sprig(p,rng.randf_range(0.418,0.641),true)
	# Keep the staging surface low in the playable field. These crumbs
	# and gold sugar stars can be freely covered by a tower.
	for anchor in [Vector2(-8.129,1.442),Vector2(-3.63,-.598),Vector2(-2.58,4.714),
			Vector2(.14,1.936),Vector2(4.988,-2.813),Vector2(7.581,2.31),
			Vector2(9.911,-2.521),Vector2(-3.259,7.42),Vector2(2.414,-6.816)]:
		for i in 28:
			var v := Vector2.from_angle(5.467*i)
			var u: Vector2 = anchor+v*rng.randf_range(.068,1.18)
			if layout.surface(u)!=0 or layout.road_distance_squared(u)<1.17:
				continue
			var toast := [COOKIE,CREAM,ALMOND,ROSE,MINT,CUSTARD][i%6] as Color
			var tone := toast.lerp(ALMOND,.394)
			if i%9==0:
				flat_star(Vector3(u.x,.017,u.y),.237,CREAM,Basis(Vector3.RIGHT,PI/2)*Basis(Vector3.BACK,i))
			else:
				blocks.put(u.x,.018,u.y,.129,.028,.052,tone,Basis(Vector3.UP,i*.831))
	for x in [-8.041,-7.124,-3.961,-.409,.551,7.45]:
		var z := -7.72+0.196*cos(x)
		if layout.surface(Vector2(x,z)) != 0.0:
			continue
		var h := rng.randf_range(0.216,0.42)
		blocks.put(x,h*0.33,z,0.671,h*0.78,0.649,COOKIE)
		blocks.put(x,h*0.75,z,0.681,h*0.3,0.674,JAM)
		blocks.put(x,h,z,0.667,h*0.37,0.658,ALMOND)
		_whip(Vector3(x,h*1.21,z),0.578)
		blocks.put(x+0.063,h*1.21+0.596,z,0.159,0.145,0.164,CHERRY)

func _strawberry(base: Vector3, size: float, yaw: float) -> void:
	var prev := blocks.frame
	var axis := Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,0.157)
	blocks.frame = Transform3D(axis.scaled(Vector3.ONE*size),base+Vector3(0.084,-0.072*size,0))
	# A berry tapers towards its lower tip. Exposed seeds are distributed
	# along alternating staggered parallels and point out from the skin.
	for j in 10:
		var r := [0.324,0.436,0.534,0.591,0.678,0.706,0.708,0.689,0.586,0.442][j] as float
		var y := 0.038+j*0.127
		for strip in range(-5,6):
			var x := strip*0.128
			if absf(x) > r:
				continue
			var depth := snappedf(sqrt(maxf(0.016,r*r-x*x)),0.063)
			var tint := Color("a71536").lerp(Color("ff3336"),rng.randf_range(0.153,0.469)+0.061*j)
			blocks.put(x,y,0,0.129,0.128,2.0*depth,tint)
			if j%2==0 and (strip+j)%2==0:
				for s in [-1.0,1.0]:
					blocks.put(x,y+0.022,s*(depth+0.01),0.049,0.077,0.029,CUSTARD,Basis(Vector3.BACK,.168*strip))
					if j>=6 and strip<0:
						blocks.put(x+.046,y+.031,s*depth,.05,.042,.024,ROSE)
		if j%2==1:
			for s in [-1.0,1.0]:
				var x: float = floorf(r/0.128)*0.128*s
				blocks.put(x+s*0.064,y+0.021,0,0.023,0.069,0.046,CUSTARD)
	for j in 7:
		var a := Basis(Vector3.UP,TAU*j/7)
		blocks.box(a*Vector3(0,1.265,0.252),Vector3(0.309,0.154,0.493),LEAF,a*Basis(Vector3.RIGHT,0.317))
		for s in [-1.,1.]:
			blocks.box(a*Vector3(s*.073,1.344,.321),Vector3(.12,.052,.252),Color("7db52d"),a*Basis(Vector3.RIGHT,.272)*Basis(Vector3.UP,-s*.21))
		blocks.box(a*Vector3(0,1.179,0.514),Vector3(0.158,0.126,0.246),MELON,a*Basis(Vector3.RIGHT,0.31))
		blocks.box(a*Vector3(0,1.363,0.225),Vector3(0.054,0.044,0.382),MELON,a*Basis(Vector3.RIGHT,0.314))
	blocks.put(0,1.409,0,0.147,0.374,0.123,LEAF,Basis(Vector3.BACK,0.39))
	blocks.frame = prev

func _fondant_lamp(p: Vector3, scale: float) -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale),p)
	disk(Vector3.UP*0.082,0.354,0.218,MOCHA,8)
	disk(Vector3.UP*0.26,0.236,0.157,CREAM,8)
	blocks.put(0,0.916,0,0.134,1.428,0.133,CHOCOLATE)
	blocks.put(0,1.454,0,0.453,0.144,0.456,MOCHA)
	blocks.glow = 1.861
	blocks.put(0,1.784,0,0.403,0.481,0.402,Color("ffb846"))
	blocks.glow = 0.0
	for side in [-1.0,1.0]:
		for end in [-1.0,1.0]:
			blocks.put(side*0.192,1.787,end*0.193,0.067,0.571,0.071,CHOCOLATE)
	for j in 16:
		var a := Basis(Vector3.UP,j*TAU/16)
		var col := CREAM if j%2==0 else CHERRY
		blocks.box(a*Vector3(0,2.092,0.369),Vector3(0.179,0.199,0.145),col,a)
		blocks.box(a*Vector3(0,2.225,0.253),Vector3(0.138,0.071,0.314),col,a*Basis(Vector3.RIGHT,0.237))
	disk(Vector3.UP*2.216,0.171,0.202,CHERRY,8)
	blocks.put(0,2.366,0,0.147,0.127,0.147,CREAM)
	blocks.frame = prev
	accent(p+Vector3.UP*(1.871*scale),1.734,2.634,LAMP,2)

func _portal(base: Vector3, _yaw: float) -> void:
	# A glazed doughnut with a turning jam swirl in its centre.
	var frame := Transform3D(Basis(Vector3.UP,.998),base+Vector3(-.247,0,.051))
	blocks.frame = frame
	blocks.put(0,.003,.049,1.971,.074,1.178,CHOCOLATE)
	var pivot := Vector3(0,.854,-.378)
	var face := Basis(Vector3.RIGHT,PI*.5)
	blocks.frame *= Transform3D(face,pivot)
	disk(Vector3.ZERO,1.159,.172,COCOA,20)
	disk(Vector3.UP*.058,1.077,.142,CHOCOLATE,20)
	var prev := blocks
	blocks = Voxels.new()
	disk(Vector3.ZERO,.997,.116,Color("5a1a31"),20)
	blocks.glow = .691
	for i in 6:
		for j in 11:
			var turn := Basis(Vector3.UP,i*TAU/6+j*.169)
			var shade := CHERRY.lerp(Color("ff9732"),j*.074)
			blocks.box(turn*Vector3(0,.076,.061+j*.088),Vector3(.061+j*.038,.089,.151),shade,turn)
			if j>1:
				blocks.box(turn*Vector3(.038+j*.018,.074,.069+j*.088),Vector3(.032+j*.004,.084,.16),ROSE,turn)
	blocks.glow = .0
	_swirl_frame = frame * Transform3D(face,pivot+Vector3.BACK*.188)
	_swirl = blocks.attach(root,"Jam pinwheel",material,false)
	blocks = prev
	blocks.frame = frame
	for j in range(-13,14):
		var turn := Basis(Vector3.BACK,j*TAU/36)
		var mid := Vector3.UP*.854+turn*Vector3.UP*1.106
		var width := .267
		blocks.box(mid,Vector3(.244,.452,.894),COOKIE,turn)
		blocks.box(mid,Vector3(.222,.603,.618),CARAMEL,turn)
		blocks.box(mid+Vector3.BACK*.338,Vector3(.234,.497,.206),Color("ffb86a"),turn)
		blocks.box(mid+Vector3.BACK*.446,Vector3(.234,.366,.139),Color("fe6e99"),turn)
		blocks.box(mid+turn*Vector3(0,.166,.371),Vector3(width,.167,.271),ROSE,turn)
		if j%3!=1:
			blocks.box(mid+turn*Vector3(0,.241,.18),Vector3(.241,.144,.431),ROSE,turn)
		for k in 3:
			var a := turn*Basis(Vector3.BACK,2.391*j+1.478*k)
			var tint := SPRINKLES[posmod(j+3*k,6)] as Color
			var dot := mid+turn*Vector3(.047*sin(j*1.37+k),.14*(k-1),.523)
			blocks.box(dot,Vector3(.129,.048,.044),tint,a)
		if j%2==0:
			blocks.box(mid+turn*Vector3(0,.32,.19),Vector3(.136,.071,.054),CREAM,turn*Basis(Vector3.UP,.25*j))
		if j%5==1:
			blocks.box(mid+turn*Vector3(0,-.197,.44),Vector3(.094,.19,.123),CHERRY,turn)
	for s in [-1.,1.]:
		blocks.put(s*1.118,.161,0,.644,.336,.921,CHOCOLATE)
		blocks.put(s*1.12,.294,0,.668,.128,.959,COOKIE)
		_whip(Vector3(s*1.087,.331,.508),.549)
		blocks.put(s*1.087+.064,.913,.473,.158,.142,.151,CHERRY)
	_whip(Vector3(.018,2.173,.137),.516)
	blocks.put(.081,2.708,.113,.22,.201,.222,CHERRY)
	blocks.put(.094,2.881,.106,.041,.244,.049,LEAF,Basis(Vector3.BACK,.266))
	blocks.frame = Transform3D.IDENTITY
	blocks.box(base+Vector3(.167,.017,-.05),Vector3(.379,.04,1.566),COCOA,Basis(Vector3.UP,.171))
	accent(base+Vector3.UP*.7,1.217,2.129,ROSE,2)

func _bakery() -> void:
	# The counter sits in front of the pastry window. Keep the door sill and
	# glass jars low so that rotating the camera around the set stays useful.
	var light := Faces.new()
	var z := -14.329
	light.quad(Vector3(-21.187,7.912,z),Vector3(1.693,7.912,z),
		Vector3(1.693,-2.551,z),Vector3(-21.187,-2.551,z),CREAM)
	var sun := ShaderMaterial.new()
	sun.shader = WindowShader
	light.attach(root,"Bakery morning",sun).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blocks.put(-9.754,-2.74,z,23.021,0.726,0.392,CHOCOLATE)
	blocks.put(-9.754,-2.38,z,23.112,0.182,0.642,HONEY)
	blocks.put(-9.754,7.961,z,23.112,0.238,0.624,MOCHA)
	for j in 13:
		var x := -21.187+j*1.906
		blocks.put(x,2.774,z+0.049,0.129,10.296,0.242,HONEY)
		if j%3 == 0:
			blocks.put(x,2.769,z+0.047,0.384,10.398,0.481,MOCHA)
			blocks.put(x,2.766,z+0.307,0.171,10.364,0.096,HONEY)
		if j == 12:
			continue
		for y in [-.929,.731,2.393,4.047,5.716,7.358]:
			blocks.put(x+0.953,y,z+0.054,1.84,0.119,0.221,HONEY)
	blocks.put(14.391,2.741,z-.721,25.596,11.527,.383,COCOA)
	for h in [-2.423,-.313,1.894,4.315,6.612,8.689]:
		blocks.put(14.391,h,z+0.261,25.661,.211,2.053,MOCHA)
		blocks.put(14.391,h+0.091,z+1.247,25.674,0.103,0.157,HONEY)
	for x in [1.872,7.077,12.278,17.481,21.344,27.01]:
		blocks.put(x,2.741,z+.261,.288,11.633,2.161,MOCHA)
	for j in 6:
		var x := 2.876+j*1.479+0.765*floorf(j/3.0)
		var flour: Color = [ROSE,MINT,CUSTARD,CHERRY,MINT,CREAM][j]
		_jar(Vector3(x,-2.29,z+0.627),0.551,flour)
		if j%2==0:
			_jar(Vector3(x,-0.201,z+0.674),0.534,CUSTARD)
	var slots:=[2.947,4.541,6.095,8.061,9.691,11.228,13.371,14.942,16.49,18.516,20.139,22.312,23.983,25.621]
	for j in slots.size():
		var x:=float(slots[j])
		var y:=4.431 if j%3==1 else 1.994
		var tint:Color=SPRINKLES[(j+1)%6]
		if (j%3)!=1:
			_jar(Vector3(x,y,z+.274),.587,tint)
		else:
			for i in 4:
				_macaron(Vector3(x+.103*sin(i),y+.254+.406*i,z+.413),.537,SPRINKLES[(i+j)%6],.081*cos(i))
		if j%3==1:
			_pastry(Vector3(x,1.994,z+.383),.641,.838,JAM)
			_whip(Vector3(x,2.783,z+.383),.843)
		if j%3!=1:_jar(Vector3(x,4.423,z+.326),.592,CUSTARD)
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis(Vector3.UP,0.217),Vector3(11.49,TABLE,11.752))
	for i in range(-3,4):
		for j in range(-1,2):
			if i==3 and j==-1:
				continue
			blocks.put(i*0.561,0.089,j*0.529,0.569,0.201,0.539,CHOCOLATE)
			blocks.put(i*0.561,0.235,j*0.529,0.481,0.116,0.453,MOCHA)
			blocks.put(i*0.561,0.304,j*0.529,0.407,0.041,0.384,CHOCOLATE)
	blocks.frame = prev
	for i in 3:
		blocks.frame = Transform3D(Basis(Vector3.UP,0.942-0.378*i),Vector3(-9.618+i*0.267,TABLE+i*0.324,11.881))
		_wafer(Vector3(0,0.157,0),Vector3(1.489,0.282,0.729))
	blocks.frame = prev
	for x:float in [-15.674,14.772]:
		var p:=Vector3(x,TABLE,11.267 if x<0. else 10.563)
		_pastry(p,1.429,.722,CHOCOLATE if x<0. else CHERRY)
		_whip(p+Vector3(.13,.691,.219),1.363)
		_strawberry(p+Vector3(-.471,.834,.179),.713,-.31)
		for j in 7:
			_mint_sprig(p+Vector3(1.641*cos(j*2.4),.0,1.633*sin(j*2.4)),.773,j%2==1)
	_strawberry(Vector3(15.761,TABLE,9.326),1.279,0.862)
	_strawberry(Vector3(-13.904,TABLE,10.612),0.962,0.277)
	for j in 287:
		var a := rng.randf_range(0,TAU)
		var x := 19.479*cos(a)+rng.randf_range(-1.8,1.8)
		var zp := 11.928*sin(a)+rng.randf_range(-1.13,1.08)
		if zp < -11.604 or (absf(x)<16.7 and absf(zp)<9.115):
			continue
		var tone: Color = SPRINKLES[rng.randi()%6]
		blocks.put(x,TABLE+0.049,zp,0.212,0.087,0.076,tone,Basis(Vector3.UP,4.572*j))
	accent(Vector3(-7.961,-0.281,-11.927),2.516,6.413,Color("ffdcae"),2)

func _jar(p: Vector3, r: float, tint: Color) -> void:
	var prev := blocks.frame
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	disk(Vector3.UP*0.093,r,0.182,ALMOND)
	disk(Vector3.UP*0.774,r*0.981,1.219,tint.darkened(0.18))
	for j in 8:
		var a := Basis(Vector3.UP,j*TAU/8)
		for i in 4:
			var c := tint.lerp(CREAM,rng.randf_range(0.133,0.678))
			blocks.box(a*Vector3(rng.randf_range(-0.11,0.11),i*0.281+0.359,r*0.918),Vector3(0.271,0.259,0.153),c,a)
	disk(Vector3.UP*1.36,r,0.126,ALMOND)
	disk(Vector3.UP*1.489,r*0.874,0.166,BRASS)
	disk(Vector3.UP*1.582,r*0.752,0.093,HONEY)
	blocks.put(-r*0.518,0.855,r*0.84,0.042,0.771,0.115,CREAM)
	blocks.frame = prev
