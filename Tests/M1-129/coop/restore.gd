extends SceneTree

const Farm = preload("res://Farm.tscn")
var farm

func _initialize():
	run.call_deferred()

func press(key):
	var event = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	farm._unhandled_key_input(event)

func run():
	farm = Farm.instantiate()
	root.add_child(farm)
	var s = farm.s
	s.automatic = false
	var db = s.storage
	if "restart" in OS.get_cmdline_user_args():
		press(KEY_F9)
		assert(s.core.data.family.progress==0 and s.core.data.day==0)
		press(KEY_F10)
		assert(farm.points.size()==3)
		press(KEY_UP)
		var undo = farm.points[farm.cursor]
		assert(undo.name.begins_with("undo_") and undo.progress==2)
		press(KEY_ENTER)
		press(KEY_ENTER)
		assert(farm.points.is_empty() and s.core.data.family.progress==2)
		assert(s.core.data.day==1 and s.get_snapshot()==db.load_world())
		print("PASS undo after restart")
	else:
		assert(s.request_save("manual"))
		s.core.advance(1800)
		press(KEY_Q)
		assert(s.request_save("manual"))
		press(KEY_Q)
		var before = s.get_snapshot()
		var stale = s.core.command("poppy","side")
		var updates = []
		s.snapshot_ready.connect(func(d):updates.append(d))
		press(KEY_F10)
		assert(farm.points.size()==1 and farm.points[0].day==1)
		await process_frame
		press(KEY_ENTER)
		assert(farm.armed)
		press(KEY_Q)
		press(KEY_F5)
		press(KEY_ESCAPE)
		assert(farm.points.is_empty() and s.get_snapshot()==before)
		assert(db.load_world().family.progress==1 and updates.is_empty())
		press(KEY_F10)
		press(KEY_ENTER)
		press(KEY_ENTER)
		assert(farm.points.is_empty() and s.core.data.day==0)
		assert(s.core.data.family.progress==0 and s.core.data.session!=before.session)
		assert(s.core.data.branch!=before.branch and s.submit(stale)=="stale")
		assert(updates==[db.load_world()] and db.load_world()==s.get_snapshot())
		print("PASS restore preview cancel confirm")
	farm.free()
	quit()
