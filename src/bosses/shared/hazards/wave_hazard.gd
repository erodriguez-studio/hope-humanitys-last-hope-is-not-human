class_name WaveHazard
extends BossHazard
## A wave running along the arena, to be jumped.

const SIZE := Vector2(0.5, 0.8)

var speed: float
var reach: float
var _from := 0.0
var _x := 0.0
var _floor := 0.0


## `side` is -1 or 1; it dies after `distance`.
func _init(at: Vector3, side: float, pace: float, distance: float, amount: float, tint: Color, hope: Player) -> void:
	super()
	_x = at.x
	_from = at.x
	_floor = at.y
	speed = pace * side
	reach = distance
	damage = amount
	color = tint
	target = hope


func _ready() -> void:
	for index in 3:
		var height := SIZE.y * (1.0 - index * 0.25)
		var slab := Shapes.box(self, Vector3(0.12, height, 0.9 - index * 0.2),
			Vector3(-signf(speed) * index * 0.18, height / 2.0, 0), CelMaterials.beam(color, 0.25))
		slab.rotation.z = -signf(speed) * 0.25
	global_position = Vector3(_x, _floor, 0)


func _physics_process(delta: float) -> void:
	_x += speed * delta
	global_position.x = _x
	strike(Rect2(_x - SIZE.x / 2.0, _floor, SIZE.x, SIZE.y))
	if absf(_x - _from) > reach:
		queue_free()
