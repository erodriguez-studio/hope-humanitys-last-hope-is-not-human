class_name PowerProps
## Stage 02, the power station: transformers, pylons, turbines and the cooling towers.


static func layers() -> Dictionary:
	return {
		"near": [["transformer", 2.8], ["coil", 1.8], ["valve", 2.0], ["cabinet", 1.4], ["cable_reel", 1.6], ["barrels", 2.2]],
		"indoor": [["turbine", 4.2], ["console", 1.9], ["cabinet", 1.4], ["valve", 2.0], ["coil", 1.8]],
		"wall": [["gauges", 2.8], ["panel_box", 1.8], ["pipes", 3.6], ["vent", 1.7], ["switch_arm", 2.4]],
		"hang": ["pipe_hang", "cables", "chain_hook"],
		"edge": "chain",
		"lamp": "flood_lamp",
	}


const COPPER := Color(0.6, 0.33, 0.17)


static func build(kind: String, k: DressKit) -> void:
	match kind:
		"transformer":
			_transformer(k)
		"coil":
			_coil(k)
		"valve":
			_valve(k)
		"turbine":
			_turbine(k)
		"gauges":
			_gauges(k)
		"switch_arm":
			_switch_arm(k)
		_:
			CommonProps.build(kind, k)


## A porcelain insulator: sheds stacked on a rod.
static func _insulator(k: DressKit, at: Vector3, radius: float, count: int) -> void:
	for index in count:
		var wide := radius * (1.0 - index * 0.07)
		k.loft(MetalParts.PORCELAIN, [Vector4(0, wide, wide, 0), Vector4(0.035, wide * 0.9, wide * 0.9, 0), Vector4(0.085, wide * 0.42, wide * 0.42, 0)], at + Vector3(0, index * 0.095, 0), Vector3.ZERO, 14, true)
	k.cyl(MetalParts.BRASS, radius * 0.34, 0.08, at + Vector3(0, count * 0.095 + 0.03, 0), Vector3.ZERO, 1.0, 10)


