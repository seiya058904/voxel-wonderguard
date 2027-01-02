extends "res://world/atelier.gd"
## Ice cliffs and the offshore winter festival, seen through the two
## beacons. The blocks stop at the shore of the original playing surface.
const SNOW := Color("f5f6ff")
const SNOW_SHADOW := Color("c2d1ee")
const SPRUCE := Color("513031")
const TIMBER := Color("915237")
const TAR := Color("332433")
const BRICK := Color("ae1e24")
const CINNABAR := Color("e63420")
const MARINE := Color("273356")
const WINDOWS := Color("ffc043")

const SEAFOAM:=Color("4be5f5")
const FROST:=Color("91dff9")
const TWILIGHT:=Color("1a4f9c")
const FRESNEL:=Vector3(-15.648,2.856,-4.611)
const CHAPEL:=Vector3(8.392,.914,-9.856)
const FISHERY:=Vector3(-16.649,-.18,3.149)
var _watch:Node3D
var _bells:Array[Node3D]=[]
var _retreat:Node3D
var _flukes:Node3D
var _swirl:ShaderMaterial
var _lead:ShaderMaterial
var _herring_school:Node3D

func _fjord(beacon:Material)->void:
	_swirl=ShaderMaterial.new()
	_swirl.shader=preload("res://world/blue_ice.gdshader")
	_lead=ShaderMaterial.new()
	_lead.shader=preload("res://world/firn.gdshader")
	_glacial_wall()
	_watchtower(beacon)
	_festival_shrine()
	_whale_sledge()
	_herring()

func _glacial_wall()->void:
	var prev:=blocks
	blocks=Voxels.new()
	for i in 58:
		var u:=i/57.
		var theta:=u*1.351+.187
		var x:=-5.123-13.124*cos(theta)
		var z:=-4.922-9.273*sin(theta)
		var run:=.471+.436*cos(u*9.51)
		var rim:=.438*sin(39.013*u)+.311*sin(113.*u)
		var h:=.563+4.641*pow(1.-u,.641)+rim+.387*sin(18.*u)
		for j in 3:
			var edge:=Vector3(x+(1.-j)*1.16*cos(theta),h-2.001+j*1.037,z+(1.-j)*.912*sin(theta))
			var r:=.612+.163*cos(1.731*i+.947*j)
			_berg(edge,r,1.417,run+.71*j)
			var branch:=edge+Vector3(.331*cos(theta),-.493+.416*cos(i*2.472+j),.673*sin(theta))
			_berg(branch,.309,.394,theta)
			if j==1 and i%4==0:
				for k in 3:
					var crystal:=edge+Vector3(.227*(k-1),.021,.251)
					var axis:=Basis(Vector3.BACK,(k-1)*.231)
					var w:=.219 if k==1 else .147
					var length:=.797+.391*cos(2.137*i+k)
					blocks.glow=1.032
					blocks.box(crystal+axis*Vector3.UP*length*.44,Vector3(w,length,w),SEAFOAM,axis)
					blocks.box(crystal+axis*Vector3.UP*length*.941,Vector3(w*.68,.191,w*.677),FROST,axis)
					blocks.glow=.0
	for side:float in [-1.,1.]:
		for i in 31:
			var u:=i/30.
			var x:=side*(1.79+u*18.916)
			var z:=-17.767+u*4.813+.932*sin(u*5.148)+.261*cos(i*8.173)
			var h:=-.631+u*2.543+.447*sin(u*7.431)+.46*cos(21.38*u)+.413*sin(i*3.71)
			_berg(Vector3(x,h,z),.837,1.197,u*.257)
			for j in 3:
				var edge:=Vector3(x+.291*cos(j*2.72+i),h-.197-.391*j+.161*sin(i*2.48+j),z+.439*(j+1))
				_berg(edge,.599+.117*sin(j),.833,u*.467)
	for i in 16:
		var theta:=TAU*i/16.
		var p:=FRESNEL+Vector3(1.327*cos(theta),-.07,1.279*sin(theta))
		_berg(p,.693,.838,cos(theta)*.41)
	for p:Vector3 in [FRESNEL,CHAPEL,FISHERY]:
		blocks.frame=framing(p,.0)
		disk(Vector3.DOWN*1.576,1.661,2.797,TWILIGHT,16)
		disk(Vector3.DOWN*.113,1.786,.231,SNOW,16)
		blocks.frame=Transform3D.IDENTITY
		for j in 21:
			var theta:=TAU*j/21
			var point:=p+Vector3(1.694*cos(theta),-.137-.259*cos(j*7.81),1.694*sin(theta))
			_berg(point,.57,.677,.421*cos(theta))
	var ice:=blocks.attach(root,"Stratified blue ice",_swirl)
	ice.extra_cull_margin=.66
	blocks=prev
	for i in 23:
		var u:=i/22.
		var x:=-6.321-11.993*cos(.19+u*1.214)
		var z:=-5.047-9.481*sin(.19+u*1.214)
		var h:=.721+4.202*pow(1.-u,.719)-.112+.176*sin(23.*u)
		if i%2 or i%3==0:_spruce(Vector3(x,h-.513,z),.683+.21*cos(i))
	for k in 11:
		var p:=Vector3(16.261+sin(2.73*k),.0,-7.6+.472*k)
		_berg(p,.632,.704,.31)
		_spruce(p,.732+.217*cos(1.603*k))

