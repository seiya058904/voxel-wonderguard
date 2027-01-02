extends "res://world/frontier.gd"
## Shared fittings for the four postal routes. The fins and the courier's
## head are kept in their own material, away from the playable terrace.
const LEMON := Color("ffcf55")
const CREAM := Color("eebb77")
const SKY := Color("38b5ed")
const SEA := Color("2459b6")
const NAVY := Color("202759")
const DEEP := Color("141532")
const FOAM := Color("fff3da")
const PAPAYA := Color("ffa842")
const CORAL := Color("ff394e")
const SCARLET := Color("ab163c")
const CLOUD := Color("d6eafd")
const CANVAS := Color("fff1ca")
const HAZEL := Color("964328")
const WING := Color("f6fbff")
const BRIGHT := Color("ffea96")
const AMBER := Color("e1842b")
const INDIGO := Color("29297a")
const DAWN := Color("feaaac")
const COAT := preload("res://world/starwhale.gdshader")
# x, dorsal height, half breadth, belly depth. The upper surface drops
# away under the two gaps in the terrain, revealing a starry mantle there.
const STATIONS := [
	Vector4(-17.4,-1.7,.81,3.36),Vector4(-16.,-1.35,2.84,3.97),
	Vector4(-13.5,-.74,5.21,4.46),Vector4(-10.,-.72,6.37,4.92),
	Vector4(-6.41,-.75,6.95,5.31),Vector4(-2.5,-.67,7.34,5.97),
	Vector4(2.,-.64,7.95,6.77),Vector4(6.,-.62,8.26,7.38),
	Vector4(9.63,-.63,8.01,7.66),Vector4(12.3,-.58,7.39,7.58),
	Vector4(14.37,-.42,6.54,7.2),Vector4(16.1,-.19,5.44,6.7),
	Vector4(17.42,-.29,4.25,6.12),Vector4(18.36,-.68,3.14,5.32),
	Vector4(19.04,-1.29,1.93,4.51),Vector4(19.39,-1.98,.74,3.81),
]
var hull := Voxels.new()
var shoals: Array[Node3D]=[]
var boats: Array[Node3D] = []
var dispatch: Node3D
var satchel_wings: Array[Node3D] = []

func _border(p: Vector3,n: Vector3,tint: Color,road2: float) -> void:
	_meadow_lip(p,n,tint,road2)
	var city:=layout.map_id==Layout.WHALE_CITY
	var q:=p+n*.128
	var bracket:=.78+smoothstep(9.,15.,absf(p.x))*1.38
	var sill:=Color("384178").lerp(Color("665486"),rng.randf()*.68)
	blocks.box(q-Vector3.UP*(bracket*.5+.35),Vector3(.514,bracket,.521),NAVY)
	blocks.box(q-Vector3.UP*.446,Vector3(.563,.184,.559),sill)
	blocks.box(q-Vector3.UP*.312,Vector3(.618,.114,.619),LEMON)
	if road2<1.82:return
	var meadow:=.54+.241*cos(1.376*p.x)+.231*sin(1.727*p.z)
	var select:=rng.randf()
	if meadow>.59 or city:
		var height:=.123+.091*meadow
		blocks.box(q+Vector3.UP*.053,Vector3(.519,height,.522),sill if city else Color("c77047"))
		blocks.box(q+Vector3.UP*height,Vector3(.553,.097,.529),CREAM)
		if select<.058:
			lantern(q+Vector3.UP*(height+.051),.932)
			return
		if select>.426:
			var bud:=SCARLET.lerp(DAWN,rng.randf())
			for j in 5:
				var where:=q+Vector3(.198*cos(j*2.39),height+.19-.028*j,.19*sin(j*2.39))
				blocks.box(where,Vector3(.179,.229,.159),Color("347155").lerp(tint,rng.randf()))
				blocks.box(where+Vector3.UP*.094,Vector3(.186,.147,.143),bud.lerp(FOAM,rng.randf()*.77))
			return
	if not city and select<.38:
		var shade:=Color("ff6780").lerp(Color("ffb544"),rng.randf())
		_coral(q+n*.279,(.427+.694*rng.randf())*(.498+.502*smoothstep(1.92,4.97,road2)),shade)
	elif select<.53:
		# A sliver of the tide under a broken stone coping.
		blocks.box(q+Vector3.UP*.104,Vector3(.538,.121,.516),Color("23a2c7"))
		blocks.box(q+Vector3.UP*.171,Vector3(.317,.023,.221),Color("78e7eb"))
		blocks.box(q+n*.248+Vector3.UP*.139,Vector3(.211,.204,.178),PALE)

func _postbox(base: Vector3,size: float,yaw: float) -> void:
	blocks.frame = framing(base,yaw,size)
	disk(Vector3.UP*.106,.414,.196,NAVY,8)
	disk(Vector3.UP*.214,.34,.084,GOLD,8)
	blocks.put(0,.432,0,.216,.461,.256,HAZEL)
	blocks.put(0,.904,0,.674,.781,.548,CORAL)
	blocks.put(0,1.171,0,.772,.131,.662,SCARLET)
	blocks.put(0,1.297,0,.581,.143,.589,CORAL)
	blocks.put(0,1.043,.286,.483,.082,.041,DEEP)
	blocks.put(0,1.099,.324,.522,.043,.101,GOLD)
	_letter(Vector3(0,.782,.293),.313,false)
	blocks.put(.371,1.263,0,.064,.517,.091,HAZEL)
	blocks.put(.46,1.479,0,.212,.156,.069,LEMON)
	blocks.frame = Transform3D.IDENTITY

