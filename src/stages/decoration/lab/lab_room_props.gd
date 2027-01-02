class_name LabRoomProps
## The furniture of the laboratories: the work bench and the medical cart.


static func lab_bench(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var body := zone.base.lightened(0.16)
	var top := DressKit.DARK.lightened(0.14)
	k.shadow(2.8, 1.0)
	for x: float in [-0.92, 0.92]:
		k.box(body.darkened(0.45), Vector3(0.68, 0.08, 0.56), Vector3(x, 0.04, -0.04))
		k.box(body, Vector3(0.72, 0.78, 0.66), Vector3(x, 0.47, 0), Vector3.ZERO, 0.025)
	# Drawers on one side, doors on the other.
	for drawer in 3:
		var at := Vector3(-0.92, 0.23 + drawer * 0.24, 0.355)
		MetalParts.panel(k, body.lightened(0.06), Vector2(0.62, 0.21), at, false)
		MetalParts.handle(k, MetalParts.STEEL, at, 0.2, false)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(0.92 + side * 0.165, 0.47, 0.355)
		MetalParts.panel(k, body.lightened(0.06), Vector2(0.3, 0.68), at, false)
		MetalParts.handle(k, MetalParts.STEEL, at + Vector3(-side * 0.1, 0.12, 0), 0.18)
	k.box(body.darkened(0.3), Vector3(1.14, 0.06, 0.4), Vector3(0, 0.3, -0.1))
	k.box(zone.trim, Vector3(0.5, 0.34, 0.36), Vector3(-0.1, 0.5, -0.08), Vector3.ZERO, 0.05)
	MetalParts.louvres(k, zone.trim.lightened(0.14), Vector3(-0.1, 0.5, 0.105), Vector2(0.36, 0.2), 0.05)
	k.box(top, Vector3(2.66, 0.08, 0.76), Vector3(0, 0.9, 0), Vector3.ZERO, 0.02)
	k.box(top.lightened(0.1), Vector3(2.66, 0.14, 0.05), Vector3(0, 1.0, -0.36))
	# A microscope, glassware and the reading of some run.
	var scope := Vector3(-1.0, 0.94, 0.08)
	var paint := zone.trim.lightened(0.28)
	k.box(paint, Vector3(0.3, 0.06, 0.22), scope + Vector3(0, 0.03, 0), Vector3.ZERO, 0.022)
	k.hose(paint, [scope + Vector3(-0.1, 0.05, 0), scope + Vector3(-0.14, 0.26, 0), scope + Vector3(-0.02, 0.4, 0)], 0.035)
	k.rod(paint.darkened(0.15), scope + Vector3(0.08, 0.24, 0), scope + Vector3(-0.08, 0.5, 0), 0.042, 10)
	k.rod(DressKit.DARK, scope + Vector3(-0.08, 0.5, 0), scope + Vector3(-0.12, 0.57, 0), 0.032, 10)
	k.rod(MetalParts.STEEL, scope + Vector3(0.08, 0.24, 0), scope + Vector3(0.11, 0.17, 0), 0.022, 8)
	k.box(DressKit.DARK.lightened(0.2), Vector3(0.18, 0.022, 0.16), scope + Vector3(0.08, 0.13, 0))
	k.disc(MetalParts.BRASS, 0.035, scope + Vector3(-0.13, 0.26, 0.045), 0.03)
	for flask in 3:
		LabGlassware.vessel(k, Vector3(-0.62 + flask * 0.24, 0.94, r.randf_range(0.02, 0.18)), r.randf_range(0.2, 0.36), r.randi_range(0, 2))
	LabGlassware.tubes(k, Vector3(0.28, 0.94, 0.06), 5)
	k.box(zone.trim.darkened(0.3), Vector3(0.24, 0.03, 0.18), Vector3(0.94, 0.955, -0.14))
	k.rod(zone.trim.darkened(0.2), Vector3(0.94, 0.96, -0.16), Vector3(0.94, 1.14, -0.18), 0.03, 8)
	k.group(Vector3(0.94, 1.36, -0.14), Vector3(-0.05, -0.18, 0), func() -> void:
		ScreenParts.screen(k, Vector3.ZERO, Vector2(0.72, 0.5), "wave" if r.randf() < 0.6 else "bars", LabProps.FLUID, zone.trim.darkened(0.15)))
	LabGlassware.vessel(k, Vector3(1.22, 0.94, 0.2), 0.2, 2)


static func med_cart(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var paint := zone.base.lightened(0.28)
	var red := Color(0.68, 0.13, 0.1)
	k.shadow(1.8, 0.9)
	for x: float in [-0.5, 0.5]:
		k.rod(MetalParts.STEEL, Vector3(x, 0.12, 0.1), Vector3(x, 0.34, 0.1), 0.035)
		VehicleParts.wheel(k, Vector3(x, 0.11, 0.24), 0.11, 0.08, MetalParts.STEEL, 4)
	k.box(paint, Vector3(1.24, 0.66, 0.6), Vector3(0, 0.67, 0), Vector3.ZERO, 0.05)
	for drawer in 3:
		var at := Vector3(0.18, 0.46 + drawer * 0.21, 0.32)
		MetalParts.panel(k, paint.lightened(0.05), Vector2(0.76, 0.18), at, false)
		MetalParts.handle(k, MetalParts.STEEL, at, 0.3, false)
	k.fine.box(Color(0.9, 0.9, 0.86), Vector3(0.3, 0.3, 0.012), Vector3(-0.4, 0.72, 0.305), Vector3.ZERO, 0.04)
	k.fine.box(red, Vector3(0.22, 0.075, 0.012), Vector3(-0.4, 0.72, 0.315))
	k.fine.box(red, Vector3(0.075, 0.22, 0.012), Vector3(-0.4, 0.72, 0.316))
	# The tray on top and what was left in it.
	k.box(MetalParts.STEEL.lightened(0.15), Vector3(1.34, 0.04, 0.66), Vector3(0, 1.02, 0), Vector3.ZERO, 0.01)
	k.box(MetalParts.STEEL, Vector3(1.34, 0.08, 0.03), Vector3(0, 1.06, 0.33), Vector3.ZERO, 0.008)
	for tool in 4:
		var x := -0.4 + tool * 0.14
		k.fine.rod(MetalParts.STEEL.lightened(0.35), Vector3(x, 1.055, 0.08), Vector3(x + r.randf_range(-0.04, 0.04), 1.055, 0.27), 0.012, 4)
	for bottle in 3:
		LabGlassware.vessel(k, Vector3(0.16 + bottle * 0.17, 1.04, -0.1), r.randf_range(0.18, 0.28), 3 if bottle == 1 else 2)
	# The drip stand.
	var pole := Vector3(-0.6, 1.02, -0.2)
	k.rod(MetalParts.STEEL, pole, pole + Vector3(0, 0.98, 0), 0.022, 8)
	k.rod(MetalParts.STEEL, pole + Vector3(-0.15, 0.96, 0), pole + Vector3(0.15, 0.96, 0), 0.018, 6)
	var bag := pole + Vector3(0.15, 0.56, 0.02)
	k.loft(LabGlassware.GLASS, [Vector4(0, 0.07, 0.04, 0), Vector4(0.06, 0.11, 0.06, 0), Vector4(0.34, 0.1, 0.05, 0)], bag, Vector3.ZERO, 10)
	k.fine.box(red.lightened(0.1), Vector3(0.13, 0.12, 0.008), bag + Vector3(0, 0.1, 0.062), Vector3.ZERO, 0.002)
	k.hose(DressKit.DARK.lightened(0.25), [bag, bag + Vector3(0.1, -0.3, 0.14), pole + Vector3(0.42, 0.04, 0.4), pole + Vector3(0.3, -0.34, 0.56)], 0.01)
