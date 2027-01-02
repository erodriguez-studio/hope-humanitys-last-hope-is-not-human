class_name ChorusFinalSound
extends Node
## Its arrival, its steps, the warnings and hits of its attacks and its end. Volumes in
## gamedata/bosses/chorus_final/audio.csv.

const VOLUMES := "res://gamedata/bosses/chorus_final/audio.csv"
const STREAMS := {
	"appear": preload("appear.wav"),
	"step": preload("step.wav"),
	"slash": preload("slash.wav"),
	"lunge": preload("lunge.wav"),
	"wave": preload("wave.wav"),
	"orb_charge": preload("orb_charge.wav"),
	"orb_beam": preload("orb_beam.wav"),
	"buster_charge": preload("buster_charge.wav"),
	"buster_shot": preload("buster_shot.wav"),
	"cannon_charge": preload("cannon_charge.wav"),
	"cannon_loop": preload("cannon_loop.wav"),
	"vanish": preload("vanish.wav"),
	"thrust": preload("thrust.wav"),
	"death": preload("death.wav"),
}

var _players := {}


func _ready() -> void:
	var levels := _levels()
	for id: String in STREAMS:
		var player := AudioStreamPlayer.new()
		player.stream = STREAMS[id]
		player.volume_db = levels.get(id, 0.0)
		player.max_polyphony = 3
		add_child(player)
		_players[id] = player
	var loop := STREAMS["cannon_loop"].duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	_players["cannon_loop"].stream = loop
	_players["cannon_loop"].max_polyphony = 1


func play(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_players[id].play()


func stop(id: String) -> void:
	_players[id].stop()


func _levels() -> Dictionary:
	var errors: PackedStringArray = []
	var schema: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("volume_db", -80.0)]
	var levels := {}
	for row in CsvTableLoader.load_table(VOLUMES, schema, errors):
		levels[row["id"]] = row["volume_db"]
	for message in errors:
		push_error("Configuration error: " + message)
	return levels
