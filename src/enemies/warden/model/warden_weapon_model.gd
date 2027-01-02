class_name WardenWeaponModel
## The Warden's arms: the belt fed rotary machine gun and the flamethrower.

const BARRELS := 6


static func _pauldron(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	var tilt := -side * 0.18
	b.box(palette.armor, Vector3(0.4, 0.22, 0.62), MeshBuilder.place(side * 0.03, 0.25, -0.02, 0, 0, tilt), 0.065)
	b.box(palette.trim, Vector3(0.44, 0.05, 0.66), MeshBuilder.place(side * 0.06, 0.16, -0.02, 0, 0, tilt), 0.018)
	b.box(palette.trim, Vector3(0.26, 0.07, 0.4), MeshBuilder.place(side * 0.01, 0.38, -0.04, 0, 0, tilt), 0.025)
	EnemyParts.stripes(b, palette, MeshBuilder.place(side * 0.04, 0.26, 0.295, 0, 0, tilt), Vector2(0.3, 0.1), 3)
	for z: float in [-0.2, 0.12]:
		b.cylinder(palette.metal, 0.025, 0.03, MeshBuilder.place(side * 0.08, 0.37, z, 0, 0, tilt), 6)


static func gun(b: MeshBuilder, rig: WardenRig, palette: EnemyPalette) -> void:
	var along := Basis(Vector3.RIGHT, PI / 2.0)
	var across := Basis(Vector3.BACK, PI / 2.0)
	_pauldron(b, palette, 1.0)
	b.box(palette.frame, Vector3(0.32, 0.36, 0.62), MeshBuilder.place(0, -0.04, 0.1), 0.08)
	b.box(palette.armor, Vector3(0.36, 0.14, 0.4), MeshBuilder.place(0, 0.09, 0.14), 0.04)
	b.cylinder(palette.metal, 0.2, 0.16, Transform3D(along, Vector3(0, -0.06, 0.44)), 12)
	# Ammunition drum and the belt that feeds the breech.
	b.cylinder(palette.armor, 0.23, 0.24, Transform3D(across, Vector3(0.26, -0.16, -0.14)), 12)
	b.cylinder(palette.accent, 0.17, 0.26, Transform3D(across, Vector3(0.26, -0.16, -0.14)), 12)
	b.cylinder(palette.frame, 0.07, 0.29, Transform3D(across, Vector3(0.26, -0.16, -0.14)), 10)
	for step in 7:
		var share := step / 6.0
		var at := Vector3(lerpf(0.27, 0.13, share), -0.37 + sin(share * PI) * -0.07 + share * 0.19, lerpf(-0.08, 0.34, share))
		b.box(palette.metal, Vector3(0.1, 0.045, 0.045), MeshBuilder.place(at.x, at.y, at.z, 0.3), 0.012)
		b.box(palette.accent, Vector3(0.11, 0.022, 0.022), MeshBuilder.place(at.x, at.y + 0.028, at.z, 0.3), 0.008)
	# Bolts of the casing and of the drum's face.
	EnemyParts.flank_bolts(b, palette.metal, 0.181, [Vector2(0.09, 0.02), Vector2(0.09, 0.28)], 0.022)
	for index in 6:
		var around := TAU * index / 6.0
		EnemyParts.flank_bolts(b, palette.metal, 0.381, [Vector2(-0.16 + cos(around) * 0.2, -0.14 + sin(around) * 0.2)], 0.018)
	b.build(rig.arms[1])
	for index in BARRELS:
		var angle := TAU * index / BARRELS
		var out := Vector3(cos(angle) * 0.105, sin(angle) * 0.105, 0)
		b.cylinder(palette.metal, 0.038, 0.78, Transform3D(along, out + Vector3(0, 0, 0.39)), 8)
		b.cylinder(palette.ink, 0.022, 0.012, Transform3D(along, out + Vector3(0, 0, 0.783)), 8)
	b.cylinder(palette.frame, 0.04, 0.7, Transform3D(along, Vector3(0, 0, 0.35)), 8)
	for z: float in [0.14, 0.46, 0.68]:
		b.cylinder(palette.frame, 0.155, 0.055, Transform3D(along, Vector3(0, 0, z)), 12)
	b.build(rig.barrels)


static func flamer(b: MeshBuilder, rig: WardenRig, palette: EnemyPalette, glow: Material) -> void:
	var along := Basis(Vector3.RIGHT, PI / 2.0)
	_pauldron(b, palette, -1.0)
	b.box(palette.armor, Vector3(0.3, 0.32, 0.62), MeshBuilder.place(0, -0.04, 0.1), 0.08)
	b.box(palette.trim, Vector3(0.05, 0.16, 0.44), MeshBuilder.place(-0.17, -0.04, 0.12), 0.016)
	b.box(glow, Vector3(0.014, 0.035, 0.28), MeshBuilder.place(-0.198, -0.04, 0.12), 0.005)
	EnemyParts.flank_bolts(b, palette.metal, -0.196, [Vector2(0.015, -0.07), Vector2(0.015, 0.31), Vector2(-0.095, -0.07),
		Vector2(-0.095, 0.31)], 0.018)
	b.cylinder(palette.metal, 0.11, 0.54, Transform3D(along, Vector3(0, -0.04, 0.66)), 12)
	# Pressure bottles and feed pipe under the barrel.
	b.cylinder(palette.accent, 0.095, 0.44, Transform3D(along, Vector3(0, -0.24, 0.3)), 10)
	b.ball(palette.frame, 0.098, MeshBuilder.place(0, -0.24, 0.53))
	b.hose(palette.frame, [Vector3(0, -0.24, 0.54), Vector3(0, -0.19, 0.74), Vector3(0, -0.13, 0.96)], 0.028)
	# Heat shield rings over a flared, scorched nozzle.
	for z: float in [0.5, 0.62, 0.74]:
		b.cylinder(palette.frame, 0.14, 0.045, Transform3D(along, Vector3(0, -0.04, z)), 12)
	b.loft(palette.frame, [Vector4(0.86, 0.12, 0.12, 0), Vector4(1.07, 0.19, 0.19, 0)], 10,
		Transform3D(along, Vector3(0, -0.04, 0)))
	b.cylinder(glow, 0.155, 0.014, Transform3D(along, Vector3(0, -0.04, 1.068)), 12)
	b.cylinder(palette.ink, 0.115, 0.022, Transform3D(along, Vector3(0, -0.04, 1.072)), 12)
	b.rod(palette.metal, Vector3(0, -0.13, 0.94), Vector3(0, -0.17, 1.09), 0.018, 6)
	b.build(rig.arms[0])
