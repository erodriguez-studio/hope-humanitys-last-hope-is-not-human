class_name ParkingEntrance
## The vehicle access of the ruined building before the metro drop: the building's end wall, turned
## across the road toward Hope, with a wide concrete doorway and its roll-up door jammed half open.
## The road runs into it. No collision.

const CONCRETE := Color(0.22, 0.23, 0.33)
const JOINT := Color(0.055, 0.065, 0.115)
const DARK := Color(0.004, 0.005, 0.012)
const DEEP := Color(0.028, 0.034, 0.062)
const STEEL := Color(0.14, 0.17, 0.29)
const SLAT := Color(0.2, 0.24, 0.36)
const RUSTED := Color(0.27, 0.12, 0.08)
const HAZARD := Color(0.72, 0.48, 0.06)
## The wall runs from its far end on the ledge to where it meets the building, as X and Z.
const FAR := Vector2(-2.0, -4.4)
const NEAR := Vector2(0.0, 1.4)
## Surface of the wall, in its own frame.
const FACE := 0.0
const JAMB := 0.3
const DOOR := 3.2
## Height of the wall over the road, out of the view.
const TOP := 14.0
const SLATS := 10


## Local X is 0 on the building and Y on the road; the ledge reaches `width` to the left of it, and
## the doorway is `height` tall.
static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var run := NEAR - FAR
	var wall := Node3D.new()
	wall.position = Vector3((FAR.x + NEAR.x) / 2.0, 0, (FAR.y + NEAR.y) / 2.0)
	wall.rotation.y = -run.angle()
	root.add_child(wall)
	_upper(root, wall, run.length() / 2.0, height)
	# The doorway and all that hangs on it, measured from its right-hand edge.
	var doorway := Node3D.new()
	doorway.position.x = DOOR / 2.0
	wall.add_child(doorway)
	_interior(doorway, DOOR, height)
	_door(doorway, DOOR, height, random)
	_frame(doorway, DOOR, height, random)
	_warning(doorway, DOOR, height)
	var barrier := Node3D.new()
	barrier.position = Vector3(0, 0, 0.55)
	wall.add_child(barrier)
	RoadBarrier.trestle(barrier, 1.6, 0.95, random)
	_ramp_remains(root, width, random)


## The building's own facade over the doorway, and its concrete piers beside it.
static func _upper(root: Node3D, wall: Node3D, half: float, height: float) -> void:
	var outline := PackedVector2Array([Vector2(-half, height), Vector2(-half, TOP), Vector2(half, TOP), Vector2(half, height)])
	var zone := Ceiling.zone_of(ConfigService.stage_00_ceiling, root.position.x)
	Ceiling.panel(wall, outline, Vector3(0, 0, FACE - 0.2), 0.4, height, zone)
	var piece := Sculpt.new(0.9)
	var rest := half - DOOR / 2.0
	for side: float in [-1.0, 1.0]:
		piece.box(CONCRETE.darkened(0.2), Vector3(rest, height + 0.85, 0.4), Vector3(side * (half - rest / 2.0), (height - 0.85) / 2.0, FACE - 0.2))
	piece.commit(wall, root.position.y)


## The dark garage behind the doorway: a pillar and the lane going down into it.
static func _interior(root: Node3D, width: float, height: float) -> void:
	var piece := Sculpt.new(0.0)
	var middle := -width / 2.0
	piece.box(DARK, Vector3(width - JAMB, height + 0.85, 0.02), Vector3(middle, (height - 0.85) / 2.0, FACE - 0.1), Vector3.ZERO, 0.0)
	piece.box(DEEP, Vector3(0.24, height, 0.02), Vector3(middle + 0.45, height / 2.0, FACE - 0.07), Vector3.ZERO, 0.0)
	piece.box(DEEP, Vector3(width - JAMB, 0.1, 0.02), Vector3(middle, 0.95, FACE - 0.08), Vector3.ZERO, 0.0)
	for side: float in [-1.0, 1.0]:
		piece.rod(HAZARD.darkened(0.7), Vector3(middle + side * 0.85, 0.02, FACE - 0.05), Vector3(middle + side * 0.35, 0.8, FACE - 0.05), 0.025)
	piece.commit(root, root.position.y)


## The roll-up door, stopped askew, with slats torn and hanging.
static func _door(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.6)
	piece.rust = 0.28
	var left := -width + JAMB
	var right := -JAMB
	var z := FACE + 0.04
	var step := 0.115
	# The lower edge sags from the left jamb to the right one.
	for index in SLATS:
		var y := height - 0.3 - index * step
		var end := right
		if index >= SLATS - 4:
			end = right - (index - (SLATS - 5)) * 0.42
		var color := SLAT.darkened(random.randf() * 0.22)
		if index == 5:
			# A slat punched out.
			piece.box(color, Vector3(0.55, step - 0.012, 0.05), Vector3(left + 0.275, y, z))
			piece.box(color, Vector3(end - left - 1.15, step - 0.012, 0.05), Vector3((left + 1.15 + end) / 2.0, y, z))
			continue
		piece.box(color, Vector3(end - left, step - 0.012, 0.05), Vector3((left + end) / 2.0, y - (index * 0.004), z),
			Vector3(0, 0, -0.012 * index / SLATS * 4.0))
		piece.box(JOINT, Vector3(end - left, 0.012, 0.01), Vector3((left + end) / 2.0, y - step / 2.0, z + 0.02), Vector3.ZERO, 0.0)
	var foot := height - 0.3 - SLATS * step
	piece.box(HAZARD.darkened(0.25), Vector3(0.62, 0.11, 0.08), Vector3(left + 0.31, foot, z), Vector3(0, 0, -0.07))
	piece.box(STEEL, Vector3(0.6, 0.07, 0.08), Vector3(left + 0.88, foot - 0.14, z), Vector3(0, 0, -0.42))
	piece.box(SLAT.darkened(0.25), Vector3(0.9, 0.1, 0.04), Vector3(right - 0.3, height - 1.45, z + 0.03), Vector3(0, 0, -1.15))
	# The drum it winds on, and the guides it runs in.
	piece.box(STEEL, Vector3(right - left, 0.24, 0.16), Vector3(-width / 2.0, height - 0.12, z + 0.04))
	for x: float in [left + 0.04, right - 0.04]:
		piece.box(STEEL.darkened(0.2), Vector3(0.08, height, 0.12), Vector3(x, height / 2.0, z + 0.04))
	piece.commit(root, root.position.y)


