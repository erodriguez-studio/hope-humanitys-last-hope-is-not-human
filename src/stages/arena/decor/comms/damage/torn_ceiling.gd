## Panels of the roof torn out: the dark over them with its joists, the panels still hanging by an edge and
## the cables that fell out of it, some of them live. The holes fall on the panels the roof has painted
## (`slab_ceiling.gdshader`).

const CommsMotion := preload("../motion/comms_motion.gd")
const PANEL := Vector2(2.0, 1.5)
## How much darker than the walls the panels are, as the roof is.
const SHADE := 0.42
const VOID := Color(0.012, 0.013, 0.02)
const COPPER := Color(0.72, 0.38, 0.16)

## What is left of the panel of a hole: nothing, hanging by its back edge or by one corner.
enum Left { NOTHING, EDGE, CORNER }


static func build(kit: DressKit, width: float, height: float, motion: CommsMotion) -> void:
	# Over the recorders, a wide one past the board and one by the far wall.
	var near := _cell(kit, width * 0.3)
	var wide := _cell(kit, width * 0.62)
	_tear(kit, Vector3(near, height, -3.0), motion, Left.EDGE, -0.3)
	_tear(kit, Vector3(near - PANEL.x, height, -4.5), motion, Left.NOTHING, 0.0)
	_tear(kit, Vector3(wide, height, -3.0), motion, Left.CORNER, 0.6)
	_tear(kit, Vector3(wide + PANEL.x, height, -3.0), motion, Left.NOTHING, 0.0)
	_tear(kit, Vector3(wide, height, -4.5), motion, Left.NOTHING, 0.0)
	_tear(kit, Vector3(_cell(kit, width * 0.91), height, -3.0), motion, Left.EDGE, 0.16)


## Left edge, in the room, of the painted panel that holds `x`.
static func _cell(kit: DressKit, x: float) -> float:
	var door := kit.root.position.x
	return floorf((door + x) / PANEL.x) * PANEL.x - door


## One panel gone; `origin` is the back left corner of its place.
static func _tear(kit: DressKit, origin: Vector3, motion: CommsMotion, left: Left, roll: float) -> void:
	var random := kit.random
	# Ragged all the way round, in the plane of the roof.
	var hole: Array[Vector2] = []
	var rim: Array[Vector2] = []
	var corners: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for side in 4:
		for step in 4:
			var at := corners[side]
			var inward := 0.03
			if step > 0:
				at = corners[side].lerp(corners[(side + 1) % 4], (step + random.randf_range(-0.2, 0.2)) / 4.0)
				inward = random.randf_range(0.0, 0.16)
			var point := (at + (Vector2(0.5, 0.5) - at) * inward) * PANEL
			hole.append(point)
			rim.append(PANEL / 2.0 + (point - PANEL / 2.0) * 1.07)
	# Turned face down, so up on the outline runs toward the camera.
	var down := Vector3(PI / 2.0, 0, 0)
	kit.slab(kit.zone.base.darkened(0.15), rim, 0.02, origin + Vector3(0, -0.004, 0), down, 0.0)
	kit.slab(VOID, hole, 0.02, origin + Vector3(0, -0.02, 0), down, 0.0)
	# What is up there: joists, and the bars of the slab bent down where it tore.
	for z: float in [0.38, 0.95]:
		kit.fine.box(kit.zone.trim.darkened(0.55), Vector3(PANEL.x * 0.86, 0.015, 0.1), origin + Vector3(PANEL.x / 2.0, -0.035, z), Vector3.ZERO, 0.002)
	for bar in 4:
		var from := origin + Vector3(random.randf_range(0.15, 1.85), 0.0, random.randf_range(0.1, 0.4))
		var reach := random.randf_range(0.18, 0.42)
		kit.path(DressKit.RUST.lightened(0.08), [from, from + Vector3(0.02, -reach * 0.5, 0.05), from + Vector3(random.randf_range(-0.16, 0.16), -reach, 0.14)], 0.014)
	if left != Left.NOTHING:
		_panel(kit, origin, motion, left, roll)
	_cables(kit, origin, motion, 3 if left == Left.NOTHING else 5)


