extends Node3D
## What RELAY's pads tear off the floor as it charges: dust rolling out behind it, and sparks as it scrapes
## the floor before it goes and digs in to stop. Looks only.

const DUST := Color(0.55, 0.49, 0.45)
const SPARK := Color(1.0, 0.66, 0.3)
## Half the length and half the width its pads stand on, next to its size.
const SPAN := Vector2(1.25, 0.75)

var _dust := CPUParticles3D.new()
var _sparks := CPUParticles3D.new()


func _init() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_dust.mesh = CloudMesh.create()
	_dust.amount = 46
	_dust.lifetime = 0.7
	_dust.spread = 24.0
	_dust.damping_min = 3.0
	_dust.damping_max = 6.0
	_dust.gravity = Vector3(0, 0.6, 0)
	_dust.angle_min = -180.0
	_dust.angle_max = 180.0
	_dust.scale_amount_min = 0.35
	_dust.scale_amount_max = 0.85
	var growth := Curve.new()
	growth.max_value = 1.7
	growth.add_point(Vector2(0, 0.4))
	growth.add_point(Vector2(1, 1.7))
	_dust.scale_amount_curve = growth
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.1, 1.0])
	fade.colors = PackedColorArray([Color(DUST, 0.0), Color(DUST, 0.6), Color(DUST, 0.0)])
	_dust.color_ramp = fade
	var bit := BoxMesh.new()
	bit.size = Vector3(0.013, 0.13, 0.013)
	bit.material = CelMaterials.glow(SPARK, 2.4)
	_sparks.mesh = bit
	_sparks.amount = 34
	_sparks.lifetime = 0.35
	_sparks.spread = 26.0
	_sparks.gravity = Vector3(0, -14.0, 0)
	_sparks.particle_flag_align_y = true
	_sparks.scale_amount_min = 0.4
	for emitter: CPUParticles3D in [_dust, _sparks]:
		emitter.emitting = false
		emitter.local_coords = false
		emitter.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		emitter.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		add_child(emitter)


## Under it at `at`, heading for `way` (-1 or 1); `size` is its own, `rush` how much dust it lifts and
## `scrape` how hard its pads bite, each from 0 to 1. Digging in, the sparks fly ahead of it.
func kick(at: Vector3, way: float, size: float, rush: float, scrape: float, braking: bool) -> void:
	global_position = at
	_dust.emitting = rush > 0.1
	_dust.emission_box_extents = Vector3(SPAN.x * size * 0.6, 0.04, SPAN.y * size)
	_dust.position = Vector3(-way * SPAN.x * size * 0.5, 0.1, 0.1)
	_dust.direction = Vector3(way if braking else -way, 0.35, 0.1)
	_dust.initial_velocity_min = 1.0
	_dust.initial_velocity_max = lerpf(1.5, 5.5, rush)
	_sparks.emitting = scrape > 0.1
	_sparks.emission_box_extents = Vector3(0.25 * size, 0.02, SPAN.y * size)
	_sparks.position = Vector3(way * SPAN.x * size * 0.8, 0.04, 0.1)
	_sparks.direction = Vector3(way if braking else -way, 0.5, 0.1)
	_sparks.initial_velocity_min = 2.0
	_sparks.initial_velocity_max = lerpf(3.0, 7.0, scrape)


func settle() -> void:
	_dust.emitting = false
	_sparks.emitting = false
