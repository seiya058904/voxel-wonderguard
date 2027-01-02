extends RefCounted
## Porcelain body, swept gold antlers and layered feather vanes. The head,
## whiskers and jaw share a neck frame, so the motion still fits at a turn.
const Voxels := preload("res://world/voxels.gd")
const Faces := preload("res://world/faces.gd")
const BLUE := Color("1642a6")
const DEEP := Color("102262")
const SKY := Color("538fff")
const JADE := Color("6affff")
const GOLD := Color("ef9d22")
const LIGHT := Color("ffdf83")
const MILK := Color("fffaff")
const CHINA := Color("b2c7f6")
const TAIL := Vector3(-12.861,-3.866,10.057)
const NAPE := Vector3(7.696,3.741,-9.274)
var v := Voxels.new()
var clay := Faces.new()

func build(host:Node3D)->ShaderMaterial:
	_spine([Vector3(-3.791,.069,-8.697),Vector3(-6.116,.907,-9.241),Vector3(-6.19,2.44,-9.37),
		Vector3(-4.24,3.424,-10.137),Vector3(-2.92,2.168,-11.49),Vector3(.3,1.58,-11.92),
		Vector3(3.861,4.074,-10.91),Vector3(5.71,4.616,-9.39),NAPE],.953,false)
	_spine([TAIL,Vector3(-14.71,-3.22,8.31),Vector3(-15.12,-2.12,5.63),
		Vector3(-13.47,-2.1,3.42),Vector3(-10.2,-1.62,1.64)],.684,true)
	var face:=Basis(Vector3.UP,-.259)*Basis(Vector3.BACK,-.187)*Basis(Vector3.RIGHT,-.399)
	v.frame=Transform3D(face.scaled(Vector3.ONE*1.29),NAPE)
	_head()
	_tassel()
	_talons()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/celadon.gdshader")
	mat.set_shader_parameter("neck",NAPE)
	mat.set_shader_parameter("along",face.x)
	mat.set_shader_parameter("up",face.y)
	mat.set_shader_parameter("across",face.z)
	var shape:=v.attach(host,"Porcelain guardian",mat,false)
	shape.extra_cull_margin=2.186
	var enamel:=clay.attach(host,"Antlers and porcelain",mat)
	enamel.extra_cull_margin=2.186
	enamel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mat

func _spine(points:Array[Vector3],radius:float,tail:bool)->void:
	var prev:=points[0]
	var count:=(points.size()-1)*10
	var normal:=Vector3.UP
	for k in range(1,count+1):
		var i:=floori((k-1)/10.)
		var p:=points[i].cubic_interpolate(points[i+1],points[maxi(i-1,0)],
				points[mini(i+2,points.size()-1)],(k-10*i)/10.)
		var d:=(p-prev).normalized()
		var up:=d.cross(normal).cross(d).normalized()
		if k==1:
			up=d.cross(Vector3.UP).cross(d).normalized()
			if not tail:up=-up
		normal=up
		var z:=d.cross(up)
		# Roll the painted flank forward along the steep part of the coil.
		var roll:=.21*sin(PI*3.46*k/count)+(.0 if tail else .213)
		var r:=radius*lerpf(.39,1.,smoothstep(.0,.68,k/float(count))) if tail else radius
		var w:=prev.distance_to(p)+.073
		v.frame=Transform3D(Basis(d,up,z)*Basis(Vector3.RIGHT,roll),(p+prev)*.5)
		v.put(.0,.0,.0,w+.016,r*1.455,r*1.402,DEEP)
		v.sway=.0
		for s in 16:
			var a:=s*TAU/16.
			var plane:=Basis(Vector3.RIGHT,a)
			var base:=plane*Vector3(.0,r*.891,.0)
			var side:=mini(s,16-s)
			var under:=side>=3
			var color:=MILK.lerp(CHINA,float((s+2*k)%5)*.061) if under else BLUE.lerp(SKY,.096*((s+k)%4))
			v.box(base,Vector3(w+.074,.266*r,.43*r),color,plane)
			if not under:
				# Scutes overlap in the swimming direction like roof tiles.
				var blade:=plane*Basis(Vector3.BACK,-.137)
				var hue:=BLUE.lerp(SKY,.076*((k+2*s)%5))
				var offset:=base+plane*Vector3(-.063,r*.151,.0)
				v.box(offset,Vector3(w+.064,.116*r,.413*r),hue,blade)
				v.detail().box(offset+blade*Vector3(-.423*w,r*.071,.0),Vector3(.066,r*.044,.319*r),SKY,blade)
			if side==2:
				var step:=base+plane*Vector3(.0,.221*r,.132*r*signf(sin(a)))
				v.box(step,Vector3(w+.082,.077*r,.104*r),GOLD if k%5==1 else DEEP,plane)
			if side==4 and not tail:
				_indigo(plane,base,w,r,k,s)
			if s==0:
				v.box(base+Vector3.UP*r*.263,Vector3(w+.043,r*.126,r*.194),GOLD)
				if k%4==2:
					var base2:=base+Vector3.UP*r*.216
					_vane(base2,base2+Vector3(-.294,.39,.036)*r,base2+Vector3(-.818,.558,.0)*r,.143*r,GOLD,LIGHT)
					_vane(base2,base2+Vector3(-.373,.147,.041)*r,base2+Vector3(-.889,.291,.0)*r,.102*r,LIGHT,GOLD)
		prev=p

