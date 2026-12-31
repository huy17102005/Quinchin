extends SceneTree

const DIR := "res://features/M0-233/logo/"
const SIZE := Vector2i(320, 96)


func _initialize() -> void:
	run.call_deferred()


func read_png(path: String) -> Image:
	var img := Image.new()
	var status := img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
	assert(status == OK)
	return img


func run() -> void:
	var img := read_png(DIR + "Logo.png")
	assert(img != null and img.get_format() == Image.FORMAT_RGBA8)
	assert(img.get_size() == SIZE)
	var bounds := img.get_used_rect()
	assert(bounds.position.x >= 3 and bounds.position.y >= 3)
	assert(bounds.end.x <= SIZE.x - 3 and bounds.end.y <= SIZE.y - 3)
	var opaque := 0
	for y in SIZE.y:
		for x in SIZE.x:
			var alpha := img.get_pixel(x, y).a
			assert(alpha == 0.0 or alpha == 1.0)
			opaque += int(alpha)
	assert(opaque > 8000 and opaque < 24000)
	print("PASS RGBA8 ", img.get_size(), " bounds=", bounds, " opaque=", opaque)
	var packed := load(DIR + "Logo.tscn") as PackedScene
	assert(packed != null)
	var logo := packed.instantiate() as Node2D
	assert(logo != null and logo.position == Vector2.ZERO)
	assert(logo.get_child_count() == 1 and logo.get_script() == null)
	root.add_child(logo)
	var sprite := logo.get_node("Sprite2D") as Sprite2D
	assert(sprite != null and not sprite.centered and sprite.get_script() == null)
	assert(sprite.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST)
	assert(sprite.texture.resource_path == DIR + "Logo.png")
	assert(sprite.get_rect() == Rect2(Vector2.ZERO, Vector2(SIZE)))
	print("PASS scene, nearest, top-left origin, texture path")
	for k in [1, 2]:
		logo.scale = Vector2.ONE * k
		logo.position = Vector2(640 - 160 * k, 48)
		var box := sprite.global_transform * sprite.get_rect()
		assert(box == Rect2(logo.position, Vector2(SIZE) * k))
		assert(box.get_center().x == 640)
		for label in ["Light", "Dark"]:
			var bg := Color("fff2d8") if label == "Light" else Color("193347")
			var preview := read_png("res://%s-%dx.png" % [label, k])
			assert(preview.get_size() == SIZE * k)
			for y in preview.get_height():
				for x in preview.get_width():
					var c := img.get_pixel(floori(float(x)/k), floori(float(y)/k))
					assert(preview.get_pixel(x, y) == (c if c.a > 0.0 else bg))
			if DisplayServer.get_name() != "headless":
				RenderingServer.set_default_clear_color(bg)
				await RenderingServer.frame_post_draw
				var shot := root.get_texture().get_image()
				assert(shot.get_size() == Vector2i(1280, 720))
				assert(shot.save_png("res://viewport-%s-%dx.png" % [label, k]) == OK)
		print("PASS preview pixels on light/dark and transform ", box)
	print("PASS logo ", DisplayServer.get_name())
	quit(0)
