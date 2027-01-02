class_name ChorusHead
## Hope's own head grown to the height of a wall and gone bad: the sand crest, the V brow, the slanted
## eyes and the respirator with its two filters, split into bolted plates. ChorusRuin tears open the
## side toward +X. Everything here is drawn in the measures of Hope's head and brought up by `big`.

## How many times larger than Hope's it is.
const K := 18.5
## Where the chin hinges, in Hope's measures.
const HINGE := Vector3(0, 0.035, 0.055)
## Middle of the sphere the crown plates are cut from.
const CROWN := Vector3(0, 0.096, -0.013)


## A transform in Hope's measures, brought up to CHORUS's; `pivot` is the joint it is built on.
static func big(local := Transform3D.IDENTITY, pivot := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3.ONE * K), -pivot * K) * local


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	var head := boss.joint(boss.body, ChorusModel.HEAD)
	boss.j["head"] = head
	_neck(b, boss, head)
	_skull(b, boss, head)
	_crown(b, boss, head)
	_crest(b, boss, head)
	_face(b, boss, head)
	_temples(b, boss, head)
	_respirator(b, boss, head)
	_chin(b, boss, head)
	_cracks(b, boss, head)


## Small bolt heads at points given in Hope's measures.
static func bolts(b: MeshBuilder, material: Material, points: Array, radius := 0.0034) -> void:
	for point: Vector3 in points:
		b.ball(material, radius * K, Transform3D(Basis.IDENTITY, point * K))


