class_name WardenAnimator
## Poses of the Warden: idle scan, slow stride, braced machine gun burst, flamethrower sweep, flinch and the
## legs giving way.

## Seconds into DEATH at which the jolt ends, each leg gives way and the torso goes slack.
const JOLT := 0.5
const FIRST_KNEE := Vector2(0.45, 0.95)
const SECOND_KNEE := Vector2(1.25, 1.75)
const SLUMP := Vector2(1.5, 2.15)
## Yaw when looking sideways along the play plane.
const TURN := 1.2
## Pitch of the weapons at rest.
const LOWERED := 0.28


static func pose(warden: WardenVisual) -> void:
	var rig := warden.rig
	var values := ConfigService.warden
	var t := warden.time
	var walking := warden.state == EnemyVisual.State.MOVE
	var phase := t * values.move_speed * 0.6
	var idle := warden.state == EnemyVisual.State.IDLE
	var breath := sin(t * 1.8) * 0.015 if idle else 0.0
	var aim := [0.0, 0.0]
	var shake := 0.0
	var spin := 0.0
	var flash := 0.0
	var heat := 0.0
	var firing := false
	# Dying: the blow that jolts it, one leg giving way and then the other, and the torso going slack.
	var jolt := 0.0
	var first := 0.0
	var second := 0.0
	var slump := 0.0
	var tremor := 0.0
	var sweep := 0.0
	if warden.state == EnemyVisual.State.ATTACK:
		if warden.attack == WardenVisual.Attack.BURST:
			var after := t - values.burst_windup
			var done := smoothstep(0.0, values.burst_recover, after - values.burst_time)
			aim[1] = smoothstep(0.0, values.burst_windup * 0.7, t) * (1.0 - done)
			# The barrels spin up, fire and coast to a stop.
			spin = minf(t, values.burst_windup + values.burst_time) * 22.0 + done * 4.0
			if after >= 0.0 and after < values.burst_time:
				var shot := fposmod(after, values.burst_time / values.burst_rounds) / (values.burst_time / values.burst_rounds)
				shake = 1.0 - shot
				flash = maxf(0.0, 1.0 - shot * 1.8)
		else:
			var after := t - values.flame_windup
			var done := smoothstep(0.0, values.flame_recover, after - values.flame_time)
			aim[0] = smoothstep(0.0, values.flame_windup * 0.7, t) * (1.0 - done)
			firing = after >= 0.0 and after < values.flame_time
			heat = smoothstep(0.0, values.flame_windup, t) * (1.0 - done)
			if firing:
				# Sweeps the jet up and down.
				sweep = sin(after / values.flame_time * TAU) * 0.08
	elif warden.state == EnemyVisual.State.DEATH:
		jolt = sin(clampf(t / JOLT, 0.0, 1.0) * PI)
		# Each knee drops faster as it goes, like weight, not like a piston.
		first = pow(clampf(inverse_lerp(FIRST_KNEE.x, FIRST_KNEE.y, t), 0.0, 1.0), 2.0)
		second = pow(clampf(inverse_lerp(SECOND_KNEE.x, SECOND_KNEE.y, t), 0.0, 1.0), 2.0)
		slump = smoothstep(SLUMP.x, SLUMP.y, t)
		# It shakes while hit, and again as it is about to blow.
		tremor = sin(t * 47.0) * (jolt + smoothstep(SLUMP.y - 0.35, WardenVisual.BLAST_AT, t))
	var hit := warden.flinch()
	var brace := maxf(aim[0], aim[1])

	warden.rotation.y = warden.heading * TURN
	var bob := absf(sin(phase * TAU)) * 0.06 if walking else 0.0
	rig.hips.position = Vector3(-first * 0.14 + second * 0.1 + tremor * 0.02,
		WardenRig.HIPS_HEIGHT + breath + bob - brace * 0.16 - aim[1] * values.burst_crouch - first * 0.3 - second * 0.4, -shake * 0.025 - hit * 0.06 - jolt * 0.14)
	rig.hips.rotation = Vector3(second * 0.2, 0, (sin(phase * TAU) * 0.04 if walking else 0.0) + first * 0.2 - second * 0.17)
	# It sweeps the area while it waits.
	rig.torso.rotation = Vector3(brace * 0.06 - shake * 0.03 - hit * 0.1 - jolt * 0.3 + first * 0.08 + slump * 0.6,
		(sin(t * 0.9) * 0.18 if idle else 0.0) + tremor * 0.07, slump * 0.14)
	var elevation := atan2(warden.aim.y, absf(warden.aim.x))
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		rig.arms[index].rotation.x = lerpf(LOWERED, -elevation - rig.torso.rotation.x, aim[index]) - jolt * 0.7 + (first if index == 0 else second) * 0.35 + slump * 0.3 + (sweep if index == 0 else 0.0)
		rig.arms[index].position.z = -shake * 0.06 if aim[index] > 0.0 else 0.0
		var foot: Vector3 = WardenRig.FEET[index]
		if walking:
			var step := fposmod(phase + index * 0.5, 1.0)
			if step < 0.4:
				foot.z += lerpf(-0.35, 0.35, step / 0.4)
				foot.y += sin(step / 0.4 * PI) * 0.25
			else:
				foot.z += lerpf(0.35, -0.35, (step - 0.4) / 0.6)
		# Widens its stance to fire.
		foot.x += side * brace * 0.1
		rig.stand(index, foot)
	rig.barrels.rotation.z = spin
	warden.effects.show(flash, firing, heat)
	warden.palette.set_alert(maxf(brace, heat))
	var power := 1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0))
	if warden.state == EnemyVisual.State.DEATH:
		# Its lamps stutter and run down.
		power = (1.0 - slump) * (1.0 if sin(t * 31.0) + sin(t * 17.0) > -0.4 else 0.15)
	warden.palette.set_power(power)
