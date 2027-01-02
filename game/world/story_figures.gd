extends "res://world/atelier.gd"
## The figures fold out of the binding and the torn portal. They are book
## furniture, outside the placement surface and independent of combat.
const VELLUM:=Color("fff1cf")
const PARCHMENT:=Color("d6a267")
const SNOW:=Color("fffbf3")
const BRONZE:=Color("8f381b")
const AUREATE:=Color("ffc357")
const RUBY:=Color("ab1732")
const BURGUNDY:=Color("59102b")
const OCEAN:=Color("123068")
const TWILIGHT:=Color("131635")
const BLUE_INK:=Color("165297")
const LAPIS_BLUE:=Color("387cca")
const CYAN:=Color("48d7fb")
const RIME:=Color("a2edff")
const LION:=Vector3(10.391,.0,-5.649)
const WHALE:=Vector3(-7.339,-.781,10.53)
const STAG:=Vector3(5.161,-.788,10.391)
var _folds:=Faces.new()
var _crown:Node3D
var _mouth:Node3D
var _eyes:Node3D
var _ears:Array[Node3D]=[]
var _ship:Node3D
var _tail:Node3D
var _sail:Node3D
var _deer:Node3D
var _antlers:Node3D
var _crest:Node3D
var _starshine:OmniLight3D
var _bound:ShaderMaterial

# A bent crease joins successive tapering hexagons. The warm paper face
# and its folded, darker edge carry separate portrait lighting.
func _fold(a:Vector3,b:Vector3,c:Vector3,r:float,q:float,hue:Color,rim:Color,n:=6,depth:=.79)->void:
	var side:=Vector3.BACK
	var previous:=PackedVector3Array()
	for j in n+1:
		var f:=j/float(n)
		var u:=a.lerp(b,f)
		var w:=b.lerp(c,f)
		var axis:=(w-u).normalized()
		if absf(side.dot(axis))>.939:side=Vector3.RIGHT if absf(axis.x)<.89 else Vector3.UP
		var up:=side.cross(axis).normalized()
		side=axis.cross(up).normalized()
		var size:=lerpf(r,q,pow(f,1.414))
		var hub:=u.lerp(w,f)
		var ring:=PackedVector3Array()
		for k in 8:
			var theta:=TAU*(k+.5)/8.
			ring.append(blocks.frame*(hub+(up*cos(theta)+side*depth*sin(theta))*size))
		for k in 8:
			var next:=(k+1)%8
			var tint:=hue.lerp(rim,.47*f+.41*(k%3)/2.).srgb_to_linear()
			if j==0:
				_folds.triangle(blocks.frame*hub,ring[k],ring[next],tint)
			else:
				_folds.quad(previous[k],ring[k],ring[next],previous[next],tint,.063)
				if j==n:_folds.triangle(blocks.frame*hub,ring[next],ring[k],tint)
		previous=ring

func _folded(host:Node3D,caption:String,mat:Material)->void:
	if not _folds.vertices.is_empty():
		_folds.attach(host,caption,mat)
	_folds=Faces.new()

func _figures()->void:
	_bound=ShaderMaterial.new()
	_bound.shader=preload("res://world/illumination.gdshader")
	_flows.append(_bound)
	_guardian()
	_bookends()
	_whale_ship()
	_glass_stag()
	_folds=null

