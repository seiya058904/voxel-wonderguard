extends "res://world/frontier.gd"
## Nectar from the clock passes through the sunflower press and into
## the vials below the garden. Glass and liquid each use a single surface.
const GLASS := preload("res://world/nectar_glass.gdshader")
const NECTAR := preload("res://world/nectar.gdshader")
const HONEYCOMB := preload("res://world/honeycomb.gdshader")
const LINEN := Color("fff3cf")
const LEMON := Color("ffce1d")
const WAX := Color("ed8813")
const TIP := Color("fff698")
const LEAF := Color("85b739")
const MOSS := Color("30713b")
const STEM := Color("274930")
const CREAM := Color("fbe1af")
const JADE := Color("208474")
const EMERALD := Color("145855")
const SLAB := Color("493e47")
const DARK := Color("382026")
const BRONZE := Color("955132")
const COPPER := Color("c67129")
const GILT := Color("ffb52b")
const RIM := Color("ffdf82")
const PINK := Color("fa56b2")
const CORAL := Color("b92270")
const CLOCK := Vector3(-11.56,0.,-5.83)
const MILL := Vector3(-14.81,-.79,6.42)
const BREWER := Vector3(12.47,0.,-6.84)
const PILOT := Vector3(-15.973,4.564,-3.877)
const BOTH := [-1.,1.]
var panes := Faces.new()
var honey := Faces.new()
var pilot: Node3D
var wings: Array[Node3D] = []
var workers: Array[Node3D] = []
var rollers: Array[Node3D] = []

func _draw(ground: Material) -> void:
	(ground as ShaderMaterial).shader = HONEYCOMB
	terraces(ground,Color("77b882"),Color("bbe59d"),SLAB,BARK,3.46)
	_channel()
	_cellar()
	_hourglass()
	_messenger()
	_press()
	_brewery()
	_conservatory(Vector3(-6.99,-.14,-9.21),1.77,1.)
	_conservatory(Vector3(-2.93,-.17,-8.99),2.29,1.16)
	_conservatory(Vector3(.61,-.39,-9.11),1.41,.92)
	_conservatory(Vector3(15.71,-.422,1.677),1.58,.84)
	_gardens()
	_horizon()
	var glass := ShaderMaterial.new()
	glass.shader = GLASS
	_flows.append(glass)
	var shell := panes.attach(root,"Conservatory glass",glass)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var syrup := ShaderMaterial.new()
	syrup.shader = NECTAR
	_flows.append(syrup)
	var liquid := honey.attach(root,"Apiary nectar",syrup)
	liquid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	panes = null
	honey = null
	accent(CLOCK+Vector3(0,1.31,2.04),1.17,3.41,LAMP,2)
	accent(BREWER+Vector3(0,1.67,1.87),1.31,3.41,LAMP,2)

# Revolve a radius/height profile around local Y. The process code and
# distance from the empty end of the bottle travel in the liquid UVs.
func _vessel(frame: Transform3D, profile: Array[Vector2], sides: int, code := -1.) -> void:
	var surface := panes if code < 0. else honey
	for j in sides:
		var a := Vector3(sin(TAU*j/sides),0,cos(TAU*j/sides))
		var b := Vector3(sin(TAU*(j+1)/sides),0,cos(TAU*(j+1)/sides))
		for i in range(1,profile.size()):
			var p := profile[i-1]
			var q := profile[i]
			var y0 := Vector3.UP*p.y
			var y1 := Vector3.UP*q.y
			var glass_code := Color(0,1,1) if code< -1. else Color.WHITE
			surface.quad(frame*(a*p.x+y0),frame*(a*q.x+y1),frame*(b*q.x+y1),frame*(b*p.x+y0),glass_code)
			if code<0.: continue
			var h0 := -p.y if code>=30. else p.y
			var h1 := -q.y if code>=30. else q.y
			surface.uv.append(Vector2(code,h0))
			surface.uv.append(Vector2(code,h1))
			surface.uv.append(Vector2(code,h1))
			surface.uv.append(Vector2(code,h0))

func _barrel(at: Vector3,r: float,h: float,sides: int,code := -1.) -> void:
	_vessel(Transform3D(Basis.IDENTITY,at),[Vector2(r,0),Vector2(r,h),Vector2(.003,h)],sides,code)

func _ring(at: Vector3,r: float,h: float,w: float,c: Color,n := 16) -> void:
	tube(Transform3D(Basis.IDENTITY,at),r,h,w,c,n)

func _pipe(points: Array[Vector3], radius: float, syrup := true) -> void:
	for i in range(1,points.size()):
		var p := points[i-1]
		var q := points[i]
		var d := q-p
		var y := d.normalized()
		var x := (Vector3.FORWARD if absf(y.y)>.92 else Vector3.UP).cross(y).normalized()
		var axis := Basis(x,y,x.cross(y))
		var frame := Transform3D(axis,p)
		if syrup:
			var profile: Array[Vector2] = [Vector2(radius,-.025),Vector2(radius,d.length()+.025)]
			_vessel(frame,profile,10,1.)
			_vessel(frame.scaled_local(Vector3(1.18,1.,1.18)),profile,10)
		else:
			tube(frame*Transform3D(Basis.IDENTITY,Vector3.UP*d.length()*.5),radius,d.length()+.07,radius*.53,COPPER,10)
		for j in maxi(1,ceili(d.length()/2.31)):
			var pos := p+d*float(j)/maxi(1,ceili(d.length()/2.31))
			tube(Transform3D(axis,pos),radius*1.69,radius*1.67,radius*.81,BRONZE,10)
			tube(Transform3D(axis,pos+y*radius*.63),radius*1.71,radius*.38,radius*.61,GILT,10)
			blocks.detail().beam(pos-radius*y,pos+y*radius,radius*.64,radius*.51,RIM)
		if i==points.size()-1:
			tube(Transform3D(axis,q),radius*1.51,radius*.91,radius*.64,GILT,10)

