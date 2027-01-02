class_name TurretHit
## What stops a round in a stage: Hope, who takes the damage, or a wall.


static func check(bullet: Node3D, from: Vector3) -> bool:
	var hope := bullet.get_tree().get_first_node_in_group(Player.GROUP) as Player
	if hope == null:
		return false
	var values := ConfigService.turret
	var half := hope.body_height() / 2.0
	var chest := hope.global_position + Vector3(0, half, 0)
	var nearest := Geometry3D.get_closest_point_to_segment(chest, from, bullet.global_position)
	# Hope is taller than wide.
	if absf(nearest.x - chest.x) < 0.35 + values.shot_radius and absf(nearest.y - chest.y) < half:
		hope.hurt(values.shot_damage, from.x)
		return true
	var ray := PhysicsRayQueryParameters3D.create(from, bullet.global_position, 1, [hope.get_rid()])
	return not bullet.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
