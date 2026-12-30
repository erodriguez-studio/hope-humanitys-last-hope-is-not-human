class_name Shot
extends Node3D
## A horizontal shot on the play plane. Sweep to the barrel first, even on point-blank shots.

const LIFETIME := 1.2
## Unseen solids that shots fly on through, such as the one closing the start of a stage.
const UNSEEN_GROUP := &"shots_pass"
## Radii behind its head that the drawn shot reaches: it is kept until all of it has left the screen.
const TRAIL := 10.0
const Pulse := preload("res://src/player/weapon/effects/pulse.gd")

var definition: ShotDefinition
var direction: float = 1.0
var shooter: RID
## Off screen and only leaving: it no longer hits anything or counts against the shots in flight.
var leaving := false
var _age: float


func launch(body: Vector3, muzzle: Vector3) -> void:
	global_position = Vector3(body.x, muzzle.y, body.z)
	if not _advance(Vector3(muzzle.x, muzzle.y, body.z)):
		return
	reset_physics_interpolation()
	Pulse.bolt(self, definition, direction)
	Pulse.burst(get_parent(), muzzle, definition, direction, false)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age > LIFETIME:
		queue_free()
		return
	var step := Vector3(direction * definition.speed * delta, 0, 0)
	if leaving:
		global_position += step
	else:
		_advance(global_position + step)
		leaving = not ScreenView.shows(self, global_position, definition.radius)
	if leaving and not ScreenView.shows(self, global_position, definition.radius * TRAIL):
		queue_free()


## Walls stop its centre; enemies stop its whole body, so a big shot cannot slip past one.
func _advance(target: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var passed: Array[RID] = [shooter]
	for body in get_tree().get_nodes_in_group(UNSEEN_GROUP):
		passed.append((body as CollisionObject3D).get_rid())
	var ray := PhysicsRayQueryParameters3D.create(global_position, target, 0xFFFFFFFF & ~Enemy.HITBOX_LAYER, passed)
	var wall := space.intersect_ray(ray)
	var end: Vector3 = target if wall.is_empty() else wall.position
	if _hits_enemy(space, end):
		return false
	if not wall.is_empty():
		Pulse.burst(get_parent(), end, definition, -direction, true)
		queue_free()
		return false
	global_position = target
	return true


## Sweeps the shot's body up to `end` in steps no longer than its radius, overlaps at the start included.
func _hits_enemy(space: PhysicsDirectSpaceState3D, end: Vector3) -> bool:
	var sphere := SphereShape3D.new()
	sphere.radius = definition.radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.collision_mask = Enemy.HITBOX_LAYER
	var from := global_position
	var steps := maxi(1, ceili(from.distance_to(end) / definition.radius))
	for step in steps + 1:
		var at := from.lerp(end, float(step) / steps)
		query.transform = Transform3D(Basis.IDENTITY, at)
		var found := space.intersect_shape(query, 1)
		if found.is_empty():
			continue
		Pulse.hit(get_parent(), at + Vector3(direction * definition.radius, 0, 0), definition)
		((found[0].collider as Node).get_meta(&"enemy") as Enemy).take_damage(definition.damage)
		queue_free()
		return true
	return false
