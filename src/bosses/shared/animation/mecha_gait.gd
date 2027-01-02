class_name MechaGait
## Legs of the walking mechas: a hip, a knee and an ankle hanging down -Y, the knee bending forward and
## the sole staying level.


## Adds the joints of leg `index` under `parent` and names them in the boss.
static func joints(boss: BossVisual, parent: Node3D, index: int, hip_at: Vector3, thigh: float, shin: float) -> void:
	var hip := boss.joint(parent, hip_at)
	var knee := boss.joint(hip, Vector3(0, -thigh, 0))
	boss.j["leg%d" % index] = hip
	boss.j["knee%d" % index] = knee
	boss.j["ankle%d" % index] = boss.joint(knee, Vector3(0, -shin, 0))


## Poses a leg bent `crouch` radians, `phase` into a stride of `swing` radians (0 stands still).
static func pose(boss: BossVisual, index: int, crouch: float, phase: float = 0.0, swing: float = 0.0) -> void:
	var lift := maxf(cos(phase), 0.0) * swing * 1.5
	var hip := -crouch - sin(phase) * swing - lift * 0.35
	var knee := crouch * 2.0 + lift
	boss.j["leg%d" % index].rotation.x = hip
	boss.j["knee%d" % index].rotation.x = knee
	boss.j["ankle%d" % index].rotation.x = -(hip + knee)


## How far the hips come down so that bent or striding legs still reach the floor.
static func drop(length: float, crouch: float, phase: float = 0.0, swing: float = 0.0) -> float:
	return length * (2.0 - cos(crouch) - cos(sin(phase) * swing))
