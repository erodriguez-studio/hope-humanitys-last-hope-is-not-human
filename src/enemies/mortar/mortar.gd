class_name Mortar
extends Enemy
## Heavy artillery: it lobs bombs at where Hope stands, cannot hit what is right under it and backs
## off to get its range back. It never flinches, and takes more damage while it reloads.


func _create_visual() -> EnemyVisual:
	return MortarVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(2.4, 1.3, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 0.95, 0)


func _flinches() -> bool:
	return false


func take_damage(amount: float) -> void:
	super(amount * (ConfigService.mortar.open_damage if (visual as MortarVisual).exposed() else 1.0))


func _think(delta: float) -> void:
	var values := ConfigService.mortar
	if visual.state == EnemyVisual.State.ATTACK:
		# The spot is taken as the bomb leaves, and marked.
		if visual.time < values.aim_windup:
			(visual as MortarVisual).mark = _ground_under_target()
		return
	var to := _to_target()
	if not _detects() or absf(to.y - 0.95) > 4.0:
		_set_state(EnemyVisual.State.IDLE)
		return
	if to.x != 0.0:
		visual.facing = signf(to.x)
	visual.aim = Vector2(visual.facing, 0)
	var gap := absf(to.x)
	if gap < values.min_range:
		_step(-visual.facing, delta)
	elif _cooldown <= 0.0:
		(visual as MortarVisual).mark = _ground_under_target()
		visual.play(EnemyVisual.State.ATTACK)
		_cooldown = visual.attack_time() + values.attack_cooldown
	elif gap > values.hold_range:
		_step(visual.facing, delta)
	else:
		_set_state(EnemyVisual.State.IDLE)


func _step(side: float, delta: float) -> void:
	if not _can_walk(side, 1.7):
		_set_state(EnemyVisual.State.IDLE)
		return
	_set_state(EnemyVisual.State.MOVE)
	position.x += side * ConfigService.mortar.move_speed * delta


## The floor below Hope, or her feet over a pit.
func _ground_under_target() -> Vector3:
	var feet := target.global_position
	var ray := PhysicsRayQueryParameters3D.create(feet + Vector3(0, 0.3, 0), feet + Vector3.DOWN * 12.0, 1, [target.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	var spot: Vector3 = feet if hit.is_empty() else hit.position
	spot.z = 0.0
	return spot
