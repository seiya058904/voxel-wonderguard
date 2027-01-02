extends "res://ui/battle_hud.gd"
const MOOD := ["燕麦田、樱花与一座转个不停的水车","沿着云海上的红桥，守住山门","在灯塔与冰隙之间拦截来客","翻开一本藏着城堡的立体书","在行星的光环下迎战","穿过甜点工坊，赶在汽笛响起前","跟着锦鲤游过云海，点亮两岸花灯","潜入珊瑚礁，守住海螺里的小灯火","蜜糖滴入沙漏，蜜蜂正忙着装瓶","熔龙张口，守住岩浆上的三座桥","踏浪穿过银河，守住鲸背上的航线","青龙绕月，敌人会折回莲池","巨腕缠住潜艇，守好灯塔两侧","邮车穿过云海，飞鲸跃出星门","星光照亮鲸背，守住最后一道弯","在风暴眼里，守住三艘相连的邮船"]
const HELP := [
	["如何放置","点击快捷栏，或按 1 到 6 选单位。把它放在路旁高亮为绿色的空地，按住 Shift 可连续摆放。右键或 Esc 取消。"],
	["升级与阵容","点击已放置的单位，调整瞄准目标或升级。三级后有两种进化可选。点阵容或按 Tab，就能换入不同特性的单位。"],
	["陨星与波次","空格开战或暂停布防，P 打开菜单。点自动可连续开波。按 F 再点落点释放陨星。每 5 波出现首领，守完 20 波可进入无尽模式。"],
	["观察战场","滚轮缩放，拖动右键旋转，拖动中键平移。也可用 Q、E 旋转和 W、A、S、D 平移。R 复位，H 隐藏界面。"],
	["存档与结算","按地图和难度自动保存。通关保留一半生命可得两星，满血三星。从主菜单继续，或在选择地图时读取这一局。"]
]
const TOUCH_HELP := [
	["布置防御","点下方的单位，再点空地查看射程。点「建造」或再点同一处确认，点「取消」收起预览。"],
	["调整阵容","点「阵容」换上新的防御单位。点场上的单位可以升级、调整瞄准或出售。升到三级后可选一次进化。"],
	["战斗与陨星","点开战按钮开始或暂停布防，点波次查看预告。战斗中点陨星，再点路面选择落点，确认后释放。"],
	["移动镜头","单指拖动平移，双指开合缩放，转动双指旋转镜头。点「复位」回到原处。图鉴模型也可以拖动和缩放。"],
	["进度与结算","每张地图、每个难度分别保存。第 20 波后可继续无尽模式。离开前请先暂停，保存并返回主菜单。"]
]
var page_entered:=0.
var star_cues:=0
var section:=0
var showing:=""

func update_battle(dt:float,playing:bool)->void:
	super.update_battle(dt,playing)
	if game.page=="victory" and prefs.motion and star_cues<game.stars:
		if t-page_entered>=.187+star_cues*.177:
			game.sound.play("pick",[.77,.93,1.16][star_cues],-4.)
			star_cues+=1

func _draw()->void:
	reset()
	if game==null:return
	if game.page=="loading":
		rect(get_rect(),INK)
		img(SEAL,mid-Vector2(0,42),131)
		words("体素奇境塔防",mid+Vector2(0,69),36,MILK,2)
		words("正在展开岛屿",mid+Vector2(0,126),18,HINT)
		return
	if game.in_game:
		if game.page not in ["victory","defeat"]:battle()
	elif game.page!="maps" and game.page!="guide":title_screen()
	match game.page:
		"maps":maps()
		"resume","restart","replace","quit":confirmation()
		"pause":pause()
		"victory","defeat":result()
		"options":options()
		"help":help()
		"guide":guide()
		"shop":shop()
	if screen_shown or game.page!="battle":
		show_toast()
		if game.book.has_save_warning() and game.page not in ["quit","pause"]:
			_save_warning()
		if prefs.fps:
			var label:="%d 帧/秒" % Engine.get_frames_per_second()
			var p:=Vector2(68,h-172.) if game.page=="battle" else Vector2(w-69,h-27.)
			rect(frame(p,115,30),FADE,11)
			words(label,p,16,TEAL,1)
	if game.fade>0.:
		rect(get_rect(),Color(DEEP,game.fade))

