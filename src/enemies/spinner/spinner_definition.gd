class_name SpinnerDefinition
extends EnemyDefinition
## Values read from spinner.csv.

const NUMBERS: PackedStringArray = [
	"hover_height", "bob_amplitude", "bob_frequency", "attack_windup", "aim_lock", "dash_speed", "dash_overshoot",
	"dash_range", "dash_angle", "attack_recover", "cooldown", "return_speed", "rev_pitch", "rev_db",
	"echo_delay", "echo_fade_db",
]

var hover_height: float
var bob_amplitude: float
var bob_frequency: float
## Spin up before each dash, and how long before its end the aim stops following Hope.
var attack_windup: float
var aim_lock: float
var dash_speed: float
## How far past Hope the dash carries, and the longest it can be.
var dash_overshoot: float
var dash_range: float
## The steepest it dashes, in degrees.
var dash_angle: float
var attack_recover: float
## Rest between the end of one attack and the next.
var cooldown: float
## How fast it climbs or sinks back to its flying height.
var return_speed: float
## With the blades flat out, how many times faster its hum plays and how much louder.
var rev_pitch: float
var rev_db: float
## The echo of its attack: seconds between repeats, and how much quieter each one is, in dB.
var echo_delay: float
var echo_fade_db: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> SpinnerDefinition:
	return fill(SpinnerDefinition.new(), row, NUMBERS) as SpinnerDefinition
