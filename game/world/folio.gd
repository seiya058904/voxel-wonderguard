extends "res://world/story_figures.gd"
## A playable pop-up folio. The x-z ground remains level and clean for
## placement; the fore edge, page stacks and leather boards bow into a spine.
const DESK := -2.152
const INK_Y := -0.456
const LEATHER := Color("711c26")
const CLARET := Color("991530")
const SCARLET := Color("c82431")
const CREAM := Color("f4dcaf")
const IVORY := Color("fff2d0")
const FIBRE := Color("d4a675")
const INK := Color("1b2077")
const LAPIS := Color("294abe")
const DARK_INK := Color("161443")
const MOSS := Color("688c32")
const PINE := Color("1e714a")
const FERN := Color("4d9b42")
const BLUSH := Color("ef7299")
const PETAL := Color("ffa7bc")
const Vellum := preload("res://world/vellum.gdshader")
const Origami := preload("res://world/origami.gdshader")
const Drift := preload("res://world/drift.gdshader")

var twist: Node3D
var river := Voxels.new()
var paper_mat := ShaderMaterial.new()
var folded := Faces.new()
var flock: Array[MeshInstance3D] = []
var drifting: Node3D
var minute: Node3D
var dial_frame := Transform3D.IDENTITY

func _draw(_torrent: Material) -> void:
	tabletop(DESK,false)
	paper_mat.shader = Vellum
	_stack()
	_page()
	_vial()
	_castle()
	_hamlets()
	_scriptorium()
	_scraps()
	_figures()
	_gilded_margins()
	folded.attach(root,"Folded leaves",paper_mat)
	folded = null

func animate(t: float) -> void:
	super.animate(t)
	_wind_figurines(t)
	if twist:
		twist.rotation.z = t * 0.633 + 0.318
	if minute:
		minute.transform = dial_frame*Transform3D(Basis(Vector3.UP,-.803-t*TAU/60.),Vector3.ZERO)
	for i in flock.size():
		var angle := t*0.317 - i*0.217
		var p := Vector3(8.333 + sin(angle)*3.471,1.769+i*0.343+0.178*cos(t*2.671+i),
			-9.348 + cos(angle)*1.137 + i*0.276)
		var yaw := atan2(-1.137*sin(angle), -3.471*cos(angle)) + 0.148
		flock[i].transform = Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,sin(angle)*0.267),p)

func set_quality(q: int) -> void:
	super.set_quality(q)
	if drifting:
		drifting.visible = q > 0

func _stack() -> void:
	var leaves := Faces.new()
	var total := 120
	for j in 15:
		var cover := j == 14
		var w := 15.651 if cover else 14.878 + j*0.018 + rng.randf_range(-0.006,0.047)
		var dz := 0.317 if cover else j * 0.011
		var thick := 0.249 if cover else 0.108
		var paper := CREAM.lerp(IVORY, rng.randf_range(0.13,0.85)) if not cover else LEATHER
		for i in total:
			var xa := (i/float(total) * 2.0 - 1.0) * w
			var xb := ((i+1)/float(total) * 2.0 - 1.0) * w
			var left := _leaf(xa,j,dz)
			var right := _leaf(xb,j,dz)
			var far_a := Vector3(left.x,left.y,-left.z)
			var far_b := Vector3(right.x,right.y,-right.z)
			if j < 7:
				for vertex in [0,1]:
					var pt := far_a if vertex == 0 else far_b
					var fold := smoothstep(-2.29,-1.08,pt.x) * (1.0 - smoothstep(5.76,6.84,pt.x))
					pt.y = lerpf(pt.y,minf(pt.y,-0.843-j*0.032),fold)
					if vertex == 0:
						far_a = pt
					else:
						far_b = pt
			var drop := Vector3.DOWN * thick
			leaves.quad(far_a,far_b,right,left,paper)
			leaves.quad(left,right,right+drop,left+drop,paper,0.354 if not cover else 0.17)
			leaves.quad(far_b,far_a,far_a+drop,far_b+drop,paper,0.351)
			if i == 0:
				leaves.quad(far_a,left,left+drop,far_a+drop,paper,0.37)
			elif i == total-1:
				leaves.quad(right,far_b,far_b+drop,right+drop,paper,0.371)
			if j in [2,7,12,14]:
				var p := left + Vector3(0,-thick*0.677,0.016)
				var q := right + Vector3(0,-thick*0.677,0.016)
				blocks.beam(p,q,0.032 if cover else 0.017,0.043 if cover else 0.016,
					GOLD if cover else FIBRE)
	leaves.attach(root,"Bound pages",paper_mat)
	# Gilded corner protectors and a raised hinge emerge from below the leaves.
	for x in [-1,1]:
		for z in [-1,1]:
			var p := _leaf(15.511*x,14,0.317)
			p.z *= z
			blocks.put(p.x,-1.709,p.z,0.329,0.307,0.487,BRASS)
			blocks.put(p.x,-1.552,p.z,0.423,0.091,0.557,GOLD)
			blocks.put(p.x-x*0.696,-1.531,p.z,1.631,0.067,0.269,GOLD)
			blocks.put(p.x,-1.538,p.z-z*0.719,0.271,0.081,1.651,GOLD)
			for j in 4:
				var a := j*PI/6.0
				var c := p + Vector3(-x*cos(a)*0.891,0,-z*sin(a)*0.896)
				blocks.put(c.x,-1.383,c.z,0.139,0.108,0.139,GOLD,Basis(Vector3.UP,0.784))
			blocks.put(p.x,-1.358,p.z,0.191,0.085,0.19,Color("4f9da2"),Basis(Vector3.UP,0.784))
			var prev := Vector3.ZERO
			for j in 27:
				var u := j/26.0
				var r := 0.842*(1.0-u*0.81)
				var a := PI*(0.167+u*2.476)
				var t := Vector3(p.x-x*(0.871+cos(a)*r),-1.421,p.z-z*(0.877+sin(a)*r))
				if j:
					blocks.beam(prev,t,0.063-u*0.037,0.087,GOLD)
				prev = t
	for x: float in [-12.76,-9.98,-3.233,3.219,8.776,11.909]:
		var j := 4 if x<0 else 8
		var lip := _leaf(x,j,j*0.011)
		var wax := CLARET if j==4 else Color("22616b")
		blocks.box(lip+Vector3(0,-0.076,0.067),Vector3(0.638,0.097,0.314),wax)
		blocks.box(lip+Vector3(0,-0.197,0.201),Vector3(0.641,0.368,0.063),wax)
		blocks.box(lip+Vector3(0,-0.337,0.201),Vector3(0.437,0.437,0.062),wax,Basis(Vector3.BACK,PI*0.25))
		flat_star(lip+Vector3(0,-0.233,0.258),0.286,GOLD)
		# The gilt braid runs around each heraldic tab. Two long silk
		# tails hang down the page block either side of the ink spill.
		for s: float in [-1.,1.]:
			blocks.box(lip+Vector3(.28*s,-.229,.241),Vector3(.041,.341,.021),GOLD)
			blocks.box(lip+Vector3(.14*s,-.502,.239),Vector3(.036,.39,.022),GOLD,Basis(Vector3.BACK,-.785*s))
		if absf(x)<4.:
			for k in 9:
				var y := -.692-k*(.099 if j==4 else .063)
				var w := .43-.071*maxi(0,k-5)
				blocks.sway = .009*k
				var p := lip+Vector3(.052*sin(k*.87),y,.235+.041*k)
				blocks.box(p,Vector3(w,.129,.071),wax)
				blocks.box(p+Vector3.BACK*.042,Vector3(w*.28,.134,.031),GOLD)
			blocks.sway = 0.
	for x in [-1,1]:
		blocks.put(x*15.571,-1.566,0,0.143,0.153,16.481,LEATHER)
		blocks.put(x*15.649,-1.53,0,0.032,0.033,15.979,GOLD)
	blocks.put(0,-1.945,0,1.65,0.357,17.441,LEATHER)
	blocks.put(0,-2.061,0,1.068,0.166,17.516,BRASS)

func _leaf(x: float, j: int, extra: float) -> Vector3:
	var a := absf(x)
	var curl := exp(-a * 0.571)
	var z := 8.286 + 1.037 * exp(-pow((a-5.21)/5.27,2.0)) - 0.274 * curl + extra
	z += 0.13*cos(x*0.761+0.467)+0.021*cos(2.137*x+j*1.053)+0.047*sin(x*0.779+j*0.517)
	# Recess the inner leaves behind the ink curtain, including the cover.
	z -= 0.382*(1.0-smoothstep(0.915,1.47,a))
	var y := -0.075 - 0.106 * j - curl * (0.946 - j * 0.038)
	y += sin(a * 0.267) * minf(0.273,j * 0.057)
	y += minf(j*0.014,0.074)*cos(x*0.714+0.047*j)
	return Vector3(x,y,z)

