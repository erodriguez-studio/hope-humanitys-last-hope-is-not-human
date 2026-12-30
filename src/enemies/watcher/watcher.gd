class_name Watcher
extends Enemy
## Patrols in the air and fires its laser at where Hope was while it charged.

var _home: float
var _side := -1.0


func _ready() -> void:
	super()
	_home = position.x
	_cooldown = ConfigService.watcher.fire_interval * 0.5


func _create_visual() -> EnemyVisual:
	return WatcherVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(0.8, 0.7, 1.0)


func _think(delta: float) -> void:
	var values := ConfigService.watcher
	if visual.state == EnemyVisual.State.ATTACK:
		# The aim holds still from shortly before the beam, so it can be dodged.
		if visual.time < values.aim_windup * 0.7:
			_aim()
		elif visual.time >= values.aim_windup and visual.time < values.aim_windup + values.laser_time:
			_burn()
		return
	if _detects() and _cooldown <= 0.0:
		_cooldown = values.fire_interval
		_aim()
		visual.play(EnemyVisual.State.ATTACK)
		return
	_set_state(EnemyVisual.State.MOVE)
	if absf(position.x - _home) >= values.patrol_distance / 2.0:
		_side = signf(_home - position.x)
	# It never looks away from Hope while it can see her, whichever way it flies.
	if _detects():
		_aim()
	else:
		visual.facing = _side
		visual.aim = Vector2(_side, 0)
	position.x += _side * values.patrol_speed * delta


func _aim() -> void:
	# At her chest: _to_target ends lower, at her waist.
	var to := _to_target() + Vector3(0, ConfigService.watcher.aim_height - 0.95, 0)
	visual.aim = Vector2(to.x, to.y).normalized()
	visual.facing = 1.0 if to.x >= 0.0 else -1.0


func _burn() -> void:
	var values := ConfigService.watcher
	var from := (visual as WatcherVisual).muzzle.global_position
	# The eye sticks out toward the camera; the beam is judged on the play plane.
	from.z = 0.0
	var to := from + Vector3(visual.aim.x, visual.aim.y, 0) * values.laser_range
	# Against her whole height, or a beam aimed high would miss from low angles.
	var closest := Geometry3D.get_closest_points_between_segments(from, to,
		target.global_position + Vector3(0, 0.35, 0), target.global_position + Vector3(0, 1.5, 0))
	if closest[0].distance_to(closest[1]) < 0.35 + values.laser_width:
		target.hurt(values.laser_damage, global_position.x)
