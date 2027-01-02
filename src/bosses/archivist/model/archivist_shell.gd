class_name ArchivistShell
## Its black sphere in three pieces: the band that carries the eye, named `head`, and the two domes that
## part from it, `dome0` above and `dome1` below. `prefix` goes before those names.

const RADIUS := 1.15
const THICK := 0.09
## Latitude where the domes leave the band.
const SPLIT := 0.36


static func build(b: MeshBuilder, boss: ArchivistVisual, root: Node3D, prefix: String = "") -> void:
	var p := boss.palette
	var band := boss.joint(root, Vector3.ZERO)
	b.shell(boss.shell, RADIUS - THICK, RADIUS, Vector2(0, TAU), Vector2(-SPLIT, SPLIT), Transform3D.IDENTITY, 48, 6)
	# The eye, in its socket at the front.
	var socket := MeshBuilder.place(0, 0, RADIUS - 0.015, 0, PI / 2.0)
	b.cylinder(p.metal, 0.27, 0.08, socket, 24)
	b.cylinder(p.ink, 0.23, 0.09, socket, 24)
	p.add_lens(b, Vector3(0, 0, RADIUS + 0.04), 0.19)
	# Bolts along both edges of the band, clear of the eye, and an intake grille behind.
	for index in 16:
		var angle := TAU * (index + 0.5) / 16.0
		if absf(wrapf(angle, -PI, PI)) < 0.6:
			continue
		for way: float in [-1.0, 1.0]:
			var lat := way * (SPLIT - 0.055)
			var at := Vector3(sin(angle) * cos(lat), sin(lat), cos(angle) * cos(lat)) * (RADIUS + 0.008)
			EnemyParts.bolt(b, p.metal, MeshBuilder.place(at.x, at.y, at.z, angle, -lat), 0.026)
	EnemyParts.vent(b, p, MeshBuilder.place(0, 0, -RADIUS - 0.004, PI), Vector2(0.42, 0.22), 4)
	boss.j[prefix + "head"] = band
	b.build(band)
	for index in 2:
		var way := 1.0 if index == 0 else -1.0
		var dome := boss.joint(root, Vector3.ZERO)
		var span := Vector2(SPLIT, PI / 2.0) if index == 0 else Vector2(-PI / 2.0, -SPLIT)
		b.shell(boss.shell, RADIUS - THICK, RADIUS, Vector2(0, TAU), span, Transform3D.IDENTITY, 48, 10)
		# A rim of light along its edge, seen when they part.
		MechaParts.ring(b, boss.shine("energy"), (RADIUS - THICK) * cos(SPLIT), 0.02,
			MeshBuilder.place(0, way * (RADIUS - THICK) * sin(SPLIT), 0), 40)
		b.build(dome)
		boss.j["%sdome%d" % [prefix, index]] = dome
