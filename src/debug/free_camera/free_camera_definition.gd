class_name FreeCameraDefinition
extends RefCounted
## Speeds and framing of the debug free camera, from gamedata/debug/free_camera/free_camera.csv.

const KEYS: Array[String] = ["move_speed", "fast_scale", "zoom_speed", "min_distance", "max_distance",
	"first_person_fov", "look_speed", "mouse_sensitivity", "eye_height"]

var move_speed: float
var fast_scale: float
var zoom_speed: float
var min_distance: float
var max_distance: float
var first_person_fov: float
var look_speed: float
var mouse_sensitivity: float
var eye_height: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for key in KEYS:
		columns.append(ColumnSpec.number(key, 0.0))
	return columns


static func from_row(row: Dictionary) -> FreeCameraDefinition:
	var definition := FreeCameraDefinition.new()
	for key in KEYS:
		definition.set(key, row[key])
	return definition