func _channel() -> void:
	for z in range(-Layout.EXTENT.y, Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			if layout.tile(x,z)!=Layout.BED: continue
			var p := Layout.centre(x,z)
			honey.top(Vector3(p.x,-.133,p.y),.501,.501,Color.WHITE)
			for j in 4: honey.uv.append(Vector2.ZERO)
			if layout.tile(x,z+1)!=Layout.VOID: continue
			var lip := Vector3(p.x,-.133,p.y+.25)
			var right := Vector3.RIGHT*.251
			var last := lip
			for j in range(1,7):
				var q := lip+Vector3(0,-.128*j*j,.201*j)
				honey.quad(last-right,last+right,q+right,q-right,Color.WHITE)
				for k in 4: honey.uv.append(Vector2(1,0))
				last = q

	# The low trough catches both staggered rows at the spillway.
	var at := Vector3(-3.117,-4.611,9.117)
	for s: float in BOTH:
		blocks.box(at+Vector3(s*1.526,.474,0),Vector3(.174,1.311,2.141),JADE)
		blocks.box(at+Vector3(s*1.526,1.141,0),Vector3(.234,.167,2.246),GILT)
		blocks.box(at+Vector3(s*1.297,1.317,-.537),Vector3(.239,3.411,.261),EMERALD)
		blocks.box(at+Vector3(0,.177,s*1.031),Vector3(3.197,.641,.221),EMERALD)
		blocks.box(at+Vector3(0,.537,s*1.031),Vector3(3.291,.167,.267),RIM)
	blocks.box(at,Vector3(3.146,.417,2.111),BRONZE)
	honey.top(at+Vector3.UP*.291,3.154,2.149,Color.WHITE)
	for j in 4: honey.uv.append(Vector2.ZERO)
	_daisy(at+Vector3(0,.169,1.154),.48)
	disk(at-Vector3.UP*.319,1.093,.31,GILT,12)
	disk(at-Vector3.UP*.619,.819,.37,BRONZE,12)
	disk(at-Vector3.UP*1.417,.363,1.577,EMERALD,12)

func _border(p: Vector3,n: Vector3,tint: Color,d2: float) -> void:
	var outside := layout.surface(Vector2(p.x+n.x*.69,p.z+n.z*.69))==Layout.VOID
	var q := p+n*.099
	var edge := LINEN if outside else GILT
	var h := -.022 if d2<1.31 else .046
	blocks.box(q+Vector3.UP*(h-.094),Vector3(.513,.183,.518),edge)
	blocks.box(q+Vector3.UP*h,Vector3(.529,.079,.521),CREAM if outside else RIM)
	blocks.box(q+Vector3.DOWN*.297,Vector3(.51,.31,.51),JADE if outside else EMERALD)
	if outside:
		var drop := 3.19+sin(p.x*1.43+p.z*.493)*.621
		blocks.box(q+Vector3.DOWN*(.33+drop*.5),Vector3(.531,drop,.522),SLAB.lerp(BRONZE,rng.randf()*.231))
		blocks.box(q+Vector3.DOWN*.46,Vector3(.571,.147,.571),BRASS)
		if rng.randf()<.371:
			blocks.box(q+Vector3.DOWN*(drop+.79),Vector3(.431,1.61,.421),EMERALD)
	else:
		blocks.box(q+Vector3.DOWN*.461,Vector3(.533,.297,.526),BRONZE)
	if d2>1.947 and rng.randf()<.41:
		_posy(p-n*.147+Vector3.DOWN*.052,tint)

func _daisy(p: Vector3,r: float,face := Basis.IDENTITY) -> void:
	for j in 5:
		var a := face*Basis(Vector3.BACK,j*TAU/5.)
		blocks.box(p+a*Vector3.UP*r*.59,Vector3(.59,.83,.33)*r,LINEN,a)
	blocks.box(p+face*Vector3.BACK*r*.23,Vector3(.674,.674,.41)*r,WAX,face*Basis(Vector3.BACK,.785))
	blocks.detail().box(p+face*Vector3.BACK*r*.46,Vector3.ONE*r*.29,TIP,face)

func _portal(base: Vector3,yaw: float) -> void:
	_gate(framing(base,yaw-.07),true)

func _gate(frame: Transform3D,entry: bool) -> void:
	blocks.frame = frame
	for i in range(-4,5):
		var x := i*.201
		var y := 1.151+sqrt(1.-x*x)*.76
		blocks.put(x,y*.5,-.41,.214,y,.371,BRONZE)
		blocks.glow = .741
		var z := -.211 if entry else .214
		blocks.put(x,y*.5,z,.196,y-.011,.091,Color("ed4511") if entry else WAX)
		if not entry:
			for k in 5:
				var h := .12+.314*k+.149*absf(i%2)
				if h>y: continue
				blocks.put(x,h,z+.049,.184,.266,.061,LEMON if k<2 else GILT,Basis(Vector3.BACK,.17))
				blocks.detail().put(x,h,z+.091,.146,.176,.061,TIP if k<2 else LEMON,Basis(Vector3.BACK,.71))
		blocks.glow = 0.
	for s: float in BOTH:
		blocks.put(1.12*s,.566,0,.53,1.21,1.01,EMERALD)
		blocks.put(1.114*s,.566,.511,.49,1.21,.131,GILT)
		blocks.put(1.117*s,.646,.583,.291,1.03,.117,JADE)
		blocks.put(1.117*s,.167,.061,.764,.334,1.237,BRONZE)
		blocks.put(1.117*s,.343,.061,.777,.117,1.246,RIM)
		blocks.put(1.117*s,1.11,.047,.671,.171,1.161,GILT)
	for i in range(-7,8):
		var turn := Basis(Vector3.BACK,i*PI/15.)
		var p := Vector3(0,1.146,0)+turn*Vector3.UP*1.111
		blocks.box(p,Vector3(.278,.543,1.061),COPPER,turn)
		blocks.box(p+Vector3.BACK*.527,Vector3(.269,.511,.24),GILT,turn)
		blocks.box(p+Vector3.BACK*.616,Vector3(.254,.304,.184),JADE,turn)
		blocks.detail().box(p+turn*Vector3(0,.203,.659),Vector3(.239,.066,.094),RIM,turn)
	blocks.put(0,2.29,.591,.741,.733,.314,BRONZE,Basis(Vector3.BACK,.785))
	_daisy(Vector3(0,2.291,.786),.441)
	blocks.frame = Transform3D.IDENTITY

func _hourglass() -> void:
	blocks.frame = framing(CLOCK,0.)
	var half := 2.781
	var center := CLOCK+Vector3.UP*3.41
	var frame := Transform3D(Basis.IDENTITY,center)
	var curve: Array[Vector2] = [Vector2(1.84,-half),Vector2(2.04,-2.43),Vector2(2.077,-1.947),
		Vector2(1.991,-1.491),Vector2(1.68,-1.05),Vector2(.959,-.611),Vector2(.441,-.329),
		Vector2(.258,-.166),Vector2(.241,0),Vector2(.258,.166),Vector2(.441,.329),
		Vector2(.959,.611),Vector2(1.68,1.05),Vector2(1.991,1.491),Vector2(2.077,1.947),
		Vector2(2.04,2.43),Vector2(1.84,half)]
	_vessel(frame,curve,32,-2.)
	# Reflections follow the taper on the glass. The thin outer highlights
	# stay continuous at the neck from the normal battle angle.
	for angle: float in [-1.317,-1.196,.677,1.461]:
		var wide := angle< -1.26 or angle>1.41
		var prev := Vector3.ZERO
		var old := Vector3.ZERO
		for i in curve.size():
			var item := curve[i]
			var shift := angle+.133*sin(item.y*1.14)
			var u := Basis(Vector3.UP,shift)
			var r := item.x+.021
			var pos := center+u*Vector3(0,item.y,r)
			var w := .033 if wide else .016
			var edge := u*Vector3.RIGHT*(w+.014*r)
			if i>0:
				panes.quad(prev-old,pos-edge,pos+edge,prev+old,Color(0,0,1 if wide else 0))
			prev = pos
			old = edge
	_vessel(frame,[Vector2(1.71,-half),Vector2(1.913,-2.31),Vector2(1.94,-1.96),
		Vector2(1.817,-1.631),Vector2(1.54,-1.571),Vector2(.91,-1.634),Vector2(.47,-1.51),
		Vector2(.246,-1.46),Vector2(.131,-1.21),Vector2(.107,-.334),
		Vector2(.124,.193),Vector2(.347,.427),Vector2(1.41,1.053),
		Vector2(1.793,1.347),Vector2(1.867,1.583),Vector2(1.561,1.54),
		Vector2(1.11,1.571),Vector2(.773,1.521),Vector2(.004,1.482)],28,2.)
	disk(Vector3.UP*.27,2.464,.556,EMERALD,20)
	disk(Vector3.UP*.571,2.389,.227,BRONZE,20)
	for side in BOTH:
		var y: float = 3.41+side*half
		_ring(Vector3.UP*y,2.207,.187,.264,GILT,24)
		_ring(Vector3.UP*(y+.087*side),2.321,.121,.267,RIM,24)
		_ring(Vector3.UP*(y+.316*side),2.192,.303,.201,JADE,24)
		_ring(Vector3.UP*(y+.47*side),2.229,.11,.311,GILT,24)
	disk(Vector3.UP*6.63,2.17,.144,EMERALD,24)
	disk(Vector3.UP*6.76,1.496,.142,GILT,16)
	disk(Vector3.UP*6.87,1.077,.114,JADE,16)
	for i in 12:
		var a := Basis(Vector3.UP,i*TAU/12.)
		blocks.box(a*Vector3(0,6.771,1.813),Vector3(.146,.067,.561),GILT,a)
		blocks.box(a*Vector3(0,6.893,.877),Vector3(.123,.091,.291),RIM,a)
	_daisy(Vector3.UP*6.966,.744,Basis(Vector3.RIGHT,-PI*.5))
	# Split leaf handles echo the neck and grow back into the crown.
	for s: float in BOTH:
		for t in BOTH:
			var last := Vector3(s*2.11,.21,t*.771)
			for j in range(1,13):
				var a := PI*j/12.
				var p := Vector3(s*(2.11+.539*sin(3.*a)),.21+6.29*j/12.,t*(.771+.171*sin(a)))
				blocks.beam(last,p,.397,.431,JADE)
				for side in BOTH:
					var edge := Vector3(side*.214,0,.212)
					blocks.beam(last+edge,p+edge,.111,.137,GILT)
				last = p
			if t>0:
				_daisy(Vector3(s*2.407,2.611,1.134),.331)
				_daisy(Vector3(s*2.657,5.674,1.161),.257)
	for j in 16:
		var a := Basis(Vector3.UP,TAU*j/16.)
		blocks.box(a*Vector3(0,6.52,2.174),Vector3(.181,.364,.147),GOLD,a)
		blocks.box(a*Vector3(0,.316,2.435),Vector3(.224,.474,.221),BRASS,a)
	blocks.frame = Transform3D.IDENTITY

func _cellar() -> void:
	# Arcade edges follow the playable outline. A recessed arch at each
	# support keeps the bottle line visible through the front gallery.
	var serial := 0
	for i in layout.contour.size():
		var p := layout.contour[i]
		var q := layout.contour[(i+1)%layout.contour.size()]
		var length := p.distance_to(q)
		var count := maxi(1,roundi(length/2.56))
		var step := length/count
		var axis := Basis(Vector3.UP,-atan2(q.y-p.y,q.x-p.x))
		if axis.z.dot(Vector3(p.x,0,p.y))<0.: axis *= Basis(Vector3.UP,PI)
		for j in count:
			var c := p.lerp(q,(j+.5)/count)
			blocks.frame = Transform3D(axis,Vector3(c.x,0,c.y))
			blocks.put(0,-.67,.16,step+.21,1.21,.76,EMERALD)
			blocks.put(0,-.361,.489,step+.173,.492,.296,JADE)
			blocks.put(0,-.141,.473,step+.192,.113,.377,GILT)
			blocks.put(0,-.072,.29,step+.247,.137,.67,CREAM)
			blocks.put(0,.003,.527,step+.236,.071,.219,RIM)
			blocks.put(0,-1.187,.42,step+.12,.191,.371,BRONZE)
			var side := step*.5
			blocks.put(side,-2.16,.44,.281,4.11,.441,BRONZE)
			blocks.put(side,-2.16,.54,.173,4.261,.402,JADE)
			blocks.put(side,-.627,.478,.539,1.067,.611,EMERALD)
			for h in [-.181,-1.151,-2.97,-3.841]:
				blocks.put(side,h,.484,.491,.157,.664,GILT)
			for s: float in BOTH:
				var a := Basis(Vector3.BACK,-s*.821)
				blocks.put(s*step*.366,-.863,.591,step*.589,.196,.227,GILT,a)
				blocks.detail().put(s*step*.366,-.819,.692,step*.571,.048,.158,RIM,a)
			blocks.put(0,-.451,.589,step*.443,.144,.199,GOLD)
			if c.y>2.1 or absf(c.x)>13.:
				_daisy(Vector3(side,-.41,.761),.364)
			if c.y>4.7:
				blocks.put(0,-3.777,.911,step+.684,.214,1.474,BRONZE)
				blocks.put(0,-3.687,1.612,step+.711,.149,.17,GILT)
				blocks.put(0,-1.377,1.041,step+.611,.196,.257,COPPER)
				blocks.put(0,-1.431,1.184,step+.611,.071,.097,RIM)
				blocks.put(side,-1.406,.846,.194,.196,.891,BRASS)
				var bottles := maxi(1,roundi(step/1.373))
				for k in bottles:
					var x := ((k+.5)/bottles-.5)*step
					var foot := blocks.frame*Vector3(x,-3.544,1.109)
					blocks.put(x,-1.574,1.109,.263,.456,.271,BRONZE)
					blocks.put(x,-1.774,1.109,.341,.107,.341,GOLD)
					blocks.put(x,-3.604,1.109,.616,.161,.631,COPPER)
					_vessel(Transform3D(Basis.IDENTITY,foot),[Vector2(.29,0.),Vector2(.411,.13),
						Vector2(.411,1.076),Vector2(.334,1.223),Vector2(.149,1.33),Vector2(.149,1.567)],10)
					_barrel(foot,.373,1.147,10,3.+serial)
					_vessel(Transform3D(Basis.IDENTITY,foot+Vector3.UP*1.774),[Vector2(.064,-1.711),
						Vector2(.051,-.716),Vector2(.094,0)],7,3.+serial+38.)
					blocks.put(x,-1.981,1.109,.374,.137,.367,GILT)
					blocks.detail().put(x-.241,-2.663,1.431,.051,.538,.041,LINEN)
					serial += 1
	blocks.frame = Transform3D.IDENTITY

func _round_body(pos: Vector3,r: Vector3,tint: Color) -> void:
	for j in range(-3,4):
		var k := sqrt(1.-pow(j/3.57,2.))
		var a := pos+Vector3.UP*r.y*(.28*j)
		blocks.box(a,Vector3(r.x*1.47*k,r.y*.286,r.z*1.96*k),tint)
		blocks.box(a,Vector3(r.x*1.97*k,r.y*.287,r.z*1.34*k),tint)
		blocks.box(a,Vector3(r.x*1.79*k,r.y*.291,r.z*1.741*k),tint)

func _messenger() -> void:
	var scenery := blocks
	blocks = Voxels.new()
	# Alternating furry abdominal bands taper towards the sting.
	for j in 15:
		var z := (j-7)*.179-1.141
		var r := sqrt(1.-pow((j-7)/7.61,2.))
		var tint := DARK if j%5<2 else LEMON if j%5>2 else WAX
		blocks.put(0,0,z,1.96*r,1.61*r,.183,tint)
		blocks.put(0,0,z,1.56*r,1.956*r,.187,tint)
		blocks.put(0,0,z,1.14*r,2.066*r,.191,tint)
		for i in 9:
			var a := Basis(Vector3.BACK,i*TAU/9.+j*.41)
			blocks.detail().box(a*Vector3.UP*r*.927+Vector3.BACK*z,Vector3(.197,.26,.191),tint.lightened(.044),a)
	blocks.put(0,.031,-2.581,.317,.341,.46,DARK)
	_round_body(Vector3(0,.033,.011),Vector3(1.,.89,.81),WAX)
	_round_body(Vector3(0,.37,.844),Vector3(1.128,1.023,.974),BARK)
	_round_body(Vector3(0,.334,1.316),Vector3(1.039,.859,.797),LEMON)
	for s: float in BOTH:
		# Smiling eyes, cheek patches, ear guard and two curling aerials.
		for k in range(-2,3):
			blocks.put(s*.473+k*.074,.494-.033*k*k,2.07-.019*k*s,.094,.121,.123,DARK,Basis(Vector3.BACK,-k*.371))
		blocks.put(s*.659,.211,2.048,.234,.101,.137,Color("fa7850"))
		blocks.put(s*.061,.131,2.116,.131,.074,.081,Color("98331f"),Basis(Vector3.BACK,s*.389))
		blocks.put(s*1.014,.226,.861,.212,.894,.624,DARK)
		blocks.put(s*1.137,.317,.849,.107,.447,.457,COPPER)
		blocks.put(s*1.206,.357,.866,.089,.286,.287,GOLD,Basis(Vector3.RIGHT,.764))
		var a := Vector3(s*.43,1.14,1.071)
		for j in range(1,7):
			var b := Vector3(s*(.43+.16*j),1.221+.391*j-.036*j*j,1.07+.017*j)
			blocks.beam(a,b,.123,.137,DARK)
			blocks.box(b,Vector3.ONE*(.14 if j<6 else .234),DARK)
			a = b
		var goggles := Transform3D(Basis(Vector3.UP,s*.314)*Basis(Vector3.RIGHT,.731),Vector3(s*.513,1.126,1.43))
		blocks.frame = goggles
		disk(Vector3.ZERO,.531,.227,DARK)
		disk(Vector3.UP*.119,.486,.143,COPPER)
		disk(Vector3.UP*.213,.447,.083,RIM)
		disk(Vector3.UP*.267,.373,.094,SLATE)
		disk(Vector3.UP*.321,.291,.051,Color("3e5c71"))
		blocks.put(-.117,.364,-.114,.107,.041,.264,LINEN,Basis(Vector3.UP,.434))
		blocks.put(.174,.369,.071,.097,.041,.089,Color("b9f2ff"))
		blocks.frame = Transform3D.IDENTITY
		blocks.beam(Vector3(s*.834,.984,1.24),Vector3(s*1.064,.413,.37),.26,.231,DARK)
		blocks.beam(Vector3(s*1.041,.457,.43),Vector3(s*.994,-.28,-.059),.23,.181,BRONZE)
		_round_body(Vector3(s*.856,-.567,1.089),Vector3(.334,.31,.517),CREAM)
		_round_body(Vector3(s*.749,-.701,1.531),Vector3(.257,.221,.271),DARK)
		blocks.beam(Vector3(s*.541,-.566,-.114),Vector3(s*.706,-1.016,-.734),.207,.227,DARK)
		blocks.put(s*.723,-1.037,-.771,.294,.294,.421,BARK)
	# A stave cask held between the mittened paws.
	blocks.frame = Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,-.979,1.844))
	for i in 12:
		var a := Basis(Vector3.UP,TAU*i/12.)
		blocks.box(a*Vector3(0,0,.668),Vector3(.366,1.36,.144),OAK if i%3==1 else BRONZE,a)
	for h in [-.637,-.394,.396,.637]:
		_ring(Vector3.UP*h,.804,.117,.131,DARK if absf(h)<.5 else GOLD,12)
	disk(Vector3.UP*.601,.654,.174,WOOD)
	disk(Vector3.UP*.711,.571,.117,BRONZE)
	for i in 7:
		var a := Basis(Vector3.UP,i*PI/3.)
		disk(Vector3.UP*.794+a*Vector3.BACK*(.281 if i<6 else 0.),.127,.104,LEMON,6)
	pilot = blocks.attach(root,"Barrel courier",material)
	# Each wing has a broad forewing and a smaller trailing lobe.
	for s: float in BOTH:
		blocks = Voxels.new()
		for k in 2:
			var prev := Vector3.ZERO
			var span := 1.893 if k==0 else 1.347
			for i in 9:
				var f := (i+.5)/9.
				var t := sin(f*PI)
				var p := Vector3(s*span*f,.143*sin(f*2.1),-.663*f-k*.839*f)
				var w := (.292+.594*t)*(1.-k*.339)
				var a := Basis(Vector3.UP,s*(.337+k*.523))
				var d := Vector3(span*.161,.077,w)
				blocks.box(p,d,Color("b5e3f3") if i%3 else LINEN,a)
				blocks.box(p+Vector3.UP*.039,d*Vector3(1.,.74,.84),Color("d6efff"),a)
				blocks.beam(prev+Vector3.UP*.093,p+Vector3.UP*.093,.047,.041,LINEN)
				prev = p
		var wing := blocks.attach(pilot,"Lace wing",material,false)
		wing.position = Vector3(.324*s,.953,.037)
		wings.append(wing)
	blocks = scenery

