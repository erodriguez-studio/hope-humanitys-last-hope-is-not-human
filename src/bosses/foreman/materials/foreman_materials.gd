class_name ForemanMaterials
## FOREMAN's surfaces: worn paint and steel and the copper of its welding tip. No outlines.


static func apply(boss: ForemanVisual) -> void:
	var p := boss.palette
	p.armor = _make(boss, "armor", {"metal": 0.3, "rough": 0.5, "grime": 0.6, "chips": 0.16})
	p.accent = _make(boss, "accent", {"metal": 0.3, "rough": 0.5, "grime": 0.55, "chips": 0.18})
	p.frame = _make(boss, "frame", {"metal": 0.4, "rough": 0.5, "grime": 0.5, "chips": 0.12})
	p.trim = _make(boss, "trim", {"metal": 0.55, "rough": 0.42, "grime": 0.65, "chips": 0.18})
	p.metal = _make(boss, "metal", {"metal": 0.7, "rough": 0.3, "grime": 0.55, "chips": 0.1})
	p.ink = _make(boss, "shade", {"metal": 0.1, "rough": 0.8, "grime": 0.3, "chips": 0.0})
	boss.copper = _make(boss, "copper", {"metal": 0.8, "rough": 0.3, "grime": 0.4, "chips": 0.0})


static func _make(boss: ForemanVisual, tone: String, values: Dictionary) -> ShaderMaterial:
	return BossPlate.make(boss, tone, 2.4, values)
