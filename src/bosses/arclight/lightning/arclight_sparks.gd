class_name ArclightSparks
## Bursts of sparks, and the dust its weight lifts. Each frees itself when it is spent.

const DUST := Color(0.55, 0.49, 0.45)


## Sparks flying off `at` along `way`, in world coordinates.
static func burst(parent: Node, at: Vector3, color: Color, amount: int, speed: float, way: Vector3 = Vector3.UP,
		cone: float = 70.0) -> void:
	var sparks := CPUParticles3D.new()
	var bit := BoxMesh.new()
	bit.size = Vector3(0.014, 0.12, 0.014)
	bit.material = CelMaterials.glow(color.lerp(Color.WHITE, 0.35), 2.6)
	sparks.mesh = bit
	sparks.amount = amount
	sparks.lifetime = 0.5
	sparks.direction = way
	sparks.spread = cone
	sparks.gravity = Vector3(0, -14.0, 0)
	sparks.initial_velocity_min = speed * 0.4
	sparks.initial_velocity_max = speed
	sparks.particle_flag_align_y = true
	sparks.scale_amount_min = 0.4
	sparks.emission_sphere_radius = 0.08
	_go(sparks, parent, at)


## Dust rolling out to both sides of `at`; `size` is how far it stands apart and how big it is.
static func dust(parent: Node, at: Vector3, size: float) -> void:
	for side: float in [-1.0, 1.0]:
		var cloud := CPUParticles3D.new()
		cloud.mesh = CloudMesh.create()
		cloud.amount = 14
		cloud.lifetime = 0.9
		cloud.direction = Vector3(side, 0.25, 0)
		cloud.spread = 22.0
		cloud.gravity = Vector3(0, 0.5, 0)
		cloud.initial_velocity_min = 1.0 * size
		cloud.initial_velocity_max = 4.5 * size
		cloud.damping_min = 3.0
		cloud.damping_max = 6.0
		cloud.angle_min = -180.0
		cloud.angle_max = 180.0
		cloud.scale_amount_min = 0.4 * size
		cloud.scale_amount_max = 0.9 * size
		cloud.emission_sphere_radius = 0.15 * size
		var growth := Curve.new()
		growth.max_value = 1.6
		growth.add_point(Vector2(0, 0.45))
		growth.add_point(Vector2(1, 1.6))
		cloud.scale_amount_curve = growth
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.1, 1.0])
		fade.colors = PackedColorArray([Color(DUST, 0.0), Color(DUST, 0.6), Color(DUST, 0.0)])
		cloud.color_ramp = fade
		_go(cloud, parent, at + Vector3(side * 0.25 * size, 0.05, 0.1))


static func _go(emitter: CPUParticles3D, parent: Node, at: Vector3) -> void:
	emitter.top_level = true
	emitter.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	emitter.emitting = false
	emitter.one_shot = true
	emitter.explosiveness = 0.95
	emitter.local_coords = false
	emitter.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	parent.add_child(emitter)
	emitter.global_position = at
	emitter.restart()
	var spent := emitter.create_tween()
	spent.tween_interval(emitter.lifetime + 0.2)
	spent.tween_callback(emitter.queue_free)
