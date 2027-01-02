extends "res://units/wonder_rig.gd"
## The sun's magnetic bottle and the return gate share the same black titanium
## fittings. The core and the portal turn independently of their supports.
const BASALT := Color("222035")
const ALLOY := Color("44435c")
const PANEL := Color("696982")
const INSET := Color("100f24")
const HOTWIRE := Color("ff8209")
const BEACON := Color("ffcd35")
const PLASMA := Color("ef29ff")
const AMETHYST := Color("7c15da")
const PORCELAIN := Color("ebe6ff")
const HELIOS := Vector3(0, 26., 0)
const WELL := Vector3(0, 23., 0)

func make(kind: String, level: int, branch: int) -> void:
	rank = level
	path = branch
	if kind == "sun":
		_dyson()
	else:
		_gate()

func _lamp(at: Vector3, n: int, fire: Color, vertical := false) -> void:
	push(at,Vector3(0.,0.,90. if vertical else 0.))
	box(0,0,0,n*1.05+.63,2.03,.57,INSET,FE)
	box(0,0,.26,n*1.05,1.41,.29,fire,LIT)
	for i in n:
		box((i-.5*(n-1))*1.05,0,.45,.39,1.03,.17,fire.lightened(.35),CORE)
	pop()

func _dyson() -> void:
	joint(J.BODY)
	for side in SIDES:
		for depth in SIDES:
			push(Vector3(12.*side,0.,11.*depth),Vector3(0,45.*side*depth,0))
			slab(0,2.19,0,8.4,4.38,8.4,1.14,BASALT,FE)
			slab(0,4.46,0,7.84,1.42,7.84,1.2,PANEL,ENAMEL)
			for a in [-90.,0.,90.,180.]:
				push(Vector3.ZERO,Vector3(0,a,0))
				_lamp(Vector3(0,2.36,4.17),3,HOTWIRE)
				box(0,4.49,3.98,1.52,1.27,.4,GILT,BR)
				pop()
			slab(0,5.86,0,5.8,2.3,5.8,1.,ALLOY,FE)
			slab(0,6.99,0,5.3,.64,5.3,.61,INSET,FE)
			box(0,10.17,0,2.93,6.36,2.93,HOTWIRE,LIT)
			for s in SIDES:
				box(s*1.76,10.23,0,1.14,6.9,3.58,ALLOY,ENAMEL)
				box(s*1.53,10.25,0,.57,4.99,1.82,HOTWIRE,LIT)
				box(s*2.52,14.41,0,1.41,1.54,1.84,GILT,BR)
				box(s*1.81,10.34,1.81,.58,4.63,.28,GILT,BR)
				box(0,10.1,s*1.52,.74,5.16,.32,BUTTER,CORE)
			slab(0,14.38,0,6.1,3.39,5.78,.92,BASALT,FE)
			box(0,15.92,0,4.51,.77,4.58,PANEL,ENAMEL)
			_stud(0,14.34,2.87,1.52)
			if rank >= 2:
				for s in SIDES:
					box(s*2.51,10.36,0,.77,5.87,1.41,BEACON,BR)
				box(0,17.,0,3.17,1.47,3.21,GILT,BR)
			pop()
			for i in 2:
				var y := float(i)*2.18
				cable([Vector3(3.9*side,10.52,4.44*depth), Vector3(5.1*side,7.13+y,5.78*depth),
					Vector3(7.6*side,5.91+y,7.76*depth),Vector3(11.*side,6.96+y,10.8*depth)],
					1.04,HOTWIRE if i else ALLOY,BASALT)
			link(Vector3(12.*side,14.,11.*depth), Vector3(8.41*side,16.,9.61*depth),3.08,2.41,ALLOY,FE)

	slab(0,10.9,0,13.4,3.6,13.4,3.65,BASALT,FE)
	slab(0,12.16,0,14.7,1.32,14.7,4.11,GILT,BR)
	for i in 8:
		var yaw := (i + .5) * 45.
		var front := i in [0,7]
		push(HELIOS,Vector3(0,yaw,0))
		for half in SIDES:
			# Leave a wide aperture along the firing axis.
			if front and half > 0.:
				joint(J.IRIS_RIB,Vector3(0.,14.7,3.))
			else:
				joint(J.BODY)
			for j in range(2 if front else 4):
				var angle := (j+.5) * 21.
				push(Vector3.ZERO,Vector3(-half*(90.-angle),0,0))
				box(0,0,14.84,4.11,5.89,3.38,BASALT,FE)
				box(0,0,16.47,3.51,5.39,1.17,ALLOY if j%2 else PANEL,ENAMEL)
				box(0,0,13.18,1.8,4.98,.75,HOTWIRE,LIT)
				if j == 1 or (not front and j == 3):
					for side in SIDES:
						box(side*1.81,0,13.92,.61,5.12,1.01,COPPER,BR)
				box(0,0,17.11,1.06,2.17,.46,GILT,BR)
				if j == 1 or rank >= 3:
					box(0,0,17.42,.62,1.29,.24,BEACON,LIT)
				pop()
		if front:
			joint(J.BODY)
			push(Vector3.ZERO, Vector3(40.,0,0))
			box(0,0,15.91,5.11,3.47,3.41,ALLOY,ENAMEL)
			box(0,.11,17.55,3.54,1.26,.73,GILT,BR)
			pop()
		if not front:
			joint(J.BODY)
			box(0,0,15.12,5.82,6.74,4.44,BASALT,FE)
			box(0,0,17.53,5.31,4.62,1.68,ALLOY,ENAMEL)
			_lamp(Vector3(0,0,18.29),3,HOTWIRE)
			box(0,2.6,17.43,1.7,1.,1.69,GILT,BR)
			if i in [2,5] or rank >= 3:
				box(0,5.62,15.53,2.13,6.34,2.36,ALLOY,FE)
				box(0,9.27,15.53,.71,4.32,.71,GILT,BR)
				box(0,11.57,15.53,.99,1.21,.99,BEACON,CORE)
		pop()
	joint(J.BODY)
	push(HELIOS)
	for s in SIDES:
		push(Vector3.ZERO,Vector3(0,90.*s,0))
		for i in range(0,5):
			push(Vector3.ZERO, Vector3(0,21.*i,0))
			box(0,0,15.49,5.94,3.17,2.97,ALLOY,ENAMEL)
			box(0,0,17.09,5.28,1.64,.51,PANEL,FE)
			box(0,0,17.48,1.28,.64,.41,GILT,BR)
			pop()
		pop()
		if rank>=2:
			# Radio mast keyed into the shoulder of the magnetic bottle.
			push(Vector3(s*11.11,10.74,-1.21))
			box(0,0,0,4.71,3.71,5.41,BASALT,FE)
			box(0,1.71,0,3.51,1.31,3.91,GILT,BR)
			for i in range(mini(rank-1,2)):
				var h:=6.71+rank-i*3.61
				box(s*(.67-i*1.41),h*.5,0,.84,h,.84,PANEL,FE)
				box(s*(.67-i*1.41),h,0,1.34,1.71,1.34,BEACON,LIT)
			pop()
		_panel(s,0.)
		if path==2:
			_panel(s,10.74)
		if rank >= 3: _panel(s,-10.74)
	joint(J.BODY)
	slab(0,15.74,0,7.68,3.17,7.68,1.23,BASALT,FE)
	slab(0,17.35,0,6.16,1.29,6.16,1.31,PANEL,ENAMEL)
	box(0,18.13,0,3.4,.76,3.4,GILT,BR)
	box(0,18.63,0,1.83,.47,1.83,BEACON,CORE)
	if path == 1:
		for i in 4:
			push(Vector3.ZERO,Vector3(0,i*90,0))
			link(Vector3(0,16.,3.2),Vector3(0,21.,5.6),1.83,2.71,GILT,BR)
			box(0,21.21,5.6,2.17,4.11,2.17,BEACON,LIT)
			link(Vector3(0,17.,3.41),Vector3(0,23.41,7.81),3.91,2.31,GILT,BR)
			link(Vector3(0,23.41,7.81),Vector3(0,27.41,6.11),1.74,1.11,HOTWIRE,LIT)
			pop()
	elif path == 2:
		for s in SIDES:
			push(Vector3(14.2*s,4.4,7.1),Vector3(0,7.*s,0))
			ring(0,0,0,2.88,.83,3.11,PANEL,FE)
			ring(0,0,1.32,2.67,.86,1.53,GILT,BR)
			mask(0,0,1.12,4.85,4.85,1.09,1.19,HOTWIRE,LIT)
			box(0,0,1.81,2.,2.,1.1,BUTTER,CORE,Vector3(0,0,45))
			pop()
	joint(J.PHOTOSPHERE)
	for row in range(-6,7):
		for col in range(-6,7):
			var radius2 := 43. - row*row - col*col
			if radius2 < 1.: continue
			var extent := roundf(sqrt(radius2)*2.)*.641
			box(1.28*col,1.28*row,0,1.29,1.29,extent*2.,HOTWIRE,Finish.TOFFEE)
	for i in range(1 if rank == 1 else 2):
		joint(J.SUN_BELT if i == 0 else J.MERIDIAN)
		push(Vector3.ZERO,Vector3(90,0,0))
		var r := 11.56 if i==0 else 12.86
		ring(0,0,0,r,.71,.68,HOTWIRE,LIT,24)
		ring(0,0,0,r+.19,.54,.37,BEACON,CORE,24)
		for s in SIDES:
			box(0,r*s,0,1.32,1.47,1.29,MILK,CORE)
		pop()
	for i in 21:
		var a := TAU*i/21.
		var p := Vector3(sin(a)*9.18,cos(a)*8.95-1.04,sin(5.*a)*4.82)
		joint(J.SUNSPOT,p)
		box(p.x,p.y,p.z,.55,.82,.53,BEACON,CORE,Vector3(0,0,float(i)*17.))
	joint(J.BODY)
	tip(Vector3(0,0,8.52))
	pop()

