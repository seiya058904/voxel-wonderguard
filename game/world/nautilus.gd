extends "res://world/atelier.gd"
## A living observatory. The ivory mantle is tessellated as bands on an
## ellipsoid. Its raised whorl is sampled in arc length on the outer shell.
const SAND := Color("fbb791")
const CRUST := Color("d26541")
const ROSE := Color("e67559")
const APRICOT := Color("ff9767")
const PEACH := Color("ffbf88")
const PEARL := Color("ffebce")
const VANILLA := Color("ffefd3")
const OYSTER := Color("eedcd6")
const IRIS := Color("155989")
const SEA := Color("12cce6")
const INK := Color("142038")
const TEAK := Color("8c4825")
const THATCH := Color("b76630")
const OLIVE := Color("be8c51")
const SUN := Color("ffe083")
const HALF := Vector3(3.847,3.164,1.973)
const CHAMBERS := [
	# The study, chart room and berth rest on the straight cut of each lip.
	Vector4(-.719,1.059,2.926,1.719),
	Vector4(.071,-.693,3.719,1.733),
	Vector4(-.136,-2.337,2.63,1.62)
]
const SKIN := [
	Color("c66346"),Color("ea7d57"),Color("ff9862"),Color("fba987"),
	Color("fff3d2"),Color("ffeaca"),Color("ffd2b0"),Color("ffae7a")
]
var shell := Transform3D(Basis(Vector3.UP,-.141)*Basis(Vector3.RIGHT,-.336),Vector3(11.21,2.936,-6.809))
var face := Transform3D(Basis(Vector3.UP,-.949).scaled(Vector3.ONE*1.113),Vector3(8.041,1.084,-5.484))
var hour := Transform3D.IDENTITY
var armillary: Node3D
var _page:Node3D
var _book:Transform3D
var _compass:Node3D
var _gimbal:Transform3D
var blink: Node3D
var frame_eyes := Transform3D.IDENTITY

func begin(host: Node3D, land: Layout, mat: Material) -> void:
	rng.seed = 132101
	root = host
	layout = land
	material = mat

func _draw(_torrent: Material) -> void:
	blocks.frame = shell
	blocks.sway = -1.
	blocks.gradient = .083
	_envelope()
	_whorl(false)
	blocks.frame = shell*Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)
	_whorl(true)
	blocks.frame = shell
	blocks.sway = 0.
	blocks.glow = .164
	_cabins()
	blocks.glow = 0.
	_arms()
	_head()

func finish() -> void:
	blocks.attach(root,"Pearlescent shell",material)
	blocks = null

func animate(t: float) -> void:
	if armillary:
		armillary.transform = hour*Transform3D(Basis(Vector3.UP,.58*t),Vector3.ZERO)
	var u:=smoothstep(-.413,.753,sin(.876*t+.137))
	_page.transform=_book*Transform3D(Basis(Vector3.BACK,.126+u*2.816),Vector3.ZERO)
	_compass.transform=_gimbal*Transform3D(Basis(Vector3.UP,.994+.161*cos(.81*t))*Basis(Vector3.RIGHT,-.188+.153*sin(t*1.134)),Vector3.ZERO)
	if blink:
		var blink_t := maxf(0.,1.-absf(fposmod(t+1.742,6.631)-3.336)*8.364)
		var close := Basis.IDENTITY.scaled(Vector3(1.,1.-.91*blink_t,1.))
		blink.transform = frame_eyes*Transform3D(close,Vector3.ZERO)

