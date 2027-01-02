extends "res://world/airmail.gd"
## The original route still crosses two gaps in the back of the courier.

var _lantern_room:Node3D
var _shaft:MeshInstance3D
var _paddles:Array[Node3D]=[]
var _winch:Array[Node3D]=[]
var _tow:Node3D
var _pipe:Node3D

func _portal(base:Vector3,yaw:float)->void:
	_postal_gate(base+Vector3(-.237,0.,.074),yaw-.231,.801,true)

func _draw(ground: Material) -> void:
	terraces(ground,Color("65a344"),Color("b4d467"),Color("737eab"),INDIGO,.58)
	_horizon()
	_whale()
	_promenade(false)
	_station()
	_light()
	_shipyard()
	_harbour()
	for i in range(4,layout.props.size()):
		var p := layout.props[i]
		var base := Vector3(p.x,0,p.y)
		var h := .907*p.z
		blocks.frame = framing(base+Vector3(.178,0,-.051)*p.z,.178*sin(i*2.14),h)
		blocks.put(0,.414,0,.989,.826,.918,HAZEL)
		for j in 4:
			blocks.put(0,.139+j*.171,.469,.981,.05,.042,HONEY)
		for s:float in [-1.,1.]:
			blocks.put(s*.328,.418,0,.096,.894,.989,BARK)
		_letter(Vector3(0,.548,.506),.45,false)
		blocks.frame = Transform3D.IDENTITY
		crate(base+Vector3(.787,0,.282)*p.z,h*.423,-.19)
		_postbox(base+Vector3(-.628,0,.166)*p.z,h,-.181*sin(i))
	_boat(.631,false)
	_boat(.48,true)
	_boat(.387,false)
	_shipping()
	_rapids()
	_school()
	_grass()

func _station() -> void:
	var frame:=framing(Vector3(-12.72,0.,-4.217),.487)
	blocks.frame=frame
	blocks.put(0,.993,0,4.19,2.137,3.15,HAZEL)
	blocks.put(0,.316,0,4.42,.437,3.37,DEEP)
	blocks.put(0,.557,0,4.45,.127,3.45,GOLD)
	blocks.put(0,2.04,0,4.47,.197,3.45,NAVY)
	# A galleon sits on the sorting hall. Its keel flares at each end,
	# with an open quarterdeck, skylights and a suspended captain's walk.
	for j in 19:
		var u:=(j-9)/9.
		var z:=1.348-.741*pow(absf(u),3.)
		var y:=2.147+.419*u*u
		var x:=j*.261-2.349
		blocks.put(x,y-.171,0.,.293,.621,2.*z,HAZEL)
		blocks.put(x,y+.103,0.,.294,.157,2.*z+.126,NAVY)
		blocks.put(x,y+.191,0.,.276,.084,2.*z+.173,GOLD)
		blocks.put(x,y+.28,.0,.262,.116,2.*z,Color("bf6c3c").lightened(.052*(j%2)))
		for s:float in [-1.,1.]:
			blocks.put(x,y+.566,s*z,.294,.059,.077,LEMON)
			if j%2==0:
				blocks.put(x,y+.42,z*s,.074,.307,.07,NAVY)
				blocks.put(x,y+.651,z*s,.081,.088,.086,BRIGHT)
			filigree.frame=frame
			filigree.put(x,y-.069,s*(z+.067),.144,.124,.096,BRASS)
			filigree.put(x,y-.069,s*(z+.114),.076,.074,.036,BRIGHT)
	filigree.frame=Transform3D.IDENTITY
	_awning(Vector3(.0,2.04,1.658),1.122)
	for side:float in [-1.,1.]:
		blocks.beam(Vector3(side*1.97,1.96,1.616),Vector3(side*1.97,2.371,.811),.184,.224,BRASS)
		lantern(Vector3(side*1.97,2.361,.884),.721)
	blocks.put(-1.932,2.969,-.374,.927,.611,1.169,NAVY)
	_window(Vector3(-1.933,3.069,.242),.627)
	blocks.put(-1.96,3.383,-.37,1.116,.221,1.37,SCARLET)
	blocks.put(-1.913,3.485,-.37,1.217,.106,1.414,LEMON)
	for j in range(-3,4):
		blocks.put(.674*j,1.244,1.584,.142,1.614,.192,AMBER)
		blocks.put(.674*j,2.264,1.587,.177,.329,.173,GOLD)
		for s:float in [-1.,1.]:
			if j>1:_window(Vector3(.619*j*s,1.286,1.631),.694)
	for s:float in [-1.,1.]:
		blocks.frame=frame*framing(Vector3(s*2.083,0.,0.),s*1.571)
		for j in range(-1,2):_window(Vector3(j*.913,1.206,.04),.948)
		_awning(Vector3(0.,1.99,.0),1.41)
	blocks.frame=frame
	_rig(Vector3(-.114,2.399,.233),1.263,true)
	_rig(Vector3(-1.839,2.951,-.326),.779,true)
	_rig(Vector3(1.71,2.527,-.247),.883,true)
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(.0,6.,0.),Vector3(2.004*s,2.14,1.46),.051,.053,LEMON)
	blocks.frame=Transform3D.IDENTITY
	_arch(Vector3(-11.734,0.,-1.829),.653,1.,false)
	var observatory:=Vector3(-10.23,-.241,-6.86)
	blocks.frame=framing(observatory,.33)
	disk(Vector3(.0,.783,.0),1.23,2.62,NAVY)
	for j in 8:
		blocks.frame=framing(observatory,.33+TAU*j/8.)
		_window(Vector3(0.,1.314,1.227),.99)
	blocks.frame=framing(observatory,.33)
	_glass_dome(Vector3(0.,2.084,.0),1.31,SEA)
	var saved:=blocks
	blocks=Voxels.new()
	blocks.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	disk(Vector3.UP*.653,.193,1.328,BRASS,8)
	disk(Vector3.UP*1.31,.263,.276,LEMON,8)
	disk(Vector3.UP*1.471,.156,.073,DEEP,8)
	blocks.glow=.821
	disk(Vector3.UP*1.521,.124,.073,Color("38f0ff"),12)
	_pipe=blocks.attach(root,"Optical rangefinder",material)
	_pipe.position=observatory+Vector3(.19,2.991,.219)
	blocks=saved
	blocks.frame=Transform3D.IDENTITY
	grove(Vector3(-14.22,0.,-6.43),.707,[Color("de335e"),Color("ff7591"),Color("ffc0d0")],true)
	accent(Vector3(-11.19,1.42,-1.521),1.841,2.913,LAMP,1)

