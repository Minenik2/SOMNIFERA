extends AudioStreamPlayer

# random song playing system
@export var music_player: AudioStreamPlayer
@export var songs: Array[AudioStream] = []
@onready var menu_hit: AudioStreamPlayer = $menuHit

func _ready() -> void:
	if !songs.is_empty():
		play_random_song()

func play_random_song():
	var random_index = randi() % songs.size()
	music_player.stream = songs[random_index]
	music_player.play()
	music_player.connect("finished", Callable(self, "_on_music_finished"))

func _on_music_finished():
	music_player.disconnect("finished", Callable(self, "_on_music_finished"))
	play_random_song()

func stop_music():
	music_player.stop()
	music_player.disconnect("finished", Callable(self, "_on_music_finished"))
	
func _on_music_intro_finished() -> void:
	$musicIntro.play()

func playHit():
	if !menu_hit.playing:
		$menuHit.play()
