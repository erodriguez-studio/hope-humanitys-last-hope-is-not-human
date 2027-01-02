class_name ChorusMaterials
## The lit materials of CHORUS. They take the place of the shared ones in its palette, so every helper that
## builds with that palette gets them too.

const PLATE := preload("res://src/shared/rendering/plate.gdshader")


static func apply(boss: ChorusVisual) -> void:
	var p := boss.palette
	p.armor = _plate(boss, "armor", {"metal": 0.22, "rough": 0.52, "grime": 0.85, "chips": 0.75, "joint": 1.35, "veins": 0.5})
	p.frame = _plate(boss, "frame", {"metal": 0.4, "rough": 0.42, "grime": 0.6, "chips": 0.4, "joint": 0.95})
	p.trim = _plate(boss, "trim", {"metal": 0.35, "rough": 0.48, "grime": 0.75, "chips": 0.65, "joint": 1.0, "veins": 0.25})
	p.metal = _plate(boss, "metal", {"metal": 0.6, "rough": 0.3, "grime": 0.7, "chips": 0.25})
	p.accent = _plate(boss, "accent", {"metal": 0.2, "rough": 0.55, "grime": 0.8, "chips": 0.8})
	# The floor it is set in, and the skin of its cables.
	boss.floor_material = _plate(boss, "frame", {"metal": 0.3, "rough": 0.6, "grime": 0.9, "chips": 0.35,
		"joint": 1.6, "veins": 0.25})
	boss.rubber_material = _plate(boss, "frame", {"metal": 0.1, "rough": 0.32, "grime": 0.4, "chips": 0.0})


static func _plate(boss: ChorusVisual, tone: String, values: Dictionary) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = PLATE
	result.set_shader_parameter("base", boss.tone(tone))
	result.set_shader_parameter("corrupt", boss.tone("energy"))
	for key: String in values:
		result.set_shader_parameter(key, values[key])
	Finish.outline(result)
	return result
