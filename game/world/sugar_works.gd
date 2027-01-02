extends "res://world/atelier.gd"
## Countertop machines are independent of battle time and road coordinates.

const TABLE := -3.10
const BASE := -2.477
const COCOA_Y := -0.643
const MINT_Y := -0.842
const CHERRY := Color("ed2541")
const JAM := Color("bf1732")
const ROSE := Color("fe758a")
const CREAM := Color("fff3e1")
const CARAMEL := Color("da782d")
const COOKIE := Color("ffa944")
const CUSTARD := Color("ffdb89")
const COCOA := Color("622931")
const MOCHA := Color("9c482c")
const CHOCOLATE := Color("773327")
const ALMOND := Color("ffce99")
const MINT := Color("2fbfa0")
const PISTACHIO := Color("238d7b")
const MELON := Color("9bd637")
const LEAF := Color("388823")
const SPRINKLES := [CHERRY,ROSE,CREAM,MINT,CUSTARD,COOKIE]

const MIXER:=Vector3(7.711,TABLE,11.984)
const TRAY:=Vector3(-6.227,TABLE,12.617)
const SHANK:=Color("964f35")
const BRONZE:=Color("c26437")
const COPPER:=Color("f19a60")
const CHROME:=Color("b5dbdc")
const BLACKBERRY:=Color("371d2b")
const MARMALADE:=Color("fa8d24")
const TOFFEE:=Color("ffcc6c")

var _chef:Node3D
var _eyes:Node3D
var _beaters:Node3D
var _gear:Node3D
var _pinion:Node3D
var _cream:Node3D
var _platter:Node3D
var _piston:Node3D
var _dollops:Array[Node3D]=[]
var _counter:Node3D
var _dust:MultiMeshInstance3D
var _beams:MeshInstance3D

func _production()->void:
	_mixer()
	_piping()
	_sunlight()
	_crown()
	blocks.frame=Transform3D.IDENTITY

