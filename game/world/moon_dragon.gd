extends RefCounted
## A porcelain dragon threads behind the open gate. The tail reappears
## below the garden wall. Thin accents share the motion of their vertebra.
const Voxels = preload("res://world/voxels.gd")
const BLUE := Color("2351c5")
const DEEP := Color("121f65")
const SKY := Color("589cff")
const JADE := Color("64fbff")
const GOLD := Color("ffad2e")
const LIGHT := Color("ffdf83")
const MILK := Color("fff9ff")
const CHINA := Color("b1d7ff")
const TAIL := Vector3(-12.72,-3.68,9.23)
var v := Voxels.new()

func build(host: Node3D) -> ShaderMaterial:
	_spine([Vector3(-3.41,.28,-8.34),Vector3(-5.92,.84,-9.13),Vector3(-6.1,2.44,-9.47),
		Vector3(-4.24,3.61,-9.92),Vector3(-2.92,2.29,-11.49),Vector3(.3,1.61,-11.86),
		Vector3(3.86,4.48,-10.73),Vector3(5.75,4.38,-9.26),Vector3(7.98,3.53,-8.89)],.914)
	_spine([TAIL,Vector3(-14.71,-3.22,8.31),Vector3(-15.12,-2.12,5.63),
		Vector3(-13.47,-2.1,3.42),Vector3(-10.2,-1.62,1.64)],.62,true)
	# Roll the near cheek and brow toward the elevated camera.
	var head := Basis(Vector3.UP,-.28)*Basis(Vector3.BACK,-.197)*Basis(Vector3.RIGHT,-.563)
	v.frame = Transform3D(head.scaled(Vector3.ONE*1.30),Vector3(7.84,3.54,-8.92))
	_head()
	v.frame = Transform3D(Basis(Vector3.UP,-.45)*Basis(Vector3.BACK,-.27)*Basis(Vector3.RIGHT,-.63),TAIL)
	for j in range(-3,4):
		var f := absf(j)/3.
		_plume(Vector3(-.93,j*.023,0),Vector3(3.11-1.21*f,j*.43-.19,.19*j),.36-.061*f,MILK if j<0 else BLUE)
	_plume(Vector3(-.57,.13,.16),Vector3(2.12,.11,.41),.109,GOLD)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/lotus_petal.gdshader")
	mat.set_shader_parameter("dragon",true)
	var shape := v.attach(host,"Porcelain guardian",mat,false)
	shape.extra_cull_margin = .81
	return mat

func _spine(points: Array[Vector3], radius: float, tail := false) -> void:
	var prev := points[0]
	var count := (points.size()-1)*9
	for k in range(1,count+1):
		var i := floori((k-1)/9.)
		var p := points[i].cubic_interpolate(points[i+1],points[maxi(i-1,0)],
			points[mini(i+2,points.size()-1)],(k-9*i)/9.)
		var d := (p-prev).normalized()
		var up := d.cross(Vector3.UP).cross(d).normalized()
		var z := d.cross(up)
		var r := radius*(lerpf(.31,1.,smoothstep(0.,.71,float(k)/count)) if tail else 1.)
		var w := prev.distance_to(p)+.067
		v.frame = Transform3D(Basis(d,up,z),(p+prev)*.5)
		v.put(0,0,0,w,r*1.63,r*1.61,DEEP)
		for s in 12:
			var a := s*TAU/12.
			var plane := Basis(Vector3.RIGHT,a)
			var base := plane*Vector3(0,r*.91,0)
			var color := MILK.lerp(CHINA,float((s+2*k)%5)*.088) if s in [2,3,4,5,6,7,8,9,10] else BLUE.lerp(SKY,.121*((s+k)%4))
			v.box(base,Vector3(w+.031,.235*r,.567*r),color,plane)
			if s in [3,9]:
				v.detail().box(base+plane*Vector3(0,r*.129,0),Vector3(w*.72,.066,r*.29),BLUE,plane*Basis(Vector3.UP,k*.82))
			elif s==0:
				v.box(base+Vector3.UP*r*.13,Vector3(w+.044,r*.211,r*.27),GOLD)
				if k%3==0:
					v.beam(base,base+Vector3(-.51,.53,.0)*r,.17,.14,LIGHT)
			elif s==2 or s==10:
				v.detail().box(base+plane*Vector3(0,r*.123,0),Vector3(w*.57,.06,r*.32),BLUE,plane*Basis(Vector3.UP,sin(k*.68)))
		prev = p

