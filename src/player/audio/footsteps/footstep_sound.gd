class_name FootstepSound
extends Node
## Hope's footsteps: two takes that alternate with each foot, each with a slightly different pitch.

const TAKES: Array[AudioStream] = [preload("step_1.wav"), preload("step_2.wav")]

var _players: Array[AudioStreamPlayer] = []
var _foot := 0


func _ready() -> void:
	for take in TAKES:
		var player := AudioStreamPlayer.new()
		player.stream = take
		player.volume_db = ConfigService.footsteps.volume_db
		add_child(player)
		_players.append(player)


func step() -> void:
	_foot = 1 - _foot
	var variation := ConfigService.footsteps.pitch_variation
	_players[_foot].pitch_scale = 1.0 + randf_range(-variation, variation)
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_players[_foot].play()
