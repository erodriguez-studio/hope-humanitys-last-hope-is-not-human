class_name FloorDefinition
extends RefCounted
## One zone's floor, from gamedata/stages/floor/.

## Blocks whose left edge is at or past this X, up to the next zone, use this floor.
var from_x: float
var kind: String
## The walking surface, the face seen from the side and the color of the zone's details.
var surface: Color
var face: Color
var accent: Color
## The ground is drawn at least this deep, whatever its collision, so no underside ever shows.
var depth: float
## Whether this stage has drops long enough to look down a tall face.
var cliffs := false


## The same colors on another kind of floor.
func as_kind(other: String) -> FloorDefinition:
	var definition := FloorDefinition.new()
	definition.from_x = from_x
	definition.kind = other
	definition.surface = surface
	definition.face = face
	definition.accent = accent
	definition.depth = depth
	definition.cliffs = cliffs
	return definition


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.number("from_x", -1000.0), ColumnSpec.text("kind"),
		ColumnSpec.text("surface"), ColumnSpec.text("face"), ColumnSpec.text("accent"),
		ColumnSpec.number("depth"),
	]


static func from_row(row: Dictionary) -> FloorDefinition:
	var definition := FloorDefinition.new()
	definition.from_x = row["from_x"]
	definition.kind = row["kind"]
	definition.surface = Color.html(row["surface"])
	definition.face = Color.html(row["face"])
	definition.accent = Color.html(row["accent"])
	definition.depth = row["depth"]
	return definition
