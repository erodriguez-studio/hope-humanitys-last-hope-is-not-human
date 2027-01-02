class_name LeafParts
## What grew over everything once nobody trimmed it.

const GREENS: Array[Color] = [Color(0.2, 0.33, 0.13), Color(0.28, 0.43, 0.17), Color(0.39, 0.51, 0.2)]
const STEM := Color(0.17, 0.23, 0.1)


## A pointed leaf `long` from its stalk at `at`, turned by `angle` in the plane of the screen.
static func leaf(k: DressKit, at: Vector3, long: float, angle: float, color: Color, tilt: float = 0.0) -> void:
	k.piece.slab(color, PackedVector2Array([Vector2(0, 0), Vector2(long * 0.28, long * 0.2), Vector2(long * 0.66, long * 0.19),
		Vector2(long, 0), Vector2(long * 0.62, -long * 0.17), Vector2(long * 0.25, -long * 0.17)]), 0.014, at, Vector3(tilt, 0, angle), 0.006)
	k.fine.rod(color.darkened(0.3), at + Vector3(0, 0, 0.012), at + Vector3(cos(angle), sin(angle), 0) * long * 0.8 + Vector3(0, 0, 0.012), 0.006, 3)


## A mass of leaves around `at`, darker inside.
static func clump(k: DressKit, at: Vector3, radius: float, count: int) -> void:
	var random := k.random
	# A broken shade behind, so no leaf floats against the sky.
	k.fine.rock(GREENS[0].darkened(0.4), Vector3(radius * 1.0, radius * 0.8, radius * 0.5), at + Vector3(0, -radius * 0.4, -radius * 0.3), random)
	for index in count * 4 / 3:
		var a := random.randf() * TAU
		var out := sqrt(random.randf()) * radius * 0.8
		var spot := at + Vector3(cos(a) * out, sin(a) * out * 0.75, random.randf_range(-0.2, 0.4) * radius)
		var shade := GREENS[clampi(int((spot.y - at.y) / radius * 1.6 + 1.3), 0, 2)]
		leaf(k, spot, random.randf_range(0.14, 0.24), a + random.randf_range(-0.7, 0.7), shade.lightened(random.randf_range(-0.04, 0.06)), random.randf_range(-0.5, 0.5))


## A frond arching from `base` toward `angle`, leaflets down both sides.
static func frond(k: DressKit, base: Vector3, long: float, angle: float, color: Color) -> void:
	var points := [base]
	var spot := base
	var heading := angle
	var side := -1.0 if cos(angle) < 0.0 else 1.0
	for step in 6:
		spot += Vector3(cos(heading), sin(heading), 0) * long / 6.0
		points.append(spot)
		heading -= side * 0.22
	for index in points.size() - 1:
		k.piece.rod(STEM, points[index], points[index + 1], 0.016 - index * 0.0018, 4)
		var along: Vector3 = points[index + 1] - points[index]
		var direction := atan2(along.y, along.x)
		var size := long * 0.19 * (1.0 - index * 0.11)
		for way: float in [-1.0, 1.0]:
			leaf(k, points[index + 1], size, direction + way * 0.9, color.lightened(0.06 if way > 0.0 else -0.03))
	leaf(k, points[-1], long * 0.12, heading, color)


## A creeper hanging from `top`.
static func vine(k: DressKit, top: Vector3, length: float, radius: float = 0.03) -> void:
	var random := k.random
	var points := [top]
	var steps := maxi(2, int(length / 0.22))
	for step in range(1, steps + 1):
		points.append(top + Vector3(sin(step * 1.1 + top.x) * 0.1, -length * step / steps, sin(step * 1.7) * 0.04))
	k.hose(STEM, points, radius * 0.7, 3)
	for index in range(1, points.size()):
		for way: float in [-1.0, 1.0]:
			if random.randf() < 0.7:
				var angle := -PI / 2.0 + way * random.randf_range(0.5, 1.3)
				leaf(k, points[index] + Vector3(0, 0, random.randf_range(0.0, 0.05)), random.randf_range(0.13, 0.23), angle, GREENS[random.randi() % 3], random.randf_range(-0.4, 0.4))