func _save_warning()->void:
	# A toast is deliberately transient. This line persists across the
	# victory transition, returning to the map or changing a setting.
	var location:=Vector2(mid.x,h-36.)
	if game.page=="battle":location=Vector2(180.,99.)
	elif game.page=="maps":location=Vector2(mid.x+237.,42.)
	elif game.page in ["guide","shop","options"]:location.y=h-19.
	var short:bool=game.page=="battle"
	var note:String="存档异常，暂停查看原因" if short else game.book.fault
	var width:=clampf(note.length()*18.+60.,252.,675.)
	if short:location.x=22.+width*.5
	plate(frame(location,width,36.),Color("401e2c"),Color("ff9f75"),11,2)
	words(note,location,17,MILK,1,0,width-16.)

func _modal(x:float,y:float,cancel:bool=false)->Rect2:
	targets.clear()
	draw_rect(get_rect(),FADE)
	hit("cancel" if cancel else "block",get_rect())
	var r:=frame(mid,x,y)
	placard(r,Color("d6ab64"),Color("0b2436fc"))
	return r

func _wordmark(p:Vector2,k:float)->void:
	var pixels:=roundi(k*79.)
	var title:="体素奇境塔防"
	var font:=fonts[2]
	var len:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x
	var a:=p+Vector2(-len*.5,(font.get_ascent(pixels)-font.get_descent(pixels))*.5)
	for j in title.length():
		var c:=title[j]
		var point:=(a+Vector2(j*pixels,(-3. if j in [0,5] else 2.)*k)).round()
		var tint:=MILK if j<=3 else SUN
		draw_string_outline(font,point+Vector2(0,7),c,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,13,DEEP)
		draw_string_outline(font,point,c,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,11,Color("0a2a3e"))
		draw_string(font,point+Vector2(0,6),c,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color("b97432") if j>3 else Color("82afbf"))
		draw_string(font,point+Vector2(0,3),c,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,AMBER if j>3 else Color("bce7e5"))
		draw_string(font,point,c,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,tint)
	var y:=p.y+pixels*.78
	words("V O X E L   W O N D E R G U A R D",Vector2(p.x,y),17,MILK,2,0,327.,1.)
	for side in [-1,1]:
		line(Vector2(p.x+161.*side,y),Vector2(p.x+198.*side,y),SUN,2.0)
		gem(Vector2(p.x+206.*side,y),5.,SUN)

static func run_title(state:Variant,button:bool=false)->String:
	if state.phase=="victory":return "查看通关结算" if button else "已通关"
	var label:="第 %d 波" % (int(state.wave)+int(state.phase=="ready"))
	if state.endless:label="无尽 "+label
	return ("继续" if button else "")+label

func title_screen()->void:
	var x:=maxf(343.,w*.226)
	var a:=Vector2(x,mid.y)
	var right:=x+maxf(374.,w*.238)
	shade(Rect2(0,0,x-9.,h),Color("061b2bfa"),Color("061c2deb"))
	shade(Rect2(x-9.,0,197.,h),Color("061c2deb"),Color("0a283ab9"))
	shade(Rect2(x+188.,0,right-x-188.,h),Color("0a283ab9"),Color("0b293b00"))
	shade(Rect2(0,h-164.,w,164.),Color("03132100"),Color("03132192"),true)
	var stamp:=a-Vector2(0,327.)
	if prefs.motion:stamp.y+=sin(t*1.8)*3.
	for side in [-1,1]:
		for j in 3:
			var start:=stamp+Vector2(side*(66.+5.*j),-15.+j*15.)
			var finish:=start+Vector2(side*(79.-j*23.),-15.)
			line(start,finish,SUN if j==0 else Color("d9ae6399"),6.-1.*j)
		gem(stamp+Vector2(side*169.,-27.),6.8,Color("ebce85"))
	img(SEAL,stamp,137.)
	_wordmark(a-Vector2(0,199),1.03)
	var slot:int=game.book.last
	var resume_ok:bool=slot>=0
	var ofs:=a-Vector2(0,24 if resume_ok else 6)
	var main_button:=mark("continue" if resume_ok else "maps",frame(ofs,380,78),false,19,"gold")
	var p:=main_button.get_center()
	triangle(p-Vector2(145.,0),13.,Color("5d3516"))
	if resume_ok:
		left("继续游戏",p-Vector2(116,14),25,Color("4d2d17"),2)
		var state:Dictionary=game.book.runs[slot].state
		var text:String=NAMES[floori(slot/3.)]+"  ·  "+DIFF[slot%3]+"  ·  "+run_title(state)
		left(text,p+Vector2(-117,17),16,Color("704621"),1,245.)
	else:words("开始游戏",p,27,Color("4d2d17"),2)
	strokes(p+Vector2(145.,0),1.,true,Color("9c5c28"))
	var y:=ofs.y+92.
	if resume_ok:
		btn("maps",frame(Vector2(x,y),380.,64.),"选择地图","",23)
		y+=78.
	btn("guide",frame(Vector2(x,y),380.,64.),"单位图鉴","",23)
	btn("options",frame(Vector2(x-100.,y+79),180.,60.),"设置","",22)
	btn("help",frame(Vector2(x+100.,y+79),180.,60.),"玩法","",22)
	var exit_box:=frame(Vector2(x,y+160.),140.,46.)
	if OS.has_feature("web"):
		words("进度保存在此浏览器" if game.book.persisted else "本次游玩不保存",exit_box.get_center(),17,HINT)
	else:
		hit("quit",exit_box)
		words("退出游戏",exit_box.get_center(),19,SUN if over=="quit" else HINT)
	endtext("晴日水车谷",Vector2(w-45,h-48),19,MILK,2)
	gem(Vector2(w-27,h-47),5.,SUN)

