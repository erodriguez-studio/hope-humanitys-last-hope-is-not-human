class_name Archivist
extends BossFight
## ARCHIVIST's fight: it owns the air. It splits into three, and only the one that opens is real; sweeps
## the room with a diagonal of light from one end; and vanishes to come back over Hope and shed rounds
## to every side below it.

enum Attack { COPIES, SWEEP, TELEPORT }

## Where its core hangs over its origin.
const CORE := Vector3(0, ArchivistModel.HOVER, 0)
## Shares of the arena where it and its copies can stand.
const SPOTS: Array[float] = [0.12, 0.5, 0.88]


func _create_visual() -> EnemyVisual:
	return ArchivistVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(2.0 * size, 2.2 * size, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 2.1 * v("size"), 0)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _stand(attack: int) -> Vector3:
	return _far_end(1.6) if attack == Attack.SWEEP else Vector3.INF


func _strikes(attack: int) -> int:
	match attack:
		Attack.COPIES:
			# The first is the split itself.
			return 1 + int(v("copies_shots"))
		Attack.SWEEP:
			return 1
	return 2


func _prepare(attack: int) -> void:
	_face()
	if attack != Attack.COPIES:
		return
	var spots := SPOTS.duplicate()
	spots.shuffle()
	var real := _spot(spots[0])
	(visual as ArchivistVisual).copy_offsets = PackedFloat32Array([_spot(spots[1]) - real, _spot(spots[2]) - real])
	position.x = real
	_face()


func _strike_now(attack: int, index: int) -> void:
	var color := look().tone("energy")
	var core := position + CORE * v("size")
	match attack:
		Attack.COPIES:
			if index > 0:
				_shoot(core, _hope_chest(), v("shot_speed"), 0.22, v("copies_damage"),
					ConfigService.enemy_palette["eye"])
		Attack.SWEEP:
			var from := core + Vector3(visual.facing * 1.0, 0.2, 0)
			var far := arena_right - 0.3 if visual.facing > 0.0 else arena_left + 0.4
			_sweep(from, far, position.x + visual.facing * v("sweep_stop"), v("sweep_warn"), v("sweep_time"), 0.1,
				v("sweep_damage"), color)
		Attack.TELEPORT:
			if index == 0:
				position.x = _inside(target.global_position.x)
				_face()
				_flare(position + CORE * v("size"), 0.9, t("interval"), color)
			else:
				_burst(color)


## Rounds to every side below it.
func _burst(color: Color) -> void:
	var count := int(v("burst_shots"))
	var core := position + CORE * v("size")
	for index in count:
		var angle := PI + PI * index / (count - 1)
		_shoot(core, core + Vector3(cos(angle), sin(angle), 0), v("burst_speed"), 0.18, v("teleport_damage"), color)
