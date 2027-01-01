extends RefCounted
## The title screen runs an illustrated procession. Marchers, aiming rigs,
## recoil and trails use the battle renderer. No battle or save is started.
const CARAVANS:=[
	[["shell",2],["mite",4],["dash",0],["mite",2],["wisp",2]],
	[["ward",1],["dash",4],["mite",1],["mite",1],["dash",1]],
	[["shell",5],["mite",5],["dash",5],["bloom",3],["wisp",3]]
]
const CAST:=[
	[Vector2(1.64,2.22),"arc",12,3,0,Vector2(.54,.84)],
	[Vector2(3.25,-2.07),"arc",1,4,1,Vector2(.34,.94)],
	[Vector2(8.5,-2.),"mortar",9,3,0,Vector2(-.63,.78)],
	[Vector2(4.51,2.91),"bolt",8,3,0,Vector2(.61,.79)]
]
const ORDER:=[1,3,2,0]
const STEP:=3.26
const RATE:=1.37
var route:=Curve2D.new()
var previous:=-1

func prepare(path:PackedVector2Array,seats:Array)->void:
	previous=-1
	seats.clear()
	route.clear_points()
	for v in path:route.add_point(v)
	for spec in CAST:
		seats.append({"id":seats.size()+1,"pos":spec[0],"kind":spec[1],"skin":spec[2],
			"level":spec[3],"branch":spec[4],"aim":spec[5],"target":0,"cooldown":0.})

func _marchers(seconds:float)->Array:
	var span:=route.get_baked_length()
	var list:=[]
	for row in CARAVANS.size():
		for slot in CARAVANS[row].size():
			var offset:float=span*(.668-float(row)/CARAVANS.size())+slot*2.21
			var dist:=fposmod(offset+seconds*RATE,span)
			# The first part of the road lies behind the menu. Only materialize
			# a visitor once its entrance remains hidden behind the panel.
			if dist<span*.278:continue
			var v:=route.sample_baked(dist)
			var dir:=route.sample_baked(maxf(dist-.12,0.)).direction_to(route.sample_baked(minf(dist+.12,span)))
			var passenger:Array=CARAVANS[row][slot]
			list.append({"id":row*10+slot+1,"skin":passenger[1],"kind":passenger[0],
				"hp":100.,"max_hp":100.,"pos":v,"dir":dir,"dist":dist,"slow":0.,
				"burn":0.,"poison":0.,"stun":0.,"shield":0.,"pulse":1.})
	return list

func _choose(unit:Dictionary,visitors:Array)->Dictionary:
	var goal:=Vector2(6.34,.37) if unit.kind=="mortar" else Vector2(5.79,3.57)
	if unit.id==1:goal=Vector2(3.85,5.2)
	if unit.id==2:goal=Vector2(6.85,1.51)
	if unit.id==4:goal=Vector2(6.93,1.27)
	var best:=INF
	var target:Dictionary={}
	for e in visitors:
		if e.pos.x<.65 or e.dist>route.get_baked_length()-2.84:continue
		var score:float=e.pos.distance_squared_to(goal)
		if score<best and e.pos.distance_squared_to(unit.pos)>2.4:
			best=score
			target=e
	return target

func advance(scene,seconds:float,dt:float)->void:
	var visitors:=_marchers(seconds)
	var seats:Array=scene._idle_group
	var cue:=floori((seconds+STEP-1.33)/STEP)
	var moment:=seconds-1.33-(cue-1)*STEP
	var lead:int=ORDER[posmod(cue-1+(1 if moment>STEP-.52 else 0),ORDER.size())]
	var ally:Dictionary=seats[lead]
	var released:=previous>=0 and previous!=cue
	previous=cue
	var live:bool=scene.page=="title" and scene.book.prefs.motion and scene.book.prefs.flashes
	var mark:=_choose(ally,visitors) if live and (moment>STEP-.52 or moment<.36) else {}
	for i in seats.size():
		var choice:Dictionary=seats[i]
		choice.target=0
		choice.aim=CAST[i][5]
	if not mark.is_empty():
		ally.aim=ally.pos.direction_to(mark.pos)
		ally.target=mark.id
		ally.cooldown=maxf(.0,STEP-moment) if moment>.36 else .39
	scene.actors.sync(seats,visitors,dt)
	if scene.light.contacts and scene.light.chosen<2:scene.light.ground_figures(seats,visitors)
	scene.fx.advance(dt,visitors)
	if released and not mark.is_empty():_greet(scene,ally,mark,visitors)

func _greet(scene,unit:Dictionary,victim:Dictionary,crowd:Array)->void:
	var fx=scene.fx
	var start:Vector3=scene.actors.fire(unit.id,victim.pos)
	var end:=Vector3(victim.pos.x,scene.actors.enemy_height(victim.kind),victim.pos.y)
	if unit.kind=="arc":
		var tone:Color=fx.ICE if unit.skin==1 else fx.MINT
		fx._arc(start,end,.065,tone,0.)
		var dist:=3.68
		var neighbour:Dictionary={}
		for e in crowd:
			if e.id==victim.id:continue
			var length:float=victim.pos.distance_to(e.pos)
			if length<dist:
				dist=length
				neighbour=e
		if not neighbour.is_empty():
			var target:=Vector3(neighbour.pos.x,scene.actors.enemy_height(neighbour.kind),neighbour.pos.y)
			fx._arc(end,target,.05,tone,.027)
		fx._lamp(end,tone,2.04,.97,.16)
	elif unit.kind=="mortar":
		var at:=route.sample_baked(victim.dist+.414*RATE)
		end=Vector3(at.x,.49,at.y)
		fx._launch(start,end,.414,false,3,unit.skin)
		fx._halo(Vector3(at.x,.068,at.y),1.47,fx.GOLD,.4,0,1.1,.414)
		fx._sparks(end,fx.GOLD,21,5.4,.94,.414)
		fx._billow(end,Vector3.UP*.33,Vector3.ONE*.83,fx.WHITE,.32,0,1.09,.418)
	else:
		fx.frontier.shot(start,{"skin":unit.skin,"kind":"bolt","to":victim.pos,"points":[victim.pos],"kinds":[victim.kind],"branch":0},1.19)
