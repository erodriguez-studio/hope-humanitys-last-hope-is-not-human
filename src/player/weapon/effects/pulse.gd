extends RefCounted
## The marks of a shot: its body in flight (bolt/), the discharge at the muzzle and the impacts (impact/).

const Bolt := preload("res://src/player/weapon/effects/bolt/bolt.gd")
const Impact := preload("res://src/player/weapon/effects/impact/impact.gd")
const Lethal := preload("res://src/player/weapon/effects/lethal/lethal_shot.gd")


static func bolt(parent: Node3D, shot: ShotDefinition, direction: float) -> void:
	Bolt.build(parent, Lethal.look(shot), direction)
	Lethal.surround(parent, shot, direction)


## At the muzzle, the discharge of a launch; with `impact`, the shot breaking against a wall.
static func burst(parent: Node3D, at: Vector3, shot: ShotDefinition, direction: float, impact: bool) -> void:
	shot = Lethal.look(shot)
	if impact:
		# Just off the face it struck, so the wall does not swallow half of it.
		Impact.spawn(parent, at + Vector3(direction * 0.06, 0, 0.35), shot, signf(direction))
		return
	var mat := _material(preload("res://src/player/weapon/effects/burst.gdshader"), shot)
	var radius := 0.28 + shot.radius * 1.65
	var plane := _plane(parent, mat, Vector2.ONE * radius * 2.0, direction)
	plane.global_position = at + Vector3.BACK * 0.015
	plane.reset_physics_interpolation()
	var tween := plane.create_tween()
	tween.tween_method(func(value: float) -> void: mat.set_shader_parameter("progress", value),
		0.0, 1.0, 0.12 + shot.radius * 0.14)
	tween.tween_callback(plane.queue_free)


## The blast of a shot landing on an enemy, drawn in front of its model.
static func hit(parent: Node3D, at: Vector3, shot: ShotDefinition) -> void:
	Impact.spawn(parent, at + Vector3.BACK * 0.7, Lethal.look(shot), 0.0)


static func _material(shader: Shader, shot: ShotDefinition) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("tint", shot.color)
	mat.set_shader_parameter("power", minf(shot.level, 2) * 0.5)
	return mat


static func _plane(parent: Node3D, mat: Material, size: Vector2, direction: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = size
	var plane := Shapes.add(parent, quad, Vector3.ZERO, mat)
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if direction < 0.0:
		plane.rotation.y = PI
	return plane
