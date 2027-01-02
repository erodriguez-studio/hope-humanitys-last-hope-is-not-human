class_name InteriorShell
## The inside of a place: back wall with its openings, pillars, roof, lamps and doorways. A stretch
## that climbs or drops a long way becomes a shaft, walled from bottom to top.

const WALL_Z := -4.55
const SEGMENT := 8.0
## Height of the roof over the highest footing around its stretch, as over the metro of Stage 00.
const CLEARANCE := 5.0
## A stretch whose middle is this near a landmark hangs and stands nothing behind it.
const SIGN_CLEAR := 5.0
## How far over the ground a doorway's name hangs at most.
const SIGN_REACH := 4.4
## Half the size of a doorway's board, and how near the camera it hangs: before the posts of a deck.
const BOARD := Vector2(2.3, 0.43)
const BOARD_Z := -1.14
## Width of a doorway's jamb: enough to hide where one backdrop cuts to the next, wherever the camera is.
const JAMB := 2.6
## Room between a wall and a board slid clear of it, as the wall stands nearer the camera.
const ASIDE := 0.8
## How far to each side the roof looks for footing, so a jump off something high stays under it.
const REACH := 6.0
## Height of the solid over a room, out of the view.
const MASS := 14.0
## A stretch climbing more than this is a shaft.
const SHAFT := 13.0
## How far the wall reaches under the lowest footing, behind the pits.
const DEPTH := 12.0
const WALL_SHADER := preload("res://src/stages/dressing/shell/interior_wall.gdshader")


static func material(zone: DressingZone, pattern: String) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = WALL_SHADER
	result.set_shader_parameter("base", zone.base)
	result.set_shader_parameter("trim", zone.trim)
	result.set_shader_parameter("accent", zone.accent)
	result.set_shader_parameter("light_color", zone.light)
	result.set_shader_parameter("pattern", DressingZone.WALLS.find(pattern))
	return result


## A flat piece of wall from (left, bottom) to (right, top).
static func plate(parent: Node3D, from: Vector2, to: Vector2, z: float, skin: ShaderMaterial, floor_y: float, ceiling_y: float) -> void:
	if to.x - from.x < 0.05 or to.y - from.y < 0.05:
		return
	var mesh := QuadMesh.new()
	mesh.size = to - from
	var result := Shapes.add(parent, mesh, Vector3((from.x + to.x) / 2.0, (from.y + to.y) / 2.0, z), skin)
	result.set_instance_shader_parameter("floor_y", floor_y)
	result.set_instance_shader_parameter("ceiling_y", ceiling_y)


