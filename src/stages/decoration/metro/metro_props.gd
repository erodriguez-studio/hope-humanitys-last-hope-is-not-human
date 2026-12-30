class_name MetroProps
## Metro: station columns, a stranded train and cable runs, all in front of the tunnel wall.

const COLUMN := Color(0.15, 0.17, 0.28)
const CAP := Color(0.19, 0.21, 0.33)
const SEAM := Color(0.05, 0.06, 0.11)
const LINE := Color(0.55, 0.36, 0.05)
const CAR := Color(0.17, 0.21, 0.34)
const CAR_ROOF := Color(0.12, 0.14, 0.24)
const UNDER := Color(0.045, 0.05, 0.085)
const STEEL := Color(0.19, 0.22, 0.33)
const PANE := Color(0.02, 0.035, 0.08)
const AMBER := Color(1.0, 0.68, 0.3)
const STRIPE := Color(0.36, 0.05, 0.08)
const RUSTED := Color(0.27, 0.12, 0.08)
const WOOD := Color(0.17, 0.11, 0.09)
const CLOTH := Color(0.4, 0.42, 0.48)
const LEATHER: Array[Color] = [Color(0.2, 0.1, 0.09), Color(0.1, 0.16, 0.24), Color(0.17, 0.15, 0.09)]


## A riveted column on a footing, its capital up against the roof at `height`.
static func pillar(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 2.2, 1.6), Vector3.ZERO)
	var piece := Sculpt.new(0.8)
	piece.rust = 0.08
	piece.box(CAP, Vector3(width + 0.36, 0.14, 1.0), Vector3(0, 0.07, 0))
	piece.box(CAP, Vector3(width + 0.18, 0.2, 0.84), Vector3(0, 0.24, 0))
	piece.box(COLUMN, Vector3(width, height - 0.7, 0.66), Vector3(0, height / 2.0, 0), Vector3.ZERO, 0.06)
	piece.box(CAP, Vector3(width + 0.2, 0.16, 0.82), Vector3(0, height - 0.32, 0))
	piece.box(CAP, Vector3(width + 0.5, 0.26, 1.0), Vector3(0, height - 0.12, 0), Vector3.ZERO, 0.06)
	var y := 0.95
	while y < height - 0.6:
		piece.box(SEAM, Vector3(width + 0.012, 0.025, 0.02), Vector3(0, y, 0.33))
		for side: float in [-0.5, 0.5]:
			piece.disc(CAP.lightened(0.2), 0.022, 0.03, Vector3(side * (width - 0.13), y + 0.1, 0.34), 6)
		y += 0.62
	piece.box(LINE, Vector3(width + 0.03, 0.2, 0.03), Vector3(0, 1.75, 0.34))
	# A corner knocked off, down to the steel.
	var broken := random.randf_range(2.4, height - 1.2)
	piece.slab(SEAM, PackedVector2Array([Vector2(width / 2.0 + 0.005, -0.4), Vector2(width / 2.0 - 0.2, -0.12), Vector2(width / 2.0 - 0.12, 0.18), Vector2(width / 2.0 + 0.005, 0.42)]), 0.02, Vector3(0, broken, 0.335), Vector3.ZERO, 0.0)
	for bar: float in [-0.12, 0.12]:
		piece.rod(RUSTED, Vector3(width / 2.0 - 0.07, broken - 0.25 + bar, 0.36), Vector3(width / 2.0 + 0.09, broken + 0.2 + bar, 0.4), 0.018, 4)
	piece.commit(root, root.position.y)