## The panel itself, its painted face to the camera.
static func _panel(kit: DressKit, origin: Vector3, motion: CommsMotion, left: Left, roll: float) -> void:
	var skin := kit.zone.base.darkened(SHADE)
	var frame := kit.zone.trim.darkened(0.3)
	var size := Vector2(PANEL.x - 0.12, PANEL.y - 0.1)
	# A corner holds it by its right end, an edge by the middle.
	var held := 0.5 if left == Left.CORNER else 0.0
	var node := motion.part(kit, origin + Vector3(PANEL.x * (0.5 + held), -0.02, 0.06), func(own: DressKit) -> void:
		own.group(Vector3(-size.x * held, 0, 0), Vector3.ZERO, func() -> void:
			var half := size.x / 2.0
			own.slab(skin, [Vector2(-half, 0), Vector2(half, 0), Vector2(half, -size.y * 0.72), Vector2(half * 0.66, -size.y * 0.84), Vector2(half * 0.5, -size.y), Vector2(-half * 0.3, -size.y * 0.95), Vector2(-half, -size.y)], 0.05)
			for x: float in [-half + 0.05, half - 0.05]:
				own.box(frame, Vector3(0.09, size.y * 0.7, 0.05), Vector3(x, -size.y * 0.36, 0.035), Vector3.ZERO, 0.01)
			own.box(frame, Vector3(size.x - 0.04, 0.09, 0.05), Vector3(0, -0.06, 0.035), Vector3.ZERO, 0.01)
			MetalParts.bolts(own, frame.lightened(0.35), [Vector3(-half + 0.05, -0.06, 0.07), Vector3(half - 0.05, -0.06, 0.07), Vector3(-half + 0.05, -size.y * 0.66, 0.07), Vector3(half - 0.05, -size.y * 0.66, 0.07)], 0.03)))
	node.rotation = Vector3(-0.32, 0.0, roll)
	motion.sway(node, Vector3.RIGHT, motion.values.get("panel_sway", 0.0), 4.2)


## A spill of cables out of one hole: most end in bare copper, one loops back up.
static func _cables(kit: DressKit, origin: Vector3, motion: CommsMotion, count: int) -> void:
	var random := kit.random
	var skins: Array[Color] = [DressKit.DARK, DressKit.DARK.lightened(0.12), ServerParts.LEAD[0].darkened(0.35), ServerParts.LEAD[1].darkened(0.45), ServerParts.LEAD[2].darkened(0.4)]
	var loose: float = motion.values.get("cable_sway", 0.0)
	for index in count:
		var skin := skins[random.randi() % skins.size()]
		var thick := random.randf_range(0.02, 0.036)
		var length := random.randf_range(0.7, 2.1)
		var lean := random.randf_range(-0.28, 0.28)
		var from := origin + Vector3(PANEL.x * (index + 0.7) / (count + 0.4), 0.02, random.randf_range(0.35, 1.0))
		if index == 1:
			var loop := motion.part(kit, from, func(own: DressKit) -> void:
				own.hose(skin, [Vector3.ZERO, Vector3(0.12, -length * 0.45, 0.04), Vector3(0.5, -length * 0.6, 0.06), Vector3(0.9, -length * 0.35, 0.02), Vector3(1.0, 0.0, 0.0)], thick))
			motion.sway(loop, Vector3.RIGHT, loose, 3.1)
			continue
		var tip := Vector3(lean, -length, 0.1)
		var cable := motion.part(kit, from, func(own: DressKit) -> void:
			own.hose(skin, [Vector3.ZERO, Vector3(lean * 0.1, -length * 0.35, 0.02), Vector3(lean * 0.9, -length * 0.75, 0.08), tip], thick)
			for strand in 4:
				own.fine.rod(COPPER, tip, tip + Vector3(random.randf_range(-0.07, 0.07), -random.randf_range(0.06, 0.13), random.randf_range(-0.04, 0.04)), 0.007, 4))
		motion.sway(cable, Vector3.BACK, loose * 0.7, 2.6 + length)
		if index == 2:
			motion.live_wire(cable, tip + Vector3(0, -0.1, 0))
