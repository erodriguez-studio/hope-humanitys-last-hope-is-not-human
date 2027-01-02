class_name DynamoDefinition
extends EnemyDefinition
## Values read from dynamo.csv.

const NUMBERS: PackedStringArray = [
	"move_speed", "hover_height", "charge_windup", "orb_speed", "hold_range", "aim_limit",
	"attack_recover", "orb_damage", "orb_radius", "attack_cooldown",
]

var move_speed: float
var hover_height: float
var charge_windup: float
var orb_speed: float
var hold_range: float
var aim_limit: float
var attack_recover: float
var orb_damage: float
var orb_radius: float
var attack_cooldown: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> DynamoDefinition:
	return fill(DynamoDefinition.new(), row, NUMBERS) as DynamoDefinition
