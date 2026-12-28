extends Node

const AGGRESSIVE_MUSIC_DIR := "res://assets/music/aggressive/mp3"
const AUDIO_EXTENSIONS := ["mp3", "wav", "ogg"]

var music_player: AudioStreamPlayer
var is_act3_playing: bool = false
var paused_position: float = 0.0


func _ready() -> void:
	# This autoload must keep processing even when the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS

	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"

	# Keep the music system alive during pause.
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS

	# Music is ALWAYS played at normal speed.
	music_player.pitch_scale = 1.0

	add_child(music_player)

	music_player.finished.connect(_on_music_finished)


func start_act3_music() -> void:
	# Don't restart music if Act 3 is already playing.
	if is_act3_playing and music_player.playing:
		return

	var song_paths: Array[String] = []

	var dir := DirAccess.open(AGGRESSIVE_MUSIC_DIR)

	if dir == null:
		push_error("[BGM] Could not open directory: %s" % AGGRESSIVE_MUSIC_DIR)
		return

	dir.list_dir_begin()

	var file_name := dir.get_next()

	while file_name != "":
		if not dir.current_is_dir():

			var clean_name := file_name.trim_suffix(".remap").trim_suffix(".import")
			var ext := clean_name.get_extension().to_lower()

			if AUDIO_EXTENSIONS.has(ext):
				var path := "%s/%s" % [AGGRESSIVE_MUSIC_DIR, clean_name]

				if not song_paths.has(path):
					song_paths.append(path)

		file_name = dir.get_next()

	dir.list_dir_end()

	if song_paths.is_empty():
		push_warning(
			"[BGM] No MP3 or WAV tracks found in: %s"
			% AGGRESSIVE_MUSIC_DIR
		)
		return

	# Pick a random song.
	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var selected_path := song_paths[
		rng.randi_range(0, song_paths.size() - 1)
	]

	var stream := load(selected_path) as AudioStream

	if stream == null:
		push_error("[BGM] Could not load music: %s" % selected_path)
		return

	# Stop whatever was playing before.
	music_player.stop()

	# IMPORTANT:
	# Never tie this to Engine.time_scale.
	music_player.pitch_scale = 1.0

	music_player.stream = stream
	music_player.play()

	is_act3_playing = true


func _on_music_finished() -> void:
	if not is_act3_playing:
		return

	# Loop the currently selected song.
	music_player.play()


func pause_music() -> void:
	if not is_act3_playing:
		return

	if not music_player.playing:
		return

	paused_position = music_player.get_playback_position()
	music_player.stop()


func resume_music() -> void:
	if not is_act3_playing:
		return

	music_player.pitch_scale = 1.0
	music_player.play()

	# Restore approximately where the song was.
	if paused_position > 0.0:
		music_player.seek(paused_position)

	paused_position = 0.0


func stop_music() -> void:
	is_act3_playing = false
	paused_position = 0.0

	if music_player:
		music_player.stop()
		music_player.stream = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_music()

	elif what == NOTIFICATION_PREDELETE:
		stop_music()