func maps()->void:
	var x:=300.
	shade(Rect2(0,0,475.,h),Color("061727fb"),Color("0a2635f4"))
	shade(Rect2(475.,0,337.,h),Color("0a2635f4"),Color("0b293800"))
	var r:=Rect2(52.,mid.y-390.,494.,784.)
	var a:=r.position
	left("选择地图",a+Vector2(12,29),39,MILK,2)
	var first:int=game.map_choice-game.map_choice%6
	for tab in ceili(game.OPEN_MAPS/6.):
		var label:="%d–%d" % [tab*6+1,mini(tab*6+6,game.OPEN_MAPS)]
		btn("isles%d"%tab,frame(a+Vector2(223.+101.*tab,30.),94.,54.),label,"",20,first==tab*6)
	var map_id:int=game.map_choice
	var diff:int=game.difficulty
	var q:int=Archive.key(map_id,diff)
	var resume_ok:bool=game.book.runs.has(q)
	var row_spacing:=68.
	for j in range(first,mini(first+6,game.OPEN_MAPS)):
		var center:=a+Vector2(236,71.+row_spacing*(j-first+.5))
		var p:=mark("map%d"%j,frame(center,463,row_spacing*.855),j==map_id,13)
		var b:=p.get_center()
		left("%02d" % (j+1),b+Vector2(-206,0),17.,SUN,2)
		left(NAMES[j],b+Vector2(-152,0),22,MILK,2)
		var best:Dictionary=game.book.score(Archive.key(j,diff))
		stars(best.stars,b+Vector2(153,1),27.)
	var y:=a.y+509.
	left("难度",Vector2(a.x+8.,y),19,HINT)
	for j in 3:
		btn("difficulty"+str(j),frame(Vector2(a.x+142+j*128.,y),117.,47),DIFF[j],"",20,j==diff)
	words(["适合放松游玩，开局 445 金币","需要搭配火力，开局 390 金币","敌人更强更快，开局 345 金币"][diff],Vector2(x-12,y+55),18,MILK)
	if resume_ok:
		btn("new",frame(Vector2(x-140.,y+128),196.,68.),"重新开始")
		btn("resume",frame(Vector2(x+98.,y+128),245.,68.),run_title(game.book.runs[q].state,true),"gold")
	else:btn("new",frame(Vector2(x-11.,y+128),456.,68.),"进入地图","gold",25)
	btn("cancel",frame(Vector2(x-11.,y+208),456.,51.),"返回")
	var coord:=Vector2((w+492.)*.5,h-72)
	plate(frame(coord,602.,76.),Color("0a2333ef"),Color("9f8757"),20)
	words("正在前往"+NAMES[map_id]+"…" if game._map!=map_id and game._map_wait>.07 else MOOD[map_id],coord-Vector2(0,15),20,MILK,1)
	var best:Dictionary=game.book.score(q)
	words("最佳  %d 波    ·    击败 %d 个敌人" % [best.wave,best.kills] if best.wave>0 else "20 波防守    ·    通关后可继续无尽模式",coord+Vector2(0,16),16,SUN)

