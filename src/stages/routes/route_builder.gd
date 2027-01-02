class_name RouteBuilder
## Builds what a stage's detours add to its ground: platforms, walls across the route, galleries under
## it, climbs and the arrows that point the way.

const BACK_Z := -4.52
## How far to each side of a sign no deck post stands, so none crosses its words.
const SIGN_HALF := 2.1


## `signs` are the X of the stage's landmarks.
static func build(stage: Node3D, plan: RoutePlan, zones: Array[DressingZone], floors: Array[FloorDefinition], map: GroundMap, player: Player,
		signs: PackedFloat32Array) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(plan.platforms.size() + plan.walls.size() * 100)
	for index in plan.platforms.size():
		var rect := plan.platforms[index]
		var zone := DressingZone.at(zones, rect.position.x)
		if player != null:
			var platform := OneWayPlatform.new(rect)
			platform.follow = player
			stage.add_child(platform)
		_catwalk(stage, rect, zone, map, random, signs)
	for wall in plan.walls:
		_wall(stage, wall, zones, map, random)
	for passage in plan.passages:
		_passage(stage, passage, DressingZone.at(zones, passage["from"]), random)
	for mound in plan.mounds:
		Floor.mound(stage, mound["from"], mound["to"], mound["base"], mound["height"], RoutePlan.RAMP, Floor.zone_of(floors, mound["from"]))
		_mound_rail(stage, mound, DressingZone.at(zones, mound["from"]), random)


