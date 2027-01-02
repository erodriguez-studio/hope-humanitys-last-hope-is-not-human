class_name LandcrusherAnimator
## Poses of LANDCRUSHER: idle, walk, the claw hook, the charge, the leap and the buckling before it
## blows up.

## Yaw when looking sideways along the play plane, and while attacking.
const TURN := 0.75
const ATTACK_TURN := 1.25
## The grab is made side on, so the arm runs along the play plane.
const HOOK_TURN := 1.45
## Height the claw reaches out at, and the height it lifts its prey to.
const GRAB_HEIGHT := 1.0
const LIFT_HEIGHT := 1.6
## How open the claw stays around its prey until it squeezes.
const HELD_OPEN := 0.25
## How far in front of the play plane the wrist aims, so the jaws close on either side of it.
const WRIST_OFF := 0.16
## Height the hammer drives at: Hope's chest.
const RAM_HEIGHT := 1.25
## Speed of the walk's cycle.
const GAIT := 6.0
## Time the claw takes to snap shut.
const SNAP := 0.07

## Directions of the upper arm and forearm, from the body: the twist of the chest does not move the aim.
const HOOK_COCKED: Array[Vector3] = [Vector3(-0.75, 0.15, -0.65), Vector3(-0.25, -0.15, 0.95)]
const CHARGE_COCKED: Array[Vector3] = [Vector3(0.55, -0.25, -0.8), Vector3(0.1, -0.25, 0.96)]


