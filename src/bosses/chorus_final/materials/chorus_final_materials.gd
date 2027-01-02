class_name ChorusFinalMaterials
## The plate of CHORUS's final form: cleaner and glossier than the machine it came out of, cracked
## with its energy. They take the place of the shared ones in its palette.


static func apply(boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	p.armor = _plate(boss, "armor", {"metal": 0.36, "rough": 0.44, "grime": 0.28, "chips": 0.1}, 0.42)
	p.trim = _plate(boss, "trim", {"metal": 0.4, "rough": 0.42, "grime": 0.25, "chips": 0.08}, 0.25)
	p.frame = _plate(boss, "frame", {"metal": 0.45, "rough": 0.38, "grime": 0.2, "chips": 0.06}, 0.0)
	p.metal = _plate(boss, "metal", {"metal": 0.65, "rough": 0.28, "grime": 0.3, "chips": 0.08}, 0.0)
	p.accent = _plate(boss, "accent", {"metal": 0.1, "rough": 0.45, "grime": 0.3, "chips": 0.15}, 0.0)
	boss.gem_material = boss.shine("energy", 1.6)
	boss.eye_material = boss.shine("eye", 2.0)
	boss.crack_material = boss.shine("energy", 1.15)


static func _plate(boss: ChorusFinalVisual, tone: String, values: Dictionary, veins: float) -> ShaderMaterial:
	var result := BossPlate.make(boss, tone, 3.2, values)
	# Dressing it as a boss sets the veins and joints of a big machine: this one is small and sleek.
	result.set_shader_parameter("veins", veins)
	result.set_shader_parameter("joint", 0.0)
	result.set_shader_parameter("edge", 0.3)
	return result
