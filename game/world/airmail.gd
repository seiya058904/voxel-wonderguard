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
	Vector4(-6.41,-.75,6.95,5.991),Vector4(-2.5,-.67,7.34,6.987),
	Vector4(2.,-.64,7.95,7.953),Vector4(6.,-.62,8.26,8.743),
	Vector4(9.63,-.63,8.01,8.886),Vector4(12.3,-.58,7.39,8.503),
	Vector4(14.37,-.42,6.54,7.872),Vector4(16.1,-.19,5.44,6.902),
	Vector4(17.42,-.29,4.25,6.12),Vector4(18.36,-.68,3.14,5.32),
	Vector4(19.04,-1.29,1.93,4.51),Vector4(19.39,-1.98,.74,3.81),
]
var hull := Voxels.new()
var shoals: Array[Node3D]=[]
var boats: Array[Node3D] = []
var dispatch: Node3D
var satchel_wings: Array[Node3D] = []
var flippers: Array[Node3D] = []
var fluke: Node3D
var eyes: Array[Node3D] = []
var post_lights: Array[Node3D] = []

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
		filigree.sway=.017+.021*sin(centre.x*.572+centre.y*.821)
		for k in range(-2,3):
			var q := Vector3(centre.x+.083*k,.064,centre.y+.068*sin(k*1.41))
			filigree.box(q,Vector3(.06,.106,.051),hue,Basis(Vector3.BACK,-k*.28))
			if k%2==0 and j%4==0: filigree.box(q+Vector3.UP*.067,Vector3(.087,.059,.077),WING)
	filigree.sway=0.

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
				blocks.sway=-size*(.042+.133*sin(PI*v))*(1.-.61*absf(x/width))
				var canvas:=c.lerp(HAZEL,.043*float(row%2)+.063*absf(x/width))
				blocks.put(x,yy,z,width*.211,.353-j*.054,.205,canvas,Basis(Vector3.RIGHT,-.434*cos(PI*v)))
				if row==3:
					blocks.put(x,yy-.144+.027*j,z-.044,width*.207,.058,.167,GOLD)
				blocks.sway=0.
		for s:float in [-1.,1.]:
			blocks.beam(Vector3(s*width*1.24,.0,0),Vector3(s*width,y,0),.043,.052,CREAM)
	blocks.sway=-.135*size
	_letter(Vector3(.0,1.571,.565),.707,striped)
	blocks.sway=0.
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
	return -3.31-.167*cos(x*1.021)-.35*sin(x*.49)+1.04*smoothstep(12.2,19.,x)-.37*(1.-smoothstep(1.1,10.,x))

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
		var lip:=maxf(-rib.w+.263,_lip(x))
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
	skin.extra_cull_margin=2.51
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
	var frame:=Transform3D(Basis(Vector3.UP,1.571-s*1.22)*Basis(Vector3.RIGHT,-.31),_side(12.34,-1.981,s,.283))
	hull.sway=5.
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
	hull.sway=0.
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
	# The catchlights move with the iris instead of remaining on the cheek.
	hull.sway=5.
	hull.glow=2.07
	hull.put(.33*s,.245,.481,.224,.228,.099,WING)
	hull.put(.439*s,.338,.492,.153,.157,.104,WING)
	hull.put(-.211*s,-.174,.471,.157,.147,.091,CLOUD)
	hull.put(.064*s,-.461,.411,.417,.09,.066,Color("86fff3"))
	hull.sway=0.
	if city:
		_star(Vector3(-.974*s,.649,.37),.629,Basis.IDENTITY)
		hull.put(-1.167*s,.514,.348,.671,.113,.187,LEMON,Basis(Vector3.BACK,-s*.448))
	hull.glow=0.
	hull.frame=Transform3D.IDENTITY
	# The brow, cheek and throat follow the same cross-sections as the jaw.
	# The narrow dark line underneath separates the enamel from the pearl.
	for j in 3:
		var root_point:=Vector3.ZERO
		for k in 26:
			var u:=k/25.
			var x:=9.998+8.897*u-.121*j
			var y:=-1.567+.624*exp(-pow((x-12.4)*.79,2.))+.163*j-.259*sin(u*4.4)-.741*smoothstep(.63,1.,u)
			y=minf(_section(x).y-.081,y)
			var point:=_side(x,y,s,.147+.041*j)
			if k>0:
				hull.beam(root_point,point,.157,.145,[NAVY,Color("5975b6"),Color("abd7fa") if not city else GOLD][j])
			root_point=point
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
				_suspended_lamp(anchor,.914)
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

