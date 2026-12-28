extends AudioStreamPlayer2D

@onready var dissonant_twin = $DissonantTwin

func _ready():
	# Instead of relying entirely on the signal, we will check safely
	dissonant_twin.finished.connect(_on_music_finished_signal)
	play_with_glitch_twin()

func play_with_glitch_twin():
	play_corrupted_intro()
	
	dissonant_twin.pitch_scale = 0.73  
	dissonant_twin.volume_db = -6.0    
	
	await get_tree().create_timer(0.08).timeout
	dissonant_twin.play()

func play_corrupted_intro():
	pitch_scale = 1.1 
	play()
	
	var tween = create_tween()
	tween.tween_property(self, "pitch_scale", 0.3, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(0.15)
	tween.tween_property(self, "pitch_scale", 0.88, 0.4).set_trans(Tween.TRANS_LINEAR)

func _on_music_finished_signal():
	# Small delay to ensure Godot hasn't just stuttered
	await get_tree().create_timer(0.5).timeout
	
	# Only quit if the twin has genuinely stopped producing sound
	if not dissonant_twin.playing:
		get_tree().quit()
