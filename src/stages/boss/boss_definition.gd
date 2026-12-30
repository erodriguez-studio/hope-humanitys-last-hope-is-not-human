class_name BossDefinition
extends RefCounted
## A stage's boss encounter, from gamedata/stages/boss/.

var name: String
## The gate that shuts behind Hope, where crossing starts the encounter and where she stops.
var door_x: float
var trigger_x: float
var stop_x: float
## Where the camera holds during the fight, and where the boss lands.
var camera_x: float
var camera_distance: float
var boss_x: float
## The far wall of the arena.
var arena_right: float
var door_time: float
var warning_time: float
## Playback level of the alarm, in decibels.
var warning_volume_db: float
var drop_time: float
var fill_time: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = [ColumnSpec.text("name")]
	for key: String in ["door_x", "trigger_x", "stop_x", "camera_x", "camera_distance", "boss_x", "arena_right", "door_time", "warning_time", "drop_time", "fill_time"]:
		columns.append(ColumnSpec.number(key, 0.05))
	columns.append(ColumnSpec.number("warning_volume_db", -80.0))
	return columns


static func from_row(row: Dictionary) -> BossDefinition:
	var definition := BossDefinition.new()
	for key: String in row:
		definition.set(key, row[key])
	return definition
