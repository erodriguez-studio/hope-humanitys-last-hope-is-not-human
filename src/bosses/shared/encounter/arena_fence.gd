class_name ArenaFence
## The tall fence that closes the back of the boss's arena: pointed bars between braced pylons, with
## coiled wire on top and hooded lamps. No collision.

const Z := -1.95
## Where the middle rails and the lamps are.
const RAIL_HEIGHT := 4.4
const HEIGHT := 8.6
const POST_GAP := 3.0

const BAR := Color(0.16, 0.2, 0.34)
const RAIL := Color(0.13, 0.16, 0.29)
const PYLON := Color(0.17, 0.18, 0.28)
const WIRE := Color(0.3, 0.34, 0.46)
const DARK := Color(0.04, 0.05, 0.1)
const PRINT := Color(0.86, 0.9, 0.96)
## The name plate: its middle, measured from the start of the fence and from the floor.
const PLATE := Vector2(4.5, 5.2)
const PLATE_SIZE := Vector2(2.5, 0.9)


## Runs from X `from` to `to`, standing on `floor_y`.
static func build(parent: Node3D, from: float, to: float, floor_y: float) -> void:
	var root := Node3D.new()
	root.position = Vector3(from, floor_y, Z)
	parent.add_child(root)
	var width := to - from
	var random := RandomNumberGenerator.new()
	random.seed = hash(from)
	var piece := Sculpt.new(0.6)
	piece.rust = 0.16
	# Open bars all the way up, so the station behind shows through.
	var x := 0.45
	var index := 0
	while x < width:
		var tip := Vector3(x, HEIGHT + 0.1, 0)
		if index == 11:
			# One was cut and bent aside.
			piece.path(BAR, PackedVector3Array([Vector3(x, 0.0, 0), Vector3(x, 1.2, 0), Vector3(x + 0.26, 1.9, 0.14)]), 0.04)
			piece.path(BAR, PackedVector3Array([Vector3(x - 0.08, 2.9, 0.1), Vector3(x, 3.5, 0), tip]), 0.04)
		else:
			piece.rod(BAR, Vector3(x, 0.0, 0), tip, 0.04)
		piece.cylinder(WIRE, 0.085, 0.3, tip + Vector3(0, 0.13, 0), Vector3.ZERO, 4, 0.02)
		x += 0.46
		index += 1
	for y: float in [0.34, RAIL_HEIGHT, RAIL_HEIGHT + 1.6, HEIGHT - 0.35]:
		piece.box(RAIL, Vector3(width, 0.18, 0.14), Vector3(width / 2.0, y, 0.05))
	# Coiled wire along the top, as one spiral.
	var coil := PackedVector3Array()
	for step in int(width / 0.075):
		var angle := step * 0.9
		coil.append(Vector3(step * 0.075 + sin(angle) * 0.12, HEIGHT + 0.6 + sin(angle) * 0.3, 0.02 + cos(angle) * 0.26))
	piece.path(WIRE, coil, 0.016, 3)
	for post in int(width / POST_GAP) + 1:
		_pylon(piece, post * POST_GAP, random)
	piece.commit(root, floor_y)
	_plate(root, ConfigService.stage_00_posters["arena_fence_01"], floor_y)
	for post in int(width / POST_GAP) + 1:
		# Clear of the two gates that stand at the ends of the arena.
		if post % 2 == 0 and post > 0 and post * POST_GAP < width - 5.0:
			var lamp := WarningLamp.new()
			lamp.position = Vector3(post * POST_GAP, RAIL_HEIGHT - 0.55, 0.42)
			lamp.color = PropKit.RED
			lamp.phase = 0.0 if post % 4 == 0 else 0.5
			root.add_child(lamp)
			_hood(root, lamp.position, floor_y)


## The station's name, bolted to the bars above the fighting.
static func _plate(root: Node3D, poster: PosterDefinition, floor_y: float) -> void:
	var at := Vector3(PLATE.x, PLATE.y, 0.18)
	var piece := Sculpt.new(0.7)
	piece.rust = 0.2
	piece.box(PYLON.lightened(0.25), Vector3(PLATE_SIZE.x, PLATE_SIZE.y, 0.06), at)
	piece.box(poster.paper, Vector3(PLATE_SIZE.x - 0.12, PLATE_SIZE.y - 0.12, 0.08), at)
	piece.box(PRINT.darkened(0.45), Vector3(PLATE_SIZE.x - 0.5, 0.025, 0.01), at + Vector3(0, -0.08, 0.045))
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			piece.disc(WIRE, 0.035, 0.04, at + Vector3(x * (PLATE_SIZE.x / 2.0 - 0.12), y * (PLATE_SIZE.y / 2.0 - 0.12), 0.05), 8)
	piece.commit(root, floor_y)
	_print(root, poster.headline, 96, 0.0033, at + Vector3(0, 0.12, 0.05))
	_print(root, poster.line, 72, 0.0022, at + Vector3(0, -0.24, 0.05))


static func _print(root: Node3D, text: String, size: int, pixel: float, at: Vector3) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = pixel
	label.outline_size = 0
	label.modulate = PRINT
	label.position = at
	root.add_child(label)


## A steel column on a bolted foot, braced to the rails.
static func _pylon(piece: Sculpt, x: float, random: RandomNumberGenerator) -> void:
	var tall := HEIGHT + 0.45
	piece.box(PYLON.darkened(random.randf() * 0.15), Vector3(0.14, tall, 0.34), Vector3(x, tall / 2.0, 0.1))
	for side: float in [-1.0, 1.0]:
		piece.box(PYLON, Vector3(0.08, tall, 0.14), Vector3(x + side * 0.15, tall / 2.0, 0.24))
		piece.rod(RAIL, Vector3(x + side * 0.75, 0.34, 0.1), Vector3(x + side * 0.15, 1.5, 0.2), 0.045)
	var level := 0.9
	while level < tall - 0.3:
		piece.box(PYLON, Vector3(0.34, 0.07, 0.1), Vector3(x, level, 0.22))
		level += 1.15
	piece.box(PYLON.lightened(0.1), Vector3(0.66, 0.24, 0.56), Vector3(x, 0.12, 0.14))
	for side: float in [-0.22, 0.22]:
		piece.disc(WIRE, 0.045, 0.05, Vector3(x + side, 0.12, 0.43), 8)
	piece.box(PYLON.lightened(0.1), Vector3(0.5, 0.18, 0.42), Vector3(x, tall + 0.08, 0.12))


static func _hood(root: Node3D, at: Vector3, floor_y: float) -> void:
	var piece := Sculpt.new(0.6)
	piece.box(DARK, Vector3(0.3, 0.34, 0.08), at + Vector3(0, 0, -0.13))
	piece.box(PYLON, Vector3(0.36, 0.09, 0.3), at + Vector3(0, 0.17, 0))
	piece.box(PYLON, Vector3(0.26, 0.06, 0.2), at + Vector3(0, -0.15, -0.04))
	for side: float in [-0.135, 0.135]:
		piece.box(PYLON, Vector3(0.035, 0.3, 0.16), at + Vector3(side, 0, -0.04))
	piece.commit(root, floor_y)
