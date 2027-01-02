class_name BulwarkDefinition
extends EnemyDefinition
## Values read from bulwark.csv.

const NUMBERS: PackedStringArray = [
	"size", "break_level", "walk_speed", "turn_time", "attack_cooldown", "bash_range", "bash_height", "bash_windup",
	"bash_recover", "bash_damage", "bash_push", "charge_windup", "charge_time", "charge_stun", "charge_recover",
	"charge_speed", "charge_damage", "mortar_windup", "mortar_shells", "mortar_interval", "mortar_recover",
	"shell_flight", "shell_height", "shell_radius", "shell_damage",
]

## Scales its model, the box that hurts and the reach of its shield; 1 is as modeled.
var size: float
## Lowest shot level that gets through the raised shield, as in shots.csv.
var break_level: float
var walk_speed: float
## How long Hope has to be behind it before it turns around.
var turn_time: float
var attack_cooldown: float
var bash_range: float
var bash_height: float
var bash_windup: float
var bash_recover: float
var bash_damage: float
var bash_push: float
var charge_windup: float
var charge_time: float
## Time it stays against the wall with the shield down.
var charge_stun: float
var charge_recover: float
var charge_speed: float
var charge_damage: float
var mortar_windup: float
var mortar_shells: float
var mortar_interval: float
var mortar_recover: float
var shell_flight: float
var shell_height: float
var shell_radius: float
var shell_damage: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> BulwarkDefinition:
	return fill(BulwarkDefinition.new(), row, NUMBERS) as BulwarkDefinition
