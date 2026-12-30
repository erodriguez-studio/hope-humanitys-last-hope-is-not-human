class_name AnimationDefinition
extends RefCounted
## Animation values read from animation.csv.

const NUMBERS: PackedStringArray = [
	"run_cadence", "run_stance", "run_lean", "dash_lean", "blend_time", "turn_angle", "turn_speed", "land_dip",
	"charge_delay", "scan_period", "charge_shake", "charge_shake_rate", "arm_tint",
]

## Run cycles (two steps) per second.
var run_cadence: float
## Fraction of the cycle each foot stays on the ground.
var run_stance: float
var run_lean: float
var dash_lean: float
## Seconds to cross fade between two states.
var blend_time: float
## Yaw toward the side Hope faces; less than a quarter turn keeps the face visible.
var turn_angle: float
var turn_speed: float
## How far the hips sink on a hard landing.
var land_dip: float
## Delay before the orb appears and duration of a light sweep, in seconds.
var charge_delay: float
var scan_period: float
## Arm quiver at full charge, in radians, and its cycles per second.
var charge_shake: float
var charge_shake_rate: float
## Peak tint on the cannon at full charge.
var arm_tint: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = [ColumnSpec.id("id")]
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


static func from_row(row: Dictionary) -> AnimationDefinition:
	var definition := AnimationDefinition.new()
	for column in NUMBERS:
		definition.set(column, row[column])
	return definition