func _page() -> void:
	var paper := Faces.new()
	var run := Faces.new()
	for z in range(-Layout.EXTENT.y,Layout.EXTENT.y):
		for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
			var h := layout.tile(x,z)
			var xy := Layout.centre(x,z)
			var p := Vector3(xy.x,0,xy.y)
			if h == Layout.VOID:
				continue
			if h == Layout.BED:
				run.top(p + Vector3.UP*INK_Y,0.502,0.502,Color.WHITE)
				if layout.tile(x,z+1) == Layout.VOID:
					_spill(p + Vector3(0,INK_Y,0.249),0.493,DESK+0.023)
				continue
			var ink := CREAM.lerp(IVORY,rng.randf_range(0.176,0.587))
			paper.top(p,0.5,0.5,ink,0.018)
			for d: Vector2i in NEIGHBORS:
				var bed := layout.tile(x+d.x,z+d.y)
				if bed == 0:
					continue
				var n := Vector3(d.x,0,d.y)
				var a := p + n * 0.25
				var l := n.cross(Vector3.UP)*0.25
				var lip := minf(1.139, -_leaf(xy.x,0,0.0).y + 0.052)
				if xy.y < -6.7 and xy.x > -2.26 and xy.x < 6.89:
					lip = 0.962
				var dy := Vector3.DOWN * (0.974 if bed == Layout.BED else lip)
				paper.quad(a+l,a-l,a-l+dy,a+l+dy,CREAM,0.253)
				if bed != Layout.BED:
					continue
				for i in 3:
					var mid := a + l * ((i-1)*0.68) + n * rng.randf_range(0.009,0.076)
					var w := rng.randf_range(0.084,0.16)
					var top := rng.randf_range(-0.15,-0.024)
					blocks.box(mid + Vector3.UP * (top-0.298),Vector3(w,0.59,w),FIBRE.lerp(IVORY,rng.randf()))
				if layout.road2_at(x,z)>1.79 and rng.randf() < 0.67:
					_bush(a - n*0.156,0.176,FERN)
	var ink_mat := glaze(0)
	paper.attach(root,"Vellum",paper_mat)
	# A fluted meniscus joins the inkwell stream to the grain of the desk.
	_ink_pool(run,0.043,9.445,1.794,1.179,64)
	for drop: Vector4 in [
		Vector4(-2.167,9.248,0.206,0.156), Vector4(-2.474,9.141,0.097,0.063),
		Vector4(-1.721,10.318,0.115,0.079), Vector4(-1.478,10.614,0.204,0.131),
		Vector4(-1.229,10.866,0.077,0.054), Vector4(-0.482,11.126,0.163,0.122),
		Vector4(0.239,10.967,0.082,0.067), Vector4(0.689,10.631,0.142,0.137),
		Vector4(1.557,10.238,0.254,0.168), Vector4(2.081,10.671,0.112,0.083),
		Vector4(2.067,9.518,0.128,0.106)
	]:
		_ink_pool(run,drop.x,drop.y,drop.z,drop.w,10)
	run.attach(root,"The inkwell river",ink_mat)
	# Three ledges line up with the actual meanders of the channel.
	var lip:=Vector3(3.416,1.802,-8.109)
	for i in 3:
		var dir:=Vector3(-.811,0,.558) if i<2 else Vector3(-.431,.0,.921)
		var bottom:=1.213-.593*i if i<2 else INK_Y
		var dx:=.523+.163*i
		_spill(lip,dx*1.876,bottom,dir)
		var bed:=lip+dir*.983
		bed.y=bottom
		var spin:=Basis(Vector3.UP,atan2(dir.x,dir.z))
		river.box(bed,Vector3(dx*1.879,.169,1.071),INK,spin)
		if i<2:
			blocks.box(bed-Vector3.UP*1.241,Vector3(dx*1.976,2.267,1.106),FIBRE,spin)
			for side:float in [-1.,1.]:
				for j in 5:
					var ledge:=bed+spin*Vector3(side*(dx+.134+.123*sin(3.173*i+j*1.837)),0.,(j-2.)*.238)
					var h:=.353+.309*sin(.943*i+j*1.773)
					blocks.box(ledge+Vector3(0,h-1.341,0),Vector3(.365,2.621,.349),CREAM.lerp(FIBRE,j/5.),spin)
					_bush(ledge+Vector3.UP*(h-.041),.285,PINE)
			lip=bed+dir*.444
		else:
			river.box(bed-dir*.387,Vector3(.726,.191,.765),INK,spin)
	river.attach(root,"Waterfall of ink",ink_mat)
	river = null

func _ink_pool(surface: Faces, x: float, z: float, rx: float, rz: float, sides: int) -> void:
	var centre := Vector3(x,DESK + minf(0.042,rz*0.21),z)
	var last := Vector3.ZERO
	var base := Vector3(x,DESK-0.005,z)
	for i in sides+1:
		var a := i*TAU/sides
		var r := 1.0 + 0.093*sin(a*4.0+x) + 0.051*cos(a*7.0-z) + 0.027*sin(a*11.0)
		var edge := Vector3(rx*cos(a),0,rz*sin(a))*r
		if i:
			surface.triangle(centre,centre+last,centre+edge,INK)
			surface.quad(centre+edge,centre+last,base+last*1.042,base+edge*1.042,INK)
		last = edge

func _spill(lip: Vector3, w: float, bottom: float, outward := Vector3.BACK) -> void:
	var count := ceili(w/0.12)
	var n := outward.normalized()
	var dx := n.cross(Vector3.UP)
	for i in count:
		var a := lip + dx * ((i+0.5)/count - 0.5)*w
		var drop := rng.randf_range(0.112,0.173)
		var b := a + n*0.341 + Vector3.DOWN*0.086
		var c := b + n*0.119 + Vector3.DOWN*0.251
		var d := c + n*0.111
		d.y = bottom
		river.beam(a,b,w/count+0.009,drop,INK)
		river.beam(b,c,w/count+0.009,drop,INK)
		river.beam(c,d,w/count+0.009,drop,INK)
		blocks.glow = rng.randf_range(0.271,1.621)
		blocks.box(d,Vector3(0.184,0.149,0.211),Color("4679df"))
		blocks.glow = 0

func _vial() -> void:
	# Axis lies along the outward stream, with the octagonal lip tipped down.
	var mouth := Vector3(3.426,2.009,-8.129)
	var away := Vector3(0.811,0.18,-0.558).normalized()
	var radial := away.cross(Vector3.UP).normalized()
	var axis := Basis(radial,away,radial.cross(away))
	blocks.frame = Transform3D(axis,mouth)
	for i in 11:
		var r := [0.653,0.699,0.561,0.557,0.708,0.901,1.041,1.123,1.198,1.213,1.249][i] as float
		var band := GOLD if i in [0,1,4,6] else INK
		tube(Transform3D(Basis.IDENTITY,Vector3.UP * i*0.133),r,0.141,0.121,band)
	for i in 7:
		disk(Vector3.UP * (1.445+i*0.227),1.25 - maxf(i-4,0)*0.031,0.231,INK.lerp(DARK_INK,0.258+0.097*i))
	for signum in [-1.0,1.0]:
		blocks.put(signum*0.394,2.111,1.182,0.101,1.527,0.073,LAPIS)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*2.81),1.19,0.114,0.154,BRASS)
	blocks.put(0,2.008,1.238,1.056,0.973,0.097,FIBRE)
	blocks.put(0,2.008,1.297,0.899,0.817,0.044,IVORY)
	flat_star(Vector3(0,2.008,1.339),0.634,INK)
	blocks.frame = Transform3D.IDENTITY
	# The neck tips just above the cut in a stack of mossy paper rocks.
	for i in 10:
		var axis2:=Basis(Vector3.UP,i*TAU/10.)
		var rock:=Vector3(4.816,.0,-8.836)+axis2*Vector3(.0,.0,1.293)
		var h:=.694+.426*(.5+.5*sin(4.93*i))
		blocks.box(rock+Vector3(0,h*.5-.83,0),Vector3(.898,h+1.663,.936),FIBRE.lerp(CREAM,.574+.413*sin(1.9*i)),axis2)
		blocks.box(rock+Vector3(0,h,0),Vector3(.923,.157,.947),MOSS,axis2)
		_bush(rock+Vector3(0,h+.081,0),.316,PINE)
	blocks.put(4.813,.371,-8.849,2.639,1.347,2.438,FIBRE)
	blocks.put(4.536,-0.213,-8.247,2.344,0.443,1.893,CREAM)
	blocks.put(4.536,0.067,-8.247,2.216,0.176,1.86,MOSS)
	for j in 14:
		var b := Basis(Vector3.UP,j*TAU/14.0)
		var p := Vector3(4.637,0.061,-8.283) + b*Vector3(0,0,1.16)
		var tint := CREAM.lerp(FIBRE,rng.randf())
		blocks.box(p,Vector3(0.597,rng.randf_range(0.266,0.493),0.416),tint,b)
		_bush(p+Vector3.UP*0.092,0.371,FERN)

