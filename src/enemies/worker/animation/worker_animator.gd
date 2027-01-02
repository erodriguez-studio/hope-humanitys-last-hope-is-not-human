class_name WorkerAnimator
## Poses of the worker: breathing, stooped walk, right punch and flinch.

const STOOP := 0.3
## Yaw when looking sideways along the play plane.
const TURN := 1.2
## Time the fist takes to travel, at the end of the windup.
const SNAP := 0.08


static func pose(worker: WorkerVisual) -> void:
	var rig := worker.rig
	var values := ConfigService.worker
	var t := worker.time
	var walking := worker.state == EnemyVisual.State.MOVE
	var phase := t * values.move_speed * 0.6
	var swing := sin(phase * TAU) if walking else 0.0
	var breath := sin(t * 2.4) * 0.02 if worker.state == EnemyVisual.State.IDLE else 0.0
	# Windup draws the right fist back, strike throws it, both fade on recovery.
	var cock := 0.0
	var punch := 0.0
	if worker.state == EnemyVisual.State.ATTACK:
		var launch := values.attack_windup - SNAP
		if t < launch:
			cock = smoothstep(0.0, launch * 0.7, t)
		elif t < values.attack_windup:
			punch = (t - launch) / SNAP
			cock = 1.0 - punch
		else:
			punch = 1.0 - smoothstep(0.35, 1.0, (t - values.attack_windup) / values.attack_recover)
	var hit := worker.flinch()

	worker.rotation.y = worker.heading * TURN
	worker.body.position = Vector3(0, 0, -hit * 0.1)
	rig.hips.position.y = HopeRig.HIPS_HEIGHT - 0.07 - absf(swing) * 0.03 - punch * 0.05
	rig.spine.rotation = Vector3(STOOP + breath + punch * 0.2 - cock * 0.1 - hit * 0.55, punch * 0.5 - cock * 0.4, 0)
	rig.head.rotation = Vector3(-STOOP * 0.8 - hit * 0.4, cock * 0.3 - punch * 0.4, 0)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		# Left foot steps into the punch.
		var thigh := rig.thighs[index]
		thigh.rotation.x = -0.25 + swing * side * 0.45 - punch * side * 0.3
		rig.knees[index].rotation.x = 0.45 + (maxf(0.0, cos(phase * TAU) * side) * 0.6 if walking else 0.0)
		rig.ankles[index].rotation.x = -thigh.rotation.x - rig.knees[index].rotation.x
		rig.shoulders[index].rotation = Vector3(-0.35 - swing * side * 0.3 + breath, 0, side * (0.12 + hit * 0.5))
		rig.elbows[index].rotation.x = -0.55 - breath
	# Cocked with the forearm level, then thrown a little above it: the stoop would sink the fist to the belly.
	rig.shoulders[0].rotation.x += cock * 1.15 - punch * 1.75
	rig.elbows[0].rotation.x += -cock * 1.85 + punch * 0.5
	# The other arm reaches out while winding up and is pulled back as the punch lands.
	rig.shoulders[1].rotation.x += -cock * 0.6 + punch * 0.9
	rig.elbows[1].rotation.x -= cock * 0.4 + punch * 1.1
	worker.palette.set_alert(maxf(cock, punch))
	worker.palette.set_power(1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
