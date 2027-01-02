class_name CommonHangProps
## What hangs from above.


static func build(kind: String, k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	match kind:
		"cables":
			var sag := r.randf_range(0.5, 1.1)
			var runs: Array[PackedVector3Array] = []
			for index in 3:
				var offset := index * 0.2
				var points := []
				for step in 7:
					var t := step / 6.0
					points.append(Vector3(-2.2 + t * 4.4, -offset * 0.4 - sin(t * PI) * (sag + offset), -0.1 + index * 0.1))
				k.hose([DressKit.DARK.lightened(0.04), DressKit.DARK.lightened(0.1), zone.accent.darkened(0.55)][index], points, 0.035 - index * 0.004, 4)
				runs.append(PackedVector3Array(points))
			# Ties that hold the bundle together.
			for step: int in [1, 3, 5]:
				var high := runs[0][step]
				var low := runs[2][step]
				k.fine.rod(zone.trim.lightened(0.2), high + Vector3(0, 0.05, 0.08), low + Vector3(0, -0.05, 0.06), 0.014, 5)
			for x: float in [-2.2, 2.2]:
				k.box(zone.trim, Vector3(0.2, 0.34, 0.42), Vector3(x, -0.14, 0), Vector3.ZERO, 0.04)
				MetalParts.bolts(k, zone.trim.lightened(0.35), [Vector3(x, -0.06, 0.22), Vector3(x, -0.22, 0.22)], 0.026)
			if r.randf() < 0.5:
				var x := r.randf_range(-0.6, 0.6)
				var from := Vector3(x, -sag - 0.35, 0.12)
				k.hose(DressKit.DARK.lightened(0.06), [from, from + Vector3(0.08, -0.25, 0.02), from + Vector3(0.02, -0.55, 0.02)], 0.022)
				for wire in 3:
					k.fine.rod([Color(0.75, 0.2, 0.15), DressKit.HAZARD, MetalParts.STEEL][wire], from + Vector3(0.02, -0.55, 0.02), from + Vector3((wire - 1) * 0.07, -0.66, 0.05), 0.008, 4)
		"pipe_hang":
			k.piece.rust = 0.2
			k.cyl(zone.trim.lightened(0.08), 0.2, 4.4, Vector3(0, -0.55, 0), Vector3(0, 0, PI / 2.0), 1.0, 14)
			k.cyl(zone.accent.darkened(0.4), 0.1, 4.4, Vector3(0, -0.95, 0.15), Vector3(0, 0, PI / 2.0))
			k.piece.rust = 0.0
			# Lagging wrapped round the middle.
			k.cyl(zone.base.lightened(0.24), 0.23, 0.9, Vector3(-0.8, -0.55, 0), Vector3(0, 0, PI / 2.0), 1.0, 14)
			for x: float in [-1.22, -0.8, -0.38]:
				k.cyl(zone.trim.darkened(0.2), 0.238, 0.045, Vector3(x, -0.55, 0), Vector3(0, 0, PI / 2.0), 1.0, 14)
			MetalParts.flange(k, zone.trim.darkened(0.1), Vector3(0.85, -0.55, 0), 0.2)
			for x: float in [-1.7, 0.05, 1.65]:
				k.rod(MetalParts.STEEL.darkened(0.45), Vector3(x, 0.1, 0), Vector3(x, -0.34, 0), 0.022, 6)
				k.ring(MetalParts.STEEL.darkened(0.25), Vector3(x, -0.55, 0.02), 0.225, 0.022, 16)
				k.fine.rod(MetalParts.STEEL.darkened(0.45), Vector3(x, -0.74, 0.05), Vector3(x, -0.95, 0.15), 0.018, 5)
				k.box(MetalParts.STEEL.darkened(0.3), Vector3(0.12, 0.05, 0.12), Vector3(x, -0.33, 0))
		"chain_hook":
			var length := r.randf_range(0.7, 1.4)
			k.box(zone.trim.darkened(0.2), Vector3(0.34, 0.12, 0.3), Vector3(0, -0.04, 0))
			MetalParts.chain(k, zone.trim.lightened(0.25), Vector3(0, -0.08, 0), length)
			var block := Vector3(0, -length - 0.24, 0)
			k.slab(DressKit.HAZARD.darkened(0.08), [Vector2(-0.11, -0.15), Vector2(-0.17, 0.02), Vector2(-0.08, 0.17), Vector2(0.08, 0.17), Vector2(0.17, 0.02), Vector2(0.11, -0.15)], 0.16, block, Vector3.ZERO, 0.03)
			for stripe: float in [-0.06, 0.04]:
				k.fine.box(DressKit.DARK, Vector3(0.04, 0.2, 0.008), block + Vector3(stripe, 0, 0.086), Vector3(0, 0, -0.5))
			k.disc(MetalParts.STEEL, 0.05, block + Vector3(0, 0.04, 0.095), 0.03)
			var hook := block + Vector3(0, -0.15, 0)
			k.path(MetalParts.STEEL.lightened(0.15), [hook, hook + Vector3(0, -0.14, 0), hook + Vector3(-0.09, -0.24, 0), hook + Vector3(-0.07, -0.37, 0),
				hook + Vector3(0.05, -0.41, 0), hook + Vector3(0.15, -0.33, 0), hook + Vector3(0.15, -0.23, 0)], 0.034)