func _bush(p: Vector3, r: float, col: Color) -> void:
	for i in 4:
		var h := r * rng.randf_range(0.451,1.167)
		var offset := Vector3(sin(i*1.53)*r*0.331,h*0.42,cos(i*1.53)*r*0.393)
		blocks.box(p+offset,Vector3(r*0.741,h,r*0.768),col.lerp(MOSS,rng.randf()))

func _castle() -> void:
	var citadel := Transform3D(Basis(Vector3.UP,0.214),Vector3(-7.994,0,-6.393))
	blocks.frame = citadel
	blocks.put(0,0.213,-0.178,6.716,0.489,2.281,FIBRE)
	blocks.put(0,0.492,-0.176,6.739,0.137,2.319,IVORY)
	blocks.put(0,1.218,-0.38,5.166,1.59,1.621,CREAM)
	blocks.put(0,1.137,-0.164,2.117,2.271,2.66,CREAM)
	blocks.put(0,2.276,-0.173,2.294,0.156,2.736,IVORY)
	blocks.put(0,2.173,-0.151,2.229,0.081,2.744,GOLD)
	disk(Vector3(0,-0.004,1.303),1.011,0.061,CLARET,16)
	tube(Transform3D(Basis.IDENTITY,Vector3(0,0.014,1.303)),1.033,0.042,0.067,GOLD,16)
	for j in 7:
		blocks.put((j-3)*0.327,2.441,1.15,0.184,0.247,0.183,IVORY)
	# The stone arch deliberately meets the bookmark at ground level.
	blocks.put(0,0.63,1.214,1.271,1.289,0.136,LEATHER)
	for j in range(-4,5):
		var h := 1.019 + sqrt(maxf(0.0,0.423 - j*j*0.019))
		blocks.put(j*0.129,h*0.5,1.32,0.121,h,0.139,WOOD if j%2 else OAK)
		blocks.glow = 0.935
		blocks.put(j*0.134,h*0.5,1.403,0.024,h,0.037,Color("ffb12b"))
		blocks.glow = 0
	for k in 11:
		var angle := (k+0.5)*PI/11.0
		var arch := Basis(Vector3.BACK,angle)
		var p := Vector3(cos(angle)*0.739,1.016+sin(angle)*0.739,1.39)
		blocks.box(p,Vector3(0.279,0.207,0.248),IVORY if k%2 else FIBRE,arch)
		blocks.box(p+Vector3.BACK*0.125,Vector3(0.122,0.195,0.084),GOLD,arch)
	for y in [0.247,0.986]:
		blocks.put(0,y,1.441,1.174,0.091,0.068,BRASS)
		for i in range(-3,4):
			blocks.put(i*0.173,y,1.475,0.058,0.054,0.054,GOLD)
	for s in [-1,1]:
		blocks.put(0.744*s,0.563,1.393,0.254,1.134,0.235,IVORY)
		blocks.put(0.741*s,1.149,1.388,0.307,0.147,0.232,GOLD)
		blocks.put(0.741*s,0.137,1.388,0.331,0.287,0.26,FIBRE)
		lantern(Vector3(s*0.871,0.778,1.529),0.781)
		for i in 5:
			blocks.put(s * (1.353+i*0.296),2.101,0.361,0.183,0.32,0.241,IVORY)
		var p := Vector3(s*2.227,1.547,0.566)
		blocks.box(p,Vector3(0.763,1.149,0.136),CLARET)
		blocks.box(p+Vector3.UP*0.584,Vector3(0.962,0.083,0.142),GOLD)
		for side in [-1,1]:
			blocks.box(p+Vector3(side*0.352,0,0.078),Vector3(0.048,1.151,0.046),GOLD)
			blocks.box(p+Vector3(side*0.217,-0.601,0.031),Vector3(0.276,0.24,0.122),SCARLET)
		flat_star(p+Vector3.BACK*0.121,0.537,GOLD)
	bell(Vector3(0,1.973,1.392),0.866)
	for t: Vector4 in [
		Vector4(-3.131,0.278,0.551,1.913),Vector4(-1.497,0.913,0.54,2.566),
		Vector4(1.444,0.834,0.557,2.744),Vector4(3.039,-0.116,0.534,2.173),
		Vector4(-2.42,-0.88,0.549,3.218),Vector4(2.131,-0.941,0.456,3.336),
		Vector4(-0.638,-0.69,0.697,4.077),Vector4(0.697,-0.479,0.537,3.164)
	]:
		_turret(t.x,t.y,t.z,t.w)
	_belfry()
	blocks.frame = Transform3D.IDENTITY
	accent(citadel*Vector3(0,1.327,2.29),2.67,2.611,Color("ffb632"))

func _belfry() -> void:
	# A little illuminated clock over the drawbridge, backed by the tallest
	# red steeple. The blue face echoes the poured ink crossing the page.
	var wall := blocks.frame
	for i in range(-4,5):
		var h := 1.35-.198*absi(i)
		blocks.put(.213*i,2.26+h*.5,.774,.215,h,.439,CREAM)
		blocks.put(.213*i,2.26+h,.774,.219,.137,.617,CLARET)
		blocks.put(.213*i,2.34+h,.794,.218,.052,.624,GOLD)
	blocks.frame = wall*Transform3D(Basis(Vector3.RIGHT,PI*.5),Vector3(0,2.872,1.147))
	disk(Vector3.ZERO,.564,.308,LEATHER)
	disk(Vector3.UP*.182,.521,.108,GOLD)
	disk(Vector3.UP*.253,.452,.08,LAPIS)
	for j in 12:
		var axis := Basis(Vector3.UP,j*TAU/12.)
		blocks.box(axis*Vector3(0,.306,-.373),Vector3(.046,.043,.093),IVORY,axis)
	blocks.beam(Vector3.UP*.331,Vector3(-.156,.331,-.192),.073,.049,GOLD)
	dial_frame = blocks.frame
	var hand := Voxels.new()
	hand.put(0,.369,-.122,.063,.051,.464,GOLD)
	hand.put(0,.381,-.291,.093,.061,.087,IVORY,Basis(Vector3.UP,.785))
	minute = hand.attach(root,"Belfry minute hand",material,false)
	disk(Vector3.UP*.402,.066,.082,IVORY,8)
	blocks.frame = wall
	for s: float in [-1.,1.]:
		blocks.put(.811*s,1.774,1.284,.195,.813,.162,FIBRE)
		blocks.put(.811*s,1.863,1.383,.117,.51,.069,LAPIS)
		blocks.put(.811*s,1.836,1.433,.129,.134,.051,GOLD,Basis(Vector3.BACK,.785))
		blocks.put(1.471*s,1.399,1.478,.749,.117,.174,GOLD)
		blocks.put(1.471*s,1.089,1.461,.572,.617,.099,LAPIS)
		flat_star(Vector3(1.471*s,1.149,1.532),.364,IVORY)
		for k in 4:
			blocks.put(1.471*s,.749-k*.081,1.459,.557-k*.131,.11,.126,INK if k else GOLD)

