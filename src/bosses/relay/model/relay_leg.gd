class_name RelayLeg
## One of its six heavy legs: a dark thigh up to a hubbed, armoured knee, a shin under a pointed plate and a
## round magnetic pad with slits of light. `hip<n>` swings it, `leg<n>` lifts it, `knee<n>` bends the shin and `foot<n>` keeps the
## sole on its surface.

## From the hip to the joint that lifts the leg.
const LIFT := 0.1
## From that joint, seen from the front and toward +X.
const KNEE := Vector2(0.56, 0.46)
const ANKLE := Vector2(0.9, -0.68)
## Height of the ankle over the sole.
const SOLE := 0.22
## Outline of the shin's armour as (share of the way from knee to ankle, offset outward): broad under the
## knee and down to a point.
const SHIN: Array = [0.05, 0.06, 0.12, 0.2, 0.3, 0.21, 0.62, 0.17, 0.8, 0.05, 0.6, -0.03, 0.32, -0.1, 0.1, -0.09]
## Radius of the disc it stands on.
const PAD := 0.18


static func build(b: MeshBuilder, boss: RelayVisual, core: Node3D, index: int) -> void:
	var p := boss.palette
	var side := -1.0 if index % 2 == 0 else 1.0
	var row := index / 2 - 1
	var hip := boss.joint(core, Vector3(side * RelayModel.HIP.x, RelayModel.HIP.y, row * RelayModel.HIP.z))
	hip.rotation.y = -side * row * RelayModel.SPLAY
	boss.j["hip%d" % index] = hip
	BossBlocks.block(b, p.trim, Vector3(0.2, 0.22, 0.26), MeshBuilder.place(side * 0.04, 0, 0), 0.05)
	b.build(hip)

	var leg := boss.joint(hip, Vector3(side * LIFT, 0, 0))
	boss.j["leg%d" % index] = leg
	var knee_at := Vector3(side * KNEE.x, KNEE.y, 0)
	BossBlocks.hub(b, p.trim, p.metal, 0.085, 0.2, Vector3.ZERO)
	_beam(b, p.frame, Vector3.ZERO, knee_at, 0.14, 0.16)
	_beam(b, p.trim, knee_at * 0.25, knee_at * 0.7, 0.17, 0.11)
	b.build(leg)

	var knee := boss.joint(leg, knee_at)
	boss.j["knee%d" % index] = knee
	var tip := Vector3(side * (ANKLE.x - KNEE.x), ANKLE.y - KNEE.y, 0)
	var along := Vector2(tip.x, tip.y)
	var out := Vector2(-along.y, along.x).normalized() * side
	BossBlocks.hub(b, p.trim, p.metal, 0.115, 0.25, Vector3.ZERO)
	# The cap over the knee, down its outer side.
	b.plate(p.armor, MeshBuilder.outline([-0.13, 0.1, -0.08, 0.17, 0.08, 0.16, 0.18, 0.04, 0.2, -0.1, 0.12, -0.06, 0.07, 0.07],
		side), 0.21, Transform3D.IDENTITY, 0.03)
	_beam(b, p.frame, Vector3.ZERO, tip, 0.13, 0.15)
	_beam(b, p.trim, tip * 0.55, tip * 0.95, 0.19, 0.19)
	var outline := PackedVector2Array()
	for i in range(0, SHIN.size(), 2):
		outline.append(along * SHIN[i] + out * SHIN[i + 1])
	b.plate(p.armor, outline, 0.24, Transform3D.IDENTITY, 0.045)
	BossBlocks.hub(b, p.trim, p.metal, 0.08, 0.2, tip)
	b.build(knee)

	var foot := boss.joint(knee, tip)
	boss.j["foot%d" % index] = foot
	BossBlocks.block(b, p.frame, Vector3(0.14, 0.1, 0.16), MeshBuilder.place(0, -0.05, 0), 0.03)
	b.loft(p.trim, [Vector4(-SOLE, PAD, PAD, 0), Vector4(-0.13, PAD, PAD, 0), Vector4(-0.085, PAD * 0.72, PAD * 0.72, 0)], 10)
	b.cylinder(p.frame, PAD + 0.012, 0.03, MeshBuilder.place(0, -SOLE + 0.015, 0), 10)
	var light := boss.shine("energy")
	for turn in 4:
		b.box(light, Vector3(0.11, 0.028, 0.02),
			MeshBuilder.place(0, -0.165, 0, TAU * turn / 4.0) * MeshBuilder.place(0, 0, PAD * 0.965), 0.004)
	b.build(foot)


## A square bar from one joint to the next.
static func _beam(b: MeshBuilder, material: Material, from: Vector3, to: Vector3, width: float, depth: float) -> void:
	var angle := Vector2(to.x - from.x, to.y - from.y).angle()
	var middle := (from + to) / 2.0
	BossBlocks.block(b, material, Vector3(from.distance_to(to), width, depth),
		MeshBuilder.place(middle.x, middle.y, middle.z, 0, 0, angle), 0.035)
