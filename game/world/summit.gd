extends "res://world/atelier.gd"
## The opposing mountains: a windswept pine, a shrine for the white stag
## and the daybreak procession in the cloud sea.
const LACQUER := Color("a82519")
const PAINT := Color("dd3120")
const DEEP := Color("5d1920")
const JADE := Color("17616a")
const COPPER := Color("d48c30")
const DARK_TILE := Color("133949")
const ROOF := [Color("19576a"), Color("154655"), Color("20626d"), Color("1c5362"), Color("255a68")]
const GRANITE := Color("aa8574")
const MARBLE := Color("e7c8ab")
const HART:=Vector3(1.614,-1.477,10.736)
const PINE_COURT:=Vector3(17.176,1.357,.643)
const DAWN:=Color("ffda74")
const PEACH:=Color("fff5de")
const NEPHRITE:=Color("94eeda")
const SHALE:=Color("60475a")
const FOREST:=Color("0c4850")
const BUD:=Color("c2d263")
var _buck:Node3D
var _neck:Node3D
var _antlers:Node3D
var _tail_fans:Array[Node3D]=[]
var _sculpt:=Faces.new()
var _white:ShaderMaterial
var _cirrus:ShaderMaterial
var _procession:Node3D
var _wings:Array[Node3D]=[]
var _tumbling:Node3D

func _mountains()->void:
	_white=ShaderMaterial.new()
	_white.shader=preload("res://world/pearl.gdshader")
	_cirrus=ShaderMaterial.new()
	_cirrus.shader=preload("res://world/red_cliffs.gdshader")
	_court(PINE_COURT,2.271)
	_court(HART,1.897)
	_lone_pine()
	_white_hart()
	_ravine()
	_flight()

func _court(p:Vector3,r:float)->void:
	blocks.frame=framing(p,.0)
	for i in 36:
		var a:=i*2.3917
		var k:=sqrt(i/36.)
		var q:=Vector3(cos(a)*k*r,-.349-.29*k+.269*sin(i),sin(a)*k*r)
		blocks.box(q-Vector3.UP*4.726,Vector3(.853,9.67,.893),SHALE.lerp(GRANITE,.39+.39*cos(3.213*i)))
		blocks.box(q-Vector3.UP*.301,Vector3(.941,.516,.927),COPPER)
	disk(Vector3.DOWN*.253,r,.367,SHALE,24)
	disk(Vector3.DOWN*.081,r+.097,.15,MARBLE,24)
	disk(Vector3.DOWN*.019,r*.671,.051,GRANITE,24)
	for i in 24:
		var axis:=Basis(Vector3.UP,i*PI/12)
		blocks.frame=Transform3D(axis,p)
		blocks.put(.0,-.127,r-.189,.261*r,.246,.491,MARBLE if i%2 else GRANITE)
		blocks.put(.0,.014,r*.691,.181*r,.047,.069,COPPER)
		if i<=3 or i>=21 or i in [11,12,13] or (p==PINE_COURT and i in [17,18,19]):continue
		blocks.put(.0,.187,r,.133,.457,.131,MARBLE)
		blocks.put(.0,.416,r,.217,.082,.217,DEEP)
		blocks.put(.0,.479,r,.127,.126,.127,COPPER,Basis(Vector3.UP,.78))
		blocks.put(.0,.247,r,.269*r,.107,.144,MARBLE)
		if i%4==0:lantern(Vector3(.0,.692,r),.881)
	blocks.frame=Transform3D.IDENTITY