func _envelope() -> void:
	var count := 58
	for ring in count:
		var phi := (ring+.5)*PI/count
		var radial := sin(phi)
		var radius := 3.487*radial
		var seats := maxi(6,roundi(TAU*radius/.177))
		var seam := TAU/seats
		for j in seats:
			var angle := (j+.5)*seam
			var u := Vector3(cos(angle)*radial,sin(angle)*radial,cos(phi))
			var p := HALF*u
			if p.z>-.091 and _cut(p.x,p.y):
				continue
			var normal := (u/HALF).normalized()
			var tangent := Vector3(-sin(angle)*HALF.x,cos(angle)*HALF.y,0.)
			var width := tangent.length()*radial*seam
			tangent = tangent.normalized()
			var guide := Vector3(cos(angle)*cos(phi),sin(angle)*cos(phi),-radial)
			var height := (guide*HALF).length()*PI/count
			var basis := Basis(tangent,normal.cross(tangent),normal)
			var bar := angle*5.467+sin(angle*2.161)*.291+sin(phi*3.116)*.31
			var ridged := pow(maxf(0.,cos(angle*22.)),6.)
			var shift:=.079*ridged+.031*sin(3.8*bar)+rng.randf_range(-.016,.012)
			var grain := .498+.497*cos(4.*bar+.069*cos(3.4*p.x))
			var tint := ROSE.lerp(PEACH,grain)
			if grain>.763:
				tint = tint.lerp(PEARL,.787)
			if grain<.112:
				tint = CRUST
			tint = tint.lerp(Color("ffe2d5"),rng.randf_range(-.121,.158))
			if rng.randf()<.062:
				tint = tint.lerp(Color("9cdaf1"),.439)
			blocks.box(p+normal*shift,Vector3(width*1.114+.006,height*1.122+.01,.238),tint,basis)
			if rng.randf()<.092:
				blocks.glow = .443
				blocks.detail().box(p+normal*(shift+.123),Vector3(width*.351,height*.279,.024),PEARL,basis)
				blocks.glow = 0.

func _cut(x: float,y: float) -> bool:
	for room: Vector4 in CHAMBERS:
		var h := y-room.y
		if h<-.136 or h>room.w+.113:
			continue
		var neck := maxf(0.,h-.814)
		if x>room.x+.247*neck*neck and x<room.z+.114:
			return true
	return false

func _whorl(rear: bool) -> void:
	var t := .0
	var age := .0
	var tip := Vector2(.519,.248) if rear else Vector2(-1.417,.193)
	while t<16.21:
		var r:=(.114 if rear else .091)*exp(.199*t)
		var a := (20.785 if rear else 20.298)-t
		var d := Vector2(cos(a),sin(a))
		var pos := tip+d*r
		var edge := Vector2(pos.x/HALF.x,pos.y/HALF.y)
		var z := HALF.z*sqrt(maxf(.024,1.-edge.length_squared()))+.278-.503*smoothstep(15.383,16.213,t)
		var p := Vector3(pos.x,pos.y,z)
		var tangent := Vector3(sin(a)+.199*cos(a),-cos(a)+.199*sin(a),0).normalized()
		var outside := Vector3(-tangent.y,tangent.x,0.)
		var width:=.036+r*.387
		var step := minf(.264,.126/r)
		var pieces := maxi(6,roundi(PI*width/(.142 if rear else .118)))
		var band:=floori(age*.491)%8
		var paint := SKIN[band] as Color
		var narrow := r*step*1.227+.011
		var bead := pow(maxf(0.,cos(age*.933)),4.)
		for i in pieces:
			var arc := ((i+.5)/pieces-.5)*PI
			var normal := outside*sin(arc)+Vector3.BACK*cos(arc)
			var crossgrain := outside*cos(arc)-Vector3.BACK*sin(arc)
			var tint := paint.lerp(PEARL,.206*bead+rng.randf_range(-.111,.087))
			var dim := pow(maxf(0.,cos(arc)),2.17)
			tint = tint.lerp(Color("73291b"),.881*(1.-dim))
			var p2 := p+normal*(width*(.966+bead*.066)+rng.randf_range(-.013,.011))
			var w := narrow*clampf(1.+sin(arc)*.371,.571,1.364)
			var body := Basis(tangent,crossgrain,normal)
			blocks.box(p2,Vector3(w,width*PI/pieces*1.181+.017,.139+width*.431),tint,body)
			if i==0 or i==pieces-1:
				var groove:=Color("943d2c").lerp(CRUST,.496*sin(age*.59)+.47)
				blocks.box(p2+normal*(.054+.21*width),Vector3(w*1.31,.046,.048),groove,body)
			if fposmod(age,16.)==.0:
				blocks.detail().box(p2+normal*(.063+width*.223),Vector3(w*.177,width*PI/pieces*1.283,.047),PEARL,body)
			if rng.randf()<.108:
				blocks.glow = .393
				blocks.detail().box(p2+normal*(.084+width*.217),Vector3(w*.412,.044,.03),VANILLA,body)
				blocks.glow = 0.
		if width>.232:
			blocks.box(p+Vector3.FORWARD*.117,Vector3(narrow*1.13,width*1.67,.279+width*.91),
				paint.darkened(.264),Basis(tangent,outside,Vector3.BACK))
		t += step
		age += 1.

