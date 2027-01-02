extends SceneTree
## Staged tests of the production effects, with a repeatable camera and interval.
const Main:=preload("res://main.tscn")
var game=Main.instantiate()
var opts:=OS.get_cmdline_user_args()
var destination:String

func _initialize()->void:
	call_deferred("shoot")

func shoot()->void:
	game.qa=true
	root.add_child(game)
	current_scene=game
	if root.size.x==1920 and root.size.y!=1080:
		root.borderless=true
		root.size=Vector2i(1920,1080)
		await process_frame
	for i in 7:await RenderingServer.frame_post_draw
	game.set_process(false)
	game.book.prefs.quality=3
	game._apply_options()
	game._enter()
	game.hud.visible=false
	destination=ProjectSettings.globalize_path("res://../evidence/fx-"+opts[0])
	DirAccess.make_dir_recursive_absolute(destination)
	var stage=game.island
	var target:Vector2=Vector2(-6.83,-3.0)
	var dist:=INF
	for v in stage.path:
		var d:float=v.distance_to(Vector2(-6.83,-3.0))
		if d<dist:
			target=v
			dist=d
	var aim:=Vector3(target.x,.12,target.y)
	game.cam.focus(aim+Vector3.UP*.84,-19.,31.,5.6,true)
	game.actors.sync([{"kind":"mortar","id":1,"pos":Vector2(-4.5,-1.),"aim":Vector2(-.62,-.77),"skin":0,"level":3,"branch":0}],[],.1)
	for i in 4:await RenderingServer.frame_post_draw
	var tests:=["blast","meteor","ice","arc","star","lava","firework","entry","comet","rock","prism","lotus","leaves"]
	if opts.size()>1:tests=Array(opts.slice(1))
	for sequence in tests:
		var fx=game.fx
		fx.clear()
		match sequence:
			"shield":
				fx.foes.status({"pos":target,"id":11,"victim":"ward","shield_break":true})
			"fan":
				fx.foes.pulse({"pos":target,"kind":"boss","skin":3,"id":31,"radius":2.17})
			"blast","meteor":
				var is_big:bool=sequence=="meteor"
				fx._shock(aim,3.75 if is_big else 2.35,is_big)
			"star","lava","firework","autumn","train","dance","breach":
				var skin:int={"star":3,"lava":2,"firework":1,"autumn":4,"train":5,"dance":6,"breach":7}[sequence]
				fx._impact({"kind":"mortar","skin":skin,"pos":target,"branch":0,"radius":2.32,"echo":false,"drum":skin==6,"dense":skin==7})
			"entry","comet","rock":
				var meteor:bool=sequence=="entry"
				var offset:=Vector3(-1.9,4.41,-1.89) if meteor else Vector3(2.3,.87,1.32)
				fx._launch(aim+offset,aim,.46,meteor,4,3 if sequence=="comet" else 2)
			"acorn","rocket","drum","salvo":
				var begin:=aim+Vector3(2.2,.88,1.33)
				fx._launch(begin,aim,.46,false,4,{"acorn":4,"rocket":5,"drum":6,"salvo":7}[sequence])
				if sequence=="rocket":fx._launch(begin,aim,.46,false,4,5,.14)
			"petals","astrology","water","skate","shock":
				var skin:int={"petals":4,"astrology":5,"water":1,"skate":6,"shock":7}[sequence]
				fx._freeze(aim+Vector3(2.,1.4,2.),aim,{"radius":2.47,"branch":1,"level":4,"skin":skin,"proc":true})
			"bullet","blade","harpoon","sushi","plume","carrot","swift","rail":
				var skin:int=["bullet","blade","harpoon","sushi","plume","carrot","swift","rail"].find(sequence)
				fx._bolt(aim+Vector3(2.76,1.54,-.86),aim+Vector3(-2.5,.52,.75),{"skin":skin,"proc":true,"branch":1},0,1.53)
			"mushroom","flask","foam","acid":
				fx._leaf(aim+Vector3(2.76,1.54,-.86),aim+Vector3(-1.4,.52,.75),{"skin":{"mushroom":4,"flask":5,"foam":6,"acid":7}[sequence],"branch":1,"splash":1.5},0,1.49)
			"jazz","dipole":
				fx.style.chord(aim+Vector3(2.61,1.27,-.81),aim+Vector3(-.33,.56,.247),{"skin":6 if sequence=="jazz" else 7,"proc":true},0,1.362)
				fx.style.chord(aim+Vector3(-.33,.56,.247),aim+Vector3(-2.33,1.02,-1.21),{"skin":6 if sequence=="jazz" else 7,"proc":true},1,1.362)
			"glass","horizon":
				fx._focus(aim+Vector3(2.38,1.19,-.54),aim+Vector3(-1.33,.63,.1),{"skin":6 if sequence=="glass" else 7,"field":1.8,"heat":13,"branch":1,"relay":1,"proc":true},0,1.374)
			"ice":
				fx._freeze(aim+Vector3(2.,1.2,2.),aim,{"radius":2.3,"branch":2,"level":4,"skin":2})
			"prism","lotus":
				fx._focus(aim+Vector3(2.,1.54,2.),aim+Vector3(-.4,.53,-1.),{"heat":13,"branch":1,"skin":0 if sequence=="prism" else 1,"splash":1.7},0,1.43)
			"leaves":
				fx._leaf(aim+Vector3(2.,1.54,2.),aim+Vector3(-.4,.53,-1.),{"branch":1,"skin":3},0,1.43)
			"arc":
				fx._arc(aim+Vector3(2.,1.54,2.),aim+Vector3(-.4,.53,-1.),.09,fx.BLUE,0.)
		for step in 58:
			fx.advance(1./60.,[])
			if step+1 in ([1,3,5,7,9,11] if sequence in ["arc","bullet","blade","harpoon","sushi","plume","carrot","swift","rail","mushroom","flask","foam","acid","glass","horizon","jazz","dipole"] else [2,6,10,15,24,36,45,57]):
				for j in 2:await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(destination.path_join("%s-%02d.png" % [sequence,step+1]))
	print("STUDY ",destination)
	game._quit_game()
