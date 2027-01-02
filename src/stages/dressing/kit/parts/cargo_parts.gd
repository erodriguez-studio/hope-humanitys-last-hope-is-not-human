class_name CargoParts
## What was stored and carried: crates, drums, cartons, sacks and suitcases. Each stands on `at`.

const PLANK := Color(0.34, 0.25, 0.15)
const CARDBOARD := Color(0.5, 0.38, 0.24)
const BURLAP := Color(0.55, 0.46, 0.3)
const STENCILS: Array[String] = ["HS-04", "SUPPLY", "FRAGILE", "N-17", "RATIONS", "PARTS"]


## A plank crate: boards, a frame, a brace and iron on the corners.
static func crate(k: DressKit, at: Vector3, size: Vector3) -> void:
	var random := k.random
	var wood := PLANK.lerp(k.zone.trim, random.randf_range(0.0, 0.3)).lightened(random.randf_range(-0.04, 0.08))
	var middle := at + Vector3(0, size.y / 2.0, 0)
	var face := size.z / 2.0
	k.box(wood.darkened(0.45), size - Vector3(0.04, 0.02, 0.04), middle)
	var boards := maxi(3, int(size.x / 0.19))
	var wide := size.x / boards
	for index in boards:
		k.box(wood.lightened(random.randf_range(-0.07, 0.07)), Vector3(wide - 0.018, size.y - 0.04, 0.035), middle + Vector3(-size.x / 2.0 + (index + 0.5) * wide, 0, face - 0.012), Vector3.ZERO, 0.008)
	var rail := minf(0.11, size.y * 0.16)
	for edge: float in [-1.0, 1.0]:
		k.box(wood.lightened(0.14), Vector3(size.x, rail, 0.05), middle + Vector3(0, edge * (size.y - rail) / 2.0, face + 0.014), Vector3.ZERO, 0.012)
		k.box(wood.lightened(0.14), Vector3(rail, size.y - rail * 2.0, 0.05), middle + Vector3(edge * (size.x - rail) / 2.0, 0, face + 0.014), Vector3.ZERO, 0.012)
	var inner := Vector2(size.x - rail * 2.0, size.y - rail * 2.0)
	k.box(wood.lightened(0.07), Vector3(inner.length() * 0.96, rail * 0.85, 0.03), middle + Vector3(0, 0, face + 0.012), Vector3(0, 0, atan2(inner.y, inner.x) * (1.0 if random.randf() < 0.5 else -1.0)), 0.008)
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			var corner := middle + Vector3(x * (size.x / 2.0 - rail / 2.0), y * (size.y / 2.0 - rail / 2.0), face + 0.043)
			k.fine.box(Color(0.2, 0.21, 0.24), Vector3(rail * 1.05, rail * 1.05, 0.012), corner, Vector3.ZERO, 0.004)
			MetalParts.bolts(k, MetalParts.STEEL, [corner + Vector3(0, 0, 0.012)], rail * 0.17)
	# The lid overhangs a touch.
	k.box(wood.lightened(0.1), Vector3(size.x + 0.03, 0.05, size.z + 0.03), at + Vector3(0, size.y - 0.015, 0), Vector3.ZERO, 0.012)
	if random.randf() < 0.6 and size.x > 0.6:
		k.label(STENCILS[random.randi() % STENCILS.size()], middle + Vector3(0, -size.y * 0.16, face + 0.05), size.y * 0.15, size.x * 0.56, Color(0.09, 0.07, 0.05, 0.9))


