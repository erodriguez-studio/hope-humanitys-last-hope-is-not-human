class_name Antenna
## A small lattice mast with dishes, guy wires and a blinking beacon.

const STEEL := Color(0.14, 0.17, 0.29)
const DISH := Color(0.27, 0.3, 0.42)
const CONCRETE := Color(0.2, 0.21, 0.3)


static func build(root: Node3D, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(1.2, 1.0), Vector3.ZERO)
	var mast := Sculpt.new()
	mast.box(CONCRETE, Vector3(0.7, 0.2, 0.6), Vector3(0, 0.1, 0))
	var base := 0.22
	var tip := 0.05
	for side: float in [-1.0, 1.0]:
		mast.rod(STEEL, Vector3(side * base, 0.18, 0), Vector3(side * tip, height, 0), 0.032)
	var levels := int(height / 0.42)
	for level in levels:
		var low := level / float(levels)
		var high := (level + 1) / float(levels)
		var a := lerpf(base, tip, low) * (1.0 if level % 2 == 0 else -1.0)
		var b := lerpf(base, tip, high) * (-1.0 if level % 2 == 0 else 1.0)
		mast.rod(STEEL, Vector3(a, 0.18 + low * (height - 0.18), 0), Vector3(b, 0.18 + high * (height - 0.18), 0), 0.014, 4)
		mast.rod(STEEL, Vector3(-absf(a), 0.18 + low * (height - 0.18), 0), Vector3(absf(a), 0.18 + low * (height - 0.18), 0), 0.012, 4)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var at := Vector3(side * 0.34, height * (0.62 + index * 0.17), 0.06)
		var radius := 0.24 - index * 0.04
		# A bowl seen from its side, looking away from the mast.
		var bowl := PackedVector2Array()
		for step in range(-4, 5):
			var t := step / 4.0
			bowl.append(Vector2(side * (t * t - 1.0) * 0.13, t * radius))
		for step in range(3, -4, -1):
			var t := step / 4.0
			bowl.append(Vector2(side * (t * t * 0.1 - 0.075), t * radius))
		mast.slab(DISH, bowl, 0.14, at, Vector3.ZERO, 0.008)
		mast.rod(STEEL, at + Vector3(-side * 0.11, 0, 0), Vector3(0, at.y - 0.05, 0), 0.025)
		var horn := at + Vector3(side * 0.14, 0.02, 0)
		mast.rod(STEEL, at + Vector3(-side * 0.08, 0, 0), horn, 0.011, 4)
		mast.box(STEEL.lightened(0.2), Vector3(0.06, 0.06, 0.06), horn)
	for side: float in [-1.0, 1.0]:
		mast.rod(STEEL.darkened(0.3), Vector3(0, height * 0.8, 0), Vector3(side * random.randf_range(0.8, 1.1), 0.02, 0.1), 0.007, 3)
	mast.rod(STEEL, Vector3(0, height, 0), Vector3(0, height + 0.3, 0), 0.012, 4)
	mast.commit(root, root.position.y)
	var beacon := WarningLamp.new()
	beacon.position = Vector3(0, height + 0.34, 0)
	beacon.color = PropKit.RED
	beacon.phase = random.randf()
	root.add_child(beacon)
