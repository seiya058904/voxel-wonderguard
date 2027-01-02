extends "res://world/airmail.gd"
## A gold domed depot on a different whale. Its couriers bank towards the
## night side while a second fluke catches the light of the rising planet.
var astrolabe: Node3D
var needle: Node3D
var seal: Node3D
const BAGS:=10
var trays:MultiMeshInstance3D
var vane: Array[Node3D]=[]
var _track:=PackedVector3Array()
var _distance:=PackedFloat32Array()

func _portal(base:Vector3,_yaw:float)->void:
	_postal_gate(base+Vector3(.0,.0,.327),-.296,1.021,false)

func _draw(ground:Material)->void:
	terraces(ground,Color("72923f"),Color("b8cd62"),NAVY,INDIGO,.57)
	_horizon(1)
	_whale(true)
	_promenade(true)
	_conveyor()
	_gallery()
	_street()
	_letters()
	_post_hall(Vector3(-9.85,.0,-6.401),-.074,.901,Color("594d88"))
	# Fanlight and mail lift on the outward side of the post hall.
	blocks.frame=framing(Vector3(-9.85,.0,-6.401),-.074,.901)*framing(Vector3(.0,.0,-1.633),PI)
	for j in range(-6,7):
		var x:=j*.263
		var h:=sqrt(maxf(.0,2.974-x*x))
		blocks.glow=.86
		blocks.put(x,1.959+h*.5,.052,.251,h,.079,SKY if j%3==0 else SEA)
		blocks.glow=.0
		blocks.put(x,1.959+h*.5,.124,.051,h,.057,GOLD)
	for j in range(-5,6):
		var rim:=Basis(Vector3.BACK,j*.281)
		blocks.box(Vector3(0,1.941,.107)+rim*Vector3.UP*1.694,Vector3(.514,.1,.173),AMBER,rim)
	_letter(Vector3(.0,2.527,.211),.95,true)
	for j in 3:
		_window(Vector3((j-1)*1.24,1.127,.0),1.044)
	blocks.frame=Transform3D.IDENTITY
	_belvedere(Vector3(-14.52,.0,-3.19),.664,SKY)
	_belvedere(Vector3(.617,.0,-6.293),.624,SEA)
	_belvedere(Vector3(10.923,.0,-4.316),.813,INDIGO)
	_arrivals()
	_pennant(Vector3(11.983,.0,1.996),.777)
	# The sorting wheel carries a compass rose above the glass hall.
	var fixed:=blocks
	blocks=Voxels.new()
	var housing:=framing(Vector3(-9.377,4.597,-5.417),.106,1.253)
	blocks.frame=Transform3D.IDENTITY
	var plate:=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	tube(plate,1.014,.139,.099,GOLD,24)
	for j in 24:
		var axis:=Basis(Vector3.BACK,j*TAU/24.)
		blocks.box(axis*Vector3(.0,.88,0.),Vector3(.061,.214 if j%3==0 else .117,.107),BRIGHT,axis)
		if j%3==0:
			blocks.beam(Vector3.ZERO,axis*Vector3.UP*.88,.043,.044,AMBER)
			blocks.box(axis*Vector3.UP*1.024,Vector3(.127,.168,.144),GOLD,axis)
	tube(Transform3D(Basis(Vector3.RIGHT,.47)*Basis(Vector3.BACK,.31),Vector3.ZERO),1.293,.111,.102,AMBER,28)
	astrolabe=blocks.attach(root,"Meridian",material)
	astrolabe.transform=housing
	blocks=Voxels.new()
	for j in 8:
		var axis:=Basis(Vector3.BACK,j*PI*.25)
		var r:=.82 if j%2==0 else .486
		for i in 6:
			var p:=axis*Vector3(.0,.12+.146*i,.19)
			var w:=.27-.039*i
			p.y=(p.y-.0)*r
			p.x*=r
			blocks.box(p,Vector3(w,.152,.136),LEMON if j%2==0 else GOLD,axis)
			blocks.box(p+axis*Vector3(w*.22,.0,.082),Vector3(w*.51,.154,.037),BRIGHT,axis)
	blocks.glow=1.75
	blocks.box(Vector3.BACK*.322,Vector3.ONE*.221,WING,Basis(Vector3.BACK,.79))
	needle=blocks.attach(root,"Wind rose",material)
	needle.transform=housing
	blocks=fixed
	blocks.put(-9.382,3.68,-5.43,.221,1.881,.231,GOLD)
	for side:float in [-1.,1.]:
		blocks.beam(Vector3(-9.38+1.996*side,2.07,-5.21),Vector3(-9.38+1.176*side,4.327,-5.49),.136,.163,BRASS)
	_awning_store(Vector3(-6.278,.0,-8.396),-.201,.638,Color("b32342"))
	_awning_store(Vector3(6.621,.0,-8.639),-.123,.761,INDIGO)
	_awning_store(Vector3(9.009,.0,-8.09),-.349,.756,SCARLET)
	_pennant(Vector3(-6.311,1.063,-8.396),1.091)
	for j in [5,6]:
		var at:Vector3=layout.props[j]
		_postbox(Vector3(at.x,.0,at.y),.681,.192)
	for p:Vector3 in [Vector3(-15.136,.0,-4.941),Vector3(-11.38,.0,-7.49),Vector3(11.65,.0,-5.323)]:
		grove(p,.53,[Color("b12751"),Color("ff568b"),Color("ffa4c4")],true)
	for j in 3:
		var base:=Vector3(-12.68+j*.573,.0,-6.984+j*.184)
		blocks.frame=framing(base,.677,.856-.069*j)
		blocks.put(.0,.337,.0,1.114,.617,.518,SCARLET)
		blocks.put(.0,.69,.0,1.06,.266,.498,CORAL)
		blocks.put(.0,.417,.236,.251,.264,.158,GOLD)
		for s:float in [-1.,1.]:
			blocks.put(s*.366,.479,.0,.091,.767,.571,HAZEL)
			blocks.put(s*.366,.461,.289,.143,.108,.036,GOLD)
		blocks.put(.0,.401,.311,.117,.136,.063,HAZEL)
	blocks.frame=Transform3D.IDENTITY
	_boat(.47,false)
	_boat(.54,false)
	_boat(.31,true)
	_shipping()
	_grass()
	accent(Vector3(-9.2,1.731,-3.646),1.87,3.421,LAMP,1)

