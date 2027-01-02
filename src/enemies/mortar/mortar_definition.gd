class_name MortarDefinition
extends EnemyDefinition
## Values read from mortar.csv.

const NUMBERS: PackedStringArray = [
	"move_speed", "aim_windup", "fire_recover", "reload_time", "min_range", "hold_range", "bomb_time",
	"bomb_damage", "blast_radius", "open_damage", "attack_cooldown",
]

var move_speed: float
var aim_windup: float
var fire_recover: float
var reload_time: float
var min_range: float
var hold_range: float
var bomb_time: float
var bomb_damage: float
var blast_radius: float
var open_damage: float
var attack_cooldown: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> MortarDefinition:
	return fill(MortarDefinition.new(), row, NUMBERS) as MortarDefinition
