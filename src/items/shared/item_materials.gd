class_name ItemMaterials
## Richer materials for items: shadows lean to a cooler, deeper hue and lights to a warmer one.


static func metal(color: Color, bounce: Color, outline: Material) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/items/shared/item_metal.gdshader")
	result.set_shader_parameter("deep", shift(color, 0.07, 1.25, 0.35))
	result.set_shader_parameter("base", shift(color, 0.0, 1.3, 0.92))
	result.set_shader_parameter("bright", shift(color, -0.03, 0.85, 1.35))
	result.set_shader_parameter("bounce", bounce)
	result.next_pass = outline
	return result


static func glass(color: Color, height: float) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/items/shared/energy_glass.gdshader")
	result.set_shader_parameter("deep", shift(color, 0.07, 1.6, 0.55))
	result.set_shader_parameter("base", shift(color, 0.0, 1.5, 1.0))
	result.set_shader_parameter("hot", shift(color, -0.04, 0.55, 1.2))
	result.set_shader_parameter("height", height)
	return result


## `color` with its hue moved by `hue` and its saturation and value scaled.
static func shift(color: Color, hue: float, saturation: float, value: float) -> Color:
	return Color.from_hsv(fposmod(color.h + hue, 1.0), clampf(color.s * saturation, 0.0, 1.0), clampf(color.v * value, 0.0, 1.0))