func _lone_pine()->void:
	blocks.frame=framing(PINE_COURT,.0)
	for i in 23:
		var axis:=Basis(Vector3.UP,i*2.398)
		var d:=sqrt(i/23.)
		var edge:=axis*Vector3(.0,.0,d*1.273)
		var h:=.791-.529*d+.139*cos(i)
		blocks.box(edge+Vector3.UP*h*.493,Vector3(.466,h,.531),GRANITE if i%3 else SHALE,axis)
		blocks.box(edge+Vector3.UP*h,Vector3(.364,.083,.534),FOREST.lerp(BUD,.213+.173*sin(i)),axis)
		blocks.detail().box(edge+Vector3.UP*h+Vector3(.094,.049,.143),Vector3(.211,.099,.117),BRASS,axis)
	for i in 9:
		var rot:=Basis(Vector3.UP,TAU*i/9.)
		var tip:=rot*Vector3(.0,.216,1.271)
		var bend:=rot*Vector3(.147,.631,.56)
		blocks.beam(Vector3.UP*.866,bend,.176,.229,BARK)
		blocks.beam(bend,tip,.107,.137,WOOD)
		blocks.beam(tip,tip+rot*Vector3(.181,-.217,.133),.079,.086,BARK)
	var trunk:=[Vector3(.0,.441,.0),Vector3(-.067,1.097,-.07),Vector3(.527,1.648,.046),
		Vector3(.744,2.021,.14),Vector3(.611,2.361,.0),Vector3(-.161,2.581,-.016),
		Vector3(-.351,2.851,.076),Vector3(.264,3.209,-.087),Vector3(.117,3.793,-.179)]
	for i in range(1,trunk.size()):
		var a:Vector3=trunk[i-1]
		var b:Vector3=trunk[i]
		var w:=.438-.036*i
		blocks.beam(a,b,w,w,BARK)
		blocks.box(a,Vector3.ONE*w*1.09,WOOD,Basis(Vector3.UP,i*.487))
		for j in 5:
			var c:=Basis(Vector3.UP,j*TAU/5.)*Vector3(.0,.0,w*.396)
			blocks.beam(a+c,b+c*.841,w*.27,w*.31,WOOD.lightened(.104) if j%2 else BARK)
	for fan:Vector4 in [Vector4(-2.04,2.218,.19,.863),Vector4(-1.381,2.578,-.267,.811),
			Vector4(-.913,2.311,.264,.658),Vector4(1.797,2.947,.198,.973),Vector4(1.531,2.503,.981,.616),
			Vector4(.542,3.471,.039,.828),Vector4(-.241,3.964,-.371,1.104),Vector4(-1.211,3.683,.053,.674)]:
		var centre:=Vector3(fan.x,fan.y,fan.z)
		var joint:Vector3=trunk[2 if fan.y<2.7 else (4 if fan.y<3.1 else 6)]
		var elbow:=joint.lerp(centre,.62)-Vector3.UP*.336
		blocks.beam(joint,elbow,.178,.189,BARK)
		blocks.beam(elbow,centre,.094,.119,WOOD)
		for j in 5:
			var top:=centre+Vector3(fan.w*.557*sin(2.313*j),.091*cos(j),fan.w*.394*cos(2.118*j))
			blocks.beam(elbow,top,.047,.069,BARK)
		for j in 41:
			var a:=j*2.391
			var r:=sqrt(j/41.)
			var y:=.26*(1.-r)+.08*sin(7.366*j)
			var p:=centre+Vector3(cos(a)*r*1.243,y,sin(a)*.816*r)*fan.w
			blocks.sway=.031+.054*r
			blocks.box(p,Vector3(.397,.216,.281)*fan.w,FOREST.lerp(Color("2d673a"),.523+.439*sin(1.97*j)))
			var tier:=Color("54913a").lerp(BUD,.477+.363*cos(1.217*j))
			blocks.box(p+Vector3.UP*.103,Vector3(.231,.129,.201)*fan.w,tier)
			blocks.detail().box(p+Vector3(.091,.169,.119),Vector3(.106,.079,.123),tier.lightened(.153))
		blocks.sway=.0
	blocks.frame=Transform3D.IDENTITY

# Elliptic sections perpendicular to the centre line keep the shoulder
# rounded while tapering each pastern and antler to a sharp end.
func _bone(a:Vector3,b:Vector3,r:Vector2,q:Vector2,col:Color,tip:Color)->void:
	var axis:=(b-a).normalized()
	var right:=axis.cross(Vector3.UP if absf(axis.y)<.933 else Vector3.RIGHT).normalized()
	var up:=right.cross(axis)
	for j in 8:
		var v0:=j*PI*.25
		var v1:=(j+1)*PI*.25
		var p:=a+right*r.x*cos(v0)+up*r.y*sin(v0)
		var k:=a+right*r.x*cos(v1)+up*r.y*sin(v1)
		var s:=b+right*q.x*cos(v0)+up*q.y*sin(v0)
		var t:=b+right*q.x*cos(v1)+up*q.y*sin(v1)
		var shade:=col.lerp(tip,.53+.45*sin(v0))
		_sculpt.quad(p,s,t,k,shade)
		_sculpt.triangle(b,t,s,tip)
		_sculpt.triangle(a,p,k,col)

