class_name ChorusSocket
## The floor CHORUS is set into: a slab of deck, the armored collar round its neck, the plates its
## arrival broke, rubble, glowing splits and the two hydraulic clamps that hold the head down.

## Top of the deck, a hair over the floor it lies on.
const DECK := 0.03
## Half sizes of the collar, to the sides and to the front.
const COLLAR := Vector2(2.4, 2.6)
const BLOCKS := 16


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	_deck(b, boss)
	_collar(b, boss)
	_rubble(b, boss)
	_splits(b, boss)
	_clamps(b, boss)


## Outside the body: the floor stays when CHORUS blows apart.
static func _deck(b: MeshBuilder, boss: ChorusVisual) -> void:
	b.box(boss.floor_material, Vector3(10.6, 0.34, 6.4), MeshBuilder.place(-0.75, DECK - 0.17, 0.0), 0.06)
	b.build(boss)
	var p := boss.palette
	for x: float in [-6.0, 4.5]:
		b.box(p.accent, Vector3(0.12, 0.05, 6.3), MeshBuilder.place(x, DECK, 0.0), 0.012)
	for index in 22:
		var x := -5.75 + index * 0.478
		b.box(p.metal, Vector3(0.09, 0.09, 0.06), MeshBuilder.place(x, DECK - 0.1, 3.21), 0.015)
	b.build(boss)


## A ring of blocks pushed up round the neck, low in front so the face shows whole.
static func _collar(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var random := RandomNumberGenerator.new()
	random.seed = 5
	for index in BLOCKS:
		var angle := TAU * index / BLOCKS
		var front := cos(angle) > 0.55
		var height := 0.3 if front else random.randf_range(0.36, 0.62)
		var reach := 0.97 if front else 1.0
		var at := Vector3(sin(angle) * COLLAR.x * reach, DECK + height * 0.4, cos(angle) * COLLAR.y * reach)
		var seat := Transform3D(Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, random.randf_range(0.06, 0.3)), at)
		b.box(p.trim if index % 3 == 0 else p.frame, Vector3(0.82, height, 0.46), seat, 0.07)
		b.box(p.metal, Vector3(0.7, 0.05, 0.3), seat * MeshBuilder.place(0, height * 0.5, 0.02), 0.012)
		for x: float in [-0.27, 0.27]:
			b.ball(p.metal, 0.045, seat * MeshBuilder.place(x, height * 0.18, 0.235))
		if index % 4 == 1:
			b.box(p.accent, Vector3(0.4, 0.07, 0.03), seat * MeshBuilder.place(0, -height * 0.12, 0.235), 0.008)
		b.build(boss.body)