## `signs` are the X of the stage's landmarks, which nothing hangs in front of. `decks` are the route's
## platforms and `walls` its walls across the route, which no doorway's name hangs behind.
static func build(parent: Node3D, zone: DressingZone, map: GroundMap, library: PropLibrary, random: RandomNumberGenerator,
		signs: PackedFloat32Array, decks: Array[Rect2], walls: Array[Rect2]) -> void:
	var skin := material(zone, zone.wall)
	var layers := PropLibrary.layers(zone.theme)
	var count := maxi(1, roundi((zone.to_x - zone.from_x) / SEGMENT))
	var width := (zone.to_x - zone.from_x) / count
	var last := ""
	for index in count:
		var from := zone.from_x + index * width
		var to := from + width
		var mid := from + width / 2.0
		var walk := map.highest(from - 1.0, to + 1.0)
		var low := map.lowest(from, to)
		var shaft := walk - low > SHAFT
		var ground := map.level(from + 1.2, to - 1.2)
		var base := map.near(mid) if is_nan(ground) else ground
		var roof := map.highest(from - REACH, to + REACH) + CLEARANCE
		var bottom := low - DEPTH
		var top := roof + 9.0
		var floor_y := low if shaft else base
		var window := not shaft and index % 3 == 1 and not is_nan(ground) and walk - base < 3.3
		if window:
			var left := from + 1.3
			var right := to - 1.3
			var sill := base + 1.5
			var head := base + 4.6
			plate(parent, Vector2(from, bottom), Vector2(to, sill), WALL_Z, skin, floor_y, roof)
			plate(parent, Vector2(from, head), Vector2(to, top), WALL_Z, skin, floor_y, roof)
			plate(parent, Vector2(from, sill), Vector2(left, head), WALL_Z, skin, floor_y, roof)
			plate(parent, Vector2(right, sill), Vector2(to, head), WALL_Z, skin, floor_y, roof)
			_window(parent, zone, random, Rect2(left, sill, right - left, head - sill))
		else:
			plate(parent, Vector2(from, bottom), Vector2(to, top), WALL_Z, skin, floor_y, roof)
		var frame := _kit(parent, zone, random, Vector3(from, low, 0))
		_pillar(frame, roof - low)
		if shaft:
			_shaft(frame, parent, zone, width, walk - low, index)
		else:
			Ceiling.slab(parent, from, to, roof, MASS, zone.base.darkened(0.15), zone.light)
			_capital(frame, zone, roof - low)
			ceiling_lamp(frame, zone, width / 2.0, roof - low, -1.8)
			if not is_nan(ground):
				frame.pool(Vector3(width / 2.0, ground - low, -1.5), Vector2(4.6, 5.4), zone.light, 0.09)
			else:
				# Nothing stands on broken footing: the wall carries fittings instead.
				# Low enough to be in view from the middle, high enough to clear the top of the climb.
				var footing := maxf(map.near(mid), map.highest(from + 0.5, to - 0.5) - 1.2) - low
				WallFittings.build(frame, zone, index, width, footing, roof - low)
		frame.commit(low)
		var by_sign := Array(signs).any(func(x: float) -> bool: return absf(x - mid) < SIGN_CLEAR)
		if not shaft and index % 2 == 0 and not by_sign:
			var hang: Array = layers["hang"]
			library.place(parent, zone, hang[random.randi() % hang.size()], Vector3(mid + 1.0, roof - 0.02, -3.3), random.randi(), 0.7)
		# A sign reads against a bare wall.
		if window or by_sign:
			continue
		var kinds: Array = layers["wall"]
		if shaft:
			var y := low
			while y < walk:
				library.place(parent, zone, _pick(kinds, width, random, ""), Vector3(mid, y, -4.36), random.randi(), 0.7)
				y += 7.5
		elif not is_nan(ground):
			last = _pick(kinds, width, random, last)
			library.place(parent, zone, last, Vector3(mid, ground, -4.36), random.randi(), 0.7, ground)
	_doorway(parent, zone, map, random, zone.from_x, decks, walls)
	_doorway(parent, zone, map, random, zone.to_x, decks, walls)


## An open-topped wall behind a long climb or drop out of doors.
static func retaining(parent: Node3D, zone: DressingZone, map: GroundMap, random: RandomNumberGenerator, from: float, to: float,
		walk: float) -> void:
	var low := map.lowest(from, to)
	var skin := material(zone, "concrete")
	plate(parent, Vector2(from, low - DEPTH), Vector2(to, walk + 1.0), WALL_Z, skin, low, walk + 40.0)
	var frame := _kit(parent, zone, random, Vector3(from, low, 0))
	var width := to - from
	var y := 3.0
	while y < walk - low:
		frame.box(zone.trim, Vector3(width, 0.3, 0.3), Vector3(width / 2.0, y, -4.4))
		y += 8.0
	for x: float in [0.3, width - 0.3]:
		frame.box(zone.trim.darkened(0.2), Vector3(0.4, walk - low + 1.0, 0.4), Vector3(x, (walk - low + 1.0) / 2.0, -4.35))
	frame.box(zone.trim.lightened(0.15), Vector3(width, 0.24, 0.5), Vector3(width / 2.0, walk - low + 1.1, -4.4))
	var height := 4.0
	while height < walk - low:
		_wall_lamp(frame, zone, width / 2.0, height)
		height += 9.0
	frame.commit(low)


