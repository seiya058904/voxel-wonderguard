extends "res://world/airmail.gd"
## Three square-rigged mail frigates tied gunwale to gunwale.
const KELP:=Color("15375f")
const STEEL:=Color("24528b")
const GAS:=Color("39e0ff")
const RUDDY:=Color("e52a3e")
const GOLDEN:=Color("ed982b")
const SAILS:=[Vector2(1.173,.178),Vector2(1.526,.024),Vector2(.814,-.123)]
const SACKS:=[Vector4(-13.76,-.869,7.021,.978),Vector4(-5.413,-.387,7.197,1.11),Vector4(10.743,-.463,8.63,.838)]
var carrier:Node3D
var bags:Array[Node3D]=[]
var fire:Array[Node3D]=[]
var capstan:Node3D
var planes:Array[Node3D]=[]
var propshafts:Array[Node3D]=[]

func _portal(base:Vector3,_yaw:float)->void:
	# Flatten only the entrance grille. The stern extends back to a legal
	# tower site, so the full-height finials would obscure its bottom row.
	var first:=blocks._transforms.size()
	super._portal(base+Vector3(.143,.0,.174),.423)
	var squeeze:=Transform3D(Basis.from_scale(Vector3(.864,.714,.827)),Vector3.ZERO)
	for i in range(first,blocks._transforms.size()):
		var piece:=blocks._transforms[i]
		piece.origin-=base
		piece=squeeze*piece
		piece.origin+=base
		blocks._transforms[i]=piece

func _draw(ground:Material)->void:
	terraces(ground,Color("824c39"),Color("d79a64"),NAVY,STEEL,.72)
	_horizon(3)
	_planks()
	for i in SAILS.size():_mast(layout.props[i+2],SAILS[i].x,SAILS[i].y)
	_port()
	_freight()
	for i in [5,6]:
		var p:Vector3=layout.props[i]
		blocks.frame=framing(Vector3(p.x,.0,p.y),.18,.82)
		blocks.put(.0,.13,.0,1.581,.273,1.22,WOOD)
		blocks.put(.0,.28,.0,1.69,.088,1.278,GOLDEN)
		_parcel(Vector3(-.33,.353,.0),.673)
		_parcel(Vector3(.31,.353,-.157),.547)
		_letter(Vector3(.317,.562,.19),.391,false)
		lantern(Vector3(.607,.342,.371),.671)
		blocks.frame=Transform3D.IDENTITY
	_carvel(-10.237,5.868,8.711)
	_carvel(.16,5.19,9.381)
	_carvel(10.427,5.379,8.19)
	_workshop()
	_engine(Vector3(-9.217,-2.189,8.134),1.127)
	_engine(Vector3(1.369,-4.836,9.381),1.156)
	_engine(Vector3(6.918,-2.291,7.01),1.137)
	_engine(Vector3(13.39,-2.333,5.468),.87)
	for p:Vector4 in SACKS:_sling(p)
	carrier=_courier(true)
	_biplane(1.051)
	_biplane(.688)
	_rigging()
	_ornament()

func _border(p:Vector3,n:Vector3,_tint:Color,road2:float)->void:
	var q:=p+n*.113
	var k:=roundi((p.x+p.z)*2.)
	blocks.box(q-Vector3.UP*.314,Vector3(.512,.669,.511),KELP)
	blocks.box(q-Vector3.UP*.132,Vector3(.548,.079,.548),GOLDEN)
	blocks.box(q+Vector3.UP*.079,Vector3(.531,.157,.531),BARK)
	blocks.box(q+Vector3.UP*.171,Vector3(.554,.071,.554),HONEY)
	if k%4==0:
		blocks.box(q-Vector3.UP*.182,Vector3(.591,.949,.588),NAVY)
		blocks.box(q-Vector3.UP*.49,Vector3(.618,.091,.619),GOLD)
		blocks.box(q+Vector3.UP*.221,Vector3(.647,.143,.649),BRASS)
		blocks.box(q+Vector3.UP*.304,Vector3(.426,.081,.436),LEMON)
		if k%8==0 and road2>2.68:lantern(q+Vector3.UP*.324,.827)
	if k%15==0 and road2>2.39 and absf(p.x)<12.621:
		blocks.frame=framing(q-n*.268,.171,.441)
		_parcel(Vector3(.0,.063,.0),.797)
		blocks.frame=Transform3D.IDENTITY
	if k%13==0 and p.z>2.49:
		blocks.frame=framing(q+n*.296-Vector3.UP*.819,atan2(n.x,n.z),.83)
		blocks.put(0,.0,0,.963,1.341,.134,SCARLET)
		blocks.put(0,.576,.0,1.238,.158,.21,GOLD)
		for s:float in [-1.,1.]:
			blocks.put(.461*s,.0,.042,.07,1.383,.141,LEMON)
		_letter(Vector3(0.,-.061,.094),.51,false)
		blocks.frame=Transform3D.IDENTITY

