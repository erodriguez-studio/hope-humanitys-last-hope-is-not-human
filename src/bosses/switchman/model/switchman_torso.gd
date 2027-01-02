class_name SwitchmanTorso
## The engine stood on end: its plough, buffer beam and coupling hook, the nose with its grille and
## headlights, the cab on top and the sensor that looks out of it.


static func build(b: MeshBuilder, boss: SwitchmanVisual, hips: Node3D, torso: Node3D) -> void:
	_hips(b, boss, hips)
	_buffers(b, boss, torso)
	_nose(b, boss, torso)
	_cab(b, boss, torso)
	_head(b, boss, torso)
	for index in 2:
		_headlight(b, boss, torso, index)


static func _hips(b: MeshBuilder, boss: SwitchmanVisual, hips: Node3D) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.frame, Vector3(0.92, 0.3, 0.6), MeshBuilder.place(0, 0, -0.06), 0.09)
	BossBlocks.block(b, p.trim, Vector3(0.52, 0.2, 0.68), MeshBuilder.place(0, -0.14, -0.05), 0.07)
	for side: float in [-1.0, 1.0]:
		MechaParts.axle(b, p, Vector3(side * 0.46, -0.02, 0), 0.18, 0.3)
	b.build(hips)


## The buffer beam with its hazard ends and hook, the ribbed plough under it and the waist behind.
static func _buffers(b: MeshBuilder, boss: SwitchmanVisual, torso: Node3D) -> void:
	var p := boss.palette
	b.cylinder(p.frame, 0.32, 0.6, MeshBuilder.place(0, 0.22, -0.14), 12)
	MechaParts.ring(b, p.trim, 0.34, 0.035, MeshBuilder.place(0, 0.14, -0.14))
	for side: float in [-1.0, 1.0]:
		EnemyParts.piston(b, p, Vector3(side * 0.42, -0.05, -0.02), Vector3(side * 0.55, 0.62, 0.08), 0.08)
		MechaParts.cable(b, p.frame, Vector3(side * 0.24, 0.0, -0.36), Vector3(side * 0.7, 0.04, -0.34),
			Vector3(side * 0.74, 0.4, -0.3), Vector3(side * 0.56, 0.62, -0.3), 0.055)

	BossBlocks.block(b, p.frame, Vector3(1.76, 0.34, 0.34), MeshBuilder.place(0, 0.4, 0.5), 0.05)
	for side: float in [-1.0, 1.0]:
		EnemyParts.stripes(b, p, MeshBuilder.place(side * 0.65, 0.4, 0.678), Vector2(0.4, 0.3), 3)
		var buffer := MeshBuilder.place(side * 0.4, 0.4, 0.0, 0, PI / 2.0)
		b.cylinder(p.trim, 0.1, 0.2, MeshBuilder.place(side * 0.4, 0.4, 0.74, 0, PI / 2.0), 14)
		b.cylinder(p.metal, 0.175, 0.08, MeshBuilder.place(side * 0.4, 0.4, 0.86, 0, PI / 2.0), 18)
		b.cylinder(p.trim, 0.12, 0.03, MeshBuilder.place(side * 0.4, 0.4, 0.9, 0, PI / 2.0), 18)
	BossBlocks.block(b, p.trim, Vector3(0.28, 0.22, 0.18), MeshBuilder.place(0, 0.4, 0.72), 0.05)
	MechaParts.ring(b, p.metal, 0.062, 0.024, MeshBuilder.place(0, 0.28, 0.83, 0, PI / 2.0), 12)
	MechaParts.side(b, p.metal, [0.0, 0.24, 0.07, 0.24, 0.07, 0.1, 0.13, 0.02, 0.1, -0.08, -0.01, -0.08, -0.05, 0.0,
		0.01, 0.03, 0.03, -0.02, 0.07, -0.02, 0.07, 0.02, 0.0, 0.1], 0.08, MeshBuilder.place(0, 0, 0.8))

	MechaParts.front(b, p.trim, [-0.78, 0.23, 0.78, 0.23, 0.55, -0.22, -0.55, -0.22], 0.18,
		MeshBuilder.place(0, 0, 0.52), 1.0, 0.04)
	for rib in 5:
		var x := (rib - 2) * 0.25
		b.box(p.frame, Vector3(0.055, 0.4, 0.05), MeshBuilder.place(x * 0.86, 0.01, 0.625, 0, 0, -x * 0.55), 0.008)
	BossBlocks.block(b, p.frame, Vector3(1.14, 0.08, 0.24), MeshBuilder.place(0, -0.22, 0.52), 0.02)
	b.build(torso)


