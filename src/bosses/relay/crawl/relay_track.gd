extends RefCounted
## The way round the arena RELAY crawls: floor, right wall, roof and left wall, with rounded corners. A
## place on it is the distance run from the start of the floor, which grows to the right along the floor.

var _room: Rect2
var _corner: float
## Of the straight part of the floor or roof, of a wall, and of a corner.
var _flat: float
var _tall: float
var _bend: float


## `room` in world X and Y, its foot on the floor.
func _init(room: Rect2, corner: float) -> void:
	_room = room
	_corner = corner
	_flat = room.size.x - corner * 2.0
	_tall = room.size.y - corner * 2.0
	_bend = corner * PI / 2.0


func length() -> float:
	return (_flat + _tall + _bend * 2.0) * 2.0


## Where it holds on at `run`, and the normal of the surface there.
func at(run: float) -> Array[Vector3]:
	var half := length() / 2.0
	run = fposmod(run, length())
	# The second half is the first turned upside down around the middle of the room.
	var over := run >= half
	if over:
		run -= half
	var low := _room.position
	var right := _room.end.x
	var point: Vector2
	var normal := Vector2.DOWN
	if run < _flat:
		point = Vector2(low.x + _corner + run, low.y)
		normal = Vector2(0, 1)
	elif run < _flat + _bend:
		normal = Vector2(0, 1).rotated((run - _flat) / _corner)
		point = Vector2(right - _corner, low.y + _corner) - normal * _corner
	elif run < _flat + _bend + _tall:
		normal = Vector2(-1, 0)
		point = Vector2(right, low.y + _corner + run - _flat - _bend)
	else:
		normal = Vector2(-1, 0).rotated((run - _flat - _bend - _tall) / _corner)
		point = Vector2(right - _corner, _room.end.y - _corner) - normal * _corner
	if over:
		point = _room.get_center() * 2.0 - point
		normal = -normal
	return [Vector3(point.x, point.y, 0), Vector3(normal.x, normal.y, 0)]


## The place on it for something at `point` on the surface of `normal`.
func run_at(point: Vector3, normal: Vector3) -> float:
	var half := length() / 2.0
	var middle := _room.get_center()
	# Seen from the floor or the right wall.
	var over := normal.y < -0.5 or normal.x > 0.5
	var from := Vector2(point.x, point.y)
	if over:
		from = middle * 2.0 - from
	var run: float
	if absf(normal.y) > absf(normal.x):
		run = clampf(from.x - _room.position.x - _corner, 0.0, _flat)
	else:
		run = _flat + _bend + clampf(from.y - _room.position.y - _corner, 0.0, _tall)
	return run + half if over else run