func _planks()->void:
	# The caulking stops at each border, including the two narrow bridges.
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		var start:=-Layout.EXTENT.x
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x+1):
			if x<Layout.EXTENT.x and layout.tile(x,z)==.0:
				if (x+2*z)%5==0:
					filigree.put(.5*x,.009,.5*z+.254,.027,.009,.497,WOOD)
					filigree.put(.5*x+.081,.012,.5*z+.122,.04,.013,.039,BARK)
				continue
			if x>start:
				blocks.put((x+start)*.25,.008,.5*z,(x-start)*.5,.012,.023,WOOD)
			start=x+1

func _mast(site:Vector3,scale:float,yaw:float)->void:
	var foot:=Vector3(site.x,.0,site.y-1.764)
	blocks.frame=framing(foot,yaw,minf(1.,scale))
	blocks.put(.0,.61,.0,2.296,1.251,1.913,KELP)
	blocks.put(.0,1.224,.0,2.441,.228,2.028,BARK)
	blocks.put(.0,1.343,.0,2.571,.077,2.147,LEMON)
	for side:float in [-1.,1.]:
		for z:float in [-.837,.837]:
			blocks.put(1.059*side,.599,z,.193,1.199,.24,HAZEL)
			blocks.put(1.058*side,.222,z,.224,.251,.292,BRASS)
			blocks.put(1.058*side,1.047,z,.238,.173,.309,GOLD)
		lantern(Vector3(1.038*side,1.392,.824),.71)
	for k in 3:_window(Vector3(.639*(k-1),.631,.971),.593)
	blocks.frame=framing(foot+Vector3.UP*.419,yaw,scale)
	blocks.put(.0,2.264,.0,.213,4.053,.216,BARK)
	blocks.put(.0,4.293,.0,.251,.179,.257,LEMON)
	_pennant(Vector3(0,4.289,.0),.901)
	for j in 2:
		var width:=1.759-j*.389
		var top:=2.674+j*1.238
		var height:=1.439-j*.197
		blocks.put(.0,top,.0,2.357*width,.107,.134,LEMON)
		for k in 19:
			var x:=float(k-9)/9.
			var tone:=CANVAS
			if absf(x)<.53 or absf(x)>.948:tone=RUDDY if j==0 else SCARLET
			for row in 6:
				var v:float=(row+.5)/6.
				var y:=top-height*v+.191*x*x*v
				var z:=.122+.291*(1.-x*x)+.296*sin(PI*v)
				var axis:=Basis(Vector3.RIGHT,-.481*cos(PI*v))
				blocks.sway=.038*sin(PI*v)
				blocks.put(x*width,y,z,width*.119,.292-.031*j,.228,tone,axis)
				if row==5:blocks.put(x*width,y-.114,z-.044,width*.118,.042,.163,GOLD,axis)
		blocks.sway=.0
		for s:float in [-1.,1.]:
			blocks.put(s*width*1.149,top,.0,.172,.187,.17,BRASS)
			blocks.beam(Vector3(s*width*1.142,top,0),Vector3(.0,4.279,.0),.039,.037,HONEY)
			blocks.beam(Vector3(s*width*1.142,top,0),Vector3(s*.614,.415,.423),.042,.041,CREAM)
			blocks.beam(Vector3(s*width*1.142,top,.0),Vector3(s*.611,.357,-.341),.054,.053,WOOD)
	_letter(Vector3(.0,1.919,.852),.849,false)
	for s:float in [-1.,1.]:_wing(Vector3(s*.569,1.883,.732),s,.616)
	disk(Vector3.UP*3.917,.392,.203,BRASS)
	disk(Vector3.UP*4.037,.416,.073,GOLD)
	for j in 8:
		var a:=TAU*j/8.
		blocks.put(.354*cos(a),4.121,.354*sin(a),.056,.259,.064,HAZEL)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*4.241),.391,.069,.072,LEMON)
	blocks.frame=Transform3D.IDENTITY