func _turret(x: float, z: float, r: float, h: float) -> void:
	var prev := blocks.frame
	blocks.frame = prev * Transform3D(Basis.IDENTITY,Vector3(x,0,z))
	var rows := ceili(h / 0.199)
	var dy := h/rows
	for i in rows:
		var b := CREAM.lerp(IVORY,rng.randf_range(0.21,0.876))
		var w := r * (1.0 + (0.058 if i%6 == 0 else 0.0))
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*(i+0.5)*dy),w,dy+0.003,0.104,b,8)
	for j in 4:
		var plane := blocks.frame
		blocks.frame = plane * Transform3D(Basis(Vector3.UP,j*PI*0.5),Vector3.ZERO)
		blocks.put(0,h*0.762,r+0.014,r*0.421,0.564,0.075,FIBRE)
		blocks.glow = 2.67
		blocks.put(0,h*0.762,r+0.059,r*0.283,0.421,0.057,LAMP)
		blocks.glow = 0
		blocks.put(0,h*0.762+0.211,r+0.059,r*0.282,0.122,0.079,GOLD,Basis(Vector3.BACK,PI*0.25))
		blocks.put(0,h*0.762-0.252,r+0.084,r*0.577,0.084,0.124,IVORY)
		blocks.put(0,h*0.762,r+0.094,r*0.048,0.454,0.042,BRASS)
		blocks.frame = plane
	for y in [0.144,h-0.106]:
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*y),r+0.119,0.156,0.157,IVORY,8)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*h),r+0.122,0.105,0.137,GOLD,8)
	var height := r*(3.113 if h > 3. else 2.517)
	for i in 13:
		var u := (i+0.5)/13.0
		var ring := r*(1.294 - pow(u,0.824)*1.269)
		var tint := SCARLET.lerp(CLARET,0.127 + 0.519 * sin(PI*u))
		if i%3 == 0:
			tint = tint.darkened(0.123)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*(h+height*u+0.117)),ring,height/13.0 + 0.022,0.096,tint,8)
	for i in 4:
		var arm := Basis(Vector3.UP,i*PI*0.5+0.397)
		var a := arm * Vector3(0,h+0.109,r*1.27)
		var b := Vector3(0,h+height+0.091,0)
		blocks.beam(a,b,0.034,0.034,BRASS)
	# Pendants hang below the corner corbels in the lantern gallery.
	for i in 8:
		var rot:=Basis(Vector3.UP,i*PI*.25+.391)
		blocks.box(rot*Vector3(0,h-.247,r),Vector3(.127,.379,.17),FIBRE,rot*Basis(Vector3.RIGHT,.214))
		blocks.box(rot*Vector3(0,h+.107,r+.09),Vector3(.173,.217,.162),IVORY,rot)
		blocks.box(rot*Vector3(0,h+.217,r+.09),Vector3(.186,.076,.177),GOLD,rot)
	var peak := h+height+0.121
	blocks.put(0,peak,0,0.153,0.197,0.153,GOLD)
	blocks.put(0,peak+0.123,0,0.089,0.183,0.087,GOLD)
	if absf(x)>2.037 or h>3.9:
		blocks.put(0,peak+0.313,0,0.044,0.837,0.044,BRASS)
		for i in 9:
			var f := (i+0.5)/9.0
			blocks.sway = -1.-f*.467
			var pennant:=Vector3(f*.966,peak+.463+cos(f*TAU)*.046,sin(f*6.)*.077)
			for s:float in [-1.,1.]:
				var c:=pennant+Vector3(.0,s*(.109+maxf(f-.538,.0)*.13),.0)
				blocks.box(c,Vector3(.148,.244-.119*f,.094),SCARLET if f<.5 else CLARET)
				blocks.box(pennant+Vector3(.0,s*.22,.0),Vector3(.167,.038,.084),GOLD)
		blocks.sway=.0
		blocks.put(0,peak+.793,0,.119,.119,.119,GOLD,Basis(Vector3.BACK,.783))
		blocks.sway = 0
	blocks.frame = prev

func _portal(base:Vector3,_yaw:float)->void:
	var gate:=framing(base+Vector3(-.421,.0,-.636),.371)
	threshold(gate,3.83,3.691)
	blocks.frame=gate
	blocks.put(.0,.007,.156,1.763,.039,1.693,CLARET)
	blocks.put(.0,.054,.127,1.777,.037,.103,GOLD)
	for j in 19:
		var turn:=Basis(Vector3.BACK,(j-9)*.171)
		var q:=Vector3.UP*1.201+turn*Vector3(0,1.974,.0)
		var shade:=CREAM if j%2 else FIBRE
		blocks.box(q,Vector3(.467,.347,.491),shade,turn)
		blocks.box(q+Vector3.BACK*.221,Vector3(.414,.189,.134),IVORY,turn)
	for s:float in [-1.,1.]:
		for j in 7:
			var axis:=Basis(Vector3.UP,-s*(.561-.163*cos(4.17*j)))
			var center:=Vector3(s*(1.96+.136*sin(1.641*j)),.104+j*.177,-.137)
			blocks.box(center,Vector3(.691,.247,.336),FIBRE,axis)
			blocks.box(center+axis*Vector3(.121*s,.021,.183),Vector3(.76,.181,.122),IVORY,axis)
		blocks.put(1.616*s,.276,.077,.316,.644,.272,INK)
		blocks.put(1.616*s,.62,.077,.351,.081,.291,GOLD)
	blocks.frame=Transform3D.IDENTITY
	accent(gate*Vector3(.0,.926,.474),1.917,2.113,Color("6841ee"))

func _hamlets() -> void:
	_cottage(Vector3(-13.571,0,-0.766),0.611,0.691,0)
	_cottage(Vector3(-13.374,0,5.458),0.817,0.511,1)
	_cottage(Vector3(10.616,0,7.307),0.894,-0.381,1)
	_cottage(Vector3(13.324,0,5.576),0.786,-0.417,2)
	for tree: Vector4 in [
		Vector4(-13.79,-6.26,0.723,0),Vector4(-12.706,-6.687,1.15,0),
		Vector4(-11.884,-6.938,0.757,0),Vector4(-11.754,-5.406,0.667,1),
		Vector4(-13.187,-5.366,0.617,1),Vector4(-5.635,-7.769,0.731,0),
		Vector4(-3.586,-7.384,0.974,0),Vector4(-2.614,-7.136,0.676,0),
		Vector4(-3.601,-6.457,0.53,1),Vector4(3.981,-6.837,0.552,0),
		Vector4(5.89,-6.85,0.752,0),Vector4(6.722,-7.516,0.82,0),
		Vector4(8.641,-6.013,0.641,1),Vector4(10.491,-6.983,0.921,0),
		Vector4(12.61,-5.712,0.671,0),Vector4(13.839,-3.354,0.461,0),
		Vector4(13.819,3.95,.468,0),Vector4(12.441,5.541,0.676,1),
		Vector4(11.597,7.469,0.601,0),Vector4(5.476,7.848,0.714,1),
		Vector4(-6.461,7.931,0.56,0),Vector4(-14.246,4.354,0.618,0),
		Vector4(-13.587,4.297,.456,1),Vector4(-14.113,-1.505,.43,0)
	]:
		_tree(Vector3(tree.x,0,tree.y),tree.z,tree.w>0.5)
	for home in layout.props:
		for j in 9:
			var theta := j * TAU / 9.0
			var p := Vector2(home.x,home.y) + Vector2(cos(theta),sin(theta)) * (home.z + rng.randf_range(-0.162,0.093))
			if layout.surface(p) != 0.0 or layout.road_distance_squared(p) < 1.169:
				continue
			var at := Vector3(p.x,0,p.y)
			_bush(at,rng.randf_range(0.131,0.339),FERN)
			if j % 3:
				_roses(at + Vector3(0.067,0,0.128))
	for j in range(1,layout.path.size()-1):
		var a := layout.path[j-1]
		var b := layout.path[j]
		if layout.is_river(a) == layout.is_river(b):
			continue
		var n := a.direction_to(b).orthogonal()
		for signum in [-1.0,1.0]:
			var q: Vector2 = a.lerp(b,0.479) + n * signum * 0.786
			var post := Vector3(q.x,0,q.y)
			blocks.box(post+Vector3.UP*0.214,Vector3(0.118,0.61,0.117),BRASS)
			blocks.box(post+Vector3.UP*0.128,Vector3(0.217,0.182,0.218),GOLD)
			lantern(post + Vector3.UP*.389,.604)
	_atlas()
	# Fine edge growth stays within the outside half-cell of the pages.
	for j in 168:
		var p := Vector2(rng.randf_range(-14.36,14.36),rng.randf_range(-8.02,8.41))
		if absf(p.x) < 1.713 or layout.surface(p) != 0.0 or layout.road_distance_squared(p)<2.183:
			continue
		var inset := 14.36-absf(p.x) if absf(p.x)>13.728 else 8.142-absf(p.y)
		if inset>0.451:
			continue
		var dir := Vector2(signf(p.x),0) if absf(p.x)>13.728 else Vector2(0,signf(p.y))
		while layout.surface(p + dir*0.114) == 0.0:
			p += dir*0.114
		var q := Vector3(p.x,0,p.y)-Vector3(dir.x,0,dir.y)*0.147
		_bush(q,rng.randf_range(0.19,0.327),PINE)
		_roses(q + Vector3(dir.y,0,-dir.x)*0.106)
	for j in 9:
		var p := Vector3(-11.938+j*0.521,0.021,7.794+j*0.058)
		_bush(p,rng.randf_range(0.173,0.321),FERN)
		if j%3:
			_roses(p+Vector3(0.177,0,0.127))
	fence(Vector3(-12.141,0,7.887),Vector3(-8.032,0,8.318),6)
	fence(Vector3(7.423,0,8.358),Vector3(9.228,0,8.273),3)

