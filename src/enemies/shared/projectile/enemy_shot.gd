class_name EnemyShot
extends Node3D
## A round flying straight across the play plane: a glowing head with its tracer. It hurts Hope and
## flies until it meets a wall or leaves the screen.

var direction: Vector3
var speed: float
var radius: float
var damage: float
var _age := 0.0
var _origin: Vector3
## Length of the tracer once it is all out.
var _length: float
var _trail: MeshInstance3D


## Adds a round to `parent` leaving `from` toward `aim`.
static func fire(parent: Node, from: Vector3, aim: Vector2, speed: float, radius: float, damage: float,
		color: Color, length: float) -> EnemyShot:
	var shot := EnemyShot.new()
	shot.direction = Vector3(aim.x, aim.y, 0).normalized()
	shot.speed = speed
	shot.radius = radius
	shot.damage = damage
	shot._length = length
	shot._origin = from
	shot.top_level = true
	shot.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(shot)
	shot._draw(color)
	shot._place()
	return shot


## Hurts Hope if the sweep from `from` to `to` passes within `reach` of her body.
static func strikes_hope(node: Node3D, from: Vector3, to: Vector3, reach: float, amount: float) -> bool:
	var hope := node.get_tree().get_first_node_in_group(Player.GROUP) as Player
	if hope == null:
		return false
	var half := hope.body_height() / 2.0
	var chest := hope.global_position + Vector3(0, half, 0)
	var nearest := Geometry3D.get_closest_point_to_segment(Vector3(chest.x, chest.y, from.z), from, to)
	# Hope is taller than wide.
	if absf(nearest.x - chest.x) >= 0.35 + reach or absf(nearest.y - chest.y) >= half + reach * 0.5:
		return false
	hope.hurt(amount, from.x)
	return true


## Whether a wall or floor stands between two points.
static func blocked(node: Node3D, from: Vector3, to: Vector3) -> bool:
	return not landing(node, from, to).is_empty()


## Where the first wall or floor between two points is met, as the space's ray gives it; empty if none is.
static func landing(node: Node3D, from: Vector3, to: Vector3) -> Dictionary:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hope := node.get_tree().get_first_node_in_group(Player.GROUP) as Player
	if hope != null:
		ray.exclude = [hope.get_rid()]
	return node.get_world_3d().direct_space_state.intersect_ray(ray)


func _physics_process(delta: float) -> void:
	var from := global_position
	_age += delta
	_place()
	if (strikes_hope(self, from, global_position, radius, damage)
			or blocked(self, from, global_position) or not ScreenView.shows(self, global_position)):
		queue_free()


func _draw(color: Color) -> void:
	Shapes.sphere(self, radius, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	Shapes.sphere(self, radius * 0.55, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.6), 2.4))
	# One unit long, stretched as it leaves. Its faded end (+Y) points back.
	var tube := CylinderMesh.new()
	tube.top_radius = radius * 0.7
	tube.bottom_radius = tube.top_radius
	tube.height = 1.0
	tube.cap_top = false
	tube.cap_bottom = false
	_trail = Shapes.add(self, tube, Vector3.ZERO, CelMaterials.beam(color, 0.2, 1.0))


func _place() -> void:
	var travel := speed * _age
	var length := clampf(travel, 0.01, _length)
	global_position = _origin + direction * travel
	var back := -direction
	var side := back.cross(Vector3.BACK).normalized()
	_trail.basis = Basis(side, back * length, side.cross(back))
	_trail.position = back * length * 0.5
