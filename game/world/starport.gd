extends "res://world/airmail.gd"
## The railway is a continuous viaduct under the postal platform. All
## wheels and cars follow one distance along the track, including the bend.
const TILE:=Color("475685")
const RAIL:=Color("8e3f36")
const WINE:=Color("9b1544")
const TURQUOISE:=Color("17b8d5")
const PIER:=Color("313459")
const GATE:=Vector3(.0,2.818,-10.31)
var train:Array[Node3D]=[]
var medusae:Array[Node3D]=[]
var track:=Curve3D.new()
var spindle:Node3D
var sash:Node3D
var cetus:Node3D
var steam:Node3D
var running_gear:=ShaderMaterial.new()

func _portal(base:Vector3,_yaw:float)->void:
	super._portal(base,.723)

func _draw(ground:Material)->void:
	terraces(ground,Color("455968"),Color("99a584"),TILE,NAVY,2.47)
	_horizon(2)
	_post_hall(Vector3(-11.711,.0,-6.873),.317,1.031,Color("493675"))
	_station_gate()
	_stargate()
	_railway()
	_exchange()
	running_gear.shader=COAT
	_flows.append(running_gear)
	for i in 6:_carriage(i)
	cetus=_courier(false)
	_quays()
	_fabric()
	_underside()
	_aqueduct()
	_station_square()
	# The surviving freight labels use the actual reservation radii.
	for j in [3,4,5,6]:
		var p:Vector3=layout.props[j]
		var base:=Vector3(p.x,.0,p.y)
		if j==3:_belvedere(base,.82,TURQUOISE)
		else:_postbox(base,.713,-.212)
		_coral(base+Vector3(.516,.0,.252),.516,DAWN)
		if j>3:
			crate(base+Vector3(-.442,.0,.327),.414,.143)
			crate(base+Vector3(-.471,.0,-.232),.421,-.182)
			_letter(base+Vector3(-.46,.237,.553),.191,false)
	accent(Vector3(-10.43,1.68,-5.431),1.49,3.21,LAMP,1)

func _station_gate()->void:
	_arch(Vector3(14.117,.0,.712),-.513,.647,true)
	var frame:=framing(Vector3(14.273,.0,.478),-.513)
	blocks.frame=frame
	blocks.put(0.,.661,-.09,1.271,1.478,.138,INDIGO)
	blocks.put(-.616,.026,.974,1.417,.054,1.418,CREAM)
	threshold(frame,1.087,1.541,true)
	blocks.frame=Transform3D.IDENTITY
	var compass:=framing(Vector3(3.919,.071,1.972),.0,.917)
	blocks.frame=compass
	disk(Vector3.ZERO,1.779,.047,NAVY,20)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.021),1.721,.058,.076,LEMON,24)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.023),1.168,.068,.037,AMBER,24)
	for j in 8:
		var rot:=Basis(Vector3.UP,TAU*j/8.)
		var length:=1.179 if j%2 else 1.843
		for k in 9:
			var breadth:=(1.-k*.104)*.271
			for side:float in [-1.,1.]:
				blocks.box(rot*Vector3(breadth*side*.499,.071,(k+.51)*length/9.),Vector3(breadth,.062,length*.126),AMBER if side<.0 else LEMON,rot)
		blocks.box(rot*Vector3(.0,.033,1.914),Vector3(.087,.027,.359),GOLD,rot)
	disk(Vector3.UP*.113,.198,.063,BRIGHT,8)
	blocks.frame=Transform3D.IDENTITY

