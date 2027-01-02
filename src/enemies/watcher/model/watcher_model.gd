class_name WatcherModel
## Geometry of the watcher: a red eyed sphere, which fires from its eye, and four hooked arms.

const RADIUS := 0.27


static func build(visual: WatcherVisual) -> void:
	var palette := visual.palette
	var b := MeshBuilder.new()
	_body(b, palette)
	b.build(visual.body)
	for side: float in [-1.0, 1.0]:
		for height: float in [-1.0, 1.0]:
			var arm := Node3D.new()
			arm.position = Vector3(side * 0.25, height * 0.08, 0)
			visual.body.add_child(arm)
			_arm(b, palette, side, height)
			b.build(arm)
			visual.arms.append(arm)
	# The laser leaves from the eye.
	visual.muzzle = Node3D.new()
	visual.muzzle.position = Vector3(0, 0, 0.31)
	visual.body.add_child(visual.muzzle)


static func _body(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.ball(palette.metal, RADIUS, Transform3D.IDENTITY)
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, 0.2, 0.08, Transform3D(front, Vector3(0, 0, 0.21)), 14)
	b.cylinder(palette.accent, 0.155, 0.03, Transform3D(front, Vector3(0, 0, 0.26)), 14)
	b.cylinder(palette.ink, 0.125, 0.02, Transform3D(front, Vector3(0, 0, 0.278)), 14)
	palette.add_lens(b, Vector3(0, 0, 0.29), 0.085)
	# Four retaining tabs around the lens.
	for i in 4:
		var angle := PI * 0.25 + i * PI * 0.5
		b.box(palette.metal, Vector3(0.042, 0.024, 0.018),
			MeshBuilder.place(cos(angle) * 0.142, sin(angle) * 0.142, 0.277, 0, 0, angle), 0.004)
	# Bolts of the eye's frame, a seam round the sphere and the grille behind it.
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.251), EnemyParts.circle(0.178, 8, PI / 8.0), 0.01)
	b.loft(palette.ink, [Vector4(-0.008, RADIUS * 1.006, RADIUS * 1.006, 0),
		Vector4(0.008, RADIUS * 1.006, RADIUS * 1.006, 0)], 10)
	EnemyParts.vent(b, palette, MeshBuilder.place(0, -0.07, -0.252, PI), Vector2(0.14, 0.07), 3)
	b.cylinder(palette.ink, 0.03, 0.01, Transform3D(front, Vector3(0, 0, 0.301)), 10)
	# Brow shell and antenna.
	b.loft(palette.armor, [
		Vector4(0.15, 0.245, 0.245, 0), Vector4(0.23, 0.19, 0.19, 0), Vector4(0.29, 0.08, 0.08, 0)], 12)
	b.cylinder(palette.frame, 0.012, 0.13, MeshBuilder.place(0.07, 0.34, -0.05, 0, 0, -0.25), 6)
	b.ball(palette.eye, 0.022, MeshBuilder.place(0.087, 0.41, -0.05))


static func _arm(b: MeshBuilder, palette: EnemyPalette, side: float, height: float) -> void:
	var up := height > 0.0
	var shape := [0.0, -0.02, 0.1, 0.09, 0.24, 0.17, 0.33, 0.16, 0.3, 0.11, 0.2, 0.09, 0.07, -0.04] if up \
		else [0.0, 0.03, 0.14, -0.03, 0.25, -0.14, 0.24, -0.3, 0.18, -0.34, 0.18, -0.17, 0.07, -0.08, 0.0, -0.05]
	b.ball(palette.frame, 0.05, Transform3D.IDENTITY)
	b.plate(palette.armor if up else palette.frame, MeshBuilder.outline(shape, side), 0.07, Transform3D.IDENTITY, 0.012)
	# Exposed pivot and inset armor following the hook.
	b.cylinder(palette.accent, 0.035, 0.02, MeshBuilder.place(0, 0, 0.05, 0, PI / 2.0), 8)
	b.cylinder(palette.ink, 0.016, 0.01, MeshBuilder.place(0, 0, 0.06, 0, PI / 2.0), 6)
	var inset := [0.07, 0.028, 0.12, 0.083, 0.22, 0.133, 0.18, 0.095] if up \
		else [0.075, -0.042, 0.13, -0.052, 0.226, -0.15, 0.207, -0.21, 0.19, -0.15]
	b.plate(palette.frame if up else palette.armor, MeshBuilder.outline(inset, side), 0.012, MeshBuilder.place(0, 0, 0.037), 0.003)
	EnemyParts.bolt(b, palette.metal, MeshBuilder.place(side * (0.25 if up else 0.2), 0.13 if up else -0.22, 0.038), 0.012)
	var tip := Vector3(side * 0.3, 0.135, 0) if up else Vector3(side * 0.21, -0.3, 0)
	b.box(palette.accent, Vector3(0.05, 0.05, 0.085), MeshBuilder.place(tip.x, tip.y, 0), 0.01)
