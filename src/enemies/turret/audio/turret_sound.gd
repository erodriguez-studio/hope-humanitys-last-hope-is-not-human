class_name TurretSound
extends Node
## The turret's aiming servo, the motor that swings its head, its shots and its scrap scattering.

const STREAMS := {
	"aim": preload("aim.wav"),
	"turn": preload("turn.wav"),
	"shot": preload("shot.wav"),
	"scrap": preload("scrap.wav"),
}

var _players := {}


func _ready() -> void:
	for id in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = STREAMS[id]
		player.volume_db = ConfigService.turret_sound_db.get(id, 0.0)
		# The rounds of a burst overlap instead of cutting each other off.
		player.max_polyphony = 3
		add_child(player)
		_players[id] = player
	var loop := STREAMS["turn"].duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_players["turn"].stream = loop


func play(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_players[id].play()


func stop(id: String) -> void:
	_players[id].stop()


## The motor runs while the head swings and stops with it.
func turning(on: bool) -> void:
	if not on:
		_players["turn"].stop()
	elif not _players["turn"].playing:
		play("turn")
