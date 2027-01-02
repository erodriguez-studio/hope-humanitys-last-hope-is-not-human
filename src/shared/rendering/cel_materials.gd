class_name CelMaterials
## Builds the painted, outlined and glowing materials of the character models.


static func cel(base: Color, shadow: Color, rim: Color, outline_pass: Material, wear: float = 0.0) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/shared/rendering/cel.gdshader")
	result.set_shader_parameter("base", base)
	result.set_shader_parameter("shadow_tint", shadow)
	result.set_shader_parameter("rim_color", rim)
	result.set_shader_parameter("wear", wear)
	result.next_pass = outline_pass
	return result


static func outline(color: Color) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/shared/rendering/ink.gdshader")
	result.set_shader_parameter("color", color)
	return result


static func glow(color: Color, energy: float) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/shared/rendering/glow.gdshader")
	result.set_shader_parameter("color", color)
	result.set_shader_parameter("energy", energy)
	return result


## The light a projection is made of: bright at its edges and ruled with scan lines.
static func hologram(color: Color, strength: float = 1.0) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/shared/rendering/hologram.gdshader")
	result.set_shader_parameter("color", color)
	result.set_shader_parameter("strength", strength)
	return result


## Soft edged light for beams (`span` is their length) and round glows (`span` 0).
static func beam(color: Color, core: float, span: float = 0.0) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = preload("res://src/shared/rendering/beam.gdshader")
	result.set_shader_parameter("color", color)
	result.set_shader_parameter("core", core)
	result.set_shader_parameter("span", span)
	return result
