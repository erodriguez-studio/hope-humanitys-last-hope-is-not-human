class_name ChorusFinalVisual
extends BossVisual
## CHORUS's final form: the slim machine that comes out of the destroyed head. A buster for a right arm,
## a saber in the left hand, a gem of corrupted energy on the chest and three orbs that wait on it.

## Its attacks, in the order of `attack`.
enum Attack { SLASH, LUNGE, WAVE, ORBS, BUSTER, CANNON, GHOST }

## Turned less than the other bosses: its chest and face have to read from the side camera.
const YAW := 0.85
## Times each attack strikes outside a fight, which sets its own.
const STRIKES: Array[int] = [1, 1, 1, 3, 2, 1, 1]

## How far it is turned; the animator brings it round to face the camera for the chest cannon.
var yaw := YAW
## Materials of the gem, which flare with the chest cannon.
var gem_material: ShaderMaterial
var eye_material: ShaderMaterial
var crack_material: ShaderMaterial
## Vanished for the ghost thrust: 0 is whole, 1 gone.
var gone := 0.0
## A copy of light left behind when it vanishes or rushes.
var echoes: ChorusFinalEchoes
## Rings and rays of light of its end.
var halos: ChorusFinalHalos
## What its attacks draw.
var stand_ins: ChorusFinalStandIns
var aura: ChorusFinalAura


func kind() -> String:
	return "chorus_final"


func attack_names() -> Array[String]:
	return ["Saber slash", "Lunge", "Floor wave", "Orb burst", "Buster", "Core cannon", "Ghost thrust"]


func play(next: State) -> void:
	if next == State.ATTACK and not fighting:
		strikes = STRIKES[attack]
	super(next)


func blast_at() -> float:
	return v("blast_time")


func portrait_point() -> Vector3:
	return j["head"].global_position + Vector3(0, 0.12, 0)


func portrait_framing() -> float:
	return 0.62 * v("size")


func viewer_framing() -> Vector2:
	return Vector2(1.75, 12.5) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	ChorusFinalMaterials.apply(self)
	ChorusFinalModel.build(self)
	echoes = ChorusFinalEchoes.new()
	add_child(echoes)
	halos = ChorusFinalHalos.new(tone("energy"))
	add_child(halos)
	stand_ins = ChorusFinalStandIns.new(tone("energy"))
	add_child(stand_ins)
	aura = ChorusFinalAura.new(tone("energy"))
	add_child(aura)


func _animate(delta: float) -> void:
	ChorusFinalAnimator.pose(self, delta)


func _pose(delta: float) -> void:
	super(delta)
	# After the ghost thrust it reappears already turned.
	if gone >= 0.9:
		snap_heading()
	rotation.y = heading * yaw
	halos.pose(self)
	stand_ins.pose(self)
	echoes.fade(delta)
	aura.emitting = gone < 0.5 and (state != State.DEATH or time < blast_at())


func _shatter() -> EnemyWreck:
	return ChorusFinalBlast.new(self, body, ChorusFinalModel.CORE)


## It goes in light, not in fire: the halos draw its burst.
func _blast() -> void:
	effect.boom()


func _end_death() -> void:
	super()
	gone = 0.0
	j["gem_halo"].visible = true
	for index in ChorusFinalOrbs.COUNT:
		j["orb%d" % index].visible = true
