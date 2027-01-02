extends Node3D
## Capsules heal their share, the extra life adds one, and useless items stay in place.

var _failed := false


func _ready() -> void:
	var player := Player.new()
	add_child(player)
	player.set_physics_process(false)
	var expected := {"capsule_25": 6, "capsule_50": 12, "capsule_75": 18, "capsule_100": 23}
	for id: String in expected:
		player.health = 1
		var item := HealthCapsule.new(id)
		await _touch(item)
		_check(player.health == 1 + expected[id], "%s heals %d" % [id, expected[id]])
	player.heal_full()
	var spare := HealthCapsule.new("capsule_25")
	await _touch(spare)
	_check(is_instance_valid(spare), "a capsule stays while health is full")
	spare.free()
	player.lives = 1
	var lives := player.lives
	await _touch(ExtraLife.new())
	_check(player.lives == lives + 1, "the extra life adds one")
	player.lives = ConfigService.lives
	var extra := ExtraLife.new()
	await _touch(extra)
	_check(is_instance_valid(extra) and player.lives == ConfigService.lives, "lives stop at the maximum")
	extra.free()
	player.lives = 1
	_check(not player.lose_life() and player.lives == 0, "losing the last life is game over")
	get_tree().quit(1 if _failed else 0)


## Leaves the item on Hope long enough to be taken and to finish its flash.
func _touch(item: Item) -> void:
	item.position.y = 0.85 - ConfigService.item.hover_height
	add_child(item)
	await get_tree().create_timer(ConfigService.item.collect_time + 0.3).timeout


func _check(passed: bool, what: String) -> void:
	print("%s: %s" % ["PASS" if passed else "FAIL", what])
	_failed = _failed or not passed
