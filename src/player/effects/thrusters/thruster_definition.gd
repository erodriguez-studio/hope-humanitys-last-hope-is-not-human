class_name ThrusterDefinition
extends RefCounted
## Values read from thrusters.csv.

const NUMBERS: PackedStringArray = ["length", "radius", "flicker", "fade_time"]

var length: float
var radius: float
var flicker: float
var fade_time: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


static func from_row(row: Dictionary) -> ThrusterDefinition:
	var definition := ThrusterDefinition.new()
	for column in NUMBERS:
		definition.set(column, row[column])
	return definition
