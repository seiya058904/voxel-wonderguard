extends "res://ui/ink.gd"
const EVENTS:=["轻兵沿路行进","快速突进，适合速射拦截","重甲抵御普攻，腐蚀能穿透护甲","自带护盾，脉冲分支可驱散","倒下时放出更多轻兵","为周围的同伴添加护盾","召唤援军，半血后加速冲锋"]
var floaters:Array[Dictionary]=[]
var toast:=""
var toast_left:=0.
var toast_color:=MILK
var hint_kind:=""
var hint_time:=0.
var preview_open:=false
var last_gold:=0.
var display_gold:=0.
var heart_flash:=0.
var mend:=0.
var cooldown_cut:=0.
var reclaimed:=0.
var rise:=0.
var stage_line:=0.
var screen_shown:=true
var _phase:=0.

func message(text:String,seconds:float=1.8,color:Color=MILK)->void:
	toast=text
	toast_left=seconds
	toast_color=color

func begin_battle()->void:
	screen_shown=true
	display_gold=sim.gold
	last_gold=sim.gold
	floaters.clear()
	toast_left=0.
	heart_flash=0.
	mend=0.
	cooldown_cut=0.
	reclaimed=0.
	rise=0.
	preview_open=false
	stage_line=2.1

func feedback(e:Dictionary)->void:
	if e.type=="leak":heart_flash=.38
	if e.has("repair"):mend=.84
	if e.get("skill_cut",.0)>.0:
		reclaimed=(reclaimed if cooldown_cut>.31 else 0.)+e.skill_cut
		cooldown_cut=.84
	if e.type=="death" and prefs.coins:
		if not floaters.is_empty():
			var last:Dictionary=floaters.back()
			if last.life>.60 and last.pos.distance_to(e.pos)<2.:
				last.value+=e.gold
				return
		if floaters.size()<18:
			floaters.append({"pos":e.pos,"life":.78,"value":e.gold,"high":e.kind=="boss"})

func update_battle(dt:float,playing:bool)->void:
	advance(dt)
	if hint_kind!=over:
		hint_kind=over
		hint_time=0.
	else:hint_time+=dt
	toast_left=maxf(0.,toast_left-dt)
	stage_line=maxf(0.,stage_line-dt)
	if not playing:return
	_phase+=dt
	heart_flash=maxf(0.,heart_flash-dt)
	mend=maxf(0.,mend-dt)
	cooldown_cut=maxf(0.,cooldown_cut-dt)
	rise=maxf(0.,rise-dt)
	var diff:int=sim.gold-last_gold
	if diff!=0:
		rise=.23 if diff>0 else 0.
		if diff<0:display_gold=sim.gold
		last_gold=sim.gold
	display_gold=move_toward(display_gold,sim.gold,dt*maxf(120.,absf(display_gold-sim.gold)*10.))
	for i in range(floaters.size()-1,-1,-1):
		floaters[i].life-=dt
		if floaters[i].life<=0.:floaters.remove_at(i)

func _map_overlays()->void:
	var path:PackedVector2Array=game.island.path
	if sim.wave==0 and game.selected==0 and game.tool!="meteor" and not path.is_empty():
		var entry:Vector2=cam.project(path[0],.35)
		var towards:Vector2=cam.project(path[mini(path.size()-1,7)],.35)
		var dir:=entry.direction_to(towards)
		for i in 3:
			var c:=entry+dir*(23.*i+fposmod(_phase*46.,23.))
			for s in [-1,1]:
				var a:Vector2=c-dir*10.+dir.orthogonal()*8.*s
				line(a,c,Color("4b260fc7"),7.)
				line(a,c,SUN,4.)
		for i in 2:
			var p:Vector2=cam.project(path[0] if i==0 else path[-1],.65)+Vector2(0,-27)
			if i==0 and game.island.layout.map_id==3:
				# Leave the lion's moving jaw and the route chevrons clear.
				p=entry+Vector2(-33,22)
			var r:=frame(p,76,35)
			plate(r,WINE if i==0 else BLUE,RED if i==0 else TEAL,14,2)
			words("入口" if i==0 else "终点",p,18,MILK,2)
	if game.tool!="" and game.on_ground:
		var p:Vector2=game.aim_site
		var spell:bool=game.tool=="meteor"
		var allow:bool=game.allowed
		var bright:Color=(SUN if spell else TEAL) if allow else RED
		_range(p,Battle.SKILL_RADIUS if spell else game.offer.range,bright,true)
		if not spell:
			_range(p,.77,bright,false)
		var loc:Vector2=cam.project(p,.05)+Vector2(0,39.)
		var label:String=("释放陨星" if spell else "点击放置") if allow else game.why
		if touch:
			if allow:label="再次点击确认"
			loc.y+=16.
		loc.x=clampf(loc.x,150.,w-150.)
		loc.y=clampf(loc.y,93.,h-46.)
		plate(frame(loc,maxf(143.,label.length()*21+38),44 if touch else 36),INK,bright,16,1)
		words(label,loc,18,bright)
	elif game.selected:
		var unit:Dictionary=sim.tower(game.selected)
		if not unit.is_empty():
			_range(unit.pos,unit.stats.range,TEAL,true)
			_range(unit.pos,.91,SUN,false)
	elif game.near_tower!=0:
		var unit:Dictionary=sim.tower(game.near_tower)
		if not unit.is_empty():_range(unit.pos,.91,MILK,false)
	var faces:Array[Rect2]=[]
	if (prefs.bars or prefs.coins) and not game.boss.is_empty():
		for foe in sim.enemies:
			if foe.kind=="boss":faces.append(boss_bounds(foe))
	if prefs.bars:_health_strip(faces)
	if prefs.coins:
		for f in floaters:
			var a:float=(.78-f.life)
			var p:Vector2=cam.project(f.pos,1.03 if not f.high else 2.)+Vector2(7.,-13.-a*61.)
			if _masked(p,faces):continue
			var fade:=clampf(f.life*4.,0.,1.)
			var fs:=28 if f.high else 18
			var caption:="+"+str(f.value)
			var font:=fonts[2]
			var baseline:=p+Vector2(-.5*font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x,0)
			draw_string_outline(font,baseline,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,5,Color(.24,.1,.02,fade))
			draw_string(font,baseline,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(1.,.94,.39,fade))
	if heart_flash>0. and prefs.flashes:
		shade(Rect2(0,0,w,100),Color(.98,.1,.06,heart_flash*.56),Color(.98,.1,.06,0.),true)

