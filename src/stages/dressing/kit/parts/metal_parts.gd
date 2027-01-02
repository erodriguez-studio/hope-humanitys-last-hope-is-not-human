class_name MetalParts
## Hardware shared by the scenery: bolts, plates, louvres, wheels of valves, chains and gauges.

const STEEL := Color(0.42, 0.44, 0.48)
const BRASS := Color(0.66, 0.52, 0.24)
const PORCELAIN := Color(0.62, 0.68, 0.68)


static func bolts(k: DressKit, color: Color, points: Array, radius: float = 0.028) -> void:
	for at: Vector3 in points:
		k.fine.disc(color, radius, 0.03, at, 8)


## Four bolts just inside the corners of a face `size` wide centred on `at`.
static func corners(k: DressKit, color: Color, at: Vector3, size: Vector2, inset: float = 0.08, radius: float = 0.028) -> void:
	var half := size / 2.0 - Vector2(inset, inset)
	bolts(k, color, [at + Vector3(-half.x, -half.y, 0), at + Vector3(half.x, -half.y, 0),
		at + Vector3(half.x, half.y, 0), at + Vector3(-half.x, half.y, 0)], radius)


## A raised plate with a shadow gap around it, its face at `at.z`.
static func panel(k: DressKit, color: Color, size: Vector2, at: Vector3, bolted: bool = true) -> void:
	k.fine.box(color.darkened(0.55), Vector3(size.x + 0.04, size.y + 0.04, 0.02), at + Vector3(0, 0, -0.026), Vector3.ZERO, 0.004)
	k.box(color, Vector3(size.x, size.y, 0.05), at + Vector3(0, 0, -0.025), Vector3.ZERO, 0.02)
	if bolted:
		corners(k, color.lightened(0.3), at + Vector3(0, 0, 0.008), size, minf(0.08, minf(size.x, size.y) * 0.22), 0.022)


## Slanted slats over a dark opening.
static func louvres(k: DressKit, color: Color, at: Vector3, size: Vector2, pitch: float = 0.09) -> void:
	k.fine.box(DressKit.DARK, Vector3(size.x, size.y, 0.02), at + Vector3(0, 0, -0.012), Vector3.ZERO, 0.002)
	var count := maxi(1, int(size.y / pitch))
	for index in count:
		var y := -size.y / 2.0 + (index + 0.5) * size.y / count
		k.fine.box(color, Vector3(size.x, size.y / count * 0.5, 0.05), at + Vector3(0, y, 0.01), Vector3(0.55, 0, 0), 0.006)


## A bar handle on two standoffs.
static func handle(k: DressKit, color: Color, at: Vector3, length: float, upright: bool = true) -> void:
	var along := Vector3(0, length / 2.0, 0) if upright else Vector3(length / 2.0, 0, 0)
	k.fine.rod(color, at - along + Vector3(0, 0, 0.06), at + along + Vector3(0, 0, 0.06), 0.022, 8)
	for side: float in [-0.75, 0.75]:
		k.fine.rod(color.darkened(0.25), at + along * side, at + along * side + Vector3(0, 0, 0.06), 0.018, 6)


## A hand wheel with spokes and hub, facing the camera.
static func valve_wheel(k: DressKit, color: Color, at: Vector3, radius: float, spokes: int = 5) -> void:
	k.ring(color, at, radius, radius * 0.13, 20)
	for spoke in spokes:
		var a := TAU * spoke / spokes + 0.3
		k.piece.rod(color.darkened(0.15), at, at + Vector3(cos(a), sin(a), 0) * radius, radius * 0.07, 5)
	k.disc(color.darkened(0.3), radius * 0.22, at + Vector3(0, 0, 0.02), 0.07)
	k.fine.disc(STEEL, radius * 0.09, 0.03, at + Vector3(0, 0, 0.065), 8)


## A bolted collar around a pipe that runs along X, or along Y when `upright`.
static func flange(k: DressKit, color: Color, at: Vector3, radius: float, upright: bool = false) -> void:
	var turn := Vector3.ZERO if upright else Vector3(0, 0, PI / 2.0)
	for side: float in [-0.04, 0.04]:
		var shift := Vector3(0, side, 0) if upright else Vector3(side, 0, 0)
		k.cyl(color, radius * 1.32, 0.065, at + shift, turn)
	for index in 4:
		var a := -0.9 + index * 0.6
		var out := radius * 1.34
		var offset := Vector3(sin(a) * out, 0, cos(a) * out) if upright else Vector3(0, sin(a) * out, cos(a) * out)
		var bar := Vector3(0, 0.09, 0) if upright else Vector3(0.09, 0, 0)
		k.fine.rod(color.lightened(0.3), at + offset - bar, at + offset + bar, 0.018, 6)


