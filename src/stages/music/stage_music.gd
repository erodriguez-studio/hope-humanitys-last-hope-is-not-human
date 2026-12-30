class_name StageMusic
extends AudioStreamPlayer
## A looping background track; it stops when its parent is left. Tracks change by fading one out
## while the next one fades in.


static func start(parent: Node, track: AudioStreamOggVorbis, level_db: float, fade_in := 0.0) -> StageMusic:
	var music := StageMusic.new()
	track.loop = true
	music.stream = track
	music.volume_db = level_db
	parent.add_child(music)
	if fade_in > 0.0:
		music.volume_linear = 0.0
		music.create_tween().tween_property(music, "volume_linear", db_to_linear(level_db), fade_in)
	music.play()
	return music


## Fades to silence and frees the track.
func fade_out(time: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "volume_linear", 0.0, time)
	tween.tween_callback(queue_free)
