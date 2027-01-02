extends "res://world/atelier.gd"
## The bell-keeper's house shares a foundation with the mill. The wheel is
## rigged at its axle; the vanes and both rims share one instanced draw.
const Streams := preload("res://world/streams.gd")
const TILES := [Color("d93920"), Color("ac231c"), Color("bb241c"), Color("df4328"), Color("d62418")]
const TIMBER := Color("65341f")
const WARM := Color("ffe2ac")
const GATE := Color("dcc2a5")
const HOUSE := Vector3(11.62, 0, -5.99)
const AXLE := Vector3(2.43, 0.806, 1.08)

var house_frame := Transform3D(Basis(Vector3.UP, -0.58), HOUSE)
var upper := house_frame * Transform3D(Basis.from_scale(Vector3(1.0, 1.19, 1.0)), Vector3.ZERO)
var wheel: MultiMeshInstance3D
var flag: MultiMeshInstance3D
var brass_bell: MultiMeshInstance3D
var clapper: MultiMeshInstance3D
var bell_frame: Transform3D
var breeze := ShaderMaterial.new()
var mist := ShaderMaterial.new()
var fine_spray: MultiMeshInstance3D
var fan: Node3D
var inlet: Transform3D
var drive: Node3D
var camshaft: Node3D
var ram: MultiMeshInstance3D
var rock_arm: MultiMeshInstance3D
var spindle: Transform3D
var distributor: Transform3D
const RPM := .69
const THROW := .197
const GUIDE := .679

func _portal(base: Vector3,yaw: float) -> void:
	# A dark slate arch faces across the mill stream. Thin red bands show
	# through the open louvres, with no grille across the approach.
	blocks.frame=framing(base,yaw-.093)
	var hearth:=Color("f44418")
	var graphite:=Color("3c3646")
	blocks.put(0,-.14,0,2.583,.336,1.684,GATE)
	blocks.put(0,.836,-.494,2.224,1.672,.221,Color("341f30"))
	for i in range(-5,6):
		var a:=i*.182
		var h:=.911+sqrt(maxf(.0,1.08-a*a))
		blocks.put(a,h*.5,-.357,.16,h,.116,graphite)
		blocks.glow=.955
		blocks.put(a,h*.5,-.296,.029,h,.026,hearth)
		blocks.glow=.0
	for side:float in [-1.,1.]:
		var x:=side*1.059
		blocks.put(x,.505,0,.347,1.074,1.32,graphite)
		blocks.put(x,.127,0,.581,.331,1.499,SLATE)
		blocks.put(x,.287,0,.617,.103,1.543,IRON)
		blocks.put(x,.924,0,.556,.189,1.606,SLATE)
		blocks.put(x*1.164,.621,.0,.062,.444,1.154,BARK)
		blocks.glow=1.548
		blocks.put(x*1.209,.613,.0,.069,.287,1.017,hearth)
		blocks.glow=.0
		for k in range(-3,4):
			blocks.put(x*1.257,.613,k*.18,.071,.349,.061,graphite)
			blocks.put(x*1.265,.843,k*.18,.087,.069,.051,BRASS)
		for k:float in [-1.,1.]:
			blocks.put(x,.601,k*.713,.351,.51,.144,IRON)
			blocks.put(x,.357,k*.781,.422,.093,.106,BRASS)
			blocks.put(x,.927,k*.814,.534,.087,.088,HONEY)
			blocks.put(x,.191,k*.814,.147,.136,.084,BRASS,Basis(Vector3.BACK,.785))
		lantern(Vector3(x,.342,.941),.693)
	for j in range(-7,8):
		var a:=Basis(Vector3.BACK,j*PI/15.)
		var tone:=Color("43384a").lerp(Color("685669"),.392+.341*cos(j*1.37))
		var origin:=Vector3(0,.964,0)
		var p:=origin+a*Vector3.UP*1.09
		for k:float in [-1.,1.]:
			var hoop:=p+a*Vector3(0,.321,.591*k)
			blocks.box(hoop,Vector3(.297,.087,.094),IRON,a)
			blocks.box(hoop+a*Vector3.UP*.059,Vector3(.113,.059,.138),BRASS if j%2==0 else WOOD,a)
			if j%2==0:blocks.box(hoop+a*Vector3.UP*.102,Vector3(.079,.034,.079),GOLD,a)
		blocks.box(p,Vector3(.273,.436,1.512),tone,a)
		blocks.box(p+a*Vector3.UP*.212,Vector3(.268,.076,1.734),SLATE,a)
		for k in range(-2,3):
			var cap:=p+a*Vector3(0,.272,.343*k)
			blocks.box(cap,Vector3(.276,.052,.337),tone.lightened(.07 if k%2 else .039),a)
		for k:float in [-1.,1.]:
			var face:=p+Vector3.BACK*k*.765
			blocks.box(face,Vector3(.227,.339,.187),IRON,a)
			blocks.box(face+a*Vector3.UP*.163,Vector3(.264,.139,.216),SLATE,a)
			blocks.box(face+a*Vector3.DOWN*.17,Vector3(.205,.113,.141),BRASS,a)
			if j%3==0:
				blocks.box(face+a*Vector3(.0,.031,k*.146),Vector3(.126,.213,.094),HONEY,a)
			blocks.detail().box(face+a*Vector3(.0,.026,k*.175),Vector3(.063,.076,.059),GOLD,a)
	blocks.put(0,2.253,.899,.478,.227,.264,BARK)
	blocks.put(0,2.378,.911,.583,.071,.329,GOLD)
	# A little rotary ventilator, riveted to the rear of the arch.
	var vent:=Voxels.new()
	for i in 8:
		var spin:=Basis(Vector3.BACK,TAU*i/8.)
		vent.box(spin*Vector3.UP*.327,Vector3(.214,.397,.098),WOOD,spin*Basis(Vector3.UP,.381))
		vent.box(spin*Vector3(.0,.479,.04),Vector3(.234,.089,.079),BRASS,spin)
	vent.put(0,0,0,.253,.249,.212,GOLD,Basis(Vector3.BACK,.774))
	inlet=blocks.frame*Transform3D(Basis.IDENTITY,Vector3(0,1.343,-.733))
	fan=vent.attach(root,"Granary fan",material)
	blocks.put(0,1.347,-.609,1.217,1.22,.087,BARK)
	blocks.frame=Transform3D.IDENTITY

