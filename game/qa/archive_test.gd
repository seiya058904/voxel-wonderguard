extends SceneTree
const Archive = preload("res://core/archive.gd")
const Battle = preload("res://sim/battle.gd")
const Layout = preload("res://world/layout.gd")
var failed := 0
var checks := 0
const ROUNDS:=16

func check(cond:bool, item:String) -> void:
	checks+=1
	if not cond:
		failed += 1
		push_error("Archive test failed: "+item)

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if args.size()==2 and args[0]=="peer":
		_peer(args[1])
		quit(int(failed>0))
		return
	var base := ProjectSettings.globalize_path("res://../scratch/checkpoint_%d_%d" % [Time.get_unix_time_from_system(),OS.get_process_id()])
	if DirAccess.dir_exists_absolute(base):
		push_error("Archive test folder already exists")
		quit(1)
		return
	var archive := Archive.new(base)
	var old := Archive.new(base)
	var sim := Battle.new()
	var land := Layout.new(0)
	sim.setup(land.path,0,0)
	var unit := sim.build("mortar",Vector2(-4,-1),1)
	check(unit>0 and land.can_build(Vector2(-4,-1)),"cross-theme construction")
	check(archive.checkpoint(sim),"first checkpoint")
	check(not old.checkpoint(sim),"stale campaign cannot override")
	sim.start_wave()
	for frame in 53: sim.step(0.06)
	check(archive.checkpoint(sim),"second checkpoint")
	archive.prefs.music=43
	check(archive.save_profile(),"profile")
	var imported:=Archive.new(base.path_join("new"),true,base)
	check(imported.last==0 and imported.prefs.music==43 and imported.resume(Battle.new(),land,0),"legacy save and settings imported")
	var stamp:=FileAccess.get_sha256(base.path_join("profile.1.json"))
	imported.prefs.music=77
	check(imported.save_profile() and Archive.new(base.path_join("new"),true,base).prefs.music==77,"keep newer profile")
	check(FileAccess.get_sha256(base.path_join("profile.1.json"))==stamp,"old profile untouched")
	var again := Archive.new(base)
	var restored := Battle.new()
	check(again.last==0 and again.prefs.music==43 and again.resume(restored,land,0),"resume")
	check(restored.wave==1 and restored.tower(unit).skin==1 and restored.phase=="active","live state")
	for frame in 75:
		restored.step(0.06)
		sim.step(0.06)
	check(sim.gold==restored.gold and sim.kills==restored.kills and sim.enemies.size()==restored.enemies.size(),"deterministic")
	var broken := FileAccess.open(base.path_join("isle_0_0.0.json"),FileAccess.WRITE)
	broken.store_string("{incomplete")
	broken.close()
	var recovery := Archive.new(base)
	check(recovery.recovered and recovery.last==0 and recovery.resume(restored,land,0) and restored.wave==0,"fallback to previous")
	check(recovery.checkpoint(sim),"repair by normal save")
	var clean := Archive.new(base)
	check(not clean.recovered and clean.resume(restored,land,0) and restored.wave==1,"repaired")
	var a := Battle.new()
	a.setup(land.path,2,0)
	check(clean.checkpoint(a),"other difficulty")
	check(Archive.new(base).last==2 and clean.runs.size()==2,"slot isolation")
	a.phase="defeat"
	check(clean.checkpoint(a) and Archive.new(base).last==0,"finished run")
	_profiles(base.path_join("preferences"),land)
	_recovery(base,land)
	_processes(base,land)
	print("ARCHIVE ",checks," checks complete, failures=",failed," fixture=",base)
	quit(int(failed>0))