func _press() -> void:
	# Two independently rotating grooved drums squeeze honey into the gallery.
	blocks.frame = framing(MILL,.274)
	blocks.put(0,-1.211,0,4.117,1.883,2.283,EMERALD)
	blocks.put(0,-.394,0,4.27,.291,2.361,GILT)
	for s: float in BOTH:
		blocks.put(1.43*s,.361,0,.477,1.711,2.11,BRONZE)
		blocks.put(1.44*s,.97,.077,.553,.147,2.33,RIM)
		blocks.put(1.437*s,.431,1.07,.343,.697,.227,JADE)
		blocks.put(1.431*s,-2.133,-.394,.513,4.271,.724,BRONZE)
		blocks.put(1.434*s,-2.189,.044,.417,4.26,.29,JADE)
	blocks.frame = Transform3D.IDENTITY
	for s: float in BOTH:
		var saved := blocks
		blocks = Voxels.new()
		disk(Vector3.ZERO,.457,3.437,GOLD,12)
		for i in 12:
			var a := Basis(Vector3.UP,TAU*i/12.)
			blocks.box(a*Vector3(0,0,.44),Vector3(.157,2.563,.177),WAX if i%2 else RIM,a)
		for k in BOTH:
			disk(Vector3.UP*(1.731*k),.514,.194,DARK)
			for i in 11:
				var a := Basis(Vector3.UP,TAU*i/11.)
				blocks.box(a*Vector3(0,1.76*k,.563),Vector3(.174,.184,.237),GOLD,a)
			disk(Vector3.UP*(1.877*k),.367,.154,COPPER)
			disk(Vector3.UP*(1.984*k),.171,.217,RIM,6)
		var roll := blocks.attach(root,"Honey press",material)
		roll.position = framing(MILL,.274)*Vector3(0,.451,.556*s)
		rollers.append(roll)
		blocks = saved
	var frame := framing(MILL,.274)
	var last := Vector3(0,.57,.071)
	for p: Vector3 in [Vector3(0,.93,.381),Vector3(0,.957,.693),Vector3(0,.621,1.044),
		Vector3(0,.071,1.137),Vector3(0,-.647,1.247),Vector3(0,-1.26,1.57),Vector3(0,-1.41,2.14)]:
		var w := Vector3.RIGHT*.947
		honey.quad(frame*(last-w),frame*(last+w),frame*(p+w),frame*(p-w),Color.WHITE)
		for j in 4: honey.uv.append(Vector2(1.,0))
		last = p
	var flowers := [Vector3(-17.477,1.16,.01),Vector3(-16.863,.731,2.44),
		Vector3(-17.471,1.246,4.54),Vector3(-16.141,.681,5.277)]
	for i in flowers.size():
		var p: Vector3 = flowers[i]
		blocks.frame = framing(p,.247 if i%2 else .466)
		disk(Vector3.DOWN*2.67,.833,2.91,EMERALD)
		disk(Vector3.DOWN*1.473,.897,.387,BRONZE)
		disk(Vector3.DOWN*1.246,.911,.137,GILT)
		blocks.put(0,-.761,0,.241,1.417,.241,MOSS)
		for s: float in BOTH:
			var leaf := Basis(Vector3.BACK,-.193*s)
			for k in 5:
				var pos := Vector3((.151+.214*k)*s,-.879+.151*sin(.889*k),.173)
				var w := .234+.427*sin(k*PI*.25)
				blocks.box(pos,Vector3(.284,.129,w+.167),GILT,leaf)
				blocks.box(pos+Vector3.UP*.061,Vector3(.241,.083,w),JADE if k%2 else MOSS,leaf)
				blocks.detail().box(pos+Vector3.UP*.119,Vector3(.254,.067,.059),RIM,leaf)
		blocks.frame *= Transform3D(Basis(Vector3.RIGHT,.936),Vector3.ZERO)
		disk(Vector3.ZERO,.617,.417,WOOD)
		disk(Vector3.UP*.179,.571,.257,BRONZE)
		disk(Vector3.UP*.29,.46,.174,COPPER)
		for j in 17:
			var r := sqrt(j/17.)*.413
			var a := Basis(Vector3.UP,j*2.397)
			blocks.glow = .271
			blocks.box(a*Vector3(0,.407,r),Vector3(.129,.147,.139),WAX if j%3 else LEMON,a)
			blocks.glow = 0.
		for j in 13:
			var a := Basis(Vector3.UP,TAU*j/13.)
			var tilt := a*Basis(Vector3.RIGHT,.176)
			blocks.box(a*Vector3(0,.037,.879),Vector3(.411,.249,.821),LEMON,tilt)
			blocks.box(a*Vector3(0,-.046,1.216),Vector3(.251,.211,.367),TIP,tilt)
			blocks.detail().box(a*Vector3(0,.149,.677),Vector3(.133,.074,.493),WAX,tilt)
			blocks.box(a*Vector3(0,.316,.551),Vector3(.153,.173,.131),GOLD,a)
		blocks.frame = Transform3D.IDENTITY
		var joint := Vector3(p.x,2.231+.057*i,p.z-.341)
		var manifold := Vector3(-16.717,2.227,p.z-1.044)
		_pipe([manifold,joint,Vector3(p.x,p.y+.091,p.z-.221)],.119)
	_pipe([CLOCK+Vector3(-1.41,1.489,1.117),Vector3(-16.717,1.49,-3.831),
		Vector3(-16.717,2.227,-3.831),Vector3(-16.717,2.227,4.317)],.182)
	_pipe([MILL+Vector3(0,-1.347,2.084),Vector3(-11.114,-2.217,9.176),
		Vector3(-8.691,-2.167,9.384)],.297)

	var feeder := Vector3(-8.691,-2.167,9.384)
	disk(feeder,.459,.853,BRONZE)
	for s: float in BOTH: disk(feeder+Vector3.UP*(s*.41),.493,.137,GOLD)
	_pipe([feeder,feeder+Vector3.UP*.716,feeder+Vector3(.489,.716,.091)],.147)

