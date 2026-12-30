class_name ChipDefinition
extends RefCounted
## One Upgrade Chip, from gamedata/player/chips/chips.csv.

var id: String
var name: String
var description: String
var icon_path: String
var color: Color


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.text("name"), ColumnSpec.text("description"), ColumnSpec.path("icon_path"), ColumnSpec.text("color")]


static func from_row(row: Dictionary) -> ChipDefinition:
	var definition := ChipDefinition.new()
	definition.id = row["id"]
	definition.name = row["name"]
	definition.description = row["description"]
	definition.icon_path = row["icon_path"]
	definition.color = Color(row["color"] as String)
	return definition