func _suspended_lamp(anchor:Vector3,size:float)->void:
	var saved:=hull
	hull=Voxels.new()
	_lantern(Vector3.ZERO,size)
	hull.put(.0,-1.13,0.,.149,.244,.152,SCARLET)
	var joint:=hull.attach(root,"Mooring light",material,false)
	joint.position=anchor
	post_lights.append(joint)
	hull=saved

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
	var axis:=Vector3(-.824,.0,.567*s) if city else Vector3(-.913,.0,.409*s)
	var length:=8.127 if small else (14.613 if city else 20.464)
	var span:=1.441 if small else (2.878 if city else 2.869)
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
		var height:=(6.92 if city else 6.784)*u
		if city:height+=.647*sin(PI*u)*s
		var breadth:=.96*(1.-u)+1.176*sin(PI*u)+.129
		var x:=s*(.297+(3.047 if city else 2.834)*pow(u,1.45))
		var z:float=.123-.312*sin(PI*u)
		var center:=origin+frame*Vector3(x,height,z)
		var thick:=1.184-.876*u
		hull.box(center,Vector3(2.*breadth,.337,thick),INDIGO.lerp(SEA,.17+.44*u),frame)
		for dir:float in [-1.,1.]:
			if dir!=s and absf(x)<breadth:continue
			var pos:=center+frame*Vector3(breadth*dir,.0,0.)
			hull.box(pos,Vector3(.274,.437,thick+.15),LEMON,frame)
		var next:=center+frame*Vector3(.431*s*breadth,0,thick*.5+.068)
		if j>1:hull.beam(old,next,.086,.088,Color("fff4c6"))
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
		if side<0.:
			lift-=6.36*u
		else:
			lift+=.88*u-.84*sin(PI*u)

		var center:=origin+axis*length*u+Vector3.UP*lift+sweep*side*span*(.38*sin(PI*u*1.47)-.21)
		var breadth:float=(.047+.93*pow(maxf(.0,curl),.694)+.398*(1.-u))*span
		breadth*=1.+.085*sin(PI*u*5.21-.191)+.121*sin(PI*u*2.87+.26)
		center+=sweep*(side*span*.314*sin(u*PI*2.601))

		var step:=.263
		var thick:float=(.28+.631*(1.-u)+.43*curl)

		if city:
			breadth*=.972+.091*sin(16.*u)
			center.y-=.146*u
		var crossbars:=maxi(4,roundi(breadth/.158))
		var stride:=2.*breadth/crossbars
		for k in crossbars:
			var v:=float(k+.5)/crossbars*2.-1.
			var rim:=k==crossbars-1 or k==0
			var arch:=v*v
			var y:=.294-.52*arch+.26*v*side-.421*cos(u*5.821+v*.63)
			var tone:=Color("161c56").lerp(Color("244cd3"),.33+.286*sin(3.*v+7.9*u)+.32*arch)
			if city:tone=tone.lerp(Color("6821b9"),.396+.26*sin(u*11.+v))
			if absf(v)>.66:tone=tone.lerp(Color("a4ccff"),.84*smoothstep(.66,1.,absf(v)))
			if rim or j==count-1:tone=GOLD if (k+j)%5==0 else LEMON
			var point:=center+sweep*(breadth*v)+Vector3.UP*y
			var depth:=thick*(1.-.47*arch)
			hull.box(point-Vector3.UP*depth*.5,Vector3(step,depth,stride+.017),tone,frame)
			if rim:
				hull.box(point-Vector3.UP*(depth+.072),Vector3(step,.21+.146*curl,stride+.053),FOAM,frame)
		var bend:=.313+.266*sin(2.51*u*PI)
		var vein:=center+Vector3.UP*(.321-.52*bend*bend+.26*bend-.421*cos(u*5.821+side*bend*.63))+sweep*(breadth*side*bend)
		if j>0:hull.beam(last,vein,.164 if city else .094,.157 if city else .091,LEMON)
		if city and j%17==7 and u<.842:
			var prev:=vein
			var scale:=breadth*.354
			for i in 23:
				var a:=(i+1.)*.329
				var end:=vein+sweep*scale*side*(cos(a)*(1.-i*.038)-1.)+axis*scale*sin(a)*(1.-i*.038)+Vector3.UP*.056
				hull.beam(prev,end,.162,.157,LEMON)
				prev=end
		if j%11==4 and u<.89:
			var h:=.211-.421*cos(u*5.821-.182*side)
			var mark:=center+Vector3.UP*h-sweep*breadth*side*.253
			_star(mark,.86 if span>2. else .586,frame*Basis(Vector3.RIGHT,-1.57))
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
	if fluke:
		var beat:=t*1.447
		var dive:=sin(beat)+.21*sin(2.*beat+.62)
		fluke.rotation=Vector3(.183*sin(beat+.8),.209*sin(.63*beat),-.377*dive)
		var shut:=fposmod(t+2.263,6.57)
		var blink:=smoothstep(3.164,3.284,shut)*(1.-smoothstep(3.327,3.561,shut))
		for j in 2:
			var side:=2.*j-1.
			flippers[j].rotation=Vector3(side*(.347*cos(beat-.514)+.14*dive),side*(.163*sin(beat+.731)-.093),-.11*cos(beat))
			eyes[j].scale.y=1.-blink*.897
	for j in post_lights.size():
		var phase:=t*.711+j*.337
		post_lights[j].rotation=Vector3(.06*sin(phase),.13*sin(phase*1.4),.156*sin(phase*1.67))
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

