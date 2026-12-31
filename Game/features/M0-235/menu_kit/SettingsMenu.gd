extends Control

signal preview_requested(values: Dictionary)
signal apply_requested(values: Dictionary)
signal cancelled

const Kit = preload("Kit.gd")
var display = preload("DisplayPanel.tscn").instantiate()
var graphics = preload("GraphicsPanel.tscn").instantiate()
var dialog = preload("ConfirmDialog.tscn").instantiate()
var tabs := [Kit.button("Màn hình"), Kit.button("Đồ họa")]
var reset_button := Kit.button("Mặc định")
var apply_button := Kit.button("Áp dụng")
var cancel_button := Kit.button("Quay lại")
var controls := [reset_button,apply_button,cancel_button]
var source := {}
var baseline := {}
var current := 0
var card := Kit.frame()
var previewed := false

func _ready() -> void:
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.add_child(card)
	card.custom_minimum_size.x = 664
	var col := VBoxContainer.new()
	card.add_child(col)
	var bar := HBoxContainer.new()
	col.add_child(bar)
	for i in tabs.size():
		bar.add_child(tabs[i])
		tabs[i].pressed.connect(select.bind(i))
	for panel in [display,graphics]:
		panel.embedded = true
		col.add_child(panel)
		panel.back_requested.connect(back)
		panel.preview_requested.connect(send_preview)
	display.lock_changed.connect(lock)
	var footer := HBoxContainer.new()
	col.add_child(footer)
	for b in controls:
		footer.add_child(b)
	for b in tabs + controls:
		b.gui_input.connect(keys)
	reset_button.pressed.connect(defaults)
	apply_button.pressed.connect(apply)
	cancel_button.pressed.connect(back)
	add_child(dialog)
	dialog.resolved.connect(discard)
	configure(source)

func configure(state: Dictionary) -> void:
	source = state.duplicate(true)
	if not card.is_inside_tree():
		return
	if dialog.active:
		dialog.finish(false)
	var large: bool = source.get("large_ui", false)
	theme = Kit.skin(large)
	var d: Dictionary = source.get("display",{}).duplicate(true)
	var g: Dictionary = source.get("graphics",{}).duplicate(true)
	d.large_ui = large
	g.large_ui = large
	display.configure(d)
	graphics.configure(g)
	baseline = snapshot()
	previewed = false
	select(0)

func snapshot() -> Dictionary:
	return {"display":display.values.duplicate(true),"graphics":graphics.snapshot()}

func select(index: int) -> void:
	if display.pending or dialog.active:
		return
	current = index
	display.visible = index == 0
	graphics.visible = index == 1
	for i in tabs.size():
		tabs[i].text = ("◆ " if i == index else "") + ["Màn hình","Đồ họa"][i]
	rewire()
	if is_visible_in_tree():
		tabs[index].grab_focus()

func rewire() -> void:
	var panel = display if current == 0 else graphics
	Kit.cycle(tabs + panel.controls() + controls)
	for i in 2:
		for direction in ["focus_neighbor_left","focus_neighbor_right"]:
			tabs[i].set(direction, tabs[i].get_path_to(tabs[1-i]))

func lock(on: bool) -> void:
	for b in tabs + controls:
		b.disabled = on
	if not on:
		rewire()

func keys(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		accept_event()
		back()

func _gui_input(event: InputEvent) -> void:
	if dialog.active or display.pending:
		return
	if event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		accept_event()
		select(1-current)

func send_preview(_value: Dictionary) -> void:
	previewed = true
	var trial := snapshot()
	# Graphics preview must never bypass the display safety timer.
	if not display.pending:
		trial.display = display.approved.duplicate(true)
	preview_requested.emit(trial)

func defaults() -> void:
	if display.pending:
		return
	var d: Dictionary = display.defaults()
	var sizes: Array = display.lists.resolution
	if sizes.size() > 0 and not sizes.has(d.resolution):
		d.resolution = sizes[0]
	display.set_values(d)
	graphics.set_values(graphics.defaults())
	for id in graphics.definitions:
		var spec: Dictionary = graphics.definitions[id]
		graphics.effects[id] = spec.get("levels",{}).get("high", spec.get("enabled",true))
	if not graphics.effects.is_empty():
		graphics.show_effect()

func apply() -> void:
	if display.pending or dialog.active:
		return
	if display.values != display.approved:
		select(0)
		display.start_preview()
		return
	var next := snapshot()
	var delta := {}
	for section in next:
		for key in next[section]:
			if next[section][key] != baseline[section].get(key):
				if not delta.has(section):
					delta[section] = {}
				delta[section][key] = next[section][key]
	baseline = next.duplicate(true)
	display.original = next.display.duplicate(true)
	graphics.original = next.graphics.duplicate(true)
	previewed = false
	apply_requested.emit(delta.duplicate(true))

func back() -> void:
	if display.pending:
		display.revert()
	elif snapshot() != baseline:
		dialog.ask("Bỏ các thay đổi?", "Bỏ thay đổi")
	else:
		discard(true)

func discard(ok: bool) -> void:
	if not ok:
		return
	display.set_values(baseline.display)
	display.approved = baseline.display.duplicate(true)
	graphics.restore(baseline.graphics)
	if previewed:
		preview_requested.emit(baseline.duplicate(true))
	previewed = false
	cancelled.emit()
