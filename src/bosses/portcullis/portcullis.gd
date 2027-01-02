class_name Portcullis
extends BossFight
## PORTCULLIS's fight: it fills the room. Its armor turns the basic shot away, so only charged ones
## hurt it while its salvos are dodged: missiles that rain on marked spots, a stomp that sends a wave
## across from one end and the chest cannon, a wide diagonal that runs the floor toward it.

enum Attack { MISSILES, STOMP, CANNON }

## Where each missile of a salvo comes down, beside Hope.
const SPREAD: Array[float] = [0.0, -2.8, 2.8, -5.6, 5.6, -1.4, 4.2, -4.2]


func _create_visual() -> EnemyVisual:
	return PortcullisVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(2.6 * size, 5.2 * size, 1.0)


func deflects(level: int) -> bool:
	return active and level < int(v("break_level"))


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _stand(attack: int) -> Vector3:
	return Vector3.INF if attack == Attack.MISSILES else _far_end(2.2)


func _strikes(attack: int) -> int:
	return int(v("missile_count")) if attack == Attack.MISSILES else 1


func _prepare(attack: int) -> void:
	_face()
	if attack == Attack.CANNON:
		_flare(position + Vector3(visual.facing * 1.4, 3.4, 0.6) * v("size"), 0.6, t("windup"), look().tone("energy"))


func _strike_now(attack: int, index: int) -> void:
	var color := look().tone("energy")
	match attack:
		Attack.MISSILES:
			_launch(index, color)
		Attack.STOMP:
			var foot := Vector3(position.x + visual.facing * 1.8 * v("size"), floor_y, 0)
			_hazard(WaveHazard.new(foot, visual.facing, v("wave_speed"), arena_right - arena_left, v("stomp_damage"),
				color, target))
			if absf(_gap()) < v("stomp_reach") and _hope_grounded():
				target.hurt(v("stomp_damage"), global_position.x)
			crashed.emit()
		Attack.CANNON:
			var from := position + Vector3(visual.facing * 1.4, 3.4, 0) * v("size")
			var far := arena_right - 0.3 if visual.facing > 0.0 else arena_left + 0.4
			_sweep(from, far, position.x + visual.facing * v("sweep_stop"), v("sweep_warn"), v("sweep_time"), 0.3,
				v("cannon_damage"), color)


func _launch(index: int, color: Color) -> void:
	var spot := _hope_spot()
	spot.x = _inside(spot.x + SPREAD[index % SPREAD.size()], 0.8)
	var pod := position + Vector3(-visual.facing * 0.6, 5.3, 0) * v("size")
	var missile := BlastHazard.new(pod, spot, v("missile_radius"), v("missile_flight"), v("missile_arc"),
		v("missiles_damage"), color, target)
	var drawing := Node3D.new()
	var b := MeshBuilder.new()
	PortcullisMissile.shape(b, look() as PortcullisVisual)
	b.build(drawing)
	missile.drawing = drawing
	missile.noses = true
	_hazard(missile)
