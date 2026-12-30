class_name AtmosphereDefinition
extends RefCounted
## Dirt in a stage's air, from gamedata/stages/atmosphere/.

const NUMBERS: PackedStringArray = ["air_amount", "air_size", "air_opacity", "wind_speed"]

var air_amount: float
var air_size: float
var air_opacity: float
var wind_speed: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


static func from_row(row: Dictionary) -> AtmosphereDefinition:
	var definition := AtmosphereDefinition.new()
	for column in NUMBERS:
		definition.set(column, row[column])
	return definition
