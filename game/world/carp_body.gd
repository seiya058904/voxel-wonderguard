extends RefCounted
## The fish is a separate articulated sculpture below the stationary garden.
## XYZ are in world metres. The spine runs from -X (snout) to +X (tail).
const Voxels := preload("res://world/voxels.gd")
const Silk := preload("res://world/carp.gdshader")
const IVORY := Color("fff2da")
const PORCELAIN := Color("fff6e6")
const BLUSH := Color("f5b69a")
const FIRE := Color("eb3722")
const TANGERINE := Color("f45c27")
const ROUGE := Color("c21826")
const VERMILION := Color("da251d")
const WINE := Color("8a1926")
const OLD_GOLD := Color("b86614")
const GOLD := Color("ffc349")
const LIGHT := Color("ffe597")
const NAVY := Color("163373")
const AZURE := Color("2352a6")
const INK := Color("18162b")
const PITCH_X := 0.202
const PITCH_Y := 0.196
const Y_SURFACE := -0.224
# Longitudinal sections. Each stores x, the centre of the spine, the breadth
# of one flank, and the distance down to the keel.
const RIBS := [
	Vector4(-18.009,.819,.493,4.67),Vector4(-17.576,.848,1.823,5.361),
	Vector4(-17.06,.731,2.913,5.836),Vector4(-15.903,.591,4.197,6.328),
	Vector4(-14.728,.432,4.994,6.422),Vector4(-13.416,.179,5.629,6.785),
	Vector4(-11.306,-.034,6.951,7.025),Vector4(-8.612,-.361,7.933,7.369),
	Vector4(-5.012,-.441,8.772,7.741),Vector4(-.775,-.426,9.211,7.659),
	Vector4(2.497,-.381,8.964,7.281),Vector4(6.791,-.603,7.861,6.361),
	Vector4(9.117,-.713,6.618,5.307),Vector4(11.492,-.749,5.049,4.413),
	Vector4(13.528,-1.071,2.974,3.341),Vector4(14.683,-1.334,1.824,3.017),
	Vector4(15.831,-1.443,.839,2.689)
]
var coat := ShaderMaterial.new()
var shell := Voxels.new()
var gold := Voxels.new()
var fins := Voxels.new()
var rng := RandomNumberGenerator.new()

func build(parent: Node3D) -> void:
	rng.seed = 411382
	coat.shader = Silk
	shell.gradient = .103
	gold.gradient = .124
	fins.gradient = .078
	_sculpt()
	for side: float in [-1.0,1.0]:
		_face(side)
		_gills(side)
		_whisker(side)
		_charm(side)
		_wave_gilding(side)
		_dorsal(side)
		_fan(side,true)
		_fan(side,false)
		_tail(side)
	_brow()
	_smile()
	shell.attach(parent,"Cloud koi",coat)
	gold.attach(parent,"Enamel and filigree",coat,false)
	var fins_node := fins.attach(parent,"Silken fins",coat)
	fins_node.extra_cull_margin = 2.7
	shell = null
	gold = null
	fins = null

func animate(t: float) -> void:
	coat.set_shader_parameter("moment",t)

func _rib(x: float) -> Vector4:
	for i in range(1,RIBS.size()):
		var b: Vector4 = RIBS[i]
		if x <= b.x:
			var a: Vector4 = RIBS[i-1]
			return a.lerp(b,clampf((x-a.x)/(b.x-a.x),0.0,1.0))
	return RIBS[-1]

func _radius(rib: Vector4, y: float) -> float:
	var crown:=.106*smoothstep(.0,2.397,-y)-.023*smoothstep(2.713,5.341,-y)
	var lean := clampf((-y/rib.w-.36)/.64,0,1)
	return rib.z*(.949+crown)*sqrt(1.0-lean*lean)

func _flank(x: float, y: float, side: float, lift := 0.143) -> Vector3:
	var rib := _rib(x)
	var z := rib.y+.961*pow(1.0-smoothstep(-17.877,-14.499,x),1.18)
	return Vector3(x,y,z+side*(_radius(rib,y)+lift))

func _scale_edge(column: int, y: float) -> float:
	var phase := fposmod(-y+float(column%2)*.863,1.726)/.863-1.0
	var tip := sqrt(maxf(0.0,1.0-phase*phase))
	return -11.16+1.467*column+.931*tip + .103*cos(y*1.089+.263*column)