func _gallery()->void:
	# Each bay meets the edge of the actual polygonal terrace. A keel
	# deck projects above the flippers, with a second row of cabin lights.
	for j in 18:
		var x:=-13.829+j*1.062
		var edge:=.0
		for i in range(18,-1,-1):
			if layout.tile(floori(x*2.),i)==.0:
				edge=(i+1.)*.5
				break
		var z:=maxf(edge,_section(x).z)+.039
		var centre:=Vector3(x,-1.041,z)
		blocks.frame=framing(centre,.0)
		blocks.put(.0,.027,-.747,1.087,1.23,1.661,Color("333b73"))
		blocks.put(.0,.49,-.736,1.09,.182,1.802,Color("756590"))
		blocks.put(.0,-.573,-.732,1.129,.213,1.819,INDIGO)
		blocks.put(.0,-.649,.156,1.091,.071,.182,GOLD)
		blocks.put(-.432,-.161,.106,.146,.647,.229,Color("5c599d"))
		if j%4==1:
			flat_star(Vector3(.0,.0,.117),.781,LEMON)
			for k in 7:
				var a:=(k+.5)*PI/7.
				blocks.put(.46*cos(a),.48*sin(a),.174,.091,.264,.112,AMBER,Basis(Vector3.BACK,a))
		else:_window(Vector3(.0,-.067,.123),.711)
		blocks.frame=Transform3D.IDENTITY
		if j%2==0 or x< -3.961:
			var bay:=_side(x,-2.118,1.,.114)
			blocks.frame=framing(bay,.0)
			blocks.put(.0,.026,-.301,.963,1.097,.878,INDIGO)
			_window(Vector3(.0,.077,.136),.614)
			blocks.put(.0,.468,.093,.991,.112,.207,LEMON)
			blocks.frame=Transform3D.IDENTITY
	for s:float in [-1.,1.]:
		var point:=_side(15.752,-.973,s,.179)
		flat_star(point,.812,BRIGHT)

