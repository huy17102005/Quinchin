extends Control

signal action_requested(id: StringName)

const Kit = preload("Kit.gd")
const IDS := [&"continue", &"new_game", &"load_game", &"coop", &"settings", &"quit"]
const TITLES := ["Tiếp tục", "Hành trình mới", "Tải bản lưu", "Chơi cùng nhau", "Cài đặt", "Thoát game"]
var buttons: Array[Button] = []
var state := {}
var hints := HBoxContainer.new()

func _ready() -> void:
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	center.anchor_right = 0.5
	center.offset_top = 114
	var frame := Kit.frame()
	center.add_child(frame)
	var col := VBoxContainer.new()
	frame.add_child(col)
	for i in IDS.size():
		var b := Kit.button(TITLES[i])
		b.custom_minimum_size.x = 364
		col.add_child(b)
		buttons.append(b)
		b.pressed.connect(request.bind(i))
	col.add_child(hints)
	configure(state)

func request(i: int) -> void:
	if is_visible_in_tree() and not buttons[i].disabled:
		action_requested.emit(IDS[i])

func configure(values: Dictionary) -> void:
	state = values.duplicate(true)
	if buttons.is_empty():
		return
	theme = Kit.skin(state.get("large_ui", false))
	var saved: bool = state.get("has_save", false)
	buttons[0].disabled = not (saved and state.get("can_continue", saved))
	buttons[2].disabled = not saved
	Kit.cycle(buttons)
	for child in hints.get_children():
		child.free()
	var labels: Dictionary = state.get("bindings", {})
	for id in ["move", "accept"]:
		if labels.has(id):
			var key := Kit.hint(id, str(labels[id]), "Chọn" if id == "accept" else "Di chuyển")
			hints.add_child(key)
			if id == "accept":
				key.pressed.connect(activate)
			else:
				key.pressed.connect(advance)
	focus_default()

func focus_default() -> void:
	if is_visible_in_tree():
		buttons[1 if buttons[0].disabled else 0].grab_focus()

func advance() -> void:
	var current := get_viewport().gui_get_focus_owner()
	if current in buttons:
		current.get_node(current.focus_next).grab_focus()
	else:
		focus_default()

func activate() -> void:
	var i := buttons.find(get_viewport().gui_get_focus_owner())
	if i >= 0:
		request(i)