func _berg(p:Vector3,w:float,d:float,angle:float)->void:
	var h:=maxf(.461,p.y-Layout.SEA+.39)
	var spin:=Basis(Vector3.UP,angle)
	var tone:=TWILIGHT.lerp(Color("499ed9"),.529+.467*cos(p.x*2.773-p.z*4.113))
	blocks.box(p-Vector3.UP*h*.5,Vector3(w,h,d),tone,spin)
	blocks.box(p-Vector3.UP*.096,Vector3(w+.056,.221,d+.058),SNOW_SHADOW.lerp(SNOW,.447+.41*cos(p.z*3.16)),spin)
	blocks.detail().box(p+spin*Vector3(.071,-.233,d*.211),Vector3(w*.69,.317,d*.531),FROST,spin)
	var length:=minf(.791+.497*sin(5.743*p.x),h*.79)
	blocks.detail().box(p+spin*Vector3(.132,-.137-length*.478,d*.501),Vector3(.073,length,.139),FROST,spin)

func _spruce(p:Vector3,r:float)->void:
	blocks.frame=framing(p,p.x*.07,r)
	blocks.put(.0,.447,.0,.179,1.386,.171,SPRUCE)
	for j in 6:
		var h:=.611+.289*j
		var s:=.49-.073*j
		for i in 5:
			var axis:=Basis(Vector3.UP,TAU*i/5.+.79*j)
			var twig:=axis*Vector3(.0,h,s*.634)
			blocks.sway=.017+j*.006
			blocks.box(twig,Vector3(s*.786,.251,s*1.034),Color("113452"),axis)
			blocks.box(twig+Vector3.UP*.141,Vector3(s*.806,.097,s*1.047),SNOW,axis)
	blocks.sway=.0
	blocks.put(.0,2.211,.0,.121,.264,.133,SNOW)
	blocks.frame=Transform3D.IDENTITY

func _watchtower(beam_mat:Material)->void:
	blocks.frame=framing(FRESNEL,.29)
	disk(Vector3.UP*.21,1.047,.454,MARINE,12)
	disk(Vector3.UP*.474,.917,.196,TAR,12)
	for i in 11:
		var y:=.693+i*.18
		var r:=.843-.0247*i
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*y),r,.188,.181,SNOW if i%4 else SNOW_SHADOW,12)
		if i%3==2:
			var rot:=Basis(Vector3.UP,i*.696)
			var window:=rot*Vector3(.0,y,r+.071)
			blocks.box(window,Vector3(.267,.41,.119),TIMBER,rot)
			blocks.glow=2.793
			blocks.box(window+rot.z*.057,Vector3(.137,.291,.083),LAMP,rot)
			blocks.glow=.0
	disk(Vector3.UP*2.551,.748,.187,SPRUCE)
	disk(Vector3.UP*2.668,1.051,.117,BRICK,16)
	disk(Vector3.UP*2.726,1.116,.077,SNOW,16)
	for i in 12:
		var a:=Basis(Vector3.UP,i*PI/6.)
		blocks.box(a*Vector3(.0,2.913,1.021),Vector3(.064,.413,.063),SPRUCE,a)
		blocks.box(a*Vector3(.0,3.167,.656),Vector3(.057,.888,.063),GOLD,a)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*3.076),1.069,.071,.084,TIMBER)
	for j in 6:
		var r:=.884-.147*j
		disk(Vector3.UP*(3.664+.103*j),r,.114,SPRUCE if j%2 else TIMBER)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*(3.731+.103*j)),r,.067,.114,SNOW)
	blocks.put(.0,4.324,.0,.098,.677,.098,SPRUCE)
	blocks.put(.0,4.676,.0,.191,.216,.193,GOLD,Basis(Vector3.BACK,.78))
	blocks.glow=4.096
	disk(Vector3.UP*3.186,.467,.639,WINDOWS)
	blocks.glow=.0
	for s:float in [-1.,1.]:
		blocks.put(.314*s,.939,.866,.089,.761,.119,OAK)
		blocks.beam(Vector3(.417*s,1.277,.821),Vector3(.0,1.617,.886),.114,.116,TIMBER)
	blocks.put(.0,.951,.798,.641,.893,.151,TAR)
	blocks.put(.0,.951,.917,.467,.671,.088,WOOD)
	blocks.put(.16,.971,.977,.07,.077,.059,GOLD)
	for j in 5:
		blocks.put(.0,.461-j*.09,.987+.161*j,.944,.129,.217,MARINE)
		blocks.put(.0,.51-j*.09,1.017+.161*j,.957,.043,.241,SNOW)
	blocks.frame=Transform3D.IDENTITY
	_watch=Node3D.new()
	_watch.name="West lantern"
	_watch.position=FRESNEL+Vector3.UP*3.164
	root.add_child(_watch)
	var shaft:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	shaft.mesh=box
	shaft.scale=Vector3(3.171,2.422,10.729)
	shaft.position=Vector3(.0,.0,5.489)
	shaft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaft.material_override=beam_mat
	_watch.add_child(shaft)
	accent(_watch.position,3.041,4.19,WINDOWS,1)

