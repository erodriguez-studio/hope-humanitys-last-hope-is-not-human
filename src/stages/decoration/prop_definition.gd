class_name PropDefinition
extends RefCounted
## One decoration of a stage, from gamedata/stages/decoration/.

var id: String
var kind: String
## X and the Y where it stands.
var position: Vector3
var width: float
var height: float


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.text("kind"), ColumnSpec.number("x", -1000.0), ColumnSpec.number("y", -1000.0),
		ColumnSpec.number("z", -1000.0), ColumnSpec.number("width", 0.1), ColumnSpec.number("height", 0.1),
	]


static func from_row(row: Dictionary) -> PropDefinition:
	var definition := PropDefinition.new()
	definition.id = row["id"]
	definition.kind = row["kind"]
	definition.position = Vector3(row["x"], row["y"], row["z"])
	definition.width = row["width"]
	definition.height = row["height"]
	return definition
