class_name UtilityPole
## A timber pole with its transformer, carrying sagging wires on to the next one, `span` along the
## route; a span under one unit leaves only loose ends.

const TIMBER := Color(0.12, 0.11, 0.17)
const STEEL := Color(0.14, 0.17, 0.29)
const WIRE := Color(0.025, 0.03, 0.07)


static func build(root: Node3D, span: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(0.8, 0.8), Vector3.ZERO)
	var pole := Sculpt.new()
	var lean := random.randf_range(-0.04, 0.04)
	var tip := Vector3(lean * height, height, 0)
	pole.rod(TIMBER, Vector3.ZERO, tip, 0.1, 9)
	for level: float in [0.0, 0.34]:
		var at := tip - Vector3(lean * level, level + 0.12, 0)
		pole.box(TIMBER.lightened(0.1), Vector3(1.0 - level, 0.08, 0.1), at + Vector3(0, 0, 0.1))
		for x: float in [-0.44, 0.44]:
			pole.cylinder(STEEL.lightened(0.3), 0.035, 0.1, at + Vector3(x * (1.0 - level), 0.09, 0.1), Vector3.ZERO, 7)
	var can := tip * 0.72 + Vector3(0.24, 0, 0.05)
	pole.cylinder(STEEL, 0.17, 0.46, can, Vector3.ZERO, 12)
	pole.cylinder(STEEL.darkened(0.3), 0.18, 0.05, can + Vector3(0, 0.18, 0), Vector3.ZERO, 12)
	pole.cylinder(STEEL.darkened(0.3), 0.18, 0.05, can + Vector3(0, -0.18, 0), Vector3.ZERO, 12)
	pole.box(STEEL, Vector3(0.18, 0.06, 0.06), can + Vector3(-0.2, 0.05, 0))
	pole.path(WIRE, PackedVector3Array([can + Vector3(0, 0.26, 0), tip + Vector3(0.3, -0.3, 0.1), tip + Vector3(0, -0.1, 0.1)]), 0.008, 3)
	for wire in 3:
		var from := tip + Vector3(-0.44 + wire * 0.44, -0.04 - (0.34 if wire == 1 else 0.0), 0.1)
		if span < 1.0 or (wire == 2 and random.randf() < 0.6):
			# Snapped: it hangs down the pole.
			pole.path(WIRE, PackedVector3Array([from, from + Vector3(0.18, -0.7, 0.05), from + Vector3(0.14, -1.5, 0.08), from + Vector3(0.3, -height * 0.55, 0.06)]), 0.009, 3)
			continue
		var to := Vector3(span - 0.44 + wire * 0.44, height - 0.16 - (0.34 if wire == 1 else 0.0), 0.1)
		var points := PackedVector3Array()
		var sag := random.randf_range(0.35, 0.65)
		for step in 13:
			var t := step / 12.0
			points.append(from.lerp(to, t) + Vector3(0, -4.0 * sag * t * (1.0 - t), 0))
		pole.path(WIRE, points, 0.009, 3)
	pole.commit(root, root.position.y)
