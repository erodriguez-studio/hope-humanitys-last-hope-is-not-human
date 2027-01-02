class_name VictoryDefinition
extends RefCounted
## Values read from gamedata/player/victory/victory.csv.

const NUMBERS: PackedStringArray = ["flare_at", "flare_height", "flare_time"]

## Seconds into the celebration at which the salute leaves the cannon.
var flare_at: float
## How far above the muzzle it bursts, and how long it takes to get there.
var flare_height: float
var flare_time: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


static func from_row(row: Dictionary) -> VictoryDefinition:
	var definition := VictoryDefinition.new()
	for column in NUMBERS:
		definition.set(column, row[column])
	return definition
