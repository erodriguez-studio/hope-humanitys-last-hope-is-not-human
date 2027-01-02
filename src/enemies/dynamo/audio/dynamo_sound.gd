class_name DynamoSound
extends EnemySound
## The Dynamo's hum, charge, throw, ball and shutting down.

const STREAMS := {
	"hum": preload("hum.wav"),
	"charge": preload("charge.wav"),
	"throw": preload("throw.wav"),
	"orb": preload("orb.wav"),
	"death": preload("death.wav"),
}


func _init() -> void:
	super(STREAMS, ConfigService.enemy_sound_db.get("dynamo", {}), ["hum", "orb"], 1)
