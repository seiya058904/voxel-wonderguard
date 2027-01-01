extends RefCounted
## Two alternating generations, per island and difficulty. A failed write never
## invalidates the last known good generation. No user-provided resource paths.
const Battle = preload("res://sim/battle.gd")
const Layout = preload("res://world/layout.gd")
const LAST_UNIT := Battle.TOWER_COUNT-1
const Settings := {
	"quality": 2, "music": 68, "effects": 74, "ambience": 52, "fullscreen": false,
	"motion": true, "flashes": true, "bars": true, "coins": true, "fps": false,
	"volume": 78, "limit": 1, "unfocus": true, "tutorial": true, "res": 1, "auto": false, "rightbar": false,
	"slot0": 0, "slot1": 0, "slot2": 2, "slot3": 1, "slot4": 3, "slot5": 1
}
const Limits := {
	"quality": 3, "music": 100, "effects": 100, "ambience": 100, "volume": 100, "limit": 3, "res": 3,
	"slot0": LAST_UNIT, "slot1": LAST_UNIT, "slot2": LAST_UNIT-1,
	"slot3": LAST_UNIT-1, "slot4": LAST_UNIT-1, "slot5": LAST_UNIT-1
}
const MAX_BYTES := 4_000_000
const VERSION := 1
const MAX_REV := 9007199254740991
const GATE := ".wonderguard_writer_v2"
const WAIT_MS := 120
const LEASE_MS := 5000
const SLOT_CHANGED := "此战局已在别处更新，当前进度仅在本次游戏保留"
const PROFILE_CHANGED := "设置存档已变化，未能保存本次设置与纪录"
const BUSY := "存档正被占用或不可写，进度尚未保存"
static var _local_writer := Mutex.new()
var folder := "user://"
var persisted := true
var prefs := Settings.duplicate()
var best := {}
var runs := {}
var last := -1
var recovered := false
var incomplete := false
var fault := ""
var _heads := {}
var _stamps:Dictionary={}
var _commit:=Thread.new()
var _banned := {}
var _order := 0
var _local_prefs := Settings.duplicate()
var _disk_prefs := Settings.duplicate()
var _pending_name := ""
var _failures := {}
var _ticket := ""
var _lease:FileAccess

# Only copy validated, recognised generations into completely empty slots.
# The original directory is read-only. A failed or interrupted write is
# isolated in a staging file and cannot shadow a good generation.
func _adopt(source:String)->bool:
	var old:=DirAccess.open(source)
	if not old:return true
	var names:=["profile"]
	for i in Battle.MAP_COUNT*3:names.append(_filename(i))
	var ok:=true
	for name in names:
		if FileAccess.file_exists(_file(name,0)) or FileAccess.file_exists(_file(name,1)):continue
		var copies:=[]
		for i in 2:
			var leaf:=_file(name,i).get_file()
			if not old.file_exists(leaf):continue
			var file:=source.path_join(leaf)
			if old.is_link(leaf):
				ok=false
				continue
			var gen:=_parse(file)
			if gen.is_empty() or gen.rev%2!=i:
				ok=false
				continue
			copies.append([gen.rev,file,_stamp(file)])
		if copies.is_empty():continue
		copies.sort()
		copies.reverse()
		if not _claim(Time.get_ticks_msec()+WAIT_MS):return false
		if not FileAccess.file_exists(_file(name,0)) and not FileAccess.file_exists(_file(name,1)):
			for entry in copies:
				var dst:=ProjectSettings.globalize_path(_file(name,entry[0]))
				var tmp:=dst+".import-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
				if DirAccess.copy_absolute(entry[1],tmp)!=OK or _stamp(tmp)!=entry[2] or _parse(tmp).get("rev")!=entry[0]:
					DirAccess.remove_absolute(tmp)
					ok=false
					break
				if not _still_owned() or FileAccess.file_exists(dst) or DirAccess.rename_absolute(tmp,dst)!=OK:
					DirAccess.remove_absolute(tmp)
					ok=false
					break
		if not _release():return false
	return ok