func _masked(point:Vector2,masks:Array[Rect2])->bool:
	for r in masks:
		if r.has_point(point):return true
	return false

func _health_strip(faces:Array[Rect2])->void:
	# Protect all bosses and reserve space for at most one label in a tight cluster.
	# Zooming in naturally reveals more individual health and shield bars.
	var wide:=clampf(599./cam.size,21.,56.)
	var dense:bool=sim.enemies.size()>56 and cam.size>10.
	var cell_x:=wide+3.
	var cell_y:=17. if not dense else 23.
	var used:Dictionary={}
	var area:=get_rect()
	var clip:Array[Rect2]=[]
	for face in faces:
		clip.append(face.grow_individual(wide*.42,5.,wide*.42,7.))
	for foe in sim.enemies:
		if foe.kind=="boss":continue
		var hurt:bool=foe.hp<foe.max_hp
		if not hurt and foe.shield<=.0:continue
		var q:Vector2=cam.project(foe.pos,game.actors.enemy_height(foe.kind)*1.66+.36)
		if not area.has_point(q) or _masked(q,clip):continue
		if dense and not hurt and q.distance_squared_to(pointer)>6400.:continue
		var cell:=Vector2i(floori(q.x/cell_x),floori(q.y/cell_y))
		if used.has(cell):continue
		# Check the nearest horizontal, vertical and diagonal neighbour only.
		var rx:= -1 if fposmod(q.x,cell_x)<cell_x*.5 else 1
		var ry:= -1 if fposmod(q.y,cell_y)<cell_y*.5 else 1
		var lim_y:=cell_y*.72
		var n1:=Vector2i(cell.x+rx,cell.y)
		if used.has(n1):
			var d1:Vector2=(q-used[n1]).abs()
			if d1.x<wide and d1.y<lim_y:continue
		var n2:=Vector2i(cell.x,cell.y+ry)
		if used.has(n2):
			var d2:Vector2=(q-used[n2]).abs()
			if d2.x<wide and d2.y<lim_y:continue
		var n3:=Vector2i(cell.x+rx,cell.y+ry)
		if used.has(n3):
			var d3:Vector2=(q-used[n3]).abs()
			if d3.x<wide and d3.y<lim_y:continue
		used[cell]=q
		if hurt:bar(frame(q,wide,5.6),foe.hp/foe.max_hp,RED if foe.slow<=0. else Color("9be6ff"))
		if foe.shield>0.:
			var pos:=q-Vector2(0,4.6 if hurt else .0)
			bar(frame(pos,wide if hurt else wide*.71,4.7),foe.shield/maxf(.1,foe.max_shield),TEAL)

func boss_bounds(foe:Dictionary={})->Rect2:
	if foe.is_empty():foe=game.boss
	if foe.is_empty():return Rect2()
	var span:=h/maxf(1.,cam.size)
	var top:float=[2.77,3.94,3.68,3.13,3.48,4.1,4.16,4.5][foe.skin]
	var breadth:float=[3.12,2.83,3.04,3.21,3.04,3.22,3.98,4.71][foe.skin]
	var pivot:Vector2=cam.project(foe.pos,top*.48)
	var pitch:=deg_to_rad(float(cam.pitch))
	var tall:=top*.86*cos(pitch)+2.22*sin(pitch)
	return frame(pivot,breadth*span,tall*span)

var _ring_pts:=PackedVector2Array()
var _ring_fill:=PackedVector2Array()

