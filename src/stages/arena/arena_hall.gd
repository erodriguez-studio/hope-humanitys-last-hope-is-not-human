class_name ArenaHall
## The room the boss is fought in at the end of stages 01 to 11: the gate set in its bulkhead, a back
## wall whose openings show the outside, the roof, and the far wall, with its sealed door if it has one. No collision
## of its own, and nothing stands in front of the play plane.

const ArenaPanorama := preload("view/arena_panorama.gd")
const ArenaDecor := preload("decor/arena_decor.gd")
const WALL_Z := InteriorShell.WALL_Z
const FRONT := 1.5
## How far left of the gate the outside of the building reaches.
const FACADE := 6.0
const BAYS := 4
## Where the lamps hang, as shares of the room.
const LAMPS: Array[float] = [0.2, 0.5, 0.8]
## Foot of the openings, and the wall left between their head and the roof.
const SILL := 1.25
const HEAD_GAP := 1.0
## How far the walls reach under the floor, and over the roof, out of the view.
const DEPTH := 12.0
const OVER := 8.0
## Where the bulkhead closes over the gate's header.
const LINTEL := 5.2


## The gate stands at `door` (X and the floor under it) and the room runs `width` to its right. Returns the door
## of the far wall, null if it is solid.
static func build(parent: Node3D, definition: ArenaDefinition, zone: DressingZone, door: Vector2, width: float) -> ArenaDoor:
	var root := Node3D.new()
	root.name = "ArenaHall"
	parent.add_child(root)
	var random := RandomNumberGenerator.new()
	random.seed = hash(zone.title)
	var skin := InteriorShell.material(zone, definition.wall)
	var height := definition.height
	var top := door.y + height
	var kit_root := Node3D.new()
	kit_root.position = Vector3(door.x, door.y, 0)
	root.add_child(kit_root)
	var kit := DressKit.new(kit_root, random, zone, 0.7)

	_facade(root, kit, skin, zone, door, height)
	_back_wall(root, kit, skin, definition, door, width, random)
	_bulkhead(kit, zone, height)
	var sealed := _far_wall(kit, zone, width, height, definition.far_wall == "door")
	Ceiling.slab(root, door.x + 0.55, door.x + width + 3.0, top, OVER, zone.base.darkened(0.15), zone.light)
	for index in LAMPS.size():
		var x := 0.5 + (width - 1.0) * LAMPS[index]
		if not ArenaDecor.owns_lamp(definition.decor, index):
			InteriorShell.ceiling_lamp(kit, zone, x, height, -1.8)
		kit.pool(Vector3(x, 0, -1.4), Vector2(5.0, 5.4), zone.light, 0.1)
	ArenaDecor.build(definition.decor, kit, width, height)
	kit.commit(door.y)
	return sealed


## The wall on both sides of the openings, the pillars between the bays and what each opening holds.
static func _back_wall(root: Node3D, kit: DressKit, skin: ShaderMaterial, definition: ArenaDefinition, door: Vector2, width: float,
		random: RandomNumberGenerator) -> void:
	var zone := kit.zone
	var height := definition.height
	var head := height - HEAD_GAP
	var floor_y := door.y
	var top := door.y + height
	var step := (width - 1.0) / BAYS
	var plate := func(from: Vector2, to: Vector2) -> void:
		InteriorShell.plate(root, door + from, door + to, WALL_Z, skin, floor_y, top)
	if definition.view == "panorama":
		var wide := ArenaPanorama.hole(width, height)
		plate.call(Vector2(0, -DEPTH), Vector2(width, wide.position.y))
		plate.call(Vector2(0, wide.end.y), Vector2(width, height + OVER))
		plate.call(Vector2(0, wide.position.y), Vector2(wide.position.x, wide.end.y))
		plate.call(Vector2(wide.end.x, wide.position.y), Vector2(width, wide.end.y))
		ArenaPanorama.build(kit, wide)
		for x: float in [0.5, width - 0.5]:
			_pillar(kit, zone, x, height)
		return
	plate.call(Vector2(0, -DEPTH), Vector2(width, SILL))
	plate.call(Vector2(0, head), Vector2(width, height + OVER))
	var open := range(BAYS)
	if definition.view == "flanks":
		open = [0, BAYS - 1]
	var edge := 0.0
	for bay: int in open:
		var left := 0.5 + bay * step + 0.55
		var right := 0.5 + (bay + 1) * step - 0.55
		plate.call(Vector2(edge, SILL), Vector2(left, head))
		edge = right
		var hole := Rect2(left, SILL, right - left, head - SILL)
		if definition.view == "windows":
			_window(kit, zone, hole, random)
		else:
			_grille(kit, zone, hole, random)
		_under_sill(kit, zone, hole.get_center().x, bay, random)
	plate.call(Vector2(edge, SILL), Vector2(width, head))
	for bay in BAYS + 1:
		# None in the middle of a solid stretch.
		if bay in open or bay - 1 in open:
			_pillar(kit, zone, 0.5 + bay * step, height)
	# The beam over the openings, riveted, with a run of light under it.
	kit.box(zone.trim.darkened(0.15), Vector3(width, 0.34, 0.2), Vector3(width / 2.0, head + 0.2, -4.42))
	var x := 0.35
	while x < width:
		kit.disc(zone.trim.lightened(0.35), 0.04, Vector3(x, head + 0.2, -4.3), 0.03)
		x += 0.6
	for bay: int in open:
		var mid := 0.5 + (bay + 0.5) * step
		kit.glow(zone.accent, Vector3(step - 1.7, 0.05, 0.02), Vector3(mid, head + 0.02, -4.33), 1.1)


