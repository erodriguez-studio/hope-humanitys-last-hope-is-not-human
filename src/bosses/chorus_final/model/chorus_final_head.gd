class_name ChorusFinalHead
## Its head: a pointed mask with two slanted eyes under a crest of blades swept back, longer on the
## right, and a lit disc over each ear.


static func build(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	_skull(b, boss)
	_face(b, boss)
	_crest(b, boss)
	_ears(b, boss)
	b.build(boss.j["head"])
	_neck(b, boss)
	b.build(boss.j["neck"])


static func _skull(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	MechaParts.hull(b, p.frame, [Vector4(0.0, 0.11, 0.13, -0.02), Vector4(0.1, 0.2, 0.22, -0.02),
		Vector4(0.21, 0.21, 0.23, -0.025), Vector4(0.28, 0.13, 0.15, -0.03)])
	MechaParts.side(b, p.armor, [0.12, 0.21, 0.07, 0.3, -0.08, 0.31, -0.15, 0.22, -0.02, 0.25], 0.11,
		Transform3D.IDENTITY, 0.014)


static func _face(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	MechaParts.front(b, p.armor, [0.0, -0.06, 0.044, -0.018, 0.09, 0.056, 0.097, 0.108, 0.07, 0.142, 0.0, 0.122,
		-0.07, 0.142, -0.097, 0.108, -0.09, 0.056, -0.044, -0.018], 0.045, MeshBuilder.place(0, 0, 0.092), 1.0, 0.012, 0.022)
	for x: float in [-1.0, 1.0]:
		MechaParts.front(b, p.ink, [0.01, 0.084, 0.097, 0.15, 0.092, 0.1, 0.04, 0.07], 0.012,
			MeshBuilder.place(0, 0, 0.128), x, 0.002)
		MechaParts.front(b, boss.eye_material, [0.02, 0.09, 0.084, 0.136, 0.08, 0.107, 0.043, 0.082], 0.014,
			MeshBuilder.place(0, 0, 0.134), x, 0.002)
		# The cheek blades that frame the mask.
		MechaParts.front(b, p.trim, [0.07, 0.02, 0.118, 0.11, 0.13, 0.17, 0.093, 0.13], 0.04,
			MeshBuilder.place(0, 0, 0.07), x, 0.006)
	MechaParts.front(b, p.armor, [0.0, 0.106, 0.055, 0.142, 0.115, 0.152, 0.096, 0.228, 0.0, 0.27, -0.096, 0.228,
		-0.115, 0.152, -0.055, 0.142], 0.052, MeshBuilder.place(0, 0, 0.096), 1.0, 0.012, 0.028)
	MechaParts.front(b, p.metal, [0.0, 0.052, 0.012, 0.13, 0.022, 0.212, 0.0, 0.31, -0.022, 0.212, -0.012, 0.13], 0.016,
		MeshBuilder.place(0, 0, 0.15), 1.0, 0.004)
	MechaParts.front(b, p.trim, [0.0, -0.05, 0.03, -0.008, 0.022, 0.03, 0.0, 0.012, -0.022, 0.03, -0.03, -0.008], 0.016,
		MeshBuilder.place(0, 0, 0.132), 1.0, 0.004)


static func _crest(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	MechaParts.side(b, p.armor, [0.11, 0.24, 0.02, 0.33, -0.17, 0.41, -0.37, 0.4, -0.17, 0.31, -0.08, 0.2], 0.03,
		Transform3D.IDENTITY, 0.008)
	MechaParts.side(b, boss.crack_material, [0.03, 0.3, -0.16, 0.385, -0.3, 0.39, -0.16, 0.365], 0.034,
		Transform3D.IDENTITY, 0.001)
	for x: float in [-1.0, 1.0]:
		var reach := 1.16 if x < 0.0 else 1.0
		var at := MeshBuilder.place(x * 0.092, 0, -0.01, -x * 0.62)
		MechaParts.side(b, p.armor, [0.07, 0.17, -0.02, 0.25, -0.22 * reach, 0.35, -0.41 * reach, 0.37, -0.23 * reach, 0.26,
			-0.1, 0.15], 0.024, at, 0.006)
		MechaParts.side(b, p.metal, [0.04, 0.12, -0.17 * reach, 0.23, -0.34 * reach, 0.21, -0.17 * reach, 0.155, -0.05, 0.085],
			0.022, at * MeshBuilder.place(x * 0.014, 0, 0), 0.005)
		MechaParts.side(b, p.trim, [0.02, 0.06, -0.1, 0.085, -0.2 * reach, 0.05, -0.07, 0.015], 0.02,
			at * MeshBuilder.place(x * 0.008, 0, 0), 0.004)


static func _ears(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	for x: float in [-1.0, 1.0]:
		var at := Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(x * 0.118, 0.1, -0.012))
		b.cylinder(p.frame, 0.058, 0.05, at, 12)
		MechaParts.ring(b, boss.crack_material, 0.038, 0.007, Transform3D(at.basis, at.origin + Vector3(x * 0.027, 0, 0)), 12)
		b.cylinder(p.trim, 0.022, 0.068, at, 8)


static func _neck(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	b.cylinder(p.frame, 0.043, 0.18, MeshBuilder.place(0, 0.06, -0.012), 8)
	for height: float in [0.02, 0.07]:
		b.cylinder(p.metal, 0.056, 0.022, MeshBuilder.place(0, height, -0.012), 8)
	for x: float in [-1.0, 1.0]:
		b.rod(p.trim, Vector3(x * 0.1, -0.03, 0.0), Vector3(x * 0.045, 0.14, 0.01), 0.014, 5)
		b.rod(p.accent, Vector3(x * 0.04, -0.02, 0.045), Vector3(x * 0.028, 0.13, 0.04), 0.007, 4)