func _border(p:Vector3,n:Vector3,_tint:Color,road2:float)->void:
	var edge:=p+n*.068
	var section:=roundi(2.*p.x+2.*p.z)
	var d:=3.431+1.068*cos(.481*p.x-.13*p.z)
	var tone:=PIER.lerp(TILE,.39+.21*sin(4.73*section))
	blocks.box(edge-Vector3.UP*d*.5,Vector3(.526,d,.537),tone)
	blocks.box(edge-Vector3.UP*.097,Vector3(.647,.261,.655),GOLD)
	blocks.box(edge-Vector3.UP*.394,Vector3(.609,.341,.617),NAVY)
	blocks.box(edge-Vector3.UP*.519,Vector3(.644,.079,.638),LEMON)
	if road2>2.41 and rng.randf()<.158:
		for j in 6:
			var q:=edge+Vector3(.317*cos(j*2.39),.211,.277*sin(j*2.39))
			blocks.box(q,Vector3(.297,.352,.283),Color("407852"))
			blocks.box(q+Vector3.UP*.189,Vector3(.236,.163,.214),DAWN.lerp(SCARLET,rng.randf()*.56))
			filigree.box(q+Vector3.UP*.287,Vector3(.161,.083,.126),CANVAS)
	elif section%4==0:
		blocks.box(edge+Vector3.UP*.127,Vector3(.361,.281,.358),NAVY)
		blocks.box(edge+Vector3.UP*.287,Vector3(.391,.081,.385),LEMON)
	if section%10==0 and road2>2.37 and p.z<.0:
		blocks.box(edge+Vector3.UP*.516,Vector3(.236,.317,.212),BRIGHT)
		blocks.box(edge+Vector3.UP*.706,Vector3(.328,.156,.314),NAVY)
		blocks.box(edge+Vector3.UP*.794,Vector3(.111,.181,.104),GOLD)
	if road2>2.516 and (p.z>6.471 or p.x< -14.88):
		blocks.box(edge+Vector3.UP*.114,Vector3(.532,.226,.547),STONE)
		blocks.box(edge+Vector3.UP*.229,Vector3(.542,.076,.548),PALE)
	if section%8==0:
		blocks.box(edge+n*.248-Vector3.UP*1.299,Vector3(.318,1.68,.348),BRASS)
		blocks.box(edge+n*.244-Vector3.UP*1.997,Vector3(.468,.183,.459),LEMON)

func _stargate()->void:
	var ring:=Transform3D(Basis(Vector3.RIGHT,PI*.5),GATE)
	tube(ring,4.783,.916,.522,NAVY,48)
	tube(ring,4.837,1.067,.139,GOLD,48)
	tube(ring,4.419,1.127,.123,LEMON,48)
	tube(ring,3.791,.484,.107,GOLD,48)
	tube(ring,3.297,.21,.051,LEMON,48)
	var drive:=Voxels.new()
	for i in 72:
		var a:=TAU*i/72.
		var axis:=Basis(Vector3.BACK,a)
		blocks.box(GATE+axis*Vector3(0.,4.581,.616),Vector3(.101,.298,.119),BRASS,axis)
		blocks.box(GATE+axis*Vector3(0.,4.823,.617),Vector3(.221,.12,.143),LEMON,axis)
		if i%6==0:
			var socket:=GATE+axis*Vector3(0.,4.109,.531)
			blocks.box(socket,Vector3(.58,.714,.399),AMBER,axis)
			blocks.box(socket+Vector3.BACK*.211,Vector3(.437,.484,.233),LEMON,axis)
			blocks.glow=1.461
			blocks.box(socket+Vector3.BACK*.331,Vector3(.317,.314,.144),TURQUOISE,axis)
			blocks.glow=.0
		var radius:=3.537 if i%2 else 3.427
		drive.box(axis*Vector3(0,radius,0),Vector3(.042,.419 if i%2 else .219,.092),BRIGHT,axis)
		if i%12==0:
			drive.glow=1.28
			drive.box(axis*Vector3(0.,3.25,.0),Vector3(.42,.42,.218),LEMON,axis*Basis(Vector3.BACK,.784))
			drive.glow=.0
	spindle=drive.attach(root,"Precessing minute ring",material,false)
	spindle.position=GATE+Vector3.BACK*.397
	for s:float in [-1.,1.]:
		var base:=Vector3(3.261*s,-.33,-9.614)
		disk(base,1.15,.634,PIER,8)
		_belvedere(base,.838,SEA)
	# Nested light trails cross the dark transit disk behind the whale.
	for s:float in [-1.,1.]:
		var tail:=GATE+Vector3(.0,.0,-.398)
		for j in 66:
			var a:=j*.096
			var r:=.054*j
			var tip:=GATE+Vector3(s*r*cos(a),s*r*sin(a),-.368)
			blocks.glow=1.481
			blocks.beam(tail,tip,.04+.029*sin(a*.5),.061,Color("ee56d4") if s<.0 else Color("72ceff"))
			blocks.glow=.0
			if j%11==8:flat_star(tip,.336,BRIGHT)
			tail=tip
	flat_star(GATE+Vector3(.0,3.393,.569),1.228,BRIGHT)
	for i in 72:
		var a:=TAU*(i+.5)/72.
		var r:=2.361+.861*sin(8.14*i)
		var p:=GATE+Vector3(r*cos(a),r*sin(a),-.521)
		blocks.glow=2.046
		if i%9==0:flat_star(p,.286,BRIGHT)
		else:blocks.box(p,Vector3.ONE*(.041+.023*sin(i*2.23)),Color("ffb7ff"))
	blocks.glow=.0
	var sphere:=MeshInstance3D.new()
	# A fan uses the entire door shader UV range on its front face. A
	# cylinder cap maps only one quadrant, displacing the vortex.
	var disk_mesh:=ArrayMesh.new()
	var positions:=PackedVector3Array()
	var coords:=PackedVector2Array()
	for i in 64:
		positions.append(Vector3.ZERO)
		coords.append(Vector2(.5,.5))
		for k in [1,0]:
			var a:float=TAU*(i+k)/64.
			positions.append(Vector3(3.839*cos(a),3.839*sin(a),.0))
			coords.append(Vector2(.5+.5*cos(a),.5-.5*sin(a)))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=positions
	arrays[Mesh.ARRAY_TEX_UV]=coords
	disk_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	sphere.mesh=disk_mesh
	sphere.position=GATE-Vector3.BACK*.631
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/door.gdshader")
	mat.set_shader_parameter("cosmic",true)
	sphere.material_override=mat
	_flows.append(mat)
	sphere.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sphere.name="Post to the stars"
	root.add_child(sphere)

