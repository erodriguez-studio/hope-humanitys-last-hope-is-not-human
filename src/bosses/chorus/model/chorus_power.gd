class_name ChorusPower
## The power source CHORUS is wired to: a reactor column in a cage, the conduits that run from it into
## the head and the plinth, and the pulses of power travelling along them.

## Pulses on each conduit.
const BEADS := 3


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var at := ChorusModel.SOURCE
	var glow := boss.shine("energy", 0.8)
	b.cylinder(p.trim, 0.95, 0.55, MeshBuilder.place(at.x, 0.275, at.z), 10)
	b.cylinder(p.metal, 1.0, 0.1, MeshBuilder.place(at.x, 0.55, at.z), 10)
	b.build(boss.body)
	var column := boss.joint(boss.body, at + Vector3(0, 1.9, 0))
	boss.j["column"] = column
	b.cylinder(glow, 0.25, 2.6, Transform3D.IDENTITY, 10)
	b.build(column)
	# Bands that hold the glass.
	for band in 9:
		b.cylinder(p.frame, 0.28, 0.07, MeshBuilder.place(at.x, 0.75 + band * 0.29, at.z), 10)
	b.build(boss.body)
	for step in 5:
		MechaParts.ring(b, p.metal, 0.5, 0.055, MeshBuilder.place(at.x, 0.95 + step * 0.48, at.z), 14)
		b.build(boss.body)
	for index in 4:
		var turn := Basis(Vector3.UP, TAU * (index + 0.5) / 4.0)
		b.box(p.trim, Vector3(0.17, 2.6, 0.17), Transform3D(turn, at + turn * Vector3(0, 1.9, 0.68)), 0.05)
		b.build(boss.body)
	b.cylinder(p.trim, 0.85, 0.38, MeshBuilder.place(at.x, 3.35, at.z), 10)
	b.cylinder(p.metal, 0.9, 0.08, MeshBuilder.place(at.x, 3.18, at.z), 10)
	b.build(boss.body)
	b.cylinder(p.frame, 0.42, 0.42, MeshBuilder.place(at.x, 3.72, at.z), 10)
	b.ball(glow, 0.24, MeshBuilder.place(at.x, 4.0, at.z))
	for side: float in [-1.0, 1.0]:
		b.rod(p.metal, at + Vector3(side * 0.55, 3.5, 0), at + Vector3(side * 0.68, 4.45, 0), 0.07, 6)
		b.ball(glow, 0.11, MeshBuilder.place(at.x + side * 0.68, 4.5, at.z))
	b.build(boss.body)
	# High and low into the side of the head, and along the deck into the grille's plinth.
	var head := ChorusModel.HEAD
	_conduit(b, boss, PackedVector3Array([at + Vector3(0.55, 3.4, 0.25), at + Vector3(1.9, 5.3, 0.5),
		Vector3(-2.6, 4.9, -0.7), head + Vector3(-1.4, 2.35, -0.85)]), 0.17)
	_conduit(b, boss, PackedVector3Array([at + Vector3(0.3, 2.3, 0.22), at + Vector3(1.6, 1.2, 0.6),
		Vector3(-2.9, 2.2, 0.1), head + Vector3(-1.62, 1.05, -0.45)]), 0.13)
	_conduit(b, boss, PackedVector3Array([at + Vector3(0.75, 0.45, 0.5), at + Vector3(1.0, -0.1, 2.4),
		Vector3(-3.0, 0.0, 2.6), Vector3(-2.75, 0.3, 1.75)]), 0.15)


static func _conduit(b: MeshBuilder, boss: ChorusVisual, curve: PackedVector3Array, radius: float) -> void:
	# The flange it leaves the source by.
	var turn := Basis(Quaternion(Vector3.UP, (curve[1] - curve[0]).normalized()))
	b.cylinder(boss.palette.metal, radius * 1.7, 0.14, Transform3D(turn, curve[0]), 10)
	ChorusCables.lay(b, boss.body, boss.rubber_material, boss.palette.metal, curve, radius, 18)
	var light := boss.shine("energy", 2.4)
	for bead in BEADS:
		var node := boss.joint(boss.body, curve[0])
		boss.j["bead%d" % (boss.conduits.size() * BEADS + bead)] = node
		b.cylinder(light, radius * 1.3, radius * 0.7, MeshBuilder.place(0, 0, 0, 0, 0, PI / 2.0), 8)
		b.build(node)
	boss.conduits.append(curve)
