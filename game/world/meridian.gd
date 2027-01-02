extends "res://world/atelier.gd"
## The three clockwork vignettes sit on the outside of the hour dials.
## Nothing on the bench has a collision shape, a target or a combat timer.
const EMERALD:=Color("059858")
const SCALE:=Color("08776b")
const SEAFOAM:=Color("6bf3a8")
const PEARL:=Color("fff4c6")
const STEEL_BLUE:=Color("2e4764")
const BLACK:=Color("19152f")
const PORT:=Color("13bdeb")
const ALLOY:=Color("d07432")
const CITRINE:=Color("ffce64")
const DRUM:=Vector3(-4.73,.0,-9.481)
const GEM:=Vector3(16.469,-.23,1.647)
const DIVER:=Vector3(-7.296,-2.48,10.96)
const SOCKET:=Vector3(-5.413,-2.258,9.672)
const PLUG:=Vector3(-.474,.013,-.563)
const BASE_PLUG:=DIVER+Vector3(-.537,.0,.0)
var _wyvern:Node3D
var _snout:Node3D
var _tuning:Node3D
var _optics:Node3D
var _fitter:Node3D
var _spanner:Node3D
var _boots:Array[Node3D]=[]
var _lifeline:Node3D
var _jade_pearl:Node3D
var _jade:ShaderMaterial
var _spectrum:ShaderMaterial

func _carillon()->void:
	_jade=ShaderMaterial.new()
	_jade.shader=preload("res://world/ephemeris.gdshader")
	_flows.append(_jade)
	_spectrum=ShaderMaterial.new()
	_spectrum.shader=preload("res://world/prism.gdshader")
	_flows.append(_spectrum)
	_dais(DRUM,1.843,EMERALD)
	_dais(GEM,1.76,STEEL_BLUE)
	_jade_automaton()
	_optical_bench()
	_sky_diver()

func _dais(p:Vector3,r:float,base:Color)->void:
	blocks.frame=framing(p,0.)
	disk(Vector3.DOWN*.878,r*.849,1.834,STEEL_BLUE,16)
	disk(Vector3.DOWN*.813,r*.942,.318,BLACK,16)
	disk(Vector3.DOWN*1.814,r*.921,.219,ALLOY,16)
	disk(Vector3.DOWN*2.162,r*.651,.493,BLACK,16)
	disk(Vector3.DOWN*2.394,r*.523,.237,GOLD,16)
	disk(Vector3.UP*.131,r,.271,ALLOY,16)
	disk(Vector3.UP*.256,r*.921,.136,CITRINE,16)
	disk(Vector3.UP*.33,r*.833,.176,base,16)
	for i in 16:
		var spin:=Basis(Vector3.UP,TAU*i/16)
		blocks.frame=Transform3D(spin,p)
		blocks.put(.0,-.827,r*.867,.331,1.716,.246,BLACK)
		blocks.put(.0,-.243,r*.912,.231,.467,.178,ALLOY)
		blocks.put(.0,.166,r,.272,.329,.181,GOLD)
		blocks.put(.0,.219,r+.106,.129,.127,.074,PORT,Basis(Vector3.BACK,.781))
		blocks.glow=.897
		blocks.put(.0,-1.329,r*.956,.119,.393,.073,PORT)
		blocks.glow=.0
		for j in 3:
			blocks.detail().put(-.238,.278+j*.027,r*.947,.057,.103,.092,CITRINE)
	blocks.frame=Transform3D.IDENTITY

func _dragon_axis(f:float)->Vector3:
	# The broad belly stays in the cradle. Only the free neck and tail
	# receive the travelling wave; the head pivot follows the first ring.
	return Vector3(-1.187+4.016*f,1.887+.713*sin(f*TAU*1.943+.247)-.72*f,
		.324*cos(f*8.87)-.186*sin(f*PI)+.161)