func _festival_shrine()->void:
	var porch:=framing(CHAPEL,-.352)
	blocks.frame=porch
	for i in 4:
		var w:=2.441-.236*i
		blocks.put(.0,.093+.183*i,.0,w,.211,w,MARINE if i%2 else SNOW_SHADOW)
		blocks.put(.0,.189+.183*i,.0,w+.134,.056,w+.138,SNOW)
	for j in 8:
		blocks.put(.0,.679-.086*j,.926+.134*j,.977,.111,.23,BRICK if j%2 else SPRUCE)
		blocks.put(.0,.749-.086*j,.939+.134*j,.973,.067,.237,SNOW)
	blocks.glow=1.536
	blocks.put(.0,1.319,.0,.613,1.167,.617,WINDOWS)
	blocks.glow=.0
	for i in 4:
		var axis:=Basis(Vector3.UP,PI*.5*i)
		blocks.frame=porch*Transform3D(axis,Vector3.ZERO)
		blocks.put(.654,1.451,.654,.147,1.483,.149,BRICK)
		blocks.put(.667,1.882,.672,.241,.153,.243,GOLD)
		blocks.put(.0,1.817,.631,1.386,.149,.11,CINNABAR)
		blocks.put(.0,.861,.674,1.334,.087,.114,SPRUCE)
		if i!=0:
			blocks.put(.0,1.14,.667,1.347,.091,.131,CINNABAR)
			for j in 7:
				blocks.put(.163*j-.493,.993,.66,.056,.34,.081,BRICK)
		for j in 4:
			blocks.put(-.27+.18*j,1.334,.317,.036,1.218,.031,BRICK)
		for roof in 2:
			var w:=1.252-.338*roof
			for j in range(-7,8):
				var u:=j/7.
				var h:=2.006+.697*roof+.273*u*u
				var length:=(1.31-absf(u))*w
				var col:=Color("173148") if j%2 else Color("13596e")
				var angle:=.377-.721*pow(absf(u),3)
				var rot:=Basis(Vector3.RIGHT,angle)
				blocks.box(Vector3(w*u,h+.071,w-length*.491),Vector3(.148*w,.131,length),col,rot)
				blocks.box(Vector3(w*u,h+.167,w-length*.477),Vector3(.156*w,.082,length+.047),SNOW,rot)
				blocks.box(Vector3(w*u,h-.027,w),Vector3(.152*w,.091,.156),GOLD)
				if j==7:
					blocks.put(w,h+.174,w,.118,.337,.117,GOLD)
		var frame:=porch*Transform3D(axis,Vector3(.842,2.13,.842))
		var lit:=Voxels.new()
		lit.put(.0,-.178,.0,.032,.374,.032,GOLD)
		lit.put(.0,-.474,.0,.291,.391,.287,BRICK)
		lit.glow=2.821
		lit.put(.0,-.486,.0,.306,.217,.306,WINDOWS)
		lit.glow=.0
		lit.put(.0,-.749,.0,.046,.217,.051,GOLD)
		var lantern_body:=lit.attach(root,"Festival lantern",material)
		lantern_body.transform=frame
		_bells.append(lantern_body)
	blocks.frame=porch
	blocks.put(.0,2.441,.0,1.198,.676,1.198,BRICK)
	blocks.put(.0,3.,.0,.141,1.533,.139,SPRUCE)
	blocks.put(.0,3.386,.0,.484,.171,.491,GOLD)
	blocks.put(.0,3.687,.0,.215,.211,.244,GOLD,Basis(Vector3.BACK,.785))
	blocks.frame=Transform3D.IDENTITY
	accent(CHAPEL+Vector3(.0,1.373,.412),1.648,2.296,WINDOWS,1)