func pause()->void:
	var r:=_modal(476,585)
	var x:=mid.x
	var y:=r.position.y
	words("已暂停",Vector2(x,y+61),36,MILK,2)
	words("%s   ·   %s   ·   %s" % [NAMES[sim.map_id],DIFF[sim.difficulty],run_title(sim)],Vector2(x,y+110),20,HINT)
	for j in 5:
		var label:String=["继续游戏","设置","玩法与操作","重新开始","返回主菜单" if game.guest or game.book.has_save_warning() else "保存并返回主菜单"][j]
		var cmd:String=["cancel","options","help","restart","menu"][j]
		btn(cmd,frame(Vector2(x,y+184.+j*77.),360.,60.),label,"gold" if j==0 else "")
	if game.book.has_save_warning():
		words(game.book.fault,Vector2(x,r.end.y-40),16,RED,1,0,r.size.x-25.)
	else:words("访客模式，本次游玩不保存" if game.guest else "当前进度已自动保存",Vector2(x,r.end.y-40),16,TEAL)

func confirmation()->void:
	var r:=_modal(542.,277.)
	var text:Array={
		"restart":["重新开始","将覆盖当前战局，已取得的星星会保留","重新开始"],
		"replace":["这里有未完成的战局","新游戏将覆盖这张地图当前难度的进度","重新开始"],
		"quit":["退出游戏","再次打开时可从主菜单继续","退出"],
		"resume":["继续游戏","从上一次保存的位置继续","继续"],
	}[game.page]
	if game.page=="quit" and game.book.has_save_warning():
		text=["有内容未能保存",game.book.fault,"仍然退出"]
	elif game.guest and game.page=="quit":
		text=["退出游戏","访客模式不会保留进度","退出"]
	words(text[0],mid-Vector2(0,75),30,MILK,2)
	words(text[1],mid-Vector2(0,13),19,HINT,1,0,r.size.x-39.)
	btn("cancel",frame(mid+Vector2(-119,67),203,57),"取消")
	btn("confirm",frame(mid+Vector2(119,67),203,57),text[2],"gold")

func _celebrate(elapsed:float)->void:
	# A mirrored pair of paper showers. The centre stays clear of the score.
	var paint:=[SUN,TEAL,Color("ff8369"),Color("b5a4ff"),MILK]
	for side in [-1.,1.]:
		for i in 32:
			var seed:=i*2.399963+float(side)
			var u:=elapsed-.13*float(i%4)
			if u<0. or u>2.47:continue
			var phase:=u/(1.31+.21*(i%6))
			if phase>=1.:continue
			var rise:=sin(PI*phase)*(.23+.41*absf(sin(seed)))
			var fly:float=292.+u*(85.+145.*absf(sin(seed*2.2)))+16.*sin(seed+u*7.)
			var pos:=mid+Vector2(side*fly,174.-rise*h+u*86.)
			var tint:Color=paint[i%5]
			tint.a=(1.-smoothstep(.54,1.,phase))*smoothstep(0.,.19,phase)
			if i%4==0:
				gem(pos,6.3*absf(cos(seed+u*8.))+1.4,tint)
			else:
				var axis:=Vector2.from_angle(u*5.+seed)*(4.+i%5)
				line(pos-axis,pos+axis,tint,2.6+absf(sin(u*6.+seed))*4.1)

func _award_stars(center:Vector2,elapsed:float)->void:
	for i in 3:
		var now:=elapsed-.081-i*.177
		var scale:=1.16 if i==1 else 1.
		var p:=center+Vector2((i-1)*86.,-9. if i==1 else 1.)
		var height:=76.*scale
		var active:bool=i<game.stars and now>=0.
		var k:=smoothstep(.0,.177,now)
		var pulse:=sin(k*PI)
		if not active or now<.16:
			img(STAR,p,height,Color(.32,.48,.61,.61))
		if active:
			if prefs.flashes and prefs.motion and now<.48:
				var glow:=1.-smoothstep(.04,.48,now)
				draw_circle(p,36.+(1.-glow)*18.,Color(SUN,.175*glow),true,-1,true)
				for j in 9:
					var axis:=Vector2.from_angle(j*TAU/9.+.27)
					gem(p+axis*(37.+now*64.),glow*6.,Color(MILK,glow))
			img(STAR,p-Vector2(0,15.*pulse),height*(k+.38*pulse),Color(1.,1.,1.,k))

