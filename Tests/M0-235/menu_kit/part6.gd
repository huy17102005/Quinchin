extends RefCounted

func action(t, id: String):
	var event := InputEventAction.new()
	event.action = id
	for pressed in [true,false]:
		event.pressed = pressed
		t.root.push_input(event)

func click(t, b):
	var where: Vector2 = b.get_global_rect().get_center()
	var move := InputEventMouseMotion.new()
	move.position = where
	t.root.push_input(move, true)
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = where
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		t.root.push_input(event, true)

func key(t, code: Key):
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = pressed
		t.root.push_input(event)

func pad(t, index: JoyButton):
	# Emulate the caller's action mapping without modifying the project's InputMap.
	var actions := {JOY_BUTTON_A:"ui_accept", JOY_BUTTON_B:"ui_cancel",
		JOY_BUTTON_DPAD_DOWN:"ui_down", JOY_BUTTON_DPAD_RIGHT:"ui_right"}
	action(t, actions[index])

func run(t):
	if DisplayServer.get_name() == "headless":
		t.root.size = Vector2i(1280,720)
	var demo = load("res://Demo.tscn").instantiate()
	t.root.add_child(demo)
	var s = demo.settings
	var original = demo.model.duplicate(true)
	var results := []
	s.apply_requested.connect(func(d): results.append(d))
	await t.process_frame
	await t.process_frame
	click(t, demo.main.buttons[5])
	assert(demo.dialog.active)
	await t.process_frame
	click(t, demo.main.buttons[4])
	assert(demo.dialog.active and not s.visible)
	key(t, KEY_ESCAPE)
	assert(not demo.dialog.active and demo.main.buttons[5].has_focus())
	click(t, demo.main.buttons[4])
	assert(s.tabs[0].has_focus())
	key(t,KEY_DOWN)
	assert(s.tabs[1].has_focus())
	pad(t, JOY_BUTTON_A)
	assert(s.current == 1)
	pad(t,JOY_BUTTON_DPAD_DOWN)
	pad(t,JOY_BUTTON_DPAD_RIGHT)
	assert(s.graphics.values.fps == 90)
	assert(demo.model == original)
	s.graphics.preview_button.pressed.emit()
	assert(demo.trial.graphics.fps == 90)
	pad(t, JOY_BUTTON_B)
	assert(s.dialog.active and s.dialog.safe.has_focus())
	action(t,"ui_cancel")
	assert(s.visible and not s.dialog.active)
	s.apply_button.pressed.emit()
	assert(results == [{"graphics":{"fps":90}}])
	assert(demo.main.buttons[4].has_focus())
	demo.route(&"settings")
	s.defaults()
	assert(s.graphics.values.fps == 60)
	s.display.step("mode",1)
	s.select(1)
	s.graphics.preview()
	assert(demo.trial.display.mode == 0)
	s.apply()
	assert(s.display.pending and s.tabs[1].disabled)
	action(t,"ui_cancel")
	assert(not s.display.pending and s.display.values.mode == 0)
	s.display.step("mode",1)
	s.apply()
	s.display.preview_button.pressed.emit()
	s.apply()
	assert(demo.model.display.mode == 1 and demo.model.graphics.fps == 60)
	assert(original.graphics.get("fps")==null)
	demo.route(&"settings")
	s.graphics.step("on",1)
	s.back()
	s.dialog.confirm.pressed.emit()
	assert(demo.main.visible and demo.trial.is_empty())
	var count = t.get_node_count()
	var links = s.apply_requested.get_connections().size()
	for i in 100:
		demo.route(&"settings")
		s.select(i%2)
		s.back()
		assert(t.get_node_count()==count and demo.main.buttons[4].has_focus())
		assert(s.apply_requested.get_connections().size()==links)
	print("PASS 100 reopen cycles nodes=", count, " apply connections=", links)
	demo.free()
	return await check_layouts(t)

func inspect(node, screen: Rect2, report: Array):
	if node is Control and not node.is_visible_in_tree():
		return
	if node is Button or node is PanelContainer or node is Label:
		var r: Rect2 = node.get_global_rect()
		assert(screen.encloses(r), str(node.name, r, screen))
		var label: String = "" if node is PanelContainer else node.text
		var font_size: int = node.get_theme_font_size("font_size")
		if label != "":
			var need: Vector2 = node.get_theme_font("font").get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size)
			assert(need.x <= r.size.x and need.y <= r.size.y, label)
			assert(node.get_combined_minimum_size().x <= r.size.x + 1)
		report.append([node.get_class(),r.position.x,r.position.y,r.size.x,r.size.y,label,font_size,node.has_focus(),node is Button and node.disabled])
	for child in node.get_children():
		inspect(child,screen,report)

func check_layouts(t):
	var vp := SubViewport.new()
	t.root.add_child(vp)
	var demo = load("res://Demo.tscn").instantiate()
	vp.add_child(demo)
	for size in [Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080)]:
		vp.size = size
		for large in [false,true]:
			demo.main.configure({"large_ui":large,"bindings":{"accept":"Enter","move":"↑↓"}})
			demo.model.large_ui = large
			for key in ["Main","Display","Graphics","Confirm"]:
				if key == "Display":
					demo.route(&"settings")
				if key == "Graphics":
					demo.settings.select(1)
					demo.settings.graphics.step("fps",-1)
					demo.settings.graphics.step("fps",-1)
				if key == "Confirm":
					demo.close()
					demo.route(&"quit")
				await t.process_frame
				await t.process_frame
				var report := []
				inspect(demo,Rect2(Vector2.ZERO,Vector2(size)),report)
				assert(not report.is_empty())
				if key == "Main":
					assert(report[0][1]+report[0][3] <= size.x-640)
				if size.x == 1280 and not large:
					var out := FileAccess.open("res://"+key+".json",FileAccess.WRITE)
					out.store_string(JSON.stringify(report))
				if key == "Confirm":
					demo.dialog.finish(false)
			print("PASS layout ",size," large=",large)
	vp.free()
	return true