func _jade_automaton()->void:
	var prev:=blocks
	blocks=Voxels.new()
	for i in 49:
		var u:=i/48.
		var p:=DRUM+_dragon_axis(u)
		var tangent:=(_dragon_axis(u+.001)-_dragon_axis(u-.001)).normalized()
		var upright:=Vector3.BACK.cross(tangent).normalized()
		var axis:=Basis(upright.cross(tangent),upright,tangent)
		var len:=_dragon_axis(u+.011).distance_to(_dragon_axis(u-.011))
		blocks.frame=Transform3D(axis,p)
		blocks.sway=u
		var r:=.34+.133*sin(u*3.967)-.189*u
		for j in 8:
			var rot:=Basis(Vector3.BACK,j*PI*.25)
			var pale:=j in [3,4,5]
			var stripe:=EMERALD if (i+j)%3 else SCALE
			var tone:=PEARL.lerp(GOLD,.2+.083*(i%4)) if pale else stripe
			blocks.box(rot*Vector3(.0,r*.714,.0),Vector3(.774*r,.576*r,len+.093),tone,rot)
			if not pale:
				blocks.detail().box(rot*Vector3(.0,r,.028),Vector3(.521*r,.076*r,len+.01),SEAFOAM if j==0 else EMERALD.lightened(.12),rot*Basis(Vector3.RIGHT,-.179))
		if i%3==1:
			for s:float in [-1.,1.]:
				blocks.beam(Vector3(.0,.68*r,.0),Vector3(.116*s,r*1.646,.233),.121,.134,GOLD)
				blocks.beam(Vector3(.097*s,r*1.491,.18),Vector3(.056*s,r*1.711,.342),.077,.062,PEARL)
			blocks.put(.0,.993*r,.11,.177,.206,.336,SEAFOAM,Basis(Vector3.RIGHT,-.615))
	for s:float in [-1.,1.]:
		for i in 17:
			var f:=i/16.
			blocks.frame=framing(DRUM+_dragon_axis(1.),.0)
			blocks.put(-f*.416,.411*f,.227*s*f,.141,.137,.156,PEARL if i>7 else SEAFOAM)
	for side:float in [-1.,1.]:
		blocks.frame=framing(DRUM+Vector3(.213,.524,-.04),.0)
		blocks.sway=.48
		var knee:=Vector3(-.392,1.039,.386*side)
		blocks.beam(Vector3(-.041,.67,.0),knee,.26,.219,SCALE)
		blocks.beam(knee,Vector3(-.991,.091,.671*side),.233,.221,EMERALD)
		for i in 3:
			var toe:=Vector3(-.877,.087,(.521+i*.1)*side)
			blocks.beam(toe,toe+Vector3(-.287,.017,.084*side),.073,.119,CITRINE)
	var coils:=blocks.attach(root,"Enamel coils",_jade)
	coils.extra_cull_margin=.62
	blocks=Voxels.new()
	# Face along +Z with a long, articulated muzzle, two forked antlers
	# and two separate sets of whiskers curled around the cheek plates.
	blocks.put(.0,.032,.169,.958,.711,.963,EMERALD)
	blocks.put(.0,.012,.497,.822,.59,.714,SCALE)
	blocks.put(.0,-.026,.946,.638,.339,.692,EMERALD)
	blocks.put(.0,-.108,1.294,.669,.267,.343,SEAFOAM)
	blocks.put(.0,-.217,.921,.631,.14,.779,Color("712047"))
	blocks.put(.0,.213,.934,.417,.132,.731,SEAFOAM)
	for s:float in [-1.,1.]:
		var v:=Vector3(s,1.,1.)
		blocks.put(.216*s,-.019,1.459,.141,.124,.069,BLACK)
		blocks.put(.327*s,.096,.833,.347,.267,.218,BLACK,Basis(Vector3.BACK,.444*s))
		blocks.glow=2.299
		blocks.put(.342*s,.116,.939,.254,.147,.099,LAMP,Basis(Vector3.BACK,.417*s))
		blocks.glow=.0
		blocks.put(.307*s,.129,1.009,.064,.139,.052,BLACK)
		blocks.beam(v*Vector3(.094,.182,1.067),v*Vector3(.548,.309,.633),.157,.147,CITRINE)
		blocks.beam(v*Vector3(.534,.273,.679),v*Vector3(.75,.563,.251),.096,.156,PEARL)
		for i in 4:
			var a:=v*Vector3(.421,.11-i*.134,.573-.027*i)
			var b:=a+v*Vector3(.32+.016*i,.237-.112*i,-.497)
			blocks.beam(a,b,.183,.171,SEAFOAM)
			blocks.beam(b-v*Vector3(.047,.012,-.071),b+v*Vector3(.073,.171,-.276),.087,.093,PEARL)
			blocks.put(.241*s,-.318,.667+i*.211,.097,.151+.067*(i%2),.096,PEARL,Basis(Vector3.RIGHT,.213))
		var antler:=v*Vector3(.281,.313,.069)
		var fork:=antler+v*Vector3(.169,.419,-.423)
		var tip:=fork+v*Vector3(.111,.261,-.536)
		blocks.beam(antler,fork,.157,.184,GOLD)
		blocks.beam(fork,tip,.124,.133,CITRINE)
		blocks.beam(fork,fork+v*Vector3(.236,.237,-.101),.088,.091,CITRINE)
		blocks.beam(tip,tip+v*Vector3(.091,.257,-.163),.083,.078,PEARL)
		var a:=v*Vector3(.233,-.034,1.378)
		for j in 16:
			var u:=j/15.
			var b:=v*Vector3(.271+1.063*u-.07*sin(u*9.1),-.024-.314*sin(u*4.73),1.371-.727*u-.214*sin(u*4.12))
			blocks.beam(a,b,.043,.057,CITRINE)
			a=b
	_wyvern=blocks.attach(root,"Jade compass dragon",material)
	blocks=Voxels.new()
	blocks.put(.0,-.092,.378,.589,.217,.941,SCALE)
	blocks.put(.0,.0,.486,.538,.104,.693,Color("b31448"))
	blocks.put(.0,-.034,.91,.519,.134,.198,SEAFOAM)
	for s:float in [-1.,1.]:
		blocks.put(.219*s,.053,.766,.073,.196,.071,PEARL,Basis(Vector3.RIGHT,.329))
		blocks.beam(Vector3(.156*s,-.103,.629),Vector3(.089*s,-.503,.48),.123,.147,PEARL)
	_snout=blocks.attach(_wyvern,"Jade jaw",material)
	_snout.position=Vector3(.0,-.311,.363)
	blocks=prev
	# Carved spiral clouds carry the belly above a black mirror.
	blocks.frame=framing(DRUM,.0)
	disk(Vector3.UP*.423,1.347,.088,BLACK,20)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.497),1.411,.087,.067,CITRINE,20)
	disk(Vector3.UP*.488,1.119,.091,SCALE,16)
	for j in 14:
		var ring:=Basis(Vector3.UP,TAU*j/14.)
		blocks.box(ring*Vector3(.0,.499,1.257),Vector3(.369,.089,.126),GOLD if j%2 else SEAFOAM,ring)
	for s:float in [-1.,1.]:
		var home:=Vector3(.531+.519*s,.581,-.087-.143*s)
		for i in 27:
			var u:=i/26.
			var spin:=Basis(Vector3.BACK,u*8.)
			var p:=home+spin*Vector3(.533-.529*u,.0,.0)
			var r:=.121+.087*sin(3.14*u)
			blocks.box(p,Vector3(r,r,.274-.137*u),CITRINE if i%5==0 else PEARL,spin)
			blocks.box(p-Vector3.BACK*.046,Vector3(r*1.371,r*1.377,.214),ALLOY,spin)
	blocks.frame=Transform3D.IDENTITY
	blocks=Voxels.new()
	blocks.glow=1.517
	for j in range(-3,4):
		var w:=.261-.041*absi(j)
		blocks.put(.0,.047*j,.0,w,.049,w,SEAFOAM,Basis(Vector3.UP,j*.43))
	blocks.glow=.0
	for j in 2:
		tube(Transform3D(Basis(Vector3.RIGHT,.51+1.53*j),Vector3.ZERO),.296,.037,.033,CITRINE,12)
	_jade_pearl=blocks.attach(_wyvern,"Dragon pearl",material,false)
	blocks=prev
	accent(DRUM+Vector3(-2.,1.731,1.662),2.811,3.374,SEAFOAM,1)