func _mixer()->void:
	var place:=framing(MIXER,.194)
	blocks.frame=place
	for i in 2:
		var y:=.108+.194*i
		blocks.put(.031,y,.0,3.316,.201,1.763,PISTACHIO if i==0 else MINT)
		blocks.put(.031,y,.0,3.027,.198,2.041,PISTACHIO if i==0 else MINT)
		blocks.put(.031,y+.081,1.021,3.071,.039,.049,GOLD)
	disk(Vector3(-.577,.414,.0),.599,.214,COCOA)
	# The copper vessel flares out toward the lip. Ribs stop below the collar.
	for i in 9:
		var u:=(i+.5)/9.
		var r:=.461+.491*pow(u,.69)
		var p:=Vector3(-.577,.512+u*.827,.0)
		disk(p,r,.104,SHANK.lerp(COPPER,.261+.537*u),24)
		for j in 14:
			var a:=Basis(Vector3.UP,j*TAU/14)
			blocks.detail().box(p+a*Vector3(.0,.0,r),Vector3(.037,.129,.04),BRONZE if j%2 else TOFFEE,a*Basis(Vector3.RIGHT,.453))
	for s:float in [-1.,1.]:
		blocks.frame=place*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(-.577+s*.948,1.129,.0))
		tube(Transform3D.IDENTITY,.236,.223,.082,BRASS)
		blocks.put(.0,.0,-.224,.381,.226,.119,GOLD)
	blocks.frame=place
	disk(Vector3(-.577,1.371,.0),.968,.112,BRASS,24)
	disk(Vector3(-.577,1.427,.0),.951,.091,TOFFEE,24)
	disk(Vector3(-.577,1.471,.0),.864,.061,CREAM,24)
	# Upright, motor case and cast-iron head.
	disk(Vector3(.991,.494,.0),.641,.241,BLACKBERRY)
	disk(Vector3(.991,.689,.0),.597,.16,COPPER)
	disk(Vector3(.991,1.502,.0),.522,1.578,PISTACHIO)
	for s:float in [-1.,1.]:
		blocks.put(.991,1.359,.523*s,.487,1.276,.101,MINT)
		for i in 6:
			blocks.put(.996,.926+i*.166,.581*s,.382,.084,.127,SHANK)
	blocks.put(.241,2.394,.0,2.583,.441,1.133,PISTACHIO)
	blocks.put(.19,2.612,.0,2.339,.228,1.043,MINT)
	blocks.put(.119,2.236,.562,2.397,.097,.079,CUSTARD)
	disk(Vector3(-.577,2.181,.0),.389,.311,BRASS)
	disk(Vector3(-.577,2.035,.0),.301,.104,CHROME)
	_gear=spur_wheel(root,"Copper drive",.496,20,5,BRONZE,TOFFEE)
	_gear.transform=place.translated_local(Vector3(.906,2.41,.722))
	_pinion=spur_wheel(root,"Whisk gear",.298,12,4,BRASS,MINT)
	_pinion.transform=place.translated_local(Vector3(.112,2.41,.722))
	# A porcelain chef perched on the motor raises its head at the train.
	var main:=blocks
	blocks=Voxels.new()
	blocks.put(.0,.516,.0,1.147,1.052,1.029,MARMALADE)
	blocks.put(.0,.541,.0,1.277,.839,.922,COOKIE)
	blocks.put(.0,.557,.511,1.132,.746,.171,TOFFEE)
	blocks.put(.0,.56,.597,1.031,.59,.163,BRONZE)
	blocks.put(.0,.58,.673,.864,.417,.114,BLACKBERRY)
	for s:float in [-1.,1.]:
		blocks.put(.45*s,.531,.671,.087,.338,.081,GOLD)
		blocks.put(.411*s,.266,.614,.082,.074,.096,CREAM)
		blocks.put(.646*s,.542,.017,.183,.567,.557,SHANK)
		blocks.put(.741*s,.553,.017,.124,.379,.406,CHROME)
		blocks.put(.821*s,.537,.052,.141,.247,.256,MINT)
	disk(Vector3(.0,.087,.0),.653,.152,CHERRY)
	disk(Vector3(.0,1.093,.0),.673,.26,CREAM)
	for j in 13:
		var a:=Basis(Vector3.UP,TAU*j/13.)
		var p:=a*Vector3(.0,1.181,.61)
		blocks.box(p,Vector3(.227,.398,.16),ALMOND.lerp(CREAM,.581),a)
		blocks.box(p+Vector3.UP*.294,Vector3(.421,.374,.421),CREAM,a)
		blocks.box(p+Vector3.UP*.663-a*Vector3(.0,.127,.084),Vector3(.441,.326,.331),CREAM,a)
	disk(Vector3(.0,1.801,.0),.577,.319,CREAM)
	_chef=blocks.attach(root,"Chef motor housing",material)
	_chef.transform=place.translated_local(Vector3(.819,2.694,.0))
	blocks=Voxels.new()
	for s:float in [-1.,1.]:
		blocks.glow=1.423
		blocks.put(s*.201,.0,.0,.113,.213,.061,CUSTARD)
		blocks.put(s*.184,.067,.021,.076,.089,.052,CREAM)
	_eyes=blocks.attach(_chef,"Arrival signal",material,false)
	_eyes.position=Vector3(.0,.587,.737)
	blocks=Voxels.new()
	disk(Vector3(.0,.0,.0),.198,.124,CHROME)
	blocks.put(.0,-.129,.0,.074,.259,.083,BRASS)
	for j in 6:
		var a:=Basis(Vector3.UP,j*TAU/6.)
		var p:=Vector3(.0,-.113,.0)
		for i in 9:
			var u:=(i+1.)/9.
			var q:=a*Vector3(.0,-.113-u*.463,sin(u*PI)*.258)
			blocks.beam(p,q,.039,.034,CHROME)
			p=q
	_beaters=blocks.attach(root,"Planetary balloon whisk",material)
	blocks=Voxels.new()
	for j in 5:
		for i in 19:
			var u:=i/19.
			var a:=Basis(Vector3.UP,TAU*j/5+u*1.823)
			var q:=a*Vector3(.0,.034+.047*sin(u*PI),u*.786)
			blocks.box(q,Vector3(.196,.071,.137),CREAM.lerp(ALMOND,u*.32),a)
			blocks.detail().box(q+Vector3.UP*.034,Vector3(.089,.041,.112),CREAM,a)
	_cream=blocks.attach(root,"Folding custard",material,false)
	_cream.position=place*Vector3(-.577,1.481,.0)
	blocks=main
	blocks.frame=Transform3D.IDENTITY

