class_name WardenDefinition
extends EnemyDefinition
## Values read from warden.csv.

const NUMBERS: PackedStringArray = [
	"min_charge_level", "move_speed", "burst_windup", "burst_time", "burst_rounds", "burst_recover", "burst_crouch",
	"flame_windup", "flame_time", "flame_recover", "flame_range", "flame_width", "flame_damage", "aim_limit",
	"shot_speed", "shot_damage", "shot_radius", "attack_cooldown",
]

## Lowest shot level that hurts it, as in shots.csv: the basic shot bounces off.
var min_charge_level: float
var move_speed: float
var burst_windup: float
var burst_time: float
var burst_rounds: float
var burst_recover: float
## How far it sinks to fire, so its level rounds meet Hope standing and clear her dash.
var burst_crouch: float
var flame_windup: float
var flame_time: float
var flame_recover: float
var flame_range: float
var flame_width: float
var flame_damage: float
var aim_limit: float
var shot_speed: float
var shot_damage: float
var shot_radius: float
var attack_cooldown: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> WardenDefinition:
	return fill(WardenDefinition.new(), row, NUMBERS) as WardenDefinition