func _shipping() -> void:
	# A letter leaves the roof sign, flutters beside the whale and slips
	# into its satchel. The hinge blocks are parented to the envelope.
	var saved := blocks
	blocks = Voxels.new()
	_letter(Vector3.ZERO,.691,false)
	dispatch = blocks.attach(root,"Flying dispatch",material,false)
	for s:float in [-1.,1.]:
		var wing := Voxels.new()
		for i in 4:
			wing.put((.136+i*.118)*s,.193-i*.096,0,.647-i*.163,.123,.064,WING)
			wing.put((.409+i*.035)*s,.181-i*.096,0,.071,.121,.071,LEMON if i==0 else CLOUD)
		var joint := wing.attach(dispatch,"Winged envelope",material,false)
		joint.position = Vector3(.417*s,0,0)
		satchel_wings.append(joint)
	blocks = saved

func _grass() -> void:
	for j in 611:
		var ix := rng.randi_range(-29,29)
		var iz := rng.randi_range(-15,15)
		if layout.tile(ix,iz)!=0. or layout.road2_at(ix,iz)<1.11: continue
		var centre := Layout.centre(ix,iz)
		var hue := Color("47945d").lerp(Color("b3d556"),rng.randf())
		for k in range(-2,3):
			var q := Vector3(centre.x+.083*k,.064,centre.y+.068*sin(k*1.41))
			filigree.box(q,Vector3(.06,.106,.051),hue,Basis(Vector3.BACK,-k*.28))
			if k%2==0 and j%4==0: filigree.box(q+Vector3.UP*.067,Vector3(.087,.059,.077),WING)

func _letter(at: Vector3,scale: float,winged: bool) -> void:
	var prev := blocks.frame
	blocks.frame = prev*framing(at,0,scale)
	blocks.put(0,0,0,1.279,.781,.137,FOAM)
	blocks.put(0,-.392,0,1.284,.063,.161,CREAM)
	for s: float in [-1.,1.]:
		blocks.beam(Vector3(s*.598,.343,.077),Vector3(0,-.061,.077),.096,.087,CORAL)
		blocks.beam(Vector3(s*.602,-.327,.086),Vector3(s*.181,.036,.086),.036,.057,CREAM)
		if winged:
			for j in 3:
				var rot := Basis(Vector3.BACK,s*(.12+.16*j))
				blocks.put(s*(.819+.055*j),.016+j*.176,0,.564+j*.093,.191,.136,WING,rot)
				blocks.put(s*(1.023+.119*j),.071+j*.231,0,.129,.173,.143,CLOUD,rot)
	blocks.put(0,-.049,.162,.164,.171,.084,GOLD,Basis(Vector3.BACK,.785))
	blocks.frame = prev

func _horizon(style:int=0) -> void:
	var sky:=ShaderMaterial.new()
	sky.shader=preload("res://world/tidal_sky.gdshader")
	sky.set_shader_parameter("style",style)
	sky.render_priority=110
	_flows.append(sky)
	var screen:=MeshInstance3D.new()
	screen.mesh=QuadMesh.new()
	screen.material_override=sky
	screen.extra_cull_margin=128.
	screen.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.name="Spiral tide"
	root.add_child(screen)

func _pennant(at:Vector3,scale:float)->void:
	var saved:=blocks.frame
	blocks.frame=saved*framing(at,0.,scale)
	blocks.put(0,.52,0,.088,1.22,.088,BRASS)
	blocks.put(0,1.14,0,.171,.173,.169,LEMON,Basis(Vector3.BACK,.76))
	for j in 9:
		var x:=.064+j*.147
		var shift:=.067*sin(j*.83)
		var z:=.114*sin(j*.73)
		blocks.sway=.019*j
		blocks.put(x,.807+shift,z,.151,.526-.046*j,.126,CORAL if j<6 else SCARLET)
		if j<6:blocks.put(x,.807+shift,z+.058,.151,.103,.049,CREAM)
	blocks.sway=0.
	blocks.frame=saved

func _wing(p:Vector3,side:float,scale:float)->void:
	var saved:=blocks.frame
	blocks.frame=saved*framing(p,0.,scale)
	for j in 5:
		var length:=1.22-.163*j
		var axis:=Basis(Vector3.BACK,side*(.64-.087*j))
		var start:=Vector3(side*.067,-.131*j+.15,0)
		var end:=start+axis*Vector3(side*length,0.,0)
		blocks.beam(start,end,.145,.216,GOLD)
		blocks.beam(start+Vector3.BACK*.056,end+Vector3.BACK*.072,.14,.127,WING)
		blocks.box(end,Vector3(.216,.172,.156),LEMON,axis)
	blocks.put(0,-.047,.137,.417,.496,.175,GOLD,Basis(Vector3.BACK,.79))
	blocks.frame=saved

