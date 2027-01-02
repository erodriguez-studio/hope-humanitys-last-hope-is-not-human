## The antenna at the end of the room: the dish of the district's streets, larger, and beside it the mast that
## goes up through the roof with its panels.

const CommsMotion := preload("motion/comms_motion.gd")
const SCALE := 1.45
## How much darker than in the streets: under the lamps of the room it would outshine the boss.
const SHADE := 0.45


static func build(kit: DressKit, at: Vector3, height: float, motion: CommsMotion) -> void:
	_dish(kit, at, motion)
	_mast(kit, Vector3(at.x + 1.95, 0, -3.95), height)


## Built on its own, as it is the prop of the streets at another size.
static func _dish(kit: DressKit, at: Vector3, motion: CommsMotion) -> void:
	var root := Node3D.new()
	root.position = at
	root.scale = Vector3.ONE * SCALE
	kit.root.add_child(root)
	var random := RandomNumberGenerator.new()
	# Turned toward the middle of the room.
	random.seed = 3
	var own := DressKit.new(root, random, _shaded(kit.zone), 0.7)
	CommsProps.dish_foot(own)
	var ground := kit.root.global_position.y if kit.root.is_inside_tree() else 0.0
	own.commit(ground)
	# Its bowl goes on hunting for a signal.
	var head := Node3D.new()
	root.add_child(head)
	var bowl := DressKit.new(head, random, own.zone, 0.7)
	CommsProps.dish_head(bowl, true)
	bowl.commit(ground)
	head.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	motion.hunt(head)


static func _shaded(zone: DressingZone) -> DressingZone:
	var result := DressingZone.new()
	for key: String in ["id", "base", "accent", "light"]:
		result.set(key, zone.get(key))
	result.trim = zone.trim.darkened(SHADE)
	return result


static func _mast(kit: DressKit, at: Vector3, height: float) -> void:
	var steel := kit.zone.trim.lightened(0.08)
	var brace := steel.darkened(0.25)
	kit.box(kit.zone.base.darkened(0.15), Vector3(0.86, 0.22, 0.7), at + Vector3(0, 0.11, 0), Vector3.ZERO, 0.03)
	var half := 0.24
	for x: float in [-half, half]:
		for z: float in [-half, half]:
			kit.rod(steel, at + Vector3(x, 0.2, z), at + Vector3(x, height, z), 0.04, 8)
	var step := 0.58
	var level := 0
	var y := 0.3
	while y < height - 0.3:
		var way := 1.0 if level % 2 == 0 else -1.0
		kit.rod(brace, at + Vector3(-half * way, y, half), at + Vector3(half * way, y + step, half), 0.02, 4)
		kit.rod(brace, at + Vector3(half, y, half * way), at + Vector3(half, y + step, -half * way), 0.02, 4)
		kit.rod(brace, at + Vector3(-half, y + step, half), at + Vector3(half, y + step, half), 0.02, 4)
		y += step
		level += 1
	# Its panels, one on each side, over the dish.
	for side: float in [-1.0, 1.0]:
		kit.rod(brace, at + Vector3(0, 4.3, 0.1), at + Vector3(side * 0.42, 4.3, 0.3), 0.035)
		kit.group(at + Vector3(side * 0.44, 4.3, 0.36), Vector3(0, side * 0.5, 0), func() -> void:
			kit.box(Color(0.46, 0.46, 0.46), Vector3(0.22, 1.15, 0.12), Vector3.ZERO, Vector3.ZERO, 0.04)
			for end: float in [-0.42, 0.42]:
				kit.box(brace, Vector3(0.25, 0.07, 0.15), Vector3(0, end, -0.03)))
	kit.beacon(at + Vector3(0, 3.3, 0.3), Color(1.0, 0.2, 0.15))
