class_name BulwarkVisual
extends EnemyVisual
## BULWARK: a siege mech behind a tower shield, with a mortar on its back. Faces +Z. ATTACK plays the
## `attack` chosen before it.

enum Attack { BASH, CHARGE, MORTAR }

## Into DEATH, when it blows apart: first the shield falls and it drops to its knees.
const BLAST_AT := 1.9

var attack := Attack.BASH
## Shells of the next volley.
var shells := 3
## Seconds into ATTACK where the pose waits until this is set back below zero.
var hold_at := -1.0
var rig: BulwarkRig
## Holds the whole rig.
var body: Node3D
var _wreck: EnemyWreck
## The small blasts already set off while it dies.
var _popped := 0


## Names of its attacks, in the order of `Attack`.
func attack_names() -> Array[String]:
	var names: Array[String] = []
	for key: String in Attack.keys():
		names.append(key.capitalize())
	return names


func _ready() -> void:
	definition = ConfigService.bulwark
	scale = Vector3.ONE * ConfigService.bulwark.size
	shells = int(ConfigService.bulwark.mortar_shells)
	palette = EnemyPalette.new("bulwark", "boss")
	body = Node3D.new()
	add_child(body)
	rig = BulwarkRig.new(body)
	BulwarkModel.build(rig, palette)
	_pose(0.0)


func advance(delta: float) -> void:
	if state == State.ATTACK and hold_at >= 0.0:
		delta = clampf(hold_at - time, 0.0, delta)
	super(delta)


## Whether the shield is up in front of it.
func guarding() -> bool:
	if state == State.DEATH:
		return false
	if state != State.ATTACK:
		return true
	var values := ConfigService.bulwark
	match attack:
		Attack.BASH:
			return time < values.bash_windup + 0.1
		Attack.CHARGE:
			return time < values.charge_windup + values.charge_time
	return time < values.mortar_windup * 0.35 or time > attack_time() - values.mortar_recover * 0.4


## Where the shells leave from, in the world.
func mortar_mouth() -> Vector3:
	return rig.mortar.global_transform * BulwarkModel.MORTAR_MOUTH


## What its health panel frames, and how tall a square.
func portrait_point() -> Vector3:
	return rig.head.global_position + Vector3(0.08, 0.08, 0)


func portrait_framing() -> float:
	return 0.72 * ConfigService.bulwark.size


## The shield lands, it meets the wall, or a shell leaves.
func strike_times() -> PackedFloat32Array:
	var values := ConfigService.bulwark
	if attack == Attack.BASH:
		return PackedFloat32Array([values.bash_windup])
	if attack == Attack.CHARGE:
		return PackedFloat32Array([values.charge_windup + values.charge_time])
	var times := PackedFloat32Array()
	for index in shells:
		times.append(values.mortar_windup + index * values.mortar_interval)
	return times


func attack_time() -> float:
	var values := ConfigService.bulwark
	if attack == Attack.BASH:
		return values.bash_windup + values.bash_recover
	if attack == Attack.CHARGE:
		return values.charge_windup + values.charge_time + values.charge_stun + values.charge_recover
	return values.mortar_windup + shells * values.mortar_interval + values.mortar_recover


func _start_death() -> void:
	_popped = 0


func _end_death() -> void:
	if _wreck != null:
		_wreck.restore()
		_wreck = null


func _pose(_delta: float) -> void:
	if state != State.DEATH or time < BLAST_AT:
		BulwarkAnimator.pose(self)
		if state == State.DEATH:
			_cook_off()
		return
	if _wreck == null:
		_wreck = EnemyWreck.new(self, body)
		effect.explode(Vector3(0, 1.1, 0), 2.0, palette.armor)
		effect.boom()
	_wreck.pose(time - BLAST_AT, definition.death_time + definition.smoke_time - BLAST_AT)
	palette.set_alert(0.0)
	palette.set_power(0.0)


## The shells left in its magazine going off before it does.
func _cook_off() -> void:
	const AT: Array[float] = [0.75, 1.15, 1.4, 1.65]
	while _popped < AT.size() and time >= AT[_popped]:
		var side := -0.4 if _popped % 2 == 0 else 0.35
		effect.explode(Vector3(side * facing, 1.5 - _popped * 0.18, 0.4), 0.7, palette.frame)
		_popped += 1
