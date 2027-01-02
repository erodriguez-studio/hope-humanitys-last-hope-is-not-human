class_name SandbagWall
## A parapet of sandbags braced with timber, with its firing slits.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var rows := maxi(1, roundi((height - 0.14) / 0.3))
	var tall := (height - 0.14) / rows
	for row in rows:
		var x := 0.0
		var first := true
		while x < width - 0.05:
			var long := r.randf_range(0.62, 0.8)
			if first and row % 2 == 1:
				long *= 0.55
			if width - x - long < 0.36:
				long = width - x
			first = false
			var shade := MilitaryProps.CANVAS.darkened(r.randf_range(0.0, 0.3))
			var at := Vector3(x + long / 2.0, row * tall + tall / 2.0, front - r.randf_range(0.2, 0.25))
			var half := long / 2.0
			kit.group(at, Vector3(0, 0, PI / 2.0 + r.randf_range(-0.04, 0.04)), func() -> void:
				kit.loft(shade, [Vector4(-half, tall * 0.28, 0.1, 0), Vector4(-half * 0.8, tall * 0.52, 0.19, 0), Vector4(0.0, tall * 0.57, 0.21, 0),
						Vector4(half * 0.8, tall * 0.52, 0.19, 0), Vector4(half, tall * 0.28, 0.1, 0)], Vector3.ZERO, Vector3.ZERO, 8))
			kit.fine.box(shade.darkened(0.4), Vector3(long * 0.62, 0.012, 0.008), at + Vector3(0, 0.01, 0.214))
			x += long
	var wood := Color(0.26, 0.19, 0.12)
	var bays := Blockade.bays(width, 3.4)
	for index in bays.size() + 1:
		var x := clampf(width * index / bays.size(), 0.1, width - 0.1)
		kit.box(wood, Vector3(0.17, height - 0.16, 0.14), Vector3(x, (height - 0.16) / 2.0, front - 0.02), Vector3(0, 0, r.randf_range(-0.012, 0.012)), 0.025)
		for y: float in [0.3, height * 0.56, height - 0.4]:
			MetalParts.bolts(kit, MetalParts.STEEL.darkened(0.2), [Vector3(x, y, front + 0.055)], 0.04)
	kit.box(wood.lightened(0.08), Vector3(width - 0.1, 0.16, 0.07), Vector3(width / 2.0, height * 0.56, front - 0.01), Vector3.ZERO, 0.016)
	for index in bays.size():
		var bay := bays[index]
		var mid := bay.x + bay.y / 2.0
		match index % 3:
			0:
				# A slit with a gun still laid through it.
				var at := Vector3(mid, height * 0.76, front - 0.03)
				kit.box(wood, Vector3(1.2, 0.46, 0.08), at + Vector3(0, 0, -0.02), Vector3.ZERO, 0.025)
				kit.fine.box(DressKit.DARK, Vector3(0.96, 0.24, 0.02), at + Vector3(0, 0, 0.026))
				kit.rod(MilitaryProps.GUN.lightened(0.18), at + Vector3(-0.34, -0.02, 0.06), at + Vector3(0.62, 0.05, 0.08), 0.035, 8)
				kit.cyl(MilitaryProps.GUN.lightened(0.1), 0.06, 0.2, at + Vector3(0.16, 0.022, 0.07), Vector3(0, 0, PI / 2.0 - 0.07))
			1:
				var at := Vector3(mid, height * 0.3, front + 0.02)
				kit.box(DressKit.HAZARD.darkened(0.1), Vector3(1.0, 0.46, 0.04), at, Vector3(0, 0, r.randf_range(-0.07, 0.07)), 0.012)
				kit.label(["MINES", "CHECKPOINT", "HALT", "ZONE 4"][r.randi_range(0, 3)], at + Vector3(0, 0, 0.03), 0.22, 0.88, DressKit.DARK)
			_:
				# Netting slung over the top.
				for cord in 3:
					var y := height - 0.2 - cord * 0.22
					kit.hose(MilitaryProps.OLIVE.darkened(0.35), [Vector3(bay.x + 0.1, height - 0.16, front + 0.02), Vector3(mid, y - 0.1, front + 0.05), Vector3(bay.x + bay.y - 0.1, height - 0.16, front + 0.02)], 0.014)
				for leaf in 26:
					var t := r.randf_range(0.06, 0.94)
					LeafParts.leaf(kit, Vector3(bay.x + bay.y * t, height - 0.2 - sin(t * PI) * r.randf_range(0.0, 0.58), front + 0.04), r.randf_range(0.17, 0.3), r.randf_range(-PI, PI),
							[MilitaryProps.OLIVE, MilitaryProps.OLIVE.lightened(0.14), MilitaryProps.CANVAS.darkened(0.3)][r.randi_range(0, 2)], r.randf_range(-0.4, 0.4))
