class_name SpinnerModel
## Geometry of the spinner: an armored core with a red eye over a flat wheel of four hooked blades.
## Each blade, and each large piece of the core, is a mesh of its own so a wreck can scatter them.

const BLADES := 4
## Where the wheel turns: under the eye.
const HUB := Vector3(0, -0.165, 0.08)
## Tipped toward the camera, or seen level the blades would be a thin line.
const TILT := 0.22


class Parts:
	## Where the wheel sits, and how it tips.
	var mount: Node3D
	## The wheel of blades, which turns.
	var rotor: Node3D


static func build(body: Node3D, palette: EnemyPalette) -> Parts:
	var parts := Parts.new()
	var b := MeshBuilder.new()
	for piece: Callable in [_shell, _face, _crest, _thruster]:
		piece.call(b, palette)
		b.build(body)
	parts.mount = Node3D.new()
	parts.mount.position = HUB
	parts.mount.rotation.x = TILT
	body.add_child(parts.mount)
	parts.rotor = Node3D.new()
	parts.mount.add_child(parts.rotor)
	_hub(b, palette)
	b.build(parts.rotor)
	var flat := Basis(Vector3.RIGHT, -PI / 2.0)
	for index in BLADES:
		_blade(b, palette, Transform3D(Basis(Vector3.UP, TAU * index / BLADES) * flat, Vector3.ZERO))
		b.build(parts.rotor)
	return parts


## The faceted body and the armored pod on each flank.
static func _shell(b: MeshBuilder, palette: EnemyPalette) -> void:
	var front := Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)
	b.loft(palette.armor, [Vector4(-0.1, 0.08, 0.075, 0), Vector4(-0.05, 0.145, 0.13, 0), Vector4(0.08, 0.183, 0.163, 0),
		Vector4(0.15, 0.175, 0.155, 0), Vector4(0.19, 0.14, 0.125, 0)], 8, front)
	b.loft(palette.ink, [Vector4(0.026, 0.171, 0.153, 0), Vector4(0.036, 0.174, 0.156, 0)], 8, front)
	for side: float in [-1.0, 1.0]:
		EnemyParts.fin(b, palette.armor, [-0.07, -0.06, 0.1, -0.06, 0.15, 0.0, 0.1, 0.085, -0.03, 0.1, -0.09, 0.03],
			0.05, side * 0.18)
		EnemyParts.fin(b, palette.accent, [-0.07, -0.045, 0.108, -0.045, 0.125, -0.022, -0.075, -0.022], 0.058, side * 0.18)
		EnemyParts.vent(b, palette, MeshBuilder.place(side * 0.206, 0.028, 0.0, side * PI / 2.0), Vector2(0.08, 0.055), 3)
	EnemyParts.flank_bolts(b, palette.metal, 0.207, [Vector2(-0.002, 0.095), Vector2(0.068, -0.03)], 0.011, true)


## The eye in its bezel, the cheek plates and the jaw.
static func _face(b: MeshBuilder, palette: EnemyPalette) -> void:
	var front := Basis(Vector3.RIGHT, PI / 2.0)
	b.cylinder(palette.frame, 0.122, 0.03, Transform3D(front, Vector3(0, 0, 0.195)), 16)
	b.cylinder(palette.metal, 0.097, 0.014, Transform3D(front, Vector3(0, 0, 0.212)), 16)
	b.cylinder(palette.ink, 0.084, 0.012, Transform3D(front, Vector3(0, 0, 0.219)), 16)
	palette.add_lens(b, Vector3(0, 0, 0.226), 0.068)
	# Four clamps holding the lens.
	for index in 4:
		var angle := PI * 0.25 + index * PI * 0.5
		b.box(palette.frame, Vector3(0.036, 0.022, 0.02),
			MeshBuilder.place(cos(angle) * 0.084, sin(angle) * 0.084, 0.231, 0, 0, angle), 0.004)
	EnemyParts.bolts(b, palette.metal, MeshBuilder.place(0, 0, 0.212), EnemyParts.circle(0.11, 8, PI / 8.0), 0.008)
	for side: float in [-1.0, 1.0]:
		b.plate(palette.frame, MeshBuilder.outline([0.108, -0.012, 0.166, 0.004, 0.148, -0.082, 0.096, -0.098], side),
			0.03, MeshBuilder.place(0, 0, 0.188), 0.008)
		EnemyParts.bolt(b, palette.metal, MeshBuilder.place(side * 0.135, -0.045, 0.204), 0.009)
	b.plate(palette.frame, MeshBuilder.outline([-0.08, -0.094, 0.08, -0.094, 0.052, -0.138, -0.052, -0.138]),
		0.06, MeshBuilder.place(0, 0, 0.185), 0.01)
	for x: float in [-0.028, 0.0, 0.028]:
		b.box(palette.ink, Vector3(0.012, 0.024, 0.012), MeshBuilder.place(x, -0.113, 0.217), 0.002)


