class_name ChorusFinalOrbs
## Its three orbs: a faceted shell with one lit eye, inside a broken ring that turns round it.

const COUNT := 3
const RADIUS := 0.13
## Where each waits, over and beside it, in the world's directions however it is turned.
const HOMES: Array[Vector3] = [Vector3(0.0, 3.62, -0.12), Vector3(-1.02, 2.98, -0.25), Vector3(1.02, 2.98, -0.25)]


static func build(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	for index in COUNT:
		var orb := boss.joint(boss.body, HOMES[index])
		boss.j["orb%d" % index] = orb
		_shell(b, boss)
		b.build(orb)
		var ring := boss.joint(orb, Vector3.ZERO)
		boss.j["orbring%d" % index] = ring
		_ring(b, boss)
		b.build(ring)
		var glow := boss.joint(orb, Vector3(0, 0, RADIUS + 0.02))
		boss.j["orbglow%d" % index] = glow
		Shapes.sphere(glow, 0.11, Vector3.ZERO, CelMaterials.beam(boss.tone("energy"), 0.15))


static func _shell(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	var sections := []
	for step in 5:
		var angle := PI * step / 4.0
		sections.append(Vector4(-cos(angle) * RADIUS, sin(angle) * RADIUS + 0.004, sin(angle) * RADIUS + 0.004, 0))
	b.loft(p.trim, sections, 8)
	MechaParts.ring(b, p.frame, RADIUS * 0.96, 0.01, Transform3D.IDENTITY, 8)
	b.box(boss.crack_material, Vector3(0.008, RADIUS * 0.9, 0.008), MeshBuilder.place(0, -RADIUS * 0.52, RADIUS * 0.83, 0, 0.62), 0.002)
	var lie := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(p.frame, 0.062, 0.03, Transform3D(lie, Vector3(0, 0, RADIUS * 0.94)), 12)
	b.cylinder(boss.eye_material, 0.042, 0.03, Transform3D(lie, Vector3(0, 0, RADIUS * 1.0)), 12)
	MechaParts.ring(b, p.metal, 0.06, 0.008, Transform3D(lie, Vector3(0, 0, RADIUS * 1.06)), 12)


static func _ring(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	var p := boss.palette
	var radius := 0.27
	for arc in 3:
		for step in 6:
			var a := TAU * arc / 3.0 + step * 0.25
			var at := Transform3D(Basis(Vector3.UP, a), Vector3(sin(a), 0, cos(a)) * radius)
			var lit := step == 0 or step == 5
			b.box(boss.crack_material if lit else p.frame, Vector3(radius * 0.25, 0.022, 0.035 if lit else 0.048), at, 0.004)
			if not lit:
				b.box(p.metal, Vector3(radius * 0.22, 0.008, 0.014), at * MeshBuilder.place(0, 0.014, 0), 0.002)
