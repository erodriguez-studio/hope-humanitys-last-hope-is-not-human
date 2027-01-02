class_name RelayMaterials
## The worn, lit metal of RELAY. It takes the place of the shared materials in its palette.

static func apply(boss: RelayVisual) -> void:
	var p := boss.palette
	p.armor = _plate(boss, "armor", {"metal": 0.3, "rough": 0.55, "grime": 0.45, "chips": 0.12})
	p.frame = _plate(boss, "frame", {"metal": 0.35, "rough": 0.5, "grime": 0.4, "chips": 0.12})
	p.trim = _plate(boss, "trim", {"metal": 0.35, "rough": 0.5, "grime": 0.45, "chips": 0.2})
	p.metal = _plate(boss, "metal", {"metal": 0.6, "rough": 0.35, "grime": 0.5, "chips": 0.12})
	p.accent = _plate(boss, "accent", {"metal": 0.1, "rough": 0.4, "grime": 0.25, "chips": 0.0})


static func _plate(boss: RelayVisual, tone: String, values: Dictionary) -> ShaderMaterial:
	return BossPlate.make(boss, tone, 1.9, values)
