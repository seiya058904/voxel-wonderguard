extends "res://world/frontier.gd"
## A submersible sorting office. The playable surface stays at sea level
## while the pressure hull, mail tubes and the kraken wrap around it.
const Blocks := preload("res://core/blocks.gd")
const HULL := preload("res://world/bathyal.gdshader")
const PLATES := preload("res://world/bulkhead.gdshader")
const PRESSURE := preload("res://world/pressure_glass.gdshader")
const BOTH := [-1.,1.]
const NIGHT := Color("10142b")
const NAVY := Color("212846")
const COBALT := Color("303d63")
const BLUE := Color("435987")
const ENAMEL := Color("4d758a")
const COPPER := Color("b3530e")
const BRONZE := Color("7d381d")
const SUN := Color("ffa31d")
const GILT := Color("ffb636")
const EDGE := Color("ffe498")
const LENS := Color("ffec9d")
const RUBY := Color("bc1434")
const SCARLET := Color("ee2c32")
const MAROON := Color("681431")
const PARCHMENT := Color("ffefd6")
const CYAN := Color("39d3ef")
const AQUA := Color("abfcff")
const INK := Color("361135")
const SQUID := Color("921237")
const PLUM := Color("bd1438")
const SUCKER := Color("f0684d")
const PEARL := Color("ffe1ba")
const HEAD := Vector3(-10.976,.894,-14.941)
const BEACON := Vector3(.193,0,-6.914)
const LAMP_TOP := Vector3(.193,5.811,-6.914)
var glass := Faces.new()
var foam := Faces.new()
var shafts := Faces.new()
var screws: Array[Node3D] = []
var mail: MultiMeshInstance3D
var marks: Array[PackedFloat32Array] = []
var routes := PackedInt32Array()
var offsets := PackedFloat32Array()
var widths := PackedFloat32Array()
var divers: Array[Node3D] = []
var planes: Array[Node3D] = []
var airscrews: Array[Node3D] = []
var lanterns: Array[Node3D] = []
var sweep: Node3D
var bubbles: Node3D
var conduits: Array[PackedVector3Array] = []

