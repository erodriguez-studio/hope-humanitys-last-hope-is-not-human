class_name Spinner
extends Enemy
## A bladed drone at chest height: it spins up, dashes straight through where Hope was and rests
## before the next pass. Once committed, a hit does not stop it.

## Room the blades keep from walls.
const REACH := 0.45

var _home_y: float


func _ready() -> void:
	super()
	_home_y = position.y
	_cooldown = ConfigService.spinner.cooldown * 0.5


func _create_visual() -> EnemyVisual:
	return SpinnerVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(0.8, 0.6, 1.0)


func _flinches() -> bool:
	return visual.state != EnemyVisual.State.ATTACK


func _think(delta: float) -> void:
	var values := ConfigService.spinner
	var spinner := visual as SpinnerVisual
	if visual.state == EnemyVisual.State.ATTACK:
		# The rest is counted from the end of the attack.
		_cooldown = values.cooldown
		if visual.time < values.attack_windup - values.aim_lock:
			_aim()
		elif visual.time >= values.attack_windup and visual.time < values.attack_windup + spinner.dash_time:
			_dash(delta)
		return
	var level := _return_to_height(delta)
	_set_state(EnemyVisual.State.IDLE)
	if not _detects():
		return
	visual.facing = 1.0 if _to_target().x >= 0.0 else -1.0
	if level and _cooldown <= 0.0:
		visual.play(EnemyVisual.State.ATTACK)
		_aim()


## Points the dash at Hope, level when both stand on the same floor, and sets how long it lasts.
func _aim() -> void:
	var values := ConfigService.spinner
	var to := _hope_chest() - global_position
	var side := 1.0 if to.x >= 0.0 else -1.0
	var limit := deg_to_rad(values.dash_angle)
	var angle := clampf(atan2(to.y, absf(to.x)), -limit, limit)
	visual.facing = side
	visual.aim = Vector2(cos(angle) * side, sin(angle))
	(visual as SpinnerVisual).dash_time = minf(Vector2(to.x, to.y).length() + values.dash_overshoot,
		values.dash_range) / values.dash_speed


func _dash(delta: float) -> void:
	var values := ConfigService.spinner
	var direction := Vector3(visual.aim.x, visual.aim.y, 0)
	var step := direction * values.dash_speed * delta
	if _blocked(step + direction * REACH):
		# Stops short at a wall or the floor.
		(visual as SpinnerVisual).dash_time = visual.time - values.attack_windup
		return
	position += step


## True once it is back at its flying height, or as near as the stage lets it.
func _return_to_height(delta: float) -> bool:
	if is_equal_approx(position.y, _home_y):
		return true
	var next := move_toward(position.y, _home_y, ConfigService.spinner.return_speed * delta)
	var rise := next - position.y
	if _blocked(Vector3(0, rise + signf(rise) * REACH, 0)):
		_home_y = position.y
		return true
	position.y = next
	return false


func _blocked(offset: Vector3) -> bool:
	return not _ray(offset).is_empty()


func _ray(offset: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + offset, 1, [target.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query)


## It falls to whatever is under it; over a pit it just drops out of view.
func _die() -> void:
	var hit := _ray(Vector3.DOWN * 8.0)
	(visual as SpinnerVisual).drop = 8.0 if hit.is_empty() else global_position.y - (hit["position"] as Vector3).y - SpinnerVisual.CLEARANCE
