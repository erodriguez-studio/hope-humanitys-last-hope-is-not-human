class_name BulwarkAnimator
## Poses of BULWARK: breathing behind the shield, heavy stride, the bash, the charge and the stun after
## it, the mortar volley and the way it dies.

## Yaw when looking sideways along the play plane.
const TURN := 1.2
## The shield turns back toward the camera so its face reads.
const SHIELD_FACE := 0.45
## Radians of the walk cycle per second.
const GAIT := 5.0
## Lengths of the death, in seconds: the shield falls, then the knees give way.
const SHIELD_FALLS := 0.7
const KNEELS := 1.5


static func pose(boss: BulwarkVisual) -> void:
	var rig := boss.rig
	var values := ConfigService.bulwark
	var t := boss.time
	var walking := boss.state == EnemyVisual.State.MOVE
	var idle := boss.state == EnemyVisual.State.IDLE
	var breath := sin(t * 2.0) * 0.018 if idle else 0.0
	## How far the shield is lowered, how deep it crouches and how far it leans in.
	var lower := 0.0
	var crouch := 0.0
	var lean := 0.0
	var thrust := 0.0
	var raise_fist := 0.0
	var recoil := 0.0
	var stun := 0.0
	var alert := 0.0
	var kneel := 0.0
	var drop := 0.0
	if boss.state == EnemyVisual.State.ATTACK:
		match boss.attack:
			BulwarkVisual.Attack.BASH:
				var wind := smoothstep(0.0, values.bash_windup * 0.8, t)
				var hit := smoothstep(values.bash_windup - 0.12, values.bash_windup, t)
				var back := smoothstep(values.bash_windup + 0.3, boss.attack_time(), t)
				thrust = lerpf(-0.3 * wind, 0.55, hit) * (1.0 - back)
				lean = lerpf(-0.12 * wind, 0.24, hit) * (1.0 - back)
				lower = smoothstep(values.bash_windup + 0.1, values.bash_windup + 0.35, t) * (1.0 - back) * 0.7
				alert = wind * (1.0 - back)
			BulwarkVisual.Attack.CHARGE:
				var strike := values.charge_windup + values.charge_time
				var wind := smoothstep(0.0, values.charge_windup, t)
				var up := smoothstep(strike + values.charge_stun, boss.attack_time(), t)
				stun = smoothstep(strike, strike + 0.15, t) * (1.0 - up)
				crouch = wind * 0.22 * (1.0 - up)
				lean = (wind * 0.3 * (1.0 - stun) - stun * 0.2) * (1.0 - up)
				thrust = wind * 0.2 * (1.0 - stun)
				lower = stun
				alert = wind * (1.0 - stun)
			BulwarkVisual.Attack.MORTAR:
				var wind := smoothstep(0.0, values.mortar_windup, t)
				var done := smoothstep(boss.attack_time() - values.mortar_recover * 0.4, boss.attack_time(), t)
				lower = smoothstep(values.mortar_windup * 0.35, values.mortar_windup, t) * (1.0 - done)
				crouch = wind * 0.14 * (1.0 - done)
				lean = wind * 0.22 * (1.0 - done)
				raise_fist = wind * (1.0 - done)
				alert = wind * (1.0 - done)
				var since := t - values.mortar_windup
				if since >= 0.0 and since < boss.shells * values.mortar_interval:
					recoil = maxf(0.0, 1.0 - fposmod(since, values.mortar_interval) / 0.25)
	elif boss.state == EnemyVisual.State.DEATH:
		drop = smoothstep(0.15, SHIELD_FALLS, t)
		kneel = smoothstep(SHIELD_FALLS * 0.8, KNEELS, t)

	boss.rotation.y = boss.heading * TURN
	var phase := t * GAIT
	var bob := absf(sin(phase)) * 0.05 if walking else 0.0
	var sway := sin(t * 28.0) * 0.03 * stun
	rig.hips.position = Vector3(sway, BulwarkRig.HIPS_HEIGHT + breath + bob - crouch - kneel * 0.55, -recoil * 0.04)
	rig.hips.rotation = Vector3(0, 0, sin(phase) * 0.04 if walking else 0.0)
	rig.torso.rotation = Vector3(lean - recoil * 0.08 + kneel * 0.45, 0, sway)
	rig.head.rotation = Vector3(stun * 0.35 + kneel * 0.4, sin(t * 0.8) * 0.25 if idle else sin(t * 9.0) * 0.3 * stun, 0)
	rig.shield.position = BulwarkRig.SHIELD_REST + Vector3(lower * 0.18, -lower * 0.42 - drop * 0.5, thrust + drop * 0.55)
	rig.shield.rotation = Vector3(lower * 0.5 + drop * 1.45, -boss.heading * SHIELD_FACE, drop * 0.2)
	rig.mortar.position = Vector3(-0.2, 0.86 - recoil * 0.12, -0.42)
	rig.mortar.rotation.x = -raise_fist * 0.18
	rig.fist.rotation = Vector3((sin(phase) * 0.3 if walking else 0.0) - raise_fist * 0.9 - thrust * 0.8 + kneel * 0.3, 0, -stun * 0.25)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var foot: Vector3 = BulwarkRig.FEET[index]
		if walking:
			var step := fposmod(phase / TAU + index * 0.5, 1.0)
			if step < 0.4:
				foot.z += lerpf(-0.3, 0.3, step / 0.4)
				foot.y += sin(step / 0.4 * PI) * 0.2
			else:
				foot.z += lerpf(0.3, -0.3, (step - 0.4) / 0.6)
		foot.x += side * crouch * 0.4
		foot.z -= kneel * 0.3 if index == 0 else 0.0
		rig.stand(index, foot)
	var dying := boss.state == EnemyVisual.State.DEATH
	boss.palette.set_alert(alert)
	boss.palette.set_power(absf(sin(t * 34.0)) if dying or stun > 0.5 else 1.0)
