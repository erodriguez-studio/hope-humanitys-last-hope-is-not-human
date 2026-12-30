class_name Warehouse
## The abandoned warehouse Hope comes out of, behind the road and facing the camera: corrugated sheet
## on a steel frame and a concrete plinth, with a roll-up door in the middle, flush with the facade. The
## road carries on past the start of Stage 00, where the unseen solid block stops Hope. A story place:
## more of it is to come.

const SHEET := Color(0.12, 0.125, 0.2)
const RIDGE := Color(0.135, 0.145, 0.23)
const STEEL := Color(0.15, 0.175, 0.29)
const DARK := Color(0.014, 0.018, 0.045)
const CONCRETE := Color(0.155, 0.16, 0.23)
const RUSTED := Color(0.27, 0.12, 0.08)
const WOOD := Color(0.24, 0.16, 0.11)
const GLASS := Color(0.09, 0.15, 0.3)
const HAZARD := Color(0.72, 0.48, 0.06)
const INSIDE := Color(0.06, 0.04, 0.035)
const WARM := Color(1.0, 0.72, 0.36)
## World Z of the facade, and of the ground's far end behind it.
const FACE := -3.7
const BACK := Floor.BACK - 0.05 - FACE
## Half the width of the facade and of its doorway.
const HALF := 6.0
const DOORWAY := 1.2
const DOOR_TOP := 2.7
## What is left of the door's height once it is rolled up.
const OPEN := 0.08
## Thickness of the ground at the start, carried on under the broken wall.
const GROUND := 4.0
## Height of the eaves above the floor; the roof peaks a little higher.
const EAVES := 4.4
const PEAK := 5.5
const SLATS := 18


## `block` is the solid that closes the start, `door_x` the middle of the doorway and `floor_y` the
## road's height. Returns the door, shut; see `open`.
static func build(parent: Node3D, block: Rect2, door_x: float, floor_y: float) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(door_x, floor_y, FACE)
	parent.add_child(root)
	var random := RandomNumberGenerator.new()
	random.seed = hash(block)
	# The block it closes the start with has no floor of its own.
	Floor.build(parent, Rect2(block.position.x, floor_y, block.size.x, GROUND), Floor.zone_of(ConfigService.stage_00_floor, block.position.x))
	_inside(root)
	_walls(root, random)
	_frame(root)
	_windows(root, random)
	_gable_and_roof(root, random)
	_story(root)
	_doorway(root)
	return _door(root, random)


## Rolls the door up: 0 is shut, 1 open.
static func open(door: Node3D, amount: float) -> void:
	door.scale.y = lerpf(1.0, OPEN, clampf(amount, 0.0, 1.0))


## Corrugated sheet, patched and rusted, over a plinth, leaving the doorway clear.
static func _walls(root: Node3D, random: RandomNumberGenerator) -> void:
	var sheet := Sculpt.new(0.0)
	var side_width := HALF - DOORWAY
	for side: float in [-1.0, 1.0]:
		sheet.box(SHEET, Vector3(side_width, EAVES, 0.06), Vector3(side * (DOORWAY + side_width / 2.0), EAVES / 2.0, 0))
		sheet.box(SHEET, Vector3(0.06, EAVES, -BACK), Vector3(side * HALF, EAVES / 2.0, BACK / 2.0))
	sheet.box(SHEET, Vector3(DOORWAY * 2.0, EAVES - DOOR_TOP, 0.06), Vector3(0, (EAVES + DOOR_TOP) / 2.0, 0))
	var x := -HALF + 0.12
	while x < HALF:
		var foot := DOOR_TOP if absf(x) < DOORWAY else 0.0
		sheet.box(RIDGE, Vector3(0.095, EAVES - foot, 0.05), Vector3(x, (EAVES + foot) / 2.0, 0.045), Vector3.ZERO, 0.03)
		x += 0.23
	# Sheets replaced over the years, a shade off.
	for patch in 4:
		var size := Vector3(random.randf_range(0.7, 1.3), random.randf_range(0.5, 1.2), 0.03)
		var at := Vector3((-1.0 if patch % 2 == 0 else 1.0) * random.randf_range(2.2, 5.0), random.randf_range(0.9, 2.0), 0.085)
		sheet.box(STEEL.darkened(0.25), size, at, Vector3(0, 0, random.randf_range(-0.04, 0.04)))
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			sheet.disc(DARK, 0.028, 0.02, at + Vector3(corner.x * (size.x / 2.0 - 0.08), corner.y * (size.y / 2.0 - 0.08), 0.025), 6)
	for side: float in [-1.0, 1.0]:
		var middle := side * (DOORWAY + side_width / 2.0)
		sheet.box(CONCRETE, Vector3(side_width, 0.46, 0.24), Vector3(middle, 0.2, 0.07))
		sheet.box(CONCRETE.lightened(0.12), Vector3(side_width + 0.04, 0.07, 0.3), Vector3(middle, 0.45, 0.09))
	sheet.commit(root, root.position.y)


