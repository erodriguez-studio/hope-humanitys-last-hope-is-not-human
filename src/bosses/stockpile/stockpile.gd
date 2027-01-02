class_name Stockpile
extends BossFight
## STOCKPILE's fight: it takes the room away. It lobs crates that stay where they land, as cover that
## can be climbed or shot apart, rams across the room breaking them and lifts with its fork up close.

enum Attack { THROW, RAM, FORK }

var _to_x := 0.0


func _create_visual() -> EnemyVisual:
	return StockpileVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(2.1 * size, 3.2 * size, 1.0)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _choose() -> int:
	if absf(_gap()) <= v("fork_range"):
		return _pick([Attack.FORK, Attack.FORK, Attack.THROW, Attack.RAM])
	return _pick([Attack.THROW, Attack.RAM])


func _strikes(attack: int) -> int:
	if attack != Attack.THROW:
		return 1
	return int(v("throw_count"))


func _prepare(attack: int) -> void:
	_face()
	match attack:
		Attack.RAM:
			_to_x = arena_right - 1.6 if visual.facing > 0.0 else arena_left + 1.6
			_hold()
		Attack.FORK:
			var color := look().tone("energy")
			var width := v("fork_width")
			_zone(position.x + visual.facing * (1.0 + width / 2.0), width, v("fork_height"), t("windup"), 0.25,
				v("fork_damage"), color)


func _drive(attack: int, delta: float) -> void:
	if attack != Attack.RAM or not _held():
		return
	var arrived := _rush(_to_x, v("charge_speed"), delta)
	for crate in _crates():
		if absf(crate.position.x - position.x) < 1.4:
			crate.take_damage(crate.health)
	if arrived:
		_release_hold()
		crashed.emit()


func _strike_now(attack: int, index: int) -> void:
	if attack != Attack.THROW:
		return
	var spot := _hope_spot()
	spot.x = _inside(spot.x + (index - 1) * 1.5, 0.8)
	# Not on top of itself.
	if absf(spot.x - position.x) < 2.2:
		spot.x = _inside(position.x + visual.facing * 2.4, 0.8)
	var blast := BlastHazard.new(position + Vector3(visual.facing * 0.9, 3.4, 0) * v("size"), spot, 0.7, v("throw_flight"), 1.8,
		v("throw_damage"), look().tone("energy"), target)
	blast.drawing = StockpileCrateModel.build(look().palette)
	blast.burst.connect(_leave_crate)
	_hazard(blast)


## What lands stays, while there is room for it.
func _leave_crate(at: Vector3) -> void:
	var crates := _crates()
	if crates.size() >= int(v("crate_max")):
		return
	for crate in crates:
		if absf(crate.position.x - at.x) < 1.1:
			return
	var crate := StockpileCrate.new()
	crate.target = target
	crate.top_level = true
	crate.position = at
	crate.durability = v("crate_health")
	crate.scrap = look().palette
	_hazard(crate)


func _crates() -> Array[StockpileCrate]:
	var result: Array[StockpileCrate] = []
	for node: Variant in _hazards:
		if is_instance_valid(node) and node is StockpileCrate and (node as StockpileCrate).health > 0.0:
			result.append(node)
	return result
