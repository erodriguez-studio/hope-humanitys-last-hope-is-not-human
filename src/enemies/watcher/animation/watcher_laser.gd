class_name WatcherLaser
extends Node3D
## Charge glow and beam of the watcher, placed in world space. Looks only: it does no damage.

const Charge := preload("charge/charge.gd")

var _charge := Charge.new()
var _beam: Node3D


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var values := ConfigService.watcher
	var color: Color = ConfigService.enemy_palette["eye"]
	add_child(_charge)
	_beam = Node3D.new()
	add_child(_beam)
	var tube := CylinderMesh.new()
	# Wider than the beam itself, to leave room for the halo.
	tube.top_radius = values.laser_width * 2.1
	tube.bottom_radius = tube.top_radius
	tube.height = values.laser_range
	tube.radial_segments = 24
	tube.rings = 1
	tube.cap_top = false
	tube.cap_bottom = false
	# The beam grows along +Y from its origin.
	Shapes.add(_beam, tube, Vector3(0, values.laser_range / 2.0, 0), CelMaterials.beam(color, 0.24, values.laser_range))


func update(from: Vector3, direction: Vector2, charge: float, firing: bool, time: float, burst: float) -> void:
	global_position = from
	_charge.animate(charge, time, firing, burst)
	_beam.visible = firing
	_beam.rotation.z = Vector2(0, 1).angle_to(direction)
	_beam.scale = Vector3(0.85 + 0.15 * sin(time * 70.0) + 0.8 * burst, 1, 1)
