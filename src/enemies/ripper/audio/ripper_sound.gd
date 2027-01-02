class_name RipperSound
extends EnemySound
## The Ripper's footsteps, blade and breaking apart.

const STREAMS := {
	"step": preload("step.wav"),
	"windup": preload("windup.wav"),
	"slash": preload("slash.wav"),
	"slide": preload("slide.wav"),
	"death": preload("death.wav"),
}


func _init() -> void:
	super(STREAMS, ConfigService.enemy_sound_db.get("ripper", {}), [], 2)
