class_name CommonEdgeProps
## Lengths of 4 units that run along the far edge of the ground.


static func build(kind: String, k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	match kind:
		"rail":
			for x: float in [0.0, 1.33, 2.66, 4.0]:
				k.box(zone.trim, Vector3(0.09, 1.0, 0.09), Vector3(x, 0.5, 0))
				k.box(zone.trim.darkened(0.2), Vector3(0.2, 0.05, 0.18), Vector3(x, 0.17, 0.02))
				MetalParts.bolts(k, zone.trim.lightened(0.35), [Vector3(x, 0.55, 0.06), Vector3(x, 0.98, 0.06)], 0.02)
			for y: float in [0.55, 1.0]:
				k.cyl(zone.trim.lightened(0.12), 0.042, 4.0, Vector3(2.0, y, 0.02), Vector3(0, 0, PI / 2.0), 1.0, 10)
			k.box(zone.base, Vector3(4.0, 0.16, 0.2), Vector3(2.0, 0.08, 0))
		"chain":
			for x: float in [0.0, 2.0, 4.0]:
				k.cyl(zone.trim, 0.05, 1.7, Vector3(x, 0.85, 0))
				k.cyl(zone.trim.lightened(0.2), 0.068, 0.06, Vector3(x, 1.72, 0))
				k.rod(zone.trim, Vector3(x, 1.7, 0), Vector3(x + 0.18, 1.92, 0.1), 0.025)
			for index in 14:
				var x := index * 0.29
				for lean: float in [-1.0, 1.0]:
					var from := Vector3(x, 0.15, 0)
					var to := Vector3(clampf(x + lean * 1.1, 0.0, 4.0), 0.15 + absf(clampf(x + lean * 1.1, 0.0, 4.0) - x) * 1.25, 0)
					k.rod(zone.trim.darkened(0.1), from, to, 0.008, 3)
			for y: float in [1.55, 1.9]:
				k.rod(zone.trim.lightened(0.1), Vector3(0, y, 0.02), Vector3(4.0, y, 0.02), 0.016, 4)
			var barbs := 24
			for barb in barbs:
				k.fine.rod(zone.trim.lightened(0.25), Vector3(barb * 4.0 / barbs + 0.05, 1.86, 0.03), Vector3(barb * 4.0 / barbs + 0.11, 1.95, 0.03), 0.008, 3)
		"low_wall":
			var concrete := zone.base
			k.box(concrete, Vector3(4.0, 0.85, 0.3), Vector3(2.0, 0.42, 0))
			for index in 3:
				k.box(concrete.lightened(0.16), Vector3(1.31, 0.13, 0.42), Vector3(0.667 + index * 1.333, 0.91, 0), Vector3.ZERO, 0.03)
			for x: float in [0.0, 2.0]:
				k.fine.box(concrete.darkened(0.3), Vector3(0.05, 0.78, 0.012), Vector3(x + 0.02, 0.42, 0.156))
				k.fine.box(DressKit.DARK, Vector3(0.18, 0.07, 0.012), Vector3(x + 1.0, 0.12, 0.158))
				k.fine.box(concrete.darkened(0.2), Vector3(0.07, 0.24, 0.006), Vector3(x + 1.0, 0.02, 0.16))
			k.fine.box(zone.accent.darkened(0.45), Vector3(4.0, 0.08, 0.012), Vector3(2.0, 0.62, 0.156))
			for crack in 3:
				var at := Vector3(r.randf_range(0.3, 3.7), 0.84, 0.158)
				for step in 3:
					var to := at + Vector3(r.randf_range(-0.12, 0.12), -r.randf_range(0.08, 0.2), 0)
					k.fine.rod(concrete.darkened(0.45), at, to, 0.008, 3)
					at = to
		"wire":
			k.box(zone.base, Vector3(4.0, 0.6, 0.35), Vector3(2.0, 0.3, 0))
			k.box(zone.base.lightened(0.14), Vector3(4.0, 0.07, 0.42), Vector3(2.0, 0.6, 0), Vector3.ZERO, 0.02)
			for x: float in [0.2, 2.2]:
				k.rod(zone.trim, Vector3(x, 0.6, 0), Vector3(x, 1.35, 0), 0.04)
				k.fine.box(zone.base.darkened(0.3), Vector3(0.04, 0.5, 0.008), Vector3(x + 0.9, 0.3, 0.18))
			for y: float in [0.85, 1.25]:
				k.rod(zone.trim.darkened(0.1), Vector3(0, y, 0), Vector3(4.0, y, 0), 0.012, 3)
			for index in 13:
				k.ring(zone.trim.lightened(0.12), Vector3(0.15 + index * 0.31, 1.05, 0.02), 0.22, 0.008, 9)
				for barb in 3:
					var a := TAU * barb / 3.0 + index
					var at := Vector3(0.15 + index * 0.31 + cos(a) * 0.22, 1.05 + sin(a) * 0.22, 0.03)
					k.fine.rod(zone.trim.lightened(0.3), at + Vector3(-0.035, -0.035, 0), at + Vector3(0.035, 0.035, 0), 0.007, 3)
