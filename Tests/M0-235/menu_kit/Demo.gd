extends Control

const DIR := "res://features/M0-235/menu_kit/"
var main = preload("res://features/M0-235/menu_kit/MainMenu.tscn").instantiate()
var settings = preload("res://features/M0-235/menu_kit/SettingsMenu.tscn").instantiate()
var dialog = preload("res://features/M0-235/menu_kit/ConfirmDialog.tscn").instantiate()
var model := {
	"display":{"resolutions":[Vector2i(1280,720),Vector2i(1366,768),Vector2i(1920,1080)]},
	"graphics":{"effects":[{"id":"water","label":"Gợn nước","levels":{"low":false,"high":true}},
		{"id":"sun","label":"Nắng sớm"}]}}
var trial := {}
var last_action := &""

func _ready() -> void:
	add_child(main)
	settings.hide()
	add_child(settings)
	add_child(dialog)
	main.configure({"bindings":{"move":"↑↓","accept":"Enter"}})
	main.action_requested.connect(route)
	settings.cancelled.connect(close)
	settings.apply_requested.connect(commit)
	settings.preview_requested.connect(func(v): trial = v.duplicate(true))
	dialog.resolved.connect(func(ok): last_action = &"quit_confirmed" if ok else &"quit_cancelled")

func route(id: StringName) -> void:
	last_action = id
	if id == &"quit":
		dialog.ask("Thoát game?", "Thoát", main.buttons[5])
	elif id == &"settings":
		main.hide()
		settings.show()
		settings.configure(model)

func commit(delta: Dictionary) -> void:
	for section in delta:
		model[section].merge(delta[section].duplicate(true),true)
	close()

func close() -> void:
	trial.clear()
	settings.hide()
	main.show()
	main.buttons[4].grab_focus()
