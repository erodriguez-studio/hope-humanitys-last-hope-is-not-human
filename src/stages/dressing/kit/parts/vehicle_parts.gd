class_name VehicleParts
## Wheels and lights for whatever rolled.

const RUBBER := Color(0.045, 0.047, 0.06)


## A tyred wheel facing the camera, its axle along Z.
static func wheel(k: DressKit, at: Vector3, radius: float, width: float, hub: Color, spokes: int = 5) -> void:
	var half := width / 2.0
	var turn := Vector3(PI / 2.0, 0, 0)
	k.loft(RUBBER, [Vector4(-half, radius * 0.86, radius * 0.86, 0), Vector4(-half * 0.6, radius, radius, 0),
		Vector4(half * 0.6, radius, radius, 0), Vector4(half, radius * 0.86, radius * 0.86, 0)], at, turn, 18)
	var face := at + Vector3(0, 0, half)
	var blocks := int(radius * 56.0)
	for block in blocks:
		var a := TAU * block / blocks
		k.fine.box(RUBBER.lightened(0.14), Vector3(radius * 0.09, radius * 0.14, 0.014),
				face + Vector3(cos(a) * radius * 0.75, sin(a) * radius * 0.75, 0.006), Vector3(0, 0, a + 1.2), 0.004)
	k.disc(hub.darkened(0.35), radius * 0.6, face, 0.04)
	k.ring(hub, face + Vector3(0, 0, 0.025), radius * 0.54, radius * 0.055, 18)
	for spoke in spokes:
		var a := TAU * spoke / spokes + 0.2
		k.piece.rod(hub, face + Vector3(0, 0, 0.03), face + Vector3(cos(a) * radius * 0.5, sin(a) * radius * 0.5, 0.03), radius * 0.075, 5)
	k.disc(hub.lightened(0.15), radius * 0.2, face + Vector3(0, 0, 0.05), 0.06)
	for nut in spokes:
		var a := TAU * (nut + 0.5) / spokes + 0.2
		k.fine.disc(hub.lightened(0.35), radius * 0.045, 0.03, face + Vector3(cos(a) * radius * 0.3, sin(a) * radius * 0.3, 0.04), 6)


## A lamp in its housing, dead or still lit.
static func light(k: DressKit, at: Vector3, radius: float, color: Color, lit: bool) -> void:
	k.disc(Color(0.55, 0.57, 0.62), radius * 1.3, at, 0.06)
	if lit:
		k.fine.glow(color, Vector3(radius * 1.5, radius * 1.5, 0.02), at + Vector3(0, 0, 0.035), Vector3.ZERO, 1.3)
	else:
		k.disc(color.darkened(0.45), radius, at + Vector3(0, 0, 0.03), 0.02)
	k.fine.box(Color(0.9, 0.93, 0.96), Vector3(radius * 0.5, radius * 0.18, 0.006), at + Vector3(-radius * 0.3, radius * 0.4, 0.048), Vector3(0, 0, 0.6), 0.002)