func _port()->void:
	var point:=Vector3(13.671,.0,-3.981)
	var frame:=framing(point,-.84,.749)
	blocks.frame=frame
	blocks.put(.0,1.461,-.487,2.557,2.941,1.054,KELP)
	blocks.put(.0,2.607,-.517,2.934,.213,1.421,GOLD)
	blocks.put(.0,.063,1.184,1.261,.118,2.23,RED)
	for s:float in [-1.,1.]:
		blocks.put(.62*s,.124,1.184,.089,.062,2.227,LEMON)
		_wing(Vector3(s*.97,2.916,.183),s,1.009)
		_window(Vector3(s*.818,3.061,.282),.618)
	disk(Vector3(.0,2.862,-.451),1.246,.691,STEEL)
	_glass_dome(Vector3(.0,3.264,-.451),1.123,SKY)
	_pennant(Vector3(.0,4.897,-.451),.794)
	_letter(Vector3(.0,3.037,.951),1.014,false)
	threshold(frame*Transform3D(Basis.IDENTITY,Vector3.BACK*.147),1.947,2.261)
	blocks.frame=Transform3D.IDENTITY
	_arch(point,-.84,.677,false)
	accent(point+Vector3(-.41,1.155,1.218),1.31,3.211,LAMP,1)

func _parcel(p:Vector3,scale:float)->void:
	var saved:=blocks.frame
	blocks.frame=saved*framing(p,.0,scale)
	blocks.put(.0,.381,.0,.931,.746,.872,FOAM)
	blocks.put(.0,.729,.0,1.011,.127,.931,PALE)
	blocks.put(.0,.403,.0,.138,.819,.962,CORAL)
	blocks.put(.0,.401,.0,1.047,.816,.113,SCARLET)
	blocks.frame=saved

func _carvel(x:float,width:float,length:float)->void:
	# Stepped waterlines curve inward towards the keel. Thick chords hide
	# the joins between neighbouring planks from low camera angles.
	for row in 18:
		var t:=row/17.
		var y:=-.633-t*4.811
		var f:=sqrt(maxf(.061,1.-.96*pow(t,2.31)))
		var band:=row in [1,7,15]
		var tone:=GOLDEN if band else KELP.lerp(STEEL,.248+.227*sin(row*2.584))
		for j in range(-11,12):
			var u:=j/11.73
			var zz:=length*f*sqrt(1.-u*u)
			var w:=width*f/11.
			var xx:=x+j*w
			blocks.put(xx,y,.0,w+.023,.316,2.*zz+.037,tone)
			if band:
				blocks.put(xx,y+.092,.0,w+.034,.137,2.*zz+.191,LEMON)
				blocks.put(xx,y-.096,.0,w+.039,.169,2.*zz+.142,BRASS)
			elif j%3==0 and row%3==0:
				filigree.put(xx,y,zz+.039,.111,.077,.092,CREAM)
	for j in range(-5,6):
		var angle:=j*.231
		var arc:=Vector3(x+sin(angle)*width,-1.774,length*cos(angle))
		var frame:=Basis(Vector3.UP,angle)
		blocks.frame=Transform3D(frame,arc)
		blocks.put(.0,.0,.0,.132,2.714,.212,BARK)
		blocks.put(.0,.768,.118,.261,.314,.292,BRASS)
		if j%2==0:
			blocks.frame=blocks.frame*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(.0,-.069,.123))
			disk(Vector3.ZERO,.422,.126,NAVY,10)
			tube(Transform3D.IDENTITY,.373,.235,.101,GOLD,10)
			blocks.glow=1.263
			disk(Vector3.UP*.081,.272,.041,LAMP,10)
			blocks.glow=.0
			blocks.put(.0,.137,.0,.053,.058,.541,BARK)
			blocks.put(.0,.143,.0,.511,.059,.051,BARK)
		blocks.frame=Transform3D.IDENTITY