func _panel(s: float, depth: float) -> void:
	joint(J.BODY)
	var pivot := Vector3(16.51*s,4.41,depth)
	link(Vector3(13.6*s,.0,depth*.63),pivot,1.89,2.,ALLOY,FE)
	box(pivot.x,pivot.y,pivot.z,2.83,2.83,3.41,GILT,BR)
	joint(J.SOLAR_WING,pivot)
	var camber:=7. if rank==1 else 32. if rank==2 else 17. if depth==0. else 37.
	push(pivot,Vector3(13,-7.*s,camber*s))
	# A rim and two tension girders give the solar sails a visible thickness.
	box(s*11.65,.41,0,.71,1.67,9.71,GILT,BR)
	for t in SIDES:
		box(s*5.61,.97,t*4.71,11.91,.61,.49,GILT,BR)
		link(Vector3(0,-.91,0),Vector3(s*10.91,-.81,t*4.31),.91,.87,PANEL,FE)
		box(s*11.74,1.13,4.44*t,.91,.91,1.11,BEACON,LIT)
	box(s*5.58,0,0,11.7,1.34,9.31,BASALT,FE)
	box(s*5.58,.72,0,11.84,.44,9.51,GILT,BR)
	for i in 2:
		for j in SIDES:
			box(s*(2.77+i*5.65),1.08,2.22*j,5.27,.39,4.14,Color("172563"),Finish.SOLAR)
			box(s*(2.77+i*5.65),-.71,2.22*j,4.71,.44,3.48,ALLOY,ENAMEL)
	pop()

