extends "res://world/airmail.gd"
## Three square-rigged mail frigates tied gunwale to gunwale.
const KELP:=Color("15375f")
const STEEL:=Color("24528b")
const GAS:=Color("39e0ff")
const RUDDY:=Color("e52a3e")
const GOLDEN:=Color("ed982b")
const SAILS:=[Vector2(1.139,.151),Vector2(1.434,-.216),Vector2(.814,-.123)]
const SACKS:=[Vector4(-12.86,-.849,8.187,.972),Vector4(-6.047,-.408,7.63,1.173),Vector4(10.743,-.463,8.63,.838)]
var carrier:Node3D
var bags:Array[Node3D]=[]
var fire:Array[Node3D]=[]
var capstan:Node3D
var pinion:Node3D
var _ram:Node3D
var _sights:Array[Node3D]=[]
var _cargo:MultiMeshInstance3D
var _belt:=PackedVector3Array()
var _markers:=PackedFloat32Array()
const PARCEL_COUNT:=11
var planes:Array[Node3D]=[]
var propshafts:Array[Node3D]=[]

func _portal(base:Vector3,_yaw:float)->void:
	_postal_gate(base+Vector3(-.013,.0,-.051),.216,.634,false)

func _draw(ground:Material)->void:
	terraces(ground,Color("824c39"),Color("d79a64"),NAVY,STEEL,.72)
	_horizon(3)
	_planks()
	_guardrail(true)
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
	_gangways()
	_engine(Vector3(-9.217,-2.189,8.134),1.127)
	_engine(Vector3(2.838,-5.132,9.076),1.036)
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
	if road2>2.146:
		var outer:=q+n*.193
		var axis:=Basis(Vector3.UP,atan2(n.x,n.z))
		if p.z>.9 or absf(p.x)>14.:
			var plate:=outer-Vector3.UP*.612
			blocks.box(plate,Vector3(.576,.737,.158),STEEL,axis)
			blocks.box(plate+axis*Vector3(.0,-.313,.064),Vector3(.557,.071,.214),GOLD,axis)
			if k%3==0:
				blocks.box(plate+axis*Vector3(.0,.131,.074),Vector3(.143,1.361,.117),BARK,axis)
				blocks.box(plate+axis*Vector3(.0,-.043,.143),Vector3(.197,.218,.116),LEMON,axis*Basis(Vector3.BACK,.783))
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
		var home:=blocks.frame
		blocks.frame=home*framing(Vector3(.0,.0,-.963),PI)
		_window(Vector3(.627*side,.661,.0),.719)
		blocks.frame=home*framing(Vector3(1.143*side,.0,.0),side*PI*.5)
		_window(Vector3(.0,.627,.0),.798)
		blocks.frame=home
		for i in 5:
			var x:=side*(.079+i*.289)
			blocks.put(x,1.536,1.004,.291,.203,.541,SCARLET if i%2==0 else CANVAS,Basis(Vector3.RIGHT,.264))
			blocks.put(x,1.404,1.271,.291,.163,.081,GOLD)
		blocks.put(1.241*side,.755,1.142,.141,1.391,.154,HAZEL)
		blocks.put(1.24*side,.541,1.145,.193,.181,.193,GOLD)
		blocks.beam(Vector3(1.24*side,1.286,1.129),Vector3(.737*side,1.009,1.111),.084,.084,LEMON)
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
				var z:=.112+.267*(1.-x*x)+.391*sin(PI*v)+.231*x*(1.-v)
				var rib:=.078*cos(8.81*x+.19)*sin(PI*v)
				z+=rib
				var axis:=Basis(Vector3.RIGHT,-.481*cos(PI*v))
				blocks.sway=-scale*(.042+.201*sin(PI*v))*(1.-.71*x*x)
				var panel:=tone.lerp(Color("801924"),.043+.097*v+.033*cos(row*2.413+k*1.462))
				blocks.put(x*width-.213*v,y,z,width*.119,.297-.03*j,.233,panel,axis)
				if k%4==0:
					blocks.detail().put(x*width-.213*v,y,z+.117,.037,.271-.036*j,.046,tone.lightened(.27),axis)
				if row==5:blocks.put(x*width-.195,y-.114,z-.044,width*.118,.046,.163,GOLD,axis)
		blocks.sway=.0
		for s:float in [-1.,1.]:
			blocks.put(s*width*1.149,top,.0,.172,.187,.17,BRASS)
			blocks.beam(Vector3(s*width*1.142,top,0),Vector3(.0,4.279,.0),.039,.037,HONEY)
			blocks.beam(Vector3(s*width*1.142,top,0),Vector3(s*.614,.415,.423),.042,.041,CREAM)
			blocks.beam(Vector3(s*width*1.142,top,.0),Vector3(s*.611,.357,-.341),.054,.053,WOOD)
	blocks.sway=-.186*scale
	_letter(Vector3(-.096,1.919,.942),.836,false)
	for s:float in [-1.,1.]:_wing(Vector3(-.096+s*.569,1.883,.836),s,.584)
	blocks.sway=.0
	disk(Vector3.UP*3.917,.392,.203,BRASS)
	disk(Vector3.UP*4.037,.416,.073,GOLD)
	for j in 8:
		var a:=TAU*j/8.
		blocks.put(.354*cos(a),4.121,.354*sin(a),.056,.259,.064,HAZEL)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*4.241),.391,.069,.072,LEMON)
	blocks.frame=Transform3D.IDENTITY

