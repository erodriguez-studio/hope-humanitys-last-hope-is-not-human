class_name Item
extends Area3D
## An item placed in a stage, standing on the ground at its origin. It stays while it would do nothing
## for Hope, so she can come back for it.

var visual: ItemVisual
var _taken := false


func _ready() -> void:
	var definition := ConfigService.item
	var shape := SphereShape3D.new()
	shape.radius = definition.pickup_radius
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = definition.hover_height
	add_child(collision)
	visual = _create_visual()
	visual.position.y = definition.hover_height
	add_child(visual)


func _physics_process(_delta: float) -> void:
	if _taken:
		return
	for body in get_overlapping_bodies():
		if body is Player and _apply(body as Player):
			_taken = true
			visual.collect()
			ItemSound.play(get_parent(), _pitches())
			return


func _process(delta: float) -> void:
	visual.advance(delta)
	if visual.is_gone():
		queue_free()


func _create_visual() -> ItemVisual:
	return ItemVisual.new()


## True if the item was used.
func _apply(_player: Player) -> bool:
	return false


func _pitches() -> PackedFloat32Array:
	return PackedFloat32Array([660.0, 880.0, 1320.0])
