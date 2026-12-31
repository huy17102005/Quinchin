extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var demo = load("res://Demo.tscn").instantiate()
	root.add_child(demo)
	for view in ["Menu","Display","Graphics","Confirm"]:
		if view == "Display":
			demo.route(&"settings")
		if view == "Graphics":
			demo.settings.select(1)
		if view == "Confirm":
			demo.close()
			demo.route(&"quit")
		await process_frame
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		assert(shot.save_png("res://GL-" + view + ".png") == OK)
	quit()