## A steel drum, standing, or lying with its end to the camera.
static func drum(k: DressKit, at: Vector3, paint: Color, radius: float = 0.3, height: float = 0.92, lying: bool = false) -> void:
	k.piece.rust = 0.22
	if lying:
		k.group(at + Vector3(0, radius, 0), Vector3(PI / 2.0, k.random.randf_range(-0.35, 0.35), 0), func() -> void:
			_drum_body(k, Vector3.ZERO, paint, radius, height)
			# The end that faces out.
			var end := Vector3(0, height / 2.0 + 0.006, 0)
			k.loft(paint.darkened(0.25), [Vector4(0, radius * 0.84, radius * 0.84, 0), Vector4(0.012, radius * 0.84, radius * 0.84, 0)], end, Vector3.ZERO, 18)
			k.fine.cylinder(paint.lightened(0.25), 0.05, 0.03, end + Vector3(radius * 0.42, 0.025, 0.05), Vector3.ZERO, 10)
			k.fine.box(paint.darkened(0.4), Vector3(radius * 1.2, 0.012, 0.03), end + Vector3(0, 0.014, -0.04), Vector3.ZERO, 0.003))
	else:
		k.group(at + Vector3(0, height / 2.0, 0), Vector3.ZERO, func() -> void:
			_drum_body(k, Vector3.ZERO, paint, radius, height)
			k.fine.cylinder(paint.darkened(0.35), radius * 0.84, 0.012, Vector3(0, height / 2.0 + 0.008, 0), Vector3.ZERO, 18)
			k.fine.cylinder(MetalParts.STEEL, 0.045, 0.05, Vector3(radius * 0.45, height / 2.0 + 0.02, radius * 0.2), Vector3.ZERO, 8))
	k.piece.rust = 0.0


static func _drum_body(k: DressKit, at: Vector3, paint: Color, radius: float, height: float) -> void:
	k.cyl(paint, radius, height, at, Vector3.ZERO, 1.0, 20)
	# Rolled hoops and the chimes at both ends.
	for y: float in [-0.49, -0.17, 0.17, 0.49]:
		k.cyl(paint.darkened(0.28) if absf(y) > 0.4 else paint.lightened(0.12), radius + (0.022 if absf(y) > 0.4 else 0.016), 0.04, at + Vector3(0, y * height, 0), Vector3.ZERO, 1.0, 20)
	k.fine.box(Color(0.82, 0.8, 0.7), Vector3(radius * 0.8, height * 0.2, 0.012), at + Vector3(0, 0, radius + 0.002), Vector3.ZERO, 0.002)
	k.fine.box(DressKit.HAZARD, Vector3(height * 0.11, height * 0.11, 0.008), at + Vector3(-radius * 0.2, 0, radius + 0.012), Vector3(0, 0, PI / 4.0), 0.002)
	for line in 2:
		k.fine.box(DressKit.DARK, Vector3(radius * 0.32, 0.018, 0.006), at + Vector3(radius * 0.16, 0.025 - line * 0.055, radius + 0.011), Vector3.ZERO, 0.001)


## A taped cardboard carton with its label.
static func carton(k: DressKit, at: Vector3, size: Vector3, yaw: float = 0.0) -> void:
	var board := CARDBOARD.darkened(k.random.randf_range(0.0, 0.2))
	var lift := k.random.randf_range(0.2, 0.5)
	k.group(at + Vector3(0, size.y / 2.0, 0), Vector3(0, yaw, 0), func() -> void:
		var face := size.z / 2.0 + 0.008
		k.box(board, size, Vector3.ZERO, Vector3.ZERO, 0.025)
		k.fine.box(board.darkened(0.4), Vector3(size.x - 0.04, 0.012, size.z - 0.04), Vector3(0, size.y / 2.0 + 0.004, 0), Vector3.ZERO, 0.002)
		k.fine.box(Color(0.66, 0.54, 0.34), Vector3(size.x * 0.17, size.y * 0.34, 0.012), Vector3(0, size.y * 0.33, face), Vector3.ZERO, 0.002)
		k.fine.box(Color(0.84, 0.82, 0.74), Vector3(size.x * 0.34, size.y * 0.24, 0.012), Vector3(-size.x * lift * 0.5, -size.y * 0.12, face), Vector3.ZERO, 0.002)
		for line in 3:
			k.fine.box(DressKit.DARK, Vector3(size.x * (0.24 - line * 0.05), 0.014, 0.006), Vector3(-size.x * lift * 0.5, -size.y * (0.06 + line * 0.06), face + 0.01), Vector3.ZERO, 0.001)
		# Arrows: this side up.
		for x: float in [0.22, 0.34]:
			k.fine.slab(board.darkened(0.55), PackedVector2Array([Vector2(-0.035, 0), Vector2(0.035, 0), Vector2(0, 0.07)]), 0.008, Vector3(size.x * x, -size.y * 0.2, face))
			k.fine.box(board.darkened(0.55), Vector3(0.02, 0.06, 0.008), Vector3(size.x * x, -size.y * 0.27, face), Vector3.ZERO, 0.002))


