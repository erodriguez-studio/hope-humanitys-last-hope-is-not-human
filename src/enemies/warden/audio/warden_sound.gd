class_name WardenSound
extends EnemySound
## The Warden's steps, weapons, the shots its armor turns away and its collapse.

const STREAMS := {
	"step": preload("step.wav"),
	"spin": preload("spin.wav"),
	"shot": preload("shot.wav"),
	"flame": preload("flame.wav"),
	"ricochet": preload("ricochet.wav"),
	"collapse": preload("collapse.wav"),
}


func _init() -> void:
	super(STREAMS, ConfigService.enemy_sound_db.get("warden", {}), ["flame"], 4)