func _arch(p:Vector3,yaw:float,scale:float,winged:bool)->void:
	var saved:=blocks.frame
	blocks.frame=framing(p,yaw,scale)
	for s:float in [-1.,1.]:
		blocks.put(s*1.146,.79,0,.493,1.58,.947,NAVY)
		blocks.put(s*1.127,.76,.457,.306,1.47,.154,HAZEL)
		blocks.put(s*.996,.792,.53,.072,1.462,.082,GOLD)
		blocks.put(s*1.147,.212,.047,.612,.321,1.115,BRASS)
		blocks.put(s*1.147,.409,.043,.617,.088,1.118,LEMON)
		blocks.put(s*1.147,1.29,.044,.654,.147,1.109,LEMON)
		blocks.put(s*1.147,1.473,.044,.711,.237,1.162,BRASS)
		lantern(Vector3(s*1.121,.921,.729),.842)
		if winged:_wing(Vector3(s*.69,2.319,.042),s,.939)
	for j in 14:
		var a:=PI*(float(j)+.5)/14.
		var direction:=Vector3(cos(a),sin(a),0.)
		var pivot:=Vector3(0.,1.47,0.)
		var axis:=Basis(Vector3.BACK,a)
		blocks.box(pivot+direction*1.211,Vector3(.457,.364,1.12),NAVY,axis)
		blocks.box(pivot+direction*1.008,Vector3(.094,.269,1.211),GOLD,axis)
		blocks.box(pivot+direction*1.442,Vector3(.148,.362,1.179),AMBER,axis)
		blocks.box(pivot+direction*1.437+Vector3.BACK*.546,Vector3(.081,.283,.116),LEMON,axis)
		blocks.box(pivot+direction*1.225+Vector3.BACK*.561,Vector3(.142,.138,.121),BRIGHT,axis)
	blocks.put(0,2.778,.529,.624,.568,.359,AMBER,Basis(Vector3.BACK,.782))
	blocks.put(0,2.795,.735,.273,.274,.124,SKY,Basis(Vector3.BACK,.782))
	if winged:_letter(Vector3(0,2.512,.636),.813,false)
	blocks.frame=saved

func _glass_dome(p:Vector3,scale:float,paint:Color)->void:
	var frame:=blocks.frame
	blocks.frame=frame*framing(p,.0,scale)
	disk(Vector3.ZERO,1.12,.31,NAVY)
	disk(Vector3.UP*.231,1.17,.148,GOLD)
	for i in 7:
		disk(Vector3.UP*(.313+.129*i),1.03*sqrt(1.-pow(i/7.12,2.)),.159,paint.lightened(.18*i/7.))
	for k in 10:
		var side:=Basis(Vector3.UP,TAU*k/10.)
		for j in 6:
			var a:float=(j+.5)*PI/12.
			var point:=side*Vector3(0.,.313+.967*sin(a),1.044*cos(a))
			blocks.box(point,Vector3(.092,.328,.119),LEMON,side*Basis(Vector3.RIGHT,-a))
		blocks.box(side*Vector3(0,.084,1.123),Vector3(.161,.171,.111),BRIGHT,side)
	disk(Vector3.UP*1.279,.33,.151,GOLD,8)
	blocks.put(0,1.463,0,.161,.389,.161,LEMON,Basis(Vector3.BACK,.13))
	blocks.frame=frame

func _window(p:Vector3,size:float)->void:
	var saved:=blocks.frame
	blocks.frame=saved*framing(p,0.,size)
	blocks.put(0,0,0,.751,.974,.113,DEEP)
	blocks.glow=1.35
	blocks.put(0,0,.068,.538,.769,.094,Color("ff942e"))
	blocks.glow=.0
	blocks.put(.015,0,.124,.061,.77,.073,GOLD)
	blocks.put(0,.089,.124,.538,.051,.073,HAZEL)
	blocks.put(0,-.459,.084,.816,.119,.221,GOLD)
	blocks.put(0,.476,.056,.824,.123,.147,LEMON)
	blocks.frame=saved

func _awning(p:Vector3,size:float)->void:
	var saved:=blocks.frame
	blocks.frame=saved*framing(p,0.,size)
	for j in 9:
		var x:float=(j-4)*.209
		var c:=CORAL if j%2==0 else FOAM
		blocks.put(x,.0,.344,.211,.097,.873,c,Basis(Vector3.RIGHT,.41))
		blocks.put(x,-.221,.731,.211,.194,.079,c)
		blocks.put(x,-.322,.731,.132,.108,.086,c)
	for s:float in [-1.,1.]:
		blocks.beam(Vector3(.9*s,-.31,.721),Vector3(.9*s,-.89,.0),.074,.072,GOLD)
	blocks.frame=saved

func _coral(p:Vector3,size:float,tone:Color)->void:
	var saved:=blocks.frame
	blocks.frame=framing(p,rng.randf_range(-.49,.49),size)
	for j in 6:
		var phi:=2.4*j
		var base:=Vector3(.152*cos(phi),.041,.114*sin(phi))
		var mid:=base*2.13+Vector3.UP*(.164+.046*j)
		var end:=Vector3(.47*cos(phi),.94-.108*j,.37*sin(phi))
		blocks.beam(base,mid,.134,.14,tone.darkened(.176))
		blocks.beam(mid,end,.099,.12,tone)
		blocks.box(end,Vector3.ONE*.113,tone.lightened(.61))
		var twig:=mid+Vector3(.23*cos(phi+.56),.17,.17*sin(phi+.56))
		filigree.frame=blocks.frame
		filigree.beam(mid,twig,.083,.074,tone.lightened(.211))
		filigree.box(twig+Vector3.UP*.089,Vector3(.071,.209,.071),tone.lightened(.43))
		filigree.box(base,Vector3(.193,.189,.172),Color("43857c"))
	filigree.frame=Transform3D.IDENTITY
	blocks.frame=saved

