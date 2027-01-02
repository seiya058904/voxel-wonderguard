extends Node
## Crossfade songs and place ambience independently. A short voice budget
## protects interface sounds from the stereo combat mix.
const TRACKS := ["sunrise", "maple", "harbor", "folio", "orrery", "parade", "kites", "bathys", "parade", "folio", "sunrise", "maple", "bathys", "orrery", "kites", "harbor", "boss", "banners", "breaker", "dulce", "punchcard", "convoy"]
const BOSS_TRACK:=16
const THEMES:=[BOSS_TRACK,17,18,19,BOSS_TRACK,BOSS_TRACK,20,21]
const BEDS:=["waterwheel","ridge","docks","pages","escapement","rails","streamers","hull","streamers","escapement","ridge","docks","hull","rails","streamers","docks"]
const BED_LEVEL:=[.52,.61,.82,.47,.49,.55,.50,.68,.44,.54,.52,.58,.61,.52,.46,.57]
const VOICES:={
	"bolt":["bolt","blade","harpoon","sushi","feather","longbow","swift","rotor","sting","auger","rift","moonbow","piano","shuffle","wing","lance"],
	"mortar":["mortar","fuse","basalt","gravity","trebuchet","rocket","drum","salvo","cask","ram","balloon","teapot","tuba","topper","cluster","siege"],
	"frost":["frost","lotus","antler","paper","petals","stardust","skate","compress","dewdrop","icepick","windmill","jadelotus","harp","snowglobe","rimebone"],
	"arc":["arc","dragon","storm","static","tide","thunder","sax","dipole","firefly","magnet","vane","gong","riff","rings","astralray"],
	"sun":["sun","lantern","prism","pollen","helios","eclipse","umbra","horizon","sundial","torch","whalecall","crescent","gramophone","spectrum","dyson"],
	"bloom":["bloom","bamboo","bubble","frond","mushroom","potion","foam","solvent","flytrap","still","ink","celadon","bellows","thorn","voidgate"],
	"impact":["impact","peony","fault","singularity","orchard","vent","dance","breach","waxburst","orefall","parcel","teaburst","downbeat","confetti","scatter","penetrator"],
	"crack":["crack","chip","crystal","pop","leaves","wheels","tokens","splashdown"]
}
const TRIM:={"bloom":-4.,"sushi":-1.,"lotus":-3.,"harpoon":-2.,"prism":-2.,"sun":-2.,"pop":-2.,"feather":1.,"wheels":-1.,"peony":-2.,"static":-2.,
	"swift":-1.,"sax":-3.,"drum":1.,"foam":-1.,"umbra":-1.,"tokens":-1.,"horizon":-2.,"compress":-1.,
	"dewdrop":1.,"harp":-1.,"snowglobe":-1.,"firefly":-.5,"gong":-1.,"rings":-1.,"torch":.5,
	"crescent":-1.,"gramophone":-.5,"flytrap":-1.,"ink":-.5,"celadon":-1.,"bellows":-1.5,"thorn":-2.,"teaburst":-1.}
# Gain in dB and minimum retrigger time in real seconds.
const GAIN := {
	"tap":[-12,.05], "no":[-10,.22], "pick":[-11,.08], "build":[-7,.06],
	"upgrade":[-8,.07], "sell":[-12,.07], "wave":[-10,.3], "clear":[-10,.24],
	"coin":[-18,.33], "victory":[-5,.8], "defeat":[-6,.8], "leak":[-8,.23],
	"bolt":[-18,.104], "blade":[-16,.1], "mortar":[-14,.127], "impact":[-12,.154],
	"frost":[-19,.249], "arc":[-19,.164], "sun":[-22,.159], "bloom":[-21,.217],
	"crack":[-22,.137], "cast":[-8,.25], "slam":[-6,.25], "warning":[-9,.54],
	"insert":[-9,.54],"smash":[-11,.25],"foghorn":[-8,.54],"sonar":[-11,.25]
}
const FOREGROUND := ["wave","clear","victory","defeat","warning","insert","smash","foghorn","sonar","cast","slam","no","upgrade","build","pick","tap","sell","leak"]
var decks: Array[AudioStreamPlayer] = []
var ambience:=AudioStreamPlayer.new()
var places:Array[AudioStreamPlayer]=[]
var _field:Array[StringName]=[]
var _ceiling:=AudioEffectHardLimiter.new()
var _env:=-1
var _land:=[0.,0.]
var _stream:=0.
var pool: Array[AudioStreamPlayer] = []
var _music := {}
var _requests:Dictionary={}
var _wanted_song:=-1
var _asset_root:=""
const WEB_LOOPS:=6

