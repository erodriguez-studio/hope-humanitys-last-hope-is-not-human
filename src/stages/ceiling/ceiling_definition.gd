class_name CeilingDefinition
extends RefCounted
## One underground zone's ceiling, from gamedata/stages/ceiling/.

## Ceilings at or past this X, up to the next zone, use this one.
var from_x: float
var kind: String
## The underside, the face seen from the side and the color of the zone's details.
var surface: Color
var face: Color
var accent: Color


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.number("from_x", -1000.0), ColumnSpec.text("kind"),
		ColumnSpec.text("surface"), ColumnSpec.text("face"), ColumnSpec.text("accent"),
	]


static func from_row(row: Dictionary) -> CeilingDefinition:
	var definition := CeilingDefinition.new()
	definition.from_x = row["from_x"]
	definition.kind = row["kind"]
	definition.surface = Color.html(row["surface"])
	definition.face = Color.html(row["face"])
	definition.accent = Color.html(row["accent"])
	return definition
