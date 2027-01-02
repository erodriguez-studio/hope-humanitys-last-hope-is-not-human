class_name ForemanBay
## The assembly bay open in its chest: a canopy and a lip with hazard bands, two pillars with slit lamps,
## and inside them work lamps, a hanging tool and a table with its clamps.


static func build(b: MeshBuilder, boss: ForemanVisual, torso: Node3D) -> void:
	_frame(b, boss)
	_inside(b, boss)
	b.build(torso)


static func _frame(b: MeshBuilder, boss: ForemanVisual) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.frame, Vector3(1.5, 0.28, 0.44), MeshBuilder.place(0, 0.45, 0.42), 0.07)
	EnemyParts.stripes(b, p, MeshBuilder.place(0, 0.45, 0.647), Vector2(0.94, 0.17), 6)
	BossBlocks.block(b, p.armor, Vector3(0.92, 0.18, 0.32), MeshBuilder.place(0, 0.24, 0.36), 0.05)
	EnemyParts.vent(b, p, MeshBuilder.place(0, 0.24, 0.53), Vector2(0.44, 0.09), 2)

	BossBlocks.block(b, p.frame, Vector3(1.52, 0.2, 0.46), MeshBuilder.place(0, 1.7, 0.42), 0.05)
	var hood := MeshBuilder.place(0, 1.66, 0.68, 0, -0.35)
	BossBlocks.block(b, p.trim, Vector3(1.34, 0.24, 0.1), hood, 0.04)
	EnemyParts.stripes(b, p, hood * MeshBuilder.place(0, 0, 0.058), Vector2(1.04, 0.15), 7)

	for side: float in [-1.0, 1.0]:
		BossBlocks.block(b, p.armor, Vector3(0.36, 1.46, 0.62), MeshBuilder.place(side * 0.8, 1.06, 0.28), 0.1)
		BossBlocks.block(b, p.frame, Vector3(0.17, 0.42, 0.05), MeshBuilder.place(side * 0.8, 1.18, 0.6), 0.04)
		b.box(boss.shine("energy", 1.8), Vector3(0.058, 0.28, 0.02), MeshBuilder.place(side * 0.8, 1.18, 0.632), 0.01)
		for y: float in [0.5, 0.64, 1.62]:
			BossBlocks.rivet(b, p.metal, MeshBuilder.place(side * 0.8, y, 0.6), 0.03)
		b.rod(p.metal, Vector3(side * 1.04, 0.78, 0.48), Vector3(side * 1.04, 1.34, 0.48), 0.035)
		for y: float in [0.8, 1.32]:
			b.rod(p.metal, Vector3(side * 0.95, y, 0.48), Vector3(side * 1.04, y, 0.48), 0.028, 6)


static func _inside(b: MeshBuilder, boss: ForemanVisual) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.ink, Vector3(1.28, 1.06, 0.05), MeshBuilder.place(0, 1.08, -0.05), 0.02)
	for side: float in [-1.0, 1.0]:
		b.box(p.trim, Vector3(0.05, 1.04, 0.5), MeshBuilder.place(side * 0.6, 1.08, 0.2), 0.01)
		b.rod(p.trim, Vector3(side * 0.42, 0.6, 0.0), Vector3(side * 0.42, 1.56, 0.0), 0.045)
		MechaParts.cable(b, p.accent, Vector3(side * 0.56, 1.5, 0.04), Vector3(side * 0.34, 1.3, 0.06),
			Vector3(side * 0.56, 1.0, 0.06), Vector3(side * 0.42, 0.8, 0.02), 0.022)
		# Work lamps.
		BossBlocks.block(b, p.frame, Vector3(0.34, 0.13, 0.14), MeshBuilder.place(side * 0.34, 1.42, 0.3), 0.03)
		b.box(boss.shine("lamp", 1.5), Vector3(0.27, 0.075, 0.03), MeshBuilder.place(side * 0.34, 1.4, 0.38), 0.01)
		# The clamps at the corners of the table.
		BossBlocks.block(b, p.accent, Vector3(0.13, 0.2, 0.18), MeshBuilder.place(side * 0.37, 0.82, 0.38), 0.03)
		BossBlocks.block(b, p.accent, Vector3(0.18, 0.07, 0.18), MeshBuilder.place(side * 0.31, 0.93, 0.38), 0.02)
	b.rod(p.metal, Vector3(-0.56, 1.32, 0.0), Vector3(0.56, 1.32, 0.0), 0.028)
	# The tool hanging from the ceiling.
	b.cylinder(p.frame, 0.11, 0.14, MeshBuilder.place(0, 1.57, 0.24), 10)
	b.cylinder(p.metal, 0.055, 0.36, MeshBuilder.place(0, 1.34, 0.24), 10)
	BossBlocks.block(b, p.trim, Vector3(0.28, 0.18, 0.22), MeshBuilder.place(0, 1.14, 0.24), 0.05)
	b.cylinder(p.metal, 0.08, 0.1, MeshBuilder.place(0, 1.01, 0.24), 10)
	for side: float in [-1.0, 1.0]:
		b.box(p.metal, Vector3(0.04, 0.16, 0.06), MeshBuilder.place(side * 0.085, 0.93, 0.24, 0, 0, side * 0.35), 0.008)
	BossBlocks.block(b, p.frame, Vector3(0.9, 0.14, 0.48), MeshBuilder.place(0, 0.66, 0.27), 0.04)
	BossBlocks.block(b, p.metal, Vector3(0.52, 0.05, 0.36), MeshBuilder.place(0, 0.75, 0.27), 0.012)