func _street()->void:
	for j in 4:
		var base:=Vector3(5.22+1.358*j,-.061,-8.396+.316*j)
		blocks.box(base+Vector3.DOWN*.786,Vector3(1.417,1.57,2.816),NAVY)
		blocks.box(base,Vector3(1.422,.134,2.847),Color("786382"))
		blocks.box(base-Vector3.UP*.221,Vector3(1.416,.139,2.892),GOLD)
		blocks.beam(base+Vector3(0,-.476,-1.),base+Vector3(0,-2.484,2.677),.34,.35,BRASS)
	for j in 5:
		var base:=Vector3(-7.841+j*2.993,-.068,-9.741-.158*sin(j*1.162))
		blocks.frame=framing(base,.143,.724)
		blocks.put(.0,-1.283,.917,4.203,2.638,4.896,NAVY)
		blocks.put(.0,.011,.917,4.209,.147,4.912,Color("8e6c7a"))
		blocks.put(.0,-.21,.0,3.913,.169,2.992,GOLD)
		blocks.put(.0,.119,.0,3.969,.184,2.858,AMBER)
		for s:float in [-1.,1.]:
			for x in range(-2,3):
				blocks.put(x*.819,-1.11,s*2.39+.917,.758,1.863,.146,Color("272c62"))
				if s<0.:
					blocks.frame=framing(base,.143,.724)*framing(Vector3(x*.819,-1.016,-1.535),PI,.847)
					_window(Vector3.ZERO,.77)
					blocks.frame=framing(base,.143,.724)
				blocks.put(x*.819,.138,s*1.713+.9,.821,.226,.189,NAVY)
				blocks.put(x*.819,.263,s*1.713+.9,.831,.074,.211,GOLD)
		for side:float in [-1.,1.]:lantern(Vector3(1.593*side,.243,1.222),.914)
		if j%2==0:
			blocks.put(.0,.873,.0,2.389,1.372,1.869,HAZEL)
			blocks.put(.0,1.581,.0,2.641,.162,2.08,LEMON)
			blocks.put(.0,1.759,.0,2.437,.263,1.968,NAVY)
			_glass_dome(Vector3(.0,1.973,.0),.794,SKY if j==2 else SEA)
			for k in 3:_window(Vector3(.719*(k-1),.971,.919),.731)
			_awning(Vector3(.0,1.716,.921),.994)
		blocks.frame=Transform3D.IDENTITY
		if j%2:_sakura(base,.718 if j==3 else .887,-1. if j==3 else 1.)
	for k in 3:
		_pennant(Vector3(-6.39+4.672*k,.0,-9.183),1.104)

func _letters()->void:
	var saved:=blocks
	for k in 5:
		blocks=Voxels.new()
		blocks.glow=.416
		_letter(Vector3.ZERO,.89,true)
		blocks.glow=1.43
		for j in 29:
			var p:=Vector3(-.62-j*.105,-.057*j+.12*sin(j*.422),.242*sin(j*.19))
			blocks.box(p,Vector3.ONE*(.083-.0021*j),LEMON)
			if j%6==1:flat_star(p+Vector3(.0,.178,.0),.203,BRIGHT)
		shoals.append(blocks.attach(root,"Express mail",material,false))
	blocks=saved

func animate(t:float)->void:
	super.animate(t)
	var phase:=fposmod(t*.57,1.)
	var travel:=smoothstep(.0,.73,phase)
	var cycle:=floorf(t*.57)+travel
	astrolabe.rotation=Vector3(.107*sin(t*.71),.118+.318*sin(t*.431),.177*cos(t*.416))
	needle.rotation=Vector3(.0,.109,.7854*cycle)
	for j in vane.size():
		vane[j].rotation.z= t*(1.8+.246*j)+.56*sin(1.7*t+j*2.92)
	seal.position.y=1.24-.342*smoothstep(.715,.799,phase)*(1.-smoothstep(.87,.986,phase))
	for j in BAGS:
		var dist:=fposmod((cycle+j)/BAGS,1.)*_distance[-1]
		var k:=clampi(_distance.bsearch(dist),1,_distance.size()-1)
		var a:=_track[k-1]
		var b:=_track[k]
		var u:=inverse_lerp(_distance[k-1],_distance[k],dist)
		var angle:=atan2(a.z-b.z,b.x-a.x)
		trays.multimesh.set_instance_transform(j,framing(a.lerp(b,u),angle))
	for j in shoals.size():
		var u:=.273*t+j*.642
		var x:=-15.13+j*5.349+1.713*sin(u)
		var z:=8.697+6.107*sin(j*.687)+.637*cos(u)
		var y:=-3.148-2.434*sin(j*.694)+.62*cos(u*1.414)
		var size:=.682+.356*sin(j*.706)
		var axis:=Basis(Vector3.BACK,.16*sin(u*2.)) * Basis(Vector3.RIGHT,-.36)
		shoals[j].transform=Transform3D(axis.scaled(Vector3.ONE*size),Vector3(x,y,z))

