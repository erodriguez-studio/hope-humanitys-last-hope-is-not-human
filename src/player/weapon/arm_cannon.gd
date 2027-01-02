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
## Time left before the cannon can fire again.
var _wait: float
## With the Recharge chip a full charge put away with Down waits for the next press.
var _stored: ShotDefinition
## Runs on from the full charge, so the held energy keeps moving.
var _held_time: float
## This press already fired the stored shot, so a quick release fires nothing more.
var _spent: bool
## Shots still flying, to apply the `max_alive` of each level.
var _alive: Array[Shot] = []


func _ready() -> void:
	_effect.visual = visual
	add_child(_effect)
	add_child(_sound)


func update(aim: float, delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	if Input.is_action_just_pressed("shoot"):
		_charging = true
		_charge = 0.0
		_spent = _stored != null
		if _stored != null:
			var held := _stored
			_stored = null
			_effect.reset()
			_launch(aim, held)
	if _charging:
		if Input.is_action_pressed("shoot"):
			_charge += delta
			visual.shoot(aim, 0.05)
			if Input.is_action_just_pressed("store_charge"):
				_store()
		else:
			_release(aim)


## Read the muzzle only after the animator has posed the arm for this physics tick.
func after_pose(delta: float) -> void:
	if _pending != null:
		_fire(_pending)
		_pending = null
	if _charging:
		_effect.animate(_charge, delta)
	elif _stored != null:
		_held_time += delta
		_effect.animate(_held_time, delta, true)


## Cuts short the charge under way; a stored one stays.
func reset() -> void:
	_pending = null
	_stop_charging()


## Also loses the stored charge.
func clear() -> void:
	reset()
	_stored = null
	_wait = 0.0


func _stop_charging() -> void:
	_charging = false
	_charge = 0.0
	_spent = false
	_effect.reset()


## The highest charge level reached.
func _reached() -> ShotDefinition:
	var result := ConfigService.shots[0]
	for shot in ConfigService.shots:
		if _charge >= ChipLoadout.shot(shot, "charge_time"):
			result = shot
	return result


func _release(aim: float) -> void:
	var definition := _reached()
	var spent := _spent
	_stop_charging()
	if spent and definition.level == 0:
		return
	_launch(aim, definition)


## Puts a full charge away instead of firing it; letting go of Shoot then does nothing.
func _store() -> void:
	var definition := _reached()
	if not ChipLoadout.has("recharge") or definition != ConfigService.shots.back():
		return
	_stored = definition
	_held_time = _charge
	_stop_charging()


func _launch(aim: float, definition: ShotDefinition) -> void:
	if _wait > 0.0:
		return
	_alive = _alive.filter(func(shot: Variant) -> bool: return is_instance_valid(shot))
	var same_level := _alive.filter(func(shot: Shot) -> bool: return shot.definition == definition and not shot.leaving)
	if definition.max_alive > 0 and same_level.size() >= definition.max_alive:
		return
	_pending = definition
	_wait = ChipLoadout.shot(definition, "interval")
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
