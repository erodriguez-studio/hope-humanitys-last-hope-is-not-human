class_name CommonGroundProps
## Loose things standing on the ground.

const RUSTY := Color(0.3, 0.16, 0.11)
const WOOD := Color(0.33, 0.21, 0.12)


static func build(kind: String, k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	match kind:
		"crates":
			k.shadow(2.5, 1.1)
			k.group(Vector3(-0.56, 0, 0), Vector3(0, 0.14, 0), func() -> void: k.crate(Vector3.ZERO, Vector3(1.0, 0.85, 0.8)))
			k.group(Vector3(0.58, 0, 0.06), Vector3(0, -0.2, 0), func() -> void: k.crate(Vector3.ZERO, Vector3(0.82, 0.66, 0.68)))
			k.group(Vector3(-0.42, 0.87, -0.02), Vector3(0, -0.1, 0), func() -> void: k.crate(Vector3.ZERO, Vector3(0.66, 0.54, 0.6)))
			k.path(CargoParts.BURLAP.darkened(0.3), [Vector3(1.0, 0.68, 0.3), Vector3(1.06, 0.35, 0.45), Vector3(0.98, 0.03, 0.55)], 0.014)
		"barrels":
			k.shadow(2.3, 1.1)
			var paints := [zone.accent.darkened(0.45), zone.trim, RUSTY]
			var first := r.randi_range(0, 2)
			CargoParts.drum(k, Vector3(-0.66, 0, -0.12), paints[first])
			CargoParts.drum(k, Vector3(0.0, 0, 0.06), paints[(first + 1) % 3])
			CargoParts.drum(k, Vector3(0.72, 0, 0.0), paints[(first + 2) % 3], 0.29, 0.86, true)
			# What leaked out of the one that fell.
			k.fine.cylinder(DressKit.DARK.lightened(0.05), 0.3, 0.008, Vector3(0.8, 0.006, 0.62), Vector3.ZERO, 12)
		"rubble":
			k.shadow(2.8, 1.3)
			var stone := zone.base.lightened(0.1)
			# Broken slabs of the same wall, one leaning on another.
			for piece: Array in [[Vector3(-0.62, 0.22, -0.1), 0.95, 0.42, 0.34], [Vector3(0.28, 0.34, -0.2), 0.8, 0.66, -0.42], [Vector3(0.88, 0.17, 0.15), 0.66, 0.32, 0.12]]:
				var wide: float = piece[1]
				var tall: float = piece[2]
				var outline := [Vector2(-wide / 2.0, -tall * 0.42), Vector2(-wide * 0.42, tall * 0.3), Vector2(-wide * 0.14, tall * 0.5), Vector2(wide * 0.1, tall * 0.34),
					Vector2(wide * 0.5, tall * 0.4), Vector2(wide * 0.4, -tall * 0.14), Vector2(wide * 0.18, -tall * 0.5)]
				var turn := Vector3(r.randf_range(-0.15, 0.1), r.randf_range(-0.35, 0.35), piece[3])
				k.slab(stone.lightened(r.randf_range(-0.08, 0.1)), outline, 0.24, piece[0], turn, 0.035)
				k.fine.box(stone.darkened(0.45), Vector3(wide * 0.3, 0.014, 0.01), piece[0] + Vector3(0, tall * 0.05, 0.135), Vector3(0, 0, piece[3] + 0.9))
			for count in 16:
				var spread := r.randf_range(-1.3, 1.3)
				var size := Vector3(r.randf_range(0.1, 0.3), r.randf_range(0.07, 0.2), r.randf_range(0.1, 0.3))
				k.piece.rock(stone.lightened(r.randf_range(-0.12, 0.16)), size, Vector3(spread, 0, r.randf_range(-0.1, 0.45)), r)
			# Rebar bent out of the break.
			for count in 4:
				var from := Vector3(r.randf_range(-0.8, 0.8), r.randf_range(0.2, 0.45), 0.05)
				var mid := from + Vector3(r.randf_range(-0.2, 0.2), r.randf_range(0.2, 0.42), 0.1)
				k.path(DressKit.RUST, [from, mid, mid + Vector3(r.randf_range(-0.34, 0.34), r.randf_range(-0.08, 0.14), 0.06)], 0.016)
		"cable_reel":
			k.shadow(1.7, 1.0)
			k.group(Vector3(0, 0, 0), Vector3(0, 0.62 * (1.0 if r.randf() < 0.5 else -1.0), 0), func() -> void:
				var hub := Vector3(0, 0.6, 0)
				var turn := Vector3(PI / 2.0, 0, 0)
				# The cable wound on the drum.
				for index in 7:
					var z := -0.24 + index * 0.08
					k.cyl(DressKit.DARK.lightened(0.07 if index % 2 == 0 else 0.11), 0.4 - absf(index - 3) * 0.008, 0.072, hub + Vector3(0, 0, z), turn, 1.0, 20)
				for side: float in [-0.34, 0.34]:
					k.cyl(WOOD, 0.6, 0.1, hub + Vector3(0, 0, side), turn, 1.0, 22)
				var face := hub + Vector3(0, 0, 0.396)
				k.ring(WOOD.lightened(0.14), face, 0.55, 0.03, 22)
				for plank in 5:
					var y := -0.36 + plank * 0.18
					var half := sqrt(maxf(0.55 * 0.55 - y * y, 0.01))
					k.fine.box(WOOD.darkened(0.35), Vector3(half * 1.9, 0.012, 0.008), face + Vector3(0, y + 0.09, 0), Vector3.ZERO, 0.001)
				k.disc(MetalParts.STEEL.darkened(0.3), 0.17, face + Vector3(0, 0, 0.01), 0.04)
				k.disc(DressKit.DARK, 0.06, face + Vector3(0, 0, 0.04), 0.03)
				for bolt in 6:
					var a := TAU * bolt / 6.0
					MetalParts.bolts(k, MetalParts.STEEL.lightened(0.2), [face + Vector3(cos(a) * 0.12, sin(a) * 0.12, 0.04), face + Vector3(cos(a + 0.5) * 0.45, sin(a + 0.5) * 0.45, 0.01)], 0.022))
			# The loose end, with its plug.
			k.hose(DressKit.DARK.lightened(0.08), [Vector3(0.2, 0.22, 0.25), Vector3(0.45, 0.05, 0.5), Vector3(0.85, 0.04, 0.42), Vector3(1.05, 0.06, 0.55)], 0.03)
			k.cyl(DressKit.HAZARD.darkened(0.2), 0.055, 0.16, Vector3(1.12, 0.07, 0.57), Vector3(0, 0, PI / 2.0 - 0.2))
		"pallet":
			k.shadow(2.0, 1.1)
			for board in 6:
				k.box(WOOD.lightened(r.randf_range(-0.03, 0.12)), Vector3(0.25, 0.045, 0.86), Vector3(-0.73 + board * 0.292, 0.19, 0), Vector3.ZERO, 0.008)
			for x: float in [-0.76, 0.0, 0.76]:
				for z: float in [-0.34, 0.34]:
					k.box(WOOD.darkened(0.3), Vector3(0.18, 0.12, 0.16), Vector3(x, 0.105, z), Vector3.ZERO, 0.012)
			for z: float in [-0.34, 0.34]:
				k.box(WOOD.darkened(0.1), Vector3(1.74, 0.04, 0.18), Vector3(0, 0.022, z), Vector3.ZERO, 0.008)
			for index in 3:
				CargoParts.carton(k, Vector3(-0.55 + index * 0.55, 0.215, 0), Vector3(0.52, 0.4, 0.62), r.randf_range(-0.07, 0.07))
			for index in 2:
				CargoParts.carton(k, Vector3(-0.27 + index * 0.53, 0.62, 0.0), Vector3(0.48, 0.36, 0.55), r.randf_range(-0.14, 0.14))
			for x: float in [-0.55, 0.55]:
				k.fine.box(DressKit.DARK.lightened(0.12), Vector3(0.045, 0.4, 0.012), Vector3(x, 0.415, 0.335), Vector3.ZERO, 0.002)
		"planter":
			k.shadow(2.2, 1.0)
			var concrete := zone.base.lightened(0.06)
			k.slab(concrete, [Vector2(-0.9, 0), Vector2(-0.98, 0.48), Vector2(0.98, 0.48), Vector2(0.9, 0)], 0.72, Vector3.ZERO, Vector3.ZERO, 0.03)
			k.box(concrete.lightened(0.12), Vector3(2.08, 0.1, 0.82), Vector3(0, 0.52, 0), Vector3.ZERO, 0.03)
			k.fine.box(Color(0.16, 0.12, 0.08), Vector3(1.86, 0.04, 0.6), Vector3(0, 0.575, 0))
			for x: float in [-0.62, 0.0, 0.62]:
				k.fine.box(concrete.darkened(0.3), Vector3(0.02, 0.34, 0.008), Vector3(x + 0.31, 0.24, 0.365))
			for bush in 4:
				var x := -0.66 + bush * 0.44 + r.randf_range(-0.1, 0.1)
				var tall := r.randf_range(0.24, 0.55)
				k.rod(LeafParts.STEM, Vector3(x, 0.55, 0), Vector3(x, 0.55 + tall, 0), 0.025)
				LeafParts.clump(k, Vector3(x, 0.62 + tall, 0), r.randf_range(0.24, 0.33), 22)
			for trail in 4:
				LeafParts.vine(k, Vector3(r.randf_range(-0.85, 0.85), 0.55, 0.43), r.randf_range(0.2, 0.45), 0.014)
		"bench":
			k.shadow(2.4, 0.9)
			var iron := zone.trim.darkened(0.3)
			var plank := WOOD.lightened(0.02)
			for x: float in [-0.9, 0.9]:
				# A cast end: two splayed legs, the back post and the arm.
				k.path(iron, [Vector3(x, 0.0, 0.26), Vector3(x, 0.3, 0.16), Vector3(x, 0.47, 0.2)], 0.04)
				k.path(iron, [Vector3(x, 0.0, -0.28), Vector3(x, 0.45, -0.14), Vector3(x, 1.07, -0.3)], 0.04)
				k.path(iron, [Vector3(x, 0.47, 0.22), Vector3(x, 0.7, 0.2), Vector3(x, 0.72, -0.18)], 0.028)
				k.box(iron, Vector3(0.14, 0.05, 0.16), Vector3(x, 0.02, 0.27))
				k.box(plank.lightened(0.1), Vector3(0.14, 0.04, 0.45), Vector3(x, 0.74, 0.02), Vector3.ZERO, 0.014)
			for index in 4:
				k.box(plank.lightened(r.randf_range(-0.06, 0.08)), Vector3(2.02, 0.055, 0.105), Vector3(0, 0.49, -0.17 + index * 0.13), Vector3.ZERO, 0.014)
			for index in 3:
				var broken := index == 1 and r.randf() < 0.5
				k.box(plank.lightened(r.randf_range(-0.06, 0.08)), Vector3(1.3 if broken else 2.02, 0.12, 0.045), Vector3(-0.36 if broken else 0.0, 0.66 + index * 0.16, -0.21 - index * 0.035), Vector3(-0.2, 0, 0), 0.012)
			for x: float in [-0.9, 0.9]:
				for y: float in [0.66, 0.82, 0.98]:
					MetalParts.bolts(k, MetalParts.STEEL, [Vector3(x, y, -0.18 - (y - 0.66) * 0.22)], 0.02)
