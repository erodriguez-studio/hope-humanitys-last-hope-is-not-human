class_name HopeAnimator
extends RefCounted
## Picks the pose of each state, cross fades between them and layers on top the landing, the aiming
## arm with its recoil and the cloth.

## A foot touched the ground while running.
signal stepped

const HeldPose := preload("held/held_pose.gd")
const ThrownPose := preload("thrown/thrown_pose.gd")
const LANDING_TIME := 0.22
## From the free arm's elbow to the middle of its hand's grip.
const GRIP_FOREARM := 0.34

var aim: float = 1.0
var _root: Node3D
var _rig: HopeRig
var _definition: AnimationDefinition
var _cloth: ClothSway
var _state: int = -1
var _pose := HopePose.new()
var _from := HopePose.new()
var _blend: float = 1.0
var _time: float
## When the current state began.
var _entered: float
var _phase: float
## Share of her usual cadence she runs at.
var pace := 1.0
var _last_position: Vector3
var _velocity: Vector3
var _fall_speed: float
var _landing: float
var _landing_strength: float
var _aim_left: float
var _aim_weight: float
var _recoil: float
var _kick: float
var _kick_age: float
## 0 to 1: how hard the charging cannon shakes.
var tremor: float
## Extra lean into a dash, in radians.
var hunch: float
## Off the floor, for the dash.
var airborne := false
var _air: float
## Seconds since she landed from a throw.
var down: float
## Set while the Hyperbeam fires; `brace_force` is how hard it shakes her.
var bracing := false
var brace_force := 1.0
var _brace: float


func _init(root: Node3D, rig: HopeRig, definition: AnimationDefinition) -> void:
	_root = root
	_rig = rig
	_definition = definition
	_cloth = ClothSway.new(rig.cloth)


## Lock the barrel immediately on release, including a tap shorter than the aim blend.
func shoot(direction: float, time: float, strength: float) -> void:
	aim = direction
	if strength > 0.0:
		_aim_weight = 1.0
		_kick = strength
		_kick_age = 0.0
	_aim_left = maxf(_aim_left, time)


## Drops the aim, recoil, shake and landing under way, so only the state's own pose is left.
func calm() -> void:
	_aim_left = 0.0
	_aim_weight = 0.0
	_recoil = 0.0
	_kick = 0.0
	_landing = 0.0
	_brace = 0.0
	bracing = false
	tremor = 0.0
	hunch = 0.0


func animate(state: HopeVisual.State, facing: float, delta: float) -> void:
	if delta <= 0.0:
		return
	_time += delta
	var position := _root.global_position
	if _state >= 0:
		_velocity = ((position - _last_position) / delta).limit_length(25.0)
	_last_position = position
	if state != _state:
		_change(state)
	_aim_left -= delta
	var aiming := _aim_left > 0.0
	_aim_weight = move_toward(_aim_weight, 1.0 if aiming else 0.0, delta * (16.0 if aiming else 6.0))
	# Start at full extension, kick back quickly, then settle over the follow-through.
	_recoil = _kick * smoothstep(0.0, 0.045, _kick_age) * (1.0 - smoothstep(0.045, 0.23, _kick_age))
	_kick_age += delta
	var yaw := (aim if aiming else facing) * _definition.turn_angle
	_root.rotation.y = lerp_angle(_root.rotation.y, yaw, minf(delta * _definition.turn_speed, 1.0))
	if state == HopeVisual.State.RUN:
		var half := int(_phase * 2.0)
		_phase = fposmod(_phase + delta * _definition.run_cadence * pace, 1.0)
		# A foot lands at the start of each half of the cycle.
		if int(_phase * 2.0) != half:
			stepped.emit()
	elif state == HopeVisual.State.AIR:
		_fall_speed = -_velocity.y

	_air = move_toward(_air, 1.0 if airborne else 0.0, delta * 10.0)
	var target := _target(state, facing)
	_blend = minf(_blend + delta / _definition.blend_time, 1.0)
	_pose = target if _blend >= 1.0 else _from.blend(target, smoothstep(0.0, 1.0, _blend))
	if hunch > 0.0 and state == HopeVisual.State.DASH:
		_hunch_over(hunch * smoothstep(0.0, 1.0, _blend))
	_brace = move_toward(_brace, 1.0 if bracing else 0.0, delta * 9.0)
	if _brace > 0.0:
		_brace_pose()
	_apply(delta)
	var forward := _root.global_basis.z
	_cloth.update(_velocity.x * signf(forward.x), maxf(0.0, -_velocity.y), delta)


func _change(state: int) -> void:
	var grounded := state == HopeVisual.State.IDLE or state == HopeVisual.State.RUN
	if _state == HopeVisual.State.AIR and grounded:
		_landing = 1.0
		_landing_strength = clampf(_fall_speed / 12.0, 0.25, 1.0)
	if state == HopeVisual.State.RUN:
		_phase = 0.0
	_entered = _time
	_from = _pose
	_blend = 1.0 if _state < 0 else 0.0
	_state = state


