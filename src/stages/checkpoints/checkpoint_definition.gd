class_name CheckpointDefinition
extends RefCounted
## One place of a stage where Hope can reappear, from gamedata/stages/checkpoints/.

var zone: String
var name: String
var position: Vector3


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.text("zone"), ColumnSpec.text("name"),
		ColumnSpec.number("x", -1000.0), ColumnSpec.number("y", -1000.0),
	]


static func from_row(row: Dictionary) -> CheckpointDefinition:
	var definition := CheckpointDefinition.new()
	definition.zone = row["zone"]
	definition.name = row["name"]
	definition.position = Vector3(row["x"], row["y"], 0.0)
	return definition
