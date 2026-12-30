class_name ShotSound
extends Node
## The plasma discharge of each shot level, played as the shot leaves the cannon, and the impact of a
## shot on an enemy.

## By shot id.
const STREAMS := {
	"normal": preload("normal.wav"),
	"partial": preload("partial.wav"),
	"full": preload("full.wav"),
}
const IMPACT := preload("impact.wav")

var _players := {}


func _ready() -> void:
	for id in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = STREAMS[id]
		player.volume_db = ConfigService.shot_sound_db.get(id, 0.0)
		# Quick taps overlap instead of cutting each other off.
		player.max_polyphony = 3
		add_child(player)
		_players[id] = player


func fire(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if _players.has(id) and AudioServer.get_driver_name() != "Dummy":
		_players[id].play()


## Plays on its own node, since the shot is gone as soon as it lands.
static func impact(parent: Node) -> void:
	if AudioServer.get_driver_name() == "Dummy":
		return
	var player := AudioStreamPlayer.new()
	player.stream = IMPACT
	player.volume_db = ConfigService.shot_sound_db.get("impact", 0.0)
	player.finished.connect(player.queue_free)
	parent.add_child(player)
	player.play()