## The steel columns, rails and drainpipe that hold it together.
static func _frame(root: Node3D) -> void:
	var frame := Sculpt.new(0.7)
	for x: float in [-HALF + 0.15, -3.4, 3.4, HALF - 0.15]:
		frame.box(STEEL.darkened(0.2), Vector3(0.28, EAVES, 0.1), Vector3(x, EAVES / 2.0, 0.1))
		frame.box(STEEL, Vector3(0.09, EAVES, 0.09), Vector3(x, EAVES / 2.0, 0.17))
		frame.box(STEEL, Vector3(0.44, 0.1, 0.2), Vector3(x, 0.53, 0.14))
		var y := 0.85
		while y < EAVES - 0.2:
			for bolt: float in [-0.09, 0.09]:
				frame.disc(STEEL.lightened(0.25), 0.022, 0.03, Vector3(x + bolt, y, 0.165), 6)
			y += 0.62
	var side_width := HALF - DOORWAY - 0.3
	for side: float in [-1.0, 1.0]:
		frame.box(STEEL, Vector3(side_width, 0.11, 0.07), Vector3(side * (HALF - side_width / 2.0), 1.62, 0.115))
	frame.box(STEEL, Vector3(HALF * 2.0, 0.11, 0.07), Vector3(0, EAVES - 0.1, 0.115))
	# Drainpipe down the right corner, with its elbow over the plinth.
	var pipe := HALF - 0.45
	frame.path(RUSTED.lightened(0.1), PackedVector3Array([Vector3(HALF - 0.1, EAVES + 0.14, 0.22), Vector3(pipe, EAVES - 0.2, 0.26),
		Vector3(pipe, 0.62, 0.26), Vector3(pipe - 0.16, 0.42, 0.34)]), 0.06, 8)
	for y: float in [1.0, 2.4, 3.8]:
		frame.box(DARK, Vector3(0.2, 0.06, 0.16), Vector3(pipe, y, 0.22))
	frame.commit(root, root.position.y)


## A high row of steel windows: some boarded, some broken.
static func _windows(root: Node3D, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.6)
	var index := 0
	for x: float in [-4.6, -2.45, 2.45, 4.6]:
		var at := Vector3(x, 3.42, 0.1)
		piece.box(DARK, Vector3(0.94, 0.72, 0.03), at)
		for side: float in [-0.5, 0.5]:
			piece.box(STEEL, Vector3(0.08, 0.84, 0.1), at + Vector3(side, 0, 0.04))
		piece.box(STEEL, Vector3(1.1, 0.08, 0.1), at + Vector3(0, 0.4, 0.04))
		piece.box(STEEL.lightened(0.12), Vector3(1.18, 0.09, 0.17), at + Vector3(0, -0.41, 0.07))
		if index % 2 == 0:
			for board in 2:
				var slant := random.randf_range(-0.28, 0.28)
				var lift := 0.17 - board * 0.34
				piece.box(WOOD.darkened(board * 0.18), Vector3(1.2, 0.14, 0.05), at + Vector3(0, lift, 0.11), Vector3(0, 0, slant))
				for end: float in [-0.48, 0.48]:
					piece.disc(DARK, 0.022, 0.02, at + Vector3(end * cos(slant), lift + end * sin(slant), 0.145), 6)
		else:
			piece.box(STEEL.darkened(0.3), Vector3(0.04, 0.72, 0.04), at + Vector3(0, 0, 0.03))
			piece.box(STEEL.darkened(0.3), Vector3(0.94, 0.04, 0.04), at + Vector3(0, 0, 0.03))
			# What is left of the glass, still in the frame.
			for shard in 5:
				var from := Vector2(-0.45 if shard % 2 == 0 else 0.0, -0.35 if shard < 3 else 0.35)
				var tall := random.randf_range(0.14, 0.34) * (1.0 if shard < 3 else -1.0)
				var wide := random.randf_range(0.16, 0.44)
				piece.slab(GLASS, PackedVector2Array([from, from + Vector2(wide, 0), from + Vector2(wide * random.randf_range(0.1, 0.6), tall)]), 0.012, at + Vector3(0, 0, 0.028), Vector3.ZERO, 0.002)
		index += 1
	piece.commit(root, root.position.y)


