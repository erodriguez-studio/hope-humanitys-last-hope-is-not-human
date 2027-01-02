extends EnemySound
## ARCLIGHT's steps and leaps, the charge and the blow of each attack, the hum of its balls, the shock of
## touching it and its death. Volumes in gamedata/bosses/arclight/audio.csv.

const LEVELS := "res://gamedata/bosses/arclight/audio.csv"
const STREAMS := {
	"step": preload("step.wav"),
	"leap": preload("leap.wav"),
	"land": preload("land.wav"),
	"floor_charge": preload("floor_charge.wav"),
	"floor_burn": preload("floor_burn.wav"),
	"orbs_charge": preload("orbs_charge.wav"),
	"orbs_throw": preload("orbs_throw.wav"),
	"orb": preload("res://src/enemies/dynamo/audio/orb.wav"),
	"coil_charge": preload("coil_charge.wav"),
	"coil_strike": preload("coil_strike.wav"),
	"shock": preload("shock.wav"),
	"death": preload("death.wav"),
	"collapse": preload("collapse.wav"),
}


func _init() -> void:
	super(STREAMS, volumes(LEVELS), ["orb"], 3)


static func seconds(id: String) -> float:
	return (STREAMS[id] as AudioStream).get_length()
