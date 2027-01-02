extends RefCounted
## A value that chases its target with weight: it lags, overshoots and settles.

const STEP := 1.0 / 120.0

var value := Vector3.ZERO
var speed := Vector3.ZERO
var _pull: float
var _drag: float


## `pull` is how hard it is drawn to its target and `drag` what calms it down.
func _init(pull: float, drag: float) -> void:
	_pull = pull
	_drag = drag


func chase(target: Vector3, delta: float) -> Vector3:
	var left := minf(delta, 0.1)
	while left > 0.0:
		var step := minf(left, STEP)
		speed += ((target - value) * _pull - speed * _drag) * step
		value += speed * step
		left -= step
	return value


func rest(at: Vector3) -> void:
	value = at
	speed = Vector3.ZERO
