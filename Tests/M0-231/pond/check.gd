extends SceneTree

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene := load("res://features/M0-231/pond/Pond.tscn") as PackedScene
	if scene == null:
		quit(1)
		return
	var pond = scene.instantiate()
	root.add_child(pond)
	assert(pond is Node2D and pond.is_processing())
	assert(pond.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST)
	await process_frame
	await process_frame
	assert(pond._seconds > 0)
	pond.set_process(false)
	pond.set_time(0.0)
	var first: Image = pond._frame.duplicate()
	assert(first.get_size() == Vector2i(320, 96))
	assert(first.get_pixel(0, 0).a == 0 and first.get_pixel(160, 48).a == 1)
	pond.set_time(12.0)
	assert(first.get_data() == pond._frame.get_data())
	pond.set_time(3.0)
	assert(first.get_data() != pond._frame.get_data())
	pond.seed_value = 232
	pond.set_time(0.0)
	assert(first.get_data() != pond._frame.get_data())
	pond.seed_value = 231
	assert(first.get_data() == pond._frame.get_data())
	var mask := BitMap.new()
	mask.create_from_image_alpha(first)
	for tick in 144:
		pond.set_time(tick / 12.0)
		var current := BitMap.new()
		current.create_from_image_alpha(pond._frame)
		assert(current.get_true_bit_count() == mask.get_true_bit_count())
		for y in 96:
			for x in 320:
				assert(current.get_bit(x, y) == mask.get_bit(x, y))
	print("PASS alpha mask 144 frames")
	for tick in 720:
		var seconds := tick / 60.0
		pond.set_time(seconds)
		var reference: PackedByteArray = pond._frame.get_data()
		pond.set_time(seconds + 12.0)
		assert(reference == pond._frame.get_data(), "Loop mismatch at tick %d" % tick)
	pond.set_time(0.0)
	for tick in 720:
		pond._process(1.0 / 60.0)
	assert(first.get_data() == pond._frame.get_data())
	print("PASS 720 phase pairs and 720 accumulated 60 Hz steps")
	var count := get_node_count()
	for cycle in 100:
		for quarter in 4:
			pond.set_time(12.0 * cycle + quarter * 3.0)
			assert(get_node_count() == count)
		await process_frame
	pond.set_time(1200.0)
	assert(first.get_data() == pond._frame.get_data())
	assert(get_node_count() == count)
	print("PASS load, autoplay, seed, 0=12=1200, 0!=3, 100 cycles, nodes=", count)
	for factor in [1, 2]:
		pond.scale = Vector2.ONE * factor
		pond.position = Vector2(1280, 720) - Vector2(320, 96) * factor
		var shot: Image = first.duplicate()
		shot.resize(320 * factor, 96 * factor, Image.INTERPOLATE_NEAREST)
		assert(shot.save_png("res://frame_%dx.png" % factor) == OK)
		var layout := Image.create(1280, 720, false, Image.FORMAT_RGBA8)
		layout.blit_rect(shot, Rect2i(Vector2i.ZERO, shot.get_size()), Vector2i(pond.position))
		assert(layout.save_png("res://layout_%dx.png" % factor) == OK)
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			var viewport := root.get_texture().get_image()
			assert(viewport.get_size() == Vector2i(1280, 720))
			assert(viewport.save_png("res://viewport_%dx.png" % factor) == OK)
	print("PASS previews ", DisplayServer.get_name())
	quit(0)
