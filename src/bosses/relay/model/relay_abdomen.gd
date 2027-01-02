class_name RelayAbdomen
## The barrel it carries behind: a dark eight sided drum with two armoured bands and a circuit of light on
## each side, the radar on top and the bay of its brood underneath. `tail` raises it.

const RelayBay := preload("relay_bay.gd")


static func build(b: MeshBuilder, boss: RelayVisual, core: Node3D) -> void:
	var p := boss.palette
	var light := boss.shine("energy")
	var tail := boss.joint(core, Vector3(0, 0.15, -0.36))
	boss.j["tail"] = tail
	var along := MeshBuilder.place(0, 0, 0, 0, PI / 2.0)
	b.loft(p.frame, [Vector4(-1.0, 0.24, 0.24, 0), Vector4(-0.86, 0.38, 0.38, 0), Vector4(-0.7, 0.42, 0.42, 0),
		Vector4(-0.16, 0.42, 0.42, 0), Vector4(0.0, 0.3, 0.3, 0)], 8, along)
	b.cylinder(p.trim, 0.19, 0.06, along * MeshBuilder.place(0, -1.01, 0), 8)
	for z: float in [-0.46, -0.74]:
		b.loft(p.armor, [Vector4(z - 0.07, 0.43, 0.43, 0), Vector4(z - 0.05, 0.465, 0.465, 0),
			Vector4(z + 0.05, 0.465, 0.465, 0), Vector4(z + 0.07, 0.43, 0.43, 0)], 8, along)
	for side: float in [-1.0, 1.0]:
		var flank := side * 0.392
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(side * 0.43, 0.08, -0.46, side * PI / 2.0))
		BossBlocks.rivet(b, p.metal, MeshBuilder.place(side * 0.43, 0.08, -0.74, side * PI / 2.0))
		# A line that runs back and forks.
		b.box(light, Vector3(0.016, 0.03, 0.14), MeshBuilder.place(flank, 0.0, -0.32), 0.004)
		b.box(light, Vector3(0.016, 0.03, 0.15), MeshBuilder.place(flank, 0.055, -0.205, 0, -0.8), 0.004)
		b.box(light, Vector3(0.016, 0.03, 0.11), MeshBuilder.place(flank, -0.04, -0.215, 0, 0.8), 0.004)
		b.box(light, Vector3(0.016, 0.03, 0.09), MeshBuilder.place(flank, 0.0, -0.6), 0.004)
	b.build(tail)
	RelayDish.build(b, boss, tail, Vector3(0, 0.4, -0.6))
	RelayBay.build(b, boss, tail)
