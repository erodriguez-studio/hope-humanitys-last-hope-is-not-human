class_name Landmarks
## Signs, screens, banners and painted walls that say what happened here.

const WOOD := Color(0.3, 0.22, 0.15)
const CLOTH := Color(0.62, 0.6, 0.52)


## Local origin on the ground at the middle of the piece.
static func build(root: Node3D, mark: LandmarkDefinition, zone: DressingZone, random: RandomNumberGenerator, ground: float) -> void:
	var kit := DressKit.new(root, random, zone)
	match mark.kind:
		"board":
			_board(kit, mark)
		"screen":
			_screen(kit, mark)
		"banner":
			_banner(kit, mark)
		"spray":
			_spray(kit, mark)
	kit.commit(ground)


static func _board(kit: DressKit, mark: LandmarkDefinition) -> void:
	var zone := kit.zone
	var post := zone.trim.darkened(0.2)
	kit.shadow(3.4, 1.0)
	for x: float in [-1.45, 1.45]:
		kit.cyl(post, 0.085, 2.0, Vector3(x, 1.0, -0.1))
		kit.box(zone.base, Vector3(0.36, 0.18, 0.42), Vector3(x, 0.09, -0.1), Vector3.ZERO, 0.035)
		kit.cyl(post.lightened(0.18), 0.11, 0.08, Vector3(x, 1.2, -0.1))
	for way: float in [-1.0, 1.0]:
		kit.rod(post.darkened(0.15), Vector3(-1.4 * way, 0.25, -0.14), Vector3(1.4 * way, 1.5, -0.14), 0.026, 6)
	kit.box(zone.trim.lightened(0.05), Vector3(3.56, 1.56, 0.12), Vector3(0, 2.35, -0.01), Vector3.ZERO, 0.04)
	kit.box(DressKit.DARK.lerp(zone.base, 0.2), Vector3(3.3, 1.3, 0.03), Vector3(0, 2.35, 0.06))
	MetalParts.corners(kit, MetalParts.STEEL, Vector3(0, 2.35, 0.062), Vector2(3.56, 1.56), 0.065, 0.034)
	kit.hazard(Vector3(0, 1.79, 0.085), 3.3, 0.14)
	kit.label(mark.title, Vector3(0, 2.62, 0.09), 0.38, 3.0, Color(0.95, 0.93, 0.86))
	kit.label(mark.line, Vector3(0, 2.17, 0.09), 0.24, 3.0, zone.light.lightened(0.25))
	# Two goosenecks throw light down on it.
	for x: float in [-0.92, 0.92]:
		kit.path(post.lightened(0.1), [Vector3(x, 3.1, -0.04), Vector3(x, 3.36, 0.02), Vector3(x, 3.38, 0.34)], 0.028)
		kit.cyl(zone.trim.lightened(0.14), 0.15, 0.13, Vector3(x, 3.33, 0.38), Vector3.ZERO, 0.45)
		kit.fine.glow(zone.light, Vector3(0.18, 0.018, 0.14), Vector3(x, 3.26, 0.38), Vector3.ZERO, 1.3)
	kit.lamp(Vector3(0, 3.0, 0.8), zone.light, 1.6, 3.6)
	kit.hose(DressKit.DARK, [Vector3(1.45, 1.55, -0.04), Vector3(1.62, 0.9, 0.04), Vector3(1.55, 0.04, 0.2), Vector3(1.9, 0.02, 0.24)], 0.022)