func _arrivals()->void:
	# Winged clock at the other end of the route, with a baggage
	# carousel on the brow. Nothing extends over a free tower centre.
	_arch(Vector3(11.691,.0,1.354),-.311,.482,true)
	var skylight:=Vector3(16.983,-.261,-1.381)
	blocks.frame=framing(skylight,-.47,.872)
	disk(Vector3.ZERO,.861,.298,INDIGO)
	disk(Vector3.UP*.116,.926,.147,GOLD)
	disk(Vector3.UP*.891,.627,1.413,NAVY)
	_window(Vector3(.0,.971,.635),.827)
	disk(Vector3.UP*1.622,.781,.121,LEMON)
	for s:float in [-1.,1.]:
		_wing(Vector3(s*.509,2.194,.084),s,1.13)
		blocks.put(s*.461,1.973,.0,.141,.949,.127,BRASS,Basis(Vector3.BACK,.364*s))
	blocks.put(.0,2.117,.0,.303,1.057,.314,NAVY)
	blocks.put(0.,2.928,.0,.147,1.641,.196,GOLD)
	var axis:=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(.0,3.34,.076))
	tube(axis,.784,.29,.137,LEMON,16)
	tube(axis,.654,.238,.193,BRASS,16)
	tube(axis,.494,.209,.303,NAVY,16)
	_letter(Vector3(.0,3.37,.33),.769,false)
	blocks.frame=Transform3D.IDENTITY
	for i in 8:
		var p:=Vector3(14.191+.439*i,minf(-.114,_section(14.191+.439*i).y+.071),.83-.227*i)
		blocks.box(p,Vector3(.576,.18,1.992),NAVY,Basis(Vector3.UP,.36))
		for s:float in [-1.,1.]:
			blocks.box(p+Vector3(.367*s,.093,.923*s),Vector3(.497,.104,.156),LEMON,Basis(Vector3.UP,.36))
	flat_star(Vector3(15.762,-.083,.077),1.312,LEMON,Basis(Vector3.RIGHT,-1.571))
	for i in 2:
		var point:=Vector3(3.22+4.471*i,.0,-8.622+.414*i)
		var roof:=point+Vector3.UP*(1.711+.312*i)
		blocks.beam(point,roof,.118,.113,HAZEL)
		blocks.box(roof,Vector3(.236,.234,.411),BRASS)
		blocks.box(point+Vector3.UP*.319,Vector3(.356,.686,.364),INDIGO)
		blocks.box(point+Vector3.UP*.632,Vector3(.378,.137,.372),GOLD)
		var wheel:=Voxels.new()
		for j in 5:
			var wing:=Basis(Vector3.BACK,j*TAU/5.)
			wheel.box(wing*Vector3(.073,.369,.0),Vector3(.184,.687,.068),FOAM if j%2 else Color("e33850"),wing)
			wheel.box(wing*Vector3(.216,.553,.0),Vector3(.127,.294,.078),GOLD,wing*Basis(Vector3.BACK,.322))
		wheel.box(Vector3.BACK*.06,Vector3(.243,.233,.136),BRIGHT,Basis(Vector3.BACK,.77))
		var hub:=wheel.attach(root,"Postal winds",material,false)
		hub.position=roof+Vector3.BACK*.217
		vane.append(hub)

