class_name LabStudyProps
## The walls of the research center: shelves of samples, the whiteboard and the company banner.

const PAPER := Color(0.82, 0.8, 0.72)


static func flask_shelves(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var back := zone.base.darkened(0.12)
	var steel := zone.trim.lightened(0.05)
	k.box(back, Vector3(2.6, 2.7, 0.08), Vector3(0, 1.4, -0.1))
	for x: float in [-1.34, 0.0, 1.34]:
		k.box(steel.darkened(0.15), Vector3(0.09, 2.82, 0.34), Vector3(x, 1.41, 0.02), Vector3.ZERO, 0.015)
	for level in 4:
		var y := 0.34 + level * 0.66
		k.box(steel, Vector3(2.76, 0.07, 0.42), Vector3(0, y, 0.05), Vector3.ZERO, 0.014)
		for half: float in [-1.0, 1.0]:
			var x := 0.14
			while x < 1.12:
				var at := Vector3(half * x, y + 0.04, 0.1)
				var roll := r.randf()
				if roll < 0.5:
					var tall := r.randf_range(0.22, 0.42)
					LabGlassware.vessel(k, at, tall, r.randi_range(0, 3))
					x += tall * 0.72 + 0.04
				elif roll < 0.68:
					for book in r.randi_range(2, 4):
						var high := r.randf_range(0.3, 0.44)
						var spine: Color = [zone.trim, zone.accent.darkened(0.45), back.lightened(0.3), Color(0.45, 0.2, 0.15)][r.randi_range(0, 3)]
						k.box(spine, Vector3(0.075, high, 0.28), at + Vector3(half * book * 0.085, high / 2.0, -0.02), Vector3.ZERO, 0.01)
						k.fine.box(PAPER, Vector3(0.045, 0.09, 0.006), at + Vector3(half * book * 0.085, high * 0.66, 0.125))
					x += 0.38
				elif roll < 0.76:
					FigureParts.head(k, at + Vector3(half * 0.06, 0.02, 0), false, r.randf_range(-0.7, 0.7))
					x += 0.36
				else:
					x += 0.22
		for half: float in [-0.67, 0.67]:
			k.fine.box(PAPER, Vector3(0.28, 0.06, 0.01), Vector3(half, y, 0.265), Vector3.ZERO, 0.001)


static func whiteboard(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var ink := Color(0.1, 0.16, 0.32)
	var red := Color(0.72, 0.14, 0.12)
	var green := Color(0.12, 0.4, 0.22)
	k.box(MetalParts.STEEL.lightened(0.2), Vector3(2.76, 1.74, 0.09), Vector3(0, 1.9, 0), Vector3.ZERO, 0.03)
	k.fine.box(Color(0.83, 0.85, 0.81), Vector3(2.6, 1.58, 0.012), Vector3(0, 1.9, 0.05))
	k.label(["SUBJECT H.O.P.E.", "VIRUS STRAIN 0", "SIGNAL ≠ CODE", "DO NOT REBOOT"][r.randi_range(0, 3)], Vector3(-0.28, 2.5, 0.07), 0.2, 1.8, ink)
	k.fine.rod(red, Vector3(-1.12, 2.36, 0.062), Vector3(0.56, 2.38, 0.062), 0.009, 4)
	# The strain, drawn with its spikes.
	var core := Vector3(-0.72, 1.82, 0.064)
	k.ring(green, core, 0.25, 0.012, 18)
	for spike in 10:
		var a := TAU * spike / 10.0
		var out := Vector3(cos(a), sin(a), 0)
		k.fine.rod(green, core + out * 0.25, core + out * 0.37, 0.009, 3)
		k.fine.disc(green, 0.028, 0.008, core + out * 0.39, 8)
	k.hose(red, [core + Vector3(-0.1, 0.05, 0.004), core + Vector3(0.02, -0.08, 0.004), core + Vector3(0.1, 0.06, 0.004)], 0.008)
	# Arrows to what it turns into.
	for row in 2:
		var from := core + Vector3(0.46, 0.14 - row * 0.3, 0)
		var to := from + Vector3(0.42, 0.06 - row * 0.12, 0)
		k.fine.rod(ink, from, to, 0.009, 4)
		for side: float in [-1.0, 1.0]:
			k.fine.rod(ink, to, to + Vector3(-0.08, side * 0.045, 0), 0.009, 4)
		for line: float in [-0.5, 0.5]:
			k.fine.rod(ink, to + Vector3(0.08, line * 0.16, 0), to + Vector3(0.42, line * 0.16, 0), 0.008, 3)
			k.fine.rod(ink, to + Vector3(0.08 if line < 0.0 else 0.42, -0.08, 0), to + Vector3(0.08 if line < 0.0 else 0.42, 0.08, 0), 0.008, 3)
		k.fine.rod(red if row == 1 else green, to + Vector3(0.14, 0, 0), to + Vector3(0.36, 0, 0), 0.014, 4)
	for line in 3:
		var from := Vector3(-1.14, 1.3 - line * 0.085, 0.062)
		k.fine.rod(ink, from, from + Vector3(r.randf_range(0.5, 1.3), r.randf_range(-0.012, 0.012), 0), 0.006, 3)
	k.ring(red, Vector3(0.62, 1.5, 0.064), 0.17, 0.011, 16)
	# Pinned: photographs and notes.
	for photo in 2:
		var at := Vector3(0.95, 2.24 - photo * 0.56, 0.066)
		var tilt := Vector3(0, 0, r.randf_range(-0.12, 0.12))
		k.fine.box(Color(0.95, 0.94, 0.9), Vector3(0.4, 0.46, 0.008), at, tilt)
		k.fine.box(DressKit.DARK.lightened(0.14), Vector3(0.33, 0.32, 0.006), at + Vector3(0, 0.035, 0.008), tilt)
		k.fine.disc(Color(0.5, 0.56, 0.6), 0.065, 0.006, at + Vector3(0, 0.08, 0.016), 10)
		k.fine.box(Color(0.5, 0.56, 0.6), Vector3(0.18, 0.11, 0.006), at + Vector3(0, -0.04, 0.016), tilt)
		k.fine.disc(red, 0.028, 0.02, at + Vector3(0, 0.21, 0.02), 8)
	for note in 3:
		var at := Vector3(0.2 + note * 0.19, 1.24 + r.randf_range(-0.04, 0.05), 0.062)
		k.fine.box([Color(0.92, 0.82, 0.3), Color(0.55, 0.82, 0.75), Color(0.92, 0.6, 0.55)][note], Vector3(0.15, 0.15, 0.008), at, Vector3(0, 0, r.randf_range(-0.14, 0.14)))
	# The tray with its markers.
	k.box(MetalParts.STEEL, Vector3(2.2, 0.06, 0.16), Vector3(0, 0.98, 0.09), Vector3.ZERO, 0.012)
	for marker in 3:
		var x := -0.6 + marker * 0.28
		k.fine.rod([ink, red, green][marker], Vector3(x, 1.03, 0.13), Vector3(x + 0.18, 1.03, 0.13), 0.024, 8)
		k.fine.rod(DressKit.DARK, Vector3(x + 0.18, 1.03, 0.13), Vector3(x + 0.23, 1.03, 0.13), 0.02, 8)
	k.box(zone.trim.darkened(0.3), Vector3(0.26, 0.08, 0.11), Vector3(0.6, 1.05, 0.1), Vector3.ZERO, 0.02)


static func banner(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var cloth := zone.accent.darkened(0.42)
	var print := Color(0.88, 0.92, 0.84)
	k.rod(zone.trim.lightened(0.2), Vector3(-0.72, 3.56, 0), Vector3(0.72, 3.56, 0), 0.035, 8)
	for x: float in [-0.72, 0.72]:
		k.ball(MetalParts.BRASS, 0.06, Vector3(x, 3.56, 0))
		MetalParts.chain(k, MetalParts.STEEL, Vector3(x * 0.78, 3.98, -0.02), 0.4, 0.1)
	var drop := r.randf_range(0.72, 1.02)
	k.slab(cloth, [Vector2(-0.56, 3.5), Vector2(0.56, 3.5), Vector2(0.56, drop + 0.14), Vector2(0.3, drop + 0.36), Vector2(0.1, drop), Vector2(-0.14, drop + 0.3), Vector2(-0.36, drop + 0.08), Vector2(-0.56, drop + 0.26)], 0.035)
	for x: float in [-0.48, 0.48]:
		k.fine.box(cloth.lightened(0.18), Vector3(0.03, 3.4 - drop - 0.3, 0.008), Vector3(x, 1.92 + drop / 2.0, 0.022))
	k.label("HELION", Vector3(0, 3.26, 0.03), 0.22, 0.9, print)
	k.label("BIOLABS", Vector3(0, 3.06, 0.03), 0.13, 0.8, print)
	k.fine.box(print, Vector3(0.7, 0.016, 0.008), Vector3(0, 2.94, 0.022))
	# The helix they sold the future with.
	for strand in 2:
		var points := []
		for step in 15:
			var y := drop + 0.5 + step * (2.8 - drop - 0.5) / 14.0
			points.append(Vector3(sin(step * 0.72 + strand * PI) * 0.24, y, 0.03 + cos(step * 0.72 + strand * PI) * 0.008))
		k.hose(print if strand == 0 else zone.accent.lightened(0.2), points, 0.022, 3)
	for step in 14:
		var y := drop + 0.55 + step * (2.8 - drop - 0.55) / 14.0
		var x := sin((step + 0.3) * 0.72) * 0.22
		if absf(x) > 0.05:
			k.fine.rod(print.darkened(0.25), Vector3(x, y, 0.024), Vector3(-x, y, 0.024), 0.009, 3)
