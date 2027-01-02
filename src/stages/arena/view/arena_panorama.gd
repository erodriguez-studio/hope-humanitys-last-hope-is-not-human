## One window across the back of a boss's room, from just over the floor to just under the roof: a riveted
## steel frame and a single sheet of old glass, struck in the middle but whole.

## Wall left at each end of the room, under the window and over it.
const SIDE := 1.35
const SILL := 0.4
const HEAD := 0.5
const Z := -4.42
## Width of the frame.
const RIM := 0.3
const WindowCrack := preload("crack/window_crack.gd")


## The opening in a room `width` by `height`.
static func hole(width: float, height: float) -> Rect2:
	return Rect2(SIDE, SILL, width - SIDE * 2.0, height - SILL - HEAD)


static func build(kit: DressKit, opening: Rect2) -> void:
	var middle := opening.get_center()
	_glass(kit, opening)
	var steel := kit.zone.trim
	for side: float in [-1.0, 1.0]:
		var x := middle.x + side * (opening.size.x / 2.0 + RIM / 2.0 - 0.05)
		var y := middle.y + side * (opening.size.y / 2.0 + RIM / 2.0 - 0.05)
		kit.box(steel.darkened(0.1), Vector3(RIM, opening.size.y + RIM * 2.0, 0.3), Vector3(x, middle.y, Z), Vector3.ZERO, 0.03)
		kit.box(steel.darkened(0.1), Vector3(opening.size.x + RIM * 2.0, RIM, 0.3), Vector3(middle.x, y, Z), Vector3.ZERO, 0.03)
		# The dark rubber that holds the glass.
		kit.box(DressKit.DARK, Vector3(0.07, opening.size.y, 0.12), Vector3(middle.x + side * (opening.size.x / 2.0 - 0.06), middle.y, Z), Vector3.ZERO, 0.01)
		kit.box(DressKit.DARK, Vector3(opening.size.x, 0.07, 0.12), Vector3(middle.x, middle.y + side * (opening.size.y / 2.0 - 0.06), Z), Vector3.ZERO, 0.01)
		_rivets(kit, Vector3(opening.position.x, y, Z + 0.16), Vector3(opening.end.x, y, Z + 0.16))
		_rivets(kit, Vector3(x, opening.position.y, Z + 0.16), Vector3(x, opening.end.y, Z + 0.16))
		# A bolted plate across each corner.
		for end: float in [-1.0, 1.0]:
			var corner := Vector3(middle.x + side * (opening.size.x / 2.0 + 0.02), middle.y + end * (opening.size.y / 2.0 + 0.02), Z + 0.17)
			kit.slab(steel.lightened(0.08), [Vector2(side * 0.2, end * 0.2), Vector2(-side * 0.62, end * 0.2), Vector2(-side * 0.62, 0),
				Vector2(0, -end * 0.62), Vector2(side * 0.2, -end * 0.62)], 0.05, corner)
			MetalParts.bolts(kit, steel.lightened(0.35), [corner + Vector3(side * 0.08, end * 0.08, 0.04), corner + Vector3(-side * 0.48, end * 0.1, 0.04),
				corner + Vector3(side * 0.1, -end * 0.48, 0.04)], 0.045)
	# The ledge under it, where the light from outside catches.
	kit.box(steel.lightened(0.2), Vector3(opening.size.x + 0.5, 0.1, 0.46), Vector3(middle.x, opening.position.y - 0.02, Z + 0.14), Vector3.ZERO, 0.03)


static func _rivets(kit: DressKit, from: Vector3, to: Vector3) -> void:
	var count := int(from.distance_to(to) / 0.55)
	for index in range(1, count):
		kit.fine.disc(kit.zone.trim.lightened(0.35), 0.035, 0.03, from.lerp(to, float(index) / count), 8)


## A faint tint, slanted glints and the blow that cracked it.
static func _glass(kit: DressKit, opening: Rect2) -> void:
	var middle := opening.get_center()
	var light := kit.zone.light
	kit.pane(Vector3(middle.x, middle.y, Z - 0.02), opening.size, Color(light, 0.05))
	for glint: Vector2 in [Vector2(0.17, 0.5), Vector2(0.21, 0.14), Vector2(0.56, 0.34), Vector2(0.88, 0.2)]:
		kit.pane(Vector3(opening.position.x + opening.size.x * glint.x, middle.y, Z), Vector2(glint.y, opening.size.y * 1.02),
			Color(light.lightened(0.5), 0.06), -0.3)
	# Low enough to clear the board that hangs over it, high enough to clear the desk.
	var blow := Vector2(middle.x, opening.position.y + opening.size.y * 0.54)
	var crack := WindowCrack.new(opening, blow, kit.random)
	crack.position = Vector3(blow.x, blow.y, Z + 0.02)
	kit.root.add_child(crack)