func _workshop()->void:
	blocks.put(.0,-2.651,8.992,5.97,3.794,.97,DEEP)
	for j in 9:
		var x:=(j-4)*.718
		blocks.put(x,-2.458,9.399,.321,3.711,.131,HAZEL)
		blocks.put(x,-.796,9.406,.646,.327,.348,BRASS)
		var lamp:=Vector3(x,-2.173+.357*sin(j*2.91),9.543)
		_window(lamp,.81)
	blocks.put(.0,-4.081,9.747,6.193,.661,2.244,KELP)
	blocks.put(.0,-3.762,9.747,6.376,.143,2.391,LEMON)
	blocks.put(.0,-4.419,9.747,6.211,.141,2.237,GOLD)
	var hub:=Vector3(1.136,-2.189,9.926)
	blocks.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5),hub)
	disk(Vector3.ZERO,1.471,.329,NAVY,24)
	tube(Transform3D.IDENTITY,1.477,.337,.112,GOLD,24)
	disk(Vector3.UP*.218,.511,.507,BRASS,12)
	tube(Transform3D.IDENTITY,.501,1.053,.101,LEMON)
	blocks.frame=Transform3D.IDENTITY
	var gear:=Voxels.new()
	for i in 32:
		var axis:=Basis(Vector3.BACK,TAU*i/32.)
		gear.box(axis*Vector3(.0,1.213,.0),Vector3(.243,.266,.193),CREAM,axis)
		gear.box(axis*Vector3(.0,1.117,.124),Vector3(.292,.113,.167),GOLD,axis)
		if i%4==0:
			gear.box(axis*Vector3(.0,.773,.0),Vector3(.174,.717,.237),GOLDEN,axis)
			gear.box(axis*Vector3(.0,.761,.119),Vector3(.081,.621,.073),LEMON,axis)
	capstan=gear.attach(root,"Rotating postal sorter",material,false)
	capstan.position=hub+Vector3.BACK*.221
	# Sorter chute passes the drive wheel and fans down to a lower sill.
	var last:=Vector3(-2.981,-1.723,9.411)
	for j in 21:
		var u:=float(j)/20.
		var q:=Vector3(-2.84+5.73*u,-1.746-1.282*smoothstep(.113,.663,u),9.878+.83*sin(PI*u))
		blocks.beam(last,q,.231,.191,BRASS)
		for s:float in [-1.,1.]:
			var side:=Vector3(.0,.096,.331*s)
			blocks.beam(last+side,q+side,.087,.107,LEMON)
		blocks.put(q.x,q.y,q.z,.307,.192,.761,HAZEL)
		if j%3==0:
			_parcel(q+Vector3.UP*.114,.555)
			var span:=q.y+3.792
			blocks.put(q.x,q.y-span*.5,q.z,.096,span,.172,BRASS)
		last=q