func _exchange()->void:
	for i in 5:
		var p:=Vector3(8.183+1.663*i,-1.873+.317*sin(3.8*i),-13.129+.207*i)
		disk(p-Vector3.UP*1.7,1.143,3.749,INDIGO)
		_belvedere(p,1.017+.398*(i%3),TURQUOISE)
		_coral(p+Vector3(.417,.0,.974),1.42,DAWN)
	for k in 17:
		var x:=16.673+.319*k
		var z:float=-7.738+.837*k
		var y:float=-4.716+.131*(k%3)
		var point:=Vector3(x,y,z)
		blocks.box(point,Vector3(1.31+rng.randf(),1.216,1.43),TILE)
		_coral(point+Vector3.UP*.512,1.326,DAWN if k%2 else Color("8041cd"))

func _railway()->void:
	# Uniform baked distance keeps cars coupled even at the short ends.
	track.bake_interval=.112
	for i in 129:
		var a:=TAU*i/128.
		track.add_point(Vector3(17.473*sin(a),-2.168,10.062*cos(a)))
	var distance:=track.get_baked_length()
	var step:=distance/192.
	for j in 192:
		var pose:=_engine_frame((j+.5)*step)
		blocks.frame=pose
		blocks.put(.0,-.386,.0,step+.049,.537,1.824,TILE)
		blocks.put(.0,-.112,.0,step+.072,.198,1.751,HAZEL)
		blocks.put(.0,.0,.0,.13,.122,1.693,RAIL)
		for s:float in [-1.,1.]:
			blocks.put(.0,.089,s*.423,step+.028,.089,.102,LEMON)
			blocks.put(.0,-.191,s*.944,step+.046,.102,.093,GOLD)
			blocks.put(.0,-.643,s*.933,step+.043,.081,.109,BRASS)
			if j%2==0:
				blocks.put(.0,-.427,s*.913,.118,.413,.091,BRASS)
				blocks.put(.0,-.412,s*.972,.097,.114,.068,LEMON,Basis(Vector3.BACK,.797))
		if j%8==0:
			blocks.put(.0,-3.294,.0,.986,5.51,1.919,PIER)
			blocks.put(.0,-1.162,.0,1.236,1.162,1.991,TILE)
			blocks.put(.0,-1.813,.0,1.314,.238,2.119,LEMON)
			blocks.put(.0,-4.852,.0,1.182,.373,2.056,GOLD)
			for s:float in [-1.,1.]:
				blocks.put(.0,-2.649,s*.978,.717,1.289,.166,SCARLET)
				blocks.put(.0,-2.623,s*1.084,.379,.387,.094,LEMON,Basis(Vector3.BACK,.77))
				blocks.put(.0,-3.372,s*1.031,.821,.161,.227,BRASS)
				blocks.put(.0,-.976,s*1.012,.629,.531,.141,HAZEL)
				blocks.glow=1.349
				blocks.put(.0,-.976,s*1.084,.487,.389,.086,PAPAYA)
				blocks.glow=.0
				blocks.put(.0,-.976,s*1.121,.062,.493,.073,GOLD)
				for x:float in [-.36,.36]:
					blocks.put(x,-2.636,s*1.081,.081,1.373,.096,GOLD)
				if j%16==0:lantern(Vector3(.0,-.173,s*1.01),.912)
				if s>.0:
					for x:float in [-.42,.42]:
						blocks.put(x,-4.729,1.012,.138,2.689,.146,TILE)
						blocks.put(x,-3.771,1.062,.144,1.265,.117,BRASS)
					blocks.put(.0,-4.181,1.027,.467,.917,.137,DEEP)
					blocks.put(.0,-4.169,1.109,.344,.678,.067,Color("f8924c"))
					blocks.put(.0,-4.227,1.154,.074,.786,.067,HAZEL)
					blocks.put(.0,-4.116,1.156,.411,.059,.071,HAZEL)
					blocks.put(.0,-5.683,.0,1.446,.492,2.163,TILE)
					blocks.put(.0,-5.427,.0,1.331,.129,2.131,GOLD)
		else:
			var d:float=absf(j%8-4.)*.25
			var h:float=.236+1.978*(1.-sqrt(1.-d*d))
			blocks.put(0,-.694-h*.5,0,step+.072,h+.122,1.864,NAVY)
			blocks.put(0,-.704-h,.0,step+.066,.157,1.921,GOLD)
			var accent_point:=Vector3(.0,-.717-h,.994)
			var tilt:=Basis(Vector3.BACK,signf(4.-j%8)*asin(d))
			blocks.box(accent_point,Vector3(step+.052,.224,.161),CREAM,tilt)
			if j%8==4:
				flat_star(Vector3(.0,-1.207,1.014),.512,BRIGHT)
				blocks.put(.0,-1.672,1.024,.053,.326,.076,BRASS)
				blocks.put(.0,-1.879,1.024,.173,.179,.146,GOLD,Basis(Vector3.BACK,.791))
	blocks.frame=Transform3D.IDENTITY