func _arms() -> void:
	blocks.frame = Transform3D.IDENTITY
	var arms := [
		[Vector3(7.41,1.05,-5.967),Vector3(6.425,.649,-6.173),Vector3(5.584,.719,-6.073),Vector3(4.998,.326,-5.599),Vector3(4.734,.447,-5.867)],
		[Vector3(7.495,.824,-5.754),Vector3(6.367,.486,-5.497),Vector3(5.671,.367,-5.096),Vector3(4.938,.235,-5.274),Vector3(4.612,.278,-4.983)],
		[Vector3(7.25,.759,-5.327),Vector3(6.493,.636,-4.736),Vector3(5.872,.246,-4.173),Vector3(5.413,.182,-4.149),Vector3(5.239,.247,-3.916)],
		[Vector3(7.561,.759,-5.128),Vector3(7.087,.426,-4.401),Vector3(6.907,.214,-3.881),Vector3(7.127,.219,-3.585),Vector3(7.488,.324,-3.67)],
		[Vector3(7.986,.839,-5.126),Vector3(7.908,.357,-4.689),Vector3(8.198,.214,-4.107),Vector3(8.621,.247,-3.963),Vector3(8.708,.322,-3.678)],
		[Vector3(8.146,.657,-5.387),Vector3(8.331,.419,-4.984),Vector3(8.936,.291,-4.475),Vector3(9.477,.271,-4.354),Vector3(9.66,.373,-4.548)],
		[Vector3(7.883,.551,-6.092),Vector3(7.282,.492,-6.621),Vector3(6.857,.224,-6.597),Vector3(6.397,.398,-6.322),Vector3(6.192,.441,-6.154)]
	]
	for n in arms.size():
		var points := PackedVector3Array(arms[n])
		blocks.sway = -2.-n*.27
		var last := points[0]
		for i in 20:
			var j := floori(i*.2)
			var u := (i+1)*.05
			var to := points[j].cubic_interpolate(points[j+1],points[maxi(0,j-1)],points[mini(j+2,4)],(i%5+1)*.2)
			var w := .394-.292*u
			var color := OYSTER if (i+n)%6<2 else APRICOT.lerp(ROSE,u*.911)
			var axis := last.direction_to(to)
			blocks.gradient = u
			blocks.beam(last-axis*.031,to+axis*.037,w,w*.926,color)
			blocks.beam(last-axis*.034+Vector3.DOWN*w*.411,to+axis*.029+Vector3.DOWN*w*.413,
				w*.724,w*.224,PEARL)
			if i%2==0 and i<16:
				blocks.box(last+Vector3.DOWN*w*.526,Vector3(w*.392,.046,w*.379),CRUST)
			last = to
	blocks.sway = 0.
	blocks.gradient = .084

