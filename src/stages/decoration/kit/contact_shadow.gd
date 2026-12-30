class_name ContactShadow
## A soft flat shadow on the floor, so a piece of scenery reads as resting on it.

const SHADER := preload("res://src/stages/decoration/kit/contact_shadow.gdshader")


## `size` is along the route and in depth; `at` is the point on the floor, local to `parent`.
static func add(parent: Node3D, size: Vector2, at: Vector3) -> void:
	var mesh := PlaneMesh.new()
	mesh.size = size
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("strength", ConfigService.stage_00_scenery.shadow_strength)
	var shadow := Shapes.add(parent, mesh, at + Vector3(0, 0.012, 0), material)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
