class_name HopePoses
## The poses of each state. A positive pitch swings a limb backward.

## Ankle path of the leg in the air: (forward, height, sole pitch), from toe off to the next contact.
const SWING: Array[Vector3] = [
	Vector3(-0.42, 0.31, 0.75), Vector3(-0.52, 0.55, 1.15), Vector3(-0.14, 0.54, 0.55),
	Vector3(0.3, 0.38, -0.1), Vector3(0.33, 0.17, -0.12),
]


## Relaxed guard, breathing.
static func idle(time: float, yaw: float) -> HopePose:
	var breath := sin(time * 2.2)
	var pose := HopePose.new()
	pose.hips = Vector3(0, 1.069 + breath * 0.006, 0)
	pose.spine = Vector3(0.035, 0, 0)
	pose.chest = Vector3(-0.075 + breath * 0.017, 0.075, -0.028)
	pose.head = Vector3(0.135 - breath * 0.012, sin(time * 0.55) * 0.055, 0)
	pose.arms = [Vector3(0.20, -0.19, -0.32 - breath * 0.012), Vector3(0.145, 0.13, 0.22 + breath * 0.012)]
	pose.elbows = Vector2(0.31, 0.39)
	pose.wrist = -0.06
	# Stagger the feet toward the camera on either side of a turn.
	var stagger := clampf(yaw * 2.5, -1.0, 1.0)
	pose.feet = [Vector3(-0.21, 0.17, -0.095 * stagger), Vector3(0.215, 0.17, 0.11 * stagger)]
	pose.turnout = 0.34
	return pose


static func run(phase: float, definition: AnimationDefinition) -> HopePose:
	var pose := HopePose.new()
	var swing := cos(TAU * phase)
	# Lowest when a foot carries the weight, highest in the air.
	pose.hips = Vector3(0, 1.035 - 0.04 * cos(TAU * 2.0 * (phase - definition.run_stance / 2.0)), 0)
	pose.hips_turn = Vector3(0, 0.13 * swing, 0)
	pose.spine = Vector3(definition.run_lean * 0.6, 0, 0)
	pose.chest = Vector3(definition.run_lean * 0.4, -0.22 * swing, 0)
	pose.head = Vector3(-definition.run_lean * 0.75, 0.09 * swing, 0)
	# Arms swing against the legs.
	pose.arms = [Vector3(0.7 * swing - 0.05, 0, -0.16), Vector3(-0.9 * swing - 0.05, 0, 0.14)]
	pose.elbows = Vector2(0.85 + 0.45 * maxf(0.0, -swing), 1.15 + 0.5 * maxf(0.0, swing))
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var foot := _run_foot(fposmod(phase + index * 0.5, 1.0), definition.run_stance)
		pose.feet[index] = Vector3(side * 0.1, foot.y, foot.x)
		pose.soles[index] = foot.z
	pose.turnout = 0.04
	return pose


## Blends from rising to falling with the vertical speed.
static func air(vertical_speed: float) -> HopePose:
	var rise := HopePose.new()
	rise.hips = Vector3(0, 1.1, 0)
	rise.spine = Vector3(0.12, 0, 0)
	rise.chest = Vector3(0.06, -0.12, 0)
	rise.head = Vector3(-0.14, 0, 0)
	rise.arms = [Vector3(0.55, 0, -0.4), Vector3(-1.0, 0, 0.35)]
	rise.elbows = Vector2(0.55, 1.25)
	rise.feet = [Vector3(-0.13, 0.6, 0.24), Vector3(0.14, 0.2, -0.24)]
	rise.soles = Vector2(0.25, 0.8)
	rise.turnout = 0.1
	var fall := HopePose.new()
	fall.hips = Vector3(0, 1.08, 0)
	fall.spine = Vector3(-0.04, 0, 0)
	fall.chest = Vector3(-0.05, 0, 0)
	fall.head = Vector3(0.16, 0, 0)
	fall.arms = [Vector3(0.05, 0, -0.85), Vector3(-0.3, 0, 1.0)]
	fall.elbows = Vector2(0.45, 0.65)
	fall.feet = [Vector3(-0.17, 0.27, 0.12), Vector3(0.18, 0.4, -0.16)]
	fall.soles = Vector2(0.25, 0.5)
	fall.turnout = 0.2
	return fall.blend(rise, clampf((vertical_speed + 3.0) / 6.0, 0.0, 1.0))


## Low lunge with the arms swept back. `air`, 0 to 1, trails the front foot behind her too.
static func dash(time: float, definition: AnimationDefinition, air: float) -> HopePose:
	var pose := HopePose.new()
	pose.hips = Vector3(0, definition.dash_hips + sin(time * 45.0) * 0.004, -0.02)
	pose.hips_turn = Vector3(0.12, 0, 0)
	pose.spine = Vector3(definition.dash_lean * 0.55, 0, 0)
	pose.chest = Vector3(definition.dash_lean * 0.4, -0.25, 0)
	pose.head = Vector3(-definition.dash_lean * 0.85, 0.1, 0)
	pose.arms = [Vector3(0.75, 0, -0.3), Vector3(1.0, 0, 0.35)]
	pose.elbows = Vector2(0.4, 0.3)
	pose.feet = [Vector3(-0.15, 0.17, 0.2), Vector3(0.15, 0.42, -0.76)]
	pose.soles = Vector2(-0.1, 1.2)
	pose.feet[0] = pose.feet[0].lerp(Vector3(-0.15, 0.34, -0.3), air)
	pose.soles.x = lerpf(pose.soles.x, 0.5, air)
	pose.turnout = 0.08
	return pose


## Braced against the wall; `wall` is 1 when it is in front and -1 when Hope turned away to shoot.
static func wall(time: float, wall_side: float) -> HopePose:
	var pose := HopePose.new()
	pose.hips = Vector3(0, 1.05 + sin(time * 30.0) * 0.003, -0.14 * wall_side)
	pose.spine = Vector3(-0.1 * wall_side, 0, 0)
	pose.chest = Vector3(-0.06 * wall_side, 0, 0)
	pose.head = Vector3(0.18, 0, 0)
	pose.arms = [Vector3(0.45 * wall_side, 0, -0.45), Vector3(-2.2 * wall_side, 0, 0.22)]
	pose.elbows = Vector2(0.5, 0.35)
	pose.feet = [Vector3(-0.13, 0.48, 0.13 * wall_side), Vector3(0.14, 0.2, 0.04 * wall_side)]
	pose.soles = Vector2(-0.6 * wall_side, 0.15)
	pose.turnout = 0.1
	return pose


static func _run_foot(phase: float, stance: float) -> Vector3:
	if phase < stance:
		# On the ground, pushing back; the heel lifts before leaving it.
		var along := phase / stance
		return Vector3(lerpf(0.33, -0.42, along), 0.17 + 0.14 * smoothstep(0.5, 1.0, along), lerpf(-0.12, 0.75, smoothstep(0.35, 1.0, along)))
	var position := (phase - stance) / (1.0 - stance) * (SWING.size() - 1)
	var index := mini(int(position), SWING.size() - 2)
	var before := SWING[maxi(index - 1, 0)]
	var after := SWING[mini(index + 2, SWING.size() - 1)]
	return SWING[index].cubic_interpolate(SWING[index + 1], before, after, position - index)
