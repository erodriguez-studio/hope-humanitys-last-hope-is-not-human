class_name Switchman
extends BossFight
## SWITCHMAN's fight: it owns the lanes. It crosses the room at speed, grabs with its coupling up close
## and, from one end, signals wagons down a low lane to be jumped or a high one to stay under.

enum Attack { CROSS, COUPLE, SIGNAL }

var _to_x := 0.0


func _create_visual() -> EnemyVisual:
	return SwitchmanVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(1.9 * size, 3.6 * size, 1.0)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _choose() -> int:
	if absf(_gap()) <= v("couple_range"):
		return _pick([Attack.COUPLE, Attack.COUPLE, Attack.CROSS, Attack.SIGNAL])
	return _pick([Attack.CROSS, Attack.SIGNAL])


func _stand(attack: int) -> Vector3:
	return _far_end(1.7) if attack == Attack.SIGNAL else Vector3.INF


func _strikes(attack: int) -> int:
	if attack != Attack.SIGNAL:
		return 1
	return int(v("signal_count"))


func _prepare(attack: int) -> void:
	_face()
	if attack == Attack.CROSS:
		_aim_cross()
	elif attack == Attack.COUPLE:
		var width := v("couple_range") - 0.6
		_zone(position.x + visual.facing * (0.6 + width / 2.0), width, v("couple_height"), t("windup"), 0.1, 0.0,
			look().tone("energy"))


func _aim_cross() -> void:
	_to_x = arena_right - 1.6 if visual.facing > 0.0 else arena_left + 1.6
	_hold()


func _drive(attack: int, delta: float) -> void:
	if attack != Attack.CROSS or not _held():
		return
	if not _rush(_to_x, v("charge_speed"), delta):
		return
	crashed.emit()
	_release_hold()


func _strike_now(attack: int, _index: int) -> void:
	match attack:
		Attack.COUPLE:
			_couple()
		Attack.SIGNAL:
			_send_wagon()


## Catches what stands in front and throws it.
func _couple() -> void:
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	if ahead < -0.2 or ahead > v("couple_range") or to.y > v("couple_height"):
		return
	target.hurt(v("couple_damage"), global_position.x)
	if target.health > 0:
		target.release(Vector3(visual.facing * v("couple_throw"), v("couple_lift"), 0.0))
	crashed.emit()


## A wagon down one of the two lanes, its lane marked before it leaves.
func _send_wagon() -> void:
	var high := randf() < 0.5
	var color := look().tone("energy")
	var foot := Vector3(position.x + visual.facing * 2.4, floor_y + (v("signal_high") if high else 0.0), 0)
	var size := Vector2(2.2, v("wagon_height"))
	var wagon := RunnerHazard.new(foot, size, visual.facing * v("wagon_speed"), arena_right - arena_left,
		v("signal_damage"), color, target, SwitchmanWagon.build(look() as SwitchmanVisual, size), v("signal_warn"))
	wagon.lane = arena_right - arena_left - 2.5
	_hazard(wagon)
	_flare(foot + Vector3(0, size.y / 2.0, 0), 0.4, v("signal_warn"), color)
