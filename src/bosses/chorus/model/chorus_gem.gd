class_name ChorusGem
## The gem set in CHORUS's brow and the corrupted energy it gives off: a halo, crooked bolts and, as it
## casts, rings that spread from it.

## On the crest, in the head's space.
const AT := Vector3(0, 0.143, 0.124) * ChorusHead.K
const BOLTS := 9
const RINGS := 3
## Where the rings' materials start among `gem_materials`.
const FIRST_RING := 2


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var head: Node3D = boss.j["head"]
	var color := boss.tone("energy")
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	MechaParts.ring(b, p.metal, 0.25, 0.05, Transform3D(front, AT + Vector3(0, 0, -0.06)), 8)
	for claw in 4:
		var turn := Basis(Vector3.BACK, TAU * claw / 4.0 + PI / 4.0)
		b.loft(p.metal, [Vector4(0.2, 0.065, 0.055, 0), Vector4(0.48, 0.004, 0.004, 0)], 4,
			Transform3D(turn, AT + Vector3(0, 0, -0.04)))
	# The root that holds the setting to the crest.
	b.rod(p.frame, AT + Vector3(0, 0, -0.42), AT + Vector3(0, 0, -0.08), 0.2, 8)
	b.build(head)
	var gem := boss.joint(head, AT)
	boss.j["gem"] = gem
	var stone := CelMaterials.glow(color, 2.6)
	b.loft(stone, [Vector4(-0.38, 0.002, 0.002, 0), Vector4(-0.09, 0.18, 0.13, 0), Vector4(0.11, 0.2, 0.14, 0),
		Vector4(0.42, 0.002, 0.002, 0)], 6)
	b.build(gem)
	var halo := boss.joint(gem, Vector3(0, 0, 0.06))
	boss.j["halo"] = halo
	var soft := CelMaterials.beam(color, 0.1)
	Shapes.sphere(halo, 0.62, Vector3.ZERO, soft)
	boss.gem_materials = [stone, soft]
	for index in RINGS:
		var ring := boss.joint(gem, Vector3(0, 0, 0.02))
		boss.j["ring%d" % index] = ring
		var mesh := TorusMesh.new()
		mesh.inner_radius = 0.9
		mesh.outer_radius = 1.0
		var material := CelMaterials.beam(color, 0.1)
		Shapes.add(ring, mesh, Vector3.ZERO, material).rotation.x = PI / 2.0
		boss.gem_materials.append(material)
	var light := CelMaterials.glow(color, 2.6)
	boss.gem_materials.append(light)
	for index in BOLTS:
		var bolt := boss.joint(gem, Vector3.ZERO)
		boss.j["bolt%d" % index] = bolt
		var from := Vector3(0, 0.4, 0)
		for step in 4:
			var to := Vector3((-1.0 if step % 2 == 0 else 1.0) * 0.1 * (1.0 - step * 0.2), 0.4 + (step + 1) * 0.19, 0)
			b.rod(light, from, to, 0.024 - step * 0.005, 4)
			from = to
		b.build(bolt)
