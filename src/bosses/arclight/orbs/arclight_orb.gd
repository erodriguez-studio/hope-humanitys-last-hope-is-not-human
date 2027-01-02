class_name ArclightOrb
extends BossHazard
## A ball of electricity off one of its coils: it eases to the height of its lane and crosses the arena
## along it, until it touches Hope or dies out at the far wall.

const FADE := 0.35
const GROW := 1.25

var speed: float
var radius: float
## Height it flies at.
var lane: float
## Seconds it takes to reach its lane.
var settle: float
var end_x: float
var _from: Vector3
var _left := FADE
var _orb: DynamoOrb


func _init(from: Vector3, to_x: float, height: float, settling: float, pace: float, size: float, amount: float, tint: Color) -> void:
	super()
	_from = from
	end_x = to_x
	lane = height
	settle = settling
	speed = pace
	radius = size
	damage = amount
	color = tint


func _ready() -> void:
	_orb = DynamoOrb.new(color)
	add_child(_orb)
	global_position = _from
	_orb.update(GROW, 0.0)


func _physics_process(delta: float) -> void:
	_age += delta
	var side := signf(end_x - _from.x)
	var stop := end_x - side * radius
	global_position = Vector3(move_toward(global_position.x, stop, speed * delta),
		lerpf(_from.y, lane, smoothstep(0.0, settle, _age)), 0)
	if is_equal_approx(global_position.x, stop):
		_left -= delta
	if _left <= 0.0:
		queue_free()
		return
	_orb.update(GROW * _left / FADE, _age)
	if _left == FADE and EnemyShot.strikes_hope(self, global_position, global_position, radius, damage):
		queue_free()