func _init(location: String = "user://", disk: bool = true, legacy:String="") -> void:
	folder = location
	persisted = disk
	if not persisted: return
	var ok := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	if ok != OK:
		_finish("directory","无法创建存档目录")
		return
	if not legacy.is_empty() and not _adopt(legacy):
		incomplete=true
	var profiles := _read("profile")
	for gen in profiles:
		var profile:=_profile(gen.body)
		if not profile.is_empty():
			prefs=profile.prefs
			_local_prefs=prefs.duplicate()
			_disk_prefs=prefs.duplicate()
			best=profile.best
			_heads.profile = gen.rev
			break
		recovered = true
	if not profiles.is_empty() and not _heads.has("profile"):
		_banned.profile=true
		incomplete=true
	for id in Battle.MAP_COUNT:
		var land
		for diff in 3:
			var slot := key(id,diff)
			var name := _filename(slot)
			var candidates := _read(name)
			if candidates.is_empty(): continue
			for gen in candidates:
				var body: Dictionary = gen.body
				if not _int_in(body.get("order"),0,MAX_REV) or body.get("state") is not Dictionary:
					recovered=true
					continue
				if not body.state.is_empty():
					if not land: land = Layout.new(id)
					var battle := Battle.new()
					if not _restore(battle,body.state,land,id,diff):
						recovered = true
						continue
					runs[slot] = body
				# An independent copy survives a profile write failure even if the
				# player enters endless or loses there before the next launch.
				_merge_record(best,str(slot),body.get("record"))
				_heads[name] = gen.rev
				_order = maxi(_order,int(body.order))
				break
			if not _heads.has(name):
				incomplete = true
				_banned[name] = true
	_recent()

func _recent() -> void:
	last = -1
	for k in runs:
		if last < 0 or runs[k].order > runs[last].order: last = k

static func key(id: int,diff: int) -> int:
	return id*3+diff

static func _filename(slot: int) -> String:
	return "isle_%d_%d" % [floori(slot/3.0),slot%3]

static func _int_in(v,lo:int,hi:int) -> bool:
	return (v is int or v is float) and is_finite(v) and v>=lo and v<=hi and v==int(v)

static func _merge_record(table:Dictionary,key:String,item:Variant)->void:
	if item is not Dictionary or not _int_in(item.get("stars"),0,3):return
	if not _int_in(item.get("wave"),0,1000000000) or not _int_in(item.get("kills"),0,MAX_REV):return
	var entry:Dictionary=table.get(key,{"stars":0,"wave":0,"kills":0})
	for field in ["stars","wave","kills"]:
		entry[field]=maxi(entry[field],int(item[field]))
	table[key]=entry

static func _profile(profile: Dictionary) -> Dictionary:
	if profile.get("prefs") is not Dictionary or profile.get("best") is not Dictionary: return {}
	var options:=Settings.duplicate()
	var records:Dictionary={}
	for k in Settings:
		var v = profile.prefs.get(k)
		if Settings[k] is bool and v is bool: options[k]=v
		elif Limits.has(k) and _int_in(v,0,Limits[k]): options[k]=int(v)
	for i in Battle.MAP_COUNT * 3:
		_merge_record(records,str(i),profile.best.get(str(i)))
	return {"prefs":options,"best":records}

static func _restore(battle, state: Dictionary, land, id: int, diff: int) -> bool:
	if not battle.restore(state,land.path): return false
	if battle.map_id != id or battle.difficulty != diff or battle.phase == "defeat": return false
	for t in battle.towers:
		if not land.can_build(t.pos): return false
	return true

func resume(battle, land, slot: int) -> bool:
	if not runs.has(slot): return false
	return _restore(battle,runs[slot].state,land,floori(slot/3.0),slot%3)

func score(slot: int) -> Dictionary:
	return best.get(str(slot),{"stars":0,"wave":0,"kills":0})

func milestone(battle) -> int:
	var slot := key(battle.map_id,battle.difficulty)
	var entry := score(slot)
	var stars := 0
	var wave: int = battle.wave - int(battle.phase in ["active","defeat"])
	if battle.phase == "victory":
		stars = 3 if battle.lives == battle.max_lives else (2 if battle.lives * 2 >= battle.max_lives else 1)
	if stars>entry.stars or wave>entry.wave or battle.kills>entry.kills:
		best[str(slot)]={"stars":maxi(stars,entry.stars),"wave":maxi(wave,entry.wave),"kills":maxi(battle.kills,entry.kills)}
		save_profile()
	elif _failures.has("profile"):
		save_profile()
	return stars