func _engine(at:Vector3,scale:float)->void:
	var frame:=Transform3D(Basis(Vector3.UP,.289)*Basis(Vector3.RIGHT,1.884),at)
	blocks.frame=frame.scaled_local(Vector3.ONE*scale)
	disk(Vector3(.0,.338,.0),.695,1.697,STEEL,16)
	for j in 4:
		var p:=Vector3.UP*(.162+j*.412)
		var size:=.834-j*.067
		tube(Transform3D(Basis.IDENTITY,p),size,.259,.197,BRASS,16)
		tube(Transform3D(Basis.IDENTITY,p+Vector3.UP*.067),size+.017,.097,.136,LEMON,16)
	for i in 8:
		var axis:=Basis(Vector3.UP,TAU*i/8.)
		blocks.box(axis*Vector3(.0,.769,.662),Vector3(.107,.838,.131),GOLDEN,axis)
	disk(Vector3.UP*1.326,.53,.263,NAVY,16)
	blocks.glow=2.6
	disk(Vector3.UP*1.456,.432,.117,GAS,16)
	blocks.glow=.0
	blocks.frame=Transform3D.IDENTITY
	var jet:=Voxels.new()
	for i in 9:
		var span:=.341-.031*i
		jet.glow=2.04
		jet.put(.0,i*.267,.0,span,.394,span,FOAM if i<3 else SKY)
		jet.glow=.941
		for j in 3:
			var theta:=2.094*j+.411*i
			var spread:=span+.113*i
			jet.put(span*sin(theta),i*.236,span*cos(theta),.141,.329,.131,GAS)
			if i%3==0:jet.put(spread*sin(theta),i*.323,spread*cos(theta),.083,.254,.094,SKY)
	var burn:=jet.attach(root,"Turbine wake",material,false)
	burn.transform=frame*Transform3D(Basis.IDENTITY,Vector3.UP*(1.46*scale))
	fire.append(burn)

func _sling(anchor:Vector4)->void:
	var tip:=Vector3(anchor.x,anchor.y,anchor.z)
	var size:=anchor.w
	blocks.beam(tip+Vector3(.0,.041,-2.031),tip,.248,.246,HAZEL)
	blocks.beam(tip+Vector3(.0,-.681,-1.253),tip,.131,.139,GOLD)
	blocks.box(tip,Vector3(.298,.271,.319),LEMON)
	var saved:=blocks
	blocks=Voxels.new()
	tube(Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3.DOWN*.192),.197,.171,.104,GOLD,8)
	for j in 8:
		var u:=float(j)/7.
		var y:=-2.683-u*1.44
		var radius:=1.061+.261*sin(PI*u)-.272*u*u
		disk(Vector3.UP*y,radius,.219,PALE if j%2 else Color("e4b784"),16)
		if j==0:tube(Transform3D(Basis.IDENTITY,Vector3.UP*(y+.119)),1.169,.124,.171,CREAM,16)
	for j in 6:
		var axis:=Basis(Vector3.UP,TAU*(j+.5)/6.)
		var base:=axis*Vector3(.0,-2.548,1.116)
		var centre:=axis*Vector3(.0,-3.341,1.292)
		blocks.beam(Vector3.DOWN*.287,base,.064,.073,LEMON)
		blocks.beam(base,centre,.077,.098,HAZEL)
		blocks.beam(centre,axis*Vector3(.0,-4.166,.789),.074,.103,HAZEL)
		blocks.box(base,Vector3.ONE*.161,GOLD,axis)
		_parcel(axis*Vector3(.0,-2.611,.699),.427+.161*rng.randf())
	_parcel(Vector3(.0,-2.631,.0),.694)
	_letter(Vector3(.0,-3.36,1.29),.571,true)
	var bag:=blocks.attach(root,"Suspended mailbag",material,false)
	bag.transform=framing(tip,.113,size)
	bags.append(bag)
	blocks=saved

func animate(t:float)->void:
	super.animate(t)
	carrier.transform=Transform3D(Basis(Vector3.BACK,.29+.113*sin(t*.73)).scaled(Vector3.ONE*.808),Vector3(-7.136+.178*sin(.517*t),1.816+.336*sin(.716*t),-12.893))
	for i in bags.size():
		bags[i].rotation=Vector3(-.121+.093*sin(t*1.119+.524*i),.144,.111*sin(t*1.378+1.849*i))
	for i in fire.size():
		fire[i].scale=Vector3(.921,1.143+.167*sin(t*12.11+1.538*i),.921)
	capstan.rotation.z=-.451*t
	for j in planes.size():
		var a:=.417*t+2.496*j
		var point:=Vector3(5.318+4.716*j+1.331*sin(a),3.18-.867*j+.318*sin(a*2.196),-11.741-.637*cos(a))
		var tilt:=Basis(Vector3.UP,-.537+.231*cos(a))*Basis(Vector3.BACK,.129+.216*sin(a))
		planes[j].transform=Transform3D(tilt*Basis(Vector3.RIGHT,.211*cos(2.139*a)),point)
		propshafts[j].rotation.x=t*15.13