func _guardian()->void:
	var old:=blocks
	var base:=framing(LION,.432)
	# The outer pair of legs straddles the ribbon. In the middle there is
	# enough vertical clearance for even the taller walkers.
	blocks.frame=base
	for s:float in [-1.,1.]:
		var d:=Vector3(s,1.,1.)
		var shoulder:=Vector3(1.263,1.861,-.236)*d
		var wrist:=Vector3(1.514,.441,1.019)*d
		_fold(shoulder,d*Vector3(1.636,1.047,.517),wrist,.44,.29,VELLUM,SNOW)
		_fold(shoulder+Vector3.UP*.077,shoulder+Vector3(.334*s,-.143,.266),shoulder+Vector3(.439*s,-.841,.421),.586,.172,BRONZE,GOLD)
		for j in 3:
			var a:=shoulder+Vector3(s*.137,.313-.217*j,.237)
			_fold(a,a+Vector3(.611*s,.166,.061),a+Vector3(.661*s,-.477,.354),.271,.037,GOLD,AUREATE,4)
		var cuff:=Basis(Vector3.RIGHT,-.28)
		blocks.box(wrist+Vector3(.0,.151,-.066),Vector3(.689,.324,.651),BRONZE,cuff)
		blocks.box(wrist+Vector3(.0,.177,-.026),Vector3(.743,.197,.704),GOLD,cuff)
		blocks.box(wrist+Vector3(.0,.241,.289),Vector3(.184,.172,.148),AUREATE,Basis(Vector3.BACK,.783))
		blocks.box(wrist+Vector3(.0,-.194,.076),Vector3(.786,.438,.781),VELLUM)
		for i in 4:
			var toe:=wrist+Vector3(.204*(i-1.5),-.26,.447+.067*sin(i))
			blocks.box(toe,Vector3(.193,.31,.376),SNOW)
			_fold(toe,toe+Vector3(.0,.029,.209),toe+Vector3(.0,-.116,.354),.071,.013,GOLD,AUREATE,3)
		# Jagged folded page folds back along the shoulders of the lion.
		for j in range(8):
			var axis:=Basis(Vector3.BACK,s*(.12+.211*j))
			var p:=Vector3(.0,1.461,-.773)+axis*Vector3.UP*2.674
			var left:=Vector3(.0,1.461,-.773)+axis*Vector3(-.376,1.917,.069)
			var right:=Vector3(.0,1.461,-.773)+axis*Vector3(.379,1.917,.073)
			var tip:=p+Vector3(.0,.0,.277+.323*cos(2.174*j))
			var ridge:=left.lerp(right,.55)+Vector3(.0,.0,.473)
			for pair in [[left,ridge],[ridge,right]]:
				_folds.triangle(base*pair[0],base*pair[1],base*tip,VELLUM.srgb_to_linear())
				_folds.triangle(base*pair[1],base*pair[0],base*tip,PARCHMENT.srgb_to_linear())
	blocks.frame=Transform3D.IDENTITY
	_folded(root,"Page tear and paws",_bound)
	# Hinged mantle and lion mask. The white mane is formed from two
	# staggered layers of folded locks, not one sphere around the eyes.
	_crown=Node3D.new()
	_crown.name="Herald"
	root.add_child(_crown)
	blocks=Voxels.new()
	blocks.put(.0,.126,.0,1.957,1.676,1.266,PARCHMENT)
	blocks.put(.0,.174,.306,1.687,1.571,1.073,VELLUM)
	for j in 6:
		var x:=(j-2.5)*.249
		blocks.put(x,.387,.727,.294,1.023-.371*absf(x),.471,SNOW if j%2 else VELLUM)
	blocks.put(.0,-.141,.937,.58,.394,.431,PARCHMENT)
	blocks.put(.0,-.206,1.269,.443,.173,.219,Color("4b2225"))
	blocks.put(.0,-.284,1.283,.256,.129,.159,TWILIGHT)
	blocks.put(.0,-.539,.821,.934,.592,.349,BURGUNDY)
	for i in 2:
		var n:=15-4*i
		for j in n:
			var angle:=TAU*(j+.511*i)/n
			var axis:=Basis(Vector3.BACK,angle)
			var tip:=1.854+.233*cos(4.711*j)-.391*i
			var a:=axis*Vector3(.0,.696,.219+.311*i)
			var b:=axis*Vector3(-.164,1.239,.473+.296*i)
			var c:=axis*Vector3(.131,tip,-.494+.627*i)
			var color:=Color("b77d46") if i==0 else Color("e4b67c")
			_fold(a,b,c,.487-.079*i,.023,color,VELLUM,5)
			_fold(a+Vector3.BACK*.16,b+Vector3.BACK*.379,c+Vector3.BACK*.036,.293,.014,VELLUM,SNOW,4)
	for s:float in [-1.,1.]:
		var d:=Vector3(s,1.,1.)
		blocks.put(.264*s,-.304,1.096,.44,.351,.35,SNOW,Basis(Vector3.BACK,.167*s))
		blocks.put(.674*s,-.009,.791,.341,.557,.431,GOLD,Basis(Vector3.BACK,.327*s))
		blocks.put(.493*s,.126,.961,.736,.337,.149,BRONZE,Basis(Vector3.BACK,.347*s))
		blocks.put(.49*s,.114,1.051,.646,.274,.104,Color("391f2b"),Basis(Vector3.BACK,.371*s))
		_fold(d*Vector3(.079,.233,1.176),d*Vector3(.657,.289,1.211),d*Vector3(1.041,.644,.851),.176,.021,AUREATE,GOLD)
		_fold(d*Vector3(.249,.059,1.121),d*Vector3(.669,-.131,1.167),d*Vector3(.794,-.543,.817),.164,.013,GOLD,PARCHMENT)
		for j in 3:
			var p:=d*Vector3(.361+.079*j,-.197-.063*j,1.224)
			blocks.box(p,Vector3(.043,.047,.069),PARCHMENT)
			_fold(d*Vector3(.416,-.517,.977-.177*j),d*Vector3(.414,-.681,.99-.17*j),d*Vector3(.351,-.884+.066*j,.956-.166*j),.077,.011,VELLUM,SNOW,3)
		for j in 3:
			var start:=d*Vector3(.116+.191*j,.544+.076*j,.967)
			_fold(start,start+Vector3(.397*s,.416,.083),start+Vector3((.37+.131*j)*s,.811,.0),.134,.014,GOLD,AUREATE)
	blocks.put(.0,.516,1.016,.537,.534,.161,GOLD,Basis(Vector3.BACK,PI*.25))
	blocks.put(.0,.513,1.116,.269,.281,.131,AUREATE,Basis(Vector3.BACK,PI*.25))
	blocks.glow=1.561
	blocks.put(.0,.52,1.193,.173,.173,.091,LAMP,Basis(Vector3.BACK,PI*.25))
	blocks.glow=.0
	_fold(Vector3(.0,.431,1.011),Vector3(.0,1.141,1.137),Vector3(.0,1.49,.941),.196,.016,GOLD,AUREATE)
	blocks.attach(_crown,"Lion mask",_bound)
	_folded(_crown,"Royal mane",_bound)
	blocks=Voxels.new()
	for s:float in [-1.,1.]:
		var rot:=Basis(Vector3.BACK,.313*s)
		blocks.glow=2.31
		blocks.box(Vector3(.503*s,.0,.0),Vector3(.371,.177,.084),LAMP,rot)
		blocks.put(.427*s,.013,.047,.129,.143,.067,SNOW)
		blocks.glow=.0
		blocks.put(.51*s,.014,.067,.046,.149,.031,BURGUNDY)
	_eyes=blocks.attach(_crown,"Amber eyes",_bound,false)
	_eyes.position=Vector3(.0,.108,1.142)
	blocks=Voxels.new()
	blocks.put(.0,-.233,.294,1.024,.301,.797,VELLUM)
	blocks.put(.0,-.103,.264,.891,.147,.797,BURGUNDY)
	blocks.put(.0,-.031,.359,.636,.077,.497,RUBY)
	for s:float in [-1.,1.]:
		for j in 4:
			var p:=Vector3(s*(.376-.039*j),-.046,.147+.144*j)
			_fold(p,p+Vector3(.0,.11,.03),p+Vector3(-.059*s,.223,.056),.054,.008,VELLUM,SNOW,3)
		_fold(Vector3(.154*s,-.283,.349),Vector3(.077*s,-.587,.721),Vector3(.0,-.659,.533),.217,.021,VELLUM,SNOW,5)
	_mouth=blocks.attach(_crown,"Lower jaw",_bound)
	_mouth.position=Vector3(.0,-.593,.537)
	_folded(_mouth,"Ivory and chin",_bound)
	for s:float in [-1.,1.]:
		blocks=Voxels.new()
		blocks.put(.0,.134,.0,.394,.511,.248,GOLD,Basis(Vector3.BACK,-.447*s))
		blocks.put(.0,.161,.154,.243,.389,.128,BRONZE,Basis(Vector3.BACK,-.478*s))
		var ear:=blocks.attach(_crown,"Ear",_bound)
		ear.position=Vector3(.953*s,.943,.323)
		_ears.append(ear)
	# Two ribbons unfurl from the pauldron. The custom value is the
	# distance down the cut, so adjoining folds bend together.
	blocks=old
	blocks.frame=base
	for s:float in [-1.,1.]:
		for j in 16:
			var f:=j/15.
			var p:=Vector3(s*(.814+1.49*f),2.312+.59*f+.347*sin(5.163*f),-2.241*f)
			var rot:=Basis(Vector3.UP,-.561*s)*Basis(Vector3.RIGHT,.159*sin(6.491*f))
			blocks.sway=-1.-f
			blocks.box(p,Vector3(.946-.461*f,.087,.314),RUBY if j%3 else BURGUNDY,rot)
			blocks.box(p+rot*Vector3(s*(.416-.227*f),.061,.0),Vector3(.071,.063,.341),GOLD,rot)
	blocks.frame=Transform3D.IDENTITY
	blocks.sway=.0
	accent(base*Vector3(.0,2.131,2.51),2.611,3.541,LAMP,1)