func _scale_color(x: float, y: float) -> Color:
	var column := -1
	while column<18 and _scale_edge(column,y)<x:
		column += 1
	var rank := floori((-y+float(column%2)*.863)/1.726)
	var band := sin(column*1.027-rank*.714)+.612*sin(rank*2.041+column*1.17)
	if band<-.11 or fposmod(column*4.0+rank*5.0,13.0)<1.0:
		return IVORY
	return FIRE.lerp(TANGERINE,.37+.367*cos(column+rank))

func _sculpt() -> void:
	# The stepped line of each row controls both the skin and the piping.
	# One solid chord spans the whole width, never a scene node per voxel.
	var x := -17.919
	while x<15.783:
		var rib := _rib(x)
		var top:=-2.327*pow(1.0-smoothstep(-18.123,-14.441,x),1.219)
		if x>13.751:
			top -= .844*smoothstep(13.736,15.774,x)
		var j := 0
		var y := Y_SURFACE
		while y>-rib.w+.024:
			var cheek := x < -10.281+.224*sin(1.771*y)
			var mouth := y< -3.478 and y> -4.133 and x< -16.594
			var lip := x< -17.148 and y> -4.628
			if y < top and not mouth and not (x< -17.65 and y< -4.421):
				var radius := maxf(.234,snappedf(_radius(rib,y),.095))
				var tone := _scale_color(x,y) if not cheek else _cheek_color(x,y)
				if -y>rib.w*.813:
					tone = IVORY.lerp(BLUSH,.193)
				if lip and (y< -4.01 or y< -3.097):
					tone = PORCELAIN
				if y< -4.056 and x< -15.024:
					shell.sway = 7
				_coated_row(x,y,rib,radius,tone,top)
				shell.sway = 0
			j += 1
			y = Y_SURFACE-j*PITCH_Y
		x += PITCH_X

func _coated_row(x: float,y: float,rib: Vector4,radius: float,tone: Color,top: float) -> void:
	var center := rib.y+.961*pow(1.0-smoothstep(-17.877,-14.499,x),1.18)
	var h := PITCH_Y+.002
	var w := PITCH_X+.001
	var upper := top-y
	if x< -14.284 and upper<1.83:
		var breadth := sqrt(clampf((upper+.27)*.938,0.333,1.0))
		var count := ceili(2.0*radius*breadth/.214)
		var dz := 2.0*radius*breadth/count
		for k in count:
			var delta := dz*(k+.5-count*.5)
			var v := absf(delta/radius)
			var c := tone
			var spot:=pow(x+15.966+.287*sin(delta*.913),2.)*.253+delta*delta*.113+.112*cos(3.467*x+delta*.916)
			if spot>1.113 or x< -17.375+.149*cos(delta*1.63):
				c = IVORY
			elif spot<.931:
				c=FIRE.lerp(ROUGE,.274*v+.137*cos(x*2.429+delta))
			var overlap := .002+rng.randf_range(.0,.006)
			shell.put(x,y,center+delta,w,h+overlap,dz+.001,c.darkened(rng.randf_range(0,.067)))
		return
	# The raised rim on both cheeks breaks the sheared edge of each chord.
	var c := tone.darkened(rng.randf_range(.0,.044))
	var width := radius*2.0
	# Leave a shallow cavity under the mill race and overfall.
	var hollow := x>-3.186 and x<-1.149 or x>6.6 and x<9.13
	if y < -.621 or not hollow:
		shell.put(x,y,center,w,h,width,c)
	else:
		for s: float in [-1,1]:
			shell.put(x,y,center+s*(radius-.2),w,h,.399,c)
	# A continuous chord already defines each scale. Only the cheeks and the
	# occasional enamel edge need an additional relief block.
	if y< -5.286 or x> -11.327 and rand_tint(x,y)<.671:
		return
	for s: float in [-1,1]:
		var dot:=.036+.051*rand_tint(x,y)
		var side := center+s*(radius-.067)
		var col := c.lerp(PORCELAIN,.014+.042*rand_tint(y,x))
		shell.detail().put(x,y,side,w-.006,h-.007,.139+dot,col)

func rand_tint(a: float,b: float) -> float:
	return .5+.5*sin(a*27.619+b*19.393)

