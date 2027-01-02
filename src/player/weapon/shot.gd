class_name Shot
extends Node3D
## A horizontal shot on the play plane. Sweep to the barrel first, even on point-blank shots.

const LIFETIME := 1.2
## Unseen solids that shots fly on through, such as the one closing the start of a stage.
const UNSEEN_GROUP := &"shots_pass"
## Radii behind its head that the drawn shot reaches: it is kept until all of it has left the screen.
const TRAIL := 10.0
## Time a shot turned away by armor flies before it has faded out.
const BOUNCE_TIME := 0.45
## Lowest and highest angle above the horizontal it can glance off at, in degrees.
const BOUNCE_ANGLES := Vector2(35.0, 60.0)
const Pulse := preload("res://src/player/weapon/effects/pulse.gd")

var definition: ShotDefinition
var direction: float = 1.0
## Set before launch for a shot that does not fly level, such as the Sentinel drone's.
var heading := Vector3.ZERO
var shooter: RID
## Off screen and only leaving: it no longer hits anything or counts against the shots in flight.
var leaving := false
var _age: float
## Velocity of a shot that bounced off armor; zero until it does.
var _bounce := Vector3.ZERO
## Enemies already struck, for a shot that goes through.
var _struck: Array[Enemy] = []


func launch(body: Vector3, muzzle: Vector3) -> void:
	global_position = Vector3(body.x, muzzle.y, body.z)
	if heading != Vector3.ZERO:
		rotation.z = Vector2(heading.x, heading.y).angle() - Vector2(direction, 0).angle()
	# One that bounces off at point blank is still drawn.
	if not _advance(Vector3(muzzle.x, muzzle.y, body.z)) and _bounce == Vector3.ZERO:
		return
	reset_physics_interpolation()
	Pulse.bolt(self, definition, direction)
	Pulse.burst(get_parent(), muzzle, definition, direction, false)


func _physics_process(delta: float) -> void:
	_age += delta
	if _bounce != Vector3.ZERO:
		_fly_off(delta)
		return
	if _age > LIFETIME:
		queue_free()
		return
	var course := heading if heading != Vector3.ZERO else Vector3(direction, 0, 0)
	var step := course * ChipLoadout.shot(definition, "speed") * delta
	if leaving:
		global_position += step
	else:
		_advance(global_position + step)
		if _bounce != Vector3.ZERO:
			return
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
		for found in space.intersect_shape(query, 16):
			var enemy := (found.collider as Node).get_meta(&"enemy") as Enemy
			if enemy in _struck or not enemy.stops_shots():
				continue
			Pulse.hit(get_parent(), at + Vector3(direction * definition.radius, 0, 0), definition)
			if enemy.deflects(definition.level):
				enemy.ricochet()
				_glance_off(at)
				return true
			enemy.take_damage(_damage())
			_struck.append(enemy)
			if _struck.size() < ChipLoadout.shot(definition, "hits"):
				continue
			queue_free()
			return true
	return false


## Turned away by armor: it flies off backwards and up, harming nothing and no longer counting against
## the shots in flight.
func _glance_off(at: Vector3) -> void:
	var angle := deg_to_rad(randf_range(BOUNCE_ANGLES.x, BOUNCE_ANGLES.y))
	_bounce = Vector3(-direction * cos(angle), sin(angle), 0) * ChipLoadout.shot(definition, "speed")
	leaving = true
	_age = 0.0
	global_position = at
	# The drawn shot points along `direction`: turn it from there to where it now flies.
	rotation.z = Vector2(_bounce.x, _bounce.y).angle() - Vector2(direction, 0).angle()
	reset_physics_interpolation()


func _fly_off(delta: float) -> void:
	global_position += _bounce * delta
	scale = Vector3.ONE * maxf(1.0 - _age / BOUNCE_TIME, 0.01)
	if _age >= BOUNCE_TIME:
		queue_free()


## What the next enemy struck takes.
func _damage() -> float:
	return ChipLoadout.shot(definition, "damage") * definition.share * pow(definition.falloff, _struck.size())
