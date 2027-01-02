class_name BlasterModel
## Geometry of the Blaster on a HopeRig: a slim android in bone white armor over black cables, with
## broad faceted pauldrons, three bars of light on its chest and a heavy plasma cannon for a left
## forearm, cased in plates that lift as it charges.

const ORB_RADIUS := 0.075
const MUZZLE := -0.57
## Around the barrel, the sides its cooling vents sit on: on top once it aims, and the two flanks.
const VENT_ANGLES: Array[float] = [-PI / 2.0, 0.0, PI / 2.0]
## The arm that carries the cannon: the left one.
const ARM := 1


class Parts:
	## Where the shot leaves from, with the `Orb` and its `Glow`.
	var muzzle: Node3D
	## Cooling vents over the plasma chamber, which lift as it charges.
	var vents: Array[Node3D] = []


static func build(rig: HopeRig, palette: EnemyPalette) -> Parts:
	var b := MeshBuilder.new()
	var color: Color = ConfigService.enemy_palette["blaster_plasma"]
	var plasma := CelMaterials.glow(color, 1.8)
	AndroidHead.neck(b, palette)
	b.build(rig.neck)
	AndroidHead.head(b, palette)
	b.build(rig.head)
	AndroidTorso.chest(b, palette)
	for step in 3:
		b.box(plasma, Vector3(0.062, 0.016, 0.012), MeshBuilder.place(0, 0.228 - step * 0.032, 0.142), 0.004)
	b.build(rig.chest)
	AndroidTorso.abdomen(b, palette)
	b.build(rig.spine)
	AndroidTorso.pelvis(b, palette, plasma)
	b.build(rig.hips)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		AndroidArm.upper(b, palette, side)
		_pauldron(b, palette, side)
		b.build(rig.shoulders[index])
		AndroidLeg.thigh(b, palette, side)
		_thigh_light(b, plasma, side)
		b.build(rig.thighs[index])
		AndroidLeg.knee(b, palette)
		AndroidLeg.shin(b, palette, side)
		b.build(rig.knees[index])
		AndroidLeg.foot(b, palette)
		b.build(rig.ankles[index])
	AndroidArm.forearm(b, palette, -1.0)
	b.build(rig.elbows[0])
	AndroidArm.hand(b, palette, -1.0)
	b.build(rig.wrists[0])
	return _cannon(b, rig, palette, plasma, color)