func _distinction(center:Vector2)->void:
	# Only compare active units. Sold units are not present in the save file.
	var leader:Dictionary={}
	for unit in sim.towers:
		if unit.damage>0. and (leader.is_empty() or unit.damage>leader.damage):
			leader=unit
	var frame_box:=frame(center,471,98)
	plate(frame_box,Color("12364b"),Color("38657c"),16,3)
	if leader.is_empty():
		words("在弯道旁布防，能多攻击几次",center,20,TEAL)
		return
	var rank:int=leader.level-1 if leader.level<4 else 2+leader.branch
	var role:=Cast.TOWERS.find(leader.kind)
	var pos:=center-Vector2(180.,1.)
	draw_circle(pos,40.,Color("0a263b"),true,-1,true)
	draw_arc(pos,40.,0.,TAU,80,Color(SWATCH[role],.63),1.5,true)
	model(leader.skin,role,rank,pos,89.)
	left("在场最高伤害",center+Vector2(-116.,-22),17,TEAL,1)
	left(leader.stats.name,center+Vector2(-116.,13),24,MILK,2,170.)
	endtext("%d 伤害" % roundi(leader.damage),center+Vector2(210.,-15),22,SUN,2,157.)
	endtext("击败 %d" % leader.kills,center+Vector2(210.,18),17,HINT)

func result()->void:
	var cleared:bool=game.page=="victory"
	var elapsed:=maxf(.0,t-page_entered) if prefs.motion else 4.
	targets.clear()
	draw_rect(get_rect(),FADE)
	hit("block",get_rect())
	if cleared and elapsed<3.:_celebrate(elapsed)
	var r:=frame(mid+Vector2(0,12),616,694)
	var y:=r.position.y
	var x:=mid.x
	var gilt:=SUN if cleared else Color("d28a7c")
	placard(r,gilt.darkened(.16),Color("0a2133fc"))
	for s in [-1.,1.]:
		var mount:=Vector2(x+s*71.,y+39)
		for j in 3:
			var offset:=Vector2(0.,j*10.)
			line(mount+offset,mount+offset+Vector2(s*(113.-28.*j),-14.),gilt if j==0 else Color(gilt,.45),3.5)
		gem(Vector2(x+s*200.,y+22.),5.7,gilt)
		rivet(Vector2(x+s*281.,r.end.y-25),4.5)
	img(SEAL,Vector2(x,y+19.),108.,Color.WHITE if cleared else Color(.82,.79,.81))
	var headline:="守住了！" if cleared else ("无尽远征结束" if sim.endless else "防线失守")
	words(headline,Vector2(x,y+101.),40,SUN if cleared else MILK,2)
	if cleared:
		_award_stars(Vector2(x,y+177.),elapsed)
	else:
		var record:Dictionary=game.book.score(Archive.key(sim.map_id,sim.difficulty))
		words("已守住 %d 波    ·    最佳 %d 波" % [maxi(0,sim.wave-1),record.wave],Vector2(x,y+167.),25,SUN,2)
		words("试试让聚光优先攻击最强的敌人" if not sim.endless else "已守住主线全部 20 波",Vector2(x,y+202.),17,HINT)
	words("%s    ·    %s" % [NAMES[sim.map_id],DIFF[sim.difficulty]],Vector2(x,y+247),24,MILK,2)
	words("击败 %d 个敌人     剩余生命 %d / %d" % [sim.kills,sim.lives,sim.max_lives],Vector2(x,y+282.),19,HINT)
	_distinction(Vector2(x,y+359.))
	btn("endless" if cleared else "retry",frame(Vector2(x,y+473.),451.,70.),"进入无尽模式" if cleared else "再来一次","gold",25)
	btn("next" if cleared else "maps",frame(Vector2(x,y+557.),451.,62.),"下一张地图" if cleared else "选择地图")
	btn("menu",frame(Vector2(x,y+634.),451.,58.),"返回主菜单")

func _switch(key:String,label:String,anchor:Vector2)->void:
	left(label,anchor,19,MILK)
	var on:bool=prefs[key]
	var a:=mark("toggle_"+key,frame(anchor+Vector2(261,0),92.,41.),on,21)
	var p:=a.get_center()
	draw_circle(p+Vector2(22. if on else -22.,0),13,TEAL if on else HINT,true,-1,true)
	words("开" if on else "关",p+Vector2(-14. if on else 14.,0),16,MILK if on else HINT)