func _range(at_pos:Vector2,r:float,col:Color,filled:bool)->void:
	var q:Vector2=cam.project(at_pos,.06)
	var x:Vector2=cam.project(at_pos+Vector2(r,0),.06)-q
	var z:Vector2=cam.project(at_pos+Vector2(0,r),.06)-q
	if _ring_pts.size()!=89:
		_ring_pts.resize(89)
		_ring_fill.resize(88)
	var phase:=_phase*.18
	var step:=TAU/88.
	var cp:=cos(phase)
	var sp:=sin(phase)
	var cs:=cos(step)
	var ss:=sin(step)
	var c:=cp
	var s:=sp
	for i in 88:
		var pt:=q+x*c+z*s
		_ring_pts[i]=pt
		_ring_fill[i]=pt
		var nc:=c*cs-s*ss
		s=s*cs+c*ss
		c=nc
	_ring_pts[88]=_ring_pts[0]
	if filled:
		draw_colored_polygon(_ring_fill,Color(col,.10))
	draw_polyline(_ring_pts,Color("03253aab"),5.5,true)
	draw_polyline(_ring_pts,Color(col,.95),2.6,true)
	if not filled:
		for i in range(0,88,22):gem(_ring_pts[i],5.2,col)

func _head()->void:
	var right:bool=prefs.rightbar
	var y:=41.
	var hp_box:=Rect2(20,17,116,48)
	var money_box:=Rect2(147,17,152,48)
	var wave_box:=frame(Vector2(mid.x,y),236,48)
	var label:String="第 %d / %d 波" % [maxi(1,sim.wave+int(sim.phase=="ready")),Battle.FINAL_WAVE]
	if sim.endless:label="无尽   %d 波" % (sim.wave+int(sim.phase=="ready"))
	if right:
		hp_box.position.x=22.
		wave_box.position.x=321.
		wave_box.size.x=213.
		plate(Rect2(14,11,530,61),Color("172333"),Color("415975"),10)
		_hazard(Vector2(304,42),40)
	else:
		plate(hp_box,INK,Color("ccac65"),24)
		plate(money_box,INK,Color("ccac65"),24)
		plate(wave_box,INK,Color("ccac65"),24)
		for side in [-1,1]:
			rivet(wave_box.get_center()+Vector2(side*116.,0),4.)
	img(HEART,hp_box.position+Vector2(33,24),35+heart_flash*20.+mend*7.)
	if mend>0.:
		var f:=minf(1.,mend*3.)
		words("+1",hp_box.position+Vector2(41,69.-(1.-mend)*13.),23,Color(TEAL,f),2,0,50,3.)
	words(str(sim.lives),hp_box.position+Vector2(78,24),30,RED if heart_flash>0. else MILK,2,0,59,2.)
	img(COIN,money_box.position+Vector2(32,24),35+rise*27.)
	words(str(roundi(display_gold)),money_box.position+Vector2(96,24),29,SUN if rise>.03 else MILK,2,0,90,2.)
	hit("block",hp_box)
	hit("block",money_box)
	hit("forecast",wave_box)
	words(label,wave_box.get_center()-Vector2(0,2),24,SUN if over=="forecast" else MILK,2,0,181,2.)
	var percent:=0.
	if sim.phase=="active":
		percent=clampf(float(sim.spawned)/maxi(1,sim.wave_total),0.,.97)
	if sim.phase=="victory":percent=1.
	bar(frame(wave_box.get_center()+Vector2(0,17),wave_box.size.x-62.,5.6),percent,AMBER)
	if not right:
		var a:=mark("pause",Rect2(w-228,11,86,64) if touch else Rect2(w-205,17,70,48),false,22)
		_menu_sign(a.get_center())
		btn("speed",Rect2(w-127,11,106,64) if touch else Rect2(w-123,17,102,48),"%d ×" % game.speed,"gold" if game.speed>1 else "",27)
		if touch:btn("recenter",Rect2(w-369,11,125,64),"复位")
		if over=="pause" and hint_time>.4:_hint("暂停与设置",a.get_center()+Vector2(0,62))
	else:
		var a:=mark("pause",Rect2(w-237,13,90,66) if touch else Rect2(w-206,16,62,49),false,11)
		_menu_sign(a.get_center())
	if not game.boss.is_empty():
		var enemy:Dictionary=game.boss
		var anchor:=Vector2(mid.x,102 if not right else 41)
		_boss_meter(enemy,anchor)