static func _root(parent: Node3D, at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	return root


## A steel deck with its posts to whatever is under it.
static func _catwalk(parent: Node3D, rect: Rect2, zone: DressingZone, map: GroundMap, random: RandomNumberGenerator,
		signs: PackedFloat32Array) -> void:
	var root := _root(parent, Vector3(rect.position.x, rect.position.y, 0))
	var kit := DressKit.new(root, random, zone)
	var width := rect.size.x
	kit.box(zone.trim, Vector3(width, 0.2, 2.5), Vector3(width / 2.0, -0.13, 0))
	kit.box(zone.trim.lightened(0.3), Vector3(width, 0.06, 2.54), Vector3(width / 2.0, -0.03, 0))
	kit.box(zone.accent.darkened(0.1), Vector3(width, 0.07, 0.02), Vector3(width / 2.0, -0.12, 1.27))
	kit.box(zone.base.darkened(0.2), Vector3(width - 0.2, 0.13, 0.25), Vector3(width / 2.0, -0.29, -0.95))
	var x := 0.3
	while x < width - 0.1:
		kit.disc(zone.trim.lightened(0.45), 0.035, Vector3(x, -0.18, 1.26), 0.02)
		x += 0.6
	for at in _posts(rect, signs):
		var under := map.level(rect.position.x + at - 0.12, rect.position.x + at + 0.12)
		if is_nan(under) or under > rect.position.y - 0.4:
			under = rect.position.y - 12.0
		var foot := under - rect.position.y
		kit.rod(zone.trim.darkened(0.3), Vector3(at, foot, -1.35), Vector3(at, -0.1, -1.35), 0.085, 6)
		kit.box(zone.base, Vector3(0.36, 0.14, 0.36), Vector3(at, foot + 0.07, -1.35))
		var lean := 0.65 if at < width / 2.0 else -0.65
		kit.rod(zone.trim.darkened(0.3), Vector3(at, -0.9, -1.35), Vector3(at + lean, -0.2, -1.35), 0.045, 5)
	# A guard rail along the back edge only.
	x = 0.1
	while x <= width:
		kit.rod(zone.trim, Vector3(x, -0.1, -1.3), Vector3(x, 0.72, -1.3), 0.028, 4)
		x += minf(1.1, maxf(width - 0.2, 0.5))
	kit.rod(zone.trim.lightened(0.15), Vector3(0.05, 0.72, -1.3), Vector3(width - 0.05, 0.72, -1.3), 0.035, 5)
	kit.commit()


## Where the posts of a deck stand, from its left end: evenly, but stepped aside from any sign, and
## left out where neither side of it is under the deck.
static func _posts(rect: Rect2, signs: PackedFloat32Array) -> PackedFloat32Array:
	var width := rect.size.x
	var count := maxi(2, ceili(width / 4.0) + 1)
	var result := PackedFloat32Array()
	for index in count:
		var at := 0.15 + index * (width - 0.3) / (count - 1)
		for sign_x in signs:
			var middle := sign_x - rect.position.x
			if absf(at - middle) >= SIGN_HALF:
				continue
			var side := 1.0 if at >= middle else -1.0
			at = middle + SIGN_HALF * side
			if at < 0.15 or at > width - 0.15:
				at = middle - SIGN_HALF * side
		if at >= 0.15 and at <= width - 0.15:
			result.append(at)
	return result


static func _wall(stage: Node3D, wall: Dictionary, zones: Array[DressingZone], map: GroundMap, random: RandomNumberGenerator) -> void:
	var rect: Rect2 = wall["rect"]
	var zone := DressingZone.at(zones, rect.position.x)
	var ground := rect.position.y - rect.size.y
	var body := StaticBody3D.new()
	body.position = Vector3(rect.position.x + rect.size.x / 2.0, rect.position.y - rect.size.y / 2.0, 0)
	body.add_to_group(Player.NO_WALL_JUMP_GROUP)
	var shape := BoxShape3D.new()
	shape.size = Vector3(rect.size.x, rect.size.y, 3.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	stage.add_child(body)
	var root := _root(stage, Vector3(rect.position.x, ground, 0))
	Blockade.build(root, rect.size.x, rect.size.y, zone.barrier, zone, random)
	_arrow(stage, rect.position.x - (RoutePlan.HOLE + 1.4 if wall["sealed"] else RoutePlan.STAIRS + 1.2), map, not wall["sealed"], zone, random)


## A board on a post that points up and over, or down and under.
static func _arrow(stage: Node3D, x: float, map: GroundMap, up: bool, zone: DressingZone, random: RandomNumberGenerator) -> void:
	var ground := map.near(x)
	var root := _root(stage, Vector3(x, ground, -1.9))
	var kit := DressKit.new(root, random, zone)
	kit.shadow(0.8, 0.7)
	kit.cyl(zone.trim.darkened(0.2), 0.06, 1.5, Vector3(0, 0.75, 0))
	kit.box(zone.trim, Vector3(1.2, 1.1, 0.1), Vector3(0, 1.95, 0))
	kit.box(DressKit.DARK, Vector3(1.06, 0.96, 0.02), Vector3(0, 1.95, 0.06))
	var way := 1.0 if up else -1.0
	for step in 2:
		var y := 1.95 + way * (step * 0.3 - 0.12)
		for side: float in [-1.0, 1.0]:
			kit.glow(DressKit.HAZARD.lightened(0.25), Vector3(0.45, 0.1, 0.012), Vector3(side * 0.17, y - way * 0.11, 0.08), 1.3, Vector3(0, 0, -side * way * 0.62))
	kit.beacon(Vector3(0, 2.58, 0.02), DressKit.HAZARD)
	kit.commit(ground)


## The gallery under the route: its wall, lamps and runs of pipe.
static func _passage(stage: Node3D, passage: Dictionary, zone: DressingZone, random: RandomNumberGenerator) -> void:
	var from: float = passage["from"]
	var to: float = passage["to"]
	var ground: float = passage["ground"]
	var floor_y: float = passage["floor"]
	var skin := InteriorShell.material(zone, "concrete")
	InteriorShell.plate(stage, Vector2(from, floor_y - 10.0), Vector2(to, ground), BACK_Z, skin, floor_y, ground - RoutePlan.DECK)
	# The underside of the deck, from one opening to the other.
	Ceiling.slab(stage, from + RoutePlan.HOLE, to - RoutePlan.HOLE, ground - RoutePlan.DECK - 0.04, 0.04, zone.base, zone.light)
	var root := _root(stage, Vector3(from, floor_y, 0))
	var kit := DressKit.new(root, random, zone, 0.7)
	var width := to - from
	var deep := ground - floor_y
	for y: float in [deep - 1.45, deep - 1.85]:
		kit.cyl(zone.trim.lightened(0.05), 0.13, width, Vector3(width / 2.0, y, -4.3), Vector3(0, 0, PI / 2.0))
	var x := 1.6
	while x < width - 0.8:
		kit.box(zone.trim.darkened(0.25), Vector3(0.28, deep, 0.3), Vector3(x + 2.2, deep / 2.0, -4.38))
		kit.box(zone.trim, Vector3(0.66, 0.3, 0.2), Vector3(x, deep - 2.45, -4.34))
		kit.glow(zone.light, Vector3(0.5, 0.14, 0.03), Vector3(x, deep - 2.5, -4.23), 1.3)
		kit.lamp(Vector3(x, deep - 2.6, -2.6), zone.light, 2.6, 6.0)
		x += 4.6
	for edge: float in [RoutePlan.HOLE / 2.0, width - RoutePlan.HOLE / 2.0]:
		kit.hazard(Vector3(edge, deep - 0.6, -4.42), RoutePlan.HOLE - 0.3, 0.3)
	x = RoutePlan.HOLE + 0.4
	var index := random.randi() % 4
	while x < width - RoutePlan.HOLE:
		# The middle of a service way belongs to its sign.
		if passage["sealed"] and absf(x - width / 2.0) < 2.4:
			x += 3.4
			continue
		_fitting(kit, zone, index % 4, x, deep, random)
		index += 1
		x += 3.4
	kit.commit(floor_y)
	if not passage["sealed"]:
		return
	kit = DressKit.new(_root(stage, Vector3(from + width / 2.0, floor_y, -3.4)), random, zone, 0.7)
	# Hung from the deck, in front of any pillar of the room around it.
	kit.box(zone.trim, Vector3(3.4, 0.62, 0.1), Vector3(0, deep - 3.3, -0.45))
	kit.label("SERVICE WAY  →", Vector3(0, deep - 3.3, -0.39), 0.34, 3.0, zone.light.lightened(0.35))
	for side: float in [-1.4, 1.4]:
		kit.rod(DressKit.DARK, Vector3(side, deep - 3.0, -0.45), Vector3(side, deep - RoutePlan.DECK, -0.45), 0.025, 4)
	kit.commit(floor_y)


## One thing on the wall of a gallery, standing at `x` on its floor.
static func _fitting(kit: DressKit, zone: DressingZone, which: int, x: float, deep: float, random: RandomNumberGenerator) -> void:
	match which:
		0:
			# A junction box with the cables it feeds.
			kit.box(zone.trim, Vector3(0.9, 1.1, 0.24), Vector3(x, 1.45, -4.34))
			kit.box(zone.base.lightened(0.14), Vector3(0.74, 0.92, 0.03), Vector3(x, 1.45, -4.2))
			kit.glow(zone.accent, Vector3(0.1, 0.07, 0.012), Vector3(x + 0.2, 1.74, -4.17), 1.3)
			kit.hazard(Vector3(x, 1.16, -4.17), 0.6, 0.16)
			for side: float in [-0.25, 0.05]:
				kit.path(DressKit.DARK, [Vector3(x + side, 2.0, -4.3), Vector3(x + side - 0.1, 2.7, -4.22), Vector3(x + side, deep - 1.5, -4.3)], 0.035)
		1:
			# A vent that still breathes.
			kit.box(zone.trim.darkened(0.15), Vector3(1.3, 0.95, 0.16), Vector3(x, 1.2, -4.38))
			for slat in 5:
				kit.box(DressKit.DARK, Vector3(1.1, 0.09, 0.02), Vector3(x, 0.88 + slat * 0.16, -4.29))
				kit.box(zone.trim.lightened(0.18), Vector3(1.1, 0.035, 0.05), Vector3(x, 0.95 + slat * 0.16, -4.28))
			kit.vapor(Vector3(x, 1.2, -4.0), Color(0.8, 0.84, 0.9, 0.12), 0.7, 0.5, 6)
		2:
			# A valve on its riser.
			kit.cyl(zone.trim.lightened(0.08), 0.11, deep - 1.45, Vector3(x, (deep - 1.45) / 2.0, -4.28))
			kit.ring(zone.accent.darkened(0.15), Vector3(x, 1.25, -4.08), 0.3, 0.04, 12)
			for spoke in 3:
				var turn := TAU * spoke / 3.0
				kit.rod(zone.accent.darkened(0.3), Vector3(x, 1.25, -4.08), Vector3(x + cos(turn) * 0.3, 1.25 + sin(turn) * 0.3, -4.08), 0.025)
			kit.disc(zone.base.lightened(0.35), 0.17, Vector3(x + 0.34, 2.0, -4.14))
			kit.rod(DressKit.DARK, Vector3(x + 0.34, 2.0, -4.1), Vector3(x + 0.42, 2.07, -4.1), 0.012)
		3:
			# Stores left behind.
			kit.crate(Vector3(x - 0.35, 0, -3.9), Vector3(0.9, 0.75, 0.6))
			kit.crate(Vector3(x + 0.55, 0, -3.95), Vector3(0.7, 0.6, 0.55))
			if random.randf() < 0.7:
				kit.crate(Vector3(x - 0.2, 0.75, -3.95), Vector3(0.6, 0.5, 0.5))


static func _mound_rail(stage: Node3D, mound: Dictionary, zone: DressingZone, random: RandomNumberGenerator) -> void:
	var from: float = mound["from"]
	var width: float = mound["to"] - from
	var height: float = mound["height"]
	var root := _root(stage, Vector3(from, mound["base"], -4.3))
	var kit := DressKit.new(root, random, zone)
	var points := [Vector2(0, 0), Vector2(RoutePlan.RAMP, height), Vector2(width - RoutePlan.RAMP, height), Vector2(width, 0)]
	for index in points.size() - 1:
		var a: Vector2 = points[index]
		var b: Vector2 = points[index + 1]
		kit.rod(zone.trim.lightened(0.15), Vector3(a.x, a.y + 0.95, 0), Vector3(b.x, b.y + 0.95, 0), 0.05)
		kit.rod(zone.trim, Vector3(a.x, a.y + 0.55, 0), Vector3(b.x, b.y + 0.55, 0), 0.035)
		var posts := maxi(1, ceili((b.x - a.x) / 2.0))
		for post in posts + 1:
			var at := a.lerp(b, float(post) / posts)
			kit.rod(zone.trim, Vector3(at.x, at.y, 0), Vector3(at.x, at.y + 0.98, 0), 0.05)
	kit.commit(mound["base"])
