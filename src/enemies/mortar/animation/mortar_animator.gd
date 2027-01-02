class_name MortarAnimator
## Poses of the Mortar: breathing, a scuttling walk, planted shot with recoil and reload,
## flinch and the legs giving way.

## Yaw when looking sideways along the play plane.
const TURN := 1.2
## Launcher tilt from vertical, carried and firing.
const CARRIED := 1.15
const FIRING := 0.55
## When each leg steps, as a share of the cycle: two sets of four that take turns.
const STEPS: Array[float] = [0.0, 0.5, 0.55, 0.05, 0.1, 0.6, 0.65, 0.15]
## Share of the cycle a foot is in the air, and how far it reaches each way.
const SWING := 0.35
const STRIDE := 0.27


static func pose(mortar: MortarVisual) -> void:
	var rig := mortar.rig
	var values := ConfigService.mortar
	var t := mortar.time
	var walking := mortar.state == EnemyVisual.State.MOVE
	var phase := t * values.move_speed * 0.8
	var breath := sin(t * 2.0) * 0.015 if mortar.state == EnemyVisual.State.IDLE else 0.0
	var aim := 0.0
	var recoil := 0.0
	var open := 0.0
	var flash := 0.0
	var front_fall := 0.0
	var rear_fall := 0.0
	if mortar.state == EnemyVisual.State.ATTACK:
		var after := t - values.aim_windup
		var reload := after - values.fire_recover
		aim = smoothstep(0.0, values.aim_windup * 0.7, t) * (1.0 - smoothstep(values.reload_time * 0.7, values.reload_time, reload))
		if after >= 0.0:
			recoil = 1.0 - smoothstep(0.0, values.fire_recover, after)
			flash = maxf(0.0, 1.0 - after / 0.14)
		# The back opens to reload: its weak point.
		open = smoothstep(0.0, 0.25, reload) * (1.0 - smoothstep(values.reload_time - 0.3, values.reload_time, reload))
	elif mortar.state == EnemyVisual.State.DEATH:
		front_fall = smoothstep(0.0, MortarVisual.BLAST_AT * 0.45, t)
		rear_fall = smoothstep(MortarVisual.BLAST_AT * 0.45, MortarVisual.BLAST_AT * 0.9, t)
	var hit := mortar.flinch()

	mortar.rotation.y = mortar.heading * TURN
	var bob := sin(phase * TAU * 4.0) * 0.015 if walking else 0.0
	rig.torso.position = Vector3(0,
		MortarRig.TORSO_HEIGHT + breath + bob - aim * 0.14 - recoil * 0.12 - front_fall * 0.25 - rear_fall * 0.35,
		-recoil * 0.14 - hit * 0.07)
	rig.torso.rotation = Vector3(-aim * 0.08 - recoil * 0.1 - hit * 0.08 + front_fall * 0.24 - rear_fall * 0.24, 0,
		sin(phase * TAU) * 0.025 if walking else 0.0)
	rig.tube.rotation.x = lerpf(CARRIED, FIRING, aim) - recoil * 0.12
	rig.tube.position.y = MortarRig.MOUNT.y - recoil * 0.07
	rig.core.position.y = lerpf(MortarRig.CORE_SUNK, MortarRig.CORE_RAISED, open)
	rig.core.rotation.y = t * 4.0 * open
	# Its pincers click now and then, and clench while it aims.
	var click := maxf(0.0, sin(t * 9.0)) * smoothstep(0.6, 0.9, sin(t * 1.3)) if mortar.state == EnemyVisual.State.IDLE else 0.0
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		rig.hatches[index].rotation.z = -side * maxf(open * 1.9, front_fall * 0.6)
		rig.jaws[index].rotation.y = side * (click * 0.3 - aim * 0.22 + hit * 0.4 + front_fall * 0.5)
	for index in MortarRig.LEGS:
		var foot: Vector3 = MortarRig.FEET[index]
		if walking:
			var step := fposmod(phase + STEPS[index], 1.0)
			if step < SWING:
				foot.z += lerpf(-STRIDE, STRIDE, step / SWING)
				foot.y += sin(step / SWING * PI) * 0.22
			else:
				foot.z += lerpf(STRIDE, -STRIDE, (step - SWING) / (1.0 - SWING))
		# Spreads its feet to brace for the shot.
		foot.x *= 1.0 + aim * 0.08
		rig.stand(index, foot)
	mortar.flash.visible = flash > 0.0
	mortar.flash.scale = Vector3.ONE * maxf(flash * 1.6, 0.01)
	mortar.palette.set_alert(aim * (1.0 - open))
	mortar.palette.set_power(1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