## A glazed opening: steel frame and mullions, a tint of glass with its glints and a pane or two gone.
static func _window(kit: DressKit, zone: DressingZone, hole: Rect2, random: RandomNumberGenerator) -> void:
	var at := Vector3(hole.position.x, hole.position.y, -4.46)
	var width := hole.size.x
	var height := hole.size.y
	var frame := zone.trim.darkened(0.1)
	kit.pane(at + Vector3(width / 2.0, height / 2.0, -0.02), Vector2(width, height), Color(zone.light, 0.08))
	for streak in 3:
		var x := width * (0.18 + streak * 0.3) + random.randf_range(-0.2, 0.2)
		kit.pane(at + Vector3(x, height / 2.0, 0.0), Vector2(0.16 - streak * 0.04, height * 0.82), Color(zone.light.lightened(0.4), 0.09), -0.34)
	_frame(kit, frame, at, width, height)
	for column in [1, 2]:
		var x: float = width * column / 3.0
		kit.box(frame, Vector3(0.1, height, 0.12), at + Vector3(x, height / 2.0, 0.04))
	kit.box(frame, Vector3(width, 0.1, 0.12), at + Vector3(width / 2.0, height * 0.68, 0.04))
	# What is left of a broken pane.
	var cell := width / 3.0
	var broken := random.randi_range(0, 2)
	var x := broken * cell
	var pane := zone.light.darkened(0.4)
	kit.slab(pane, [Vector2(x + 0.08, height * 0.68), Vector2(x + cell * 0.45, height * 0.68), Vector2(x + 0.08, height * 0.46)], 0.012, at)
	kit.slab(pane, [Vector2(x + cell - 0.08, 0.08), Vector2(x + cell - 0.08, height * 0.3), Vector2(x + cell * 0.62, 0.08)], 0.012, at)


## An opening barred from sill to head, with flat rails across and one bar forced aside.
static func _grille(kit: DressKit, zone: DressingZone, hole: Rect2, random: RandomNumberGenerator) -> void:
	var at := Vector3(hole.position.x, hole.position.y, -4.4)
	var width := hole.size.x
	var height := hole.size.y
	var steel := zone.trim.darkened(0.05)
	var count := int(width / 0.36)
	var gap := width / (count + 1)
	var forced := random.randi_range(2, count - 1)
	for index in range(1, count + 1):
		var x := gap * index
		if index == forced:
			kit.path(steel, [at + Vector3(x, 0, 0), at + Vector3(x, height * 0.3, 0), at + Vector3(x + gap * 0.7, height * 0.48, 0.1)], 0.036)
			kit.path(steel, [at + Vector3(x - gap * 0.2, height * 0.66, 0.08), at + Vector3(x, height * 0.82, 0), at + Vector3(x, height, 0)], 0.036)
		else:
			kit.rod(steel, at + Vector3(x, 0, 0), at + Vector3(x, height, 0), 0.036, 6)
	for y: float in [height * 0.2, height * 0.8]:
		kit.box(steel.darkened(0.2), Vector3(width, 0.13, 0.08), at + Vector3(width / 2.0, y, 0.03))
		for index in range(1, count + 1, 2):
			kit.disc(steel.lightened(0.35), 0.03, at + Vector3(gap * index, y, 0.08), 0.02)
	_frame(kit, zone.trim.darkened(0.2), at - Vector3(0, 0, 0.06), width, height)