static func _nose(b: MeshBuilder, boss: SwitchmanVisual, torso: Node3D) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.armor, Vector3(1.58, 1.04, 1.06), MeshBuilder.place(0, 1.1, -0.04), 0.13)
	BossBlocks.block(b, p.armor, Vector3(1.28, 0.1, 0.9), MeshBuilder.place(0, 1.66, -0.08), 0.03)
	BossBlocks.block(b, boss.stripe, Vector3(1.605, 0.12, 1.085), MeshBuilder.place(0, 1.04, -0.04), 0.012)
	# The radiator grille and its slats.
	BossBlocks.block(b, p.frame, Vector3(0.9, 0.84, 0.12), MeshBuilder.place(0, 0.99, 0.5), 0.07)
	b.box(p.ink, Vector3(0.76, 0.72, 0.02), MeshBuilder.place(0, 0.99, 0.565), 0.004)
	for slat in 9:
		b.box(p.trim, Vector3(0.76, 0.042, 0.05), MeshBuilder.place(0, 0.67 + slat * 0.08, 0.585, 0, 0.5), 0.006)
	b.box(p.frame, Vector3(0.04, 0.72, 0.06), MeshBuilder.place(0, 0.99, 0.6), 0.008)
	for side: float in [-1.0, 1.0]:
		# Handrails.
		b.rod(p.metal, Vector3(side * 0.58, 0.72, 0.6), Vector3(side * 0.58, 1.22, 0.6), 0.028)
		for y: float in [0.74, 1.2]:
			b.rod(p.metal, Vector3(side * 0.58, y, 0.46), Vector3(side * 0.58, y, 0.6), 0.024, 6)
		# Side hatches and their vents.
		BossBlocks.block(b, p.armor, Vector3(0.05, 0.56, 0.56), MeshBuilder.place(side * 0.8, 0.9, -0.08), 0.012)
		EnemyParts.vent(b, p, MeshBuilder.place(side * 0.838, 0.92, -0.08, side * PI / 2.0), Vector2(0.38, 0.28), 4)
		for x: float in [0.62, 0.72]:
			for y: float in [0.66, 1.54]:
				BossBlocks.rivet(b, p.metal, MeshBuilder.place(side * x, y, 0.5))
		b.cylinder(p.eye, 0.055, 0.04, MeshBuilder.place(side * 0.6, 1.42, -0.59, 0, PI / 2.0), 8)
	# The back: a radiator panel.
	BossBlocks.block(b, p.frame, Vector3(0.94, 0.74, 0.18), MeshBuilder.place(0, 0.97, -0.62), 0.08)
	EnemyParts.vent(b, p, MeshBuilder.place(0, 0.97, -0.725, PI), Vector2(0.64, 0.48), 6)
	b.build(torso)


static func _cab(b: MeshBuilder, boss: SwitchmanVisual, torso: Node3D) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.armor, Vector3(1.08, 0.54, 0.72), MeshBuilder.place(0, 1.98, -0.2), 0.08)
	BossBlocks.block(b, p.trim, Vector3(1.16, 0.09, 0.82), MeshBuilder.place(0, 2.28, -0.2), 0.03)
	BossBlocks.block(b, p.frame, Vector3(0.6, 0.05, 0.5), MeshBuilder.place(0, 2.34, -0.22), 0.02)
	for side: float in [-1.0, 1.0]:
		BossBlocks.block(b, p.frame, Vector3(0.34, 0.32, 0.04), MeshBuilder.place(side * 0.32, 2.02, 0.16), 0.04)
		BossBlocks.block(b, boss.glass, Vector3(0.26, 0.24, 0.04), MeshBuilder.place(side * 0.32, 2.02, 0.178), 0.03)
		b.box(p.frame, Vector3(0.04, 0.32, 0.52), MeshBuilder.place(side * 0.545, 2.02, -0.2), 0.008)
		b.box(boss.glass, Vector3(0.04, 0.24, 0.43), MeshBuilder.place(side * 0.558, 2.02, -0.2), 0.008)
		b.box(p.frame, Vector3(0.04, 0.25, 0.04), MeshBuilder.place(side * 0.568, 2.02, -0.2), 0.006)
	b.build(torso)


## The sensor in front of the cab, which looks around.
static func _head(b: MeshBuilder, boss: SwitchmanVisual, torso: Node3D) -> void:
	var p := boss.palette
	var head := boss.joint(torso, Vector3(0, 1.97, 0.22))
	boss.j["head"] = head
	b.cylinder(p.frame, 0.09, 0.12, MeshBuilder.place(0, -0.2, 0), 10)
	BossBlocks.block(b, p.frame, Vector3(0.44, 0.32, 0.22), MeshBuilder.place(0, 0, 0.04), 0.08)
	BossBlocks.block(b, p.ink, Vector3(0.32, 0.14, 0.04), MeshBuilder.place(0, -0.01, 0.15), 0.03)
	b.box(p.eye, Vector3(0.23, 0.045, 0.02), MeshBuilder.place(0, -0.01, 0.175), 0.006)
	BossBlocks.block(b, p.trim, Vector3(0.48, 0.07, 0.28), MeshBuilder.place(0, 0.18, 0.05), 0.02)
	b.build(head)


## One of its two headlights, `lamp<n>`, which pulse as it signals.
static func _headlight(b: MeshBuilder, boss: SwitchmanVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var lamp := boss.joint(torso, Vector3(side * 0.58, 1.4, 0.53))
	boss.j["lamp%d" % index] = lamp
	var face := MeshBuilder.place(0, 0, 0, 0, PI / 2.0)
	b.cylinder(p.frame, 0.15, 0.1, face, 16)
	MechaParts.ring(b, p.metal, 0.12, 0.024, MeshBuilder.place(0, 0, 0.06, 0, PI / 2.0), 16)
	b.cylinder(boss.shine("energy", 1.7), 0.096, 0.03, MeshBuilder.place(0, 0, 0.055, 0, PI / 2.0), 16)
	BossBlocks.block(b, p.frame, Vector3(0.28, 0.055, 0.14), MeshBuilder.place(0, 0.15, 0.03), 0.02)
	b.build(lamp)
