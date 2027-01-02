class_name Dynamo
extends Enemy
## Floats low and drifts toward Hope, throwing slow balls of electricity that close off the stage.
## A hit does not interrupt its attack.

func _create_visual() -> EnemyVisual:
	return DynamoVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(1.0, 1.0, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, ConfigService.dynamo.hover_height, 0)


## Hits only make it blink while it attacks.
func _flinches() -> bool:
	return visual.state != EnemyVisual.State.ATTACK


func _think(delta: float) -> void:
	var values := ConfigService.dynamo
	if visual.state == EnemyVisual.State.ATTACK:
		# It follows her until the ball leaves.
		if visual.time < values.charge_windup:
			_aim()
		return
	var to := _to_target()
	if not _detects() or absf(to.y - 0.95) > 4.0:
		_set_state(EnemyVisual.State.IDLE)
		return
	_aim()
	var gap := absf(to.x)
	if _cooldown <= 0.0:
		visual.play(EnemyVisual.State.ATTACK)
		_cooldown = visual.attack_time() + values.attack_cooldown
	elif gap > values.hold_range and not _walled(visual.facing):
		_set_state(EnemyVisual.State.MOVE)
		position.x += visual.facing * values.move_speed * delta
	else:
		_set_state(EnemyVisual.State.IDLE)


## From the ball itself to Hope's upper chest, so its straight flight goes through it.
func _aim() -> void:
	var to := _to_target()
	if to.x != 0.0:
		visual.facing = signf(to.x)
	var ball := (visual as DynamoVisual).orb.global_position
	var from_ball := _hope_chest() - ball
	var limit := deg_to_rad(ConfigService.dynamo.aim_limit)
	var angle := clampf(atan2(from_ball.y, maxf(from_ball.x * visual.facing, 0.4)), -limit, limit)
	visual.aim = Vector2(cos(angle) * visual.facing, sin(angle))


## A wall at its height; it floats over pits.
func _walled(side: float) -> bool:
	var from := global_position + _hitbox_center()
	var ray := PhysicsRayQueryParameters3D.create(from, from + Vector3(side * 0.9, 0, 0), 1, [target.get_rid()])
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