func _indigo(plane:Basis,base:Vector3,width:float,r:float,k:int,s:int)->void:
	# Alternate a four-petal blue rosette and two curling vine leaves.
	var mark:=base+plane*Vector3(.0,r*.151,.0)
	var x:=minf(width*.88,.241)
	if k%4==0:
		for i in 4:
			var spin:=plane*Basis(Vector3.UP,PI*.5*i+.13)
			v.box(mark+spin*Vector3(.091,.0,.0),Vector3(x*.546,.049,.097),BLUE,spin)
		v.detail().box(mark+plane*Vector3.UP*.017,Vector3(.076,.051,.076),GOLD,plane)
	else:
		var y:=(.16*sin(k*1.571))*signf(sin(s*.39))
		v.box(mark+plane*Vector3(.0,.0,y),Vector3(x*.868,.036,.121),BLUE,plane*Basis(Vector3.UP,.67*cos(k*1.571)))
		for j in 2:
			var axis:=plane*Basis(Vector3.UP,-.537+j*1.183)
			var p:=mark+plane*Vector3((.5-j)*x*.32,.0,-y*.49)
			v.detail().box(p,Vector3(.062,.034,.117),SKY if j else BLUE,axis)

# Tapered hexagonal stroke, with a transported transverse axis. Assign
# colour alpha to articulation. Only the opaque enamel shader reads it.
func _vane(start:Vector3,mid:Vector3,end:Vector3,width:float,first:Color,last:Color,
		joint:=1.,segments:=6,flatten:=.671)->void:
	var rail:=Vector3.BACK
	var prev:=PackedVector3Array()
	for j in segments+1:
		var t:=float(j)/segments
		var a:=start.lerp(mid,t)
		var b:=mid.lerp(end,t)
		var p:=a.lerp(b,t)
		var axis:=(b-a).normalized()
		if absf(axis.dot(rail))>.992:rail=Vector3.UP
		var vertical:=rail.cross(axis).normalized()
		rail=axis.cross(vertical).normalized()
		var r:=width*(1.-pow(t,1.696))+.006
		var ring:=PackedVector3Array()
		for k in 6:
			var phi:=k*TAU/6.
			ring.append(v.frame*(p+r*(vertical*cos(phi)+rail*flatten*sin(phi))))
		var color:=first.lerp(last,t).srgb_to_linear()
		color.a=joint
		for k in 6:
			var n:=(k+1)%6
			if j==0:
				clay.triangle(v.frame*p,ring[k],ring[n],color)
			else:
				clay.quad(prev[k],ring[k],ring[n],prev[n],color,.077)
				if j==segments:clay.triangle(v.frame*p,ring[n],ring[k],color)
		prev=ring