func _light() -> void:
	var base:=Vector3(12.839,.0,-5.813)
	blocks.frame=framing(base,.09)
	for i in 8:
		disk(Vector3.UP*(.244+.473*i),1.089-.074*i,.479,CANVAS,12)
	for j in 8:
		var turn:=Basis(Vector3.UP,j*TAU/8.)
		blocks.box(turn*Vector3(.0,2.031,.864),Vector3(.111,3.777,.157),BRASS,turn*Basis(Vector3.RIGHT,-.151))
		for i in 2:
			blocks.box(turn*Vector3(.0,1.184+1.832*i,.993-.268*i),Vector3(.128,.179,.131),LEMON,turn)
	disk(Vector3.UP*.17,1.158,.311,NAVY)
	disk(Vector3.UP*.397,1.17,.141,GOLD)
	disk(Vector3.UP*3.781,.96,.213,NAVY)
	disk(Vector3.UP*3.931,1.074,.121,GOLD)
	blocks.glow=2.47
	disk(Vector3.UP*4.521,.61,1.016,Color("ffbe46"))
	blocks.glow=.0
	for j in 12:
		var turn:=Basis(Vector3.UP,j*TAU/12.)
		blocks.box(turn*Vector3(.0,4.543,.686),Vector3(.081,1.132,.093),AMBER,turn)
		blocks.box(turn*Vector3(.0,4.192,.937),Vector3(.061,.419,.079),NAVY,turn)
		blocks.box(turn*Vector3(.0,4.393,.937),Vector3(.527,.073,.071),GOLD,turn)
	for i in 4:
		disk(Vector3.UP*(5.072+.146*i),.957-.211*i,.154,SCARLET if i%2 else GOLD)
	_pennant(Vector3(.0,5.571,.0),.89)
	for s:float in [-1.,1.]:
		_wing(Vector3(.68*s,2.663,.119),s,1.37)
	_window(Vector3(0.,2.472,.812),.811)
	_awning(Vector3(0.,1.687,.906),1.)
	_letter(Vector3(.0,.887,1.181),.83,false)
	blocks.frame=Transform3D.IDENTITY
	accent(base+Vector3(0,4.461,.876),2.347,4.16,LAMP,1)
	var optic:=Voxels.new()
	for s:float in [-1.,1.]:
		optic.put(.0,.0,.715*s,.667,.678,.11,BRASS)
		optic.glow=3.17
		optic.put(.0,.0,.811*s,.479,.481,.128,BRIGHT,Basis(Vector3.BACK,PI*.25))
		optic.glow=0.
	_lantern_room=optic.attach(root,"Daymark",material,false)
	_lantern_room.position=base+Vector3.UP*4.518
	_shaft=MeshInstance3D.new()
	_lantern_room.add_child(_shaft)
	_shaft.mesh=BoxMesh.new()
	_shaft.scale=Vector3(2.991,2.083,6.778)
	_shaft.position=Vector3.BACK*3.86
	var beam:=ShaderMaterial.new()
	beam.shader=preload("res://world/beacon.gdshader")
	beam.set_shader_parameter("steps",8)
	_shaft.material_override=beam
	_shaft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _shipyard()->void:
	# The pulley and two dock winches sit outside the western edge. A low
	# winged entrance marks the lighthouse without hiding the returning lane.
	for j in 2:
		var point:=Vector3(-15.191-.187*j,-.357,-2.274+2.421*j)
		blocks.frame=Transform3D(Basis(Vector3.UP,-.89)*Basis(Vector3.RIGHT,PI*.5),point)
		disk(Vector3.ZERO,1.114,1.351,NAVY,16)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*.761),1.263,.418,.171,BRASS,20)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*.963),1.193,.148,.111,LEMON,20)
		disk(Vector3.UP*.691,.48,.964,GOLD)
		var hub:=Node3D.new()
		hub.transform=blocks.frame
		root.add_child(hub)
		var saved:=blocks
		blocks=Voxels.new()
		for k in 12:
			var axis:=Basis(Vector3.UP,k*TAU/12.)
			blocks.box(axis*Vector3(.0,.728,.749),Vector3(.143,.257,.861),HONEY,axis)
			blocks.box(axis*Vector3(.0,1.026,1.182),Vector3(.184,.167,.257),GOLD,axis)
			blocks.box(axis*Vector3(.0,1.104,.764),Vector3(.151,.178,.823),NAVY,axis)
			blocks.box(axis*Vector3(.0,1.209,.817),Vector3(.091,.044,.581),BRIGHT,axis)
			blocks.box(axis*Vector3(.0,1.244,1.17),Vector3(.131,.118,.136),GOLD,axis)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*1.19),.86,.147,.111,AMBER,24)
		blocks.glow=1.47
		disk(Vector3.UP*1.256,.213,.191,Color("5be9ff"),8)
		_paddles.append(blocks.attach(hub,"Tidewheel",material))
		blocks=saved
		blocks.frame=Transform3D.IDENTITY
	_arch(Vector3(12.31,.0,-4.919),-.293,.618,true)
	for p:Vector3 in [Vector3(-10.379,-1.172,-8.228),Vector3(12.941,-1.294,-8.162)]:
		disk(p,1.44,2.52,INDIGO)
		_belvedere(p+Vector3.UP*1.26,.724,SEA)
	for k in 2:
		var edge:=Vector3(.246,-.671,-8.177)+Vector3(8.591*k,.0,.614*k)
		for j in 15:
			var a:=(j+.5)*PI/15.
			var p:=edge+Vector3(2.219*cos(a),1.214*sin(a),.0)
			var pose:=Basis(Vector3.BACK,a)
			blocks.box(p,Vector3(.351,.517,1.123),HAZEL,pose)
			blocks.box(p+Vector3.BACK*.521,Vector3(.191,.522,.157),LEMON,pose)
			# A continuous paired handrail over a stepped load-bearing arch.
			for side:float in [-1.,1.]:
				var rail:=p+Vector3(.0,.691,side*.496)
				blocks.box(rail,Vector3(.108,.553,.107),GOLD,Basis(Vector3.BACK,a))
				if j%2==0:
					blocks.box(rail-Vector3.UP*.207,Vector3(.089,.441,.083),BRASS)
			if j in [0,14]:
				blocks.put(p.x,p.y-1.446,p.z,.873,3.461,1.263,INDIGO)
				blocks.put(p.x,p.y-.158,p.z,1.126,.277,1.381,AMBER)
				blocks.put(p.x,p.y-.036,p.z,1.148,.086,1.464,LEMON)
			if j%3==1:
				blocks.put(p.x,p.y+.362,p.z,.129,.742,.149,BRASS)
				lantern(p+Vector3.UP*.707,.646)

