class_name CameraDefinition
extends RefCounted
## Framing of the side-view camera, from gamedata/stages/camera/camera.csv.

## The widest screen a boss arena is framed for; a wider one only shows more at the sides.
const ARENA_ASPECT := 16.0 / 9.0

var distance: float
var fov: float
var height_offset: float
var look_ahead: float
var follow_rate: float
## What a boss arena shows past each of its walls, so Hope is seen whole against them.
var arena_margin: float


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.number("distance", 1.0), ColumnSpec.number("fov", 1.0),
		ColumnSpec.number("height_offset"), ColumnSpec.number("look_ahead"), ColumnSpec.number("follow_rate", 0.1),
		ColumnSpec.number("arena_margin", 0.0),
	]


static func from_row(row: Dictionary) -> CameraDefinition:
	var definition := CameraDefinition.new()
	for key in ["distance", "fov", "height_offset", "look_ahead", "follow_rate", "arena_margin"]:
		definition.set(key, row[key])
	return definition


## How far back the still camera of a boss arena stands, centered on it, to show all of its `width` on a
## screen of this `aspect`. A boss may ask for more with `at_least`.
func arena_distance(width: float, aspect: float, at_least := 0.0) -> float:
	var half_view := tan(deg_to_rad(fov) / 2.0) * minf(aspect, ARENA_ASPECT)
	return maxf((width / 2.0 + arena_margin) / half_view, at_least)