func _brewery() -> void:
	# A copper still, sight tube and exposed bottles on two wooden shelves.
	blocks.frame = framing(BREWER,-.087)
	disk(Vector3.UP*.127,2.43,.414,SLAB,20)
	disk(Vector3.UP*.29,2.416,.184,GOLD,20)
	disk(Vector3.UP*1.43,2.147,2.23,EMERALD,20)
	disk(Vector3.UP*1.551,2.219,1.901,JADE,20)
	for h in [.43,2.43,2.686]:
		_ring(Vector3.UP*h,2.34,.147,.246,GILT,20)
	for i in 18:
		var a := Basis(Vector3.UP,TAU*i/18.)
		blocks.box(a*Vector3(0,1.427,2.261),Vector3(.237,2.127,.223),COPPER,a)
		blocks.box(a*Vector3(0,1.427,2.373),Vector3(.063,2.211,.054),GOLD,a)
		for j in 8:
			var b := Basis(Vector3.RIGHT,-PI*j/16.)
			var c := Basis(Vector3.RIGHT,-PI*(j+1)/16.)
			if i%3==0: blocks.beam(Vector3.UP*2.64+a*b*Vector3.BACK*2.179,
				Vector3.UP*2.64+a*c*Vector3.BACK*2.179,.196,.217,COPPER)
	blocks.frame = Transform3D.IDENTITY
	_dome(BREWER+Vector3.UP*2.64,2.109,1.)
	_vessel(framing(BREWER,0.),[Vector2(2.08,2.43),Vector2(2.016,3.087),Vector2(1.969,3.34),
		Vector2(1.77,3.34),Vector2(.003,3.29)],24,2.)
	for item: Vector3 in [Vector3(4.761,1.,.216),Vector3(4.94,.764,.277),
		Vector3(5.294,.54,.716),Vector3(5.614,.817,.181),Vector3(5.773,.641,.147)]:
		disk(BREWER+Vector3.UP*item.x,item.y,item.z,GOLD if item.y>.7 else BRONZE,12)
	_pipe([BREWER+Vector3(0,5.71,0),BREWER+Vector3(0,6.71,0),BREWER+Vector3(1.47,6.71,0),
		BREWER+Vector3(1.47,3.94,0)],.267,false)
	_pipe([BREWER+Vector3(-.27,5.41,0),BREWER+Vector3(-2.711,5.41,0),
		BREWER+Vector3(-2.711,3.719,0)],.211,false)
	var gauge := BREWER+Vector3(-2.711,0,0)
	disk(gauge+Vector3.UP*.831,.547,1.651,BRONZE)
	for h in [1.81,4.126]:
		disk(gauge+Vector3.UP*h,.731,.341,COPPER)
		_ring(gauge+Vector3.UP*(h+.117),.761,.076,.168,RIM,12)
	_barrel(gauge+Vector3.UP*1.94,.597,2.111,12)
	_barrel(gauge+Vector3.UP*1.94,.531,1.441,12,2.)
	for s: float in BOTH: blocks.box(gauge+Vector3(s*.557,3.073,0),Vector3(.096,2.331,.117),GOLD)
	_gate(framing(Vector3(12.674,0,-4.381),-.479,.918),false)
	_shop(Vector3(7.244,.0,-8.453))
	_shop(Vector3(14.681,-.021,-5.113),.56)
	for i in 6:
		blocks.put(10.33,.099+.158*i,-5.73-.297*i,1.057,.179,.331,BRONZE)
		blocks.put(10.33,.159+.158*i,-5.67-.297*i,1.161,.117,.237,CREAM)
	for x in [9.741,10.919]:
		blocks.beam(Vector3(x,.461,-5.61),Vector3(x,1.474,-7.37),.131,.163,GILT)
		for i in 2:
			blocks.put(x,.281+i*.507,-5.61-1.76*i,.143,.451+i*1.03,.151,EMERALD)

