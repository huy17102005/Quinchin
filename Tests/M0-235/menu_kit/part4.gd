extends RefCounted

func run(t):
	var d = t.mount_scene("DisplayPanel")
	var seen := []
	d.preview_requested.connect(func(v): seen.append(v))
	assert(d.rows.get_child(0).disabled and not d.values.has("resolution"))
	var odd := Vector2i(1357,733)
	var state := {"resolutions":[Vector2i.ZERO,odd,odd,Vector2i(1920,1080)],"timeout":1,"large_ui":true}
	d.configure(state)
	assert(d.values.resolution == odd and d.theme.default_font_size == 27)
	d.rows.get_child(0).pressed.emit()
	d.start_preview()
	assert(d.pending and d.revert_button.has_focus())
	await t.create_timer(1.15).timeout
	assert(not d.pending and d.values.resolution == odd and seen.size()==2)
	d.rows.get_child(1).pressed.emit()
	d.start_preview()
	d.start_preview()
	assert(d.approved.mode == 1)
	d.cancel()
	assert(d.values.mode == 0 and state.resolutions.size() == 4)
	d.free()
	return true
