class_name RipperAnimator
## Poses of the Ripper: half stooped guard, low prowl, overhead slash, sliding cut and flinch.

## Yaw when looking sideways along the play plane.
const TURN := 1.2
## Time the blade takes to cut, at the end of the windup.
const SNAP := 0.08
## Spine, blade shoulder and blade elbow pitch. The blade runs straight on from the forearm, so the
## elbow is all that aims it.
const GUARD := [0.48, -0.45, -1.05]
const RAISED := [0.15, -2.9, -1.0]
const CUT := [0.75, -1.6, -0.35]
const LUNGE := [0.35, -1.7, -0.15]


static func pose(ripper: RipperVisual) -> void:
	var rig := ripper.rig
	var values := ConfigService.ripper
	var t := ripper.time
	var walking := ripper.state == EnemyVisual.State.MOVE
	var phase := t * values.move_speed * 0.55
	var swing := sin(phase * TAU) if walking else 0.0
	var breath := sin(t * 3.0) * 0.025 if ripper.state == EnemyVisual.State.IDLE else 0.0
	var arm := GUARD.duplicate()
	var slide := 0.0
	var alert := 0.0
	if ripper.state == EnemyVisual.State.ATTACK:
		if ripper.attack == RipperVisual.Attack.SLASH:
			var launch := values.slash_windup - SNAP
			var raise := smoothstep(0.0, launch * 0.75, t)
			var cut := clampf((t - launch) / SNAP, 0.0, 1.0)
			var back := smoothstep(0.35, 1.0, (t - values.slash_windup) / values.slash_recover)
			arm = _mix(_mix(_mix(GUARD, RAISED, raise), CUT, cut), GUARD, back)
			alert = raise * (1.0 - back)
		else:
			var end := values.slide_windup + values.slide_time
			slide = smoothstep(values.slide_windup - 0.12, values.slide_windup, t) * (1.0 - smoothstep(end, end + values.slide_recover * 0.8, t))
			# Coils before throwing itself along the floor.
			var coil := smoothstep(0.0, values.slide_windup * 0.7, t) * (1.0 - smoothstep(values.slide_windup - 0.12, values.slide_windup, t))
			arm = _mix(_mix(GUARD, [0.85, 0.5, -2.05], coil), LUNGE, slide)
			alert = maxf(coil, slide)
	var hit := ripper.flinch()

	ripper.rotation.y = ripper.heading * TURN
	ripper.body.position = Vector3(0, 0, -hit * 0.1 + slide * 0.25)
	rig.hips.position.y = lerpf(HopeRig.HIPS_HEIGHT - 0.07 - absf(swing) * 0.04, 0.4, slide)
	rig.spine.rotation = Vector3(float(arm[0]) + breath - hit * 0.55, swing * 0.1, 0)
	# Half stooped, with the head pushed forward on its neck and lifted to look ahead.
	var crane := lerpf(0.26, 0.1, slide)
	rig.neck.rotation.x = crane
	rig.head.rotation = Vector3(-float(arm[0]) * 0.8 - crane - hit * 0.4, -swing * 0.1, 0)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var thigh := -0.42 + swing * side * 0.55
		var knee := 0.76 + (maxf(0.0, cos(phase * TAU) * side) * 0.7 if walking else 0.0)
		# Sliding: the left leg leads, the right one folds under.
		thigh = lerpf(thigh, -1.45 if index == 1 else -1.1, slide)
		knee = lerpf(knee, 0.1 if index == 1 else 2.5, slide)
		rig.thighs[index].rotation = Vector3(thigh, 0, side * 0.055 * (1.0 - slide))
		rig.knees[index].rotation.x = knee
		rig.ankles[index].rotation = Vector3(-thigh - knee, 0, -side * 0.055 * (1.0 - slide))
		rig.shoulders[index].rotation = Vector3(0, 0, side * (0.2 + hit * 0.5))
		# Lopsided: the blade shoulder hangs and the free one rides high, level again in the slide.
		rig.shoulders[index].position.y = rig.shoulder_rest[index].y + side * values.shoulder_tilt * (1.0 - slide)
	rig.shoulders[0].rotation.x = float(arm[1]) - swing * 0.2 + breath
	rig.elbows[0].rotation.x = float(arm[2])
	# The saber draws back a little at rest and shoots out to strike, humming all the while.
	var hum := 1.0 + sin(t * 31.0) * 0.04 + sin(t * 13.0) * 0.03
	ripper.blade.scale = Vector3(hum, lerpf(0.86, 1.08, maxf(alert, slide)), hum)
	# The free arm trails behind for balance.
	rig.shoulders[1].rotation.x = lerpf(-0.3 - swing * 0.35 + alert * 0.4, 0.7, slide) - breath
	rig.elbows[1].rotation.x = lerpf(-0.9, -0.4, slide)
	ripper.palette.set_alert(alert)
	ripper.palette.set_power(1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))


static func _mix(from: Array, to: Array, amount: float) -> Array:
	var result := []
	for index in from.size():
		result.append(lerpf(from[index], to[index], amount))
	return result