func _choices(key:String,label:String,vals:Array,anchor:Vector2)->void:
	left(label,anchor,19,MILK)
	var span:=520./vals.size()
	for i in vals.size():
		var sel:bool=(int(prefs[key])==i)
		var field:=frame(anchor+Vector2(160.+span*(i+.5),0),span-8.,46.)
		btn("set_%s_%d" % [key,i],field,vals[i],"",18,sel)

func options()->void:
	var r:=_modal(860.,695.,true)
	var a:=r.position
	left("游戏设置",a+Vector2(46,50),30,MILK,2)
	cross("cancel",a+Vector2(806,49))
	for j in 3:
		btn("section%d"%j,frame(a+Vector2(171.+j*259.,125),243.,53.),["画面","声音","操作与辅助"][j],"",20,j==section)
	var x:=a.x+78.
	var y:=a.y+212.
	if section==0:
		_choices("quality","画质",["低","中","高","极致"],Vector2(x,y))
		_choices("limit","帧率上限",["30 帧","60 帧","120 帧","不限"],Vector2(x,y+74))
		_choices("rightbar","战斗界面",["底部横栏","右侧竖栏"],Vector2(x,y+148))
		if OS.has_feature("web"):
			words("每次打开默认低画质，可在本次游玩中调高",Vector2(mid.x,y+222.),19,HINT)
			_switch("fps","显示帧率",Vector2(x,y+304))
		else:
			_choices("res","窗口大小",["1280×720","1440×810","1600×900","1920×1080"],Vector2(x,y+222))
			_switch("fullscreen","全屏显示",Vector2(x,y+304))
			_switch("fps","显示帧率",Vector2(x+382.,y+304))
			words("可用 F11 切换全屏，窗口尺寸按屏幕空间自动适配",Vector2(mid.x,y+371.),17,HINT,0)
	elif section==1:
		var names:=["主音量","音乐","战斗与界面","环境声音"]
		var keys:=["volume","music","effects","ambience"]
		for i in 4:
			var key:String=keys[i]
			var yy:=y+i*96+20.
			var p:=Vector2(x,yy)
			var value:float=prefs[key]*.01
			left(names[i],p,20)
			var track:=Rect2(p+Vector2(188.,-9.),Vector2(396.,18.))
			bar(track,value,TEAL,Color("061928"))
			draw_circle(track.position+Vector2(value*396.,9.),11.,MILK,true,-1,true)
			hit("slide_"+key,track.grow(13.))
			btn("minus_"+key,frame(p+Vector2(146.,0),39), "−")
			btn("plus_"+key,frame(p+Vector2(627.,0),39), "+")
			endtext("%d%%" % prefs[key],p+Vector2(715.,0.),18,SUN)
	else:
		var keys:=["motion","flashes","bars","coins","auto","tutorial","unfocus"]
		var names:=["镜头震动与缓动","明亮闪光","敌人生命条","击败金币提示","自动开波","新手提示","切出游戏时暂停"]
		for i in keys.size():
			_switch(keys[i],names[i],Vector2(x+382.*(i%2),y+floori(i/2.)*87.+14.))
		words("关掉明亮闪光，可减弱爆炸亮度并关闭瞬时灯光",Vector2(mid.x,y+367),17,HINT)
	btn("cancel",frame(Vector2(mid.x,r.end.y-57.),328.,55.),"完成","gold",22)

func help()->void:
	var r:=_modal(880.,772.,true)
	var a:=r.position
	left("玩法与操作",a+Vector2(52,56),32,MILK,2)
	cross("cancel",a+Vector2(825,54))
	var instructions:=TOUCH_HELP if touch else HELP
	for i in instructions.size():
		var p:=a+Vector2(55.,125.+i*113.)
		gem(p+Vector2(3,0),7.,SUN)
		left(instructions[i][0],p+Vector2(25,0),21,SUN,2)
		var s:String=instructions[i][1]
		draw_multiline_string(fonts[0],p+Vector2(25.,42.),s,HORIZONTAL_ALIGNMENT_LEFT,721.,21 if touch else 18,3,HINT,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE)
	btn("cancel",frame(Vector2(mid.x,r.end.y-58.),300.,56.),"知道了","gold")