func _draw(torrent: Material) -> void:
	for deck: Array in Layout.MILL_DECKS:
		bridge(deck[0],deck[1],deck[2],deck[3],deck[4],false,deck[5])
	_windsock()
	blocks.frame = upper
	_mill()
	_tunnel()
	_joinery()
	blocks.frame = house_frame
	_wheel(torrent)
	_lift()
	_details()
	_loaves()
	blocks.frame = Transform3D.IDENTITY
	fence(Vector3(6.05, 0, -7.4), Vector3(8.83, 0, -7.4), 4)
	fence(Vector3(10.16, 0, -2.34), Vector3(10.89, 0, -3.37), 2)
	fence(Vector3(-9.63, 0, 2.88), Vector3(-8.76, 0, 3.8), 2)
	_grain_terraces()
	_bank()

func _grain_terraces() -> void:
	# Cantilevered wheat beds project over the basalt. Their backs are
	# keyed into the last row of rock, beyond the buildable meadow.
	for bed: Vector4 in [Vector4(-4.12,9.51,-.07,2.96),Vector4(-.39,8.84,.32,1.65),
		Vector4(3.69,8.92,-.07,2.49),Vector4(6.11,8.86,.2,1.35)]:
		var rim:=Vector3(bed.x,-.527+.138*cos(bed.x*1.618),bed.y)
		blocks.frame=framing(rim,bed.z)
		for j in 9:
			var x:=bed.w*(j/8.-.5)
			var drop:=.214+.329*absf(sin(j*7.87+.216*bed.x))
			for k in 6:
				var p:=Vector3(x+.047*cos(k*2.399),-.057-k*drop/5.,.729+.034*sin(3.942*k))
				var size:=.151-.012*k
				blocks.sway=.016+.01*k
				blocks.box(p,Vector3(size,.146,size),Color("457026").lerp(Color("9ab933"),.581+.413*sin(2.19*j+k)))
				if k==2 and j%2==0:
					blocks.detail().box(p+Vector3.BACK*.06,Vector3.ONE*.094,LAMP)
		blocks.sway=.0
		var span := bed.w
		blocks.put(0,-.16,0,span,.31,1.16,TIMBER)
		blocks.put(0,-.18,.59,span+.06,.18,.12,OAK)
		blocks.put(0,-.04,.61,span+.09,.08,.16,HONEY)
		for k in 3:
			var x := (k-1)*(span*.5-.074)
			blocks.beam(Vector3(x,-1.81,-.73),Vector3(x,-.31,.49),.146,.152,TIMBER)
			blocks.put(x,-.39,0,.176,.178,1.54,WOOD)
			blocks.put(x,-.21,.651,.166,.494,.167,BARK)
			blocks.put(x,.045,.651,.192,.083,.189,HONEY)
			blocks.put(x,-.21,.745,.08,.08,.038,GOLD)
		var rows := roundi(span/.22)
		for j in rows:
			for k in 4:
				var x := ((j+.5)/rows-.5)*(span-.055)+.061*sin(j+k*3.)
				var z := k*.23-.27+.068*cos(k+j*3.6)
				var h := .58+.179*cos(j*1.77+k*.91)+.142*(3-k)
				var tint := Color("f38b19").lerp(Color("ffe83c"),.51+.43*sin(j*2.52+k))
				var yaw := Basis(Vector3.BACK,.35*cos(j+k*1.7))
				blocks.sway = .021
				blocks.put(x,h*.35,z,.086,h*.82,.101,Color("a2ad37").lerp(OAK,k*.21))
				blocks.sway = .049
				var tip := Vector3(x,h*.79,z)
				blocks.box(tip,Vector3(.151,.296,.147),tint,yaw)
				blocks.box(tip+yaw*Vector3.UP*.171,Vector3(.083,.127,.097),tint.lightened(.51),yaw)
				blocks.put(x+.047,h*.429,z+.056,.063,.329,.113,Color("bac72b"),Basis(Vector3.BACK,-.91))
		blocks.sway = 0.
	blocks.frame = Transform3D.IDENTITY

func _windsock() -> void:
	var base := Vector3(-12.713,0.,3.653)
	var head := base+Vector3(0,2.033,0)
	blocks.box(base+Vector3.UP*.172,Vector3(.199,.377,.204),BARK)
	blocks.box(base+Vector3.UP*1.064,Vector3(.065,2.138,.067),WOOD)
	for y in [.438,1.771,2.093]:
		disk(base+Vector3.UP*y,.066,.077,BRASS,8)
	disk(base+Vector3.UP*2.173,.091,.097,GOLD,8)
	for j in 3:
		var basis := Basis(Vector3.RIGHT,j*TAU/3)
		blocks.beam(head,head+Vector3.RIGHT*.341+basis*Vector3(0,.203,0),.021,.022,BARK)
	var cone := Voxels.new()
	cone.gradient = 1.971
	for i in 20:
		var u := (i+.5)/20.
		var p := head+Vector3(.341+1.457*u,.083*sin(PI*u)-.257*u*u,.079*sin(u*PI))
		var radius := .219-.141*u
		cone.sway = u*.536
		for j in 8:
			var a := Basis(Vector3.RIGHT,j*TAU/8)
			var color := Color("eb341b") if int(i/4)%2==0 else Color("fffae6")
			if i==0:
				color = GOLD
			var tone := color.darkened(.079+.077*cos(j*.826))
			cone.box(p+a*Vector3(0,radius,0),Vector3(.081,.041,radius*.91),tone,a)
	breeze.shader = preload("res://world/festival_breeze.gdshader")
	cone.attach(root,"West bridge windsock",breeze,false)

