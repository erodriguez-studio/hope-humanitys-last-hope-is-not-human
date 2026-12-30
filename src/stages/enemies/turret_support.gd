class_name TurretSupport
## The independent, non-colliding stand under ground turrets.

const SETBACK := -0.9
const STAND := preload("res://scenes/stages/enemies/turret_support/stand.tscn")


static func stand(parent: Node3D, at: Vector3, width: float, height: float) -> void:
	var support: Node3D = STAND.instantiate()
	support.position = at + Vector3(0, 0, SETBACK)
	# Match the original foot plate envelope and deck elevation.
	support.scale = Vector3(width + 0.34, height, width * 0.75 + 0.14)
	parent.add_child(support)
