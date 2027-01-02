class_name ChorusFinalWave
extends BossHazard
## The wave its saber sends the whole length of the floor, growing as it goes: a hop at first, a full
## jump by the far wall.

const WIDTH := 0.5
## Share of its drawn height that hurts: the tip of the crescent is only light.
const BITE := 0.92

var speed: float
var reach: float
var low: float
var high: float
var _from: float
var _foot: Vector3
var _drawing: Node3D


## `side` is -1 or 1; it grows from `first` to `last` tall over `distance` and is gone.
func _init(foot: Vector3, side: float, pace: float, distance: float, first: float, last: float, amount: float,
		tint: Color, hope: Player) -> void:
	super()
	_foot = foot
	_from = foot.x
	speed = pace * side
	reach = maxf(distance, 0.1)
	low = first
	high = last
	damage = amount
	color = tint
	target = hope


func _ready() -> void:
	_drawing = ChorusFinalShapes.wave(color)
	add_child(_drawing)
	_place(low)


func _physics_process(delta: float) -> void:
	_foot.x += speed * delta
	var share := minf(absf(_foot.x - _from) / reach, 1.0)
	var height := lerpf(low, high, share)
	_place(height)
	strike(Rect2(_foot.x - WIDTH / 2.0, _foot.y, WIDTH, height * BITE))
	if share >= 1.0:
		queue_free()


func _place(height: float) -> void:
	_drawing.position = _foot
	_drawing.scale = Vector3(signf(speed) * height, height, height)
