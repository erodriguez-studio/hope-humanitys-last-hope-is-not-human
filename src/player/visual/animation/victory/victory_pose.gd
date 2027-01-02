class_name HopeVictoryPose
## Hope's victory: she gathers herself, thrusts the cannon at the sky, then rests it raised beside her
## shoulder with her free hand on her hip. Index 0 is the cannon arm.

## Seconds at which each key pose is reached.
const GATHER := 0.3
const SALUTE := 0.55
const HOLD := 1.35
const REST := 1.85


## `base` is her idle pose, which it starts from.
static func at(time: float, base: HopePose) -> HopePose:
	if time < GATHER:
		return base.blend(_gather(), smoothstep(0.0, GATHER, time))
	if time < SALUTE:
		return _gather().blend(_salute(), ease((time - GATHER) / (SALUTE - GATHER), 0.35))
	if time < HOLD:
		return _salute()
	var pose := _salute().blend(_rest(), smoothstep(HOLD, REST, time))
	# Still breathing once she settles.
	var breath := sin(time * 2.2) * smoothstep(HOLD, REST, time)
	pose.hips.y += breath * 0.005
	pose.chest.x += breath * 0.015
	return pose


## Crouched, the cannon drawn in.
static func _gather() -> HopePose:
	var pose := HopePose.new()
	pose.hips = Vector3(0, 0.95, 0)
	pose.spine = Vector3(0.16, 0, 0)
	pose.chest = Vector3(0.1, 0.18, 0)
	pose.head = Vector3(0.16, 0, 0)
	pose.arms = [Vector3(0.25, 0.3, -0.2), Vector3(0.2, -0.2, 0.3)]
	pose.elbows = Vector2(1.9, 1.3)
	pose.feet = [Vector3(-0.24, 0.17, 0.02), Vector3(0.24, 0.17, 0.02)]
	pose.turnout = 0.3
	return pose


## Stretched up, the cannon straight overhead and the free fist clenched by her side.
static func _salute() -> HopePose:
	var pose := HopePose.new()
	pose.hips = Vector3(0, 1.085, 0)
	pose.spine = Vector3(-0.05, 0, 0)
	pose.chest = Vector3(-0.14, -0.12, 0.04)
	pose.head = Vector3(-0.24, -0.08, 0)
	pose.arms = [Vector3(-3.0, 0, -0.22), Vector3(0.3, 0, 0.42)]
	pose.elbows = Vector2(0.06, 1.55)
	pose.feet = [Vector3(-0.25, 0.17, -0.04), Vector3(0.25, 0.17, 0.08)]
	pose.turnout = 0.3
	return pose


## Weight on one leg, the barrel pointing up beside her head, the free hand on her hip.
static func _rest() -> HopePose:
	var pose := HopePose.new()
	pose.hips = Vector3(0.035, 1.064, 0)
	pose.hips_turn = Vector3(0, 0, 0.05)
	pose.spine = Vector3(0.0, 0, -0.04)
	pose.chest = Vector3(-0.1, 0.1, -0.05)
	pose.head = Vector3(0.02, -0.06, 0.12)
	pose.arms = [Vector3(-0.9, -1.0, -0.4), Vector3(0.6, -1.0, 0.2)]
	pose.elbows = Vector2(1.9, 1.5)
	pose.wrist = 0.1
	pose.feet = [Vector3(-0.27, 0.17, 0.06), Vector3(0.17, 0.17, -0.03)]
	pose.turnout = 0.36
	return pose