func _head() -> void:
	blocks.frame = face
	for y in range(-8,9):
		for x in range(-10,11):
			var q := float(x*x)/111.+float(y*y)/76.
			if q>1.:
				continue
			var radius := sqrt(1.-q)
			var tint := ROSE.lerp(APRICOT,.462+.484*sin(y*1.116+.144*x))
			if y<=-5 or y>=5 and y%3==0:
				tint = PEACH
			blocks.put(.109*x,.107*y,0,.112,.109,1.932*radius,tint)
			if y>=3 and abs(x)<9:
				blocks.put(.109*x,.108*y,.971*radius,.117,.132,.126,
					VANILLA if (x+61)%5==1 else CRUST.lerp(PEACH,rng.randf()))
	blocks.put(0,-.108,.926,.274,.128,.12,BARK)
	blocks.put(0,-.127,.989,.136,.082,.06,INK)
	var body := blocks
	var eyes := Voxels.new()
	frame_eyes = face.translated_local(Vector3(0,.103,0))
	for side: float in [-1.,1.]:
		var axis := Basis(Vector3.UP,.629*side)*Basis(Vector3.RIGHT,-.224)
		var socket := Transform3D(axis,Vector3(.747*side,0,.619))
		blocks.frame = frame_eyes*socket
		var spin := Basis(Vector3.RIGHT,PI*.5)
		tube(Transform3D(spin,Vector3.ZERO),.447,.209,.131,CRUST,16)
		tube(Transform3D(spin,Vector3.BACK*.108),.409,.13,.066,APRICOT,16)
		tube(Transform3D(spin,Vector3.BACK*.153),.349,.106,.084,VANILLA,16)
		blocks = eyes
		for v: Vector4 in [Vector4(.291,.136,.116,0),Vector4(.269,.164,.112,1),Vector4(.227,.191,.103,2)]:
			eyes.frame = socket*Transform3D(spin,Vector3.BACK*v.y)
			disk(Vector3.ZERO,v.x,v.z,[IRIS,SEA,INK][int(v.w)],16)
		eyes.frame = socket
		eyes.glow = .681
		eyes.put(-.089,.12,.269,.106,.119,.067,Color.WHITE)
		eyes.put(.121,-.099,.269,.059,.064,.049,Color("b8e8fe"))
		eyes.glow = 0.
		blocks = body
		blocks.frame = frame_eyes*socket
		for j in 7:
			var rot := Basis(Vector3.BACK,(j-3)*.332)
			blocks.box(rot*Vector3(0,.413,.051),Vector3(.162,.078,.247),ROSE.lerp(SAND,rng.randf()),rot)
	blink = eyes.attach(root,"Nautilus eyes",material)
	blocks.frame = Transform3D.IDENTITY

func _cabins() -> void:
	for j in CHAMBERS.size():
		var room := CHAMBERS[j] as Vector4
		var frame := shell.translated_local(Vector3(room.x,room.y,0.))
		var width := room.z-room.x
		_wainscot(frame,width,room.w,j)
		blocks.frame = frame
		var reaches := 11
		for i in reaches:
			var x := (i+.5)*width/reaches
			var lath := TEAK.lerp(HONEY,rng.randf_range(.053,.372))
			var cap := pow(absf(2.*x/width-1.),2.)
			var h := room.w-.133*cap
			if j==0:
				h += .194-.56*cap
			blocks.put(x,h*.5,-.789,width/reaches-.008,h,.148,lath)
			var floor := OAK.lerp(PALE,rng.randf_range(-.143,.393))
			blocks.put(x,-.042,.051,width/reaches+.006,.134,1.78,floor)
			blocks.put(x,-.056,.923,width/reaches+.007,.147,.127,PEACH.lerp(ROSE,rng.randf()))
			if j==0:
				blocks.put(x,h-.024,.127,width/reaches+.011,.122,1.671,TEAK)
		blocks.put(width*.5,.072,-.631,width,.082,.096,HONEY)
		blocks.put(width*.5,room.w-.146,-.62,width,.206,.168,TEAK.darkened(.237))
		blocks.put(width*.5,.007,.988,width,.049,.071,PEARL)
		blocks.put(width*.5,-.147,.883,width,.098,.187,TEAK)
		for wall: float in [.071,width-.071]:
			blocks.put(wall,room.w*.494,.071,.117,room.w-.099,1.519,THATCH)
			blocks.put(wall,room.w*.5,.796,.158,room.w,.094,TEAK)
			blocks.put(wall,room.w*.484,.843,.081,room.w-.112,.066,GOLD)
		_lip(frame,width,room.w,j==0)
		accent(frame*Vector3(width*.447,.639,.774),.813,2.372,Color("ff933d"),2)
		if j==0:
			_observatory(frame,width)
		elif j==1:
			_study(frame,width)
		else:
			_bedroom(frame,width)

