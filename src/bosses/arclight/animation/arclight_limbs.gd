## Its legs and arms, solved from where its feet and hands have to be. Both are two bones hanging down -Y
## that bend in one plane. A pose of a limb is (swing forward or back, bend of its knee or elbow, out to the side).

const THIGH := ArclightModel.THIGH
const SHIN := ArclightModel.SHIN
const UPPER := ArclightArm.UPPER
## From its elbow to the tips of its fingers.
const FORE := 1.17
## Where its ankles stand at rest.
const STAND := Vector3(0.32 + (THIGH + SHIN) * 0.1296, ArclightModel.SOLE, 0)
## From the ankle to the toe and to the heel, along the sole.
const TOE := 0.46
const HEEL := 0.3

## The walk: share of a stride each foot spends on the floor, how far it reaches each way and how high it lifts.
const PLANTED := 0.58
const REACH := 0.74
const LIFT := 0.26


static func side(index: int) -> float:
	return -1.0 if index == 0 else 1.0


## Strides a second that keep the planted foot from sliding at `speed`, in its own units.
static func cadence(speed: float) -> float:
	return speed * PLANTED / (2.0 * REACH)


## How far a foot is from where it rests, `phase` into a stride toward `along`, and in W how much its toe
## points down.
static func stride(phase: float, along: Vector3) -> Vector4:
	var at := fposmod(phase, 1.0)
	if at < PLANTED:
		var share := at / PLANTED
		var spot := along * lerpf(REACH, -REACH, share)
		# It lands on its heel and leaves from its toe.
		return Vector4(spot.x, spot.y, spot.z, -0.28 * (1.0 - smoothstep(0.0, 0.16, share)) + 0.5 * smoothstep(0.72, 1.0, share))
	var swing := (at - PLANTED) / (1.0 - PLANTED)
	var over := along * lerpf(-REACH, REACH, smoothstep(0.0, 1.0, swing)) + Vector3.UP * sin(swing * PI) * LIFT
	return Vector4(over.x, over.y, over.z, lerpf(0.5, -0.28, smoothstep(0.0, 0.8, swing)))


## The pose that takes the end of a limb to `to` from its joint; `way` is 1 for a knee and -1 for an elbow.
static func solve(to: Vector3, upper: float, lower: float, way: float) -> Vector3:
	var span := clampf(to.length(), absf(lower - upper) + 0.02, upper + lower - 0.005)
	var bend := way * acos(clampf((span * span - upper * upper - lower * lower) / (2.0 * upper * lower), -1.0, 1.0))
	var drop := Vector2(to.x, to.y).length()
	var swing := wrapf(atan2(to.z, -drop) - atan2(-lower * sin(bend), -upper - lower * cos(bend)), -PI, PI)
	return Vector3(swing, bend, atan2(to.x, -to.y))


## How a limb's first joint is turned in a pose.
static func turn(pose: Vector3) -> Basis:
	return Basis(Vector3.BACK, pose.z) * Basis(Vector3.RIGHT, pose.x)


## Stands leg `index` on an ankle at `ankle`, in the space of the body, its toe `toe` down and its foot
## turned `yaw`.
static func stand(boss: ArclightVisual, index: int, ankle: Vector3, toe: float, yaw: float) -> void:
	var hips := boss.j["hips"].transform
	var leg := boss.j["leg%d" % index]
	var knee := boss.j["knee%d" % index]
	var pose := solve(hips.affine_inverse() * ankle - leg.position, THIGH, SHIN, 1.0)
	leg.basis = turn(pose)
	knee.basis = Basis(Vector3.RIGHT, pose.y)
	boss.j["ankle%d" % index].basis = (hips.basis * leg.basis * knee.basis).inverse() \
		* Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, toe)


## The pose that takes the fingertips of arm `index` to `at`, in the space of the body.
static func hand(boss: ArclightVisual, index: int, at: Vector3) -> Vector3:
	var torso := boss.j["hips"].transform * boss.j["torso"].transform
	return solve(torso.affine_inverse() * at - boss.j["arm%d" % index].position, UPPER, FORE, -1.0)