func _optical_bench()->void:
	# Refractor and collector share an anchored base. The moving assembly
	# follows the calibration rack through a short range, never tracking foes.
	var base:=framing(GEM,-.641)
	blocks.frame=base
	for s:float in [-1.,1.]:
		blocks.put(.648*s,.579,.077,.581,.311,1.904,BLACK)
		blocks.put(.611*s,.779,.017,.492,.247,1.693,ALLOY)
		blocks.beam(Vector3(.626*s,.753,.603),Vector3(.621*s,1.398,-.141),.361,.321,GOLD)
		blocks.put(.673*s,1.173,-.242,.366,.819,.953,GOLD)
		blocks.put(.871*s,1.144,-.294,.093,.633,.777,STEEL_BLUE)
		for k in 4:
			blocks.glow=1.671
			blocks.put(.932*s,1.161,k*.151-.494,.063,.319,.079,PORT)
		blocks.glow=.0
		blocks.frame=base*Transform3D(Basis(Vector3.BACK,-s*PI*.5),Vector3(.877*s,1.541,-.131))
		disk(Vector3.ZERO,.341,.292,BLACK)
		disk(Vector3.UP*.151,.261,.089,CITRINE)
		disk(Vector3.UP*.223,.151,.139,ALLOY,8)
		blocks.frame=base
	var lens:=Vector3(.0,1.541,-.131)
	var target:=Vector3(.0,1.284,4.339)
	blocks.beam(Vector3(.0,-1.839,1.177),target+Vector3(.0,-1.814,.0),.531,.421,STEEL_BLUE)
	blocks.beam(Vector3(.0,-.246,1.417),target+Vector3(.0,-1.919,.0),.261,.264,GOLD)
	disk(target+Vector3.DOWN*1.799,.47,.219,ALLOY,8)
	blocks.box(target+Vector3.DOWN*1.327,Vector3(.218,.949,.233),CITRINE)
	blocks.box(target+Vector3.DOWN*.828,Vector3(.292,.242,.287),STEEL_BLUE)
	blocks.frame=base*Transform3D(Basis(Vector3.RIGHT,PI*.5),target)
	tube(Transform3D.IDENTITY,.813,.167,.087,GOLD,24)
	disk(Vector3.DOWN*.3,.315,.136,BLACK)
	for i in 8:
		var a:=Basis(Vector3.UP,i*PI*.25)
		blocks.box(a*Vector3(.0,.0,.813),Vector3(.177,.243,.162),CITRINE,a)
		blocks.glow=1.655
		blocks.box(a*Vector3(.0,-.093,.832),Vector3(.117,.177,.094),PORT,a)
		blocks.glow=.0
	blocks.frame=Transform3D.IDENTITY
	var prev:=blocks
	blocks=Voxels.new()
	blocks.put(.0,.0,-.247,1.035,.893,1.976,BLACK)
	blocks.put(.0,.086,-.447,1.149,.801,1.129,GOLD)
	for i in 6:
		blocks.put(.0,.437,-.947+i*.19,.858,.206,.137,ALLOY if i%2 else CITRINE)
		blocks.detail().put(.0,.537,-.947+i*.19,.514,.081,.074,GOLD)
	for s:float in [-1.,1.]:
		blocks.put(.482*s,.024,-1.041,.296,.668,.576,STEEL_BLUE)
		blocks.glow=1.3
		blocks.put(.612*s,.024,-1.146,.116,.399,.352,PORT)
		blocks.glow=.0
		blocks.put(.342*s,.457,.263,.111,.166,1.431,GOLD)
	blocks.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	disk(Vector3.UP*.516,.497,1.058,ALLOY,12)
	disk(Vector3.UP*.881,.391,1.861,STEEL_BLUE,12)
	for i in 7:
		var y:=.332+.247*i
		var r:=.551 if i<=2 else .441
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*y),r,.123,.141,GOLD if i<=2 else BLACK,12)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*(y+.067)),r+.024,.061,.119,CITRINE if i<=2 else ALLOY,12)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*2.044),.392,.316,.119,BLACK)
	blocks.glow=2.19
	disk(Vector3.UP*2.14,.287,.082,PORT)
	_optics=blocks.attach(root,"Stellar spectrometer",material)
	_optics.transform=base*Transform3D(Basis(Vector3.RIGHT,.0574),lens)
	blocks=Voxels.new()
	var colors:=[Color("ac41fc"),Color("448bff"),Color("19e4ed"),Color("61e862"),LAMP,RED]
	for i in 6:
		var h:=(i-2.5)*.047
		blocks.sway=float(i)
		blocks.beam(Vector3(.0,h,2.167),Vector3(.0,h*2.,4.478),.081,.057,colors[i])
	var ray:=blocks.attach(_optics,"Fraunhofer lines",_spectrum,false)
	ray.extra_cull_margin=.23
	blocks=Voxels.new()
	for j in range(-5,6):
		var w:=.64-.103*absi(j)
		blocks.glow=1.073+.947*cos(.642*j)
		blocks.put(.0,j*.093,.0,w,.103,w,Color("b44bfe") if j%2 else PORT,Basis(Vector3.UP,.783))
		for k in 5:
			var rot:=Basis(Vector3.UP,k*TAU/5.)
			blocks.box(rot*Vector3(.0,j*.114,w*.691),Vector3(.073,.089,.087),PEARL,rot)
	_tuning=blocks.attach(root,"Calibration crystal",material,false)
	_tuning.position=base*target
	blocks=prev
	accent(_tuning.position+Vector3.UP*.436,2.831,2.72,PORT,2)

