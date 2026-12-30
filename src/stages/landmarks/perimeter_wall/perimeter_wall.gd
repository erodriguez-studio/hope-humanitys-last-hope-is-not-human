class_name PerimeterWall
## The security wall of the communications station, standing over the solid block that closes the end
## of Stage 00, with a shut blast gate beside it that faces the camera. No collision.

const SHEET := Color(0.1, 0.12, 0.21)
const PANEL := Color(0.14, 0.17, 0.29)
const STEEL := Color(0.17, 0.22, 0.36)
const CONCRETE := Color(0.17, 0.18, 0.27)
const DARK := Color(0.02, 0.025, 0.05)
const HAZARD := Color(0.66, 0.45, 0.06)
const SIGN_RED := Color(0.4, 0.06, 0.08)
const LIGHT := Color(0.5, 0.88, 0.72)
const PRINT := Color(0.86, 0.88, 0.94)
const FRONT := 1.52
const BACK := Floor.BACK - 0.05
const TOP := 12.0
## The gate, standing against the wall behind the route.
const GATE_WIDTH := 4.4
const GATE_HEIGHT := 4.5
const GATE_FRONT := -1.56


## `block` is left edge, top edge, width, height; the gate is left of it, on `floor_y`.
static func build(parent: Node3D, block: Rect2, floor_y: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(block.position.x, floor_y, 0)
	parent.add_child(root)
	var random := RandomNumberGenerator.new()
	random.seed = hash(block)
	var width := block.size.x
	var piece := Sculpt.new(0.8)
	piece.rust = 0.08
	piece.box(SHEET, Vector3(width, TOP * 2.0, FRONT - BACK), Vector3(width / 2.0, 0, (FRONT + BACK) / 2.0), Vector3.ZERO, 0.01)
	_side(piece, random)
	_front(piece, width, random)
	piece.commit(root, floor_y)
	_gate(root, floor_y)


## The face that looks at Hope: buttresses, plating and cable runs, with lit slits.
static func _side(piece: Sculpt, random: RandomNumberGenerator) -> void:
	var y := 0.0
	while y < TOP:
		var z := BACK + 0.55
		while z < FRONT - 0.3:
			piece.box(PANEL.darkened(random.randf() * 0.3), Vector3(0.05, 1.45, 0.92), Vector3(-0.03, y + 0.78, z))
			z += 1.0
		piece.box(STEEL, Vector3(0.14, 0.12, FRONT - BACK), Vector3(-0.07, y + 1.55, (FRONT + BACK) / 2.0))
		y += 1.6
	for z: float in [-0.2, 1.1]:
		piece.box(CONCRETE, Vector3(0.3, TOP, 0.34), Vector3(-0.15, TOP / 2.0, z))
		for level in 4:
			piece.glow(LIGHT, Vector3(0.03, 0.8, 0.1), Vector3(-0.31, 1.3 + level * 2.2, z), Vector3.ZERO, 0.8)


## The strip of the wall seen from the front: plates of several kinds, pipes, a guide light and a
## battered concrete foot.
static func _front(piece: Sculpt, width: float, random: RandomNumberGenerator) -> void:
	var z := FRONT + 0.02
	var x := 0.62
	var column := 0
	while x < width - 0.5:
		var y := -10.4
		var row := column
		while y < TOP:
			var tall := 1.5 if row % 3 != 2 else 0.72
			var at := Vector3(x + 0.65, y + tall / 2.0, z)
			piece.box(PANEL.darkened(random.randf() * 0.35), Vector3(1.3, tall, 0.05), at)
			if row % 4 == 1:
				# A louvred vent.
				piece.box(DARK, Vector3(0.9, 0.8, 0.04), at + Vector3(0, 0, 0.02))
				for slat in 5:
					piece.box(STEEL, Vector3(0.9, 0.06, 0.07), at + Vector3(0, -0.3 + slat * 0.15, 0.03))
			elif row % 4 == 3:
				# A service hatch.
				piece.box(STEEL.darkened(0.15), Vector3(0.72, tall * 0.7, 0.06), at + Vector3(0, 0, 0.02))
				piece.disc(STEEL.lightened(0.3), 0.06, 0.08, at + Vector3(0.22, 0, 0.04), 8)
			for corner: Vector2 in [Vector2(-0.53, -1.0), Vector2(0.53, -1.0), Vector2(-0.53, 1.0), Vector2(0.53, 1.0)]:
				piece.disc(STEEL.lightened(0.25), 0.04, 0.05, at + Vector3(corner.x, corner.y * (tall / 2.0 - 0.13), 0.02), 8)
			y += tall + 0.1
			row += 1
		x += 1.4
		column += 1
	for offset: float in [2.1, 2.32]:
		piece.rod(STEEL.darkened(0.2), Vector3(offset, -10.0, z + 0.14), Vector3(offset, TOP, z + 0.14), 0.07, 8)
		var y := -8.0
		while y < TOP:
			piece.box(CONCRETE, Vector3(0.22, 0.12, 0.2), Vector3(offset, y, z + 0.08))
			y += 2.3
	piece.box(CONCRETE, Vector3(0.56, TOP * 2.0, 0.14), Vector3(0.28, 0, z + 0.02))
	var level := 0.6
	while level < TOP:
		piece.glow(LIGHT, Vector3(0.12, 0.8, 0.03), Vector3(0.28, level + 0.4, z + 0.1), Vector3.ZERO, 0.8)
		level += 1.5
	# The foot the wall stands on, its top slanted back into the plating.
	piece.box(CONCRETE, Vector3(width, 0.42, 0.22), Vector3(width / 2.0, 0.19, z + 0.07), Vector3.ZERO, 0.07)
	piece.box(HAZARD, Vector3(width, 0.16, 0.04), Vector3(width / 2.0, 0.29, z + 0.19))
	var stripe := 0.3
	while stripe < width:
		piece.box(DARK, Vector3(0.1, 0.19, 0.03), Vector3(stripe, 0.29, z + 0.21), Vector3(0, 0, -0.6), 0.004)
		stripe += 0.4


## Two shut leaves in a heavy frame under a red name plate, with a lock and warning lamps.
static func _gate(root: Node3D, floor_y: float) -> void:
	var piece := Sculpt.new(0.9)
	piece.rust = 0.14
	var middle := -GATE_WIDTH / 2.0
	var deep := 0.9
	var back := GATE_FRONT - deep / 2.0
	for x: float in [-GATE_WIDTH + 0.32, -0.32]:
		piece.box(CONCRETE, Vector3(0.64, GATE_HEIGHT, deep), Vector3(x, GATE_HEIGHT / 2.0, back))
		piece.box(CONCRETE.lightened(0.1), Vector3(0.82, 0.34, deep + 0.14), Vector3(x, 0.17, back + 0.07))
		piece.box(HAZARD, Vector3(0.5, 0.66, 0.04), Vector3(x, 0.85, GATE_FRONT + 0.02))
		for stripe in 2:
			piece.box(DARK, Vector3(0.12, 0.74, 0.02), Vector3(x - 0.13 + stripe * 0.26, 0.85, GATE_FRONT + 0.045), Vector3(0, 0, -0.55), 0.004)
		for bolt in 5:
			piece.disc(STEEL.lightened(0.25), 0.045, 0.05, Vector3(x, 1.55 + bolt * 0.55, GATE_FRONT + 0.02), 8)
		# The bracket and hood of the lamp.
		piece.box(STEEL, Vector3(0.34, 0.1, 0.34), Vector3(x, GATE_HEIGHT - 0.12, GATE_FRONT + 0.16))
		piece.box(DARK, Vector3(0.26, 0.34, 0.06), Vector3(x, GATE_HEIGHT - 0.32, GATE_FRONT + 0.03))
	var leaf := (GATE_WIDTH - 1.28) / 2.0
	for side: float in [-1.0, 1.0]:
		var x := middle + side * leaf / 2.0
		var face := GATE_FRONT - 0.3
		piece.box(PANEL.lightened(0.06), Vector3(leaf - 0.04, GATE_HEIGHT - 0.1, 0.14), Vector3(x, GATE_HEIGHT / 2.0, face))
		for bar in 4:
			piece.box(STEEL, Vector3(leaf - 0.14, 0.15, 0.1), Vector3(x, 0.72 + bar * 1.0, face + 0.11))
		piece.rod(STEEL.darkened(0.2), Vector3(x - side * leaf * 0.38, 0.8, face + 0.1), Vector3(x + side * leaf * 0.38, 1.66, face + 0.1), 0.055)
		piece.rod(STEEL.darkened(0.2), Vector3(x - side * leaf * 0.38, 2.8, face + 0.1), Vector3(x + side * leaf * 0.38, 3.66, face + 0.1), 0.055)
	piece.box(DARK, Vector3(0.07, GATE_HEIGHT - 0.1, 0.18), Vector3(middle, GATE_HEIGHT / 2.0, GATE_FRONT - 0.28))
	var lock := Vector3(middle, 2.22, GATE_FRONT - 0.08)
	piece.disc(STEEL.lightened(0.15), 0.42, 0.16, lock, 18)
	piece.disc(DARK, 0.3, 0.18, lock, 18)
	for spoke in 3:
		piece.box(STEEL.lightened(0.2), Vector3(0.66, 0.08, 0.06), lock + Vector3(0, 0, 0.09), Vector3(0, 0, spoke * PI / 3.0))
	piece.glow(PropKit.RED, Vector3(0.14, 0.14, 0.04), lock + Vector3(0, 0, 0.13), Vector3.ZERO, 0.9)
	# The lintel, its roof and the plate on it.
	var y := GATE_HEIGHT + 0.52
	piece.box(CONCRETE, Vector3(GATE_WIDTH, 1.04, deep + 0.06), Vector3(middle, y, back + 0.03))
	piece.box(STEEL, Vector3(GATE_WIDTH + 0.2, 0.18, deep + 0.28), Vector3(middle, y + 0.6, back + 0.12))
	piece.box(DARK, Vector3(3.06, 0.72, 0.06), Vector3(middle, y, GATE_FRONT + 0.05))
	piece.box(SIGN_RED, Vector3(2.92, 0.6, 0.08), Vector3(middle, y, GATE_FRONT + 0.06))
	for x: float in [-1.36, 1.36]:
		piece.disc(STEEL.lightened(0.3), 0.04, 0.05, Vector3(middle + x, y, GATE_FRONT + 0.11), 8)
	# Cables up from the lintel into the wall.
	for index in 2:
		var from := Vector3(-0.7 - index * 0.2, y + 0.68, back)
		piece.path(DARK, PackedVector3Array([from, from + Vector3(0.1, 0.8 + index * 0.3, 0), Vector3(0.1, y + 1.6 + index * 0.4, back)]), 0.04)
	piece.commit(root, floor_y)

	var label := Label3D.new()
	label.text = "RESTRICTED"
	label.font_size = 96
	label.pixel_size = 0.0042
	label.outline_size = 0
	label.modulate = PRINT
	label.position = Vector3(middle, y, GATE_FRONT + 0.11)
	root.add_child(label)
	var phase := 0.0
	for x: float in [-GATE_WIDTH + 0.32, -0.32]:
		_lamp(root, Vector3(x, GATE_HEIGHT - 0.32, GATE_FRONT + 0.16), PropKit.RED, phase)
		phase += 0.5
	_lamp(root, Vector3(middle, y + 0.82, back + 0.3), PropKit.AMBER, 0.25)


static func _lamp(root: Node3D, at: Vector3, color: Color, phase: float) -> void:
	var lamp := WarningLamp.new()
	lamp.position = at
	lamp.color = color
	lamp.phase = phase
	root.add_child(lamp)
