class_name ScreenParts
## Monitors and panels that still show something. Contents: "code", "bars", "wave", "map", "feed",
## "static", "alert" and "off".

const GLASS := Color(0.02, 0.05, 0.08)


## Bezel, dark glass and what is on it, centred on `at` and `size` wide overall.
static func screen(k: DressKit, at: Vector3, size: Vector2, content: String, ink: Color, casing: Color) -> void:
	k.box(casing, Vector3(size.x, size.y, 0.1), at + Vector3(0, 0, -0.05), Vector3.ZERO, 0.035)
	var view := size - Vector2(0.12, 0.12)
	var front := at + Vector3(0, 0, 0.006)
	k.glow(GLASS if content == "off" else GLASS.lerp(ink, 0.12), Vector3(view.x, view.y, 0.008), front, 1.0)
	var lift := front + Vector3(0, 0, 0.009)
	var random := k.random
	match content:
		"code":
			var rows := maxi(2, int(view.y / 0.1))
			for row in rows - 1:
				var y := view.y / 2.0 - (row + 1) * view.y / rows
				var x := -view.x / 2.0 + 0.04 + (0.08 if row % 4 == 2 else 0.0)
				while x < view.x / 2.0 - 0.1:
					var word := random.randf_range(0.04, 0.22)
					if x + word > view.x / 2.0 - 0.03 or random.randf() < 0.18:
						break
					_mark(k, ink if random.randf() < 0.85 else ink.lightened(0.5), Vector2(word, view.y / rows * 0.34), lift + Vector3(x + word / 2.0, y, 0), 0.85)
					x += word + 0.035
		"bars":
			var count := maxi(3, int(view.x / 0.13))
			var base := -view.y * 0.36
			for index in count:
				var tall := random.randf_range(0.08, view.y * 0.66)
				var x := -view.x / 2.0 + (index + 0.5) * view.x / count
				_mark(k, ink if tall < view.y * 0.5 else ink.lightened(0.45), Vector2(view.x / count * 0.58, tall), lift + Vector3(x, base + tall / 2.0, 0), 0.8)
			_mark(k, ink, Vector2(view.x * 0.94, 0.014), lift + Vector3(0, base - 0.02, 0), 0.9)
		"wave":
			for row in 3:
				_mark(k, ink.darkened(0.6), Vector2(view.x * 0.94, 0.008), lift + Vector3(0, (row - 1) * view.y * 0.25, 0), 0.8)
			var before := Vector3.ZERO
			for step in 25:
				var x := -view.x * 0.46 + view.x * 0.92 * step / 24.0
				var spike := view.y * 0.3 if step % 11 == 6 else 0.0
				var point := lift + Vector3(x, sin(step * 0.9) * view.y * 0.08 + spike + random.randf_range(-0.01, 0.01), 0.006)
				if step > 0:
					k.fine.glow(ink, Vector3(before.distance_to(point), 0.016, 0.006), (before + point) / 2.0, Vector3(0, 0, atan2(point.y - before.y, point.x - before.x)), 1.1)
				before = point
		"map":
			for land in 5:
				var at_land := Vector2(random.randf_range(-0.32, 0.32) * view.x, random.randf_range(-0.3, 0.3) * view.y)
				var points := PackedVector2Array()
				for corner in 7:
					var a := TAU * corner / 7.0
					points.append(at_land + Vector2(cos(a), sin(a)) * random.randf_range(0.06, 0.17) * view.y * 1.4)
				k.fine.slab(ink.darkened(0.55), points, 0.006, lift)
			for line in 3:
				_mark(k, ink.darkened(0.45), Vector2(0.008, view.y * 0.92), lift + Vector3((line - 1) * view.x * 0.27, 0, 0.008), 0.9)
				_mark(k, ink.darkened(0.45), Vector2(view.x * 0.94, 0.008), lift + Vector3(0, (line - 1) * view.y * 0.27, 0.008), 0.9)
			for pin in 4:
				_mark(k, Color(1.0, 0.3, 0.2) if pin < 2 else ink.lightened(0.4), Vector2(0.05, 0.05),
						lift + Vector3(random.randf_range(-0.38, 0.38) * view.x, random.randf_range(-0.35, 0.35) * view.y, 0.016), 1.2)
		"feed":
			# A corridor watched by nobody.
			var vanish := Vector3(random.randf_range(-0.08, 0.08) * view.x, random.randf_range(-0.05, 0.1) * view.y, 0.006)
			for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var end := Vector3(corner.x * view.x * 0.46, corner.y * view.y * 0.46, 0.006)
				k.fine.glow(ink.darkened(0.25), Vector3(vanish.distance_to(end), 0.012, 0.004), lift + (vanish + end) / 2.0, Vector3(0, 0, atan2(end.y - vanish.y, end.x - vanish.x)), 0.9)
			for depth: float in [0.28, 0.55]:
				var reach := Vector2(view.x * 0.46, view.y * 0.46) * depth
				for side: float in [-1.0, 1.0]:
					_mark(k, ink.darkened(0.25), Vector2(reach.x * 2.0, 0.01), lift + vanish + Vector3(0, side * reach.y, 0), 0.9)
					_mark(k, ink.darkened(0.25), Vector2(0.01, reach.y * 2.0), lift + vanish + Vector3(side * reach.x, 0, 0), 0.9)
			_mark(k, Color(1.0, 0.2, 0.15), Vector2(0.045, 0.045), lift + Vector3(-view.x * 0.4, view.y * 0.36, 0.01), 1.3)
		"static":
			for grain in int(view.x * view.y * 90.0):
				_mark(k, ink.lightened(random.randf_range(-0.2, 0.5)), Vector2(random.randf_range(0.02, 0.09), 0.016),
						lift + Vector3(random.randf_range(-0.45, 0.45) * view.x, random.randf_range(-0.45, 0.45) * view.y, 0), 0.6)
		"alert":
			var red := Color(1.0, 0.22, 0.16)
			k.fine.slab(red.darkened(0.15), PackedVector2Array([Vector2(-view.y * 0.24, -view.y * 0.14), Vector2(view.y * 0.24, -view.y * 0.14), Vector2(0, view.y * 0.3)]), 0.006, lift)
			_mark(k, GLASS, Vector2(view.y * 0.045, view.y * 0.14), lift + Vector3(0, view.y * 0.05, 0.008), 1.0)
			_mark(k, GLASS, Vector2(view.y * 0.045, view.y * 0.045), lift + Vector3(0, -view.y * 0.08, 0.008), 1.0)
			for row in 2:
				_mark(k, red, Vector2(view.x * (0.6 - row * 0.2), view.y * 0.05), lift + Vector3(0, -view.y * (0.26 + row * 0.11), 0), 0.9)
	# A corner of light on the glass.
	k.fine.glow(Color(0.5, 0.65, 0.75).lerp(GLASS, 0.72), Vector3(view.x * 0.22, 0.014, 0.004), at + Vector3(-view.x * 0.32, view.y * 0.34, 0.028), Vector3(0, 0, 0.6), 1.0)


static func _mark(k: DressKit, color: Color, size: Vector2, at: Vector3, energy: float) -> void:
	k.fine.glow(color, Vector3(size.x, size.y, 0.006), at, Vector3.ZERO, energy)
