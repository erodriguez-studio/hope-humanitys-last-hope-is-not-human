class_name BossDefinition
extends RefCounted
## A stage's boss encounter, from gamedata/bosses/shared/encounter/.

var name: String
## Which boss comes, as in BossCatalog.
var unit: String
## The gate that shuts behind Hope, where crossing starts the encounter and where she stops.
var door_x: float
var trigger_x: float
var stop_x: float
## Where the boss lands.
var boss_x: float
## The far wall of the arena.
var arena_right: float
var door_time: float
var warning_time: float
## Playback level of the alarm, in decibels.
var warning_volume_db: float
var drop_time: float
var fill_time: float
## Whether it is already there as the gate shuts, asleep, and wakes up after the warning. Not in the file.
var asleep := false


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = [ColumnSpec.text("name"), ColumnSpec.text("unit")]
	for key: String in ["door_x", "trigger_x", "stop_x", "boss_x", "arena_right", "door_time", "warning_time", "drop_time", "fill_time"]:
		columns.append(ColumnSpec.number(key, 0.05))
	columns.append(ColumnSpec.number("warning_volume_db", -80.0))
	return columns


static func from_row(row: Dictionary) -> BossDefinition:
	var definition := BossDefinition.new()
	for key: String in row:
		definition.set(key, row[key])
	return definition
