extends MultiMeshInstance3D
## Each live action contributes strips to a single surface. A strip can be
## a curling wave, a clock hand, a hinged searchlight or a tiny world marker.
## Ids come from the combat resolver. Decorative effects never guess who was hit.
const Motif:=preload("res://fx/command.gdshader")
const Rules:=preload("res://sim/commanders.gd")
const CAP:=56
const SPAN:=36
const RINGS:=12
const RED:=Color(1.,.08,.014)
const BLUE:=Color(.066,.594,1.)
const LAGOON:=Color(.046,.732,.934)
const PEACH:=Color(1.,.216,.19)
const LEAF:=Color(.211,1.,.312)
const GOLD:=Color(1.,.622,.087)
const ROSE:=Color(1.,.041,.294)
const CYAN:=Color(.048,.864,1.)
var fx
var mat:=ShaderMaterial.new()
var count:=0
var alive:Dictionary={}
var units:Dictionary={}
var _scan:=true

func attach(stage)->void:
	fx=stage
	stage.add_child(self)
	mat.shader=Motif
	material_override=mat
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true
	multimesh.mesh=_grid()
	multimesh.instance_count=CAP
	multimesh.visible_instance_count=0
	multimesh.custom_aabb=AABB(Vector3(-31,-3,-24),Vector3(62,21,48))

static var _grid_mesh: ArrayMesh

static func _grid()->ArrayMesh:
	if _grid_mesh:return _grid_mesh
	var cells:=[]
	var vertices:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var idx:=PackedInt32Array()
	for row in RINGS+1:
		for col in SPAN+1:
			var p:=Vector2(float(col)/SPAN,float(row)/RINGS)
			vertices.append(Vector3(p.x,p.y,0))
			uv.append(p)
			if row!=0 and col!=0:
				var tip:=vertices.size()-1
				idx.append_array([tip-SPAN-2,tip-1,tip,tip,tip-SPAN-1,tip-SPAN-2])
	cells.resize(Mesh.ARRAY_MAX)
	cells[Mesh.ARRAY_VERTEX]=vertices
	cells[Mesh.ARRAY_TEX_UV]=uv
	cells[Mesh.ARRAY_INDEX]=idx
	var plane:=ArrayMesh.new()
	plane.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,cells)
	_grid_mesh=plane
	return plane

func dim(reduced:bool)->void:
	mat.set_shader_parameter("gain",.515 if reduced else 1.)

func clear()->void:
	count=0
	alive.clear()
	units.clear()
	_scan=true
	multimesh.visible_instance_count=0

func _place(mode:int,center:Vector3,axis:Vector3,scale:Vector3,hue:Color,t:float,phase:float=0.)->void:
	if count>=CAP:return
	var basis:=Basis(axis,scale,Vector3(hue.r,hue.g,hue.b))
	multimesh.set_instance_transform(count,Transform3D(basis,center))
	multimesh.set_instance_custom_data(count,Color(t,phase,float(mode),0.))
	count+=1

func _position(unit:Dictionary,dy:float)->Vector3:
	return Vector3(unit.pos.x,dy+(.39 if unit.kind=="wisp" else 0.),unit.pos.y)

func _track(id:int,move:int,life:float,head:bool,age:float=0.)->void:
	alive[id]={"move":move,"duration":life,"start":fx.clock-age,"lead":head}

func begin(ev:Dictionary)->void:
	var move:int=ev.get("signature",-1)
	if move<0 or move>=Rules.WINDOW.size():return
	var length:float=Rules.WINDOW[move]
	_track(ev.id,move,length,true)
	alive[ev.id].origin=ev.pos
	alive[ev.id].heading=ev.dir
	var p:Vector3=fx._ground(ev.pos,.451)
	# All companion effects follow their recipient, even across a tight turn.
	for unit in ev.get("targets",[]):
		_track(unit.id,move,length,false)
		var landing:=_position(unit,.453)
		match move:
			1:
				fx._ribbon(p+Vector3.UP,landing,.361,BLUE,.331,0,.941)
				fx._halo(landing,.76,BLUE,.4,4,1.44)
			2:
				var back:=Vector3(-unit.dir.x,.145,-unit.dir.y)
				fx._ribbon(landing-back*.8,landing+back*1.67,.521,LAGOON,.369,0,1.21)
				for k in 5:
					var f:=k*.198
					var lift:=Vector3.UP*(.77+1.8*sin(f*PI))
					fx._box(landing-back*f,back*3.3+lift,Vector3(.078,.074,.196),fx.ICE,.536,0,1.31,.02*k)
			3:
				fx._halo(landing,.52,GOLD,.41,12,1.4)
				fx._sparks(landing,PEACH,5,3.61,.81)
			4:
				fx._halo(landing,.73,LEAF,.391,8,1.194)
				fx._ribbon(p,landing,.291,fx.MINT,.511,2,1.44)
			7:
				fx._halo(landing,.61,GOLD,.416,12,1.158,.125)

func overload(e:Dictionary)->void:
	var spot:=Vector3(e.pos.x,2.37,e.pos.y)
	_track(e.id,10,Rules.BREAK_TIME,true)
	fx._sparks(spot,GOLD,11,6.1)
	fx._halo(spot,1.62,ROSE,.42,17,1.486)
	for k in 4:
		var spark:Vector3=fx._angle(.5*PI*k+.418)
		fx._arc(spot+spark*.52,spot+spark*1.43+Vector3.UP*.99,.053,CYAN,.021*k)
	fx.audio.play("tokens",1.213,1.)

