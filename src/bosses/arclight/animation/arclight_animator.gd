class_name ArclightAnimator
## Poses of ARCLIGHT: idle crackle, stride, slamming the floor, the arc, the charge and its death, where
## it overloads and its coils burst one after the other.


static func pose(boss: ArclightVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var walk := boss.stride() * 5.0
	var shake := sin(t * 55.0) * 0.04 * boss.dying(0.0, 0.3)
	var kneel := boss.dying(1.3, 2.0)
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var charge := attacking and boss.attack == 2
	var slam := attacking and boss.attack == 0
	var swing := 0.34 if walk > 0.0 else 0.0
	var crouch := 0.12 + wind * (0.3 if charge or slam else 0.1) + act * (0.2 if slam else 0.0) + kneel * 0.75
	var hips := boss.j["hips"]
	hips.position = Vector3(shake, ArclightModel.HIPS + sin(t * 2.4) * 0.015
		- MechaGait.drop(ArclightModel.THIGH + ArclightModel.SHIN, crouch, walk, swing), 0)
	var lean := 0.06 + (wind * 0.4 if charge else -wind * 0.15 if slam else 0.0)
	boss.j["torso"].rotation = Vector3(lean + (act * 0.45 if slam else 0.0) + kneel * 0.4, sin(walk) * 0.08, shake)
	boss.j["head"].rotation.y = sin(t * 0.9) * 0.3 if boss.state == EnemyVisual.State.IDLE else shake * 4.0
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var raise := -0.05
		var bend := -0.4
		if attacking:
			match boss.attack:
				0:
					raise = -wind * 2.4 + act * 2.0
					bend = -0.5 + act * 0.2
				1:
					raise = -wind * 1.35
					bend = -0.3 * (1.0 - wind)
				2:
					raise = wind * 0.7 - act * 1.6
					bend = -0.6
		boss.j["arm%d" % index].rotation = Vector3(raise + sin(walk) * 0.3 * side, 0, side * (0.1 + boss.dying(0.2, 0.8) * 1.0))
		boss.j["elbow%d" % index].rotation.x = bend
		MechaGait.pose(boss, index, crouch, walk + index * PI, swing)
		var coil := boss.j["coil%d" % index]
		coil.scale = Vector3.ONE * (1.0 + wind * 0.12 + absf(sin(t * 20.0)) * 0.04 * wind)
	# The lightning jumps between its two shapes, and never lets up while it winds an attack.
	var crackle := int(t * 16.0)
	var live := boss.state != EnemyVisual.State.DEATH or t < 1.3
	for index in 2:
		for shape in 2:
			var name := "%d%s" % [index, "ab"[shape]]
			var on := live and ((crackle + index) % 3 == shape or wind > 0.4 and (crackle + shape) % 2 == 0)
			boss.j["zap" + name].visible = on
			boss.j["spark" + name].visible = on
	if boss.once(0, 0.7):
		boss.pop(Vector3(-0.5, 3.6, -0.6), 0.9)
	if boss.once(1, 1.3):
		boss.pop(Vector3(0.5, 3.6, -0.6), 0.9)
	boss.j["coil0"].visible = boss.state != EnemyVisual.State.DEATH or t < 0.7
	boss.j["coil1"].visible = boss.state != EnemyVisual.State.DEATH or t < 1.3
	var out := boss.striking()
	boss.j["arc"].visible = out and boss.attack == 1 and not boss.fighting
	for index in 3:
		boss.j["floor%d" % index].visible = out and boss.attack == 0 and not boss.fighting and int(t * 14.0 + index) % 3 != 0
	boss.palette.set_alert(wind)
	boss.palette.set_power(absf(sin(t * 40.0)) if boss.state == EnemyVisual.State.DEATH else 1.0)