func _rapids()->void:
	var stream:=Voxels.new()
	stream.sway=3.
	var water:=ShaderMaterial.new()
	water.shader=COAT
	_flows.append(water)
	for edge:Vector3 in [Vector3(-14.11,.0,6.338),Vector3(-11.541,.0,6.76),Vector3(-4.859,.0,8.223),Vector3(.157,-.462,6.718),Vector3(5.13,.0,8.164)]:
		edge.z=maxf(edge.z,maxf(_section(edge.x).z,7.623-.017*edge.x*edge.x)+.281)
		disk(edge+Vector3.UP*.053,.537,.181,Color("227bc0"))
		disk(edge+Vector3.UP*.137,.472,.067,Color("42cae1"))
		for i in 6:
			var phase:=rng.randf()
			var x:=edge.x+(i-2.5)*.118
			var drop:=(1.998 if edge.x>-.418 else 3.716)+rng.randf()*.596
			var last:=Vector3(x,.167+edge.y,edge.z-.201)
			for j in 7:
				var u:=(1.+j)/7.
				var pos:=Vector3(x+.041*sin(u*11.+phase*9.),.151+edge.y-drop*u*u,edge.z+.217+.739*u+.091*phase)
				var tint:=Color("1c8ce2").lerp(Color("91ebff"),.46+.421*sin(i*2.638))
				stream.beam(last,pos,.139,.131,tint)
				last=pos
			stream.sway=6.
			for k in 4:
				var p:=last+Vector3(.211*cos(k*2.481),rng.randf()*.386,.266*sin(k*2.486))
				stream.box(p,Vector3.ONE*(.088+.112*rng.randf()),CLOUD)
			stream.sway=3.
		if absf(edge.x)<.8:continue
		for s:float in [-1.,1.]:
			_coral(edge+Vector3(s*.562,-.113,-.066),.889+.447*rng.randf(),CORAL if s<.0 else DAWN)
	stream.attach(root,"Wakes and waterfalls",water,false)