func _tassel()->void:
	v.frame=Transform3D(Basis(Vector3.UP,-.247)*Basis(Vector3.BACK,-.251)*Basis(Vector3.RIGHT,-.419),TAIL)
	for j in range(-5,6):
		var f:=absf(j)/5.
		var p:=Vector3(-.917,.073*j,.0)
		var end:=Vector3(3.952-1.941*f+.37*sin(4.81*j),.304*j-.51+.34*f,.114*j+.67)
		var mid:=Vector3(1.38,.269*j-.494,.46*f+.37)
		_vane(p,mid,end,.381-.157*f,CHINA if j<1 else BLUE,MILK if j<2 else SKY,1.,10)
		_vane(p+Vector3.BACK*.121,mid+Vector3.BACK*.176,end+Vector3.BACK*.014,.143-.056*f,MILK,MILK)
	_vane(Vector3(-.87,.16,.161),Vector3(1.19,.707,.311),Vector3(3.41,.291,.492),.127,GOLD,LIGHT,1.,10)
	_vane(Vector3(.31,.317,.27),Vector3(2.171,.107,.41),Vector3(2.646,1.011,.4),.079,GOLD,LIGHT,1.,9)

func _talons()->void:
	# One paw steps out from behind the moon and rests near the waterfall.
	v.frame=Transform3D(Basis(Vector3.UP,-.37)*Basis(Vector3.BACK,-.731),Vector3(4.897,3.991,-9.841))
	_vane(Vector3.ZERO,Vector3(-.531,-1.517,.481),Vector3(1.417,-.973,.91),.514,BLUE,SKY)
	_vane(Vector3(-.19,-.857,.447),Vector3(.31,-.611,.763),Vector3(1.363,-.629,.93),.316,MILK,CHINA)
	for j in 4:
		var p:=Vector3(.868,-.694+.133*j,.611+j*.179)
		_vane(p,Vector3(1.531,-.469+.18*j,.569+j*.261),p+Vector3(.871,-.396,.116),.187,MILK,CHINA)
		_vane(p+Vector3(.697,-.207,.084),p+Vector3(.921,-.429,.077),p+Vector3(.746,-.721,.089),.097,LIGHT,GOLD)

