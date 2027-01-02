class_name ForemanTorso
## Its pelvis, the bulk behind the assembly bay, the cabin on top with its sensor and the corner lamps.


static func build(b: MeshBuilder, boss: ForemanVisual, hips: Node3D, torso: Node3D) -> void:
	_hips(b, boss, hips)
	_body(b, boss, torso)
	_head(b, boss, torso)


static func _hips(b: MeshBuilder, boss: ForemanVisual, hips: Node3D) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.frame, Vector3(1.22, 0.3, 0.66), MeshBuilder.place(0, 0, -0.05), 0.09)
	BossBlocks.block(b, p.trim, Vector3(0.6, 0.38, 0.2), MeshBuilder.place(0, -0.1, 0.3), 0.11)
	EnemyParts.vent(b, p, MeshBuilder.place(0, -0.08, 0.41), Vector2(0.38, 0.18), 4)
	for side: float in [-1.0, 1.0]:
		MechaParts.axle(b, p, Vector3(side * 0.52, -0.02, 0), 0.19, 0.3)
		BossBlocks.block(b, p.armor, Vector3(0.24, 0.34, 0.58), MeshBuilder.place(side * 0.34, 0.03, 0.02), 0.07)
	b.build(hips)


static func _body(b: MeshBuilder, boss: ForemanVisual, torso: Node3D) -> void:
	var p := boss.palette
	var glow := boss.shine("energy", 1.8)
	b.cylinder(p.frame, 0.36, 0.42, MeshBuilder.place(0, 0.14, -0.2), 12)
	MechaParts.ring(b, p.trim, 0.38, 0.04, MeshBuilder.place(0, 0.1, -0.2))
	for side: float in [-1.0, 1.0]:
		EnemyParts.piston(b, p, Vector3(side * 0.46, -0.06, 0.08), Vector3(side * 0.64, 0.42, 0.14), 0.085)
		MechaParts.cable(b, p.frame, Vector3(side * 0.56, 0.3, 0.42), Vector3(side * 0.85, -0.06, 0.52),
			Vector3(side * 1.1, 0.06, 0.1), Vector3(side * 0.92, 0.56, -0.12), 0.065)
		MechaParts.axle(b, p, Vector3(side * 1.04, 1.56, -0.1), 0.25, 0.36)
	BossBlocks.block(b, p.armor, Vector3(1.74, 1.42, 0.72), MeshBuilder.place(0, 1.07, -0.44), 0.17)
	for side: float in [-1.0, 1.0]:
		EnemyParts.vent(b, p, MeshBuilder.place(side * 0.4, 1.0, -0.805, PI), Vector2(0.52, 0.62), 7)
	# The cabin on top.
	BossBlocks.block(b, p.armor, Vector3(1.08, 0.46, 0.74), MeshBuilder.place(0, 2.0, -0.32), 0.09)
	BossBlocks.block(b, p.armor, Vector3(0.82, 0.11, 0.58), MeshBuilder.place(0, 2.27, -0.34), 0.03)
	for side: float in [-1.0, 1.0]:
		EnemyParts.vent(b, p, MeshBuilder.place(side * 0.546, 2.0, -0.32, side * PI / 2.0), Vector2(0.42, 0.24), 4)
		# A lamp at each upper corner.
		BossBlocks.block(b, p.armor, Vector3(0.38, 0.3, 0.38), MeshBuilder.place(side * 0.8, 1.92, 0.2), 0.07)
		BossBlocks.block(b, p.ink, Vector3(0.26, 0.11, 0.03), MeshBuilder.place(side * 0.8, 1.92, 0.4), 0.025)
		b.box(glow, Vector3(0.19, 0.045, 0.02), MeshBuilder.place(side * 0.8, 1.92, 0.42), 0.006)
	BossBlocks.block(b, p.frame, Vector3(1.34, 0.5, 0.3), MeshBuilder.place(0, 1.78, -0.76), 0.08)
	b.build(torso)


static func _head(b: MeshBuilder, boss: ForemanVisual, torso: Node3D) -> void:
	var p := boss.palette
	var head := boss.joint(torso, Vector3(0, 2.02, 0.14))
	boss.j["head"] = head
	b.cylinder(p.frame, 0.13, 0.14, MeshBuilder.place(0, -0.2, -0.04), 10)
	BossBlocks.block(b, p.frame, Vector3(0.58, 0.38, 0.32), MeshBuilder.place(0, 0, 0.04), 0.1)
	BossBlocks.block(b, p.ink, Vector3(0.42, 0.17, 0.04), MeshBuilder.place(0, -0.01, 0.2), 0.04)
	b.box(p.eye, Vector3(0.3, 0.06, 0.02), MeshBuilder.place(0, -0.01, 0.228), 0.008)
	BossBlocks.block(b, p.armor, Vector3(0.68, 0.1, 0.38), MeshBuilder.place(0, 0.23, 0.05), 0.03)
	for side: float in [-1.0, 1.0]:
		BossBlocks.block(b, p.armor, Vector3(0.11, 0.3, 0.3), MeshBuilder.place(side * 0.34, -0.01, 0.01), 0.04)
	b.build(head)