func _profiles(base:String,land)->void:
	var a:=Archive.new(base)
	var b:=Archive.new(base)
	a.prefs.music=41
	b.prefs.music=54
	b.prefs.volume=50
	b.prefs.slot2=3
	a.best["0"]={"stars":2,"wave":35,"kills":570}
	a.best["3"]={"stars":1,"wave":20,"kills":800}
	check(a.save_profile(),"other music and scores")
	a.prefs.rightbar=true
	check(a.save_profile(),"both peer generations are newer")
	b.best["0"]={"stars":3,"wave":20,"kills":2250}
	check(b.save_profile() and not b.has_save_warning(),"merge valid newer profiles")
	var fresh:=Archive.new(base)
	check(fresh.prefs.music==41 and fresh.prefs.rightbar and fresh.prefs.volume==50 and fresh.prefs.slot2==3,
		"same field prefers peer, independent fields are merged")
	check(fresh.score(0)=={"stars":3,"wave":35,"kills":2250} and fresh.score(3).stars==1,
		"preserve independent best values and untouched slots")
	b.prefs.effects=75
	check(b.save_profile(),"later unrelated preference")
	fresh=Archive.new(base)
	check(fresh.prefs.music==41 and fresh.prefs.rightbar and fresh.prefs.effects==75,
		"an old UI cannot overwrite untouched newer options")
	b.prefs.music=55
	check(b.save_profile() and Archive.new(base).prefs.music==55,"subsequent explicit music choice")
	var sim:=Battle.new()
	sim.setup(land.path)
	check(a.checkpoint(sim),"first active campaign")
	check(not b.checkpoint(sim) and b.has_save_warning(),"campaign conflict visible")
	check(b.save_profile() and b.has_save_warning(),"profile success cannot hide campaign conflict")
	sim.setup(land.path,1)
	check(b.checkpoint(sim) and b.has_save_warning(),"other slot success cannot hide campaign conflict")
	check(Archive.new(base).runs.size()==2,"independent campaign slots")
	# A late wake may use a free token but must never take a live one.
	check(a._claim(Time.get_ticks_msec()-1),"late wake claims ready token without another wait")
	check(not b._claim(Time.get_ticks_msec()-1),"late wake respects live lease")
	b.prefs.effects=31
	check(not b.save_profile() and b.fault==Archive.BUSY,"last option edit blocked by peer")
	check(a._release(),"peer returns token")
	b.prepare_close()
	check(Archive.new(base).prefs.effects==31 and b.fault==Archive.SLOT_CHANGED,
		"close retries the final option without hiding a campaign conflict")

func _put(path:String,value:String)->void:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	check(file!=null and file.store_string(value),"write isolated fixture")
	if file:file.close()

func _recovery(base:String,land)->void:
	var run:=Battle.new()
	run.setup(land.path)
	var casted:=Archive.new(base.path_join("invalid_settings"))
	casted.prefs.merge({"fullscreen":"yes","res":4,"music":0,"limit":-1,"motion":false},true)
	check(casted.save_profile(),"writer validates mixed preference types")
	var cleaned:=Archive.new(casted.folder)
	check(not cleaned.prefs.fullscreen and cleaned.prefs.res==Archive.Settings.res
		and cleaned.prefs.limit==Archive.Settings.limit and cleaned.prefs.music==0 and not cleaned.prefs.motion,
		"writer preserves valid values and restores defaults only for bad fields")
	var origin:=Archive.new(base.path_join("same_revision"))
	var other:=Archive.new(base.path_join("different_revision_source"))
	origin.prefs.music=37
	other.prefs.music=92
	check(origin.save_profile() and other.save_profile(),"two valid profiles with equal sequence")
	var collision:=origin.folder.path_join("profile.1.json")
	var foreign:=FileAccess.get_file_as_string(other.folder.path_join("profile.1.json"))
	_put(collision,foreign)
	check(not origin.save_profile() and origin.fault==Archive.PROFILE_CHANGED and FileAccess.get_file_as_string(collision)==foreign,
		"equal revision edit cannot be merged or replaced")
	_put(origin.folder.path_join("profile.0.json"),JSON.stringify({"v":"unknown"}))
	var malformed:=Archive.new(origin.folder)
	check(malformed.recovered and malformed.prefs.music==92,"invalid version type falls back to accepted generation")
	var legacy:=Archive.new(base.path_join("legacy"))
	var original:=JSON.stringify({"order":1,"state":run.snapshot()},"",false,true)
	_put(legacy.folder.path_join("isle_0_0.1.json"),JSON.stringify({
		"v":1,"rev":1,"text":original,"check":("1|"+original).sha256_text()}))
	legacy=Archive.new(legacy.folder)
	check(legacy.runs.size()==1 and not legacy.runs[0].has("record") and legacy.resume(run,land,0),
		"reload original slot without backup record")
	check(legacy.checkpoint(run) and Archive.new(legacy.folder).runs[0].has("record"),
		"upgrade slot without replacing the older generation")
	var corrupt:=base.path_join("corrupt")
	var old:=Archive.new(corrupt)
	old.prefs.music=68
	check(old.save_profile(),"profile baseline")
	var damaged:=corrupt.path_join("profile.0.json")
	_put(damaged,"{partial")
	run.wave=20
	run.phase="victory"
	run.kills=1050
	check(old.milestone(run)==3 and old.has_save_warning(),"untrusted revision blocks milestone")
	check(FileAccess.get_file_as_string(damaged)=="{partial","external edit preserved")
	run.setup(land.path)
	check(old.checkpoint(run) and old.has_save_warning(),"a fresh slot stores a fallback record")
	var recovered:=Archive.new(corrupt)
	check(recovered.recovered and recovered.score(0)=={"stars":3,"wave":20,"kills":1050},
		"recover milestone even when the profile cannot commit")
	check(recovered.save_profile(),"repair damaged generation on clean reopen")
	check(not Archive.new(corrupt).recovered,"repaired generations readable")
	var both:=base.path_join("unreadable")
	var blank:=Archive.new(both)
	check(blank.save_profile() and blank.save_profile(),"two valid profile generations")
	for generation in 2:
		_put(both.path_join("profile.%d.json"%generation),"broken-%d"%generation)
	var invalid:=Archive.new(both)
	check(invalid.incomplete and invalid.save_profile(),"preserve unreadable pair before replacement")
	var copies:=0
	for child in DirAccess.get_directories_at(both):
		if child.begins_with("recovery_profile_"):
			for generation in 2:
				var backup:=both.path_join(child).path_join("profile.%d.json"%generation)
				if FileAccess.get_file_as_string(backup)=="broken-%d"%generation:copies+=1
	check(copies==2,"both damaged files available in the recovery directory")
	var held:=base.path_join("foreign")
	var guarded:=Archive.new(held)
	var token:=held.path_join(Archive.GATE).path_join("ready")
	check(DirAccess.make_dir_recursive_absolute(token)==OK,"non-empty guard fixture")
	_put(token.path_join("note.txt"),"untouched")
	check(not guarded.save_profile() and guarded.has_save_warning(),"unexpected token contents block writing")
	check(FileAccess.get_file_as_string(token.path_join("note.txt"))=="untouched","foreign content preserved")
	var altered:=Archive.new(base.path_join("foreign-file"))
	check(altered.save_profile(),"create genuine ticket")
	var path:=altered.folder.path_join(Archive.GATE).path_join("ready")
	_put(path,"not a token")
	check(not altered.save_profile() and FileAccess.get_file_as_string(path)=="not a token",
		"nonempty file must not be treated as an empty token")

