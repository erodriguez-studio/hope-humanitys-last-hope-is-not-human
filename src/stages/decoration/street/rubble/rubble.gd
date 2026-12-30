class_name Rubble
## A heap of fallen masonry: broken slabs, chunks and bent rebar, resting on the floor.

const STONES: Array[Color] = [Color(0.2, 0.21, 0.31), Color(0.15, 0.16, 0.26), Color(0.25, 0.25, 0.34), Color(0.22, 0.13, 0.13)]
const REBAR := Color(0.34, 0.16, 0.09)


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.2, 1.7), Vector3.ZERO)
	var heap := Sculpt.new()
	for index in 3:
		var long := random.randf_range(0.3, 0.55) * width
		var thick := random.randf_range(0.16, 0.26) * height
		var roll := random.randf_range(0.15, 0.6) * (1.0 if index % 2 == 0 else -1.0)
		var points := _broken(long, thick, random)
		# Set down on its lowest corner.
		var lowest := INF
		for point in points:
			lowest = minf(lowest, point.rotated(roll).y)
		var x := (index - 1) * width * 0.24 + random.randf_range(-0.1, 0.1)
		heap.slab(STONES[index], points, random.randf_range(0.35, 0.65), Vector3(x, -lowest - 0.03, random.randf_range(-0.25, 0.15)), Vector3(0, random.randf_range(-0.3, 0.3), roll), 0.035)
	for index in 14:
		var x := random.randf_range(-0.48, 0.48) * width
		var size := random.randf_range(0.14, 0.42) * (1.0 - absf(x) / width)
		var rise := maxf(0.0, random.randf_range(-0.2, 0.3) * height * (1.0 - absf(x) * 2.0 / width))
		heap.rock(STONES[random.randi_range(0, 3)], Vector3(size * 1.3, size * 0.85, size), Vector3(x, rise - 0.03, random.randf_range(-0.35, 0.4)), random)
	for index in 16:
		var size := random.randf_range(0.04, 0.11)
		heap.rock(STONES[random.randi_range(0, 3)], Vector3(size, size * 0.7, size), Vector3(random.randf_range(-0.6, 0.6) * width, -0.01, random.randf_range(0.0, 0.7)), random)
	for index in 4:
		var from := Vector3(random.randf_range(-0.3, 0.3) * width, height * random.randf_range(0.15, 0.4), random.randf_range(-0.2, 0.3))
		var mid := from + Vector3(random.randf_range(-0.3, 0.3), height * random.randf_range(0.25, 0.5), 0)
		var end := mid + Vector3(random.randf_range(-0.35, 0.35), random.randf_range(-0.05, 0.2), 0)
		heap.path(REBAR, PackedVector3Array([from, mid, end]), 0.016)
	heap.commit(root, root.position.y)


## A slab snapped off at both ends.
static func _broken(long: float, thick: float, random: RandomNumberGenerator) -> PackedVector2Array:
	var half := long / 2.0
	return PackedVector2Array([
		Vector2(-half, 0), Vector2(-half - random.randf_range(0.02, 0.12), thick * 0.45), Vector2(-half + random.randf_range(0.0, 0.15), thick),
		Vector2(half * random.randf_range(0.5, 0.9), thick), Vector2(half + random.randf_range(0.0, 0.1), thick * 0.55),
		Vector2(half - random.randf_range(0.02, 0.14), thick * 0.3), Vector2(half, 0)])