func _lip(frame: Transform3D,w: float,h: float,top: bool) -> void:
	blocks.frame = frame
	blocks.sway = -1.
	for side: float in [-1.,1.]:
		for j in 7:
			var axis := Basis(Vector3.BACK,side*(j+.5)*PI/14)
			var p := Vector3(w*.5-side*(w*.5-.647),h-.732,.894)
			var dot := p+axis*Vector3.UP*.597
			var tint := PEARL.lerp(ROSE,.378+.382*cos(j*2.373))
			blocks.box(dot,Vector3(.169,.169,.181),tint,axis)
			blocks.box(dot-axis*Vector3.UP*.068+Vector3.BACK*.067,Vector3(.142,.039,.147),GOLD,axis)
		for j in 5:
			var y := .094+.172*j
			blocks.put(w*.5-side*(w*.5-.049),y,.881,.158,.18,.182,APRICOT.lerp(PEARL,rng.randf()))
	blocks.sway = 0.
	if top:
		_roof(w,h)
	else:
		blocks.put(w*.5,h-.14,.891,w-1.279,.131,.156,APRICOT)
		blocks.put(w*.5,h-.211,.962,w-1.282,.036,.061,SUN)
	blocks.sway = -1.
	for j in 15:
		var angle := PI*(j+.5)/15.
		var u := sin(angle)
		var v := cos(angle)
		for k in 13:
			# Wrap the cut edge over the side of the real rooms. The return
			# reaches the back of the shell when seen from the opposite bank.
			var b := PI*(k+.44)/13.
			var sweep := Basis(Vector3.UP,b)
			var x := w-.046-.169*v*v+(.309+.173*u)*sin(b)
			if k>9:
				x -= .051*(k-9)
			var y := h*(.5+.471*v)
			var z := .027+(.961+.046*u)*cos(b)
			var tint := SKIN[(j+floori(k*.615)+3)%8] as Color
			tint = tint.lerp(PEARL,.138+.117*sin(11.37*j+.819*k))
			blocks.box(Vector3(x,y,z),Vector3(.314,.259,.264),tint,sweep)
		blocks.put(w+.019,h*(.5+.461*v),-.829,.257,.226,.273,
			PEACH.lerp(ROSE,.417+.365*sin(j*1.43)))
	blocks.sway = 0.

func _roof(w: float,h: float) -> void:
	blocks.sway = -1.
	for j in 24:
		var u := (j+.5)/24.*2.-1.
		var arch := .442-.754*u*u
		var x := .5*w*(u+1.)
		var axis := Basis(Vector3.BACK,-atan(3.016*u/w))
		for k in 14:
			var v := (k-7)*.151
			var y := h+arch-.249*v*v
			var band := SKIN[(k+roundi(1.41*u*u))%8] as Color
			var tint := band.lerp(PEARL,rng.randf_range(-.053,.117))
			blocks.box(Vector3(x,y,v),Vector3(.229,.322,.181),tint,axis)
		blocks.box(Vector3(x,h+arch-.227,1.041),Vector3(.244,.313,.163),APRICOT,axis)
		blocks.box(Vector3(x,h+arch-.339,1.132),Vector3(.216,.054,.047),PEARL,axis)
	blocks.sway = 0.

