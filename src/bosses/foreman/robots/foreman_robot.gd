class_name ForemanRobot
extends Enemy
## A robot FOREMAN lets loose: it runs the floor, fast, and bursts on Hope or where its run ends. One
## shot destroys it.

## How far over the floor Hope's feet clear it.
const CLEARANCE := 0.75
const REACH := 0.55

var side := 1.0
var speed := 11.0
var damage := 3.0
## Where its run ends.
var stop_x := 0.0
var durability := 1.0
var scrap: EnemyPalette


func _create_visual() -> EnemyVisual:
	var result := ForemanRobotVisual.new()
	result.scrap = scrap
	result.durability = durability
	result.facing = side
	return result


func _flinches() -> bool:
	return false


## Taller than it is drawn, so a shot from the ground reaches it.
func _hitbox_size() -> Vector3:
	return Vector3(0.75, 1.35, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 0.68, 0)


func _contact_damage() -> float:
	return 0.0


func _think(delta: float) -> void:
	_set_state(EnemyVisual.State.MOVE)
	position.x = move_toward(position.x, stop_x, speed * delta)
	var to := target.global_position - global_position
	if absf(to.x) < REACH and to.y < CLEARANCE and to.y > -1.0:
		target.hurt(damage, global_position.x - side)
		_burst()
	elif is_equal_approx(position.x, stop_x):
		_burst()


func _burst() -> void:
	take_damage(health)
