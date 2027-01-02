class_name PortcullisBack
## What rises behind it: the pack, the two boosters and the two red tipped wings, `blade<n>`.

## How far each wing leans out from upright.
const SPREAD := 0.8


static func build(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D) -> void:
	var p := boss.palette
	b.box(p.frame, Vector3(1.8, 1.3, 0.5), MeshBuilder.place(0, 1.4, -0.82), 0.14)
	b.box(p.armor, Vector3(1.0, 0.9, 0.3), MeshBuilder.place(0, 1.3, -1.14), 0.1)
	EnemyParts.flank_bolts(b, p.metal, 0.902, [Vector2(1.0, -0.78), Vector2(1.0, -0.98), Vector2(1.8, -0.78), Vector2(1.8, -0.98)],
		0.045, true)
	for side: float in [-1.0, 1.0]:
		MechaParts.thruster(b, p, boss.shine("energy", 2.0), MeshBuilder.place(side * 0.54, 0.72, -1.16, 0, 0.5), 0.24, 0.46)
		_booster(b, boss, side)
	b.build(torso)
	for index in 2:
		_wing(b, boss, torso, index)


## A column standing on the pack: a grilled block, a neck and a steel capped tank.
static func _booster(b: MeshBuilder, boss: PortcullisVisual, side: float) -> void:
	var p := boss.palette
	var x := side * 0.77
	var z := -0.66
	b.box(p.armor, Vector3(0.54, 0.72, 0.6), MeshBuilder.place(x, 2.16, z), 0.08)
	PortcullisParts.louvers(b, p, MeshBuilder.place(x, 2.18, z + 0.31), Vector2(0.24, 0.42), 6)
	PortcullisParts.louvers(b, p, MeshBuilder.place(side * 1.041, 2.16, z, side * PI / 2.0), Vector2(0.3, 0.4), 5)
	b.cylinder(p.frame, 0.19, 0.3, MeshBuilder.place(x, 2.6, z), 12)
	b.cylinder(p.armor, 0.27, 0.3, MeshBuilder.place(x, 2.8, z), 12)
	b.cylinder(p.accent, 0.285, 0.07, MeshBuilder.place(x, 2.93, z), 16)
	b.loft(p.metal, [Vector4(2.97, 0.28, 0.28, 0), Vector4(3.24, 0.27, 0.27, 0), Vector4(3.34, 0.19, 0.19, 0)], 16,
		MeshBuilder.place(x, 0, z))
	b.cylinder(p.frame, 0.15, 0.03, MeshBuilder.place(x, 3.35, z), 16)


static func _wing(b: MeshBuilder, boss: PortcullisVisual, torso: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var wing := boss.joint(torso, Vector3(side * 0.98, 2.2, -0.96))
	wing.rotation.z = -side * SPREAD
	boss.j["blade%d" % index] = wing
	MechaParts.front(b, p.armor, [-0.34, -0.1, 0.26, -0.1, 0.22, 1.42, -0.18, 1.66], 0.12, Transform3D.IDENTITY, side, 0.035)
	MechaParts.front(b, p.accent, [-0.19, 1.3, 0.228, 1.26, 0.22, 1.46, -0.18, 1.71], 0.135, Transform3D.IDENTITY, side, 0.02)
	MechaParts.front(b, p.frame, [-0.4, 0.0, -0.04, 0.0, -0.04, 0.66, -0.4, 0.42], 0.16, Transform3D.IDENTITY, side, 0.035)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.062), [Vector2(side * 0.06, 0.25), Vector2(side * 0.04, 0.7),
		Vector2(side * 0.02, 1.1)], 0.038)
	b.build(wing)