func _await_marker(base:String,name:String)->bool:
	var deadline:=Time.get_ticks_msec()+12000
	while Time.get_ticks_msec()<deadline:
		if DirAccess.dir_exists_absolute(base.path_join(name)):return true
		OS.delay_msec(2)
	return false

func _racers(base:String)->Array[Archive]:
	var out:Array[Archive]=[]
	for i in ROUNDS:
		out.append(Archive.new(base.path_join("round_%d"%i)))
	return out

func _run_writes(base:String,books:Array[Archive],land,peer:bool)->void:
	var run:=Battle.new()
	run.setup(land.path)
	if peer:run.build("mortar",Vector2(-4,-1),1)
	var start:=float(FileAccess.get_file_as_string(base.path_join("tick.txt")))
	if absf(start-Time.get_unix_time_from_system())>12.:
		check(false,"invalid shared clock")
		return
	for i in books.size():
		var book:=books[i]
		book.prefs["effects" if peer else "music"]=39 if peer else 25
		# The two processes use the same wall clock. Alternate two deliberate
		# lead-ins with two simultaneous starts, avoiding a one-sided race.
		var due:=start+i*.040+(.012 if i%4==int(peer) else 0.)
		var deadline:=Time.get_ticks_msec()+1200
		while Time.get_unix_time_from_system()<due and Time.get_ticks_msec()<deadline:OS.delay_usec(240)
		var clock:=Time.get_ticks_msec()
		if book.checkpoint(run):
			var tag:="peer_" if peer else "local_"
			check(DirAccess.make_dir_absolute(base.path_join(tag+str(i)))==OK,"winner marker")
		else:
			if book.fault!=Archive.SLOT_CHANGED:
				_put(book.folder.path_join("write_%d.txt"%OS.get_process_id()),
					"%s (%dms)"%[book.fault,Time.get_ticks_msec()-clock])
			check(book.fault==Archive.SLOT_CHANGED,"round %d stale slot: %s"%[i,book.fault])
		var saved:=book.save_profile()
		if not saved:
			_put(book.folder.path_join("merge_%d.txt"%OS.get_process_id()),book.fault)
		check(saved,"round %d concurrent settings: %s"%[i,book.fault])

