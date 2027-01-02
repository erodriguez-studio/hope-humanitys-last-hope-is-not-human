class_name ServerParts
## Cabinets of a machine room, filled unit by unit.

const LEAD: Array[Color] = [Color(0.75, 0.5, 0.12), Color(0.12, 0.42, 0.62), Color(0.5, 0.14, 0.14)]


## A server or switch cabinet standing on `at`, its lights on.
static func rack(k: DressKit, at: Vector3, width: float, height: float) -> void:
	var zone := k.zone
	var random := k.random
	var shell := zone.trim.darkened(0.2)
	k.box(shell, Vector3(width, height - 0.08, 0.55), at + Vector3(0, height / 2.0 + 0.04, 0), Vector3.ZERO, 0.035)
	for x: float in [-1.0, 1.0]:
		k.box(shell.darkened(0.35), Vector3(0.09, 0.09, 0.5), at + Vector3(x * (width / 2.0 - 0.09), 0.045, 0))
		k.fine.box(shell.lightened(0.18), Vector3(0.03, height - 0.3, 0.02), at + Vector3(x * (width / 2.0 - 0.05), height / 2.0 + 0.02, 0.283), Vector3.ZERO, 0.004)
	MetalParts.louvres(k, shell.lightened(0.1), at + Vector3(0, height - 0.12, 0.29), Vector2(width - 0.22, 0.12), 0.04)
	var inside := width - 0.18
	var y := 0.17
	while y < height - 0.42:
		var kind := random.randi_range(0, 5)
		var tall := 0.3 if kind == 3 else 0.19
		var centre := at + Vector3(0, y + tall / 2.0, 0.285)
		if kind == 5:
			# An empty bay, only its cables.
			k.fine.box(DressKit.DARK, Vector3(inside, tall - 0.03, 0.02), centre + Vector3(0, 0, -0.004), Vector3.ZERO, 0.002)
			k.hose(LEAD[random.randi() % 3], [centre + Vector3(-inside * 0.35, tall * 0.3, 0.02), centre + Vector3(0, -tall * 0.5, 0.09), centre + Vector3(inside * 0.3, tall * 0.2, 0.02)], 0.014)
		else:
			k.box(shell.darkened(0.5) if kind % 2 == 0 else shell.lightened(0.05), Vector3(inside, tall - 0.025, 0.03), centre, Vector3.ZERO, 0.008)
			var face := centre + Vector3(0, 0, 0.022)
			for x: float in [-0.5, 0.5]:
				k.fine.box(MetalParts.STEEL, Vector3(0.022, tall - 0.08, 0.02), face + Vector3(x * (inside - 0.05), 0, 0), Vector3.ZERO, 0.004)
			match kind:
				0:
					# A row of ports, some still plugged.
					for port in int(inside / 0.085) - 2:
						var spot := face + Vector3(-inside / 2.0 + 0.11 + port * 0.085, -0.015, 0)
						k.fine.box(DressKit.DARK, Vector3(0.05, 0.045, 0.012), spot, Vector3.ZERO, 0.002)
						if random.randf() < 0.4:
							k.fine.glow(zone.light, Vector3(0.018, 0.012, 0.006), spot + Vector3(0, 0.045, 0.004), Vector3.ZERO, 1.2)
				1, 2:
					# Drive bays.
					var bays := maxi(2, int(inside / 0.2))
					for bay in bays:
						var spot := face + Vector3(-inside * 0.42 + (bay + 0.5) * inside * 0.84 / bays, 0, 0)
						k.fine.box(DressKit.DARK.lightened(0.04), Vector3(inside * 0.84 / bays - 0.02, tall - 0.07, 0.012), spot, Vector3.ZERO, 0.003)
						if random.randf() < 0.6:
							var color := zone.accent if random.randf() < 0.3 else zone.light
							k.fine.glow(color, Vector3(0.025, 0.02, 0.006), spot + Vector3(inside * 0.34 / bays - 0.02, -tall * 0.2, 0.01), Vector3.ZERO, 1.2)
				3:
					# A tall unit with two fans.
					for x: float in [-0.22, 0.22]:
						k.fine.disc(DressKit.DARK, 0.105, 0.012, face + Vector3(x * inside, 0, 0), 14)
						for spoke in 6:
							var a := TAU * spoke / 6.0
							k.fine.rod(MetalParts.STEEL.darkened(0.2), face + Vector3(x * inside, 0, 0.012), face + Vector3(x * inside + cos(a) * 0.1, sin(a) * 0.1, 0.012), 0.008, 4)
						k.fine.disc(MetalParts.STEEL, 0.026, 0.02, face + Vector3(x * inside, 0, 0.016), 8)
				_:
					k.fine.box(DressKit.DARK, Vector3(inside * 0.34, tall - 0.08, 0.012), face + Vector3(-inside * 0.2, 0, 0), Vector3.ZERO, 0.002)
					for line in 2:
						k.fine.glow(zone.light, Vector3(inside * random.randf_range(0.1, 0.26), 0.012, 0.006), face + Vector3(-inside * 0.22, 0.025 - line * 0.05, 0.012), Vector3.ZERO, 0.9)
					for led in 4:
						if random.randf() < 0.6:
							k.fine.glow(zone.accent if led == 0 else zone.light, Vector3(0.028, 0.028, 0.006), face + Vector3(inside * 0.1 + led * 0.065, 0, 0.008), Vector3.ZERO, 1.1)
		y += tall
	# A lead or two hanging down the front.
	for lead in random.randi_range(0, 2):
		var x := random.randf_range(-0.3, 0.3) * width
		var top := random.randf_range(height * 0.5, height - 0.35)
		k.hose(LEAD[random.randi() % 3], [at + Vector3(x, top, 0.31), at + Vector3(x + 0.14, top - 0.35, 0.42), at + Vector3(x + 0.06, top - 0.8, 0.31)], 0.016)