func advance(enemies:Array)->void:
	if _scan:
		_scan=false
		for e in enemies:
			if e.kind=="boss" and e.get("act_left",.0)>.0:
				var intro:int=e.get("signature",-1)
				if intro<0 or intro>=Rules.WINDOW.size():continue
				if intro==6 and e.combo>=Rules.BREAK_HITS:intro=10
				var length:float=Rules.BREAK_TIME if intro==10 else Rules.WINDOW[intro]
				_track(e.id,intro,length,true,length-e.act_left)
			elif e.get("mark",.0)>.0:_track(e.id,3,Rules.WINDOW[3],false,Rules.WINDOW[3]-e.mark)
	if alive.is_empty():
		if count>0:
			count=0
			multimesh.visible_instance_count=0
		return
	count=0
	units.clear()
	mat.set_shader_parameter("tick",fx.clock)
	for e in enemies:
		if alive.has(e.id):units[e.id]=e
	for id in alive.keys():
		var beat:Dictionary=alive[id]
		var t:float=(fx.clock-beat.start)/beat.duration
		if t>=1. or not units.has(id):
			alive.erase(id)
			continue
		if beat.lead:_leader(units[id],beat.move,t)
		else:_escort(units[id],beat.move,t)
	units.clear()
	multimesh.visible_instance_count=count

func _leader(unit:Dictionary,move:int,t:float)->void:
	var pos:=_position(unit,.106)
	var aim:=Vector3(unit.dir.x,.0,unit.dir.y)
	match move:
		0:
			for i in 3:
				var pipe:Vector3=fx.actors.boss_stack(unit.id,i)
				if not pipe.is_zero_approx():_place(0,pipe,aim,Vector3(.224,1.237,.42),RED,t,float(i))
		1:
			for j in [-1,1]:
				var blade:=Vector3.UP.cross(aim)*float(j)
				_place(1,pos+blade*1.113-aim*.21+Vector3.UP*1.519,blade,Vector3(.912,1.521,.42),BLUE,t)
		2:
			_place(2,pos,aim,Vector3(4.73,1.32,1.1),LAGOON,t)
		3:
			for j in 4:
				var float_by:Vector3=fx._angle(PI*.5*j+.79)
				_place(3,pos+Vector3.UP*1.94,float_by,Vector3(.153,1.16,1.55),GOLD,minf(1.,t*4.),float(j))
		4:
			_place(4,pos,aim,Vector3(2.,2.02,.3),LEAF,t)
		5:
			for j in 3:
				_place(5,pos+Vector3.UP*1.22,aim,Vector3(1.93+.228*j,.5,.3),GOLD if j%2==0 else CYAN,t,j*TAU/3.)
		6:
			for j in Rules.BREAK_HITS:
				var fill:bool=j<unit.get("combo",0)
				var face:Vector3=fx.actors.boss_stack(unit.id,0)
				if face.is_zero_approx():return
				_place(6,face,aim,Vector3(.144,1.34,1.37),GOLD if fill else ROSE,t,j+(.5 if fill else 0.))
		7:
			var beacon:Vector3=fx.actors.boss_stack(unit.id,0)
			if beacon.is_zero_approx():return
			# Actual sweep pivot follows the mouth-mounted lamp. The footprint
			# records the two radii of the instantaneous cast, not an extra hit.
			var stage:bool=fx.camera==null
			var distance:=4.13 if stage else 5.8
			if alive[unit.id].has("origin"):
				pos=fx._ground(alive[unit.id].origin,.106)
				var initial:Vector2=alive[unit.id].heading
				aim=Vector3(initial.x,.0,initial.y)
			var target:=pos+aim.rotated(Vector3.UP,deg_to_rad(-49.+98.*smoothstep(.012,.38,t)))*(distance-.239)
			var scan:=minf(1.,t*2.391)
			if scan<1.:
				_place(7,beacon,target-beacon,Vector3(.094,.88,.0),GOLD,scan)
				_place(8,pos,aim,Vector3(distance,2.*PI/3.,.0),CYAN,scan)
		10:
			for j in 3:
				_place(10,pos+Vector3.UP*3.29,aim,Vector3(.211,1.33,1.),GOLD,t,j*TAU/3.)

func _escort(unit:Dictionary,move:int,t:float)->void:
	var pos:=_position(unit,.426)
	var aim:=Vector3(unit.dir.x,.0,unit.dir.y)
	var size:float=1.29 if unit.kind in ["shell","ward"] else 1.
	match move:
		1:
			if unit.get("shield",1.)>.0:
				_place(9,pos,aim,Vector3(.63,.721,.0)*size,BLUE,t)
		3:
			var v:=pos+Vector3.UP*(size*.918+.066*sin(unit.id+5.34*fx.clock))
			_place(3,v,aim,Vector3(.191,.0,.0),PEACH,t)
		4:
			_place(4,pos,aim,Vector3(.603,.92,.01)*size,LEAF,t)
		7:
			if unit.get("fragile",1.)>.0:
				_place(11,pos,aim,Vector3(.515,.66,.74)*size,GOLD,t)
