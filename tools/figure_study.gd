extends SceneTree
## Repeatable plate and action studies, using the actual catalogue, rigs,
## sparring match, materials and effect pool from each checkout.
## -- OUT_DIR [both|guard|foe] [poses|motion|action|all] [all|0,1,...] [quality]
## Optional sixth argument narrows the study to e.g. 0,3,4 form indices.
const Table:=preload("res://ui/turntable.gd")
const Retire:=preload("res://core/retirement.gd")
const ANGLES:=[Vector2(-36,23),Vector2(0,11),Vector2(78,14),
	Vector2(153,18),Vector2(-109,12),Vector2(-17,43)]
const RATE:=1./60.
const PORTRAIT:=Vector2i(544,512)
const ACTION:=Vector2i(640,360)

class Sink:
	func play(_cue,_speed:=1.,_gain:=0.)->void:pass

var silent:=Sink.new()
var table:=Table.new()
var output:String
var quality:=2
var errors:=0
var total:=0
var logbook:FileAccess

func _initialize()->void:
	call_deferred("_run")

func _save(id:String,plate:Image)->void:
	if plate.save_jpg(output.path_join(id+".jpg"),.957)!=OK:
		push_error("Writing "+id)
		errors+=1
	total+=1

func _snap()->Image:
	await RenderingServer.frame_post_draw
	return table.get_texture().get_image()

func _poses(id:String,foe:bool,index:int,skin:int,row:int)->void:
	table.choose(foe,index,skin,row)
	table.quiet=true
	table._plinth.visible=false
	table._aim=table._bounds.get_center()
	table.size=PORTRAIT
	# Every angle shares the same pose. Compute the ideal frame on the
	# visible silhouette, retaining the relative proportions of all parts.
	for j in 33:table.update(RATE)
	var page:=Image.create(PORTRAIT.x*3,PORTRAIT.y*2,false,Image.FORMAT_RGBA8)
	page.fill(Color("102034"))
	for i in ANGLES.size():
		table.spin=ANGLES[i].x
		table.pitch=ANGLES[i].y
		table.zoom=1.19
		table.update(0.)
		var frame:=await _snap()
		var bounds:=frame.get_used_rect()
		if bounds.size.x<=6 or bounds.size.y<=6 or frame.get_size()!=PORTRAIT:
			push_error("Missing pose "+id)
			errors+=1
			return
		var aim:=table._aim
		var dx:=bounds.get_center()-PORTRAIT/2
		var ratio:=table.eye.size/PORTRAIT.y
		table._aim+=ratio*(table.eye.basis.x*float(dx.x)-table.eye.basis.y*float(dx.y))
		table.zoom*=maxf(float(bounds.size.x)/PORTRAIT.x,float(bounds.size.y)/PORTRAIT.y)*1.157
		table.update(0.)
		frame=await _snap()
		bounds=frame.get_used_rect()
		if bounds.position.x<3 or bounds.position.y<3 or bounds.end.x>PORTRAIT.x-3 or bounds.end.y>PORTRAIT.y-3:
			push_error("Clipped pose %s/%d %s" % [id,i,bounds])
			errors+=1
		logbook.store_line("%s,%d,%.4f,%d,%d" % [id,i,table.eye.size,bounds.size.x,bounds.size.y])
		frame.convert(Image.FORMAT_RGBA8)
		page.blend_rect(frame,Rect2i(Vector2i.ZERO,PORTRAIT),Vector2i(i%3,floori(i/3.))*PORTRAIT)
		table._aim=aim
	page.convert(Image.FORMAT_RGB8)
	_save(id,page)

## Follow a fixed camera through several idle or gait phases, including
## the parts of each cycle that a single turntable frame cannot reveal.
func _motion(id:String,foe:bool,index:int,skin:int,row:int)->void:
	table.choose(foe,index,skin,row)
	table.quiet=true
	table._plinth.visible=false
	table._aim=table._bounds.get_center()
	table.size=PORTRAIT
	table.spin=-26.
	table.pitch=16.
	table.zoom=1.18
	# Measure the union before committing to a single lens. Rewind to the
	# exact selection state before recording at full output resolution.
	var union:=Rect2i()
	var sampled:=0
	var marks:=[6,25,48,73,106,138]
	for target in marks:
		while sampled<target:
			table.update(RATE)
			sampled+=1
		var test:=await _snap()
		union=union.merge(test.get_used_rect()) if union.has_area() else test.get_used_rect()
	var dx:=union.get_center()-PORTRAIT/2
	var ratio:=table.eye.size/PORTRAIT.y
	var aim:=table._aim+ratio*(table.eye.basis.x*float(dx.x)-table.eye.basis.y*float(dx.y))
	var zoom:=table.zoom*maxf(float(union.size.x)/PORTRAIT.x,float(union.size.y)/PORTRAIT.y)*1.147
	table.choose(foe,index,skin,row)
	table._plinth.visible=false
	table._aim=aim
	table.size=PORTRAIT
	table.zoom=zoom
	var page:=Image.create(PORTRAIT.x*3,PORTRAIT.y*2,false,Image.FORMAT_RGBA8)
	page.fill(Color("102034"))
	var now:=0
	var count:=0
	for target in marks:
		while now<target:
			table.update(RATE)
			now+=1
		var frame:=await _snap()
		var bounds:=frame.get_used_rect()
		if bounds.position.x<2 or bounds.position.y<2 or bounds.end.x>PORTRAIT.x-2 or bounds.end.y>PORTRAIT.y-2 or bounds.size.y<5:
			push_error("Clipped motion %s/%d %s" % [id,count,bounds])
			errors+=1
		logbook.store_line("%s,%d,%.4f,%d,%d" % [id,count,now*RATE,bounds.size.x,bounds.size.y])
		frame.convert(Image.FORMAT_RGBA8)
		page.blend_rect(frame,Rect2i(Vector2i.ZERO,PORTRAIT),Vector2i(count%3,floori(count/3.))*PORTRAIT)
		count+=1
	page.convert(Image.FORMAT_RGB8)
	_save(id,page)

