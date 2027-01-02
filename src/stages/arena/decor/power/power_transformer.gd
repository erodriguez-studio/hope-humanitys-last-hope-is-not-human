## The transformer that fed the hall, burst from inside: leaning on its base, its side blown open, one
## bushing snapped, its oil on the floor and the current still jumping across what is left of it.

const BurstPlate := preload("../shared/damage/burst_plate.gd")
const PowerMotion := preload("motion/power_motion.gd")
const Soot := preload("damage/soot.gd")
const LEAN := 0.055
## Top of its tank, where the bushings stand.
const TOP := 2.02


static func build(kit: DressKit, motion: PowerMotion) -> void:
	var zone := kit.zone
	kit.shadow(4.2, 1.7, kit.piece.frame.origin.x, kit.piece.frame.origin.z + 0.1)
	_oil(kit)
	Soot.stain(kit, Vector3(0.5, 2.0, -1.16), Vector2(3.6, 3.4), 0.75)
	kit.box(zone.base.darkened(0.1), Vector3(3.6, 0.2, 1.3), Vector3(0, 0.1, 0), Vector3.ZERO, 0.04)
	kit.hazard(Vector3(0, 0.1, 0.66), 3.3, 0.14)
	kit.group(Vector3(0, 0.2, 0), Vector3(0, 0, LEAN), _tank.bind(kit, motion))


static func _tank(kit: DressKit, motion: PowerMotion) -> void:
	var paint := kit.zone.trim.lightened(0.04)
	kit.piece.rust = 0.2
	kit.box(paint, Vector3(1.9, 1.66, 0.86), Vector3(0, 0.96, 0), Vector3.ZERO, 0.09)
	kit.piece.rust = 0.0
	kit.box(paint.lightened(0.1), Vector3(2.06, 0.11, 1.0), Vector3(0, 1.84, 0), Vector3.ZERO, 0.03)
	for x in 9:
		MetalParts.bolts(kit, paint.lightened(0.35), [Vector3(-0.92 + x * 0.23, 1.84, 0.51)], 0.026)
	for side: float in [-1.0, 1.0]:
		for y: float in [0.5, 1.56]:
			kit.rod(paint.darkened(0.3), Vector3(side * 0.9, y, 0.14), Vector3(side * 1.55, y, 0.14), 0.07, 10)
		for fin in 7:
			# The last ones on the side that burst are bent out.
			var bent := 0.1 * maxf(fin - 3.0, 0.0) if side > 0.0 else 0.0
			kit.box(paint.darkened(0.1 if fin % 2 == 0 else 0.24), Vector3(0.06, 1.42, 0.56), Vector3(side * (1.06 + fin * 0.085) + bent * 0.3, 1.0 - bent * 0.2, 0.1),
				Vector3(0, side * -0.12, -bent), 0.016)
	_burst(kit, motion, paint)
	for index in 3:
		var x := -0.66 + index * 0.66
		kit.cyl(paint.darkened(0.2), 0.19, 0.12, Vector3(x, 1.94, 0))
		match index:
			0:
				PowerProps.insulator(kit, Vector3(x, TOP, 0), 0.19, 7)
			1:
				# Snapped: two sheds and a jagged stump.
				PowerProps.insulator(kit, Vector3(x, TOP, 0), 0.19, 2)
				kit.rod(PowerProps.COPPER, Vector3(x, TOP + 0.2, 0), Vector3(x + 0.1, TOP + 0.5, 0.05), 0.03, 6)
			2:
				kit.group(Vector3(x, TOP, 0), Vector3(0.1, 0, -0.42), func() -> void: PowerProps.insulator(kit, Vector3.ZERO, 0.19, 7))
	motion.arc(kit, Vector3(-0.66, TOP + 0.74, 0.05), Vector3(0.1, TOP + 0.5, 0.05))
	motion.arc(kit, Vector3(0.1, TOP + 0.5, 0.05), Vector3(0.98, TOP + 0.68, 0.1))
	kit.vapor(Vector3(0.45, 1.3, 0.5), Color(0.05, 0.05, 0.055, 0.55), 0.75, 1.0, 14)
	MetalParts.nameplate(kit, "TX-02  230kV", Vector3(-0.5, 1.5, 0.45), Vector2(0.66, 0.15))
	MetalParts.warning(kit, Vector3(-0.5, 1.06, 0.45), 0.44)
	kit.path(DressKit.DARK, [Vector3(-0.8, 0.5, 0.45), Vector3(-1.1, 0.1, 0.75), Vector3(-1.9, -0.14, 0.9), Vector3(-2.3, -0.16, 0.5)], 0.045)


## The hole in its side, the winding behind it and the heat still in its edge.
static func _burst(kit: DressKit, motion: PowerMotion, paint: Color) -> void:
	var at := Vector3(0.42, 0.98, 0.44)
	Soot.stain(kit, at + Vector3(0, 0.12, 0.05), Vector2(1.9, 2.1), 0.95)
	BurstPlate.open(kit, at + Vector3(0, 0, 0.06), Vector2(0.5, 0.52), paint.darkened(0.45))
	for turn in 6:
		kit.rod(PowerProps.COPPER.darkened(0.3 if turn % 2 == 0 else 0.1), at + Vector3(-0.26, -0.26 + turn * 0.1, 0.07), at + Vector3(0.28, -0.24 + turn * 0.1, 0.07), 0.032, 6)
	var lead := motion.part(kit, at + Vector3(0.1, -0.1, 0.05), func(own: DressKit) -> void:
		own.hose(PowerProps.COPPER.darkened(0.15), [Vector3.ZERO, Vector3(0.06, 0.02, 0.2), Vector3(0.14, -0.4, 0.26)], 0.03))
	motion.sway(lead, Vector3.BACK, 0.09, 2.4)
	motion.live_wire(lead, Vector3(0.14, -0.44, 0.28), 1.8)


## What ran out of it, black and flat on the floor.
static func _oil(kit: DressKit) -> void:
	var rim: Array[Vector2] = []
	for index in 20:
		var a := TAU * index / 20.0
		rim.append(Vector2(cos(a) * 1.7, sin(a) * 0.55) * (1.0 + 0.16 * sin(a * 3.0 + 1.0) + 0.08 * sin(a * 5.0)))
	kit.slab(Color(0.02, 0.022, 0.028), rim, 0.01, Vector3(0.9, 0.012, 1.15), Vector3(-PI / 2.0, 0, 0), 0.0)
