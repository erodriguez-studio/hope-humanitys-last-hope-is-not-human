class_name MortarSound
extends EnemySound
## The Mortar's steps, launcher, falling bombs, reload and collapse.

const STREAMS := {
	"step": preload("step.wav"),
	"aim": preload("aim.wav"),
	"fire": preload("fire.wav"),
	"whistle": preload("whistle.wav"),
	"blast": preload("blast.wav"),
	"reload": preload("reload.wav"),
	"collapse": preload("collapse.wav"),
}


func _init() -> void:
	super(STREAMS, ConfigService.enemy_sound_db.get("mortar", {}), [], 3)
