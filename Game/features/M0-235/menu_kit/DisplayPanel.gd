extends "Options.gd"

signal lock_changed(locked: bool)
const MODES := ["Cửa sổ", "Không viền", "Toàn màn hình"]
const SCALES := [75, 100, 125, 150, 200]
var timer := Timer.new()
var pending := false
var approved := {}
var remaining := 0
var preview_button := Kit.button("Xem trước")
var revert_button := Kit.button("Hoàn tác")
var apply_button := Kit.button("Áp dụng")

func _ready() -> void:
	add_child(timer)
	timer.wait_time = 1.0
	timer.timeout.connect(tick)
	setup()
	for b in [preview_button, revert_button, apply_button]:
		footer.add_child(b)
		b.gui_input.connect(keys)
	preview_button.pressed.connect(start_preview)
	revert_button.pressed.connect(revert)
	apply_button.pressed.connect(apply)
	cancel_button.pressed.connect(cancel)
	configure(source)

func configure(state: Dictionary) -> void:
	source = state.duplicate(true)
	if not is_node_ready() and not footer.is_inside_tree():
		return
	if pending:
		revert()
	clear_rows()
	var sizes: Array = []
	for v in source.get("resolutions", []):
		if v is Vector2i and v.x > 0 and v.y > 0 and not sizes.has(v):
			sizes.append(v)
	var names := []
	for v in sizes:
		names.append("%d × %d" % [v.x, v.y])
	choice("resolution", "Độ phân giải", sizes, names)
	choice("mode", "Chế độ", [0,1,2], MODES)
	choice("ui_scale", "Cỡ giao diện", SCALES, ["75%","100%","125%","150%","200%"])
	choice("integer_scale", "Tỉ lệ nguyên", [false,true], ["Tắt","Bật"])
	original = values.duplicate(true)
	approved = original.duplicate(true)
	unlock()

func defaults() -> Dictionary:
	return {"resolution":Vector2i(1280,720), "mode":0, "ui_scale":100, "integer_scale":false}

func start_preview() -> void:
	if pending:
		approved = values.duplicate(true)
		unlock()
		preview_button.grab_focus()
		return
	pending = true
	remaining = clampi(source.get("timeout", 12), 1, 60)
	preview_button.text = "Giữ (%d)" % remaining
	for b in rows.get_children():
		b.disabled = true
	revert_button.show()
	apply_button.hide()
	cancel_button.hide()
	lock_changed.emit(true)
	Kit.cycle([preview_button, revert_button])
	revert_button.grab_focus()
	timer.start()
	preview_requested.emit(values.duplicate(true))

func tick() -> void:
	if pending:
		remaining -= 1
		if remaining <= 0:
			revert()
		else:
			preview_button.text = "Giữ (%d)" % remaining

func unlock() -> void:
	timer.stop()
	var was_pending := pending
	pending = false
	for b in rows.get_children():
		b.disabled = lists[b.name].size() < 2
	preview_button.text = "Xem trước"
	revert_button.hide()
	apply_button.visible = not embedded
	cancel_button.visible = not embedded
	Kit.cycle(controls())
	if was_pending:
		lock_changed.emit(false)

func revert() -> void:
	if pending:
		set_values(approved)
		unlock()
		preview_button.grab_focus()
		preview_requested.emit(approved.duplicate(true))

func apply() -> void:
	if pending:
		return
	if values != approved:
		start_preview()
		return
	original = values.duplicate(true)
	apply_requested.emit(original.duplicate(true))

func cancel() -> void:
	if pending:
		revert()
		return
	set_values(original)
	approved = original.duplicate(true)
	preview_requested.emit(original.duplicate(true))
	cancelled.emit()