## The gable over the facade with its louvre, under two roof sheets.
static func _gable_and_roof(root: Node3D, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.7)
	var rise := PEAK - EAVES
	piece.slab(SHEET, PackedVector2Array([Vector2(-HALF, EAVES), Vector2(HALF, EAVES), Vector2(0, PEAK)]), 0.06, Vector3.ZERO, Vector3.ZERO, 0.0)
	var x := -HALF + 0.12
	while x < HALF:
		var tall := rise * (1.0 - absf(x) / HALF)
		if tall > 0.08:
			piece.box(RIDGE, Vector3(0.095, tall - 0.05, 0.05), Vector3(x, EAVES + tall / 2.0 - 0.02, 0.045), Vector3.ZERO, 0.03)
		x += 0.23
	var vent := Vector3(0, EAVES + rise * 0.42, 0.1)
	piece.disc(STEEL, 0.36, 0.08, vent, 18)
	piece.disc(DARK, 0.29, 0.1, vent, 18)
	for slat in 4:
		piece.box(STEEL, Vector3(0.5, 0.045, 0.03), vent + Vector3(0, -0.18 + slat * 0.12, 0.06), Vector3(0.3, 0, 0))
	var slope := atan(rise / HALF)
	var long := HALF / cos(slope) + 0.3
	for side: float in [-1.0, 1.0]:
		var mid := Vector3(side * HALF / 2.0, (EAVES + PEAK) / 2.0 + 0.1, BACK / 2.0)
		var turn := Vector3(0, 0, -side * slope)
		piece.box(STEEL.darkened(0.15), Vector3(long, 0.12, -BACK + 0.4), mid, turn)
		piece.box(STEEL.lightened(0.08), Vector3(long + 0.04, 0.09, 0.14), mid + Vector3(0, 0.03, -BACK / 2.0 + 0.22), turn)
		# Sheet ends along the eaves, one of them bent down.
		var basis := Basis.from_euler(turn)
		var at := -long / 2.0 + 0.2
		var count := 0
		while at < long / 2.0 - 0.1:
			var sag := 0.55 if count == 5 and side < 0.0 else 0.0
			piece.box(RIDGE, Vector3(0.14, 0.05, 0.2), mid + basis * Vector3(at, 0.085, -BACK / 2.0 + 0.2), turn + Vector3(sag, 0, 0))
			at += 0.34
			count += 1
	for bar in 3:
		var from := Vector3(random.randf_range(2.0, 3.4), EAVES + 0.34, 0.2)
		piece.path(RUSTED, PackedVector3Array([from, from + Vector3(random.randf_range(-0.2, 0.2), -0.34, 0.04), from + Vector3(random.randf_range(-0.3, 0.3), -0.55, 0.05)]), 0.018, 4)
	piece.commit(root, root.position.y)


