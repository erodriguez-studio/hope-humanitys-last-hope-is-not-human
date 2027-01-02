class_name BulwarkWeapons
## The mortar with its drum of shells, and the spiked fist on the right arm.


static func build(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	_mortar(b, rig, p)
	_fist(b, rig, p)


static func _mortar(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	var lean := -0.24
	var mouth := BulwarkModel.MORTAR_MOUTH
	b.cylinder(p.armor, 0.23, 0.44, MeshBuilder.place(0, 0.16, -0.04, 0, lean), 8)
	b.cylinder(p.frame, 0.17, 0.66, MeshBuilder.place(0, 0.33, -0.08, 0, lean), 12)
	for height: float in [0.42, 0.52]:
		b.cylinder(p.accent, 0.205, 0.05, MeshBuilder.place(0, height, -height * 0.243, 0, lean), 12)
	# Square muzzle brake around the mouth.
	var brake := MeshBuilder.place(mouth.x, mouth.y - 0.04, mouth.z + 0.01, 0, lean)
	b.box(p.metal, Vector3(0.46, 0.14, 0.46), brake, 0.05)
	b.cylinder(p.ink, 0.15, 0.02, brake * MeshBuilder.place(0, 0.075, 0), 12)
	for side: float in [-1.0, 1.0]:
		b.box(p.ink, Vector3(0.02, 0.07, 0.3), brake * MeshBuilder.place(side * 0.232, 0, 0), 0.006)
	b.box(p.armor, Vector3(0.6, 0.26, 0.4), MeshBuilder.place(0, -0.03, 0), 0.08)
	# Drum of shells.
	var drum := MeshBuilder.place(-0.34, 0.1, -0.02, 0, 0, PI / 2.0)
	b.cylinder(p.trim, 0.21, 0.22, drum, 12)
	b.cylinder(p.frame, 0.08, 0.26, drum, 8)
	for shell in 5:
		var angle := TAU * shell / 5.0
		b.ball(p.accent, 0.05, MeshBuilder.place(-0.47, 0.1 + cos(angle) * 0.13, -0.02 + sin(angle) * 0.13))
	b.build(rig.mortar)


static func _fist(b: MeshBuilder, rig: BulwarkRig, p: EnemyPalette) -> void:
	b.rod(p.frame, Vector3(0, 0, 0), Vector3(-0.08, -0.46, 0.06), 0.13)
	MechaParts.axle(b, p, Vector3(-0.08, -0.46, 0.06), 0.13, 0.3)
	MechaParts.hull(b, p.armor, [Vector4(-0.94, 0.44, 0.48, 0.18), Vector4(-0.72, 0.48, 0.54, 0.14), Vector4(-0.42, 0.24, 0.28, 0.06)],
		MeshBuilder.place(-0.08, 0, 0))
	b.box(p.accent, Vector3(0.46, 0.07, 0.52), MeshBuilder.place(-0.08, -0.86, 0.17), 0.015)
	MechaParts.side(b, p.trim, [-0.06, -0.46, -0.3, -0.34, -0.16, -0.7], 0.14, MeshBuilder.place(-0.08, 0, 0))
	for shell in 3:
		b.cylinder(p.metal, 0.05, 0.18, MeshBuilder.place(-0.34, -0.66, 0.02 + shell * 0.12), 8)
	MechaParts.hand(b, p, MeshBuilder.place(-0.08, -0.95, 0.2), 1.25, -1.0, 1.1)
	for index in 3:
		EnemyParts.spike(b, p.metal, 0.22, 0.055, MeshBuilder.place(-0.19, -1.16, 0.09 + index * 0.11, 0, 0, PI / 2.0))
	b.build(rig.fist)
