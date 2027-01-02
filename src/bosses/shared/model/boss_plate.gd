class_name BossPlate
## The shared worn metal material in a boss's own palette colors.

const SHADER := preload("res://src/shared/rendering/plate.gdshader")


## How much of the veins of its family each tone takes; the armor also takes its plate joints.
const SHELL := {"armor": 1.0, "trim": 0.5}


## `tone` names the palette row, `detail` the fineness of the wear and `values` the material's metal,
## rough, grime and chips.
static func make(boss: BossVisual, tone: String, detail: float, values: Dictionary) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = SHADER
	result.set_shader_parameter("base", boss.tone(tone))
	result.set_shader_parameter("corrupt", boss.tone("energy"))
	result.set_shader_parameter("rig", 1.0)
	result.set_shader_parameter("detail", detail)
	for key: String in values:
		result.set_shader_parameter(key, values[key])
	Finish.dress(result, "boss", SHELL.get(tone, 0.0))
	if tone != "shade":
		Finish.outline(result)
	return result