func _gate() -> void:
	joint(J.BODY)
	for s in SIDES: _pier(s)
	push(WELL)
	joint(J.BODY)
	# Stacked flywheels seal the rear, with a separately armoured return bus.
	ring(0,0,0,13.94,4.03,6.12,BASALT,FE,16)
	ring(0,0,1.71,13.47,2.24,3.24,ALLOY,ENAMEL,16)
	ring(0,0,2.69,11.74,.84,1.57,AMETHYST,LIT,24)
	ring(0,0,3.15,14.74,1.09,1.88,INSET,FE,16)
	ring(0,0,-3.11,13.44,3.22,2.6,ALLOY,ENAMEL,16)
	mask(0,0,-2.06,24.4,24.4,3.6,6.17,INSET,FE)
	ring(0,0,-4.26,9.49,3.31,3.26,BASALT,FE,12)
	ring(0,0,-5.7,6.3,3.49,3.44,ALLOY,FE,12)
	mask(0,0,-6.36,10.,10.,4.,2.76,INSET,FE)
	for i in 8:
		push(Vector3.ZERO, Vector3(0.,0.,45.*i))
		for d in SIDES:
			box(d*2.53,13.47,-4.53,3.72,1.49,.54,INSET,FE,Vector3(0,0,-d*11.))
			box(d*2.53,13.47,-4.87,3.33,.68,.26,PLASMA,LIT,Vector3(0,0,-d*11.))
		if i % 2 == 0:
			box(0,12.72,-4.9,3.31,5.74,2.52,BASALT,FE)
			box(0,14.89,-5.12,2.63,2.83,2.69,GILT,BR)
		joint(J.GATE_LOCK,Vector3(0,14.25,3.4))
		box(0,14.29,2.89,4.,4.4,4.23,INSET,FE)
		box(0,15.89,.79,3.86,1.37,7.93,GILT,BR)
		box(0,14.11,5.03,3.84,4.32,1.31,GILT,BR)
		box(0,14.03,5.79,2.62,2.13,.34,ALLOY,ENAMEL)
		for d in SIDES: box(1.67*d,14.32,5.92,.3,3.29,.48,BUTTER,BR)
		box(0,12.22,4.76,3.71,1.14,1.62,BUTTER,BR)
		if i%2 == 0 or rank >= 2:
			box(0,13.86,6.03,1.37,1.22,.41,PLASMA,LIT)
		joint(J.BODY)
		pop()
	link(Vector3(0,.78,-6.14),Vector3(0,-3.71,-11.67),5.16,4.62,ALLOY,ENAMEL)
	link(Vector3(0,2.52,-7.56),Vector3(0,-1.68,-12.54),1.84,1.26,PLASMA,LIT)
	box(0,-6.41,-10.58,5.09,6.19,4.51,BASALT,FE)
	box(0,-6.41,-12.92,1.61,6.23,.67,PLASMA,LIT)
	mask(0,-9.48,-8.17,10.39,3.71,9.14,.91,ALLOY,FE)
	joint(J.VORTEX)
	for i in range(-9,10):
		var width := 2. * sqrt(12.21*12.21 - i*i*1.28*1.28)
		box(0,i*1.28,1.36,width,1.29,1.94-absf(i)*.083,PLASMA,Finish.JELLY)
	joint(J.GATE_RUNES)
	for arm in 4:
		for i in 6:
			var a := arm*PI*.5 + float(i)*.28
			var r := 10.22 - i*.48
			box(cos(a)*r,sin(a)*r,2.71+(5-i)*.094,.19+.038*(5-i),1.96,.36,
				PLASMA if i>1 else Color("ffadff"),LIT,Vector3(0,0,rad_to_deg(a)+10.))
	if rank >= 2:
		ring(0,0,3.71,10.96,.38,.51,PLASMA,LIT,24)
		for i in 8:
			push(Vector3.ZERO,Vector3(0,0,45.*i))
			box(0,10.94,4.26,1.06,1.03,.83,PORCELAIN,CORE,Vector3(0,0,45))
			pop()
	joint(J.BODY)
	tip(Vector3(0,0,2.53))
	if rank >= 3:
		for s in SIDES:
			box(s*4.17,-11.6,-6.19,3.,8.47,3.1,BASALT,FE)
			box(s*4.17,-12.15,-7.96,1.24,5.84,.68,PLASMA,LIT)
			mask(s*4.17,-15.3,-6.1,4.26,3.1,4.31,.73,GILT,BR)
	if path == 2:
		for i in range(-2,3):
			push(Vector3.ZERO,Vector3(0,0,i*13.))
			var h := 8. - 1.64*absi(i)
			mask(0,15.85+h*.5,.0,3.26,h+2.,4.71,1.,GILT,BR)
			box(0,16.71+h*.44,2.4,1.86,h,1.28,INSET,FE)
			box(0,16.96+h*.44,3.16,.7,h*.81,.68,PLASMA,LIT)
			pop()
	pop()

