class_name StationProps
## The communications station: its great satellite dish on a lattice mast, over the relay building.
## No collision.

const BOWL := Color(0.21, 0.25, 0.38)
const BACKING := Color(0.13, 0.16, 0.28)
const STEEL := Color(0.16, 0.2, 0.33)
const CONCRETE := Color(0.15, 0.16, 0.26)
const DARK := Color(0.025, 0.03, 0.06)
const WINDOW := Color(0.62, 0.9, 0.8)


## The giant dish of the station, `width` across, its hub `height` over the ground.
static func station_dish(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	_building(root, width, random)
	_mast(root, height)
	_dish(root, width / 2.0, height)
	for at: Vector3 in [Vector3(-width * 0.95, 0.9, 0.6), Vector3(width * 0.78, 0.5, 0.8)]:
		var light := WarningLamp.new()
		light.position = at
		light.color = PropKit.RED
		root.add_child(light)


## A low block with lit windows, rooftop plant and two thin aerials.
static func _building(root: Node3D, width: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.8)
	piece.rust = 0.08
	var long := width * 1.9
	var top := 1.1
	piece.box(CONCRETE, Vector3(long, top + 12.0, 1.6), Vector3(0, (top - 12.0) / 2.0, 0))
	piece.box(CONCRETE.lightened(0.14), Vector3(long + 0.3, 0.2, 1.8), Vector3(0, top + 0.06, 0))
	var x := -long / 2.0 + 0.7
	while x < long / 2.0 - 0.5:
		piece.box(CONCRETE.lightened(0.08), Vector3(0.16, top, 0.1), Vector3(x - 0.45, top / 2.0, 0.84))
		if random.randf() < 0.35:
			piece.glow(WINDOW, Vector3(0.6, 0.3, 0.02), Vector3(x, 0.55, 0.81), Vector3.ZERO, 0.6 + random.randf() * 0.3)
		else:
			piece.box(DARK, Vector3(0.6, 0.3, 0.05), Vector3(x, 0.55, 0.8))
		x += 1.2
	for index in 4:
		var at := Vector3(width * 0.28 + index * 1.25, top + 0.16, 0.2)
		var tall := 0.35 + random.randf() * 0.4
		piece.box(STEEL.darkened(random.randf() * 0.3), Vector3(0.8, tall, 0.8), at + Vector3(0, tall / 2.0, 0))
		piece.disc(DARK, tall * 0.32, 0.06, at + Vector3(0, tall / 2.0, 0.42), 12)
	for at: Vector3 in [Vector3(-width * 0.95, top, 0.4), Vector3(width * 0.78, top, 0.6)]:
		var tall := 3.4 if at.x < 0.0 else 2.6
		piece.rod(STEEL, at, at + Vector3(0, tall, 0), 0.04)
		for level: float in [0.45, 0.68, 0.9]:
			piece.rod(STEEL, at + Vector3(-0.3, tall * level, 0), at + Vector3(0.3, tall * level, 0), 0.02, 4)
	piece.commit(root, root.position.y)


## Four legs that lean in, cross-braced, up to the turntable.
static func _mast(root: Node3D, height: float) -> void:
	var piece := Sculpt.new(0.8)
	piece.rust = 0.14
	var foot := 1.2
	var top := height - 1.0
	var levels := 4
	for z: float in [-0.5, 0.5]:
		for side: float in [-1.0, 1.0]:
			piece.rod(STEEL, Vector3(side * 2.1, foot, z), Vector3(side * 1.15, top, z * 0.7), 0.14, 8)
		for level in levels:
			var low := lerpf(foot, top, float(level) / levels)
			var high := lerpf(foot, top, float(level + 1) / levels)
			var wide_low := lerpf(2.1, 1.15, float(level) / levels)
			var wide_high := lerpf(2.1, 1.15, float(level + 1) / levels)
			piece.rod(STEEL.darkened(0.2), Vector3(-wide_low, low, z), Vector3(wide_high, high, z), 0.06)
			piece.rod(STEEL.darkened(0.2), Vector3(wide_low, low, z), Vector3(-wide_high, high, z), 0.06)
			piece.rod(STEEL, Vector3(-wide_high, high, z), Vector3(wide_high, high, z), 0.07)
	piece.box(CONCRETE.lightened(0.12), Vector3(3.0, 0.34, 1.5), Vector3(0, top + 0.1, 0))
	piece.box(STEEL, Vector3(2.0, 0.5, 1.1), Vector3(0, top + 0.5, 0))
	# The yoke that holds the bowl.
	for side: float in [-1.0, 1.0]:
		piece.box(STEEL.lightened(0.1), Vector3(0.34, 1.5, 0.5), Vector3(side * 0.85, top + 1.1, 0.1), Vector3(0, 0, -side * 0.14))
		piece.disc(CONCRETE.lightened(0.2), 0.24, 0.2, Vector3(side * 0.7, height + 0.35, 0.42), 14)
	piece.commit(root, root.position.y)


## A deep bowl of panels with ribs, turned up and toward the arena, with its feed on three struts.
static func _dish(root: Node3D, radius: float, height: float) -> void:
	var head := Node3D.new()
	head.position = Vector3(0, height, 0.7)
	head.rotation = Vector3(1.05, 0, 0.45)
	root.add_child(head)
	var piece := Sculpt.new(0.8)
	piece.rust = 0.07
	var depth := radius * 0.2
	# The back of the bowl, curving out from the hub to the rim.
	var rings := []
	for step in 5:
		var part := step / 4.0
		var reach := lerpf(radius * 0.22, radius, part)
		rings.append(Vector4(depth * part * part, reach, reach, 0))
	piece.loft(BACKING, rings, 24, Vector3.ZERO)
	# Its face: rings of panels, each a shade apart, stepping down toward the middle.
	var shades: Array[float] = [0.0, 0.14, 0.05, 0.2]
	for index in 4:
		var reach := radius * (0.97 - index * 0.23)
		piece.cylinder(BOWL.darkened(shades[index]), reach, 0.05, Vector3(0, depth + 0.02 + index * 0.012, 0), Vector3.ZERO, 24)
	for spoke in 12:
		var angle := TAU * spoke / 12.0
		var out := Vector3(cos(angle), 0, sin(angle))
		piece.rod(BACKING, out * radius * 0.08 + Vector3(0, depth + 0.1, 0), out * radius * 0.96 + Vector3(0, depth + 0.1, 0), 0.035, 4)
	var rim := PackedVector3Array()
	for step in 25:
		var angle := TAU * step / 24.0
		rim.append(Vector3(cos(angle) * radius, depth + 0.04, sin(angle) * radius))
	piece.path(STEEL.lightened(0.3), rim, 0.11, 6)
	var feed := Vector3(0, depth + radius * 0.7, 0)
	for strut in 3:
		var angle := TAU * strut / 3.0 + 0.5
		piece.rod(STEEL.lightened(0.25), Vector3(cos(angle) * radius * 0.72, depth + 0.06, sin(angle) * radius * 0.72), feed, 0.075)
	piece.cylinder(CONCRETE.lightened(0.25), 0.34, 0.6, feed, Vector3.ZERO, 12, 0.7)
	piece.cylinder(DARK, 0.2, 0.2, feed + Vector3(0, -0.36, 0), Vector3.ZERO, 12)
	piece.glow(PropKit.RED, Vector3(0.14, 0.14, 0.14), feed + Vector3(0, 0.42, 0), Vector3.ZERO, 1.4)
	piece.commit(head)
