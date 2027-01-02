class_name RouteDefinition
extends RefCounted
## One detour of a stage, from gamedata/stages/routes/: a way up, down or over instead of straight on.
## `high` and `low` are optional, `over` and `under` are the only way on and `rise` is a climb of the
## ground itself.

const KINDS: Array[String] = ["high", "low", "over", "under", "rise"]

var id: String
var kind: String
## Where it starts and how much of the route it takes.
var x: float
var width: float
## How high it climbs, or how deep the passage drops.
var height: float
## What waits on it: a health capsule id, "life" or "none".
var reward: String


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.choice("kind", KINDS), ColumnSpec.number("x", -1000.0),
		ColumnSpec.number("width", 6.0), ColumnSpec.number("height", 1.0), ColumnSpec.text("reward"),
	]


static func from_row(row: Dictionary) -> RouteDefinition:
	var definition := RouteDefinition.new()
	for key: String in ["id", "kind", "x", "width", "height", "reward"]:
		definition.set(key, row[key])
	return definition