func _engine_frame(distance:float)->Transform3D:
	var d:=track.get_baked_length()
	var at:=track.sample_baked(fposmod(distance,d),true)
	var along:=track.sample_baked(fposmod(distance+.41,d),true)-track.sample_baked(fposmod(distance-.41,d),true)
	return framing(at,atan2(-along.z,along.x))

func _carriage(index:int)->void:
	var saved:=blocks
	blocks=Voxels.new()
	blocks.put(.0,.562,.0,2.831,.237,1.081,SCARLET)
	blocks.put(.0,.711,.0,2.791,.102,1.11,LEMON)
	blocks.put(.0,.493,.0,3.167,.106,.304,PIER)
	if index==0:
		blocks.put(-.94,1.239,.0,.771,1.107,1.043,WINE)
		for s:float in [-1.,1.]:
			blocks.glow=1.511
			blocks.put(-.926,1.348,s*.522,.481,.496,.073,PAPAYA)
			blocks.glow=.0
			blocks.put(-.926,1.348,s*.563,.043,.503,.056,LEMON)
		blocks.put(-.94,1.808,.0,1.076,.156,1.211,LEMON)
		blocks.put(-.941,1.918,.0,.968,.133,1.104,SCARLET)
		blocks.frame=Transform3D(Basis(Vector3.BACK,-PI*.5),Vector3(.0,1.126,.0))
		disk(Vector3.UP*.361,.433,1.971,WINE,12)
		for i in 4:disk(Vector3.UP*(-.532+.604*i),.479,.091,LEMON,12)
		disk(Vector3.UP*1.387,.371,.152,HAZEL,12)
		flat_star(Vector3.UP*1.496,.674,BRIGHT,Basis(Vector3.RIGHT,-1.571))
		blocks.frame=Transform3D.IDENTITY
		blocks.put(.943,1.736,.0,.257,.548,.288,DEEP)
		blocks.put(.943,1.987,.0,.383,.141,.412,GOLD)
		blocks.put(.943,2.071,.0,.283,.076,.308,DEEP)
		_letter(Vector3(.347,1.124,.473),.387,false)
		for s:float in [-1.,1.]:
			blocks.put(-.963,.738,s*.558,.968,.092,.097,GOLD)
			lantern(Vector3(1.289,.669,.418*s),.627)
		disk(Vector3(.0,1.566,.0),.238,.276,LEMON,8)
		for i in range(-3,4):
			blocks.beam(Vector3(1.382,.724,.118*i),Vector3(1.737,.221,.193*i),.104,.098,LEMON if i%3==0 else SCARLET)
	elif index%3!=2:
		blocks.put(0,1.078,0,2.639,.739,1.057,WINE)
		for s:float in [-1.,1.]:
			for j in 6:
				var x:=.427*(j-2.5)
				blocks.put(x,1.069,s*.531,.371,.527,.078,HAZEL)
				blocks.glow=1.538
				blocks.put(x,1.089,s*.544,.276,.387,.096,PAPAYA)
				blocks.glow=.0
				blocks.put(x,1.071,s*.596,.043,.397,.041,GOLD)
		blocks.put(0,1.436,0,2.75,.131,1.164,GOLD)
		for s:float in [-1.,1.]:
			blocks.put(1.258*s,1.056,.0,.089,.688,1.137,AMBER)
			blocks.put(.0,.819,s*.557,2.596,.071,.084,LEMON)
		for k in 3:blocks.put(.0,1.537+.094*k,.0,2.732-.09*k,.137,1.063-.246*k,SCARLET)
	else:
		for k in 3:
			crate(Vector3(.837*(k-1),.737,.0),.731,.167*k)
			blocks.put(.824*(k-1),1.433,.0,.671,.114,.594,CANVAS)
			_letter(Vector3(.837*(k-1),1.106,.423),.341,false)
	var body:=blocks.attach(root,"Mail express",material,false)
	blocks=Voxels.new()
	blocks.sway=4.
	for s:float in [-1.,1.]:
		for j in range(-1,2):
			blocks.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(.972*j,.397,.466*s))
			disk(Vector3.ZERO,.293,.141,NAVY,8)
			disk(Vector3.UP*.074*s,.231,.071,GOLD,8)
			disk(Vector3.UP*.117*s,.163,.068,SCARLET,8)
			blocks.put(.0,.156*s,.0,.319,.057,.056,LEMON)
			blocks.put(.0,.169*s,.0,.047,.059,.328,LEMON)
	blocks.attach(body,"Driving axles",running_gear,false)
	if index==0:
		blocks=Voxels.new()
		for j in 16:
			var p:=Vector3(-.149*j,.082*j-.0021*j*j+.073*sin(j*.414),.112*cos(j*2.24))
			blocks.sway=.009*j
			blocks.box(p,Vector3.ONE*(.133+.021*j),CLOUD.lerp(DAWN,.37*j/21.))
			if j>5:blocks.box(p+Vector3(.119,.071,.193),Vector3.ONE*.014*j,FOAM)
		steam=blocks.attach(root,"Cotton smoke",material,false)
	train.append(body)
	blocks=saved