func _port()->void:
	var point:=Vector3(13.736,.0,-4.316)
	var frame:=framing(point,-.476,.899)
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
	_flows[-1].set_shader_parameter("lantern",true)
	for s:float in [-1.,1.]:
		for j in 3:
			var column:=Vector3(s*1.173,.926,-.977+j*.523)
			blocks.box(column,Vector3(.236,1.862,.211),HAZEL)
			blocks.box(column+Vector3.UP*.929,Vector3(.298,.184,.246),GOLD)
			blocks.box(column-Vector3.UP*.681,Vector3(.297,.237,.311),BRASS)
		_window(Vector3(s*.593,2.13,.091),.526)
	var back:=blocks.frame
	for s:float in [-1.,1.]:
		blocks.frame=back*framing(Vector3(1.28*s,.931,-.586),s*PI*.5)
		_window(Vector3.ZERO,.927)
	blocks.frame=back*framing(Vector3(.0,.0,-1.007),PI)
	for j in 3:
		_window(Vector3((j-1)*.683,1.246,.011),.773)
		_window(Vector3((j-1)*.683,2.133,.011),.559)
	blocks.frame=Transform3D.IDENTITY
	_arch(point,-.476,.789,false)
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

func _gangways()->void:
	# Service bridges with rising treads, hung between the signal towers and
	# the three cabins. The playable crossings below are deliberately bare.
	for i in 2:
		var pivot:=Vector3(-4.689+i*10.181,1.52,-8.772)
		for j in 2:
			var mast:Vector3=layout.props[2+i+j]
			var dest:=Vector3(mast.x,1.35*minf(1.,SAILS[i+j].x),-9.883)
			var a:=pivot.lerp(dest,1.01/pivot.distance_to(dest))
			var b:=dest.lerp(pivot,.37/pivot.distance_to(dest))
			if j==i or j==1 and i==0:
				var aft:=Vector3(mast.x,dest.y,mast.y-2.44)
				blocks.beam(dest,aft,1.63,.261,WOOD)
				for side:float in [-1.,1.]:
					var off:=Vector3(side*.797,.0,.0)
					blocks.beam(dest+off,aft+off,.149,.26,GOLD)
					blocks.beam(dest+off,aft+off-Vector3.UP*1.196,.171,.189,BRASS)
				blocks.box(dest,Vector3(1.674,.242,1.171),HAZEL)
				blocks.box(dest+Vector3.UP*.146,Vector3(1.689,.069,1.201),LEMON)
			var width:=(b-a).cross(Vector3.UP).normalized()
			var old:=a
			for k in range(1,17):
				var u:=k/16.
				var q:=a.lerp(b,u)-Vector3.UP*.59*sin(u*PI)
				var long:=(q-old).normalized()
				var frame:=Basis(long,width.cross(long),width)
				var h:=q.distance_to(old)
				var p:=old.lerp(q,.5)
				blocks.box(p,Vector3(h+.008,.103,.946),WOOD if k%2 else HAZEL,frame)
				for side:float in [-1.,1.]:
					var d:=width*side*.426
					blocks.beam(old+d-Vector3.UP*.121,q+d-Vector3.UP*.121,.194,.198,NAVY)
					blocks.beam(old+d+Vector3.UP*.429,q+d+Vector3.UP*.429,.069,.058,LEMON)
					if k%3==1:
						blocks.box(q+d+Vector3.UP*.155,Vector3(.073,.648,.087),BRASS)
						blocks.box(q+d+Vector3.UP*.478,Vector3.ONE*.12,BRIGHT)
				old=q
			blocks.beam(a-Vector3.UP*1.119,a.lerp(b,.332)-Vector3.UP*.611,.17,.159,BRASS)
			blocks.beam(b-Vector3.UP*1.119,a.lerp(b,.668)-Vector3.UP*.611,.17,.159,BRASS)

