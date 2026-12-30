class_name ArmCannon
extends Node3D
## Hope's arm cannon: holding Shoot charges, releasing fires the level reached.
## Add it under the player body and call `update` once per physics frame.

var shooter: CollisionObject3D
var visual: HopeVisual
var _effect := ChargeEffect.new()
var _sound := ShotSound.new()
var _charge: float
var _charging: bool
var _pending: ShotDefinition
## Shots still flying, to apply the `max_alive` of each level.
var _alive: Array[Shot] = []


func _ready() -> void:
	_effect.visual = visual
	add_child(_effect)
	add_child(_sound)


func update(aim: float, delta: float) -> void:
	if Input.is_action_just_pressed("shoot"):
		_charging = true
		_charge = 0.0
	if _charging:
		if Input.is_action_pressed("shoot"):
			_charge += delta
			visual.shoot(aim, 0.05)
		else:
			_release(aim)


## Read the muzzle only after the animator has posed the arm for this physics tick.
func after_pose(delta: float) -> void:
	if _pending != null:
		_fire(_pending)
		_pending = null
	if _charging:
		_effect.animate(_charge, delta)


func reset() -> void:
	_pending = null
	_charging = false
	_charge = 0.0
	_effect.reset()


## The highest charge level reached.
func _reached() -> ShotDefinition:
	var result := ConfigService.shots[0]
	for shot in ConfigService.shots:
		if _charge >= shot.charge_time:
			result = shot
	return result


func _release(aim: float) -> void:
	var definition := _reached()
	reset()
	_alive = _alive.filter(func(shot: Variant) -> bool: return is_instance_valid(shot))
	var same_level := _alive.filter(func(shot: Shot) -> bool: return shot.definition == definition and not shot.leaving)
	if definition.max_alive > 0 and same_level.size() >= definition.max_alive:
		return
	_pending = definition
	visual.shoot(aim, 0.3, 0.36 + minf(definition.level, 2) * 0.32)


func _fire(definition: ShotDefinition) -> void:
	var shot := Shot.new()
	shot.definition = definition
	shot.direction = visual.aim_direction()
	shot.shooter = shooter.get_rid()
	shooter.get_parent().add_child(shot)
	shot.launch(shooter.global_position, visual.muzzle.global_position)
	_alive.append(shot)
	_sound.fire(definition.id)
