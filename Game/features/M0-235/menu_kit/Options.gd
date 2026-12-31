extends VBoxContainer

signal preview_requested(values: Dictionary)
signal apply_requested(values: Dictionary)
signal cancelled
signal changed
signal back_requested
const Kit = preload("Kit.gd")
var source := {}
var values := {}
var original := {}
var lists := {}
var captions := {}
var rows := VBoxContainer.new()
var footer := HBoxContainer.new()
var cancel_button := Kit.button("Hủy")
var embedded := false

func setup() -> void:
	add_child(rows)
	add_child(footer)
	footer.add_child(cancel_button)
	cancel_button.gui_input.connect(keys)

func defaults() -> Dictionary:
	return {}

func clear_rows() -> void:
	theme = Kit.skin(source.get("large_ui", false))
	for b in rows.get_children():
		b.free()
	lists.clear()
	captions.clear()
	values.clear()

func choice(key: String, title: String, options: Array, names: Array) -> void:
	var b := Kit.button("")
	b.name = key
	rows.add_child(b)
	lists[key] = options
	captions[key] = [title, names]
	if not options.is_empty():
		var current = source.get(key, defaults().get(key))
		values[key] = current if options.has(current) else options[0]
	b.disabled = options.size() < 2
	b.pressed.connect(step.bind(key,1))
	b.gui_input.connect(row_input.bind(key))
	refresh(b)

func refresh(b: Button) -> void:
	var key := String(b.name)
	var idx: int = lists[key].find(values.get(key))
	var text: String = captions[key][1][idx] if idx >= 0 else "Chưa có"
	b.text = captions[key][0] + "   ‹ " + text + " ›"

func set_values(v: Dictionary) -> void:
	for b in rows.get_children():
		var key := String(b.name)
		if lists[key].has(v.get(key)):
			values[key] = v[key]
		refresh(b)

func step(key: String, direction: int) -> void:
	var options: Array = lists[key]
	if options.size() < 2 or rows.get_node(key).disabled:
		return
	values[key] = options[posmod(options.find(values[key])+direction, options.size())]
	refresh(rows.get_node(key))
	changed.emit()

func row_input(event: InputEvent, key: String) -> void:
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		accept_event()
		step(key, -1 if event.is_action_pressed("ui_left") else 1)
	else:
		keys(event)

func keys(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		accept_event()
		if embedded:
			back_requested.emit()
		else:
			cancel()

func cancel() -> void:
	cancelled.emit()

func controls() -> Array:
	return rows.get_children() + footer.get_children()
