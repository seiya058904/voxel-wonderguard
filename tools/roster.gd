extends SceneTree
## Export the exact names and upgrade branches from the release data.
## godot --path game --headless --script ../tools/roster.gd
const Battle=preload("res://sim/battle.gd")
const Cast=preload("res://units/cast.gd")
const Ink=preload("res://ui/ink.gd")

func _initialize()->void:
	var battle:=Battle.new()
	var rows:=[]
	var names:={}
	var total:=Battle.SKIN_COUNT
	for skin in total:
		var row:={"guards":[],"enemies":[]}
		for i in Cast.TOWERS.size():
			var k:String=Cast.TOWERS[i]
			var info:=battle.info(k,1,0,skin)
			var unit:={"name":info.name,"role":Ink.ROLES[i],"trait":info.trait,"levels":[]}
			for j in 5:
				var step:=battle.info(k,mini(4,j+1),maxi(0,j-2),skin)
				unit.levels.append([step.label,step.effect,step.price])
			row.guards.append(unit)
			names[unit.name]=true
		for k in Cast.ENEMIES:
			var label:=battle.enemy_name(k,skin)
			row.enemies.append({"name":label,"tip":Battle.boss_tip(skin) if k=="boss" else ""})
			names[label]=true
		rows.append(row)
	if names.size()!=total*(Cast.TOWERS.size()+Cast.ENEMIES.size()):
		push_error("Unit names are not unique")
		quit(1)
		return
	var out:=FileAccess.open("res://../docs/roster.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(rows,"\t",true)+"\n")
	out.close()
	print("Checked ",names.size()," unique names, groups ",rows.size())
	quit()
