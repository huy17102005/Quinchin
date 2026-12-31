extends Control

signal resolved(accepted: bool)
const Kit = preload("Kit.gd")
var safe := Kit.button("Quay lại")
var confirm := Kit.button("Xác nhận")
var title := Label.new()
var previous: Control
var active := false

func _ready() -> void:
	hide()
	mouse_filter = MOUSE_FILTER_STOP
	theme = Kit.skin()
	var shade := ColorRect.new()
	shade.color = Color(0.12, 0.06, 0.1, 0.72)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var col := VBoxContainer.new()
	frame.add_child(col)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var row := HBoxContainer.new()
	col.add_child(row)
	for b in [safe, confirm]:
		row.add_child(b)
		b.custom_minimum_size.x = 190
		b.gui_input.connect(handle)
		b.pressed.connect(finish.bind(b == confirm))
	Kit.cycle([safe, confirm])
	for b in [safe, confirm]:
		b.focus_neighbor_left = b.focus_next
		b.focus_neighbor_right = b.focus_next

func ask(question: String, yes: String, source: Control = null) -> void:
	if active:
		return
	previous = source if source != null else get_viewport().gui_get_focus_owner()
	title.text = question
	confirm.text = yes
	active = true
	show()
	move_to_front()
	safe.grab_focus()

func handle(event: InputEvent) -> void:
	if active and event.is_action_pressed("ui_cancel"):
		accept_event()
		finish(false)

func finish(answer: bool) -> void:
	if not active:
		return
	active = false
	hide()
	if is_instance_valid(previous) and previous.is_visible_in_tree():
		previous.grab_focus()
	previous = null
	resolved.emit(answer)
