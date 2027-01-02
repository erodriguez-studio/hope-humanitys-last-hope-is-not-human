class_name ArclightCoil
## One of the two Tesla coils on its back: a column in ceramic rings under a steel cap with its lit orb.

## Its size against the measures below; the animator swells it from here.
const SIZE := 0.75
## Its lit orb.
const TIP := Vector3(0, 1.18, 0)
## How it stands on the back; the animator bends it from here.
const LEAN := Vector3(-0.04, 0, 0.1)
## Brightness of its orb and of the strips along its column.
const ORB := 2.0
const STRIP := 0.7


static func build(b: MeshBuilder, boss: ArclightVisual, torso: Node3D, index: int) -> void:
	var side := -1.0 if index == 0 else 1.0
	var coil := boss.joint(torso, Vector3(side * 0.4, 1.04, -0.32))
	coil.scale = Vector3.ONE * SIZE
	coil.rotation = Vector3(LEAN.x, 0, -side * LEAN.z)
	boss.j["coil%d" % index] = coil
	shape(b, boss, boss.shine("energy", ORB), boss.shine("energy", STRIP))
	b.build(coil)
	var current := CoilCurrent.new(boss.tone("energy"))
	coil.add_child(current)
	boss.currents.append(current)


## The coil itself, standing on its foot and lit by `orb` and `strip`; the ones of the roof hang the same one.
static func shape(b: MeshBuilder, boss: ArclightVisual, orb: Material, strip: Material) -> void:
	var p := boss.palette
	BossBlocks.block(b, p.frame, Vector3(0.34, 0.18, 0.34), MeshBuilder.place(0, -0.08, 0), 0.06)
	b.cylinder(p.frame, 0.23, 0.2, MeshBuilder.place(0, 0.08, 0), 16)
	MechaParts.ring(b, p.trim, 0.225, 0.038, MeshBuilder.place(0, 0.18, 0), 24)
	b.cylinder(p.frame, 0.12, 0.74, MeshBuilder.place(0, 0.54, 0), 14)
	for line in 4:
		var angle := TAU * (line + 0.5) / 4.0
		b.box(strip, Vector3(0.014, 0.62, 0.014), MeshBuilder.place(sin(angle) * 0.122, 0.55, cos(angle) * 0.122), 0.002)
	for step in 5:
		# Each a disc with a rounded rim.
		var at := 0.3 + step * 0.132
		var rim := 0.255 - step * 0.006
		b.loft(boss.ceramic, [Vector4(at - 0.045, rim - 0.045, rim - 0.045, 0), Vector4(at - 0.022, rim, rim, 0),
			Vector4(at + 0.022, rim, rim, 0), Vector4(at + 0.045, rim - 0.045, rim - 0.045, 0)], 28, Transform3D.IDENTITY, true)
	b.cylinder(orb, 0.15, 0.05, MeshBuilder.place(0, 0.95, 0), 24)
	b.loft(p.metal, [Vector4(0.97, 0.22, 0.22, 0), Vector4(1.01, 0.31, 0.31, 0), Vector4(1.1, 0.31, 0.31, 0),
		Vector4(1.14, 0.23, 0.23, 0)], 24)
	b.ball(orb, 0.14, MeshBuilder.place(TIP.x, TIP.y, TIP.z))
