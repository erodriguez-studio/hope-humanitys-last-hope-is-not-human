class_name BlasterSound
extends EnemySound
## The Blaster's footsteps, charging cannon, shot and breaking apart.

const STREAMS := {
	"step": preload("step.wav"),
	"charge": preload("charge.wav"),
	"shot": preload("shot.wav"),
	"death": preload("death.wav"),
}


func _init() -> void:
	super(STREAMS, ConfigService.enemy_sound_db.get("blaster", {}), [], 2)