func _guardrail(sails:bool)->void:
	# Trace both exposed edges of a corner tile. Assign one post per
	# shared endpoint, including the two concave gaps of the mail fleet.
	var joints:Dictionary[Vector2i,int]={}
	var bias:=.192 if sails else .268
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x,Layout.EXTENT.x):
			if layout.tile(x,z)!=0. or layout.road2_at(x,z)<2.163:continue
			for n:Vector2i in NEIGHBORS:
				if layout.tile(x+n.x,z+n.y)==0.:continue
				var from:=Vector2i(x+maxi(0,n.x),z+maxi(0,n.y))
				var to:=from+Vector2i(absi(n.y),absi(n.x))
				var a:=Vector3(from.x*.5,bias,from.y*.5)
				var b:=Vector3(to.x*.5,bias,to.y*.5)
				blocks.beam(a+Vector3.UP*.209,b+Vector3.UP*.209,.063,.071,BARK if sails else NAVY)
				blocks.beam(a+Vector3.UP*.254,b+Vector3.UP*.254,.076,.027,LEMON)
				if not sails:
					filigree.beam(a+Vector3.UP*.111,b+Vector3.UP*.111,.042,.047,GOLD)
				for k:Vector2i in [from,to]:joints[k]=joints.get(k,0)+(1 if n.x==0 else 3)
	for k:Vector2i in joints:
		if (k.x+k.y)%2==0 and joints[k] in [2,6]:continue
		var post:=Vector3(k.x*.5,bias+.073,k.y*.5)
		blocks.box(post,Vector3(.081,.379,.081),HAZEL if sails else NAVY)
		blocks.box(post+Vector3.UP*.184,Vector3(.136,.092,.134),GOLD)
		blocks.box(post-Vector3.UP*.183,Vector3(.157,.116,.154),BRASS)
		if (k.x*3+k.y)%8==1:
			var cap:=post+Vector3.UP*.321
			blocks.glow=1.16
			blocks.box(cap,Vector3(.163,.205,.164),LAMP)
			blocks.glow=.0
			blocks.box(cap+Vector3.UP*.121,Vector3(.239,.068,.241),NAVY)
			blocks.box(cap+Vector3.UP*.17,Vector3.ONE*.09,GOLD,Basis(Vector3.BACK,.784))

