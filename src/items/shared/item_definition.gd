class_name ItemDefinition
extends RefCounted
## How every item floats and is collected, from gamedata/items/shared/items.csv.

const KEYS: PackedStringArray = ["hover_height", "bob_height", "bob_time", "spin_time", "pickup_radius", "collect_time"]

## From the ground to the middle of the item.
var hover_height: float
var bob_height: float
var bob_time: float
## Seconds per turn.
var spin_time: float
var pickup_radius: float
var collect_time: float


static func schema() -> Array[ColumnSpec]:
	var result: Array[ColumnSpec] = []
	for key in KEYS:
		result.append(ColumnSpec.number(key, 0.01))
	return result


static func from_row(row: Dictionary) -> ItemDefinition:
	var result := ItemDefinition.new()
	for key in KEYS:
		result.set(key, row[key])
	return result
