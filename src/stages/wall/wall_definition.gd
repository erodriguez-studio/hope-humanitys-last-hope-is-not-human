class_name WallDefinition
extends RefCounted
## A wall closing the back of an underground zone, from gamedata/stages/wall/.

var kind: String
var from_x: float
var to_x: float
## The height of the zone's floor, which the wall's bands are measured from.
var floor_y: float
var tile: Color
var base: Color
var accent: Color
## Height of its top edge where the zone is open above, or OPEN_NONE to reach the ceiling.
var top: float
## Where the guard rail of a shaft starts, or OPEN_NONE for its whole width.
var rail_from: float

const OPEN_NONE := -1000.0


## Whether it is a retaining wall of a shaft open to the sky rather than the back of a roofed zone.
func is_shaft() -> bool:
	return top > OPEN_NONE


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.text("kind"), ColumnSpec.number("from_x", -1000.0), ColumnSpec.number("to_x", -1000.0),
		ColumnSpec.number("floor_y", -1000.0), ColumnSpec.text("tile"), ColumnSpec.text("base"), ColumnSpec.text("accent"),
		ColumnSpec.number("top", OPEN_NONE), ColumnSpec.number("rail_from", OPEN_NONE),
	]


static func from_row(row: Dictionary) -> WallDefinition:
	var definition := WallDefinition.new()
	definition.kind = row["kind"]
	definition.from_x = row["from_x"]
	definition.to_x = row["to_x"]
	definition.floor_y = row["floor_y"]
	definition.tile = Color.html(row["tile"])
	definition.base = Color.html(row["base"])
	definition.accent = Color.html(row["accent"])
	definition.top = row["top"]
	definition.rail_from = row["rail_from"]
	return definition