func _target(state: HopeVisual.State, facing: float) -> HopePose:
	match state:
		HopeVisual.State.RUN:
			return HopePoses.run(_phase, _definition)
		HopeVisual.State.AIR:
			return HopePoses.air(_velocity.y)
		HopeVisual.State.DASH:
			return HopePoses.dash(_time, _definition, _air)
		HopeVisual.State.WALL:
			var turned_away := _aim_left > 0.0 and signf(aim) != signf(facing)
			return HopePoses.wall(_time, -1.0 if turned_away else 1.0)
		HopeVisual.State.VICTORY:
			return HopeVictoryPose.at(_time - _entered, HopePoses.idle(_time, _root.rotation.y))
		HopeVisual.State.HELD:
			return HeldPose.at(_time - _entered, _definition)
		HopeVisual.State.THROWN:
			return ThrownPose.at(_time - _entered, down, HopePoses.idle(_time, _root.rotation.y))
	return HopePoses.idle(_time, _root.rotation.y)


func _apply(delta: float) -> void:
	_landing = move_toward(_landing, 0.0, delta / LANDING_TIME)
	var dip := sin(PI * (1.0 - _landing)) * _definition.land_dip * _landing_strength if _landing > 0.0 else 0.0
	_rig.hips.position = _pose.hips - Vector3(0, dip, 0)
	_rig.hips.rotation = _pose.hips_turn
	_rig.spine.rotation = _pose.spine + Vector3(dip, 0, 0)
	_rig.chest.rotation = _pose.chest + Vector3(dip * 0.8 - _recoil * 0.17, _aim_weight * 0.24, 0)
	_rig.head.rotation = _pose.head - Vector3(dip - _recoil * 0.11, _aim_weight * 0.24, 0)
	for index in 2:
		_rig.shoulders[index].position = _rig.shoulder_rest[index]
		_rig.shoulders[index].basis = Basis.from_euler(_pose.arms[index])
		# A fresh basis: setting rotation would keep the scale error the aim leaves, and it grows every frame.
		_rig.elbows[index].basis = Basis(Vector3.RIGHT, -_pose.elbows[index])
		_solve_leg(index)
	_rig.wrists[1].rotation.x = -_pose.wrist
	if _aim_weight > 0.0:
		_aim_cannon()
		if _state == HopeVisual.State.IDLE:
			_rig.shoulders[1].rotation.x += 0.57 * _aim_weight
			_rig.elbows[1].rotation.x -= 0.85 * _aim_weight
			_rig.wrists[1].rotation.x -= 0.32 * _aim_weight
	if maxf(tremor, _brace) > 0.0:
		_shake(maxf(tremor, _brace * 0.8 * brace_force))
	if _brace > 0.0:
		_grip_cannon()


## Lower over the dash, the eyes still ahead.
func _hunch_over(amount: float) -> void:
	_pose.spine.x += amount * 0.6
	_pose.chest.x += amount * 0.4
	_pose.head.x -= amount * 0.75
	_pose.hips.y -= amount * 0.18


## Thrown back by the blast and trembling, the free shoulder brought round to the cannon. On the ground the
## knees bend and the front foot digs in; in the air the legs swing under her.
func _brace_pose() -> void:
	var direction := (_root.global_basis.inverse() * Vector3(aim, 0, 0)).normalized()
	var barrel := atan2(direction.x, direction.z)
	var turn := barrel - 0.4
	var phase := _time * _definition.charge_shake_rate * TAU
	var quiver := Vector3(sin(phase * 1.1), sin(phase * 1.9), sin(phase * 1.45)) * _definition.brace_shake * brace_force
	var lean := _definition.brace_lean
	# The aim twists chest and head on its own; take that out.
	var twist := _aim_weight * 0.24
	_pose.hips_turn = _pose.hips_turn.lerp(Vector3(-lean * 0.3, 0, 0), _brace)
	_pose.spine = _pose.spine.lerp(Vector3(-lean * 0.6, 0, 0), _brace) + quiver * _brace * 0.5
	# The shoulders stay over the cannon while the rest goes back, and the chin comes down.
	_pose.chest = _pose.chest.lerp(Vector3(-lean * 0.1, turn - twist, 0), _brace) + quiver * _brace
	_pose.head = _pose.head.lerp(Vector3(lean * 0.8, barrel - turn + twist, 0), _brace)
	var grounded := _state == HopeVisual.State.IDLE
	if not grounded and _state != HopeVisual.State.AIR:
		return
	var height := _pose.hips.y - _definition.brace_crouch if grounded else _pose.hips.y + sin(_time * 5.0) * 0.025
	var hips := Vector3(quiver.y * 0.4, height + quiver.x * 0.4, -0.18)
	_pose.hips = _pose.hips.lerp(hips, _brace)
	var back := Vector3(-0.2, 0.17, -0.28) if grounded else Vector3(-0.17, 0.48, -0.3)
	var front := Vector3(0.2, 0.17, 0.36) if grounded else Vector3(0.17, 0.32, 0.3)
	_pose.feet[0] = _pose.feet[0].lerp(back, _brace)
	_pose.feet[1] = _pose.feet[1].lerp(front, _brace)
	_pose.soles = _pose.soles.lerp(Vector2.ZERO if grounded else Vector2(0.75, 0.45), _brace)


