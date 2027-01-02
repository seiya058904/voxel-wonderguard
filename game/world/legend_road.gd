extends RefCounted
## The fantastical roads are ribbons following the simulation's
## exact knots. Cumulative distance and lateral offset are stored per vertex.
const Layout := preload("res://world/layout.gd")
const Faces := preload("res://world/faces.gd")
const Voxels := preload("res://world/voxels.gd")
const Cover := preload("res://world/legend_road.gdshader")
const BRASS := Color("d8862a")
const GILT := Color("ffcb52")
const CREAM := Color("f8d8a5")
const COCOA := Color("643328")

var land: Layout
var normals := PackedVector2Array()
var distances := PackedFloat32Array()
var surface := Faces.new()
var pier := Voxels.new()
var material := ShaderMaterial.new()

func build(host: Node3D, layout: Layout, mat: ShaderMaterial) -> void:
	land = layout
	var last := land.path.size() - 1
	var length := 0.0
	for i in last + 1:
		var t := land.path[maxi(0, i - 1)].direction_to(land.path[mini(i + 1, last)])
		normals.append(Vector2(t.y,-t.x))
		if i > 0:
			length += land.path[i-1].distance_to(land.path[i])
		distances.append(length)
	for i in last:
		match land.biome():
			3: _silk(i)
			4: _glass(i)
			5: _truffle(i)
			6: _festival(i)
			7: _mosaic(i)
			Layout.APIARY, Layout.CANYON, Layout.AIRMAIL, Layout.LOTUS: _causeway(i)
	var soffit := [Color("9e2133"),Color("25304f"),Color("462532"),
		Color("b4724c"),Color("56877d"),Color("966539"),Color("5b3732"),
		Color("293d62"),Color("264880")][land.biome() - 3] as Color
	for i in last:
		_floor(i,-0.781,0.781,0.011,soffit)
		for s in [-1.0,1.0]:
			_wall(i,s*0.773,0.012,-0.153,soffit)
		_quad(_edge(i,-0.773,-0.151),_edge(i+1,-0.773,-0.151),
			_edge(i+1,0.773,-0.151),_edge(i,0.773,-0.151),soffit,Vector4.ZERO)
	if land.biome()==Layout.REEF:
		material.shader = preload("res://world/undersea.gdshader")
		material.set_shader_parameter("substrate",2)
	else:
		material.shader = Cover
		material.set_shader_parameter("design",land.biome())
	surface.attach(host,"Winding road",material)
	pier.attach(host,"Bridge fittings",mat)
	surface = null
	pier = null

func animate(t: float) -> void:
	if land.biome() in [4,Layout.REEF]:
		material.set_shader_parameter("moment", t)

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color, span: Vector4) -> void:
	surface.quad(a,b,c,d,color)
	surface.uv.append(Vector2(span.x,span.z))
	surface.uv.append(Vector2(span.x,span.w))
	surface.uv.append(Vector2(span.y,span.w))
	surface.uv.append(Vector2(span.y,span.z))

func _floor(i: int, left: float, right: float, h: float, color: Color, gap := 0.0) -> void:
	_quad(_edge(i+gap,left,h),_edge(i+gap,right,h),_edge(i+1-gap,right,h),_edge(i+1-gap,left,h),
		color,Vector4(distances[i],distances[i+1],left,right))

func _wall(i: int, side: float, h: float, base: float, tint: Color) -> void:
	var a := i + 1 if side > 0.0 else i
	var b := i if side > 0.0 else i + 1
	_quad(_edge(a,side,h),_edge(b,side,h),_edge(b,side,base),_edge(a,side,base),
		tint,Vector4(distances[i],distances[i+1],side,side))