func _observatory(frame: Transform3D,w: float) -> void:
	_books(frame.translated_local(Vector3(.793,0,-.349)),.937,1.264)
	_desk(frame.translated_local(Vector3(w*.521,0,.014)),1.181,.688,.467)
	blocks.frame = frame
	blocks.put(w*.511,.52,.072,.283,.107,.254,TEAK)
	blocks.put(w*.511,.599,.062,.173,.088,.236,GOLD)
	var fixed := blocks
	blocks = Voxels.new()
	hour = frame.translated_local(Vector3(w*.511,.965,.066))
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO),.393,.048,.046,GOLD,20)
	tube(Transform3D(Basis(Vector3.BACK,1.067),Vector3.ZERO),.374,.043,.037,SUN,20)
	tube(Transform3D(Basis(Vector3.RIGHT,.372),Vector3.ZERO),.343,.036,.037,GOLD,20)
	tube(Transform3D(Basis(Vector3.RIGHT,.372)*Basis(Vector3.BACK,-.467),Vector3.ZERO),.214,.026,.028,GOLD,16)
	blocks.glow = .749
	disk(Vector3.ZERO,.087,.123,LAMP,10)
	blocks.put(.191,.099,.021,.082,.084,.081,SEA)
	blocks.put(-.097,.15,.114,.054,.056,.05,APRICOT)
	armillary = blocks.attach(root,"Spinning solar globe",material)
	blocks = fixed
	var side := frame.translated_local(Vector3(w-.778,0,-.086))
	_desk(side,.726,.593,.513)
	_lamp(side.translated_local(Vector3(.057,.568,0)))
	_chest(frame.translated_local(Vector3(w-.484,.043,.541)),.437)
	_gimbal=frame.translated_local(Vector3(1.319,.691,.609))
	blocks.frame=frame
	for j in 3:
		var a:=j*TAU/3.+.411
		blocks.beam(Vector3(1.319,.691,.609),
			Vector3(1.319+.217*cos(a),.0,.609+.216*sin(a)),.042,.044,BRASS)
	var tripod:=blocks
	blocks=Voxels.new()
	blocks.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	for i in 8:
		var u:=i/8.
		disk(Vector3.UP*(-.312+i*.086),.066+.063*u,.096,TEAK if i%2 else GOLD)
	disk(Vector3.UP*.398,.164,.133,BRASS)
	disk(Vector3.UP*.476,.119,.061,SEA)
	_compass=blocks.attach(root,"Hydrographic telescope",material)
	blocks=tripod

func _study(frame: Transform3D,w: float) -> void:
	var centre := frame.translated_local(Vector3(w*.621,.87,-.599))
	blocks.frame = centre*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.ZERO)
	blocks.glow = 1.173
	disk(Vector3.ZERO,.423,.084,Color("53dbee"),20)
	blocks.glow = 0.
	blocks.frame = centre
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.BACK*.051),.516,.143,.092,TEAK,20)
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.BACK*.142),.479,.047,.046,GOLD,20)
	blocks.put(0,0,.099,.049,.888,.047,TEAK)
	blocks.put(0,0,.096,.884,.051,.051,TEAK)
	for j in 8:
		var axis := Basis(Vector3.BACK,j*PI*.25)
		blocks.box(axis*Vector3(0,.467,.171),Vector3(.049,.047,.033),SUN,axis)
	_books(frame.translated_local(Vector3(.564,0,-.337)),.846,1.273)
	var desk := frame.translated_local(Vector3(w*.608,0,.093))
	_desk(desk,1.273,.606,.473)
	blocks.frame = desk
	_book=desk*Transform3D(Basis(Vector3.UP,.068),Vector3(-.041,.616,.132))
	blocks.put(-.063,.521,.121,.561,.07,.393,CRUST)
	for s:float in [-1.,1.]:
		blocks.put(-.041+s*.136,.574,.12,.247,.069,.336,VANILLA,Basis(Vector3.BACK,.133*s))
		for j in 5:
			blocks.detail().put(-.044+s*.146,.614,.021+j*.051,.136,.013,.016,OLIVE,Basis(Vector3.BACK,.133*s))
	var sheet:=Voxels.new()
	sheet.put(.123,.0,.0,.252,.014,.342,PEARL)
	for k in 6:
		sheet.put(.119,.0,k*.048-.124,.187,.018,.013,THATCH if k%3 else CRUST)
	_page=sheet.attach(root,"Chart book",material,false)
	blocks.put(.176,.55,.124,.286,.036,.049,INK,Basis(Vector3.UP,.744))
	blocks.put(-.371,.554,-.011,.123,.124,.11,IRIS)
	blocks.beam(Vector3(-.372,.572,-.029),Vector3(-.461,.821,-.016),.042,.034,PEARL)
	blocks.put(.218,.074,.46,.387,.111,.217,WOOD)
	blocks.put(.218,.294,.46,.089,.399,.087,OAK)
	blocks.put(.218,.399,.46,.388,.122,.27,TEAK)
	blocks.put(.218,.473,.46,.412,.061,.311,Color("3caba0"))
	_lamp(frame.translated_local(Vector3(1.173,.064,.584)))
	_planter(frame.translated_local(Vector3(w-.428,.069,.456)))

