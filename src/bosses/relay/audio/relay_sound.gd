extends EnemySound
## RELAY's steps and leaps, the warning and the blow of each attack, its web bursting and its death.
## Volumes in gamedata/bosses/relay/audio.csv.

const LEVELS := "res://gamedata/bosses/relay/audio.csv"
const STREAMS := {
	"step": preload("step.wav"),
	"leap": preload("leap.wav"),
	"land": preload("land.wav"),
	"web_charge": preload("web_charge.wav"),
	"web_shot": preload("web_shot.wav"),
	"web_burst": preload("web_burst.wav"),
	"hatch": preload("hatch.wav"),
	"sweep_charge": preload("sweep_charge.wav"),
	"sweep_loop": preload("sweep_loop.wav"),
	"death": preload("death.wav"),
}


func _init() -> void:
	super(STREAMS, levels(LEVELS), ["sweep_loop"], 3)


## The volumes in the table at `path`, by sound.
static func levels(path: String) -> Dictionary:
	var errors: PackedStringArray = []
	var schema: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.number("volume_db", -80.0)]
	var result := {}
	for row in CsvTableLoader.load_table(path, schema, errors):
		result[row["id"]] = row["volume_db"]
	for message in errors:
		push_error("Configuration error: " + message)
	return result
