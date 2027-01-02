class_name EnemyQuery
## The living enemies whose hittable body overlaps a shape.


static func overlapping(node: Node3D, shape: Shape3D, at: Vector3) -> Array[Enemy]:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, at)
	query.collision_mask = Enemy.HITBOX_LAYER
	var found: Array[Enemy] = []
	for hit in node.get_world_3d().direct_space_state.intersect_shape(query, 16):
		var enemy := (hit.collider as Node).get_meta(&"enemy") as Enemy
		if enemy.health > 0.0 and enemy not in found:
			found.append(enemy)
	return found
