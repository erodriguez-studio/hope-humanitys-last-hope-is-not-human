class_name MilitaryMechProps
## The walker of the Stage 06 hangar: a leg on its stand, and one assembled in its bay.


const ARMOR := Color(0.3, 0.35, 0.24)


## One leg, mirrored by `side`, hip at `hip` and foot on `floor_y`.
static func _leg(k: DressKit, hip: Vector3, floor_y: float, side: float, scale: float) -> void:
	var frame := MilitaryProps.GUN.lightened(0.12)
	var knee := hip + Vector3(side * 0.16, -0.72, 0.08) * scale
	var ankle := Vector3(hip.x + side * 0.1 * scale, floor_y + 0.34 * scale, hip.z)
	k.rod(frame, hip, knee, 0.11 * scale, 10)
	k.rod(frame, knee, ankle, 0.09 * scale, 10)
	# Armour over thigh and shin.
	var thigh := hip.lerp(knee, 0.5)
	k.slab(ARMOR, [Vector2(-0.2 * scale, -0.3 * scale), Vector2(-0.26 * scale, 0.18 * scale), Vector2(-0.14 * scale, 0.3 * scale), Vector2(0.18 * scale, 0.3 * scale), Vector2(0.25 * scale, 0.12 * scale), Vector2(0.14 * scale, -0.3 * scale)],
			0.34 * scale, thigh + Vector3(0, 0, 0.06), Vector3(0, 0, side * 0.2), 0.05)
	var shin := knee.lerp(ankle, 0.5)
	k.slab(ARMOR.lightened(0.06), [Vector2(-0.18 * scale, 0.32 * scale), Vector2(0.18 * scale, 0.32 * scale), Vector2(0.27 * scale, -0.1 * scale), Vector2(0.2 * scale, -0.34 * scale), Vector2(-0.2 * scale, -0.34 * scale), Vector2(-0.27 * scale, -0.1 * scale)],
			0.4 * scale, shin + Vector3(0, 0, 0.06), Vector3(0, 0, -side * 0.06), 0.06)
	MetalParts.bolts(k, MetalParts.STEEL, [thigh + Vector3(-0.1, 0.16, 0.25) * scale, thigh + Vector3(0.1, 0.16, 0.25) * scale, shin + Vector3(-0.14, -0.22, 0.28) * scale, shin + Vector3(0.14, -0.22, 0.28) * scale], 0.028 * scale)
	k.disc(frame.lightened(0.15), 0.17 * scale, knee + Vector3(0, 0, 0.2 * scale), 0.2 * scale)
	k.disc(DressKit.HAZARD.darkened(0.15), 0.07 * scale, knee + Vector3(0, 0, 0.32 * scale), 0.05)
	MetalParts.piston(k, frame.lightened(0.2), hip + Vector3(side * 0.24, -0.06, -0.02) * scale, knee + Vector3(side * 0.2, -0.06, 0) * scale, 0.045 * scale)
	k.hose(DressKit.DARK, [hip + Vector3(-side * 0.18, -0.1, 0.16) * scale, knee + Vector3(-side * 0.24, 0.02, 0.2) * scale, ankle + Vector3(-side * 0.12, 0.08, 0.2) * scale], 0.028 * scale)
	# The foot, splayed, with its toes.
	k.disc(frame, 0.11 * scale, ankle + Vector3(0, 0, 0.1), 0.2 * scale)
	var foot := Vector3(ankle.x, floor_y, ankle.z)
	k.slab(ARMOR.darkened(0.18), [Vector2(-0.34 * scale, 0), Vector2(-0.26 * scale, 0.2 * scale), Vector2(-0.1 * scale, 0.32 * scale), Vector2(0.1 * scale, 0.32 * scale), Vector2(0.26 * scale, 0.2 * scale), Vector2(0.34 * scale, 0)],
			0.6 * scale, foot, Vector3.ZERO, 0.04)
	for toe in 3:
		k.box(frame, Vector3(0.15 * scale, 0.09 * scale, 0.14 * scale), foot + Vector3((toe - 1) * 0.21 * scale, 0.045 * scale, 0.34 * scale), Vector3.ZERO, 0.025)


