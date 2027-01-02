class_name ArchivistMemory
## What the shell holds: a spindle with memory discs studded with lights, each on a joint so it spins.

const HEIGHTS: Array = [-0.74, -0.6, -0.46, 0.46, 0.6, 0.74]


static func build(b: MeshBuilder, boss: ArchivistVisual, core: Node3D) -> void:
	var p := boss.palette
	var glow := boss.shine("energy")
	var inside := ArchivistShell.RADIUS - ArchivistShell.THICK
	b.cylinder(p.frame, 0.3, 1.7, Transform3D.IDENTITY, 12)
	b.build(core)
	for index in HEIGHTS.size():
		var height: float = HEIGHTS[index]
		var radius := sqrt(inside * inside - height * height) * 0.9
		var disc := boss.joint(core, Vector3(0, height, 0))
		boss.j["disc%d" % index] = disc
		b.cylinder(p.metal if index % 2 == 0 else p.frame, radius, 0.055, Transform3D.IDENTITY, 24)
		for step in 14:
			var angle := TAU * step / 14.0
			var at := Vector3(sin(angle), 0, cos(angle)) * radius
			if (step + index) % 3 == 0:
				b.box(p.eye if step == index else glow, Vector3(0.1, 0.035, 0.03), MeshBuilder.place(at.x, 0, at.z, angle), 0.006)
			else:
				b.box(p.trim, Vector3(0.12, 0.07, 0.035), MeshBuilder.place(at.x, 0, at.z, angle), 0.008)
		b.build(disc)