static func _frame(kit: DressKit, color: Color, at: Vector3, width: float, height: float) -> void:
	for x: float in [-0.07, width + 0.07]:
		kit.box(color, Vector3(0.18, height + 0.3, 0.2), at + Vector3(x, height / 2.0, 0.05))
	kit.box(color, Vector3(width + 0.3, 0.18, 0.2), at + Vector3(width / 2.0, height + 0.07, 0.05))
	kit.box(color.lightened(0.18), Vector3(width + 0.5, 0.16, 0.42), at + Vector3(width / 2.0, -0.08, 0.12))


## A flat unlit tint, seen through.
## What the wall under an opening carries, a different thing in each bay.
static func _under_sill(kit: DressKit, zone: DressingZone, x: float, bay: int, random: RandomNumberGenerator) -> void:
	match bay % 4:
		0:
			kit.box(zone.trim, Vector3(1.6, 0.66, 0.12), Vector3(x, 0.66, -4.46))
			kit.box(DressKit.DARK, Vector3(1.42, 0.5, 0.02), Vector3(x, 0.66, -4.39))
			for slat in 4:
				kit.box(zone.trim.lightened(0.12), Vector3(1.42, 0.045, 0.06), Vector3(x, 0.48 + slat * 0.12, -4.37), Vector3(0.5, 0, 0))
		1:
			kit.box(zone.trim, Vector3(0.8, 0.72, 0.16), Vector3(x - 0.8, 0.66, -4.44))
			kit.box(zone.base.lightened(0.12), Vector3(0.66, 0.58, 0.03), Vector3(x - 0.8, 0.66, -4.34))
			kit.glow(zone.accent, Vector3(0.09, 0.06, 0.012), Vector3(x - 0.6, 0.84, -4.31), 1.3)
			for row in 3:
				var y := 0.42 + row * 0.2
				kit.path(DressKit.DARK.lightened(row * 0.04), [Vector3(x - 0.4, y, -4.42), Vector3(x + 0.4, y - 0.12, -4.36), Vector3(x + 1.4, y, -4.42)], 0.035)
		2:
			kit.box(zone.trim.darkened(0.2), Vector3(2.0, 0.62, 0.08), Vector3(x, 0.66, -4.48))
			kit.hazard(Vector3(x, 0.66, -4.41), 1.8, 0.4)
		3:
			for row in 2:
				var y := 0.5 + row * 0.34
				kit.cyl(zone.trim.lightened(0.05 + row * 0.08), 0.11, 2.4, Vector3(x, y, -4.38), Vector3(0, 0, PI / 2.0))
				for end: float in [-1.0, -0.2, 0.7]:
					kit.cyl(zone.trim.darkened(0.3), 0.15, 0.1, Vector3(x + end + random.randf_range(-0.1, 0.1), y, -4.38), Vector3(0, 0, PI / 2.0))
			# The valve of the upper run: its body on the pipe, then the wheel on its stem.
			var valve := Vector3(x + 0.3, 0.84, -4.38)
			kit.box(zone.trim.darkened(0.1), Vector3(0.34, 0.3, 0.3), valve)
			kit.rod(zone.trim.lightened(0.2), valve, valve + Vector3(0, 0, 0.28), 0.04)
			MetalParts.valve_wheel(kit, zone.accent, valve + Vector3(0, 0, 0.28), 0.22)


