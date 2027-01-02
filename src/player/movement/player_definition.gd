class_name PlayerDefinition
extends RefCounted
## Movement values read from player.csv.

const NUMBERS: PackedStringArray = [
	"run_speed", "jump_height", "time_to_apex", "fall_gravity_scale", "max_fall_speed", "dash_speed",
	"dash_duration", "wall_slide_speed", "wall_jump_push", "wall_jump_lock", "coyote_time", "jump_buffer",
	"dash_height",
]

var run_speed: float
var jump_height: float
var time_to_apex: float
var fall_gravity_scale: float
var max_fall_speed: float
var dash_speed: float
var dash_duration: float
var wall_slide_speed: float
var wall_jump_push: float
var wall_jump_lock: float
var coyote_time: float
var jump_buffer: float
## Her height to shots and beams while dashing.
var dash_height: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


static func from_row(row: Dictionary) -> PlayerDefinition:
	var definition := PlayerDefinition.new()
	for column in NUMBERS:
		definition.set(column, row[column])
	return definition


func gravity() -> float:
	return 2.0 * jump_height / (time_to_apex * time_to_apex)


func jump_velocity() -> float:
	return gravity() * time_to_apex