static func pose(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	rig.rest()
	boss.body.position = Vector3.ZERO
	boss.rotation.y = boss.heading * TURN
	match boss.state:
		EnemyVisual.State.ATTACK:
			match boss.attack:
				LandcrusherVisual.Attack.HOOK:
					_hook(boss)
				LandcrusherVisual.Attack.CHARGE:
					_charge(boss)
				_:
					_leap(boss)
		EnemyVisual.State.MOVE:
			_walk(boss)
		EnemyVisual.State.DEATH:
			_buckle(boss)
		_:
			_idle(boss)


static func _idle(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	var heave := sin(boss.time * 1.8)
	var flex := 0.5 - 0.5 * cos(boss.time * 1.8)
	# The feet stay planted: only the body above the hips moves.
	rig.chest.position.y += heave * 0.018
	rig.head.rotation.y = sin(boss.time * 0.7) * 0.18
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		rig.shoulders[index].rotation.z = side * heave * 0.025
		rig.elbows[index].rotation.x = -heave * 0.02
	_open_claw(rig, flex * 0.22)
	boss.palette.set_alert(0.0)
	boss.palette.set_power(1.0)


## A heavy gait: one knee lifts while the other leg carries it.
static func _walk(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	var step := sin(boss.time * GAIT)
	_crouch(rig, [0.12 + maxf(step, 0.0) * 0.4, 0.12 + maxf(-step, 0.0) * 0.4], [-step * 0.3, step * 0.3])
	rig.chest.rotation = Vector3(0.1, step * 0.12, step * 0.04)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		rig.shoulders[index].rotation.x = side * step * 0.2
	_open_claw(rig, 0.15)
	boss.palette.set_alert(0.0)
	boss.palette.set_power(1.0)


## It crouches, springs with both arms raised and comes down on the floor with all its weight.
static func _leap(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	var values := ConfigService.landcrusher
	var t := boss.time
	var launch := values.leap_windup
	var land := launch + values.leap_time
	var back := land + values.leap_hold
	var cock := smoothstep(0.0, launch * 0.8, t)
	var spring := smoothstep(launch, launch + 0.1, t)
	var air := spring * (1.0 - smoothstep(land - 0.15, land, t))
	var slam := exp(-(t - land) * 6.0) if t >= land else 0.0
	var settle := smoothstep(back, back + values.leap_recover, t)

	var turn := cock * (1.0 - settle)
	boss.rotation.y = boss.heading * lerpf(TURN, ATTACK_TURN, turn)
	var low := cock * (1.0 - spring) + air * 0.5 + smoothstep(land - 0.05, land, t) * (0.7 + slam * 0.5) * (1.0 - settle)
	_crouch(rig, [low, low], [-0.35 * air, 0.25 * air])
	rig.chest.rotation.x = (0.25 * cock * (1.0 - spring) - 0.25 * air + 0.4 * slam) * (1.0 - settle)
	for index in 2:
		rig.shoulders[index].rotation.x = (0.4 * cock * (1.0 - spring) - 1.5 * air - 0.5 * slam) * (1.0 - settle)
	_open_claw(rig, turn)
	rig.head.rotation.x = -rig.chest.rotation.x * 0.7
	boss.palette.set_alert(maxf(cock * (1.0 - settle), slam))
	boss.palette.set_power(1.0)


## The claw is drawn back, grabs what is right ahead, squeezes it and lets go: it opens wide before the
## arm is drawn back.
static func _hook(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	var values := ConfigService.landcrusher
	var t := boss.time
	var launch := values.hook_windup
	var closing := launch + values.hook_reach_time
	var back := closing + values.hook_hold
	var cock := smoothstep(0.0, launch * 0.8, t)
	var throw := ease(clampf((t - launch) / values.hook_reach_time, 0.0, 1.0), 0.45)
	var open := smoothstep(back, back + values.hook_recover * 0.2, t)
	var settle := smoothstep(back + values.hook_recover * 0.35, back + values.hook_recover, t)
	var lift := smoothstep(closing, closing + values.hook_squeeze * 0.7, t)
	var shut := smoothstep(closing - SNAP, closing, t)
	var press := smoothstep(closing + values.hook_squeeze - SNAP, closing + values.hook_squeeze, t)

	var turn := cock * (1.0 - settle)
	boss.rotation.y = boss.heading * lerpf(TURN, HOOK_TURN, turn)
	# It leans over its prey, then straightens up with it.
	rig.chest.rotation = Vector3(
		(-0.12 * cock + 0.72 * throw - 0.4 * lift + 0.12 * press * (1.0 - open)) * (1.0 - settle),
		(-0.45 * cock + 0.95 * throw) * (1.0 - settle), 0)
	var low := (0.3 * cock + 0.5 * throw - 0.4 * lift) * (1.0 - settle)
	_crouch(rig, [low, low], [-0.12 * throw * turn, 0.22 * throw * turn])

	var out := _toward_plane(boss, 0, lerpf(GRAB_HEIGHT, LIFT_HEIGHT, lift), WRIST_OFF)
	var arm := _blend(_blend(_rest_arm(0), _arm(rig, 0, HOOK_COCKED), cock), _arm(rig, 0, [out, out]), throw)
	arm = _blend(arm, _rest_arm(0), settle)
	_set_arm(rig, 0, arm)
	# Level and on its side, to close around her waist: the pair in front of her, the talon behind.
	var ahead := Vector3(boss.facing, 0, 0)
	var around := Basis(Vector3.BACK, -ahead, Vector3.BACK.cross(-ahead))
	var level := (boss.global_basis.orthonormalized().inverse() * around).get_rotation_quaternion()
	var hand := Quaternion.IDENTITY.slerp(rig.chest.quaternion.inverse() * level, cock * (1.0 - settle))
	rig.wrist.quaternion = arm[1].inverse() * hand
	# Around its prey first, then tight, then wide open.
	_open_claw(rig, lerpf(lerpf(lerpf(cock, HELD_OPEN, shut), -0.14, press), 1.0, open) * (1.0 - settle))

	# The other arm swings back as a counterweight.
	rig.shoulders[1].rotation.x = (0.25 * cock + 0.35 * throw - 0.3 * lift) * (1.0 - settle)
	# Shakes with the strain of the squeeze.
	if t > closing and t < back:
		rig.chest.rotation.z = sin(t * 55.0) * lerpf(0.012, 0.04, press)
	rig.head.rotation.x = -rig.chest.rotation.x * 0.7
	boss.palette.set_alert(cock * (1.0 - settle))
	boss.palette.set_power(1.0)


## Direction, from the body, that lays a straightened arm with its end at `height` and `off` the play plane
## (z = 0), where Hope is: the shoulder sits off it, so the arm has to angle in.
static func _toward_plane(boss: LandcrusherVisual, index: int, height: float, off := 0.0) -> Vector3:
	var rig := boss.rig
	var shoulder := rig.shoulders[index].global_position
	var end := LandcrusherRig.WRIST if index == 0 else LandcrusherRig.HAMMER_TIP
	var length := (LandcrusherRig.SHOULDERS[index].distance_to(LandcrusherRig.ELBOWS[index]) \
		+ LandcrusherRig.ELBOWS[index].distance_to(end)) * ConfigService.landcrusher.size
	var rise := boss.global_position.y + height - shoulder.y
	var across := off - shoulder.z
	var ahead := sqrt(maxf(length * length - rise * rise - across * across, 0.25))
	return (boss.global_basis.inverse() * Vector3(boss.facing * ahead, rise, across)).normalized()


## It crouches with the hammer drawn back and throws its whole body behind it.
static func _charge(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	var values := ConfigService.landcrusher
	var t := boss.time
	var launch := values.charge_windup
	var impact := launch + values.charge_time
	var back := impact + values.charge_hold
	var cock := smoothstep(0.0, launch * 0.7, t)
	var dash := ease(clampf((t - launch) / values.charge_time, 0.0, 1.0), 1.8)
	var settle := smoothstep(back, back + values.charge_recover, t)
	var thrust := smoothstep(launch, launch + values.charge_time * 0.45, t)
	var jolt := exp(-(t - impact) * 9.0) if t >= impact else 0.0

	var turn := cock * (1.0 - settle)
	boss.rotation.y = boss.heading * lerpf(TURN, ATTACK_TURN, turn)
	if boss.lunges:
		boss.body.position.z = values.charge_distance * (dash - settle) - 0.25 * cock * (1.0 - dash)
	rig.chest.rotation = Vector3(
		(-0.2 * cock * (1.0 - thrust) + 0.5 * thrust + jolt * 0.12) * (1.0 - settle),
		(0.35 * cock - 0.8 * thrust) * (1.0 - settle), jolt * sin(t * 60.0) * 0.06)
	# Trembles with the engine before letting go.
	if t < launch:
		rig.chest.position.x += sin(t * 70.0) * 0.012 * cock
	var low := (cock * (1.0 - thrust) * 0.75 + thrust * 0.3) * (1.0 - settle)
	var stride := thrust * (1.0 - settle)
	# Steps back to where it started.
	var walk := sin(settle * TAU * 2.0) * 0.3 if boss.lunges else 0.0
	_crouch(rig, [low, low], [-0.45 * stride + walk, 0.4 * stride - walk])

	var out := _toward_plane(boss, 1, RAM_HEIGHT)
	var arm := _blend(_blend(_rest_arm(1), _arm(rig, 1, CHARGE_COCKED), cock), _arm(rig, 1, [out, out]), thrust)
	_set_arm(rig, 1, _blend(arm, _rest_arm(1), settle))
	var slide := (-0.18 * cock * (1.0 - thrust) + 0.5 * smoothstep(impact - SNAP, impact, t)) * (1.0 - settle)
	rig.ram.position += (LandcrusherRig.HAMMER_TIP - LandcrusherRig.ELBOWS[1]).normalized() * slide

	rig.shoulders[0].rotation = Vector3((-0.3 * cock + 1.0 * thrust) * (1.0 - settle), 0, -0.3 * stride)
	_open_claw(rig, 0.6 * turn)
	rig.head.rotation.x = -rig.chest.rotation.x * 0.8
	boss.palette.set_alert(maxf(cock * (1.0 - settle), jolt))
	boss.palette.set_power(1.0)


## Shudders, loses its legs and slumps forward. LandcrusherDeath adds the blasts.
static func _buckle(boss: LandcrusherVisual) -> void:
	var rig := boss.rig
	var t := boss.time
	var until := boss.definition.death_time * LandcrusherDeath.BLOW
	var reel := smoothstep(0.0, 0.2, t) * (1.0 - smoothstep(0.3, until * 0.6, t))
	var fall := ease(smoothstep(until * 0.35, until * 0.9, t), 2.0)
	var shake := sin(t * 47.0) * (0.02 + 0.03 * t / until)
	boss.rotation.y = boss.heading * TURN
	rig.chest.rotation = Vector3(-0.3 * reel + 0.6 * fall, shake, shake * 1.5 + 0.12 * fall)
	rig.head.rotation = Vector3(-0.4 * reel + 0.45 * fall, shake * 4.0, 0.25 * fall)
	var low := 0.25 * reel + 1.15 * fall
	_crouch(rig, [low, low * 0.85], [0.0, 0.0])
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		rig.shoulders[index].rotation = Vector3(-0.7 * reel - 0.45 * fall, 0, side * (0.12 * reel - 0.1 * fall))
		rig.elbows[index].rotation.x = -0.5 * reel + 0.2 * fall + shake
	_open_claw(rig, reel + 0.5 * fall)
	boss.palette.set_alert(reel)
	boss.palette.set_power(1.0 if fmod(t * 9.0, 1.0) > fall * 0.8 else 0.1)


## Bends both knees by `low` and swings each thigh by `swing`, keeping the lower foot on the floor.
static func _crouch(rig: LandcrusherRig, low: Array, swing: Array) -> void:
	var lift := -INF
	for index in 2:
		var thigh := Basis(Vector3.RIGHT, -low[index] * 0.55 + swing[index])
		var knee := Basis(Vector3.RIGHT, low[index] * 1.1)
		rig.thighs[index].basis = thigh
		rig.knees[index].basis = knee
		rig.ankles[index].basis = (thigh * knee).inverse()
		var upper := LandcrusherRig.KNEES[index] - LandcrusherRig.LEG_TOPS[index]
		var lower := LandcrusherRig.ANKLES[index] - LandcrusherRig.KNEES[index]
		var ankle := thigh * upper + thigh * knee * lower
		lift = maxf(lift, upper.y + lower.y - ankle.y)
	rig.hips.position.y += lift


## Rotations of the upper arm and forearm, from the chest.
static func _arm(rig: LandcrusherRig, index: int, directions: Array[Vector3]) -> Array[Quaternion]:
	var untwist := rig.chest.quaternion.inverse()
	var upper := LandcrusherRig.ELBOWS[index] - LandcrusherRig.SHOULDERS[index]
	var end := LandcrusherRig.WRIST if index == 0 else LandcrusherRig.HAMMER_TIP
	var lower := end - LandcrusherRig.ELBOWS[index]
	return [untwist * Quaternion(upper.normalized(), directions[0].normalized()),
		untwist * Quaternion(lower.normalized(), directions[1].normalized())]


static func _rest_arm(_index: int) -> Array[Quaternion]:
	return [Quaternion.IDENTITY, Quaternion.IDENTITY]


static func _blend(from: Array[Quaternion], to: Array[Quaternion], weight: float) -> Array[Quaternion]:
	return [from[0].slerp(to[0], weight), from[1].slerp(to[1], weight)]


static func _set_arm(rig: LandcrusherRig, index: int, arm: Array[Quaternion]) -> void:
	rig.shoulders[index].quaternion = arm[0]
	rig.elbows[index].quaternion = arm[0].inverse() * arm[1]


## 0 is closed as built, 1 wide open.
static func _open_claw(rig: LandcrusherRig, amount: float) -> void:
	rig.talon.rotation.z = -0.65 * amount
	rig.grip.rotation.z = 0.75 * amount