func _loaves() -> void:
	# The bread stall tucked under the outer lantern frames the arch.
	var old := blocks.frame
	blocks.frame = old*Transform3D(Basis(Vector3.UP,.088),Vector3(-2.783,.017,.954))
	blocks.put(0,.111,0,.749,.19,.589,WOOD)
	for s: float in [-1.,1.]:
		for side: float in [-1.,1.]:
			blocks.put(s*.363,.188,side*.261,.081,.381,.086,WOOD)
		for j in 2:
			blocks.put(0,.148+.149*j,s*.303,.752,.127,.057,OAK)
			blocks.put(s*.411,.148+.149*j,0,.055,.128,.607,HONEY)
			for k: float in [-1.,1.]:
				blocks.put(k*.346,.151+.151*j,s*.337,.036,.047,.027,BARK)
	for j in 5:
		var yaw := Basis(Vector3.UP,j*.361-.713)
		var pos := Vector3(.132*(j-2),.301+.048*(j%2),.113 if j%2 else -.089)
		var tilt := yaw*Basis(Vector3.RIGHT,.404+.119*j)
		blocks.box(pos,Vector3(.143,.413,.178),OAK,tilt)
		blocks.box(pos+tilt*Vector3.UP*.157,Vector3(.164,.239,.167),Color("e48732"),tilt)
		blocks.box(pos+tilt*Vector3.UP*.288,Vector3(.113,.059,.129),HONEY,tilt)
		for k in 3:
			blocks.box(pos+tilt*Vector3(0,.124+.062*k,.082),Vector3(.119,.031,.037),WARM,tilt)
	blocks.frame = old
	# Tall lamp over the stall, fixed to the arch with a forged bracket.
	blocks.put(-2.387,1.471,1.179,.124,.443,.126,WOOD)
	blocks.put(-2.387,1.623,1.422,.083,.082,.643,IRON)
	blocks.beam(Vector3(-2.387,1.453,1.241),Vector3(-2.387,1.611,1.563),.044,.048,IRON)
	blocks.put(-2.387,1.541,1.717,.036,.186,.037,IRON)
	lantern(Vector3(-2.387,1.034,1.717),.896)
	accent(old*Vector3(-2.444,1.237,1.818),.574,1.291,Color("ffce67"),2)

func _mill() -> void:
	# Raised sill, whitewashed panels and dark half-timber framing.
	blocks.put(0.585, 0.056, -0.064, 3.03, 0.398, 2.78, STONE)
	blocks.put(0.59, 1.278, -0.089, 2.875, 2.075, 2.505, PALE)
	for y in [0.276, 1.343, 2.185]:
		blocks.put(0.59, y, -0.091, 3.024, 0.134, 2.656, TIMBER)
	for x in [-0.826, -0.368, 0.961, 2.014]:
		for z in [-1.321, 1.152]:
			blocks.put(x, 1.235, z, 0.115, 1.94, 0.139, WOOD)
	for z in [-0.92, 0, 0.956]:
		blocks.put(2.017, 1.219, z, 0.13, 1.98, 0.122, WOOD)
		_window(Vector3(2.085, 1.764, z * 0.88), PI * 0.5, 0.76, false)
	for x in [-0.31, 0.59, 1.49]:
		_window(Vector3(x, 1.75, -1.353), PI, 0.81, false)
		_window(Vector3(x, 0.803, -1.353), PI, 0.95, true)
	_window(Vector3(1.488, 1.753, 1.174), 0, 0.89, true)
	_window(Vector3(1.488, 0.847, 1.174), 0, 0.96, false)
	_window(Vector3(0.286, 1.753, 1.188), 0, 1.18, true)
	# Garden entrance below a striped awning.
	blocks.put(0.27, 0.77, 1.194, 0.89, 1.024, 0.119, TIMBER)
	for j in 5:
		blocks.put(j * 0.139 - 0.013, 0.743, 1.269, 0.127, 0.93, 0.077, OAK)
	blocks.put(0.265, 1.077, 1.321, 0.559, 0.209, 0.033, BARK)
	for j in 3:
		blocks.glow = 0.59
		blocks.put(0.098 + j * 0.17, 1.077, 1.348, 0.129, 0.139, 0.032, LAMP)
		blocks.glow = 0.0
	blocks.put(0.485, 0.693, 1.337, 0.108, 0.119, 0.095, GOLD)
	for i in 7:
		var x := (i - 3) * 0.194 + 0.266
		var tint := Color("dd321d") if i % 2 == 0 else WARM
		blocks.put(x, 1.348, 1.535, 0.194, 0.081, 0.741, tint, Basis(Vector3.RIGHT, 0.265))
		blocks.put(x, 1.185, 1.891, 0.194, 0.158, 0.082, tint)
	for i in 3:
		blocks.put(0.27, 0.134 - i * 0.062, 1.473 + i * 0.236, 1.06 + i * 0.143,
			0.165, 0.254, GATE if i != 1 else STONE)
	for s in [-1.0, 1.0]:
		lantern(Vector3(0.28 + s * 0.751, 0.861, 1.407), 0.73)
		blocks.put(0.28 + s * 0.751, 0.816, 1.286, 0.108, 0.111, 0.392, TIMBER)
	# Long ridge, then the cross-gable bearing the bell.
	_roof(Vector3(0.594, 2.25, -0.085), 3.53, 1.637, 1.129, 0)
	_roof(Vector3(0.287, 2.164, 0.969), 1.251, 0.892, 0.993, PI * 0.5)
	blocks.put(0.287, 2.336, 1.486, 1.346, 0.297, 0.19, PALE)
	blocks.put(0.287, 2.564, 1.591, 0.725, 0.729, 0.08, TIMBER, Basis(Vector3.BACK, PI * 0.25))
	blocks.put(0.287, 2.564, 1.65, 0.643, 0.643, 0.084, BARK, Basis(Vector3.BACK, PI * 0.25))
	_cast_bell()
	# Chimney with hand-spaced brick courses and a dark flue.
	for row in 7:
		var wide := row == 5 or row == 6
		var dim := 0.52 if wide else 0.397
		for j in 2:
			var t := STONE.lerp(GATE, rng.randf_range(0.0, 0.65))
			blocks.put(1.591 + (j - 0.5) * dim * 0.5, 2.842 + row * 0.155, -0.625,
				dim * 0.49, 0.152, dim - (0.01 if j == row % 2 else 0.0), t)
	blocks.put(1.591, 3.851, -0.625, 0.332, 0.019, 0.332, SLATE)
	chimney_top = upper * Vector3(1.591, 3.86, -0.625)

