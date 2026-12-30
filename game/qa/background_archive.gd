extends "res://qa/review_archive.gd"
## Same two-world replay as review_archive, but time the portion that occurs on
## the main thread. Join after timing so each sample can be reopened immediately.
## -- errors checks that writes rejected in the worker are surfaced even if
## a successful foreground operation joins the worker before the next poll.
var walls:Array[int]=[]

func _initialize()->void:
	if not OS.get_cmdline_user_args().has("errors"):
		super._initialize()
		return
	directory=ProjectSettings.globalize_path("res://../scratch/review_async_%d_%d" % [
		Time.get_unix_time_from_system(),OS.get_process_id()])
	if DirAccess.dir_exists_absolute(directory):
		push_error("QA directory already exists")
		quit(1)
		return
	_errors()
	if not failure.is_empty():push_error(failure)
	print("Background conflict ", "PASS" if failure.is_empty() else failure," ",directory)
	quit(int(not failure.is_empty()))

func _errors()->void:
	var land:=Layout.new(0)
	var sim:=Battle.new()
	sim.setup(land.path)
	var current:=Archive.new(directory)
	var old:=Archive.new(directory)
	if sim.build("mortar",Vector2(-4,-1),1)==0 or not current.checkpoint(sim,true) or not current.flush():
		failure="initial background checkpoint"
		return
	var expected:=sim.snapshot()
	sim.setup(land.path)
	if not old.checkpoint(sim,true):
		failure="cannot launch stale worker"
		return
	var until:=Time.get_ticks_msec()+3000
	while old.poll() and Time.get_ticks_msec()<until:OS.delay_msec(1)
	if old.fault!=Archive.SLOT_CHANGED or not old.has_save_warning():
		failure="poll lost a worker error"
		return
	if not old.checkpoint(sim,true) or old.flush() or old.fault!=Archive.SLOT_CHANGED:
		failure="explicit join lost a worker error"
		return
	var joined:=Archive.new(directory)
	sim.setup(land.path,1)
	if not current.checkpoint(sim):
		failure="fresh writer could not save other difficulty"
		return
	joined.prefs.volume=49
	if not joined.checkpoint(sim,true) or not joined.save_profile() or joined.fault!=Archive.SLOT_CHANGED:
		failure="foreground preference success hid a joined worker error"
		return
	var fresh:=Archive.new(directory)
	if fresh.recovered or fresh.incomplete or fresh.prefs.volume!=49 or fresh.runs.size()!=2:
		failure="concurrent save metadata"
		return
	if not fresh.resume(sim,land,0) or sim.snapshot()!=expected:
		failure="stale worker changed a live slot"

func _write(sim)->bool:
	var start:=Time.get_ticks_usec()
	var ok:bool=book.checkpoint(sim,true)
	var duration:=Time.get_ticks_usec()-start
	writes.append(duration)
	if sim.wave>=35:late.append(duration)
	if sim.enemies.size()>=75:high.append(duration)
	if not ok or not book.flush() or not book.fault.is_empty():
		failure="background write W%d %s"%[sim.wave,book.fault]
		return false
	walls.append(Time.get_ticks_usec()-start)
	for i in 2:
		var path:=directory.path_join("isle_%d_%d.%d.json"%[sim.map_id,sim.difficulty,i])
		if FileAccess.file_exists(path):
			var data:=FileAccess.open(path,FileAccess.READ)
			peak_bytes=maxi(peak_bytes,data.get_length())
			data.close()
	return true

func _report(label:String,values:Array[int])->void:
	super._report("foreground "+label,values)
	if label=="checkpoint":super._report("wall incl. worker",walls)
