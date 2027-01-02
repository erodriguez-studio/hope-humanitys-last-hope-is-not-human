class_name LandcrusherVisual
extends EnemyVisual
## LANDCRUSHER: a corrupted demolition unit with a claw and a hammer. Faces +Z. ATTACK plays the
## `attack` chosen before it.

enum Attack { HOOK, CHARGE, LEAP }

var attack := Attack.HOOK
## Off in a fight, where the behavior moves it: the charge then does not carry the body itself.
var lunges := true
## Seconds into ATTACK where the pose waits until this is set back below zero.
var hold_at := -1.0
var rig: LandcrusherRig
## Holds the whole rig; the charge carries it forward.
var body: Node3D
var _death: LandcrusherDeath


## Names of its attacks, in the order of `Attack`.
func attack_names() -> Array[String]:
	var names: Array[String] = []
	for key: String in Attack.keys():
		names.append(key.capitalize())
	return names


func _ready() -> void:
	definition = ConfigService.landcrusher
	scale = Vector3.ONE * ConfigService.landcrusher.size
	palette = LandcrusherPalette.new()
	body = Node3D.new()
	add_child(body)
	rig = LandcrusherRig.new(body)
	LandcrusherModel.build(rig, palette as LandcrusherPalette)
	_pose(0.0)


func advance(delta: float) -> void:
	if state == State.ATTACK and hold_at >= 0.0:
		delta = clampf(hold_at - time, 0.0, delta)
	super(delta)


## What its health panel frames, and how tall a square.
func portrait_point() -> Vector3:
	return rig.head.global_position + Vector3(0.09, 0.05, 0) * ConfigService.landcrusher.size


func portrait_framing() -> float:
	return 0.52 * ConfigService.landcrusher.size


## Between the fingers of the claw, in the world.
func claw_point() -> Vector3:
	return rig.wrist.to_global(Vector3(-0.15, -0.55, 0))


## The point of the hammer, in the world.
func hammer_point() -> Vector3:
	return rig.ram.to_global(LandcrusherRig.HAMMER_TIP - LandcrusherRig.ELBOWS[1])


## Skips what is left of the lunge: the point shoots out of the hammer at once.
func punch() -> void:
	hold_at = -1.0
	time = maxf(time, strike_times()[0] - LandcrusherAnimator.SNAP)


## The claw shuts, the hammer lands, or it comes down from a leap.
func strike_times() -> PackedFloat32Array:
	var values := ConfigService.landcrusher
	if attack == Attack.HOOK:
		return PackedFloat32Array([values.hook_windup + values.hook_reach_time])
	if attack == Attack.LEAP:
		return PackedFloat32Array([values.leap_windup + values.leap_time])
	return PackedFloat32Array([values.charge_windup + values.charge_time])


func attack_time() -> float:
	var values := ConfigService.landcrusher
	if attack == Attack.HOOK:
		return values.hook_windup + values.hook_reach_time + values.hook_hold + values.hook_recover
	if attack == Attack.LEAP:
		return values.leap_windup + values.leap_time + values.leap_hold + values.leap_recover
	return values.charge_windup + values.charge_time + values.charge_hold + values.charge_recover


func _start_death() -> void:
	_death = LandcrusherDeath.new(self)


func _end_death() -> void:
	_death.restore()
	_death = null


func _pose(_delta: float) -> void:
	if _death == null:
		LandcrusherAnimator.pose(self)
	else:
		_death.pose()
