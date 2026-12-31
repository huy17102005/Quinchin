extends "Options.gd"

const FPS := [30,60,90,120,144,0]
const QUALITY := ["low","medium","high","custom"]
var effects := {}
var last_key := ""
var definitions := {}
var apply_button := Kit.button("Áp dụng")
var preview_button := Kit.button("Xem trước")

func _ready() -> void:
	setup()
	for b in [preview_button,apply_button]:
		footer.add_child(b)
		b.gui_input.connect(keys)
	preview_button.pressed.connect(preview)
	apply_button.pressed.connect(apply)
	cancel_button.pressed.connect(cancel)
	changed.connect(sync_effect)
	configure(source)

func configure(state: Dictionary) -> void:
	source = state.duplicate(true)
	if not footer.is_inside_tree():
		return
	clear_rows()
	definitions.clear()
	effects.clear()
	var labels := []
	for item in source.get("effects", []):
		if not item is Dictionary:
			continue
		var id := str(item.get("id",""))
		if id.is_empty() or definitions.has(id):
			continue
		definitions[id] = item
		labels.append(str(item.get("label",id)))
		effects[id] = bool(source.get("enabled",{}).get(id, item.get("enabled",true)))
	choice("fps", "Giới hạn FPS", FPS, ["30","60","90","120","144","Không giới hạn"])
	choice("quality", "Chất lượng", QUALITY, ["Thấp","Vừa","Cao","Tùy chỉnh"])
	choice("effect", "Hiệu ứng", definitions.keys(), labels)
	choice("on", "Trạng thái", [false,true] if effects.size() else [], ["Tắt","Bật"])
	if effects.size():
		show_effect()
	for b in footer.get_children():
		b.visible = not embedded
	preview_button.show()
	original = snapshot()
	Kit.cycle(controls())

func defaults() -> Dictionary:
	return {"fps":60, "quality":"high"}

func show_effect() -> void:
	values.on = effects[values.effect]
	refresh(rows.get_node("on"))

func step(key: String, direction: int) -> void:
	if rows.get_node(key).disabled:
		return
	last_key = key
	super.step(key, direction)

func sync_effect() -> void:
	if effects.is_empty():
		return
	if last_key == "on":
		effects[values.effect] = values.on
		values.quality = "custom"
		refresh(rows.get_node("quality"))
	elif last_key == "quality" and values.quality != "custom":
		for id in definitions:
			var levels: Dictionary = definitions[id].get("levels", {})
			if levels.has(values.quality):
				effects[id] = levels[values.quality]
	show_effect()

func snapshot() -> Dictionary:
	return {"fps":values.fps,"quality":values.quality,"enabled":effects.duplicate(true)}

func restore(v: Dictionary) -> void:
	set_values(v)
	effects = v.enabled.duplicate(true)
	if effects.size():
		show_effect()

func preview() -> void:
	preview_requested.emit(snapshot())

func apply() -> void:
	original = snapshot()
	apply_requested.emit(snapshot())

func cancel() -> void:
	restore(original)
	preview()
	cancelled.emit()