## A broad faceted cap over the shoulder, with a second plate under its edge.
static func _pauldron(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	var tilt := MeshBuilder.place(side * 0.048, 0.018, 0, 0, 0, -side * 0.42)
	b.loft(palette.armor, [Vector4(-0.05, 0.082, 0.1, 0), Vector4(0.012, 0.108, 0.118, 0), Vector4(0.068, 0.086, 0.096, 0),
		Vector4(0.1, 0.038, 0.05, 0)], 8, tilt)
	b.loft(palette.frame, [Vector4(-0.07, 0.064, 0.082, 0), Vector4(-0.046, 0.076, 0.096, 0)], 8, tilt)
	b.plate(palette.armor, MeshBuilder.outline([-0.058, 0.05, 0.062, 0.062, 0.084, -0.012, 0.02, -0.062, -0.062, -0.03], side),
		0.032, tilt * MeshBuilder.place(0, 0, 0.108), 0.012, 0.016)
	EnemyParts.bolts(b, palette.metal, tilt * MeshBuilder.place(0, 0, 0.126),
		[Vector2(side * -0.04, 0.03), Vector2(side * 0.05, 0.036)], 0.009)


## The long hexagon of light on the outer side of a thigh.
static func _thigh_light(b: MeshBuilder, plasma: Material, side: float) -> void:
	b.plate(plasma, MeshBuilder.outline([-0.016, 0.04, 0.0, 0.062, 0.016, 0.04, 0.016, -0.04, 0.0, -0.062, -0.016, -0.04]),
		0.01, MeshBuilder.place(side * 0.075, -0.085, -0.012, side * PI / 2.0), 0.002)


static func _cannon(b: MeshBuilder, rig: HopeRig, palette: EnemyPalette, plasma: Material, color: Color) -> Parts:
	var parts := Parts.new()
	var elbow: Node3D = rig.elbows[ARM]
	AndroidArm.elbow(b, palette)
	# The root of the cannon, swelling out of the elbow.
	b.loft(palette.armor, [Vector4(0.02, 0.052, 0.056, 0), Vector4(-0.05, 0.096, 0.1, 0), Vector4(-0.16, 0.108, 0.11, 0),
		Vector4(-0.185, 0.084, 0.086, 0)], 10)
	EnemyParts.fin(b, palette.armor, [-0.03, 0.06, -0.14, 0.01, -0.12, -0.13, -0.07, -0.09], 0.05)
	EnemyParts.collar(b, palette.metal, MeshBuilder.place(0, -0.15, 0), 0.105, 6, 0.01, PI / 6.0)
	# The plasma chamber, seen once the vents lift, and the spine behind it that they do not cover.
	b.cylinder(plasma, 0.07, 0.17, MeshBuilder.place(0, -0.27, 0), 12)
	for height: float in [-0.19, -0.35]:
		b.cylinder(palette.frame, 0.098, 0.022, MeshBuilder.place(0, height, 0), 12)
	b.box(palette.armor, Vector3(0.14, 0.17, 0.036), MeshBuilder.place(0, -0.27, -0.094), 0.012)
	# The front of the casing with its groove of light, then the stepped barrel and the bore.
	b.loft(palette.armor, [Vector4(-0.36, 0.106, 0.108, 0), Vector4(-0.43, 0.1, 0.102, 0)], 12)
	b.cylinder(plasma, 0.092, 0.014, MeshBuilder.place(0, -0.438, 0), 12)
	b.loft(palette.trim, [Vector4(-0.445, 0.096, 0.096, 0), Vector4(-0.5, 0.09, 0.09, 0), Vector4(-0.512, 0.068, 0.068, 0)], 12)
	b.cylinder(palette.frame, 0.07, 0.056, MeshBuilder.place(0, -0.535, 0), 12)
	b.cylinder(palette.ink, 0.048, 0.012, MeshBuilder.place(0, -0.565, 0), 12)
	b.cylinder(plasma, 0.032, 0.012, MeshBuilder.place(0, -0.571, 0), 10)
	b.build(elbow)
	for index in VENT_ANGLES.size():
		var vent := Node3D.new()
		var out := Basis(Vector3.UP, VENT_ANGLES[index]) * Vector3.BACK
		vent.position = out * 0.096 + Vector3(0, -0.185, 0)
		vent.basis = vent_basis(index, 0.0)
		elbow.add_child(vent)
		b.box(palette.armor, Vector3(0.136, 0.172, 0.026), MeshBuilder.place(0, -0.087, 0), 0.01)
		b.box(plasma, Vector3(0.09, 0.12, 0.006), MeshBuilder.place(0, -0.087, -0.015), 0.002)
		if is_zero_approx(VENT_ANGLES[index]):
			# The long slit that shows on top.
			b.box(palette.ink, Vector3(0.032, 0.126, 0.008), MeshBuilder.place(0, -0.087, 0.012), 0.002)
			b.box(plasma, Vector3(0.018, 0.11, 0.008), MeshBuilder.place(0, -0.087, 0.015), 0.002)
		else:
			# Three bars on each flank.
			b.box(palette.ink, Vector3(0.066, 0.086, 0.008), MeshBuilder.place(0, -0.087, 0.012), 0.002)
			for bar in 3:
				b.box(plasma, Vector3(0.05, 0.014, 0.008), MeshBuilder.place(0, -0.06 - bar * 0.027, 0.016), 0.002)
		b.cylinder(palette.metal, 0.01, 0.11, Transform3D(Basis(Vector3.BACK, PI / 2.0), Vector3.ZERO), 8)
		b.build(vent)
		parts.vents.append(vent)
	parts.muzzle = Node3D.new()
	parts.muzzle.position = Vector3(0, MUZZLE - 0.03, 0)
	elbow.add_child(parts.muzzle)
	var orb := Node3D.new()
	orb.name = "Orb"
	parts.muzzle.add_child(orb)
	b.ball(CelMaterials.glow(color.lerp(Color.WHITE, 0.4), 2.4), ORB_RADIUS, Transform3D.IDENTITY)
	b.build(orb)
	var light := OmniLight3D.new()
	light.name = "Glow"
	light.light_color = color
	light.omni_range = 1.4
	parts.muzzle.add_child(light)
	return parts


## How vent `index` stands, from closed over the chamber at 0 to lifted at 1.
static func vent_basis(index: int, open: float) -> Basis:
	return Basis(Vector3.UP, VENT_ANGLES[index]) * Basis(Vector3.RIGHT, -open * 0.6)