func guide()->void:
	if game.display.showcase:
		_showcase()
		return
	draw_rect(get_rect(),Color("061826dc"))
	var r:=frame(mid,1470.,832.)
	placard(r,Color("d6ae70"),Color("0c2333fa"))
	var a:=r.position
	var turn=game.display
	var foe:bool=turn.foe
	var nc:=7 if foe else 6
	var pick:int=turn.index
	var skin:int=turn.skin
	var row:int=turn.row
	left("单位图鉴",a+Vector2(46,57),34,MILK,2)
	btn("show_allies",frame(a+Vector2(363.,56.),224.,51.),"防御单位","",21,not foe)
	btn("show_foes",frame(a+Vector2(606.,56.),224.,51.),"怪物","",21,foe)
	cross("cancel",a+Vector2(1416,56))
	var play:=mark("demo",frame(a+Vector2(1141,54),223.,50.),false,14,"gold")
	triangle(play.get_center()-Vector2(77.,0),10.4,Color("653725"))
	words("动作演示" if foe else "攻击演示",play.get_center()+Vector2(10,0),21,Color("502d17"),2)
	var cols:=795./nc
	var rows:=4 if foe else PAGE_ROWS
	var first:=skin-skin%rows
	var total:=Battle.SKIN_COUNT if foe else Battle.TOWER_COUNT
	for tab in ceili(float(total)/rows):
		var start:=tab*rows
		btn("shelf%d"%start,frame(a+Vector2(766.+75.*tab,56.),71.,55.),
			"%d–%d"%[start+1,mini(total,start+rows)],"",18,start==first)
	var stride:=644./mini(rows,total-first)
	var thumb:=minf(cols-13.,stride-40.)
	for y in range(first,mini(total,first+rows)):
		for xx in nc:
			if not foe and game.stock[xx][y].is_empty():continue
			var p:=a+Vector2(29.+(xx+.5)*cols,103.+stride*(y-first+.5))
			var b:=mark("view_%d_%d"%[xx,y],frame(p,cols-8.,stride-8.),pick==xx and y==skin,12)
			var name_text:String=sim.enemy_name(Cast.ENEMIES[xx],y) if foe else game.stock[xx][y].name
			model(y,xx,5 if foe else 0,b.get_center()-Vector2(0,11.),thumb)
			words(name_text,b.get_center()+Vector2(0,stride*.5-21.),18,MILK,1,0,b.size.x-8.)
	left("拖动模型旋转    双指开合缩放" if touch else "拖动旋转    滚轮缩放    方向键切换单位",a+Vector2(37.,786),17,HINT)
	if not touch:endtext("空格播放演示",a+Vector2(816.,786.),17,SUN)
	var area:=frame(a+Vector2(1141.,325.),570.,441.)
	rect(area,Color("13384e"),24,Color("385c6c"),2)
	var center:=area.get_center()
	for j in 3:
		draw_arc(center,156.+j*19.,0.,TAU,100,Color("80d1ff12"),1.5,true)
	draw_texture_rect(turn.get_texture(),area.grow(-3.),false)
	hit("orbit",area)
	var p:=a+Vector2(1141.,611.)
	if foe:
		words(sim.enemy_name(Cast.ENEMIES[pick],skin),p,28,SUN,2)
		words(Battle.boss_tip(skin) if pick==6 else EVENTS[pick],p+Vector2(0,53),21,MILK,1,0,549.)
		var life_text:="终点损失  4 至 12  生命" if pick==6 else "终点损失  %d  生命" % Battle.CREATURES[Cast.ENEMIES[pick]][3]
		words(life_text,p+Vector2(0,107),18,HINT)
	else:
		var info:Dictionary=sim.info(Cast.TOWERS[pick],mini(4,row+1),maxi(0,row-2),skin)
		for j in 5:
			var item:Dictionary=sim.info(Cast.TOWERS[pick],mini(4,j+1),maxi(0,j-2),skin)
			btn("evolve%d"%j,frame(p+Vector2((j-2)*114.,-22),106.,58. if touch else 41.),"等级 %d" % (j+1) if j<3 else item.label,"",17,j==row)
		words(info.name+"   ·   "+info.label,p+Vector2(0,36.),26,SUN,2)
		words(info.effect,p+Vector2(0,80.),20,MILK,1,0,530.)
		words(info.trait,p+Vector2(0,122.),18,TEAL,1,0,530.)