func _bookends()->void:
	for origin:Vector3 in [WHALE,STAG]:
		var size:=2.36 if origin==WHALE else 1.816
		var p:=origin+Vector3.DOWN*.554
		disk(p-Vector3.UP*.603,size*.754,.431,BURGUNDY,20)
		disk(p-Vector3.UP*.673,size*.796,.156,GOLD,20)
		disk(p-Vector3.UP*.764,size*.779,.129,BRONZE,20)
		blocks.frame=framing(p,.0)
		# A leather tongue extends out from the lower board, carrying a
		# hinged page decorated as a plinth. Only the page itself is level.
		blocks.put(.0,-.347,-1.773,1.721,.291,3.537,BURGUNDY)
		for j in 9:
			var angle:=PI*(j-4)/8.
			var rot:=Basis(Vector3.UP,angle)
			blocks.box(rot*Vector3(.0,-.597,size*.741),Vector3(.311,.311,.097),BRASS,rot)
			blocks.box(rot*Vector3(.0,-.593,size*.773),Vector3(.191,.181,.087),AUREATE,rot*Basis(Vector3.BACK,.784))
		blocks.put(.0,-.296,-1.873,1.787,.089,3.579,GOLD)
		for j in 5:
			var r:=size*(.877+.027*j)
			var y:=j*.091-.362
			disk(Vector3.UP*y,r,.124,BRONZE if j<2 else PARCHMENT,20)
			tube(Transform3D(Basis.IDENTITY,Vector3.UP*y),r,.114,.134,GOLD if j%2==0 else VELLUM,24)
		disk(Vector3.UP*.07,size*.912,.119,BLUE_INK if origin==WHALE else Color("3898d3"),20)
		for j in 32:
			var axis:=Basis(Vector3.UP,TAU*j/32.)
			var hinge:=axis*Vector3(.0,.107,size*.934)
			blocks.box(hinge,Vector3(.176*size,.157,.173),VELLUM if j%2 else PARCHMENT,axis)
			blocks.box(hinge+axis*Vector3(.0,-.237,.163),Vector3(.121,.123,.086),GOLD,axis*Basis(Vector3.BACK,.783))
		for s:float in [-1.,1.]:
			blocks.put(s*.714,.137,-1.473,.214,.246,1.916,GOLD)
			blocks.put(s*.719,.271,-1.474,.141,.147,1.929,BRONZE)
		blocks.frame=Transform3D.IDENTITY