func _shop(p: Vector3,r := 1.) -> void:
	blocks.frame = framing(p,.0,r)
	blocks.put(0,1.276,0,3.711,2.54,1.673,EMERALD)
	blocks.put(0,1.281,.806,3.071,2.117,.287,BRONZE)
	blocks.put(0,1.281,.969,2.773,1.94,.131,DARK)
	blocks.put(0,2.617,0,3.917,.267,2.041,GILT)
	blocks.put(0,2.771,0,3.964,.114,2.073,CREAM)
	blocks.put(0,2.857,0,3.716,.124,1.837,COPPER)
	blocks.put(0,2.937,0,3.39,.093,1.573,JADE)
	blocks.put(0,3.037,0,3.081,.147,1.361,EMERALD)
	for i in 7:
		blocks.put((i-3)*.489,2.906,.083,.067,.317,1.674,GILT)
		blocks.put((i-3)*.489,2.741,1.049,.147,.151,.163,BRONZE)
	for item: Vector3 in [Vector3(3.211,.633,.226),Vector3(3.396,.542,.194),
		Vector3(3.61,.459,.267),Vector3(3.833,.326,.211),Vector3(4.013,.164,.153)]:
		var hub := Vector3(-.691,item.x,0)
		disk(hub,item.y,item.z,GILT,12)
		disk(hub-Vector3.UP*.093,item.y+.013,.049,COPPER,12)
	blocks.put(-.691,3.364,.519,.26,.311,.097,DARK)
	for i in 4:
		var a := Basis(Vector3.BACK,PI*.25*i)
		blocks.put(.861,3.366,.719,.617,.134,.114,GILT,a)
	blocks.put(.861,3.226,.677,.093,.614,.131,BRONZE)
	for s: float in BOTH:
		blocks.put(s*1.679,1.331,.643,.231,2.381,.843,JADE)
		blocks.put(s*1.679,1.341,1.016,.089,2.331,.163,RIM)
	for j in 2:
		var y := .411+j*.841
		blocks.put(0,y,.941,2.941,.149,.911,OAK)
		for i in 5:
			var x := (i-2)*.517
			var h := .301+.131*((i+j)%3)
			blocks.put(x,y+.104+h*.5,1.131,.362,h,.31,WAX)
			blocks.glow = .611
			blocks.put(x-.061,y+.09+h*.5,1.291,.121,h*.713,.074,LEMON)
			blocks.glow = 0.
			blocks.put(x,y+h+.141,1.131,.267,.133,.271,GOLD)
	_daisy(Vector3(0,2.69,1.11),.331)
	blocks.frame = Transform3D.IDENTITY

