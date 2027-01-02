class_name BeamDust
extends Node3D
## The dust the Hyperbeam lifts from the floor all along its path.

## Metres between the spots looked at under the beam.
const SPACING := 0.6

var _dust := CPUParticles3D.new()
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	_dust.mesh = CloudMesh.create()
	_dust.amount = int(values["dust_amount"])
	_dust.lifetime = 0.75
	_dust.emitting = false
	_dust.local_coords = false
	_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINTS
	_dust.spread = 35.0
	_dust.initial_velocity_min = 0.8
	_dust.initial_velocity_max = 3.0
	_dust.damping_min = 2.0
	_dust.damping_max = 4.0
	_dust.gravity = Vector3(0, 0.4, 0)
	_dust.angle_min = -180.0
	_dust.angle_max = 180.0
	_dust.scale_amount_min = float(values["dust_size"]) * 0.5
	_dust.scale_amount_max = values["dust_size"]
	var growth := Curve.new()
	growth.max_value = 1.8
	growth.add_point(Vector2(0, 0.4))
	growth.add_point(Vector2(1, 1.8))
	_dust.scale_amount_curve = growth
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.12, 1.0])
	var alpha := ConfigService.dust.opacity
	fade.colors = PackedColorArray([Color(DustEffect.COLOR, 0.0), Color(DustEffect.COLOR, alpha),
			Color(DustEffect.COLOR, 0.0)])
	_dust.color_ramp = fade
	add_child(_dust)


## Under the beam that leaves `from` toward `aim` for `length`, thicker with `power`, 0 to 1; `passed` are the
## bodies it ignores.
func raise(from: Vector3, aim: float, length: float, power: float, passed: Array[RID]) -> void:
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	var reach: float = values["dust_reach"]
	var size := float(values["dust_size"]) * lerpf(0.7, 1.3, power)
	_dust.scale_amount_min = size * 0.5
	_dust.scale_amount_max = size
	_dust.initial_velocity_max = lerpf(2.0, 4.0, power)
	var space := get_world_3d().direct_space_state
	var spots := PackedVector3Array()
	var way := SPACING
	while way < length:
		var at := from + Vector3(aim * way, 0, 0)
		var ray := PhysicsRayQueryParameters3D.create(at, at + Vector3.DOWN * reach, 0xFFFFFFFF & ~Enemy.HITBOX_LAYER, passed)
		var ground := space.intersect_ray(ray)
		if not ground.is_empty():
			spots.append((ground.position as Vector3) + Vector3(0, 0.08, _random.randf_range(-0.3, 0.6)))
		way += SPACING
	_dust.emitting = not spots.is_empty()
	if _dust.emitting:
		_dust.emission_points = spots
		# Blown the way the beam goes.
		_dust.direction = Vector3(aim * 0.8, 1.0, 0.0)


## No more is lifted; what is in the air settles.
func settle() -> void:
	_dust.emitting = false
