class_name Turret
extends Enemy
## Fixed gun: turns to Hope and fires bursts. It stands on a post so that level shots can reach it.


## Outward direction of the surface it is fixed to.
var normal := Vector2(0, 1)


func _ready() -> void:
	super()
	(visual as TurretVisual).mount(normal)
	_cooldown = ConfigService.turret.fire_interval * 0.5


func _create_visual() -> EnemyVisual:
	var turret := TurretVisual.new()
	turret.scale = Vector3.ONE * ConfigService.turret.size
	return turret


func _hitbox_size() -> Vector3:
	return Vector3(0.7, 0.7, 1.0) * ConfigService.turret.size


func _hitbox_center() -> Vector3:
	return Vector3(normal.x, normal.y, 0) * 0.3 * ConfigService.turret.size


func _think(_delta: float) -> void:
	var to := _hope_chest() - global_position
	(visual as TurretVisual).tracking = _detects()
	# From the first round on, the aim holds: the whole burst goes where that one went.
	if visual.state == EnemyVisual.State.ATTACK and visual.time >= ConfigService.turret.aim_windup:
		return
	if _detects():
		visual.aim = (Vector2(to.x, to.y) - normal * TurretModel.PIVOT * ConfigService.turret.size).normalized()
		if visual.state != EnemyVisual.State.ATTACK and _cooldown <= 0.0:
			_cooldown = ConfigService.turret.fire_interval
			visual.play(EnemyVisual.State.ATTACK)