func _causeway(i: int) -> void:
	var style := land.biome() - Layout.APIARY
	var stone := [Color("f7cfb4"),Color("ffdbab"),Color("ffe2d7"),Color("fff0e7")][style] as Color
	var rim := [Color("f0b242"),Color("bb6431"),Color("f4be61"),Color("e79131")][style] as Color
	var middle := land.path[i].lerp(land.path[i+1],.5)
	var over := land.surface(middle)<0
	var paving := stone.darkened(.056+.049*sin(i*247.28))
	_floor(i,-.748,.748,.048,paving,.009)
	var arch := Vector2.ZERO
	if over and style == 3:
		# The rail arches above each continuous stretch of water. The floor
		# follows the original road and the height of every unit stays fixed.
		var start := i
		var end := i+1
		while start>0 and land.surface(land.path[start-1].lerp(land.path[start],.5))<0.: start-=1
		while end+1<land.path.size() and land.surface(land.path[end].lerp(land.path[end+1],.5))<0.: end+=1
		var span := distances[end]-distances[start]
		arch.x = .176+.173*sin(PI*(distances[i]-distances[start])/span)
		arch.y = .176+.173*sin(PI*(distances[i+1]-distances[start])/span)
	for side: float in [-1.,1.]:
		_wall(i,.733*side,.048,.012,rim)
		var a := _edge(i+.008,.746*side,.048)
		var b := _edge(i+.992,.746*side,.048)
		pier.beam(a,b,.112,.102,rim.darkened(.048+.044*cos(i*4.31)))
		if not over:
			if land.biome()==Layout.CANYON and i>0 and i+2<land.path.size() and (
				land.surface(land.path[i-1].lerp(land.path[i],.5))<0. or
				land.surface(land.path[i+1].lerp(land.path[i+2],.5))<0.):
				pier.box(_edge(i+.5,.935*side,.047),Vector3(.261,.127,.296),COCOA)
				pier.box(_edge(i+.5,.935*side,.139),Vector3(.143,.142,.161),rim)
				pier.box(_edge(i+.5,.935*side,.236),Vector3(.136,.043,.121),GILT)
			continue
		var beam := [BRASS,COCOA,Color("764a72"),Color("fbebd0")][style] as Color
		pier.beam(_edge(i,.751*side,-.114),_edge(i+1,.751*side,-.114),.14,.202,beam)
		if land.biome()==Layout.LOTUS:
			pier.beam(_edge(i,.797*side,arch.x),_edge(i+1,.797*side,arch.y),.123,.093,rim)
			pier.beam(_edge(i,.792*side,arch.x+.052),_edge(i+1,.792*side,arch.y+.052),.107,.041,GILT)
			pier.beam(_edge(i,.773*side,-.264),_edge(i+1,.773*side,-.264),.127,.111,rim)
			pier.beam(_edge(i,.827*side,.097),_edge(i+1,.827*side,.097),.071,.064,Color("99551c"))
			pier.beam(_edge(i,.793*side,-.172),_edge(i+1,.793*side,-.172),.129,.104,Color("2647a4"))
			if i==0 or i+2==land.path.size() or land.surface(land.path[i-1].lerp(land.path[i],.5))==0. or land.surface(
					land.path[i+1].lerp(land.path[i+2],.5))==0.:
				var t:=i+.5
				pier.box(_edge(t,.824*side,.145),Vector3(.217,.321,.217),Color("e69a3a"))
				pier.box(_edge(t,.824*side,.304),Vector3(.244,.097,.243),stone)
				pier.glow=1.56
				pier.box(_edge(t,.824*side,.407),Vector3(.169,.137,.157),Color("ffdf74"))
				pier.glow=.0
				pier.box(_edge(t,.824*side,.511),Vector3(.239,.066,.249),Color("bc6324"))
				pier.box(_edge(t,.824*side,.551),Vector3(.133,.096,.116),GILT,Basis(Vector3.BACK,.786))
		elif land.biome()==Layout.CANYON:
			pier.beam(_edge(i,.797*side,.178),_edge(i+1,.797*side,.178),.065,.075,BRASS)
			pier.beam(_edge(i,.781*side,-.269),_edge(i+1,.781*side,-.269),.139,.107,rim)
		else:
			pier.beam(_edge(i,.827*side,.153),_edge(i+1,.827*side,.153),.056,.066,CREAM)
		if i%2: continue
		pier.beam(_edge(i,.883*side,-.16),_edge(i,.721*side,-.16),.163,.173,GILT)
		if land.biome()==Layout.CANYON:
			pier.box(_edge(i,.792*side,.096),Vector3(.141,.376,.144),COCOA)
			pier.box(_edge(i,.792*side,.274),Vector3(.153,.068,.154),GILT)
			pier.box(_edge(i,.611*side,-1.46),Vector3(.24,2.71,.24),COCOA)
			pier.beam(_edge(i,.611*side,-2.17),_edge(i,-.611*side,-.22),.14,.14,BRASS)
		elif land.biome()==Layout.LOTUS:
			pier.box(_edge(i,.787*side,arch.x*.5),Vector3(.161,arch.x+.119,.164),stone)
			pier.box(_edge(i,.787*side,arch.x+.067),Vector3(.197,.074,.196),GILT)
			pier.box(_edge(i,.711*side,-.713),Vector3(.211,1.139,.242),stone)
			pier.box(_edge(i,.711*side,-.99),Vector3(.285,.236,.311),rim)
			for d: float in [-1.,1.]:
				pier.beam(_edge(i,.711*side,-.677),_edge(i+.625*d,.711*side,-.211),.164,.163,stone)
		else:
			pier.box(_edge(i,.799*side,.099),Vector3(.135,.332,.137),GILT)
			pier.box(_edge(i,.799*side,.247),Vector3(.167,.12,.169),stone)

