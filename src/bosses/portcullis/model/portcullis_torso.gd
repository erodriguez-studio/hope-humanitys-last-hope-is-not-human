class_name PortcullisTorso
## The keep: pelvis, a chest as wide as a gatehouse around its cannon, its hoses, the barred gate that
## drops over it and the crested head.


static func build(b: MeshBuilder, boss: PortcullisVisual, hips: Node3D, torso: Node3D) -> void:
	_hips(b, boss, hips)
	_chest(b, boss, torso)
	_hoses(b, boss, torso)
	_cannon(b, boss, torso)
	_grille(b, boss, torso)
	_head(b, boss, torso)


static func _hips(b: MeshBuilder, boss: PortcullisVisual, hips: Node3D) -> void:
	var p := boss.palette
	MechaParts.hull(b, p.frame, [Vector4(-0.3, 0.7, 0.6, 0), Vector4(0.25, 1.1, 0.8, 0)])
	b.box(p.armor, Vector3(1.24, 0.18, 0.86), MeshBuilder.place(0, 0.14, 0), 0.05)
	# The front guard and its grille.
	MechaParts.front(b, p.trim, [-0.42, 0.32, 0.42, 0.32, 0.45, 0.06, 0.22, -0.56, -0.22, -0.56, -0.45, 0.06], 0.24,
		MeshBuilder.place(0, 0, 0.5), 1.0, 0.07)
	MechaParts.front(b, p.armor, [-0.38, 0.36, 0.38, 0.36, 0.28, 0.1, -0.28, 0.1], 0.14, MeshBuilder.place(0, 0, 0.62), 1.0, 0.035)
	PortcullisParts.louvers(b, p, MeshBuilder.place(0, -0.09, 0.64), Vector2(0.38, 0.28), 4)
	for side: float in [-1.0, 1.0]:
		b.box(p.armor, Vector3(0.7, 0.62, 0.74), MeshBuilder.place(side * 0.84, -0.05, 0.1), 0.1)
		b.box(p.frame, Vector3(0.72, 0.05, 0.76), MeshBuilder.place(side * 0.84, 0.07, 0.1), 0.01)
		MechaParts.front(b, p.trim, [1.12, 0.26, 1.34, 0.14, 1.46, -0.44, 1.16, -0.66, 1.0, -0.3], 0.82,
			MeshBuilder.place(0, 0, 0.06), side, 0.07)
		PortcullisParts.slashes(b, p.accent, MeshBuilder.place(side * 0.78, 0.17, 0.48), 0.1)
		PortcullisParts.rivet(b, p, Vector3(side * 0.82, -0.14, 0.48))
	MechaParts.front(b, p.armor, [-0.5, 0.16, 0.5, 0.16, 0.36, -0.62, -0.36, -0.62], 0.18,
		MeshBuilder.place(0, 0, -0.46, 0, 0.14), 1.0, 0.05)
	b.build(hips)


static func _chest(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D) -> void:
	var p := boss.palette
	for step in 4:
		b.box(p.frame, Vector3(0.86 - (step % 2) * 0.2, 0.19, 0.7), MeshBuilder.place(0, 0.02 + step * 0.19, 0), 0.05)
	MechaParts.hull(b, p.armor, [Vector4(0.64, 1.1, 0.86, -0.02), Vector4(1.0, 1.7, 1.16, 0), Vector4(1.7, 2.3, 1.3, -0.08),
		Vector4(2.04, 1.86, 1.04, -0.14)])
	for side: float in [-1.0, 1.0]:
		# Olive breast blocks with their grilles.
		MechaParts.front(b, p.trim, [0.48, 1.96, 0.98, 2.07, 1.32, 1.66, 1.26, 1.2, 0.5, 1.2], 0.46,
			MeshBuilder.place(0, 0, 0.56), side, 0.09)
		PortcullisParts.louvers(b, p, MeshBuilder.place(side * 0.86, 1.52, 0.8), Vector2(0.5, 0.38), 5)
		PortcullisParts.rivet(b, p, Vector3(side * 0.64, 1.88, 0.8))
		PortcullisParts.rivet(b, p, Vector3(side * 1.1, 1.86, 0.8))
		MechaParts.front(b, p.armor, [0.46, 1.18, 1.14, 1.14, 0.8, 0.62, 0.38, 0.56], 0.3,
			MeshBuilder.place(0, 0, 0.54), side, 0.06)
	# Grilles down the flanks of the keep.
	for side: float in [-1.0, 1.0]:
		PortcullisParts.louvers(b, p, MeshBuilder.place(side * 0.955, 1.26, -0.08, side * PI / 2.0), Vector2(0.5, 0.3), 5)
	# The grey collar over the cannon.
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.0, 1.86, 0.3, 1.9, 0.52, 2.14, 0.72, 2.02, 0.34, 1.6, 0.0, 1.6], 0.24,
			MeshBuilder.place(0, 0, 0.66), side, 0.045)
	MechaParts.front(b, p.armor, [-0.44, 0.64, 0.44, 0.64, 0.32, 0.26, -0.32, 0.26], 0.2,
		MeshBuilder.place(0, 0, 0.56), 1.0, 0.05)
	PortcullisParts.slashes(b, p.accent, MeshBuilder.place(0, 0.45, 0.67), 0.15)
	b.build(torso)