func _whale_ship()->void:
	var old:=blocks
	blocks=Voxels.new()
	for i in range(-14,15):
		var f:=(i+.04)/14.62
		var r:=sqrt(maxf(.0,1.-f*f))*(.933+.206*f)
		var x:=f*1.714
		var h:=.14*smoothstep(.0,1.,-f)
		for k in 7:
			var a:=(k-3)/3.17
			var depth:=1.791*r*sqrt(1.-a*a)
			var color:=VELLUM.lerp(SNOW,.213*k) if k<3 else OCEAN.lerp(TWILIGHT,.149*(i%3+2))
			blocks.box(Vector3(x,h+.738*r*a,.0),Vector3(.139,.236*r,depth),color)
			if k==3 and i<5:
				blocks.box(Vector3(x,h-.039,depth*.5),Vector3(.129,.158,.09),OCEAN)
		if i%3==0 and i<13 and i>-8:
			blocks.put(x,h-.412*r,.576*r,.036,.348*r,.227*r,Color("ddbaa9"),Basis(Vector3.RIGHT,.68))
	for side:float in [-1.,1.]:
		blocks.put(.964,.114,.724*side,.27,.29,.12,BRONZE,Basis(Vector3.BACK,.74))
		blocks.glow=2.91
		blocks.put(.961,.143,.816*side,.186,.167,.087,LAMP)
		blocks.glow=.0
		blocks.put(1.016,.226,.856*side,.047,.071,.054,SNOW)
		_fold(Vector3(.617,-.124,.543*side),Vector3(.13,-.271,1.031*side),Vector3(-.616,-.48,1.38*side),.233,.023,OCEAN,LAPIS_BLUE)
	# A tiny lateen rig and a swivelling blue star on the bow.
	disk(Vector3(.0,.696,.0),.673,.157,BRONZE,12)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*.813),.68,.101,.091,AUREATE)
	blocks.put(-.26,1.283,.0,.089,1.537,.091,BRONZE)
	blocks.put(-.26,1.864,.0,1.107,.071,.073,GOLD)
	blocks.put(-.26,2.081,.0,.121,.133,.127,AUREATE,Basis(Vector3.BACK,.786))
	for i in 9:
		var t:=i/8.
		var a:=Basis(Vector3.RIGHT,.281*cos(PI*t))
		blocks.put(-.261,.963+t*.894,.191*sin(PI*t),.949-.036*sin(PI*t),.136,.087,RUBY if i%2 else Color("cf2030"),a)
		for s:float in [-1.,1.]:blocks.put(-.261+s*.463,.963+t*.894,.191*sin(PI*t)+.026,.059,.129,.079,BRONZE,a)
	blocks.glow=.399
	flat_star(Vector3(-.26,1.414,.294),.553,AUREATE)
	blocks.glow=.0
	_ship=blocks.attach(root,"Sailing whale",_bound)
	_folded(_ship,"Whale fins",_bound)
	blocks=Voxels.new()
	_fold(Vector3(.163,.0,.0),Vector3(-.497,.026,.0),Vector3(-.701,.824,.0),.283,.156,OCEAN,TWILIGHT)
	for s:float in [-1.,1.]:
		_fold(Vector3(-.633,.644,.0),Vector3(-.747,1.084,.617*s),Vector3(-.97,1.046,.847*s),.22,.043,OCEAN,LAPIS_BLUE)
		blocks.box(Vector3(-.766,.822,.243*s),Vector3(.271,.247,.519),OCEAN,Basis(Vector3.RIGHT,-s*.391))
	_tail=blocks.attach(_ship,"Whale flukes",_bound)
	_tail.position=Vector3(-1.459,.181,.0)
	_folded(_tail,"Fluke tips",_bound)
	blocks=Voxels.new()
	blocks.put(.373,.13,.0,.991,.146,.11,BRONZE)
	blocks.put(.51,.214,.0,1.517,.046,.041,GOLD)
	blocks.put(.0,.091,.0,.239,.177,.264,GOLD)
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(.597,.114,.0),Vector3(.33,.111,s*.499),.087,.098,BRASS)
		blocks.beam(Vector3(.33,.129,s*.499),Vector3(-.153,.217,.0),.023,.023,VELLUM)
		blocks.glow=1.721
		blocks.beam(Vector3(.986,.231,s*.117),Vector3(1.377,.231,.0),.061,.051,CYAN)
	blocks.glow=.0
	_sail=blocks.attach(_ship,"Star bow",_bound)
	_sail.position=Vector3(.514,.819,.0)
	blocks=old
	blocks.frame=framing(WHALE+Vector3.DOWN*.534,.0)
	for j in 29:
		var spin:=Basis(Vector3.UP,j*TAU/29.)
		var height:=.159+.116*cos(3.823*j)
		var start:=spin*Vector3(.0,.116,1.736)
		blocks.box(start,Vector3(.413,.281,.48),OCEAN,spin)
		var tilt:=spin*Basis(Vector3.BACK,.38*sin(j))
		blocks.box(start+Vector3.UP*height,Vector3(.31,.449,.397),LAPIS_BLUE,tilt)
		if j%3==0:
			var a:=start+Vector3.UP*(height+.191)
			for k in 10:
				var b:=start+Vector3.UP*(height+.274)+spin*Vector3(.191*sin(k*.437),-.201*cos(k*.437),.0)
				blocks.beam(a,b,.12,.131,RIME if k<6 else SNOW)
				a=b
	blocks.frame=Transform3D.IDENTITY
	accent(WHALE+Vector3(.93,.176,1.173),1.923,2.473,CYAN,2)

