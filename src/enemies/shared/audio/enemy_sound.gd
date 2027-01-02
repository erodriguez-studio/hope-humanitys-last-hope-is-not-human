class_name EnemySound
extends Node
## Plays one enemy's effects: `streams` by id, at the volumes of its audio.csv. The ids in `loops`
## repeat until stopped; `voices` of one effect can overlap.

## A loop followed by distance is full up to this far from the middle of the view and gone past the second.
const NEAR := 5.0
const FAR := 11.0

var _players := {}
var _levels: Dictionary


func _init(streams: Dictionary, levels: Dictionary, loops: Array = [], voices: int = 2) -> void:
	_levels = levels
	for id: String in streams:
		var player := AudioStreamPlayer.new()
		player.stream = _looped(streams[id]) if id in loops else streams[id]
		player.volume_db = levels.get(id, 0.0)
		player.max_polyphony = voices
		add_child(player)
		_players[id] = player


## The volumes in the table at `path`, by sound.
static func volumes(path: String) -> Dictionary:
	var errors: PackedStringArray = []
	var schema: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("volume_db", -80.0)]
	var result := {}
	for row in CsvTableLoader.load_table(path, schema, errors):
		result[row["id"]] = row["volume_db"]
	for message in errors:
		push_error("Configuration error: " + message)
	return result


func play(id: String) -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy" and is_inside_tree():
		_players[id].play()


## Plays one effect through a bus of its own, for what is laid over it there.
func send(id: String, bus: StringName) -> void:
	_players[id].bus = bus


func stop(id: String) -> void:
	_players[id].stop()


## Keeps a loop going at `share` of its volume, 0 to 1; at 0 it stops.
func hold(id: String, share: float) -> void:
	var player: AudioStreamPlayer = _players[id]
	if share <= 0.0:
		player.stop()
		return
	player.volume_db = _levels.get(id, 0.0) + linear_to_db(share)
	if not player.playing:
		play(id)


## Winds a loop up: `speed` times faster, and so higher, and `gain_db` louder than `hold` or `follow`
## just set it.
func rev(id: String, speed: float, gain_db: float = 0.0) -> void:
	var player: AudioStreamPlayer = _players[id]
	player.pitch_scale = speed
	if player.playing:
		player.volume_db += gain_db


## A loop coming from `x`, quieter the further it is from the camera.
func follow(id: String, x: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var away := 0.0 if camera == null else absf(x - camera.global_position.x)
	hold(id, clampf(inverse_lerp(FAR, NEAR, away), 0.0, 1.0))


func _looped(stream: AudioStreamWAV) -> AudioStreamWAV:
	var loop := stream.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = int(loop.get_length() * loop.mix_rate)
	return loop