func _bedroom(frame: Transform3D,w: float) -> void:
	var bed := frame.translated_local(Vector3(w*.617,0,.047))
	blocks.frame = bed
	blocks.put(0,.217,.062,1.329,.28,1.037,TEAK)
	blocks.put(0,.384,.062,1.279,.168,1.017,PEARL)
	blocks.put(0,.571,-.463,1.326,.861,.138,BRASS)
	blocks.put(0,.58,-.37,1.121,.737,.144,ROSE)
	blocks.put(0,.501,.223,1.311,.139,.742,Color("ea9034"))
	blocks.put(0,.578,.212,1.273,.017,.082,PEACH)
	for j in 8:
		var x:=(j-3.5)*.149
		blocks.put(x,.578,.256,.039,.027,.638,Color("d97131"))
		blocks.put(x,.436,.603,.041,.281,.056,Color("e69a4f"))
		blocks.put(x,.298,.616,.067,.071,.071,VANILLA)
	for j in 3:
		blocks.put(.0,.596,.017+j*.219,1.284,.026,.051,PEACH)
		blocks.put(.0,.593,.039+j*.219,1.297,.021,.019,GOLD)
	blocks.put(0,.564,-.077,1.319,.102,.126,PALE)
	for side: float in [-1.,1.]:
		blocks.put(side*.313,.554,-.241,.519,.178,.304,VANILLA,Basis(Vector3.RIGHT,-.236))
		blocks.put(side*.614,.608,-.413,.091,1.097,.096,OAK)
		blocks.put(side*.614,1.132,-.413,.144,.167,.161,GOLD)
		blocks.put(side*.599,.247,.564,.124,.509,.131,HONEY)
	_chest(frame.translated_local(Vector3(.571,.058,.017)),.582)
	_lamp(frame.translated_local(Vector3(.597,.528,.047)))
	blocks.frame = frame
	blocks.put(1.468,.071,.774,1.292,.043,.236,Color("ba4729"))
	blocks.put(1.468,.094,.803,1.182,.012,.034,GOLD)
	_planter(frame.translated_local(Vector3(.318,.064,.67)))

func _desk(frame: Transform3D,w: float,d: float,h: float) -> void:
	blocks.frame = frame
	for a: float in [-1.,1.]:
		for b: float in [-1.,1.]:
			blocks.put(w*a*.419,h*.453,d*b*.399,.073,h,.076,WOOD)
			blocks.put(w*a*.419,.111,d*b*.399,.094,.042,.093,HONEY)
	blocks.put(0,h-.083,0,w,.129,d,TEAK)
	blocks.put(0,h-.018,0,w+.074,.061,d+.074,HONEY)
	blocks.put(0,h-.094,d*.5,.231,.084,.043,BRASS)
	blocks.put(0,h-.087,d*.522,.081,.051,.062,GOLD)

