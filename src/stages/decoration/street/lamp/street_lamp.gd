class_name StreetLamp
## A street lamp that lights the road under it, and its broken and failing kin.

const POLE := Color(0.085, 0.105, 0.19)
const COLLAR := Color(0.15, 0.18, 0.3)
const DEAD_GLASS := Color(0.06, 0.08, 0.14)
const WARM := Color(1.0, 0.76, 0.42)
const CONE := preload("res://src/stages/decoration/street/lamp/light_cone.gdshader")
## Front edge of the floor, which the patch of light must not overhang.
const FRONT_EDGE := Floor.FRONT


## `state` is "lit", "dead" or "flicker".
static func build(root: Node3D, height: float, state: String) -> void:
	ContactShadow.add(root, Vector2(0.9, 0.9), Vector3.ZERO)
	var post := Sculpt.new()
	post.cylinder(COLLAR, 0.21, 0.1, Vector3(0, 0.05, 0))
	post.cylinder(POLE, 0.14, 0.5, Vector3(0, 0.3, 0), Vector3.ZERO, 10, 0.75)
	post.cylinder(POLE, 0.085, height - 0.55, Vector3(0, (height + 0.45) / 2.0, 0), Vector3.ZERO, 9, 0.68)
	for bolt: float in [-0.15, 0.15]:
		post.cylinder(COLLAR, 0.03, 0.06, Vector3(bolt, 0.12, 0.1), Vector3.ZERO, 6)
	post.box(COLLAR, Vector3(0.09, 0.2, 0.04), Vector3(0, 0.33, 0.11))
	post.cylinder(COLLAR, 0.085, 0.09, Vector3(0, height * 0.55, 0))
	var arm := PackedVector3Array([Vector3(0, height - 0.32, 0), Vector3(0.1, height - 0.05, 0), Vector3(0.3, height + 0.07, 0), Vector3(0.55, height + 0.07, 0)])
	post.path(POLE, arm, 0.042, 7)
	post.rod(POLE, Vector3(0.02, height - 0.55, 0), Vector3(0.3, height + 0.04, 0), 0.02)
	var head := PackedVector2Array([Vector2(0.48, height + 0.05), Vector2(0.56, height + 0.14), Vector2(0.84, height + 0.12),
		Vector2(0.98, height + 0.02), Vector2(0.94, height - 0.04), Vector2(0.52, height - 0.04)])
	post.slab(COLLAR, head, 0.26, Vector3.ZERO, Vector3.ZERO, 0.04)
	var lens := Vector3(0.73, height - 0.065, 0)
	if state == "dead":
		post.box(DEAD_GLASS, Vector3(0.32, 0.05, 0.18), lens)
		# Its wire torn loose.
		post.path(POLE, PackedVector3Array([lens, lens + Vector3(0.05, -0.35, 0.03), lens + Vector3(-0.04, -0.62, 0.02), lens + Vector3(0.02, -0.8, 0)]), 0.012)
		post.commit(root, root.position.y)
		return
	post.commit(root, root.position.y)

	var look := ConfigService.stage_00_scenery
	var bulb := Shapes.box(root, Vector3(0.34, 0.06, 0.2), lens, Paint.glow(WARM, 1.25))
	var light := OmniLight3D.new()
	light.position = lens + Vector3(0, -0.2, 0.45)
	light.light_color = WARM
	light.light_energy = look.lamp_energy
	light.omni_range = look.lamp_range
	light.omni_attenuation = 1.2
	root.add_child(light)

	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.14
	mesh.bottom_radius = 1.05
	mesh.height = lens.y
	mesh.cap_top = false
	mesh.cap_bottom = false
	var material := ShaderMaterial.new()
	material.shader = CONE
	material.set_shader_parameter("color", WARM)
	material.set_shader_parameter("strength", look.beam_strength)
	material.set_shader_parameter("height", lens.y)
	var cone := Shapes.add(root, mesh, Vector3(lens.x, lens.y / 2.0, 0), material)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The lamp stands behind the route: its patch spreads forward over the road, short of the edge.
	var reach := FRONT_EDGE - root.position.z - 0.15
	var pool := LightPool.add(root, Vector2(3.8, reach * 2.0), Vector3(lens.x, 0, 0), WARM, look.pool_strength)
	if state == "flicker":
		var flicker := LampFlicker.new()
		flicker.light = light
		flicker.glowing = [bulb, cone, pool]
		root.add_child(flicker)
