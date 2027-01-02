class_name BlasterAnimator
## Poses of the Blaster: low ready, walk, aiming and charging the cannon, recoil and flinch.

const STOOP := 0.08
## Yaw when looking sideways along the play plane.
const TURN := 1.2


static func pose(blaster: BlasterVisual) -> void:
	var rig := blaster.rig
	var values := ConfigService.blaster
	var t := blaster.time
	var walking := blaster.state == EnemyVisual.State.MOVE
	var phase := t * values.move_speed * 0.6
	var swing := sin(phase * TAU) if walking else 0.0
	var breath := sin(t * 2.4) * 0.02 if blaster.state == EnemyVisual.State.IDLE else 0.0
	var raise := 0.0
	var charge := 0.0
	var recoil := 0.0
	var flash := 0.0
	if blaster.state == EnemyVisual.State.ATTACK:
		var after := t - values.aim_windup
		raise = smoothstep(0.0, values.aim_windup * 0.45, t) * (1.0 - smoothstep(0.5, 1.0, after / values.attack_recover))
		if after < 0.0:
			charge = smoothstep(values.aim_windup * 0.2, values.aim_windup, t)
		else:
			recoil = 1.0 - smoothstep(0.0, values.attack_recover * 0.6, after)
			flash = maxf(0.0, 1.0 - after / 0.1)
	var hit := blaster.flinch()

	blaster.rotation.y = blaster.heading * TURN
	blaster.body.position = Vector3(0, 0, -hit * 0.1 - recoil * 0.07)
	rig.hips.position.y = HopeRig.HIPS_HEIGHT - 0.012 - absf(swing) * 0.03
	var lean := STOOP + breath - hit * 0.55 - recoil * 0.2
	# The torso turns so the cannon lies along the stage whichever way it faces.
	var twist := blaster.heading * raise * 0.2
	rig.spine.rotation = Vector3(lean, twist, 0)
	rig.head.rotation = Vector3(-lean * 0.8, -twist, 0)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var thigh := rig.thighs[index]
		# Bracing, it puts the foot under the cannon forward.
		thigh.rotation = Vector3(-0.11 + swing * side * 0.45 - raise * side * 0.2, 0, side * 0.055)
		rig.knees[index].rotation.x = 0.21 + raise * 0.12 + (maxf(0.0, cos(phase * TAU) * side) * 0.6 if walking else 0.0)
		rig.ankles[index].rotation = Vector3(-thigh.rotation.x - rig.knees[index].rotation.x, 0, -side * 0.055)
		rig.shoulders[index].rotation = Vector3(-0.3 - swing * side * 0.25 + breath, 0, side * (0.14 + hit * 0.5))
		rig.elbows[index].rotation.x = -0.6 - breath
	# The whole cannon arm levels, and stays so through the shot: the recoil only pushes the body back.
	var level := -PI / 2.0 - lean
	var arm := BlasterModel.ARM
	rig.shoulders[arm].rotation.x = lerpf(rig.shoulders[arm].rotation.x, level + 0.15, raise)
	rig.shoulders[arm].rotation.z *= 1.0 - raise * 0.7
	rig.elbows[arm].rotation.x = lerpf(rig.elbows[arm].rotation.x, -0.15, raise)
	var size := maxf(charge * (1.0 + sin(t * 45.0) * 0.08), flash * 1.8)
	blaster.orb.visible = size > 0.01
	blaster.orb.scale = Vector3.ONE * maxf(size, 0.01)
	blaster.glow.light_energy = size * 1.6
	# The vents lift as it charges, baring the chamber, and slam shut with the recoil.
	var spread := maxf(charge, flash) * (1.0 - recoil * 0.5)
	for index in blaster.vents.size():
		blaster.vents[index].basis = BlasterModel.vent_basis(index, spread)
	blaster.palette.set_alert(charge)
	blaster.palette.set_power(1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
