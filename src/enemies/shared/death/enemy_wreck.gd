class_name EnemyWreck
extends RefCounted
## A model coming apart: every part drops from where it was, tumbles to the ground, lies
## there and then shrinks away.

const GRAVITY := 16.0
## Time the parts take to shrink, just before the enemy is removed.
const FADE := 0.5


class Part:
	var node: MeshInstance3D
	var parent: Node
	var rest: Transform3D
	var start: Transform3D
	var velocity: Vector3
	## Point of the part it tumbles around.
	var pivot: Vector3
	var spin_axis: Vector3
	var spin: float
	## When it reaches the ground and stops.
	var land: float


var _parts: Array[Part] = []


## Scatters every mesh under `body` into `owner`. `centred` parts tumble around their middle, for models
## whose meshes do not have their joint at the origin. With `skip_hidden`, what the model keeps hidden,
## such as an attack's beam, stays out of the wreck.
func _init(owner: Node3D, body: Node3D, centred: bool = false, skip_hidden: bool = false) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 11
	for node: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if skip_hidden and not node.is_visible_in_tree():
			continue
		var part := Part.new()
		part.node = node
		part.parent = node.get_parent()
		part.rest = node.transform
		node.reparent(owner)
		part.start = node.transform
		part.pivot = node.get_aabb().get_center() if centred else Vector3.ZERO
		part.velocity = Vector3(random.randf_range(-1.2, 1.2), random.randf_range(0.2, 2.2), random.randf_range(-0.7, 0.7))
		part.spin_axis = Vector3(random.randf_range(-1, 1), random.randf_range(-0.3, 0.3), random.randf_range(-1, 1)).normalized()
		part.spin = random.randf_range(3.0, 9.0)
		var height := maxf((part.start * part.pivot).y, 0.0)
		part.land = (part.velocity.y + sqrt(part.velocity.y ** 2 + 2.0 * GRAVITY * height)) / GRAVITY
		_parts.append(part)


## `time` since it died; `gone` is when it is removed.
func pose(time: float, gone: float) -> void:
	var size := clampf((gone - time) / FADE, 0.0, 1.0)
	for part in _parts:
		var moving := minf(time, part.land)
		var basis := (Basis(part.spin_axis, part.spin * moving) * part.start.basis).scaled(Vector3.ONE * maxf(size, 0.001))
		var centre := part.start * part.pivot
		var at := centre - basis * part.pivot + part.velocity * moving + Vector3.DOWN * GRAVITY * 0.5 * moving * moving
		# Rests on its lowest point, not on its joint.
		at.y = maxf(at.y, -(Transform3D(basis, Vector3.ZERO) * part.node.get_aabb()).position.y)
		part.node.transform = Transform3D(basis, at)
		part.node.visible = size > 0.0


func restore() -> void:
	for part in _parts:
		part.node.reparent(part.parent, false)
		part.node.transform = part.rest
		part.node.visible = true
