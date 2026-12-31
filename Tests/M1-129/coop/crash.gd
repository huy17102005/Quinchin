extends SceneTree
const State = preload("res://features/M1-129/coop/FarmState.gd")
const Saves = preload("res://features/M1-129/coop/Saves.gd")
func _initialize():
	var db = Saves.new("restart")
	var a = State.new()
	var retry = a.command("poppy","buy",{"id":"tx-stop"})
	if "restart" in OS.get_cmdline_user_args():
		a.data = db.load_world()
		assert(a.data.revision==1 and a.apply("poppy",retry)=="duplicate")
		assert(a.data.profiles.poppy.bag.seed==1 and a.data.fund==0 and a.data.chest==1 and a.data.profiles.poppy.bag.ore==0)
		print("PASS restart")
		quit()
		return
	a.data.profiles.poppy.x=6
	assert(a.apply("poppy",retry)=="ok")
	assert(db.save(a.data,"manual"))
	a.data.profiles.poppy.x=9
	a.data.profiles.poppy.y=5
	assert(a.apply("poppy",a.command("poppy","take"))=="ok")
	db.staged = pause_at_pointer
	db.save(a.data,"manual")
	quit(1)

func pause_at_pointer():
	var f = FileAccess.open("res://stop.ready",FileAccess.WRITE)
	f.store_line("ready")
	f.close()
	OS.delay_msec(20000)