func save_profile() -> bool:
	flush()
	return _finish("profile",_write("profile",{}))

func prepare_close()->void:
	flush()
	# A transient writer lock can outlive the last options change. Retry only
	# that case, preserving any campaign conflict and external profile edits.
	if _failures.get("profile","")==BUSY:save_profile()

func has_save_warning()->bool:
	return not fault.is_empty()

func _finish(name:String,error:String)->bool:
	# Only publish faults on the main thread. A successful settings save does
	# not clear a conflicting campaign, and vice versa.
	if error.is_empty():
		_failures.erase(name)
		fault="" if _failures.is_empty() else _failures.values()[-1]
	else:
		_failures[name]=error
		fault=error
	return error.is_empty()

func flush()->bool:
	if not _commit.is_started():return true
	var result:Variant=_commit.wait_to_finish()
	return _finish(_pending_name,result if result is String else BUSY)

func poll()->bool:
	if not _commit.is_started() or _commit.is_alive():return true
	return flush()

func checkpoint(battle,background:bool=false) -> bool:
	# The snapshot is detached from simulation objects. The only mutating archive
	# writer is always joined before a profile update, pause or close.
	flush()
	var slot := key(battle.map_id,battle.difficulty)
	if _order>=MAX_REV:return _finish(_filename(slot),"存档序号已达上限，已保留原文件")
	_order += 1
	var body := {"order":_order,"state":{} if battle.phase=="defeat" else battle.snapshot(),
		"record":score(slot).duplicate()}
	if body.state.is_empty(): runs.erase(slot)
	else: runs[slot]=body
	_recent()
	_pending_name=_filename(slot)
	if background and persisted and not OS.has_feature("web") and _commit.start(_write.bind(_pending_name,body))==OK:return true
	return _finish(_pending_name,_write(_pending_name,body))

func _file(name:String, number:int) -> String:
	return folder.path_join("%s.%d.json" % [name,number%2])

# Godot decimal JSON rounds small timers even with full_precision. Only the known
# combat records contain doubles. Pack their fractional scalars as exact 8 bytes,
# leave the profile and integer fields readable, accept earlier decimal saves.
static func _record(row:Dictionary, unpack:bool, buf:PackedByteArray)->void:
	for key in row:
		var v = row[key]
		if unpack:
			if v is String and v.length()==17 and v.begins_with("~") and v.substr(1).is_valid_hex_number(false):
				var data:PackedByteArray=v.substr(1).hex_decode()
				if data.size()==8:row[key]=data.decode_double(0)
		elif v is float and (v!=floorf(v) or absf(v)>9007199254740991.):
			buf.encode_double(0,v)
			row[key]="~"+buf.hex_encode()

static func _convert(body:Dictionary,unpack:bool)->Dictionary:
	if not body.has("state") or body.state is not Dictionary:return body
	var changed:=body if unpack else body.duplicate(true)
	var buf:=PackedByteArray()
	if not unpack:buf.resize(8)
	_record(changed.state,unpack,buf)
	for field in ["towers","enemies","impacts"]:
		var records=changed.state.get(field)
		if records is Array:
			for row in records:
				if row is Dictionary:_record(row,unpack,buf)
	return changed

func _parse(file: String) -> Dictionary:
	var f := FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length() > MAX_BYTES: return {}
	var data := f.get_as_text()
	f.close()
	var doc := JSON.new()
	if doc.parse(data) != OK or doc.data is not Dictionary: return {}
	var env: Dictionary = doc.data
	if not _int_in(env.get("v"),VERSION,VERSION) or not _int_in(env.get("rev"),1,MAX_REV): return {}
	if env.get("text") is not String or env.get("check") is not String: return {}
	if ("%d|" % int(env.rev) + env.text).sha256_text() != env.check: return {}
	if doc.parse(env.text) != OK or doc.data is not Dictionary: return {}
	return {"rev":int(env.rev),"body":_convert(doc.data,true)}

func _read(name: String) -> Array:
	var list := []
	var any_file := false
	for i in 2:
		var path := _file(name,i)
		if not FileAccess.file_exists(path): continue
		any_file = true
		_stamps[path]=_stamp(path)
		var parsed := _parse(path)
		if parsed.is_empty() or parsed.rev%2 != i:
			recovered = true
			continue
		list.append(parsed)
	list.sort_custom(func(a,b):return a.rev > b.rev)
	if list.is_empty() and any_file:
		incomplete = true
		_banned[name] = true
	return list

