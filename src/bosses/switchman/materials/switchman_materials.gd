class_name SwitchmanMaterials
## SWITCHMAN's surfaces: worn paint and steel and the glass of its cab. No outlines.


static func apply(boss: SwitchmanVisual) -> void:
	var p := boss.palette
	p.armor = _make(boss, "armor", {"metal": 0.3, "rough": 0.5, "grime": 0.65, "chips": 0.16})
	p.accent = _make(boss, "accent", {"metal": 0.3, "rough": 0.5, "grime": 0.55, "chips": 0.16})
	p.frame = _make(boss, "frame", {"metal": 0.4, "rough": 0.5, "grime": 0.5, "chips": 0.12})
	p.trim = _make(boss, "trim", {"metal": 0.55, "rough": 0.42, "grime": 0.65, "chips": 0.18})
	p.metal = _make(boss, "metal", {"metal": 0.7, "rough": 0.3, "grime": 0.55, "chips": 0.1})
	p.ink = _make(boss, "shade", {"metal": 0.1, "rough": 0.8, "grime": 0.3, "chips": 0.0})
	boss.stripe = _make(boss, "stripe", {"metal": 0.3, "rough": 0.5, "grime": 0.65, "chips": 0.2})
	boss.glass = _make(boss, "glass", {"metal": 0.0, "rough": 0.1, "grime": 0.15, "chips": 0.0})


static func _make(boss: SwitchmanVisual, tone: String, values: Dictionary) -> ShaderMaterial:
	return BossPlate.make(boss, tone, 2.4, values)
