class_name MortarModel
## Geometry of the Mortar on a MortarRig: a slender arachnid. A small armored thorax carries a cluster
## of eyes, two fangs, a pair of feelers and a long launcher; behind a pinched waist, a teardrop abdomen
## hides its core under two hatches; eight thin, high-kneed legs.

const TUBE_LENGTH := 1.1


## Lit in `color` and built with `b`. Returns the flash at the mouth of the launcher, or null if it is not
## `armed` with one. `joint` is the material of the joints of its legs, the frame's and the lights' if null.
static func build(rig: MortarRig, palette: EnemyPalette, color: Color = ConfigService.enemy_palette["mortar_core"],
		armed: bool = true, b := MeshBuilder.new(), joint: Material = null) -> Node3D:
	var glow := CelMaterials.glow(color, 1.6)
	_thorax(b, rig, palette)
	_head(b, rig, palette, glow)
	_abdomen(b, rig, palette, glow)
	_core(b, rig, palette, color, glow)
	for index in MortarRig.LEGS:
		MortarLegModel.build(b, rig, palette, index, glow, joint)
	return _launcher(b, rig, palette, color, glow) if armed else null


static func _thorax(b: MeshBuilder, rig: MortarRig, palette: EnemyPalette) -> void:
	# Lofts run along +Z once turned over.
	var along := Basis(Vector3.RIGHT, PI / 2.0)
	b.loft(palette.frame, [Vector4(0.0, 0.08, 0.06, 0), Vector4(0.14, 0.19, 0.1, 0), Vector4(0.48, 0.18, 0.1, 0),
		Vector4(0.72, 0.09, 0.07, 0)], 8, Transform3D(along, Vector3.ZERO))
	# Faceted carapace with a low keel.
	b.loft(palette.armor, [Vector4(0.06, 0.1, 0.035, 0), Vector4(0.2, 0.23, 0.095, 0), Vector4(0.46, 0.21, 0.095, 0),
		Vector4(0.72, 0.11, 0.06, 0)], 6, Transform3D(along, Vector3(0, 0.05, 0)))
	EnemyParts.flank_bolts(b, palette.metal, 0.224, [Vector2(0.05, 0.22)], 0.016, true)
	EnemyParts.flank_bolts(b, palette.metal, 0.206, [Vector2(0.05, 0.45)], 0.016, true)
	EnemyParts.fin(b, palette.accent, [0.64, 0.1, 0.46, 0.21, 0.36, 0.13], 0.024)
	# Waist.
	b.rod(palette.frame, Vector3(0, 0.0, 0.05), Vector3(0, 0.05, -0.19), 0.062, 8)
	b.cylinder(palette.metal, 0.084, 0.03, Transform3D(along, Vector3(0, 0.02, -0.06)), 10)
	b.build(rig.torso)


static func _head(b: MeshBuilder, rig: MortarRig, palette: EnemyPalette, glow: Material) -> void:
	# Out past the roots of the front legs, so they do not hide it.
	b.box(palette.armor, Vector3(0.28, 0.2, 0.19), MeshBuilder.place(0, 0.02, 0.77), 0.06)
	b.box(palette.trim, Vector3(0.3, 0.05, 0.12), MeshBuilder.place(0, 0.125, 0.8, 0, 0.3), 0.018)
	b.box(palette.ink, Vector3(0.17, 0.125, 0.02), MeshBuilder.place(0, 0.02, 0.866), 0.008)
	palette.add_lens(b, Vector3(0, 0.02, 0.884), 0.064)
	for side: float in [-1.0, 1.0]:
		# The smaller eyes around the big one, as a spider has them.
		b.ball(palette.eye, 0.032, MeshBuilder.place(side * 0.108, 0.085, 0.855))
		b.ball(palette.eye, 0.023, MeshBuilder.place(side * 0.115, -0.022, 0.86))
		b.ball(palette.eye, 0.02, MeshBuilder.place(side * 0.145, 0.052, 0.8))
		# Feelers reaching forward and down.
		var elbow := Vector3(side * 0.25, -0.04, 0.99)
		b.rod(palette.metal, Vector3(side * 0.13, -0.06, 0.72), elbow, 0.026, 6)
		b.rod(palette.trim, elbow, Vector3(side * 0.2, -0.33, 1.09), 0.018, 6)
		b.ball(palette.frame, 0.034, Transform3D(Basis.IDENTITY, elbow))
		b.rod(palette.metal, Vector3(side * 0.08, 0.12, 0.76), Vector3(side * 0.2, 0.34, 0.69), 0.007, 5)
		b.ball(glow, 0.019, MeshBuilder.place(side * 0.2, 0.34, 0.69))
	EnemyParts.flank_bolts(b, palette.metal, 0.141, [Vector2(0.03, 0.73), Vector2(-0.03, 0.8)], 0.012, true)
	b.build(rig.torso)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		b.ball(palette.frame, 0.045, Transform3D.IDENTITY)
		# A thick root and a long curved fang.
		b.loft(palette.armor, [Vector4(0, 0.052, 0.055, 0), Vector4(-0.14, 0.036, 0.04, 0)], 6,
			MeshBuilder.place(0, 0, 0, side * 0.15, -0.55))
		var tip := Basis.from_euler(Vector3(-0.55, side * 0.15, 0)) * Vector3(0, -0.13, 0)
		EnemyParts.claw(b, palette.metal, 0.27, 0.036, MeshBuilder.place(tip.x, tip.y, tip.z, -side * PI / 2.0, -0.25))
		b.build(rig.jaws[index])