func _pier(s: float) -> void:
	push(Vector3(16.51*s,0.,0.))
	joint(J.BODY)
	slab(0,1.93,0,13.3,3.86,19.9,1.83,BASALT,FE)
	for d in SIDES:
		for b in SIDES:
			slab(d*4.53,1.88,b*7.46,4.61,3.76,5.32,1.,PORCELAIN,GLAZE)
			box(d*4.53,4.08,b*6.86,3.76,.88,4.23,GILT,BR)
		push(Vector3(0,0,d*9.88),Vector3(0,0 if d>0 else 180,0))
		_lamp(Vector3(0,2.1,0),4,PLASMA)
		pop()
		push(Vector3(0,0,0),Vector3(0,90.*d,0))
		box(0,2.81,6.36,8.54,5.1,1.68,ALLOY,FE)
		_lamp(Vector3(0,2.51,7.16),5,PLASMA)
		pop()
	mask(0,5.01,0,10.85,4.23,15.31,1.21,ALLOY,ENAMEL)
	box(0,11.76,0,7.42,13.81,7.43,BASALT,FE)
	for d in SIDES:
		var a := Vector3(-1.34*s,10.23,d*4.4)
		var b := Vector3(-1.34*s,5.33,d*8.77)
		link(a,b,5.,4.,BASALT,FE)
		link(a+Vector3.UP*1.58,b+Vector3.UP*1.58,2.06,2.09,PLASMA,LIT)
		box(a.x,a.y+1.42,a.z,5.06,5.26,3.42,ALLOY,ENAMEL)
		box(a.x,a.y+1.49,a.z+d*1.78,2.06,3.72,.65,PLASMA,CORE)
		box(s*2.64,6.23,6.47*d,1.74,3.48,2.66,GILT,BR)
	# The gate's outer bearings widen as the portal gains a second ratchet.
	for d in SIDES:
		var h:=10.61 if rank==1 else 14.71
		box(s*.51,23.,d*4.31,4.81,h,1.31,BASALT,FE)
		box(s*.51,23.,d*5.11,2.47,h*.74,.71,AMETHYST,CUT)
		box(s*.51,23.,d*5.51,1.14,h*.44,.41,PLASMA,LIT)
		if rank>=2:
			var a:=Vector3(s*2.61,29.11,d*3.47)
			var b:=Vector3(s*6.41,34.41,d*3.47)
			var u:=Vector3(s*6.41,40.41,d*2.74)
			strip([a,b,u],2.71,2.71,ALLOY,ENAMEL,.94)
			link(b+Vector3.BACK*d*1.31,u+Vector3.BACK*d*1.21,1.34,.71,PLASMA,LIT)
			box(b.x,b.y,b.z,3.11,2.11,3.11,GILT,BR)
			if rank>=3:
				strip([u,u+Vector3(s*1.61,3.61,0),u+Vector3(s*.41,7.11,0)],
					2.11,2.11,AMETHYST,CUT,.36)
	push(Vector3.ZERO,Vector3(0,90.*s,0))
	box(0,23.,0,8.49,14.14,7.53,ALLOY,ENAMEL)
	box(0,23.,3.89,6.41,10.33,1.27,INSET,FE)
	for d in SIDES:
		mask(0,23.+d*6.54,1.14,10.22,4.6,8.58,1.15,PORCELAIN,GLAZE)
		box(0,23.+d*9.48,2.48,5.81,1.83,4.58,GILT,BR)
		box(d*3.97,23.,3.96,1.51,10.6,2.03,PORCELAIN,GLAZE)
	for i in 3:
		var c: Color = [AMETHYST,PLASMA,Color("fff4ff")][i]
		box(0,23.,4.79+i*.39,4.09-i*1.41,4.09-i*1.41,.67,c,CUT if i==0 else LIT,Vector3(0,0,45))
	if rank >= 3:
		for d in SIDES:
			box(0,23.+d*6.47,5.56,6.56,2.39,.91,GILT,BR)
			box(0,23.+d*6.47,6.03,4.4,.87,.52,PANEL,FE)
	box(0,35.61,-1.46,6.09,10.23,6.47,BASALT,FE)
	mask(0,35.18,2.37,5.88,7.62,2.63,1.1,PORCELAIN,GLAZE)
	_lamp(Vector3(0,35.18,3.71),5,PLASMA,true)
	pop()
	box(-s*2.24,39.81,0,7.52,3.22,6.2,ALLOY,ENAMEL)
	box(-s*2.24,41.11,0,5.71,1.48,5.41,INSET,FE)
	joint(J.GATE_FIN,Vector3(-s*2.24,41.13,0))
	push(Vector3(-s*2.36,41.32,0),Vector3(0,0,-s*(34. if path==1 else 11.)))
	if rank>=3:
		for i in 3:
			box(s*(2.74-i*.67),1.47+i*1.47,0,1.47,2.11,3.11,GILT,BR)
		if path==1:
			link(Vector3(.0,4.41,0),Vector3(s*3.71,12.11,0),2.11,2.61,AMETHYST,CUT)
			box(s*3.71,12.11,0,1.74,2.47,1.47,PLASMA,LIT)
	for i in 9:
		var c := PLASMA.lerp(AMETHYST,float(i)*.12)
		var w := 4.28 if i<4 else 4.28-(i-3)*.73
		var x := .5*(4.28-w)*s
		box(x,.46+i*.91,0,w,.93,2.03,c,CUT)
		box(s*2.06,.46+i*.91,1.07,.27,.93,.21,PORCELAIN,LIT)
		box(x-w*.24*s,.46+i*.91,1.07,w*.34,.93,.19,c.darkened(.34),CUT)
	pop()
	if path == 1:
		joint(J.GATE_FIN,Vector3(0.,9.,8.31))
		for i in 5:
			var a := Vector3(-s*(.4+i*.24),9.+i*1.9,8.31+float(i)*1.51)
			box(a.x,a.y,a.z,4.72-i*.73,3.14,4.01,GILT if i<2 else BASALT,BR,Vector3(39.,0,0))
			box(a.x-s*(2.2-i*.34),a.y,a.z,.82,2.17,3.28,PLASMA,LIT,Vector3(39.,0,0))
	if path == 2:
		box(-s*2.21,40.29,0,6.6,2.18,6.51,GILT,BR)
	joint(J.BODY)
	pop()
