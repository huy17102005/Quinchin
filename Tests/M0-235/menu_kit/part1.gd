extends RefCounted

func run(t):
	var kit = t.Kit
	var pane := PanelContainer.new()
	pane.theme = kit.skin()
	t.root.add_child(pane)
	var col := VBoxContainer.new()
	pane.add_child(col)
	for id in kit.ICONS:
		var hint = kit.hint(id, "K", "Điều hướng")
		col.add_child(hint)
		assert(hint.icon and hint.text.begins_with("K"))
	var b = kit.toggle("Hiệu ứng", false)
	col.add_child(b)
	col.add_child(kit.slider(40))
	b.button_pressed = true
	assert(b.text.contains("×"))
	for i in kit.KEYS.size():
		var state = kit.KEYS[i]
		assert(b.has_theme_stylebox(state))
		var fg = Color("524045") if state == "disabled" else kit.INK
		assert((kit.FILLS[i].srgb_to_linear().get_luminance()+0.05)/(fg.srgb_to_linear().get_luminance()+0.05) >= 4.5)
	var font = b.get_theme_font("font")
	for ch in "ấộĐắưỡễề":
		assert(font.has_char(ch.unicode_at(0)))
	pane.free()
	return true