func _glass_stag()->void:
	var old:=blocks
	blocks=Voxels.new()
	_fold(Vector3(.683,.671,.0),Vector3(.131,.971,.0),Vector3(-.637,.733,.0),.314,.239,RIME,CYAN,7)
	_fold(Vector3(-.417,.817,.0),Vector3(-.763,1.171,.0),Vector3(-.714,1.361,.0),.251,.176,CYAN,RIME,6)
	_fold(Vector3(.521,.873,.0),Vector3(.861,.857,.0),Vector3(1.087,1.353,.0),.129,.011,RIME,SNOW)
	for d:float in [-1.,1.]:
		for s:float in [-1.,1.]:
			var hip:=Vector3(.481*d,.831,.167*s)
			var knee:=Vector3(.423*d+.127*s,.347,.14*s)
			var foot:=Vector3(.54*d+.256*s,.011,.164*s)
			_fold(hip,hip.lerp(knee,.73)+Vector3.LEFT*.069,knee,.151,.077,RIME,CYAN,4)
			_fold(knee,knee.lerp(foot,.57),foot,.087,.043,SNOW,RIME,4)
			blocks.box(foot,Vector3(.169,.166,.117),LAPIS_BLUE)
		for k in 6:
			var p:=Vector3((k-2.5)*.149,.926+.057*cos(k*2.913),.238*d)
			blocks.box(p,Vector3(.081,.084,.081),SNOW,Basis(Vector3.BACK,.81))
	_deer=blocks.attach(root,"Winter fawn",_bound)
	_deer.transform=framing(STAG-Vector3.UP*.396,.371,1.098)
	_folded(_deer,"Blown glass",_bound)
	blocks=Voxels.new()
	_fold(Vector3(.107,.0,.0),Vector3(-.163,.194,.0),Vector3(-.617,-.063,.0),.229,.089,RIME,SNOW)
	blocks.put(-.588,-.04,.0,.117,.113,.147,OCEAN)
	for s:float in [-1.,1.]:
		blocks.put(-.239,.084,.159*s,.069,.063,.046,OCEAN)
		_fold(Vector3(-.033,.094,.113*s),Vector3(.261,.176,.234*s),Vector3(.29,.41,.377*s),.111,.009,CYAN,RIME)
		_fold(Vector3(-.093,.144,.107*s),Vector3(.487,.444,.56*s),Vector3(.444,.993,.737*s),.091,.013,CYAN,SNOW)
		for k in 4:
			var p:=Vector3(-.071+.134*k,.186+.164*k,(.17+.153*k)*s)
			_fold(p,p+Vector3(-.209,.253,.061*s),p+Vector3(-.171,.416+.084*k,.091*s),.069,.011,RIME,SNOW,4)
	_antlers=blocks.attach(_deer,"Snow crown",_bound)
	_antlers.position=Vector3(-.714,1.349,.0)
	_folded(_antlers,"Frost tines",_bound)
	blocks=Voxels.new()
	for i in 17:
		var axis:=Basis(Vector3.UP,TAU*i/17.)
		var h:=.23+.31*absf(sin(1.21*i))
		var start:=axis*Vector3(.0,.0,1.236)
		blocks.box(start+Vector3.UP*h*.37,Vector3(.177,h,.231),CYAN,axis*Basis(Vector3.BACK,.261))
		_fold(start,start+Vector3.UP*.644*h,start+axis*Vector3(.133,1.517*h,.061),.161,.011,RIME,SNOW)
	_crest=blocks.attach(root,"Crown of frost",_bound)
	_crest.position=STAG-Vector3.UP*.344
	_folded(_crest,"Frost points",_bound)
	blocks=old
	accent(STAG+Vector3(.0,.471,.241),3.241,3.217,CYAN,1)
	_starshine=_lights[-1]