func _cheek_color(x: float, y: float) -> Color:
	var u := .411*cos(x*1.78)+.213*cos(3.307*x+1.619*y)
	if y< -3.641+u or (x< -15.376 and y< -2.291+u):
		return PORCELAIN
	if x< -14.567-.501*sin(y*1.23) and x> -16.986 and y> -2.376+u:
		return FIRE
	if x> -13.989+u and x< -11.49-.316*sin(2.6*y) and y> -3.387+u:
		return FIRE.lerp(ROUGE,.368+.196*sin(y*2.034+x))
	return IVORY

func _dorsal(side: float) -> void:
	# Scalloped gold rims run down the actual volume, vanishing into the belly.
	gold.sway = 0
	for k in range(0,18):
		var last := Vector3.ZERO
		for j in range(55):
			var y := -.357-.113*j
			var x := _scale_edge(k,y)
			if x>14.17 or -y>_rib(x).w*.739:
				break
			var at := _flank(x,y,side,.181)
			if j>0:
				gold.beam(last,at,.081,.09,GOLD if j%11 else LIGHT)
			last = at

func _face(side: float) -> void:
	# The socket sits normal to the cheek, not on a camera-facing plane.
	var socket := _flank(-15.149,-2.302,side,.169)
	var axis := Basis(Vector3.UP,atan2(-.733,.721*side))*Basis(Vector3.RIGHT,-.188)
	var frame:=Transform3D(axis.scaled_local(Vector3(1.088,1.063,1.001)),socket)
	shell.frame = frame
	gold.frame = frame
	for j in 25:
		var d := (j-12)/12.5
		var width := sqrt(1.0-d*d)
		shell.put(0,d*1.313,-.181,2.526*width,.107,.81,PORCELAIN if j<19 else FIRE)
		if j in [0,24]:
			continue
		_disc_slice(shell,d*1.069,1.05,.142,.337,BLUSH)
		_disc_slice(shell,d*.93,.935,.241,.332,FIRE if d>.1 else IVORY)
	# Thick upper lid, lighter sliding lower rim and a small upswept corner.
	for i in 36:
		var a := Basis(Vector3.BACK,i*PI/18)
		var high := cos(i*PI/18)>-.267
		gold.box(a*Vector3(0,1.023,.406),Vector3(.197,.164 if high else .118,.134),GOLD if i%5 else LIGHT,a)
		if high:
			shell.box(a*Vector3(0,1.125,.21),Vector3(.203,.157,.179),ROUGE,a)
		shell.box(a*Vector3(0,.898,.354),Vector3(.166,.103,.12),INK,a)
	for j in 5:
		var u := j/4.0
		gold.put(side*(.621+.196*j),.829+.065*sin(6.28*u),.391,.214,.166-.013*j,.126,GOLD,Basis(Vector3.BACK,(u-.39)*side))
	shell.sway=6
	for j in 17:
		var d := (j-8)/8.5
		var w := sqrt(1.0-d*d)
		var shade := Color("314388").lerp(Color("090921"),clampf(.54+.621*d,0.0,1.0))
		if d<-.671:
			shade = Color("4b5f93")
		shell.put(0,d*.86,.443,1.723*w,.11,.189,shade)
		if j in [0,16]:
			continue
		shell.put(-side*.089,d*.712+.071,.551,1.303*w,.096,.142,Color("0a0e22"))
		if d<-.43:
			for k in range(-4,5):
				if absf(k*.124)>w*.727:continue
				var angle:=atan2(k*.124,-d*.713)
				var tint:=Color("345896").lerp(Color("8aa6d7"),.61+.326*cos(17.*angle))
				shell.detail().put(k*.129*side,d*.772,.586,.118,.081,.043,tint)
	shell.glow=.076
	for j in 9:
		var u:=(j-4.)/4.
		var rot:=Basis(Vector3.BACK,u*.872)
		shell.box(rot*Vector3(.0,-.72,.593),Vector3(.173,.047,.05),Color("547ebd"),rot)
	shell.glow = .51
	shell.put(-side*.308,.394,.639,.293,.287,.076,Color("fffdf3"))
	shell.put(-side*.144,.461,.644,.132,.166,.094,Color("efefff"))
	shell.put(side*.337,-.451,.582,.121,.135,.136,Color("f5d3ad"))
	shell.put(side*.49,-.337,.592,.071,.082,.076,Color("fffdea"))
	shell.sway = 0
	shell.glow = 0
	for j in 3:
		shell.put(side*(.813+j*.178),-.887-.038*j,.263,.113,.236,.113,Color("ff9c82"),Basis(Vector3.BACK,side*.394))
	shell.frame = Transform3D.IDENTITY
	gold.frame = Transform3D.IDENTITY