static func _kit(parent: Node3D, zone: DressingZone, random: RandomNumberGenerator, at: Vector3) -> DressKit:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	return DressKit.new(root, random, zone, 0.7)


## A wall piece that fits between the pillars, not the one before.
static func _pick(kinds: Array, width: float, random: RandomNumberGenerator, last: String) -> String:
	var fitting: Array = kinds.filter(func(entry: Array) -> bool: return entry[1] <= width - 0.6 and entry[0] != last)
	if fitting.is_empty():
		return kinds[0][0]
	return fitting[random.randi() % fitting.size()][0]


static func _pillar(kit: DressKit, height: float) -> void:
	var zone := kit.zone
	kit.box(zone.trim, Vector3(0.5, height, 0.5), Vector3(0, height / 2.0, -4.25))
	kit.box(zone.trim.lightened(0.12), Vector3(0.1, height, 0.06), Vector3(-0.1, height / 2.0, -3.98))
	kit.box(zone.trim.darkened(0.3), Vector3(0.72, 0.34, 0.62), Vector3(0, 0.17, -4.22))


## Where a pillar meets the roof.
static func _capital(kit: DressKit, zone: DressingZone, height: float) -> void:
	kit.box(zone.trim, Vector3(0.8, 0.3, 0.6), Vector3(0, height - 0.15, -4.2))


## A lamp hung `height` over the kit's floor.
static func ceiling_lamp(kit: DressKit, zone: DressingZone, x: float, height: float, z: float) -> void:
	var y := height - 0.72
	for side: float in [-0.4, 0.4]:
		kit.rod(DressKit.DARK, Vector3(x + side, height + 0.1, z), Vector3(x + side, y, z), 0.022, 4)
	kit.box(zone.trim.darkened(0.2), Vector3(1.3, 0.17, 0.4), Vector3(x, y, z))
	kit.glow(zone.light, Vector3(1.1, 0.05, 0.3), Vector3(x, y - 0.11, z), 1.35)
	kit.lamp(Vector3(x, y - 0.5, z + 0.3), zone.light, 3.4, 7.5)
	kit.cone(Vector3(x, y - 0.12, z), 3.6, 0.5, 1.5, zone.light, 0.035)


static func _wall_lamp(kit: DressKit, zone: DressingZone, x: float, y: float) -> void:
	kit.box(zone.trim, Vector3(0.7, 0.28, 0.2), Vector3(x, y, -4.3))
	kit.glow(zone.light, Vector3(0.54, 0.12, 0.03), Vector3(x, y - 0.05, -4.19), 1.3)
	kit.lamp(Vector3(x, y - 0.2, -3.2), zone.light, 2.6, 6.5)


## Girders, ladder runs, pipes and lamps of a shaft.
static func _shaft(kit: DressKit, parent: Node3D, zone: DressingZone, width: float, height: float, index: int) -> void:
	var y := 4.0
	while y < height + 4.0:
		kit.box(zone.trim.darkened(0.1), Vector3(width, 0.28, 0.36), Vector3(width / 2.0, y, -4.3))
		kit.box(zone.accent.darkened(0.4), Vector3(width, 0.07, 0.02), Vector3(width / 2.0, y, -4.11))
		y += 6.0
	kit.cyl(zone.trim.lightened(0.1), 0.16, height + 8.0, Vector3(0.9 if index % 2 == 0 else width - 0.9, (height + 8.0) / 2.0, -4.2))
	var level := 3.0 + (index % 2) * 3.5
	while level < height + 3.0:
		_wall_lamp(kit, zone, width / 2.0, level + 1.9)
		level += 7.0