func _wind_figurines(t:float)->void:
	var breath:=sin(1.461*t)
	var call:=smoothstep(.49,.994,sin(1.061*t-1.314))
	_crown.transform=framing(LION+Vector3(.021,2.519+breath*.061+.194*call,.843),-.388+.184*cos(.913*t)) * Transform3D(
		Basis(Vector3.RIGHT,-.186-.234*call)*Basis(Vector3.BACK,.053*sin(t*.69)),Vector3.ZERO)
	_mouth.rotation.x=.131+.418*call-.074*breath
	_eyes.scale.y=1.-.921*smoothstep(.959,.999,cos(t*1.481+1.12))
	for i in _ears.size():
		_ears[i].rotation.z=(i*2.-1.)*(.261*sin(t*2.47+.71*i)+.211*call)
	_ship.transform=framing(WHALE+Vector3(.113*cos(.725*t),.184+.073*sin(1.829*t),.0),-.131-.124*cos(.811*t),1.097)
	_ship.rotate_object_local(Vector3.BACK,.087*sin(1.829*t+.473))
	_tail.rotation.z=.247*sin(2.781*t-.91)
	_tail.rotation.x=.343*sin(2.111*t)
	_sail.rotation=Vector3(.0,.316*cos(1.013*t),.147+.081*sin(t*1.71))
	_antlers.rotation=Vector3(.143*cos(2.313*t),.363*cos(.863*t),-.063+.217*sin(1.213*t))
	_crest.rotation.y=-.177*t
	_starshine.light_energy=2.267+.672*cos(2.17*t)