func animate(t:float)->void:
	super.animate(t)
	var distance:=3.371+.98*t
	for j in train.size():
		train[j].transform=_engine_frame(distance-j*3.011)
	var pos:=train[0].transform*Vector3(.939,2.191,.0)
	steam.transform=Transform3D(train[0].basis,pos+Vector3.UP*(.073*sin(t*3.91)))
	spindle.rotation.z=t*.16
	var at:=GATE+Vector3(1.418+.873*sin(t*.318),.622+.356*sin(t*.793),2.814)
	var tilt:=.371+.098*sin(t*.73)
	cetus.transform=Transform3D((Basis(Vector3.UP,-.473)*Basis(Vector3.BACK,tilt)).scaled(Vector3.ONE*1.103),at)
	sash.position=at+Vector3(.0,-.876,.461)
	sash.rotation.z=.103*sin(.569*t)
	for i in medusae.size():
		medusae[i].position.y=-4.936+.674*sin(.786*t+1.617*i)

func _fabric()->void:
	var mesh:=Voxels.new()
	for s:float in [-1.,1.]:
		var last:=Vector3.ZERO
		for j in 46:
			var u:=j/45.
			var p:=Vector3(s*5.398*u,.593*sin(8.2*u+s)-.26+.622*u,.731*s*cos(7.*u))
			var lift:=Vector3.UP*.194
			if j>0:
				mesh.beam(last,p,.073,.413,CORAL if j%14<7 else WINE)
				mesh.beam(last+lift,p+lift,.071,.041,LEMON)
				mesh.beam(last-lift,p-lift,.063,.038,GOLD)
			last=p
	sash=mesh.attach(root,"Scarlet mail pennant",material,false)

