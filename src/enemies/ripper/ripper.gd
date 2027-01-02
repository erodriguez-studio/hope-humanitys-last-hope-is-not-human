class_name Ripper
extends Enemy
## Rushes Hope: it slashes up close or slides in low from further out. It commits to the side it
## attacks, so jumping over it leaves its back open. A slide cannot be interrupted.

var _low := false


func _create_visual() -> EnemyVisual:
	return RipperVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(1.2, 0.85, 1.0) if _low else Vector3(0.7, 1.7, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 0.42 if _low else 0.85, 0)


func _contact_damage() -> float:
	return ConfigService.ripper.slide_damage if _low else visual.definition.contact_damage


func _flinches() -> bool:
	return not (visual as RipperVisual).sliding()


func _physics_process(delta: float) -> void:
	# Low on the floor, shots pass over it.
	var low := (visual as RipperVisual).sliding()
	if low != _low:
		_low = low
		_fit_hitbox()
	super(delta)


func _think(delta: float) -> void:
	var values := ConfigService.ripper
	var ripper := visual as RipperVisual
	if visual.state == EnemyVisual.State.ATTACK:
		if ripper.sliding() and _can_walk(visual.facing, 0.7):
			position.x += visual.facing * values.slide_speed * delta
		return
	var to := _to_target()
	var rise := absf(to.y - 0.95)
	if not _detects() or rise > 2.5:
		_set_state(EnemyVisual.State.IDLE)
		return
	if to.x != 0.0:
		visual.facing = signf(to.x)
	visual.aim = Vector2(visual.facing, 0)
	var gap := absf(to.x)
	if _cooldown <= 0.0 and rise < 1.5:
		if gap <= values.slash_range:
			_attack(RipperVisual.Attack.SLASH)
			return
		if gap <= values.slide_range and gap > values.slash_range * 1.5:
			_attack(RipperVisual.Attack.SLIDE)
			return
	if gap > values.slash_range * 0.7 and _can_walk(visual.facing, 0.5):
		_set_state(EnemyVisual.State.MOVE)
		position.x += visual.facing * values.move_speed * delta
	else:
		_set_state(EnemyVisual.State.IDLE)


func _attack(attack: RipperVisual.Attack) -> void:
	(visual as RipperVisual).attack = attack
	visual.play(EnemyVisual.State.ATTACK)
	_cooldown = visual.attack_time() + ConfigService.ripper.attack_cooldown


## Only the slash: the slide hurts by touch.
func _on_struck() -> void:
	var values := ConfigService.ripper
	if (visual as RipperVisual).attack != RipperVisual.Attack.SLASH:
		return
	var to := _to_target()
	if to.x * visual.facing > -0.2 and absf(to.x) <= values.slash_range + 0.3 and absf(to.y - 0.95) < 1.6:
		target.hurt(values.slash_damage, global_position.x)
