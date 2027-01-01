extends SceneTree
## Verify idempotence, same-frame cache misses and teardown with an outstanding job.

const Cast := preload("res://units/cast.gd")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, reason: String) -> void:
	if not ok:
		failures.append(reason)
		push_error(reason)

func _run() -> void:
	var cast := Cast.new()
	root.add_child(cast)
	var variants := {}
	for kind in Cast.ENEMIES:
		variants[kind] = range(Cast.FOE_STYLES.size())
	var expected := Cast.ENEMIES.size() * Cast.FOE_STYLES.size()
	var start := Time.get_ticks_usec()
	var frames := 0
	var previous := 0
	cast.prewarm(variants)
	cast.prewarm(variants)
	_check(cast._queue.size() == expected, "Duplicate queue entries")
	while cast._assets.size() < expected and Time.get_ticks_usec() - start < 10000000:
		await process_frame
		frames += 1
		_check(cast._assets.size() <= previous + 1, "Uploaded more than one mesh this frame")
		previous = cast._assets.size()
	_check(cast._assets.size() == expected, "Prewarm timeout")
	var total := Time.get_ticks_usec() - start
	cast.prewarm(variants)
	_check(cast._queue.is_empty(), "Re-enqueued cached meshes")
	start = Time.get_ticks_usec()
	for skin in Cast.FOE_STYLES.size():
		for kind in Cast.ENEMIES:
			var first := cast.enemy_preview(kind, skin) as MeshInstance3D
			var second := cast.enemy_preview(kind, skin) as MeshInstance3D
			_check(first.mesh == second.mesh and first.mesh.get_surface_count() == 1, "Preview not shared")
			first.free()
			second.free()
	var hit_time := Time.get_ticks_usec() - start
	cast.prepare_guard("bolt",4,2,7)
	cast.prepare_guard("bolt",4,2,7)
	_check(cast._queue.size()==1,"Duplicate guardian work")
	while cast._task!=-1 or not cast._queue.is_empty():await process_frame
	_check(cast._assets.has(cast._guard_id("bolt",4,2,7)),"Missing prewarmed upgrade")
	_check(cast._guard_id("frost",1,0,15)==cast._guard_id("frost",1,0,0),"Missing style fallback")
	cast.prepare_guard("bolt",4,2,14)
	cast.prepare_guard("sun",4,1,14)
	cast._process(0.0)
	_check(cast._task!=-1 and not cast._queue.is_empty(),"Gallery prefetch expected")
	cast.trim_gallery(8)
	_check(cast._queue.is_empty() and cast._assets.size()==8,"Trim while prefetching")
	while cast._task!=-1:await process_frame
	_check(cast._assets.size()==8,"Gallery repopulated after closing")
	cast.prepare_guard("bolt",4,2,14)
	cast._process(0.0)
	cast.trim_gallery(8)
	var claim := cast.preview("bolt",4,2,14)
	_check(cast._task==-1 and cast._assets.size()==9,"Visible request lost to trim")
	claim.free()
	cast.free()

	var interrupt := Cast.new()
	root.add_child(interrupt)
	interrupt.prewarm({"boss":[2, 1, 0]})
	interrupt._process(0.0)
	_check(interrupt._task != -1, "No worker launched")
	var now := interrupt.enemy_preview("boss", 2)
	now.free()
	_check(interrupt._task == -1 and interrupt._assets.size() == 1, "Immediate request did not claim worker")
	interrupt._process(0.0)
	_check(interrupt._task != -1, "Queue did not resume")
	interrupt.free()
	print("warmup=%d frames=%d total_ms=%.2f cached_pairs_ms=%.2f failures=%d" % [
		expected, frames, total / 1000.0, hit_time / 1000.0, failures.size()])
	if DisplayServer.get_name() != "headless":
		await preload("res://core/retirement.gd").drain(self)
	quit(1 if not failures.is_empty() else 0)
