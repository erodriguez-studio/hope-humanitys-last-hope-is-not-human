## The board of the city's grid: a line down the middle and the shelters it feeds, six over it and six under.
## Its lines are dead until the hall has current, and then light up one after another; one never does.

const PowerMotion := preload("motion/power_motion.gd")
const SIZE := Vector2(7.9, 2.3)
const TILE := 0.38
const FEEDS := 6
const PITCH := 1.12
## Where a line meets its shelter, over and under the middle one.
const REACH := 0.62
const FACE := 0.1
## The shelter cut off for good, and where the plate came off the board.
const LOST := 9
const HOLE := Rect2(2.5, -1.0, 1.15, 0.85)
const LINE := Color(1.0, 0.7, 0.16)
const FAULT := Color(1.0, 0.2, 0.12)


static func build(kit: DressKit, motion: PowerMotion) -> void:
	var zone := kit.zone
	kit.box(zone.trim.darkened(0.1), Vector3(SIZE.x + 0.3, SIZE.y + 0.3, 0.12), Vector3.ZERO, Vector3.ZERO, 0.04)
	kit.box(zone.base.darkened(0.62), Vector3(SIZE.x, SIZE.y, 0.06), Vector3(0, 0, 0.06), Vector3.ZERO, 0.01)
	MetalParts.corners(kit, zone.trim.lightened(0.35), Vector3(0, 0, 0.065), SIZE + Vector2(0.26, 0.26), 0.07, 0.03)
	_tiles(kit)
	_lines(kit, motion)
	_title(kit, motion)
	_torn(kit, motion)


## The mosaic it is made of, a tile missing here and there.
static func _tiles(kit: DressKit) -> void:
	var seam := kit.zone.base.darkened(0.78)
	for column in range(1, int(SIZE.x / TILE) + 1):
		kit.fine.box(seam, Vector3(0.012, SIZE.y, 0.01), Vector3(-SIZE.x / 2.0 + column * TILE, 0, FACE - 0.008), Vector3.ZERO, 0.0)
	for row in range(1, int(SIZE.y / TILE) + 1):
		kit.fine.box(seam, Vector3(SIZE.x, 0.012, 0.01), Vector3(0, -SIZE.y / 2.0 + row * TILE, FACE - 0.008), Vector3.ZERO, 0.0)
	for gone in 9:
		var cell := Vector2(kit.random.randi_range(0, 19), kit.random.randi_range(0, 5))
		kit.fine.box(DressKit.DARK, Vector3(TILE - 0.03, TILE - 0.03, 0.012),
			Vector3(-SIZE.x / 2.0 + (cell.x + 0.5) * TILE, -SIZE.y / 2.0 + (cell.y + 0.5) * TILE, FACE - 0.008), Vector3.ZERO, 0.0)


## The middle line comes on first and then each shelter, from where ARCLIGHT stands to the far end.
static func _lines(kit: DressKit, motion: PowerMotion) -> void:
	_lit(kit, motion, motion.circuit(LINE, 1.7, 0.08), [Rect2(-3.3, -0.035, 6.6, 0.07)])
	for index in FEEDS * 2:
		var x := (index % FEEDS - (FEEDS - 1) / 2.0) * PITCH
		var way := 1.0 if index < FEEDS else -1.0
		if HOLE.has_point(Vector2(x, way * REACH)):
			continue
		var order := 1.0 - (x + 3.0) / 6.0
		var lost := index == LOST
		var light := motion.circuit(FAULT if lost else LINE, 1.7, 0.2 + order * 0.6)
		var node := Rect2(x - 0.2, way * REACH - 0.14, 0.4, 0.28)
		if lost:
			_lit(kit, motion, light, [node])
		else:
			_lit(kit, motion, light, [Rect2(x - 0.025, minf(0.0, way * REACH), 0.05, REACH), Rect2(x - 0.075, way * 0.28 - 0.06, 0.15, 0.12), node])
		kit.fine.box(DressKit.DARK, Vector3(0.33, 0.21, 0.02), Vector3(x, way * REACH, FACE + 0.02), Vector3.ZERO, 0.004)
		kit.label("%02d" % (index + 1), Vector3(x, way * REACH, FACE + 0.034), 0.17, 0.3, Color(0.78, 0.8, 0.74))


