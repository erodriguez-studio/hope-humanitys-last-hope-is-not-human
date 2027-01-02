extends RelayVisual
## RELAY's brood: the body of a Mortar without its launcher, in the metal and the lights of its mother, with
## the joints of its legs lit red so it stands out.

const BroodAnimator := preload("animation/brood_animator.gd")
const BroodSound := preload("audio/brood_sound.gd")
const MeshMold := preload("res://src/shared/rendering/mesh_mold.gd")
## Size of its last puff of smoke, before its own scale.
const PUFF := 1.2
## Size of the Mortar's body next to hers.
const BODY := 1.05

## One comes out after another, so they share their meshes.
static var _shapes: Array[Mesh] = []

var _rig: MortarRig
var _runner := BroodAnimator.new()


func _load_stats() -> BossStats:
	var own := super()
	own.override("res://gamedata/bosses/relay/brood/brood.csv")
	return own


func _create_sound() -> EnemySound:
	return BroodSound.new()


func take_off() -> void:
	leap = 0.0


func land() -> void:
	leap = -1.0
	_runner.land()


func portrait_point() -> Vector3:
	return _rig.torso.global_position


func blast_at() -> float:
	return definition.death_time


func _build() -> void:
	scale = Vector3.ONE * v("size") * BODY
	RelayMaterials.apply(self)
	_rig = MortarRig.new(body)
	var joint := CelMaterials.glow(ConfigService.enemy_palette["relay_brood_joint"], 1.6)
	MortarModel.build(_rig, palette, tone("energy"), false, MeshMold.new(_shapes), joint)


func _animate(delta: float) -> void:
	_runner.pose(self, _rig, delta)
	if _sound != null:
		_sound.hold("run", 1.0 if leap < 0.0 and state == State.MOVE else 0.0)


func _start_death() -> void:
	_sound.stop("run")
	_sound.play("pop")


## Destroyed, it is gone on the spot in a puff of smoke: nothing comes off it.
func _pose(delta: float) -> void:
	if state != State.DEATH:
		super(delta)
	elif once(0, 0.0):
		body.visible = false
		effect.puff(to_local(global_position + surface * Relay.STAND * v("size")), PUFF)
