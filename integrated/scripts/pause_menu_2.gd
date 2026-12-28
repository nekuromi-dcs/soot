extends CanvasLayer

@onready var container: Control = $Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Hide menu overlay on startup
	container.visible = false

	# Connect UI buttons
	$Control/VBoxContainer/Resume.pressed.connect(unpause)
	$Control/VBoxContainer/Restart.pressed.connect(_on_restart_pressed)
	$Control/VBoxContainer/Quit.pressed.connect(_on_quit_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return

	# Disable pause menu on the final level
	if get_tree().current_scene.scene_file_path == "res://scenes/end.tscn":
		return

	# Don't interfere with the death menu
	if get_tree().get_first_node_in_group("death_menu") != null:
		return

	if get_tree().paused:
		unpause()
	else:
		pause()


func pause() -> void:
	Engine.time_scale = 1.0
	get_tree().paused = true
	container.visible = true
	ExternalBgm.pause_music()


func unpause() -> void:
	get_tree().paused = false
	container.visible = false
	ExternalBgm.resume_music()


func _on_restart_pressed() -> void:
	unpause()

	if get_node_or_null("/root/GameManager") != null:
		GameManager.restart_current_level()
	else:
		get_tree().reload_current_scene()


func _on_quit_pressed() -> void:
	unpause()
	get_tree().quit()
