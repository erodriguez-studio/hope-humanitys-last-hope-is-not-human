class_name ArclightTorso
## Its pelvis, the segmented waist with its corrugated cables, the chest with its vents and lit core, and
## the visored head.


static func build(b: MeshBuilder, boss: ArclightVisual, hips: Node3D, torso: Node3D) -> void:
	_hips(b, boss, hips)
	_waist(b, boss, torso)
	_chest(b, boss, torso)
	_head(b, boss, torso)


static func _hips(b: MeshBuilder, boss: ArclightVisual, hips: Node3D) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.frame, Vector3(0.52, 0.24, 0.32), MeshBuilder.place(0, 0.02, -0.02), 0.08)
	MechaParts.front(b, p.trim, [-0.25, 0.28, 0.25, 0.28, 0.21, 0.1, 0.11, -0.16, -0.11, -0.16, -0.21, 0.1], 0.16,
		MeshBuilder.place(0, 0, 0.17), 1.0, 0.045)
	b.box(p.accent, Vector3(0.14, 0.055, 0.03), MeshBuilder.place(0, 0.19, 0.262), 0.012)
	for side: float in [-1.0, 1.0]:
		BossBlocks.block(b, p.frame, Vector3(0.11, 0.15, 0.22), MeshBuilder.place(side * 0.3, 0.2, 0.05), 0.03)
		MechaParts.axle(b, p, Vector3(side * 0.28, -0.02, 0), 0.13, 0.22)
	b.build(hips)


static func _waist(b: MeshBuilder, boss: ArclightVisual, torso: Node3D) -> void:
	var p := boss.palette
	b.cylinder(p.frame, 0.08, 0.5, MeshBuilder.place(0, 0.22, -0.08), 8)
	for step in 5:
		BossBlocks.block(b, p.frame, Vector3(0.26 + step * 0.028, 0.085, 0.24), MeshBuilder.place(0, 0.02 + step * 0.095, 0.02), 0.03)
	for side: float in [-1.0, 1.0]:
		_corrugated(b, boss, Vector3(side * 0.36, 0.68, 0.06), Vector3(side * 0.62, 0.44, 0.14),
			Vector3(side * 0.22, 0.22, 0.14), Vector3(side * 0.36, -0.1, 0.04))
	b.build(torso)


## A ribbed yellow cable bending from `from` to `to`.
static func _corrugated(b: MeshBuilder, boss: ArclightVisual, from: Vector3, pull_a: Vector3, pull_b: Vector3, to: Vector3) -> void:
	var p := boss.palette
	MechaParts.cable(b, p.accent, from, pull_a, pull_b, to, 0.035, 12)
	for step in range(1, 12):
		var at := from.bezier_interpolate(pull_a, pull_b, to, step / 12.0)
		var ahead := from.bezier_interpolate(pull_a, pull_b, to, (step + 0.4) / 12.0)
		b.rod(p.accent if step % 4 != 0 else p.metal, at, ahead, 0.047, 8)


static func _chest(b: MeshBuilder, boss: ArclightVisual, torso: Node3D) -> void:
	var p := boss.palette
	var glow := boss.shine("energy", 2.0)
	BossBlocks.block(b, p.armor, Vector3(0.62, 0.4, 0.42), MeshBuilder.place(0, 0.6, -0.02), 0.13)
	for side: float in [-1.0, 1.0]:
		BossBlocks.block(b, p.armor, Vector3(0.5, 0.44, 0.52), MeshBuilder.place(side * 0.37, 0.92, 0.0), 0.1)
		MechaParts.front(b, p.armor, [0.14, 0.76, 0.54, 0.74, 0.4, 0.52, 0.2, 0.44], 0.4, MeshBuilder.place(0, 0, 0.02), side, 0.05)
		# The vent slats of each breast.
		BossBlocks.block(b, p.frame, Vector3(0.29, 0.22, 0.03), MeshBuilder.place(side * 0.39, 0.92, 0.265), 0.025)
		for slat in 3:
			b.box(p.ink, Vector3(0.24, 0.032, 0.02), MeshBuilder.place(side * 0.39, 0.858 + slat * 0.062, 0.29), 0.004)
		BossBlocks.block(b, p.trim, Vector3(0.22, 0.1, 0.3), MeshBuilder.place(side * 0.22, 1.18, 0.06, 0, 0, side * 0.2), 0.03)
	# The square socket over the core.
	BossBlocks.block(b, p.trim, Vector3(0.34, 0.34, 0.16), MeshBuilder.place(0, 0.98, 0.25), 0.04)
	BossBlocks.block(b, p.ink, Vector3(0.19, 0.19, 0.03), MeshBuilder.place(0, 0.99, 0.33), 0.025)
	# The core in its bolted ring.
	var lie := MeshBuilder.place(0, 0.57, 0.27, 0, PI / 2.0)
	b.cylinder(p.trim, 0.215, 0.14, lie, 24)
	MechaParts.ring(b, p.metal, 0.15, 0.028, MeshBuilder.place(0, 0.57, 0.35, 0, PI / 2.0), 24)
	b.cylinder(glow, 0.12, 0.03, MeshBuilder.place(0, 0.57, 0.345, 0, PI / 2.0), 24)
	for bolt in 8:
		var angle := TAU * (bolt + 0.5) / 8.0
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(sin(angle) * 0.185, 0.57 + cos(angle) * 0.185, 0.348), 0.018)
	# The pack behind that carries the coils.
	BossBlocks.block(b, p.frame, Vector3(0.86, 0.48, 0.26), MeshBuilder.place(0, 0.94, -0.33), 0.09)
	EnemyParts.vent(b, p, MeshBuilder.place(0, 0.9, -0.47, PI), Vector2(0.4, 0.28), 4)
	b.build(torso)


static func _head(b: MeshBuilder, boss: ArclightVisual, torso: Node3D) -> void:
	var p := boss.palette
	var head := boss.joint(torso, Vector3(0, 1.29, 0.03))
	boss.j["head"] = head
	b.cylinder(p.frame, 0.1, 0.18, MeshBuilder.place(0, -0.02, 0), 10)
	BossBlocks.block(b, p.armor, Vector3(0.46, 0.36, 0.42), MeshBuilder.place(0, 0.21, -0.02), 0.13)
	BossBlocks.block(b, p.armor, Vector3(0.24, 0.1, 0.3), MeshBuilder.place(0, 0.4, -0.03), 0.06)
	BossBlocks.block(b, p.frame, Vector3(0.37, 0.14, 0.05), MeshBuilder.place(0, 0.2, 0.19), 0.04)
	b.box(p.eye, Vector3(0.29, 0.05, 0.02), MeshBuilder.place(0, 0.2, 0.222), 0.008)
	BossBlocks.block(b, p.armor, Vector3(0.42, 0.07, 0.12), MeshBuilder.place(0, 0.31, 0.17), 0.025)
	MechaParts.front(b, p.trim, [-0.12, 0.13, 0.12, 0.13, 0.07, -0.01, -0.07, -0.01], 0.13, MeshBuilder.place(0, 0, 0.18), 1.0, 0.025)
	for side: float in [-1.0, 1.0]:
		var ear := MeshBuilder.place(side * 0.245, 0.2, -0.02, 0, 0, PI / 2.0)
		b.cylinder(p.metal, 0.1, 0.06, ear, 16)
		b.cylinder(p.frame, 0.055, 0.075, ear, 12)
	b.build(head)