func _dome(at: Vector3,r: float,stretch: float) -> void:
	var curve: Array[Vector2] = []
	for j in 10:
		var a := j*PI/18.
		curve.append(Vector2(maxf(.011,cos(a)*r),sin(a)*r*stretch))
	_vessel(Transform3D(Basis.IDENTITY,at),curve,20)

func _conservatory(at: Vector3,r: float,stretch: float) -> void:
	disk(at-Vector3.UP*1.56,r+.241,3.417,SLAB,16)
	disk(at+Vector3.UP*.171,r+.193,.34,EMERALD,16)
	_ring(at+Vector3.UP*.336,r+.156,.141,.261,GILT,16)
	if at.z>0.:
		for y in [-.477,-2.979]:
			_ring(at+Vector3.UP*y,r+.294,.169,.216,BRONZE,16)
			_ring(at+Vector3.UP*(y+.117),r+.297,.093,.211,GILT,16)
		for i in 8:
			var a := Basis(Vector3.UP,i*PI*.25)
			var col := at+a*Vector3(0,-1.741,r+.243)
			blocks.box(col,Vector3(.214,3.041,.314),JADE,a)
			blocks.box(col+a*Vector3.BACK*.153,Vector3(.087,2.973,.079),GILT,a)
	var h := r*.616
	_vessel(framing(at,0.),[Vector2(r,.336),Vector2(r,h)],20)
	_dome(at+Vector3.UP*h,r,stretch)
	disk(at+Vector3.UP*.319,r*.961,.176,MOSS,16)
	for i in 8:
		var a := Basis(Vector3.UP,i*PI*.25+.37)
		var last := at+a*Vector3(0,.31,r)
		blocks.box(last+Vector3.UP*(h-.31)*.5,Vector3(.113,h-.31,.117),GILT,a)
		last.y = at.y+h
		for j in range(1,10):
			var t := j*PI/18.
			var p := at+a*Vector3(0,h+sin(t)*r*stretch,r*cos(t))
			blocks.beam(last,p,.078,.091,COPPER)
			last = p
	var spire := at+Vector3.UP*(h+r*stretch)
	disk(spire,r*.24,.141,GOLD,12)
	disk(spire+Vector3.UP*.117,r*.18,.111,BRONZE,12)
	blocks.box(spire+Vector3.UP*.264,Vector3(.177,.204,.177),GILT,Basis(Vector3.UP,.785))
	for i in 3:
		var root_pos := at+Vector3((i-1)*r*.441,.417,-.14)
		var end := root_pos+Vector3(.187,(.67+.174*i)*r*stretch,.244)
		blocks.beam(root_pos,end,.131,.157,MOSS)
		_orchid(blocks,end,r*(.269+.053*(i%2)),.23*i-.311)
		for s: float in BOTH:
			_frond(blocks,root_pos,Vector3(r*.334*s,r*.367,r*.312),.327*r)


func _orchid(batch: Voxels,at: Vector3,size: float,turn: float) -> void:
	var saved := batch.frame
	batch.frame = saved*framing(at,turn,size)*Transform3D(Basis(Vector3.RIGHT,-.696),Vector3.ZERO)
	for j in 5:
		var a := Basis(Vector3.BACK,j*TAU/5.+.116)
		var c := PINK if j%2==0 else Color("ff56bd")
		for i in 5:
			var w: float = [.37,.617,.856,.71,.391][i]
			var p := Vector3(0,.301+i*.191,-.314+.06*(i-2)*(i-2))
			batch.box(a*p,Vector3(w,.23,.267),c.lerp(LINEN,.039*i),a)
			batch.detail().box(a*(p+Vector3.BACK*.144),Vector3(w*.307,.227,.071),
				c.lerp(CORAL,.97-.198*i),a)
		batch.box(a*Vector3(0,.317,.066),Vector3(.317,.614,.291),CORAL,a)
	batch.put(0,-.264,.276,.49,.471,.327,Color("a51064"))
	batch.put(0,.036,.321,.411,.447,.393,Color("d91f69"))
	for k in 3:
		batch.put((k-1)*.141,-.131+sin(k)*.11,.517,.144,.229,.211,LEMON,Basis(Vector3.BACK,(k-1)*.331))
	batch.frame = saved

func _frond(batch: Voxels,at: Vector3,d: Vector3,width: float) -> void:
	var facing := d.normalized()
	var across := Vector3.UP.cross(facing).normalized()
	var prev := at
	var phase := d.x*1.733+d.z*.917+at.x*.637
	var low := at.y< -4.11
	var shade := STEM.lerp(LEAF,rng.randf()*.463+.147)
	if low: shade = Color("0d4c3c").lerp(MOSS,.5+.48*sin(phase))
	elif cos(phase)>.521: shade = Color("15604e")
	var blade := width<.891 or sin(phase)<-.147
	var fern := width>1.167 and cos(phase)<-.491
	var arch := .469+.339*absf(cos(1.493*phase))
	var sway := batch.sway
	var shine := batch.glow
	for i in range(1,8):
		var f := i/7.
		var t := sin(f*PI)
		var p := at+d*f+Vector3.UP*t*width*arch+across*width*t*sin(phase)*.327
		var w := width*(.191+.871*t)
		if blade: w *= (1.11-f*.593)
		var light := maxf(0.,f*.139+.094*sin(phase))
		var chip := shade.lerp(LEAF,light*.397 if low else light)
		batch.sway = .037*f
		if fern and i<7:
			var foot := (prev+p)*.5
			batch.beam(prev,p,width*.219,width*.071,chip)
			for s: float in BOTH:
				var tip := foot+across*s*w*.563+facing*w*.237+Vector3.UP*s*.141*width
				batch.beam(foot,tip,width*.219,width*.099,chip.lightened(.043))
				batch.detail().beam(foot+Vector3.UP*.074,tip+Vector3.UP*.074,width*.044,.064,LEAF)
		else:
			batch.beam(prev,p,w,width*.134,chip)
			if i in [2,4,5]:
				batch.detail().beam(prev+across*w*.347,p+across*w*.311,width*.141,width*.153,chip.lerp(LEAF,.174))
		batch.glow = 0. if low else .251*light
		var vein := shade.lerp(LEAF,.317 if low else .619)
		batch.detail().beam(prev+Vector3.UP*width*.061,p+Vector3.UP*width*.061,width*.059,width*.071,vein)
		prev = p
	batch.sway = sway
	batch.glow = shine

