class_name WatcherLaser
extends Node3D
## Charge glow and beam of the watcher, placed in world space. Looks only: it does no damage.

const Charge := preload("charge/charge.gd")

var _charge := Charge.new()
var _beam: Node3D
var _tube := CylinderMesh.new()
var _mesh: MeshInstance3D


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var values := ConfigService.watcher
	var color: Color = ConfigService.enemy_palette["eye"]
	add_child(_charge)
	_beam = Node3D.new()
	add_child(_beam)
	# Wider than the beam itself, to leave room for the halo.
	_tube.top_radius = values.laser_width * 2.1
	_tube.bottom_radius = _tube.top_radius
	_tube.radial_segments = 24
	_tube.rings = 1
	_tube.cap_top = false
	_tube.cap_bottom = false
	var material := CelMaterials.beam(color, 0.24, values.laser_range)
	material.set_shader_parameter("tip_fade", 0.0)
	_mesh = Shapes.add(_beam, _tube, Vector3.ZERO, material)
	_stretch(values.laser_range)


## The beam grows along +Y from its origin. The mesh is resized rather than scaled, so it keeps its
## ripple and density at any length.
func _stretch(length: float) -> void:
	_tube.height = length
	_mesh.position.y = length / 2.0
	(_mesh.material_override as ShaderMaterial).set_shader_parameter("span", length)


## How far a beam from `from` gets before a wall or floor stops it.
func reach(from: Vector3, direction: Vector2) -> float:
	var start := Vector3(from.x, from.y, 0)
	var full := ConfigService.watcher.laser_range
	var ray := PhysicsRayQueryParameters3D.create(start, start + Vector3(direction.x, direction.y, 0) * full, 1)
	var hope := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if hope != null:
		ray.exclude = [hope.get_rid()]
	var wall := get_world_3d().direct_space_state.intersect_ray(ray)
	return full if wall.is_empty() else start.distance_to(wall.position)


func update(from: Vector3, direction: Vector2, charge: float, firing: bool, time: float, burst: float) -> void:
	global_position = from
	_charge.animate(charge, time, firing, burst)
	_beam.visible = firing
	_beam.rotation.z = Vector2(0, 1).angle_to(direction)
	if firing:
		_stretch(reach(from, direction))
	_beam.scale = Vector3(0.85 + 0.15 * sin(time * 70.0) + 0.8 * burst, 1, 1)
