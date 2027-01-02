class_name RipperModel
## Geometry of the Ripper on a HopeRig: a slim android in gray armor over black cables, with pointed
## pauldrons, a slit of light down its chest and, for a right forearm, the mouth a saber of light
## comes out of.

const BLADE_LENGTH := 0.98
## Where the saber leaves the right forearm.
const MOUTH := -0.31


## Returns the pivot of the blade.
static func build(rig: HopeRig, palette: EnemyPalette) -> Node3D:
	var b := MeshBuilder.new()
	var color: Color = ConfigService.enemy_palette["ripper_blade"]
	var glow := CelMaterials.glow(color, 1.7)
	AndroidHead.neck(b, palette)
	b.build(rig.neck)
	AndroidHead.head(b, palette)
	b.build(rig.head)
	AndroidTorso.chest(b, palette)
	b.box(glow, Vector3(0.016, 0.1, 0.012), MeshBuilder.place(0, 0.196, 0.142), 0.005)
	b.build(rig.chest)
	AndroidTorso.abdomen(b, palette)
	b.build(rig.spine)
	AndroidTorso.pelvis(b, palette, glow)
	b.build(rig.hips)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		AndroidArm.upper(b, palette, side)
		_pauldron(b, palette, side)
		b.build(rig.shoulders[index])
		if index == 0:
			_emitter(b, palette, side, glow)
		else:
			AndroidArm.forearm(b, palette, side)
		b.build(rig.elbows[index])
		AndroidLeg.thigh(b, palette, side)
		b.build(rig.thighs[index])
		AndroidLeg.knee(b, palette)
		b.box(glow, Vector3(0.012, 0.052, 0.01), MeshBuilder.place(0, -0.002, 0.097), 0.003)
		AndroidLeg.shin(b, palette, side)
		b.build(rig.knees[index])
		AndroidLeg.foot(b, palette)
		b.build(rig.ankles[index])
	AndroidArm.hand(b, palette, 1.0)
	b.build(rig.wrists[1])
	return _blade(rig, color)


## A pointed wing of armor reaching out past the shoulder and sweeping back.
static func _pauldron(b: MeshBuilder, palette: EnemyPalette, side: float) -> void:
	b.plate(palette.armor, MeshBuilder.outline(
		[-0.058, 0.072, 0.04, 0.086, 0.19, 0.128, 0.09, -0.002, 0.07, -0.056, -0.026, -0.022], side),
		0.125, Transform3D.IDENTITY, 0.028, 0.022)
	# The shaped flank of the wing, drawn out to a point behind.
	EnemyParts.fin(b, palette.armor, [0.07, -0.032, 0.08, 0.05, 0.0, 0.082, -0.18, 0.09, -0.075, 0.0, -0.048, -0.046],
		0.036, side * 0.102)
	b.box(palette.frame, Vector3(0.09, 0.024, 0.14), MeshBuilder.place(side * 0.055, -0.052, 0, 0, 0, -side * 0.5), 0.008)
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.066), [Vector2(side * -0.012, 0.052), Vector2(side * 0.03, -0.018)], 0.009)


## The blade arm has no hand: the forearm swells into a casing with slits of light and the mouth the
## blade grows out of.
static func _emitter(b: MeshBuilder, palette: EnemyPalette, side: float, glow: Material) -> void:
	AndroidArm.elbow(b, palette)
	b.loft(palette.armor, [Vector4(-0.02, 0.036, 0.042, 0), Vector4(-0.08, 0.062, 0.072, 0),
		Vector4(-0.2, 0.076, 0.084, 0), Vector4(-0.265, 0.056, 0.062, 0)], 8)
	EnemyParts.fin(b, palette.armor, [-0.02, 0.05, -0.12, 0.022, -0.096, -0.14, -0.046, -0.1], 0.036)
	EnemyParts.fin(b, palette.armor, [0.056, -0.046, -0.04, -0.034, -0.066, -0.212, 0.07, -0.252], 0.022, side * 0.071)
	for z: float in [0.022, -0.03]:
		b.box(glow, Vector3(0.008, 0.115, 0.02), MeshBuilder.place(side * 0.083, -0.145, z, 0, 0.12), 0.003)
	b.box(glow, Vector3(0.018, 0.115, 0.01), MeshBuilder.place(0, -0.15, 0.08), 0.003)
	b.cylinder(palette.frame, 0.066, 0.042, MeshBuilder.place(0, -0.278, 0), 10)
	b.cylinder(palette.metal, 0.055, 0.012, MeshBuilder.place(0, -0.302, 0), 10)
	b.cylinder(glow, 0.04, 0.012, MeshBuilder.place(0, MOUTH, 0), 10)
	EnemyParts.collar(b, palette.metal, MeshBuilder.place(0, -0.278, 0), 0.066, 4, 0.009, PI / 4.0)


## Returns its root, at the mouth of the right forearm: scaling it along Y draws the saber out.
static func _blade(rig: HopeRig, color: Color) -> Node3D:
	var root := EnergySaber.build(rig.elbows[0], color, BLADE_LENGTH, Vector3(0, MOUTH, 0))
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 0.7
	light.omni_range = 1.1
	light.position = Vector3(0, -BLADE_LENGTH * 0.55, 0)
	root.add_child(light)
	return root