func _gardens() -> void:
	# These inlaid wax seals lie flush below tower feet.
	for p: Vector2 in [Vector2(-9.81,1.31),Vector2(-4.54,-1.79),Vector2(3.71,2.11),
		Vector2(7.71,-2.694),Vector2(12.41,3.31),Vector2(-.41,5.821)]:
		if layout.road_distance_squared(p)<2.544 or layout.surface(p)!=0.: continue
		var hub := Vector3(p.x,.011,p.y)
		disk(hub,.777,.033,GOLD,6)
		disk(hub+Vector3.UP*.017,.671,.023,Color("da8a38"),6)
		_daisy(hub+Vector3.UP*.041,.346,Basis(Vector3.RIGHT,-PI*.5))
	for i in range(3,layout.props.size()):
		var spot := layout.props[i]
		var p := Vector3(spot.x,0,spot.y)
		match i:
			3: p += Vector3(.127,0,.733)
			4: p += Vector3(.744,0,.711)
			5: p += Vector3(-.244,0,.174)
			6: p += Vector3(.166,0,.697)
			7: p += Vector3(-.191,0,.037)
			9: p += Vector3(-.239,0,.513)
			11: p += Vector3(.176,0,.334)
		disk(p,.693,.192,CREAM,8)
		disk(p+Vector3.UP*.123,.616,.11,MOSS,8)
		for j in 8:
			var a := Basis(Vector3.UP,j*PI/4.)
			var seed := p+a*Vector3.BACK*.487
			blocks.box(seed+Vector3.UP*.19,Vector3(.173,.308,.224),LEAF,a)
			blocks.detail().box(seed+Vector3.UP*.364,Vector3(.197,.169,.147),PINK if j%2 else LINEN,a)
		if i in [3,5,9,11]:
			_attendant(p,i)
			if i in [9,11]: _trolley(p+Vector3(.883 if i==9 else -.931,.026,.064))
		else:
			var h := 1.279 if spot.y<0. else .746
			blocks.box(p+Vector3.UP*(.5*h),Vector3(.149,h,.146),BRONZE)
			blocks.glow = .957
			blocks.box(p+Vector3.UP*h,Vector3(.43,.486,.43),LAMP)
			blocks.glow = 0.
			for s: float in BOTH:
				blocks.box(p+Vector3.UP*(h+.279*s),Vector3(.591,.109,.592),GOLD)
				blocks.box(p+Vector3(s*.206,h,.216),Vector3(.073,.49,.086),COPPER)
				blocks.box(p+Vector3(.206,h,s*.217),Vector3(.073,.49,.086),COPPER)
	var last := Vector2(-40.,-40.)
	for i in range(0,layout.path.size()-1,2):
		var v := layout.path[i]
		var dir := v.direction_to(layout.path[i+1])
		for s: float in BOTH:
			if rng.randf()<.497: continue
			var q: Vector2 = v+Vector2(dir.y,-dir.x)*s*rng.randf_range(1.097,1.321)
			if q.distance_squared_to(last)<.55 or layout.road_distance_squared(q)<1.041 or layout.surface(q)!=0.: continue
			last = q
			_posy(Vector3(q.x,-.063,q.y),MOSS.lerp(LEAF,rng.randf()))
			if i%3==0:
				blocks.box(Vector3(q.x,.066,q.y),Vector3(.391,.177,.471),CREAM)
				blocks.box(Vector3(q.x,.151,q.y),Vector3(.281,.073,.381),GOLD)

func _trolley(at: Vector3) -> void:
	blocks.frame = framing(at,-.166)
	blocks.put(0,.248,0,.847,.176,.541,OAK)
	for i in 3:
		var row := 1. if i>1 else 0.
		var p := Vector3(-.173+.346*(i%2)+.151*row,.493+.314*row,0)
		blocks.box(p,Vector3(.311,.311,.341),WAX)
		blocks.detail().box(p,Vector3(.183,.334,.374),LEMON)
		blocks.detail().box(p,Vector3(.057,.364,.391),LINEN)
	for z in BOTH:
		for x in BOTH:
			blocks.put(x*.286,.184,z*.307,.23,.244,.121,DARK,Basis(Vector3.BACK,.73))
			blocks.put(x*.286,.184,z*.357,.114,.117,.089,GILT)
	blocks.frame = Transform3D.IDENTITY

func _attendant(p: Vector3,i: int) -> void:
	var saved := blocks
	blocks = Voxels.new()
	for j in 3:
		blocks.put(0,.247+j*.141,0,.473,.151,.437,LEMON if j%2 else DARK)
	_round_body(Vector3(0,.674,.083),Vector3(.334,.31,.321),LEMON)
	for s: float in BOTH:
		blocks.put(s*.141,.707,.403,.091,.154,.071,DARK)
		blocks.put(s*.136,.119,.036,.133,.191,.154,BARK)
		blocks.put(s*.297,.47,.114,.147,.134,.147,BARK)
		blocks.put(s*.244,.997,.023,.054,.219,.061,BARK,Basis(Vector3.BACK,-s*.391))
		blocks.put(s*.317,1.089,.031,.107,.086,.091,WOOD)
		blocks.put(s*.367,.531,-.171,.237,.073,.357,LINEN,Basis(Vector3.BACK,s*.434))
	blocks.put(0,.864,.037,.741,.093,.679,DARK)
	blocks.put(0,.929,.044,.774,.093,.647,CREAM)
	blocks.put(0,1.09,.044,.411,.194,.384,LINEN)
	blocks.put(0,.937,.367,.241,.14,.147,WAX)
	blocks.put(0,.62,.413,.091,.061,.067,BRONZE)
	blocks.put(0,.974,.017,.514,.107,.513,LINEN)
	blocks.put(0,.437,.391,.417,.287,.321,OAK)
	blocks.put(0,.471,.391,.094,.353,.337,GOLD)
	var worker := blocks.attach(root,"Apiarist",material)
	worker.set_meta("station",p+Vector3.UP*.179)
	worker.set_meta("route",.43*i)
	workers.append(worker)
	blocks = saved