func _workshop()->void:
	# Recessed clerestory and brass deck beams. The dark well separates
	# the moving gear train from the lower level of the belt in silhouette.
	blocks.put(.0,-2.842,9.122,7.883,4.116,.713,DEEP)
	blocks.put(0,-4.536,9.684,7.849,.391,2.387,KELP)
	blocks.put(0,-4.314,9.684,7.929,.118,2.535,LEMON)
	blocks.put(0,-4.758,9.684,7.595,.146,2.217,GOLD)
	blocks.put(.0,-.889,9.406,7.983,.33,.716,NAVY)
	blocks.put(.0,-.741,9.682,8.112,.096,.277,LEMON)
	for j in 11:
		var x:=(j-5)*.739
		blocks.put(x,-2.518,9.42,.153,3.746,.144,HAZEL)
		blocks.put(x,-1.112,9.495,.197,.294,.156,GOLD)
		blocks.put(x,-1.23,9.519,.277,.098,.243,LEMON)
		if j<5 or j>8:
			_window(Vector3(x,-2.449,9.548),.86)
			_window(Vector3(x,-3.668,9.548),.747)
	for side:float in [-1.,1.]:
		var column:=Vector3(3.758*side,-2.482,9.724)
		disk(column,.193,3.716,BRASS,8)
		for h:float in [-1.59,.0,1.28,1.582]:
			disk(column+Vector3.UP*h,.259,.21,GOLD,8)
			disk(column+Vector3.UP*(h-.081),.267,.046,LEMON,8)
		blocks.beam(column+Vector3.UP*.684,column+Vector3(-.887*side,1.544,0),.211,.211,BRASS)
		_wing(column+Vector3(.0,1.191,.13),side,.879)
		lantern(column+Vector3(.0,1.123,.236),.976)
	var hub:=Vector3(1.36,-2.43,9.928)
	blocks.frame=Transform3D(Basis(Vector3.RIGHT,PI*.5),hub)
	disk(Vector3.DOWN*.36,1.55,.193,NAVY,28)
	tube(Transform3D(Basis.IDENTITY,Vector3.DOWN*.246),1.513,.169,.054,GOLD,32)
	blocks.glow=1.34
	tube(Transform3D(Basis.IDENTITY,Vector3.DOWN*.245),1.076,.142,.072,LAMP,28)
	blocks.glow=.0
	disk(Vector3.DOWN*.21,.363,.553,BRASS,12)
	blocks.frame=Transform3D.IDENTITY
	capstan=spur_wheel(root,"Descending drive",1.39,32,8,GOLDEN,LEMON)
	capstan.position=hub
	pinion=spur_wheel(root,"Narrow pinion",.695,16,5,STEEL,CREAM)
	pinion.position=hub-Vector3.RIGHT*2.085
	_crank()
	var plunger:=Voxels.new()
	plunger.put(.239,.0,.0,1.744,.12,.114,LEMON)
	plunger.put(-.084,.0,.0,.363,.314,.264,SCARLET)
	plunger.put(-.139,.0,.0,.087,.374,.316,GOLD)
	for side:float in [-1.,1.]:
		plunger.put(1.145+.102*side,.0,.018,.082,.836,.091,BRASS)
		plunger.put(1.145,.416*side,.018,.268,.087,.097,GOLD)
	_ram=plunger.attach(root,"Crank follower",material)
	_ram.position=Vector3(-1.87,-2.43,10.216)
	for side:float in [-1.,1.]:
		blocks.put(-2.31,-2.43+.193*side,10.199,.856,.141,.363,BRASS)
		blocks.put(-2.31,-2.43+.213*side,10.381,.896,.063,.067,LEMON)
	blocks.put(-2.832,-2.431,9.971,.487,.613,.941,NAVY)
	blocks.put(-2.679,-2.431,10.042,.097,.621,.968,GOLD)
	for j in 57:
		var u:=float(j)/56.
		var q:=Vector3(-3.968+7.936*u,-1.695-2.21*smoothstep(.147,.739,u),9.782+1.506*sin(PI*u)+.23*sin(u*PI*4.))
		if j>0:
			var p:=_belt[-1]
			var axis:=(q-p).normalized()
			var width:=axis.cross(Vector3.UP).normalized()
			var ortho:=Basis(axis,width.cross(axis),width)
			var seg:=p.distance_to(q)
			_markers.append(_markers[-1]+seg)
			var at:=q.lerp(p,.5)
			blocks.box(at,Vector3(seg+.013,.164,.776),HAZEL if j%2 else BARK,ortho)
			for s:float in [-1.,1.]:
				blocks.box(at+ortho*Vector3(.0,.041,.354*s),Vector3(seg+.054,.157,.093),GOLD,ortho)
				blocks.box(at+ortho*Vector3(.0,.121,.356*s),Vector3(seg+.048,.047,.109),LEMON,ortho)
			if j%7==0 and j<43:
				var leg:=Vector3(q.x,-4.29,10.526)
				blocks.beam(leg,q-Vector3.UP*.063,.132,.191,BRASS)
				disk(leg,.176,.131,GOLD,8)
		else:_markers.append(.0)
		_belt.append(q)
	for point:Vector3 in [_belt[0],_belt[-1]]:
		blocks.put(point.x,point.y+.119,point.z-.137,1.046,.772,.791,NAVY)
		blocks.put(point.x,point.y+.057,point.z+.229,.751,.489,.112,DEEP)
		blocks.put(point.x,point.y+.41,point.z+.072,1.162,.147,.639,GOLD)
		_letter(point+Vector3(.0,.099,.291),.344,false)
	for i in 8:
		var p:=Vector3(-3.413+i*.587,-4.24,10.116)
		if i%3==0:crate(p,.547,.161)
		else:_parcel(p,.426)
	# Returning waterline under the lower level of the cutaway.
	for j in 17:
		var x:=(j-8)*.449
		var y:=-4.788+.041*x*x
		var z:=10.841-.034*x*x
		blocks.put(x,y,z,.478,.37,.176,STEEL)
		blocks.put(x,y-.159,z,.463,.129,.238,GOLD)
		blocks.put(x,y+.028,z+.118,.089,.081,.077,BRIGHT,Basis(Vector3.BACK,.786))
		if j%4==0:
			blocks.put(x,y+.161,z+.073,.149,.383,.129,BRASS)
			blocks.put(x,y+.417,z+.081,.193,.224,.174,LEMON,Basis(Vector3.BACK,.726))
	var bag:=Faces.Blocks.new()
	bag.add(Vector3(.0,.223,.0),Vector3(.479,.261,.482),CREAM.srgb_to_linear())
	bag.add(Vector3(.0,.349,.0),Vector3(.51,.084,.508),FOAM.srgb_to_linear())
	bag.add(Vector3(.0,.229,.0),Vector3(.072,.351,.519),SCARLET.srgb_to_linear())
	bag.add(Vector3(.0,.217,.0),Vector3(.521,.339,.073),CORAL.srgb_to_linear())
	bag.add(Vector3(.0,.42,.0),Vector3(.103,.067,.107),GOLD.srgb_to_linear(),Basis(Vector3.UP,.786))
	var mm:=MultiMesh.new()
	mm.resource_local_to_scene=true
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=bag.mesh()
	mm.instance_count=PARCEL_COUNT
	mm.custom_aabb=AABB(Vector3(-4.6,-4.41,8.86),Vector3(9.2,3.9,3.43))
	_cargo=MultiMeshInstance3D.new()
	_cargo.name="Moving consignments"
	_cargo.multimesh=mm
	_cargo.material_override=material
	root.add_child(_cargo)
	accent(Vector3(-.597,-2.24,10.961),1.57,4.48,Color("ffad58"),1)

