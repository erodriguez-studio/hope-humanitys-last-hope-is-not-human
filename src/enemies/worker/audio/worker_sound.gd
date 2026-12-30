class_name WorkerSound
extends Node
## The worker's footsteps, punch warning, punch and breaking apart.

const STREAMS := {
	"step": preload("step.wav"),
	"windup": preload("windup.wav"),
	"punch": preload("punch.wav"),
	"death": preload("death.wav"),
}

var _players := {}


func _ready() -> void:
	for id in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = STREAMS[id]
		player.volume_db = ConfigService.worker_sound_db.get(id, 0.0)
		add_child(player)
		_players[id] = player


func play(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_players[id].play()


## Cuts off a warning whose punch will not come.
func stop(id: String) -> void:
	_players[id].stop()
