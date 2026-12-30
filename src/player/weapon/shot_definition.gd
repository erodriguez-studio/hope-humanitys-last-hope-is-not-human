class_name ShotDefinition
extends RefCounted
## One row of shots.csv: the plain shot (level 0) or a charge level.

const NUMBERS: PackedStringArray = ["charge_time", "damage", "speed", "radius"]

var id: String
var level: int
var charge_time: float
## Multiplier over the normal shot.
var damage: float
var speed: float
var radius: float
var color: Color
## Shots of this level that can fly at once; 0 means no limit.
var max_alive: int


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.integer("level")]
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column))
	columns.append(ColumnSpec.text("color"))
	columns.append(ColumnSpec.integer("max_alive"))
	return columns


static func from_row(row: Dictionary) -> ShotDefinition:
	var definition := ShotDefinition.new()
	definition.id = row["id"]
	definition.level = row["level"]
	definition.max_alive = row["max_alive"]
	for column in NUMBERS:
		definition.set(column, row[column])
	definition.color = Color.html(row["color"])
	return definition
