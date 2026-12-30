class_name Worker
extends Enemy
## Walks toward Hope, never off a ledge, and punches at close range.


func _create_visual() -> EnemyVisual:
	return WorkerVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(0.7, 1.8, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 0.9, 0)


func _think(delta: float) -> void:
	if visual.state == EnemyVisual.State.ATTACK:
		return
	var values := ConfigService.worker
	var to := _to_target()
	if not _detects() or absf(to.y - 0.95) > 2.0:
		_set_state(EnemyVisual.State.IDLE)
		return
	visual.facing = signf(to.x)
	visual.aim = Vector2(visual.facing, 0)
	if absf(to.x) <= values.attack_range:
		if _cooldown <= 0.0:
			_cooldown = values.attack_cooldown
			visual.play(EnemyVisual.State.ATTACK)
		else:
			_set_state(EnemyVisual.State.IDLE)
	elif _floor_ahead(visual.facing):
		_set_state(EnemyVisual.State.MOVE)
		position.x += visual.facing * values.move_speed * delta
	else:
		_set_state(EnemyVisual.State.IDLE)


func _floor_ahead(side: float) -> bool:
	var from := global_position + Vector3(side * 0.5, 0.3, 0)
	var ray := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 0.8, 1, [target.get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _on_struck() -> void:
	var to := _to_target()
	if to.x * visual.facing > 0.0 and absf(to.x) <= ConfigService.worker.attack_range + 0.3 and absf(to.y - 0.95) < 1.5:
		target.hurt(ConfigService.worker.attack_damage, global_position.x)
