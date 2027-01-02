class_name StockpileCrate
extends Enemy
## A container STOCKPILE leaves where it lands: solid to stand on and hide behind, and shot apart.

const SOLID := 0.86

var durability := 4.0
var scrap: EnemyPalette
var _solid := StaticBody3D.new()
var _box := CollisionShape3D.new()


func _ready() -> void:
	super()
	var shape := BoxShape3D.new()
	shape.size = Vector3(SOLID, SOLID, 1.0)
	_box.shape = shape
	_box.position.y = SOLID / 2.0
	# Solid only once Hope is clear of it, so it never traps her inside.
	_box.disabled = true
	_solid.add_child(_box)
	add_child(_solid)


func _think(_delta: float) -> void:
	if not _box.disabled:
		return
	var to := target.global_position - global_position
	_box.disabled = absf(to.x) < SOLID / 2.0 + 0.4 and to.y < SOLID


func _create_visual() -> EnemyVisual:
	var result := StockpileCrateVisual.new()
	result.scrap = scrap
	result.durability = durability
	return result


func _flinches() -> bool:
	return false


## A little bigger than what is solid, so shots reach it before the wall of its side does.
func _hitbox_size() -> Vector3:
	return Vector3(1.0, 0.96, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 0.46, 0)


func _contact_damage() -> float:
	return 0.0


func _die() -> void:
	_box.set_deferred("disabled", true)
