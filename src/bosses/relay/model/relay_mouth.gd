extends RefCounted
## The mouth under its eye: a round dark bore with a ring of clamps between two armoured jaws. `mouth`
## recoils it and `charge` is the light that gathers in it; what it spits leaves from `tip`.

const AT := Vector3(0, -0.37, 0.06)
const RADIUS := 0.155
## How far ahead of `mouth` the bore opens.
const BORE := 0.2


static func build(b: MeshBuilder, boss: RelayVisual, head: Node3D) -> void:
	var p := boss.palette
	var light := boss.shine("energy")
	BossBlocks.block(b, p.frame, Vector3(0.26, 0.2, 0.26), MeshBuilder.place(0, -0.29, -0.02), 0.06)
	b.build(head)
	var mouth := boss.joint(head, AT)
	boss.j["mouth"] = mouth
	var ahead := MeshBuilder.place(0, 0, 0, 0, PI / 2.0)
	b.loft(p.trim, [Vector4(-0.16, RADIUS * 0.8, RADIUS * 0.8, 0), Vector4(-0.06, RADIUS + 0.03, RADIUS + 0.03, 0),
		Vector4(0.12, RADIUS + 0.03, RADIUS + 0.03, 0), Vector4(0.16, RADIUS, RADIUS, 0)], 10, ahead)
	MechaParts.ring(b, p.accent, RADIUS - 0.03, 0.03, ahead * MeshBuilder.place(0, 0.17, 0), 14)
	b.cylinder(p.ink, RADIUS - 0.03, 0.02, ahead * MeshBuilder.place(0, 0.158, 0), 14)
	b.cylinder(light, 0.045, 0.012, ahead * MeshBuilder.place(0, 0.17, 0), 6)
	for clamp in 8:
		var at := MeshBuilder.place(0, 0, 0.18, 0, 0, TAU * clamp / 8.0) * MeshBuilder.place(0, RADIUS - 0.03, 0)
		b.box(light if clamp % 2 == 0 else p.metal, Vector3(0.045, 0.06, 0.07), at, 0.01)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.15, 0.16, 0.21, 0.19, 0.27, 0.12, 0.27, -0.09, 0.18, -0.19, 0.12, -0.17,
			0.19, -0.07, 0.19, 0.08], 0.26, MeshBuilder.place(0, 0, 0.03), side, 0.025)
	b.build(mouth)
	boss.j["tip"] = boss.joint(mouth, Vector3(0, 0, BORE))
	var charge := boss.joint(mouth, Vector3(0, 0, BORE))
	boss.j["charge"] = charge
	b.ball(boss.shine("energy", 2.4), RADIUS, Transform3D.IDENTITY)
	b.build(charge)
	charge.visible = false