func _gills(side: float) -> void:
	# A shell shaped gill cover. Let the leading edge disappear under the
	# contiguous cheek, open only the scalloped free edge on the outstroke.
	shell.sway=8
	gold.sway=8
	var last:=Vector3.ZERO
	for i in 27:
		var t:=i/26.
		var a:=lerpf(-.531,1.552,t)
		var y:=-2.224-2.599*sin(a)
		var x:=-14.462+3.221*cos(a)+.054*sin(a*13.8)
		var w:=.622+1.345*pow(maxf(.0,sin(t*PI)),.659)
		for j in 9:
			var u:=j/8.
			var p:=_flank(x-w*(1.-u),y,side,-.044+.244*pow(u,1.243))
			var band:=FIRE.lerp(ROUGE,.182+.185*u)
			if y< -2.827-.392*sin(4.926*u) or j<2:
				band=IVORY.lerp(BLUSH,.086+.136*sin(17.31*t))
			var axis:=Basis(Vector3.UP,atan2(-.402-.173*sin(t*PI),side))
			shell.box(p,Vector3(.327,.239,.306),band,axis)
		var edge:=_flank(x+.035,y,side,.432)
		if i:
			gold.beam(last,edge,.109,.117,GOLD if i%4 else LIGHT)
		last=edge
	shell.sway=0
	gold.sway=0

func _disc_slice(batch: Voxels, y: float, r: float, z: float, length: float, tint: Color) -> void:
	var w := sqrt(maxf(.0,r*r-y*y))
	if w>.01:
		batch.put(0,y,z,w*2.0,r*.094,length,tint)

func _smile() -> void:
	shell.put(-17.02,-3.838,1.761,.977,.794,3.961,Color("66132c"))
	shell.put(-17.473,-4.006,1.761,.494,.268,3.346,Color("ae2239"))
	shell.sway = 7
	for j in range(-7,8):
		var u := j/7.0
		shell.put(-17.819+.131*u*u,-3.991-.031*u*u,1.763+.159*j,.491,.194-.037*u*u,.163,
			Color("ed5d64") if j%2 else Color("ed6069"))
	# Small curved blocks close each corner of the mouth.
	for side: float in [-1,1]:
		for j in 4:
			var angle := side*(.073+.289*j)
			var x := -17.763+.217*j
			var y := -4.028+.116*j
			var z := 1.764+side*(2.073+.104*j)
			shell.put(x,y,z,.387,.314,.389,IVORY,Basis(Vector3.UP,-angle*.63))
			shell.put(x+.053,y-.197,z-side*.067,.396,.254,.396,PORCELAIN,Basis(Vector3.UP,-angle*.63))
	for j in range(-8,9):
		var u := j/8.0
		var x := -17.983+.181*u*u
		shell.put(x,-4.267+.137*u*u,1.764+u*1.996,.447,.331,.27,IVORY)
		shell.put(x+.121,-4.561+.146*u*u,1.764+u*1.985,.437,.292,.27,IVORY)
	shell.sway = 0
	for j in range(-9,10):
		var u := j/9.0
		shell.put(-17.921+.359*u*u,-3.316+.231*u*u,1.751+u*2.483,.396,.39,.264,PORCELAIN)
		shell.put(-17.812+.229*u*u,-3.103+.184*u*u,1.751+u*2.431,.433,.292,.277,IVORY)