func _limb(a:Vector3,b:Vector3,r:float,q:float,col:=PEACH)->void:
	_bone(a,b,Vector2(r,r),Vector2(q,q),col,NEPHRITE if r<.1 else PEACH)

func _surface(host:Node3D,label:String)->void:
	_sculpt.attach(host,label,_white)
	_sculpt=Faces.new()

func _white_hart()->void:
	var prev:=blocks
	blocks=Voxels.new()
	var hip:=Vector3(.467,.969,.0)
	var shoulder:=Vector3(-.357,1.081,.0)
	_bone(hip,shoulder,Vector2(.247,.331),Vector2(.317,.414),PEACH,Color("e8fafa"))
	_bone(hip,Vector3(.733,1.041,.0),Vector2(.247,.331),Vector2(.106,.147),PEACH,PEACH)
	for s:float in [-1.,1.]:
		var haunch:=hip+Vector3(.0,.0,.153*s)
		var knee:=haunch+Vector3(-.117,-.313,.023*s)
		var heel:=Vector3(.702+.117*s,.399,.203*s)
		var ankle:=Vector3(.613+.187*s,.092,.211*s)
		_limb(haunch,knee,.154,.106)
		_limb(knee,heel,.112,.061)
		_limb(heel,ankle,.068,.037)
		_limb(shoulder+Vector3(.0,.0,.154*s),Vector3(-.489,.527,.171*s),.139,.067)
		_limb(Vector3(-.489,.527,.171*s),Vector3(-.489+.097*s,.116,.184*s),.068,.039)
		for foot:Vector3 in [ankle,Vector3(-.489+.097*s,.089,.184*s)]:
			blocks.box(foot-Vector3(.017,.04,.0),Vector3(.167,.097,.129),DAWN)
		for j in 5:
			var p:=Vector3(-.239+.149*j,1.174+.046*sin(j*1.23),s*(.294-.019*j))
			blocks.box(p,Vector3(.059,.061,.039),DAWN,Basis(Vector3.BACK,.787))
	_buck=blocks.attach(root,"Stag on the causeway",material)
	_buck.transform=framing(HART,.394,1.116)
	_surface(_buck,"Winter coat")
	blocks=Voxels.new()
	_limb(Vector3.ZERO,Vector3(-.171,.527,.0),.242,.147)
	_limb(Vector3(-.171,.517,.0),Vector3(-.194,.734,.0),.156,.121)
	for i in 3:
		blocks.put(-.099,.127+.064*i,.0,.423,.047,.399,DAWN if i%2 else JADE,Basis(Vector3.BACK,.37))
	blocks.put(-.297,.114,.0,.107,.137,.106,GOLD,Basis(Vector3.BACK,.733))
	_neck=blocks.attach(_buck,"Bowing neck",material)
	_neck.position=shoulder
	_surface(_neck,"Bowed neck")
	blocks=Voxels.new()
	_bone(Vector3(.0,.0,.0),Vector3(-.227,.0,.0),Vector2(.126,.191),Vector2(.151,.169),PEACH,PEACH)
	_bone(Vector3(-.227,.0,.0),Vector3(-.491,-.081,.0),Vector2(.15,.167),Vector2(.097,.071),PEACH,PEACH)
	blocks.put(-.491,-.063,.0,.072,.071,.126,JADE)
	for s:float in [-1.,1.]:
		var d:=Vector3(1.,1.,s)
		blocks.put(-.216,.023,.147*s,.061,.043,.026,DEEP)
		_limb(d*Vector3(.013,.061,.114),d*Vector3(.253,.306,.391),.091,.019)
		var a:=d*Vector3(-.048,.084,.061)
		for i in 6:
			var f:=(i+1.)/6.
			var b:=d*Vector3(-.084+.539*f*f,.084+.901*f,.094+.479*sin(f*2.21))
			var w:=.069-f*.044
			_limb(a,b,w,.917*w,DAWN)
			if i in [0,2,3,4]:
				var c:=b+d*Vector3(-.119-.053*f,.176,.067)
				_limb(b,c,w*.786,w*.484,DAWN)
				_limb(c,c+d*Vector3(.047,.141,.057),w*.534,.009)
			a=b
	_antlers=blocks.attach(_neck,"Branching crown",material)
	_antlers.position=Vector3(-.194,.721,.0)
	_surface(_antlers,"Antlers and ears")
	for s:float in [-1.,1.]:
		var streamer:=Node3D.new()
		_buck.add_child(streamer)
		streamer.position=Vector3(.619,1.044,.057*s)
		var a:=Vector3.ZERO
		for i in 13:
			var f:=(i+1.)/13.
			var b:=Vector3(f*.944,.547*f+.246*sin(f*6.741),s*(.179*f+.064*cos(f*8.73)))
			_limb(a,b,.083-.045*f,.083-.067*f,NEPHRITE)
			a=b
		_surface(streamer,"Twin tails")
		_tail_fans.append(streamer)
	blocks=prev
	_sculpt=null
	accent(HART+Vector3(.0,.641,.0),1.42,3.71,NEPHRITE,1)

