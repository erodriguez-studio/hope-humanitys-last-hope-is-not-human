class_name DespairDeath
## The end of DESPAIR up to where it comes apart: the blow throws it back, it drops to a knee and the virus
## twitches through it.

## Seconds of the blow, and from and to which it goes down.
const JOLT := 0.3
const DOWN := Vector2(0.2, 0.75)
## How high its hips are with one knee on the floor.
const HIPS := 0.6


static func pose(boss: DespairVisual) -> void:
	var t := boss.time
	var rig := boss.hope.rig()
	var jolt := sin(clampf(t / JOLT, 0.0, 1.0) * PI)
	var down := smoothstep(DOWN.x, DOWN.y, t)
	# The back leg folds ahead of the drop, or its foot would go through the floor.
	var fold := smoothstep(DOWN.x - 0.1, DOWN.x + 0.25, t)
	# The right knee to the floor, the left foot planted ahead.
	rig.hips.position = rig.hips.position.lerp(Vector3(0, HIPS, 0), down)
	_turn(rig.hips, Vector3.ZERO, down)
	_turn(rig.thighs[0], Vector3(0.05, 0, -0.08), down)
	_turn(rig.knees[0], Vector3(1.82, 0, 0), fold)
	_turn(rig.ankles[0], Vector3(-0.3, 0, 0), fold)
	_turn(rig.thighs[1], Vector3(-1.72, 0.1, 0), down)
	_turn(rig.knees[1], Vector3(1.72, 0, 0), down)
	_turn(rig.ankles[1], Vector3.ZERO, down)
	# Bowed over, the free hand on its knee and the cannon hanging.
	_turn(rig.spine, Vector3(0.4, 0, 0), down)
	_turn(rig.chest, Vector3(0.25, 0, 0), down)
	_turn(rig.neck, Vector3.ZERO, down)
	_turn(rig.head, Vector3(0.4, 0, 0), down)
	_turn(rig.shoulders[0], Vector3(-0.15, 0, -0.3), down)
	_turn(rig.elbows[0], Vector3(-0.25, 0, 0), down)
	DespairAnimator.reach(rig, Vector3(-0.08, -0.36, 0.3), down)
	rig.spine.rotation.x -= 0.45 * jolt
	rig.head.rotation.x -= 0.5 * jolt
	for side in 2:
		rig.shoulders[side].rotation.x += 0.8 * jolt
		rig.shoulders[side].rotation.z += (0.4 if side == 1 else -0.4) * jolt
	# The virus kicks in bursts while it is down.
	var kick := 1.0 if t > DOWN.y and sin(t * 23.0) + sin(t * 37.0) > 1.0 else 0.0
	rig.head.rotation.z += 0.3 * kick * signf(sin(t * 61.0))
	rig.chest.rotation.y += 0.2 * kick
	boss.hope.position.x = sin(t * 90.0) * 0.02 * kick
	boss.vein_material.set_shader_parameter("energy", 1.5)


static func _turn(joint: Node3D, euler: Vector3, weight: float) -> void:
	if weight > 0.0:
		joint.basis = joint.basis.slerp(Basis.from_euler(euler), weight)