# Half height and beam of each section of a flying carrier.
func _hide(x:float)->Vector3:
	var c:=.141*sin(.974*x)+.141*smoothstep(-.73,1.81,x)
	var k:=1.-.879*pow(clampf((x-1.48)/1.852,.0,1.),2.)
	var r:=(.246+.811*smoothstep(-2.894,1.214,x)+.043*sin(x*1.11))*sqrt(k)
	return Vector3(c,r,1.174*r)

func _skin(x:float,v:float,side:float)->Vector3:
	var section:=_hide(x)
	return Vector3(x,section.x+section.y*v,side*section.z*sqrt(1.-v*v))

func _courier(storm:bool)->Node3D:
	var saved:=blocks
	blocks=Voxels.new()
	var tone:=Color("164880") if storm else Color("321371")
	var sky:=Color("257ab5") if storm else Color("7233ad")
	var gleam:=Color("63efff") if storm else Color("ffdf84")
	var pigment:=ShaderMaterial.new()
	pigment.shader=COAT
	pigment.set_shader_parameter("postal",not storm)
	_flows.append(pigment)
	for j in 53:
		var x:=-2.73+.115*j
		var section:=_hide(x)
		var n:=ceili(section.y/.088)
		for i in range(-n,n+1):
			var v:=i/(n+.139)
			var y:=section.x+section.y*v
			var span:=2.*section.z*sqrt(1.-v*v)
			var paint:=tone.lerp(sky,.412+.33*sin(v*3.216-x*1.627))
			var jaw:=-.48+.373*smoothstep(.778,3.273,x)
			if v<jaw:
				paint=CLOUD.lerp(FOAM,.311+.228*cos(j*1.751))
			elif v<jaw+.113 and x>1.478:
				paint=DEEP
			elif i==n:paint=sky.lightened(.144)
			blocks.put(x,y,.0,.122,section.y/(n+.139)+.033,span,paint)
	# Raised ventral pleats sweep from the jaw to the belly.
	for s:float in [-1.,1.]:
		for j in 4:
			var last:=_skin(.094,-.598-j*.121,s)
			for k in range(1,24):
				var u:=k/23.
				var point:=_skin(.094+3.124*u,-.591-.121*j+.366*pow(u,1.6),s)
				point.z+=.031*s
				blocks.beam(last,point,.049,.051,Color("a2bde5") if j%2 else WING)
				last=point
		var last:=_skin(-2.62,.34,s)
		for j in 35:
			var u:=j/34.
			var x:=-2.63+3.87*u
			var p:=_skin(x,.222+.168*cos(u*16.37)+u*.126,s)
			p.z+=.027*s
			blocks.glow=.336
			blocks.beam(last,p,.034,.052,gleam)
			blocks.glow=1.46
			if j%6==0:blocks.box(p,Vector3.ONE*.126,BRIGHT,Basis(Vector3.BACK,.784))
			blocks.glow=.0
			last=p
		for i in 44:
			var x:=1.114+1.73*sin(i*9.882)
			var p:=_skin(x,.536+.347*sin(i*7.13),s)
			blocks.detail().box(p+Vector3(.0,.023,s*.04),Vector3.ONE*(.032+.031*absf(sin(i))),gleam)
		if storm:
			var pocket:=framing(Vector3(-.913,.162,.817*s),0.,1.12)
			for x:float in [-1.336,-.491]:
				var prev:=_skin(x,.019,s)
				for j in 10:
					var a:=(j+1)*PI/20.
					var step:=_skin(x,sin(a),s)+Vector3.UP*.047
					blocks.beam(prev,step,.13,.12,HAZEL)
					blocks.beam(prev+Vector3.UP*.052,step+Vector3.UP*.052,.048,.092,GOLD)
					prev=step
			blocks.frame=pocket*framing(Vector3.ZERO,0. if s>.0 else PI)
			blocks.put(.0,.0,.0,1.289,.864,.226,HAZEL)
			blocks.put(.0,.037,.076,1.187,.818,.216,SCARLET)
			blocks.put(.0,.253,.203,1.211,.358,.111,CORAL)
			for d:float in [-1.,1.]:
				blocks.put(.519*d,.012,.204,.088,.866,.184,GOLD)
				blocks.put(.518*d,.113,.303,.142,.171,.067,BRIGHT)
			_letter(Vector3(.0,.014,.286),.623,false)
			blocks.frame=Transform3D.IDENTITY
	var calf:=blocks.attach(root,"Constellation courier",pigment,false)
	for s:float in [-1.,1.]:
		var look:=Voxels.new()
		look.put(.0,.0,.0,.351,.329,.183,DEEP,Basis(Vector3.BACK,.471))
		look.put(.0,.0,s*.091,.316,.268,.066,DEEP)
		look.glow=.891
		look.put(.047,-.033,.132*s,.194,.193,.059,SKY)
		look.put(.093,.053,.174*s,.093,.083,.069,WING)
		look.put(-.107,-.06,.149*s,.047,.058,.039,CLOUD)
		eyes.append(look.attach(calf,"Watchful eye",pigment,false))
		eyes[-1].position=_skin(1.936,-.094,s)
		var wing:=Voxels.new()
		for i in 23:
			var u:=i/22.
			var length:=.219+sin(PI*u)*.893
			var spread:=1.993 if storm else 2.644
			var p:=Vector3(-1.391*pow(u,1.32),-.536*u+.189*sin(u*5.14),s*spread*u)
			var axis:=Basis(Vector3.UP,-s*(.068+.4*u))*Basis(Vector3.BACK,-.329*u)
			wing.box(p,Vector3(length,.226-.151*u,.251),tone.lerp(sky,u),axis)
			wing.box(p+axis*Vector3(length*.418,.043,0),Vector3(.116,.143-.08*u,.207),gleam,axis)
			wing.box(p+axis*Vector3(-.143*length,.091,0),Vector3(length*.18,.059,.214),CLOUD if storm else DAWN,axis)
			if not storm and i%3==0:
				wing.glow=1.63
				wing.box(p+axis*Vector3(-.226*length,.173,.0),Vector3.ONE*.091,LEMON,Basis(Vector3.BACK,.781))
				wing.glow=.0
		flippers.append(wing.attach(calf,"Banking fin",pigment,false))
		flippers[-1].position=_skin(.596,-.29,s)-Vector3.BACK*.146*s
	var tail:=Voxels.new()
	for i in 12:
		var u:=i/11.
		tail.put(-u*.907,u*.193,.0,.139,.471-.132*u,.617-.273*u,tone.lerp(sky,.63*u))
	for s:float in [-1.,1.]:
		for i in 22:
			var u:=i/21.
			var p:=Vector3(-.963-.967*pow(u,1.68),.231+.447*u+.17*sin(u*4.77),s*1.922*u)
			var length:=.238+.649*sin(PI*u)+.174*(1.-u)
			var axis:=Basis(Vector3.UP,-s*.271)*Basis(Vector3.BACK,-.441)
			tail.box(p,Vector3(length,.231-.136*u,.262),tone.lerp(sky,u),axis)
			tail.box(p+axis*Vector3(-.44*length,.064,.0),Vector3(.123,.097,.196),gleam,axis)
			tail.box(p+axis*Vector3(.144*length,.084,.0),Vector3(.079,.071,.218),WING,axis)
	fluke=tail.attach(calf,"Sounding tail",pigment,false)
	fluke.position=Vector3(-2.587,_hide(-2.587).x,0.)
	blocks=saved
	return calf

