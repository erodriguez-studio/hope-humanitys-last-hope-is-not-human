class_name RipperDefinition
extends EnemyDefinition
## Values read from ripper.csv.

const NUMBERS: PackedStringArray = [
	"move_speed", "slash_windup", "slash_recover", "slide_windup", "slide_time", "slide_recover", "slash_range",
	"slash_damage", "slide_range", "slide_speed", "slide_damage", "attack_cooldown", "shoulder_tilt",
]

var move_speed: float
var slash_windup: float
var slash_recover: float
var slide_windup: float
var slide_time: float
var slide_recover: float
var slash_range: float
var slash_damage: float
var slide_range: float
var slide_speed: float
var slide_damage: float
var attack_cooldown: float
var shoulder_tilt: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> RipperDefinition:
	return fill(RipperDefinition.new(), row, NUMBERS) as RipperDefinition