var _samples := {}
var _delays := {}
var _settings := {}
var _gain := [0.0,0.0]
var _current := -1
var _track := ""
var _resume:Dictionary={}
var _slot := 0
var _ui_slot := 0
var _time := 0.0
var _duck := 1.0
var _area := 0
var _pending := 0.
var _crowd := 0.
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 1233
	if OS.has_feature("web"):
		var location_url=JavaScriptBridge.get_interface("location")
		var page:=String(location_url.pathname)
		var folder:=page if page.ends_with("/") else page.get_base_dir()
		_asset_root=String(location_url.origin)+folder.path_join("audio/")
	else:
		for id in TRACKS+BEDS+["valley"]:
			var stream := load("res://audio/%s.ogg" % id) as AudioStreamOggVorbis
			stream.loop = true
			_music[id] = stream
	for id in GAIN:
		_samples[id]=load("res://audio/%s.wav" % id)
	for sample_set in VOICES.values():
		for entry in sample_set:
			if not _samples.has(entry):_samples[entry]=load("res://audio/%s.wav"%entry)
	_install_pan()
	for i in 2:
		var deck := AudioStreamPlayer.new()
		deck.volume_db=-80.
		add_child(deck)
		decks.append(deck)
	if not OS.has_feature("web"):ambience.stream = _music.valley
	ambience.volume_db = -80.
	add_child(ambience)
	for i in 2:
		var background:=AudioStreamPlayer.new()
		background.volume_db=-80.
		add_child(background)
		places.append(background)
	for i in 30:
		var channel := AudioStreamPlayer.new()
		add_child(channel)
		pool.append(channel)
	if OS.has_feature("web"):
		# Stream long loops without retaining decoded copies of every track.
		for player in decks+places+[ambience]:
			player.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
	_ceiling.ceiling_db=-1.25
	AudioServer.add_bus_effect(0,_ceiling)

func _install_pan()->void:
	# Each transient is assigned at onset. A fixed pan is preferable to chasing
	# the mouse when the player spins the camera halfway through a short sound.
	for i in 5:
		if i==2:
			_field.append(&"Master")
			continue
		var index:=AudioServer.bus_count
		AudioServer.add_bus()
		var name_id:=StringName("Island %s %d"%[get_instance_id(),i])
		AudioServer.set_bus_name(index,name_id)
		AudioServer.set_bus_send(index,&"Master")
		var panner:=AudioEffectPanner.new()
		panner.pan=(i-2)*.278
		AudioServer.add_bus_effect(index,panner)
		_field.append(name_id)

func apply(settings: Dictionary) -> void:
	_settings = settings
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,settings.volume*.01)))
	AudioServer.set_bus_mute(0,settings.volume==0)
	if settings.effects == 0:
		for c in pool: c.stop()

# Fetch just the current score and ambience. A late response cannot take
# over a newer map and the two crossfade players retain their own streams.
func _need(key:String)->bool:
	if _music.has(key):return true
	if not OS.has_feature("web") or _requests.has(key):return false
	var req:=HTTPRequest.new()
	add_child(req)
	req.timeout=30.
	_requests[key]=req
	req.request_completed.connect(_received.bind(key,req))
	if req.request(_asset_root.path_join(key+".ogg"))!=OK:
		_requests.erase(key)
		req.queue_free()
	return false

func _received(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray,key:String,req:HTTPRequest)->void:
	_requests.erase(key)
	req.queue_free()
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:return
	if key!=TRACKS[_wanted_song] and key!=BEDS[_area] and key!="valley":return
	var clip:=AudioStreamOggVorbis.load_from_buffer(body)
	if not clip:return
	clip.loop=true
	if _music.size()>=WEB_LOOPS:
		var victim:=""
		var keep:=[_track,TRACKS[_wanted_song] if _wanted_song>=0 else "",BEDS[_area],"valley" if _area==0 else ""]
		for existing:String in _music.keys():
			if existing not in keep:
				victim=existing
				break
		if victim.is_empty():victim=_music.keys()[0]
		_music.erase(victim)
	_music[key]=clip
	if key==TRACKS[_wanted_song]:play_song(_wanted_song)
	elif key=="valley":
		ambience.stream=clip
		if _area==0:ambience.play()
	else:_bed(_area)

func location(id: int) -> void:
	_area=id
	if OS.has_feature("web"):
		for key in _requests.keys():
			if key in [BEDS[id],TRACKS[id],"valley"]:continue
			_requests[key].cancel_request()
			_requests[key].queue_free()
			_requests.erase(key)
	if _need(BEDS[id]):_bed(id)
	if id==0 and not ambience.playing and (ambience.stream or _need("valley")):ambience.play()
	play_song(id)

