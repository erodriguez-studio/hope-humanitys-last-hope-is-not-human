class_name RunnerHazard
extends BossHazard
## Something that runs straight along the arena: a ring, a wagon, a wave of light. It can warn first,
## marking its lane, then hurts what it passes over and is gone past its reach.

## What hurts, its width and height, from its foot up.
var size: Vector2
var velocity: float
var reach: float
var warn: float
## Length of the lane it marks while it warns.
var lane := 0.0
var _foot: Vector3
var _drawing: Node3D
var _mark: MeshInstance3D


## `drawing` is built by the caller around the middle of its foot, facing +X.
func _init(foot: Vector3, box: Vector2, pace: float, distance: float, amount: float, tint: Color, hope: Player,
		drawing: Node3D, warning: float = 0.0) -> void:
	super()
	_foot = foot
	size = box
	velocity = pace
	reach = distance
	damage = amount
	color = tint
	target = hope
	warn = warning
	_drawing = drawing


func _ready() -> void:
	add_child(_drawing)
	_drawing.global_position = _foot
	if velocity < 0.0:
		_drawing.rotation.y = PI
	_drawing.visible = warn <= 0.0
	if warn > 0.0 and lane > 0.0:
		_mark = Shapes.box(self, Vector3(lane, size.y, 0.05), Vector3.ZERO, CelMaterials.beam(color, 0.15))
		_mark.global_position = _foot + Vector3(signf(velocity) * lane / 2.0, size.y / 2.0, -0.6)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < warn:
		if _mark != null:
			_mark.visible = BossHazard.blink(_age / warn)
		return
	if _mark != null:
		_mark.visible = false
	_drawing.visible = true
	var run := velocity * (_age - warn)
	var at := _foot + Vector3(run, 0, 0)
	_drawing.global_position = at
	strike(Rect2(at.x - size.x / 2.0, at.y, size.x, size.y))
	if absf(run) > reach:
		queue_free()