func _boss_meter(enemy:Dictionary,p:Vector2)->void:
	var charging:bool=enemy.calls<Battle.RALLY_LIMIT and enemy.pulse<=Battle.RALLY_WINDUP
	var move:int=enemy.get("signature",-1)
	var active:bool=move>=0 and move<Battle.BOSS_WINDOW.size() and enemy.get("act_left",.0)>.0
	var note:bool=charging or active
	var rage:bool=enemy.rage
	var label:=String(sim.enemy_name(enemy.kind,enemy.skin))
	var health:float=clampf(enemy.hp/maxf(1.,enemy.max_hp),0.,1.)
	var accent:=Color("ffaf42") if rage else Color("ff6973")
	var bounds:=frame(p,424,48)
	plate(bounds,Color("2b1d29") if rage else Color("261c30"),Color("ffb85e") if rage else Color("d69871"),20)
	model(enemy.skin,6,5,p-Vector2(190,0),53)
	left(label,p+Vector2(-156,-8 if note else 0),16 if label.length()>5 else 18,MILK,2,100)
	if rage:
		# An independent cue for the faster sprint even during a summon.
		for i in 2:
			var a:=p+Vector2(-48+i*8,-7 if note else 1)
			line(a-Vector2(5,6),a,AMBER,3.3)
			line(a,a+Vector2(-5,6),AMBER,3.3)
	var core:=p+Vector2(57,-6 if note else 0)
	bar(frame(core,176,15),health,accent,Color("100f20"))
	line(core+Vector2(0,-6),core+Vector2(0,6),Color("412439"),2.8)
	gem(core-Vector2(0,7),3.3,SUN)
	if note:
		var progress:=1.-float(enemy.pulse)/Battle.RALLY_WINDUP
		var caption:=Battle.boss_cue(move)
		var hue:=TEAL
		if active and not charging:
			caption=Battle.boss_action(move)
			progress=enemy.act_left/Battle.BOSS_WINDOW[move]
			hue=SUN
			if move==5 and sim.skill_cd<=.0:caption="陨星就绪"
			if move==6:
				if enemy.combo>=Battle.BREAK_HITS:
					caption="短路停步"
					progress=enemy.act_left/Battle.BREAK_TIME
				else:
					caption="连击 %d / %d" % [enemy.combo,Battle.BREAK_HITS]
					hue=Color("ff91b3")
		progress=clampf(progress,0.,1.)
		left(caption,p+Vector2(-156,11.4),16,hue,1,119.)
		bar(frame(p+Vector2(57,10),176,8.6),progress,hue,Color("101525"))
		gem(p+Vector2(-29+progress*172.,10.),3.9,Color("ebffff"))
	endtext("%d%%" % ceili(health*100.),p+Vector2(197,0),16,SUN)
	hit("block",bounds)

func _hazard(p:Vector2,height:float)->void:
	for i in range(-1,2):
		var pt:=p+Vector2(-3,i*height*.32)
		line(pt+Vector2(.2,-height*.12),pt+Vector2(-4.5,height*.12),AMBER,6.8)

func _menu_sign(p:Vector2)->void:
	for j in range(-1,2):
		rect(frame(p+Vector2(0,8.*j),26,4),MILK,2)

func _pause_sign(p:Vector2)->void:
	for j in [-1,1]:
		rect(frame(p+Vector2(7.*j,0),8,24),MILK,2)

func _hint(text:String,p:Vector2,accent:Color=MILK)->void:
	var a:=frame(p,clampf(text.length()*18.+32.,116.,440.),39)
	a.position.x=clampf(a.position.x,14.,w-14.-a.size.x)
	plate(a,Color("0c2333f5"),Color("6b8794"),13,2)
	words(text,a.get_center(),17,accent,1,0,a.size.x-13.)