func _ravine()->void:
	# Two cool waterfalls feed the clouds below the footprint. Horizontal
	# lips and the downward sheets share a direction on the same material.
	var foam:=Voxels.new()
	for outfall:Vector4 in [Vector4(-12.79,-1.296,8.127,.86),Vector4(5.164,-.736,7.747,.679),
			Vector4(16.991,.986,2.731,.575),Vector4(-17.,.213,-2.54,.54)]:
		var source:=Vector3(outfall.x,outfall.y,outfall.z)
		for i in 13:
			var u:=(i-6.)/12.
			var a:=source+Vector3(u*outfall.w,.0,.009*cos(i))
			var b:=a+Vector3(.0,-.047,.361)
			var c:=b+Vector3(.0,-.327,.117)
			foam.gradient=fposmod(i*.738,1.)
			foam.beam(a,b,.107,.134,NEPHRITE)
			foam.beam(b,c,.113,.137,NEPHRITE)
			foam.beam(c,c+Vector3(.0,-8.361,.127*sin(i)),.107,.117,PEACH)
			for j in 2:
				foam.sway=-1.-fposmod(2.733*i+.471*j,1.)
				foam.box(c+Vector3(.016,.017*j,.166),Vector3(.081,.143,.093),PEACH)
			foam.sway=.0
		for s:float in [-1.,1.]:
			for j in 9:
				var p:=source+Vector3((outfall.w*.627+.129*j)*s,.431*cos(1.147*j)-.327*j,.357*sin(j*1.437))
				blocks.box(p-Vector3.UP*4.213,Vector3(.391,8.411,.671),GRANITE.lerp(SHALE,j*.09))
				blocks.box(p,Vector3(.397,.211,.728),OAK)
				if j%3:
					blocks.sway=.043
					blocks.box(p+Vector3.UP*.161,Vector3(.441,.334,.613),PAINT if j%2 else COPPER)
					blocks.sway=.0
	_tumbling=foam.attach(root,"Hanging springs",_cirrus,false)
	_tumbling.extra_cull_margin=4.1
	# The distant granite spires narrow toward their peaks and carry red
	# maples. The farthest formations leave a window on the rising sun.
	for bank:Vector4 in [
			Vector4(-17.634,.06,-11.917,1.618),Vector4(-14.577,-3.513,-14.16,1.36),
			Vector4(-5.74,.318,-13.61,1.421),Vector4(-3.44,-1.081,-12.74,.994),
			Vector4(3.08,-2.483,-12.81,.926),Vector4(4.36,-4.91,-17.314,.791),
			Vector4(17.58,-.354,-10.357,1.39),Vector4(18.23,-1.471,-6.24,1.057),
			Vector4(14.298,-3.632,9.631,1.33),Vector4(-15.473,-3.38,11.287,.891),
			Vector4(10.09,-4.681,12.2,.934),Vector4(8.1,-5.61,6.937,.58)]:
		var frame:=framing(Vector3(bank.x,bank.y,bank.z),bank.z,bank.w)
		blocks.frame=frame
		for i in 53:
			var r:=sqrt(i/53.)*1.491
			var a:=i*2.39996
			var top:=Vector3(r*cos(a),2.067-r*2.118+.281*sin(i*2.93),r*sin(a))
			var w:=.511+.13*sin(1.317*i)
			var rock:=GRANITE.lerp(SHALE,.519+.393*cos(i*1.43))
			blocks.box(top-Vector3.UP*6.17,Vector3(w,12.32,.536),rock)
			blocks.box(top,Vector3(w+.031,.082,.553),MARBLE.darkened(.241))
			blocks.detail().box(top+Vector3(.113,-.613,.246),Vector3(.137,1.118,.169),rock.lightened(.077))
			if i%11==0:
				var branch:=Vector3(.133*sin(i),.416,.137*cos(i))
				blocks.beam(top,top+branch,.081,.074,BARK)
				for j in 4:
					var mid:=top+branch+Vector3(.281*cos(j*2.4+i),-.213+.117*j,.229*sin(j*2.4+i))
					blocks.beam(top+branch*.631,mid,.057,.063,BARK)
					blocks.sway=.041
					blocks.box(mid,Vector3(.493,.136,.437),DEEP)
					blocks.box(mid+Vector3(.0,.092,.0),Vector3(.364,.128,.293),LACQUER.lerp(PAINT,.417+.406*sin(i*.74+j)))
					blocks.detail().box(mid+Vector3(.063,.149,.0),Vector3(.221,.067,.131),OAK if j==0 else PAINT)
					blocks.sway=.0
	blocks.frame=Transform3D.IDENTITY