func _crank()->void:
	var axle:=Voxels.new()
	axle.put(.306,.0,.147,.124,.133,.231,BRASS)
	axle.put(.306,.0,.238,.173,.166,.079,LEMON)
	axle.put(.306,.0,.314,.081,.083,.152,CORAL)
	axle.attach(pinion,"Eccentric pin",material)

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
	carrier.transform=Transform3D((Basis(Vector3.UP,-.193+.124*cos(t*.684))*Basis(Vector3.BACK,.213+.112*sin(t*.767))).scaled(Vector3.ONE*1.127),Vector3(-7.96+.718*sin(.517*t),2.533+.293*sin(1.447*t+.3),-13.822))
	for i in bags.size():
		bags[i].rotation=Vector3(-.121+.093*sin(t*1.119+.524*i),.144,.111*sin(t*1.378+1.849*i))
	for i in fire.size():
		fire[i].scale=Vector3(.921,1.143+.167*sin(t*12.11+1.538*i),.921)
	var drive:=-.472*t-.138*sin(t*1.226)
	capstan.rotation.z=drive
	pinion.rotation.z=-drive*2.+PI/16.
	_ram.position.x=-1.87+.306*cos(pinion.rotation.z)
	for j in _sights.size():
		_sights[j].rotation=Vector3(.31*cos(.87*t+j),t*(.351-.216*j),.349*sin(.533*t+1.286*j))
	for j in PARCEL_COUNT:
		var f:=fposmod((j-drive*2.711)/PARCEL_COUNT,1.)
		var d:=f*_markers[-1]
		var k:=clampi(_markers.bsearch(d),1,_markers.size()-1)
		var p:=_belt[k-1]
		var q:=_belt[k]
		var axis:=(q-p).normalized()
		var width:=axis.cross(Vector3.UP).normalized()
		var deck:=Basis(axis,width.cross(axis),width)
		var scale:=maxf(.001,smoothstep(0.,.061,f)*(1.-smoothstep(.944,1.,f)))
		_cargo.multimesh.set_instance_transform(j,Transform3D(deck.scaled(Vector3.ONE*scale),p.lerp(q,inverse_lerp(_markers[k-1],_markers[k],d))))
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
		for i in 4:
			disk(p-Vector3.UP*(.981+i*.514),1.258-.051*i,.127,GOLD if i%2 else BRASS,10)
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
		var saved:=blocks
		blocks=Voxels.new()
		tube(Transform3D(Basis(Vector3.RIGHT,1.571),Vector3.ZERO),.623,.134,.077,LEMON,20)
		tube(Transform3D(Basis(Vector3.BACK,.334),Vector3.ZERO),.756,.109,.091,GOLD,20)
		disk(Vector3.ZERO,.256,.327,SKY,8)
		blocks.glow=1.3
		blocks.box(Vector3(.0,.0,.718),Vector3.ONE*.239,FOAM,Basis(Vector3.BACK,.79))
		_sights.append(blocks.attach(root,"Gimbal repeater",material))
		_sights[-1].position=centre
		blocks=saved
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
	# The eagle follows the outer plank all the way to the spur. Split
	# flight feathers sweep back, away from the slings and the gun ports.
	for j in 2:
		var frame:=framing(Vector3(-14.496,-.851,7.293) if j==0 else Vector3(13.839,-.867,6.779),-1.177 if j==0 else 1.086,1.158 if j==0 else .978)
		blocks.frame=frame
		blocks.put(.0,-.227,-.519,.423,.632,2.351,BRASS)
		for n in 10:
			var u:=n/9.
			var breadth:=.611-.371*u
			var p:=Vector3(.0,-1.2+u*1.801,.777*sin(u*1.411))
			blocks.box(p,Vector3(breadth,.31,.47),GOLDEN)
			blocks.box(p+Vector3.BACK*.206,Vector3(breadth*.813,.204,.126),LEMON)
		for s:float in [-1.,1.]:
			for n in 7:
				var u:=n/6.
				var tip:=Vector3((1.161+.963*u)*s,-.619+1.393*u,-.269-u*1.026)
				var start:=Vector3(.166*s,.076+.264*u,.564)
				var bend:=start.lerp(tip,.46)+Vector3(.304*s,.283,.241)
				var shade:=WING.lerp(CREAM,(6.-n)*.072)
				blocks.beam(start,bend,.26,.243,shade)
				blocks.beam(bend,tip,.191,.174,shade)
				blocks.beam(bend+Vector3.UP*.077,tip+Vector3.UP*.077,.076,.081,LEMON)
				filigree.frame=frame
				filigree.beam(start+Vector3.BACK*.117,bend+Vector3.BACK*.111,.051,.057,GOLD)
		for n in 6:
			var fall:=n/5.
			var w:=.556*sqrt(1.-.73*fall*fall)
			blocks.put(.0,.716-.136*fall,.391+.143*n,w,.538-.223*fall,.184,WING.lerp(CREAM,.32*fall))
			if n==2:
				for s:float in [-1.,1.]:
					blocks.put(.276*s,.777,.773,.084,.144,.179,DEEP,Basis(Vector3.RIGHT,-.186))
					blocks.put(.319*s,.794,.804,.033,.054,.046,LAMP)
					blocks.put(.272*s,.869,.698,.109,.098,.421,LEMON,Basis(Vector3.RIGHT,.183))
		for k in 5:
			blocks.put(.0,.615-.021*k*k,1.135+.067*k,.356-.059*k,.159,.211,GOLD if k<3 else LEMON)
		blocks.put(.0,.448,1.194,.237,.103,.342,AMBER)
	blocks.frame=Transform3D.IDENTITY
	filigree.frame=Transform3D.IDENTITY