func _head()->void:
	# A stepped porcelain mask narrows between brow, muzzle and nose.
	for j in 10:
		var f:=j/9.
		var r:=sqrt(maxf(.0,1.-pow((f-.421)*1.48,2.)))
		var pos:=Vector3(-.516+1.781*f,.019+.073*sin(f*PI),.0)
		var w:=1.537*r-.277*f
		v.box(pos,Vector3(.243,1.184*r,w),BLUE)
		v.box(pos+Vector3(0,-.137,0),Vector3(.249,.746*r,w+.113),CHINA)
		v.box(pos+Vector3(0,.407*r,0),Vector3(.237,.449*r,.91*r),SKY)
	for j in 8:
		var f:=j/7.
		var p:=Vector3(.83+.201*j,.062-.089*sin(f*PI),.0)
		var w:=1.133-.236*sin(f*PI)
		var b:=Basis(Vector3.BACK,.231*(2.*f-1.))
		v.box(p,Vector3(.27,.399-.093*sin(f*PI),w),CHINA,b)
		v.box(p+Vector3.UP*.127,Vector3(.26,.251,w-.089),MILK,b)
		v.box(p+Vector3.DOWN*.197,Vector3(.261,.074,w-.016),DEEP,b)
		v.box(p+Vector3.DOWN*.261,Vector3(.267,.069,w-.127),Color("b82a2a"),b)
	# The mandible, lip, tongue, chin and lower teeth share one joint.
	v.sway=.5
	v.put(1.537,-.693,.0,1.71,.233,.836,CHINA,Basis(Vector3.BACK,-.113))
	v.put(1.477,-.583,.0,1.677,.127,.819,Color("c12d2a"),Basis(Vector3.BACK,-.109))
	v.put(2.213,-.754,.0,.464,.246,.719,MILK,Basis(Vector3.BACK,.28))
	v.put(2.283,-.614,.0,.271,.154,.657,Color("ee5260"))
	v.put(1.31,-.468,.0,1.017,.153,.381,Color("e24a66"),Basis(Vector3.BACK,-.196))
	v.sway=.0
	v.put(.831,-.361,.0,.471,.436,.791,Color("7c1524"))
	v.put(2.317,.156,.0,.416,.343,.911,CHINA)
	v.put(2.449,.174,.0,.261,.163,.693,MILK)
	for s:float in [-1.,1.]:
		var dir:=Vector3(1.,1.,s)
		for i in 7:
			var a:=dir*Vector3(1.063+.199*i,-.237-.073*sin(.531*i),.423+.043*cos(.914*i))
			var len:=.293 if i==5 or i==0 else .133+.031*cos(i)
			_vane(a,a+Vector3(.013,-len*.671,.0),a+Vector3(-.092,-len,.0),.083,MILK,LIGHT,1.,3,.914)
			var p:=a+Vector3(-.087,-.274-.031*i,-.061*s)
			_vane(p,p+Vector3(-.049,.117,.0),p+Vector3(-.076,.209 if i==5 else .141,.0),.057,MILK,MILK,.5,3,.92)
		v.sway=.5
		v.put(1.417,-.646,.421*s,1.66,.071,.061,GOLD,Basis(Vector3.BACK,-.106))
		v.sway=.0
		v.put(2.382,.297,.319*s,.291,.123,.217,CHINA,Basis(Vector3.BACK,.26))
		v.put(2.411,.364,.337*s,.188,.063,.146,DEEP,Basis(Vector3.BACK,.26))
		v.put(2.289,.199,.482*s,.244,.144,.091,DEEP,Basis(Vector3.BACK,.41))
		for i in 4:
			var p:=dir*Vector3(1.124+.219*i,.253-.047*i,.423)
			v.box(p,Vector3(.171,.069,.169),BLUE if i<3 else SKY,Basis(Vector3.BACK,-.274))
			v.detail().box(p+Vector3(.041,-.199,.087*s),Vector3(.063,.073,.059),BLUE,Basis(Vector3.BACK,.784))
		_eye(dir)
		# The coat splits into several distinct groups of swept cheek plumes.
		for i in 9:
			var u:=i/8.
			var root:=dir*Vector3(.514,.571-.132*i,.67+.067*sin(i*2.11))
			var bend:=dir*Vector3(-.413,.654-.211*i,.981+.093*sin(i*.813))
			var tip:=dir*Vector3(-1.237-1.11*sin(PI*u)-.247*cos(i*2.17),1.612-.33*i,1.067+.341*sin(i*1.07))
			_vane(root,bend,tip,.29-.049*cos(4.*i),BLUE if i%3 else CHINA,SKY if i%3 else MILK)
			var offset:=dir*Vector3(.037,.063,.15)
			_vane(root+offset,bend+offset*1.36,tip+offset*.41,.141,MILK,CHINA if i%3==1 else MILK)
		_vane(dir*Vector3(1.17,-.091,.557),dir*Vector3(.122,-.369,1.164),dir*Vector3(-1.663,-.387,1.396),.233,MILK,MILK)
		_vane(dir*Vector3(1.123,-.047,.629),dir*Vector3(.116,-.196,1.061),dir*Vector3(-1.061,-.046,1.306),.079,GOLD,LIGHT)
		for i in 4:
			var p:=dir*Vector3(2.266-.129*i,-.749,.16+.065*i)
			_vane(p,p+dir*Vector3(-.229,-.616,.074),p+dir*Vector3(-.734-.161*i,-.43-.046*i,.321),.131,CHINA,MILK,.5)
		_horn(dir)
		_whisker(dir)
	for i in 4:
		var p:=Vector3(.981-.37*i,.537+.101*i,.0)
		_vane(p,p+Vector3(-.352,.116,.0),p+Vector3(-.576-.221*i,.341+.176*i,.0),.199,SKY,MILK)
	v.box(Vector3(.977,.56,.0),Vector3(.271,.204,.411),GOLD,Basis(Vector3.BACK,.785))
	v.glow=1.841
	v.box(Vector3(1.06,.627,.0),Vector3(.164,.177,.26),JADE,Basis(Vector3.BACK,.785))
	v.glow=.0

