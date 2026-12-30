extends RefCounted
## Godot 4.7 can wait forever in exit_languages_threads if work is still in
## the low-priority FIFO at shutdown (godotengine/godot#126038). Stop issuing
## frames first. A low-priority marker then waits behind previously queued
## pipelines without increasing worker count or guessing a hardware timeout.

static func _marker()->void:
	pass

static func drain(tree:SceneTree)->void:
	await tree.process_frame
	# Yield to the window event pump while waiting. An uncapped, non-drawing
	# loop would otherwise spin through hundreds of frames per millisecond.
	Engine.max_fps=60
	RenderingServer.render_loop_enabled=false
	RenderingServer.force_sync()
	var marker:=WorkerThreadPool.add_task(_marker,false,"VoxelWonderguard render drain")
	while not WorkerThreadPool.is_task_completed(marker):
		await tree.process_frame
	WorkerThreadPool.wait_for_task_completion(marker)
