class_name DespairAnimator
## DESPAIR moves with Hope's own animator. Over it: its raised cannon, its punch, the flames under its boots
## and, until it comes apart, its death (DespairDeath).

## From the elbow to the middle of the hand.
const FOREARM := 0.32
## Its karate punch: the free fist chambered at the hip, palm up, with the cannon out ahead; then the
## arm driven out level, palm down, as the cannon pulls back to the hip.
const CHAMBER := Vector3(0.75, 0.0, 0.2)
const CHAMBER_ELBOW := -2.0
const GUARD := Vector3(-1.25, 0.0, -0.1)
const GUARD_ELBOW := -0.25
const HIKITE := Vector3(0.75, 0.0, -0.2)
const HIKITE_ELBOW := -1.8


static func pose(boss: DespairVisual) -> void:
	var delta := boss.step
	var t := boss.time
	var hope := boss.hope
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var dying := boss.state == EnemyVisual.State.DEATH
	var dashing := boss.punching() and boss.lunging
	var state := HopeVisual.State.IDLE
	if dashing:
		state = HopeVisual.State.DASH
	elif boss.airborne:
		state = HopeVisual.State.AIR
	elif boss.state == EnemyVisual.State.MOVE:
		state = HopeVisual.State.RUN
	# It faces through Hope's animator, so its own node does not turn.
	boss.rotation.y = 0.0
	_cannon(boss)
	if dying:
		hope.calm()
	hope.set_airborne(boss.airborne)
	hope.animate(state, boss.facing, delta)
	_fist(boss)
	_flames(boss, dashing, delta)
	var size := boss.v("size")
	hope.position = Vector3.ZERO
	hope.scale = Vector3.ONE * size
	if dying:
		DespairDeath.pose(boss)
		return
	var wind := boss.wind()
	boss.vein_material.set_shader_parameter("energy", 1.5 + sin(t * 3.0) * 0.4 + wind * (4.0 if boss.punching() else 1.2))


## The cannon stays up while shots are to come. It never charges one.
static func _cannon(boss: DespairVisual) -> void:
	if boss.state == EnemyVisual.State.ATTACK and boss.attack < DespairVisual.Attack.FIST:
		if boss.time < boss.windup() + (boss.strikes - 1) * boss.timing("interval"):
			boss.hope.shoot(boss.facing, 0.1, 0.0)


## The punch, over Hope's pose: chambered as it winds up, then straight out in front of the dash and held
## there, the hips turned behind it.
static func _fist(boss: DespairVisual) -> void:
	var rig := boss.hope.rig()
	var wrist := rig.wrists[1]
	if not boss.punching():
		wrist.rotation = Vector3(wrist.rotation.x, 0, 0)
		boss.clench(false)
		return
	var weight := (smoothstep(0.0, boss.windup() * 0.5, boss.time)
			* (1.0 - smoothstep(boss.length() - 0.3, boss.length(), boss.time)))
	var thrown := 0.0
	if boss.punched >= 0.0:
		thrown = 1.0 - pow(1.0 - minf(boss.punched / DespairVisual.PUNCH, 1.0), 2.0)
	var twist := lerpf(0.45, -0.45, thrown)
	# Upright to chamber it; the dash's crouch would bury the fist.
	var lean := lerpf(-0.05, -0.2, thrown) if boss.lunging else 0.0
	rig.chest.rotation.y += twist * weight
	rig.head.rotation.y -= twist * weight
	rig.spine.rotation.x += lean * weight
	rig.head.rotation.x -= lean * weight
	# Level along the way it faces, whatever its body is doing.
	var ahead := (boss.hope.global_basis.orthonormalized().inverse() * Vector3(boss.facing, 0, 0)).normalized()
	var level := Basis(Vector3.UP, atan2(ahead.x, ahead.z)) * Basis(Vector3.RIGHT, -PI / 2.0)
	var chain := rig.hips.basis * rig.spine.basis * rig.chest.basis
	var out := (chain.inverse() * level).get_rotation_quaternion()
	_blend_to(rig.shoulders[1], Quaternion.from_euler(CHAMBER).slerp(out, thrown), weight)
	_blend_to(rig.elbows[1], Quaternion(Vector3.RIGHT, lerpf(CHAMBER_ELBOW, 0.0, thrown)), weight)
	_blend_to(rig.shoulders[0], Quaternion.from_euler(GUARD).slerp(Quaternion.from_euler(HIKITE), thrown), weight)
	_blend_to(rig.elbows[0], Quaternion(Vector3.RIGHT, lerpf(GUARD_ELBOW, HIKITE_ELBOW, thrown)), weight)
	# The fist turns over as it goes out.
	wrist.rotation = Vector3(wrist.rotation.x * (1.0 - weight), lerpf(PI / 2.0, -PI / 2.0, thrown) * weight, 0)
	boss.clench(weight > 0.3)


static func _blend_to(joint: Node3D, to: Quaternion, weight: float) -> void:
	joint.basis = Basis(joint.basis.get_rotation_quaternion().slerp(to, weight))


## Two bone inverse kinematics for its free arm, the elbow kept out to the side.
static func reach(rig: HopeRig, hand: Vector3, weight: float) -> void:
	var chain := rig.hips.basis * rig.spine.basis * rig.chest.basis
	var shoulder := rig.shoulders[1]
	var elbow := rig.elbows[1]
	var rest := elbow.position
	var upper := rest.length()
	var target := chain.inverse() * hand
	var span := clampf(target.length(), 0.15, upper + FOREARM - 0.005)
	var along := target.normalized()
	var pole := chain.inverse() * Vector3(1.0, -0.35, -0.3)
	var out := (pole - along * pole.dot(along)).normalized()
	var near := (upper * upper - FOREARM * FOREARM + span * span) / (2.0 * span)
	var joint := along * near + out * sqrt(maxf(upper * upper - near * near, 0.0))
	var lift := Quaternion(rest.normalized(), joint.normalized())
	var fore := lift.inverse() * (along * span - joint).normalized()
	shoulder.basis = Basis(shoulder.basis.get_rotation_quaternion().slerp(lift, weight))
	elbow.basis = Basis(elbow.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.DOWN, fore), weight))


static func _flames(boss: DespairVisual, dashing: bool, delta: float) -> void:
	var height := boss.global_position.y
	var rising := boss.airborne and height > boss.last_height + 0.001
	if rising and not boss.rising:
		boss.thrusters.ignite()
	boss.rising = rising
	boss.last_height = height
	boss.thrusters.update(rising, dashing, not boss.airborne, false, delta)
