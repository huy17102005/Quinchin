extends RefCounted

func run(t):
	var menu = t.mount_scene("MainMenu")
	var d = t.mount_scene("ConfirmDialog")
	var results := []
	d.resolved.connect(func(ok): results.append(ok))
	var quit_button = menu.buttons[5]
	quit_button.grab_focus()
	menu.action_requested.connect(func(id):
		if id == &"quit":
			d.ask("Thoát game?", "Thoát", quit_button))
	quit_button.pressed.emit()
	assert(d.safe.has_focus() and d.active)
	assert(d.safe.get_node(d.safe.focus_previous) == d.confirm)
	var cancel := InputEventAction.new()
	cancel.action = "ui_cancel"
	cancel.pressed = true
	t.root.push_input(cancel)
	d.finish(true)
	assert(results == [false] and quit_button.has_focus())
	d.ask("Bỏ thay đổi?", "Bỏ")
	d.confirm.pressed.emit()
	d.safe.pressed.emit()
	assert(results == [false,true] and quit_button.has_focus())
	d.free()
	menu.free()
	return true
