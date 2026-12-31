extends SceneTree
const State = preload("res://features/M1-129/coop/FarmState.gd")
const SCENE = preload("res://Farm.tscn")
func _initialize():
	run.call_deferred()

func run():
	var args = OS.get_cmdline_user_args()
	var count := 0
	for i in range(1,21):
		var name_id := "test%d"%i
		if (args.is_empty() or str(i) in args) and has_method(name_id):
			if await call(name_id) != true:
				quit(1)
				return
			print("PASS ",i)
			count += 1
	assert(count > 0)
	print("PASS suite ",count)
	quit()

func test1():
	var a = State.new()
	var b = State.new()
	var f = SCENE.instantiate()
	root.add_child(f)
	f.free()
	a.data.profiles.fern.bag.ore = 4
	assert(b.data.profiles.fern.bag.ore==0 and a.data.profiles.poppy.bag.ore==0)
	assert(a.data.profiles.poppy.settings != a.data.profiles.fern.settings)
	var copy = b.snapshot()
	copy.fund = 0
	assert(b.data.fund == 30)
	for id in ["first","second"]:
		assert(DirAccess.make_dir_recursive_absolute("user://coop-lab/"+id) == OK)
	return true

func test2():
	var a = State.new()
	var b = State.new()
	for dx in [1,-1,1]:
		var c = a.command("poppy","move",{"dx":dx})
		assert(a.apply("poppy",c)=="ok" and b.apply("poppy",c)=="ok")
	assert(a.snapshot()==b.snapshot())
	for v in [null,-2,"1",3.2,{},99999]:
		var bad = a.snapshot()
		bad.profiles.fern.x = v
		assert(not State.valid(bad))
		assert(a.apply("poppy",a.command("poppy","move",{"dx":v}))!="ok")
		assert(a.data==b.data)
	return true

func test3():
	var a = State.new()
	for fps in [30,60,144]:
		a = State.new()
		a.speed = 1800.0
		for i in fps:
			a.advance(1.0/fps)
		assert(a.data.day==1)
	a.advance(10)
	assert(a.label()=="Ngày 12 – Mùa Xuân – Năm 1")
	a.advance(19)
	assert("Hạ" in a.label())
	a.advance(90)
	assert(a.label()=="Ngày 1 – Mùa Xuân – Năm 2")
	return true

func test4():
	var a = State.new()
	a.data.day = 119
	a.data.elapsed = 1799.5
	for op in ["sleep","wake","sleep"]:
		assert(a.apply("fern",a.command("fern",op))=="ok")
	a.advance(0.1)
	assert(a.data.day==119 and a.data.elapsed>1799.5)
	assert(a.apply("poppy",a.command("poppy","sleep"))=="ok")
	assert(a.data.day==120 and a.data.processed==1)
	a.data.scene = "shared"
	a.advance(1800)
	assert(a.data.day==120)
	a.data.scene = ""
	a.advance(1800)
	assert(a.data.day==121)
	return true
