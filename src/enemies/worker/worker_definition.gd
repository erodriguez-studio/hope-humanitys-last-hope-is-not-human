class_name WorkerDefinition
extends EnemyDefinition
## Values read from worker.csv.

const NUMBERS: PackedStringArray = [
	"move_speed", "attack_range", "attack_damage", "attack_windup", "attack_recover", "attack_cooldown",
]

var move_speed: float
var attack_range: float
var attack_damage: float
var attack_windup: float
var attack_recover: float
var attack_cooldown: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> WorkerDefinition:
	return fill(WorkerDefinition.new(), row, NUMBERS) as WorkerDefinition
