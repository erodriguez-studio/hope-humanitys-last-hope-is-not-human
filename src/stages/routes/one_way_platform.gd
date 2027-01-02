class_name OneWayPlatform
extends StaticBody3D
## A thin deck that is jumped up through from below and stood on from above.

## How far under the top Hope's feet may be while she is standing on its edge.
const GRIP := 0.15

var follow: Player

var _top: float
var _shape := CollisionShape3D.new()


## `rect` is left, top, width, thickness.
func _init(rect: Rect2) -> void:
	_top = rect.position.y
	position = Vector3(rect.position.x + rect.size.x / 2.0, _top - rect.size.y / 2.0, 0.0)
	var box := BoxShape3D.new()
	box.size = Vector3(rect.size.x, rect.size.y, 3.0)
	_shape.shape = box
	add_child(_shape)
	# Decides before Hope moves.
	process_physics_priority = -10


func _physics_process(_delta: float) -> void:
	if follow == null:
		return
	var feet := follow.position.y
	_shape.disabled = feet < _top - GRIP or (follow.velocity.y > 0.1 and feet < _top)
