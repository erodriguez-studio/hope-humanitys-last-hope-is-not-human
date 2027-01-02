class_name LandcrusherSound
extends Node
## LANDCRUSHER's steps, the warnings and hits of its claw, its charge and its leap.

const STREAMS := {
	"step": preload("step.wav"),
	"claw_windup": preload("claw_windup.wav"),
	"claw_shoot": preload("claw_shoot.wav"),
	"claw_grab": preload("claw_grab.wav"),
	"charge_windup": preload("charge_windup.wav"),
	"charge_loop": preload("charge_loop.wav"),
	"impact": preload("impact.wav"),
	"jump": preload("jump.wav"),
	"land": preload("land.wav"),
}

var _players := {}


func _ready() -> void:
	for id in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = STREAMS[id]
		player.volume_db = ConfigService.landcrusher_sound_db.get(id, 0.0)
		add_child(player)
		_players[id] = player
	var loop := STREAMS["charge_loop"].duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_players["charge_loop"].stream = loop


func play(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_players[id].play()


func stop(id: String) -> void:
	_players[id].stop()