# A continuous harbour follows the visible boundary of the whale, not
# the rectangular camera. Raised planters are outboard of every legal seat.
func _promenade(city:bool)->void:
	var last:=Vector3.ZERO
	var bed:=Color("584777") if city else Color("266784")
	for j in 57:
		var x:=-13.73+j*.5
		var shore:=.0
		for k in range(18,-1,-1):
			if layout.tile(floori(x*2.),k)==0.:
				shore=(k+1)*.5
				break
		var rib:=_section(x)
		var z:=maxf(shore,rib.z+.092)
		if not city:z=maxf(z,7.623-.017*x*x)
		var pier:=Vector3(x,-.076,z+.139)
		var depth:=maxf(.631,z-shore+.47)
		if x>7.23:
			# A curved saddle, tapering into the brow instead of a square
			# shelf over its eye. Keep the water garden behind it.
			pier.z=lerpf(pier.z,shore+.133,smoothstep(6.71,12.,x))
			z=pier.z-.139
			depth=maxf(.639,z-shore+.468)
		var flower:=not city and (absf(x+11.53)<.479 or absf(x+4.86)<.48 or absf(x-.16)<.536 or absf(x-5.13)<.464 or x< -13.72)
		blocks.put(x,-.486,z+.23-depth*.5,.529,.77,depth,NAVY)
		blocks.put(x,-.128,z+.28-depth*.5,.526,.209,depth,bed)
		blocks.put(x,-.192,z+.27,.52,.098,.113,LEMON)
		if j>0:
			for k in 2:
				var band:=Vector3(0.,-.146-.515*k,.147)
				blocks.beam(last+band,pier+band,.148,.119,GOLD if k==0 else AMBER)
			if j%2==1:
				filigree.beam(last+Vector3(0,.097,.0),pier+Vector3(0,.097,.0),.086,.126,FOAM)
		if not flower:
			var dist2:=layout.road_distance_squared(Vector2(x,z))
			var reach:=.31+.69*smoothstep(.99,3.33,dist2)
			var shade:=Color("ee457a").lerp(DAWN,.45+.37*sin(x*23.961))
			if j%7==0 and reach>.72:
				blocks.box(pier,Vector3(.373,.579,.406),BRASS)
				blocks.box(pier+Vector3.UP*.259,Vector3(.443,.081,.474),LEMON)
				lantern(pier+Vector3.UP*.32,.77,true)
			else:
				for k in 5:
					var point:=pier+Vector3(.193*cos(k*2.41),.18*reach+.083*sin(k*3.63+j),-.186+.147*sin(k*2.41))
					var leaf:=Color("174454").lerp(Color("55bcb0") if not city else Color("6bb448"),.36+.079*k)
					var axis:=Basis(Vector3.BACK,.743*cos(j+k*2.41))
					blocks.box(point,Vector3(.256,.491*reach,.196),leaf,axis)
					var head:=point+Vector3.UP*reach*(.18+.099*cos(k*18.73+j))
					if not city and (j%3==1 or k==3):
						var tip:=head+Vector3(.153*cos(j+k),.363*reach,.063)
						blocks.beam(point,tip,.097,.123,Color("eb635c"))
						blocks.box(tip,Vector3(.139,.218,.131),DAWN,axis)
						filigree.beam(head,tip+Vector3(.147,.069,0.),.078,.091,FOAM)
					else:
						var petal:=shade if (j+k)%4 else WING
						blocks.box(head,Vector3(.247,.198*reach,.223),petal,axis)
						filigree.sway=.031
						filigree.box(head+Vector3.UP*.09,Vector3(.201,.123,.177),petal.lightened(.41),axis)
						filigree.sway=0.
		if j%3==0:
			blocks.box(pier+Vector3(.0,-.384,.132),Vector3(.214,.719,.237),BRASS)
			blocks.box(pier+Vector3(.0,-.316,.279),Vector3(.123,.346,.113),LEMON)
			filigree.box(pier+Vector3(.0,-.316,.321),Vector3.ONE*.113,BRIGHT,Basis(Vector3.BACK,.785))
		last=pier

