class_name StockpileArm
## A tyre under its fender for a shoulder, a heavy forearm, a fist and the fork tine bolted outside it.

const UPPER := 0.56
const TYRE := 0.46
## The tine seen from the side: down the forearm, then forward along the floor.
const TINE: Array = [-0.12, -0.2, 0.06, -0.2, 0.08, -0.9, 0.2, -0.98, 1.08, -1.0, 1.26, -1.1, 0.06, -1.14, -0.12, -1.0]


static func build(b: MeshBuilder, boss: StockpileVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var arm := boss.joint(torso, Vector3(side * 0.94, 0.86, 0))
	boss.j["arm%d" % index] = arm
	b.rod(p.frame, Vector3(side * -0.3, 0, 0), Vector3(side * 0.1, 0, 0), 0.14)
	_fender(b, p, side)
	var elbow_at := Vector3(side * 0.08, -UPPER, 0)
	EnemyParts.piston(b, p, Vector3.ZERO, elbow_at, 0.14)
	b.build(arm)
	_tyre(b, boss, arm, index, side)

	var elbow := boss.joint(arm, elbow_at)
	boss.j["elbow%d" % index] = elbow
	MechaParts.axle(b, p, Vector3.ZERO, 0.17, 0.42)
	MechaParts.hull(b, p.armor, [Vector4(-0.72, 0.46, 0.5, 0.02), Vector4(-0.44, 0.54, 0.6, 0.02), Vector4(-0.06, 0.3, 0.34, 0)])
	b.box(p.trim, Vector3(0.58, 0.1, 0.62), MeshBuilder.place(0, -0.62, 0.02), 0.02)
	EnemyParts.stripes(b, p, MeshBuilder.place(side * 0.29, -0.4, 0.02, side * PI / 2.0), Vector2(0.4, 0.14), 4)
	MechaParts.side(b, p.metal, TINE, 0.14, MeshBuilder.place(side * 0.34, 0, 0), 0.025)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.317), [Vector2(-0.18, -0.5), Vector2(0.18, -0.5)], 0.03)
	for height: float in [-0.3, -0.66]:
		b.box(p.frame, Vector3(0.14, 0.12, 0.16), MeshBuilder.place(side * 0.3, height, -0.02), 0.02)
	MechaParts.hand(b, p, MeshBuilder.place(side * -0.02, -0.74, 0.04), 1.05, side, 0.8)
	b.build(elbow)


static func _fender(b: MeshBuilder, p: EnemyPalette, side: float) -> void:
	for step in 5:
		var angle := -1.2 + step * 0.6
		var at := Vector3(side * 0.24, cos(angle) * (TYRE + 0.1), sin(angle) * (TYRE + 0.1))
		b.box(p.armor, Vector3(0.52, 0.09, 0.34), Transform3D(Basis(Vector3.RIGHT, angle), at), 0.03)
		b.box(p.accent, Vector3(0.08, 0.1, 0.35), Transform3D(Basis(Vector3.RIGHT, angle), at + Vector3(side * 0.24, 0, 0)), 0.02)


static func _tyre(b: MeshBuilder, boss: StockpileVisual, arm: Node3D, index: int, side: float) -> void:
	var p := boss.palette
	var wheel := boss.joint(arm, Vector3(side * 0.25, 0, 0))
	boss.j["wheel%d" % index] = wheel
	var lie := MeshBuilder.place(0, 0, 0, 0, 0, PI / 2.0)
	b.cylinder(p.frame, TYRE, 0.38, lie, 16)
	b.cylinder(p.metal, TYRE * 0.58, 0.42, lie, 12)
	b.cylinder(p.accent, TYRE * 0.24, 0.46, lie, 8)
	for spoke in 4:
		b.box(p.frame, Vector3(0.43, 0.08, TYRE), MeshBuilder.place(0, 0, 0, 0, spoke * PI / 4.0), 0.008)
	for tread in 12:
		var angle := TAU * tread / 12.0
		b.box(p.ink, Vector3(0.4, 0.07, 0.12),
			Transform3D(Basis(Vector3.RIGHT, angle), Vector3(0, cos(angle), sin(angle)) * TYRE), 0.015)
	b.build(wheel)