## Two bone inverse kinematics: the free hand holds the cannon by its forearm, from below.
func _grip_cannon() -> void:
	var shoulder := _rig.shoulders[1]
	var elbow := _rig.elbows[1]
	var rest := elbow.position
	var upper := rest.length()
	var hold := _rig.elbows[0].global_position.lerp(_rig.muzzle.global_position, 0.45) + Vector3(0, -0.07, 0)
	var target := _rig.chest.to_local(hold) - shoulder.position
	var reach := clampf(target.length(), 0.15, upper + GRIP_FOREARM - 0.005)
	var along := target.normalized()
	# The elbow points out and down.
	var pole := Vector3(0.7, -1.0, -0.2)
	var out := (pole - along * pole.dot(along)).normalized()
	var near := (upper * upper - GRIP_FOREARM * GRIP_FOREARM + reach * reach) / (2.0 * reach)
	var joint := along * near + out * sqrt(maxf(upper * upper - near * near, 0.0))
	var lift := Quaternion(rest.normalized(), joint.normalized())
	var fore := lift.inverse() * (along * reach - joint).normalized()
	shoulder.basis = Basis(shoulder.basis.get_rotation_quaternion().slerp(lift, _brace))
	elbow.basis = Basis(elbow.basis.get_rotation_quaternion().slerp(Quaternion(Vector3.DOWN, fore), _brace))
	_rig.wrists[1].rotation.x = lerpf(_rig.wrists[1].rotation.x, 0.0, _brace)


## A fast, uneven quiver of the cannon arm; whatever follows the muzzle shakes with it.
func _shake(strength: float) -> void:
	var amount := _definition.charge_shake * strength
	var phase := _time * _definition.charge_shake_rate * TAU
	var lift := (sin(phase) + sin(phase * 1.7) * 0.5) * amount
	_rig.shoulders[0].basis = _rig.shoulders[0].basis * Basis(Vector3.RIGHT, lift)
	_rig.elbows[0].basis = _rig.elbows[0].basis * Basis(Vector3.BACK, sin(phase * 1.3) * amount)


## Levels the right arm along the stage, whatever the body is doing.
func _aim_cannon() -> void:
	var direction := (_root.global_basis.inverse() * Vector3(aim, 0, 0)).normalized()
	# Fold the upper arm on recoil, cancelling that bend at the elbow to keep the muzzle level.
	var bend := 0.18 + 0.46 * _recoil
	var wanted := Basis(Vector3.UP, atan2(direction.x, direction.z)) * Basis(Vector3.RIGHT, -PI / 2.0 + bend)
	var chain := _rig.hips.basis * _rig.spine.basis * _rig.chest.basis
	var shoulder := _rig.shoulders[0]
	var from := shoulder.basis.get_rotation_quaternion()
	var to := (chain.inverse() * wanted).get_rotation_quaternion()
	shoulder.basis = Basis(from.slerp(to, _aim_weight))
	shoulder.position = _rig.shoulder_rest[0] - chain.inverse() * direction * _recoil * 0.04
	var barrel := Basis(Vector3.RIGHT, -bend) * Basis(Vector3.UP, -0.65 * aim)
	_rig.elbows[0].basis = _rig.elbows[0].basis.slerp(barrel, _aim_weight)


## Two bone inverse kinematics: bends the knee so the ankle reaches its target.
func _solve_leg(index: int) -> void:
	const THIGH := HopeRig.THIGH
	const SHIN := HopeRig.SHIN
	var thigh := _rig.thighs[index]
	var to := _rig.hips.transform.affine_inverse() * _pose.feet[index] - thigh.position
	var down := Vector2(to.x, to.y).length()
	var reach := clampf(Vector2(down, to.z).length(), 0.15, THIGH + SHIN - 0.002)
	var lead := acos(clampf((THIGH * THIGH + reach * reach - SHIN * SHIN) / (2.0 * THIGH * reach), -1.0, 1.0))
	var knee := PI - acos(clampf((THIGH * THIGH + SHIN * SHIN - reach * reach) / (2.0 * THIGH * SHIN), -1.0, 1.0))
	thigh.basis = Basis(Vector3.BACK, atan2(to.x, -to.y)) * Basis(Vector3.RIGHT, -(atan2(to.z, down) + lead))
	_rig.knees[index].basis = Basis(Vector3.RIGHT, knee)
	var side := -1.0 if index == 0 else 1.0
	var sole := Basis(Vector3.UP, side * _pose.turnout) * Basis(Vector3.RIGHT, _pose.soles[index])
	var parent := _rig.hips.basis * thigh.basis * _rig.knees[index].basis
	_rig.ankles[index].basis = parent.inverse() * sole