func _deck()->void:
	var right:bool=prefs.rightbar
	var cx:=w-72.
	var y:=h-76.
	var board:=Rect2(cx-63.,mid.y-419.,126.,838.) if right else frame(Vector2(mid.x,y),864,121)
	if right:
		plate(board,Color("142331"),Color("df9741"),10,6)
		hit("block",board)
		btn("shop",Rect2(cx-54.,mid.y-409.,108.,52.),"全阵容","gold",21)
		for k in [-1,1]:
			_hazard(Vector2(cx+48*k,mid.y+386),30.)
		words("复位" if touch else "复位 R",Vector2(cx,mid.y+384),18,SUN if over=="recenter" else MILK)
		hit("recenter",Rect2(cx-55.,mid.y+354.,110.,57.))
	else:
		var book:=frame(Vector2(mid.x-421,y+6),82,96)
		var a:=mark("shop",book,false,16)
		var pt:=a.get_center()
		for i in 4:
			var o:=Vector2((i%2)*19.-9.5,floori(i/2.)*19.-21.)
			rect(frame(pt+o,15),[SUN,TEAL,Color("ffab8e"),MILK][i],3)
		words("阵容",pt+Vector2(0,25.),19)
	var hover:=-1
	var focus_rect:Rect2
	for i in 6:
		var code:="pick%d"%i
		var skin:int=game.skins[i]
		var goods:Dictionary=game.stock[i][skin]
		var can:bool=sim.gold>=goods.price
		var chosen:bool=game.tool==Cast.TOWERS[i]
		var hot:bool=over==code
		var p:=Vector2(cx,mid.y-290.+i*117.) if right else Vector2(mid.x-305.+i*132.,y)
		var r:=frame(p,107 if right else 121,111)
		hit(code,r)
		if hot or chosen:
			if right:p.x-=4.
			else:p.y-=7.
		r.position=p-r.size*.5
		if hot or chosen:
			rect(r.grow(5.),Color("ff931278"),13 if right else 20)
			rect(r.grow(2.),Color("ffd970"),10 if right else 18)
		if right:
			plate(r,Color("fbe7bf") if can else Color("806f5c"),Color("fff5c9") if can else Color("af9176"),8,2)
			rect(Rect2(r.position,Vector2(27,23)),Color("302f34"),5)
			rect(Rect2(r.position+Vector2(6,78),Vector2(95,29)),Color("a35412") if can else Color("362d2f"),6)
			strokes(p+Vector2(39,-16),1.,false,Color("a2571b"))
		else:
			var tint:Color=Color("203e53").lerp(SWATCH[i],.15 if can else .01)
			plate(r,tint if can or hot else INK,SUN if hot or chosen else Color("7f989e"),16,4)
			rect(Rect2(r.position+Vector2(4.,79.),Vector2(113,28)),Color("0c1d2ce5"),12)
			line(p+Vector2(-37,24),p+Vector2(37,24),Color(SWATCH[i],.4),1.)
		var edge:=88. if right else 90.
		model(skin,i,0,p+Vector2(-3 if right else 0,-17.),edge+(8. if hot or chosen else 0.),Color.WHITE if can or hot else Color(.6,.64,.67))
		words(str(i+1),r.position+Vector2(14,12 if right else 16),14,MILK if right else HINT,1)
		cost(goods.price,p+Vector2(0,37.),21,can)
		if hot:
			hover=i
			focus_rect=r
	if hover>=0 and hint_time>.13 and not game.selected and game.page=="battle":
		var q:=focus_rect.get_center()
		var info:Dictionary=game.stock[hover][game.skins[hover]]
		if right:q=Vector2(w-321.,clampf(q.y,180.,h-157.))
		else:q+=Vector2(0,-144)
		var r:=frame(q,337,150)
		plate(r,Color("091e31f9"),SWATCH[hover],15,5)
		left(info.name,q+Vector2(-146,-46),24,MILK,2,192.)
		endtext(ROLES[hover],q+Vector2(143,-46),18,SWATCH[hover])
		left(info.desc,q+Vector2(-146,-10),17,HINT,0,294.)
		left(info.trait,q+Vector2(-146,19),17,SUN,1,294.)
		left("伤害 %d      射程 %.2f      %.2f 秒" % [info.damage,info.range,info.interval],q+Vector2(-146,49),16,MILK)
	if not touch and over=="shop" and hint_time>.35:_hint("所有防御单位   Tab",Vector2(w-260.,mid.y-381.) if right else Vector2(mid.x-421.,h-162.))