func _piping()->void:
	# The plate indexes one pitch after each deposit. Finished tartlets
	# travel behind the packing hood before an empty base emerges.
	blocks.frame=framing(TRAY,.0)
	disk(Vector3.UP*.166,1.873,.322,PISTACHIO,32)
	disk(Vector3.UP*.343,1.891,.131,GOLD,32)
	disk(Vector3.UP*.454,1.804,.169,BRASS,32)
	disk(Vector3.UP*1.036,.321,1.547,COCOA)
	disk(Vector3.UP*1.634,.446,.619,CHERRY)
	disk(Vector3.UP*1.926,.354,.147,COPPER)
	blocks.put(.0,1.937,.751,.236,.253,1.521,BRASS)
	blocks.put(.0,2.079,.724,.197,.079,1.558,TOFFEE)
	blocks.put(.0,1.317,.977,.112,.884,.123,SHANK)
	for s:float in [-1.,1.]:
		blocks.put(1.091*s,.941,-1.116,.107,1.813,1.006,CHOCOLATE)
		blocks.put(1.091*s,1.69,-1.123,.161,.167,1.238,TOFFEE)
		blocks.put(1.091*s,1.511,-1.343,.157,.614,.168,CUSTARD)
	blocks.put(.0,1.919,-1.259,2.374,.241,1.381,CHERRY)
	blocks.put(.0,1.124,-1.911,2.367,1.733,.148,COCOA)
	for j in range(-5,6):
		blocks.put(j*.221,1.978,-1.021,.213,.157,1.017,CREAM if j%2 else ROSE,Basis(Vector3.RIGHT,.184))
		blocks.put(j*.221,1.863,-.528,.211,.211,.147,CREAM if j%2 else CHERRY)
	for i in 13:
		var a:=Basis(Vector3.UP,TAU*i/13.)
		blocks.box(Vector3(.0,2.551,1.379)+a*Vector3(.0,.0,.374),Vector3(.184,.517,.122),CREAM if i%2 else CHERRY,a)
	disk(Vector3(.0,2.437,1.379),.373,.741,CHERRY)
	disk(Vector3(.0,2.811,1.379),.429,.131,BRONZE)
	disk(Vector3(.0,2.939,1.379),.162,.166,TOFFEE)
	disk(Vector3(.0,1.913,1.379),.329,.364,PISTACHIO)
	_counter=spur_wheel(root,"Piping cam",.386,16,4,COPPER,PISTACHIO)
	_counter.position=TRAY+Vector3(.0,1.943,.396)
	var main:=blocks
	blocks=Voxels.new()
	disk(Vector3.UP*.43,.121,.667,SHANK)
	disk(Vector3.UP*.299,.192,.227,GOLD)
	disk(Vector3.UP*.179,.167,.131,COPPER)
	for i in 4:
		disk(Vector3.UP*(i*.042),.066+.034*i,.049,CHROME,8)
	_piston=blocks.attach(root,"Icing plunger",material)
	blocks=Voxels.new()
	disk(Vector3.ZERO,1.838,.119,COCOA,32)
	for j in 8:
		var a:=Basis(Vector3.UP,j*PI*.25)
		var p:=a*Vector3(.0,.113,1.379)
		blocks.frame=Transform3D(a,p)
		disk(Vector3.ZERO,.472,.094,BRASS)
		disk(Vector3.UP*.086,.408,.144,ALMOND)
		disk(Vector3.UP*.178,.43,.101,CHERRY if j%2 else CHOCOLATE)
		disk(Vector3.UP*.253,.419,.078,COOKIE)
		disk(Vector3.UP*.299,.383,.033,CUSTARD)
		for i in 17:
			var spin:=Basis(Vector3.UP,i*TAU/17.)
			blocks.detail().box(spin*Vector3(.0,.231,.412),Vector3(.082,.147,.069),CARAMEL,spin)
	_platter=blocks.attach(root,"Indexing tart stand",material)
	_platter.position=TRAY+Vector3.UP*.582
	blocks=Voxels.new()
	for j in 24:
		var u:=j/23.
		var axis:=Basis(Vector3.UP,u*TAU*2.239)
		var p:=axis*Vector3(.0,.041+u*.346,.247*(1.-u))
		blocks.box(p,Vector3(.161-.074*u,.13,.177-.073*u),CREAM.lerp(ALMOND,.16+.09*cos(j)),axis)
		blocks.detail().box(p+axis*Vector3(.0,.052,.056),Vector3(.129-.051*u,.061,.071),CREAM,axis)
	var first:=blocks.attach(_platter,"Vanilla curl",material)
	for j in 8:
		var ring:=Basis(Vector3.UP,j*PI*.25)
		var item:=first if j==0 else first.duplicate() as MultiMeshInstance3D
		if j:_platter.add_child(item)
		item.position=ring*Vector3(.0,.427,1.379)
		_dollops.append(item)
	blocks=main
	blocks.frame=Transform3D.IDENTITY