## A car stopped for good: windows, sliding doors, roof gear and two bogies on the track.
static func train(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.05, 2.0), Vector3.ZERO)
	var piece := Sculpt.new(0.9)
	piece.rust = 0.1
	var half := width / 2.0
	var floor_line := 0.62
	var eaves := height - 0.22
	var front := 0.65
	var body := PackedVector2Array([Vector2(-half, floor_line), Vector2(-half, eaves - 0.12), Vector2(-half + 0.22, eaves),
		Vector2(half - 0.22, eaves), Vector2(half, eaves - 0.12), Vector2(half, floor_line)])
	piece.slab(CAR, body, front * 2.0, Vector3.ZERO, Vector3.ZERO, 0.07)
	piece.box(CAR_ROOF, Vector3(width - 0.4, 0.2, 1.14), Vector3(0, eaves + 0.07, 0), Vector3.ZERO, 0.09)
	for unit in 3:
		piece.box(CAR_ROOF.lightened(0.1), Vector3(width * 0.14, 0.14, 0.7), Vector3(-width * 0.3 + unit * width * 0.3, eaves + 0.2, 0), Vector3.ZERO, 0.04)
	piece.box(STRIPE, Vector3(width + 0.012, 0.17, 0.02), Vector3(0, floor_line + 0.45, front + 0.012))
	piece.box(STEEL, Vector3(width, 0.035, 0.03), Vector3(0, floor_line + 0.66, front + 0.015))
	piece.box(STEEL, Vector3(width - 0.3, 0.035, 0.05), Vector3(0, eaves - 0.1, front + 0.02))
	piece.box(UNDER, Vector3(width - 0.1, 0.09, 1.34), Vector3(0, floor_line - 0.02, 0))
	var middle := floor_line + (eaves - floor_line) * 0.66
	var bays := 7
	var step := (width - 0.5) / bays
	for bay in bays:
		var x := -half + 0.25 + step * (bay + 0.5)
		if bay == 1 or bay == 5:
			_car_door(piece, Vector3(x, 0, front), floor_line, eaves, bay == 5)
			continue
		var size := Vector2(step - 0.2, (eaves - floor_line) * 0.4)
		piece.box(STEEL, Vector3(size.x + 0.1, size.y + 0.1, 0.03), Vector3(x, middle, front + 0.012), Vector3.ZERO, 0.008)
		var roll := random.randf()
		if roll < 0.2:
			piece.glow(AMBER, Vector3(size.x, size.y, 0.02), Vector3(x, middle, front + 0.028), Vector3.ZERO, random.randf_range(0.4, 0.62))
			piece.box(UNDER, Vector3(0.03, size.y, 0.012), Vector3(x, middle, front + 0.045))
		else:
			piece.box(PANE, Vector3(size.x, size.y, 0.02), Vector3(x, middle, front + 0.028), Vector3.ZERO, 0.004)
			if roll > 0.72:
				# Starred where something hit it.
				var hit := Vector3(x + random.randf_range(-0.15, 0.15), middle + random.randf_range(-0.1, 0.1), front + 0.045)
				for ray in 6:
					var angle := ray * TAU / 6.0 + random.randf() * 0.6
					piece.rod(STEEL, hit, hit + Vector3(cos(angle), sin(angle), 0) * random.randf_range(0.08, 0.2), 0.005, 3)
			else:
				piece.box(CAR.lightened(0.15), Vector3(0.03, size.y * 1.1, 0.012), Vector3(x - size.x * 0.18, middle, front + 0.042), Vector3(0, 0, -0.55))
	for end: float in [-1.0, 1.0]:
		piece.box(UNDER, Vector3(0.2, 0.16, 0.4), Vector3(end * (half + 0.08), floor_line + 0.02, 0))
		var bogie := end * (half - width * 0.19)
		piece.box(UNDER, Vector3(1.6, 0.2, 1.0), Vector3(bogie, 0.36, 0))
		for wheel: float in [-0.46, 0.46]:
			for face: float in [-0.55, 0.55]:
				piece.disc(UNDER, 0.27, 0.12, Vector3(bogie + wheel, 0.27, face), 14)
				piece.disc(STEEL, 0.1, 0.14, Vector3(bogie + wheel, 0.27, face + 0.01), 10)
		piece.box(STEEL.darkened(0.3), Vector3(1.3, 0.09, 0.06), Vector3(bogie, 0.38, 0.6))
	piece.box(UNDER.lightened(0.08), Vector3(width * 0.2, 0.26, 1.0), Vector3(width * 0.02, 0.4, 0))
	piece.commit(root, root.position.y)


static func _car_door(piece: Sculpt, at: Vector3, floor_line: float, eaves: float, forced: bool) -> void:
	var tall := eaves - floor_line - 0.2
	var y := floor_line + tall / 2.0 + 0.04
	# In front of the car's stripe and rail, so neither crosses the gap of an open door.
	piece.box(UNDER, Vector3(0.86, tall + 0.06, 0.02), at + Vector3(0, y, 0.024))
	for leaf: float in [-1.0, 1.0]:
		# One was levered open and left that way.
		var gap := 0.14 if forced and leaf > 0.0 else 0.0
		var x := leaf * (0.205 + gap)
		piece.box(CAR.lightened(0.07), Vector3(0.4 - gap, tall, 0.04), at + Vector3(x, y, 0.03))
		piece.box(PANE, Vector3(0.26 - gap, tall * 0.42, 0.012), at + Vector3(x, y + tall * 0.18, 0.056), Vector3.ZERO, 0.003)
		piece.box(STEEL, Vector3(0.025, 0.28, 0.02), at + Vector3(x - leaf * (0.14 - gap / 2.0), y - tall * 0.1, 0.062))