func _cast_bell() -> void:
	# The little brass bell hangs from a steel ring on the open cross gable.
	# Its shell and clapper have separate pivots and lag one another in motion.
	blocks.put(.287,2.917,1.728,.191,.126,.548,TIMBER)
	blocks.put(.287,2.89,1.927,.228,.234,.122,HONEY,Basis(Vector3.BACK,.784))
	blocks.put(.287,2.896,1.998,.109,.122,.067,GOLD,Basis(Vector3.BACK,.784))
	bell_frame = upper*Transform3D(Basis.IDENTITY,Vector3(.287,2.819,1.923))
	var keep := blocks
	blocks = Voxels.new()
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,-.031,0)),.077,.078,.039,IRON)
	blocks.put(0,-.112,0,.078,.159,.071,BRASS)
	disk(Vector3(0,-.158,0),.106,.073,GOLD)
	for j in 6:
		var y := -.202-.057*j
		var width := [.143,.181,.186,.193,.214,.251][j] as float
		var color := GOLD if j in [0,3,4] else Color("e38b19")
		disk(Vector3(0,y,0),width,.069,color,16)
		if j in [1,4,5]:
			tube(Transform3D(Basis.IDENTITY,Vector3(0,y+.018,0)),width+.013,.023,.028,Color("ffdfa1"),16)
	tube(Transform3D(Basis.IDENTITY,Vector3(0,-.517,0)),.269,.047,.044,BRASS,16)
	tube(Transform3D(Basis.IDENTITY,Vector3(0,-.543,0)),.281,.029,.041,GOLD,16)
	disk(Vector3(0,-.517,0),.249,.012,SLATE,16)
	for j in 6:
		var a := Basis(Vector3.UP,j*TAU/6)
		blocks.box(a*Vector3(0,-.348,.196),Vector3(.087,.084,.028),BRASS,a*Basis(Vector3.BACK,.783))
		blocks.box(a*Vector3(0,-.348,.211),Vector3(.044,.044,.023),Color("fff5b3"),a*Basis(Vector3.BACK,.783))
	brass_bell = blocks.attach(root,"Bakery bell",material)
	blocks = Voxels.new()
	blocks.put(0,-.454,0,.043,.313,.043,BARK)
	disk(Vector3(0,-.651,0),.071,.104,GOLD)
	disk(Vector3(0,-.618,0),.079,.039,BRASS)
	clapper = blocks.attach(root,"Bronze striker",material,false)
	blocks = keep
	accent(upper*Vector3(.217,2.501,2.239),.846,1.037,Color("ffca69"),2)

func _joinery() -> void:
	# Whitewashed timber panels, plinths and individual rafter ends on the
	# side overlooking the wheel. The smaller gables have their own fascias.
	for s: float in [-1.,1.]:
		var x := 2.287 if s>0 else -2.792
		var z := -.085 if s>0 else -.025
		var bottom := 2.25 if s>0 else 2.026
		var rise := 1.129 if s>0 else .9
		blocks.put(x,bottom-.037,z,.137,.146,3.19,BARK)
		blocks.put(x,bottom+.426*rise,z,.123,rise*.971,.13,WOOD)
		for k: float in [-1.,1.]:
			var low := Vector3(x,bottom+.03,z+.942*k)
			var high := Vector3(x,bottom+.594*rise,z+.114*k)
			blocks.beam(low,high,.113,.079,WOOD)
			blocks.put(x+s*.073,bottom+.018,z+.936*k,.047,.069,.069,GOLD)
			blocks.put(x,bottom-.164,z+1.237*k,.178,.31,.13,TIMBER)
		var window := Vector3(x+s*.082,bottom+.428*rise,z)
		var axis := Basis(Vector3.UP,s*PI*.5)
		blocks.box(window,Vector3(.476,.478,.063),TIMBER,axis*Basis(Vector3.BACK,.785))
		blocks.glow = 1.173
		blocks.box(window+Vector3.RIGHT*s*.037,Vector3(.336,.334,.063),LAMP,axis*Basis(Vector3.BACK,.785))
		blocks.glow = 0.
		blocks.box(window+Vector3.RIGHT*s*.073,Vector3(.516,.044,.061),WOOD,axis)
		blocks.box(window+Vector3.RIGHT*s*.073,Vector3(.048,.519,.059),WOOD,axis)
	# An east-facing dormer with a deep flower box offsets the chimney.
	blocks.put(1.698,2.521,1.188,.714,.568,.786,PALE)
	_roof(Vector3(1.698,2.759,1.086),1.228,.498,.52,PI*.5)
	_window(Vector3(1.698,2.536,1.602),0,.796,true)
	for x in [-1.492,1.698]:
		var height := 2.291 if x<0 else 2.533
		for side: float in [-1,1]:
			blocks.put(x+side*.343,height,1.607,.062,.592,.094,BARK)
			blocks.put(x+side*.284,height-.287,1.697,.072,.107,.204,TIMBER)
	for side: float in [-1.,1.]:
		blocks.put(.287+side*.463,2.345,1.63,.099,.43,.136,TIMBER)
		blocks.put(.287+side*.47,2.149,1.693,.124,.093,.126,OAK)
		var rafter := Vector3(.287+side*.701,2.214,1.723)
		blocks.beam(rafter,Vector3(.287,3.076,1.723),.094,.083,WARM)
		blocks.beam(rafter+Vector3(.0,-.045,.012),Vector3(.287,3.01,1.734),.112,.112,WOOD)
	# Riveted ties anchor the porch supports.
	for x in [-.431, .968]:
		blocks.put(x,1.081,1.32,.079,.596,.101,BARK)
		blocks.put(x,.787,1.348,.157,.079,.162,OAK)
		blocks.beam(Vector3(x,1.017,1.308),Vector3(x,1.291,1.724),.071,.053,BARK)
		blocks.put(x,.765,1.441,.063,.068,.047,GOLD)
	# Soot-darkened chimney flue and a border of coping stones.
	for j in 4:
		var axis := Basis(Vector3.UP,j*PI*.5)
		var p := Vector3(1.591,3.899,-.625)+axis*Vector3(0,0,.202)
		blocks.box(p,Vector3(.456,.091,.112),GATE,axis)
		blocks.box(p+Vector3.DOWN*.129,Vector3(.418,.037,.086),STONE,axis)
	for j in 4:
		var y := 3.124+.149*j
		var z := -.632-.051*(2*(j%2)-1)
		blocks.put(1.796,y,z,.043,.111,.179,Color("ac8266"))
		blocks.put(1.564+.063*(j%2),y,-.427,.151,.107,.028,Color("eed8c5"))

