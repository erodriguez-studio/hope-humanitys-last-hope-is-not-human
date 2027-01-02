class_name RelayHead
## Its head: one big round eye sunk in a barrel, under an armoured brow, and below it the mouth its web
## leaves from. `head` turns it all on its middle, and its sweep leaves from `eye`, straight ahead of it.

const RelayMouth := preload("relay_mouth.gd")
## Radius of the barrel around the eye.
const EYE := 0.27


static func build(b: MeshBuilder, boss: RelayVisual, core: Node3D) -> void:
	var p := boss.palette
	var light := boss.shine("energy")
	var head := boss.joint(core, Vector3(0, 0.06, 0.76))
	boss.j["head"] = head
	var ahead := MeshBuilder.place(0, 0, 0, 0, PI / 2.0)
	# The skull, round enough to turn against the thorax, and the barrel of the eye.
	b.loft(p.frame, [Vector4(-0.26, 0.2, 0.18, 0), Vector4(-0.14, 0.34, 0.27, 0), Vector4(0.06, 0.36, 0.28, 0),
		Vector4(0.16, 0.28, 0.25, 0)], 8, ahead)
	b.loft(p.trim, [Vector4(0.06, EYE, EYE, 0), Vector4(0.24, EYE, EYE, 0), Vector4(0.27, EYE - 0.03, EYE - 0.03, 0)],
		12, ahead)
	MechaParts.ring(b, p.metal, EYE - 0.035, 0.026, ahead * MeshBuilder.place(0, 0.275, 0), 14)
	b.cylinder(p.ink, EYE - 0.045, 0.02, ahead * MeshBuilder.place(0, 0.266, 0), 16)
	# The lens: a dark iris, its ring of light and a hotter pupil.
	b.loft(p.eye, [Vector4(0.27, 0.18, 0.18, 0), Vector4(0.29, 0.17, 0.17, 0)], 18, ahead)
	b.cylinder(p.ink, 0.135, 0.02, ahead * MeshBuilder.place(0, 0.29, 0), 18)
	b.loft(p.eye, [Vector4(0.29, 0.115, 0.115, 0), Vector4(0.315, 0.1, 0.1, 0)], 16, ahead)
	b.loft(CelMaterials.glow((p.eye.get_shader_parameter("color") as Color).lerp(Color.WHITE, 0.55), 2.2),
		[Vector4(0.315, 0.06, 0.06, 0), Vector4(0.33, 0.035, 0.035, 0)], 12, ahead)
	boss.j["eye"] = boss.joint(head, Vector3(0, 0, 0.33))
	# The brow: a plate over the barrel and one down each side of it.
	MechaParts.front(b, p.armor, [-0.17, 0.25, -0.12, 0.35, 0.12, 0.35, 0.17, 0.25], 0.42,
		MeshBuilder.place(0, 0.0, 0.07, 0, 0.1), 1.0, 0.03)
	for side: float in [-1.0, 1.0]:
		MechaParts.front(b, p.armor, [0.16, 0.25, 0.13, 0.35, 0.27, 0.3, 0.4, 0.15, 0.37, 0.06, 0.28, 0.08, 0.25, 0.16],
			0.36, MeshBuilder.place(0, 0, 0.06, 0, 0.1), side, 0.03)
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(side * 0.27, 0.21, 0.24, 0, 0.1), 0.028)
		# The cheek with its slit of light.
		MechaParts.front(b, p.trim, [0.26, 0.06, 0.4, 0.04, 0.43, -0.06, 0.34, -0.17, 0.24, -0.15], 0.3,
			MeshBuilder.place(0, 0, 0.02), side, 0.03)
		b.box(light, Vector3(0.1, 0.05, 0.02), MeshBuilder.place(side * 0.345, -0.045, 0.175, 0, 0, side * 0.25), 0.006)
		b.box(light, Vector3(0.02, 0.05, 0.1), MeshBuilder.place(side * 0.42, -0.02, 0.05), 0.004)
	b.build(head)
	RelayMouth.build(b, boss, head)
