class_name TurretModel
## Geometry of the turret: base plate, one arm and a head with its barrel and eye.

const PIVOT := 0.34


static func build(visual: TurretVisual) -> void:
	var palette := visual.palette
	var b := MeshBuilder.new()
	_base(b, palette)
	b.build(visual)
	visual.head = Node3D.new()
	visual.head.position = Vector3(0, PIVOT, 0)
	visual.add_child(visual.head)
	visual.barrel = Node3D.new()
	visual.head.add_child(visual.barrel)
	_gun(b, palette)
	b.build(visual.barrel)
	visual.muzzle = Node3D.new()
	visual.muzzle.position = Vector3(0, 0.47, 0)
	visual.barrel.add_child(visual.muzzle)


static func _base(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.loft(palette.frame, [Vector4(0, 0.34, 0.26, 0), Vector4(0.06, 0.32, 0.24, 0), Vector4(0.1, 0.22, 0.18, 0)], 8)
	for side: float in [-1.0, 1.0]:
		b.box(palette.armor, Vector3(0.12, 0.05, 0.3), MeshBuilder.place(side * 0.25, 0.065, 0), 0.012)
		b.cylinder(palette.metal, 0.025, 0.03, MeshBuilder.place(side * 0.26, 0.1, 0.1), 6)
	for side: float in [-1.0, 1.0]:
		b.cylinder(palette.metal, 0.025, 0.03, MeshBuilder.place(side * 0.26, 0.1, -0.1), 6)
		# The line that feeds the head, run up behind the arm.
		b.hose(palette.ink, [Vector3(side * 0.19, 0.07, -0.14), Vector3(side * 0.145, 0.16, -0.19),
			Vector3(side * 0.07, 0.3, -0.21)], 0.016)
	# Slotted steel grille on the front of the mounting plate.
	b.box(palette.armor, Vector3(0.28, 0.064, 0.045), MeshBuilder.place(0, 0.04, 0.227), 0.009)
	for slot in range(-2, 3):
		b.box(palette.ink, Vector3(0.022, 0.035, 0.006), MeshBuilder.place(slot * 0.042, 0.04, 0.25, 0, 0, -0.3), 0.001)
	# A single arm behind the head, so the eye stays clear.
	b.plate(palette.armor, MeshBuilder.outline([-0.13, 0.08, 0.13, 0.08, 0.065, 0.39, -0.065, 0.39]),
		0.06, MeshBuilder.place(0, 0, -0.18), 0.014)

	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, -0.148), [Vector2(-0.09, 0.12), Vector2(0.09, 0.12),
		Vector2(-0.038, 0.355), Vector2(0.038, 0.355)])

## Built pointing along +Y, around the pivot.
static func _gun(b: MeshBuilder, palette: EnemyPalette) -> void:
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.ball(palette.metal, 0.15, Transform3D.IDENTITY)
	b.loft(palette.armor, [Vector4(0.02, 0.158, 0.15, 0), Vector4(0.11, 0.13, 0.125, 0), Vector4(0.17, 0.075, 0.075, 0)], 8)
	b.cylinder(palette.frame, 0.085, 0.04, Transform3D(front, Vector3(0, 0, 0.138)), 12)
	b.cylinder(palette.metal, 0.073, 0.012, Transform3D(front, Vector3(0, 0, 0.158)), 12)
	b.cylinder(palette.ink, 0.061, 0.01, Transform3D(front, Vector3(0, 0, 0.165)), 12)
	palette.add_lens(b, Vector3(0, 0, 0.174), 0.048)
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.117), [Vector2(-0.042, 0.105), Vector2(0.042, 0.105)], 0.011)
	# Armored breech and a narrow steel lip on the red muzzle.
	b.cylinder(palette.frame, 0.084, 0.04, MeshBuilder.place(0, 0.175, 0), 10)
	b.cylinder(palette.metal, 0.072, 0.016, MeshBuilder.place(0, 0.2, 0), 10)
	b.cylinder(palette.metal, 0.078, 0.014, MeshBuilder.place(0, 0.449, 0), 8)
	b.cylinder(palette.frame, 0.055, 0.24, MeshBuilder.place(0, 0.28, 0), 8)
	for height: float in [0.24, 0.31]:
		b.cylinder(palette.metal, 0.068, 0.03, MeshBuilder.place(0, height, 0), 8)
	b.cylinder(palette.accent, 0.075, 0.07, MeshBuilder.place(0, 0.425, 0), 8)
	b.cylinder(palette.ink, 0.035, 0.012, MeshBuilder.place(0, 0.465, 0), 8)
