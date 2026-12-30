class_name LandcrusherDefinition
extends EnemyDefinition
## Values read from landcrusher.csv.

const NUMBERS: PackedStringArray = [
	"hook_windup", "hook_reach_time", "hook_hold", "hook_recover", "hook_reach",
	"charge_windup", "charge_time", "charge_hold", "charge_recover", "charge_distance",
	"walk_speed", "attack_cooldown", "hook_range", "hook_height", "hook_damage", "hook_throw", "hook_patience",
	"charge_speed", "charge_damage",
	"leap_windup", "leap_time", "leap_height", "leap_hold", "leap_recover", "leap_damage",
	"enrage_share", "enrage_speed",
]

var hook_windup: float
var hook_reach_time: float
var hook_hold: float
var hook_recover: float
## How far the claw shoots out past the arm.
var hook_reach: float
var charge_windup: float
var charge_time: float
var charge_hold: float
var charge_recover: float
var charge_distance: float
var walk_speed: float
## Rest between attacks, spent closing in.
var attack_cooldown: float
var hook_range: float
## Height of Hope's feet the claw still catches.
var hook_height: float
var hook_damage: float
## Speed Hope is thrown with once dragged in.
var hook_throw: float
## How long it walks in for a grab that is due.
var hook_patience: float
var charge_speed: float
var charge_damage: float
var leap_windup: float
var leap_time: float
var leap_height: float
var leap_hold: float
var leap_recover: float
var leap_damage: float
## Share of its health from which it is enraged, and how much faster everything runs then.
var enrage_share: float
var enrage_speed: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> LandcrusherDefinition:
	return fill(LandcrusherDefinition.new(), row, NUMBERS) as LandcrusherDefinition