func _school()->void:
	for i in 3:
		var school:=Voxels.new()
		for j in 6:
			var point:=Vector3(j*1.076+.614*sin(j*1.284),.412*sin(j*2.19),.748*cos(j*3.146))
			var size:=.61+.386*rng.randf()
			school.frame=framing(point,-.11,size)
			for k in 6:
				var height:=.098+.218*sin((k+1.)*PI/7.)
				school.put((k-2.5)*.168,.0,.0,.183,height,height*.761,Color("bdffff") if k==2 else WING)
			school.put(.341,.039,.061,.091,.097,.108,NAVY)
			for s:float in [-1.,1.]:
				school.put(-.593,s*.128,.0,.423,.147,.092,CLOUD,Basis(Vector3.BACK,-s*.611))
				school.put(.0,.0,.146*s,.311,.093,.219,Color("66cefe"),Basis(Vector3.UP,s*.468))
		shoals.append(school.attach(root,"Silver fry",material,false))

func animate(t:float)->void:
	super.animate(t)
	_lantern_room.rotation.y=1.413+1.046*sin(t*.74)
	_pipe.rotation=Vector3(-.343-.214*cos(t*.833),.346+.622*sin(t*.372),.0)
	for j in _paddles.size():
		_paddles[j].rotation.y=(-1. if j==0 else 1.)*(.73*t+.181*sin(t*1.421))
	var lift:=fposmod(.135*t,1.)
	var u:=smoothstep(.06,.414,lift)-smoothstep(.551,.944,lift)
	var h:=.35+.98*u
	_tow.position=Vector3(-5.476,1.19+h,-9.921)
	for j in 2:
		_winch[j].position=Vector3(-5.476+.354*(j*2.-1.),2.494+.5*h,-9.921)
		_winch[j].scale.y=2.038-h
	for i in shoals.size():
		var phase:=.468*t+i*2.411
		var path:=Vector3(-16.961+13.343*i,-3.16-3.76*sin(i*1.414),8.17+2.611*i)
		shoals[i].position=path+Vector3(2.171*sin(phase),.531*cos(phase*1.216),.731*sin(phase*1.618))
		shoals[i].rotation=Vector3(.118*sin(t*1.193+i),.108*sin(t*1.541+i),.141*sin(phase*1.77+i))

