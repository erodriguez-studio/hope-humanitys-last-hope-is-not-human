class_name SceneryLook
extends RefCounted
## How the stage scenery is painted and lit, from gamedata/stages/decoration/look/.

var outline_width: float
var grime: float
var streaks: float
var haze_color: Color
var haze: float
var lamp_energy: float
var lamp_range: float
var beam_strength: float
var shadow_strength: float
## Brightness of the patch a lamp leaves on the floor.
var pool_strength: float


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.number("outline_width"), ColumnSpec.number("grime"), ColumnSpec.number("streaks"),
		ColumnSpec.text("haze_color"), ColumnSpec.number("haze"), ColumnSpec.number("lamp_energy"),
		ColumnSpec.number("lamp_range", 0.1), ColumnSpec.number("beam_strength"), ColumnSpec.number("shadow_strength"),
		ColumnSpec.number("pool_strength"),
	]


static func from_row(row: Dictionary) -> SceneryLook:
	var look := SceneryLook.new()
	for key in ["outline_width", "grime", "streaks", "haze", "lamp_energy", "lamp_range", "beam_strength", "shadow_strength", "pool_strength"]:
		look.set(key, row[key])
	look.haze_color = Color.html(row["haze_color"])
	return look