func _freight()->void:
	for i in [2,3,4]:
		var mast:Vector3=layout.props[i]
		var base:=Vector3(mast.x,.0,mast.y)
		blocks.frame=framing(base,.181 if i==2 else .0,minf(mast.z*.528,1.))
		blocks.put(.0,.173,-.197,2.468,.317,2.034,KELP)
		blocks.put(.0,.327,-.197,2.561,.116,2.076,LEMON)
		for s:float in [-1.,1.]:
			crate(Vector3(s*.791,.373,.229),.649,s*.187)
			_parcel(Vector3(s*.749,1.016,.188),.363)
			lantern(Vector3(s*1.094,.386,-.337),.848)
			blocks.beam(Vector3(s,1.353,-.843),Vector3(s*.816,.342,.691),.071,.074,HAZEL)
		for j in 4:
			_parcel(Vector3(.0,.381,.456*j-.69),.433)
		blocks.frame=Transform3D.IDENTITY
		# Two gold-handled capstans with coils laid flat on the deck.
		for s:float in [-1.,1.]:
			var q:=base+Vector3(s*1.118,.0,-.466)
			disk(q+Vector3.UP*.369,.121,.723,NAVY,8)
			disk(q+Vector3.UP*.739,.182,.112,GOLD,8)
			for j in 3:
				tube(Transform3D(Basis.IDENTITY,q+Vector3.UP*(.113+j*.134)),.271,.118,.147,CREAM,8)
	for i in [5,6]:
		var p:Vector3=layout.props[i]
		var side:=signf(p.x)
		crate(Vector3(p.x+.389*side,.0,p.y-.621),.596,.221)
		crate(Vector3(p.x-.323*side,.0,p.y-.588),.461,-.511)
		_parcel(Vector3(p.x-.254*side,.471,p.y-.596),.383)

func _biplane(size:float)->void:
	var saved:=blocks
	blocks=Voxels.new()
	blocks.frame=framing(Vector3.ZERO,.0,size)
	blocks.put(.0,.0,.0,1.664,.386,.441,RUDDY)
	blocks.put(-1.071,.037,.0,.638,.216,.278,SCARLET)
	blocks.put(-1.229,.227,.0,.343,.361,.096,CORAL,Basis(Vector3.BACK,.231))
	blocks.put(-1.191,.016,.0,.419,.097,1.082,RUDDY)
	blocks.put(-.193,.201,.0,.428,.142,.309,DEEP)
	blocks.put(.014,.291,.0,.089,.212,.341,SKY,Basis(Vector3.BACK,.206))
	blocks.put(.733,.037,.0,.169,.486,.487,LEMON)
	for s:float in [-1.,1.]:
		for h:float in [-.101,.531]:
			blocks.put(.241,h,s*.737,.668,.106,1.501,SCARLET)
			blocks.put(.291,h+.036,s*.747,.696,.101,1.493,CORAL)
			blocks.put(.289,h+.043,s*1.261,.714,.107,.199,FOAM)
			blocks.put(.261,h+.023,s*1.533,.449,.121,.132,GOLD)
		for x:float in [.023,.431]:
			blocks.put(x,.218,s*.969,.058,.591,.057,BRASS)
		blocks.beam(Vector3(.024,-.117,s*.223),Vector3(.159,-.409,.317*s),.088,.078,BRASS)
		blocks.put(.154,-.423,.317*s,.241,.256,.137,DEEP)
		blocks.put(.154,-.423,.389*s,.129,.123,.041,LEMON)
	_letter(Vector3(-.392,.0,.233),.277,false)
	for j in 21:
		var p:=Vector3(-1.619-.117*j,-.136*sin(j*.341),.043*cos(j*2.117))
		blocks.sway=.012*j
		blocks.box(p,Vector3.ONE*(.083+.031*sin(j*1.471)),CLOUD)
	var plane:=blocks.attach(root,"Red postal biplane",material,false)
	planes.append(plane)
	blocks=Voxels.new()
	blocks.put(.0,.0,.0,.149,1.312,.113,HAZEL)
	for s:float in [-1.,1.]:
		blocks.put(.0,.651*s,.0,.158,.138,.127,LEMON)
	blocks.put(.089,.0,.0,.216,.194,.193,LEMON)
	var prop:=blocks.attach(plane,"Airscrew",material,false)
	prop.transform=framing(Vector3(.921*size,.0,.0),.0,size)
	propshafts.append(prop)
	blocks=saved