func _quays()->void:
	# Trestles and luggage ramps on the west bank.
	for j in 2:
		var anchor:=Vector3(-15.073+7.691*j,-.048,-8.033-1.971*j)
		blocks.frame=framing(anchor,.261,.94)
		blocks.put(.0,-1.811,.0,3.211,3.618,2.461,PIER)
		blocks.put(.0,-.071,.0,3.461,.278,2.677,GOLD)
		blocks.put(.0,.613,.0,2.847,1.358,1.561,TILE)
		for k in range(-1,2):_window(Vector3(k*.788,.662,.781),.787)
		for k in range(-2,3):
			blocks.put(k*.687,.867,1.173,.094,1.647,.138,BRASS)
			for s:float in [-1.,1.]:
				blocks.beam(Vector3(k*.687,1.042,1.16),Vector3(k*.687+s*.384,1.462,1.16),.087,.082,GOLD)
		_awning(Vector3(.0,1.816,.543),1.427)
		blocks.put(.0,1.461,-.116,3.074,.279,1.743,SEA)
		blocks.put(.0,1.653,-.093,2.972,.157,1.58,GOLD)
		if j==0:
			blocks.put(.0,2.617,.0,.437,2.163,.538,NAVY)
			blocks.put(.0,3.683,.0,.588,.273,.667,LEMON)
			for k in 15:
				blocks.sway=.021*k
				var q:=Vector3(-.137*k,3.931+.079*k,.096*sin(k))
				blocks.box(q,Vector3.ONE*(.26+.026*k),WING)
			blocks.sway=.0
		else:_glass_dome(Vector3(.0,1.693,.0),1.042,SEA)
		blocks.frame=Transform3D.IDENTITY
		grove(anchor+Vector3(-1.143,.0,-.321),.91,[Color("c43c74"),Color("ff71a3"),Color("ffc6d1")],true)
	# Coral arcades cross a shallow basin. The right-hand piers open
	# onto a violet shell with a pearl at the waterline.
	var shell:=Vector3(15.821,-.969,-11.736)
	disk(shell-Vector3.UP*2.812,1.437,5.621,PIER)
	disk(shell-Vector3.UP*.124,1.614,.193,GOLD)
	for j in range(-7,8):
		var a:=j*.159
		var axis:=Basis(Vector3.BACK,a)
		var hue:=Color("884095").lerp(Color("ff9abb"),.71+.211*cos(j*3.141))
		blocks.box(shell+axis*Vector3.UP*1.017,Vector3(.293,2.102,.27),hue,axis)
		blocks.box(shell+axis*Vector3.UP*1.943,Vector3(.272,.311,.349),DAWN,axis)
		blocks.beam(shell, shell+axis*Vector3(.0,1.962,.183),.08,.085,DAWN)
	blocks.glow=1.986
	for i in range(-3,4):disk(shell+Vector3(.0,.364+.127*i,.357),sqrt(.219-.016*i*i),.153,FOAM)
	blocks.glow=.0
	for j in 4:
		var end:=Vector3(6.261+j*2.477,-1.85,-10.633)
		disk(end-Vector3.UP*2.81,.384,4.192,PIER,8)
		for k in 13:
			var a:=(k+.5)*PI/13.
			var p:=end+Vector3(1.223-1.237*cos(a),1.241*sin(a)-.769,.0)
			var rot:=Basis(Vector3.BACK,a)
			blocks.box(p,Vector3(.289,.339,1.23),TILE,rot)
			blocks.box(p+Vector3.BACK*.611,Vector3(.183,.311,.132),LEMON,rot)
			if k%3==1:blocks.put(p.x,p.y-2.343,p.z-.361,.347,4.733,.231,SKY)
	for i in 5:
		var animal:=Voxels.new()
		for k in 10:
			var axis:=Basis(Vector3.UP,k*TAU/10.)
			animal.glow=1.163
			animal.box(axis*Vector3(.0,.181,.398),Vector3(.31,.581,.239),Color("b581ff"),axis*Basis(Vector3.RIGHT,-.831))
			animal.glow=1.86
			animal.box(axis*Vector3(.0,-.012,.551),Vector3(.398,.092,.162),Color("6deaff"),axis)
			animal.sway=.13
			animal.beam(axis*Vector3(.0,.0,.236),axis*Vector3(.167,-.693-.37*sin(k),.396),.041,.033,DAWN)
			animal.sway=.0
		animal.put(.0,.331,.0,.461,.281,.497,DAWN)
		var medusa:=animal.attach(root,"Bluebottle",material,false)
		medusa.position=Vector3(18.681-.647*i,-4.426,-3.717+4.083*i)
		medusae.append(medusa)

