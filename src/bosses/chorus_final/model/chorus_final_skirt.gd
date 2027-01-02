class_name ChorusFinalSkirt
## The skirt of pointed blades that hangs from its hips, longest at the sides and open in front.

## Each blade of the left side, mirrored for the right: turn round the hips from the front, where it
## hangs from, length, width and how far it stands out.
const BLADES: Array = [
	[0.98, Vector3(0.17, -0.03, 0.08), 0.7, 0.16, 0.34],
	[1.52, Vector3(0.22, 0.0, 0.0), 1.08, 0.26, 0.47],
	[2.05, Vector3(0.2, -0.02, -0.08), 1.44, 0.27, 0.36],
	[2.65, Vector3(0.11, -0.04, -0.14), 0.86, 0.17, 0.26],
]
const COUNT := 8


static func build(b: MeshBuilder, boss: ChorusFinalVisual) -> void:
	for index in COUNT:
		_blade(b, boss, index)


## How blade `index` hangs when it stands `out` radians further from the body.
static func hang(index: int, out: float) -> Basis:
	var row: Array = BLADES[index % 4]
	var x := -1.0 if index < 4 else 1.0
	return Basis(Vector3.UP, x * float(row[0])) * Basis(Vector3.RIGHT, -(float(row[4]) + out))


static func _blade(b: MeshBuilder, boss: ChorusFinalVisual, index: int) -> void:
	var p := boss.palette
	var row: Array = BLADES[index % 4]
	var x := -1.0 if index < 4 else 1.0
	var at: Vector3 = row[1]
	var long: float = row[2]
	var wide: float = row[3]
	var blade := boss.joint(boss.j["hips"], Vector3(at.x * x, at.y, at.z))
	blade.basis = hang(index, 0.0)
	boss.j["skirt%d" % index] = blade
	var outline := [-0.46 * wide, 0.0, 0.46 * wide, 0.0, 0.64 * wide, -0.46 * long, 0.2 * wide, -long,
		-0.1 * wide, -0.68 * long, -0.44 * wide, -0.5 * long]
	MechaParts.front(b, p.armor, outline, 0.034, Transform3D.IDENTITY, x, 0.01)
	var under := []
	for point in outline.size() / 2:
		under.append(outline[point * 2] * 1.14)
		under.append(outline[point * 2 + 1] * 1.07 - 0.03)
	MechaParts.front(b, p.trim, under, 0.022, MeshBuilder.place(0, 0, -0.028), x, 0.006)
	# A ridge down its middle and the light along its lower edge.
	b.rod(p.metal, Vector3(0, -0.03, 0.022), Vector3(x * 0.12 * wide, -0.74 * long, 0.022), 0.009, 4)
	b.rod(boss.crack_material, Vector3(x * 0.46 * wide, -0.55 * long, 0.019), Vector3(x * 0.27 * wide, -0.85 * long, 0.019), 0.009, 4)
	if index % 4 == 1 or index % 4 == 2:
		ChorusFinalModel.crack(b, boss.crack_material, [Vector3(x * -0.25 * wide, -0.2 * long, 0.02),
			Vector3(x * 0.08 * wide, -0.28 * long, 0.02), Vector3(x * -0.04 * wide, -0.35 * long, 0.02),
			Vector3(x * 0.24 * wide, -0.42 * long, 0.02), Vector3(x * 0.2 * wide, -0.5 * long, 0.02)], 0.0055)
	b.box(p.frame, Vector3(wide * 0.7, 0.05, 0.07), MeshBuilder.place(0, -0.01, 0.0), 0.012)
	EnemyParts.bolts(b, p.metal, MeshBuilder.place(0, 0, 0.018), [Vector2(x * -0.2 * wide, -0.07), Vector2(x * 0.22 * wide, -0.07)], 0.01)
	b.build(blade)