func _edge(t: float, across: float, h: float) -> Vector3:
	var i := mini(int(t), land.path.size() - 2)
	var p := land.path[i].lerp(land.path[i + 1], t - i)
	var n := normals[i].lerp(normals[i + 1], t - i)
	return Vector3(p.x + n.x * across, h, p.y + n.y * across)

func _silk(i: int) -> void:
	var ribbon := Color("a31233")
	_floor(i,-0.779,0.779,0.044,ribbon)
	var p := land.path[i].lerp(land.path[i+1],0.5)
	var over := land.is_river(p)
	for s in [-1.0,1.0]:
		_wall(i,s*0.779,0.044,0.011,Color("962333"))
		pier.beam(_edge(i,s*0.769,0.047),_edge(i+1,s*0.769,0.047),0.056,0.048,GILT)
		for j in 4:
			var a := i + j * 0.25
			pier.beam(_edge(a,s*0.693,0.052),_edge(a+0.161,s*0.693,0.052),0.027,0.018,CREAM)
		if over:
			pier.beam(_edge(i,s*0.789,-0.091),_edge(i+1,s*0.789,-0.09),0.134,0.203,CREAM)
			pier.beam(_edge(i,s*0.813,-0.179),_edge(i+1,s*0.813,-0.179),0.128,0.059,BRASS)
			pier.box(_edge(i,s*0.853,-0.111),Vector3(0.094,0.151,0.097),GILT)
		elif i > 0 and i < land.path.size() - 2 and (
			land.is_river(land.path[i-1].lerp(land.path[i],0.5))
			or land.is_river(land.path[i+1].lerp(land.path[i+2],0.5))):
			pier.box(_edge(i+0.5,s*0.779,-0.276),Vector3(0.319,0.791,0.287),CREAM)
			pier.box(_edge(i+0.5,s*0.779,0.121),Vector3(0.256,0.1,0.257),GILT)

func _glass(i: int) -> void:
	_floor(i,-0.773,0.773,0.039,Color("2a88d1"))
	for s in [-1.0,1.0]:
		_wall(i,s*0.773,0.039,-0.127,Color("1f5091"))
		pier.beam(_edge(i,s*0.776,0.027),_edge(i+1,s*0.776,0.027),0.082,0.131,BRASS)
		pier.beam(_edge(i,s*0.772,-0.164),_edge(i+1,s*0.772,-0.164),0.141,0.111,Color("844627"))
		pier.glow = 1.236
		pier.beam(_edge(i,s*0.716,0.061),_edge(i+1,s*0.716,0.061),0.042,0.059,Color("71eafa"))
		pier.glow = 0.0
		if i % 4 == 0:
			var q := _edge(i,s*0.756,0.08)
			pier.box(q,Vector3(0.156,0.097,0.151),BRASS)
			pier.box(q + Vector3.UP*0.069,Vector3(0.107,0.047,0.108),GILT)
			pier.box(q + Vector3.DOWN*0.29,Vector3(0.251,0.453,0.247),Color("943e29"))
			pier.box(q + Vector3.DOWN*0.476,Vector3(0.313,0.072,0.309),BRASS)