## Flat strips of one circuit, in the plane of the board.
static func _lit(kit: DressKit, motion: PowerMotion, material: ShaderMaterial, strips: Array) -> void:
	var b := MeshBuilder.new()
	for strip: Rect2 in strips:
		var middle := strip.get_center()
		b.box(material, Vector3(strip.size.x, strip.size.y, 0.014), MeshBuilder.place(middle.x, middle.y, FACE + 0.005), 0.0)
	var holder := Node3D.new()
	holder.transform = kit.piece.frame
	motion.add_child(holder)
	b.build(holder).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _title(kit: DressKit, motion: PowerMotion) -> void:
	var at := Vector3(-1.9, SIZE.y / 2.0 + 0.32, 0.0)
	kit.box(kit.zone.trim.darkened(0.2), Vector3(3.9, 0.36, 0.12), at, Vector3(0, 0, -0.035), 0.03)
	kit.label("NORTHERN GRID - SHELTERS 01-12", at + Vector3(0, 0, 0.075), 0.2, 3.5, Color(0.9, 0.86, 0.7)).rotation.z = -0.035
	for index in 3:
		_lit(kit, motion, motion.circuit(FAULT if index == 0 else LINE, 1.6, 0.1 + index * 0.25), [Rect2(1.6 + index * 0.42, SIZE.y / 2.0 + 0.24, 0.26, 0.12)])
	kit.box(kit.zone.trim.darkened(0.2), Vector3(1.5, 0.3, 0.08), Vector3(2.15, SIZE.y / 2.0 + 0.3, 0.03), Vector3.ZERO, 0.02)


## Where a plate came off: what is behind it, its wiring out and live.
static func _torn(kit: DressKit, motion: PowerMotion) -> void:
	var middle := HOLE.get_center()
	kit.slab(Color(0.012, 0.013, 0.02), [Vector2(-0.6, -0.4), Vector2(0.52, -0.46), Vector2(0.62, 0.1), Vector2(0.4, 0.44), Vector2(-0.1, 0.36), Vector2(-0.56, 0.42)],
		0.03, Vector3(middle.x, middle.y, FACE + 0.006), Vector3.ZERO, 0.0)
	for index in 4:
		kit.fine.rod(PowerProps.COPPER, Vector3(middle.x - 0.42 + index * 0.27, middle.y - 0.34, FACE + 0.03), Vector3(middle.x - 0.42 + index * 0.27, middle.y + 0.3, FACE + 0.03), 0.018, 5)
	var plate := motion.part(kit, Vector3(middle.x + 0.5, middle.y - 0.34, FACE + 0.05), func(own: DressKit) -> void:
		own.slab(kit.zone.base.darkened(0.5), [Vector2(-0.95, 0.0), Vector2(0.06, 0.05), Vector2(0.02, -0.72), Vector2(-0.5, -0.8), Vector2(-0.98, -0.62)], 0.04))
	plate.rotation.z = 0.5
	motion.sway(plate, Vector3.BACK, motion.values.get("panel_sway", 0.0), 3.8)
	var skins: Array[Color] = [DressKit.DARK, ServerParts.LEAD[0].darkened(0.2), ServerParts.LEAD[1].darkened(0.3)]
	for index in skins.size():
		var wire := motion.part(kit, Vector3(middle.x - 0.35 + index * 0.25, middle.y - 0.2, FACE + 0.06), func(own: DressKit) -> void:
			own.hose(skins[index], [Vector3.ZERO, Vector3(0.05, -0.12, 0.14), Vector3(-0.04, -0.5 - index * 0.12, 0.18), Vector3(0.06, -0.85 - index * 0.16, 0.14)], 0.02))
		motion.sway(wire, Vector3.BACK, motion.values.get("cable_sway", 0.0) * 0.5, 2.7 + index * 0.4)
		if index == 1:
			motion.live_wire(wire, Vector3(0.06, -1.05, 0.16), 1.3)
