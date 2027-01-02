class_name ChorusFinalAura
extends CPUParticles3D
## The corrupted energy that smokes off it: faint motes rising from round its body.


func _init(color: Color) -> void:
	var mote := SphereMesh.new()
	mote.radius = 0.018
	mote.height = 0.14
	mote.radial_segments = 8
	mote.rings = 4
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	light.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	light.vertex_color_use_as_albedo = true
	mote.material = light
	mesh = mote
	amount = 26
	lifetime = 1.5
	preprocess = 1.5
	local_coords = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	emission_box_extents = Vector3(0.62, 1.35, 0.3)
	position = Vector3(0, 1.55, -0.1)
	direction = Vector3.UP
	spread = 20.0
	gravity = Vector3(0, 0.25, 0)
	initial_velocity_min = 0.1
	initial_velocity_max = 0.45
	scale_amount_min = 0.4
	scale_amount_max = 1.0
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.3, 1.0])
	fade.colors = PackedColorArray([Color(color, 0.0), Color(color, 0.32), Color(color, 0.0)])
	color_ramp = fade