func _atlas() -> void:
	# A continuous illustrated map under the ribbon. Mountains, pines and
	# gilt winds are pen strokes, not isolated pads for the defenders.
	var ochre := Color("c7905c")
	for legend: Vector4 in [
		Vector4(-7.496,2.307,0.887,0.163),Vector4(-4.789,-2.137,1.118,-0.169),
		Vector4(3.927,2.245,0.746,-0.04),Vector4(9.886,-1.141,0.577,0.812)
	]:
		var axis := Basis(Vector3.UP,legend.w).scaled(Vector3(legend.z,1,legend.z))
		blocks.frame = Transform3D(axis,Vector3(legend.x,0.009,legend.y))
		for j in 5:
			var x := 0.553*j-1.059
			var h := 0.49+0.196*cos(j*2.487+legend.x)
			var z := 0.218+0.214*cos(j*3.43)
			var peak := Vector3(x,0,z-h)
			blocks.beam(peak,Vector3(x-h*0.527,0,z),0.027,0.012,ochre)
			blocks.beam(peak,Vector3(x+h*0.617,0,z),0.032,0.012,ochre)
			blocks.beam(peak,Vector3(x-h*0.084,0,z-h*0.383),0.019,0.012,FIBRE)
			for k in 3:
				var d := h*(0.399+0.223*k)
				blocks.beam(peak+Vector3(0.046,0,d),peak+Vector3(d*0.349,0,d-0.067),0.019,0.012,FIBRE)
		for j in 10:
			var centre := Vector3(j*0.202-0.617,0,0.594+0.093*sin(j*1.431))
			blocks.box(centre,Vector3(0.021,0.012,0.184),ochre)
			for s in [-1,1]:
				blocks.beam(centre-Vector3.BACK*0.071,centre+Vector3(s*0.058,0,0.031),0.027,0.011,FIBRE)
	blocks.frame = Transform3D.IDENTITY
	for needle: Vector3 in [Vector3(-12.364,1.808,0.696),Vector3(2.637,6.988,0.624)]:
		var p := Vector3(needle.x,0.009,needle.y)
		flat_star(p,needle.z,ochre,Basis(Vector3.RIGHT,PI*0.5))
		for j in 32:
			var a := Basis(Vector3.UP,j*TAU/32)
			blocks.box(p+a*Vector3(0,0,needle.z*0.619),Vector3(0.021,0.008,0.092 if j%4==0 else 0.037),FIBRE,a)

	_margin_sketches()

func _margin_sketches() -> void:
	# Little pen-and-ink vignettes on the vellum. The western page shows a
	# paper sloop and gulls. Across the ink river lie a crown and a sea dragon.
	var rust := Color("c78d5a")
	var sky := Color("9fb0b5")
	var scale := Vector3(1.131,1,1.131)
	blocks.frame = Transform3D(Basis(Vector3.UP,-0.129).scaled(scale),Vector3(-3.487,0.012,2.914))
	_stroke([-.53,.14,-.33,.357,.281,.35,.5,.11,-.53,.14],rust,.038)
	_stroke([-.317,.239,.283,.219],FIBRE,.038)
	_stroke([-.014,.119,-.034,-.683,-.289,-.609,-.032,-.52],rust,.03)
	_stroke([-.08,-.469,-.393,-.007,-.08,.018,-.08,-.469],FIBRE,.036)
	_stroke([.016,-.497,.215,-.369,.349,-.167,.393,.033,.018,.013],rust,.034)
	for i in 4:
		var w := 0.262-i*0.058
		_stroke([.041,-.083-.08*i,w,-.064-.08*i],FIBRE,.018)
	for side in [-1,1]:
		for i in 4:
			var a: float = (0.19+0.149*i)*side
			var z := 0.413+0.051*sin(i*2.571)
			_stroke([a,z,a+.108*side,z-.053,a+.211*side,z],sky,.028)
		_stroke([.098*side,.531,.401*side,.507],sky,.022)
	_gulls()
	blocks.frame = Transform3D(Basis(Vector3.UP,0.137),Vector3(3.81,0.011,-1.926))
	_stroke([-.541,.225,-.753,-.441,-.337,-.139,0,-.586,.313,-.152,.728,-.466,.512,.225,-.541,.225],rust,.048)
	_stroke([-.503,.301,-.469,.409,.483,.411,.507,.307,-.503,.301],FIBRE,.029)
	for i in 3:
		var x := (i-1)*0.723
		blocks.put(x,0,-.676+absf(x)*.152,.092,.017,.092,rust,Basis(Vector3.UP,.784))
		blocks.put(x*.497,0,.038,.119,.016,.118,Color("dbad60"),Basis(Vector3.UP,.784))
	for side in [-1,1]:
		_stroke([.816*side,.248,1.038*side,.218,1.145*side,.113,1.303*side,.163,1.557*side,.011],FIBRE,.025)
		_stroke([.766*side,.354,1.015*side,.344],FIBRE,.022)
	flat_star(Vector3(-1.209,0,-.147),.237,FIBRE,Basis(Vector3.RIGHT,PI*.5))
	flat_star(Vector3(1.427,0,-.334),.182,FIBRE,Basis(Vector3.RIGHT,PI*.5))
	blocks.frame = Transform3D(Basis(Vector3.UP,0.073),Vector3(7.527,0.013,1.876))
	_stroke([-.819,.271,-.771,-.188,-1.135,-.21,-1.171,-.382,-.979,-.413,
		-.877,-.591,-.627,-.557,-.527,-.365,-.596,.027,-.543,.261],rust,.036)
	_stroke([-.549,.071,-.384,.038,-.526,-.107,-.378,-.189,-.502,-.314],FIBRE,.028)
	_stroke([-.79,-.551,-.794,-.72,-.638,-.613,-.562,-.754,-.547,-.482],FIBRE,.025)
	blocks.put(-.849,.002,-.417,.057,.02,.07,rust)
	for j in 2:
		var x := -.059+j*.592
		var h := -.161+.142*j
		_stroke([x-.249,.234,x-.187,h+.141,x-.084,h,x+.092,h,x+.216,h+.183,x+.241,.235],rust,.035)
		_stroke([x-.148,.236,x-.087,h+.173,x+.067,h+.177,x+.162,.247],FIBRE,.026)
	_stroke([.918,.229,1.078,-.02,1.037,-.36,1.234,-.199,1.412,-.346,1.274,.026,1.085,.247],rust,.033)
	for i in 8:
		var a := -.997+i*.281
		var z := .317+.061*cos(i*2.413)
		_stroke([a,z,a+.121,z-.028,a+.242,z+.012],sky,.031)
		if i%3!=2:
			_stroke([a+.073,z+.15,a+.273,z+.105],sky,.028)
	blocks.frame = Transform3D(Basis(Vector3.UP,-.082),Vector3(-9.04,.014,-2.173))
	# A tiny pennant makes the fork in the hills recognizable at battle scale.
	for s in [-1,1]:
		var x: float = .467*s
		_stroke([x-.164,.276,x-.176,-.147,x,-.457,x+.173,-.159,x+.144,.277],rust,.039)
		_stroke([x-.157,-.153,x+.161,-.155],FIBRE,.037)
		_stroke([x,.017,x,-.084],rust,.047)
	_stroke([-.218,.307,-.221,-.224,0,-.548,.216,-.244,.207,.309],rust,.041)
	_stroke([0,-.511,0,-.831,.263,-.764,.013,-.702],rust,.029)
	_stroke([-.079,.267,-.078,.091,0,.013,.082,.096,.079,.268],FIBRE,.047)
	_stroke([-.912,.394,-.269,.305,.214,.313,.849,.37],FIBRE,.034)
	_stroke([-.646,.48,-.064,.413,.551,.461],FIBRE,.022)
	blocks.frame = Transform3D.IDENTITY

