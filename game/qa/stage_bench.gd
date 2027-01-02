extends SceneTree
## Separate CPU-side island construction costs. These are synchronous probes
## of the two code paths and do not measure draw completion or disk latency.
const Island=preload("res://world/island.gd")

func _initialize()->void:
	call_deferred("run")

func run()->void:
	var rows:=[]
	for i in Island.Layout.MAP_COUNT:
		var recipe:=Island.new()
		var baked:=Island.new()
		root.add_child(recipe)
		root.add_child(baked)
		await RenderingServer.frame_post_draw
		var begin:=Time.get_ticks_usec()
		recipe.build(i,2)
		var built:=Time.get_ticks_usec()
		var scene:=ResourceLoader.load(Island.file(i),"PackedScene",ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
		var loaded:=Time.get_ticks_usec()
		if not scene:
			push_error("Run qa/bake.gd before measuring")
			quit(1)
			return
		baked.mount(scene,2)
		var mounted:=Time.get_ticks_usec()
		if baked.layout.map_id!=i or baked.path!=recipe.path:
			push_error("Mismatched path")
			quit(1)
			return
		var row:={"map":i,"procedural_ms":(built-begin)*.001,"load_ms":(loaded-built)*.001,"mount_ms":(mounted-loaded)*.001}
		print("STAGES ",row)
		rows.append(row)
		recipe.queue_free()
		baked.queue_free()
		await process_frame
	var out:=FileAccess.open("res://../evidence/v11/stages.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(rows,"",true))
	out.close()
	quit()