## A steel column: web, front flange, rivets, foot and the brackets under the roof.
static func _pillar(kit: DressKit, zone: DressingZone, x: float, height: float) -> void:
	var steel := zone.trim
	kit.box(steel.darkened(0.25), Vector3(0.3, height, 0.34), Vector3(x, height / 2.0, -4.34))
	kit.box(steel, Vector3(0.6, height, 0.1), Vector3(x, height / 2.0, -4.14))
	var y := 0.5
	while y < height - 0.3:
		for side: float in [-0.2, 0.2]:
			kit.disc(steel.lightened(0.35), 0.035, Vector3(x + side, y, -4.08), 0.03)
		y += 0.55
	kit.box(steel.darkened(0.35), Vector3(0.86, 0.3, 0.6), Vector3(x, 0.15, -4.18))
	for side: float in [-1.0, 1.0]:
		kit.slab(steel.darkened(0.1), [Vector2(side * 0.3, height), Vector2(side * 0.95, height), Vector2(side * 0.3, height - 0.75)], 0.1, Vector3(x, 0, -4.14))
	kit.box(steel.lightened(0.1), Vector3(0.9, 0.16, 0.3), Vector3(x, height - 0.08, -4.1))


## The wall the gate stands in: a jamb behind it and the solid over it, where the door waits.
static func _bulkhead(kit: DressKit, zone: DressingZone, height: float) -> void:
	var concrete := zone.base.darkened(0.1)
	var steel := zone.trim
	kit.box(concrete, Vector3(1.6, LINTEL, 2.6), Vector3(-0.55, LINTEL / 2.0, -3.3))
	var tall := height + OVER - LINTEL
	var deep := FRONT - WALL_Z
	kit.box(concrete, Vector3(1.95, tall, deep), Vector3(-0.38, LINTEL + tall / 2.0, (FRONT + WALL_Z) / 2.0))
	kit.box(steel, Vector3(2.15, 0.24, deep + 0.04), Vector3(-0.38, LINTEL + 0.06, (FRONT + WALL_Z) / 2.0))
	# Bands and bolts on the two faces the camera sees.
	for level in 4:
		var y := LINTEL + 0.75 + level * 0.9
		kit.box(steel.darkened(0.2), Vector3(1.97, 0.12, 0.04), Vector3(-0.38, y, FRONT + 0.01))
		kit.box(steel.darkened(0.2), Vector3(0.04, 0.12, deep), Vector3(0.6, y, (FRONT + WALL_Z) / 2.0))
		for x: float in [-1.15, -0.38, 0.4]:
			kit.disc(steel.lightened(0.3), 0.045, Vector3(x, y + 0.45, FRONT + 0.02), 0.03)
	for level in 7:
		kit.box(steel.lightened(0.2), Vector3(0.05, 0.1, 0.1), Vector3(0.32, 0.6 + level * 0.6, -2.02))
	kit.beacon(Vector3(0.5, LINTEL - 0.28, -2.4), Color(1.0, 0.18, 0.14))


## The outside of the room, seen on the way in: its wall, its name and a lamp by the gate.
static func _facade(root: Node3D, kit: DressKit, skin: ShaderMaterial, zone: DressingZone, door: Vector2, height: float) -> void:
	InteriorShell.plate(root, door + Vector2(-FACADE, -DEPTH), door + Vector2(0, height + OVER), WALL_Z, skin, door.y, door.y + height + OVER)
	for x: float in [-FACADE, -1.45]:
		kit.box(zone.trim.darkened(0.2), Vector3(0.62, height + OVER, 0.8), Vector3(x, (height + OVER) / 2.0, -4.2))
		kit.box(zone.trim.lightened(0.1), Vector3(0.16, height + OVER, 0.06), Vector3(x - 0.14, (height + OVER) / 2.0, -3.77))
		kit.box(zone.trim.darkened(0.35), Vector3(0.9, 0.34, 0.95), Vector3(x, 0.17, -4.16))
	var mid := -FACADE / 2.0 - 0.7
	kit.box(zone.trim, Vector3(3.7, 0.9, 0.14), Vector3(mid, 3.85, -4.44))
	kit.box(DressKit.DARK, Vector3(3.5, 0.72, 0.03), Vector3(mid, 3.85, -4.35))
	kit.label(zone.title, Vector3(mid, 3.85, -4.32), 0.4, 3.2, zone.light.lightened(0.4))
	kit.hazard(Vector3(mid, 3.2, -4.4), 3.7, 0.2)
	kit.glow(zone.light, Vector3(1.6, 0.07, 0.12), Vector3(mid, 4.55, -4.36), 1.3)
	kit.lamp(Vector3(mid, 4.2, -3.2), zone.light, 2.2, 6.0)
	# A louvred vent and the conduit that runs to the gate.
	kit.box(zone.trim, Vector3(1.4, 1.0, 0.12), Vector3(mid - 0.6, 1.55, -4.46))
	kit.box(DressKit.DARK, Vector3(1.2, 0.82, 0.02), Vector3(mid - 0.6, 1.55, -4.39))
	for slat in 5:
		kit.box(zone.trim.lightened(0.15), Vector3(1.2, 0.05, 0.07), Vector3(mid - 0.6, 1.24 + slat * 0.155, -4.37), Vector3(0.5, 0, 0))
	for row in 2:
		var y := 2.55 + row * 0.2
		kit.rod(zone.trim.lightened(row * 0.12), Vector3(-FACADE + 0.3, y, -4.4), Vector3(-1.7, y, -4.4), 0.06)
	kit.box(zone.trim.darkened(0.1), Vector3(0.66, 0.9, 0.2), Vector3(mid + 1.2, 1.4, -4.42))
	for led in 3:
		kit.glow(zone.accent if led == 0 else zone.light, Vector3(0.09, 0.06, 0.012), Vector3(mid + 1.04 + led * 0.16, 1.68, -4.31), 1.2)


