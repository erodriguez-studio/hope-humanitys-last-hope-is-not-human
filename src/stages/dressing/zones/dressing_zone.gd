class_name DressingZone
extends RefCounted
## How one stretch of a stage is dressed, from gamedata/stages/dressing/.

const SETTINGS: Array[String] = ["outdoor", "indoor"]
const WALLS: Array[String] = ["none", "panels", "brick", "metal", "tile", "racks", "concrete"]
const AIRS: Array[String] = ["none", "dust", "ash", "embers", "mist", "motes", "leaves"]

var id: String
var from_x: float
var to_x: float
## Which set of props it takes: a folder of src/stages/decoration/.
var theme: String
var setting: String
## The manner of a wall across the route.
var barrier: String
## Pattern of the back wall of an indoor zone.
var wall: String
var base: Color
var trim: Color
var accent: Color
## Color of its lamps.
var light: Color
var ambient: Color
## Strength of the sun on its floor.
var sun: float
var air: String
## What the board over its doorway or its entrance says.
var title: String


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.number("from_x", -1000.0), ColumnSpec.number("to_x", -1000.0),
		ColumnSpec.text("theme"), ColumnSpec.choice("setting", SETTINGS), ColumnSpec.choice("barrier", Blockade.STYLES),
		ColumnSpec.choice("wall", WALLS), ColumnSpec.text("base"), ColumnSpec.text("trim"), ColumnSpec.text("accent"),
		ColumnSpec.text("light"), ColumnSpec.text("ambient"), ColumnSpec.number("sun"), ColumnSpec.choice("air", AIRS),
		ColumnSpec.text("title"),
	]


static func from_row(row: Dictionary) -> DressingZone:
	var zone := DressingZone.new()
	for key: String in ["id", "from_x", "to_x", "theme", "setting", "barrier", "wall", "sun", "air", "title"]:
		zone.set(key, row[key])
	for key: String in ["base", "trim", "accent", "light", "ambient"]:
		zone.set(key, Color.html(row[key]))
	return zone


func indoor() -> bool:
	return setting == "indoor"


## The zone holding `x`; `zones` are in stage order.
static func at(zones: Array[DressingZone], x: float) -> DressingZone:
	var result := zones[0]
	for zone in zones:
		if x >= zone.from_x:
			result = zone
	return result
