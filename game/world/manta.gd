extends "res://world/atelier.gd"
## One deforming mesh for the whole ray. Its nose points along local +Z.
## Each transverse section stores X, leading Z, trailing Z and half thickness.
const RIBS := [
	Vector4(0.,1.769,-2.427,.762),Vector4(.437,1.804,-2.063,.713),
	Vector4(.974,1.718,-1.599,.578),Vector4(1.493,1.374,-1.174,.403),
	Vector4(2.192,.998,-.768,.231),Vector4(3.16,.627,-.482,.137),
	Vector4(4.08,.221,-.294,.103),Vector4(4.643,-.217,-.362,.05)
]
const NAVY := Color("102953")
const DEEP := Color("123177")
const LAPIS := Color("104398")
const COBALT := Color("1959bf")
const SKY := Color("32b0ec")
const TURQUOISE := Color("43f1ff")
const PEARL := Color("daeaff")
const IVORY := Color("fff8e8")
const INK := Color("121835")
const PITCH := .129
var ray: MultiMeshInstance3D
var skin := ShaderMaterial.new()
var fish: Array[MultiMeshInstance3D] = []

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	rng.seed = 227718
	root = host
	layout = land
	material = mat
	skin.shader = preload("res://world/manta.gdshader")

func _draw(_torrent: Material) -> void:
	_wings()
	_spine()
	_mask()
	ray = blocks.attach(root,"Sky-spotted manta",skin)
	ray.extra_cull_margin = 1.921
	blocks = null
	for i in 4:
		_shoal(i)

func finish() -> void:
	pass

func set_quality(q: int) -> void:
	fish[1].visible = q>0
	fish[2].visible = q>0

func animate(t: float) -> void:
	# Broad turns show the eyes and leading lobes before rolling one wing up.
	var p := Vector3(-8.364+1.898*sin(t*.246-.572),2.384+.317*cos(t*1.438),
		-9.631+.779*sin(t*.293))
	var axis := Basis(Vector3.UP,.563+.304*sin(t*.273+.461))
	axis = axis*Basis(Vector3.BACK,.148*cos(t*.718-.441))
	axis = axis*Basis(Vector3.RIGHT,.116*sin(t*1.436)-.239)
	ray.transform = Transform3D(axis,p)
	skin.set_shader_parameter("rig",ray.transform)
	skin.set_shader_parameter("moment",t)
	for i in fish.size():
		var a: float = t*[.297,.184,.156,.639][i]+[.313,1.883,.619,.943][i]
		var centre := [Vector3(-7.151,.642,-8.839),Vector3(-14.928,-.129,-10.337),
			Vector3(13.112,-1.213,8.946),Vector3(-1.142,-1.02,-.016)][i] as Vector3
		var radii := [Vector2(3.676,1.097),Vector2(3.746,1.714),
			Vector2(3.167,1.554),Vector2(.397,2.217)][i] as Vector2
		var frame := Basis(Vector3.UP,.676 if i==3 else .0)
		var local := Vector3(radii.x*sin(a),.133*sin(2.363*a+i),radii.y*cos(a))
		if i==3:
			local.y = .174+.206*cos(2.*a)
		var yaw := atan2(radii.x*cos(a),-radii.y*sin(a))
		var pose := frame*Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,.071*sin(4.32*a))
		fish[i].transform = Transform3D(pose,centre+frame*local)

func _section(x: float) -> Vector4:
	for j in range(1,RIBS.size()):
		var b := RIBS[j] as Vector4
		if x<=b.x:
			var a := RIBS[j-1] as Vector4
			return a.lerp(b,(x-a.x)/(b.x-a.x))
	return RIBS[-1]

