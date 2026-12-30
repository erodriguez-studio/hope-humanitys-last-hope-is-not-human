class_name WatcherSound
extends Node
## The watcher's rotor hum, laser charge, laser and shutting down.

const STREAMS := {
	"fly": preload("fly.wav"),
	"charge": preload("charge.wav"),
	"laser": preload("laser.wav"),
	"deactivate": preload("deactivate.wav"),
}
## The hum is full up to this far from the middle of the view and gone past the second.
const NEAR := 5.0
const FAR := 11.0

var _players := {}


func _ready() -> void:
	for id in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = STREAMS[id]
		player.volume_db = ConfigService.watcher_sound_db.get(id, 0.0)
		add_child(player)
		_players[id] = player
	var loop := STREAMS["fly"].duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_players["fly"].stream = loop


func play(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_players[id].play()


func stop(id: String) -> void:
	_players[id].stop()


## Keeps the hum going for a watcher at `x`, quieter the further it is from the camera.
func hover(x: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var away := FAR if camera == null else absf(x - camera.global_position.x)
	var level := clampf(inverse_lerp(FAR, NEAR, away), 0.0, 1.0)
	var player: AudioStreamPlayer = _players["fly"]
	if level <= 0.0:
		player.stop()
		return
	player.volume_db = ConfigService.watcher_sound_db.get("fly", 0.0) + linear_to_db(level)
	if not player.playing:
		play("fly")