func _gulls() -> void:
	for bird: Vector3 in [
		Vector3(.543,-.423,.191),Vector3(.788,-.306,.121),Vector3(-.739,-.171,.163)
	]:
		for s in [-1,1]:
			var w: float = bird.z*s
			_stroke([bird.x,bird.y,bird.x+w*.44,bird.y-bird.z*.559,bird.x+w,bird.y-bird.z*.518],FIBRE,.027)

func _stroke(xz: PackedFloat32Array, tint: Color, width: float) -> void:
	for i in range(2,xz.size(),2):
		var a := Vector3(xz[i-2],0,xz[i-1])
		var b := Vector3(xz[i],0,xz[i+1])
		var n := a.direction_to(b)*width*.31
		blocks.beam(a-n,b+n,width,0.009+0.001*(i%3),tint)

func _cottage(p: Vector3, scale: float, yaw: float, style: int) -> void:
	var axis := Basis(Vector3.UP,yaw).scaled(Vector3.ONE*scale)
	var frame := Transform3D(axis,p)
	blocks.frame = frame
	var tower := style == 2
	var h := 1.916 if tower else 1.231
	blocks.put(0,h*0.5,0,1.67,h,1.396,IVORY)
	blocks.put(0,0.088,0,1.824,0.176,1.493,FIBRE)
	for s in [-1,1]:
		blocks.put(s*0.721,h*0.5,0.714,0.094,h,0.119,FIBRE)
		blocks.put(s*0.489,0.68,0.712,0.344,0.463,0.088,OAK)
		blocks.glow = 2.86
		blocks.put(s*0.489,0.682,0.761,0.281,0.397,0.041,LAMP)
		blocks.put(s*0.862,0.662,0,0.052,0.409,0.311,LAMP)
		blocks.glow = 0
		blocks.put(s*0.489,0.681,0.787,0.034,0.414,0.034,WOOD)
		blocks.put(s*0.489,0.681,0.785,0.303,0.041,0.036,WOOD)
		for i in 7:
			var x: float = s * (i+0.5) * 0.146
			var grow := 0.833-absf(x)*0.863
			if grow > 0.0:
				blocks.put(x,h+grow*0.5,0,0.153,grow,1.373,CREAM)
			for k in 8:
				var tint := CLARET.lerp(Color("e35552"),rng.randf())
				blocks.put(x,h+grow+0.039,(k-3.5)*0.217,0.153,0.197,0.218,tint)
			blocks.put(x,h+grow-0.051,0.854,0.154,0.103,0.124,WOOD)
	blocks.put(0,0.542,0.711,0.439,0.832,0.121,WOOD)
	blocks.put(0,0.513,0.783,0.341,0.762,0.047,OAK)
	blocks.put(0.087,0.457,0.83,0.062,0.066,0.062,GOLD)
	blocks.put(0,-0.007,0.918,0.676,0.193,0.398,FIBRE)
	if tower:
		var prev := blocks
		blocks = Voxels.new()
		for i in 4:
			var b := Basis(Vector3.BACK,i*PI*0.5)
			blocks.box(b*Vector3(0,0.717,0),Vector3(0.076,1.416,0.081),OAK,b)
			blocks.box(b*Vector3(0.156,0.902,0),Vector3(0.282,0.923,0.063),CREAM,b)
			blocks.box(b*Vector3(0.287,0.902,0),Vector3(0.039,1.001,0.087),WOOD,b)
			for y in [0.461,0.751,1.041,1.348]:
				blocks.box(b*Vector3(0.147,y,0.039),Vector3(0.297,0.037,0.064),FIBRE,b)
		blocks.put(0,0,0,0.356,0.356,0.239,BRASS,Basis(Vector3.BACK,0.783))
		blocks.put(0,0,0.141,0.214,0.214,0.116,GOLD,Basis(Vector3.BACK,0.783))
		var spindle := Node3D.new()
		root.add_child(spindle)
		spindle.transform = frame * Transform3D(Basis.IDENTITY,Vector3(0,1.926,1.082))
		twist = blocks.attach(spindle,"Paper sails",material)
		blocks = prev
	else:
		blocks.put(-0.472,h+0.567,-0.344,0.201,0.681,0.214,LEATHER)
		blocks.put(-0.472,h+0.928,-0.344,0.263,0.083,0.266,IVORY)
		if style == 1:
			for j in range(-3,4):
				var tint := SCARLET if j%2 == 0 else IVORY
				blocks.put(j*0.221,1.051,0.982,0.217,0.086,0.534,tint,Basis(Vector3.RIGHT,0.391))
				blocks.put(j*0.221,0.898,1.194,0.219,0.142,0.079,tint)
		accent(frame * Vector3(0,0.736,1.069),1.39*scale,2.072,Color("ffb246"),2)
	blocks.frame = Transform3D.IDENTITY

func _tree(base: Vector3, scale: float, pink: bool) -> void:
	var axis := Basis(Vector3.UP,rng.randf_range(-0.421,0.36)).scaled(Vector3.ONE*scale)
	blocks.frame = Transform3D(axis,base)
	blocks.put(0,0.706,0,0.231,1.468,0.221,WOOD)
	if pink:
		for k in 6:
			var angle := k * TAU/5.0
			var q := Vector3(cos(angle)*0.611,1.471+rng.randf_range(-0.287,0.198),sin(angle)*0.611)
			if k==5:
				q = Vector3(0,1.949,0)
			blocks.beam(Vector3(0,0.637,0),q,0.116,0.113,WOOD)
			for x in range(-2,3):
				for z in range(-2,3):
					if x*x+z*z>5:
						continue
					blocks.sway = 0.028
					var h := rng.randf_range(0.283,0.537)
					var pos := q+Vector3(x*0.179,0.116-(x*x+z*z)*0.037,z*0.181)
					blocks.box(pos,Vector3(0.184,h,0.188),BLUSH.lerp(PETAL,rng.randf()))
				blocks.sway = 0
	else:
		for j in 5:
			var r := 0.818 - j*0.13
			var b := PINE.lerp(FERN,j*0.212)
			var y := 0.564 + j*0.344
			blocks.sway = 0.008 + j*0.007
			blocks.put(0,y,0,r*1.381,0.467,r*0.747,b)
			blocks.put(0,y+0.044,0,r*0.878,0.469,r*1.395,b.lightened(0.051))
			blocks.put(0,y+0.059,0,r*1.164,0.469,r*1.192,b)
			for i in 6:
				var spin := Basis(Vector3.UP,i*TAU/6.0+j*0.348)
				blocks.box(spin*Vector3(0,y-0.121,r*0.67),Vector3(r*0.336,0.264,r*0.231),b.darkened(0.109))
		blocks.sway = 0
	blocks.frame = Transform3D.IDENTITY

func _roses(p: Vector3) -> void:
	for j in 4:
		var axis := Basis(Vector3.UP,TAU*j/4.0)
		var h := rng.randf_range(0.149,0.358)
		var q := p + axis*Vector3(0,0,0.124)
		blocks.sway = 0.017
		blocks.box(q+Vector3.UP*h*0.5,Vector3(0.052,h,0.05),FERN)
		blocks.box(q+Vector3.UP*h,Vector3(0.125,0.127,0.146),BLUSH if j%2 else IVORY)
		blocks.box(q+Vector3.UP*(h+0.061),Vector3(0.059,0.047,0.051),GOLD)
	blocks.sway = 0

