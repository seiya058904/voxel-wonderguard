extends "res://world/airmail.gd"
## A gold domed depot on a different whale. Its couriers bank towards the
## night side while a second fluke catches the light of the rising planet.
func _portal(base:Vector3,_yaw:float)->void:
	super._portal(base,.13)

func _draw(ground:Material)->void:
	terraces(ground,Color("72923f"),Color("b8cd62"),NAVY,INDIGO,.57)
	_horizon(1)
	_whale(true)
	_gallery()
	_street()
	_letters()
	_post_hall(Vector3(-9.647,.0,-5.782),.122,.849,Color("593982"))
	_belvedere(Vector3(-12.811,.0,-2.939),.80,SKY)
	_belvedere(Vector3(.617,.0,-6.293),.624,SEA)
	_belvedere(Vector3(10.923,.0,-4.316),.813,INDIGO)
	_arch(Vector3(11.697,.0,1.261),-.286,.507,true)
	_pennant(Vector3(11.983,.0,1.996),.777)
	# The sorting wheel carries a compass rose above the glass hall.
	var housing:=framing(Vector3(-9.571,3.96,-5.321),.11,1.16)
	blocks.frame=housing
	var plate:=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	tube(plate,1.014,.139,.099,GOLD,24)
	tube(Transform3D(Basis(Vector3.RIGHT,.47)*Basis(Vector3.BACK,.31),Vector3.ZERO),1.283,.056,.086,AMBER,24)
	flat_star(Vector3.ZERO,1.852,LEMON)
	flat_star(Vector3.BACK*.098,1.291,BRIGHT)
	blocks.frame=Transform3D.IDENTITY
	for j in [5,6]:
		var at:Vector3=layout.props[j]
		_postbox(Vector3(at.x,.0,at.y),.681,.192)
	for p:Vector3 in [Vector3(-13.243,.0,-4.433),Vector3(-11.38,.0,-6.91),Vector3(11.65,.0,-5.323)]:
		grove(p,.53,[Color("b12751"),Color("ff568b"),Color("ffa4c4")],true)
	for j in 3:
		var base:=Vector3(-13.58+j*.599,.0,-2.079+j*.471)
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
	for j in 5:
		var base:=Vector3(-7.841+j*2.993,-.068,-9.741-.158*sin(j*1.162))
		blocks.frame=framing(base,.143,.724)
		blocks.put(.0,-1.283,.917,4.203,2.638,4.896,NAVY)
		blocks.put(.0,.011,.917,4.209,.147,4.912,Color("8e6c7a"))
		blocks.put(.0,-.21,.0,3.913,.169,2.992,GOLD)
		blocks.put(.0,.119,.0,3.969,.184,2.858,AMBER)
		for side:float in [-1.,1.]:lantern(Vector3(1.593*side,.243,1.222),.914)
		if j%2==0:
			blocks.put(.0,.873,.0,2.389,1.372,1.869,HAZEL)
			blocks.put(.0,1.581,.0,2.641,.162,2.08,LEMON)
			blocks.put(.0,1.759,.0,2.437,.263,1.968,NAVY)
			_glass_dome(Vector3(.0,1.973,.0),.794,SKY if j==2 else SEA)
			for k in 3:_window(Vector3(.719*(k-1),.971,.919),.731)
			_awning(Vector3(.0,1.716,.921),.994)
		blocks.frame=Transform3D.IDENTITY
		if j%2:grove(base,.824,[Color("ca3058"),Color("fa80ba"),Color("ffc4c7")],true)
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
	for j in shoals.size():
		var u:=.273*t+j*.642
		var x:=-15.13+j*5.349+1.713*sin(u)
		var z:=8.697+6.107*sin(j*.687)+.637*cos(u)
		var y:=-3.148-2.434*sin(j*.694)+.62*cos(u*1.414)
		var size:=.682+.356*sin(j*.706)
		var axis:=Basis(Vector3.BACK,.16*sin(u*2.)) * Basis(Vector3.RIGHT,-.36)
		shoals[j].transform=Transform3D(axis.scaled(Vector3.ONE*size),Vector3(x,y,z))
