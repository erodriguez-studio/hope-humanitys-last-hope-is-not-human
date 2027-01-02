class_name MissionDefinition
extends RefCounted
## One mission of the stage select, from gamedata/menus/mission_select/missions.csv.

## Scene of a mission whose stage is not built yet.
const NOT_BUILT := "-"

var id: String
var code: String
var name: String
var phase: String
var objective: String
var art_path: String
var color: Color
var scene: String
## Its place on the hologram map, 0 to 1 on each axis.
var map_position: Vector2


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.text("code"), ColumnSpec.text("name"), ColumnSpec.text("phase"),
		ColumnSpec.text("objective"), ColumnSpec.path("art_path"), ColumnSpec.text("color"), ColumnSpec.text("scene"),
		ColumnSpec.number("map_x"), ColumnSpec.number("map_y")]


static func from_row(row: Dictionary) -> MissionDefinition:
	var definition := MissionDefinition.new()
	definition.id = row["id"]
	definition.code = row["code"]
	definition.name = row["name"]
	definition.phase = row["phase"]
	definition.objective = row["objective"]
	definition.art_path = row["art_path"]
	definition.color = Color(row["color"] as String)
	definition.scene = row["scene"]
	definition.map_position = Vector2(row["map_x"], row["map_y"])
	return definition


func built() -> bool:
	return scene != NOT_BUILT