func _tunnel() -> void:
	const CX := -1.492
	blocks.put(CX, 0.94, -0.416, 2.217, 1.894, 1.925, WOOD)
	blocks.put(CX, 0.85, 0.548, 1.61, 1.73, 0.026, Color("382634"))
	# Recessed oaken doors mark the destination. Each plank follows the arch.
	for j in range(-5,6):
		var x := j*.139
		var h := .848+sqrt(maxf(0.,.755*.755-x*x))
		blocks.put(CX+x,h*.5,.583,.133,h,.051,Color("48271c").lerp(TIMBER,.437+.236*cos(j*2.751)))
	for s: float in [-1.,1.]:
		for h in [.233,.907]:
			blocks.put(CX+s*.498,h,.614,.438,.079,.065,SLATE)
			blocks.put(CX+s*.381,h,.651,.046,.046,.027,BRASS)
			blocks.put(CX+s*.611,h,.651,.044,.044,.024,BRASS)
		disk(Vector3(CX+s*.117,.623,.643),.046,.103,BRASS,8)
		blocks.put(CX+s*.117,.621,.682,.078,.084,.061,GOLD,Basis(Vector3.BACK,.789))
	blocks.put(CX,1.557,.608,.187,.177,.079,BARK,Basis(Vector3.BACK,.776))
	blocks.put(CX,1.559,.661,.121,.119,.038,GOLD,Basis(Vector3.BACK,.776))
	blocks.put(CX, 1.796, 0.575, 1.976, 0.327, 1.245, TIMBER)
	for s in [-1.0, 1.0]:
		for j in 4:
			var t := GATE.lerp(STONE, rng.randf())
			blocks.put(CX + s * 0.911, 0.133 + j * 0.267, 0.915, 0.411, 0.261, 0.963, t)
		blocks.put(CX + s * 1.01, 1.361, 0.655, 0.179, 0.732, 1.182, PALE)
		blocks.put(CX + s * 0.977, 0.956, 0.935, 0.401, 0.091, 1.073, GATE)
	for j in 10:
		var a := PI * (j + 0.5) / 10.0
		var c := GATE.lerp(STONE, rng.randf() * 0.9)
		blocks.put(CX + cos(a) * 0.862, 0.985 + sin(a) * 0.862, 0.918,
			0.315, 0.302, 0.979, c, Basis(Vector3.BACK, a))
	blocks.put(CX, 1.856, 1.361, 0.252, 0.388, 0.178, GATE)
	blocks.put(CX, 1.994, 0, 2.323, 0.127, 2.695, TIMBER)
	blocks.put(CX, 1.844, -1.411, 2.17, 0.255, 0.11, PALE)
	blocks.put(CX, 0.914, -1.435, 2.181, 1.576, 0.111, PALE)
	_window(Vector3(CX, 1.118, -1.485), PI, 1.12, true)
	_window(Vector3(CX - 1.134, 1.078, -0.332), -PI * 0.5, 1.16, true)
	_roof(Vector3(CX - 0.081, 2.026, -0.025), 2.55, 1.611, 0.9, 0)
	blocks.put(CX, 2.271, 1.234, 0.737, 0.658, 0.719, PALE)
	_roof(Vector3(CX, 2.533, 1.09), 1.164, 0.506, 0.444, PI * 0.5)
	_window(Vector3(CX, 2.298, 1.612), 0, 0.744, true)

func _roof(base: Vector3, length: float, run: float, rise: float, yaw: float) -> void:
	var prev := blocks.frame
	blocks.frame = prev * Transform3D(Basis(Vector3.UP, yaw), base)
	var pitch := atan2(rise, run)
	var span := sqrt(run * run + rise * rise)
	var courses := maxi(3, roundi(span / 0.227))
	var count := maxi(3, roundi(length / 0.303))
	var width := length / count
	for side in [-1.0, 1.0]:
		var s := float(side)
		var tilt := Basis(Vector3.RIGHT, pitch * s)
		blocks.put(0, rise * 0.5 - 0.079, s * run * 0.5, length, 0.151, span, TIMBER, tilt)
		blocks.put(0, -0.062, s * run, length + 0.136, 0.121, 0.121, BARK)
		# Narrow shadow seams below each tile and lighter clay edges catch
		# grazing sunlight along the rows, even over the small dormers.
		for i in courses:
			var t := (i+.5)/courses
			var offset := .5 if i%2 else 0.
			var tilt_tile := Basis(Vector3.RIGHT,(pitch-.139)*s)
			var depth := span/courses
			for j in count+1:
				var left := maxf(0,j-offset)*width
				var right := minf(count,j+1.0-offset)*width
				if left>=right:
					continue
				var x := (left+right-length)*.5
				var h := .059+rng.randf_range(-.008,.008)
				var tone := TILES[rng.randi()%TILES.size()] as Color
				var position := Vector3(x,rise*(1.0-t)+h,s*run*t)
				blocks.box(position,Vector3(right-left-.013,.092,depth+.072),tone,tilt_tile)
				var toe := position+tilt_tile*Vector3(0,.033,s*(depth*.493+.031))
				blocks.box(toe,Vector3(right-left-.017,.027,.03),tone.lightened(.074),tilt_tile)
				blocks.box(toe+tilt_tile*Vector3(0,-.058,s*.003),Vector3(right-left-.012,.039,.029),
					tone.darkened(.273),tilt_tile)
		# Rafters and the thin timber gutter below the eaves.
		blocks.put(0,-.139,s*run,length+.134,.049,.119,WOOD)
		var joists := maxi(3,roundi(length/.438))
		for j in joists:
			var x := length*((j+.5)/joists-.5)
			blocks.put(x,-.067,s*(run-.089),.087,.118,.419,WOOD,tilt)
			blocks.put(x,-.144,s*(run+.098),.069,.079,.029,OAK,tilt)
	for j in count:
		var x := (j - (count - 1) * .5) * width
		var tint := TILES[rng.randi() % TILES.size()] as Color
		blocks.put(x,rise+.097,0,width-.011,.131,.233,tint)
		blocks.put(x,rise+.151,0,width-.012,.082,.127,tint.lightened(.108))
		blocks.put(x,rise+.019,0,width-.017,.077,.276,tint.darkened(.221))
	for side in [-1.0, 1.0]:
		var s := float(side)
		for row in 10:
			var f := (row + 0.5) / 10.0
			blocks.put((length * 0.5 - 0.164) * s, rise * f - rise * 0.049, 0,
				0.21, rise * 0.111, maxf(0.071, run * 2.0 * (1.0 - f)), PALE)
		for k in [-1.0, 1.0]:
			blocks.put((length * 0.5 - 0.027) * s, rise * 0.5 - 0.094, k * run * 0.5,
				0.118, 0.149, span + 0.08, TIMBER, Basis(Vector3.RIGHT, k * pitch))
	blocks.frame = prev