## The name plate over the door and a warning somebody painted.
static func _story(root: Node3D) -> void:
	var piece := Sculpt.new(0.8)
	var at := Vector3(0, 3.62, 0.2)
	piece.box(STEEL, Vector3(2.96, 0.74, 0.05), at, Vector3(0, 0, -0.025))
	piece.box(DARK, Vector3(2.82, 0.6, 0.06), at + Vector3(0, 0, 0.012), Vector3(0, 0, -0.025))
	for corner: Vector2 in [Vector2(-1.36, -0.26), Vector2(1.36, -0.26), Vector2(-1.36, 0.26)]:
		piece.disc(STEEL.lightened(0.3), 0.035, 0.04, at + Vector3(corner.x, corner.y - corner.x * 0.025, 0.05), 8)
	piece.commit(root, root.position.y)

	var name_label := _label(root, "WAREHOUSE 07", at + Vector3(0, 0.02, 0.06), 86, Color(0.76, 0.5, 0.07))
	name_label.rotation.z = -0.025
	var warning := _label(root, "UNPLUG THEM ALL", Vector3(-3.4, 1.14, 0.24), 62, Color(0.55, 0.13, 0.11))
	warning.rotation.z = 0.05


## The room behind the door, with a light still on.
static func _inside(root: Node3D) -> void:
	var piece := Sculpt.new(0.0)
	var back := BACK + 0.06
	piece.box(INSIDE, Vector3(DOORWAY * 2.0 + 0.2, DOOR_TOP, 0.04), Vector3(0, DOOR_TOP / 2.0, back))
	for shelf in 3:
		piece.box(DARK, Vector3(DOORWAY * 2.0, 0.06, 0.05), Vector3(0, 0.55 + shelf * 0.62, back + 0.03))
	for crate: Vector3 in [Vector3(-0.8, 0.82, 0.42), Vector3(0.7, 0.82, 0.34), Vector3(0.85, 1.42, 0.3), Vector3(-0.3, 2.03, 0.34)]:
		piece.box(DARK, Vector3(crate.z, crate.z, 0.05), Vector3(crate.x, crate.y, back + 0.05))
	piece.commit(root, root.position.y)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 2.3, 0.6)
	light.light_color = WARM
	light.light_energy = 1.6
	light.omni_range = 4.5
	root.add_child(light)


## Guides, hazard paint, the drum the door winds on and the lamp over it.
static func _doorway(root: Node3D) -> void:
	var piece := Sculpt.new(0.7)
	for side: float in [-1.0, 1.0]:
		var x := side * (DOORWAY + 0.11)
		piece.box(STEEL, Vector3(0.22, DOOR_TOP, 0.24), Vector3(x, DOOR_TOP / 2.0, 0.14))
		piece.box(HAZARD, Vector3(0.24, 0.9, 0.26), Vector3(x, 0.45, 0.14))
		for stripe in 3:
			piece.box(DARK, Vector3(0.25, 0.12, 0.27), Vector3(x, 0.2 + stripe * 0.27, 0.14))
	piece.box(STEEL.darkened(0.25), Vector3(DOORWAY * 2.0 + 0.7, 0.34, 0.36), Vector3(0, DOOR_TOP + 0.17, 0.16))
	piece.box(STEEL, Vector3(0.34, 0.14, 0.16), Vector3(0, DOOR_TOP + 0.44, 0.24))
	piece.glow(WARM, Vector3(0.24, 0.09, 0.06), Vector3(0, DOOR_TOP + 0.43, 0.34))
	piece.commit(root, root.position.y)


## The roll-up door, hung from its own node so it can be rolled up.
static func _door(root: Node3D, random: RandomNumberGenerator) -> Node3D:
	var door := Node3D.new()
	# Out at the face of its guides, so it does not look set back into the wall.
	door.position = Vector3(0, DOOR_TOP, 0.23)
	root.add_child(door)
	var piece := Sculpt.new(0.6)
	var step := DOOR_TOP / SLATS
	for index in SLATS:
		piece.box(STEEL.darkened(random.randf() * 0.2), Vector3(DOORWAY * 2.0, step - 0.012, 0.05), Vector3(0, -step * (index + 0.5), 0))
	piece.box(HAZARD.darkened(0.25), Vector3(DOORWAY * 2.0, 0.11, 0.08), Vector3(0, -DOOR_TOP + 0.06, 0))
	piece.commit(door, root.position.y)
	return door


static func _label(root: Node3D, text: String, at: Vector3, size: int, color: Color) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.004
	label.outline_size = 0
	label.modulate = color
	label.position = at
	root.add_child(label)
	return label
