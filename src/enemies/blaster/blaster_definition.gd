class_name BlasterDefinition
extends EnemyDefinition
## Values read from blaster.csv.

const NUMBERS: PackedStringArray = [
	"move_speed", "aim_windup", "attack_recover", "keep_distance", "shot_speed", "shot_damage",
	"shot_radius", "attack_cooldown",
]

var move_speed: float
var aim_windup: float
var attack_recover: float
var keep_distance: float
var shot_speed: float
var shot_damage: float
var shot_radius: float
var attack_cooldown: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> BlasterDefinition:
	return fill(BlasterDefinition.new(), row, NUMBERS) as BlasterDefinition
