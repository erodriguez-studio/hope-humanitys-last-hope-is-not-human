class_name WardenModel
## Geometry of the Warden on a WardenRig: a wide armored cab with a single eye over a furnace grille,
## a flamethrower on the right, a belt fed rotary machine gun on the left and reverse jointed legs.

## Mouths of the two weapons, from their joints.
const GUN_MOUTH := Vector3(0, -0.06, 1.22)
const FLAME_MOUTH := Vector3(0, -0.04, 1.08)


static func build(rig: WardenRig, palette: EnemyPalette) -> void:
	var b := MeshBuilder.new()
	var glow := CelMaterials.glow(ConfigService.enemy_palette["warden_flame"], 1.5)
	_hips(b, rig, palette)
	_torso(b, rig, palette, glow)
	_back(b, rig, palette, glow)
	WardenWeaponModel.gun(b, rig, palette)
	WardenWeaponModel.flamer(b, rig, palette, glow)
	for index in 2:
		_leg(b, rig, palette, index)


static func _hips(b: MeshBuilder, rig: WardenRig, palette: EnemyPalette) -> void:
	b.box(palette.frame, Vector3(0.62, 0.26, 0.46), MeshBuilder.place(0, 0, 0), 0.07)
	b.cylinder(palette.metal, 0.22, 0.14, MeshBuilder.place(0, 0.14, 0), 12)
	b.plate(palette.armor, MeshBuilder.outline([-0.19, 0.1, 0.19, 0.1, 0.13, -0.24, -0.13, -0.24]),
		0.1, MeshBuilder.place(0, 0, 0.26, 0, -0.2), 0.03)
	EnemyParts.stripes(b, palette, MeshBuilder.place(0, -0.1, 0.34, 0, -0.2), Vector2(0.26, 0.09), 3)
	for side: float in [-1.0, 1.0]:
		# Hanging side tassets.
		b.plate(palette.trim, MeshBuilder.outline([-0.2, 0.08, 0.2, 0.08, 0.16, -0.22, -0.02, -0.28, -0.17, -0.2]),
			0.07, MeshBuilder.place(side * 0.56, -0.02, 0.0, side * PI / 2.0, -0.16), 0.022)
	b.build(rig.hips)


