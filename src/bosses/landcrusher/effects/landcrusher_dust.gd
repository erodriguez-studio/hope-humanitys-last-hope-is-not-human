class_name LandcrusherDust
extends Node3D
## Dust thrown up where LANDCRUSHER's weight hits the floor: a cloud rolling out to each side and
## grit that jumps. Only for show; it frees itself when it has settled.

const COLOR := Color(0.55, 0.49, 0.45)
const GRIT_COLOR := Color(0.3, 0.26, 0.24)
const LIFETIME := 1.1


func _ready() -> void:
	var cloud := CloudMesh.create()
	var pebble := BoxMesh.new()
	pebble.size = Vector3.ONE * 0.09
	var stone := StandardMaterial3D.new()
	stone.albedo_color = GRIT_COLOR
	pebble.material = stone
	for side: float in [-1.0, 1.0]:
		var puff := _burst(cloud, 24, LIFETIME, side)
		puff.direction = Vector3(side, 0.25, 0)
		puff.spread = 20.0
		puff.initial_velocity_min = 1.5
		puff.initial_velocity_max = 7.0
		puff.damping_min = 4.0
		puff.damping_max = 7.0
		puff.gravity = Vector3(0, 0.5, 0)
		puff.angle_min = -180.0
		puff.angle_max = 180.0
		puff.scale_amount_min = 0.5
		puff.scale_amount_max = 1.1
		var growth := Curve.new()
		growth.max_value = 1.6
		growth.add_point(Vector2(0, 0.45))
		growth.add_point(Vector2(1, 1.6))
		puff.scale_amount_curve = growth
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.1, 1.0])
		fade.colors = PackedColorArray([Color(COLOR, 0.0), Color(COLOR, 0.75), Color(COLOR, 0.0)])
		puff.color_ramp = fade
		puff.restart()
		var grit := _burst(pebble, 14, 0.6, side)
		grit.direction = Vector3(side, 1.2, 0)
		grit.spread = 35.0
		grit.initial_velocity_min = 2.0
		grit.initial_velocity_max = 6.0
		grit.gravity = Vector3(0, -14.0, 0)
		grit.scale_amount_min = 0.4
		grit.scale_amount_max = 1.3
		grit.restart()
	var settled := create_tween()
	settled.tween_interval(LIFETIME + 0.2)
	settled.tween_callback(queue_free)


func _burst(mesh: Mesh, amount: int, lifetime: float, side: float) -> CPUParticles3D:
	var result := CPUParticles3D.new()
	result.emitting = false
	result.mesh = mesh
	result.amount = amount
	result.lifetime = lifetime
	result.one_shot = true
	result.explosiveness = 0.94
	result.local_coords = false
	result.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	result.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	result.emission_box_extents = Vector3(0.5, 0.05, 0.6)
	result.position = Vector3(side * 0.8, 0.12, 0)
	add_child(result)
	return result
