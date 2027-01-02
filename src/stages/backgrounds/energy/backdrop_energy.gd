class_name BackdropEnergy
## The energy running over a stage's backdrop, from gamedata/stages/energy/.

const SHADER := preload("res://src/stages/backgrounds/energy/backdrop_energy.gdshader")


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.text("color"), ColumnSpec.number("strength"), ColumnSpec.number("speed"),
		ColumnSpec.number("core_x"), ColumnSpec.number("core_y"), ColumnSpec.number("radius", 1.0),
	]


static func material(values: Dictionary) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = SHADER
	result.set_shader_parameter("color", Color.html(values["color"]))
	result.set_shader_parameter("strength", values["strength"])
	result.set_shader_parameter("speed", values["speed"])
	result.set_shader_parameter("core", Vector2(values["core_x"], values["core_y"]))
	result.set_shader_parameter("radius", values["radius"])
	return result
