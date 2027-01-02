class_name Arclight
extends BossFight
## ARCLIGHT's fight: it owns the floor. It electrifies it in strips that alternate, throws an arc of
## lightning from one end of the room to the other, low or high, and charges.

enum Attack { FLOOR, ARC, CHARGE }

var _to_x := 0.0
## Whether the first arc of the volley is the high one.
var _high_first := false


func _create_visual() -> EnemyVisual:
	return ArclightVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(1.7 * size, 3.9 * size, 1.0)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _stand(attack: int) -> Vector3:
	return _far_end(1.6) if attack == Attack.ARC else Vector3.INF


func _strikes(attack: int) -> int:
	match attack:
		Attack.FLOOR:
			return int(v("floor_waves"))
		Attack.ARC:
			return int(v("arc_count"))
	return 1


func _prepare(attack: int) -> void:
	_face()
	_high_first = randf() < 0.5
	if attack == Attack.CHARGE:
		_to_x = arena_right - 1.6 if visual.facing > 0.0 else arena_left + 1.6
		_hold()


func _drive(attack: int, delta: float) -> void:
	if attack != Attack.CHARGE or not _held():
		return
	if not _rush(_to_x, v("charge_speed"), delta):
		return
	_release_hold()
	crashed.emit()


func _strike_now(attack: int, index: int) -> void:
	var color := look().tone("energy")
	match attack:
		Attack.FLOOR:
			var count := int(v("floor_sections"))
			var width := (arena_right - arena_left - 0.5) / count
			for section in count:
				if section % 2 != index % 2:
					continue
				var area := Rect2(arena_left + 0.25 + width * section + 0.15, floor_y, width - 0.3, 0.5)
				_hazard(ArclightFloor.new(area, v("floor_warn"), v("floor_active"), v("floor_damage"), color, target))
		Attack.ARC:
			var high := (index % 2 == 0) == _high_first
			var y := floor_y + v("arc_high" if high else "arc_low")
			var from := Vector3(position.x + visual.facing * v("size"), y, 0)
			var end := Vector3(arena_right - 0.2 if visual.facing > 0.0 else arena_left + 0.3, y, 0)
			_hazard(BeamHazard.new(from, end, end, v("arc_warn"), v("arc_active"), 0.1, v("arc_damage"), color, target))
			_flare(from, 0.35, v("arc_warn"), color)
