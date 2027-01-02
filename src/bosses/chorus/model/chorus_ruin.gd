class_name ChorusRuin
## The side of CHORUS's face that is torn open: the red optic on its mount, the gear and pistons behind
## it, the ribbed struts of its cheek, the wires spilling out and the broken edge of the armor. Drawn in
## Hope's measures, like ChorusHead.

const K := ChorusHead.K
## Where the optic sits.
const OPTIC := Vector3(0.047, 0.083, 0.098)


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	var head: Node3D = boss.j["head"]
	_cavity(b, boss, head)
	_optic(b, boss, head)
	_cheek(b, boss, head)
	_wires(b, boss, head)
	_edges(b, boss, head)


static func _cavity(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	b.plate(p.ink, MeshBuilder.outline([0.01, 0.118, 0.062, 0.132, 0.079, 0.1, 0.068, 0.048, 0.026, 0.04]),
		0.02, ChorusHead.big(MeshBuilder.place(0, 0, 0.07, 0.3)), 0.004)
	b.build(head)
	# Conductors running across the back of it.
	for index in 5:
		var y := 0.052 + index * 0.015
		b.rod(p.frame if index % 2 == 0 else p.metal, Vector3(0.016, y, 0.087) * K, Vector3(0.072, y + 0.012, 0.072) * K,
			0.0032 * K, 6)
	b.build(head)


static func _optic(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(p.frame, 0.019 * K, 0.028 * K, Transform3D(front, OPTIC * K), 18)
	MechaParts.ring(b, p.metal, 0.022 * K, 0.0042 * K, Transform3D(front, (OPTIC + Vector3(0, 0, 0.012)) * K), 18)
	p.add_lens(b, (OPTIC + Vector3(0, 0, 0.0165)) * K, 0.0135 * K)
	b.build(head)
	# The gear that turns it.
	for tooth in 12:
		var turn := Basis(Vector3.BACK, TAU * tooth / 12.0)
		b.box(p.metal, Vector3(0.0065, 0.009, 0.008) * K,
			Transform3D(turn, (OPTIC + turn * Vector3(0, 0.0295, -0.004)) * K), 0.0012 * K)
	MechaParts.ring(b, p.trim, 0.027 * K, 0.0035 * K, Transform3D(front, (OPTIC + Vector3(0, 0, -0.004)) * K), 18)
	b.build(head)
	# A smaller eye beside it, and the arms that hold them both.
	b.cylinder(p.metal, 0.0085 * K, 0.02 * K, Transform3D(front, Vector3(0.071, 0.113, 0.09) * K), 10)
	b.cylinder(boss.shine("energy", 2.0), 0.0048 * K, 0.004 * K, Transform3D(front, Vector3(0.071, 0.113, 0.101) * K), 10)
	for arm: Array in [[Vector3(0.014, 0.05, 0.09), Vector3(0.038, 0.068, 0.096)], [Vector3(0.078, 0.122, 0.068), Vector3(0.056, 0.102, 0.093)],
			[Vector3(0.078, 0.064, 0.072), Vector3(0.063, 0.078, 0.094)]]:
		var from: Vector3 = arm[0] * K
		var to: Vector3 = arm[1] * K
		b.rod(p.metal, from, to, 0.0032 * K, 8)
		b.rod(p.frame, from, from.lerp(to, 0.55), 0.0055 * K, 8)
		b.ball(p.metal, 0.0062 * K, Transform3D(Basis.IDENTITY, from))
	b.build(head)


static func _cheek(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	for index in 6:
		var share := index / 5.0
		var at := Vector3(0.082, 0.072, 0.058).lerp(Vector3(0.05, 0.016, 0.092), share)
		b.box(p.metal if index % 2 == 0 else p.trim, Vector3(0.024, 0.0075, 0.02),
			ChorusHead.big(MeshBuilder.place(at.x, at.y, at.z, 0.6, 0.0, 0.5)), 0.002)
	b.rod(p.metal, Vector3(0.094, 0.09, 0.03) * K, Vector3(0.062, 0.022, 0.08) * K, 0.0045 * K, 8)
	b.rod(p.frame, Vector3(0.094, 0.09, 0.03) * K, Vector3(0.079, 0.058, 0.054) * K, 0.0072 * K, 8)
	b.build(head)


static func _wires(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	# Loose ones hanging out of the wound, each a little different.
	for index in 6:
		var x := 0.03 + index * 0.0085
		var low := 0.012 - (index % 3) * 0.016
		var points := [Vector3(x, 0.07 - index * 0.002, 0.09) * K, Vector3(x + 0.006, 0.048, 0.116 + (index % 2) * 0.006) * K,
			Vector3(x + 0.014, 0.026, 0.118) * K, Vector3(x + 0.019 - (index % 2) * 0.012, low, 0.112) * K]
		var material: Material = [boss.rubber_material, p.accent, p.trim][index % 3]
		b.hose(material, points, (0.0026 - (index % 3) * 0.0004) * K, 5)
		b.ball(boss.shine("energy", 2.2) if index % 3 == 1 else p.metal, 0.0032 * K, Transform3D(Basis.IDENTITY, points[-1]))
		b.build(head)
	# The plate that came off, still hanging by one of them.
	b.hose(boss.rubber_material, [Vector3(0.074, 0.11, 0.084) * K, Vector3(0.102, 0.08, 0.092) * K,
		Vector3(0.108, 0.048, 0.096) * K], 0.002 * K, 5)
	b.plate(p.armor, MeshBuilder.outline([-0.022, 0.012, 0.012, 0.022, 0.024, -0.004, 0.004, -0.028, -0.012, -0.012]),
		0.007, ChorusHead.big(MeshBuilder.place(0.111, 0.028, 0.096, 0.5, -0.2, 0.35)), 0.002)
	b.build(head)


## Jagged remains of the plates around the wound.
static func _edges(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	for piece: Array in [
			[[0.058, 0.142, 0.092, 0.13, 0.086, 0.104, 0.074, 0.122], 0.082],
			[[0.092, 0.074, 0.096, 0.04, 0.072, 0.052, 0.082, 0.064], 0.066],
			[[0.012, 0.052, 0.03, 0.036, 0.016, 0.028, 0.008, 0.032], 0.104],
			[[0.084, 0.098, 0.1, 0.09, 0.09, 0.078], 0.064]]:
		b.plate(p.armor, MeshBuilder.outline(piece[0]), 0.014, ChorusHead.big(MeshBuilder.place(0, 0, piece[1])), 0.003)
		b.build(head)
	ChorusHead.bolts(b, p.metal, [Vector3(0.082, 0.127, 0.092), Vector3(0.089, 0.052, 0.076)])
	b.build(head)