func _showcase()->void:
	var r:=_modal(1518.,834.)
	var origin:=r.position
	var view=game.display
	var foe:bool=view.foe
	var index:int=view.index
	var skin:int=view.skin
	var row:int=view.row
	var kind:String=Cast.ENEMIES[index] if foe else Cast.TOWERS[index]
	var info:Dictionary={} if foe else sim.info(kind,mini(4,row+1),maxi(0,row-2),skin)
	var tint:Color=SUN if foe else SWATCH[index]
	var title:String=sim.enemy_name(kind,skin) if foe else info.name
	var role:String=["轻兵","突进","重甲","浮空","分裂","护卫","首领"][index] if foe else ROLES[index]
	var top:=origin+Vector2(48,54)
	left("动作演示" if foe else "攻击演示",top,31,MILK,2)
	gem(top+Vector2(152.,0.),6.,tint)
	left(title,top+Vector2(180.,0.),26,tint,2,308.)
	endtext("拖动旋转    双指开合缩放" if touch else "拖动旋转    滚轮缩放    空格暂停",origin+Vector2(1132.,56.),18,HINT)
	btn("cancel",frame(origin+Vector2(1378.,54.),188.,48.),"返回图鉴","",19)
	var area:=Rect2(origin+Vector2(34.,102.),Vector2(1104.,621.))
	var c:=area.get_center()
	var low:=Color("103143").lerp(tint,.061)
	plate(area.grow(6.),Color("0c1e2c"),Color("51718a"),15,3)
	shade(area,Color("101f35"),low,true)
	for j in 6:
		var span:=206.+15.*j
		draw_arc(c,span,.0,TAU,115,Color(tint,.06 if j%2 else .037),1.2,true)
	for side in [-1.,1.]:
		for j in 2:
			var pos:=c+Vector2(side*(area.size.x*.5-29),-area.size.y*.5+29+j*(area.size.y-58.))
			gem(pos,6.,Color(tint,.59))
			line(pos-Vector2(13.*side,0),pos-Vector2(91.*side,0),Color(tint,.31),1.4)
	draw_texture_rect(view.get_texture(),area,false)
	hit("orbit",area)
	var x:=origin.x+1324.
	var y:=origin.y
	model(skin,index,5 if foe else row,Vector2(x,y+198.),168.)
	words(title,Vector2(x,y+309),28,MILK,2,0,326.)
	var badge:=role if foe else "%s    ·    %s" % [role,info.label]
	words(badge,Vector2(x,y+357),22,tint,2)
	line(Vector2(x-133.,y+396.),Vector2(x+133.,y+396.),Color("456573"))
	var phrase:String=(Battle.boss_tip(skin) if index==6 else EVENTS[index]) if foe else info.effect
	var extra:String=("终点损失 4 至 12 生命" if index==6 else "终点损失 %d 生命"%Battle.CREATURES[kind][3]) if foe else info.trait
	words(phrase,Vector2(x,y+441),19,MILK,1,0,306.)
	words(extra,Vector2(x,y+484.),18,HINT if foe else TEAL,1,0,306.)
	btn("demo_play",frame(Vector2(x,y+580.),285.,55.),"继续" if game.show_paused else "暂停","gold",22)
	btn("demo_slow",frame(Vector2(x-76.,y+653.),134.,49.),"半速","",19,game.show_slow)
	btn("demo",frame(Vector2(x+76.,y+653.),134.,49.),"重播","",19)
	btn("demo_prev",frame(Vector2(x-76.,y+775.),134.,49.),"上一个","",19)
	btn("demo_next",frame(Vector2(x+76.,y+775.),134.,49.),"下一个","",19)
	if foe:
		for j in 7:
			var p:=Vector2(origin.x+115.+j*157.,y+776.)
			var card:=mark("view_%d_%d"%[j,skin],frame(p,147.,64.),j==index,10)
			model(skin,j,5,card.get_center()-Vector2(43,1),62)
			words(sim.enemy_name(Cast.ENEMIES[j],skin),card.get_center()+Vector2(26,0),16,MILK,1,0,85)
	else:
		for j in 5:
			var item:Dictionary=sim.info(kind,mini(4,j+1),maxi(0,j-2),skin)
			var p:=Vector2(origin.x+145.+220.*j,y+776.)
			var card:=mark("evolve%d"%j,frame(p,208.,67.),j==row,12)
			model(skin,index,j,card.get_center()-Vector2(65,0),68)
			var label:String="等级 %d"%(j+1) if j<3 else "进化  "+item.label
			words(label,card.get_center()+Vector2(28.,0),19,tint if j==row else MILK,2,0,127.)