# The end gate sits in the royal brow plate and opens onto the dark
# sorting room. Its lit inner throat remains visible through the arch.
func _postal_gate(base:Vector3,yaw:float,size:float,crest:bool)->void:
	var old:=blocks.frame
	var site:=framing(base,yaw,size)
	blocks.frame=site
	_arch(base,yaw,size,crest)
	blocks.frame=site
	blocks.put(.0,.795,-.336,1.883,1.599,.174,DEEP)
	for i in 9:
		var x:=(i-4)*.203
		var h:=1.415+sqrt(1.-x*x)
		blocks.put(x,h*.5,-.178,.212,h,.184,Color("371935"))
		blocks.glow=1.55
		blocks.put(x,h*.5,-.063,.041,h,.043,Color("ff5736"))
		blocks.glow=.0
	for s:float in [-1.,1.]:
		blocks.put(s*1.481,.68,.033,.268,1.432,1.212,INDIGO)
		blocks.put(s*1.493,1.396,.033,.337,.162,1.237,LEMON)
		blocks.put(s*1.519,.726,.637,.129,.996,.101,GOLD)
		blocks.put(s*1.44,.728,.711,.26,.242,.159,BRIGHT,Basis(Vector3.BACK,.78))
		blocks.put(s*1.504,.0,.0,.488,.394,1.426,NAVY)
	if crest:
		_letter(Vector3(.0,2.844,.759),.88,false)
		blocks.put(.0,3.32,.479,.146,.522,.179,LEMON)
		blocks.put(.0,3.592,.471,.296,.296,.241,SKY,Basis(Vector3.BACK,.786))
	blocks.frame=old