func _actions()->void:
	var right:bool=prefs.rightbar
	var p:=Vector2(82,h-81)
	var can:bool=sim.skill_cd<=0. and sim.phase=="active" and not sim.enemies.is_empty()
	var active:bool=game.tool=="meteor"
	var edge:=TEAL if active else (SUN if can or over=="meteor" else Color("839491"))
	var s:=55. if over=="meteor" else 53.
	draw_circle(p+Vector2(0,5),s+4,Color("06121bab"),true,-1,true)
	draw_circle(p,s+2,DEEP,true,-1,true)
	draw_circle(p,s,edge,true,-1,true)
	draw_circle(p,s-3.,Color("393342"),true,-1,true)
	img(COMET,p,(s-7.)*2.,Color.WHITE if can else Color(.60,.62,.68))
	draw_arc(p,s-6.,-PI*.5,TAU*(1.-sim.skill_cd/Battle.SKILL_COOLDOWN)-PI*.5+.0001,80,AMBER if can else HINT,2.7,true)
	hit("meteor",frame(p,112))
	if sim.skill_cd>0.:
		draw_circle(p,32.,Color("071525b8"),true,-1,true)
		words(str(ceili(sim.skill_cd)),p,32,MILK,2,0,0,2)
	plate(frame(p+Vector2(0,45.),84,27),INK,edge,10,2)
	words("陨星" if touch else "陨星  F",p+Vector2(0,45.),16,MILK,2)
	if cooldown_cut>0. and over!="meteor":
		var fade:=minf(1.,cooldown_cut*3.)
		var value:="−%.1f 秒" % reclaimed
		words(value,p-Vector2(0,85.-cooldown_cut*11.),19,Color(TEAL,fade),2,0,135,3.)
		draw_arc(p,s+9.-6.*cooldown_cut,TAU*.51,TAU*.98,36,Color(TEAL,.89*fade),3.2,true)
	if over=="meteor" and hint_time>.18:
		_hint("选落点，轰击一大片敌人" if can else "战斗中可用，冷却 24 秒",p+Vector2(58,-89))
	if right:
		btn("speed",frame(Vector2(197,h-56.),93,52),"%d ×" % game.speed,"gold" if game.speed>1 else "",24)
	var y:=h-80.
	var go:=Vector2(336.,y) if right else Vector2(w-86.,y)
	var ready:bool=sim.phase=="ready"
	var resume:bool=game.planning
	var action:="start" if ready else "pause_battle"
	var lit:bool=over==action
	var live:bool=not sim.towers.is_empty()
	var r:=53. if lit else 50.
	if ready and live and prefs.motion:
		var k:=fposmod(t,1.75)/1.75
		draw_circle(go,48.+k*14.,Color(SUN,.68*(1.-k)),false,4.,true)
	draw_circle(go+Vector2(0,5),r+5,Color("081322aa"),true,-1,true)
	draw_circle(go,r+4,DEEP,true,-1,true)
	draw_circle(go,r+2,TEAL if resume else (SUN if ready else HINT),true,-1,true)
	draw_circle(go,r,Color("d68526") if ready else SKY,true,-1,true)
	draw_circle(go,r-3.5,Color("40271a") if ready else BLUE,true,-1,true)
	draw_arc(go,r-6.,3.35,5.98,40,Color("fff9cc70"),1.65,true)
	if ready:
		triangle(go+Vector2(0,1),22.,Color("8b481f"))
		triangle(go+Vector2(0,-3),22.,SUN)
	elif resume:triangle(go,22.,TEAL)
	else:_pause_sign(go)
	hit(action,frame(go,r*2.))
	if ready and (sim.wave==0 or lit):
		plate(frame(go+Vector2(0,46),84.,28.),INK,SUN,12,1)
		words("开战",go+Vector2(0,46),17,SUN,2)
	if resume:
		plate(frame(go+Vector2(0,46),84.,28.),INK,TEAL,12,1)
		words("继续",go+Vector2(0,46),17,TEAL,2)
	elif not touch and not ready and lit and hint_time>.25:
		_hint("暂停布防    空格",go-Vector2(17,87))
	if not ready and not resume and game.speed>1:
		plate(frame(go+Vector2(0,42),66.,25.),INK,HINT,10,1)
		words("%d ×" % game.speed,go+Vector2(0,42),16,MILK,2)
	var pos:=Vector2(199,h-121.) if right else go-Vector2(120.,-19.)
	var a:=mark("auto",frame(pos,105.,45.),prefs.auto,19)
	var v:=a.get_center()
	draw_circle(v-Vector2(28,0),7,TEAL if prefs.auto else Color("7396ac"),true,-1,true)
	words("自动",v+Vector2(11,0),18,TEAL if prefs.auto else MILK)
	if over=="auto" and hint_time>.2:
		_hint("自动开始下一波" if not prefs.auto else "切回手动开战",pos-Vector2(0,53.))
	if ready and prefs.auto and sim.wave>0 and live:
		words("%.1f" % maxf(.0,game.auto_wait),go-Vector2(0,29),15,MILK,1)

func _forecast()->void:
	if game.page!="battle" or game.selected:return
	if not preview_open and (over!="forecast" or hint_time<.17):return
	var a:Dictionary=game.next_wave
	if a.is_empty():return
	var anchor:=Vector2(429 if prefs.rightbar else mid.x,87.)
	var n:int=a.counts.size()
	var r:=Rect2(anchor-Vector2(245,0),Vector2(490,100+58*n))
	placard(r)
	left("第 %s 波   %s" % [a.wave,a.title],r.position+Vector2(23,31),24,SUN,2)
	if preview_open:cross("forecast",Vector2(r.end.x-34,r.position.y+32),32)
	var i:=0
	for kind in a.counts:
		var pos:=r.position+Vector2(26.,68.+58.*i)
		var idx:=Cast.ENEMIES.find(kind)
		var count:int=a.variants[kind].size()
		for k in count:
			var skin:int=a.variants[kind][k]
			var center:=Vector2(18.+k*32.,10)
			if count>4:center=Vector2(18.+(k%4)*35.,-4. if k<4 else 24.)
			model(skin,idx,5,pos+center,31 if count>4 else 55)
		left("%s  × %d" % [sim.enemy_name(kind,a.skins[kind]) if a.variants[kind].size()==1 else ["轻兵","快攻","重甲","浮空","分裂","护卫","首领"][idx],a.counts[kind]],pos+Vector2(156,-1),19,MILK)
		left(EVENTS[idx],pos+Vector2(156,22),15,HINT,0,280)
		i+=1
	var hint:="提前在路旁准备好防御"
	if a.boss:hint=Battle.boss_tip(a.skins.boss) if a.variants.boss.size()==1 else "多位首领，留好陨星集中轰炸"
	left(hint,Vector2(r.position.x+26,r.end.y-24),17,SUN if a.boss else HINT,1,448.)