static func _abdomen(b: MeshBuilder, rig: MortarRig, palette: EnemyPalette, glow: Material) -> void:
	var at := Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 0.08, 0))
	b.loft(palette.armor, [Vector4(-1.16, 0.03, 0.03, 0), Vector4(-0.98, 0.2, 0.18, 0), Vector4(-0.7, 0.3, 0.26, 0),
		Vector4(-0.4, 0.25, 0.22, 0), Vector4(-0.15, 0.065, 0.065, 0)], 8, at)
	# Glowing seams round it.
	for seam: Vector3 in [Vector3(-0.9, 0.238, 0.21), Vector3(-0.37, 0.236, 0.209)]:
		b.loft(glow, [Vector4(seam.x - 0.012, seam.y, seam.z, 0), Vector4(seam.x + 0.012, seam.y, seam.z, 0)], 8, at)
	b.box(palette.frame, Vector3(0.18, 0.06, 0.5), MeshBuilder.place(0, -0.16, -0.64), 0.02)
	# The hourglass on its flanks.
	for side: float in [-1.0, 1.0]:
		EnemyParts.fin(b, palette.accent, [-0.56, 0.17, -0.8, 0.17, -0.71, 0.08, -0.82, -0.01, -0.54, -0.01,
			-0.65, 0.08], 0.022, side * 0.292)
	# Plate bolts along its flanks, ahead of the hourglass and behind it.
	EnemyParts.flank_bolts(b, palette.metal, 0.24, [Vector2(0.13, -0.46), Vector2(0.03, -0.46)], 0.016, true)
	EnemyParts.flank_bolts(b, palette.metal, 0.212, [Vector2(0.12, -0.91), Vector2(0.04, -0.91)], 0.016, true)
	EnemyParts.spike(b, palette.metal, 0.22, 0.045, MeshBuilder.place(0, 0.08, -1.13, 0, -PI / 2.0 - 0.15))
	for step in 2:
		EnemyParts.spike(b, palette.trim, 0.12 - step * 0.025, 0.03,
			MeshBuilder.place(0, 0.3 - step * 0.075, -0.84 - step * 0.14, 0, -0.75))
	# The socket the hatches close on.
	b.cylinder(palette.frame, 0.14, 0.05, MeshBuilder.place(0, 0.31, MortarRig.ABDOMEN), 12)
	b.build(rig.torso)


static func _core(b: MeshBuilder, rig: MortarRig, palette: EnemyPalette, color: Color, glow: Material) -> void:
	var bright := CelMaterials.glow(color, 2.6)
	b.cylinder(palette.frame, 0.115, 0.04, MeshBuilder.place(0, 0.02, 0), 12)
	b.cylinder(bright, 0.095, 0.19, MeshBuilder.place(0, 0.135, 0), 10)
	b.cylinder(palette.metal, 0.11, 0.03, MeshBuilder.place(0, 0.24, 0), 12)
	for index in 3:
		var turn := Basis(Vector3.UP, TAU * index / 3.0)
		b.box(palette.frame, Vector3(0.022, 0.19, 0.022), Transform3D(turn, turn * Vector3(0, 0.13, 0.102)), 0.005)
	b.build(rig.core)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		b.box(palette.armor, Vector3(0.13, 0.045, 0.32), MeshBuilder.place(-side * 0.065, 0, 0), 0.016)
		b.box(palette.accent, Vector3(0.03, 0.018, 0.22), MeshBuilder.place(-side * 0.07, 0.026, 0), 0.004)
		b.build(rig.hatches[index])