func _underside()->void:
	# Low banks of rose-tinted vapour close the piers. Keep them below
	# the guard rail, with open sky between each pair of arches.
	for j in 16:
		var x:=-18.041+j*1.269
		var z:=9.863*sqrt(maxf(.063,1.-pow(x/18.86,2.)))
		for k in 17:
			var a:=TAU*k/17.
			var y:=-8.117+.491*sin(5.11*j)+.316*cos(2.34*k)
			var point:=Vector3(x+.976*cos(a),y,z+1.176*sin(a))
			var hue:=Color("944a9a").lerp(Color("ffaccf"),.41+.291*sin(a+j))
			var size:=.576+.822*rng.randf()
			backdrop.box(point,Vector3(1.51,.987,1.143)*size,hue)
			backdrop.box(point+Vector3.UP*size*.461,Vector3(1.162,.47,1.121)*size,hue.lerp(FOAM,.499))
	# A second ribbon of viaduct in the west, behind the mail sorting hall.
	var foot := Vector3.ZERO
	for j in 42:
		var u:=j/41.
		var p:=Vector3(-20.269+13.79*u,-1.283+4.119*sin(PI*u),-11.97-2.411*sin(PI*u))
		var axis:=Basis(Vector3.BACK,atan(.913*cos(PI*u)))
		blocks.box(p,Vector3(.507,.497,.919),PIER,axis)
		blocks.box(p+Vector3.UP*.296,Vector3(.504,.137,.938),GOLD,axis)
		if j%5==0:
			# The upper track climbs, but all plinths meet the same cloud bank.
			var base:=Vector3(p.x,-7.18,p.z)
			blocks.box((base+p)*.5,Vector3(.418,p.y-base.y,.686),TILE)
			blocks.box(base,Vector3(.947,.477,1.08),PIER)
			blocks.box(base+Vector3.UP*.274,Vector3(.783,.187,1.01),AMBER)
			blocks.box(p-Vector3.UP*.539,Vector3(.739,.339,.811),AMBER)
			blocks.box(p+Vector3.UP*.573,Vector3(.113,.591,.116),BRASS)
			blocks.box(p-Vector3.UP*1.841,Vector3(.57,.151,.847),GOLD)
			blocks.glow=1.47
			blocks.box(p+Vector3(0,-1.139,.349),Vector3(.197,.442,.113),LEMON)
			blocks.glow=0.
			if j>0:
				var anchor:=foot-Vector3.UP*1.79
				for segment in range(1,10):
					var t:=segment/9.
					var end:=foot.lerp(p,t)-Vector3.UP*(1.79-.904*sin(t*PI))
					blocks.beam(anchor,end,.689,.214,PIER)
					blocks.beam(anchor+Vector3.BACK*.361,end+Vector3.BACK*.361,.091,.108,AMBER)
					anchor=end
			foot=p
			for i in 17:
				var a:=i*2.41
				var radius:=.481+.093*i
				var q:=base+Vector3(radius*cos(a),-.316+.477*sin(3.712*i+j),radius*sin(a))
				var tint:=Color("c6719c").lerp(Color("ffcedb"),.531+.311*cos(a+.52*j))
				backdrop.box(q,Vector3(1.443,1.076,1.279),tint)
				backdrop.box(q+Vector3.UP*.543,Vector3(.968,.418,.873),tint.lerp(FOAM,.446))
		if j>0:
			var q:=Vector3(p.x-.34,p.y+.79-.311*cos(PI*u),p.z)
			blocks.beam(q,p+Vector3.UP*.79,.064,.071,LEMON)

