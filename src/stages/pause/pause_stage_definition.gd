class_name PauseStageDefinition
extends RefCounted
## What the pause menu tells about a stage, from gamedata/stages/pause/.

const KEYS: Array[String] = ["code", "name", "location", "briefing", "objective", "threat"]

var code: String
var name: String
var location: String
var briefing: String
var objective: String
var threat: String


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for key in KEYS:
		columns.append(ColumnSpec.text(key))
	return columns


static func from_row(row: Dictionary) -> PauseStageDefinition:
	var definition := PauseStageDefinition.new()
	for key in KEYS:
		definition.set(key, row[key])
	return definition