func _sky_diver()->void:
	var white:=Color("e9ecff")
	var blue:=Color("657195")
	var amber:=Color("f4861f")
	var previous:=blocks
	blocks=Voxels.new()
	blocks.put(.0,.0,.0,.871,.884,.607,white)
	blocks.put(.0,.0,.349,.636,.637,.246,blue)
	blocks.put(.0,.0,.461,.551,.518,.126,white)
	blocks.put(-.028,.063,.551,.341,.263,.092,STEEL_BLUE)
	blocks.glow=1.143
	blocks.put(-.047,.067,.613,.266,.146,.061,PORT)
	blocks.glow=.0
	blocks.put(.0,-.274,.017,.927,.167,.684,STEEL_BLUE)
	blocks.put(.0,-.247,.389,.417,.147,.216,amber)
	blocks.put(.0,.029,-.516,.929,.936,.511,blue)
	blocks.put(.0,.027,-.613,.816,.833,.571,white)
	for s:float in [-1.,1.]:
		blocks.put(s*.421,.006,-.559,.299,.734,.357,white)
		for y in [-.274,.298]:
			blocks.put(s*.429,y,-.568,.317,.106,.377,amber)
		blocks.put(.476*s,.021,-.583,.249,.286,.311,STEEL_BLUE)
		blocks.put(.577*s,.017,-.581,.084,.191,.17,PORT)
		blocks.put(s*.494,.249,.0,.337,.337,.49,blue,Basis(Vector3.BACK,s*.433))
	disk(Vector3.UP*.441,.411,.146,STEEL_BLUE,12)
	disk(Vector3.UP*.527,.378,.081,amber,12)
	blocks.frame=framing(Vector3(.0,.547,.001),.415)
	for i in 7:
		var y:=.067+i*.127
		var r:=.559-.0173*pow(i-3.,2)
		disk(Vector3.UP*y,r,.143,white)
		if i in [0,6]:continue
		blocks.put(.0,y,.36,r*1.761,.155,.464,ALLOY)
		blocks.put(.0,y,.466,r*1.559,.15,.328,BLACK)
		blocks.put(.0,y,.597,r*1.399,.146,.144,Color("632f12") if i<4 else Color("c9781d"))
		blocks.put(-r*.511,y,.657,.117,.144,.079,CITRINE if i<4 else PEARL)
	for s:float in [-1.,1.]:
		blocks.put(.544*s,.431,.0,.137,.333,.333,blue)
		blocks.put(.594*s,.423,.0,.093,.213,.216,PORT)
	blocks.put(.233,.577,.694,.137,.081,.051,PEARL)
	blocks.put(.151,.631,.689,.108,.076,.053,CITRINE)
	blocks.frame=Transform3D.IDENTITY
	blocks.beam(Vector3(-.531,.238,.0),Vector3(-.873,-.137,-.281),.283,.33,white)
	blocks.beam(Vector3(-.873,-.137,-.281),Vector3(-1.184,.019,.089),.261,.274,white)
	blocks.put(-1.176,.044,.091,.274,.277,.313,STEEL_BLUE)
	blocks.put(-1.279,.041,.123,.217,.244,.213,white)
	blocks.beam(Vector3(.499,.291,.0),Vector3(.937,.014,.217),.311,.344,white)
	blocks.put(.881,.061,.161,.262,.339,.336,amber,Basis(Vector3.BACK,-.547))
	_fitter=blocks.attach(root,"Keeper of the mainspring",material)
	blocks=Voxels.new()
	blocks.put(.0,.0,.0,.329,.339,.348,blue)
	blocks.beam(Vector3.ZERO,Vector3(.486,.437,-.187),.286,.331,white)
	blocks.put(.364,.317,-.147,.153,.313,.347,amber,Basis(Vector3.BACK,.671))
	blocks.put(.495,.438,-.194,.289,.287,.291,STEEL_BLUE)
	blocks.put(.563,.489,-.174,.246,.277,.31,white)
	blocks.beam(Vector3(.369,.373,-.084),Vector3(.844,1.119,-.16),.107,.107,blue)
	blocks.beam(Vector3(.426,.451,-.013),Vector3(.836,1.113,-.119),.049,.047,PORT)
	blocks.put(.832,1.131,-.139,.311,.133,.134,blue,Basis(Vector3.BACK,-.46))
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(.834+.116*s,1.131-.063*s,-.147),Vector3(.927+.156*s,1.324-.076*s,-.148),.087,.121,white)
	_spanner=blocks.attach(_fitter,"Ratchet",material)
	_spanner.position=Vector3(.92,.019,.189)
	for s:float in [-1.,1.]:
		blocks=Voxels.new()
		blocks.put(.0,-.263,.0,.314,.672,.397,white)
		blocks.put(.0,-.497,.0,.347,.137,.423,amber)
		blocks.put(.0,-.599,.0,.311,.117,.371,blue)
		blocks.put(.0,-.789,-.198,.333,.536,.336,white,Basis(Vector3.RIGHT,.667))
		blocks.put(.0,-1.036,-.251,.377,.327,.571,white,Basis(Vector3.RIGHT,.349))
		blocks.put(.0,-1.187,-.321,.411,.152,.584,blue,Basis(Vector3.RIGHT,.349))
		var limb:=blocks.attach(_fitter,"Boot",material)
		limb.position=Vector3(s*.249,-.381,.0)
		_boots.append(limb)
	# A flexible gold umbilical is fixed to the rim at one end. The
	# suit's root and the loose end follow exactly the same displacement.
	blocks=Voxels.new()
	var from:=Vector3(-11.926,-2.34,6.214)
	var to:=BASE_PLUG
	var last:=from
	for i in range(1,49):
		var u:=i/48.
		var p:=from.lerp(to,u)+Vector3(-.829*sin(u*PI),1.053*sin(u*TAU)-.871*sin(PI*u),2.328*sin(u*PI))
		blocks.sway=-u
		blocks.beam(last,p,.107,.102,CITRINE if i%3 else ALLOY)
		last=p
	_lifeline=blocks.attach(root,"Safety line",_jade,false)
	_lifeline.extra_cull_margin=1.39
	blocks=previous
	blocks.beam(from,from+Vector3(.631,.367,.019),.254,.224,ALLOY)
	blocks.box(SOCKET+Vector3(.0,-.156,-.467),Vector3(.763,.732,.631),STEEL_BLUE)
	blocks.box(SOCKET+Vector3(.0,.0,-.266),Vector3(.611,.617,.293),ALLOY)
	blocks.frame=Transform3D(Basis(Vector3.RIGHT,.5*PI),SOCKET)
	disk(Vector3.DOWN*.137,.251,.17,STEEL_BLUE,8)
	disk(Vector3.ZERO,.137,.163,GOLD,6)
	blocks.frame=Transform3D.IDENTITY