func _window(p: Vector3, yaw: float, scale: float, flowers: bool) -> void:
	var prev := blocks.frame
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale)
	blocks.frame = prev * Transform3D(basis, p)
	blocks.put(0, 0, 0.026, 0.62, 0.649, 0.127, TIMBER)
	for x in [-0.115, 0.115]:
		for y in [-0.117, 0.117]:
			blocks.glow = 1.356
			blocks.put(x, y, 0.092, 0.192, 0.194, 0.032, LAMP)
			blocks.glow = 0.0
	blocks.put(0, 0.316, 0.044, 0.713, 0.088, 0.195, OAK)
	blocks.put(0, -0.327, 0.096, 0.757, 0.097, 0.276, WOOD)
	if flowers:
		blocks.put(0, -0.313, 0.217, 0.703, 0.136, 0.198, OAK)
		blocks.put(0,-.363,.32,.763,.059,.041,TIMBER)
		blocks.put(0,-.252,.318,.736,.042,.046,HONEY)
		for i in 9:
			var x := i * 0.084 - 0.34
			var h := rng.randf_range(-0.3, -0.182)
			blocks.put(x, h, 0.216, 0.108, 0.118, 0.213, Color("579336"))
			var p0 := Vector3(x,h+.05,.344+.037*cos(i*7.139))
			var tint := Color("f26138") if i%4==0 else Color("fff9e8")
			var basis0 := Basis(Vector3.BACK,i*1.138)
			blocks.box(p0+Vector3(0,0,-.053),Vector3(.123,.107,.073),Color("89cc41"),basis0)
			blocks.box(p0,Vector3(.11,.047,.046),tint,basis0)
			blocks.box(p0,Vector3(.047,.11,.043),tint,basis0)
			blocks.box(p0+Vector3.BACK*.027,Vector3(.041,.041,.033),GOLD,basis0)
	blocks.frame = prev

func _wheel(torrent: Material) -> void:
	var rotor := Voxels.new()
	for j in 20:
		var a := j * TAU / 20.0
		var tilt := Basis(Vector3.RIGHT, a)
		rotor.box(tilt * Vector3(0, 1.061, 0), Vector3(0.569, 0.247, 0.072), OAK, tilt)
		rotor.box(tilt*Vector3(0,.962,-.106),Vector3(.56,.067,.229),TIMBER,tilt)
		rotor.box(tilt*Vector3(0,1.059,-.197),Vector3(.571,.233,.053),WOOD,tilt)
		rotor.box(tilt*Vector3(0,1.163,-.183),Vector3(.616,.042,.11),HONEY,tilt)
		for k:float in [-1.,1.]:
			rotor.box(tilt*Vector3(k*.267,1.063,-.103),Vector3(.041,.231,.227),WOOD,tilt)
			rotor.detail().box(tilt*Vector3(k*.191,1.123,-.219),Vector3(.041,.042,.042),GOLD,tilt)
		for side in [-1.0, 1.0]:
			rotor.box(tilt * Vector3(0.286 * side, 0.984, 0), Vector3(0.124, 0.151, 0.325), HONEY, tilt)
			rotor.box(tilt * Vector3(0.285 * side, 0.884, 0), Vector3(0.096, 0.05, 0.289), WOOD, tilt)
			rotor.box(tilt * Vector3(0.355 * side, 0.984, 0), Vector3(0.031, 0.069, 0.072), BARK, tilt)
			rotor.box(tilt*Vector3(.369*side,.984,0),Vector3(.027,.047,.049),GOLD,tilt)
			rotor.box(tilt*Vector3(.342*side,1.043,0),Vector3(.041,.034,.337),Color("efad53"),tilt)
			rotor.box(tilt*Vector3(.322*side,.911,0),Vector3(.052,.038,.297),BARK,tilt)
		if j % 2 == 0:
			rotor.box(tilt * Vector3(0, 0.498, 0), Vector3(0.173, 0.829, 0.117), HONEY, tilt)
			rotor.box(tilt*Vector3(.096,.516,0),Vector3(.039,.781,.078),OAK,tilt)
			rotor.box(tilt*Vector3(.147,.847,0),Vector3(.327,.146,.152),WOOD,tilt)
			rotor.box(tilt*Vector3(.272,.846,0),Vector3(.11,.163,.154),HONEY,tilt)
	for side in [-1.0, 1.0]:
		rotor.put(0.146 * side, 0, 0, 0.317, 0.436, 0.436, WOOD)
		rotor.put(0.324 * side, 0, 0, 0.082, 0.397, 0.397, GOLD, Basis(Vector3.RIGHT, 0.78))
		rotor.put(0.392 * side, 0, 0, 0.071, 0.21, 0.21, BARK)
	wheel = rotor.attach(root, "Overshot wheel", material)
	blocks.put(2.432, 0.806, 1.08, 1.328, 0.176, 0.181, BARK)
	blocks.put(3.011, 0.273, 1.08, 0.198, 1.36, 0.251, TIMBER)
	blocks.put(3.009, 0.787, 1.08, 0.235, 0.232, 0.316, GOLD)
	blocks.put(3.015, -0.142, 1.08, 0.413, 0.52, 0.46, STONE)
	# The flume approaches the crown of the wheel from the rear.
	blocks.put(2.394, 2.081, -0.662, 0.578, 0.091, 2.419, WOOD)
	for x in [2.119, 2.669]:
		blocks.put(x, 2.152, -0.66, 0.081, 0.198, 2.442, OAK)
	for z in [-1.658, -0.64]:
		blocks.put(2.597, 1.053, z, 0.144, 2.036, 0.162, WOOD)
		blocks.put(2.403, 1.917, z, 0.713, 0.13, 0.171, TIMBER)
	blocks.put(2.395, 2.143, -0.64, 0.463, 0.061, 2.392, Color("58c9e9"))
	for i in 6:
		var z:=-1.803+.421*i
		blocks.put(2.717,2.143,z,.084,.267,.108,WOOD)
		blocks.put(2.752,2.152,z,.049,.081,.052,GOLD)
	for i in 17:
		blocks.sway=-3.013-i*.061
		blocks.glow=.223
		blocks.detail().put(2.421+.06*(i%5-2),2.174,-1.814,.047,.014,.142,Color("aceaf4"))
	blocks.glow=.0
	blocks.sway=.0
	var stream := Voxels.new()
	stream.frame = house_frame
	for i in 5:
		var x := 2.22 + i * 0.09
		var blue := Color("309bca").lerp(Color("a7eaff"), rng.randf())
		stream.put(x, 1.944, 0.572, 0.092, 0.442, 0.105, blue, Basis(Vector3.RIGHT, -0.283))
	var drops := Voxels.new()
	drops.frame = house_frame
	Streams.waterfall(stream,drops,Vector3(2.403,.621,2.146),.488,Layout.WATER,false)
	mist.shader = preload("res://world/spray.gdshader")
	fine_spray = drops.attach(root,"Millwheel spray",mist,false)
	fine_spray.extra_cull_margin = .771
	stream.attach(root, "Mill race", torrent, false)