func _conveyor()->void:
	# Parcels move one pitch at a time. At the dwell the seal descends
	# over the outer tangent, a half turn from the rose garden.
	var centre:=Vector3(-14.951,.591,-4.651)
	# A buttressed apron takes the load out to the cantilevered curve.
	for j in 13:
		var z:=-.832-j*.58
		var width:=2.261+sqrt(maxf(0.,1.-pow((z+4.517)/4.16,2.)))*1.697
		var x:=-13.421-width*.5
		blocks.put(x,-.541,z,width,1.024,.602,INDIGO)
		blocks.put(x,-.09,z,width+.147,.157,.619,Color("645376"))
		blocks.put(x,-.196,z,width+.168,.091,.618,LEMON)
		blocks.put(x,-1.097,z,width,.176,.619,AMBER)
		blocks.beam(Vector3(-13.36,-2.565,z*.751),Vector3(x-.447*width,-.376,z),.313,.314,NAVY)
		if j%2:
			blocks.frame=framing(Vector3(x-.5*width,-.623,z),-1.571,.72)
			_window(Vector3.ZERO,.951)
			blocks.frame=Transform3D.IDENTITY
	for j in 49:
		var a:=j*TAU/48.
		var p:=centre+Vector3(-1.736*sin(a),.0,3.05*cos(a))
		if j>0:
			var prev:=_track[-1]
			var base:=(p+prev)*.5
			var outside:=Vector3(-sin(a-.065),.0,cos(a-.065))
			blocks.beam(prev-Vector3.UP*.197,p-Vector3.UP*.197,1.117,.319,NAVY)
			blocks.beam(prev-Vector3.UP*.071,p-Vector3.UP*.071,1.013,.107,Color("715979"))
			for s:float in [-1.,1.]:
				var edge:=outside*.526*s
				blocks.beam(prev+edge,p+edge,.089,.132,GOLD)
				filigree.beam(prev+edge-Vector3.UP*.296,p+edge-Vector3.UP*.296,.121,.081,AMBER)
			if j%3==0:
				blocks.box(base-Vector3.UP*.946,Vector3(.438,1.418,.479),INDIGO)
				blocks.box(base-Vector3.UP*.411,Vector3(.617,.229,.617),BRASS)
			_distance.append(_distance[-1]+prev.distance_to(p))
		else:_distance.append(.0)
		_track.append(p)
	for j in 5:
		var face:=Vector3(-14.712-j*.467,-.533,-8.106)
		blocks.box(face,Vector3(.497,1.103,.317),INDIGO)
		blocks.box(face+Vector3(.0,.411,-.161),Vector3(.476,.107,.123),LEMON)
		blocks.box(face+Vector3(.0,-.51,-.111),Vector3(.517,.117,.179),BRASS)
		blocks.box(face+Vector3(.0,.0,-.172),Vector3(.263,.293,.049),SKY,Basis(Vector3.BACK,.782))
	var stamp:=_track[24] # Opposite tangent, clear of the tail flukes.
	for s:float in [-1.,1.]:
		blocks.box(stamp+Vector3(0,.369,s*.626),Vector3(.174,1.491,.206),BRASS)
		blocks.box(stamp+Vector3(0,.947,s*.626),Vector3(.267,.212,.31),GOLD)
	blocks.box(stamp+Vector3.UP*1.116,Vector3(.534,.236,1.58),HAZEL)
	blocks.box(stamp+Vector3.UP*1.245,Vector3(.637,.098,1.597),LEMON)
	for s:float in [-1.,1.]:
		for y:float in [.0,.19,.814,1.116]:
			blocks.box(stamp+Vector3(0,y,s*.626),Vector3(.311,.074,.301),LEMON)
		blocks.box(stamp+Vector3(.0,.244,s*.727),Vector3(.117,.98,.084),INDIGO)
		blocks.box(stamp+Vector3(.0,1.11,.711*s),Vector3(.461,.266,.071),SCARLET)
		blocks.box(stamp+Vector3(.0,1.11,.768*s),Vector3(.194,.191,.059),FOAM,Basis(Vector3.BACK,.786))
	disk(stamp+Vector3.UP*1.268,.257,.217,INDIGO)
	disk(stamp+Vector3.UP*1.387,.214,.106,AMBER)
	var piston:=Voxels.new()
	piston.put(0.,.497,.0,.178,1.107,.16,GOLD)
	piston.put(.0,1.013,.0,.297,.19,.304,CORAL)
	piston.put(.0,.094,.0,.497,.164,.474,SCARLET)
	piston.put(.0,.0,.0,.538,.11,.526,AMBER)
	seal=piston.attach(root,"Wax press",material)
	seal.position=stamp
	var bag:=Faces.Blocks.new()
	bag.add(Vector3(.0,.026,.0),Vector3(.961,.084,.741),BRASS.srgb_to_linear())
	bag.add(Vector3(.0,.101,.0),Vector3(.89,.113,.567),FOAM.srgb_to_linear())
	for s:float in [-1.,1.]:
		bag.add(Vector3(.217*s,.171,.128),Vector3(.508,.041,.046),HAZEL.srgb_to_linear(),Basis(Vector3.UP,s*.547))
	bag.add(Vector3(.0,.203,.0),Vector3(.17,.073,.164),CORAL.srgb_to_linear(),Basis(Vector3.UP,.758))
	var mm:=MultiMesh.new()
	mm.resource_local_to_scene=true
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=bag.mesh()
	mm.instance_count=BAGS
	mm.custom_aabb=AABB(Vector3(-16.,.34,-7.6),Vector3(6.,1.4,9.6))
	trays=MultiMeshInstance3D.new()
	trays.name="Pigeon post"
	trays.multimesh=mm
	trays.material_override=material
	root.add_child(trays)
