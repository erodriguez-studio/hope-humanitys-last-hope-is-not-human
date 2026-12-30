class_name TurretDefinition
extends EnemyDefinition
## Values read from turret.csv.

const NUMBERS: PackedStringArray = [
	"turn_speed", "aim_arc", "fire_interval", "aim_windup", "burst_count", "burst_interval", "attack_recover", "shot_speed", "shot_damage", "shot_radius", "muzzle_gap", "post_width", "post_height", "size",
]

var turn_speed: float
var aim_arc: float
var fire_interval: float
var aim_windup: float
var burst_count: float
var burst_interval: float
var attack_recover: float
var shot_speed: float
var shot_damage: float
var shot_radius: float
var muzzle_gap: float
var post_width: float
var post_height: float
## Scale of the placed turret: model, body and aim.
var size: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> TurretDefinition:
	return fill(TurretDefinition.new(), row, NUMBERS) as TurretDefinition