func _rigging()->void:
	# The lateen courses are held outboard, behind the square topsails.
	for i in [2,3,4]:
		var mast:Vector3=layout.props[i]
		var scale:float=SAILS[i-2].x
		var base:=Vector3(mast.x,.399,mast.y-1.764)
		var yaw:float=SAILS[i-2].y
		var frame:=framing(base,yaw,scale)
		for s:float in [-1.,1.]:
			if i!=3 and s>.0:continue
			blocks.frame=frame*framing(Vector3(.0,.0,-.31),s*-.341)
			var boom:=Vector3(s*2.618,.913,-.393)
			blocks.beam(Vector3(.0,1.171,.0),boom,.092,.093,LEMON)
			blocks.beam(Vector3(.0,4.113,.0),boom,.037,.041,CREAM)
			var old:=Vector3(1.684*s,2.173,-.264)
			for j in 13:
				var u:=j/12.
				var p:=Vector3((1.682+.927*u)*s,1.059-.159*u,-.29+.228*sin(u*PI))
				var q:=p+Vector3(.0,1.16*(1.-u)+.091,.0)
				blocks.beam(p,q,.107,.149,FOAM if j<3 or j>9 else SCARLET)
				blocks.beam(old,q,.061,.054,LEMON)
				old=q
			blocks.frame=frame
			for j in 4:
				var x:=(.587+.236*j)*s
				var line:=Vector3(x,1.193,.49)
				blocks.beam(line,Vector3(s*1.886,2.666,.0),.025,.037,PALE)
		blocks.frame=Transform3D.IDENTITY
	for j in 2:
		# Gyroscopic sight above each gangway.
		var p:=Vector3(-4.689+j*10.181,-.076,-8.772)
		disk(p-Vector3.UP*1.4,1.194,2.733,KELP,10)
		disk(p,1.296,.273,GOLD,10)
		disk(p+Vector3.UP*.572,.971,1.166,KELP,10)
		disk(p+Vector3.UP*1.092,1.07,.164,GOLD,10)
		disk(p+Vector3.UP*1.312,1.22,.312,NAVY,10)
		disk(p+Vector3.UP*1.477,1.203,.119,LEMON,10)
		for k in 8:
			var axis:=Basis(Vector3.UP,k*TAU/8.)
			var leg:=axis*Vector3(.0,.736,.917)
			blocks.box(p+leg,Vector3(.113,1.041,.198),BRASS,axis)
			if k%2==0:lantern(p+axis*Vector3(.0,1.549,1.034),.694)
		_letter(p+Vector3(.0,.682,.988),.53,true)
		var centre:=p+Vector3.UP*2.326
		disk(p+Vector3.UP*1.652,.321,.236,AMBER)
		tube(Transform3D(Basis(Vector3.RIGHT,1.571),centre),.632,.137,.093,LEMON,20)
		tube(Transform3D(Basis(Vector3.BACK,.334),centre),.756,.109,.091,GOLD,20)
		disk(centre,.249,.287,SKY,8)
		blocks.beam(centre-Vector3.UP*.818,centre+Vector3.UP*.798,.073,.071,BRASS)
		flat_star(centre+Vector3.UP*.784,.273,BRIGHT)
		for s:float in [-1.,1.]:
			var old:=p+Vector3(.0,1.817,.0)
			var index:=j+(1 if s>.0 else 0)
			var mast:Vector3=layout.props[index+2]
			var foot:=Vector3(mast.x,.419,mast.y-1.764)
			var yard:=framing(foot,SAILS[index].y,SAILS[index].x)
			var dst:=yard*Vector3(-2.021*s,2.674,.0)
			for k in 16:
				var u:=(k+1.)/16.
				var q:=(p+Vector3.UP*1.817).lerp(dst,u)-Vector3.UP*.548*sin(u*PI)
				blocks.beam(old,q,.054,.067,CREAM)
				if k%4==2:blocks.box(q,Vector3(.119,.193,.131),LEMON)
				old=q