static func _window(parent: Node3D, zone: DressingZone, random: RandomNumberGenerator, hole: Rect2) -> void:
	var kit := _kit(parent, zone, random, Vector3(hole.position.x, hole.position.y, 0))
	var width := hole.size.x
	var height := hole.size.y
	var z := -4.44
	for x: float in [0.0, width / 3.0, width * 2.0 / 3.0, width]:
		kit.box(zone.trim, Vector3(0.14 if x > 0.0 and x < width else 0.24, height + 0.2, 0.16), Vector3(x, height / 2.0, z))
	kit.box(zone.trim.lightened(0.14), Vector3(width + 0.5, 0.2, 0.34), Vector3(width / 2.0, -0.05, z + 0.08))
	kit.box(zone.trim, Vector3(width + 0.3, 0.24, 0.24), Vector3(width / 2.0, height + 0.04, z))
	kit.box(zone.trim.darkened(0.15), Vector3(width, 0.07, 0.1), Vector3(width / 2.0, height * 0.66, z))
	# What is left of the glass.
	for shard in 5:
		var x := random.randf_range(0.2, width - 0.8)
		var from_top := random.randf() < 0.5
		var y := height - 0.1 if from_top else 0.1
		var reach := random.randf_range(0.3, 0.9) * (-1.0 if from_top else 1.0)
		kit.slab(zone.light.darkened(0.45), [Vector2(x, y), Vector2(x + random.randf_range(0.3, 0.6), y), Vector2(x + random.randf_range(0.0, 0.4), y + reach)], 0.012, Vector3(0, 0, z - 0.05))
	kit.commit()


## The jamb and header where a zone begins or ends, with its name.
static func _doorway(parent: Node3D, zone: DressingZone, map: GroundMap, random: RandomNumberGenerator, x: float,
		decks: Array[Rect2], walls: Array[Rect2]) -> void:
	var ground := map.near(x)
	var walk := map.highest(x - REACH, x + REACH)
	var low := minf(map.lowest(x - 1.0, x + 1.0), ground)
	var height := walk + CLEARANCE - low
	var kit := _kit(parent, zone, random, Vector3(x, low, 0))
	kit.box(zone.trim.darkened(0.2), Vector3(JAMB, height, 3.0), Vector3(0, height / 2.0, -3.1))
	kit.box(zone.trim, Vector3(JAMB + 0.3, 0.4, 3.2), Vector3(0, ground - low + 0.2, -3.05))
	kit.box(zone.base.darkened(0.15), Vector3(JAMB + 0.8, 1.3, 3.5), Vector3(0, height + 0.45, -2.85))
	kit.hazard(Vector3(0, ground - low + 1.0, -1.56), JAMB - 0.3, 0.3)
	# No higher than the camera shows from the ground under it.
	var sign_y := _under_decks(minf(height - 0.85, ground - low + SIGN_REACH), x, low, decks)
	# Slid along, clear of a wall across the route that would cover it.
	var aside := 0.0
	for wall in walls:
		if wall.position.x < x + BOARD.x and wall.end.x > x - BOARD.x and wall.position.y - low > sign_y - BOARD.y:
			aside = wall.end.x - x + BOARD.x + ASIDE if wall.get_center().x < x else wall.position.x - x - BOARD.x - ASIDE
	kit.box(zone.trim, Vector3(4.6, 0.86, 0.14), Vector3(aside, sign_y, BOARD_Z))
	kit.box(DressKit.DARK, Vector3(4.4, 0.68, 0.03), Vector3(aside, sign_y, BOARD_Z + 0.08))
	kit.label(zone.title, Vector3(aside, sign_y, BOARD_Z + 0.11), 0.42, 4.1, zone.light.lightened(0.35))
	kit.beacon(Vector3(0, height + 0.3, -1.05), zone.accent)
	kit.commit(ground)


## `height` over `low`, brought down under every deck that would cross a board at `x`.
static func _under_decks(height: float, x: float, low: float, decks: Array[Rect2]) -> float:
	var sorted := decks.filter(func(deck: Rect2) -> bool: return deck.position.x < x + BOARD.x and deck.end.x > x - BOARD.x)
	sorted.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.y > b.position.y)
	for deck: Rect2 in sorted:
		# From the beam under the deck to the top of its rail.
		var top := deck.position.y - low
		if height + BOARD.y > top - 0.45 and height - BOARD.y < top + 0.75:
			height = top - 0.5 - BOARD.y
	return height