func _brow() -> void:
	# An enamel ruyi clasp follows the slope of the brow. A raised continuous
	# outer rim and three inset gold dots stay legible at the selection scale.
	var frame := Transform3D(Basis(Vector3.BACK,.661)*Basis(Vector3.UP,PI*.5),Vector3(-16.143,-.812,1.139))
	shell.frame = frame
	gold.frame = frame
	for j in range(-13,14):
		var z := j*.074
		var widest := 0.0
		for i in 3:
			var x := .632*(i-1)
			var r := .613 if i==1 else .553
			var center := .387 if i==1 else -.107
			var d := absf(z-center)
			if d<r:
				widest = maxf(widest,x+sqrt(r*r-d*d))
		if z < -.559:
			widest = maxf(widest,.51*sqrt(maxf(.0,1.-pow((z+.521)/.507,2.))))
		if widest>.019:
			shell.put(0,-.029,z,widest*2.,.481,.077,FIRE.lerp(WINE,.272+.137*z))
	var last := Vector3.ZERO
	for j in 81:
		var a := TAU*j/80.
		var r := .743+.218*cos(4.0*a)-.052*cos(8.0*a)
		var p := Vector3(sin(a)*1.208*r,.238,cos(a)*r)
		if j:
			gold.beam(last,p,.137,.142,GOLD if j%10 else LIGHT)
		last = p
	for i in 4:
		var axis := Basis(Vector3.UP,PI*.5*i)
		gold.box(axis*Vector3(0,.234,.519),Vector3(.162,.137,.162),GOLD,Basis(Vector3.UP,.786))
		gold.box(axis*Vector3(0,.217,.369),Vector3(.167,.137,.137),GOLD,axis)
	gold.put(0,.218,0,.438,.147,.442,GOLD,Basis(Vector3.UP,.786))
	gold.put(0,.311,0,.238,.093,.238,LIGHT,Basis(Vector3.UP,.786))
	shell.frame = Transform3D.IDENTITY
	gold.frame = Transform3D.IDENTITY

func _whisker(side: float) -> void:
	var keys := PackedVector3Array([
		Vector3(-16.854,-3.169,3.621), Vector3(-16.911,-2.873,4.947),
		Vector3(-16.412,-3.156,5.854),Vector3(-15.263,-4.279,6.487),
		Vector3(-13.644,-4.396,7.421),Vector3(-12.316,-4.763,8.274),
		Vector3(-12.002,-5.723,8.953),Vector3(-11.153,-6.483,9.278),
		Vector3(-9.836,-6.833,10.229)
	])
	if side<0.:
		keys=PackedVector3Array([
			Vector3(-16.971,-3.296,-.213), Vector3(-17.896,-3.771,-.924),
			Vector3(-19.072,-4.025,-1.496),Vector3(-19.563,-3.594,-1.788),
			Vector3(-19.474,-2.988,-2.209),Vector3(-19.658,-2.361,-2.792),
			Vector3(-20.302,-1.761,-3.583),Vector3(-20.449,-.96,-4.317),
			Vector3(-20.016,-.441,-4.864)
		])
	gold.sway = 4
	var prev := Vector3.ZERO
	for i in (keys.size()-1)*8+1:
		var k := mini(floori(i/8.0),keys.size()-2)
		var point := keys[k].cubic_interpolate(keys[k+1],keys[maxi(0,k-1)],keys[mini(k+2,keys.size()-1)],i/8.0-k)
		if i:
			var width:=.243-.182*i/64.0
			gold.beam(prev,point,width,width,GOLD if i%7 else LIGHT)
		prev = point
	gold.sway = 0

func _charm(side: float) -> void:
	# A pierced brocade knot below each gill, with a freely swinging fringe.
	var pivot := _flank(-11.648,-.856,side,.882)
	var axis := Basis(Vector3.UP,atan2(-.318,.889*side))
	gold.frame = Transform3D(axis,pivot)
	gold.sway = 5
	for j in 5:
		gold.put(0,.4-.198*j,0,.2,.227,.224,GOLD if j%2 else ROUGE)
	gold.put(0,-.819,.059,.832,.841,.192,WINE,Basis(Vector3.BACK,PI*.25))
	gold.put(0,-.81,.146,.711,.727,.201,VERMILION,Basis(Vector3.BACK,PI*.25))
	for k in 4:
		for j in 13:
			var a := Basis(Vector3.BACK,(k+j/13.0)*TAU*.25)
			var r := .291+.112*sin(j*PI/13.0)
			gold.box(Vector3(0,-.811,.267)+a*Vector3(0,r,0),Vector3(.098,.07,.058),GOLD,a)
	gold.put(0,-.791,.279,.187,.191,.086,LIGHT,Basis(Vector3.BACK,.793))
	gold.put(0,-1.452,.129,.172,.207,.157,GOLD)
	gold.put(0,-1.65,.139,.234,.192,.226,ROUGE)
	gold.put(0,-1.781,.13,.269,.134,.254,GOLD)
	for j in range(-3,4):
		var tilt := Basis(Vector3.BACK,.071*j)
		gold.box(Vector3(0,-1.82,.095)+tilt*Vector3(0,-.486,.044),Vector3(.092,1.048-.022*absf(j),.129),
			ROUGE if j%2 else FIRE,tilt)
	gold.sway = 0
	gold.frame = Transform3D.IDENTITY