static func leg(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	k.shadow(2.7, 1.3)
	k.box(zone.base, Vector3(2.3, 0.16, 1.05), Vector3(0, 0.08, 0), Vector3.ZERO, 0.035)
	k.hazard(Vector3(0, 0.08, 0.535), 2.1, 0.1)
	# The gantry that holds it up.
	var post := DressKit.HAZARD.darkened(0.22)
	for x: float in [-0.92, 0.92]:
		k.box(post, Vector3(0.11, 2.8, 0.11), Vector3(x, 1.56, -0.34), Vector3.ZERO, 0.018)
		k.rod(post.darkened(0.2), Vector3(x, 0.2, -0.34), Vector3(x * 0.6, 0.9, -0.34), 0.03, 6)
	k.box(post.lightened(0.08), Vector3(2.06, 0.16, 0.18), Vector3(0, 2.96, -0.34), Vector3.ZERO, 0.03)
	for x: float in [-0.3, 0.3]:
		MetalParts.chain(k, MetalParts.STEEL.darkened(0.15), Vector3(x, 2.9, -0.28), 0.56, 0.12)
	var hip := Vector3(0.0, 1.98, 0)
	k.box(ARMOR.darkened(0.25), Vector3(0.8, 0.42, 0.52), hip + Vector3(0, 0.16, 0), Vector3.ZERO, 0.1)
	k.disc(MilitaryProps.GUN.lightened(0.2), 0.19, hip + Vector3(0, 0.14, 0.3), 0.1)
	k.hazard(hip + Vector3(0, 0.32, 0.275), 0.62, 0.08)
	_leg(k, hip, 0.16, 1.0 if r.randf() < 0.5 else -1.0, 1.1)
	for wire in 3:
		var from := hip + Vector3(-0.3 + wire * 0.1, 0.36, 0.1)
		k.hose([Color(0.6, 0.15, 0.1), DressKit.DARK, DressKit.HAZARD][wire], [from, from + Vector3(-0.3, 0.2, 0.1), from + Vector3(-0.55, -0.3 - wire * 0.14, 0.12)], 0.018)
	k.crate(Vector3(-0.72, 0.16, 0.18), Vector3(0.42, 0.34, 0.4))


static func bay(k: DressKit) -> void:
	var zone := k.zone
	var r := k.random
	var wall := zone.base.darkened(0.22)
	var steel := zone.trim
	var frame := MilitaryProps.GUN.lightened(0.14)
	k.box(wall, Vector3(4.6, 4.5, 0.08), Vector3(0, 2.25, -0.55), Vector3.ZERO, 0.02)
	for x: float in [-1.5, -0.5, 0.5, 1.5]:
		k.fine.box(wall.darkened(0.3), Vector3(0.015, 4.3, 0.008), Vector3(x, 2.25, -0.505))
	for y: float in [1.2, 2.4, 3.6]:
		k.box(wall.lightened(0.1), Vector3(4.4, 0.09, 0.07), Vector3(0, y, -0.49))
	# The walker.
	for side: float in [-1.0, 1.0]:
		_leg(k, Vector3(side * 0.36, 1.82, -0.1), 0.02, side, 1.06)
	k.box(frame, Vector3(0.78, 0.34, 0.4), Vector3(0, 1.88, -0.1), Vector3.ZERO, 0.08)
	k.cyl(frame.darkened(0.2), 0.2, 0.32, Vector3(0, 2.16, -0.1))
	k.slab(ARMOR.lightened(0.08), [Vector2(-0.5, 2.28), Vector2(-0.82, 2.86), Vector2(-0.74, 3.34), Vector2(-0.4, 3.46), Vector2(0.4, 3.46), Vector2(0.74, 3.34), Vector2(0.82, 2.86), Vector2(0.5, 2.28)], 0.54, Vector3(0, 0, -0.08), Vector3.ZERO, 0.08)
	k.slab(ARMOR.darkened(0.1), [Vector2(-0.3, 2.42), Vector2(-0.5, 2.88), Vector2(-0.2, 3.1), Vector2(0.2, 3.1), Vector2(0.5, 2.88), Vector2(0.3, 2.42)], 0.1, Vector3(0, 0, 0.22), Vector3.ZERO, 0.03)
	k.disc(MilitaryProps.GUN, 0.17, Vector3(0, 2.76, 0.29), 0.06)
	k.ring(steel.lightened(0.2), Vector3(0, 2.76, 0.33), 0.18, 0.028, 20)
	k.fine.glow(zone.accent.darkened(0.2), Vector3(0.1, 0.1, 0.01), Vector3(0, 2.76, 0.33), Vector3(0, 0, PI / 4.0), 1.1)
	for side: float in [-1.0, 1.0]:
		MetalParts.louvres(k, ARMOR.lightened(0.14), Vector3(side * 0.46, 3.2, 0.2), Vector2(0.28, 0.16), 0.045)
	k.hazard(Vector3(0, 2.34, 0.2), 0.8, 0.09)
	# Head, sunk between the shoulders.
	k.slab(ARMOR, [Vector2(-0.28, 3.44), Vector2(-0.32, 3.72), Vector2(-0.18, 3.9), Vector2(0.18, 3.9), Vector2(0.32, 3.72), Vector2(0.28, 3.44)], 0.4, Vector3(0, 0, -0.04), Vector3.ZERO, 0.06)
	k.fine.box(DressKit.DARK, Vector3(0.46, 0.14, 0.02), Vector3(0, 3.66, 0.17))
	k.fine.glow(zone.accent, Vector3(0.34, 0.05, 0.008), Vector3(0, 3.66, 0.187), Vector3.ZERO, 0.9 if r.randf() < 0.5 else 0.35)
	k.path(steel.lightened(0.2), [Vector3(0.24, 3.84, -0.05), Vector3(0.34, 4.14, -0.05)], 0.018)
	# Arms: pauldron, upper, forearm with its gun.
	for side: float in [-1.0, 1.0]:
		var shoulder := Vector3(side * 0.98, 3.14, -0.06)
		var elbow := Vector3(side * 1.22, 2.48, -0.04)
		var wrist := Vector3(side * 1.26, 1.82, 0.04)
		k.rod(frame, Vector3(side * 0.7, 3.12, -0.1), shoulder, 0.13, 10)
		k.rod(frame, shoulder, elbow, 0.1, 10)
		k.rod(frame, elbow, wrist, 0.085, 10)
		k.slab(ARMOR.lightened(0.04), [Vector2(-0.3, -0.16), Vector2(-0.3, 0.14), Vector2(-0.14, 0.3), Vector2(0.14, 0.3), Vector2(0.3, 0.14), Vector2(0.3, -0.16)], 0.46, shoulder + Vector3(side * 0.04, 0.04, 0), Vector3(0, 0, -side * 0.24), 0.07)
		k.fine.box(DressKit.HAZARD, Vector3(0.26, 0.05, 0.008), shoulder + Vector3(side * 0.04, -0.02, 0.245), Vector3(0, 0, -side * 0.24))
		k.disc(frame.lightened(0.18), 0.13, elbow + Vector3(0, 0, 0.14), 0.16)
		k.box(ARMOR, Vector3(0.36, 0.56, 0.38), elbow.lerp(wrist, 0.55), Vector3(0, 0, side * 0.06), 0.1)
		for barrel: float in [-0.07, 0.07]:
			k.cyl(MilitaryProps.GUN, 0.055, 0.44, wrist + Vector3(barrel, -0.24, 0.1), Vector3.ZERO, 1.0, 10)
			k.cyl(MilitaryProps.GUN.lightened(0.2), 0.07, 0.05, wrist + Vector3(barrel, -0.45, 0.1), Vector3.ZERO, 1.0, 10)
	k.label(["07", "12", "03"][r.randi_range(0, 2)], Vector3(-0.55, 2.92, 0.21), 0.24, 0.36, Color(0.86, 0.86, 0.74))
	# The gantry: clamps, walkways, cables and lamps.
	var post := DressKit.HAZARD.darkened(0.28)
	for x: float in [-2.12, 2.12]:
		k.box(post, Vector3(0.18, 4.5, 0.24), Vector3(x, 2.25, 0.05), Vector3.ZERO, 0.025)
		var y := 0.3
		while y < 4.3:
			k.fine.box(DressKit.DARK, Vector3(0.19, 0.12, 0.008), Vector3(x, y, 0.176), Vector3(0, 0, 0.0))
			y += 0.42
		for level: float in [1.32, 2.86]:
			k.box(steel, Vector3(0.62, 0.1, 0.44), Vector3(x * 0.84, level, 0.1), Vector3.ZERO, 0.02)
			for post_x: float in [-0.24, 0.24]:
				k.fine.rod(steel.lightened(0.25), Vector3(x * 0.84 + post_x, level, 0.3), Vector3(x * 0.84 + post_x, level + 0.36, 0.3), 0.016, 5)
			k.fine.rod(steel.lightened(0.25), Vector3(x * 0.84 - 0.28, level + 0.36, 0.3), Vector3(x * 0.84 + 0.28, level + 0.36, 0.3), 0.018, 5)
		k.hose(DressKit.DARK, [Vector3(x, 3.9, 0.18), Vector3(x * 0.72, 3.0, 0.26), Vector3(x * 0.4, 3.24, 0.14)], 0.032)
		k.beacon(Vector3(x, 4.36, 0.24), DressKit.HAZARD)
	k.box(post.lightened(0.08), Vector3(4.5, 0.22, 0.3), Vector3(0, 4.46, 0.0), Vector3.ZERO, 0.035)
	for x: float in [-0.7, 0.7]:
		k.glow(zone.light, Vector3(0.5, 0.04, 0.08), Vector3(x, 4.33, 0.12), 1.3)
	k.lamp(Vector3(0, 3.9, 1.0), zone.light, 1.4, 4.5)
