class_name AmbientAir
extends CPUParticles3D
## What floats in the air of a zone. The emitter follows the camera; what it let out stays behind.

var camera: Camera3D


func _init(kind: String) -> void:
	lifetime = 6.0
	preprocess = 6.0
	local_coords = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(13.0, 5.5, 2.2)
	spread = 30.0
	direction = Vector3(-1.0, 0.0, 0.0)
	initial_velocity_min = 0.08
	initial_velocity_max = 0.45
	gravity = Vector3.ZERO
	match kind:
		"dust":
			_motes(Color(0.92, 0.86, 0.74, 0.34), 150, 0.05)
		"ash":
			_motes(Color(0.72, 0.72, 0.74, 0.55), 110, 0.07)
			gravity = Vector3(-0.02, -0.07, 0)
		"embers":
			_motes(Color(2.4, 1.0, 0.25, 0.9), 80, 0.045)
			gravity = Vector3(0.02, 0.2, 0)
			direction = Vector3.UP
		"motes":
			_motes(Color(1.5, 1.1, 2.4, 0.75), 90, 0.05)
			gravity = Vector3(0, 0.05, 0)
			direction = Vector3.UP
		"leaves":
			_leaves()
		"mist":
			mesh = CloudMesh.create()
			amount = 18
			scale_amount_min = 1.8
			scale_amount_max = 3.6
			color = Color(0.72, 0.78, 0.84, 0.09)
	var clear := Color(1, 1, 1, 0)
	color_ramp = Gradient.new()
	color_ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.75, 1.0])
	color_ramp.colors = PackedColorArray([clear, Color.WHITE, Color.WHITE, clear])


func _ready() -> void:
	_follow()


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	if camera != null:
		position = Vector3(camera.position.x, camera.position.y, -0.8)


func _motes(tint: Color, count: int, size: float) -> void:
	var dot := GradientTexture2D.new()
	dot.width = 32
	dot.height = 32
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.gradient = Gradient.new()
	dot.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	var quad := QuadMesh.new()
	quad.material = _flat(tint, dot)
	mesh = quad
	amount = count
	scale_amount_min = size * 0.4
	scale_amount_max = size * 1.3


func _leaves() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 0.55)
	quad.material = _flat(Color(0.5, 0.56, 0.2, 0.95), null)
	mesh = quad
	amount = 26
	scale_amount_min = 0.09
	scale_amount_max = 0.17
	gravity = Vector3(-0.08, -0.16, 0)
	angle_min = -180.0
	angle_max = 180.0
	angular_velocity_min = -90.0
	angular_velocity_max = 90.0


static func _flat(tint: Color, texture: Texture2D) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	material.albedo_color = tint
	material.albedo_texture = texture
	return material
