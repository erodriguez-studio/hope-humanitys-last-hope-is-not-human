class_name Blaster
extends Enemy
## Holds its ground at a distance and fires plasma straight ahead, backing away when Hope closes in.
## Its side locks before the shot leaves, and the shot can be jumped.

## Share of the windup during which it still turns after Hope.
const LOCK := 0.6


func _create_visual() -> EnemyVisual:
	return BlasterVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(0.7, 1.8, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 0.9, 0)


func _think(delta: float) -> void:
	var values := ConfigService.blaster
	if visual.state == EnemyVisual.State.ATTACK:
		if visual.time < values.aim_windup * LOCK:
			_face_target()
		return
	var to := _to_target()
	if not _detects() or absf(to.y - 0.95) > 4.0:
		_set_state(EnemyVisual.State.IDLE)
		return
	_face_target()
	if _cooldown <= 0.0:
		visual.play(EnemyVisual.State.ATTACK)
		_cooldown = visual.attack_time() + values.attack_cooldown
	elif absf(to.x) < values.keep_distance and _can_walk(-visual.facing, 0.5):
		_set_state(EnemyVisual.State.MOVE)
		position.x -= visual.facing * values.move_speed * delta
	else:
		_set_state(EnemyVisual.State.IDLE)


## Turns to Hope's side. The cannon never tilts: its shot flies level.
func _face_target() -> void:
	var to := _to_target()
	if to.x != 0.0:
		visual.facing = signf(to.x)
	visual.aim = Vector2(visual.facing, 0)