## Two ribbed hoses from the sides of the cannon down into the pelvis.
static func _hoses(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D) -> void:
	var p := boss.palette
	for side: float in [-1.0, 1.0]:
		var from := Vector3(side * 0.8, 0.94, 0.5)
		var pull_a := Vector3(side * 1.2, 0.6, 0.72)
		var pull_b := Vector3(side * 0.98, 0.02, 0.76)
		var to := Vector3(side * 0.36, 0.2, 0.52)
		MechaParts.cable(b, p.frame, from, pull_a, pull_b, to, 0.12, 12)
		for step in range(1, 12):
			var at := from.bezier_interpolate(pull_a, pull_b, to, step / 12.0)
			var next := from.bezier_interpolate(pull_a, pull_b, to, (step + 0.3) / 12.0)
			b.rod(p.metal if step == 2 or step == 10 else p.frame, at, next, 0.155, 10)
	b.build(torso)


static func _cannon(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D) -> void:
	var p := boss.palette
	var y := PortcullisModel.CORE
	var lie := MeshBuilder.place(0, y, 0.64, 0, PI / 2.0)
	b.cylinder(p.frame, 0.5, 0.26, lie, 8)
	MechaParts.ring(b, p.armor, 0.5, 0.085, MeshBuilder.place(0, y, 0.74, 0, PI / 2.0), 8)
	b.cylinder(p.ink, 0.36, 0.34, lie, 18)
	MechaParts.ring(b, p.frame, 0.29, 0.05, MeshBuilder.place(0, y, 0.82, 0, PI / 2.0), 16)
	b.cylinder(boss.shine("energy", 1.3), 0.23, 0.36, lie, 18)
	b.cylinder(boss.shine("energy", 2.3), 0.13, 0.38, lie, 14)
	b.ball(CelMaterials.beam(boss.tone("energy"), 0.2), 0.3, MeshBuilder.place(0, y, 0.82))
	b.build(torso)


## Steel bars that drop out of the way of the cannon.
static func _grille(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D) -> void:
	var p := boss.palette
	var gate := boss.joint(torso, Vector3(0, PortcullisModel.CORE, 1.02))
	boss.j["gate"] = gate
	for side: float in [-1.0, 1.0]:
		b.cylinder(p.metal, 0.055, 0.98, MeshBuilder.place(side * 0.24, -0.02, 0), 10)
		for height: float in [-0.5, 0.46]:
			b.box(p.frame, Vector3(0.15, 0.1, 0.15), MeshBuilder.place(side * 0.24, height, 0), 0.025)
	for height: float in [0.36, -0.07, -0.13, -0.42]:
		b.rod(p.metal, Vector3(-0.42, height, 0.04), Vector3(0.42, height, 0.04), 0.038, 10)
		for side: float in [-1.0, 1.0]:
			b.box(p.metal, Vector3(0.07, 0.11, 0.11), MeshBuilder.place(side * 0.42, height, 0.04), 0.02)
	for height: float in [0.42, -0.46]:
		b.box(p.metal, Vector3(0.22, 0.13, 0.12), MeshBuilder.place(0, height, 0.02), 0.03)
	b.build(gate)


static func _head(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D) -> void:
	var p := boss.palette
	var head := boss.joint(torso, Vector3(0, 2.02, 0.22))
	boss.j["head"] = head
	b.cylinder(p.frame, 0.24, 0.24, MeshBuilder.place(0, 0.02, 0), 10)
	MechaParts.hull(b, p.armor, [Vector4(0.08, 0.52, 0.56, 0.04), Vector4(0.38, 0.72, 0.7, 0), Vector4(0.6, 0.44, 0.5, -0.04)])
	b.box(p.ink, Vector3(0.56, 0.15, 0.08), MeshBuilder.place(0, 0.35, 0.34), 0.02)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.eye, [0.0, 0.29, 0.25, 0.36, 0.25, 0.41, 0.0, 0.335], 0.02, MeshBuilder.place(0, 0, 0.385), side, 0.004)
		b.box(p.armor, Vector3(0.16, 0.3, 0.3), MeshBuilder.place(side * 0.4, 0.27, 0.02), 0.04)
		PortcullisParts.louvers(b, p, MeshBuilder.place(side * 0.4, 0.23, 0.175), Vector2(0.1, 0.16), 3)
	MechaParts.front(b, p.armor, [-0.3, 0.42, 0.3, 0.42, 0.22, 0.56, -0.22, 0.56], 0.16, MeshBuilder.place(0, 0, 0.3), 1.0, 0.035)
	MechaParts.front(b, p.armor, [-0.21, 0.26, 0.21, 0.26, 0.13, 0.05, -0.13, 0.05], 0.14, MeshBuilder.place(0, 0, 0.34), 1.0,
		0.035, 0.04)
	# The crest.
	MechaParts.side(b, p.armor, [0.2, 0.54, 0.13, 1.08, -0.02, 1.08, -0.22, 0.54], 0.1)
	b.box(p.accent, Vector3(0.05, 0.16, 0.02), MeshBuilder.place(0, 0.71, 0.185, 0, -0.13), 0.005)
	b.build(head)
