extends RefCounted

const BASE = preload("Quilt.tres")
const INK := Color("38202c")
const PAPER := Color("fff0c9")
const MINT := Color("a1e4c1")
const KEYS := ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]
const FILLS := [PAPER, Color("ffdf91"), Color("f4aa79"), Color("f4aa79"), Color("d3c4b4"), MINT]
const ICONS := {
	"accept": ["......#", ".....##", "#...##.", "##.##..", ".###...", "..#...."],
	"back": ["..#....", ".##....", "#######", ".##..##", "..#..##", "....###"],
	"move": ["...#...", "..###..", "#..#..#", "#######", "#..#..#", "..###..", "...#..."]
}


static func box(color: Color, pad: int, border := 3) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = INK
	style.set_border_width_all(border)
	style.set_corner_radius_all(6)
	style.corner_detail = 1
	style.anti_aliasing = false
	style.set_content_margin_all(pad)
	return style


static func skin(large := false) -> Theme:
	var theme := BASE.duplicate() as Theme
	theme.default_font_size = 27 if large else 22
	for i in KEYS.size():
		var style := box(FILLS[i], 7)
		style.content_margin_left = 24
		style.content_margin_right = 24
		style.border_width_bottom = 5
		if KEYS[i] == "focus":
			style.draw_center = false
			style.border_color = Color("116257")
			style.set_border_width_all(4)
		for type in ["Button", "CheckBox"]:
			theme.set_stylebox(KEYS[i], type, style)
	theme.set_stylebox("panel", "PanelContainer", box(PAPER, 18, 5))
	theme.set_stylebox("slider", "HSlider", box(Color("855134"), 4, 2))
	theme.set_stylebox("grabber_area", "HSlider", box(MINT, 4, 2))
	return theme


static func frame() -> PanelContainer:
	var frame_node := PanelContainer.new()
	frame_node.draw.connect(func():
		var size := frame_node.size
		for x in [6, int(size.x)-13]:
			frame_node.draw_rect(Rect2(x,6,7,size.y-12), Color("aa593a"))
			for y in range(12,int(size.y)-16,24):
				frame_node.draw_rect(Rect2(x+2,y,2,12), Color("e48a4f"))
		for y in [6, int(size.y)-13]:
			frame_node.draw_rect(Rect2(8,y,size.x-16,7),Color("c37040"))
			for x in range(20,int(size.x)-34,28):
				frame_node.draw_rect(Rect2(x,y+1,16,2),Color("ffca78"))
			for x in [6,int(size.x)-16]:
				frame_node.draw_rect(Rect2(x,y-1,10,10), INK)
				frame_node.draw_rect(Rect2(x+2,y+1,6,6), Color("ffcc64"))
				frame_node.draw_rect(Rect2(x+3,y+2,2,2), PAPER)
	)
	return frame_node


static func button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 50
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.draw.connect(func():
		var y := floori(b.size.y / 2.0)
		var color := INK if not b.disabled else Color("89766c")
		if b.has_focus() and not b.disabled:
			for row in range(-5, 6):
				b.draw_rect(Rect2(9, y+row, 11-2*absi(row), 1), color)
		else:
			b.draw_rect(Rect2(9, y-4, 9, 9), color)
			b.draw_rect(Rect2(10, y-3, 7, 7), Color("ea8b64") if not b.disabled else Color("ae9e96"))
			for dx in [11,14]:
				b.draw_rect(Rect2(dx,y-1,2,2), color)
		for x in range(12, int(b.size.x)-14, 10):
			b.draw_rect(Rect2(x, b.size.y-9, 5, 1), Color("a66449"))
	)
	return b


static func toggle(text: String, value: bool) -> Button:
	var b := button("")
	b.toggle_mode = true
	b.button_pressed = value
	var update := func(on: bool): b.text = ("[×] " if on else "[  ] ") + text
	update.call(value)
	b.toggled.connect(update)
	return b


static func slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.custom_minimum_size = Vector2(180, 36)
	s.value = value
	s.draw.connect(func():
		if s.has_focus():
			s.draw_rect(Rect2(Vector2.ZERO, s.size), INK, false, 2)
	)
	return s


static func hint(id: String, binding: String, title: String) -> Button:
	var b := button(binding + " · " + title)
	var lines: Array = ICONS[id]
	var img := Image.create(21, 21, false, Image.FORMAT_RGBA8)
	for y in lines.size():
		for x in lines[y].length():
			if lines[y][x] == "#":
				img.fill_rect(Rect2i(3*x, 3*y, 3, 3), INK)
	b.icon = ImageTexture.create_from_image(img)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.focus_mode = Control.FOCUS_NONE
	return b


static func cycle(items: Array) -> void:
	var enabled := items.filter(func(b): return b.visible and not b.disabled)
	for i in enabled.size():
		var b: Control = enabled[i]
		var prev := b.get_path_to(enabled[i-1])
		var next := b.get_path_to(enabled[(i+1)%enabled.size()])
		b.focus_neighbor_top = prev
		b.focus_neighbor_bottom = next
		b.focus_previous = prev
		b.focus_next = next