## Poured jambs and lintel edge, flush with the facade above, spalled to the bars.
static func _frame(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.9)
	for x: float in [-width + JAMB / 2.0, -JAMB / 2.0]:
		piece.box(CONCRETE, Vector3(JAMB, height + 0.85, 0.34), Vector3(x, (height - 0.85) / 2.0, FACE + 0.1), Vector3.ZERO, 0.035)
		piece.box(JOINT, Vector3(JAMB, 0.02, 0.01), Vector3(x, 1.25, FACE + 0.275))
		for stripe in 3:
			piece.box(HAZARD.darkened(0.15), Vector3(JAMB - 0.04, 0.1, 0.012), Vector3(x, 0.2 + stripe * 0.22, FACE + 0.278), Vector3(0, 0, 0.5 if x < -1.0 else -0.5), 0.0)
	piece.box(CONCRETE.lightened(0.08), Vector3(width, 0.16, 0.4), Vector3(-width / 2.0, height + 0.06, FACE + 0.12), Vector3.ZERO, 0.035)
	for index in 7:
		var at := Vector3(random.randf_range(-width, 0.0), random.randf_range(0.0, 0.08), FACE + random.randf_range(0.35, 0.6))
		piece.rock(CONCRETE.darkened(random.randf() * 0.35), Vector3(0.2, 0.11, 0.16) * random.randf_range(0.6, 1.3), at, random)
	piece.commit(root, root.position.y)
	for side: float in [-1.0, 1.0]:
		var x := -JAMB / 2.0 if side > 0.0 else -width + JAMB / 2.0
		_lamp(root, Vector3(x, height - 0.45, FACE + 0.36), PropKit.RED, 0.25 if side > 0.0 else 0.75)


## NO ENTRY, bolted flat to the lintel.
static func _warning(root: Node3D, width: float, height: float) -> void:
	var piece := Sculpt.new(0.8)
	var at := Vector3(-width / 2.0, height + 0.48, FACE + 0.08)
	piece.box(STEEL, Vector3(2.1, 0.62, 0.08), at)
	piece.box(HAZARD, Vector3(1.98, 0.5, 0.1), at + Vector3(0, 0, 0.012))
	for corner: Vector2 in [Vector2(-0.92, 0.18), Vector2(0.92, 0.18), Vector2(-0.92, -0.18), Vector2(0.92, -0.18)]:
		piece.disc(JOINT, 0.03, 0.04, at + Vector3(corner.x, corner.y, 0.06), 6)
	piece.commit(root, root.position.y)
	var label := Label3D.new()
	label.text = "NO ENTRY"
	label.font_size = 96
	label.pixel_size = 0.0038
	label.outline_size = 0
	label.modulate = DARK.lightened(0.05)
	label.position = at + Vector3(0, 0, 0.075)
	root.add_child(label)


## The rest of the access ramp: a slab snapped off under the ledge, hanging from a corbel by its bars.
static func _ramp_remains(root: Node3D, width: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.8)
	piece.rust = 0.08
	var stub := PackedVector2Array([Vector2(0.1, -0.75), Vector2(-width * 0.45, -1.3), Vector2(-width * 0.5, -1.55),
		Vector2(-width * 0.4, -1.62), Vector2(-width * 0.44, -1.8), Vector2(0.1, -1.45)])
	piece.slab(CONCRETE.darkened(0.2), stub, 2.6, Vector3(0, 0, -2.8), Vector3.ZERO, 0.04)
	var fallen := PackedVector2Array([Vector2(0.75, 0.2), Vector2(-0.6, 0.2), Vector2(-0.75, 0.02), Vector2(-0.62, -0.18), Vector2(0.68, -0.18), Vector2(0.62, 0.0)])
	piece.slab(CONCRETE.darkened(0.3), fallen, 2.2, Vector3(-width * 0.7, -2.55, -2.9), Vector3(0, 0, 0.62), 0.04)
	piece.slab(CONCRETE.darkened(0.1), PackedVector2Array([Vector2(0.1, -1.4), Vector2(-0.55, -1.55), Vector2(0.1, -2.4)]), 2.0, Vector3(0, 0, -2.8))
	for bar in 7:
		var z := random.randf_range(-3.9, -1.7)
		var from := Vector3(-width * 0.45, -random.randf_range(1.35, 1.7), z)
		piece.path(RUSTED, PackedVector3Array([from, from + Vector3(-random.randf_range(0.15, 0.3), -0.18, 0),
			from + Vector3(-random.randf_range(0.2, 0.45), -random.randf_range(0.4, 0.75), 0)]), 0.022, 4)
	piece.commit(root)


static func _lamp(root: Node3D, at: Vector3, color: Color, phase: float) -> void:
	var lamp := WarningLamp.new()
	lamp.position = at
	lamp.color = color
	lamp.phase = phase
	root.add_child(lamp)