func _rig(p:Vector3,size:float,striped:bool)->void:
	var saved:=blocks.frame
	blocks.frame=saved*framing(p,0.,size)
	blocks.put(0,1.777,0,.128,3.68,.148,BARK)
	blocks.put(0,3.51,0,.251,.211,.222,GOLD)
	_pennant(Vector3(0.,3.41,0.),.851)
	for j in 2:
		var width:=1.23-.37*j
		var y:=3.339-1.124*(1-j)
		blocks.put(0,y,0,2.34*width,.106,.153,GOLD)
		for k in 11:
			var x:float=(k-5)*width/5.
			var c:=CANVAS
			if striped and (k in [0,3,4,5,6,7,10]):c=CORAL if j==0 else SCARLET
			for row in 4:
				var v:float=(row+.5)*.25
				var yy:=y-(1.24-.237*j)*v
				var z:=.12+.133*(1.-x*x/(width*width))+.198*sin(PI*v)
				blocks.put(x,yy,z,width*.211,.353-j*.054,.205,c,Basis(Vector3.RIGHT,-.434*cos(PI*v)))
		for s:float in [-1.,1.]:
			blocks.beam(Vector3(s*width*1.24,.0,0),Vector3(s*width,y,0),.043,.052,CREAM)
	_letter(Vector3(.0,1.571,.552),.707,striped)
	blocks.frame=saved

func _boat(size:float,red:bool)->void:
	var saved:=blocks
	blocks=Voxels.new()
	for j in range(-7,8):
		var u:=j/7.
		var x:=.321*j
		var y:=.36*u*u
		var beam:=.29+.72*sqrt(maxf(.0,1.-u*u))
		blocks.put(x,y,0,.326,.522,beam,NAVY)
		blocks.put(x,y+.292,0,.331,.128,beam+.057,GOLD)
		blocks.put(x,y-.301,0,.331,.167,beam*.83,HAZEL)
		if j%2==0:
			blocks.put(x,y,.47*beam,.153,.147,.121,LEMON)
	blocks.beam(Vector3(1.69,.443,0),Vector3(3.13,.953,0),.12,.13,LEMON)
	blocks.put(-1.32,.647,0.,.893,.611,.821,BRASS)
	_window(Vector3(-1.38,.763,.42),.51)
	blocks.put(-1.32,1.07,0.,1.011,.194,.964,SCARLET)
	_rig(Vector3(.267,.351,.0),.941,red)
	var ship:=blocks.attach(root,"Mail fleet",material,false)
	ship.scale=Vector3.ONE*size
	boats.append(ship)
	blocks=saved

func _fleet(t:float)->void:
	for j in boats.size():
		var vessel:=boats[j]
		var k:=.318*t+j*1.907
		var x:float=[1.24,7.93,13.31][j]+1.44*sin(k)
		var y:float=[1.71,1.41,1.04][j]+.461*cos(k*1.77)
		var z:float=[-12.73,-13.92,-15.27][j]+.74*sin(k*.817)
		vessel.position=Vector3(x,y,z)
		vessel.rotation=Vector3(.091*cos(k),-.21+.233*sin(k),.108*sin(1.29*k))

func _post_hall(origin:Vector3,yaw:float,scale:float,roof:Color)->void:
	var frame:=framing(origin,yaw,scale)
	blocks.frame=frame
	blocks.put(.0,.945,.0,4.321,2.054,3.154,NAVY)
	blocks.put(.0,.242,.0,4.594,.367,3.327,HAZEL)
	blocks.put(.0,.47,.0,4.649,.141,3.417,LEMON)
	blocks.put(.0,1.817,.0,4.533,.206,3.384,AMBER)
	blocks.put(.0,1.954,.0,4.702,.121,3.522,LEMON)
	for j in 17:
		var phi:float=(j+.5)*PI/17.
		var rot:=Basis(Vector3.BACK,phi)
		var point:=Vector3(2.094*cos(phi),1.927+1.924*sin(phi),.0)
		var x:=point.x
		blocks.put(x,(point.y+1.891)*.5,.0,.414,point.y-1.826,3.269,roof.darkened(.34))
		blocks.box(point,Vector3(.26,.443,3.572),roof.lightened(.066*(j%3)),rot)
		for k in 4:
			var z:float=(k-1.5)*1.164
			blocks.box(point+Vector3(.0,.071,z),Vector3(.311,.419,.143),LEMON if k%3==0 else BRASS,rot)
		blocks.box(point+Vector3.BACK*1.711,Vector3(.181,.151,.237),BRIGHT,rot)
		blocks.beam(Vector3(.0,1.947,1.743),point+Vector3.BACK*1.747,.073,.084,GOLD)
	blocks.glow=1.14
	for j in range(-5,6):
		var x:=j*.308
		var h:=sqrt(maxf(.0,2.773-x*x))
		blocks.put(x,1.942+h*.5,1.678,.298,h,.146,Color("f8963d"))
	blocks.glow=.0
	for s:float in [-1.,1.]:
		_window(Vector3(s*1.747,1.151,1.623),1.16)
		blocks.frame=frame*framing(Vector3(s*2.166,.0,.0),s*1.571)
		for j in range(-1,2):_window(Vector3(j*.927,1.126,.03),1.01)
		_awning(Vector3(.0,1.91,.0),1.31)
		blocks.frame=frame
		blocks.put(s*2.36,1.136,1.041,.701,2.184,.856,INDIGO)
		blocks.put(s*2.36,2.279,1.041,.892,.128,.952,LEMON)
		_glass_dome(Vector3(s*2.36,2.33,1.041),.44,SEA)
		_pennant(Vector3(s*2.36,2.967,1.041),.847)
	blocks.frame=Transform3D.IDENTITY