func _wave_gilding(side: float) -> void:
	# Broad cobalt clouds carry a raised gold volute and a matching bright rim.
	gold.sway = 0
	for motif: Vector3 in [Vector3(-7.69,-2.882,.899),Vector3(1.37,-3.016,.979),Vector3(5.324,-2.17,.628)]:
		var top := Vector3.ZERO
		var bottom := Vector3.ZERO
		var size := motif.z
		var reflect := -1.0 if motif.x>0 else 1.0
		for j in 38:
			var t := j/37.0
			var x := motif.x+reflect*size*(t-.414)*5.118
			var wave := .24*sin(4.31*t+.737+.056*motif.x)
			var crest := -.158+.559*sin(PI*pow(t,.614))
			crest += maxf(.69*sqrt(maxf(0,1.0-pow((t-.312)/.179,2.0))),
				.36*sqrt(maxf(0,1.0-pow((t-.524)/.143,2.0))))
			var high := motif.y+size*(wave+crest)
			var low := motif.y+size*(wave-.517*sin(PI*t)-.213)
			var div := maxi(1,ceili((high-low)/.127))
			for i in div:
				var u := (i+.5)/div
				var point := _flank(x,lerpf(low,high,u),side,.262)
				shell.box(point,Vector3(.149*size,(high-low)/div+.014,.243),NAVY.lerp(AZURE,u))
			var p := _flank(x,high,side,.407)
			var q := _flank(x,low,side,.414)
			if j>0:
				gold.beam(top,p,.097,.116,GOLD)
				gold.beam(bottom,q,.089,.103,GOLD)
			top = p
			bottom = q
		var last := Vector3.ZERO
		for j in 48:
			var u := j/47.0
			var r := size*(.057+u*.598)
			var a := u*TAU*1.289-.49
			var here := _flank(motif.x+reflect*(-.48*size+r*cos(a)),motif.y+.337*size+r*sin(a),side,.489)
			if j:
				gold.beam(last,here,.099,.095,GOLD)
			last = here

func _fan(side: float, long: bool) -> void:
	# Each lobed fin opens from a common shoulder. Rays feather as the
	# ribbons spread, with a lip curling back over the last third.
	fins.sway = 2 if long else 3
	var x0 := -10.968 if long else -1.683
	var y0 := -3.529 if long else -4.42
	var z0 := 7.023 if long else 7.952
	var n:=43 if long else 29
	var spans:=2 if long else 1
	for blade in spans:
		var upper:=blade==0
		var length := (8.062 if upper else 4.243) if long else 6.159
		var count:=n if upper else 23
		var edges:=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
		for j in count:
			var u:=j/float(count-1)
			var r := .103 + pow(sin(3.139*u),.651)*lerpf(.921,1.369,u)
			r *= (2.079 if upper else 1.226) if long else 1.413
			var x:=x0+length*u
			var fall:=2.487*u+.131*sin(2.11*PI*u)+1.199*pow(u,4.7)
			if not upper:fall = 3.612*u+.707*sin(PI*u)
			var y:=y0-(fall if long else 1.389*u+.652*sin(PI*u)-.701*pow(u,6.))
			var z:=z0+(4.448 if long else 3.173)*(1.-pow(1.-u,1.529))
			if not upper:z-=.623
			var steps:=maxi(2,ceili(r*9.47))
			for k in steps:
				var v:=(k+.5)/steps*2.-1.
				var t:=v*r
				var fold:=cos(14.14*v+u*2.733)+.287*sin(29.137*v+u*2.03)
				var p:=Vector3(x,y+.815*t,side*(z-.609*t+.136*fold*r*.41)-.31)
				var red:=FIRE.lerp(WINE,.218+.229*fold)
				if fold<-.503:red=TANGERINE.lerp(FIRE,.461+.341*u)
				var col:=red.lerp(IVORY,.102 if v<-.107 else .0)
				if v<-.468+.319*u or v>.831 or u>.837+.111*fold-.246*v:
					col=PORCELAIN.lerp(BLUSH,clampf(.175+.154*fold,0.,1.))
				if not upper:col=col.lerp(FIRE,.33*(1.-u))
				if j<5:col=ROUGE.lerp(col,j/5.)
				fins.box(p,Vector3(.241,.316,.347+.031*fold),col)
			for i in 4:
				var top:=1. if i%2 else -1.
				var t:=r*top
				var edge:=Vector3(x,y+.815*t,side*(z-.609*t+.08*(1 if i<2 else -1))-.31)
				if j:
					fins.beam(edges[i],edge,.149,.16,GOLD if j%6 else LIGHT)
				edges[i]=edge

