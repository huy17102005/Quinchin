extends SceneTree

const DIR := "res://features/M0-235/menu_kit/"
const Kit = preload("res://features/M0-235/menu_kit/Kit.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	for i in range(1, 7):
		var file := "res://part%d.gd" % i
		if FileAccess.file_exists(file) and (args.is_empty() or str(i) in args):
			var test = load(file).new()
			var ok = await test.run(self)
			if ok != true:
				quit(1)
				return
			print("PASS part ", i)
	print("PASS suite")
	quit()

func mount_scene(id: String):
	var view = load(DIR + id + ".tscn").instantiate()
	root.add_child(view)
	return view
