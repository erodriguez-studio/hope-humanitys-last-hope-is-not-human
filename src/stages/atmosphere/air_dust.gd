class_name AirDust
extends CPUParticles3D
## Slow, world-space dust. The emitter follows the camera, existing motes stay behind.

var camera: Camera3D


func _ready() -> void:
	var values := ConfigService.stage_00_atmosphere
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/stages/atmosphere/air_dust.gdshader")
	var quad := QuadMesh.new()
	quad.material = material
	mesh = quad
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	amount = int(values.air_amount)
	lifetime = 5.0
	preprocess = lifetime
	local_coords = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	# Keep the dust behind the front edge of the ground.
	emission_box_extents = Vector3(13.0, 5.0, 2.0)
	direction = Vector3(-1.0, -0.08, 0.0)
	spread = 24.0
	initial_velocity_min = values.wind_speed * 0.25
	initial_velocity_max = values.wind_speed * 1.4
	gravity = Vector3(0.0, -0.018, 0.0)
	scale_amount_min = values.air_size * 0.35
	scale_amount_max = values.air_size
	color = Color(0.73, 0.79, 0.88, values.air_opacity)
	# Vary the amount of light each mote catches.
	color_initial_ramp = Gradient.new()
	color_initial_ramp.colors = PackedColorArray([Color(0.75, 0.83, 1.0, 0.32), Color.WHITE])
	color_ramp = Gradient.new()
	color_ramp.offsets = PackedFloat32Array([0.0, 0.24, 0.63, 1.0])
	var clear := Color(1, 1, 1, 0)
	color_ramp.colors = PackedColorArray([clear, Color.WHITE, Color.WHITE, clear])
	_follow_camera()


func _process(_delta: float) -> void:
	_follow_camera()


func _follow_camera() -> void:
	position = Vector3(camera.position.x, camera.position.y, -0.6)
