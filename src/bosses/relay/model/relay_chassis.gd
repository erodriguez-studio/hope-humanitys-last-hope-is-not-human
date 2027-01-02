class_name RelayChassis
## Its long, angular thorax: a dark eight sided hull with a stepped deck that carries two tall antennae,
## and a vented panel on each side. `antenna<n>` sways one.

## Turns what `loft` builds along Y to run along Z, its third radius being the height.
const ALONG := PI / 2.0


static func build(b: MeshBuilder, boss: RelayVisual, core: Node3D) -> void:
	var p := boss.palette
	var along := MeshBuilder.place(0, 0, 0, 0, ALONG)
	b.loft(p.frame, [Vector4(-0.46, 0.3, 0.24, 0), Vector4(-0.34, 0.4, 0.32, 0), Vector4(0.24, 0.42, 0.32, 0),
		Vector4(0.52, 0.31, 0.25, 0)], 8, along)
	# The deck, higher toward the back.
	MechaParts.side(b, p.trim, [0.46, 0.2, 0.3, 0.31, -0.02, 0.36, -0.12, 0.43, -0.4, 0.43, -0.48, 0.3, -0.4, 0.16,
		0.4, 0.16], 0.36, Transform3D.IDENTITY, 0.06)
	MechaParts.side(b, p.armor, [0.44, 0.28, 0.28, 0.37, 0.02, 0.41, 0.02, 0.33, 0.3, 0.27, 0.42, 0.22], 0.24,
		Transform3D.IDENTITY, 0.03)
	b.box(p.ink, Vector3(0.13, 0.02, 0.16), MeshBuilder.place(0, 0.43, -0.27), 0.004)
	BossBlocks.block(b, p.trim, Vector3(0.44, 0.12, 0.7), MeshBuilder.place(0, -0.28, -0.02), 0.05)
	for side: float in [-1.0, 1.0]:
		var flank := MeshBuilder.place(side * 0.38, 0.13, 0.02, 0, 0, side * 0.42)
		MechaParts.side(b, p.trim, [0.38, 0.06, 0.26, 0.13, -0.22, 0.13, -0.34, 0.04, -0.26, -0.1, 0.3, -0.1], 0.08,
			flank, 0.025)
		for slit in 3:
			MechaParts.side(b, p.ink, [0.03, 0.06, -0.005, 0.06, -0.035, -0.05, 0.0, -0.05], 0.1,
				flank * MeshBuilder.place(0, 0.01, 0.02 - slit * 0.075), 0.004)
		BossBlocks.rivet(b, p.metal, flank * MeshBuilder.place(side * 0.035, 0.03, 0.2, side * PI / 2.0))
		# The plate over its front legs.
		MechaParts.side(b, p.armor, [0.42, -0.04, 0.3, 0.03, 0.08, 0.03, 0.02, -0.04, 0.1, -0.13, 0.36, -0.13], 0.07,
			MeshBuilder.place(side * 0.4, -0.02, 0.06, side * -0.12), 0.02)
		MechaParts.cable(b, p.accent, Vector3(side * 0.24, 0.3, -0.14), Vector3(side * 0.36, 0.42, -0.24),
			Vector3(side * 0.38, 0.44, -0.4), Vector3(side * 0.26, 0.4, -0.52), 0.028)
	b.build(core)
	for index in 2:
		_antenna(b, boss, core, index)


## A tall thin post with a band of light under its cap.
static func _antenna(b: MeshBuilder, boss: RelayVisual, core: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index == 0 else 1.0
	var antenna := boss.joint(core, Vector3(side * 0.13, 0.42, -0.2))
	boss.j["antenna%d" % index] = antenna
	b.cylinder(p.trim, 0.055, 0.07, MeshBuilder.place(0, 0.02, 0), 8)
	b.loft(p.frame, [Vector4(0.04, 0.036, 0.036, 0), Vector4(0.34, 0.024, 0.024, 0)], 8)
	b.cylinder(boss.shine("energy", 1.9), 0.027, 0.075, MeshBuilder.place(0, 0.375, 0), 8)
	b.cylinder(p.frame, 0.03, 0.05, MeshBuilder.place(0, 0.435, 0), 8)
	b.build(antenna)