func _eye(dir:Vector3)->void:
	var s:=dir.z
	for i in 9:
		var f:=i/8.
		var p:=dir*Vector3(.461+.674*f,.36-.261*f,.851+.041*sin(f*PI))
		var h:=.07+.361*sin(f*PI)
		var tilt:=Basis(Vector3.BACK,-.379)
		v.box(p,Vector3(.146,h+.169,.187),DEEP,tilt)
		v.sway=.65
		v.glow=1.107
		v.box(p+Vector3.BACK*.101*s,Vector3(.114,h*.857,.113),SKY if i<4 else JADE,tilt)
		v.glow=.0
		v.sway=.0
	v.sway=.65
	v.box(Vector3(.867,.207,1.051*s),Vector3(.136,.277,.067),DEEP,Basis(Vector3.BACK,-.13))
	v.glow=2.19
	v.put(.904,.269,1.091*s,.083,.092,.04,Color.WHITE)
	v.glow=.0
	v.sway=.0
	_vane(dir*Vector3(1.223,.261,.946),dir*Vector3(.644,.691,1.193),dir*Vector3(-.447,.919,1.246),.161,GOLD,LIGHT)
	_vane(dir*Vector3(1.211,.417,.811),dir*Vector3(.671,.879,1.217),dir*Vector3(-.916,1.127,1.131),.213,MILK,MILK)
	_vane(dir*Vector3(.59,.623,1.037),dir*Vector3(.129,.916,1.117),dir*Vector3(-.376,1.394,1.066),.123,MILK,LIGHT)
	_vane(dir*Vector3(1.123,-.019,.831),dir*Vector3(.443,-.133,1.073),dir*Vector3(-.712,.487,1.136),.116,BLUE,SKY)

func _horn(dir:Vector3)->void:
	var base:=dir*Vector3(.189,.594,.411)
	var fork:=dir*Vector3(-.717,1.468,.879)
	_vane(base,dir*Vector3(-.394,1.63,.71),dir*Vector3(-2.174,1.972,1.086),.214,GOLD,LIGHT,1.,10,.9)
	_vane(fork,dir*Vector3(-.557,1.814,1.021),dir*Vector3(-.947,2.474,1.09),.113,GOLD,LIGHT)
	_vane(dir*Vector3(-1.254,1.666,1.038),dir*Vector3(-1.101,2.016,1.039),dir*Vector3(-1.687,2.371,1.131),.099,GOLD,LIGHT)
	_vane(dir*Vector3(-1.673,1.864,1.048),dir*Vector3(-2.387,1.766,1.147),dir*Vector3(-2.67,2.227,1.321),.081,GOLD,LIGHT)
	for j in 4:
		var at:=base+dir*Vector3(-.119*j,.149*j,.068*j)
		v.box(at,Vector3(.371-.027*j,.134,.391-.026*j),LIGHT if j%2==1 else GOLD,Basis(Vector3.BACK,.673))

func _whisker(dir:Vector3)->void:
	var prev:=dir*Vector3(2.214,.026,.423)
	for j in range(1,47):
		var t:=j/46.
		var p:=Vector3(2.214+1.724*sin(t*3.233)+.361*sin(t*10.237),
			.026+1.861*t-.497*sin(t*5.43),.423+1.47*t)*dir
		v.sway=.061+t*.348
		v.glow=.417
		v.beam(prev-(p-prev)*.117,p,.079-.039*t,.077-.039*t,LIGHT)
		prev=p
	v.sway=.0
	v.glow=.0