static func _torso(b: MeshBuilder, rig: WardenRig, palette: EnemyPalette, glow: Material) -> void:
	# Profile drawn in side view: x is forward.
	b.plate(palette.armor, MeshBuilder.outline(
		[-0.55, 0.12, -0.5, 0.82, -0.15, 0.98, 0.3, 0.9, 0.6, 0.55, 0.52, 0.18, 0.25, 0.02, -0.3, 0.02]),
		1.02, MeshBuilder.place(0, 0, 0, -PI / 2.0), 0.08)
	# Visor slit with the eye under a heavy brow.
	b.box(palette.frame, Vector3(0.74, 0.22, 0.12), MeshBuilder.place(0, 0.5, 0.57), 0.035)
	b.box(palette.ink, Vector3(0.6, 0.1, 0.03), MeshBuilder.place(0, 0.5, 0.64), 0.012)
	palette.add_lens(b, Vector3(0, 0.5, 0.665), 0.066)
	for side: float in [-1.0, 1.0]:
		b.box(palette.eye, Vector3(0.09, 0.028, 0.012), MeshBuilder.place(side * 0.2, 0.5, 0.655), 0.004)
		# Cheek guards and flank plates that break up the cab.
		b.plate(palette.trim, MeshBuilder.outline([-0.08, 0.14, 0.08, 0.14, 0.08, -0.15, -0.02, -0.22, -0.08, -0.12]),
			0.1, MeshBuilder.place(side * 0.44, 0.42, 0.55, side * 0.3), 0.028)
		b.plate(palette.trim, MeshBuilder.outline([-0.36, 0.72, 0.18, 0.74, 0.42, 0.5, 0.36, 0.3, -0.36, 0.3]),
			0.05, MeshBuilder.place(side * 0.525, 0, 0, -PI / 2.0), 0.018)
		EnemyParts.vent(b, palette, MeshBuilder.place(side * 0.555, 0.43, -0.16, side * PI / 2.0), Vector2(0.24, 0.15), 4)
	b.plate(palette.trim, MeshBuilder.outline([-0.42, 0.06, 0.42, 0.06, 0.34, -0.07, -0.34, -0.07]),
		0.24, MeshBuilder.place(0, 0.66, 0.52, 0, 0.3), 0.03)
	# Bolts of the flank plates.
	EnemyParts.flank_bolts(b, palette.metal, 0.551, [Vector2(0.66, -0.3), Vector2(0.67, 0.1), Vector2(0.34, -0.3),
		Vector2(0.34, 0.27)], 0.022, true)
	# Furnace grille.
	b.box(palette.ink, Vector3(0.52, 0.22, 0.05), MeshBuilder.place(0, 0.22, 0.535), 0.02)
	for step in 4:
		b.box(glow, Vector3(0.07, 0.16, 0.02), MeshBuilder.place(-0.165 + step * 0.11, 0.22, 0.565), 0.008)
	b.box(palette.frame, Vector3(0.56, 0.03, 0.05), MeshBuilder.place(0, 0.22, 0.59), 0.008)
	EnemyParts.stripes(b, palette, MeshBuilder.place(0, 0.06, 0.45, 0, 0.55), Vector2(0.6, 0.1), 5)
	# Roof: hatch, searchlight and sensor mast.
	b.box(palette.trim, Vector3(0.46, 0.08, 0.42), MeshBuilder.place(0, 0.97, -0.02), 0.03)
	b.box(palette.accent, Vector3(0.12, 0.03, 0.34), MeshBuilder.place(0, 1.02, -0.02), 0.01)
	var along := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, 0.09, 0.16, Transform3D(along, Vector3(-0.32, 1.02, 0.17)), 10)
	b.cylinder(CelMaterials.glow(Color(1.0, 0.95, 0.8), 1.5), 0.065, 0.015, Transform3D(along, Vector3(-0.32, 1.02, 0.255)), 10)
	b.box(palette.frame, Vector3(0.06, 0.1, 0.06), MeshBuilder.place(-0.32, 0.93, 0.14), 0.015)
	b.rod(palette.metal, Vector3(0.36, 0.92, -0.2), Vector3(0.4, 1.4, -0.34), 0.012, 6)
	b.box(palette.frame, Vector3(0.14, 0.09, 0.07), MeshBuilder.place(0.33, 0.98, -0.18), 0.018)
	b.ball(palette.eye, 0.025, MeshBuilder.place(0.4, 1.41, -0.343))
	b.build(rig.torso)


## Engine, exhaust stacks and the tank that feeds the flamethrower.
static func _back(b: MeshBuilder, rig: WardenRig, palette: EnemyPalette, glow: Material) -> void:
	b.box(palette.frame, Vector3(0.72, 0.52, 0.26), MeshBuilder.place(0, 0.46, -0.6), 0.06)
	for step in 4:
		b.box(palette.metal, Vector3(0.4, 0.035, 0.08), MeshBuilder.place(0.08, 0.28 + step * 0.1, -0.74), 0.01)
	for side: float in [-1.0, 1.0]:
		b.cylinder(palette.metal, 0.085, 0.55, MeshBuilder.place(side * 0.26, 0.96, -0.64, 0, -0.35), 10)
		b.cylinder(palette.frame, 0.11, 0.11, MeshBuilder.place(side * 0.26, 1.21, -0.73, 0, -0.35), 10)
		b.cylinder(glow, 0.075, 0.012, MeshBuilder.place(side * 0.26, 1.262, -0.749, 0, -0.35), 10)
		b.cylinder(palette.frame, 0.16, 0.22, Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3(side * 0.6, 0.45, 0)), 12)
	# Fuel tank, with its straps and warning band.
	b.cylinder(palette.accent, 0.18, 0.56, MeshBuilder.place(-0.46, 0.5, -0.66), 12)
	b.ball(palette.accent, 0.175, MeshBuilder.place(-0.46, 0.78, -0.66))
	for height: float in [0.33, 0.67]:
		b.cylinder(palette.frame, 0.19, 0.055, MeshBuilder.place(-0.46, height, -0.66), 12)
	b.cylinder(palette.ink, 0.183, 0.07, MeshBuilder.place(-0.46, 0.5, -0.66), 12)
	b.cylinder(palette.metal, 0.06, 0.09, MeshBuilder.place(-0.46, 0.97, -0.66), 8)
	b.hose(palette.ink, [Vector3(-0.46, 0.99, -0.66), Vector3(-0.68, 0.94, -0.5), Vector3(-0.72, 0.7, -0.24),
		Vector3(-0.74, 0.42, -0.14)], 0.036)
	b.build(rig.torso)


