extends SceneTree
## Run this same script against the old and new source trees. Write synthetic
## mid-wave records to a new file outside user://. No player profiles are opened.
const Battle = preload("res://sim/battle.gd")
const Layout = preload("res://world/layout.gd")
const Strategy = preload("res://sim/strategy.gd")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() not in [2,3] or args[0] not in ["write","check"] or not args[1].is_absolute_path():
		push_error("Use -- write|check ABSOLUTE_PATH [MAP_COUNT]")
		quit(1)
		return
	# The historical comparison with 2.0 covers twelve maps. For later
	# baselines pass the number present in both checkouts explicitly.
	var count:=int(args[2]) if args.size()==3 else 12
	if count<1 or count>Layout.MAP_COUNT:
		push_error("Map count outside this checkout")
		quit(1)
		return
	var rows: Array = []
	var write := args[0]=="write"
	if write:
		if FileAccess.file_exists(args[1]):
			push_error("Choose an unused path for the fixture")
			quit(1)
			return
	else:
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
		if not parsed is Array or parsed.size()!=count*3:
			push_error("Expected %d checkpoints" % (count*3))
			quit(1)
			return
		rows = parsed
	for id in count:
		var land := Layout.new(id)
		# Compare route coordinates, terrain and exclusions without relying
		# on the equivalence of a small number of successful placements.
		var shape := var_to_bytes([land.path,land.hills,land.props,land.contour,land.dials,
			land.watercourse,land.tributary,land.terraces,land.levels]).hex_encode()
		for diff in 3:
			var sim := Battle.new()
			var bot := Strategy.new(land,"tactical")
			var index := id*3+diff
			if write:
				sim.setup(land.path,diff,id)
				while sim.wave<5:
					if sim.phase=="ready" and not bot.begin(sim):
						push_error("Bot cannot start")
						quit(1)
						return
					if sim.phase!="active":
						push_error("Early defeat")
						quit(1)
						return
					bot.fight(sim)
					sim.step(.1)
					sim.take_events()
				for i in 55:
					bot.fight(sim)
					sim.step(.1)
					sim.take_events()
				rows.append({"save":sim.snapshot(),"shape":shape if diff==0 else ""})
			var data = JSON.parse_string(JSON.stringify(rows[index].save,"",true,true))
			if (rows[id*3].shape!=shape or not sim.restore(data,land.path)
					or sim.difficulty!=diff or sim.map_id!=id or sim.wave!=5 or sim.phase!="active"):
				push_error("Board or checkpoint mismatch at %d/%d" % [id,diff])
				quit(1)
				return
			for tower in sim.towers:
				if not land.can_build(tower.pos):
					push_error("Occupied tower site at %d/%d" % [id,diff])
					quit(1)
					return
			for i in 1200:
				if sim.phase!="active":break
				bot.fight(sim)
				sim.step(.1)
				sim.take_events()
			var result := [sim.phase,sim.gold,sim.kills,sim.lives,sim.spawned,sim.towers.size()]
			if write:
				rows[index].result=result
			elif JSON.stringify(rows[index].result)!=JSON.stringify(JSON.parse_string(JSON.stringify(result))):
				push_error("Wave outcomes diverged at %d/%d" % [id,diff])
				quit(1)
				return
	if write:
		var out := FileAccess.open(args[1],FileAccess.WRITE)
		if not out:
			quit(1)
			return
		out.store_string(JSON.stringify(rows,"",true,true))
		out.close()
	print("CHECKPOINTS ",args[0]," ",rows.size())
	quit()
