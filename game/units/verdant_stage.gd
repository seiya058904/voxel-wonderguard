extends "res://core/blocks.gd"
## Technical art board only. This diorama is used by showroom.gd, never as a
## stage in the campaign. The figures follow the normal battle render path.

var rng := RandomNumberGenerator.new()

func arrange(towers: Array, parent: Node3D) -> void:
	rng.seed = 72763
	add(Vector3(0,-.47,0),Vector3(22,.29,26),Color("13aeae"))
	for x in range(-16,17):
		for z in range(-41,24):
			var p := Vector3((x+(z&1)*.5)*.33,-.41+_r(-.006,.006),z*.211)
			var aqua := Color("66e9c7").lerp(Color("1ca7ce"), smoothstep(.2,6.,-p.z+sin(p.x*1.67)))
			add(p,Vector3(.331,.19,.213),aqua.darkened(_r(0,.16)))
			if rng.randi()%6==0:
				add(p+Vector3.UP*.119,Vector3(_r(.13,.47), .017,.033), Color("c1fff1"))
	for i in 2:
		var at := Vector3(towers[i+1].pos.x,0,towers[i+1].pos.y)
		_islet(at)
	for i in 17:
		var at := Vector3(_r(-4.74,-1.77),-.277,_r(-.57,3.09))
		if at.distance_to(Vector3(-2.79,-.31,.26)) < .73: continue
		var w := _r(.08,.24)
		add(at,Vector3(w*1.87,.067,w*1.41), Color("197e5b"))
		add(at+Vector3.UP*.014,Vector3(w*1.36,.079,w*1.88), Color("38af68"))
		if i%4==0:
			for k in 5:
				var a := TAU*k/5.
				var v := at+Vector3(sin(a)*.071,.081,cos(a)*.071)
				add(v,Vector3(.081,.153,.079),Color("ff94a4"),Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,-.58))
			add(at+Vector3.UP*.17,Vector3.ONE*.071,Color("ffd343"))
	for i in 3:
		for x in range(-23, 24):
			var cliff := Vector3(x*.23,0,-4.5-i*2.33+sin(x*.83+i)*.44)
			var h := maxf(.0, .43 + i*.11 + cos(x*.37+i)*.44+sin(x*.21)*.46 + _r(-.21,.29))
			add(cliff+Vector3.UP*(h*.5-.21),Vector3(.26,h+.41,1.31),
				Color("42608a").lerp(Color("c1a78e"),_r(.0,.43)))
			add(cliff+Vector3.UP*h,Vector3(.29,.081,1.39),Color("6ac646"))
			if x%6==1:
				for j in 4:
					var c := cliff+Vector3(.047*j,h*.51-.14,.72+_r(.0,.06))
					add(c,Vector3(.053,h+.47,.17),Color("56dbec") if j%2 else Color("b5faff"))
			elif x%7==2:
				add(cliff+Vector3.UP*(h+.13), Vector3(.071,.31,.071), Color("934527"))
				for j in 5:
					var p := cliff+Vector3(_r(-.137,.147), h+_r(.24,.41),_r(-.17,.17))
					add(p,Vector3(.26,.17,.24), Color("ffb215") if i==1 else Color("6cd34e"))
	attach(parent)

func _r(a: float,b: float) -> float:
	return rng.randf_range(a,b)

func _islet(at: Vector3) -> void:
	add(at-Vector3.UP*.27,Vector3(1.88,.5,1.68),Color("775855"))
	for x in range(-6,7):
		for z in range(-6,7):
			if x*x + z*z > 41 + rng.randi_range(-4,4): continue
			var p := at + Vector3(x*.206,-.04+_r(-.014,.011),z*.211)
			var moss := Color("64ae34").lerp(Color("e3df38"),_r(.0,.69))
			var rock := Color("987165").lerp(Color("ded3ac"),_r(.0,.68))
			add(p-Vector3.UP*.29,Vector3(.209,.48,.219),rock)
			add(p,Vector3(.211,.071,.22),moss)
			if x*x+z*z<28: continue
			if rng.randi()%2:
				for j in 4:
					var q := p+Vector3(_r(-.074,.074),.047,_r(-.083,.083))
					add(q,Vector3(.041,_r(.067,.197),.041),moss.lightened(_r(.0,.16)))
			if rng.randi()%4==0:
				var q := p+Vector3.UP*_r(.103,.218)
				add(p+Vector3.UP*.076,Vector3(.026,.17,.031),Color("256f37"))
				var petal := Color("fff7c3") if rng.randi()%2 else Color("ffa714")
				add(q,Vector3(.041,.121,.047),petal)
				add(q,Vector3(.121,.041,.049),petal)
				add(q+Vector3.BACK*.029,Vector3(.044,.046,.037),Color("ff8a10"))
			elif rng.randi()%4==0:
				add(p-Vector3.UP*.103+(p-at).normalized()*.099,Vector3(.083,.259,.084),moss.darkened(.17))
