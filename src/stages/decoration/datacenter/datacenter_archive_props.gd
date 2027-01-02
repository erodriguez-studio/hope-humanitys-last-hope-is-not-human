class_name DatacenterArchiveProps
## The deep archive: the cart of tape reels and the boxes nobody will ever catalogue.

const TAPE := Color(0.19, 0.12, 0.09)
const PAPER := Color(0.8, 0.78, 0.68)


static func tape_cart(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.14)
	k.shadow(2.0, 0.9)
	for x: float in [-0.82, 0.82]:
		for z: float in [-0.22, 0.22]:
			k.rod(steel, Vector3(x, 0.2, z), Vector3(x, 1.38, z), 0.028)
		VehicleParts.wheel(k, Vector3(x * 0.94, 0.12, 0.26), 0.12, 0.08, steel, 4)
	for y: float in [0.3, 0.84, 1.36]:
		k.box(steel.darkened(0.2), Vector3(1.72, 0.04, 0.52), Vector3(0, y, 0), Vector3.ZERO, 0.01)
		k.box(steel, Vector3(1.74, 0.06, 0.03), Vector3(0, y + 0.02, 0.265), Vector3.ZERO, 0.008)
	k.path(steel, [Vector3(0.82, 1.36, 0.22), Vector3(1.04, 1.52, 0.22), Vector3(1.04, 1.52, -0.22), Vector3(0.82, 1.36, -0.22)], 0.028)
	# Reels on the upper shelves.
	for level in 2:
		for index in 4:
			if level == 1 and r.randf() < 0.25:
				continue
			_reel(k, Vector3(-0.6 + index * 0.4, 0.32 + level * 0.54 + 0.19, 0.08 - (index % 2) * 0.1), 0.19, zone.accent)
	# Cartridges filed underneath the top, spines out.
	var x := -0.72
	while x < 0.72:
		var wide := r.randf_range(0.06, 0.1)
		var tall := r.randf_range(0.2, 0.3)
		var lean := 0.22 if r.randf() < 0.12 else 0.0
		var spine := zone.base.lightened(r.randf_range(0.0, 0.3))
		k.box(spine, Vector3(wide, tall, 0.34), Vector3(x + wide / 2.0, 1.38 + tall / 2.0, -0.02), Vector3(0, 0, lean), 0.012)
		k.fine.box(PAPER, Vector3(wide * 0.6, tall * 0.3, 0.008), Vector3(x + wide / 2.0, 1.38 + tall * 0.62, 0.155), Vector3(0, 0, lean), 0.001)
		x += wide + 0.014 + lean * 0.3


## One spool seen from its face: flange, the tape wound inside and three windows onto it.
static func _reel(k: DressKit, at: Vector3, radius: float, accent: Color) -> void:
	k.disc(MetalParts.STEEL.lightened(0.12), radius, at, 0.055)
	var spin := k.random.randf() * TAU
	for window in 3:
		var points := PackedVector2Array()
		var start := spin + TAU * window / 3.0
		for step in 6:
			var a := start + 1.5 * step / 5.0
			points.append(Vector2(cos(a), sin(a)) * radius * 0.82)
		for step in 4:
			var a := start + 1.5 * (3 - step) / 3.0
			points.append(Vector2(cos(a), sin(a)) * radius * 0.34)
		k.fine.slab(TAPE, points, 0.008, at + Vector3(0, 0, 0.031))
	k.disc(accent.darkened(0.15), radius * 0.24, at + Vector3(0, 0, 0.035), 0.012)
	k.fine.disc(DressKit.DARK, radius * 0.08, 0.02, at + Vector3(0, 0, 0.045), 6)


static func boxes(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(2.3, 1.0)
	var board := Color(0.45, 0.39, 0.29)
	for level in 3:
		for index in 3 - level:
			var at := Vector3(-0.66 + index * 0.52 + level * 0.26, 0.19 + level * 0.37, r.randf_range(-0.07, 0.05))
			_box(k, at, board.darkened(r.randf_range(0.0, 0.22)), r.randf_range(-0.14, 0.14))
	# One that fell and spilled.
	k.group(Vector3(0.93, 0.18, 0.1), Vector3(0, -0.2, -0.32), func() -> void:
		k.box(board, Vector3(0.46, 0.32, 0.46), Vector3.ZERO, Vector3.ZERO, 0.03)
		k.fine.box(DressKit.DARK, Vector3(0.4, 0.02, 0.4), Vector3(0, 0.165, 0)))
	for sheet in 9:
		var at := Vector3(r.randf_range(0.62, 1.2), 0.012 + sheet * 0.006, r.randf_range(0.2, 0.5))
		k.fine.box(PAPER.darkened(r.randf_range(0.0, 0.18)), Vector3(0.2, 0.006, 0.15), at, Vector3(0.5, r.randf() * TAU, 0), 0.001)
	_reel(k, Vector3(-1.06, 0.2, 0.12), 0.2, zone.accent)


static func _box(k: DressKit, at: Vector3, board: Color, yaw: float) -> void:
	var number := "%02d-%03d" % [k.random.randi_range(1, 40), k.random.randi_range(1, 999)]
	var tab: Color = [k.zone.accent, Color(0.7, 0.2, 0.14), Color(0.66, 0.55, 0.2)][k.random.randi_range(0, 2)]
	k.group(at, Vector3(0, yaw, 0), func() -> void:
		k.box(board, Vector3(0.48, 0.32, 0.5), Vector3.ZERO, Vector3.ZERO, 0.02)
		k.box(board.lightened(0.13), Vector3(0.52, 0.09, 0.54), Vector3(0, 0.15, 0), Vector3.ZERO, 0.018)
		k.fine.box(DressKit.DARK, Vector3(0.14, 0.035, 0.012), Vector3(0, 0.06, 0.255), Vector3.ZERO, 0.012)
		k.fine.box(PAPER, Vector3(0.26, 0.12, 0.01), Vector3(-0.04, -0.05, 0.255), Vector3.ZERO, 0.002)
		k.label(number, Vector3(-0.04, -0.035, 0.263), 0.05, 0.22, Color(0.1, 0.1, 0.14))
		k.fine.box(DressKit.DARK, Vector3(0.18, 0.012, 0.004), Vector3(-0.04, -0.08, 0.262), Vector3.ZERO, 0.001)
		k.fine.box(tab, Vector3(0.05, 0.12, 0.01), Vector3(0.17, -0.05, 0.256), Vector3.ZERO, 0.002))