func _action(id:String,foe:bool,index:int,skin:int,row:int)->void:
	table.choose(foe,index,skin,row)
	table.size=ACTION
	var kind:String=table._unit.kind
	var snaps:=[36,43,47,52,56,70]
	if kind=="mortar":snaps=[36,45,54,63,72,89]
	if kind=="sun":snaps=[36,43,50,58,76,99]
	if foe:snaps=[32,76,88,100,152,223] if kind!="boss" else [36,79,104,116,169,297]
	var count:=0
	var plate:=Image.create(ACTION.x*3,ACTION.y*2,false,Image.FORMAT_RGB8)
	var volley:=-1
	var high:=0
	for n in range(1,snaps[-1]+1):
		table.update(RATE)
		if not foe and volley==-1 and table._match.towers[0].volley>0:volley=n
		var effects:=table._effects
		high=maxi(high,effects.bits._count+effects.ribbons._count+effects.halos._count)
		if n!=snaps[count]:continue
		var frame:=await _snap()
		if frame.get_size()!=ACTION:
			errors+=1
			push_error("Missing action "+id)
			return
		frame.convert(Image.FORMAT_RGB8)
		plate.blit_rect(frame,Rect2i(Vector2i.ZERO,ACTION),Vector2i(count%3,floori(count/3.))*ACTION)
		logbook.store_line("%s,%d,%.4f,%d,%d"%[id,count,n*RATE,high,volley])
		count+=1
	if count!=6 or (not foe and volley<=0) or high==0:
		errors+=1
		push_error("Empty action %s shots %d volley %d peak %d"%[id,count,volley,high])
	_save(id,plate)

func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":
		push_error("Use a graphics renderer and specify the plate directory.")
		quit(2)
		return
	output=args[0]
	DirAccess.make_dir_recursive_absolute(output)
	var types:=args[1] if args.size()>1 else "both"
	var mode:=args[2] if args.size()>2 else "all"
	var families:=args[3] if args.size()>3 else "all"
	if args.size()>4:quality=clampi(int(args[4]),0,3)
	var forms:=args[5] if args.size()>5 else "all"
	logbook=FileAccess.open(output.path_join("frames.csv" if mode=="all" else "frames-"+mode+".csv"),FileAccess.WRITE)
	logbook.store_line("plate,view,size_or_seconds,width_or_peak,height_or_volley")
	root.add_child(table)
	table.set_quality(quality)
	table.choose(false,0,0,0)
	for j in 4:await RenderingServer.frame_post_draw
	for study in ["poses","motion","action"]:
		if mode!="all" and mode!=study:continue
		var action:bool=study=="action"
		table.set_showcase(action,silent,quality,true)
		table.quiet=not action
		for foe in [false,true]:
			if types==("guard" if foe else "foe"):continue
			for skin in (8 if foe else 16):
				if families!="all" and not families.split(",").has(str(skin)):continue
				var slots:=7 if foe else 2 if skin==15 else 6
				for index in slots:
					for row in (1 if foe else 5):
						if forms!="all" and not foe and not forms.split(",").has(str(row)):continue
						var id:="%s%02d-%d-%d-%s"%["e" if foe else "t",skin,index,row,"a" if action else "m" if study=="motion" else "p"]
						if action:await _action(id,foe,index,skin,row)
						elif study=="motion":await _motion(id,foe,index,skin,row)
						else:await _poses(id,foe,index,skin,row)
				print("Study ",study," ","foe" if foe else "guard"," ",skin," total ",total," errors ",errors)
				logbook.flush()
	logbook.close()
	table.hide_model()
	table.queue_free()
	await Retire.drain(self)
	if total==0:errors+=1
	print("Sheets: ",total," errors: ",errors)
	quit(1 if errors else 0)