func set_quality(q:int)->void:
	super.set_quality(q)
	if _shaft:_shaft.visible=q>0

func _harbour()->void:
	# Carry the two arch bridges into a stone breakwater. The crane
	# and the dome stand on this outboard quay beyond the grassy pads.
	for j in 31:
		var x:=-9.89+j*.721
		var z:=-8.378+.249*cos(.481*x)+.13*absf(x*.491)
		var pier:=(x<6.757 and x>1.912) or absf(x+5.517)<3.348 or x>10.811
		var wall:=Color("3c386b") if j%3 else Color("383363")
		var drop:=2.211+.41*sin(j*1.135)
		var y:=.033 if pier else -1.241
		blocks.put(x,y-.5*drop,z,.753,drop,2.621,wall)
		blocks.put(x,y-.045,z,.759,.171,2.716,Color("927783") if pier else Color("187eab"))
		for s:float in [-1.,1.]:
			blocks.put(x,y-.249,z+s*1.26,.754,.153,.237,LEMON)
			blocks.put(x,y-.713,z+s*1.33,.613,.678,.19,NAVY)
			if j%2:blocks.put(x,y-.706,z+s*1.419,.13,.647,.152,GOLD)
			if not pier:continue
			blocks.put(x,y+.161,z+s*.933,.131,.441,.129,BRASS)
			blocks.put(x,y+.319,z+s*.937,.787,.087,.118,LEMON)
		if pier and j%4==1:lantern(Vector3(x,y+.279,z-.931),.707)
	_awning_store(Vector3(4.849,.0,-8.643),-.166,.811,SCARLET)
	_awning_store(Vector3(-7.516,.0,-8.11),.214,.88,Color("ad353e"))
	_sakura(Vector3(-7.861,.0,-8.92),.621,1.)
	_sakura(Vector3(11.831,.0,-8.273),.611,-1.)
	_belvedere(Vector3(-2.369,.0,-8.443),.524,SEA)
	# A twin-chain parcel hoist. The drum, chains and basket share the
	# same height function, with a dwell at each landing.
	for s:float in [-1.,1.]:
		var foot:=Vector3(-5.476+.725*s,.0,-8.777)
		var top:=foot+Vector3.UP*3.629
		blocks.beam(foot,top,.179,.166,WOOD)
		blocks.beam(top-Vector3.UP*1.112,top+Vector3.FORWARD*1.246,.117,.111,AMBER)
		blocks.beam(top,top+Vector3.FORWARD*1.332,.16,.193,HAZEL)
		blocks.box(foot+Vector3.UP*.416,Vector3(.461,.963,.481),NAVY)
		blocks.box(foot+Vector3.UP*.889,Vector3(.467,.202,.464),GOLD)
		blocks.box(top+Vector3.FORWARD*1.19,Vector3(.291,.38,.38),LEMON,Basis(Vector3.RIGHT,.785))
		var wire:=Voxels.new()
		wire.box(Vector3.ZERO,Vector3(.063,1.,.064),BRASS)
		_winch.append(wire.attach(root,"Parcel fall",material,false))
	blocks.put(-5.476,3.513,-9.921,1.576,.176,.166,NAVY)
	blocks.put(-5.476,3.63,-8.777,1.772,.139,.181,AMBER)
	_pennant(Vector3(-4.756,3.764,-8.776),.776)
	var fixed:=blocks
	blocks=Voxels.new()
	crate(Vector3(.0,-.4,.0),.723,.03)
	_letter(Vector3(.0,.016,.376),.442,false)
	blocks.put(.0,-.416,.0,1.017,.137,.923,NAVY)
	blocks.put(.0,-.517,.0,.961,.081,.87,LEMON)
	_tow=blocks.attach(root,"Suspended mail",material)
	blocks=fixed