static func _stamp(path:String)->String:
	if not FileAccess.file_exists(path):return ""
	var f:=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>MAX_BYTES:return "!"
	f.close()
	var digest:=FileAccess.get_sha256(path)
	return digest if digest!="" else "!"

func _preserve(name:String)->bool:
	# An unreadable pair must never be silently overwritten. Copy both into
	# an isolated recovery directory and validate the copies first.
	var base:=folder.path_join("recovery_%s_%s_%s" % [name,Time.get_ticks_usec(),OS.get_process_id()])
	var absolute:=ProjectSettings.globalize_path(base)
	if DirAccess.make_dir_recursive_absolute(absolute)!=OK:return false
	for i in 2:
		var file:=_file(name,i)
		if not FileAccess.file_exists(file):continue
		var dest:=absolute.path_join(file.get_file())
		if FileAccess.file_exists(dest):return false
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(file),dest)!=OK:return false
		if _stamp(dest)!=_stamps.get(file,""):return false
	_banned.erase(name)
	return true

static func _empty_token(dir:DirAccess,name:String)->bool:
	if not dir.file_exists(name) or dir.is_link(name):return false
	var token:=FileAccess.open(dir.get_current_dir().path_join(name),FileAccess.READ)
	if not token:return false
	var ok:=token.get_length()==0
	token.close()
	return ok

func _gate(create:bool=false)->DirAccess:
	var base:=ProjectSettings.globalize_path(folder).simplify_path()
	if not base.is_absolute_path():return null
	var parent:=DirAccess.open(base)
	if not parent or parent.is_link(GATE):return null
	var first:=false
	if create and not parent.dir_exists(GATE):
		first=parent.make_dir(GATE)==OK
	if not parent.dir_exists(GATE):return null
	if parent.is_link(GATE):return null
	var dir:=DirAccess.open(base.path_join(GATE))
	if not dir:return null
	dir.include_hidden=true
	if not dir.get_directories().is_empty():return null
	# Only the process that created the directory can create its one file.
	# An empty enumeration by a competing process must never mint a token.
	if first:
		if not dir.get_files().is_empty() or dir.is_link("ready"):return null
		var seed:=FileAccess.open(dir.get_current_dir().path_join("ready"),FileAccess.WRITE)
		if not seed:return null
		seed.close()
	return dir

# Windows can complete two competing renames of a directory. Hold the winning
# zero-byte file open for reading instead. This denies further renames until
# the handle is closed, including automatic release on process termination.
func _claim(until:int)->bool:
	var dir:=_gate(true)
	if not dir:return false
	# A window can lose its time slice while opening the gate or sleeping.
	# The deadline limits waiting. Always make one final nonblocking probe.
	var final_probe:=false
	while not final_probe:
		final_probe=Time.get_ticks_msec()>=until
		var entries:=dir.get_files()
		if entries.size()!=1:
			if not final_probe:OS.delay_msec(2)
			continue
		var source:=entries[0]
		var now:=int(Time.get_unix_time_from_system()*1000.)
		if source!="ready":
			var parts:=source.split("_")
			if parts.size()!=3:return false
			var pid:=parts[1].to_int()
			var issued:=parts[2].to_int()
			if pid<=0 or pid>2147483647 or issued<=0 or source!="owner_%d_%d"%[pid,issued]:return false
			# On Windows a non-child process can look dead to the Godot API.
			# Never take an unexpired token, even when that check says false.
			if now-issued<LEASE_MS or OS.is_process_running(pid):
				if not final_probe:OS.delay_msec(2)
				continue
		var own:="owner_%d_%d"%[OS.get_process_id(),now]
		if _empty_token(dir,source) and not dir.dir_exists(own) and not dir.file_exists(own):
			if dir.rename(source,own)==OK:
				_ticket=own
				_lease=FileAccess.open(dir.get_current_dir().path_join(own),FileAccess.READ)
				if _still_owned():return true
				if _lease:_lease.close()
				_lease=null
				_ticket=""
		if not final_probe:OS.delay_msec(2)
	return false