## A bundle of cables at its own height, ending in junction boxes whose conduits climb into the roof.
static func pipes(root: Node3D, width: float, height: float) -> void:
	var piece := Sculpt.new(0.5)
	piece.rust = 0.1
	for index in 3:
		var y := index * height / 3.0
		var color := RUSTED if index == 1 else STEEL.darkened(0.2)
		piece.cylinder(color, height * 0.09, width, Vector3(0, y, index % 2 * 0.06), Vector3(0, 0, PI / 2.0), 8)
	var count := int(width / 2.0)
	for index in count + 1:
		var x := -width / 2.0 + index * width / count
		piece.box(UNDER, Vector3(0.1, height, 0.2), Vector3(x, height / 3.0, -0.02))
	for end: float in [-0.5, 0.5]:
		var x := end * width
		piece.box(CAP, Vector3(0.42, height + 0.24, 0.3), Vector3(x, height / 3.0, 0), Vector3.ZERO, 0.04)
		piece.disc(SEAM, 0.07, 0.04, Vector3(x, height / 3.0, 0.16), 8)
		for conduit: float in [-0.11, 0.11]:
			piece.rod(STEEL.darkened(0.25), Vector3(x + conduit, height, 0), Vector3(x + conduit, height + 1.5, 0), 0.04, 6)
	piece.commit(root)


## A platform bench, with what somebody left on it.
static func bench(root: Node3D, width: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.15, 0.8), Vector3.ZERO)
	var piece := Sculpt.new(0.6)
	for leg: float in [-0.4, 0.4]:
		var x := leg * width
		piece.box(STEEL.darkened(0.25), Vector3(0.08, 0.46, 0.4), Vector3(x, 0.23, 0))
		piece.rod(STEEL.darkened(0.25), Vector3(x, 0.45, -0.18), Vector3(x, 1.0, -0.24), 0.03)
	for slat in 3:
		piece.box(WOOD, Vector3(width, 0.05, 0.11), Vector3(0, 0.48, -0.13 + slat * 0.14))
	for slat in 2:
		piece.box(WOOD.darkened(0.15), Vector3(width, 0.13, 0.05), Vector3(0, 0.72 + slat * 0.19, -0.22))
	var side := -1.0 if random.randf() < 0.5 else 1.0
	piece.box(LEATHER[1], Vector3(width * 0.45, 0.16, 0.36), Vector3(side * width * 0.16, 0.59, 0), Vector3(0, 0, 0.03), 0.07)
	piece.box(CLOTH, Vector3(0.34, 0.14, 0.34), Vector3(-side * width * 0.24, 0.58, 0), Vector3(0, 0, -0.08), 0.06)
	piece.commit(root, root.position.y)


## Suitcases abandoned on the way out, one fallen across the others.
static func luggage(root: Node3D, width: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.3, 0.8), Vector3.ZERO)
	var piece := Sculpt.new(0.6)
	for index in 3:
		var color := LEATHER[index]
		var size := Vector3(random.randf_range(0.34, 0.46) * width, random.randf_range(0.3, 0.5), 0.3)
		var at := Vector3((index - 1) * width * 0.34, size.y / 2.0 + (0.0 if index < 2 else 0.38), index * 0.04)
		var turn := Vector3(0, 0, random.randf_range(-0.05, 0.05) if index < 2 else 0.22)
		piece.box(color, size, at, turn, 0.07)
		piece.box(color.darkened(0.4), Vector3(0.06, size.y + 0.02, 0.32), at, turn)
		piece.path(SEAM, PackedVector3Array([at + Vector3(-0.1, size.y / 2.0, 0), at + Vector3(-0.07, size.y / 2.0 + 0.09, 0),
			at + Vector3(0.07, size.y / 2.0 + 0.09, 0), at + Vector3(0.1, size.y / 2.0, 0)]), 0.018, 4)
	piece.commit(root, root.position.y)