# Evaluate both the tissue and its applied gold on the same curved surface.
func _caudal(u: float,lobe: float) -> Vector3:
	var y:=.399+3.944*pow(u,1.677)+1.803*sin(PI*u)+2.43*pow(u,7.)
	if lobe<0.:y-=1.03*u
	var r:=.104+1.141*(1.-u)+1.722*pow(sin(3.141*u),.814)
	var z:=.708*sin(4.706*u)+.264*lobe+.417*pow(u,4.)
	return Vector3(y,r,z)

func _tail(lobe: float) -> void:
	fins.sway=1
	var root:=Vector3(13.667,-1.634,-1.256)
	var span:=7.811 if lobe>0. else 8.149
	var last:=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
	for j in 45:
		var u:=j/44.
		var rib:=_caudal(u,lobe)
		var steps:=maxi(2,ceili(2.*rib.y/.213))
		for k in steps:
			var v:=(k+.5)/steps*2.-1.
			var ridge:=sin(v*16.39-u*4.33)+.211*cos(37.*v+5.49*u)
			var red:=clampf(.31+.253*sin(v*7.717-u*2.11)+.201*cos(v*14.71)+.136*ridge,0.,1.)
			var col:=FIRE.lerp(WINE,red)
			if v<-.539+.146*sin(8.557*u-.782)-.092*ridge or u+.203*v<.082:
				col=IVORY.lerp(PORCELAIN,rng.randf())
			if v>.686+.067*ridge:
				col=TANGERINE.lerp(FIRE,red)
			var w:=.312+.488*(1.-absf(v))*(1.-u)+.091*ridge
			var p:=root+Vector3(span*u,lobe*(rib.x+rib.y*v),rib.z)
			fins.box(p,Vector3(.247,2.*rib.y/steps+.081,2.*w),col.darkened(rng.randf_range(0,.054)))
		for i in 4:
			var v:=1. if i%2 else -1.
			var edge:=root+Vector3(span*u,lobe*(rib.x+v*rib.y),rib.z+(.265 if i<2 else -.265))
			if j:fins.beam(last[i],edge,.236,.227,GOLD if j%6 else LIGHT)
			last[i]=edge
	# Reverse the direction of the volutes with the stroke of each blade.
	for side: float in [-1.,1.]:
		var trail:=Vector3.ZERO
		var anchor:=Vector2.ZERO
		for j in 92:
			var d:=.0
			var h:=.0
			if j<=58:
				var t:=j/58.
				var a:=-.61+t*TAU*1.371
				var r:=.067+.872*t
				d=span*.592+r*cos(a)
				h=_caudal(.592,lobe).x-.148+r*sin(a)
				anchor=Vector2(d,h)
			else:
				var t:=(j-58)/33.
				d=lerpf(anchor.x,.411,t)
				h=lerpf(anchor.y,.411,t*t*(2.537-1.537*t))
			var t:=d/span
			var rib:=_caudal(t,lobe)
			var v:=clampf((h-rib.x)/rib.y,-1.,1.)
			var w:=.41+.488*(1.-absf(v))*(1.-t)+.073*sin(v*16.39-t*4.33)
			var p:=root+Vector3(d,lobe*h,rib.z+w*side)
			if j:fins.beam(trail,p,.161,.175,GOLD if j%9 else LIGHT)
			trail=p
	if lobe>0:
		for i in 20:
			var spin:=Basis(Vector3.RIGHT,i*TAU/20)
			var p:=root+Vector3(.878,0,.043)+spin*Vector3(0,1.721,0)
			fins.box(p,Vector3(.376,.29,.585),GOLD,spin)
			fins.detail().box(p+spin*Vector3(0,.166,0),Vector3(.263,.114,.41),LIGHT if i%3 else FIRE,spin)
	fins.sway=0