static func _launcher(b: MeshBuilder, rig: MortarRig, palette: EnemyPalette, color: Color, glow: Material) -> Node3D:
	var across := Basis(Vector3.BACK, PI / 2.0)
	# A narrow yoke and its piston, fixed to the thorax.
	for side: float in [-1.0, 1.0]:
		b.plate(palette.trim, MeshBuilder.outline([0.0, 0.11, 0.28, 0.11, 0.17, 0.31, 0.07, 0.31]),
			0.04, MeshBuilder.place(side * 0.155, 0, 0, -PI / 2.0), 0.012)
		b.cylinder(palette.metal, 0.045, 0.03, Transform3D(across, Vector3(side * 0.18, MortarRig.MOUNT.y, MortarRig.MOUNT.z)), 10)
	EnemyParts.piston(b, palette, Vector3(0, 0.14, 0.52), Vector3(0, 0.29, 0.34), 0.032)
	b.build(rig.torso)
	b.cylinder(palette.frame, 0.095, 0.27, Transform3D(across, Vector3.ZERO), 12)
	b.loft(palette.metal, [
		Vector4(-0.12, 0.09, 0.09, 0), Vector4(0.0, 0.115, 0.115, 0), Vector4(TUBE_LENGTH, 0.095, 0.095, 0)], 12)
	# Armored breech with three rounds clipped on each side.
	b.loft(palette.armor, [Vector4(-0.26, 0.08, 0.08, 0), Vector4(-0.18, 0.135, 0.135, 0), Vector4(0.13, 0.135, 0.135, 0),
		Vector4(0.18, 0.115, 0.115, 0)], 8)
	for side: float in [-1.0, 1.0]:
		for shell in 3:
			var x := side * 0.158
			var z := (shell - 1) * 0.072
			b.cylinder(palette.metal, 0.032, 0.15, MeshBuilder.place(x, -0.05, z), 8)
			b.cylinder(palette.accent, 0.034, 0.025, MeshBuilder.place(x, -0.07, z), 8)
			b.loft(glow, [Vector4(0.025, 0.028, 0.028, 0), Vector4(0.09, 0.004, 0.004, 0)], 8, MeshBuilder.place(x, 0, z))
	EnemyParts.collar(b, palette.metal, MeshBuilder.place(0, -0.14, 0), 0.128, 8, 0.014)
	for height: float in [0.36, 0.68]:
		b.cylinder(palette.frame, 0.127, 0.065, MeshBuilder.place(0, height, 0), 12)
		b.cylinder(palette.accent, 0.132, 0.018, MeshBuilder.place(0, height, 0), 12)
	b.box(palette.armor, Vector3(0.05, 0.55, 0.05), MeshBuilder.place(0, 0.46, 0.125), 0.015)
	# Muzzle brake: a collar with blocks around the mouth.
	b.cylinder(palette.frame, 0.132, 0.1, MeshBuilder.place(0, TUBE_LENGTH - 0.06, 0), 12)
	for index in 6:
		var turn := Basis(Vector3.UP, TAU * index / 6.0)
		b.box(palette.trim, Vector3(0.075, 0.12, 0.045), Transform3D(turn, turn * Vector3(0, TUBE_LENGTH - 0.02, 0.135)), 0.012)
	b.cylinder(palette.ink, 0.08, 0.02, MeshBuilder.place(0, TUBE_LENGTH + 0.004, 0), 12)
	b.build(rig.tube)
	var flash := Node3D.new()
	flash.position = Vector3(0, TUBE_LENGTH + 0.12, 0)
	rig.tube.add_child(flash)
	b.ball(CelMaterials.glow(color.lerp(Color.WHITE, 0.4), 2.4), 0.15, Transform3D.IDENTITY)
	for index in 6:
		var turn := Basis(Vector3.UP, TAU * index / 6.0) * Basis(Vector3.RIGHT, 0.85)
		EnemyParts.spike(b, CelMaterials.glow(color, 2.0), 0.42, 0.055, Transform3D(turn, Vector3.ZERO))
	b.build(flash)
	flash.visible = false
	return flash
