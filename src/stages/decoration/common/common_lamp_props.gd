class_name CommonLampProps
## The lamps that light the way.


static func build(kind: String, k: DressKit) -> void:
	var zone := k.zone
	match kind:
		"post_lamp":
			k.shadow(0.8, 0.8)
			var post := zone.trim.darkened(0.2)
			k.cyl(zone.base, 0.24, 0.1, Vector3(0, 0.05, 0))
			k.cyl(zone.trim, 0.17, 0.3, Vector3(0, 0.22, 0), Vector3.ZERO, 0.8)
			MetalParts.bolts(k, zone.trim.lightened(0.35), [Vector3(-0.1, 0.13, 0.17), Vector3(0.1, 0.13, 0.17)], 0.025)
			k.cyl(post, 0.075, 3.5, Vector3(0, 1.9, 0), Vector3.ZERO, 0.75)
			MetalParts.louvres(k, post.lightened(0.1), Vector3(0, 0.62, 0.075), Vector2(0.07, 0.2), 0.05)
			for y: float in [0.95, 3.2]:
				k.cyl(zone.trim.lightened(0.1), 0.095, 0.07, Vector3(0, y, 0))
			k.path(post, [Vector3(0, 3.55, 0), Vector3(0.14, 3.82, 0.05), Vector3(0.45, 3.9, 0.1), Vector3(0.64, 3.86, 0.1)], 0.042)
			k.path(post, [Vector3(0, 3.3, 0), Vector3(0.32, 3.84, 0.08)], 0.018)
			k.slab(zone.trim, [Vector2(-0.28, -0.07), Vector2(-0.18, 0.09), Vector2(0.18, 0.09), Vector2(0.28, -0.07)], 0.32, Vector3(0.66, 3.82, 0.1), Vector3.ZERO, 0.03)
			k.glow(zone.light, Vector3(0.4, 0.05, 0.22), Vector3(0.66, 3.73, 0.1), 1.3)
			k.lamp(Vector3(0.66, 3.55, 0.55), zone.light, 3.6, 6.2)
			k.cone(Vector3(0.66, 3.7, 0.1), 3.7, 0.14, 1.0, zone.light, 0.07)
		"flood_lamp":
			k.shadow(1.2, 0.9)
			var steel := zone.trim.darkened(0.2)
			for x: float in [-0.3, 0.3]:
				k.rod(steel, Vector3(x, 0, 0), Vector3(x * 0.3, 3.4, 0), 0.045)
				k.box(zone.base, Vector3(0.22, 0.08, 0.3), Vector3(x, 0.04, 0))
			for level in 5:
				k.rod(steel, Vector3(-0.27 + level * 0.035, 0.3 + level * 0.6, 0), Vector3(0.26 - level * 0.035, 0.8 + level * 0.6, 0), 0.022, 4)
				k.rod(steel, Vector3(-0.27 + level * 0.035, 0.3 + level * 0.6, 0), Vector3(0.27 - level * 0.035, 0.3 + level * 0.6, 0), 0.018, 4)
			k.box(steel, Vector3(0.95, 0.07, 0.14), Vector3(0, 3.38, 0))
			k.box(zone.base, Vector3(0.22, 0.28, 0.18), Vector3(0, 0.9, 0.1))
			k.hose(DressKit.DARK, [Vector3(0, 1.04, 0.16), Vector3(0.12, 2.2, 0.1), Vector3(-0.06, 3.35, 0.1)], 0.018)
			for x: float in [-0.28, 0.28]:
				k.group(Vector3(x, 3.55, 0.05), Vector3(0.35, 0, 0), func() -> void:
					k.box(zone.trim, Vector3(0.46, 0.36, 0.28), Vector3.ZERO, Vector3.ZERO, 0.05)
					k.box(zone.trim.lightened(0.14), Vector3(0.52, 0.05, 0.22), Vector3(0, 0.2, 0.1))
					for fin in 4:
						k.fine.box(zone.trim.darkened(0.25), Vector3(0.03, 0.34, 0.06), Vector3(-0.15 + fin * 0.1, 0, -0.16))
					k.glow(zone.light, Vector3(0.36, 0.25, 0.03), Vector3(0, -0.01, 0.15), 1.3)
					for bar: float in [-0.06, 0.06]:
						k.fine.box(zone.trim.darkened(0.3), Vector3(0.38, 0.012, 0.012), Vector3(0, bar, 0.175)))
			k.lamp(Vector3(0, 3.3, 0.9), zone.light, 4.0, 7.0)
			k.cone(Vector3(0, 3.4, 0.2), 3.4, 0.3, 1.5, zone.light, 0.05)