func _calibrate(t:float)->void:
	var nod:=sin(t*1.367)
	var wave:=Vector3(.086*cos(t*1.367),.164*nod,.129*cos(t*1.367))
	_wyvern.transform=framing(DRUM+_dragon_axis(.0)+wave,-1.007+.173*sin(t*.937))
	_wyvern.rotate_object_local(Vector3.RIGHT,.13+.127*nod)
	_snout.rotation.x=.104+.373*smoothstep(.27,.973,sin(t*1.815))
	_jade_pearl.rotation=Vector3(.741*t,t*1.49,.0)
	_jade_pearl.position=Vector3(.0,-.274+.097*cos(t*2.07),1.941+.119*nod)
	_tuning.rotation=Vector3(.193*sin(t*1.143),t*1.733,.147*cos(t*.795))
	_optics.transform=framing(GEM,-.641)*Transform3D(Basis(Vector3.RIGHT,.0574+.041*sin(1.436*t)),Vector3(.0,1.541,-.131))
	var reach:=cos(.927*t)
	# The open spanner turns around the *fixed* bronze nut. Derive the
	# hips from that constraint and feed the new backpack port to the hose.
	_fitter.transform=framing(DIVER,.677+.127*reach)
	_fitter.rotate_object_local(Vector3.BACK,-.306+.119*sin(.91*t))
	_fitter.rotate_object_local(Vector3.RIGHT,.113+.284*reach)
	_spanner.rotation.z=-.274+.299*reach+.211*smoothstep(.05,.966,cos(t*4.28))
	var tip:=_spanner.transform*Vector3(.899,1.238,-.14)
	_fitter.position=SOCKET-_fitter.basis*tip
	_jade.set_shader_parameter("umbilical",_fitter.transform*PLUG-BASE_PLUG)
	for i in _boots.size():
		_boots[i].rotation=Vector3(.434+.493*sin(1.273*t+i*2.814),.16*i,.289*(2.*i-1.)+.125*reach)
