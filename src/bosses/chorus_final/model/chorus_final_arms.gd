class_name ChorusFinalArms
## Both upper arms, and the left forearm with its hand and saber. The right forearm is the buster.

## Length of the saber's light.
const SABER := 1.5


static func build(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	var p := boss.palette
	var x := ChorusFinalModel.side(index)
	var long := ChorusFinalModel.UPPER_ARM
	b.ball(p.frame, 0.078, Transform3D.IDENTITY)
	_disc(b, boss, Vector3.ZERO, 0.055, 0.19)
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -long, 0), 0.038)
	EnemyParts.piston(b, p, Vector3(x * -0.035, -0.08, -0.03), Vector3(x * -0.03, -long + 0.06, -0.025), 0.018)
	MechaParts.front(b, p.armor, [0.0, -0.1, 0.085, -0.14, 0.07, -0.31, 0.01, -0.37, -0.045, -0.27, -0.045, -0.14], 0.1,
		Transform3D.IDENTITY, x, 0.014)
	b.box(boss.crack_material, Vector3(0.012, 0.09, 0.006), MeshBuilder.place(x * 0.035, -0.22, 0.052, 0, 0, x * 0.18), 0.002)
	b.build(boss.j["shoulder%d" % index])
	if index == 1:
		_forearm(b, boss)


static func _forearm(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	var long := ChorusFinalModel.FOREARM
	_disc(b, boss, Vector3.ZERO, 0.066, 0.12)
	b.rod(p.frame, Vector3.ZERO, Vector3(0, -long, 0), 0.04)
	MechaParts.front(b, p.armor, [0.015, 0.09, 0.095, 0.0, 0.082, -0.25, 0.042, -0.39, -0.032, -0.35, -0.045, -0.08], 0.11,
		Transform3D.IDENTITY, 1.0, 0.014)
	MechaParts.front(b, p.trim, [0.06, -0.04, 0.125, 0.11, 0.085, -0.14], 0.05, MeshBuilder.place(0, 0, -0.02), 1.0, 0.008)
	b.box(boss.crack_material, Vector3(0.012, 0.13, 0.006), MeshBuilder.place(0.042, -0.18, 0.058), 0.002)
	MechaParts.ring(b, p.metal, 0.052, 0.014, MeshBuilder.place(0, -long + 0.035, 0), 10)
	b.build(boss.j["elbow1"])
	MechaParts.hand(b, p, Transform3D.IDENTITY, 0.5, 1.0, 1.1)
	b.build(boss.j["wrist1"])


## The hilt in its left fist and the light that comes out of it, down the hand.
static func saber(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	var grip := boss.joint(boss.j["wrist1"], Vector3(0, -0.11, 0.01))
	boss.j["grip"] = grip
	b.cylinder(p.frame, 0.028, 0.24, MeshBuilder.place(0, 0.0, 0), 8)
	b.cylinder(p.metal, 0.038, 0.035, MeshBuilder.place(0, 0.125, 0), 8)
	b.cylinder(p.metal, 0.052, 0.032, MeshBuilder.place(0, -0.125, 0), 8)
	for x: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.03, -0.11, 0.085, -0.155, 0.065, -0.2, 0.03, -0.15], 0.04, Transform3D.IDENTITY, x, 0.006)
	b.build(grip)
	boss.j["saber"] = EnergySaber.build(grip, boss.tone("energy"), SABER, Vector3(0, -0.15, 0))
	# Its heart keeps more of the magenta than Hope's does.
	(boss.j["saber"].get_child(0) as MeshInstance3D).material_override = CelMaterials.glow(
		boss.tone("energy").lerp(Color.WHITE, 0.45), 1.7)


## A round joint facing forward, with a ring of light on each face.
static func _disc(b: MeshBuilder, boss: ChorusFinalVisual, at: Vector3, radius: float, width: float) -> void:
	var lie := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(boss.palette.trim, radius, width, Transform3D(lie, at), 12)
	MechaParts.ring(b, boss.crack_material, radius * 0.62, radius * 0.1, Transform3D(lie, at + Vector3(0, 0, width / 2.0)), 12)
	b.cylinder(boss.palette.metal, radius * 0.34, width + 0.02, Transform3D(lie, at), 8)