func _scriptorium() -> void:
	# Mountain-fold silhouettes stand on narrow paper hinges at the fore-edge.
	for crest: Vector4 in [
		Vector4(-12.264,-7.454,2.673,2.856),Vector4(-10.777,-7.641,2.643,3.782),
		Vector4(-6.684,-7.828,2.026,3.267),Vector4(-4.273,-7.968,1.863,2.323),
		Vector4(-1.84,-7.898,1.19,1.412),Vector4(8.339,-7.394,1.321,1.503),
		Vector4(13.068,-7.921,1.397,2.221)
	]:
		_mountain(Vector3(crest.x,0,crest.y),crest.z,crest.w)
	_paper_cloud(Vector3(-13.357,1.829,-4.292),1.119)
	_paper_cloud(Vector3(-1.099,1.37,-7.461),0.774)
	_paper_cloud(Vector3(7.486,1.756,-6.713),0.769)
	# Leather-bound books on the desktop and a porcelain cup.
	for j in 3:
		var yaw := -.378+j*.139
		blocks.frame = Transform3D(Basis(Vector3.UP,yaw),Vector3(-.723+j*.187,DESK+0.534+j*1.081,-17.931))
		var jacket := [Color("1b4952"),LEATHER,Color("3c2b49")][j] as Color
		blocks.put(0,0,0,9.167,0.816,5.469,FIBRE)
		blocks.put(0,0,2.669,9.737,0.941,0.351,jacket)
		for s in [-1,1]:
			blocks.put(0,s*0.47,0,9.567,0.139,5.739,jacket)
			for q in [3.419,3.602,4.371]:
				blocks.put(s*q,0,2.857,0.066,0.967,0.061,GOLD)
			blocks.put(s*4.557,0.549,0,0.043,0.024,5.29,GOLD)
			blocks.put(0,0.549,s*2.617,9.119,0.022,0.039,GOLD)
			blocks.put(0,0.55,s*2.478,8.929,0.023,0.021,FIBRE)
			for d in [-1,1]:
				var p := Vector3(4.086*s,0.557,2.184*d)
				flat_star(p,0.774,GOLD,Basis(Vector3.RIGHT,PI*0.5))
				blocks.box(p,Vector3(0.166,0.086,0.166),MOSS,Basis(Vector3.UP,PI*0.25))
		for e in 24:
			var a := Basis(Vector3.UP,TAU*e/24)
			blocks.box(a*Vector3(0,0.556,1.473),Vector3(0.088,0.036,0.441 if e%3==0 else 0.164),GOLD,a)
		flat_star(Vector3(0,0.559,0),2.043,GOLD,Basis(Vector3.RIGHT,PI*0.5))
		flat_star(Vector3(0,0,2.867),0.549,GOLD)
	blocks.frame = Transform3D.IDENTITY
	_cup(Vector3(-16.818,DESK,-4.191))
	_lamp(Vector3(-16.617,DESK,-10.719))
	_quill(Vector3(15.068,DESK,-9.441))
	_gold_glass(Vector3(-11.349,DESK+0.112,10.637))
	# Cut scraps behind the page catch shadows from the taller silhouettes.
	for j in 37:
		var a := rng.randf_range(0.0,TAU)
		var p := Vector3(cos(a)*rng.randf_range(16.836,19.223),DESK+0.023,sin(a)*rng.randf_range(10.835,13.212))
		if absf(p.x) < 15.93 and absf(p.z) < 9.34:
			continue
		var size := rng.randf_range(0.119,0.41)
		blocks.box(p,Vector3(size,0.034,size*1.621),CREAM,Basis(Vector3.UP,rng.randf()*TAU))

func _mountain(p: Vector3, w: float, h: float) -> void:
	var points := PackedVector3Array()
	var n := 9
	for i in n+1:
		var f := i/float(n)
		var y := maxf(0.091,sin(PI*f)*h*rng.randf_range(0.821,1.114))
		points.append(p+Vector3((f*2.0-1.0)*w,y,0.321 if i%2 else -0.189))
	for i in n:
		var a := points[i]
		var b := points[i+1]
		var a0 := Vector3(a.x,0.013,a.z)
		var b0 := Vector3(b.x,0.013,b.z)
		folded.quad(b0,a0,a,b,IVORY if i%2 else Color("dfbe89"),0.051)
		blocks.beam(a,b,0.024,0.026,FIBRE)
		for f in [0.187,0.238,0.478,0.683,0.721,0.791]:
			var lift := Vector3.BACK*0.011
			var u := a0.lerp(a,f) + lift
			var v := b0.lerp(b,f) + lift
			var m := u.lerp(v,0.519) + Vector3.UP * rng.randf_range(-0.066,0.074)
			blocks.beam(u,m,0.012,0.019,FIBRE)
			blocks.beam(m,v,0.012,0.019,FIBRE)

func _paper_cloud(p: Vector3, scale: float) -> void:
	blocks.frame = Transform3D(Basis(Vector3.UP,0.181).scaled(Vector3.ONE*scale),p)
	blocks.put(0,-0.826,0,0.036,1.766,0.061,GOLD)
	for k in 3:
		var tint := [Color("de6989"),Color("f096ad"),Color("ffc6cb")][k] as Color
		for j in range(-9,10):
			var x := j*0.123
			var cap := maxf(0.147,0.967-2.43*pow(x+0.248,2))
			cap = maxf(cap,0.519-2.17*pow(x-0.614,2))
			cap = maxf(cap,0.369-3.761*pow(x+0.818,2))
			var y := snappedf(cap,0.112) * (1.0 - k*0.146)
			blocks.put(x+k*0.146,y*0.5-k*0.104,k*0.076,0.125,y,0.089,tint)
	blocks.frame = Transform3D.IDENTITY

func _cup(p: Vector3) -> void:
	blocks.frame = Transform3D(Basis(Vector3.UP,0.286),p)
	disk(Vector3(0,0.119,0),1.571,0.164,IVORY,20)
	tube(Transform3D(Basis.IDENTITY,Vector3(0,0.207,0)),1.554,0.051,0.067,GOLD,20)
	for i in 9:
		var r := 0.561 + 0.534 * pow(i/8.0,0.513)
		tube(Transform3D(Basis.IDENTITY,Vector3.UP*(0.246+i*0.156)),r,0.16,0.13,IVORY,20)
	disk(Vector3(0,1.371,0),1.032,0.079,Color("823b18"),20)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*1.573),1.111,0.079,0.142,GOLD,20)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*1.231),1.071,0.043,0.071,GOLD,20)
	for j in 11:
		var a := (j+0.5)*PI/11.0
		blocks.put(cos(a)*0.488,1.337,sin(a)*0.513,0.137,0.037,0.107,Color("f0b245"))
		blocks.put(-0.95-0.716*sin(a),0.974+0.523*cos(a),0,0.179,0.221,0.174,GOLD,Basis(Vector3.BACK,a))
	blocks.frame = Transform3D.IDENTITY

func _lamp(p: Vector3) -> void:
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	disk(Vector3(0,0.147,0),1.57,0.293,BRASS,16)
	disk(Vector3(0,0.317,0),1.193,0.181,GOLD,16)
	blocks.beam(Vector3(0,0.246,0),Vector3(-1.981,3.138,-0.4),0.221,0.214,BRASS)
	blocks.beam(Vector3(-1.981,3.138,-0.4),Vector3(0.989,5.718,0.093),0.241,0.256,GOLD)
	blocks.beam(Vector3(0.989,5.718,0.093),Vector3(1.71,5.279,0.47),0.319,0.281,BRASS)
	var dome := Vector3(1.488,4.341,0.63)
	var axis := Basis(Vector3.BACK,0.539)*Basis(Vector3.RIGHT,-0.514)
	blocks.frame = Transform3D(axis,p+dome)
	for j in 11:
		var r := 1.884 - 0.129*j
		tube(Transform3D(Basis.IDENTITY,Vector3.UP * j * 0.131),r,0.146,0.181,GOLD if j%5==0 else BRASS,20)
	disk(Vector3.UP*1.419,0.531,0.247,BRASS,20)
	blocks.glow = 3.746
	disk(Vector3.ZERO,1.794,0.081,Color("ffc551"),20)
	blocks.glow = 0
	blocks.frame = Transform3D.IDENTITY
	accent(p+dome+axis*Vector3.DOWN * 1.12,7.483,8.726,Color("ffb659"),2)

func _quill(p: Vector3) -> void:
	blocks.frame = Transform3D(Basis.IDENTITY,p)
	disk(Vector3.UP*0.173,0.996,0.221,BRASS)
	disk(Vector3.UP*0.681,0.879,0.889,LEATHER)
	tube(Transform3D(Basis.IDENTITY,Vector3.UP*1.202),0.646,0.296,0.15,GOLD)
	blocks.frame = Transform3D(Basis(Vector3.BACK,-0.46)*Basis(Vector3.RIGHT,0.413),p+Vector3.UP*1.229)
	blocks.put(0,2.476,0,0.084,5.419,0.081,OAK)
	for i in 31:
		var f := (i+0.5)/31.0
		var span := maxf(0.063,0.627 * pow(sin(PI*f),0.549))
		for side in [-1,1]:
			var w: float = span * (0.79 if side<0 else 1.0)
			if i % 9 == 0:
				w *= 0.69
			var base := Vector3(0.02*side,1.049+4.33*f,0.029)
			blocks.beam(base,base+Vector3(w*side,w*0.681,0),0.077,0.13,IVORY if i%3 else CREAM)
	blocks.frame = Transform3D.IDENTITY

