class_name CameraDefinition
extends RefCounted
## Framing of the side-view camera, from gamedata/stages/camera/camera.csv.

var distance: float
var fov: float
var height_offset: float
var look_ahead: float
var follow_rate: float


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.number("distance", 1.0), ColumnSpec.number("fov", 1.0),
		ColumnSpec.number("height_offset"), ColumnSpec.number("look_ahead"), ColumnSpec.number("follow_rate", 0.1),
	]


static func from_row(row: Dictionary) -> CameraDefinition:
	var definition := CameraDefinition.new()
	for key in ["distance", "fov", "height_offset", "look_ahead", "follow_rate"]:
		definition.set(key, row[key])
	return definition