func _tutorial()->void:
	if game.tool!="":
		if touch:
			if game.page!="battle":return
			var spell:bool=game.tool=="meteor"
			var p:=Vector2(mid.x,h-59. if prefs.rightbar else h-200.)
			var ready:bool=game._touch.target.is_finite() and game.allowed
			var label:String=("释放陨星" if spell else "建造") if ready else ("点路面选落点" if spell else "点空地预览")
			btn("cancel",frame(p-Vector2(133.,0.),158.,73.),"取消")
			btn("place" if ready else "block",frame(p+Vector2(86.,0.),252.,73.),label,"teal" if ready else "off")
			return
		var text:="选择陨星落点    右键取消" if game.tool=="meteor" else "%s    按住 Shift 连放    右键取消" % game.offer.name
		_hint(text,Vector2(mid.x,99 if game.boss.is_empty() else 162))
		return
	if game.planning and game.page=="battle" and not preview_open:
		_hint("暂停布防    点继续开战" if touch else "暂停布防    空格继续",Vector2(mid.x,100. if game.boss.is_empty() or prefs.rightbar else 157.),TEAL)
		return
	if not prefs.tutorial or game.selected or game.page!="battle" or preview_open:return
	var tip:=""
	if sim.wave==0:
		if sim.towers.is_empty():
			tip="先选一个防御单位，放到弯道旁的空地上"
		elif sim.towers.size()==1:tip="点单位升级，或再放一个。开战前出售全额返还"
		else:tip="准备好了就点开战" if touch else "准备好了就点开战，或按空格键"
	elif sim.phase=="ready" and sim.wave==4:tip="首领即将出现，开战后点陨星选择落点" if touch else "首领即将出现，按 F 选择陨星落点"
	elif sim.phase=="ready" and sim.wave==1:tip="点阵容查看更多防御单位，可随时替换快捷栏"
	if tip.is_empty():return
	var p:=Vector2(mid.x,101.)
	var r:=frame(p,tip.length()*(21. if touch else 18.)+88.,55. if touch else 42.)
	plate(r,Color("0e2839f0"),Color("d9b272"),19)
	words(tip,p-Vector2(12,0),18,MILK,1)
	cross("dismiss_tip",Vector2(r.end.x-(28 if touch else 21),p.y),29.)

func show_toast()->void:
	if toast_left>0. and not toast.is_empty() and not (game.tool!="" and game.on_ground and not game.allowed and toast==game.why):
		var a:=Vector2(mid.x,h-185.+maxf(0.,.2-toast_left)*32.)
		if touch and game.tool!="":a.y=h-291.
		var wide:=clampf(toast.length()*21.+76,195,665)
		plate(frame(a,wide,47.),Color("0a2436f2"),toast_color,19,3)
		words(toast,a,20,toast_color,2,0,wide-30.)

func _upgrade(tower:Dictionary)->void:
	var tx:Vector2=cam.project(tower.pos)
	var x:=28. if tx.x>mid.x else w-423.-(130. if prefs.rightbar else 0.)
	var a:=Vector2(x,clampf(mid.y-328.,92.,h-714.))
	var r:=Rect2(a,Vector2(395.,550.))
	var row:int=tower.level-1 if tower.level<4 else 2+tower.branch
	var i:=Cast.TOWERS.find(tower.kind)
	var info:Dictionary=tower.stats
	placard(r,SWATCH[i])
	cross("cancel",a+Vector2(360,35),35)
	model(tower.skin,i,row,a+Vector2(61,59),104)
	left(info.name,a+Vector2(120,39),27,MILK,2,216.)
	left("等级 %d  ·  %s" % [tower.level,info.label],a+Vector2(121,79),19,SUN,1,240.)
	for k in 4:
		gem(a+Vector2(274.+k*19.,80.),8.,SWATCH[i] if k<tower.level else SKY)
	left(info.trait,a+Vector2(22,124),18,TEAL,1,351.)
	for k in 3:
		var p:=a+Vector2(77.+k*121,167.)
		rect(frame(p,111.,46.),Color("091b29"),10)
		words(["伤害 %d"%info.damage,"射程 %.2f"%info.range,"%.2f 秒"%info.interval][k],p,18,MILK,1)
	left("击败  %d" % tower.kills,a+Vector2(25,214),18,HINT)
	endtext("累计伤害  %d" % roundi(tower.damage),a+Vector2(365,214),18,HINT)
	left("瞄准",a+Vector2(25,264),18,MILK)
	for j in 3:
		btn("aim%d"%j,frame(a+Vector2(123.+j*100.,262),91.,59. if touch else 42.),Battle.PRIORITIES[j],"",17,tower.priority==j)
	line(a+Vector2(22,303),a+Vector2(374,303),Color("345569"))
	if tower.level==4:
		model(tower.skin,i,row,a+Vector2(86,388),134)
		left("满级   "+info.label,a+Vector2(160,358),22,SUN,2,203)
		left(info.effect,a+Vector2(160,396),17,MILK,1,214)
		left("已完成进化",a+Vector2(160,429),16,HINT)
	else:
		for branch in ([1,2] if tower.level==3 else [0]):
			var future:Dictionary=sim.info(tower.kind,tower.level+1,branch,tower.skin)
			var possible:bool=sim.gold>=future.price
			var center:=a+Vector2(197.5,398. if branch==0 else 270.+branch*84.)
			var box:=mark("upgrade%d" % branch,frame(center,354.,76. if branch else 138.),false,13,"teal" if possible else "off")
			var b:=box.position
			var line1:=b+Vector2(76.,21.)
			var nextrow:int=tower.level if branch==0 else branch+2
			model(tower.skin,i,nextrow,b+Vector2(37,37),66.)
			left(("升级  " if not branch else "")+future.label,line1,20,MILK,2,169.)
			cost(future.price,b+Vector2(299.,22.),20,possible)
			left(future.effect,b+Vector2(76,51),17,MILK,1,268.)
			if not branch:
				left("伤害    %d  →  %d      射程    %.2f  →  %.2f" % [info.damage,future.damage,info.range,future.range],b+Vector2(19,90),16,MILK,1,320)
				left("每次攻击    %.2f 秒  →  %.2f 秒" % [info.interval,future.interval],b+Vector2(19,117),16,MILK)
	var sell_height:=56. if touch else 46.
	if game.selling:
		btn("confirm_sell",frame(a+Vector2(128.,507),210.,sell_height),"确认出售  +%d" % sim.refund(tower.id),"red",18)
		btn("keep",frame(a+Vector2(307.,507),127.,sell_height),"保留","",18)
	else:
		btn("sell",frame(a+Vector2(117.,507),188.,sell_height),"出售  +%d" % sim.refund(tower.id),"",18)
		endtext("首波前全额返还" if sim.wave==0 else "返还 85%",a+Vector2(371.,507),17,HINT)

