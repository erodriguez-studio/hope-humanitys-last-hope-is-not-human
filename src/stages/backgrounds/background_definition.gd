class_name BackgroundDefinition
extends RefCounted
## One zone's backdrop, from gamedata/stages/backgrounds/.

## Where the zone starts: a hard edge at this X, with no fade.
var from_x: float
## Depth of that edge, so it stays behind the scenery that frames it.
var edge_z: float
var file: String


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.number("from_x", -1000.0), ColumnSpec.number("edge_z", -100.0), ColumnSpec.text("file")]


static func from_row(row: Dictionary) -> BackgroundDefinition:
	var definition := BackgroundDefinition.new()
	definition.from_x = row["from_x"]
	definition.edge_z = row["edge_z"]
	definition.file = row["file"]
	return definition