func _festival(i: int) -> void:
	var salt := .49+.353*cos(i*237.427)
	var stone := Color("deb38f").lerp(Color("ffe3b7"),salt)
	for j in 3:
		var side := (j*2.0-3.0)*.241
		_floor(i,side+.004,side+.478,.043,stone.darkened(.012*j),.009)
	for s: float in [-1.0,1.0]:
		_wall(i,s*.761,.031,-.117,Color("a3471f"))
		pier.beam(_edge(i,s*.754,.029),_edge(i+1,s*.754,.029),.104,.112,BRASS)
		pier.beam(_edge(i,s*.748,.084),_edge(i+1,s*.748,.084),.091,.044,GILT)
		if i%4==0:
			pier.box(_edge(i,s*.753,.091),Vector3(.092,.063,.084),CREAM)

func _mosaic(i: int) -> void:
	var pearl := Color("ffeabe").lerp(Color("fff2da"),.51+.47*sin(i*4.17))
	_floor(i,-.718,.718,.061,pearl)
	for side: float in [-1.,1.]:
		_wall(i,side*.708,.059,-.146,Color("327b70"))
		pier.beam(_edge(i,side*.779,.038),_edge(i+1,side*.779,.038),.148,.093,Color("12594d"))
		for j in 2:
			var s := i+j*.5
			var gold := (i*2+j)%5==0
			var tint := GILT if gold else Color("1eae9b").lerp(Color("82e4ae"),.506+.37*cos(14.134*s))
			pier.beam(_edge(s+.009,side*.777,.082),_edge(s+.487,side*.777,.082),.126,.073,tint)
		pier.beam(_edge(i,side*.683,.064),_edge(i+1,side*.683,.064),.063,.07,Color("db9337"))
		if land.is_river(land.path[i].lerp(land.path[i+1],.5)):
			# Keep a level walking surface above the stone arch. Close-fitting
			# offsets follow both bends instead of a straight decorative span.
			var at:=_edge(i+.5,.81*side,.147)
			pier.beam(_edge(i,side*.808,.146),_edge(i+1,side*.808,.146),.145,.139,Color("dcbd91"))
			pier.beam(_edge(i,side*.813,.218),_edge(i+1,side*.813,.218),.162,.051,Color("ffedd1"))
			pier.box(at,Vector3(.186,.177,.188),Color("226e68"),Basis(Vector3.UP,.658))
			pier.box(at+Vector3.UP*.111,Vector3(.146,.061,.151),GILT,Basis(Vector3.UP,.658))
			pier.beam(_edge(i,side*.779,-.17),_edge(i+1,side*.779,-.17),.146,.34,Color("f1e0bb"))
			pier.beam(_edge(i,side*.836,-.286),_edge(i+1,side*.836,-.286),.077,.086,GILT)

func _truffle(i: int) -> void:
	var tint := Color("321920").lerp(Color("6e3435"),0.65+sin(i*41.373)*0.18)
	_floor(i,-0.773,0.773,0.043,tint,0.027)
	for s in [-1.0,1.0]:
		_wall(i,s*0.773,0.043,-0.091,COCOA)
		for j in 2:
			var t := i + j * 0.5
			var cap := Color("673024").lerp(Color("a9572f"),0.422+sin(i*5.199+j)*0.36)
			pier.beam(_edge(t+0.011,s*0.771,0.083),_edge(t+0.489,s*0.771,0.083),0.161,0.165,COCOA)
			pier.beam(_edge(t+0.027,s*0.771,0.137),_edge(t+0.471,s*0.771,0.137),0.142,0.092,cap)
		if i % 2 == 0:
			pier.beam(_edge(i+0.036,s*0.771,0.11),_edge(i+0.202,s*0.771,0.11),0.179,0.141,BRASS)
			pier.box(_edge(i+0.119,s*0.771,0.185),Vector3(0.076,0.054,0.077),GILT)