func _belvedere(base:Vector3,scale:float,roof:Color)->void:
	var frame:=framing(base,.03,scale)
	blocks.frame=frame
	disk(Vector3.UP*.112,.792,.236,NAVY,8)
	disk(Vector3.UP*.266,.838,.127,LEMON,8)
	disk(Vector3.UP*.911,.641,1.237,HAZEL,8)
	for j in 6:
		blocks.frame=frame*framing(Vector3.ZERO,j*TAU/6.)
		_window(Vector3(.0,.949,.608),.689)
	blocks.frame=frame
	_glass_dome(Vector3(.0,1.577,.0),.787,roof)
	blocks.frame=Transform3D.IDENTITY

func _section(x: float) -> Vector4:
	for i in range(1,STATIONS.size()):
		var p: Vector4=STATIONS[i]
		if x<=p.x:
			var a:Vector4=STATIONS[i-1]
			return a.lerp(p,clampf((x-a.x)/(p.x-a.x),0.,1.))
	return STATIONS[-1]

func _breadth(section: Vector4,y: float) -> float:
	var f:=clampf((section.y-y)/(section.w+section.y),.0,1.)
	if f<.36:
		var taper:=.23+.42*smoothstep(9.,18.,section.x)
		return section.z*(1.-taper*pow((.36-f)/.36,2.38))
	return section.z*sqrt(maxf(.008,1.-pow((f-.36)/.64,2.37)))

func _side(x: float,y: float,side: float,gap:=.11) -> Vector3:
	return Vector3(x,y,(_breadth(_section(x),y)+gap)*side)

func _lip(x:float) -> float:
	return -3.39-.17*cos(x*1.16)-.293*sin(x*.49)+.69*smoothstep(12.,18.9,x)

func _whale(city:=false) -> void:
	var mat:=ShaderMaterial.new()
	mat.shader=COAT
	mat.set_shader_parameter("postal",city)
	_flows.append(mat)
	hull.gradient=.125
	# Solid transverse chords close the silhouette with a single instance
	# per side pair, including under the deck where the island splits.
	for i in 161:
		var x:float=-17.29+.228*i
		var rib:=_section(x)
		var lip:=_lip(x)
		var pleat:=smoothstep(3.4,10.8,x)*(.5+.5*sin(x*12.3))
		var stripes:=ceili((rib.w+rib.y)/.196)
		var h:float=(rib.w+rib.y)/stripes
		for j in stripes:
			var y:=rib.y-(j+.5)*h
			var belly:=y<lip
			var fraction:=clampf((lip-y)/maxf(.01,rib.w+lip),0.,1.)
			var width:=snappedf(_breadth(rib,y),.068)+.009*sin(1.461*i+.83*j)
			var c:Color
			if belly:
				var edge:=.79 if lip-y<.16 else .0
				c=Color("a8acdb").lerp(Color("ffebe3"),.12+.68*fraction+.17*pleat+edge*.31)
				if x<9.:c=c.lerp(Color("344889"),.76*(1.-smoothstep(-3.,9.,x))*(1.-fraction))
				width+=.082*(.72+.28*fraction)*pleat
			else:
				var gleam:=sin(.71*x+y*.52)+.53*sin(y*3.4-.921*x)
				c=INDIGO.lerp(Color("2053b5"),.41+.319*gleam)
				c=c.lerp(DEEP,.29+.126*cos(y*4.21+x*.43))
				if city:c=c.lerp(Color("4f2877"),.241+.14*sin(x))
			hull.put(x,y,0,.236,h+.012,2.*width,c.lightened(rng.randf()*.048))
	for side:float in [-1.,1.]:
		_face(side,city)
		_chain(side,city)
		_flipper(side,false,city)
		if city:_flipper(side,true,city)
		_fluke(side,city)
	_crown()
	# Tail stock bends upward, leaving the bridge and landing clear.
	hull.sway=2.
	for j in 28:
		var u:=float(j)/27.
		var centre:=Vector3(-15.61-2.04*u,-2.61+2.395*u*u,0.)
		var frame:=Basis(Vector3.BACK,-atan(1.85*u))
		var depth:=1.298-.583*u
		for k in range(-4,5):
			var off:=k*.216*depth
			var taper:=sqrt(1.-pow(.219*k,2.))
			var span:float=(5.44-2.619*u)*taper
			hull.box(centre+frame*Vector3(0,off,0),Vector3(.467+.413*u,.251*depth,span),GOLD if j in [15,17] else (INDIGO if k>-3 else CLOUD),frame)
	hull.sway=0.
	var skin:=hull.attach(root,"Star courier",mat,false)
	skin.extra_cull_margin=1.92
	hull=null