func _draw(ground: Material) -> void:
	(material as ShaderMaterial).shader = HULL
	(ground as ShaderMaterial).shader = PLATES
	terraces(ground,Color("174057"),Color("48979c"),NAVY,NIGHT,.487)
	_capsule()
	_helm()
	_sorting_house()
	_lighthouse()
	_rotors()
	_pipeline()
	_mail_batch()
	_freight()
	_kraken()
	_couriers()
	_abyss()
	var glaze_mat := ShaderMaterial.new()
	glaze_mat.shader = PRESSURE
	_flows.append(glaze_mat)
	var panes := glass.attach(root,"Pressure glass",glaze_mat)
	panes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	panes.extra_cull_margin = 1.621
	sweep = shafts.attach(root,"Beacon rays",glaze_mat)
	sweep.position = LAMP_TOP
	(sweep as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bubbles = foam.attach(root,"Rising bubbles",glaze_mat)
	(bubbles as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(bubbles as GeometryInstance3D).extra_cull_margin = 7.4
	glass = null
	shafts = null
	foam = null
	accent(LAMP_TOP,3.431,5.31,LAMP,1)
	accent(Vector3(-11.61,1.144,-2.42),1.671,3.121,LAMP,2)
	accent(Vector3(12.073,1.261,-1.237),1.731,3.31,LAMP,2)

func set_quality(q: int) -> void:
	super.set_quality(q)
	bubbles.visible = q>0

func _border(p: Vector3,n: Vector3,_tint: Color,_road: float) -> void:
	blocks.box(p+n*.141-Vector3.UP*.121,Vector3(.561,.271,.554),NAVY)

func _ring(at: Vector3,r: float,h: float,w: float,c: Color,n := 14) -> void:
	tube(Transform3D(Basis.IDENTITY,at),r,h,w,c,n)

func _pin(at: Vector3,radius: float,tint: Color) -> void:
	blocks.detail().box(at,Vector3.ONE*radius,tint,Basis(Vector3.BACK,.7854))

func _plaque(at: Vector3,size: float) -> void:
	var old := blocks.frame
	blocks.frame *= framing(at,0.,size)
	for j in range(-4,5):
		var h := 1.197-.097*absf(j)
		blocks.put(j*.236,.407-h*.5,.061,.257,h,.123,MAROON)
		blocks.put(j*.236,.427-h*.5,.134,.252,h-.087,.084,RUBY if j%3 else SCARLET)
		blocks.put(j*.236,.407-h,.13,.273,.077,.147,GILT)
	blocks.put(0,.489,.134,2.479,.121,.131,COPPER)
	blocks.put(0,.553,.151,2.429,.063,.127,GILT)
	for s: float in BOTH:
		blocks.put(1.237*s,.508,.146,.211,.267,.219,GILT)
		for j in 3:
			var a := Basis(Vector3.BACK,s*.423)
			blocks.put(s*(.673-.057*j),.134-j*.099,.219,.634-.137*j,.117,.121,COPPER,a)
			blocks.put(s*(.673-.057*j),.187-j*.099,.263,.591-.137*j,.083,.113,EDGE,a)
	_letter(blocks,Vector3(0,.023,.334),.893)
	blocks.frame = old

func _letter(batch: Voxels,p: Vector3,w: float) -> void:
	batch.box(p,Vector3(w,.613*w,.123*w),PARCHMENT)
	for s: float in BOTH:
		var a := Basis(Vector3.BACK,s*.49)
		batch.box(p+Vector3(s*.231,.124,.071)*w,Vector3(.549,.041,.031)*w,BRONZE,a)
		batch.detail().box(p+Vector3(s*.237,-.169,.073)*w,Vector3(.544,.03,.034)*w,HONEY,a.inverse())
	batch.box(p+Vector3.BACK*.096*w,Vector3(.179,.179,.076)*w,RUBY,Basis(Vector3.BACK,.785))
	batch.detail().box(p+Vector3.BACK*.137*w,Vector3(.113,.113,.034)*w,SCARLET)

func _cabin_light(frame: Transform3D,r: float) -> void:
	var old := blocks.frame
	blocks.frame *= frame*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	disk(Vector3.ZERO,r,.223,BRONZE)
	disk(Vector3.UP*.126,r*.913,.117,GOLD)
	_ring(Vector3.UP*.207,r*.821,.191,r*.137,COPPER,12)
	blocks.glow = 2.17
	disk(Vector3.UP*.214,.761*r,.111,LAMP)
	disk(Vector3.UP*.267,.543*r,.051,LENS)
	blocks.glow = 0.
	for i in 2:
		blocks.put(0,.297,0,.053,.061,r*1.713,BRONZE,Basis(Vector3.UP,i*PI*.5))
	blocks.frame = old

func _lamp(p: Vector3,scale: float) -> void:
	var old := blocks.frame
	blocks.frame *= framing(p,0.,scale)
	blocks.put(0,.173,0,.413,.347,.411,BRONZE)
	blocks.put(0,.231,0,.474,.137,.469,GILT)
	blocks.put(0,.414,0,.246,.313,.241,NAVY)
	blocks.put(0,.611,0,.413,.13,.417,GOLD)
	blocks.glow = 2.617
	blocks.put(0,.871,0,.306,.431,.317,LENS)
	blocks.glow = 0.
	for s: float in BOTH:
		blocks.put(s*.166,.864,.151,.049,.476,.047,COPPER)
		blocks.put(s*.166,.864,-.151,.049,.476,.047,COPPER)
	blocks.put(0,1.11,0,.411,.091,.416,GILT)
	blocks.put(0,1.204,0,.276,.123,.274,COPPER)
	blocks.put(0,1.319,0,.119,.129,.114,GILT)
	blocks.frame = old

func _capsule() -> void:
	# Close the deck with overlapping rows of curved armour. The upper
	# rail follows the original playable polygon without changing tower sites.
	var rails := layout.contour
	for i in rails.size():
		var p := rails[i]
		var q := rails[(i+1)%rails.size()]
		var count := maxi(1,roundi(p.distance_to(q)/2.491))
		for j in count:
			var a := p.lerp(q,j/float(count))
			var b := p.lerp(q,(j+1.)/count)
			var center := a.lerp(b,.5)
			var length := a.distance_to(b)
			var angle := -atan2(b.y-a.y,b.x-a.x)
			var axis := Basis(Vector3.UP,angle)
			if axis.z.dot(Vector3(center.x,0,center.y)) < 0.:
				angle += PI
				axis = Basis(Vector3.UP,angle)
			var rim := Transform3D(axis,Vector3(center.x,0,center.y))
			blocks.frame = rim
			blocks.put(0,-.296,-.126,length+.537,.437,.926,NAVY)
			blocks.put(0,-.087,.191,length+.418,.243,.514,COPPER)
			blocks.put(0,.021,.216,length+.311,.143,.523,GILT)
			blocks.put(0,.114,.197,length+.322,.076,.466,BRONZE)
			blocks.put(0,.087,.469,length+.334,.064,.087,EDGE)
			var side := length*.5
			blocks.put(side,.171,.217,.286,.766,.354,NAVY)
			blocks.put(side,.516,.211,.334,.107,.416,GOLD)
			blocks.put(0,.349,.239,length+.23,.092,.121,GILT)
			if (i+j*2)%3==1:
				_lamp(Vector3(side,.373,.17),1. if center.y<0. else .473)
			if (center.y>3. and center.x<-6.) or center.y<-4.7 or center.x>11.:
				_cabin_light(framing(Vector3(0,-1.323,.291),0.),.491)
			var prev := Vector3(0,-.137,0)
			for level in 6:
				var f := (level+1.)/6.
				var k := f*f
				var next := Vector3(-center.x*.111*k,-.134-5.067*f,-center.y*.617*k)
				var mid := (prev+next)*.5
				var slope := axis.inverse()*(next-prev)
				var tilt := Basis(Vector3.RIGHT,atan2(-slope.z,-slope.y))
				var pose := rim*Transform3D(tilt,axis.inverse()*mid)
				blocks.frame = pose
				var step := length*(1.-.144*k)
				var h := slope.length()
				var tint := NAVY.lerp(BLUE,.191+.323*rng.randf())
				blocks.put(0,0,-.36,step+.533,h+.136,1.091,NIGHT)
				blocks.put(0,0,.143,step+.317,h+.057,.267,tint)
				blocks.put(0,-h*.47,.249,step+.317,.076,.114,COPPER if level in [2,5] else NAVY)
				if (i+j)%2==0:
					blocks.put(step*.457,0,.271,.149,h+.257,.197,BRONZE)
					blocks.put(step*.457,0,.371,.091,h+.217,.071,GOLD)
				for s: float in BOTH: _pin(Vector3(s*step*.379,.329,.287),.081,GILT)
				prev = next
	blocks.frame = Transform3D.IDENTITY
	blocks.put(0,-4.773,0,22.47,1.147,6.017,NIGHT)
	blocks.put(0,-5.337,0,18.14,.461,4.919,COBALT)
	blocks.put(0,-5.579,0,17.741,.143,4.251,COPPER)
	blocks.put(0,-5.814,0,14.119,.367,3.917,NAVY)
	blocks.frame = framing(Vector3(.977,-1.291,7.837),0.,1.441)
	_plaque(Vector3.ZERO,1.)
	blocks.frame = Transform3D.IDENTITY
	_ballast()
	_airmail_border()
	for x in [-8.931,1.233,4.67,7.881]:
		var pos := Vector3(x,-2.947,6.884-.069*absf(x))
		_cabin_light(framing(pos,x*.021),.446)


func _portal(base: Vector3,yaw: float) -> void:
	_gate(framing(base,yaw-.661),true)

func _gate(frame: Transform3D,entry: bool) -> void:
	blocks.frame = frame
	blocks.put(0,.886,-.887,2.947,1.811,1.487,NAVY)
	blocks.put(0,1.891,-.839,2.543,.621,1.374,COBALT)
	blocks.put(0,2.269,-.874,2.177,.163,1.364,GOLD)
	for s: float in BOTH:
		blocks.put(1.136*s,.661,-.163,.526,1.334,1.221,COBALT)
		blocks.put(1.134*s,.661,.471,.357,1.337,.157,COPPER)
		blocks.put(1.119*s,.731,.533,.211,1.283,.113,GILT)
		blocks.put(1.176*s,.147,.071,.621,.297,1.096,BRONZE)
		blocks.put(1.178*s,.364,.071,.649,.141,1.136,GILT)
		blocks.put(1.199*s,1.143,.137,.576,.141,1.117,GOLD)
		blocks.put(1.373*s,.726,.454,.109,.614,.114,BLUE)
		_pin(Vector3(1.114*s,.869,.584),.13,BRONZE)
	for i in range(-7,8):
		var tilt := Basis(Vector3.BACK,i*PI/15.)
		var p := Vector3(0,1.124,0)+tilt*Vector3.UP*1.149
		blocks.box(p,Vector3(.296,.554,.993),NAVY if i%2 else COBALT,tilt)
		blocks.box(p+Vector3.BACK*.471,Vector3(.277,.436,.167),COPPER,tilt)
		blocks.box(p+Vector3.BACK*.561,Vector3(.269,.227,.123),GILT,tilt)
		blocks.box(p+tilt*Vector3(0,-.193,.437),Vector3(.226,.089,.419),SUN,tilt)
		_pin(p+Vector3.BACK*.631,.109,BRONZE)
	for i in range(-4,5):
		var x := i*.195
		var h := 1.119+.771*sqrt(1.-x*x)
		blocks.glow = .977
		blocks.put(x,h*.5,-.061,.201,h,.143,Color("fb4716") if entry else SUN)
		blocks.glow = 1.594
		blocks.put(x,h*.363,.043,.147,h*.714,.063,SUN if entry else LENS)
		blocks.glow = 0.
	blocks.put(0,2.281,.499,.713,.713,.374,BRONZE,Basis(Vector3.BACK,.785))
	_plaque(Vector3(0,2.47,.711),.91)
	blocks.frame = Transform3D.IDENTITY

func _sorting_house() -> void:
	_gate(framing(Vector3(12.134,0,-2.137),-.267,.977),false)
	_furnish()
	blocks.frame = framing(Vector3(-12.237,0,-5.611),.174)
	for i in 3:
		blocks.put(0,.431+i*.949,0,3.416-.41*i,.986,2.146-.113*i,NAVY if i!=1 else COBALT)
		blocks.put(0,.969+i*.94,0,3.477-.41*i,.136,2.213-.111*i,GILT)
	for x in [-1.247,1.247]:
		blocks.put(x,1.436,1.,.293,2.914,.374,BRONZE)
		blocks.put(x,1.436,1.183,.131,2.917,.144,EDGE)
	blocks.put(0,3.076,0,2.451,.257,1.784,COBALT)
	blocks.put(0,3.211,0,2.13,.109,1.519,COPPER)
	_plaque(Vector3(0,2.311,1.316),.924)
	_cabin_light(framing(Vector3(.117,1.076,1.111),0.),.528)
	_lamp(Vector3(0,3.216,0),.84)
	blocks.frame = Transform3D.IDENTITY
	for s: float in BOTH:
		blocks.frame = framing(Vector3(s*8.567,0,-6.063),-.147*s)
		disk(Vector3.UP*.117,1.067,.226,NIGHT,12)
		disk(Vector3.UP*.283,1.026,.163,GILT,12)
		disk(Vector3.UP*.657,.927,.719,COBALT,12)
		_ring(Vector3.UP*.929,.993,.119,.254,COPPER,12)
		_cabin_light(framing(Vector3(0,.631,.873),0.),.267)
		for i in 2:
			var x := -.386+.773*i
			disk(Vector3(x,1.277,0),.314,.883,BLUE,10)
			disk(Vector3(x,1.716,0),.343,.131,GOLD,10)
			disk(Vector3(x,1.914,0),.214,.321,NAVY,10)
			disk(Vector3(x,2.13,0),.284,.147,COPPER,10)
		blocks.frame = Transform3D.IDENTITY

func _add_pane(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tag: float,u: float,v: float,surface: Faces = null) -> void:
	if not surface: surface = glass
	surface.quad(a,b,c,d,Color.WHITE)
	surface.uv.append(Vector2(tag,u))
	surface.uv.append(Vector2(tag,v))
	surface.uv.append(Vector2(tag,v))
	surface.uv.append(Vector2(tag,u))

func _window(i: int,j: int) -> Vector3:
	var a := TAU*j/24.
	var t := i*PI/18.
	var r := maxf(.029,cos(t))
	return Vector3(15.017+3.861*sin(t),-1.311+3.694*r*sin(a),-.494+4.216*r*cos(a))

func _helm() -> void:
	for i in 9:
		for j in 24:
			var a := _window(i,j)
			var b := _window(i+1,j)
			var c := _window(i+1,j+1)
			var d := _window(i,j+1)
			_add_pane(a,b,c,d,1.,0.,0.)
			if j%3==0:
				blocks.beam(a,b,.156,.147,NAVY)
				blocks.beam(a+Vector3.RIGHT*.071,b+Vector3.RIGHT*.071,.071,.077,GILT)
			if i in [0,3,6]:
				blocks.beam(a,d,.271 if i==0 else .141,.173,NAVY)
				blocks.beam(a+Vector3.RIGHT*.091,d+Vector3.RIGHT*.091,.139,.076,GILT)
			if j%3==0 and i in [0,3,6]:
				blocks.box(a,Vector3(.31,.257,.274),BRONZE)
				_pin(a+Vector3.RIGHT*.147,.174,EDGE)
	blocks.put(18.81,-1.311,-.494,.34,.467,.477,GILT)
	for j in range(-4,5):
		var h := j*.277
		blocks.put(15.511,-1.069+h,0,1.441-.024*j*j,.311,6.114-.091*j*j,COBALT)
	for i in 7:
		var z := -2.743+.846*i
		blocks.put(15.711,.061,z,1.427,.184,.591,NAVY)
		blocks.put(15.717,.147,z,1.411,.143,.113,GILT)
	blocks.put(15.526,-1.379,-.494,3.187,.461,6.151,NAVY)
	blocks.put(15.621,-1.071,-.494,2.99,.189,5.961,BRASS)
	for i in 3:
		var p := Vector3(16.431,-.944,-1.991+i*1.284)
		disk(p+Vector3.UP*.417,.339,.823,COBALT)
		disk(p+Vector3.UP*.871,.391,.116,BRONZE)
		_lamp(p+Vector3.UP*.921,.641)
		blocks.box(p+Vector3(.718,.211,0),Vector3(.656,.329,.887),NAVY)
		var a := Basis(Vector3.BACK,.247)
		blocks.box(p+Vector3(.711,.469,0),Vector3(.651,.171,.971),ENAMEL,a)
		blocks.glow = 1.49
		for j in 3:
			blocks.box(p+Vector3(.651,.58,-.283+j*.286),Vector3(.217,.073,.17),CYAN if j<2 else SUN,a)
		blocks.glow = 0.

func _lighthouse() -> void:
	blocks.frame = framing(BEACON,0.)
	for i in 4:
		var r := 1.783-i*.11
		var h := .111+i*.614
		disk(Vector3.UP*(h+.271),r,.61,NAVY if i<3 else COBALT,16)
		disk(Vector3.UP*h,r+.096,.141,BRONZE if i%2 else GILT,16)
	for j in 10:
		var a := Basis(Vector3.UP,j*PI*.2)
		blocks.box(a*Vector3(0,1.26,1.617),Vector3(.191,2.249,.271),BRONZE,a)
		blocks.box(a*Vector3(0,1.26,1.766),Vector3(.091,2.061,.097),GILT,a)
	blocks.put(0,.939,1.733,1.168,1.911,.423,BRONZE)
	blocks.put(0,.947,1.909,.939,1.724,.261,GILT)
	blocks.glow = 1.846
	blocks.put(0,.794,2.014,.743,1.367,.189,LAMP)
	blocks.glow = 0.
	blocks.put(0,.794,2.121,.107,1.381,.067,COPPER)
	blocks.put(0,1.117,2.127,.786,.113,.081,COPPER)
	for s: float in BOTH:
		_cabin_light(framing(Vector3(1.246*s,1.197,1.19),.664*s),.336)
		_lamp(Vector3(s*1.311,1.647,1.211),.616)
	for h in [2.566,4.861]:
		var r := 1.611 if h<3. else 1.311
		disk(Vector3.UP*h,r,.277,NIGHT,18)
		disk(Vector3.UP*(h+.077),r+.037,.113,GILT,18)
		_ring(Vector3.UP*(h+.436),r-.071,.069,.097,COPPER,18)
		_ring(Vector3.UP*(h+.591),r-.071,.071,.094,EDGE,18)
		for j in 12:
			var a := Basis(Vector3.UP,j*PI/6.)
			blocks.box(a*Vector3(0,h+.361,r-.077),Vector3(.093,.543,.094),BRONZE,a)
			_pin(a*Vector3(0,h+.611,r-.077),.146,GILT)
	for i in 6:
		disk(Vector3.UP*(2.936+i*.343),1.171-i*.046,.364,RUBY if i%3 else MAROON,16)
	for j in 8:
		var a := Basis(Vector3.UP,j*PI*.25)
		blocks.beam(a*Vector3(0,2.811,1.119),a*Vector3(0,4.77,.961),.117,.143,COPPER)
		blocks.beam(a*Vector3(0,5.131,.821),a*Vector3(0,6.749,.821),.084,.091,GOLD)
	for s: float in BOTH:
		blocks.put(s*.241,3.844,1.034,.089,1.261,.237,GILT)
	blocks.glow = 1.971
	blocks.put(0,3.871,1.036,.412,.917,.136,LENS)
	blocks.glow = 0.
	blocks.put(0,3.977,1.131,.481,.093,.091,BRONZE)
	blocks.put(0,3.87,1.131,.067,1.017,.071,BRONZE)
	blocks.glow = 2.121
	disk(Vector3.UP*5.831,.508,1.431,LAMP,14)
	disk(Vector3.UP*5.851,.649,.719,LENS,14)
	blocks.glow = 0.
	for h in [5.146,6.513]:
		disk(Vector3.UP*h,.957,.214,COPPER,16)
		disk(Vector3.UP*(h+.117),.991,.087,GILT,16)
	for j in 6:
		var r := .981*sqrt(1.-pow(j/5.471,2.))
		disk(Vector3.UP*(6.711+.151*j),r,.169,SCARLET if j%2 else RUBY,16)
	for i in 8:
		var a := Basis(Vector3.UP,i*PI*.25)
		for j in 5:
			var t := j*PI*.1
			var u := (j+1)*PI*.1
			blocks.beam(a*Vector3(0,6.73+.871*sin(t),1.014*cos(t)),
				a*Vector3(0,6.73+.871*sin(u),1.014*cos(u)),.086,.094,MAROON)
	disk(Vector3.UP*7.767,.196,.238,COPPER)
	blocks.put(0,8.011,0,.097,.601,.099,GILT)
	blocks.put(0,8.231,0,.213,.221,.231,EDGE,Basis(Vector3.BACK,.785))
	for s: float in BOTH:
		blocks.put(s*1.971,1.967,-.579,.071,3.871,.067,GOLD)
		blocks.put(s*1.973,3.947,-.579,.174,.176,.171,SUN)
		for j in 8:
			blocks.sway = .023*j
			blocks.put(s*(2.041+.143*j),3.471+.136*sin(j*.844),-.577,.176,.561,.054,RUBY if j%3 else SCARLET)
		blocks.sway = 0.
	blocks.frame = Transform3D.IDENTITY
	for s: float in BOTH:
		for j in 12:
			var a := Basis(Vector3.RIGHT,j*PI/6.)
			var b := Basis(Vector3.RIGHT,(j+1)*PI/6.)
			_add_pane(a*Vector3(s*.231,.157,0),a*Vector3(s*6.641,1.079,0),
				b*Vector3(s*6.641,1.079,0),b*Vector3(s*.231,.157,0),9.5,0.,1.,shafts)

func _rotors() -> void:
	for s: float in BOTH:
		var center := Vector3(-17.304,-2.141,s*3.791)
		var turbine := framing(center,-.951)
		var bed := turbine*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
		blocks.frame = bed
		for i in 7:
			var r := .913+.137*i
			var pos := Vector3(0,-.566-i*.339,0)
			disk(pos,r,.417,NAVY if i%2 else COBALT,16)
			disk(pos+Vector3.UP*.137,r+.044,.141,GOLD if i in [0,2,6] else BRONZE,16)
		disk(Vector3.DOWN*.327,.431,.611,COPPER)
		for i in 12:
			var a := Basis(Vector3.UP,i*PI/6.)
			blocks.beam(a*Vector3(0,-1.276,1.229),a*Vector3(0,-2.419,1.731),.123,.104,BRONZE)
			_pin(a*Vector3(0,-2.479,1.767),.174,GILT)
		blocks.frame = Transform3D.IDENTITY
		for i in 7:
			var h := -.817-.166*i
			var z := s*(3.117+.141*i)
			blocks.put(-15.073,h,z,.157,.174,.116,COPPER)
		var saved := blocks
		blocks = Voxels.new()
		for i in 5:
			var spin := Basis(Vector3.BACK,i*TAU/5.)
			for j in 8:
				var f := (j+.51)/8.
				var w := .119+sin(f*2.781)*.692
				var angle := spin*Basis(Vector3.UP,.241+.711*f)
				var pos := spin*Vector3(.071-.673*f*f,.171+2.191*f,.071*f)
				blocks.box(pos,Vector3(w,.297,.147),GOLD if j%4 else HONEY,angle)
				blocks.detail().box(pos+angle*Vector3(-w*.419,0,.083),Vector3(.113,.283,.083),EDGE,angle)
			blocks.box(spin*Vector3(0,.43,.116),Vector3(.361,.289,.247),COPPER,spin)
		blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
		disk(Vector3.ZERO,.511,.441,BRONZE)
		disk(Vector3.UP*.211,.463,.261,GILT)
		disk(Vector3.UP*.371,.347,.167,COPPER)
		disk(Vector3.UP*.489,.214,.173,EDGE)
		var fan := blocks.attach(root,"Variable pitch propeller",material,false)
		fan.position = center
		screws.append(fan)
		blocks = saved

func _pipe_body(frame: Transform3D,r: float,h: float,sides: int,tag := 0.) -> void:
	for j in sides:
		var a := Basis(Vector3.UP,TAU*j/sides)
		var b := Basis(Vector3.UP,TAU*(j+1)/sides)
		var p := Vector3(0,0,r)
		var q := Vector3(0,h,r)
		_add_pane(frame*(a*p),frame*(a*q),frame*(b*q),frame*(b*p),tag,0.,1.)

func _track(points: PackedVector3Array,count: int,radius: float) -> void:
	var total := 0.
	var ticks := PackedFloat32Array([0.])
	var line := PackedVector3Array()
	# Round bends so each envelope follows the centre of its glass elbow.
	line.append(points[0])
	for i in range(1,points.size()-1):
		var p := points[i]
		var reach := minf(.82,.43*minf(p.distance_to(points[i-1]),p.distance_to(points[i+1])))
		var a := p+p.direction_to(points[i-1])*reach
		var b := p+p.direction_to(points[i+1])*reach
		for j in 6:
			var f := j/5.
			line.append(a.lerp(p,f).lerp(p.lerp(b,f),f))
	line.append(points[-1])
	for i in range(1,line.size()):
		var a := line[i-1]
		var b := line[i]
		var y := a.direction_to(b)
		var z := y.cross(Vector3.UP if absf(y.y)<.924 else Vector3.LEFT).normalized()
		var frame := Transform3D(Basis(y.cross(z),y,z),a)
		var h := a.distance_to(b)
		_pipe_body(frame,radius,h+.021,10)
		if h>.798:
			for j in ceili(h/1.881):
				var start := frame*Transform3D(Basis.IDENTITY,Vector3.UP*j*h/ceili(h/1.881))
				tube(start,radius*1.279,.243,.159,COPPER,12)
				tube(start,radius*1.341,.119,.137,GILT,12)
				tube(start*Transform3D(Basis.IDENTITY,Vector3.UP*.244),radius*1.173,.097,.119,BRONZE,12)
		if i==line.size()-1:
			var end := frame*Transform3D(Basis.IDENTITY,Vector3.UP*h)
			tube(end,radius*1.301,.374,.157,COPPER,12)
			tube(end,radius*1.379,.134,.164,GOLD,12)
		total += h
		ticks.append(total)
	for i in count:
		routes.append(conduits.size())
		offsets.append(i/float(count))
		widths.append(radius*1.646)
	conduits.append(line)
	marks.append(ticks)

func _mail_batch() -> void:
	# Every moving letter shares one folded mesh. Only the transforms
	# advance and each mounted diorama owns its copy of the instance data.
	var paper := Blocks.new()
	paper.add(Vector3.ZERO,Vector3(1.,.613,.123),PARCHMENT.srgb_to_linear())
	for s: float in BOTH:
		var a := Basis(Vector3.BACK,s*.49)
		paper.add(Vector3(s*.231,.124,.071),Vector3(.549,.048,.031),BRONZE.srgb_to_linear(),a)
		paper.add(Vector3(s*.237,-.169,.073),Vector3(.544,.036,.034),HONEY.srgb_to_linear(),a.inverse())
	paper.add(Vector3.BACK*.096,Vector3(.196,.196,.077),RUBY.srgb_to_linear(),Basis(Vector3.BACK,.785))
	paper.add(Vector3.BACK*.137,Vector3(.117,.117,.034),SCARLET.srgb_to_linear())
	var letters := MultiMesh.new()
	letters.resource_local_to_scene = true
	letters.transform_format = MultiMesh.TRANSFORM_3D
	letters.use_custom_data = true
	letters.mesh = paper.mesh()
	letters.instance_count = routes.size()
	letters.custom_aabb = AABB(Vector3(-13.,-3.,-8.),Vector3(23.,8.,17.5))
	for i in routes.size(): letters.set_instance_custom_data(i,Color(0.,.217,.067,1.))
	mail = MultiMeshInstance3D.new()
	mail.name = "Pneumatic dispatch"
	mail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mail.multimesh = letters
	mail.material_override = material
	root.add_child(mail)

func _pipeline() -> void:
	_track(PackedVector3Array([Vector3(-11.114,1.791,-4.61),Vector3(-8.417,1.791,-5.814),
		Vector3(-8.417,2.944,-5.814),Vector3(-6.81,2.944,-6.934),Vector3(-6.81,1.317,-6.934),
		Vector3(-4.81,1.317,-6.934),Vector3(-4.81,3.896,-6.934),Vector3(-.716,3.896,-6.934)]),5,.423)
	_track(PackedVector3Array([Vector3(-7.967,-2.266,7.931),Vector3(-6.731,-2.266,8.274),
		Vector3(-2.966,-2.266,8.274),Vector3(-2.171,-.711,8.269),Vector3(-.351,-.711,8.269)]),4,.461)
	_track(PackedVector3Array([Vector3(2.269,-.944,8.249),Vector3(5.78,-.944,8.271),
		Vector3(8.761,-.944,7.674)]),4,.433)
	for p in [Vector3(-8.021,-2.266,7.931),Vector3(8.784,-.944,7.674)]:
		blocks.box(p-Vector3.BACK*.591,Vector3(.691,.781,1.163),NAVY)
		blocks.frame = Transform3D(Basis(Vector3.BACK,PI*.5),p)
		disk(Vector3.ZERO,.614,.793,COBALT)
		disk(Vector3.UP*.103,.676,.183,COPPER)
		disk(Vector3.UP*.264,.641,.093,GILT)
		blocks.frame = Transform3D.IDENTITY

func _freight() -> void:
	# Low brass inspection hatches and grids leave the legal build area clear.
	for p: Vector2 in [Vector2(-12.124,1.419),Vector2(-7.373,-2.917),Vector2(-7.146,.861),
		Vector2(-2.91,-.823),Vector2(-2.414,3.511),Vector2(1.946,-2.911),Vector2(2.039,.911),
		Vector2(6.143,-.893),Vector2(7.88,3.774),Vector2(10.057,-1.111),Vector2(-.611,5.839)]:
		if layout.road_distance_squared(p)<1.93 or layout.surface(p)!=0.: continue
		var hub := Vector3(p.x,.014,p.y)
		blocks.box(hub,Vector3(1.383,.041,1.273),COPPER)
		blocks.box(hub+Vector3.UP*.017,Vector3(1.267,.041,1.174),GILT)
		blocks.box(hub+Vector3.UP*.031,Vector3(1.131,.037,1.077),NAVY)
		for j in 7:
			blocks.box(hub+Vector3(.136*(j-3),.06,0),Vector3(.091,.041,.937),ENAMEL)
		for s: float in BOTH:
			for t in BOTH:
				blocks.box(hub+Vector3(s*.597,.063,t*.547),Vector3(.186,.094,.184),COPPER,Basis(Vector3.UP,.784))
				blocks.detail().box(hub+Vector3(s*.597,.124,t*.547),Vector3(.113,.043,.114),EDGE)
	for index in [5,6]:
		var spot := layout.props[index]
		blocks.frame = framing(Vector3(spot.x,0,spot.y),-.31 if index==5 else .237)
		blocks.put(0,.147,0,1.878,.293,1.347,NAVY)
		blocks.put(0,.28,0,1.889,.107,1.359,COPPER)
		blocks.put(0,.347,0,1.856,.067,1.321,GILT)
		for j in 4:
			var v := Vector3((j%2-.5)*.756,.611+j*.041,(-.421 if j<2 else .31))
			if j==2: v = Vector3(.364,1.076,.227)
			blocks.box(v,Vector3(.694,.447,.593),PARCHMENT if j!=2 else PALE)
			blocks.box(v,Vector3(.729,.484,.087),SCARLET)
			blocks.box(v,Vector3(.094,.49,.631),RUBY)
			blocks.box(v+Vector3.UP*.26,Vector3(.204,.076,.197),SCARLET,Basis(Vector3.UP,.738))
		_lamp(Vector3(-.671,.377,-.127),.51)
		blocks.frame = Transform3D.IDENTITY

func _kraken() -> void:
	# The mantle faces the ship. Paired chitin plates leave the hot eyes
	# in deep sockets and the crown follows the rising contour of the skull.
	var saved := blocks
	blocks = backdrop
	blocks.sway = -1.
	blocks.frame = Transform3D(Basis(Vector3.UP,.279)*Basis(Vector3.RIGHT,-.197),HEAD)
	for j in range(-11,12):
		var r := sqrt(1.-pow(j/11.31,2.))
		var crimson := SQUID.lerp(PLUM,.291+.147*sin(j*1.617))
		var p := Vector3(0,.111+.347*j,-.081*j)
		for k in 6:
			var a := Basis(Vector3.UP,k*PI/6.)
			var shape := Basis.from_scale(Vector3(4.292*r,.403,3.147*r))*a
			blocks.box(p,Vector3(.543,1.,2.),crimson,shape)
		for k in 19:
			var a := k*TAU/19.+.291*j
			var point := p+Vector3(4.326*r*sin(a),.03,3.216*r*cos(a))
			blocks.detail().box(point,Vector3(.341,.279,.198),PLUM if k%2 else RUBY,Basis(Vector3.UP,a))
	for s: float in BOTH:
		var prev := Vector3(.091*s,1.417,3.021)
		for ridge in 3:
			var a := Vector3(s*(.367+.229*ridge),2.141,2.96)
			for j in 6:
				var v := Vector3(s*(.347+.181*ridge+.083*j),2.279+j*.276,2.844-.259*j-.041*j*j)
				blocks.beam(a,v,.161,.217,MAROON if ridge!=1 else COPPER)
				blocks.beam(a+Vector3.BACK*.137,v+Vector3.BACK*.137,.083,.087,PLUM if ridge!=1 else GILT)
				a = v
		for j in range(1,10):
			var f := j/9.
			var next := Vector3(.091*s+s*3.711*f,1.461+1.474*sqrt(f),3.021-2.951*f*f-1.097*f)
			blocks.beam(prev,next,.391,.47,BRONZE)
			blocks.beam(prev+Vector3.BACK*.217,next+Vector3.BACK*.217,.274,.271,GILT)
			blocks.box(next+Vector3.BACK*.334,Vector3(.211,.213,.17),EDGE,Basis(Vector3.BACK,.785))
			prev = next
		var orbit := blocks.frame
		blocks.frame *= Transform3D(Basis(Vector3.UP,s*.419)*Basis(Vector3.BACK,s*.277),
			Vector3(1.461*s,.369,2.871))
		blocks.frame *= Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
		disk(Vector3.ZERO,1.428,.597,INK,16)
		disk(Vector3.UP*.344,1.189,.243,MAROON,16)
		_ring(Vector3.UP*.491,1.119,.227,.187,SQUID,16)
		disk(Vector3.UP*.474,.913,.127,NIGHT,16)
		blocks.glow = 1.667
		disk(Vector3.UP*.557,.786,.173,Color("f54d14"),16)
		disk(Vector3.UP*.649,.676,.136,SUN,16)
		disk(Vector3.UP*.711,.501,.104,LENS,16)
		blocks.glow = 0.
		blocks.put(-.094*s,.804,.16,.183,.146,.741,INK)
		blocks.glow = 2.317
		blocks.put(-.249*s,.889,-.089,.189,.087,.181,LENS)
		blocks.glow = 0.
		blocks.frame = orbit
		for i in 8:
			var x := .187+.391*i
			var y := .387+.114*i+.013*i*i
			var z := 3.764+.157*i-.043*i*i
			var a := Basis(Vector3.BACK,s*.527)*Basis(Vector3.UP,s*.261)
			blocks.box(Vector3(x*s,y,z),Vector3(.731,.731,.847),INK,a)
			blocks.box(Vector3(x*s,y+.144,z+.231),Vector3(.679,.641,.621),PLUM,a)
			blocks.box(Vector3(x*s,y+.417,z+.326),Vector3(.486,.211,.379),RUBY,a)
			blocks.detail().box(Vector3(x*s,y+.389,z+.513),Vector3(.327,.114,.14),SQUID,a)
		for j in 4:
			var a := Basis(Vector3.BACK,s*(.691-.11*j))
			blocks.box(Vector3(s*(.364+.411*j),-1.46-.291*j,2.89-.227*j),
				Vector3(.491,2.571,.833),SQUID,a)
	for i in 7:
		var offset := i-3
		var start := Vector3(.419*offset,-.474-.123*absf(offset),3.267-.171*absf(offset))
		for k in 9:
			var f := (k+1.)/9.
			var end := Vector3(.427*offset+.431*offset*f-.274*sin(f*4.78+i),
				-.461-.123*absf(offset)-2.447*f,3.471-.174*absf(offset)+1.41*sin(f*2.214))
			var r := .681-.394*f
			var tangent := end-start
			var a := Basis.looking_at(tangent,Vector3.BACK)
			blocks.box((end+start)*.5,Vector3(r,r*1.11,tangent.length()+.371),SQUID,a)
			blocks.box((end+start)*.5+Vector3.BACK*r*.224,
				Vector3(r*.917,r,tangent.length()+.311),PLUM,a*Basis(Vector3.BACK,.471))
			blocks.detail().box(end+Vector3.BACK*r*.697,Vector3(.137,.147,.14),RUBY)
			start = end
	blocks.put(0,2.096,3.141,.881,1.149,.379,COPPER,Basis(Vector3.BACK,.785))
	blocks.put(0,2.143,3.348,.679,.786,.199,GILT,Basis(Vector3.BACK,.785))
	blocks.put(0,2.126,3.507,.453,.541,.147,SCARLET,Basis(Vector3.BACK,.785))
	blocks.frame = Transform3D.IDENTITY
	blocks.sway = 0.
	_arm([Vector3(-10.,-.714,-14.),Vector3(-8.,-1.144,-12.),Vector3(-6.,-.461,-11.91),
		Vector3(-4.561,2.84,-12.38),Vector3(-2.774,3.334,-13.41),Vector3(-1.591,2.53,-13.26),
		Vector3(-1.394,1.031,-13.29),Vector3(-2.371,.497,-12.971),Vector3(-2.846,.979,-12.994),
		Vector3(-2.449,1.391,-13.037)],1.47,1.)
	_arm([Vector3(-10.,-1.47,-14.),Vector3(-14.17,-1.946,-12.),Vector3(-17.,.274,-11.61),
		Vector3(-19.13,.271,-11.144),Vector3(-20.714,-1.173,-10.784),Vector3(-20.327,-2.44,-9.41),
		Vector3(-19.331,-2.471,-8.84),Vector3(-18.716,-1.911,-8.517),Vector3(-19.196,-1.593,-8.517)],1.33,-1.)
	_arm([Vector3(-10.,-2.074,-14.),Vector3(-6.143,-4.133,-13.41),Vector3(-.716,-4.996,-12.417),
		Vector3(4.387,-1.417,-11.244),Vector3(6.167,.516,-10.941),Vector3(7.937,.447,-10.627),
		Vector3(8.743,-.621,-10.62),Vector3(8.523,-1.574,-10.47),Vector3(7.917,-1.661,-10.176),
		Vector3(7.624,-1.084,-10.174),Vector3(8.031,-1.011,-10.149)],1.31,1.)
	_arm([Vector3(-10.,-1.141,-12.484),Vector3(-9.449,-.11,-11.141),Vector3(-7.791,-.997,-9.471),
		Vector3(-6.341,-3.911,-8.641),Vector3(-7.47,-4.871,-7.47)],.907,-1.)
	_arm([Vector3(-10.161,-1.141,-13.011),Vector3(-11.914,-.71,-11.327),Vector3(-12.891,-1.917,-9.611),
		Vector3(-13.091,-3.771,-7.517),Vector3(-11.811,-5.147,-5.184)],.879,1.)
	_arm([Vector3(-9.541,-3.017,1.616),Vector3(-11.716,-4.931,2.679),Vector3(-14.541,-5.116,3.441),
		Vector3(-16.354,-5.847,5.637),Vector3(-14.991,-4.404,7.637),
		Vector3(-12.637,-1.674,8.731),Vector3(-10.917,-1.411,8.956),Vector3(-9.733,-2.571,9.187),
		Vector3(-10.416,-3.571,9.516),Vector3(-11.111,-3.669,9.47),Vector3(-11.394,-3.097,9.497),
		Vector3(-11.057,-2.994,9.471)],1.084,1.)
	_arm([Vector3(-6.974,-3.531,3.429),Vector3(-6.094,-5.423,5.391),Vector3(-5.634,-6.971,7.367),
		Vector3(-3.743,-7.411,7.718),Vector3(-1.51,-6.721,8.384),Vector3(.266,-6.591,8.411),
		Vector3(1.041,-7.497,8.497),Vector3(.661,-8.414,8.741),Vector3(-.261,-8.441,8.901),
		Vector3(-.469,-7.901,8.914),Vector3(-.027,-7.716,8.711)],1.187,-1.)
	_arm([Vector3(5.931,-3.117,1.431),Vector3(7.491,-5.129,2.711),Vector3(9.774,-5.433,4.976),Vector3(11.537,-4.833,6.571),
		Vector3(12.991,-2.474,7.314),Vector3(14.374,-1.979,7.717),Vector3(15.574,-2.394,8.197),
		Vector3(16.021,-3.614,8.431),Vector3(15.414,-4.129,8.834),Vector3(14.697,-3.749,8.966),
		Vector3(14.973,-3.237,8.874)],1.097,1.)
	blocks = saved

func _arm(points: Array[Vector3],radius: float,side: float) -> void:
	var line := PackedVector3Array()
	var total := .0
	for i in points.size()-1:
		var p := points[i]
		var q := points[i+1]
		var n := maxi(3,ceili(p.distance_to(q)/.337))
		for j in n:
			var v := p.cubic_interpolate(q,points[maxi(i-1,0)],points[mini(i+2,points.size()-1)],j/float(n))
			if not line.is_empty(): total += line[-1].distance_to(v)
			line.append(v)
	total += line[-1].distance_to(points[-1])
	line.append(points[-1])
	var arc := .0
	var cup := 0.
	var count := 0
	for i in line.size()-1:
		var p := line[i]
		var q := line[i+1]
		var segment := p.distance_to(q)
		var f := arc/total
		var r := radius*(1.-pow(f,1.317))+.061
		var y := p.direction_to(q)
		var normal := Vector3(.11,-.234,1.)
		var x := y.cross(normal).normalized()
		var z := x.cross(y)
		var axis := Basis(x,y,z)
		var mid := (p+q)*.5
		blocks.sway = -2.-smoothstep(.11,.91,f)
		blocks.frame = Transform3D(axis,mid)
		var h := segment+minf(.537,r*.521)
		blocks.put(0,0,0,1.894*r,h,1.221*r,SQUID)
		blocks.put(0,0,0,1.497*r,h+.014,1.792*r,PLUM if i%4 else SQUID)
		blocks.put(0,0,.166*r,1.074*r,h+.026,1.684*r,RUBY if i%3 else PLUM)
		blocks.put(0,0,-r*.184,1.166*r,h+.029,1.666*r,SQUID)
		var turn := Basis(Vector3.UP,side*.497)
		blocks.box(turn*Vector3(0,0,r*.917),Vector3(.981*r,h+.047,.211*r),SUCKER,turn)
		blocks.box(turn.inverse()*Vector3(0,0,r*.936),Vector3(.421*r,h+.041,.194*r),BRONZE,turn.inverse())
		blocks.box(turn.inverse()*Vector3(0,0,r*1.019),Vector3(.176*r,h+.046,.139*r),GILT,turn.inverse())
		if arc>=cup and r>.137:
			var at := turn*Vector3(0,0,r*1.081)
			var up := turn*Basis(Vector3.RIGHT,PI*.5)
			var mark := Basis(Vector3.UP,count*.11)
			var size := r*.323
			blocks.box(at,Vector3(size*1.741,size*.61,size*1.741),PEARL,up*mark)
			blocks.box(at,Vector3(size*1.677,size*.637,size*1.677),PEARL,up*mark*Basis(Vector3.UP,.785))
			blocks.box(at+up*Vector3.UP*size*.337,Vector3(size*.997,size*.106,size*1.04),BRONZE,up*mark)
			blocks.detail().box(at+up*Vector3.UP*size*.396,Vector3(size*.741,size*.097,size*.741),INK,up*mark)
			for j in 4:
				var lip := up*Basis(Vector3.UP,j*PI*.25)
				blocks.detail().box(at+up*Vector3.UP*size*.214,Vector3(size*.746,size*.233,size*1.931),PEARL,lip)
				blocks.detail().box(at+up*Vector3.UP*size*.371,Vector3(size*.359,size*.171,size*.971),BRONZE,lip)
			blocks.detail().box(turn.inverse()*Vector3(0,0,r*1.088),Vector3(r*.357,r*.414,r*.11),EDGE,turn.inverse()*Basis(Vector3.BACK,.785))
			count += 1
			cup = arc+maxf(.263,size*2.113)
		arc += segment
	blocks.frame = Transform3D.IDENTITY
	blocks.sway = 0.

func _couriers() -> void:
	# Three brass-helmeted messengers pass beneath the keel. The hose,
	# cylinder, visor frame and seal are all attached to the moving body.
	var saved := blocks
	for i in 3:
		blocks = Voxels.new()
		blocks.put(-.211,-.134,0,.717,.524,.511,NAVY)
		blocks.put(-.173,-.137,0,.536,.603,.546,RUBY)
		blocks.put(-.359,-.141,0,.143,.633,.573,GILT)
		blocks.put(-.327,.224,0,.787,.219,.364,COBALT)
		blocks.put(-.34,.279,0,.609,.211,.376,PARCHMENT)
		for s: float in BOTH: blocks.put(-.346+s*.197,.273,0,.081,.254,.404,BRONZE)
		for j in range(-3,4):
			var r := .379*sqrt(1.-pow(j/3.477,2.))
			disk(Vector3(.221,.173+j*.11,.077),r,.123,COPPER if j%3 else GILT,10)
		_cabin_light(framing(Vector3(.379,.189,.334),.593),.247)
		disk(Vector3(.221,.563,.077),.123,.077,BRONZE,8)
		for s: float in BOTH:
			var arm := Vector3(-.069,-.083,s*.216)
			var palm := Vector3(.471,-.187,.274*s+.096)
			blocks.beam(arm,palm,.131,.171,BRONZE)
			blocks.box(palm,Vector3(.164,.157,.144),NAVY)
			var knee := Vector3(-.726,-.211+s*.141,.197*s)
			blocks.beam(Vector3(-.434,-.214,.131*s),knee,.153,.176,COBALT)
			blocks.sway = 2. if s<0. else 3.
			blocks.beam(knee,knee+Vector3(-.331,.086*s,.121*s),.143,.141,NIGHT)
			blocks.box(knee+Vector3(-.423,.117*s,.121*s),Vector3(.561,.126,.253),GOLD,Basis(Vector3.BACK,-s*.277))
			blocks.sway = 0.
		_letter(blocks,Vector3(.731,-.161,.147),.721)
		var diver := blocks.attach(root,"Dive post",material,false)
		divers.append(diver)
	for i in 2:
		blocks = Voxels.new()
		blocks.put(0,0,0,1.931,.369,.487,SCARLET)
		blocks.put(-.811,.093,0,.817,.284,.316,RUBY)
		blocks.put(-1.114,.249,0,.341,.514,.117,SCARLET,Basis(Vector3.BACK,.437))
		blocks.put(-.996,.137,0,.491,.091,.981,PARCHMENT)
		blocks.put(-.141,.179,0,.683,.303,.361,BLUE)
		blocks.put(.047,.244,0,.191,.237,.391,AQUA)
		for s: float in BOTH:
			blocks.put(.171,.189+s*.336,0,.633,.109,2.581,SCARLET)
			blocks.put(.163,.187+s*.336,0,.549,.126,2.477,RUBY)
			blocks.put(.174,.171+s*.336,0,.571,.139,.413,PARCHMENT)
			blocks.put(.169,.176,s*1.031,.074,.749,.066,GOLD)
			blocks.put(.41,-.207,s*.296,.17,.341,.147,BRONZE,Basis(Vector3.BACK,.243))
			blocks.put(.446,-.417,s*.303,.269,.267,.131,NIGHT)
			blocks.put(.446,-.417,s*.364,.149,.149,.091,EDGE)
		blocks.put(.814,.014,0,.316,.461,.536,PARCHMENT)
		blocks.put(.979,.014,0,.171,.371,.417,COPPER)
		var plane := blocks.attach(root,"Abyssal airmail",material,false)
		planes.append(plane)
		blocks = Voxels.new()
		blocks.put(0,0,0,.211,.247,.239,GILT)
		blocks.put(0,0,0,.093,1.178,.114,GOLD)
		blocks.put(0,0,0,.097,.114,1.178,GOLD)
		var prop := blocks.attach(plane,"Courier airscrew",material,false)
		prop.position = Vector3(1.139,.011,0)
		airscrews.append(prop)
	for i in 3:
		var bottle := i==2
		var at := [Vector3(12.713,2.646,-9.917),Vector3(14.344,3.579,-9.861),Vector3(13.187,-4.637,8.531)][i] as Vector3
		var start := Vector3(at.x,9.71+i*1.141,at.z) if not bottle else Vector3(13.671,-2.179,7.914)
		if not bottle:
			blocks = saved
			for j in 5:
				var r := .491*sqrt(1.-pow((j-2.)/2.41,2.))
				disk(start+Vector3.UP*(.113+.211*j),r,.237,SCARLET if j!=2 else PARCHMENT,10)
			disk(start,.217,.161,COPPER,8)
			disk(start+Vector3.UP*1.061,.179,.147,GILT,8)
			_lamp(start+Vector3.UP*1.107,.541)
		saved.beam(start,at,.044,.056,BRONZE)
		var n := 21 if not bottle else 13
		for j in n:
			saved.detail().box(start.lerp(at,(j+.5)/n),Vector3(.091,.171,.091),GILT,Basis(Vector3.BACK,.461))
		blocks = Voxels.new()
		disk(Vector3.ZERO,.214,.194,GOLD,10)
		disk(Vector3.DOWN*.173,.327,.114,COPPER,10)
		if bottle:
			for j in 8:
				var a := Basis(Vector3.UP,j*PI*.25)
				blocks.beam(a*Vector3(0,-.17,.247),a*Vector3(0,-.614,.581),.071,.093,GILT)
				blocks.beam(a*Vector3(0,-.614,.581),a*Vector3(0,-1.457,.584),.071,.074,EDGE)
			_letter(blocks,Vector3(0,-.916,.129),.917)
			_ring(Vector3(0,-.594,0),.601,.089,.077,EDGE,10)
			disk(Vector3(0,-1.491,0),.619,.107,GILT,10)
			blocks.glow = 1.784
			disk(Vector3(0,-1.397,0),.511,.087,LAMP,10)
			blocks.glow = 0.
		else:
			for j in 8:
				var a := Basis(Vector3.UP,j*PI*.25)
				blocks.beam(a*Vector3(0,-.199,.277),a*Vector3(0,-.477,.61),.071,.086,BRONZE)
				blocks.beam(a*Vector3(0,-.477,.61),a*Vector3(0,-1.381,.61),.071,.076,GILT)
			disk(Vector3.DOWN*1.431,.714,.171,COPPER)
			_ring(Vector3.DOWN*1.277,.694,.114,.147,GILT)
			_ring(Vector3.DOWN*.507,.673,.114,.133,GOLD)
			_lamp(Vector3.DOWN*1.387,.927)
		var cage := blocks.attach(root,"Lantern courier",material,false)
		cage.position = at
		lanterns.append(cage)
	blocks = saved

func _bubble(p: Vector3,r: float,stream := -1.) -> void:
	var x := Vector3.RIGHT*.001
	var y := Vector3.UP*.001
	var tag := 100.+rng.randf()*41.471 if stream<0. else 150.+stream
	foam.quad(p-x-y,p-x+y,p+x+y,p+x-y,Color.WHITE)
	var n := foam.colors.size()
	foam.colors[n-4] = Color(0,0,0)
	foam.colors[n-3] = Color(0,1,0)
	foam.colors[n-2] = Color(1,1,0)
	foam.colors[n-1] = Color(1,0,0)
	for j in 4: foam.uv.append(Vector2(tag,r))

func _jelly(at: Vector3,r: float,tag: float) -> void:
	for i in 18:
		var a := Basis(Vector3.UP,TAU*i/18.)
		var b := Basis(Vector3.UP,TAU*(i+1)/18.)
		for j in 7:
			var t := j*PI/14.
			var u := (j+1)*PI/14.
			var p := Vector3(0,sin(t)*r*.781,r*maxf(.029,cos(t)))
			var q := Vector3(0,sin(u)*r*.781,r*maxf(.029,cos(u)))
			_add_pane(at+a*p,at+a*q,at+b*q,at+b*p,tag,sin(t),sin(u))
			if j<5 and i%2==0:
				var e := Vector3(.037*r,0,0)
				var f := Vector3(0,-.193*r,0)
				_add_pane(at+a*(p-e+f),at+a*(q-e+f),at+a*(q+e+f),at+a*(p+e+f),tag,sin(t),sin(u))
		if i%3==2: continue
		var length := r*rng.randf_range(1.173,2.274)
		var last := at+a*Vector3(0,.031,r*.717)
		for j in 10:
			var f := (j+1.)/10.
			var end := at+a*Vector3(.243*r*sin(4.77*f+i),-f*length,r*(.714+.217*sin(f*5.13+i)))
			var w := Vector3.RIGHT*r*(.046-.029*f)
			_add_pane(last-w,end-w,end+w,last+w,tag,-j*.1,-f)
			last = end

func _abyss() -> void:
	# Keep the tiny airmail wake on the same clock as the moving planes.
	for i in 2:
		var origin := Vector3(5.637+3.019*i,3.476-.814*i,-12.187)
		for j in 51:
			_bubble(origin,.041+.034*absf(sin(j*3.117)),i+(j+.17)/51.)
	_jelly(Vector3(17.619,3.717,-10.371),1.521,2.)
	_jelly(Vector3(18.131,-4.731,9.116),1.416,3.)
	_jelly(Vector3(5.111,-6.396,8.441),.961,4.)
	_jelly(Vector3(19.337,-.619,-6.621),.627,5.)
	_jelly(Vector3(4.342,1.837,-15.517),.593,6.)
	for i in 19:
		var a := i*TAU/19.
		var p := Vector3(18.714*sin(a),-8.137+rng.randf_range(-2.1,1.93),9.116*cos(a))
		if i<6: p = Vector3(-16.713,-4.771,(i-3)*1.711)
		if i>14: p = Vector3(-14.11+(i-15)*4.,-.61,-13.10)
		for j in 31:
			var delta := Vector3(rng.randf_range(-.761,.761),rng.randf_range(-1.71,2.611),rng.randf_range(-.741,.741))
			_bubble(p+delta,rng.randf_range(.057,.181))
	for s: float in BOTH:
		for j in 14:
			var p := Vector3(s*(10.326+.961*j),-10.311+sin(j*.791)*.536+.273*j,8.311+.176*j)
			var h := 1.697+1.311*sin(.317*j)
			backdrop.box(p-Vector3.UP*3.931,Vector3(3.731,h+8.531,5.761),INK,Basis(Vector3.BACK,s*.163))
			for branch in 4:
				var offset := Vector3(rng.randf_range(-1.337,1.337),rng.randf_range(-.796,.127),rng.randf_range(-1.639,1.633))
				var r := rng.randf_range(.377,.97)
				var rock := Basis(Vector3.UP,.411*branch)*Basis(Vector3.BACK,r*.573)
				backdrop.box(p+offset,Vector3(1.471,1.744,1.747)*r,SQUID.lerp(INK,r*.94),rock)
				backdrop.box(p+offset+Vector3.DOWN*1.19,Vector3(1.717,2.614,1.79)*r,NAVY,rock)
			for k in 6:
				var q := p+Vector3(rng.randf_range(-1.117,1.171),.11+h*.5,rng.randf_range(-1.1,1.11))
				var tint := PLUM if k%2 else RUBY
				backdrop.beam(q,q-Vector3.UP*.756,.197,.224,SQUID)
				backdrop.sway = .051 if k%3 else .0
				for branch in 3:
					var d := Vector3(rng.randf_range(-.271,.276),rng.randf_range(.219,.431),.171)
					backdrop.beam(q,q+d,.139,.171,tint)
					backdrop.beam(q+d,q+d*1.36+Vector3.RIGHT*.231,.097,.116,SUCKER)
					q += d
				backdrop.sway = 0.
				if k%3==0:
					backdrop.glow = .793
					backdrop.box(q,Vector3(.241,1.016,.277),CYAN,Basis(Vector3.BACK,.291*s))
					backdrop.box(q+Vector3(-.159*s,.492,0),Vector3(.186,.247,.217),AQUA,Basis(Vector3.BACK,.776*s))
					backdrop.glow = 0.
				else:
					for n in 6:
						var a := Basis(Vector3.UP,n*TAU/6.)
						var v := q+a*Vector3(0,.131+.147*sin(n),.271)
						backdrop.beam(q,v,.169,.214,SQUID if n%2 else RUBY)
						backdrop.detail().box(v,Vector3(.221,.123,.179),SUCKER,a)
		var ridge := Vector3(18.71*s,-12.641,11.944)
		for i in 14:
			var p := ridge+Vector3(s*(i-7)*.971,.469*(i-7),-.611*sin(i))
			var angle := Basis(Vector3.BACK,s*.463)
			backdrop.box(p,Vector3(1.797,2.677,3.711),NAVY,angle)
			backdrop.box(p+Vector3(0,.897,1.341),Vector3(1.463,1.014,.963),INK,angle)
			for j in 4:
				var q := p+Vector3(s*(j-2)*.39,.911+.37*sin(i*2.41+j),1.876)
				backdrop.box(q,Vector3(.441,.52,.481),SQUID.lerp(INK,.214*j),angle)

func _airborne() -> void:
	for i in 3:
		var anchor := [Vector3(9.147,-5.67,7.744),Vector3(14.477,-1.317,-13.261),
			Vector3(-6.117,-6.16,-11.317)][i] as Vector3
		for j in 21:
			var f := (j-10)/10.
			var p := anchor+Vector3(4.43*f,.977*f+rng.randf_range(-.711,.711),rng.randf_range(-1.017,1.061))
			var angle := Basis(Vector3.BACK,.237+.224*cos(j*4.91))
			var r := rng.randf_range(.491,1.041)
			backdrop.sway = -5.-i*.297-j*.071
			backdrop.glow = .371
			backdrop.box(p,Vector3(.61,.147,.151)*r,ENAMEL,angle)
			backdrop.box(p+Vector3.UP*.024*r,Vector3(.397,.211,.131)*r,AQUA,angle)
			for s: float in BOTH:
				backdrop.box(p+angle*Vector3(-.361,.044*s,0)*r,Vector3(.241,.069,.061)*r,
					CYAN,angle*Basis(Vector3.BACK,-s*.531))
			backdrop.glow = 0.
			backdrop.sway = 0.

func animate(t: float) -> void:
	super.animate(t)
	sweep.rotation.y = 1.547+.47*sin(t*1.11)
	for i in screws.size():
		var direction := -1. if i==0 else 1.
		screws[i].basis = Basis(Vector3.UP,-.951)*Basis(Vector3.BACK,direction*t*3.771)
	for i in routes.size():
		var line := conduits[routes[i]]
		var ticks := marks[routes[i]]
		var arc := ticks[-1]
		var dist := fposmod(t*1.341+offsets[i]*arc,arc)
		var j := clampi(ticks.bsearch(dist,false),1,line.size()-1)
		var d := line[j]-line[j-1]
		var p := line[j-1]+d*inverse_lerp(ticks[j-1],ticks[j],dist)
		var pose := Basis(Vector3.BACK,atan2(d.y,d.x)).scaled(Vector3.ONE*widths[i])
		mail.multimesh.set_instance_transform(i,Transform3D(pose,p))
	for i in divers.size():
		var at := [Vector3(-9.711,-5.691,8.561),Vector3(2.741,-5.661,8.217),
			Vector3(6.774,-4.181,8.217)][i] as Vector3
		var u := t*.677+i*2.417
		divers[i].position = at+Vector3(1.271*sin(u),.279*sin(u*1.447),.561*cos(u))
		divers[i].rotation = Vector3(-.361,.231*cos(u),.394+.13*sin(u*1.79))
	for i in planes.size():
		var u := t*.496+i*.897
		planes[i].position = Vector3(5.637+3.019*i+1.644*sin(u),3.476-.814*i+.361*cos(u*1.83),-12.187+.763*cos(u))
		planes[i].rotation = Vector3(-.241+.211*sin(2.*u),-.417,.147+.084*cos(u))
		airscrews[i].rotation.x = t*16.991
	for i in lanterns.size():
		lanterns[i].rotation.z = (-.417 if i==2 else .0)+.113*sin(t*1.53+i*.73)

func _ballast() -> void:
	# Paired skids and the lower keel close the shell under the propeller shafts.
	for s: float in BOTH:
		var p := Vector3(0,-4.637,3.413*s)
		blocks.box(p,Vector3(19.791,1.377,1.471),NAVY)
		blocks.box(p+Vector3.DOWN*.527,Vector3(18.974,.207,1.721),COPPER)
		blocks.box(p+Vector3.DOWN*.511,Vector3(18.961,.081,1.801),GILT)
		for x in range(-9,10,3):
			blocks.box(p+Vector3.RIGHT*x,Vector3(.247,1.413,1.614),BRONZE)
			blocks.box(p+Vector3.RIGHT*x,Vector3(.103,1.444,1.691),GILT)
		for j in 7:
			var x := s*(9.561+.664*j)
			var h := .381+j*.16
			blocks.put(x,-3.76+h,0,.827,2.746-h,6.541-.161*j,COBALT)
			blocks.put(x,-4.394+h,0,.463,.297,7.211-.161*j,BRONZE)
			blocks.put(x,-4.391+h,0,.168,.294,7.29-.161*j,GILT)
		var tail := Vector3(-15.071,-2.191,3.914*s)
		blocks.box(tail,Vector3(2.671,1.731,1.811),NAVY)
		blocks.box(tail+Vector3.UP*.843,Vector3(2.653,.239,1.791),BRONZE)
		blocks.box(tail+Vector3.UP*.931,Vector3(2.637,.117,1.826),GILT)
		for k in 2:
			blocks.box(tail+Vector3(-.871+1.737*k,0,.874),Vector3(.219,1.816,.269),BRONZE)
			blocks.box(tail+Vector3(-.871+1.737*k,0,1.031),Vector3(.084,1.837,.091),GILT)
		for j in 7:
			blocks.box(tail+Vector3(-.871+.261*j,.374,.914),Vector3(.123,.671,.166),BLUE)
	for i in range(-7,8,2):
		var p := Vector3(i,-4.517,3.741)
		blocks.box(p,Vector3(1.687,.58,.511),NAVY)
		_pin(p+Vector3.BACK*.297,.161,COPPER)

func _airmail_border() -> void:
	# Inlaid red and blue edge stamps on both sides of the postal route.
	for i in layout.path.size()-1:
		var a := layout.path[i]
		var b := layout.path[i+1]
		var p := layout.path[maxi(0,i-1)]
		var q := layout.path[mini(i+2,layout.path.size()-1)]
		var t0 := p.direction_to(b)
		var t1 := a.direction_to(q)
		var n0 := Vector3(t0.y,0,-t0.x)
		var n1 := Vector3(t1.y,0,-t1.x)
		var tint := RUBY if i%4==0 else Color("1947b1") if i%4==2 else PARCHMENT
		for s: float in BOTH:
			var u := Vector3(a.x,.061,a.y)+n0*(s*.641)
			var v := Vector3(b.x,.061,b.y)+n1*(s*.641)
			blocks.beam(u,v,.119,.017,tint)
			blocks.detail().beam(u-n0*s*.071,v-n1*s*.071,.023,.019,BRASS)

func _furnish() -> void:
	for s: float in BOTH:
		var hub := Vector3(11.47*s,0,-5.716)
		blocks.frame = framing(hub,-.137*s)
		blocks.put(0,.121,0,2.177,.273,1.766,NAVY)
		blocks.put(0,.283,0,2.247,.131,1.887,GOLD)
		if s>0.:
			blocks.put(0,1.141,-.071,1.917,1.631,1.467,COBALT)
			blocks.put(0,1.127,.611,1.661,1.371,.191,NIGHT)
			for row in 2:
				for col in 3:
					var point := Vector3((col-1)*.512,.831+.569*row,.724)
					blocks.box(point,Vector3(.476,.507,.071),BRONZE)
					_letter(blocks,point+Vector3.BACK*.057,.371)
			blocks.put(0,2.041,-.063,2.217,.243,1.719,COPPER)
			blocks.put(0,2.149,-.067,2.241,.117,1.794,GILT)
			blocks.put(0,2.261,-.044,1.91,.221,1.463,BLUE)
			for i in 3:
				var at := Vector3(-.591+i*.584,2.414,-.073)
				disk(at,.237,.277,COPPER,8)
				disk(at+Vector3.UP*.113,.271,.111,EDGE,8)
		blocks.frame = Transform3D.IDENTITY
		# The two door frames carry a service catwalk and a clutch of pipes.
		var frame := framing(Vector3(11.97*s,0,-2.441),-.267 if s>0. else .77)
		blocks.frame = frame
		blocks.put(0,2.371,-.997,1.861,.189,1.033,COBALT)
		for i in 5:
			blocks.put((i-2)*.204,2.587,-.963,.111,.176,.789,BLUE)
		for side in BOTH:
			blocks.put(1.537*side,.86,-.711,.167,.934,.937,NAVY)
			blocks.put(1.627*side,.864,-.731,.109,.671,.669,BRONZE)
			blocks.put(1.681*side,.864,-.731,.094,.553,.537,COBALT)
			for j in 3: blocks.put(1.73*side,.721+j*.156,-.711,.071,.071,.347,GILT)
		blocks.put(0,2.441,-.976,1.774,.141,.87,NAVY)
		for side in BOTH:
			blocks.put(1.491*side,.791,-.791,.114,1.417,.777,GOLD)
			blocks.put(1.544*side,1.361,-.796,.137,.151,.836,COPPER)
			blocks.put(1.544*side,.331,-.796,.131,.133,.836,BRONZE)
			blocks.put(.676*side,2.536,-.957,.246,.267,.717,BRONZE)
			blocks.put(.676*side,2.676,-.957,.314,.084,.771,GILT)
		blocks.frame = Transform3D.IDENTITY
	blocks.frame = framing(Vector3(-13.849,0,-3.163),.477)
	blocks.put(0,.784,-.471,1.371,1.584,1.491,NAVY)
	blocks.put(0,1.519,-.474,1.427,.177,1.541,GOLD)
	disk(Vector3(0,1.691,-.471),.574,.137,NAVY)
	disk(Vector3(0,1.823,-.471),.439,.214,BRONZE)
	disk(Vector3(0,1.977,-.471),.384,.181,GILT)
	_lamp(Vector3(0,2.079,-.47),.794)
	for j in 3:
		blocks.put(-.436+.443*j,.683,.281,.137,1.149,.114,BRONZE)
	_cabin_light(framing(Vector3(0,.847,.391),0.),.419)
	blocks.frame = Transform3D.IDENTITY
	blocks.frame = framing(BEACON,0.)
	for s: float in BOTH:
		var x: float = s*2.097
		blocks.put(x,.491,-.619,.991,.979,1.576,NAVY)
		blocks.put(x,.996,-.619,1.013,.131,1.637,GILT)
		for j in 3:
			blocks.put(x+(j-1)*.261,.467,.166,.147,.561,.133,COPPER)
		_cabin_light(framing(Vector3(x,.557,.191),0.),.281)
	for h in [.221,.391,.579]:
		blocks.put(0,h,2.183-h*.631,1.377,.177,.417,BRONZE)
		blocks.put(0,h+.071,2.183-h*.631,1.416,.057,.447,GILT)
	blocks.frame = Transform3D.IDENTITY