static func _screen(kit: DressKit, mark: LandmarkDefinition) -> void:
	var zone := kit.zone
	var casing := zone.trim.darkened(0.14)
	kit.shadow(3.0, 1.0)
	kit.box(zone.base, Vector3(0.82, 0.42, 0.56), Vector3(0, 0.21, 0), Vector3.ZERO, 0.06)
	MetalParts.louvres(kit, zone.trim.lightened(0.1), Vector3(0, 0.21, 0.285), Vector2(0.44, 0.22), 0.055)
	kit.cyl(zone.trim, 0.11, 1.4, Vector3(0, 1.0, -0.02))
	for y: float in [0.5, 1.5]:
		kit.cyl(zone.trim.lightened(0.18), 0.15, 0.09, Vector3(0, y, -0.02))
	for side: float in [-1.0, 1.0]:
		kit.rod(casing, Vector3(0, 1.0, -0.06), Vector3(side * 0.85, 1.66, -0.06), 0.035, 6)
	kit.box(casing, Vector3(3.24, 1.74, 0.18), Vector3(0, 2.45, -0.01), Vector3.ZERO, 0.08)
	kit.box(casing.lightened(0.16), Vector3(3.34, 0.09, 0.32), Vector3(0, 3.36, 0.03), Vector3.ZERO, 0.03)
	kit.glow(zone.light.darkened(0.72), Vector3(3.0, 1.5, 0.012), Vector3(0, 2.45, 0.09), 0.9)
	kit.glow(zone.accent, Vector3(3.0, 0.04, 0.012), Vector3(0, 2.78, 0.1), 0.9)
	kit.label(mark.title, Vector3(0, 2.98, 0.11), 0.32, 2.7, zone.light.lightened(0.45))
	kit.label(mark.line, Vector3(0, 2.42, 0.11), 0.24, 2.7, Color(0.92, 0.95, 0.98))
	for index in 9:
		kit.glow(zone.light, Vector3(0.09, kit.random.randf_range(0.08, 0.42), 0.012), Vector3(-0.8 + index * 0.2, 1.9, 0.11), 0.7)
	# Torn scan lines and a corner of light on the glass.
	for line in 3:
		kit.pane(Vector3(0, kit.random.randf_range(1.8, 3.0), 0.13), Vector2(3.0, kit.random.randf_range(0.015, 0.06)), Color(zone.light, 0.09))
	kit.pane(Vector3(-1.12, 2.9, 0.135), Vector2(0.5, 0.04), Color(0.9, 0.95, 1.0, 0.2), 0.7)
	# The loudspeaker and the aerial that fed it.
	kit.cyl(zone.trim.lightened(0.12), 0.09, 0.2, Vector3(1.78, 2.9, 0.02), Vector3(0, 0, -PI / 2.0))
	kit.loft(zone.trim.lightened(0.2), [Vector4(-0.14, 0.07, 0.07, 0), Vector4(0.02, 0.1, 0.1, 0), Vector4(0.15, 0.24, 0.24, 0)], Vector3(2.0, 2.9, 0.02), Vector3(0, 0, -PI / 2.0), 14)
	kit.rod(DressKit.DARK.lightened(0.12), Vector3(-1.4, 3.4, 0), Vector3(-1.52, 4.1, -0.05), 0.014)
	kit.beacon(Vector3(-1.52, 4.12, -0.05), Color(1.0, 0.18, 0.14))
	kit.hose(DressKit.DARK, [Vector3(1.3, 1.6, -0.02), Vector3(0.8, 1.1, 0.06), Vector3(0.3, 0.6, 0.1), Vector3(0.42, 0.3, 0.2)], 0.028)
	kit.lamp(Vector3(0, 2.3, 0.9), zone.light, 1.3, 3.6)


static func _banner(kit: DressKit, mark: LandmarkDefinition) -> void:
	var r := kit.random
	var rope := Color(0.4, 0.33, 0.2)
	kit.shadow(3.4, 0.8)
	for x: float in [-1.6, 1.6]:
		kit.rod(WOOD, Vector3(x, 0, 0), Vector3(x * 0.98, 3.2, 0), 0.065, 8)
		kit.rod(WOOD.darkened(0.2), Vector3(x + signf(x) * 0.42, 0, 0.1), Vector3(x * 0.99, 1.15, 0.02), 0.04, 6)
		for stone in 3:
			kit.piece.rock(kit.zone.base.lightened(0.06), Vector3(r.randf_range(0.2, 0.36), r.randf_range(0.14, 0.24), 0.3), Vector3(x + r.randf_range(-0.25, 0.25), 0, r.randf_range(0.0, 0.18)), r)
		for y: float in [2.12, 2.9]:
			kit.ring(rope, Vector3(x * 0.982, y, 0.02), 0.08, 0.018, 9)
			kit.rod(rope, Vector3(x * 0.98, y, 0.04), Vector3(x * 0.94, y + (0.02 if y < 2.5 else -0.02), 0.04), 0.014, 4)
	kit.slab(CLOTH, [Vector2(-1.52, 2.05), Vector2(-1.55, 2.95), Vector2(-0.5, 2.9), Vector2(0.6, 2.94), Vector2(1.55, 2.95), Vector2(1.5, 2.12),
		Vector2(0.9, 2.02), Vector2(0.55, 2.14), Vector2(-0.3, 1.98), Vector2(-0.9, 2.1)], 0.04)
	for fold: float in [-1.22, -0.62, 0.34, 1.16]:
		kit.fine.box(CLOTH.darkened(0.2), Vector3(0.05, r.randf_range(0.4, 0.7), 0.006), Vector3(fold, 2.46, 0.022), Vector3(0, 0, r.randf_range(-0.18, 0.18)))
	kit.fine.box(CLOTH.lightened(0.14), Vector3(2.96, 0.026, 0.008), Vector3(0, 2.86, 0.024))
	for x: float in [-1.44, 1.44]:
		for y: float in [2.16, 2.84]:
			kit.fine.disc(MetalParts.BRASS, 0.028, 0.012, Vector3(x, y, 0.026), 8)
	kit.label(mark.title, Vector3(0, 2.66, 0.04), 0.34, 2.7, Color(0.12, 0.08, 0.07))
	kit.label(mark.line, Vector3(0, 2.3, 0.04), 0.22, 2.7, Color(0.45, 0.1, 0.08))


