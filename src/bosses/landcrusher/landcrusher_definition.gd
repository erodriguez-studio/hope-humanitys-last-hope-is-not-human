class_name LandcrusherDefinition
extends EnemyDefinition
## Values read from landcrusher.csv.

const NUMBERS: PackedStringArray = [
	"size", "hook_windup", "hook_reach_time", "hook_hold", "hook_squeeze", "hook_recover",
	"charge_windup", "charge_time", "charge_hold", "charge_recover", "charge_distance",
	"walk_speed", "attack_cooldown", "hook_range", "hook_height", "hook_damage", "hook_patience",
	"charge_speed", "charge_damage", "charge_push", "charge_lift",
	"leap_windup", "leap_time", "leap_height", "leap_hold", "leap_recover", "leap_damage", "leap_push", "leap_lift",
]

## Scales its model, the box that hurts and how far its blows reach; 1 is as modeled.
var size: float
var hook_windup: float
var hook_reach_time: float
var hook_hold: float
var hook_recover: float
## From the claw shutting to the squeeze, which is what hurts; less than hook_hold.
var hook_squeeze: float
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
## How long it walks in for a grab that is due.
var hook_patience: float
var charge_speed: float
var charge_damage: float
## How it throws Hope: speed sideways and up.
var charge_push: float
var charge_lift: float
var leap_windup: float
var leap_time: float
var leap_height: float
var leap_hold: float
var leap_recover: float
var leap_damage: float
## How it pushes Hope out from under it: speed sideways and up.
var leap_push: float
var leap_lift: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> LandcrusherDefinition:
	return fill(LandcrusherDefinition.new(), row, NUMBERS) as LandcrusherDefinition
