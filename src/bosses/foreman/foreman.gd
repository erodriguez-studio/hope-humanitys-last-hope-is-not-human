class_name Foreman
extends BossFight
## FOREMAN's fight: one thing above, one up close and one across the floor. Presses fall on Hope, its
## welder runs a seam of sparks from one end of the room and, from there too, it lets loose small fast
## robots that run the floor and burst.

enum Attack { PRESS, WELD, DROP }

## Robots of the volley under way.
var _robots := 0


func _create_visual() -> EnemyVisual:
	return ForemanVisual.new()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(2.3 * size, 4.2 * size, 1.0)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


func _stand(attack: int) -> Vector3:
	return Vector3.INF if attack == Attack.PRESS else _far_end(1.9)


func _strikes(attack: int) -> int:
	match attack:
		Attack.PRESS:
			return int(v("press_count"))
		Attack.WELD:
			return 1
	_robots = int(v("robot_count"))
	return _robots


func _prepare(attack: int) -> void:
	_face()
	var color := look().tone("energy")
	match attack:
		Attack.PRESS:
			if absf(_gap()) < v("slam_range"):
				var width := v("slam_range") - 0.8
				_zone(position.x + visual.facing * (0.8 + width / 2.0), width, 1.8, t("windup"), 0.2, v("slam_damage"), color)
		Attack.DROP:
			_flare(position + Vector3(visual.facing * 1.3, 2.4, 0.9) * v("size"), 0.5, t("windup"), color)


func _strike_now(attack: int, _index: int) -> void:
	match attack:
		Attack.PRESS:
			_drop_press()
		Attack.WELD:
			_weld()
		Attack.DROP:
			_release_robot()


func _drop_press() -> void:
	var spot := _hope_spot()
	var press := BlastHazard.new(spot + Vector3(0, ceiling - 0.3, 0), spot, v("press_radius"), v("press_fall"), 0.0,
		v("press_damage"), look().tone("energy"), target)
	press.drawing = ForemanPressBlock.build(look().palette)
	press.burst.connect(func(_at: Vector3) -> void: crashed.emit())
	_hazard(press)


## The seam erupts piece by piece from in front of it to the other wall.
func _weld() -> void:
	var x := position.x + visual.facing * 2.2
	var index := 0
	while x > arena_left + 0.6 and x < arena_right - 0.4:
		_zone(x, 1.2, v("weld_height"), v("weld_warn") + index * v("weld_step"), 0.22, v("weld_damage"),
			look().tone("energy"))
		x += visual.facing * 1.3
		index += 1


func _release_robot() -> void:
	var robot := ForemanRobot.new()
	robot.target = target
	robot.top_level = true
	robot.position = Vector3(position.x + visual.facing * 2.0, floor_y, 0)
	robot.side = visual.facing
	robot.stop_x = arena_right - 0.5 if visual.facing > 0.0 else arena_left + 0.7
	robot.speed = v("robot_speed")
	robot.damage = v("robot_damage")
	robot.durability = v("robot_health")
	robot.scrap = look().palette
	_hazard(robot)