func _plume(start: Vector3, end: Vector3, width: float, tint: Color) -> void:
	var prev := start
	for j in range(1,6):
		var t := j*.2
		var p := start.lerp(end,t)+Vector3(0,-sin(PI*t)*width,.0)
		var thick := width*(1.18-.94*t*t)
		v.beam(prev-(p-prev)*.14,p,thick,thick*1.24,tint)
		prev = p

func _head() -> void:
	v.put(.19,0,0,1.79,1.23,1.36,BLUE)
	v.put(.47,-.18,0,1.72,.82,1.49,CHINA)
	v.put(.38,.58,0,1.18,.37,1.21,SKY)
	# Upper jaw and open vermilion mouth, lower jaw pitched down.
	v.put(1.36,.013,0,1.87,.457,.98,CHINA)
	v.put(1.367,.123,0,1.866,.291,.993,MILK)
	v.put(1.86,-.226,0,.925,.066,.981,DEEP)
	v.glow=.33
	v.put(1.5,-.371,0,1.36,.295,.657,Color("c82527"))
	v.glow=0.
	v.put(1.569,-.728,0,1.69,.233,.823,CHINA,Basis(Vector3.BACK,-.126))
	v.put(1.45,-.59,0,1.61,.117,.796,Color("ef5363"),Basis(Vector3.BACK,-.126))
	v.put(2.19,.092,0,.62,.41,.991,MILK)
	v.put(1.16,.241,0,1.17,.246,.66,CHINA,Basis(Vector3.BACK,-.23))
	for s: float in [-1.,1.]:
		var k := Vector3(1,1,s)
		for i in 6:
			var u := Vector3(1.068+.211*i,-.357,.401*s)
			v.box(u,Vector3(.129,.317 if i==5 else .179,.106),MILK,Basis(Vector3.BACK,-.31))
		v.beam(k*Vector3(.957,.412,.412),k*Vector3(1.81,.19,.441),.134,.122,BLUE)
		v.put(2.38,.291,.324*s,.199,.09,.179,DEEP)
		v.put(2.26,.201,.488*s,.221,.137,.097,DEEP,Basis(Vector3.BACK,.34))
		v.put(.848,.185,.836*s,.741,.386,.181,DEEP,Basis(Vector3.BACK,-.29))
		v.glow=1.38
		v.put(.867,.197,.957*s,.491,.241,.108,JADE,Basis(Vector3.BACK,-.29))
		v.glow=0.
		v.put(.894,.206,1.024*s,.141,.184,.048,DEEP)
		v.beam(k*Vector3(1.237,.311,.987),k*Vector3(.317,.697,1.031),.219,.198,MILK)
		_plume(k*Vector3(.731,.552,.997),k*Vector3(-.14,1.037,1.14),.146,LIGHT)
		_plume(k*Vector3(.276,.155,.924),k*Vector3(-1.52,.367,1.311),.223,CHINA)
		v.beam(k*Vector3(1.177,-.047,.811),k*Vector3(.312,-.274,.914),.117,.119,GOLD)
		# Branching antlers, mane and lacquered streaming tendrils.
		v.beam(k*Vector3(.239,.564,.44),k*Vector3(-.42,1.34,.776),.243,.21,GOLD)
		_plume(k*Vector3(-.42,1.29,.776),k*Vector3(-1.46,1.866,.979),.202,GOLD)
		_plume(k*Vector3(-.42,1.29,.776),k*Vector3(-.522,2.03,.749),.133,LIGHT)
		_plume(k*Vector3(-.87,1.457,.853),k*Vector3(-1.16,1.937,1.),.123,LIGHT)
		for i in 6:
			var a := Vector3(.433,.51-.179*i,.696)*k
			_plume(a,Vector3(-1.64-.61*sin(i*.82),1.31-.444*i,.96+.29*sin(i*1.8))*k,.318,MILK if i%3!=1 else BLUE)
		_plume(k*Vector3(1.48,-.076,.51),k*Vector3(-.49,-.924,.918),.177,MILK)
		_plume(k*Vector3(1.78,-.81,.28),k*Vector3(.58,-1.31,.57),.216,CHINA)
		var a := Vector3(2.24,.036,.433)*k
		for i in range(1,26):
			var t := i*.04
			var b := Vector3(2.24+1.57*sin(t*2.963),.036+1.19*t-.67*sin(t*5.43),.433+1.361*t)*k
			v.beam(a,b,.067,.067,LIGHT)
			a=b
