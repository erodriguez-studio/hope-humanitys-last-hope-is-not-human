extends EnemySound
## The scurrying of RELAY's brood and how each one pops. Volumes in gamedata/bosses/relay/brood/audio.csv.

const RelaySound := preload("res://src/bosses/relay/audio/relay_sound.gd")
const LEVELS := "res://gamedata/bosses/relay/brood/audio.csv"
const STREAMS := {
	"run": preload("run.wav"),
	"pop": preload("pop.wav"),
}


func _init() -> void:
	super(STREAMS, RelaySound.levels(LEVELS), ["run"], 2)