func _peer(name:String)->void:
	var parts:=name.split("_")
	if parts.size()!=3 or parts[0]!="checkpoint" or not parts[1].is_valid_int() or not parts[2].is_valid_int():
		check(false,"invalid peer folder")
		return
	var base:=ProjectSettings.globalize_path("res://../scratch").path_join(name)
	if not DirAccess.dir_exists_absolute(base.path_join("parent")):
		check(false,"missing parent")
		return
	var books:=_racers(base)
	var borrowed:=Archive.new(base.path_join("parent_owned"))
	check(not borrowed.save_profile() and borrowed.fault==Archive.BUSY,
		"a child must not reclaim a live parent token")
	check(DirAccess.make_dir_absolute(base.path_join("peer"))==OK,"peer ready")
	if not _await_marker(base,"start"):
		check(false,"parent did not start")
		return
	_run_writes(base,books,Layout.new(0),true)
	var orphan:=Archive.new(base.path_join("abandoned"))
	check(orphan._claim(Time.get_ticks_msec()+200),"peer acquires last token")
	check(DirAccess.make_dir_absolute(base.path_join("held"))==OK,"peer holds token")
	check(_await_marker(base,"exit"),"parent saw held token")
	# Leave an owned empty token behind, as if the process stopped mid-save.
	if failed==0:DirAccess.make_dir_absolute(base.path_join("passed"))

func _processes(base:String,land)->void:
	var books:=_racers(base)
	var parent:=Archive.new(base.path_join("parent_owned"))
	check(parent._claim(Time.get_ticks_msec()+200),"parent reserves a live token")
	check(DirAccess.make_dir_absolute(base.path_join("parent"))==OK,"parent marker")
	var args:=PackedStringArray(["--headless","--path",ProjectSettings.globalize_path("res://"),
		"--script","res://qa/archive_test.gd","--","peer",base.get_file()])
	var pid:=OS.create_process(OS.get_executable_path(),args,false)
	if pid<=0 or not _await_marker(base,"peer"):
		check(false,"could not start disk race")
		return
	check(parent._release(),"release parent token")
	_put(base.path_join("tick.txt"),"%.4f"%(Time.get_unix_time_from_system()+.100))
	check(DirAccess.make_dir_absolute(base.path_join("start"))==OK,"start disk race")
	_run_writes(base,books,land,false)
	if not _await_marker(base,"held"):
		check(false,"peer timeout")
		return
	var waiting:=Archive.new(base.path_join("abandoned"))
	var start:=Time.get_ticks_msec()
	check(not waiting.save_profile() and waiting.fault==Archive.BUSY and Time.get_ticks_msec()-start<1000,
		"live owner denied within bounded time")
	check(DirAccess.make_dir_absolute(base.path_join("exit"))==OK,"allow peer exit")
	var deadline:=Time.get_ticks_msec()+8000
	while OS.is_process_running(pid) and Time.get_ticks_msec()<deadline:OS.delay_msec(4)
	check(not OS.is_process_running(pid) and DirAccess.dir_exists_absolute(base.path_join("passed")),
		"peer completed race checks and exited")
	var remaining:=Archive.LEASE_MS+5-(Time.get_ticks_msec()-start)
	if remaining>0:OS.delay_msec(remaining)
	check(waiting.save_profile() and not waiting.has_save_warning(),"reclaim abandoned token after exit")
	var peer_wins:=0
	for i in ROUNDS:
		var other:=DirAccess.dir_exists_absolute(base.path_join("peer_%d"%i))
		peer_wins+=int(other)
		var mine:=DirAccess.dir_exists_absolute(base.path_join("local_%d"%i))
		check(other!=mine,"exactly one winner in each slot")
		var result:=Archive.new(books[i].folder)
		check(result.runs.size()==1 and result.runs[0].state.towers.size()==int(other),
			"winning campaign retained")
		check(result.prefs.music==25 and result.prefs.effects==39 and not result.recovered,
			"both settings survive concurrent process writes")
	check(peer_wins>0 and peer_wins<ROUNDS,"both processes won at least once")
	print("Race: ",peer_wins," peer wins and ",ROUNDS-peer_wins," parent wins")