func _gold_glass(p: Vector3) -> void:
	blocks.frame = Transform3D(Basis(Vector3.UP,-0.323),p)
	tube(Transform3D(Basis.IDENTITY,Vector3.ZERO),1.211,0.157,0.111,GOLD,24)
	tube(Transform3D(Basis.IDENTITY,Vector3.ZERO),1.097,0.122,0.071,BRASS,24)
	blocks.put(-1.397,0,0,0.416,0.197,0.261,GOLD)
	blocks.put(-2.633,0,0,2.127,0.206,0.368,LEATHER)
	for x in [-1.711,-3.526,-3.734]:
		blocks.put(x,0,0,0.101,0.234,0.417,BRASS)
	blocks.frame = Transform3D.IDENTITY

func _scraps() -> void:
	var drift := ShaderMaterial.new()
	drift.shader = Drift
	_flows.append(drift)
	var confetti := Voxels.new()
	for j in 42:
		var phi := TAU*j/42.0
		var pos := Vector3(18.961*cos(phi),rng.randf_range(0,1.828),10.973*sin(phi))
		if pos.z > 1.23 and absf(pos.x)<17.37:
			continue
		confetti.sway = 8.0
		confetti.gradient = rng.randf()
		var w := rng.randf_range(0.119,0.347)
		confetti.box(pos,Vector3(w,0.021,w*1.446),CREAM.lerp(IVORY,rng.randf()),Basis(Vector3.UP,rng.randf()*PI))
	for j in 6:
		confetti.sway = 2.0
		confetti.gradient = j/6.0
		confetti.put(-16.928,DESK+1.476,-4.225,0.113,0.166,0.138,CREAM)
	drifting = confetti.attach(root,"Drifting paper",drift,false)
	var wing := ShaderMaterial.new()
	wing.shader = Origami
	_flows.append(wing)
	var paper := Faces.new()
	var fold := Color("e5b992")
	var ivory := IVORY
	fold.a = 0
	ivory.a = 0
	for s in [-1,1]:
		var head := Vector3(-0.528,0.284,0)
		var base := Vector3(-0.191,0,s*0.049)
		var keel := Vector3(-0.178,-0.193,0)
		var tail := Vector3(0.617,0.256,0)
		var flank := Vector3(0.331,-0.051,s*0.074)
		paper.triangle(head,base,keel,ivory)
		paper.triangle(head,Vector3(-0.597,0.202,s*0.013),Vector3(-0.457,0.231,s*0.056),fold)
		paper.triangle(base,keel,flank,fold)
		paper.triangle(keel,flank,tail,ivory)
		paper.triangle(base,Vector3(0.086,0.036,0),flank,ivory)
		var tip := Vector3(0.139,0.081,0.684*s)
		var crest := Vector3(-0.094,0.16,0.247*s)
		paper.triangle(base,tip,crest,CREAM)
		paper.triangle(crest,flank,tip,IVORY)
		paper.triangle(base,flank,crest,FIBRE)
	var bird := paper.attach(root,"Origami cranes",wing)
	bird.extra_cull_margin = 0.697
	flock.append(bird)
	for i in 2:
		var echo := MeshInstance3D.new()
		echo.mesh = bird.mesh
		echo.extra_cull_margin = 0.697
		root.add_child(echo)
		flock.append(echo)

func _gilded_margins()->void:
	# Cartouches surround the old ink sketches. The gold lines never act
	# as build slots: every stroke lies entirely on the paper surface.
	for picture:Vector4 in [Vector4(-7.46,2.36,1.994,1.086),Vector4(-3.57,2.81,1.317,1.067),
			Vector4(4.157,-1.931,1.584,1.127),Vector4(7.353,1.91,1.817,1.041),
			Vector4(-4.739,-2.204,2.187,.981)]:
		var c:=Vector3(picture.x,.009,picture.y)
		for s:float in [-1.,1.]:
			for d:float in [-1.,1.]:
				var a:=c+Vector3(s*picture.z,0,d*picture.w)
				blocks.box(a,Vector3(.159,.013,.159),FIBRE,Basis(Vector3.UP,.786))
				blocks.box(a+Vector3.UP*.006,Vector3(.097,.017,.097),IVORY,Basis(Vector3.UP,.786))
				for dir:Vector3 in [Vector3(-s,.0,.0),Vector3(0,0,-d)]:
					var seed:=a+dir*.14
					var length:=picture.z if dir.z==0 else picture.w
					blocks.beam(seed,a+dir*length,.028,.011,Color("c08449"))
					blocks.beam(seed+(c-a).normalized()*.147,a+dir*.568+(c-a).normalized()*.147,.024,.009,FIBRE)
					blocks.box(seed+dir*.26,Vector3(.097,.013,.097),FIBRE,Basis(Vector3.UP,.781))
	# The river banks are miniature stepped cliffs, below defender height.
	for i in 73:
		var z:=-6.41+i*.209
		for s:float in [-1.,1.]:
			var x:=.0
			var found:=false
			for k in 25:
				x=-1.341+(k if s==1. else 24-k)*.134
				if layout.surface(Vector2(x,z)) == Layout.BED:
					found=true
					break
			if not found: continue
			var v:=Vector2(x-s*.17,z)
			if layout.road_distance_squared(v)<.89 or layout.surface(v)!=.0: continue
			var h:=.071+.057*cos(i*1.731)
			var p:=Vector3(v.x,h,v.y)
			blocks.box(p-Vector3.UP*.136,Vector3(.337,.279,.264),FIBRE.lerp(CREAM,.631+.316*sin(i*4.47)))
			if i%4:
				blocks.box(p-Vector3.UP*.037,Vector3(.327,.093,.271),MOSS if i%3 else FERN)
				_bush(p,.129,PINE)
	for side:float in [-1.,1.]:
		var margin:=side*14.694
		for i in 41:
			var z:=-7.733+.379*i
			var p:=Vector3(margin+.073*sin(1.847*i),.0,z)
			blocks.box(p-Vector3.UP*.127,Vector3(.441,.31,.473),FERN if i%4 else MOSS)
			_bush(p,.293+.117*cos(1.93*i),PINE)
			if i%3==1: _roses(p+Vector3(side*.041,.067,.0))
		for j in 37:
			var x:=(j*.341+1.629)*side
			var p:=_leaf(x,0,.0)
			p.z-=.23
			var lining:=.059+.14*cos(j*.739)
			blocks.box(p+Vector3.UP*(lining-.161),Vector3(.457,.329,.426),MOSS)
			_bush(p+Vector3.UP*lining,.344+.077*cos(j*.741),PINE)
			if j%3: _roses(p+Vector3(.073,lining+.129,.031))
			if j in [1,4,9,13,22,27,34,36]:
				_tree(p,.361+.074*sin(j*14.33),j%4==2)
		var home:=Vector3(side*14.629,-.063,7.961)
		_tree(home,.486 if side>0 else .703,true)
		for i in 9:
			var a:=Basis(Vector3.UP,i*TAU/9)
			_bush(home+a*Vector3(0,0,.419),.318,FERN)
			_roses(home+a*Vector3(0,.107,.483))
	for entry:Vector3 in [Vector3(-11.928,4.023,-7.266),Vector3(-3.827,3.792,-7.277),Vector3(-6.34,4.946,-7.935)]:
		blocks.beam(Vector3(entry.x,.0,entry.z),entry,.079,.075,BRASS)
		blocks.glow=1.713
		flat_star(entry,.731,GOLD)
		blocks.glow=.0
	# Small splashes climb the foaming wake around the two bookends.
	var spray:=Voxels.new()
	var drops:=ShaderMaterial.new()
	drops.shader=Drift
	_flows.append(drops)
	for loc:Vector3 in [STAG,WHALE]:
		for i in 54:
			var spin:=Basis(Vector3.UP,i*TAU/54.)
			var at:=loc+spin*Vector3(.847 if loc==STAG else 1.339,-.141,.0)
			spray.sway=7.
			spray.gradient=fposmod(.731*i,1.)
			spray.box(at,Vector3(.051,.157,.049),RIME if i%2 else IVORY,spin)
	var foaming:=spray.attach(root,"Brine and glacial spray",drops,false)
	foaming.extra_cull_margin=1.177
