class_name Finish
## The lit, worn materials of characters and items: the shared plate shader with the surface of a
## material kind and the wear of a family, both from gamedata/shared/rendering/finish/.

const SHADER := preload("res://src/shared/rendering/plate.gdshader")
## Its kinds: what a part is made of.
const KINDS: PackedStringArray = ["paint", "frame", "steel", "plastic", "rubber", "organic", "glass"]
## Its families: who wears it.
const FAMILIES: PackedStringArray = ["enemy", "boss", "item"]
## The width of Hope's black outline, the same on every model.
const OUTLINE := 0.005


static func kind_schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.number("metal"), ColumnSpec.number("rough"), ColumnSpec.number("grime"),
		ColumnSpec.number("chips")]


static func family_schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.number("grime"), ColumnSpec.number("chips"), ColumnSpec.number("veins"),
		ColumnSpec.number("joint"), ColumnSpec.number("detail", 0.1), ColumnSpec.number("rig"), ColumnSpec.number("edge")]


## `corrupt` colors its veins. `shell` is how much of the family's veins it takes, 1 for armor and 0 for
## what stays clean; only armor, at 1, also takes its plate joints.
static func make(color: Color, family: String, kind: String, corrupt: Color, shell: float = 0.0) -> ShaderMaterial:
	var surface: Dictionary = ConfigService.finish_kinds[kind]
	var wear: Dictionary = ConfigService.finish_families[family]
	var result := ShaderMaterial.new()
	result.shader = SHADER
	result.set_shader_parameter("base", color)
	result.set_shader_parameter("corrupt", corrupt)
	result.set_shader_parameter("metal", surface["metal"])
	result.set_shader_parameter("rough", surface["rough"])
	result.set_shader_parameter("grime", wear["grime"] * surface["grime"])
	result.set_shader_parameter("chips", wear["chips"] * surface["chips"])
	result.set_shader_parameter("detail", wear["detail"])
	result.set_shader_parameter("rig", wear["rig"])
	result.set_shader_parameter("edge", wear["edge"])
	_shell(result, wear, shell)
	# As on Hope, rubber and shade have none.
	if kind != "rubber":
		outline(result)
	return result


## Gives an existing plate material its family's edge light and its share of veins and plate joints.
static func dress(material: ShaderMaterial, family: String, shell: float) -> void:
	var wear: Dictionary = ConfigService.finish_families[family]
	material.set_shader_parameter("edge", wear["edge"])
	_shell(material, wear, shell)


## The black outline around what `material` paints. `width` differs only on a model drawn scaled.
static func outline(material: ShaderMaterial, width: float = OUTLINE) -> void:
	var ink := CelMaterials.outline(ConfigService.enemy_palette["ink"])
	ink.set_shader_parameter("width", width)
	material.next_pass = ink


static func _shell(material: ShaderMaterial, wear: Dictionary, shell: float) -> void:
	material.set_shader_parameter("veins", wear["veins"] * shell)
	material.set_shader_parameter("joint", wear["joint"] if shell >= 1.0 else 0.0)
	material.set_shader_parameter("joint_shift", 0.5)