static func _rubble(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var random := RandomNumberGenerator.new()
	random.seed = 17
	# Slabs of deck heaved up and tipped.
	for index in 11:
		var angle := TAU * index / 11.0 + random.randf_range(-0.2, 0.2)
		var reach := random.randf_range(1.15, 1.34)
		var at := Vector3(sin(angle) * COLLAR.x * reach, DECK + 0.05, cos(angle) * COLLAR.y * reach * 0.95)
		if at.x < -2.9 or at.z > 2.95:
			continue
		var tip := Basis(Vector3.UP, angle) * Basis(Vector3.RIGHT, random.randf_range(0.14, 0.42))
		var points: Array = []
		for corner in 5:
			var turn := TAU * corner / 5.0
			points.append_array([cos(turn) * random.randf_range(0.24, 0.46), sin(turn) * random.randf_range(0.18, 0.36)])
		b.plate(boss.floor_material, MeshBuilder.outline(points), 0.11,
			Transform3D(tip * Basis(Vector3.RIGHT, -PI / 2.0), at), 0.025)
		b.build(boss.body)
	for index in 70:
		var angle := random.randf_range(0.0, TAU)
		var reach := random.randf_range(1.08, 1.62)
		var at := Vector3(sin(angle) * COLLAR.x * reach, DECK, cos(angle) * COLLAR.y * reach)
		if at.x < -3.0 or absf(at.z) > 3.05:
			continue
		var size := random.randf_range(0.05, 0.17)
		b.box([p.frame, p.trim, p.armor, p.metal][index % 4], Vector3(size, size * 0.6, size * 0.8),
			MeshBuilder.place(at.x, at.y + size * 0.25, at.z, random.randf() * TAU, random.randf_range(-0.6, 0.6),
			random.randf_range(-0.6, 0.6)), size * 0.18)
		if index % 9 == 8:
			b.build(boss.body)
	b.build(boss.body)


## Cracks spreading from under it, lit from below.
static func _splits(b: MeshBuilder, boss: ChorusVisual) -> void:
	var glow := boss.shine("energy", 1.7)
	var random := RandomNumberGenerator.new()
	random.seed = 41
	for angle: float in [0.35, 1.05, -0.55, -1.3, 1.9]:
		var at := Vector3(sin(angle) * COLLAR.x * 1.1, DECK + 0.012, cos(angle) * COLLAR.y * 1.1)
		var turn := angle
		for step in 4:
			turn = angle + random.randf_range(-0.55, 0.55)
			var to := at + Vector3(sin(turn), 0, cos(turn)) * random.randf_range(0.22, 0.4)
			if absf(to.z) > 3.1:
				break
			b.rod(glow, at, to, 0.026 - step * 0.005, 4)
			at = to
		b.build(boss.body)


static func _clamps(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	for side: float in [-1.0, 1.0]:
		var foot := Vector3(side * 2.95, DECK, 1.0)
		var grip := Vector3(side * 2.1, 1.55, 0.75)
		var knee := foot + Vector3(side * 0.12, 0.55, 0.0)
		b.box(p.frame, Vector3(0.66, 0.34, 0.7), MeshBuilder.place(foot.x, foot.y + 0.17, foot.z), 0.08)
		b.box(p.metal, Vector3(0.72, 0.07, 0.76), MeshBuilder.place(foot.x, foot.y + 0.34, foot.z), 0.02)
		for x: float in [-0.24, 0.24]:
			for z: float in [-0.26, 0.26]:
				b.cylinder(p.metal, 0.055, 0.07, MeshBuilder.place(foot.x + x, foot.y + 0.4, foot.z + z), 8)
		b.build(boss.body)
		var axle := Basis(Vector3.RIGHT, PI / 2.0)
		b.cylinder(p.metal, 0.17, 0.5, Transform3D(axle, knee), 14)
		b.rod(p.trim, knee, knee.lerp(grip, 0.62), 0.14, 10)
		b.rod(p.metal, knee.lerp(grip, 0.5), grip, 0.075, 10)
		for share: float in [0.1, 0.58]:
			b.rod(p.accent, knee.lerp(grip, share), knee.lerp(grip, share + 0.06), 0.175, 10)
		b.build(boss.body)
		b.cylinder(p.metal, 0.13, 0.36, Transform3D(axle, grip), 14)
		# The claw that bites the temple.
		MechaParts.front(b, p.frame, [0.0, 0.2, 0.3, 0.3, 0.36, -0.12, 0.18, -0.36, 0.14, -0.1], 0.3,
			MeshBuilder.place(grip.x, grip.y, grip.z), -side, 0.05)
		for y: float in [0.16, -0.08]:
			b.ball(p.metal, 0.05, MeshBuilder.place(grip.x - side * 0.22, grip.y + y, grip.z + 0.17))
		b.hose(boss.rubber_material, [foot + Vector3(-side * 0.1, 0.4, -0.2), knee + Vector3(side * 0.34, 0.2, -0.2),
			knee.lerp(grip, 0.65) + Vector3(side * 0.22, 0.05, -0.18), grip + Vector3(0, 0, -0.22)], 0.05, 6)
		b.build(boss.body)