func _bed(id:int)->void:
	if _env<0 or places[_env].stream!=_music[BEDS[id]]:
		_env=1 if _env==0 else 0
		var player:=places[_env]
		player.stream=_music[BEDS[id]]
		player.volume_db=-80.
		_land[_env]=0.
		player.play()

func play_song(which: int) -> void:
	var key: String = TRACKS[which]
	_wanted_song=which
	if _track == key or not _need(key): return
	if _current>=0 and TRACKS.find(_track)<BOSS_TRACK:
		_resume[_track]=decks[_current].get_playback_position()
	_track=key
	_current = 1 if _current==0 else 0
	var a := decks[_current]
	a.volume_db = -78.
	a.stream = _music[key]
	_gain[_current]=0.
	a.play(fposmod(_resume.get(key,0.),a.stream.get_length()))

func play(id:String,tone:float=1.,gain:float=0.)->void:
	_trigger(id,id,tone,gain,2)

func spatial(kind:String,skin:int,tone:float,gain:float,pan:float)->void:
	# Fairness is per weapon class. A mixed deck shouldn't be six times louder
	# just because it contains six variants of the same rapid-fire weapon.
	if not VOICES.has(kind):return
	var variant:String=VOICES[kind][skin]
	var trim:float=TRIM.get(variant,0.)
	_trigger(kind,variant,tone,gain+trim,clampi(roundi(pan*2.4)+2,0,4))

func _trigger(group:String,id:String,tone:float,gain:float,place:int)->void:
	if _settings.is_empty() or _settings.effects==0 or _settings.volume==0 or not GAIN.has(group):return
	if _delays.get(group,0.)>_time:return
	_delays[group]=_time+GAIN[group][1]
	var direct:=group in FOREGROUND
	var idx:=_ui_slot if direct else _slot+6
	if direct:_ui_slot=(_ui_slot+1)%6
	else:
		# Prefer a free channel. In a full pool the oldest event yields first.
		for j in pool.size()-6:
			idx=_slot+6
			_slot=(_slot+1)%(pool.size()-6)
			if not pool[idx].playing:break
	var a:=pool[idx]
	a.stop()
	a.stream=_samples[id]
	a.bus=_field[place]
	a.pitch_scale=tone*(_rng.randf_range(.91,1.098) if not direct else 1.)
	var relief:=minf(7.,_crowd*.37) if not direct else 0.
	a.volume_db=GAIN[group][0]+gain+linear_to_db(_settings.effects*.01)-relief
	a.play()
	if not direct:_crowd=minf(20.,_crowd+1.)
	if group in ["wave","clear","warning","insert","foghorn","slam","victory","defeat"]:_pending=.5 if group!="victory" else 1.65

# Only submit actual changes to the audio server. Fades and ducking still advance every frame.
func _set_mix_level(player:AudioStreamPlayer,db:float)->void:
	if not is_equal_approx(player.volume_db,db):
		player.volume_db=db

func advance(dt: float, paused: bool = false) -> void:
	if _settings.is_empty(): return
	_time += dt
	_pending = maxf(0.,_pending-dt)
	_crowd = maxf(0.,_crowd-dt*18.5)
	_duck=lerpf(_duck,.44 if _pending>0. or paused else 1.,1.-exp(-dt*5.))
	for i in 2:
		_gain[i]=move_toward(_gain[i],1.0 if i==_current else 0.0,dt*1.03)
		_set_mix_level(decks[i],linear_to_db(maxf(.00001,sin(PI*.5*_gain[i])*_settings.music*.01*_duck)))
		if _gain[i]==0. and i!=_current and decks[i].playing: decks[i].stop()
		_land[i]=move_toward(_land[i],1. if i==_env else 0.,dt*1.36)
		var env_gain:float=sin(PI*.5*_land[i])*_settings.ambience*.01*BED_LEVEL[_area]
		_set_mix_level(places[i],linear_to_db(maxf(.00001,env_gain)))
		if _land[i]==0. and i!=_env and places[i].playing:places[i].stop()
	_stream=move_toward(_stream,1. if _area==0 else 0.,dt*1.72)
	_set_mix_level(ambience,linear_to_db(maxf(.00001,_stream*_settings.ambience*.01*.51)))
	if _stream==0. and ambience.playing:ambience.stop()

func silence() -> void:
	for a in decks+pool+places+[ambience]:
		a.stop()
		a.stream=null

func _exit_tree() -> void:
	silence()
	for id in _field:
		if id==&"Master":continue
		var index:=AudioServer.get_bus_index(id)
		if index>0:AudioServer.remove_bus(index)
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0,i)==_ceiling:
			AudioServer.remove_bus_effect(0,i)
			break
