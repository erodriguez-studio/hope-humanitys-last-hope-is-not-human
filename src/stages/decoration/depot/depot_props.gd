class_name DepotProps
## Stage 03, the supply center: the dock, the tall shelves, the silos and the cold store.


static func layers() -> Dictionary:
	return {
		"near": [["pallet", 2.2], ["crates", 2.4], ["barrels", 2.2], ["forklift", 2.8], ["sacks", 2.2], ["handcart", 1.8], ["water_tank", 2.0]],
		"indoor": [["pallet", 2.2], ["crates", 2.4], ["sacks", 2.2], ["handcart", 1.8], ["barrels", 2.2]],
		"wall": [["shelving", 3.6], ["shelving", 3.6], ["shelving", 3.6], ["vent", 1.7], ["panel_box", 1.8]],
		"hang": ["chain_hook", "pipe_hang", "cables"],
		"edge": "low_wall",
		"lamp": "post_lamp",
	}


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"forklift":
			_forklift(k)
		"sacks":
			_sacks(k)
		"handcart":
			_handcart(k)
		"water_tank":
			_water_tank(k)
		"shelving":
			_shelving(k)
		_:
			CommonProps.build(kind, k)


static func _forklift(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := DressKit.HAZARD.darkened(0.1)
	var iron := DressKit.DARK.lightened(0.14)
	k.shadow(3.2, 1.3)
	k.piece.rust = 0.18
	# Body with its wheel wells, and the rounded counterweight behind.
	k.slab(paint, [Vector2(-0.98, 0.34), Vector2(-0.98, 0.9), Vector2(0.5, 0.9), Vector2(0.56, 0.72), Vector2(0.56, 0.34),
		Vector2(0.52, 0.34), Vector2(0.44, 0.6), Vector2(0.12, 0.6), Vector2(0.04, 0.34), Vector2(-0.52, 0.34), Vector2(-0.6, 0.6), Vector2(-0.92, 0.6)], 0.82, Vector3.ZERO, Vector3.ZERO, 0.02)
	k.slab(paint.darkened(0.18), [Vector2(-1.16, 0.44), Vector2(-1.22, 0.86), Vector2(-1.12, 1.2), Vector2(-0.88, 1.32), Vector2(-0.52, 1.28), Vector2(-0.5, 0.9), Vector2(-0.98, 0.9), Vector2(-0.98, 0.5)], 0.86, Vector3.ZERO, Vector3.ZERO, 0.05)
	k.piece.rust = 0.0
	k.hazard(Vector3(-0.86, 1.02, 0.445), 0.5, 0.14)
	MetalParts.louvres(k, paint.darkened(0.3), Vector3(-0.2, 0.62, 0.42), Vector2(0.42, 0.3), 0.06)
	# Seat, wheel and the levers.
	k.box(iron, Vector3(0.36, 0.12, 0.46), Vector3(-0.3, 0.98, 0), Vector3.ZERO, 0.05)
	k.box(iron, Vector3(0.12, 0.46, 0.46), Vector3(-0.5, 1.24, 0), Vector3(0, 0, 0.14), 0.05)
	k.rod(iron, Vector3(0.34, 0.9, 0.1), Vector3(0.16, 1.24, 0.14), 0.035, 8)
	k.ring(DressKit.DARK, Vector3(0.14, 1.27, 0.18), 0.13, 0.022, 16)
	for lever in 2:
		k.rod(MetalParts.STEEL, Vector3(0.32 + lever * 0.08, 0.9, 0.3), Vector3(0.3 + lever * 0.12, 1.14, 0.32), 0.014, 5)
		k.ball(Color(0.72, 0.14, 0.1), 0.028, Vector3(0.3 + lever * 0.12, 1.14, 0.32))
	# Guard over the driver.
	for x: float in [-0.56, 0.42]:
		for z: float in [-0.34, 0.34]:
			k.rod(iron, Vector3(x, 0.9, z), Vector3(x * 0.94, 2.02, z), 0.038, 8)
	k.box(iron, Vector3(1.1, 0.07, 0.82), Vector3(-0.07, 2.05, 0), Vector3.ZERO, 0.02)
	for slat in 5:
		k.fine.box(iron.lightened(0.12), Vector3(0.05, 0.03, 0.78), Vector3(-0.47 + slat * 0.2, 2.1, 0))
	k.cyl(DressKit.HAZARD, 0.075, 0.1, Vector3(-0.1, 2.14, 0.1))
	k.glow(Color(1.0, 0.6, 0.1), Vector3(0.08, 0.07, 0.09), Vector3(-0.1, 2.2, 0.1), 1.5)
	# Mast: two channels, the lift chains and the carriage with its forks.
	for z: float in [-0.3, 0.3]:
		k.box(iron.lightened(0.08), Vector3(0.1, 2.28, 0.1), Vector3(0.66, 1.3, z), Vector3.ZERO, 0.012)
		k.box(iron.lightened(0.2), Vector3(0.05, 2.0, 0.05), Vector3(0.74, 1.24, z), Vector3.ZERO, 0.008)
	for y: float in [0.5, 1.5, 2.42]:
		k.box(iron.lightened(0.08), Vector3(0.09, 0.09, 0.66), Vector3(0.66, y, 0))
	MetalParts.chain(k, MetalParts.STEEL.darkened(0.2), Vector3(0.72, 2.36, 0.14), 1.7, 0.11)
	MetalParts.piston(k, iron.lightened(0.15), Vector3(0.58, 0.4, 0.0), Vector3(0.64, 1.7, 0.0), 0.06)
	var lift := r.randf_range(0.14, 0.5)
	k.box(iron, Vector3(0.09, 0.56, 0.74), Vector3(0.82, lift + 0.26, 0), Vector3.ZERO, 0.015)
	for z: float in [-0.24, 0.24]:
		k.slab(MetalParts.STEEL.darkened(0.25), [Vector2(0.84, lift - 0.02), Vector2(0.84, lift + 0.6), Vector2(0.94, lift + 0.6), Vector2(0.94, lift + 0.08), Vector2(1.66, lift + 0.035), Vector2(1.66, lift - 0.02)], 0.13, Vector3(0, 0, z), Vector3.ZERO, 0.01)
	if lift > 0.3:
		k.crate(Vector3(1.28, lift + 0.08, 0), Vector3(0.62, 0.5, 0.6))
	VehicleParts.wheel(k, Vector3(-0.74, 0.3, 0.46), 0.3, 0.24, paint.darkened(0.05))
	VehicleParts.wheel(k, Vector3(0.28, 0.33, 0.46), 0.33, 0.26, paint.darkened(0.05))
	VehicleParts.light(k, Vector3(0.52, 0.86, 0.44), 0.06, zone.light, true)
	VehicleParts.light(k, Vector3(-1.14, 0.74, 0.45), 0.045, Color(1.0, 0.2, 0.14), false)
	k.label("LIFT %d" % r.randi_range(2, 14), Vector3(-0.18, 0.84, 0.425), 0.12, 0.5, Color(0.1, 0.09, 0.06))


static func _sacks(k: DressKit) -> void:
	var r := k.random
	k.shadow(2.3, 1.0)
	for level in 3:
		for index in 3 - level:
			var x := -0.68 + index * 0.68 + level * 0.34
			CargoParts.sack(k, Vector3(x + r.randf_range(-0.03, 0.03), level * 0.3, r.randf_range(-0.06, 0.06)), Vector3(0.7, 0.33, 0.56),
					CargoParts.BURLAP.darkened(r.randf_range(0.0, 0.22)), r.randf() < 0.5)
	# One split open where it fell.
	CargoParts.sack(k, Vector3(0.86, 0, 0.42), Vector3(0.52, 0.22, 0.4), CargoParts.BURLAP.darkened(0.12))
	for grain in 46:
		var spread := r.randf_range(0.0, 1.0)
		k.fine.box(Color(0.74, 0.6, 0.3).darkened(r.randf_range(0.0, 0.25)), Vector3(0.035, 0.022, 0.035),
				Vector3(0.56 - spread * 0.5 + r.randf_range(-0.08, 0.08), 0.012 + (1.0 - spread) * r.randf_range(0.0, 0.08), 0.5 + r.randf_range(-0.14, 0.14)), Vector3(0, r.randf(), 0))


static func _handcart(k: DressKit) -> void:
	var zone := k.zone
	var frame := zone.accent.darkened(0.3)
	k.shadow(1.8, 0.9)
	# A sack truck, loaded and left standing.
	for z: float in [-0.26, 0.26]:
		k.path(frame, [Vector3(0.42, 0.1, z), Vector3(-0.3, 0.14, z), Vector3(-0.46, 1.2, z), Vector3(-0.56, 1.34, z)], 0.032)
		k.fine.cylinder(DressKit.DARK.lightened(0.06), 0.045, 0.2, Vector3(-0.6, 1.39, z), Vector3(0, 0, 0.75), 10)
	for y: float in [0.45, 0.78, 1.1]:
		k.rod(frame.darkened(0.15), Vector3(-0.3 - (y - 0.14) * 0.15, y, -0.26), Vector3(-0.3 - (y - 0.14) * 0.15, y, 0.26), 0.022, 6)
	k.box(MetalParts.STEEL.darkened(0.2), Vector3(0.66, 0.045, 0.6), Vector3(0.14, 0.11, 0), Vector3.ZERO, 0.01)
	k.group(Vector3(0.14, 0.135, 0), Vector3(0, 0, 0.09), func() -> void:
		k.crate(Vector3.ZERO, Vector3(0.62, 0.46, 0.56))
		CargoParts.carton(k, Vector3(-0.02, 0.46, 0), Vector3(0.5, 0.36, 0.48), 0.12))
	k.path(DressKit.HAZARD.darkened(0.2), [Vector3(-0.34, 0.66, 0.34), Vector3(0.12, 0.68, 0.36), Vector3(0.46, 0.5, 0.33)], 0.018)
	VehicleParts.wheel(k, Vector3(-0.34, 0.2, 0.38), 0.2, 0.12, MetalParts.STEEL, 5)


static func _water_tank(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var blue := Color(0.27, 0.42, 0.52)
	k.shadow(2.0, 1.0)
	for x: float in [-0.5, 0.5]:
		k.slab(zone.trim.darkened(0.3), [Vector2(-0.14, 0), Vector2(-0.1, 0.62), Vector2(0.1, 0.62), Vector2(0.14, 0)], 0.76, Vector3(x, 0, 0))
		k.box(zone.base, Vector3(0.4, 0.07, 0.86), Vector3(x, 0.035, 0))
		# The strap that holds the tank down.
		k.cyl(zone.trim.lightened(0.05), 0.58, 0.07, Vector3(x, 1.06, 0), Vector3(0, 0, PI / 2.0), 1.0, 20)
	k.rod(zone.trim.darkened(0.2), Vector3(-0.5, 0.3, 0.36), Vector3(0.5, 0.6, 0.36), 0.025, 6)
	k.piece.rust = 0.18
	k.loft(blue, [Vector4(-0.88, 0.24, 0.24, 0), Vector4(-0.82, 0.45, 0.45, 0), Vector4(-0.68, 0.55, 0.55, 0), Vector4(0.68, 0.55, 0.55, 0), Vector4(0.82, 0.45, 0.45, 0), Vector4(0.88, 0.24, 0.24, 0)],
			Vector3(0, 1.06, 0), Vector3(0, 0, PI / 2.0), 20)
	k.piece.rust = 0.0
	for x: float in [-0.68, 0.0, 0.68]:
		k.cyl(blue.darkened(0.2), 0.562, 0.035, Vector3(x, 1.06, 0), Vector3(0, 0, PI / 2.0), 1.0, 20)
	k.cyl(blue.darkened(0.25), 0.16, 0.12, Vector3(-0.3, 1.64, 0))
	k.cyl(zone.trim.lightened(0.2), 0.19, 0.05, Vector3(-0.3, 1.71, 0))
	k.path(zone.trim.lightened(0.15), [Vector3(0.38, 1.6, 0), Vector3(0.38, 1.86, 0), Vector3(0.68, 1.86, 0)], 0.045)
	k.label("WATER", Vector3(-0.22, 1.14, 0.565), 0.2, 0.66, Color(0.9, 0.93, 0.95))
	k.label("%d L  POTABLE?" % (r.randi_range(4, 9) * 100), Vector3(-0.22, 0.9, 0.555), 0.09, 0.66, Color(0.82, 0.86, 0.9, 0.85))
	MetalParts.gauge(k, Vector3(0.42, 1.12, 0.56), 0.1, r.randf())
	k.rod(zone.trim, Vector3(0.64, 0.56, 0.2), Vector3(0.64, 0.56, 0.5), 0.05, 10)
	k.rod(zone.trim, Vector3(0.64, 0.56, 0.5), Vector3(0.64, 0.36, 0.5), 0.045, 10)
	MetalParts.valve_wheel(k, Color(0.72, 0.14, 0.1), Vector3(0.64, 0.56, 0.58), 0.11)
	k.fine.cylinder(Color(0.24, 0.42, 0.55).lightened(0.25), 0.26, 0.008, Vector3(0.66, 0.006, 0.6), Vector3.ZERO, 14)


static func _shelving(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var upright := zone.accent.darkened(0.35)
	var deck := zone.trim.lightened(0.05)
	for x: float in [-1.7, 0.0, 1.7]:
		k.box(upright, Vector3(0.11, 4.5, 0.09), Vector3(x, 2.25, 0.24), Vector3.ZERO, 0.012)
		k.box(upright.darkened(0.25), Vector3(0.11, 4.5, 0.09), Vector3(x, 2.25, -0.22), Vector3.ZERO, 0.012)
		var hole := 0.12
		while hole < 4.4:
			k.fine.box(DressKit.DARK, Vector3(0.03, 0.055, 0.008), Vector3(x, hole, 0.29))
			hole += 0.19
		k.box(zone.base, Vector3(0.2, 0.03, 0.62), Vector3(x, 0.015, 0))
	# Cross bracing at the back.
	for x: float in [-1.7, 0.0]:
		k.rod(upright.darkened(0.3), Vector3(x, 0.3, -0.24), Vector3(x + 1.7, 3.75, -0.24), 0.02, 5)
		k.rod(upright.darkened(0.3), Vector3(x + 1.7, 0.3, -0.24), Vector3(x, 3.75, -0.24), 0.02, 5)
	for level in 4:
		var y := 0.3 + level * 1.15
		k.box(deck.darkened(0.2), Vector3(3.5, 0.04, 0.52), Vector3(0, y, 0), Vector3.ZERO, 0.008)
		k.box(upright.lightened(0.1), Vector3(3.5, 0.09, 0.04), Vector3(0, y, 0.28), Vector3.ZERO, 0.01)
		MetalParts.nameplate(k, "%s-%02d" % [["A", "B", "C", "D"][level], r.randi_range(1, 40)], Vector3(r.randf_range(-1.2, 1.2), y, 0.305), Vector2(0.26, 0.075))
		var x := -1.55
		var top := y + 0.02
		while x < 1.35:
			var wide := r.randf_range(0.34, 0.66)
			if x + wide > 1.62:
				break
			var middle := x + wide / 2.0
			# Keep clear of the middle upright.
			if absf(middle) > wide / 2.0 + 0.05:
				match r.randi_range(0, 6):
					0, 1:
						var tall := r.randf_range(0.34, 0.66)
						CargoParts.carton(k, Vector3(middle, top, 0.02), Vector3(wide - 0.06, tall, 0.38), r.randf_range(-0.08, 0.08))
						if tall < 0.46 and r.randf() < 0.6:
							CargoParts.carton(k, Vector3(middle, top + tall, 0.0), Vector3(wide * 0.66, 0.3, 0.34), r.randf_range(-0.15, 0.15))
					2:
						k.crate(Vector3(middle, top, 0.0), Vector3(wide - 0.06, r.randf_range(0.4, 0.7), 0.4))
					3:
						for slot in 2:
							CargoParts.drum(k, Vector3(x + wide * (0.27 + slot * 0.46), top, 0.02), [zone.accent.darkened(0.4), zone.trim, Color(0.3, 0.16, 0.11)][r.randi_range(0, 2)], wide * 0.21, 0.55)
					4:
						for roll in 3:
							var spot := Vector3(middle + (roll - 1) * wide * 0.28 if roll < 2 else middle - wide * 0.14, top + 0.12 + (0.2 if roll == 2 else 0.0), 0.02)
							k.cyl([Color(0.3, 0.36, 0.42), Color(0.5, 0.44, 0.3)][roll % 2], wide * 0.13, 0.42, spot, Vector3(PI / 2.0, 0, 0), 1.0, 12)
							k.disc(DressKit.DARK, wide * 0.045, spot + Vector3(0, 0, 0.215), 0.02)
					5:
						CargoParts.sack(k, Vector3(middle, top, 0.02), Vector3(wide - 0.08, 0.3, 0.38), CargoParts.BURLAP.darkened(r.randf_range(0.0, 0.2)))
			x += wide + 0.03
