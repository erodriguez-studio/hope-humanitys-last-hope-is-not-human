class_name HopeAnimator
extends RefCounted
## Picks the pose of each state, cross fades between them and layers on top the landing, the aiming
## arm with its recoil and the cloth.

## A foot touched the ground while running.
signal stepped

const LANDING_TIME := 0.22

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
var _phase: float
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
		_phase = fposmod(_phase + delta * _definition.run_cadence, 1.0)
		# A foot lands at the start of each half of the cycle.
		if int(_phase * 2.0) != half:
			stepped.emit()
	elif state == HopeVisual.State.AIR:
		_fall_speed = -_velocity.y

	var target := _target(state, facing)
	_blend = minf(_blend + delta / _definition.blend_time, 1.0)
	_pose = target if _blend >= 1.0 else _from.blend(target, smoothstep(0.0, 1.0, _blend))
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
			return HopePoses.dash(_time, _definition)
		HopeVisual.State.WALL:
			var turned_away := _aim_left > 0.0 and signf(aim) != signf(facing)
			return HopePoses.wall(_time, -1.0 if turned_away else 1.0)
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
		_rig.elbows[index].rotation = Vector3(-_pose.elbows[index], 0, 0)
		_solve_leg(index)
	_rig.wrists[1].rotation.x = -_pose.wrist
	if _aim_weight > 0.0:
		_aim_cannon()
		if _state == HopeVisual.State.IDLE:
			_rig.shoulders[1].rotation.x += 0.57 * _aim_weight
			_rig.elbows[1].rotation.x -= 0.85 * _aim_weight
			_rig.wrists[1].rotation.x -= 0.32 * _aim_weight
	if tremor > 0.0:
		_shake()


## A fast, uneven quiver of the cannon arm; whatever follows the muzzle shakes with it.
func _shake() -> void:
	var amount := _definition.charge_shake * tremor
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
