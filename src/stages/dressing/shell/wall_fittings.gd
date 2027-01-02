class_name WallFittings
## What is bolted to the back wall of a stretch whose ground climbs or breaks, where nothing can stand:
## a duct, a switch cabinet, a run of pipes or a big extractor, all hung clear of the footing.

const WALL := -4.45
const KINDS := 4


## `base` is the highest footing of the stretch and `head` its roof, both from the kit's origin.
static func build(k: DressKit, zone: DressingZone, kind: int, width: float, base: float, head: float) -> void:
	match kind % KINDS:
		0:
			_duct(k, zone, width, base, head)
		1:
			_cabinet(k, zone, width, base, head)
		2:
			_pipes(k, zone, width, base, head)
		3:
			_extractor(k, zone, width, base, head)


static func _duct(k: DressKit, zone: DressingZone, width: float, base: float, head: float) -> void:
	var metal := zone.trim.lightened(0.12)
	var y := base + 3.2
	k.box(metal, Vector3(width - 0.6, 0.56, 0.32), Vector3(width / 2.0, y, WALL + 0.16))
	var x := 0.8
	while x < width - 0.6:
		k.box(metal.lightened(0.16), Vector3(0.1, 0.66, 0.38), Vector3(x, y, WALL + 0.17))
		MetalParts.bolts(k, metal.darkened(0.35), [Vector3(x, y + 0.24, WALL + 0.37), Vector3(x, y - 0.24, WALL + 0.37)])
		x += 1.5
	# A branch dropping to a grille.
	var drop := width * 0.62
	k.box(metal.darkened(0.08), Vector3(0.5, 1.1, 0.26), Vector3(drop, y - 0.75, WALL + 0.13))
	MetalParts.panel(k, metal, Vector2(1.1, 0.8), Vector3(drop, y - 1.6, WALL + 0.2))
	MetalParts.louvres(k, metal.darkened(0.45), Vector3(drop, y - 1.6, WALL + 0.27), Vector2(0.86, 0.56))
	k.vapor(Vector3(drop, y - 1.6, WALL + 0.45), Color(zone.light, 0.16), 0.35, 0.4, 5)
	for hang: float in [width * 0.22, width * 0.84]:
		k.rod(zone.trim.darkened(0.3), Vector3(hang, y + 0.3, WALL + 0.16), Vector3(hang, head - 0.2, WALL + 0.16), 0.03, 4)


static func _cabinet(k: DressKit, zone: DressingZone, width: float, base: float, head: float) -> void:
	var metal := zone.trim.lightened(0.1)
	var middle := width * 0.42
	var y := base + 2.1
	for index in 2:
		var x := middle + index * 1.3
		MetalParts.panel(k, metal.darkened(0.1 * index), Vector2(1.1, 1.5), Vector3(x, y, WALL + 0.14))
		MetalParts.handle(k, DressKit.DARK, Vector3(x + 0.34, y, WALL + 0.23), 0.4)
		MetalParts.louvres(k, metal.darkened(0.4), Vector3(x - 0.1, y - 0.44, WALL + 0.22), Vector2(0.6, 0.3))
		k.glow(zone.accent if index == 0 else zone.light, Vector3(0.1, 0.1, 0.03), Vector3(x - 0.3, y + 0.52, WALL + 0.23), 1.5)
		for run: float in [-0.22, 0.18]:
			k.path(DressKit.DARK, [Vector3(x + run, y + 0.75, WALL + 0.12), Vector3(x + run, head - 0.75, WALL + 0.1),
					Vector3(x + run + 0.3, head - 0.45, WALL + 0.1), Vector3(width - 0.3, head - 0.45, WALL + 0.1)], 0.035)
	MetalParts.warning(k, Vector3(middle - 0.05, y + 0.28, WALL + 0.24), 0.34)
	MetalParts.nameplate(k, "DB-%02d" % (int(absf(k.random.randi())) % 40 + 1), Vector3(middle + 1.25, y + 0.3, WALL + 0.23), Vector2(0.5, 0.18))


static func _pipes(k: DressKit, zone: DressingZone, width: float, base: float, head: float) -> void:
	var metal := zone.trim.lightened(0.18)
	var low := base + 1.9
	var high := base + 2.55
	k.rod(metal, Vector3(0.3, low, WALL + 0.22), Vector3(width - 0.3, low, WALL + 0.22), 0.13, 10)
	k.rod(zone.accent.darkened(0.25), Vector3(0.3, high, WALL + 0.18), Vector3(width * 0.7, high, WALL + 0.18), 0.09, 8)
	k.rod(zone.accent.darkened(0.25), Vector3(width * 0.7, high, WALL + 0.18), Vector3(width * 0.7, head, WALL + 0.18), 0.09, 8)
	var x := 1.1
	while x < width - 0.5:
		MetalParts.flange(k, metal.darkened(0.2), Vector3(x, low, WALL + 0.22), 0.19, true)
		k.box(zone.trim.darkened(0.3), Vector3(0.12, 1.0, 0.1), Vector3(x + 0.35, (low + high) / 2.0, WALL + 0.05))
		x += 1.9
	MetalParts.valve_wheel(k, zone.accent, Vector3(width * 0.36, low, WALL + 0.44), 0.3)
	MetalParts.gauge(k, Vector3(width * 0.52, high + 0.36, WALL + 0.28), 0.2, k.random.randf_range(-2.2, 0.6))
	k.rod(metal, Vector3(width * 0.52, high, WALL + 0.18), Vector3(width * 0.52, high + 0.3, WALL + 0.22), 0.035, 5)


static func _extractor(k: DressKit, zone: DressingZone, width: float, base: float, head: float) -> void:
	var metal := zone.trim.lightened(0.1)
	var at := Vector3(width / 2.0, base + 2.5, WALL + 0.14)
	MetalParts.panel(k, metal, Vector2(1.9, 1.9), at)
	MetalParts.fan(k, metal.darkened(0.2), at + Vector3(0, 0, 0.14), 0.72)
	MetalParts.corners(k, metal.darkened(0.4), at + Vector3(0, 0, 0.09), Vector2(1.9, 1.9), 0.14, 0.05)
	k.hazard(Vector3(at.x, at.y - 1.14, WALL + 0.12), 1.9, 0.18)
	k.path(DressKit.DARK, [at + Vector3(0.95, 0.5, 0), at + Vector3(1.5, 0.5, -0.03), Vector3(at.x + 1.5, head - 0.2, WALL + 0.1)], 0.045)
	k.beacon(Vector3(at.x - 1.3, at.y + 0.6, WALL + 0.2), zone.accent)
