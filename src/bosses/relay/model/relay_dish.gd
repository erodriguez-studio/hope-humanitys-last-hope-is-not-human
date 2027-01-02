class_name RelayDish
## The radar on its barrel: a hubbed arm and an eight sided dish on it, ribbed inside, with a long feed lit
## at its tip. `dish` turns it on the axis of the arm.

const RADIUS := 0.44
const SIDES := 8
const TILT := 1.1


static func build(b: MeshBuilder, boss: RelayVisual, root: Node3D, at: Vector3) -> void:
	var p := boss.palette
	# The collar it turns on stays still.
	b.cylinder(p.trim, 0.15, 0.08, MeshBuilder.place(at.x, at.y, at.z), 8)
	b.build(root)
	var dish := boss.joint(root, at)
	boss.j["dish"] = dish
	b.cylinder(p.frame, 0.1, 0.1, MeshBuilder.place(0, 0.06, 0), 8)
	BossBlocks.block(b, p.frame, Vector3(0.12, 0.3, 0.13), MeshBuilder.place(0, 0.2, -0.04, 0, -0.2), 0.03)
	BossBlocks.hub(b, p.trim, p.metal, 0.085, 0.2, Vector3(0, 0.34, -0.06))
	var tilt := MeshBuilder.place(0, 0.42, 0.06, 0, TILT)
	b.cylinder(p.frame, 0.16, 0.14, tilt * MeshBuilder.place(0, -0.08, 0), 8)
	b.bowl(p.trim, RADIUS, 0.17, tilt, SIDES)
	for step in SIDES:
		var a := TAU * step / SIDES
		var c := TAU * (step + 1) / SIDES
		var rim := Vector3(sin(a) * RADIUS, 0.165, cos(a) * RADIUS)
		b.rod(p.armor, tilt * rim, tilt * Vector3(sin(c) * RADIUS, 0.165, cos(c) * RADIUS), 0.04, 6)
		b.rod(p.frame, tilt * Vector3(0, 0.02, 0), tilt * (rim * Vector3(0.55, 0, 0.55) + Vector3(0, 0.06, 0)), 0.014, 5)
		b.rod(p.frame, tilt * (rim * Vector3(0.55, 0, 0.55) + Vector3(0, 0.06, 0)), tilt * rim, 0.014, 5)
	b.cylinder(p.trim, 0.075, 0.1, tilt * MeshBuilder.place(0, 0.05, 0), 8)
	b.cylinder(p.frame, 0.04, 0.42, tilt * MeshBuilder.place(0, 0.23, 0), 8)
	b.cylinder(boss.shine("energy", 2.0), 0.046, 0.06, tilt * MeshBuilder.place(0, 0.4, 0), 8)
	b.cylinder(p.accent, 0.05, 0.05, tilt * MeshBuilder.place(0, 0.46, 0), 8)
	b.build(dish)
