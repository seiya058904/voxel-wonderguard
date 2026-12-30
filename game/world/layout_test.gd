extends SceneTree
## Headless geometry checks. Pass -- --ascii to inspect the placement mask.
const Layout := preload("res://world/layout.gd")
var errors := 0

func _initialize() -> void:
	var ids := range(Layout.MAP_COUNT)
	if "--carp" in OS.get_cmdline_user_args():
		ids.assign([Layout.CARP])
	if "--reef" in OS.get_cmdline_user_args():
		ids.assign([Layout.REEF])
	for id: int in ids:
		var start := Time.get_ticks_usec()
		var land := Layout.new(id)
		var elapsed := Time.get_ticks_usec() - start
		check(land.length > 50 and land.length < 75, "Unexpected route length")
		check(not land.can_build(Vector2(NAN, INF)), "Invalid point accepted")
		check(not land.can_build(Vector2(-1000, 0)), "External point accepted")
		var clean := true
		for i in range(1, land.path.size()):
			var a := land.path[i - 1]
			var b := land.path[i]
			var side := a.direction_to(b).orthogonal() * Layout.ROAD
			var steps := ceili(a.distance_to(b) * 8.0)
			for k in steps + 1:
				var p := a.lerp(b, k / float(steps))
				for t in [-1.0, 0.0, 1.0]:
					var v: Vector2 = p + side * t
					var deck := (land.suspended() or land.on_bridge(v)) and land.surface(v) <= 0.0
					if not (land.surface(v) == 0.0 or deck) or land.can_build(v):
						check(not clean, "Blocked path edge at %s, map %d" % [v, id])
						clean = false
		var rows := ""
		var usable := 0
		var packed_count := 0
		var used := PackedVector2Array()
		for y in range(-Layout.EXTENT.y, Layout.EXTENT.y):
			for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
				var p := Layout.centre(x, y)
				if land.can_build(p):
					var ok := true
					for q in used:
						if q.distance_squared_to(p) < 1.65 * 1.65:
							ok = false
							break
					if ok:
						used.append(p)
						packed_count += 1
					usable += 1
					rows += "+" if not ok else "O"
				elif land.road2_at(x, y) < Layout.ROAD * Layout.ROAD:
					rows += "=" if land.on_bridge(p) or land.tile(x, y) < 0 else "#"
				elif land.tile(x, y) == Layout.VOID:
					rows += " "
				elif land.tile(x, y) == Layout.BED:
					rows += "~"
				elif land.tile(x, y) > 0:
					rows += "^"
				else:
					rows += "."
			rows += "\n"
		if "--ascii" in OS.get_cmdline_user_args():
			print(rows)
		if "--levels" in OS.get_cmdline_user_args():
			for y in range(-Layout.EXTENT.y, Layout.EXTENT.y):
				var row := ""
				for x in range(-Layout.EXTENT.x, Layout.EXTENT.x):
					var h := land.tile(x, y)
					if x % 4 == 0:
						row += " "
					row += " " if h == Layout.VOID else "~" if h < 0 else "%x" % roundi(h * 4)
				print("%5.2f %s" % [Layout.centre(0, y).y, row])
		print("Map %d: layout %.1f ms, route %.2f m, %.1f m² legal centres, %d disjoint sites" % [
			id, elapsed / 1000.0, land.length, usable * Layout.CELL * Layout.CELL, packed_count])
		check(usable >= 250, "Too little placement area")
		check(packed_count >= 24, "Too few disjoint tower sites")
	quit(1 if errors else 0)

func check(success: bool, report: String) -> void:
	if not success:
		errors += 1
		push_error(report)