func _still_owned()->bool:
	if not _lease or not _lease.is_open() or _lease.get_length()!=0:return false
	var dir:=_gate()
	if not dir or _ticket.is_empty() or dir.is_link(_ticket):return false
	var age:=int(Time.get_unix_time_from_system()*1000.)-_ticket.get_slice("_",2).to_int()
	return dir.get_files()==PackedStringArray([_ticket]) and age>=0 and age<LEASE_MS

func _release()->bool:
	var dir:=_gate()
	var own:=_ticket
	if _lease:_lease.close()
	_lease=null
	_ticket=""
	if not dir or own.is_empty() or dir.get_files().size()!=1:return false
	return _empty_token(dir,own) and not dir.file_exists("ready") and dir.rename(own,"ready")==OK

func _write(name:String,body:Dictionary)->String:
	if not persisted:return ""
	# Expensive battle encoding stays outside the short cross-process lock.
	var text:="" if name=="profile" else JSON.stringify(_convert(body,false),"",false,true)
	if OS.has_feature("web"):return _write_locked(name,text)
	var until:=Time.get_ticks_msec()+WAIT_MS
	while not _local_writer.try_lock():
		if Time.get_ticks_msec()>=until:return BUSY
		OS.delay_msec(1)
	var result:=BUSY
	if _claim(until):
		result=_write_locked(name,text)
		if not _release() and result.is_empty():result="存档已写入，暂时无法继续保存"
	_local_writer.unlock()
	return result

func _write_locked(name:String,text:String)->String:
	var head:int=_heads.get(name,0)
	var latest:=head
	var current:=_disk_prefs.duplicate()
	var merged:Dictionary={}
	var observed:Dictionary={}
	var local:Dictionary={}
	if name=="profile":
		var clean:=_profile({"prefs":prefs,"best":best})
		local=clean.prefs
		merged=clean.best
	for i in 2:
		var file:=_file(name,i)
		var mark:=_stamp(file)
		observed[file]=mark
		if mark=="!":return "存档无法读取，已保留原文件"
		if mark==_stamps.get(file,""):continue
		# Never merge a campaign or an unverified edit. A profile is accepted
		# only from a valid, strictly newer generation of the same file pair.
		if name!="profile":return SLOT_CHANGED
		if mark.is_empty():return PROFILE_CHANGED
		var other:=_parse(file)
		if other.is_empty() or other.rev<=head or other.rev%2!=i:return PROFILE_CHANGED
		var profile:=_profile(other.body)
		if profile.is_empty():return PROFILE_CHANGED
		for k in profile.best:_merge_record(merged,k,profile.best[k])
		if other.rev>latest:
			latest=other.rev
			current=profile.prefs
	if name=="profile":
		# Compare local edits with the last settings this process saved.
		# Untouched fields and simultaneous edits keep the newer peer value.
		for k in Settings:
			if local[k]!=_local_prefs[k] and current[k]==_disk_prefs[k]:current[k]=local[k]
		text=JSON.stringify({"prefs":current,"best":merged},"",false,true)
	if latest>=MAX_REV:return "存档序号已达上限，已保留原文件"
	var rev:=latest+1
	var encoded:=JSON.stringify({"v":VERSION,"rev":rev,"text":text,"check":("%d|" % rev + text).sha256_text()})
	var bytes:=encoded.to_utf8_buffer()
	if bytes.size()>MAX_BYTES:return "进度过大，已保留上次存档"
	if _banned.has(name) and not _preserve(name):return "旧存档无法读取，已保留原文件"
	# Recheck both generations immediately before opening the inactive one.
	# A suspended owner cannot resume with an expired or replaced lease.
	for file in observed:
		if observed[file]!=_stamp(file):return PROFILE_CHANGED if name=="profile" else SLOT_CHANGED
	if not OS.has_feature("web") and not _still_owned():return BUSY
	var path := _file(name,rev)
	var writer := FileAccess.open(path,FileAccess.WRITE)
	if writer:
		var ok := writer.store_buffer(bytes)
		writer.flush()
		var good := writer.get_error()==OK
		writer.close()
		if ok and good and FileAccess.get_file_as_bytes(path)==bytes:
			_stamps.merge(observed,true)
			_stamps[path]=encoded.sha256_text()
			_heads[name]=rev
			if name=="profile":
				_disk_prefs=current
				_local_prefs=local
				best=merged
			return ""
	return "写入失败，已保留上次存档"
