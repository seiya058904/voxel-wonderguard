extends SceneTree
## Export the exact names and upgrade branches from the release data.
## godot --path game --headless --script ../tools/roster.gd
const Battle=preload("res://sim/battle.gd")
const Cast=preload("res://units/cast.gd")
const Ink=preload("res://ui/ink.gd")
const SERIES:=["机械工坊","山门奇术","极地潮汐","奇趣食堂","林间精灵","星际远征","灯会乐团","深潜炮台",
	"蜜风温室","赤铜矿峡","云鲸邮局","月莲瓷庭","发条乐团","星夜魔术","星海哨站","重装防线"]

func _initialize()->void:
	var battle:=Battle.new()
	var rows:=[]
	var names:={}
	if SERIES.size()!=Battle.TOWER_COUNT or Battle.SKIN_COUNT>Battle.TOWER_COUNT:
		push_error("Check the field guide series against the portrait sheets")
		quit(1)
		return
	for skin in Battle.TOWER_COUNT:
		var row:={"series":SERIES[skin],"guards":[],"enemies":[]}
		for i in Cast.TOWERS.size():
			var k:String=Cast.TOWERS[i]
			var info:=battle.info(k,1,0,skin)
			if info.is_empty():continue
			var unit:={"name":info.name,"role":Ink.ROLES[i],"trait":info.trait,"levels":[]}
			for j in 5:
				var step:=battle.info(k,mini(4,j+1),maxi(0,j-2),skin)
				unit.levels.append([step.label,step.effect,step.price])
			row.guards.append(unit)
			names[unit.name]=true
		if skin<Battle.SKIN_COUNT:
			for k in Cast.ENEMIES:
				var label:=battle.enemy_name(k,skin)
				row.enemies.append({"name":label,"tip":Battle.boss_tip(skin) if k=="boss" else ""})
				names[label]=true
		rows.append(row)
	if names.size()!=Battle.Arsenal.UNIT_COUNT+Battle.SKIN_COUNT*Cast.ENEMIES.size():
		push_error("Unit names are not unique")
		quit(1)
		return
	var out:=FileAccess.open("res://../docs/roster.json",FileAccess.WRITE)
	if not out:
		push_error("Cannot write docs/roster.json")
		quit(1)
		return
	out.store_string(JSON.stringify(rows,"\t",true)+"\n")
	out.close()
	print("Checked ",names.size()," unique names, groups ",rows.size())
	quit()