func _face(s:float,city:bool) -> void:
	# A raised mouth line frames the folds of the lower jaw. The tip of
	# the muzzle wraps into the same line from both sides.
	var previous:=_side(8.,_lip(8.),s,.169)
	for j in range(1,57):
		var x:=8.+11.39*j/56.
		var y:=_lip(x)
		var next:=_side(x,y,s,.176)
		if j==56:next.z=0.
		hull.beam(previous,next,.243,.19,DEEP)
		var high:=Vector3(.0,.092,.039*s)
		hull.beam(previous+high,next+high,.116,.117,LEMON if city else Color("4259ab"))
		var down:=Vector3(.0,-.144,.037*s)
		hull.beam(previous+down,next+down,.226,.192,FOAM)
		previous=next
	# Folds sweep away from the jaw towards the breastbone, bending
	# around each section instead of projecting straight through the hull.
	for j in 29:
		var x:=5.361+j*.478
		var top:=_lip(x)-.267
		var start:=_side(x,top,s,.077)
		for k in range(1,11):
			var u:=k*.096
			var xx:=x-.53*u-.214*sin(PI*u)
			var y:=lerpf(top,-_section(xx).w,u)
			var p:=_side(xx,y,s,.079)
			var size:=(.153-.067*u)*smoothstep(4.76,8.431,x)
			hull.beam(start,p,size,size*1.161,Color("e4d0db").lerp(FOAM,.38+.62*u))
			start=p
	# Layered iris, luminous lower crescent and two highlights.
	var frame:=Transform3D(Basis(Vector3.UP,1.571-s*1.22)*Basis(Vector3.RIGHT,-.2),_side(12.34,-2.018,s,.246))
	hull.frame=frame
	for j in range(-6,7):
		var y:=.119*j
		var span:=1.074*sqrt(1.-pow(j/6.63,2.))
		hull.put(0,y,-.02,2.*span,.14,.329,INDIGO.lightened(.039))
		hull.put(0,y,.151,1.78*span,.133,.194,DEEP)
		if abs(j)>4:continue
		var iris:=.724*sqrt(1.-pow(j/4.54,2.))
		hull.glow=.43 if j<0 else .076
		hull.put(.067*s,y,.269,iris*2.,.134,.165,Color("59ffff").lerp(Color("0d3181"),.52+.129*j))
		hull.glow=0.
		if j>=-2 and j<4:
			var pupil:=.437*sqrt(1.-pow((j-.96)/3.41,2.))
			hull.put(.079*s,y,.357,pupil*2.,.134,.079,Color("050f26"))
	var lid:=Vector3(-1.174,-.122,.338)
	var rim:=Vector3(-1.113,-.151,.213)
	for j in 18:
		var u:=(j+1.)/18.
		var x:=-1.174+u*2.348
		var point:=Vector3(x,.667*sin(PI*u)-.072+.164*x*s,.332)
		var low:=Vector3(x,-.164-.556*sin(PI*u)+.157*x*s,.282)
		hull.beam(lid,point,.177,.138,Color("0b0e25"))
		var up:=Vector3(0,.194,.0)
		hull.beam(lid+up,point+up,.212,.251,Color("593496") if city else Color("3b529d"))
		hull.beam(lid+up*1.673,point+up*1.673,.111,.136,Color("aabaf2"))
		hull.beam(rim,low,.159,.139,CLOUD if city else FOAM)
		lid=point
		rim=low
	hull.glow=2.07
	hull.put(.33*s,.245,.481,.224,.228,.099,WING)
	hull.put(.439*s,.338,.492,.153,.157,.104,WING)
	hull.put(-.211*s,-.174,.471,.157,.147,.091,CLOUD)
	hull.put(.064*s,-.461,.411,.417,.09,.066,Color("86fff3"))
	if city:
		_star(Vector3(-.974*s,.649,.37),.629,Basis.IDENTITY)
		hull.put(-1.167*s,.514,.348,.671,.113,.187,LEMON,Basis(Vector3.BACK,-s*.448))
	hull.glow=0.
	hull.frame=Transform3D.IDENTITY
	# Gilded constellation on the brow.
	var start:=_side(13.39,-1.68,s,.22)
	for j in 8:
		var x:=13.39+j*.639
		var y:float=-1.68+.29*sin(1.93*j)+.336*j/7.
		var q:=_side(x,y,s,.269)
		hull.beam(start,q,.069,.086,LEMON)
		hull.box(q,Vector3.ONE*(.221 if j%3 else .33),GOLD,Basis(Vector3.BACK,.781))
		hull.glow=1.49
		hull.box(q+Vector3(.05,.047,.092*s),Vector3.ONE*.144,BRIGHT)
		hull.glow=0.
		start=q

func _chain(s:float,city:bool)->void:
	var prev:=_side(10.89,-1.13,s,.361)
	for j in (18 if city else 64):
		var x:=10.89-.391*j
		var y:float=-1.93+.77*cos(j*.4521)
		var where:=_side(x,y,s,.238)
		hull.beam(prev,where,.114,.109,LEMON)
		if j%7==0:
			hull.box(where,Vector3.ONE*.311,GOLD,Basis(Vector3.BACK,.785))
			if j%14==0 and j>0:
				var anchor:=where+Vector3(.01,-.162,.726*s)
				hull.beam(where,anchor,.147,.159,BRASS)
				_lantern(anchor,.914)
			else:
				_star(where,.752,Basis(Vector3.UP,0. if s>0. else PI))
		prev=where
	# Cartouche on the cheek with gold filigree and hanging red tassels.
	var at:=_side(9.88,-2.21,s,.23)
	_star(at,1.27,Basis.IDENTITY)
	var tip:=_side(10.81,-2.87,s,.386)
	hull.beam(at,tip,.147,.157,GOLD)
	hull.box(tip,Vector3.ONE*.371,LEMON,Basis(Vector3.BACK,.785))
	for j in range(-2,3):
		hull.box(tip+Vector3(j*.058,-.588,.038*s),Vector3(.082,.99,.102),CORAL if j%2 else SCARLET,Basis(Vector3.BACK,j*.067))
	hull.box(tip+Vector3(0,-.316,0),Vector3(.338,.133,.207),GOLD)
	var old:=_side(8.73,-2.63,s,.215)
	for j in 23:
		var a:=j*.312
		var r:float=1.12-.044*j
		var pt:=_side(8.26+r*sin(a),-1.987-r*.623*cos(a),s,.221)
		hull.beam(old,pt,.167,.143,LEMON)
		old=pt

