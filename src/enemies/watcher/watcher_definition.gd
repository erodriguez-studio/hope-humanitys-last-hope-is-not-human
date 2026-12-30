class_name WatcherDefinition
extends EnemyDefinition
## Values read from watcher.csv.

const NUMBERS: PackedStringArray = [
	"patrol_speed", "patrol_distance", "hover_height", "bob_amplitude", "bob_frequency", "fire_interval", "aim_windup", "laser_time", "attack_recover", "laser_damage", "laser_range", "laser_width", "aim_height",
]

var patrol_speed: float
var patrol_distance: float
var hover_height: float
var bob_amplitude: float
var bob_frequency: float
var fire_interval: float
var aim_windup: float
var laser_time: float
var attack_recover: float
var laser_damage: float
var laser_range: float
var laser_width: float
## How far above Hope's feet it aims.
var aim_height: float


static func schema() -> Array[ColumnSpec]:
	return columns(NUMBERS)


static func from_row(row: Dictionary) -> WatcherDefinition:
	return fill(WatcherDefinition.new(), row, NUMBERS) as WatcherDefinition