func _lift() -> void:
	# Overshot wheel -> pinion -> brass slider. The crank pin and the
	# vertical guide constrain a connecting rod of constant length.
	var outward:=Basis(Vector3.UP,PI*.5)
	spindle=Transform3D(outward,Vector3(3.198,AXLE.y,AXLE.z))
	var span:=.856*sqrt(.5)
	distributor=spindle.translated_local(Vector3(span,span,0.))
	drive=spur_wheel(root,"Driven rim",.535,20,5,WOOD,HONEY)
	camshaft=spur_wheel(root,"Pump cam",.321,12,4,BARK,GOLD)
	blocks.put(3.113,AXLE.y,AXLE.z,.386,.119,.12,BRASS)
	var reset:=blocks.frame
	blocks.frame=reset.translated_local(Vector3(0.,span,.856-span))
	blocks.put(2.944,AXLE.y,.224,.548,.117,.126,BRASS)
	blocks.put(2.979,-.029,.224,.177,1.852,.189,TIMBER)
	blocks.put(2.979,-.864,.224,.342,.429,.412,STONE)
	blocks.put(3.013,.811,.224,.176,.197,.229,BRASS)
	blocks.beam(Vector3(2.981,-.417,.218),Vector3(2.981,.184,.829),.097,.097,OAK)
	blocks.beam(Vector3(2.981,.182,.829),Vector3(2.981,.76,.224),.081,.091,HONEY)
	blocks.beam(Vector3(2.981,.311,.199),Vector3(2.981,.706,-.506),.09,.091,WOOD)
	var lever:=Voxels.new()
	lever.put(0,GUIDE*.5,0,.073,GUIDE,.067,WOOD)
	lever.put(0,GUIDE*.5,.043,.033,GUIDE-.12,.021,GOLD)
	for j in 2:
		var y:=GUIDE*j
		lever.put(0,y,0,.171,.171,.099,BRASS,Basis(Vector3.BACK,.777))
		lever.put(0,y,.067,.108,.114,.066,GOLD,Basis(Vector3.BACK,.781))
		lever.put(0,y,-.061,.071,.086,.113,IRON)
	rock_arm=lever.attach(root,"Eccentric link",material)
	var rod:=Voxels.new()
	rod.put(0,.201,-.067,.116,.562,.096,BRASS)
	rod.put(0,.113,-.061,.191,.079,.149,HONEY)
	rod.put(0,.017,-.061,.127,.086,.137,GOLD)
	ram=rod.attach(root,"Piston",material)
	var upright:=Vector3(3.264,1.976,.224)
	blocks.put(3.177,1.851,.224,.281,.137,.391,BARK)
	blocks.beam(Vector3(2.947,1.176,.224),Vector3(3.23,1.86,.224),.139,.151,WOOD)
	tube(Transform3D(Basis.IDENTITY,upright),.196,.456,.049,Color("b15b28"))
	for j in 3:
		tube(Transform3D(Basis.IDENTITY,upright+Vector3.UP*(j-1.)*.194),.227,.073,.077,GOLD)
	disk(upright+Vector3.UP*.231,.156,.067,BRASS)
	# Return line from the little cylinder into the header trough.
	for corner:Vector3 in [Vector3(3.263,2.464,.224),Vector3(2.447,2.464,.224)]:
		blocks.box(corner,Vector3.ONE*.213,OAK)
		disk(corner+Vector3.DOWN*.161,.132,.111,BRASS,8)
		disk(corner+Vector3.DOWN*.133,.097,.252,HONEY,8)
	blocks.put(2.837,2.464,.224,.817,.144,.149,HONEY)
	for i in 4:
		blocks.put(2.522+i*.227,2.464,.224,.049,.197,.191,BRASS)
		blocks.put(2.522+i*.227,2.501,.299,.061,.071,.061,GOLD)
	disk(Vector3(2.447,2.133,.224),.148,.111,BRASS,8)
	disk(Vector3(2.447,1.993,.224),.111,.237,HONEY,8)
	disk(Vector3(2.447,1.873,.224),.156,.101,BRASS,8)
	for j in range(-2,3):
		blocks.sway=-2.03-.079*j
		blocks.glow=.347
		blocks.put(2.447+.037*j,1.712,.224,.039,.364,.106,Color("7cdcf6") if j%2 else Color("beffff"))
	blocks.sway=0.
	blocks.glow=0.
	blocks.frame=reset