func _awning_store(base:Vector3,yaw:float,size:float,roof:Color)->void:
	var frame:=framing(base,yaw,size)
	blocks.frame=frame
	blocks.put(0,.62,0,1.71,1.32,1.39,NAVY)
	blocks.put(0,.193,0,1.91,.283,1.53,BRASS)
	blocks.put(0,1.186,0,1.867,.148,1.488,LEMON)
	for i in range(-4,5):
		blocks.put(i*.237,1.717-.121*absi(i),0,.249,.191,1.841,roof if i%2 else roof.lightened(.113))
		blocks.put(i*.237,1.683-.121*absi(i),.899,.244,.11,.122,GOLD)
	for s:float in [-1.,1.]:
		_window(Vector3(.401*s,.671,.681),.786)
		blocks.put(.827*s,.621,.754,.126,1.194,.141,HAZEL)
		blocks.put(.857*s,1.163,.799,.239,.234,.18,LEMON)
		blocks.frame=frame*framing(Vector3(.866*s,.0,.0),s*PI*.5)
		_window(Vector3(.0,.741,.006),.813)
		blocks.frame=frame
	_awning(Vector3(.0,1.244,.718),.796)
	_letter(Vector3(.0,1.442,.907),.556,false)
	blocks.frame=Transform3D.IDENTITY


# Wind-trained cherry branches. Slender warm shoots curl up through the
# underside of each group of flowers rather than forming a solid canopy.
func _sakura(p:Vector3,magnitude:float,facing:float)->void:
	var old:=blocks.frame
	var saved:=filigree.frame
	blocks.frame=framing(p,.148*facing,magnitude)
	filigree.frame=blocks.frame
	var trunk:=[Vector3.ZERO,Vector3(-.446*facing,.807,.0),Vector3(.483*facing,1.543,.139),Vector3(1.411*facing,2.16,.0)]
	for j in 3:
		var start:Vector3=trunk[j]
		var end:Vector3=trunk[j+1]
		blocks.beam(start,end,.327-.063*j,.374-.059*j,BARK)
		blocks.beam(start+Vector3.BACK*.131,end+Vector3.BACK*.121,.119,.113,WOOD)
		blocks.box(end,Vector3.ONE*(.382-j*.071),BARK,Basis(Vector3.BACK,.253))
	for j in 12:
		var phi:=j*2.413
		var end:Vector3=trunk[1+j%3]+Vector3(cos(phi)*1.176,.683+.237*sin(j*4.016),.896*sin(phi))
		var knee:Vector3=trunk[1+j%3].lerp(end,.644)-Vector3.UP*.216
		blocks.beam(trunk[1+j%3],knee,.166,.149,BARK)
		blocks.beam(knee,end,.119,.116,WOOD)
		for k in 13:
			var r:=sqrt(k/12.)*(.564+.19*sin(phi*2.1))
			var a:=k*2.398+phi
			var petal:=end+Vector3(r*cos(a),.517-.754*r+.077*sin(j*12.31+k*2.5),r*sin(a))
			var tone:=Color("c31e60").lerp(Color("ffb4cd"),clampf(.274+.31*(petal.y-end.y)+.284*sin(a*17.)+.153*(petal.y-1.29),.0,1.))
			blocks.sway=.028
			blocks.box(petal,Vector3(.434,.311,.46),tone)
			blocks.sway=.0
			filigree.sway=.042
			filigree.box(petal+Vector3(.067,.151,.072),Vector3(.269,.196,.263),tone.lightened(.287))
			if k%3==0:filigree.box(petal+Vector3(-.152,.104,.192),Vector3(.166,.163,.167),Color("ffdfcf"))
	filigree.sway=.0
	filigree.frame=saved
	blocks.frame=old
