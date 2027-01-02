class_name IntroDefinition
extends RefCounted
## Timing of a stage's opening, from gamedata/stages/intro/.

## World Z Hope waits at, behind the shut door.
var start_depth: float
var wait_time: float
var door_time: float
var walk_speed: float
var turn_time: float
var title_time: float
## How long the card shows before READY on a stage without a door.
var card_time: float
var ready_time: float
var blink_rate: float


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.number("start_depth", -1000.0), ColumnSpec.number("wait_time"), ColumnSpec.number("door_time", 0.01),
		ColumnSpec.number("walk_speed", 0.1), ColumnSpec.number("turn_time", 0.01), ColumnSpec.number("title_time"),
		ColumnSpec.number("card_time"),
		ColumnSpec.number("ready_time"), ColumnSpec.number("blink_rate", 0.1),
	]


static func from_row(row: Dictionary) -> IntroDefinition:
	var definition := IntroDefinition.new()
	definition.start_depth = row["start_depth"]
	definition.wait_time = row["wait_time"]
	definition.door_time = row["door_time"]
	definition.walk_speed = row["walk_speed"]
	definition.turn_time = row["turn_time"]
	definition.title_time = row["title_time"]
	definition.card_time = row["card_time"]
	definition.ready_time = row["ready_time"]
	definition.blink_rate = row["blink_rate"]
	return definition
