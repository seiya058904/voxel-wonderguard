extends SceneTree
## Isolate particle generation and simulation. This does not measure GPU time.
const FX=preload("res://fx/spectacle.gd")
var fx:=FX.new()

func _initialize():
	call_deferred("_measure")

func _run(quality:int, mode:String, rounds:int):
	fx.clear()
	fx.configure(quality,true,false)
	var samples:=PackedFloat32Array()
	var high:=[0,0,0]
	for f in rounds+13:
		var start:=Time.get_ticks_usec()
		fx.advance(.05,[])
		for lane in 3:
			var a:=Vector3(-2.3,1.45,lane*2.-2.)
			for k in 11:
				var b:=Vector3(1.1*float(k%2),.52+float(k%3)*.19,lane*2.-2.+sin(k)*1.3)
				if mode=="arc":
					fx._arc(a,b,.067,fx.BLUE,.012*k)
				else:
					fx._sparks(b,fx.AMBER,12,3.47)
					fx._halo(b,.64,fx.AMBER,.241,2,1.134)
				a=b
		var elapsed:=Time.get_ticks_usec()-start
		if f>=13:samples.append(float(elapsed)/1000.)
		high[0]=maxi(high[0],fx.bits._count)
		high[1]=maxi(high[1],fx.halos._count)
		high[2]=maxi(high[2],fx.ribbons._count)
	samples.sort()
	print("mode ",mode," q",quality," p50_ms ",samples[roundi(rounds*.5)]," p95_ms ",samples[roundi(rounds*.95)]," p99_ms ",samples[roundi(rounds*.99)]," watermark ",high)

func _measure():
	root.add_child(fx)
	for i in 3:
		for q in [2,0]:
			for mode in ["arc","sparks"]:
				_run(q,mode,200)
	quit()