## The yellow brow hooding the eye, the plate on top, its fin and the antenna.
static func _crest(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.plate(palette.trim, MeshBuilder.outline(
		[-0.138, 0.082, -0.108, 0.138, 0.108, 0.138, 0.138, 0.082, 0.05, 0.097, -0.05, 0.097]),
		0.09, MeshBuilder.place(0, 0.012, 0.18, 0, 0.12), 0.012)
	for side: float in [-1.0, 1.0]:
		EnemyParts.bolt(b, palette.frame, MeshBuilder.place(side * 0.09, 0.124, 0.239, 0, 0.12), 0.01)
	b.box(palette.armor, Vector3(0.2, 0.036, 0.15), MeshBuilder.place(0, 0.163, 0.035), 0.014)
	EnemyParts.fin(b, palette.accent, [-0.07, 0.17, 0.09, 0.17, 0.02, 0.222, -0.11, 0.285, -0.09, 0.215], 0.03)
	b.rod(palette.frame, Vector3(0.085, 0.16, -0.01), Vector3(0.132, 0.285, -0.04), 0.01, 6)
	b.ball(palette.eye, 0.022, MeshBuilder.place(0.132, 0.29, -0.04))


## The neck the wheel turns on and the nozzle that holds it up.
static func _thruster(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.cylinder(palette.frame, 0.08, 0.14, MeshBuilder.place(0, -0.16, HUB.z), 10)
	b.loft(palette.metal, [Vector4(-0.275, 0.078, 0.078, HUB.z), Vector4(-0.215, 0.054, 0.054, HUB.z)], 10)
	b.cylinder(palette.eye, 0.056, 0.01, MeshBuilder.place(0, -0.278, HUB.z), 10)
	for yaw: float in [PI / 2.0, -PI / 2.0, PI]:
		b.box(palette.armor, Vector3(0.018, 0.07, 0.05),
			MeshBuilder.place(sin(yaw) * 0.085, -0.236, HUB.z + cos(yaw) * 0.085, yaw), 0.004)


## The stepped ring the blades are bolted to, with its lights and the teeth between them.
static func _hub(b: MeshBuilder, palette: EnemyPalette) -> void:
	b.cylinder(palette.frame, 0.235, 0.045, Transform3D.IDENTITY, 16)
	b.cylinder(palette.ink, 0.215, 0.054, Transform3D.IDENTITY, 16)
	b.cylinder(palette.metal, 0.197, 0.062, Transform3D.IDENTITY, 16)
	b.cylinder(palette.frame, 0.178, 0.07, Transform3D.IDENTITY, 16)
	var up := Basis(Vector3.RIGHT, -PI / 2.0)
	for index in BLADES:
		var angle := PI * 0.25 + TAU * index / BLADES
		var out := Vector3(cos(angle), 0, -sin(angle))
		EnemyParts.spike(b, palette.metal, 0.12, 0.032, Transform3D(Basis(Quaternion(Vector3.UP, out)), out * 0.215))
		b.box(palette.eye, Vector3(0.062, 0.024, 0.012),
			Transform3D(Basis(Vector3.UP, angle) * up, out * 0.14 + Vector3(0, 0.036, 0)), 0.003)
		for off: float in [-0.4, 0.4]:
			var at := Vector3(cos(angle + off), 0, -sin(angle + off)) * 0.152 + Vector3(0, 0.035, 0)
			EnemyParts.bolt(b, palette.metal, Transform3D(up, at), 0.011)


## A blade reaching out along +X of `at` and flat on its XY, hooked and red on the edge that leads
## the spin, toothed along its back.
static func _blade(b: MeshBuilder, palette: EnemyPalette, at: Transform3D) -> void:
	b.plate(palette.metal, MeshBuilder.outline([0.19, -0.06, 0.3, -0.095, 0.42, -0.135, 0.5, -0.165, 0.575, -0.2,
		0.545, -0.095, 0.49, -0.02, 0.415, 0.04, 0.37, 0.036, 0.366, 0.09, 0.312, 0.056, 0.29, 0.106, 0.244, 0.066,
		0.19, 0.07]), 0.028, at, 0.009)
	b.plate(palette.accent, MeshBuilder.outline(
		[0.28, -0.089, 0.42, -0.135, 0.5, -0.165, 0.575, -0.2, 0.548, -0.132, 0.49, -0.118, 0.41, -0.088, 0.29, -0.05]),
		0.036, at, 0.005)
	b.plate(palette.frame, MeshBuilder.outline(
		[0.22, -0.006, 0.37, -0.03, 0.47, -0.074, 0.52, -0.104, 0.48, -0.036, 0.4, 0.014, 0.22, 0.036]),
		0.044, at, 0.008)
	b.plate(palette.ink, MeshBuilder.outline([0.3, -0.064, 0.4, -0.088, 0.428, -0.068, 0.31, -0.04]), 0.033, at, 0.002)
	# The clamp that holds it to the wheel.
	b.box(palette.frame, Vector3(0.1, 0.12, 0.056), at * MeshBuilder.place(0.235, 0.002, 0), 0.012)
	b.box(palette.trim, Vector3(0.018, 0.126, 0.062), at * MeshBuilder.place(0.272, 0.002, 0), 0.004)
	for y: float in [-0.028, 0.032]:
		EnemyParts.bolt(b, palette.metal, at * MeshBuilder.place(0.22, y, 0.028), 0.014)