static func _transformer(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := zone.trim
	k.shadow(2.9, 1.2)
	k.box(zone.base.darkened(0.1), Vector3(2.7, 0.14, 1.1), Vector3(0, 0.07, 0), Vector3.ZERO, 0.03)
	for x: float in [-0.7, 0.7]:
		k.box(DressKit.DARK.lightened(0.14), Vector3(0.18, 0.12, 0.98), Vector3(x, 0.2, 0))
	k.piece.rust = 0.14
	k.box(paint, Vector3(1.46, 1.24, 0.74), Vector3(0, 0.89, 0), Vector3.ZERO, 0.08)
	k.piece.rust = 0.0
	k.box(paint.lightened(0.1), Vector3(1.6, 0.09, 0.86), Vector3(0, 1.55, 0), Vector3.ZERO, 0.025)
	for x in 7:
		MetalParts.bolts(k, paint.lightened(0.35), [Vector3(-0.72 + x * 0.24, 1.55, 0.44)], 0.022)
	# Radiator banks, on their two headers.
	for side: float in [-1.0, 1.0]:
		for y: float in [0.45, 1.34]:
			k.rod(paint.darkened(0.3), Vector3(side * 0.7, y, 0.12), Vector3(side * 1.22, y, 0.12), 0.06, 10)
		for fin in 7:
			k.box(paint.darkened(0.1 if fin % 2 == 0 else 0.24), Vector3(0.055, 1.12, 0.5), Vector3(side * (0.83 + fin * 0.068), 0.9, 0.08), Vector3(0, side * -0.12, 0), 0.014)
	# Bushings and the bars that leave them.
	for x: float in [-0.5, 0.0, 0.5]:
		k.cyl(paint.darkened(0.2), 0.14, 0.08, Vector3(x, 1.64, 0))
		_insulator(k, Vector3(x, 1.68, 0), 0.13, 4)
	k.path(COPPER, [Vector3(-0.5, 2.14, 0), Vector3(-0.25, 1.98, 0.14), Vector3(0.0, 2.14, 0)], 0.022)
	k.path(COPPER, [Vector3(0.0, 2.14, 0), Vector3(0.25, 1.98, 0.14), Vector3(0.5, 2.14, 0)], 0.022)
	# Oil conservator on its bracket.
	k.box(paint.darkened(0.3), Vector3(0.08, 0.36, 0.08), Vector3(0.98, 1.66, -0.2))
	k.cyl(paint.lightened(0.04), 0.17, 0.62, Vector3(0.98, 1.95, -0.2), Vector3(0, 0, PI / 2.0), 1.0, 16)
	for x: float in [0.68, 1.28]:
		k.cyl(paint.darkened(0.25), 0.185, 0.04, Vector3(x, 1.95, -0.2), Vector3(0, 0, PI / 2.0), 1.0, 16)
	MetalParts.gauge(k, Vector3(0.98, 1.95, 0.0), 0.085, r.randf())
	k.path(paint.darkened(0.3), [Vector3(0.75, 1.82, -0.2), Vector3(0.6, 1.68, -0.1), Vector3(0.55, 1.58, 0)], 0.035)
	MetalParts.panel(k, paint.lightened(0.06), Vector2(0.54, 0.66), Vector3(-0.34, 0.94, 0.405))
	MetalParts.louvres(k, paint.lightened(0.14), Vector3(-0.34, 0.76, 0.41), Vector2(0.38, 0.18), 0.045)
	MetalParts.handle(k, MetalParts.STEEL, Vector3(-0.14, 0.98, 0.405), 0.14)
	MetalParts.warning(k, Vector3(0.34, 1.06, 0.385), 0.34)
	MetalParts.nameplate(k, "TX-%d  230kV" % r.randi_range(2, 9), Vector3(0.34, 0.74, 0.385), Vector2(0.48, 0.11))
	k.hazard(Vector3(0, 0.36, 0.385), 1.36, 0.14)
	k.path(DressKit.DARK, [Vector3(-0.6, 0.6, 0.4), Vector3(-0.75, 0.2, 0.55), Vector3(-1.2, 0.05, 0.6)], 0.035)
	k.sparks(Vector3(0.5, 2.2, 0.05), Color(0.55, 0.8, 1.0))


static func _coil(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(1.8, 1.0)
	k.box(zone.base, Vector3(1.4, 0.18, 0.86), Vector3(0, 0.09, 0), Vector3.ZERO, 0.035)
	k.box(zone.trim, Vector3(1.12, 0.22, 0.68), Vector3(0, 0.29, 0), Vector3.ZERO, 0.05)
	MetalParts.corners(k, MetalParts.STEEL, Vector3(0, 0.29, 0.345), Vector2(1.12, 0.22), 0.06, 0.024)
	MetalParts.nameplate(k, "CAP BANK", Vector3(0, 0.29, 0.346), Vector2(0.4, 0.09))
	_insulator(k, Vector3(0, 0.4, 0), 0.24, 3)
	k.cyl(zone.trim.darkened(0.25), 0.15, 1.3, Vector3(0, 1.34, 0))
	# The winding, turn by turn, in three guard rods.
	for turn in 17:
		var wide := 0.36 - absf(turn - 8) * 0.008
		k.loft(COPPER.lightened(0.14 if turn % 3 == 0 else 0.0), [Vector4(-0.028, wide - 0.03, wide - 0.03, 0), Vector4(0, wide, wide, 0), Vector4(0.028, wide - 0.03, wide - 0.03, 0)], Vector3(0, 0.82 + turn * 0.063, 0), Vector3.ZERO, 16, true)
	for index in 3:
		var a := -1.0 + index * 1.0
		var at := Vector3(sin(a) * 0.39, 0, cos(a) * 0.39)
		k.rod(MetalParts.PORCELAIN.darkened(0.25), at + Vector3(0, 0.74, 0), at + Vector3(0, 1.94, 0), 0.026, 6)
	for y: float in [0.76, 1.92]:
		k.cyl(zone.trim.lightened(0.1), 0.42, 0.06, Vector3(0, y, 0), Vector3.ZERO, 1.0, 20)
	k.cyl(zone.trim.darkened(0.1), 0.09, 0.2, Vector3(0, 2.04, 0))
	k.loft(zone.trim.lightened(0.4), [Vector4(-0.13, 0.12, 0.12, 0), Vector4(-0.08, 0.38, 0.38, 0), Vector4(0, 0.45, 0.45, 0), Vector4(0.08, 0.38, 0.38, 0), Vector4(0.13, 0.12, 0.12, 0)], Vector3(0, 2.24, 0), Vector3.ZERO, 18, true)
	k.ball(zone.trim.lightened(0.45), 0.1, Vector3(0, 2.42, 0))
	k.path(COPPER, [Vector3(0.36, 0.85, 0.1), Vector3(0.62, 0.6, 0.2), Vector3(0.6, 0.4, 0.3)], 0.028)
	k.hose(DressKit.DARK, [Vector3(-0.45, 0.36, 0.3), Vector3(-0.75, 0.12, 0.45), Vector3(-1.0, 0.03, 0.4)], 0.032)
	k.glow(zone.light, Vector3(0.09, 0.05, 0.02), Vector3(0.38, 0.29, 0.35), 1.4)
	if r.randf() < 0.7:
		k.sparks(Vector3(0.28, 2.34, 0.2), Color(0.6, 0.82, 1.0))


static func _valve(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var pipe := zone.trim
	k.shadow(2.3, 1.0)
	# The main, coming up out of the ground and going back into it.
	for side: float in [-1.0, 1.0]:
		k.piece.rust = 0.22
		k.rod(pipe, Vector3(side * 0.96, -0.05, -0.1), Vector3(side * 0.96, 0.48, -0.1), 0.22, 16)
		k.ball(pipe.darkened(0.06), 0.25, Vector3(side * 0.96, 0.55, -0.1))
		k.rod(pipe, Vector3(side * 0.3, 0.55, -0.1), Vector3(side * 0.96, 0.55, -0.1), 0.22, 16)
		k.piece.rust = 0.0
		MetalParts.flange(k, pipe.darkened(0.22), Vector3(side * 0.42, 0.55, -0.1), 0.22)
		MetalParts.flange(k, pipe.darkened(0.22), Vector3(side * 0.96, 0.12, -0.1), 0.22, true)
		k.box(zone.base, Vector3(0.24, 0.36, 0.34), Vector3(side * 0.66, 0.18, -0.1), Vector3.ZERO, 0.03)
	# Valve body, bonnet and wheel.
	k.loft(pipe.lightened(0.08), [Vector4(-0.3, 0.24, 0.24, 0), Vector4(-0.14, 0.36, 0.34, 0), Vector4(0.14, 0.36, 0.34, 0), Vector4(0.3, 0.24, 0.24, 0)], Vector3(0, 0.55, -0.1), Vector3(0, 0, PI / 2.0), 18, true)
	k.cyl(pipe.darkened(0.15), 0.22, 0.1, Vector3(0, 0.9, -0.1))
	for bolt in 5:
		MetalParts.bolts(k, pipe.lightened(0.35), [Vector3(-0.18 + bolt * 0.09, 0.9, 0.12)], 0.025)
	k.cyl(pipe.lightened(0.04), 0.14, 0.26, Vector3(0, 1.07, -0.1), Vector3.ZERO, 0.7)
	for side: float in [-1.0, 1.0]:
		k.rod(pipe.darkened(0.2), Vector3(side * 0.13, 0.95, -0.05), Vector3(side * 0.06, 1.36, 0.02), 0.028, 6)
	k.rod(MetalParts.STEEL, Vector3(0, 1.18, -0.08), Vector3(0, 1.45, 0.08), 0.042, 10)
	MetalParts.valve_wheel(k, zone.accent, Vector3(0, 1.45, 0.14), 0.42, 6)
	k.rod(MetalParts.STEEL.darkened(0.3), Vector3(0.62, 0.72, -0.1), Vector3(0.62, 1.0, 0.04), 0.028, 8)
	MetalParts.gauge(k, Vector3(0.62, 1.07, 0.08), 0.13, r.randf())
	MetalParts.nameplate(k, "STEAM  V-%d" % r.randi_range(11, 48), Vector3(0, 0.55, 0.265), Vector2(0.4, 0.09))
	if r.randf() < 0.6:
		k.vapor(Vector3(0.45, 0.82, 0.1), Color(0.75, 0.8, 0.8, 0.28), 0.5, 0.9, 8)


static func _turbine(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var steel := zone.trim.lightened(0.1)
	k.shadow(4.4, 1.3)
	k.box(zone.base.darkened(0.1), Vector3(4.2, 0.34, 1.05), Vector3(0, 0.17, 0), Vector3.ZERO, 0.05)
	k.box(zone.base.lightened(0.08), Vector3(4.3, 0.07, 1.12), Vector3(0, 0.36, 0), Vector3.ZERO, 0.02)
	k.hazard(Vector3(0, 0.17, 0.545), 3.6, 0.14)
	for x: float in [-1.45, -0.1, 1.35]:
		k.slab(zone.base, [Vector2(-0.3, 0.38), Vector2(-0.17, 0.98), Vector2(0.17, 0.98), Vector2(0.3, 0.38)], 0.72, Vector3(x, 0, -0.1), Vector3.ZERO, 0.03)
	# Casing, stage by stage, each wider than the last and bolted to the next.
	var x := -1.62
	for part: Array in [[0.44, 0.52, 0.62], [0.6, 0.68, 0.78], [0.82, 0.82, 0.58], [0.58, 0.46, 0.6]]:
		var length: float = part[2]
		var shade := steel.darkened(r.randf_range(0.0, 0.12))
		var middle := Vector3(x + length / 2.0, 1.34, -0.1)
		k.loft(shade, [Vector4(-length / 2.0, part[0], part[0], 0), Vector4(length / 2.0, part[1], part[1], 0)], middle, Vector3(0, 0, -PI / 2.0), 16)
		# A lagged band round the middle of the stage.
		var girth: float = (part[0] + part[1]) / 2.0 + 0.02
		k.cyl(shade.darkened(0.2), girth, 0.14, middle, Vector3(0, 0, PI / 2.0), 1.0, 16)
		var ring: float = part[1] + 0.09
		k.cyl(zone.base.lightened(0.06), ring, 0.09, Vector3(x + length, 1.34, -0.1), Vector3(0, 0, PI / 2.0), 1.0, 16)
		for bolt in 7:
			var a := -1.2 + bolt * 0.4
			var at := Vector3(x + length, 1.34 + sin(a) * ring, -0.1 + cos(a) * ring)
			k.fine.rod(MetalParts.STEEL, at + Vector3(-0.075, 0, 0), at + Vector3(0.075, 0, 0), 0.022, 6)
		x += length
	# Shaft, coupling and guard.
	k.disc(zone.base.darkened(0.3), 0.3, Vector3(-1.64, 1.34, 0.0), 0.3)
	k.rod(MetalParts.STEEL.lightened(0.2), Vector3(x, 1.34, -0.1), Vector3(x + 0.36, 1.34, -0.1), 0.11, 12)
	k.cyl(DressKit.HAZARD.darkened(0.15), 0.24, 0.24, Vector3(x + 0.34, 1.34, -0.1), Vector3(0, 0, PI / 2.0), 1.0, 16)
	# Steam mains from above, lagged and flanged.
	for at: float in [-0.92, 0.22]:
		k.path(zone.accent.darkened(0.42), [Vector3(at, 1.82, -0.15), Vector3(at, 2.55, -0.2), Vector3(at + 0.28, 2.82, -0.35), Vector3(at + 0.28, 3.4, -0.4)], 0.17)
		MetalParts.flange(k, zone.base, Vector3(at, 2.12, -0.17), 0.17, true)
		k.cyl(zone.base.lightened(0.24), 0.2, 0.3, Vector3(at, 2.44, -0.2))
	k.path(zone.trim.lightened(0.2), [Vector3(-1.3, 0.4, 0.55), Vector3(-1.3, 1.7, 0.55), Vector3(-0.7, 2.0, 0.45)], 0.03)
	# Governor box.
	k.box(zone.trim, Vector3(0.64, 0.66, 0.28), Vector3(1.62, 0.74, 0.44), Vector3.ZERO, 0.045)
	MetalParts.gauge(k, Vector3(1.47, 0.88, 0.62), 0.09, r.randf())
	MetalParts.gauge(k, Vector3(1.75, 0.88, 0.62), 0.09, r.randf())
	for index in 4:
		k.fine.glow(zone.accent if r.randf() < 0.3 else zone.light, Vector3(0.05, 0.04, 0.01), Vector3(1.43 + index * 0.13, 0.62, 0.59), Vector3.ZERO, 1.2)
	MetalParts.nameplate(k, "UNIT %d" % r.randi_range(1, 4), Vector3(-0.25, 1.34, 0.66), Vector2(0.52, 0.15))


static func _gauges(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var casing := zone.trim
	for x: float in [-0.9, -0.3, 0.3, 0.9]:
		k.rod(MetalParts.STEEL.darkened(0.35), Vector3(x, 0.0, -0.05), Vector3(x, 1.0, -0.05), 0.04, 8)
		MetalParts.flange(k, casing.darkened(0.2), Vector3(x, 0.45, -0.05), 0.04, true)
	k.box(casing, Vector3(2.72, 1.72, 0.18), Vector3(0, 1.82, -0.02), Vector3.ZERO, 0.05)
	MetalParts.panel(k, zone.base.lightened(0.05), Vector2(2.5, 1.5), Vector3(0, 1.82, 0.11))
	for col in 4:
		var x := -0.9 + col * 0.6
		MetalParts.gauge(k, Vector3(x, 2.22, 0.14), 0.21, r.randf())
		MetalParts.nameplate(k, ["MPa", "°C", "RPM", "kV"][col], Vector3(x, 1.89, 0.118), Vector2(0.24, 0.085))
	# Annunciator tiles.
	for row in 2:
		for col in 8:
			var at := Vector3(-1.05 + col * 0.3, 1.63 - row * 0.19, 0.12)
			k.fine.box(DressKit.DARK, Vector3(0.25, 0.14, 0.02), at)
			var alarm := r.randf() < 0.22
			k.fine.glow(zone.accent if alarm else zone.light.darkened(0.6), Vector3(0.21, 0.1, 0.008), at + Vector3(0, 0, 0.014), Vector3.ZERO, 1.2 if alarm else 0.8)
	for lever in 6:
		var x := -0.95 + lever * 0.38
		k.fine.box(DressKit.DARK, Vector3(0.06, 0.2, 0.012), Vector3(x, 1.2, 0.12))
		var up := r.randf() < 0.5
		k.rod(MetalParts.STEEL, Vector3(x, 1.2, 0.12), Vector3(x, 1.2 + (0.09 if up else -0.09), 0.23), 0.018, 6)
		k.ball(zone.accent if lever == 5 else DressKit.DARK.lightened(0.1), 0.038, Vector3(x, 1.2 + (0.09 if up else -0.09), 0.23))
	k.box(casing.darkened(0.2), Vector3(1.4, 0.2, 0.12), Vector3(0, 2.8, 0), Vector3.ZERO, 0.03)
	k.label("REACTOR  LOOP  B", Vector3(0, 2.8, 0.07), 0.13, 1.28, Color(0.92, 0.88, 0.74))


static func _switch_arm(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var frame := zone.trim
	k.box(frame.darkened(0.2), Vector3(2.3, 2.1, 0.12), Vector3(0, 1.75, -0.08), Vector3.ZERO, 0.03)
	k.box(Color(0.5, 0.52, 0.53), Vector3(2.1, 1.9, 0.06), Vector3(0, 1.75, -0.01), Vector3.ZERO, 0.015)
	for y: float in [1.02, 2.48]:
		k.box(COPPER, Vector3(2.0, 0.08, 0.05), Vector3(0, y, 0.05))
		MetalParts.bolts(k, MetalParts.BRASS, [Vector3(-0.92, y, 0.09), Vector3(-0.32, y, 0.09), Vector3(0.32, y, 0.09), Vector3(0.92, y, 0.09)], 0.026)
	for x: float in [-0.66, 0.0, 0.66]:
		var open := r.randf() < 0.5
		# Hinge below, jaws above, on their insulators.
		for y: float in [1.22, 2.22]:
			k.loft(MetalParts.PORCELAIN, [Vector4(0, 0.12, 0.12, 0), Vector4(0.05, 0.09, 0.09, 0), Vector4(0.08, 0.11, 0.11, 0), Vector4(0.13, 0.07, 0.07, 0)], Vector3(x, y, 0.02), Vector3(PI / 2.0, 0, 0), 14, true)
			for side: float in [-0.045, 0.045]:
				k.box(MetalParts.BRASS, Vector3(0.03, 0.14, 0.11), Vector3(x + side, y, 0.2), Vector3.ZERO, 0.006)
			k.rod(COPPER, Vector3(x, y, 0.06), Vector3(x, 1.02 if y < 2.0 else 2.48, 0.06), 0.03, 8)
		var hinge := Vector3(x, 1.22, 0.23)
		var tip := hinge + (Vector3(0, 0.82, 0.55) if open else Vector3(0, 1.04, 0.0))
		k.rod(COPPER.lightened(0.25), hinge, tip, 0.03, 8)
		k.rod(DressKit.DARK.lightened(0.1), tip + Vector3(-0.12, 0, 0.02), tip + Vector3(0.12, 0, 0.02), 0.04, 10)
		k.disc(MetalParts.BRASS, 0.035, hinge + Vector3(0.075, 0, 0), 0.03)
		k.fine.glow(Color(0.35, 0.95, 0.5) if open else Color(1.0, 0.25, 0.18), Vector3(0.07, 0.07, 0.01), Vector3(x, 0.84, 0.06), Vector3.ZERO, 1.3)
	MetalParts.warning(k, Vector3(-0.98, 2.62, 0.04), 0.22)
	MetalParts.warning(k, Vector3(0.98, 2.62, 0.04), 0.22)
	for x: float in [-0.7, 0.7]:
		k.path(DressKit.DARK, [Vector3(x, 0.7, -0.02), Vector3(x * 1.1, 0.35, 0.08), Vector3(x, 0.0, 0.0)], 0.05)
