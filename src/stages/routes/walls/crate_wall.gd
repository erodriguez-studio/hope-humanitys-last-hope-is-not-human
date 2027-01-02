class_name CrateWall
## Cargo piled to close the way: crates on pallets, drums among them, straps and a tarp over it all.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var rows := maxi(1, roundi((height - 0.12) / 1.2))
	var tall := (height - 0.12) / rows
	for row in rows:
		var y := row * tall
		var x := 0.0
		while x < width - 0.05:
			var wide := r.randf_range(0.95, 1.7)
			if width - x - wide < 0.8:
				wide = width - x
			var inset := r.randf_range(0.0, 0.07)
			var roll := r.randf()
			if roll < 0.14 and wide > 1.2 and tall > 0.9:
				for drum in 2:
					CargoParts.drum(kit, Vector3(x + wide * (0.27 + drum * 0.46), y + 0.1, front - 0.36),
							[zone.accent.darkened(0.3), zone.trim.lightened(0.1), Color(0.3, 0.36, 0.24)][r.randi_range(0, 2)], minf(0.33, wide * 0.23), tall - 0.14)
			elif roll < 0.3 and tall > 0.9:
				var half := (tall - 0.1) / 2.0
				for layer in 2:
					CargoParts.carton(kit, Vector3(x + wide / 2.0 + r.randf_range(-0.05, 0.05), y + 0.1 + layer * half, front - 0.25 - inset), Vector3(wide - 0.09, half - 0.02, 0.42))
			else:
				kit.crate(Vector3(x + wide / 2.0, y + 0.09, front - 0.37 - inset), Vector3(wide - 0.06, tall - 0.11, 0.62))
			x += wide
		# The pallet under the row.
		var wood := CargoParts.PLANK.darkened(0.12)
		kit.box(wood, Vector3(width, 0.035, 0.12), Vector3(width / 2.0, y + 0.075, front - 0.09), Vector3.ZERO, 0.006)
		var block := 0.14
		while block < width - 0.1:
			kit.box(wood.darkened(0.25), Vector3(0.2, 0.06, 0.1), Vector3(block, y + 0.028, front - 0.1), Vector3.ZERO, 0.006)
			block += 0.62
	var strap := DressKit.HAZARD.darkened(0.35)
	var x := r.randf_range(1.2, 2.6)
	while x < width - 0.6:
		kit.fine.box(strap, Vector3(0.075, height - 0.14, 0.014), Vector3(x, (height - 0.14) / 2.0, front + 0.045), Vector3(0, 0, r.randf_range(-0.02, 0.02)))
		kit.fine.box(MetalParts.STEEL, Vector3(0.12, 0.17, 0.03), Vector3(x, height * r.randf_range(0.35, 0.6), front + 0.055), Vector3.ZERO, 0.02)
		x += r.randf_range(3.2, 4.6)
	for index in int(width / 9.0) + 1:
		var from := r.randf_range(0.4, maxf(width - 3.2, 0.5))
		var wide := minf(r.randf_range(2.0, 2.9), width - from - 0.2)
		var cloth := zone.trim.lerp(Color(0.3, 0.33, 0.22), 0.5)
		var hang := r.randf_range(1.1, 1.8)
		var y := height - 0.14
		var points := [Vector2(from, y), Vector2(from + wide, y), Vector2(from + wide - 0.1, y - hang * 0.62), Vector2(from + wide * 0.74, y - hang * 0.45),
			Vector2(from + wide * 0.5, y - hang), Vector2(from + wide * 0.27, y - hang * 0.66), Vector2(from + 0.14, y - hang * 0.84)]
		kit.slab(cloth, points, 0.04, Vector3(0, 0, front + 0.07), Vector3.ZERO, 0.014)
		for fold: float in [0.27, 0.5, 0.74]:
			kit.fine.box(cloth.darkened(0.3), Vector3(0.025, hang * 0.5, 0.008), Vector3(from + wide * fold, y - hang * 0.3, front + 0.094), Vector3(0, 0, r.randf_range(-0.12, 0.12)))
