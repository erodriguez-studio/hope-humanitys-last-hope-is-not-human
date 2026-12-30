class_name DustEffect
extends Node3D
## Sand lifted at Hope's feet: a small puff on every step and a bigger one as a dash starts. Each
## puff stays where it was kicked, so no trail follows her.

const COLOR := Color(0.6, 0.52, 0.44)
const GRIT_COLOR := Color(0.36, 0.3, 0.25)

## Two, taking turns, so a step does not cut off the puff of the one before.
var _steps: Array[CPUParticles3D] = []
var _grits: Array[CPUParticles3D] = []
var _dash: CPUParticles3D
var _foot := 0


func _ready() -> void:
	var values := ConfigService.dust
	var cloud := CloudMesh.create()
	for foot in 2:
		_steps.append(_burst(_cloud(cloud, int(values.step_amount), values.step_lifetime, values.step_size, 0.6)))
		_grits.append(_burst(_grit_emitter(int(values.grit_amount))))
	_dash = _burst(_cloud(cloud, int(values.dash_amount), values.dash_lifetime, values.dash_size, 1.4))


## `direction` is where Hope faces; the sand flies the other way.
func step(direction: float) -> void:
	_foot = 1 - _foot
	_kick(_steps[_foot], direction)
	_kick(_grits[_foot], direction)


func dash(direction: float) -> void:
	_kick(_dash, direction)


func _kick(emitter: CPUParticles3D, direction: float) -> void:
	emitter.position = Vector3(-direction * 0.12, 0.06, 0.0)
	emitter.direction = Vector3(-direction, 0.9, 0.0)
	emitter.restart()


func _burst(emitter: CPUParticles3D) -> CPUParticles3D:
	emitter.one_shot = true
	emitter.explosiveness = 0.92
	return emitter


func _emitter(mesh: Mesh, amount: int, lifetime: float) -> CPUParticles3D:
	var result := CPUParticles3D.new()
	result.mesh = mesh
	result.amount = amount
	result.lifetime = lifetime
	result.emitting = false
	result.local_coords = false
	result.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	result.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	result.emission_box_extents = Vector3(0.14, 0.03, 0.25)
	add_child(result)
	return result


## Puffs that swell, drift up and fade.
func _cloud(mesh: Mesh, amount: int, lifetime: float, size: float, speed: float) -> CPUParticles3D:
	var result := _emitter(mesh, amount, lifetime)
	result.spread = 45.0
	result.initial_velocity_min = speed * 0.3
	result.initial_velocity_max = speed
	result.damping_min = speed
	result.damping_max = speed * 2.0
	result.gravity = Vector3(0, 0.35, 0)
	result.angle_min = -180.0
	result.angle_max = 180.0
	result.angular_velocity_min = -40.0
	result.angular_velocity_max = 40.0
	result.scale_amount_min = size * 0.6
	result.scale_amount_max = size
	var growth := Curve.new()
	growth.max_value = 1.6
	growth.add_point(Vector2(0, 0.35))
	growth.add_point(Vector2(1, 1.6))
	result.scale_amount_curve = growth
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.12, 1.0])
	var alpha := ConfigService.dust.opacity
	fade.colors = PackedColorArray([Color(COLOR, 0.0), Color(COLOR, alpha), Color(COLOR, 0.0)])
	result.color_ramp = fade
	return result


## Pebbles that jump and fall back.
func _grit_emitter(amount: int) -> CPUParticles3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = GRIT_COLOR
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 0.045
	mesh.material = material
	var result := _emitter(mesh, amount, 0.45)
	result.spread = 35.0
	result.initial_velocity_min = 1.0
	result.initial_velocity_max = 3.0
	result.gravity = Vector3(0, -12.0, 0)
	result.scale_amount_min = 0.4
	result.scale_amount_max = 1.2
	return result