## Links of a chain hanging `length` down from `top`, every other one seen edge on.
static func chain(k: DressKit, color: Color, top: Vector3, length: float, link: float = 0.15) -> void:
	var count := maxi(1, int(length / (link * 0.72)))
	for index in count:
		var middle := top + Vector3(0, -link * 0.5 - index * length / count, 0)
		if index % 2 == 0:
			var points := []
			for step in 11:
				var a := TAU * step / 10.0
				points.append(middle + Vector3(cos(a) * link * 0.28, sin(a) * link * 0.5, 0))
			for step in 10:
				k.fine.rod(color, points[step], points[step + 1], link * 0.1, 5)
		else:
			k.fine.rod(color.darkened(0.2), middle + Vector3(0, -link * 0.46, 0), middle + Vector3(0, link * 0.46, 0), link * 0.11, 6)


## A dial with its ticks, needle and bezel.
static func gauge(k: DressKit, at: Vector3, radius: float, needle: float, face := Color(0.84, 0.83, 0.74)) -> void:
	gauge_face(k, at, radius, face)
	var point := PI * 1.25 - PI * 1.5 * needle
	k.fine.rod(Color(0.72, 0.1, 0.08), at + Vector3(0, 0, 0.056), at + Vector3(cos(point) * radius * 0.78, sin(point) * radius * 0.78, 0.056), radius * 0.05, 4)


## The dial without its needle, for one that moves.
static func gauge_face(k: DressKit, at: Vector3, radius: float, face := Color(0.84, 0.83, 0.74)) -> void:
	k.disc(STEEL.darkened(0.3), radius * 1.2, at, 0.07)
	k.disc(face, radius, at + Vector3(0, 0, 0.035), 0.012)
	for tick in 9:
		var a := PI * 1.25 - PI * 1.5 * tick / 8.0
		var out := Vector3(cos(a), sin(a), 0)
		k.fine.rod(Color(0.7, 0.14, 0.1) if tick > 6 else DressKit.DARK, at + out * radius * 0.72 + Vector3(0, 0, 0.046), at + out * radius * 0.9 + Vector3(0, 0, 0.046), radius * 0.035, 4)
	k.fine.disc(DressKit.DARK, radius * 0.13, 0.03, at + Vector3(0, 0, 0.062), 8)


## A piston: barrel from `from`, polished rod to `to`.
static func piston(k: DressKit, color: Color, from: Vector3, to: Vector3, radius: float) -> void:
	var middle := from.lerp(to, 0.58)
	k.rod(color, from, middle, radius, 8)
	k.rod(Color(0.7, 0.72, 0.76), middle, to, radius * 0.6, 8)
	for end: Vector3 in [from, to]:
		k.disc(color.darkened(0.3), radius * 1.25, end, radius * 1.9)


## A yellow warning triangle with a bolt of lightning.
static func warning(k: DressKit, at: Vector3, size: float) -> void:
	k.fine.slab(DressKit.DARK, PackedVector2Array([Vector2(-size * 0.62, -size * 0.45), Vector2(size * 0.62, -size * 0.45), Vector2(0, size * 0.66)]), 0.012, at)
	k.fine.slab(DressKit.HAZARD, PackedVector2Array([Vector2(-size * 0.5, -size * 0.38), Vector2(size * 0.5, -size * 0.38), Vector2(0, size * 0.52)]), 0.012, at + Vector3(0, 0, 0.008))
	k.fine.slab(DressKit.DARK, PackedVector2Array([Vector2(size * 0.04, size * 0.3), Vector2(-size * 0.14, -size * 0.04), Vector2(0, -size * 0.02),
		Vector2(-size * 0.06, -size * 0.3), Vector2(size * 0.14, size * 0.08), Vector2(0, size * 0.06)]), 0.01, at + Vector3(0, 0, 0.018))


## A lettered plate.
static func nameplate(k: DressKit, text: String, at: Vector3, size: Vector2) -> void:
	k.fine.box(Color(0.7, 0.68, 0.6), Vector3(size.x, size.y, 0.014), at, Vector3.ZERO, 0.004)
	k.label(text, at + Vector3(0, 0, 0.012), size.y * 0.8, size.x * 0.9, Color(0.1, 0.1, 0.12))


## A guarded fan: blades behind hoops and spokes.
static func fan(k: DressKit, color: Color, at: Vector3, radius: float) -> void:
	k.disc(DressKit.DARK, radius, at, 0.03)
	var spin := k.random.randf() * TAU
	for blade in 5:
		var a := spin + TAU * blade / 5.0
		k.fine.slab(color.darkened(0.25), PackedVector2Array([Vector2(0.02, -0.02), Vector2(radius * 0.86, -radius * 0.08),
			Vector2(radius * 0.78, radius * 0.34), Vector2(0.02, 0.05)]), 0.012, at + Vector3(0, 0, 0.022), Vector3(0, 0, a))
	for hoop: float in [1.0, 0.68, 0.38]:
		k.ring(color.lightened(0.18), at + Vector3(0, 0, 0.055), radius * hoop, 0.012 if hoop < 1.0 else 0.035, 20)
	for spoke in 4:
		var a := PI / 4.0 + spoke * PI / 2.0
		k.fine.rod(color.lightened(0.18), at + Vector3(0, 0, 0.06), at + Vector3(cos(a) * radius, sin(a) * radius, 0.06), 0.012, 4)
	k.disc(color.lightened(0.3), radius * 0.15, at + Vector3(0, 0, 0.07), 0.05)
