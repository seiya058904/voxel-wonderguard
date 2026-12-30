extends SceneTree
## Regression for exiting under low-priority queue pressure.
## The marker needs to let every queued job start, not wait for idle workers.
const Retirement=preload("res://core/retirement.gd")
var _started:=0
var _lock:=Mutex.new()

func _initialize()->void:
	call_deferred("_exercise")

func _work()->void:
	_lock.lock()
	_started+=1
	_lock.unlock()
	OS.delay_msec(38)

func _exercise()->void:
	var count:=clampi(OS.get_processor_count()*2,16,96)
	var ids:=PackedInt64Array()
	var begin:=Time.get_ticks_msec()
	for i in count:
		ids.append(WorkerThreadPool.add_task(_work,false,"Test shader backlog"))
	await Retirement.drain(self)
	_lock.lock()
	var result:=_started
	_lock.unlock()
	for id in ids:
		WorkerThreadPool.wait_for_task_completion(id)
	print("DRAIN ",result," of ",count," jobs started | elapsed ms ",Time.get_ticks_msec()-begin)
	quit(int(result!=count))