func _whale_sledge()->void:
	# A carved orca rocks on runners on the festival pier, driven by an
	# eccentric beneath the ice. The balancing tail hangs on a second pin.
	var prev:=blocks
	var p:=Vector3(16.573,.501,3.597)
	blocks.frame=framing(p,.493)
	for s:float in [-1.,1.]:
		blocks.put(.0,-.183,.416*s,2.171,.146,.143,WOOD)
		blocks.put(.0,.043,.376*s,.163,.417,.151,BRASS)
		blocks.put(.0,.184,.414*s,.226,.226,.111,GOLD,Basis(Vector3.BACK,.784))
	blocks.frame=Transform3D.IDENTITY
	blocks=Voxels.new()
	for i in 16:
		var x:=-1.261+i*.161
		var r:=.478*sqrt(maxf(.0,1.-pow((x+.281)/1.102,2.))) if i<11 else .321-.036*(i-11)
		var y:=.411+.337*smoothstep(.061,1.21,x)
		var tone:=Color("102441") if i%3 else Color("162547")
		blocks.put(x,y,.0,.164,r*1.472,r*1.579,tone)
		blocks.put(x,y+.128*r,.0,.166,r*1.731,r*1.053,tone)
		blocks.put(x,y-.611*r,.0,.166,r*.617,r*1.196,SNOW)
	for s:float in [-1.,1.]:
		blocks.put(-.744,.614,.344*s,.276,.111,.069,SNOW,Basis(Vector3.BACK,.217))
		blocks.put(-.907,.437,.321*s,.097,.091,.127,TAR)
		blocks.put(-.946,.464,.381*s,.036,.029,.024,SNOW)
		blocks.beam(Vector3(-.361,.376,.317*s),Vector3(.086,.137,.744*s),.163,.083,MARINE)
		blocks.put(.263,.306,.463*s,.203,.206,.139,GOLD,Basis(Vector3.BACK,.783))
	for i in 6:
		blocks.put(.081+.041*i,.853+.076*i,.0,.317-.048*i,.101,.09,MARINE)
	blocks.put(.513,1.177,.0,.061,1.971,.071,GOLD)
	for j in 9:
		blocks.sway=.014*j
		blocks.put(.613+.086*j,1.916,.119*sin(j*.41),.118,.369,.091,TWILIGHT)
	blocks.sway=.0
	blocks.beam(Vector3(-.641,.714,.0),Vector3(-.641,1.013,.0),.121,.134,GOLD)
	blocks.put(-.871,1.063,.0,1.426,.096,.137,TIMBER)
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(-1.043,1.081,.0),Vector3(-.851,1.13,.589*s),.064,.103,GOLD)
		blocks.beam(Vector3(-.851,1.13,.589*s),Vector3(-.291,1.156,.0),.026,.021,SNOW)
	_retreat=blocks.attach(root,"Rocking orca",material)
	_retreat.position=p
	blocks=Voxels.new()
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(-.129,.0,.0),Vector3(.167,.181,.483*s),.18,.092,MARINE)
		blocks.beam(Vector3(.159,.171,.466*s),Vector3(.173,.26,.621*s),.084,.08,SNOW_SHADOW)
	_flukes=blocks.attach(_retreat,"Carved flukes",material)
	_flukes.position=Vector3(1.112,.721,.0)
	blocks=prev

