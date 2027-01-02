class_name SwitchmanAnimator
## Poses of SWITCHMAN: puffing, its long stride, the skate across, the coupling grab, the lane signal
## and its death: it derails, steam bursts out and it noses into the floor.


static func pose(boss: SwitchmanVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var crossing := attacking and boss.attack == 0
	var derail := boss.dying(0.2, 0.8)
	var dive := boss.dying(1.1, 1.9)
	var walk := boss.stride() * 4.0
	var swing := 0.36 if walk > 0.0 else 0.0
	var crouch := 0.14 + derail * 0.3 + dive * 0.5
	var lean := 0.05
	# Shoulder pitch, elbow bend and how far each arm spreads.
	var arms := [Vector3(-0.08, -0.25, 0.1), Vector3(-0.08, -0.25, 0.1)]
	if attacking:
		match boss.attack:
			0:
				crouch += wind * 0.45
				lean += wind * 0.55
				for index in 2:
					arms[index] = Vector3(wind * 1.1, -0.25 - wind * 0.4, 0.1 + wind * 0.2)
			1:
				lean += -wind * 0.15 + act * 0.45
				crouch += act * 0.25
				for index in 2:
					arms[index] = Vector3(wind * 0.6 - act * 2.1, -wind * 1.7 + act * 1.6, 0.1 + wind * 0.45 - act * 0.45)
			2:
				lean -= wind * 0.12
				arms[0] = Vector3(-wind * 2.9, -0.25, 0.1)
				arms[1] = Vector3(-wind * 0.8, -wind * 1.2, 0.1)
	var hips := boss.j["hips"]
	hips.position = Vector3(sin(t * 40.0) * 0.04 * derail * (1.0 - dive), SwitchmanModel.HIPS + absf(sin(t * 3.5)) * 0.015
		- MechaGait.drop(SwitchmanModel.THIGH + SwitchmanModel.SHIN, crouch, walk, swing), 0)
	hips.rotation.z = derail * 0.16 * (1.0 - dive)
	boss.j["torso"].rotation = Vector3(lean + dive * 0.5, sin(walk) * 0.09, 0)
	boss.body.rotation.x = dive * 0.7
	boss.body.position.z = dive * 0.4
	boss.j["head"].rotation.y = sin(t * 0.8) * 0.3 if boss.state == EnemyVisual.State.IDLE else 0.0
	var skating := crossing and boss.striking()
	var roll := walk + (t * 24.0 if skating else 0.0) + derail * 6.0
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["arm%d" % index].rotation = Vector3(arms[index].x - sin(walk) * 0.3 * side + sin(t * 2.0 + side) * 0.03 + derail * 0.6,
			0, side * arms[index].z)
		boss.j["elbow%d" % index].rotation.x = arms[index].y
		MechaGait.pose(boss, index, crouch, (t * 9.0 if skating else walk) + index * PI, 0.3 if skating else swing)
		var lit := 1.0
		if attacking and boss.attack == 2:
			lit = 1.45 if int(t * 6.0) % 2 == index else 0.75
		boss.j["lamp%d" % index].scale = Vector3.ONE * lit
	for index in 2:
		boss.j["wheel%d" % index].rotation.x = roll
	for cue in 3:
		if boss.once(cue, 0.6 + cue * 0.4):
			boss.effect.puff(Vector3((cue - 1) * 0.5, 2.6, 0.4 - cue * 0.4), 1.4)
	boss.palette.set_alert(wind)
	boss.palette.set_power(absf(sin(t * 30.0)) if boss.state == EnemyVisual.State.DEATH else 1.0)
