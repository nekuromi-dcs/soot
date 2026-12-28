extends CharacterBody2D

const GRAVITY = 1500.0
const JUMP_VELOCITY = -400.0

@onready var sprite = $AnimatedSprite2D

@export var max_health: int = 3
var health: int = 3
var taking_damage: bool = false


func _ready() -> void:
	TimeManager.set_slow_motion_enabled(false)

	add_to_group("player")

	health = max_health


func _physics_process(delta):
	if get_tree().paused:
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		sprite.play("run")

	# Handle Jump
	if (Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
		velocity.y = JUMP_VELOCITY
		sprite.play("jump")

	move_and_slide()


func take_damage(amount: int = 1) -> void:
	# Prevent multiple hits from creating multiple death menus
	if taking_damage:
		return

	taking_damage = true

	# Pause the actual gameplay
	get_tree().paused = true

	# Damage flash
	sprite.modulate = Color(2.0, 0.4, 0.4)

	var is_game_over: bool = GameManager.lose_health(amount)

	# Screen shake
	var camera = get_viewport().get_camera_2d()

	if camera:
		shake_camera(camera)

	# Damage overlay
	var damage_overlay = get_tree().get_first_node_in_group("damage_overlay") as ColorRect

	if damage_overlay:
		damage_overlay.visible = true

	# Keep the damage flash visible briefly while paused.
	await get_tree().create_timer(0.4, true, false, true).timeout

	sprite.modulate = Color.WHITE

	# Only show the retry menu if the player still has health.
	if not is_game_over:
		create_hit_menu()


func shake_camera(camera: Camera2D) -> void:
	var original_offset = camera.offset

	var tween = create_tween()

	# Make the tween continue while the game is paused.
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	for i in range(6):
		tween.tween_callback(func():
			camera.offset = original_offset + Vector2(
				randf_range(-8.0, 8.0),
				randf_range(-8.0, 8.0)
			)
		)

		tween.tween_interval(0.05)

	tween.tween_callback(func():
		camera.offset = original_offset
	)


func create_hit_menu() -> void:
	var canvas = CanvasLayer.new()

	# Mark this as the death menu so the normal
	# pause menu knows not to interfere with it.
	canvas.add_to_group("death_menu")

	# Menu must remain interactive while paused.
	canvas.process_mode = Node.PROCESS_MODE_ALWAYS

	# Background
	var bg = ColorRect.new()

	bg.color = Color(0.15, 0.15, 0.15, 0.7)

	bg.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	bg.process_mode = Node.PROCESS_MODE_ALWAYS

	canvas.add_child(bg)


	# Menu container
	var vbox = VBoxContainer.new()

	vbox.position = Vector2(115, 60)
	vbox.size = Vector2(90, 60)

	vbox.alignment = BoxContainer.ALIGNMENT_CENTER

	vbox.add_theme_constant_override(
		"separation",
		4
	)

	vbox.process_mode = Node.PROCESS_MODE_ALWAYS

	canvas.add_child(vbox)


	# Try Again button
	var retry_btn = Button.new()

	retry_btn.text = "Try Again?"
	retry_btn.custom_minimum_size = Vector2(90, 24)

	retry_btn.process_mode = Node.PROCESS_MODE_ALWAYS

	retry_btn.pressed.connect(func():
		get_tree().paused = false

		canvas.queue_free()

		get_tree().reload_current_scene()
	)

	vbox.add_child(retry_btn)


	# Quit button
	var quit_btn = Button.new()

	quit_btn.text = "Quit (DO NOT)"
	quit_btn.custom_minimum_size = Vector2(90, 24)

	quit_btn.process_mode = Node.PROCESS_MODE_ALWAYS

	quit_btn.pressed.connect(func():
		get_tree().paused = false

		canvas.queue_free()

		get_tree().change_scene_to_file(
			"res://scenes/VoidEnding.tscn"
		)
	)

	vbox.add_child(quit_btn)


	# Add menu directly to root so it survives
	# while the current gameplay scene is paused.
	get_tree().root.add_child(canvas)