static func _neck(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	for ring in 7:
		var wide := 0.058 if ring % 2 == 0 else 0.047
		b.cylinder(p.frame if ring % 2 == 0 else p.metal, wide, 0.009,
			big(MeshBuilder.place(0, -0.052 + ring * 0.0095, -0.012)), 18)
	b.build(head)
	for side: float in [-1.0, 1.0]:
		for z: float in [0.028, -0.052]:
			b.rod(p.metal, Vector3(side * 0.062, -0.045, z) * K, Vector3(side * 0.052, 0.03, z * 0.7) * K, 0.006 * K, 8)
			b.rod(p.frame, Vector3(side * 0.062, -0.045, z) * K, Vector3(side * 0.056, -0.008, z * 0.85) * K, 0.0095 * K, 8)
		b.build(head)


static func _skull(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	b.loft(p.frame, [
		Vector4(-0.015, 0.04, 0.046, 0.022), Vector4(0.03, 0.072, 0.082, 0.002), Vector4(0.09, 0.087, 0.095, -0.008),
		Vector4(0.148, 0.081, 0.089, -0.012), Vector4(0.175, 0.047, 0.057, -0.016)], 18, big())
	b.build(head)
	# The dark crown the plates are bolted to.
	b.loft(p.frame, [
		Vector4(0.105, 0.096, 0.103, -0.011), Vector4(0.155, 0.084, 0.091, -0.016), Vector4(0.187, 0.046, 0.066, -0.016)],
		20, big())
	b.build(head)


## Curved plates over the crown with a gap between each, bolted at their corners.
static func _crown(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	# (yaw from, yaw to, latitude from, latitude to), in degrees.
	for entry: Array in [
			[p.trim, -74.0, -17.0, 24.0, 52.0], [p.trim, 52.0, 76.0, 24.0, 46.0],
			[p.trim, -127.0, -79.0, 6.0, 46.0], [p.trim, 79.0, 127.0, 6.0, 46.0],
			[p.trim, -178.0, -132.0, 8.0, 50.0], [p.frame, 132.0, 178.0, 8.0, 50.0],
			[p.frame, -150.0, -22.0, 56.0, 71.0], [p.trim, 22.0, 150.0, 56.0, 71.0]]:
		var yaw := Vector2(deg_to_rad(entry[1]), deg_to_rad(entry[2]))
		var lat := Vector2(deg_to_rad(entry[3]), deg_to_rad(entry[4]))
		b.shell(entry[0], 0.103, 0.111, yaw, lat, big(Transform3D(Basis.IDENTITY, CROWN)), 6, 4)
		var corners: Array = []
		for a: float in [yaw.x + 0.09, yaw.y - 0.09]:
			for l: float in [lat.x + 0.07, lat.y - 0.07]:
				corners.append(CROWN + Vector3(sin(a) * cos(l), sin(l), cos(a) * cos(l)) * 0.112)
		bolts(b, p.metal, corners)
		b.build(head)


static func _crest(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	b.loft(p.armor, [Vector4(0.106, 0.022, 0.052, 0.059), Vector4(0.157, 0.0336, 0.092, 0.006)], 8, big())
	b.build(head)
	b.loft(p.armor, [Vector4(0.164, 0.035, 0.096, 0.0), Vector4(0.196, 0.03, 0.064, -0.008),
		Vector4(0.201, 0.023, 0.035, -0.017)], 8, big())
	b.build(head)
	# The light that shows through the split across it.
	b.loft(boss.shine("energy", 1.7), [Vector4(0.157, 0.029, 0.083, 0.006), Vector4(0.164, 0.03, 0.086, 0.001)], 8, big())
	# A fin along the top, snapped short.
	b.plate(p.trim, MeshBuilder.outline([-0.066, 0.192, -0.044, 0.222, -0.012, 0.214, 0.004, 0.228, 0.022, 0.208,
		0.05, 0.196]), 0.009, big(MeshBuilder.place(0, 0, 0, -PI / 2.0)), 0.003)
	var marks: Array = []
	for side: float in [-1.0, 1.0]:
		marks.append_array([Vector3(side * 0.018, 0.118, 0.11), Vector3(side * 0.022, 0.148, 0.099),
			Vector3(side * 0.02, 0.19, 0.052)])
	bolts(b, p.metal, marks)
	b.build(head)


## The visor, the brow and the eyes. The brow toward +X is broken off above its eye.
static func _face(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	b.plate(p.frame, MeshBuilder.outline([-0.084, 0.126, 0.084, 0.126, 0.074, 0.056, 0, 0.027, -0.074, 0.056]),
		0.032, big(MeshBuilder.place(0, 0, 0.078)), 0.006)
	b.build(head)
	var eye := boss.shine("energy", 2.2)
	boss.eye_material = eye
	var side := -1.0
	var visor := MeshBuilder.place(side * 0.044, 0, 0.094, side * 0.35)
	b.plate(p.armor, MeshBuilder.outline([-0.051, 0.128, 0.03, 0.158, 0.061, 0.134, 0.057, 0.109, -0.045, 0.086], side),
		0.027, big(visor), 0.007, 0.004)
	# A second plate layered on the brow, with its bolts.
	b.plate(p.trim, MeshBuilder.outline([0.022, 0.146, 0.05, 0.134, 0.048, 0.118, 0.028, 0.128], side),
		0.008, big(visor * MeshBuilder.place(0, 0, 0.021)), 0.003)
	bolts(b, p.metal, [visor * Vector3(0.04, 0.118, 0.019), visor * Vector3(-0.025, 0.146, 0.019),
		visor * Vector3(-0.052, 0.125, 0.019), visor * Vector3(0.036, 0.097, 0.019)])
	b.build(head)
	# The eye: a socket, the slanted lamp, a slit for a pupil and a lid cutting across it.
	b.plate(p.ink, MeshBuilder.outline([-0.037, 0.082, 0.032, 0.1, 0.029, 0.069, -0.027, 0.056], side),
		0.008, big(visor * MeshBuilder.place(0, 0, 0.005)), 0.002)
	b.plate(eye, MeshBuilder.outline([-0.03, 0.079, 0.026, 0.094, 0.023, 0.075, -0.022, 0.063], side),
		0.008, big(visor * MeshBuilder.place(0, 0, 0.01)), 0.001)
	b.cylinder(CelMaterials.glow(boss.tone("energy").lerp(Color.WHITE, 0.75), 2.6), 0.0052, 0.004,
		big(visor * MeshBuilder.place(-0.004, 0.0775, 0.0155, 0, PI / 2.0)), 10)
	b.plate(p.armor, MeshBuilder.outline([-0.036, 0.085, 0.033, 0.105, 0.033, 0.09, -0.008, 0.078], side),
		0.007, big(visor * MeshBuilder.place(0, 0, 0.017)), 0.002)
	for slat in 3:
		b.box(p.metal, Vector3(0.011, 0.003, 0.004), big(visor * MeshBuilder.place(side * (-0.02 + slat * 0.018), 0.055 - slat * -0.004, 0.013)), 0.001)
	b.build(head)
	# What is left of the other brow.
	var torn := MeshBuilder.place(0.044, 0, 0.094, 0.35)
	b.plate(p.armor, MeshBuilder.outline([-0.051, 0.128, 0.03, 0.158, 0.061, 0.134, 0.048, 0.127, 0.033, 0.138,
		0.017, 0.126, 0.002, 0.137, -0.016, 0.121, -0.028, 0.126]), 0.027, big(torn), 0.006)
	bolts(b, p.metal, [torn * Vector3(0.03, 0.149, 0.016), torn * Vector3(-0.035, 0.128, 0.016)])
	b.build(head)
	# The chevron over the nose.
	b.plate(p.armor, MeshBuilder.outline([-0.013, 0.064, 0.013, 0.064, 0.047, 0.03, 0.037, 0.016, 0, 0.037, -0.037, 0.016,
		-0.047, 0.03]), 0.024, big(MeshBuilder.place(0, 0, 0.11)), 0.006)
	bolts(b, p.metal, [Vector3(0, 0.052, 0.123), Vector3(-0.033, 0.027, 0.123), Vector3(0.033, 0.027, 0.123)])
	b.build(head)


static func _temples(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	var across := Basis(Vector3.BACK, PI / 2.0)
	for side: float in [-1.0, 1.0]:
		var profile := MeshBuilder.place(side * 0.09, 0, 0, side * PI / 2.0)
		b.plate(p.armor, MeshBuilder.outline([-0.069, 0.134, -0.041, 0.16, 0.085, 0.148, 0.078, 0.108, 0.01, 0.123], -side),
			0.018, big(profile), 0.004)
		b.build(head)
		if side < 0.0:
			b.plate(p.trim, MeshBuilder.outline([-0.085, 0.081, -0.054, 0.126, -0.005, 0.125, 0.026, 0.091, 0.017, 0.047,
				-0.049, 0.032], -side), 0.034, big(profile), 0.008, 0.012)
			b.plate(p.accent, MeshBuilder.outline([-0.026, 0.088, 0.008, 0.05, -0.016, 0.055], -side),
				0.008, big(profile * MeshBuilder.place(0, 0, 0.028)), 0.001)
			b.build(head)
		# The port it has for an ear: stacked rings with a light at the middle and bolts round it.
		var centre := Vector3(side * 0.106, 0.084, -0.008)
		for layer: Array in [[p.metal, 0.031, 0.012, 0.0], [p.frame, 0.025, 0.012, 0.008], [p.trim, 0.016, 0.012, 0.014],
				[boss.shine("energy", 1.6), 0.007, 0.01, 0.019]]:
			b.cylinder(layer[0], layer[1], layer[2], big(Transform3D(across, centre + Vector3(side * layer[3], 0, 0))), 18)
		var ring: Array = []
		for index in 8:
			ring.append(centre + Vector3(side * 0.007, sin(TAU * index / 8.0) * 0.028, cos(TAU * index / 8.0) * 0.028))
		bolts(b, p.metal, ring, 0.0028)
		b.build(head)


## The two filters of the respirator. The one toward +X has been wrenched from its seat.
static func _respirator(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	_filter(b, boss, MeshBuilder.place(-0.057, 0.019, 0.071, -0.66))
	b.build(head)
	# The ribbed duct that joins it to the mouth guard.
	for ring in 4:
		b.cylinder(boss.palette.metal if ring % 2 == 0 else boss.palette.frame, 0.015 - (ring % 2) * 0.002, 0.008,
			big(MeshBuilder.place(-0.043 + ring * 0.007, -0.006, 0.089 + ring * 0.002, 0, 0, PI / 2.0)), 12)
	b.build(head)
	_filter(b, boss, MeshBuilder.place(0.088, -0.01, 0.062, 1.05, 0.42, -0.38))
	b.build(head)
	var seat := MeshBuilder.place(0.064, 0.012, 0.062, 0.76)
	b.box(boss.palette.ink, Vector3(0.048, 0.058, 0.02), big(seat), 0.004)
	for pin: float in [-1.0, 1.0]:
		b.rod(boss.palette.metal, seat * Vector3(pin * 0.015, 0.014, 0.0) * K, seat * Vector3(pin * 0.016, 0.01, 0.03) * K,
			0.0035 * K, 6)
	b.build(head)


static func _filter(b: MeshBuilder, boss: ChorusVisual, seat: Transform3D) -> void:
	var p := boss.palette
	b.box(p.frame, Vector3(0.056, 0.068, 0.054), big(seat), 0.012)
	b.box(p.armor, Vector3(0.048, 0.053, 0.014), big(seat * MeshBuilder.place(0, 0, 0.028)), 0.006)
	b.box(p.ink, Vector3(0.035, 0.042, 0.012), big(seat * MeshBuilder.place(0, -0.004, 0.034)), 0.005)
	for slat in 4:
		b.box(p.metal, Vector3(0.033, 0.0038, 0.008), big(seat * MeshBuilder.place(0, 0.01 - slat * 0.0095, 0.041, 0, 0.3)), 0.001)
	var corners: Array = []
	for x: float in [-0.02, 0.02]:
		for y: float in [-0.022, 0.022]:
			corners.append(seat * Vector3(x, y, 0.036))
	bolts(b, p.metal, corners, 0.0028)


## The mouth guard, hinged to drop when it casts, with the light and the teeth inside it.
static func _chin(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var p := boss.palette
	b.box(boss.shine("energy", 1.5), Vector3(0.022, 0.044, 0.004), big(MeshBuilder.place(0, 0.0, 0.108)), 0.001)
	b.build(head)
	var jaw := boss.joint(head, HINGE * K)
	boss.j["jaw"] = jaw
	b.plate(p.frame, MeshBuilder.outline([-0.045, 0.039, 0, 0.055, 0.045, 0.039, 0.025, -0.032, -0.025, -0.032]),
		0.048, big(MeshBuilder.place(0, 0, 0.093), HINGE), 0.009)
	for side: float in [-1.0, 1.0]:
		b.plate(p.armor, MeshBuilder.outline([0.019, 0.022, 0.041, 0.034, 0.024, -0.026, 0.012, -0.028], side),
			0.012, big(MeshBuilder.place(0, 0, 0.12), HINGE), 0.003)
	b.box(p.ink, Vector3(0.027, 0.055, 0.007), big(MeshBuilder.place(0, 0, 0.119), HINGE), 0.002)
	for step in 5:
		b.box(p.metal, Vector3(0.022, 0.0042, 0.006), big(MeshBuilder.place(0, 0.02 - step * 0.01, 0.124), HINGE), 0.001)
	# Jagged teeth that have pushed out of the guard.
	for index in 4:
		var x := -0.0105 + index * 0.007
		for end: float in [-1.0, 1.0]:
			b.loft(p.trim, [Vector4(0, 0.0032, 0.0025, 0), Vector4(0.012 + (index % 2) * 0.004, 0.0002, 0.0002, 0)], 4,
				big(MeshBuilder.place(x, end * 0.029, 0.124, 0, 0, PI if end > 0.0 else 0.0), HINGE))
	for x: float in [-0.028, 0.028]:
		b.ball(p.metal, 0.0045, big(MeshBuilder.place(x, 0.026, 0.119), HINGE))
	b.build(jaw)


## Splits running out from the gem, with the corruption showing through them.
static func _cracks(b: MeshBuilder, boss: ChorusVisual, head: Node3D) -> void:
	var glow := boss.shine("energy", 2.0)
	for line: Array in [
			[Vector3(-0.014, 0.135, 0.114), Vector3(-0.032, 0.128, 0.118), Vector3(-0.037, 0.114, 0.119), Vector3(-0.056, 0.11, 0.111)],
			[Vector3(-0.032, 0.128, 0.118), Vector3(-0.047, 0.137, 0.11), Vector3(-0.064, 0.133, 0.1)],
			[Vector3(0.012, 0.134, 0.114), Vector3(0.028, 0.14, 0.113), Vector3(0.033, 0.13, 0.115)],
			[Vector3(0.004, 0.122, 0.119), Vector3(-0.006, 0.094, 0.103), Vector3(0.004, 0.072, 0.108), Vector3(-0.008, 0.055, 0.123)],
			[Vector3(-0.033, 0.026, 0.124), Vector3(-0.02, 0.012, 0.122), Vector3(-0.031, -0.008, 0.122)]]:
		var points := []
		for point: Vector3 in line:
			points.append(point * K)
		b.hose(glow, points, 0.0017 * K, 5)
		b.build(head)