func _lamp(frame: Transform3D) -> void:
	blocks.frame = frame
	disk(Vector3.ZERO,.17,.081,BRASS,12)
	blocks.put(0,.261,0,.052,.467,.048,GOLD)
	blocks.glow = 1.841
	for j in 4:
		disk(Vector3.UP*(.443+.073*j),.209-j*.027,.099,SUN.lerp(LAMP,j*.201),10)
	blocks.glow = 0.
	blocks.put(0,.727,0,.084,.112,.084,BRASS)
	accent(frame*Vector3(0,.44,.143),1.743,1.938,Color("ffac39"))

func _chest(frame: Transform3D,w: float) -> void:
	blocks.frame = frame
	blocks.put(0,.213,0,w,.412,.389,TEAK)
	blocks.put(0,.411,0,w+.054,.069,.426,OAK)
	for j in 3:
		blocks.put(0,.107+.113*j,.209,w-.056,.098,.036,THATCH)
		blocks.put(0,.107+.113*j,.239,.071,.052,.034,GOLD)

func _books(frame: Transform3D,w: float,h: float) -> void:
	blocks.frame = frame
	for s: float in [-1.,1.]:
		blocks.put(s*w*.491,h*.479,0,.067,h,.356,WOOD)
	blocks.put(0,h*.484,-.147,w,h,.081,BARK)
	for j in 4:
		blocks.put(0,h*j*.333,0,w,.069,.391,OAK)
		if j==3:
			continue
		for k in 7:
			var book := [IRIS,RED,CRUST,PEACH,HONEY,Color("529465"),Color("78a99e")][rng.randi()%7] as Color
			var size := h*rng.randf_range(.173,.264)
			var y := h*j*.333+.034
			var x := (k-3.)*w*.126
			blocks.put(x,y+size*.5,.039,w*.119,size,.242,book)
			blocks.put(x,y+size*.77,.162,w*.106,.032,.012,GOLD)

func _planter(frame: Transform3D) -> void:
	blocks.frame = frame
	disk(Vector3.UP*.086,.108,.172,CRUST,8)
	disk(Vector3.UP*.199,.14,.071,PEACH,8)
	for j in 7:
		var axis := Basis(Vector3.UP,TAU*j/7.)*Basis(Vector3.RIGHT,.566+.33*cos(j*1.614))
		blocks.box(Vector3.UP*.212+axis*Vector3.UP*.143,Vector3(.079,.299,.067),
			Color("70a449").lerp(Color("b7da53"),rng.randf()),axis)

func _wainscot(frame:Transform3D,width:float,h:float,index:int)->void:
	blocks.frame=frame
	for j in 7:
		var x:=(j+.5)*width/7.
		blocks.put(x,.129,-.661,width/7.-.009,.244,.106,THATCH)
		blocks.detail().put(x,.163,-.594,width/7.-.061,.134,.047,TEAK)
		blocks.detail().put(x,h-.147,-.493,.057,.191,.329,OLIVE)
		blocks.detail().put(x,-.068,1.039,.063,.116,.054,BRASS)
	for x:float in [.127,width-.127]:
		blocks.put(x,h*.5,-.569,.143,h,.166,TEAK)
		for y:float in [.167,h-.279]:
			blocks.put(x,y,-.539,.194,.119,.191,GOLD)
	if index==2:
		blocks.put(1.679,1.298,-.579,1.071,.331,.093,TEAK)
		var accent_col:=Color("64afba")
		for j in 11:
			var up:=.067*sin(j*.749)+.109
			blocks.put(1.133+j*.091,1.152+up*.59,-.521,.091,up,.053,accent_col)
			blocks.detail().put(1.133+j*.091,1.169+up,-.503,.087,.066,.051,PEARL)
