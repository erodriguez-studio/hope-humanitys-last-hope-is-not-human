class_name Custodian
extends BossFight
## CUSTODIAN's fight: it controls the room. Its injectors lunge up close, it lobs capsules that burst
## into Workers and calls roots up under wherever Hope stands.

enum Attack { INJECT, CAPSULE, ROOTS }

var _from_x := 0.0


func _create_visual() -> EnemyVisual:
	return CustodianVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(1.9 * size, 3.8 * size, 1.0)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _choose() -> int:
	if absf(_gap()) <= v("inject_range"):
		return _pick([Attack.INJECT, Attack.INJECT, Attack.ROOTS, Attack.CAPSULE])
	return _pick([Attack.CAPSULE, Attack.ROOTS])


func _strikes(attack: int) -> int:
	return int(v("root_count")) if attack == Attack.ROOTS else 1


func _prepare(attack: int) -> void:
	_face()
	_from_x = position.x
	if attack == Attack.INJECT:
		var width := v("inject_range")
		_zone(position.x + visual.facing * (0.9 + width / 2.0), width, v("inject_height"), t("windup"), 0.25,
			v("inject_damage"), look().tone("energy"))


func _drive(attack: int, _delta: float) -> void:
	if attack != Attack.INJECT:
		return
	var share := smoothstep(t("windup") - 0.1, t("windup") + 0.15, visual.time)
	position.x = _inside(_from_x + visual.facing * v("lunge") * share)


func _strike_now(attack: int, index: int) -> void:
	match attack:
		Attack.CAPSULE:
			_lob_capsule(index)
		Attack.ROOTS:
			_hazard(CustodianRoot.new(_hope_spot().x, floor_y, v("root_warn"), v("root_active"), v("roots_damage"),
				look() as CustodianVisual, target))


func _lob_capsule(index: int) -> void:
	var spot := _hope_spot()
	spot.x = _inside(spot.x + index * 3.0 * (1.0 if spot.x < (arena_left + arena_right) / 2.0 else -1.0), 0.8)
	var capsule := BlastHazard.new(position + Vector3(-visual.facing * 0.6, 3.6, 0) * v("size"), spot, 0.8, v("capsule_flight"), 2.0,
		v("capsule_damage"), look().tone("energy"), target)
	capsule.drawing = CustodianCapsule.build(look() as CustodianVisual)
	capsule.burst.connect(func(at: Vector3) -> void:
		if health > 0.0:
			_release_worker(at, int(v("worker_max"))))
	_hazard(capsule)