func _lantern(centre:Vector3,size:float)->void:
	hull.frame=framing(centre,0.,size)
	hull.put(0,-.182,0,.072,.45,.071,BRASS)
	hull.put(0,-.38,0,.483,.12,.489,GOLD)
	hull.put(0,-1.012,0,.467,.131,.479,AMBER)
	for a:float in [-1.,1.]:
		for b:float in [-1.,1.]:
			hull.put(.183*a,-.689,.181*b,.053,.563,.052,HAZEL)
	hull.glow=2.45
	hull.put(0,-.693,0,.328,.53,.328,Color("ffb732"))
	hull.glow=0.
	hull.frame=Transform3D.IDENTITY

func _star(p:Vector3,diam:float,axis:Basis)->void:
	for j in range(-3,4):
		var h:float=diam*.5/[1.,2.72,5.03,9.21][abs(j)]
		hull.box(p+axis*Vector3(j*diam*.091,0,0),Vector3(.107*diam,h*2.,diam*.087),LEMON if j>=0 else GOLD,axis)
	hull.glow=1.73
	hull.box(p+axis*Vector3(0,0,diam*.048),Vector3.ONE*diam*.186,BRIGHT,axis*Basis(Vector3.BACK,.785))
	hull.glow=0.

# Each articulated foil has its own root, taper, camber and gold edging.
# Centre lines are in world space so the trailing edges can travel under
# the late afternoon light while the attachment remains inside the flank.
func _flipper(s:float,small:bool,city:bool)->void:
	var start:=Vector3(-3.99,-2.71,s*6.73) if small else Vector3(6.71,-2.61,s*7.29)
	var axis:=Vector3(-.724,.0,.69*s) if city else Vector3(-.879,.0,.476*s)
	var length:=6.617 if small else (11.261 if city else 17.471)
	var span:=1.158 if small else (2.583 if city else 2.938)
	hull.sway=1.
	_foil(start,axis,length,span,s)
	hull.sway=0.

func _fluke(s:float,city:bool)->void:
	hull.sway=2.
	var origin:=Vector3(-17.497,-.716,0.)
	var frame:=Basis(Vector3.UP,.319 if city else .481)*Basis(Vector3.RIGHT,-.441 if city else -.233)
	var old:=origin
	for j in 26:
		var u:=j/25.
		var height:=(5.161 if city else 5.477)*u
		if city:height+=.647*sin(PI*u)*s
		var breadth:=1.08*(1.-u)+1.163*sin(PI*u)+.115
		var x:=s*(.481+(3.029 if city else 2.734)*pow(u,1.24))
		var z:float=.123-.312*sin(PI*u)
		var center:=origin+frame*Vector3(x,height,z)
		var thick:=1.184-.876*u
		hull.box(center,Vector3(2.*breadth,.309 if city else .247,thick),INDIGO.lerp(SEA,.17+.44*u),frame)
		for dir:float in [-1.,1.]:
			if dir!=s and absf(x)<breadth:continue
			var pos:=center+frame*Vector3(breadth*dir,.0,0.)
			hull.box(pos,Vector3(.32,.334 if city else .273,thick+.15),LEMON,frame)
		var next:=center+frame*Vector3(.431*s*breadth,0,thick*.5+.068)
		if j>1:hull.beam(old,next,.083,.073,FOAM)
		if j in [8,14,20]:
			_star(center+frame*Vector3(-.19*s*breadth,.0,.5*thick+.073),.721,frame)
		old=next
	hull.sway=0.

func _foil(origin:Vector3,axis:Vector3,length:float,span:float,side:float)->void:
	var city:=layout.map_id==Layout.WHALE_CITY
	var count:=roundi(length/.218)
	var sweep:=axis.cross(Vector3.UP)
	var frame:=Basis(axis,Vector3.UP,sweep)
	var last:=origin
	for j in count:
		var u:=float(j)/float(count-1)
		var curl:=sin(u*PI)
		var lift:float=.28*curl+.62*u-.42*sin(u*1.66*PI)
		if side<0.:lift-=3.87*u

		var center:=origin+axis*length*u+Vector3.UP*lift+sweep*side*span*(.38*sin(PI*u*1.47)-.21)
		var breadth:float=(.19+.84*pow(maxf(.0,curl),.71)+.34*(1.-u))*span

		var step:=.244
		var thick:float=(.16+.51*(1.-u)+.28*curl)

		if city:
			breadth*=.972+.091*sin(16.*u)
			center.y-=.721*u
		var crossbars:=maxi(4,roundi(breadth/.158))
		var stride:=2.*breadth/crossbars
		for k in crossbars:
			var v:=float(k+.5)/crossbars*2.-1.
			var rim:=k==crossbars-1 or k==0
			var arch:=v*v
			var y:=.233-.26*arch+.193*v*side
			var tone:=Color("282d7f").lerp(Color("4486ec"),.28+.174*sin(3.*v+7.9*u)+.379*arch)
			if city:tone=tone.lerp(Color("6821b9"),.396+.26*sin(u*11.+v))
			if absf(v)>.72:tone=tone.lerp(Color("b6a4ff"),.58)
			if rim or j==count-1:tone=GOLD if (k+j)%5==0 else LEMON
			var point:=center+sweep*(breadth*v)+Vector3.UP*y
			var depth:=thick*(1.-.47*arch)
			hull.box(point-Vector3.UP*depth*.5,Vector3(step,depth,stride+.017),tone,frame)
			if rim:
				hull.box(point-Vector3.UP*(depth+.072),Vector3(step,.21,stride+.053),FOAM,frame)
		var vein:=center+Vector3.UP*.306+sweep*(breadth*side*(.48+.24*sin(2.51*u*PI)))
		if j>0:hull.beam(last,vein,.164 if city else .094,.157 if city else .091,LEMON)
		if city and j%17==7 and u<.842:
			var prev:=vein
			var scale:=breadth*.354
			for i in 23:
				var a:=(i+1.)*.329
				var end:=vein+sweep*scale*side*(cos(a)*(1.-i*.038)-1.)+axis*scale*sin(a)*(1.-i*.038)+Vector3.UP*.056
				hull.beam(prev,end,.162,.157,LEMON)
				prev=end
		if j%11==4 and u<.83:
			_star(center+Vector3.UP*.321-sweep*breadth*side*.328,.863 if span>2. else .637,frame*Basis(Vector3.RIGHT,-1.57))
		last=vein