func _wings() -> void:
	for k in range(-36,37):
		var x := PITCH*k
		var rib := _section(absf(x))
		var width := rib.y-rib.z
		var taper := absf(x)/4.643
		var cuts := maxi(2,roundi(width/.161))
		var stride := width/cuts
		for i in cuts:
			var t := (i+.5)/cuts
			var z := lerpf(rib.y,rib.z,t)
			var hollow := pow(sin(PI*t),.652)
			var above := rib.w*hollow+.057
			var under := rib.w*hollow*.62+.034
			var spine := .071*sin(1.622*z)+.089*cos(1.41*x)-.093*taper
			var light := .387+.189*cos(x*4.172+z*.872)+rng.randf_range(-.317,.322)
			var hue := DEEP.lerp(LAPIS,light)
			var glint := absf(cos(x*2.318+z*3.154))
			if t<.144 or t>.871:
				hue = hue.lerp(COBALT,.519)
			if i==0:
				hue = hue.lerp(SKY,.294+.412*taper)
			if 1.-hollow>.647 and taper>.486:
				hue = COBALT.lerp(SKY,.769-hollow)
			if glint>.984 and t>.136 and t<.773:
				hue = hue.lerp(COBALT,.568)
			blocks.put(x,spine+above*.5,z,PITCH+.005,above,stride+.034,hue)
			var stomach := IVORY.lerp(PEARL,taper*.812)
			blocks.put(x,spine-under*.5,z,PITCH+.006,under+.006,stride+.038,stomach)
			var stripe := .054+.044*cos(7.623*x)
			if rng.randf()<stripe+.178*glint or i==0 and abs(k)%3==1:
				var w := rng.randf_range(.041,.109)
				var tint := SKY.lerp(TURQUOISE,rng.randf())
				blocks.glow = .806+rng.randf()*.937
				blocks.put(x,spine+above+.013,z,w,.031,w*1.247,tint)
				blocks.glow = 0.
			if i==cuts-1:
				blocks.put(x,spine,z-stride*.481,PITCH+.007,.121,.073,SKY.lerp(PEARL,rng.randf()))
	_shoulders()
	_silver_rays()

func _shoulders() -> void:
	# Two pale shoulder marks curve in from the leading edge.
	for side: float in [-1.,1.]:
		for j in 9:
			var x := .712+.128*j
			var rib := _section(x)
			var t := .46-.041*j
			var z := lerpf(rib.y,rib.z,t)
			var y:=.071*sin(1.622*z)+.089*cos(1.41*x)-.093*x/4.643
			y += rib.w*pow(sin(PI*t),.652)+.061
			blocks.glow = .447
			blocks.put(x*side,y,z,.141,.047,.157,SKY)
			blocks.glow = 0.

func _spine() -> void:
	for j in 9:
		var z := -1.952+j*.148
		var h := .41+.068*sin(1.361*j)
		blocks.put(0,h*.489,z,.267,h,.166,NAVY)
	for j in 7:
		var z := -2.133+j*.138
		blocks.put(0,.372+.052*j,z,.124,.155+.061*j,.168,LAPIS)
		blocks.put(0,.466+.083*j,z,.129,.049,.153,COBALT)
	var a := Vector3(0,.078,-2.057)
	for i in 25:
		var t := (i+1)/25.
		var b := Vector3(.56*t*t,.078+.439*t-.481*sin(t*3.914),-2.057-2.763*t)
		var w := .153-.101*t
		blocks.beam(a,b,w,w,NAVY.lerp(SKY,t*t))
		if i%2==1:
			blocks.glow = .947
			blocks.box(b,Vector3.ONE*(w+.018),TURQUOISE)
			blocks.glow = 0.
		a = b

func _mask() -> void:
	var cube := blocks.frame
	for side: float in [-1.,1.]:
		var eye := Transform3D(Basis(Vector3.UP,.622*side)*Basis(Vector3.RIGHT,-.186),Vector3(.96*side,.179,1.484))
		blocks.frame = eye
		var spin := Basis(Vector3.RIGHT,PI*.5)
		tube(Transform3D(spin,Vector3.ZERO),.287,.353,.179,COBALT,14)
		tube(Transform3D(spin,Vector3.BACK*.087),.264,.214,.129,LAPIS,14)
		blocks.frame = eye*Transform3D(spin,Vector3.ZERO)
		disk(Vector3.UP*.187,.197,.129,NAVY,14)
		disk(Vector3.UP*.227,.176,.121,INK,14)
		blocks.frame = eye
		blocks.glow = .819
		blocks.put(-.06,.079,.294,.087,.088,.046,Color.WHITE)
		blocks.put(.073,-.074,.289,.051,.047,.048,TURQUOISE)
		blocks.glow = 0.
		blocks.frame = cube
		for j in 13:
			var u:=j/12.
			var z:=1.66+.984*u
			var x:=(.617+.246*sin(u*3.619))*side
			var y:=-.176+.502*u*u-.093*sin(PI*u)
			var twist := Basis(Vector3.BACK,-side*(.233+u*.613))
			blocks.put(x,y,z,.289-.163*u,.149-.059*u,.132,PEARL,twist)
			blocks.put(x+.054*side,y+.111,z,.247-.139*u,.142-.047*u,.129,LAPIS,twist)
			blocks.put(x-.049*side,y+.149,z,.171-.074*u,.069,.138,SKY,twist)
		for i in 5:
			for j in 4:
				var x := .417+.113*j
				var z := 1.183-.122*i-.034*j
				var rib := _section(x)
				var t := (rib.y-z)/(rib.y-rib.z)
				var belly := .071*sin(1.622*z)+.089*cos(1.41*x)-.093*x/4.643
				belly -= rib.w*pow(sin(PI*t),.652)*.62+.034
				blocks.put(x*side,belly+.019,z,.139,.077,.039,DEEP,Basis(Vector3.UP,side*.274))
	for i in range(-7,8):
		var x := .087*i
		var curve := x*x*.153
		blocks.put(x,-.002+curve,1.774,.09,.144,.187,COBALT)
		blocks.put(x,-.119+curve,1.816,.09,.099,.141,INK)
		blocks.put(x,-.205+curve,1.772,.09,.093,.236,IVORY)
		blocks.put(x,-.263+curve,1.681,.09,.091,.243,PEARL)