func _aqueduct()->void:
	# An octagonal palace spans the lower row of domes. The side stair,
	# crest and waterfalls read against the darker of the two skies.
	var palace:=Vector3(13.59,.117,-15.687)
	disk(palace-Vector3.UP*1.763,1.493,4.346,PIER)
	disk(palace+Vector3.UP*.447,1.638,.194,LEMON)
	disk(palace+Vector3.UP*1.159,1.363,1.334,SEA)
	for j in 12:
		var turn:=TAU*j/12.
		blocks.frame=framing(palace,turn)
		_window(Vector3(.0,1.159,1.374),.826)
		blocks.put(.332,1.206,1.369,.077,1.261,.112,GOLD)
	blocks.frame=Transform3D.IDENTITY
	_glass_dome(palace+Vector3.UP*1.912,1.474,Color("37c9e4"))
	flat_star(palace+Vector3.UP*4.238,.776,LEMON)
	for j in 3:
		var point:=Vector3(7.419+1.76*j,-2.196,-12.93-1.238*j)
		disk(point-Vector3.UP*.338,.678,4.952,TILE)
		_belvedere(point+Vector3.UP*2.037,.756+.141*j,TURQUOISE)
	# The east-facing falls are beyond the railway. A luminous fringe
	# covers the waterline, leaving the locomotive silhouette uninterrupted.
	for j in 7:
		var point:=Vector3(17.293+.173*j,-.513-.081*j,-9.963+.728*j)
		blocks.box(point-Vector3.UP*2.872,Vector3(.783,5.713,.941),SEA)
		blocks.box(point,Vector3(1.012,.229,1.032),LEMON)
		blocks.box(point+Vector3.UP*.169,Vector3(.854,.173,.924),TURQUOISE)
		var front:=point+Vector3.RIGHT*.443
		for k in 4:
			var q:=front+Vector3(.076*sin(k*3.17),.0,k*.177-.316)
			blocks.glow=1.719
			blocks.beam(q,q+Vector3(.261,-5.622,.137),.117,.192,SKY if k%2 else TURQUOISE)
			blocks.glow=.0
			blocks.box(q+Vector3(.329,-5.621,.0),Vector3(.439,.429,.472),CLOUD)
		if j%2==0:_coral(point+Vector3.UP*.137,.987,DAWN)
		else:lantern(point+Vector3.UP*.212,.812)

func _station_square()->void:
	# Gold ticket stamps and climbing roses remain clear of the lane.
	for j in 35:
		var p:=Vector2(rng.randf_range(-13.,13.),rng.randf_range(-6.11,6.061))
		if layout.road_distance_squared(p)<1.69 or layout.surface(p)!=.0:continue
		if p.distance_squared_to(Vector2(3.919,1.972))<5.131:continue
		var q:=Vector3(p.x,.031,p.y)
		filigree.box(q,Vector3(.306,.016,.067),HONEY)
		filigree.box(q,Vector3(.083,.017,.309),GOLD)
		filigree.box(q,Vector3(.098,.021,.108),BRIGHT,Basis(Vector3.UP,.783))
	for s:float in [-1.,1.]:
		var point:=Vector3(-11.72+1.781*s,.0,-5.126-.559*s)
		blocks.frame=framing(point,.319)
		blocks.put(.0,.207,.0,.883,.391,.631,PIER)
		blocks.put(.0,.369,.0,.964,.138,.692,LEMON)
		_rosebed(Vector3(.0,.412,.0),.849)
		blocks.frame=Transform3D.IDENTITY
	# A scalloped luggage deck overlooks the left bank.
	var base:=Vector3(-14.089,-.049,-4.977)
	blocks.frame=framing(base,.457)
	blocks.put(.0,.117,.0,1.952,.329,1.398,NAVY)
	blocks.put(.0,.262,.0,2.024,.122,1.487,GOLD)
	crate(Vector3(-.413,.347,.0),.754,.148)
	crate(Vector3(.347,.347,.146),.631,-.241)
	_letter(Vector3(.431,.659,.453),.338,true)
	lantern(Vector3(.768,.342,-.462),.769)
	blocks.frame=Transform3D.IDENTITY
	for j in 5:
		var x:=-9.729+j*4.337
		var turn:=asin(x/17.473)
		var centre:=Vector3(x,-1.267,10.062*cos(turn)-1.714)
		blocks.frame=framing(centre,turn*.577)
		blocks.put(.0,-.731,-.464,1.83,1.282,1.742,NAVY)
		blocks.put(.0,-.112,-.466,1.887,.171,1.791,LEMON)
		_rosebed(Vector3(.0,-.017,.0),1.358)
		blocks.frame=Transform3D.IDENTITY

func _rosebed(origin:Vector3,size:float)->void:
	for j in 11:
		var phase:=j*2.394
		var p:=origin+Vector3(.548*cos(phase),.131+.076*sin(j*.711),.211*sin(phase))*size
		blocks.box(p,Vector3(.333,.319,.269)*size,Color("406843"))
		blocks.box(p+Vector3.UP*.158*size,Vector3(.236,.209,.223)*size,Color("dc3871").lerp(DAWN,rng.randf()))
		blocks.box(p+Vector3.UP*.218*size,Vector3(.139,.131,.133)*size,Color("ffdedc"))
