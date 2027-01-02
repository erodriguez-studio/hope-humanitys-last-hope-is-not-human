class_name Warden
extends Enemy
## A slow combat mech: machine gun bursts from afar, the flamethrower up close. Its armor turns away
## the basic shot and it never flinches.

## Share of a windup during which it still follows Hope.
const LOCK := 0.6
## Height of the weapons' joints.
const ARM_HEIGHT := 1.85


func _create_visual() -> EnemyVisual:
	return WardenVisual.new()


func _hitbox_size() -> Vector3:
	return Vector3(1.6, 2.5, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 1.25, 0)


func _flinches() -> bool:
	return false


func deflects(level: int) -> bool:
	return level < int(ConfigService.warden.min_charge_level)


func ricochet() -> void:
	(visual as WardenVisual).clang()


func _think(delta: float) -> void:
	var values := ConfigService.warden
	var warden := visual as WardenVisual
	if visual.state == EnemyVisual.State.ATTACK:
		var windup := values.flame_windup if warden.attack == WardenVisual.Attack.FLAME else values.burst_windup
		if visual.time < windup * LOCK:
			_aim(warden.attack)
		return
	var to := _to_target()
	if not _detects() or absf(to.y - 0.95) > 3.5:
		_set_state(EnemyVisual.State.IDLE)
		return
	_aim_at_target(ARM_HEIGHT, 1.0, values.aim_limit)
	var gap := absf(to.x)
	if _cooldown <= 0.0:
		warden.attack = WardenVisual.Attack.FLAME if gap <= values.flame_range else WardenVisual.Attack.BURST
		_aim(warden.attack)
		visual.play(EnemyVisual.State.ATTACK)
		_cooldown = visual.attack_time() + values.attack_cooldown
	elif gap > values.flame_range * 0.75 and _can_walk(visual.facing, 1.0):
		_set_state(EnemyVisual.State.MOVE)
		position.x += visual.facing * values.move_speed * delta
	else:
		_set_state(EnemyVisual.State.IDLE)


## Turns to Hope. The machine gun never tilts, its rounds fly level; the flamethrower follows her.
func _aim(attack: WardenVisual.Attack) -> void:
	var limit := ConfigService.warden.aim_limit
	# From the shoulder, which the jet swings on.
	_aim_at_target(ARM_HEIGHT, 0.0, limit)
	if attack == WardenVisual.Attack.BURST:
		visual.aim = Vector2(visual.facing, 0)


## A tick of the flame: it reaches from the arm out past the nozzle.
func _on_struck() -> void:
	var values := ConfigService.warden
	var warden := visual as WardenVisual
	if warden.attack != WardenVisual.Attack.FLAME:
		return
	var from := global_position + Vector3(visual.facing * 0.4, ARM_HEIGHT, 0)
	var mouth := warden.nozzle()
	var to := Vector3(mouth.x, mouth.y, 0) + Vector3(visual.aim.x, visual.aim.y, 0) * values.flame_range * 0.7
	# Against her whole height, so a jet aimed at the chest also catches her feet.
	var closest := Geometry3D.get_closest_points_between_segments(from, to,
		target.global_position + Vector3(0, 0.3, 0), target.global_position + Vector3(0, 1.5, 0))
	if closest[0].distance_to(closest[1]) < 0.35 + values.flame_width:
		target.hurt(values.flame_damage, global_position.x)