func _horizon() -> void:
	# The rear ironwork catches the sun between layers of broad leaves.
	for i in 37:
		var a := TAU*i/37.
		var p := Vector3(18.944*sin(a),-9.937,13.71*cos(a))
		var b := TAU*(i+1)/37.
		var q := Vector3(18.944*sin(b),-9.937,13.71*cos(b))
		var axis := Basis(Vector3.UP,-atan2(q.z-p.z,q.x-p.x))
		var centre := (p+q)*.5
		var length := p.distance_to(q)
		backdrop.box(centre,Vector3(length+.24,3.417,.914),EMERALD,axis)
		backdrop.box(centre+Vector3.UP*1.631,Vector3(length+.27,.49,1.161),GILT,axis)
		backdrop.box(centre+Vector3.UP*1.957,Vector3(length+.224,.214,1.107),RIM,axis)
		backdrop.box(centre-Vector3.UP*1.579,Vector3(length+.147,.431,1.033),BRONZE,axis)
		backdrop.box(centre-Vector3.UP*1.837,Vector3(length+.111,.159,1.079),GOLD,axis)
		backdrop.box(p,Vector3(.311,3.217,1.116),JADE,axis)
		backdrop.box(p,Vector3(.134,3.171,1.163),GILT,axis)
		var gem := centre+axis.z*.517
		backdrop.box(gem,Vector3(1.171,1.198,.233),BRONZE,axis*Basis(Vector3.BACK,.785))
		backdrop.box(gem+axis.z*.141,Vector3(.887,.901,.173),GILT,axis*Basis(Vector3.BACK,.785))
		backdrop.box(gem+axis.z*.281,Vector3(.547,.567,.144),JADE,axis*Basis(Vector3.BACK,.785))
		backdrop.box(centre-axis.z*3.431+Vector3.UP*.671,Vector3(length+.511,3.139,6.611),STEM,axis)
		backdrop.box(centre-axis.z*6.447+Vector3.UP*2.981,Vector3(length+.361,2.417,4.671),Color("173e34"),axis)
	for i in 32:
		var a := TAU*i/32.
		var p := Vector3(17.29*sin(a),-9.67,11.043*cos(a))
		var q := p+Vector3(0.,1.974+.479*sin(a*14.),0.)
		backdrop.beam(p,q,.836,.866,STEM)
		for j in 3:
			var t := a+j*2.197
			_frond(backdrop,q,Vector3(5.07*sin(t),1.039+1.094*sin(t*2.73),4.871*cos(t)),3.081)
	for i in 19:
		var x := (i-9)*2.31+rng.randf_range(-.871,.871)
		var p := Vector3(x,-4.,-13.261+rng.randf())
		backdrop.box(p,Vector3(4.13,3.911,2.317),STEM)
		var q := p+Vector3(1.71*sin(x),4.767+1.481*cos(x*.66),0)
		backdrop.beam(p,q,.271,.341,STEM)
		backdrop.beam(p,p*Vector3(.819,2.391,.811),.877,.914,STEM)
		for j in 5:
			var a := j*2.397+x
			_frond(backdrop,q,Vector3(3.47*sin(a),1.371*cos(j+1),2.661*cos(a)),1.47+.413*absf(sin(x)))
	for x in range(-24,25,4):
		var last := Vector3(x,-6.,-15.31)
		for j in range(1,14):
			var a := j*PI/27.
			var p := Vector3(x,-6.+17.*sin(a),-15.31+10.*(1.-cos(a)))
			backdrop.beam(last,p,.214,.216,BRONZE)
			backdrop.beam(last+Vector3.BACK*.126,p+Vector3.BACK*.126,.071,.127,RIM)
			last = p
	for s: float in BOTH:
		var side := Vector3(s*24.,0,-6.)
		var tip := side+Vector3.UP*10.986
		var knee := side+Vector3(s*2.83,7.74,.34)
		var foot := side+Vector3(s*2.83,-4.31,.34)
		var end := Vector3(s*17.764,-9.21,-6.)
		for shift: float in [-.24,.24]:
			var d := Vector3.BACK*shift
			backdrop.beam(tip+d,knee+d,.277,.284,COPPER)
			backdrop.beam(knee+d,foot+d,.271,.276,JADE)
			backdrop.beam(foot+d,end+d,.277,.284,GOLD)
		for at: Vector3 in [tip,knee,foot]:
			backdrop.box(at,Vector3(.911,1.261,.927),EMERALD)
			for t in BOTH:
				backdrop.box(at+Vector3.UP*(t*.481),Vector3(1.083,.243,1.077),GILT)
		backdrop.beam(end+Vector3.UP*.481,side+Vector3(0,-6.,-9.31),.417,.391,BRONZE)
	for j: int in [4,6,8,10,13]:
		var a := j*PI/27.
		backdrop.put(0,-6.+17.*sin(a),-15.31+10.*(1.-cos(a)),50.,.127,.146,GOLD)
	for i in 41:
		var angle := i*TAU/41.
		var p := Vector3(22.*sin(angle),-8.471,16.11*cos(angle))
		if p.z>2.11: continue
		var end := p+Vector3(0,7.176+sin(angle*6.21)*1.91,0)
		backdrop.beam(p,end,.391,.347,STEM)
		backdrop.beam(p,p*Vector3(.793,1.181,.817),.861,.916,MOSS)
		for j in 4:
			var a := j*2.397+angle
			_frond(backdrop,end,Vector3(4.71*sin(a),1.71*cos(i+j),3.11*cos(a)),2.41)
	for s: float in BOTH:
		var p := Vector3(16.451*s,-2.041,13.617)
		var start := p-Vector3(s*1.117,3.77,1.713)
		backdrop.beam(start,p,.311,.414,STEM)
		for j in 9:
			var a := j*2.397
			_frond(backdrop,start,Vector3(5.831*sin(a),1.94+.437*cos(j),4.91*cos(a)),2.31)
		_orchid(backdrop,p,1.947,-s*.304)
		var next := p+Vector3(s*-2.001,-1.381,1.157)
		backdrop.beam(start,next,.214,.237,MOSS)
		_orchid(backdrop,next,1.147,-s*.479)

func _airborne() -> void:
	# Follow the flowers, roof and bottle line. Keep the open fields
	# between the hives free of drifting specks at normal battle angles.
	var specks := Voxels.new()
	var surface := ShaderMaterial.new()
	surface.shader = preload("res://world/drift.gdshader")
	_flows.append(surface)
	for i in 125:
		var u := rng.randf()
		var v := rng.randf()
		var p := Vector3(34.*u-17.1,1.164+4.917*v,-7.717-.814*sin(i))
		if i%3==0:
			p = Vector3(26.41*u-13.723,-3.59+1.747*v,9.631-6.071*(u-.5)*(u-.5))
		elif i%3==1:
			p = Vector3(-17.987 if i%2 else 16.411,1.139+2.737*v,11.27*u-4.571)
		specks.gradient = rng.randf()
		if i%7==1 and i%3!=0:
			specks.sway = 3.
			for wing: float in BOTH:
				specks.glow = wing
				specks.box(p,Vector3(.137,.047,.143),LEMON if i%2 else LINEN)
		else:
			specks.sway = 4.
			specks.glow = 0.
			specks.box(p,Vector3.ONE*(.061+.037*sin(i)),LAMP if i%2 else TIP)
	_weather = specks.attach(root,"Garden pollen",surface,false)
	_weather.extra_cull_margin = 1.751

func animate(t: float) -> void:
	super.animate(t)
	var yaw := .769+.086*sin(1.569*t)
	var sway := Vector3(.361*sin(t*1.173),.191*cos(t*2.91),.177*sin(t*1.687))
	pilot.transform = Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,.037+.083*sin(t*2.137)),PILOT+sway)
	var beat := .721+.543*sin(25.317*t)
	for i in 2:
		var s := -1. if i==0 else 1.
		wings[i].rotation.z = s*beat
		rollers[i].basis = Basis(Vector3.UP,.274)*Basis(Vector3.BACK,PI*.5)*Basis(Vector3.UP,s*(1.473*t+.081*sin(t*1.91)))
	for worker in workers:
		var station: Vector3 = worker.get_meta("station")
		var phase: float = worker.get_meta("route")
		var u := t*1.813+phase
		worker.position = station+Vector3(.233*sin(u),.047*absf(sin(u*3.)),.076*cos(u))
		worker.rotation = Vector3(.077*sin(u),.823*cos(u),.087*sin(3.*u))