func _ornament()->void:
	for j in 3:
		var x:float=[-10.237,.16,10.427][j]
		var width:float=[5.868,5.19,5.379][j]
		var length:float=[8.711,9.381,8.19][j]
		for k in range(-9,10):
			var angle:=k*.126
			var point:=Vector3(x+sin(angle)*width,-.763,length*cos(angle))
			var frame:=framing(point,angle)
			blocks.frame=frame
			blocks.put(.0,.0,.0,.984,.131,.154,GOLD)
			blocks.put(.0,.091,.0,.161,.273,.224,BRASS)
			blocks.put(.0,.136,.119,.102,.101,.073,LEMON,Basis(Vector3.BACK,.785))
			if k%3==0:
				blocks.put(.0,-.466,.049,.219,1.113,.194,BRASS)
				blocks.put(.0,-.893,.083,.326,.226,.209,LEMON,Basis(Vector3.BACK,.784))
				for s:float in [-1.,1.]:
					blocks.beam(Vector3(.0,-.67,.15),Vector3(.391*s,.0,.132),.099,.113,GOLD)
			if k%2==0:
				var arch:=Vector3(-.814,-.261,.114)
				for i in 8:
					var u:=(i+1.)/8.
					var q:=Vector3(-.814+1.628*u,-.261-.179*sin(PI*u),.133)
					blocks.beam(arch,q,.076,.074,LEMON)
					arch=q
	blocks.frame=Transform3D.IDENTITY
	# A gilded bird breaks the silhouette of the windward prow.
	blocks.frame=framing(Vector3(-14.038,-1.122,7.721),-.216,1.136)
	blocks.put(.0,.0,-.938,.364,.491,1.926,BRASS)
	for s:float in [-1.,1.]:_wing(Vector3(s*.391,.041,.0),s,1.401)
	for k in 5:
		blocks.put(-.187-.137*k,.306-.061*k,.194,.673-.063*k,.721-.097*k,.534-.063*k,WING)
	blocks.put(-.638,.32,.432,.137,.138,.117,DEEP)
	blocks.put(-.914,.188,.173,.417,.227,.271,GOLD)
	blocks.put(-1.041,.062,.167,.181,.273,.217,LEMON)
	blocks.frame=Transform3D.IDENTITY
	for s:float in [-1.,1.]:
		var pillar:=Vector3(3.116*s,-2.497,10.283)
		disk(pillar,.219,2.697,BRASS,8)
		for h:float in [-1.144,.867]:disk(pillar+Vector3.UP*h,.32,.263,GOLD,8)
		lantern(pillar+Vector3.UP*1.353,1.163)
		_wing(pillar+Vector3(.0,.391,.0),s,1.136)
	for j in 10:
		var p:=Vector3(-2.739+.612*j,-3.723,10.53)
		if j%3==0:crate(p,.567,.0)
		else:_parcel(p,.471)
	blocks.put(0,-4.031,10.942,6.112,.194,.172,NAVY)
	for j in 16:
		blocks.put(-2.816+.372*j,-4.066,11.033,.136,.126,.084,GOLD,Basis(Vector3.BACK,.783))
	blocks.put(0,-3.891,10.941,6.137,.079,.118,LEMON)