func _work(t:float,engine:Vector3)->void:
	var near:=smoothstep(1.177,6.138,engine.z)
	var head:=(1.-smoothstep(1.43,6.947,absf(engine.x-MIXER.x)))*near
	var idle:=.083*cos(t*.831)
	_chef.rotation=Vector3(.151-.227*head+.047*cos(t*2.17),.134+idle-.498*head,.094*sin(t*1.61)+.116*head)
	_eyes.scale.y=1.-.929*smoothstep(.985,.999,cos(t*1.739+.984))
	_eyes.position.x=clampf((engine.x-MIXER.x)*.027,-.129,.129)*near
	var spin:=1.94*t+.093*sin(t*2.746)
	var base:=Basis(Vector3.UP,.194)
	_gear.basis=base*Basis(Vector3.BACK,spin)
	_pinion.basis=base*Basis(Vector3.BACK,-spin*20./12.+PI/12.)
	_beaters.position=MIXER+base*Vector3(-.577+.173*cos(spin),1.929,.173*sin(spin))
	_beaters.rotation.y=spin*4.
	_cream.rotation.y=-spin*.724
	var rev:=t*.663
	var phase:=fposmod(rev,1.)
	var step:=floorf(rev)+smoothstep(.691,.983,phase)
	var fill:=smoothstep(.146,.529,phase)
	var pull:=smoothstep(.531,.654,phase)
	_platter.rotation.y=step*PI*.25
	_piston.position=TRAY+Vector3(.0,1.027+.601*(1.-smoothstep(.021,.146,phase))+.391*fill+.21*pull,1.379)
	_counter.rotation.z=TAU*rev
	for j in _dollops.size():
		var k:=(j+int(floorf(rev)))%8
		var h:=fill if k==0 else (1.-smoothstep(4.,5.,k+fposmod(step,1.)) if k>3 else 1.)
		_dollops[j].visible=h>.014
		var r:=maxf(.011,pow(h,.357))
		_dollops[j].scale=Vector3(r,maxf(.011,h),r)

