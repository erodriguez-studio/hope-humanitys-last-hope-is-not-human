extends RefCounted
## Dresses a mesh spun of silk, its surfaces in the order thick threads, thin threads and film, in the colors
## `relay_silk` and `relay_energy` of the enemies' palette. Every setting of silk.gdshaderinc is told to all.

const SILK := preload("silk.gdshader")
const SILK_INK := preload("silk_ink.gdshader")
const FILM := preload("film.gdshader")

var _paints: Array[ShaderMaterial] = []


func _init(web: MeshInstance3D) -> void:
	# Only the thick threads carry the black outline.
	var thick := _paint(SILK)
	thick.next_pass = _paint(SILK_INK)
	web.set_surface_override_material(0, thick)
	web.set_surface_override_material(1, _paint(SILK))
	web.set_surface_override_material(2, _paint(FILM))


func tell(setting: StringName, value: Variant) -> void:
	for paint in _paints:
		paint.set_shader_parameter(setting, value)


func _paint(shader: Shader) -> ShaderMaterial:
	var colors := ConfigService.enemy_palette
	var result := ShaderMaterial.new()
	result.shader = shader
	if shader == SILK_INK:
		result.set_shader_parameter("color", colors["ink"])
		result.set_shader_parameter("width", Finish.OUTLINE)
	else:
		result.set_shader_parameter("silk", colors["relay_silk"])
	if shader == SILK:
		result.set_shader_parameter("pulse", colors["relay_energy"])
	_paints.append(result)
	return result