## A full sack lying on its side, gathered and tied at one end.
static func sack(k: DressKit, at: Vector3, size: Vector3, color: Color, flip: bool = false) -> void:
	var half := size.y / 2.0
	var deep := size.z / 2.0
	var long := size.x
	var way := -1.0 if flip else 1.0
	k.group(at + Vector3(0, half, 0), Vector3(0, 0, -PI / 2.0 * way), func() -> void:
		k.loft(color, [Vector4(-long * 0.5, half * 0.55, deep * 0.7, 0), Vector4(-long * 0.44, half * 0.95, deep, 0),
			Vector4(-long * 0.1, half * 1.04, deep * 1.04, 0), Vector4(long * 0.22, half * 0.92, deep * 0.94, 0),
			Vector4(long * 0.36, half * 0.5, deep * 0.6, 0), Vector4(long * 0.4, half * 0.14, deep * 0.2, 0),
			Vector4(long * 0.5, half * 0.42, deep * 0.3, 0)], Vector3.ZERO, Vector3.ZERO, 14)
		k.cyl(color.darkened(0.45), half * 0.19, 0.045, Vector3(0, long * 0.4, 0)))
	k.fine.box(color.darkened(0.3), Vector3(long * 0.6, 0.012, 0.008), at + Vector3(-long * 0.1 * way, half * 1.42, deep * 0.9), Vector3.ZERO, 0.001)
	k.fine.box(k.zone.accent.darkened(0.3), Vector3(long * 0.22, half * 0.55, 0.012), at + Vector3(-long * 0.1 * way, half * 0.95, deep * 1.02), Vector3.ZERO, 0.002)


## A suitcase with its handle, straps and corner guards.
static func suitcase(k: DressKit, at: Vector3, size: Vector3, color: Color, lean: float = 0.0) -> void:
	k.group(at, Vector3(0, 0, lean), func() -> void:
		var middle := Vector3(0, size.y / 2.0, 0)
		var face := size.z / 2.0 + 0.006
		k.box(color, size, middle, Vector3.ZERO, 0.07)
		for x: float in [-0.27, 0.27]:
			k.box(color.darkened(0.45), Vector3(0.05, size.y + 0.014, size.z + 0.014), middle + Vector3(size.x * x, 0, 0), Vector3.ZERO, 0.008)
			k.fine.box(MetalParts.BRASS, Vector3(0.07, 0.055, 0.014), middle + Vector3(size.x * x, size.y * 0.18, face + 0.008), Vector3.ZERO, 0.004)
		k.fine.box(color.darkened(0.55), Vector3(size.x - 0.06, 0.012, 0.008), middle + Vector3(0, size.y * 0.3, face), Vector3.ZERO, 0.001)
		for x: float in [-1.0, 1.0]:
			for y: float in [-1.0, 1.0]:
				k.fine.box(color.lightened(0.3), Vector3(0.07, 0.07, 0.016), middle + Vector3(x * (size.x / 2.0 - 0.055), y * (size.y / 2.0 - 0.055), face), Vector3.ZERO, 0.02)
		var top := size.y
		k.path(color.darkened(0.5), [Vector3(-size.x * 0.14, top, 0), Vector3(-size.x * 0.11, top + 0.085, 0),
			Vector3(size.x * 0.11, top + 0.085, 0), Vector3(size.x * 0.14, top, 0)], 0.024))
