class_name PerimeterBarrierProps
## What stops a vehicle: the concrete barriers, the steel hedgehogs and the checkpoint booth.


static func jersey(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(2.7, 1.0)
	for x: float in [-0.66, 0.66]:
		var stone := zone.base.lightened(r.randf_range(0.14, 0.24))
		var chip := r.randf_range(0.0, 0.14)
		k.slab(stone, [Vector2(x - 0.62, 0), Vector2(x - 0.62, 0.2), Vector2(x - 0.4, 0.36), Vector2(x - 0.32, 0.9 - chip),
			Vector2(x - 0.2, 0.93), Vector2(x + 0.32, 0.93), Vector2(x + 0.4, 0.36), Vector2(x + 0.62, 0.2), Vector2(x + 0.62, 0)], 0.56, Vector3.ZERO, Vector3.ZERO, 0.045)
		# The drain slot and the lifting loops.
		k.fine.box(DressKit.DARK, Vector3(0.34, 0.07, 0.012), Vector3(x, 0.035, 0.283), Vector3.ZERO, 0.02)
		for side: float in [-0.18, 0.18]:
			k.ring(DressKit.RUST, Vector3(x + side, 0.95, 0), 0.055, 0.016, 10)
		k.hazard(Vector3(x, 0.66, 0.29), 0.54, 0.15)
		k.label("SEC-%d" % r.randi_range(1, 9), Vector3(x, 0.45, 0.295), 0.11, 0.46, Color(0.13, 0.11, 0.1, 0.85))
		var crack := Vector3(x + r.randf_range(-0.3, 0.3), 0.93, 0.288)
		for step in 3:
			var next := crack + Vector3(r.randf_range(-0.09, 0.09), -r.randf_range(0.08, 0.16), 0)
			k.fine.rod(stone.darkened(0.45), crack, next, 0.008, 3)
			crack = next
	for pebble in 7:
		var size := r.randf_range(0.06, 0.13)
		k.piece.rock(zone.base.lightened(0.1), Vector3(size * 1.4, size, size), Vector3(r.randf_range(-1.35, 1.35), 0, r.randf_range(0.34, 0.5)), r)


static func tank_trap(k: DressKit) -> void:
	var r := k.random
	var iron := DressKit.RUST.darkened(0.12)
	k.shadow(2.4, 1.1)
	k.piece.rust = 0.4
	for x: float in [-0.6, 0.62]:
		var centre := Vector3(x, 0.54, r.randf_range(-0.08, 0.08))
		var spin := r.randf_range(-0.25, 0.25)
		var turned := Basis.from_euler(Vector3(0, spin, 0))
		for along: Vector3 in [Vector3(0.7, 0.71, 0.1), Vector3(-0.7, 0.71, 0.05), Vector3(0.14, 0.45, 0.88)]:
			var way := turned * along.normalized()
			var reach := 0.76 if way.y > 0.6 else 0.62
			_beam(k, centre - way * reach, centre + way * reach, iron)
		k.disc(iron.darkened(0.25), 0.17, centre + Vector3(0, 0, 0.16), 0.09)
		MetalParts.bolts(k, MetalParts.STEEL.darkened(0.2), [centre + Vector3(-0.07, 0.05, 0.21), centre + Vector3(0.07, 0.05, 0.21), centre + Vector3(0, -0.08, 0.21)], 0.028)
	k.piece.rust = 0.0
	MetalParts.chain(k, MetalParts.STEEL.darkened(0.25), Vector3(0.0, 0.62, 0.2), 0.56, 0.11)


## An I beam from one point to another.
static func _beam(k: DressKit, from: Vector3, to: Vector3, color: Color) -> void:
	var span := to - from
	var length := span.length()
	k.group((from + to) / 2.0, Basis(Quaternion(Vector3.RIGHT, span / length)).get_euler(), func() -> void:
		for side: float in [-0.068, 0.068]:
			k.box(color.lightened(0.08), Vector3(length, 0.035, 0.17), Vector3(0, side, 0), Vector3.ZERO, 0.008)
		k.box(color.darkened(0.2), Vector3(length, 0.12, 0.05), Vector3.ZERO, Vector3.ZERO, 0.006))


static func booth(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var armor := zone.trim
	var x := -0.42
	k.shadow(2.8, 1.2)
	k.box(zone.base.lightened(0.1), Vector3(1.78, 0.14, 1.04), Vector3(x, 0.07, 0), Vector3.ZERO, 0.035)
	k.box(armor, Vector3(1.6, 0.92, 0.86), Vector3(x, 0.6, -0.02), Vector3.ZERO, 0.04)
	for side: float in [-0.39, 0.39]:
		MetalParts.panel(k, armor.lightened(0.09), Vector2(0.7, 0.66), Vector3(x + side, 0.56, 0.44))
	k.hazard(Vector3(x, 0.99, 0.44), 1.56, 0.13)
	# The window, the desk light and whoever is no longer at it.
	k.fine.box(zone.light.darkened(0.74), Vector3(1.52, 0.82, 0.04), Vector3(x, 1.5, -0.34))
	k.box(armor.darkened(0.3), Vector3(0.34, 0.5, 0.1), Vector3(x + 0.3, 1.34, -0.24), Vector3.ZERO, 0.08)
	k.group(Vector3(x - 0.3, 1.34, -0.12), Vector3(0, 0.2, 0), func() -> void:
		ScreenParts.screen(k, Vector3.ZERO, Vector2(0.44, 0.34), "feed", zone.light, armor.darkened(0.3)))
	k.pane(Vector3(x, 1.5, 0.4), Vector2(1.5, 0.84), Color(0.55, 0.75, 0.9, 0.12))
	k.pane(Vector3(x - 0.42, 1.5, 0.41), Vector2(0.13, 0.82), Color(0.85, 0.93, 1.0, 0.16), -0.42)
	k.pane(Vector3(x - 0.22, 1.5, 0.41), Vector2(0.045, 0.82), Color(0.85, 0.93, 1.0, 0.12), -0.42)
	for post: float in [-0.76, 0.0, 0.76]:
		k.box(armor.darkened(0.14), Vector3(0.09, 0.9, 0.9), Vector3(x + post, 1.5, -0.02), Vector3.ZERO, 0.015)
	k.box(armor.lightened(0.14), Vector3(1.66, 0.08, 0.96), Vector3(x, 1.08, 0), Vector3.ZERO, 0.018)
	k.box(zone.base.lightened(0.04), Vector3(1.94, 0.2, 1.08), Vector3(x, 2.05, 0), Vector3.ZERO, 0.06)
	k.glow(zone.light, Vector3(1.1, 0.045, 0.05), Vector3(x, 1.92, 0.36), 1.3)
	MetalParts.nameplate(k, "CHECKPOINT %d" % r.randi_range(2, 8), Vector3(x, 2.05, 0.55), Vector2(0.9, 0.13))
	# A searchlight and a whip aerial on the roof.
	k.rod(armor, Vector3(x - 0.62, 2.14, 0), Vector3(x - 0.62, 2.3, 0), 0.035)
	k.group(Vector3(x - 0.62, 2.36, 0.04), Vector3(0.2, -0.5, 0), func() -> void:
		k.cyl(armor.darkened(0.2), 0.13, 0.22, Vector3.ZERO, Vector3(PI / 2.0, 0, 0))
		VehicleParts.light(k, Vector3(0, 0, 0.12), 0.08, zone.light, true))
	k.rod(DressKit.DARK.lightened(0.1), Vector3(x + 0.7, 2.14, -0.2), Vector3(x + 0.82, 2.9, -0.25), 0.012)
	# The boom, raised and left that way.
	var post := Vector3(0.66, 0, 0.3)
	k.box(DressKit.HAZARD.darkened(0.1), Vector3(0.26, 0.9, 0.3), post + Vector3(0, 0.45, 0), Vector3.ZERO, 0.045)
	k.box(armor.darkened(0.2), Vector3(0.34, 0.08, 0.38), post + Vector3(0, 0.93, 0), Vector3.ZERO, 0.02)
	k.group(post + Vector3(0, 0.76, 0.2), Vector3(0, 0, r.randf_range(0.9, 1.08)), func() -> void:
		for index in 6:
			k.box(Color(0.82, 0.8, 0.74) if index % 2 == 0 else Color(0.72, 0.14, 0.1), Vector3(0.27, 0.09, 0.06), Vector3(0.14 + index * 0.27, 0, 0), Vector3.ZERO, 0.012)
		k.box(DressKit.DARK.lightened(0.12), Vector3(0.3, 0.19, 0.11), Vector3(-0.2, 0, 0), Vector3.ZERO, 0.03)
		k.disc(MetalParts.STEEL, 0.07, Vector3(0, 0, 0.05), 0.06))
	k.fine.glow(PerimeterProps.EYE, Vector3(0.06, 0.06, 0.012), post + Vector3(0, 0.3, 0.158), Vector3.ZERO, 1.3)
	k.lamp(Vector3(x, 1.7, 0.8), zone.light, 1.6, 4.0)