func _shoal(n: int) -> void:
	var school := Voxels.new()
	var nfish := [29,19,13,6][n] as int
	var small := n==3
	for k in nfish:
		var scale := rng.randf_range(.67,1.133) if not small else rng.randf_range(.716,1.143)
		var place := Vector3(rng.randf_range(-.933,.936),rng.randf_range(-.369,.353),rng.randf_range(-2.342,2.397))
		if small:
			place = Vector3(.234*cos(2.38*k),.084*sin(k*3.427),.135*(k-2.5))
		var turn := Basis(Vector3.UP,.178*sin(3.827*k))*Basis(Vector3.RIGHT,.178*cos(k))
		school.frame = Transform3D(turn.scaled(Vector3.ONE*scale),place)
		var scales := GOLD.lerp(Color("ffa32a"),rng.randf()) if n!=2 else SKY
		school.gradient = k*4.608+.48*n
		school.sway = -9. if small else -11.
		school.glow = .346
		school.put(0,0,0,.082,.09,.268,scales)
		school.put(0,-.026,.033,.089,.047,.207,PEARL)
		school.put(0,.038,-.023,.061,.059,.126,scales)
		school.sway -= .139
		school.put(0,0,-.131,.056,.052,.133,OAK)
		for side: float in [-1.,1.]:
			school.sway = -9.708 if small else -11.708
			school.put(0,.043*side,-.216,.036,.069,.102,scales,Basis(Vector3.RIGHT,.614*side))
			school.sway = -9. if small else -11.
			school.put(.04*side,.018,.097,.018,.022,.024,INK)
		if n!=0:
			school.put(0,.001,.054,.091,.117,.054,PEARL)
	fish.append(school.attach(root,"Anthias school",material,false))

func _silver_rays()->void:
	# Pearl-white wing margins sweep back into lines of photophores.
	# The leading band and the membrane travel under the same deformation.
	for s:float in [-1.,1.]:
		for j in range(9,36):
			var x:=j*PITCH
			var rib:=_section(x)
			var d:=rib.y-rib.z
			var u:=(x-1.161)/3.482
			var p:=Vector3(x*s,.0,rib.y)
			p.y=.071*sin(1.622*p.z)+.089*cos(1.41*x)-.093*x/4.643
			var tilt:=Basis(Vector3.UP,atan2(rib.y-_section(x+PITCH).y,PITCH)*s)
			blocks.box(p+Vector3(.0,.013,.019),Vector3(.173,.103,.081),IVORY.lerp(TURQUOISE,u*.527),tilt)
			blocks.box(p-Vector3(.0,.058,.079),Vector3(.163,.089,.194),PEARL,tilt)
			for k in 3:
				var f:=.137+.091*k+.035*cos(u*6.433+.801*k)
				var z:=rib.y-d*f
				var y:=.071*sin(1.622*z)+.089*cos(1.41*x)-.093*x/4.643
				y+=rib.w*pow(sin(PI*f),.652)+.063
				var tint:=TURQUOISE.lerp(SKY,.51+.459*sin(.773*j+k))
				var key:=j%6==0 and k==0
				var radius:=.103 if key else .041+.028*sin(2.21*j+k)
				blocks.glow=1.13 if key else .617
				blocks.box(Vector3(x*s,y,z),Vector3(radius,.046,radius),tint,Basis(Vector3.UP,.79))
				if key:
					blocks.detail().put(x*s,y+.02,z,.034,.067,.237,IVORY)
					blocks.detail().put(x*s,y+.02,z,.221,.074,.031,TURQUOISE)
				blocks.glow=.0
		for k in 9:
			var z:=-1.601+.131*k
			var x:=(.151+.279*sin(PI*k/8.))*s
			var y:=.095*cos(k*.618)
			blocks.put(x,y,z,.481,.157,.174,LAPIS,Basis(Vector3.BACK,.313*s))
			blocks.put(x+.193*s,y+.062,z,.091,.037,.161,SKY)