func _crown()->void:
	var last:=Vector3.ZERO
	for j in 29:
		var x:=15.26+.126*j
		var sec:=_section(x)
		var where:=Vector3(x,sec.y+.057,0)
		if j>0:hull.beam(last,where,.158,.133,LEMON)
		for s:float in [-1.,1.]:
			var side:=Vector3(0,0,s*(.41+.21*sin(j*.261)))
			hull.box(where+side,Vector3(.143,.094,.117),GOLD)
		last=where
	_star(Vector3(16.44,-.033,0),1.48,Basis(Vector3.RIGHT,-1.57))

func animate(t: float) -> void:
	super.animate(t)
	_fleet(t)
	if dispatch:
		var u := fposmod(t*.173,1.)
		var city:=layout.map_id==Layout.WHALE_CITY
		var start := Vector3(-9.65,3.83,-5.83) if city else Vector3(-12.28,3.83,-4.57)
		var end := Vector3(10.927,2.44,-4.316) if city else Vector3(12.87,3.82,-5.84)
		var p := start.lerp(end,u)+Vector3(.213*cos(11.*u),.93*sin(PI*u),-5.48*sin(PI*u))
		var size := .021+smoothstep(.0,.107,u)*(1.-smoothstep(.892,.999,u))
		dispatch.transform = framing(p,-.142+.21*sin(u*7.1),size)
		var angle := .178+.61*sin(t*18.1)
		satchel_wings[0].rotation.z = -angle
		satchel_wings[1].rotation.z = angle

func _courier(storm:bool)->Node3D:
	var saved:=blocks
	blocks=Voxels.new()
	var tone:=Color("134488") if storm else Color("472184")
	for j in 50:
		var x:=j*.131-3.416
		var centre:=.257*sin(x*.93)
		var height:=maxf(.192,.449+(x+3.4)*.119)*sqrt(maxf(.083,1.-pow(maxf(.0,(x-1.72)/1.383),2.)))
		var n:=ceili(height/.099)
		for i in range(-n,n+1):
			var u:=float(i)/(n+.09)
			var y:=centre+height*u
			var span:float=2.41*height*sqrt(1.-u*u)
			var c:=tone.lerp(Color("3280d2"),.37+.284*sin(y*4.23+x*1.15))
			if u<-.236:c=Color("b3c7f3") if j%3==0 else WING
			blocks.put(x,y,0,.137,.131,span,c)
	for s:float in [-1.,1.]:
		blocks.put(2.188,.147,1.214*s,.413,.367,.177,DEEP)
		blocks.glow=.87
		blocks.put(2.181,.137,1.292*s,.231,.241,.112,SKY)
		blocks.put(2.236,.196,1.353*s,.089,.097,.047,WING)
		blocks.glow=.0
		var last:=Vector3(.0,.1,.839*s)
		for j in 16:
			var u:=j/15.
			var edge:=.19+.86*sin(PI*u)
			var bend:=Basis(Vector3.UP,s*-.48)*Basis(Vector3.BACK,-.22)
			var tail:=Vector3(-3.403-u*.91,.1+u*.91,s*1.75*u)
			var fin:=Vector3(.741-1.69*u,.037-.718*u,s*(.663+u*1.586))
			blocks.box(tail,Vector3(edge,.273,.438),tone.lightened(.064+j*.013),bend)
			blocks.box(tail+Vector3.UP*.147,Vector3(edge*.32,.094,.417),GOLD,bend)
			blocks.box(fin,Vector3(edge,.314,.389),INDIGO,bend)
			blocks.box(fin+Vector3.UP*.153,Vector3(edge*.33,.085,.388),SKY if storm else LEMON,bend)
			var pt:=Vector3(-2.93+u*4.91,.234+.224*sin(21.*u),s*(.534+.753*u))
			if j>0:blocks.beam(pt,last,.042,.041,LEMON)
			blocks.glow=1.2
			blocks.box(pt,Vector3.ONE*(.119 if j%3==0 else .063),BRIGHT,Basis(Vector3.BACK,.791))
			blocks.glow=0.
			last=pt
		if storm:
			blocks.put(-.613,.414,.924*s,.946,.791,.271,SCARLET)
			blocks.put(-.613,.696,1.046*s,1.046,.224,.159,CORAL)
			_letter(Vector3(-.613,.357,1.082*s),.432,false)
	var calf:=blocks.attach(root,"Constellation courier",material,false)
	blocks=saved
	return calf