static func _spray(kit: DressKit, mark: LandmarkDefinition) -> void:
	var zone := kit.zone
	var r := kit.random
	var concrete := zone.base.darkened(0.12)
	var red := Color(0.55, 0.18, 0.13)
	kit.shadow(4.0, 0.8)
	kit.slab(concrete, [Vector2(-1.9, 0), Vector2(-1.9, 1.85), Vector2(-1.55, 1.9), Vector2(-1.2, 2.05), Vector2(-0.4, 1.94), Vector2(-0.28, 1.78),
		Vector2(0.06, 1.88), Vector2(0.5, 1.9), Vector2(1.1, 2.15), Vector2(1.34, 1.9), Vector2(1.9, 1.7), Vector2(1.9, 0)], 0.3, Vector3.ZERO, Vector3.ZERO, 0.04)
	kit.box(concrete.darkened(0.25), Vector3(4.0, 0.2, 0.45), Vector3(0, 0.1, 0))
	for x: float in [-0.64, 0.64]:
		kit.fine.box(concrete.darkened(0.35), Vector3(0.025, 1.7, 0.008), Vector3(x, 1.0, 0.152))
	for row: float in [0.55, 1.6]:
		for column in 4:
			kit.fine.disc(concrete.darkened(0.45), 0.032, 0.012, Vector3(-1.3 + column * 0.86, row, 0.152), 8)
	for bar in 3:
		var from := Vector3(-1.1 + bar * 1.15 + r.randf_range(-0.2, 0.2), 1.84, 0)
		kit.path(DressKit.RUST, [from, from + Vector3(r.randf_range(-0.08, 0.08), 0.24, 0.02), from + Vector3(r.randf_range(-0.22, 0.22), 0.34, 0.04)], 0.018)
	var crack := Vector3(r.randf_range(0.7, 1.4), 1.8, 0.155)
	for step in 5:
		var next := crack + Vector3(r.randf_range(-0.2, 0.14), -r.randf_range(0.14, 0.3), 0)
		kit.fine.rod(concrete.darkened(0.5), crack, next, 0.01, 3)
		crack = next
	kit.label(mark.title, Vector3(0, 1.35, 0.17), 0.42, 3.4, Color(1.0, 0.5, 0.34))
	kit.label(mark.line, Vector3(0.1, 0.8, 0.17), 0.28, 3.2, Color(0.97, 0.96, 0.9))
	for drip in 5:
		kit.box(red, Vector3(0.025, r.randf_range(0.12, 0.3), 0.01), Vector3(r.randf_range(-1.4, 1.4), 1.05, 0.165))
	# An arrow and a tally scratched beside the words.
	kit.fine.rod(Color(0.97, 0.96, 0.9), Vector3(-0.5, 0.42, 0.158), Vector3(0.5, 0.42, 0.158), 0.022, 5)
	for side: float in [-1.0, 1.0]:
		kit.fine.rod(Color(0.97, 0.96, 0.9), Vector3(0.52, 0.42, 0.158), Vector3(0.34, 0.42 + side * 0.11, 0.158), 0.022, 5)
	for mark_at in 4:
		kit.fine.rod(red.lightened(0.2), Vector3(1.28 + mark_at * 0.09, 0.34, 0.158), Vector3(1.3 + mark_at * 0.09, 0.56, 0.158), 0.012, 4)
	kit.fine.rod(red.lightened(0.2), Vector3(1.22, 0.36, 0.162), Vector3(1.62, 0.54, 0.162), 0.012, 4)
	for count in 6:
		kit.piece.rock(concrete.darkened(0.15), Vector3(r.randf_range(0.2, 0.45), r.randf_range(0.14, 0.3), 0.35), Vector3(r.randf_range(-2.1, 2.1), 0, 0.3), r)
