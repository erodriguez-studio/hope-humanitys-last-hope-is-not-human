class_name Item
extends Area3D
## An item placed in a stage, standing on the ground at its origin. It stays while it would do nothing
## for Hope, so she can come back for it.

var visual: ItemVisual
var _taken := false
var _magnet := MagnetField.new()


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
	add_child(_magnet)


func _physics_process(delta: float) -> void:
	if _taken:
		_magnet.visible = false
		return
	var hope := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if hope != null:
		_magnet.pull(hope, _wanted(hope), delta)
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


## False while the item would do nothing for Hope.
func _wanted(_player: Player) -> bool:
	return true


## True if the item was used.
func _apply(_player: Player) -> bool:
	return false


func _pitches() -> PackedFloat32Array:
	return PackedFloat32Array([660.0, 880.0, 1320.0])
