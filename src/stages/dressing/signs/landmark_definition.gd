class_name LandmarkDefinition
extends RefCounted
## One thing that tells the story of a place, from gamedata/stages/dressing/landmarks/.

const KINDS: Array[String] = ["board", "screen", "banner", "spray"]

var id: String
var kind: String
var x: float
var title: String
var line: String


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.choice("kind", KINDS), ColumnSpec.number("x", -1000.0),
		ColumnSpec.text("title"), ColumnSpec.text("line"),
	]


static func from_row(row: Dictionary) -> LandmarkDefinition:
	var definition := LandmarkDefinition.new()
	for key: String in ["id", "kind", "x", "title", "line"]:
		definition.set(key, row[key])
	return definition