const PAGE_ROWS:=4
var rack:=0

func shop()->void:
	draw_rect(get_rect(),FADE)
	targets.clear()
	hit("cancel",get_rect())
	var wide:=1448.
	var stride:=606./PAGE_ROWS
	var pitch:=(wide-86.)/6.
	var r:=frame(mid,wide,835.)
	var a:=r.position
	placard(r)
	left("防御阵容",a+Vector2(36,43),32,MILK,2)
	left("按住或滑动看详情，轻点替换快捷栏" if touch else "点选单位加入阵容，已有防御不变",a+Vector2(209,45),19,HINT)
	for tab in ceili(float(Battle.TOWER_COUNT)/PAGE_ROWS):
		var first:=tab*PAGE_ROWS
		var label:="%d–%d"%[first+1,mini(first+PAGE_ROWS,Battle.TOWER_COUNT)]
		btn("rack%d"%tab,frame(a+Vector2(708.+131.*tab,44.),117.,56.),label,"",21,rack==tab)
	cost(sim.gold,Vector2(r.end.x-156,a.y+44),26)
	cross("cancel",Vector2(r.end.x-44.,a.y+43.))
	var pick_i:int=game.focus_slot
	var sk:int=game.skins[pick_i]
	var start:=rack*PAGE_ROWS
	for col in 6:
		var anchor:=a+Vector2(43.+pitch*(col+.5),100.)
		words(ROLES[col],anchor,20,SWATCH[col],2)
		for row in range(start,mini(start+PAGE_ROWS,Battle.TOWER_COUNT)):
			var goods:Dictionary=game.stock[col][row]
			if goods.is_empty():
				var equipped:int=game.skins[col]
				var card:=anchor+Vector2(0,20.+stride*(row-start+.5))
				rect(frame(card,pitch-13.,stride-17.),DEEP,15)
				model(equipped,col,0,card-Vector2(57.,0.),78.)
				words("已装备",card+Vector2(43.,-17),17,TEAL)
				words(game.stock[col][equipped].name,card+Vector2(43.,17),18,MILK,2,0,118.)
				continue
			var chosen:bool=game.skins[col]==row
			var code:="shop_%d_%d" % [col,row]
			var p:=anchor+Vector2(0,20.+stride*(row-start+.5))
			var box:=mark(code,frame(p,pitch-13.,stride-10.),chosen,13)
			if over==code:
				pick_i=col
				sk=row
			p=box.get_center()
			model(row,col,0,p-Vector2(60.,0.),90. if chosen or code==over else 84.)
			words(goods.name,p+Vector2(42.,-20.),20,MILK,2,0,116.)
			cost(goods.price,p+Vector2(35.,20.),19,goods.price<=sim.gold)
			if chosen:
				gem(p+Vector2(84.,22.),8.,TEAL)
				gem(p+Vector2(84.,22.),3.4,INK)
	var foot:=Vector2(a.x+43.,r.end.y-55.)
	var info:Dictionary=game.stock[pick_i][sk]
	var affordable:bool=sim.gold>=info.price
	model(sk,pick_i,0,foot+Vector2(27,-2),89.)
	left(info.name,foot+Vector2(88,-18),22,SUN,2)
	left(info.desc,foot+Vector2(88,14),18,MILK,1,370.)
	left("特性",foot+Vector2(520,-18),18,TEAL,2)
	left(info.trait,foot+Vector2(520,14),18,MILK,1,622.)
	if not affordable:endtext("还差 %d 金币"% (info.price-sim.gold),foot+Vector2(wide-90.,0.),18,RED)

func battle()->void:
	if not screen_shown:return
	_map_overlays()
	_head()
	_deck()
	_actions()
	if game.selected and sim.tower(game.selected):
		_upgrade(sim.tower(game.selected))
	_tutorial()
	_forecast()
