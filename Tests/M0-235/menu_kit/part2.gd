extends RefCounted

func run(t):
	var m = t.mount_scene("MainMenu")
	var calls := []
	m.action_requested.connect(func(id): calls.append(id))
	assert(m.buttons.size() == 6)
	for saved in [false, true]:
		for can in [false, true]:
			m.configure({"has_save":saved, "can_continue":can, "bindings":{"accept":"K","move":"↑↓"}})
			assert(m.buttons[0].disabled == (not saved or not can))
			assert(m.buttons[2].disabled == (not saved))
			var first = m.buttons[0 if saved and can else 1]
			assert(first.has_focus())
			var valid = m.buttons.filter(func(b): return not b.disabled)
			for b in valid:
				assert(t.root.gui_get_focus_owner() in valid)
				m.advance()
			assert(first.has_focus())
			calls.clear()
			for b in m.buttons:
				b.pressed.emit()
			assert(calls.size() == valid.size())
	assert(calls == [&"continue",&"new_game",&"load_game",&"coop",&"settings",&"quit"])
	m.free()
	return true