func _sunlight()->void:
	# Dust stays in the shaft behind the last row of cakes. Both chimneys
	# share this instanced stream, without adding simulation particles.
	var motes:=Voxels.new()
	for j in 227:
		var u:=fposmod(j*.618034,1.)
		var h:=fposmod(j*.38813,1.)
		var p:=Vector3(-21.+u*21.1,7.49*h,-10.631-2.89*sin(j*.813))
		motes.sway=fposmod(.539*j,1.)
		motes.gradient=h
		var r:=.019+.029*fposmod(j*.927,1.)
		motes.box(p,Vector3.ONE*r,CREAM)
	var station:=framing(Vector3(12.01,.0,-5.566),-.123)
	for s:float in [-1.,1.]:
		var p:=station*Vector3(1.114*s,4.316 if s>0. else 3.961,-.931)
		for i in 28:
			motes.sway=i/28.
			motes.glow=1.
			motes.gradient=fposmod(.737*i+.371*s,1.)
			motes.box(p,Vector3.ONE*(.197+.059*sin(i)),CREAM.lerp(ROSE,.087),Basis(Vector3.UP,i))
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/sugar_mist.gdshader")
	_flows.append(mat)
	_dust=motes.attach(root,"Morning flour and oven steam",mat,false)
	_dust.extra_cull_margin=3.19
	var shafts:=Faces.new()
	for j in 6:
		var x:=-19.537+3.794*j
		var width:=.684+.511*cos(j*2.115)
		shafts.quad(Vector3(x,7.741,-14.311),Vector3(x+width,7.741,-14.311),
			Vector3(x+6.974+width*1.982,-1.392,-4.771),Vector3(x+6.974,-1.392,-4.771),CUSTARD)
		shafts.uv.append_array(PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]))
	var sun:=ShaderMaterial.new()
	sun.shader=preload("res://world/oven_sun.gdshader")
	_flows.append(sun)
	_beams=shafts.attach(root,"Pastry window rays",sun)
	_beams.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _crown()->void:
	var z:=-14.329
	# Raised transoms, walnut paneling and enamel pendant lamps.
	blocks.put(-9.736,8.181,z,24.137,.453,.886,CHOCOLATE)
	blocks.put(-9.736,8.079,z+.52,24.171,.142,.179,HONEY)
	blocks.put(-24.235,2.874,z-.549,6.169,11.971,.671,CHOCOLATE)
	for j in 13:
		blocks.put(-21.187+j*1.906,2.395,z+.069,.21,.197,.241,COOKIE)
	for j in 7:
		blocks.put(-21.674-j*.89,2.742,z-.091,.852,11.933,.51,MOCHA if j%3 else BRASS)
	for j in 4:
		var x:=-18.398+j*5.723
		var h:=4.371+.863*sin(j*2.171)
		var p:=Vector3(x,h,z+1.541)
		blocks.beam(p,p+Vector3.UP*5.137,.069,.083,COCOA)
		disk(p,.134,.344,BRASS,8)
		disk(p-Vector3.UP*.206,.278,.242,CHOCOLATE)
		disk(p-Vector3.UP*.346,.431,.192,SHANK)
		disk(p-Vector3.UP*.44,.526,.079,BRASS)
		blocks.glow=2.242
		disk(p-Vector3.UP*.624,.313,.347,LAMP)
		disk(p-Vector3.UP*.815,.241,.151,CREAM)
		blocks.glow=.0
		for s:float in [-1.,1.]:
			blocks.box(p+Vector3(s*.317,-.616,.0),Vector3(.051,.374,.066),BRASS)
	# Glazed tiles and a broad undercounter trim prevent gaps at oblique angles.
	for j in 60:
		blocks.put(-26.917+j*.913,-2.729,z+.41,.891,.836,.817,CHOCOLATE if j%2 else MOCHA)
	# Twin pastry displays frame the vista from the opposite bank.
	for s:float in [-1.,1.]:
		var centre:=Vector3(s*20.83,TABLE,-1.711)
		blocks.frame=framing(centre,-.117*s)
		disk(Vector3.UP*.173,2.22,.277,PISTACHIO,24)
		disk(Vector3.UP*.316,2.166,.123,ALMOND,24)
		disk(Vector3.UP*.893,.261,1.411,BRASS)
		disk(Vector3.UP*1.361,1.58,.227,PISTACHIO,24)
		disk(Vector3.UP*1.48,1.583,.073,TOFFEE,24)
		for j in 12:
			var a:=Basis(Vector3.UP,j*PI/6.)
			var p:=a*Vector3(.0,.414,1.644)
			disk(p,.411,.199,COOKIE,8)
			disk(p+Vector3.UP*.153,.398,.128,CHOCOLATE,8)
			disk(p+Vector3.UP*.307,.424,.172,CARAMEL,8)
			disk(p+Vector3.UP*.519,.316,.221,CREAM,8)
			blocks.box(p+Vector3.UP*.727,Vector3.ONE*.237,CHERRY,a)
		for j in 7:
			var p:=Basis(Vector3.UP,j*TAU/7.)*Vector3(.0,1.567,.99)
			disk(p,.492,.172,COOKIE)
			disk(p+Vector3.UP*.221,.459,.231,SPRINKLES[j%6])
			disk(p+Vector3.UP*.458,.491,.188,ALMOND)
			disk(p+Vector3.UP*.648,.321,.171,CREAM)
			disk(p+Vector3.UP*.82,.167,.176,CHERRY,8)
	blocks.frame=Transform3D.IDENTITY

func set_quality(q:int)->void:
	super.set_quality(q)
	_dust.visible=q>0
	_beams.visible=q>0
	_cream.visible=q>0
