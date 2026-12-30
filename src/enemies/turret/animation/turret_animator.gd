class_name TurretAnimator
## Poses of the turret: scanning, turning to the target, kicking with each shot and shaking.

## Share of the arc swept while idle.
const SCAN := 0.3
const KICK_TIME := 0.09
const KICK_DISTANCE := 0.09


static func pose(turret: TurretVisual, delta: float) -> void:
	var values := ConfigService.turret
	var t := turret.time
	var hit := turret.flinch()
	var charge := 0.0
	var kick := 0.0
	var angle := turret.head.rotation.z
	match turret.state:
		EnemyVisual.State.ATTACK:
			charge = clampf(t / values.aim_windup, 0.0, 1.0)
			angle = rotate_toward(angle, turret.aim_angle(), values.turn_speed * 2.0 * delta)
			for at in turret.strike_times():
				if t >= at and t < at + KICK_TIME:
					kick = 1.0 - (t - at) / KICK_TIME
		EnemyVisual.State.DEATH:
			pass
		_ when turret.tracking:
			angle = rotate_toward(angle, turret.aim_angle(), values.turn_speed * delta)
		_:
			var sweep := sin(t * values.turn_speed) * deg_to_rad(values.aim_arc) * 0.5 * SCAN
			angle = rotate_toward(angle, sweep, values.turn_speed * delta)
	turret.head.rotation.z = angle
	turret.head.position = Vector3(sin(t * 60.0) * hit * 0.04, TurretModel.PIVOT, 0)
	turret.barrel.position.y = -kick * KICK_DISTANCE
	turret.flash.visible = kick > 0.3
	# Stays where the round starts while the barrel kicks back.
	turret.flash.position.y = values.muzzle_gap + kick * KICK_DISTANCE
	turret.palette.set_alert(charge)
	turret.palette.set_power(1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
