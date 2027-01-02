extends RefCounted
## Hope caught by something that lifts her: her arms pinned down against her body, her legs stretched
## and stiff, and her head thrashing from side to side.


static func at(time: float, definition: AnimationDefinition) -> HopePose:
	var phase := time * definition.held_rate * TAU
	# Two rhythms, so no two swings are alike.
	var swing := sin(phase) * 0.8 + sin(phase * 1.63 + 0.6) * 0.2
	var strain := sin(phase * 2.3)
	var pose := HopePose.new()
	pose.hips = Vector3(0, 1.15, 0)
	pose.hips_turn = Vector3(0.0, -swing * 0.05, 0)
	pose.spine = Vector3(-0.05, 0, swing * 0.03)
	pose.chest = Vector3(-0.07 + strain * 0.02, swing * 0.07, swing * 0.05)
	pose.head = Vector3(-0.08 + sin(phase * 1.27) * 0.16, swing * definition.held_turn, -swing * 0.2)
	pose.arms = [Vector3(0.06 + strain * 0.02, 0, 0.03), Vector3(0.06 - strain * 0.02, 0, -0.03)]
	pose.elbows = Vector2(0.06, 0.08)
	# Out of reach, so the knees stay straight; the toes point at the floor.
	pose.feet = [Vector3(-0.09, 0.1, -0.03 + strain * 0.035), Vector3(0.09, 0.1, -0.03 - strain * 0.035)]
	pose.soles = Vector2(1.05, 1.05)
	pose.turnout = 0.06
	return pose