## The wall that ends the room, seen aslant, with its door still sealed if it is to have one.
static func _far_wall(kit: DressKit, zone: DressingZone, width: float, height: float, with_door: bool) -> ArenaDoor:
	var tall := height + OVER
	var deep := FRONT - WALL_Z
	var middle := (FRONT + WALL_Z) / 2.0
	var steel := zone.trim
	var stone := zone.base.darkened(0.2)
	# Solid but for the passage of the door.
	var above := tall - (ArenaDoor.TALL if with_door else 0.0)
	kit.box(stone, Vector3(3.0, above, deep), Vector3(width + 1.5, tall - above / 2.0, middle))
	for side: Vector2 in [Vector2(WALL_Z, ArenaDoor.Z - ArenaDoor.WIDE / 2.0), Vector2(ArenaDoor.Z + ArenaDoor.WIDE / 2.0, FRONT)] if with_door else []:
		kit.box(stone, Vector3(3.0, ArenaDoor.TALL, side.y - side.x), Vector3(width + 1.5, ArenaDoor.TALL / 2.0, (side.x + side.y) / 2.0))
	# Everything on its face stands out toward the gate.
	var face := width - 0.03
	for z: float in [-3.9, -2.75, 1.2]:
		kit.box(steel.darkened(0.15), Vector3(0.1, height, 0.2), Vector3(face, height / 2.0, z))
	for y: float in [3.85, height - 0.12]:
		kit.box(steel, Vector3(0.14, 0.2, deep), Vector3(face, y, middle))
	if not with_door:
		_far_plates(kit, zone, face, height)
		return null
	var door := ArenaDoor.new(zone)
	door.position = Vector3(width, 0, 0)
	kit.root.add_child(door)
	return door


## What a solid far wall has where the door would be: bolted plates, a run of pipe and a band of stripes.
static func _far_plates(kit: DressKit, zone: DressingZone, face: float, height: float) -> void:
	var steel := zone.trim
	for column in 2:
		for row in 3:
			var at := Vector3(face, 0.72 + row * 1.16, -1.78 + column * 1.98)
			kit.box(steel.darkened(0.06 + 0.08 * ((row + column) % 2)), Vector3(0.1, 1.1, 1.9), at)
			for y: float in [-0.44, 0.44]:
				for z: float in [-0.82, 0.82]:
					kit.fine.rod(steel.lightened(0.35), at + Vector3(-0.07, y, z), at + Vector3(0, y, z), 0.035, 6)
	for row in 2:
		kit.rod(steel.lightened(0.1 * row), Vector3(face - 0.16, 4.3 + row * 0.3, -4.3), Vector3(face - 0.16, 4.3 + row * 0.3, 1.3), 0.09, 10)
		for z: float in [-3.3, -1.2, 0.9]:
			kit.box(steel.darkened(0.3), Vector3(0.24, 0.26, 0.1), Vector3(face - 0.1, 4.3 + row * 0.3, z))
	for stripe in 12:
		kit.box(DressKit.HAZARD if stripe % 2 == 0 else DressKit.DARK, Vector3(0.05, 0.2, 0.45), Vector3(face - 0.06, 0.12, -3.5 + stripe * 0.42))
