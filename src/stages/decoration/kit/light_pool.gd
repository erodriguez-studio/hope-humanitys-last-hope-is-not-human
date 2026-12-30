class_name LightPool
## The patch of light under a lamp, flat on the floor.

const SHADER := preload("res://src/stages/decoration/kit/light_pool.gdshader")


## `size` is along the route and in depth; `at` is the point on the floor, local to `parent`.
static func add(parent: Node3D, size: Vector2, at: Vector3, color: Color, strength: float) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = size
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("strength", strength)
	var pool := Shapes.add(parent, mesh, at + Vector3(0, 0.014, 0), material)
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return pool
