extends SceneTree
## Validate the dependencies of the launchable catalogue before export.
## This also prints robust placement probes for the independent Win32 smoke test.
const Main=preload("res://main.tscn")
const Battle=preload("res://sim/battle.gd")
const Cast=preload("res://units/cast.gd")
const Ink=preload("res://ui/ink.gd")
const UI=preload("res://ui/interface.gd")
const Audio=preload("res://core/mixer.gd")
const Foil=preload("res://fx/foe_fx.gd")
const Layout=preload("res://world/layout.gd")
var app=Main.instantiate()
var errors:int=0
var effects:int=0
var icons:int=0
var sounds:Dictionary={}
var thumbnails:Dictionary={}

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,problem:String)->void:
	if ok:return
	errors+=1
	push_error(problem)

func shaders(path:String)->void:
	for file in DirAccess.get_files_at(path):
		if not file.ends_with(".gdshader"):continue
		var shader:=load(path.path_join(file)) as Shader
		check(shader!=null,"Shader unavailable "+file)
		if not shader:continue
		var names:=shader.get_shader_uniform_list()
		# Even the dummy renderer parses the entire include tree here.
		var declared:=shader.code.contains("uniform ")
		check(not declared or names.size()>0,"Shader rejected "+file)
		effects+=1
	for dir in DirAccess.get_directories_at(path):
		if not dir.begins_with("."):shaders(path.path_join(dir))

func bank(name:String,ext:String)->void:
	if sounds.has(name):return
	var clip:=load("res://audio/"+name+ext) as AudioStream
	check(clip!=null and clip.get_length()>.06,"Missing or empty "+name)
	if clip==null:return
	if ext==".ogg":check(clip.get_length()>=30.,"Short loop "+name)
	else:check(clip.get_length()<3.,"Untrimmed cue "+name)
	sounds[name]=clip.get_length()

func catalog()->void:
	var n:=Battle.SKIN_COUNT
	var maps:=Battle.MAP_COUNT
	check(Layout.MAP_COUNT==maps and Ink.NAMES.size()>=maps and UI.MOOD.size()>=maps,"Islands mismatch")
	check(Audio.TRACKS.size()>maps and Audio.BEDS.size()>=maps and Audio.BED_LEVEL.size()>=maps,"Music count")
	check(Audio.TRACKS[Audio.BOSS_TRACK]=="boss" and Audio.BOSS_TRACK>=maps,"Music assignments")
	check(Audio.THEMES.size()==n,"Boss audio coverage")
	for idx in Audio.THEMES:check(idx>=Audio.BOSS_TRACK and idx<Audio.TRACKS.size(),"Missing boss theme")
	for name in Audio.TRACKS+Audio.BEDS+["valley"]:bank(name,".ogg")
	for name in Audio.GAIN:bank(name,".wav")
	for group in Audio.VOICES:
		var voices:=n
		if group!="crack":
			voices=0
			for group_data in Battle.Arsenal.TRAITS:
				if group_data.has("mortar" if group=="impact" else group):voices+=1
		check(Audio.VOICES[group].size()==voices,"Sound set "+group)
		for sample in Audio.VOICES[group]:bank(sample,".wav")
	check(Cast.TOWER_STYLES.size()==Battle.TOWER_COUNT,"Tower coverage")
	for lane in [Cast.FOE_STYLES,Cast.BOSS_STYLES,Foil.ESSENCE,Foil.GLYPH,Foil.WARNING,Foil.LANDING,Foil.STATIONS,Foil.TRIM,Foil.SHELLS]:
		check(lane.size()>=n,"Skin coverage "+str(lane.size())+"/"+str(n))
	for skin in Battle.TOWER_COUNT:
		var atlas:=Ink.portraits(skin)
		check(atlas!=null,"Missing portraits "+str(skin))
		if not atlas:continue
		var sheet:Image=atlas.get_image()
		var cols:=7 if skin<n else 6
		var rows:=6 if skin<n else 5
		check(sheet.get_size()==Vector2i(224*cols,224*rows),"Icon size "+str(skin))
		if sheet.is_compressed():sheet.decompress()
		for y in rows:
			for x in cols:
				var icon:=sheet.get_region(Rect2i(224*x,224*y,224,224))
				var used:=icon.get_used_rect()
				var label:="%d : %d, %d"%[skin,x,y]
				if y<5 and (x==6 or not Battle.Arsenal.TRAITS[skin].has(Cast.TOWERS[x])):
					check(not used.has_area(),"Stray icon "+label)
					continue
				check(mini(used.size.x,used.size.y)>25 and maxi(used.size.x,used.size.y)>=195,"Empty icon "+label)
				check(Rect2i(1,1,222,222).encloses(used),"Clipped icon "+label)
				var key:=hash(icon.get_data())
				check(not thumbnails.has(key),"Duplicate icon "+label+" identical with "+str(thumbnails.get(key,"")))
				thumbnails[key]=label
				icons+=1

	check(icons==Battle.Arsenal.UNIT_COUNT*5+n*7,"Incomplete icon set")

func site(seed_point:Vector2)->Vector2:
	var winning:=Vector2.INF
	var best:=INF
	var here:Vector2=seed_point*app.hud.size
	var test:Vector2
	for z in range(193,716,12):
		for x in range(268,1322,12):
			test=app.cam.terrain(Vector2(x,z))
			if not app.island.can_build(test) or not app.sim.can_place(test):continue
			var dist:=Vector2(x,z).distance_to(here)
			if dist>best:continue
			var safe:=true
			for k in 8:
				var alt:Vector2=app.cam.terrain(Vector2(x,z)+Vector2.from_angle(TAU*k/8.)*13.)
				if not app.island.can_build(alt) or not app.sim.can_place(alt):
					safe=false
					break
			if safe:
				winning=Vector2(x,z)
				best=dist
	return winning

func run()->void:
	shaders("res://")
	catalog()
	app.qa=true
	root.add_child(app)
	current_scene=app
	for i in 5:await process_frame
	app.book.prefs.tutorial=false
	app.book.prefs.quality=1
	app.set_process(false)
	for id in Battle.MAP_COUNT:
		app.map_choice=id
		app._enter()
		app.hud.reset()
		if app.hud.size.distance_to(Vector2(1600.,900.))>1.:
			await process_frame
			continue
		var pair:=[]
		for slot in [0,3]:
			var pos:=site(Vector2(.368,.529) if slot==0 else Vector2(.543,.473))
			check(pos.is_finite(),"No placement probe on "+str(id))
			if not pos.is_finite():continue
			var point:Vector2=app.cam.terrain(pos)
			var result=app.sim.build(Cast.TOWERS[slot],point,app.skins[slot])
			check(bool(result),"Build rejected on "+str(id))
			pair.append(Vector2i(pos))
		print("island=",id," seats=",pair," viewport=",app.hud.size)
		await process_frame
	print("CONTENT icons=",icons," shaders=",effects," audio=",sounds.size()," failures=",errors)
	app._quit_game()
	if errors>0:quit(2)