func _herring()->void:
	var fish:=Voxels.new()
	for j in 16:
		var t:=(j+.5)/16.
		var d:=Vector3(2.217*sin(16.131*t),Layout.SEA-.034,12.593+sin(t*11.381))
		fish.frame=framing(d,.324,1.04+.293*cos(9.43*t))
		fish.sway=t
		fish.put(.0,.0,.0,.438,.142,.124,SEAFOAM)
		fish.put(.0,-.038,.0,.323,.136,.166,FROST)
		fish.put(.131,.043,.0,.121,.143,.139,TWILIGHT)
		fish.put(.146,.046,.0,.032,.039,.172,MARINE)
		for side:float in [-1.,1.]:
			fish.put(-.249,.051*side,.0,.161,.054,.107,TWILIGHT,Basis(Vector3.BACK,-side*.733))
			fish.put(.0,.0,.081*side,.112,.091,.077,FROST)
	_herring_school=fish.attach(root,"Sunlit herring",_lead,false)
	_herring_school.extra_cull_margin=6.6

func _tidal_clock(t:float)->void:
	_watch.rotation.y=1.451+.679*sin(.631*t)
	for i in _bells.size():
		_bells[i].rotation=Vector3(.178*sin(1.496*t+.817*i),i*PI/2.-.352,.267*sin(2.631*t+.437*i))
	_retreat.rotation=Vector3(.0,.493,.244*sin(1.57*t))
	_flukes.rotation.z=.467*sin(1.57*t-1.091)
	_swirl.set_shader_parameter("moment",t)
	_lead.set_shader_parameter("moment",t)

func _shore_ice()->void:
	var prev:=blocks
	blocks=Voxels.new()
	# A handful of closer pressure ridges in front of the dark fjord.
	for bay:Vector4 in [
		Vector4(-16.214,11.423,-.372,1.644),Vector4(-9.137,13.829,-.987,.643),
		Vector4(16.694,10.916,-.357,1.822),Vector4(12.724,13.613,-.764,.977),
		Vector4(-15.801,6.249,-.143,1.041),Vector4(7.144,7.697,-.901,.706),
		Vector4(-5.163,9.914,-.951,.562),Vector4(1.236,6.179,-.941,.492),
		Vector4(-1.661,1.841,-.947,.417),Vector4(1.134,-2.786,-.711,.491)
	]:
		var p:=Vector3(bay.x,bay.z,bay.y)
		for i in 23:
			var a:=i*2.391
			var r:=bay.w*sqrt(i/23.)*(1.+.177*cos(i*3.917))
			var edge:=p+Vector3(1.234*r*cos(a),-.396*r+.134*cos(i*6.846),.681*r*sin(a))
			_berg(edge,.673*bay.w,.531*bay.w,.641*cos(i))
		for j in 7:
			var a:=j*2.174
			var h:=bay.w*(.461+.399*cos(2.416*j))
			var r:=.116*bay.w
			var rot:=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,.251+.119*sin(j))
			var base:=p+rot*Vector3(.0,-.173,j*.061)
			blocks.glow=.97
			blocks.box(base+rot*Vector3.UP*h*.49,Vector3(2.*r,h,2.*r),SEAFOAM if j%2 else TWILIGHT,rot)
			blocks.box(base+rot*Vector3(.0,h*.613,r),Vector3(1.271*r,h*.736,.6*r),FROST,rot)
			for k in 3:
				var w:=r*(1.637-.547*k)
				blocks.box(base+rot*Vector3.UP*(h+k*r*.461),Vector3(w,r*.74,w),FROST,rot)
			blocks.glow=.0
	blocks.attach(root,"Pressure ridges",_swirl)
	blocks=prev
	_spruce(Vector3(-16.473,-.27,11.726),1.06)
	_spruce(Vector3(16.818,-.236,10.916),1.43)
	_spruce(Vector3(15.991,-.447,11.341),.894)
	# Break up the piers with loops of mooring rope and slatted braces.
	for deck:Vector3 in [Vector3(-16.533,-.169,1.412),Vector3(12.853,.0,6.491),Vector3(16.367,.0,4.411)]:
		var last:=deck-Vector3.RIGHT*1.18
		for i in 26:
			var u:=i/25.
			var p:=deck+Vector3(-1.18+u*2.36,.171-.297*absf(sin(2.*PI*u)),.047)
			blocks.beam(last,p,.041,.043,HONEY)
			last=p
		for i in 3:
			var p:=deck+Vector3((i-1)*1.189,-.514,.0)
			blocks.box(p,Vector3(.167,1.697,.183),SPRUCE)
			blocks.box(p+Vector3.UP*.896,Vector3(.214,.117,.219),SNOW)
			blocks.box(p+Vector3.UP*.651,Vector3(.196,.123,.21),HONEY)
