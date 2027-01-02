class_name ArclightMaterials
## ARCLIGHT's surfaces: worn paint and steel and the ceramic of its coil rings. No outlines.


static func apply(boss: ArclightVisual) -> void:
	var p := boss.palette
	p.armor = _make(boss, "armor", {"metal": 0.3, "rough": 0.5, "grime": 0.55, "chips": 0.14})
	p.accent = _make(boss, "accent", {"metal": 0.3, "rough": 0.5, "grime": 0.5, "chips": 0.16})
	p.frame = _make(boss, "frame", {"metal": 0.4, "rough": 0.5, "grime": 0.45, "chips": 0.1})
	p.trim = _make(boss, "trim", {"metal": 0.4, "rough": 0.45, "grime": 0.55, "chips": 0.16})
	p.metal = _make(boss, "metal", {"metal": 0.7, "rough": 0.3, "grime": 0.5, "chips": 0.1})
	p.ink = _make(boss, "shade", {"metal": 0.1, "rough": 0.8, "grime": 0.3, "chips": 0.0})
	boss.ceramic = _make(boss, "ceramic", {"metal": 0.05, "rough": 0.3, "grime": 0.4, "chips": 0.0})


static func _make(boss: ArclightVisual, tone: String, values: Dictionary) -> ShaderMaterial:
	return BossPlate.make(boss, tone, 2.4, values)