static func _leg(b: MeshBuilder, rig: WardenRig, palette: EnemyPalette, index: int) -> void:
	var axle := Basis(Vector3.BACK, PI / 2.0)
	var side := -1.0 if index == 0 else 1.0
	b.cylinder(palette.frame, 0.17, 0.26, Transform3D(axle, Vector3.ZERO), 12)
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -WardenRig.UPPER, 0), 0.095)
	b.loft(palette.armor, [
		Vector4(-0.06, 0.14, 0.17, 0), Vector4(-0.3, 0.19, 0.23, 0), Vector4(-0.64, 0.115, 0.135, 0)], 8)
	b.box(palette.trim, Vector3(0.06, 0.34, 0.2), MeshBuilder.place(side * 0.18, -0.3, 0), 0.02)
	EnemyParts.flank_bolts(b, palette.metal, side * 0.211, [Vector2(-0.18, 0.06), Vector2(-0.43, -0.06)], 0.022)
	b.build(rig.uppers[index])
	b.cylinder(palette.frame, 0.135, 0.3, Transform3D(axle, Vector3.ZERO), 12)
	b.cylinder(palette.accent, 0.065, 0.33, Transform3D(axle, Vector3.ZERO), 10)
	b.rod(palette.metal, Vector3.ZERO, Vector3(0, -WardenRig.LOWER, 0), 0.085)
	b.loft(palette.armor, [
		Vector4(-0.2, 0.12, 0.14, 0), Vector4(-0.55, 0.18, 0.21, 0), Vector4(-0.79, 0.125, 0.145, 0)], 8)
	b.loft(palette.accent, [Vector4(-0.62, 0.172, 0.202, 0), Vector4(-0.67, 0.158, 0.186, 0)], 8)
	EnemyParts.vent(b, palette, MeshBuilder.place(side * 0.163, -0.52, 0, side * PI / 2.0), Vector2(0.14, 0.11), 3)
	# Knee guard standing forward, and the ram behind the shin.
	EnemyParts.fin(b, palette.trim, [0.08, 0.2, 0.2, 0.02, 0.19, -0.2, 0.1, -0.3, 0.07, -0.04], 0.2)
	EnemyParts.piston(b, palette, Vector3(0, -0.03, -0.2), Vector3(0, -0.6, -0.17), 0.048)
	b.build(rig.lowers[index])
	b.cylinder(palette.frame, 0.11, 0.26, Transform3D(axle, Vector3.ZERO), 10)
	b.box(palette.armor, Vector3(0.38, 0.14, 0.56), MeshBuilder.place(0, -0.1, 0.06), 0.05)
	b.box(palette.frame, Vector3(0.42, 0.05, 0.6), MeshBuilder.place(0, -0.175, 0.06), 0.015)
	for toe: float in [-1.0, 1.0]:
		b.box(palette.trim, Vector3(0.13, 0.11, 0.18), MeshBuilder.place(toe * 0.11, -0.13, 0.4, toe * 0.12), 0.035)
		EnemyParts.claw(b, palette.metal, 0.14, 0.04, MeshBuilder.place(toe * 0.125, -0.13, 0.48, toe * 0.12, -1.45))
	EnemyParts.spike(b, palette.metal, 0.2, 0.055, MeshBuilder.place(0, -0.13, -0.22, 0, -1.8))
	EnemyParts.flank_bolts(b, palette.metal, side * 0.191, [Vector2(-0.1, -0.1), Vector2(-0.1, 0.2)], 0.022)
	b.build(rig.feet[index])
