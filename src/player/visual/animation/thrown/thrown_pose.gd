extends RefCounted
## Hope flung backward: bent over the blow in the air, her limbs trailing; then sliding back on one knee
## with her free hand on the floor, and up again. Index 0 is the cannon arm.

## Seconds the landing takes to fold her down.
const FOLD := 0.09


## `down` is the seconds since she landed, 0 in the air; `base` the idle pose she ends in.
static func at(time: float, down: float, base: HopePose) -> HopePose:
	var values := ConfigService.thrown
	if down <= 0.0:
		return _flight(time)
	var kneel := _kneel(down)
	if down < FOLD:
		return _flight(time).blend(kneel, ease(down / FOLD, 0.6))
	var up := (down - values.slide_time - values.kneel_time) / values.rise_time
	return kneel.blend(base, smoothstep(0.0, 1.0, up))


static func _flight(time: float) -> HopePose:
	var open := smoothstep(0.0, 0.25, time)
	var pose := HopePose.new()
	pose.hips = Vector3(0, 1.02, -0.1)
	pose.hips_turn = Vector3(-0.5 - open * 0.15, 0, 0)
	pose.spine = Vector3(0.28 - open * 0.2, 0, 0)
	pose.chest = Vector3(0.2 - open * 0.2, 0.1, 0)
	pose.head = Vector3(0.45 - open * 0.15, 0, 0)
	pose.arms = [Vector3(-1.15, 0, -0.45), Vector3(-1.4, 0, 0.5)]
	pose.elbows = Vector2(0.35, 0.45)
	pose.feet = [Vector3(-0.16, 0.42, 0.5), Vector3(0.16, 0.62, 0.42)]
	pose.soles = Vector2(-0.35, -0.1)
	pose.turnout = 0.12
	return pose


## The head drops with the landing, then comes up to face what threw her.
static func _kneel(down: float) -> HopePose:
	var lift := smoothstep(0.08, 0.35, down)
	var pose := HopePose.new()
	pose.hips = Vector3(0, 0.49, -0.15)
	pose.hips_turn = Vector3(0.58, 0, 0.1)
	pose.spine = Vector3(0.39, 0, 0.12)
	pose.chest = Vector3(0.33, -0.25, 0.16)
	pose.head = Vector3(lerpf(0.0, -1.0, lift), 0.2, -0.3)
	pose.arms = [Vector3(0.85, 0, -0.85), Vector3(-1.4, 0, 0.2)]
	pose.elbows = Vector2(0.35, 0.15)
	pose.wrist = -0.35
	pose.feet = [Vector3(-0.22, 0.17, 0.3), Vector3(0.16, 0.22, -0.29)]
	pose.soles = Vector2(0.0, 1.25)
	pose.turnout = 0.15
	return pose