func _flight()->void:
	# A silk kite runs between the wind gates. The hinged vanes take turns
	# catching lift and the tails stream out behind the wooden spar.
	var body:=Voxels.new()
	body.put(.0,.0,.0,1.234,.183,.237,LACQUER)
	body.put(.477,.087,.0,.516,.18,.261,DAWN)
	body.put(.661,.23,.0,.267,.207,.179,PAINT)
	body.put(.824,.173,.0,.239,.073,.146,GOLD)
	for s:float in [-1.,1.]:
		body.put(.729,.241,.108*s,.062,.061,.063,DEEP)
		for j in 23:
			var f:=j/22.
			body.sway=-1.-f
			body.put(-.439-2.14*f,-.327*f+.211*cos(f*7.11),s*(.097+.577*f),.163,.067,.147,PAINT if j%4 else DAWN)
		body.sway=.0
	_procession=body.attach(root,"Vermilion wind kite",material,false)
	for s:float in [-1.,1.]:
		var vane:=Voxels.new()
		for i in 11:
			var u:=(i+.5)/11.
			var reach:=.737+sin(u*1.671)*.62
			var end:=Vector3(-.664*u+.143,.117*sin(3.119*u),s*1.384*u)
			vane.beam(Vector3(-u*.593,.0,.021*s),end,.171,.074,LACQUER)
			vane.beam(end+Vector3(.171,.0,.0),end+Vector3(-reach*.489,.041,-.053*s),.127,.064,PAINT)
			vane.beam(end+Vector3(.211,.026,.0),end+Vector3(.13,.036,.0),.126,.083,DAWN)
		_wings.append(vane.attach(_procession,"Silk vanes",material,false))

func _breeze(t:float)->void:
	_white.set_shader_parameter("moment",t)
	_cirrus.set_shader_parameter("moment",t)
	var dip:=smoothstep(.281,.996,cos(.577*t))
	_neck.rotation.z=.137*sin(1.53*t)+.71*dip
	_antlers.rotation=Vector3(-.063+.11*sin(1.71*t),-.324+.521*sin(.873*t),-.017+.16*cos(t*1.627)+.137*dip)
	for i in _tail_fans.size():
		_tail_fans[i].rotation=Vector3(.211*sin(t*2.031+i),.411*cos(t*1.117-i*.761),.271*sin(t*1.273+i))
	var a:=.131*t-1.317
	var centre:=Vector3(2.163+5.919*sin(a),2.181+.674*cos(t*.743),-10.46-.714*cos(a))
	var heading:=atan2(-.714*sin(a),5.919*cos(a))
	_procession.transform=framing(centre,heading,.694)
	_procession.rotate_object_local(Vector3.RIGHT,.286*cos(.643*t))
	for i in _wings.size():
		_wings[i].rotation.x=(2.*i-1.)*(.163+.414*sin(2.916*t+i*.133))

func set_quality(q:int)->void:
	super.set_quality(q)
	_tumbling.visible=q>0
	_procession.visible=q>0