func _details() -> void:
	crate(Vector3(1.282, 0.045, 1.631), 0.441, 0.106)
	crate(Vector3(1.822, 0.061, 1.663), 0.487, -0.122)
	crate(Vector3(1.68, 0.548, 1.671), 0.375, 0.177)
	blocks.put(0.228, 4.812, 0.348, 0.069, 1.873, 0.069, WOOD)
	disk(Vector3(.228,4.086,.348),.182,.264,TIMBER)
	disk(Vector3(.228,4.256,.348),.144,.073,BRASS)
	disk(Vector3(.228,4.342,.348),.098,.086,GOLD)
	disk(Vector3(.228,5.721,.348),.078,.086,BRASS)
	disk(Vector3(.228,5.827,.348),.133,.119,GOLD)
	disk(Vector3(.228,5.919,.348),.074,.066,Color("ffe382"))
	var pennant := Voxels.new()
	for i in 9:
		var phase := i * 0.781
		var x := 0.089 * i + 0.056
		var y := sin(phase) * 0.037
		var z := cos(phase) * 0.046
		pennant.sway = 0.015 + 0.044 * i * 0.125
		if i > 5:
			pennant.put(x, y + 0.102, z, 0.098, 0.116, 0.064, RED)
			pennant.put(x, y - 0.102, z, 0.098, 0.116, 0.064, RED)
		else:
			pennant.put(x, y, z, 0.097, 0.318, 0.069, RED)
	flag = pennant.attach(root, "Mill pennant", material)

func set_quality(q: int) -> void:
	super.set_quality(q)
	fine_spray.visible = q>0

func animate(t: float) -> void:
	breeze.set_shader_parameter("moment",t)
	mist.set_shader_parameter("moment",t)
	var swing := sin(t*2.291)*(.138+.071*cos(t*.71))
	brass_bell.transform = bell_frame*Transform3D(Basis(Vector3.BACK,swing),Vector3.ZERO)
	clapper.transform = bell_frame*Transform3D(Basis(Vector3.BACK,swing+.119*sin(t*2.291-1.414)),Vector3.ZERO)
	var turn:=t*RPM
	wheel.transform = house_frame * Transform3D(Basis(Vector3.RIGHT,turn),AXLE)
	fan.transform=inlet*Transform3D(Basis(Vector3.BACK,t*1.867+.178*sin(t*1.09)),Vector3.ZERO)
	var pin:=-turn*20./12.+PI/12.
	drive.transform=house_frame*spindle*Transform3D(Basis(Vector3.BACK,turn),Vector3.ZERO)
	camshaft.transform=house_frame*distributor*Transform3D(Basis(Vector3.BACK,pin),Vector3.ZERO)
	var stub:=Basis(Vector3.BACK,pin)*Vector3.UP*THROW
	var stroke:=stub.y+sqrt(GUIDE*GUIDE-stub.x*stub.x)
	var tr:=house_frame*distributor
	ram.transform=tr*Transform3D(Basis.IDENTITY,Vector3(.0,stroke,.146))
	rock_arm.transform=tr*Transform3D(Basis(Vector3.BACK,asin(stub.x/GUIDE)),stub+Vector3.BACK*.146)
	flag.transform = house_frame * Transform3D(Basis(Vector3.UP, sin(t * 1.91) * 0.21 + 0.68), Vector3(0.23, 5.493, 0.348))

func _bank() -> void:
	# Beds of daisies at the lip of the spring. The bank sweeps down
	# with the stream, leaving the full deck and its landings clear.
	for site: Vector3 in [Vector3(-13.91,-4.316,.387),Vector3(-13.88,-3.591,.341),
		Vector3(-12.271,-4.591,.309),Vector3(-10.298,-5.217,.489),
		Vector3(-10.121,-5.833,.438),Vector3(-12.677,-6.923,.521),
		Vector3(-8.077,-6.636,.421),Vector3(-6.194,-7.431,.37),
		Vector3(-14.623,.512,.415),Vector3(6.763,-7.283,.483),
		Vector3(11.914,6.63,.484),Vector3(13.074,4.322,.404),
		Vector3(14.039,-1.468,.477),Vector3(12.071,4.664,.328)]:
		var h:=layout.surface(Vector2(site.x,site.y))
		if h<.0:continue
		var core:=Vector3(site.x,h,site.y)
		var r:=site.z
		blocks.box(core,Vector3(1.431,.486,1.341)*r,Color("615863"))
		blocks.box(core+Vector3.UP*.241*r,Vector3(1.227,.219,1.12)*r,Color("707250"))
		for j in 13:
			var spin:=Basis(Vector3.UP,j*2.399)
			var leaf:=spin*Vector3(.0,.41+.11*sin(6.19*j),.221+.541*sqrt(j/13.))
			var at:=core+r*leaf
			var tint:=Color("60972b").lerp(Color("aac933"),rng.randf())
			blocks.sway=.014
			blocks.box(at,Vector3(.46,.33,.477)*r,tint,spin)
			if j%3!=0:continue
			blocks.sway=.032
			var bud:=at+Vector3.UP*.207
			blocks.box(at+Vector3.UP*.109,Vector3(.061,.227,.063),Color("547923"))
			for k in 5:
				var twist:=spin*Basis(Vector3.UP,TAU*k/5.)
				blocks.box(bud+twist*Vector3(.0,.0,.081),Vector3(.108,.062,.093),
					WARM if j%2 else Color("fff9e9"),twist)
			blocks.box(bud+Vector3.UP*.041,Vector3(.106,.069,.107),LAMP)
		blocks.sway=.0
	for i in 6:
		# Small pairs of cabbage whites, defined by their hinge in the
		# world shader. Put them only above the non-buildable flowerbeds.
		var start:Vector3=[Vector3(-12.713,4.027,-5.176),Vector3(-12.078,4.107,-5.619),
			Vector3(-14.472,1.019,.687),Vector3(11.752,1.031,6.763),
			Vector3(6.689,1.203,-7.221),Vector3(6.982,1.012,-7.586)][i]
		var tone:=Color("fff7d3") if i%2 else Color("ffb126")
		blocks.sway=-9.-i
		blocks.detail().box(start,Vector3(.033,.044,.141),BARK)
		for s:float in [-1.,1.]:
			blocks.sway=-9.-i-.21*s
			blocks.detail().box(start+Vector3(s*.077,.0,-.032),Vector3(.141,.024,.111),tone)
			blocks.detail().box(start+Vector3(s*.053,.0,.064),Vector3(.097,.024,.082),tone)
			blocks.detail().box(start+Vector3(s*.122,.016,-.06),Vector3(.047,.014,.047),WOOD)
	blocks.sway=.0
