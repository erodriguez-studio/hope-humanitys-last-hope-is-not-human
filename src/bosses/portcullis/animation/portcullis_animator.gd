class_name PortcullisAnimator
## Poses of PORTCULLIS: idling, its heavy walk, the missile salvo, the stomp, the chest cannon behind its
## falling grille and its death: blasts climb it from the feet up, it drops to its knees and falls.


static func pose(boss: PortcullisVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var walk := boss.stride() * 2.6
	var swing := 0.28 if walk > 0.0 else 0.0
	var kneel := boss.dying(1.8, 2.4)
	var topple := boss.dying(2.4, 3.0)
	var crouch := 0.12 + kneel * 0.85
	var lean := 0.0
	var stomp := 0.0
	var spread := 0.0
	var gate := 0.0
	if attacking:
		match boss.attack:
			0:
				crouch += wind * 0.2
				lean = wind * 0.16
			1: stomp = wind * (1.0 - act)
			2:
				crouch += wind * 0.35
				lean = -wind * 0.08
				spread = wind * 0.55
				gate = wind
	boss.j["hips"].position.y = (PortcullisModel.HIPS + sin(t * 1.4) * 0.02
		- MechaGait.drop(PortcullisModel.THIGH + 0.1, crouch, walk, swing))
	boss.j["torso"].rotation = Vector3(lean + kneel * 0.2 + topple * 0.9, 0, sin(walk) * 0.03)
	boss.body.rotation.x = topple * 0.35
	boss.j["head"].rotation = Vector3(kneel * 0.5, sin(t * 0.6) * 0.3 if boss.state == EnemyVisual.State.IDLE else 0.0, 0)
	boss.j["gate"].position.y = PortcullisModel.CORE - gate * 0.95
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["arm%d" % index].rotation = Vector3(sin(walk) * 0.22 * side - kneel * 0.3 - wind * (0.3 if boss.attack == 2 else 0.0), 0,
			side * (spread + 0.08))
		boss.j["elbow%d" % index].rotation.x = -0.25 - wind * 0.35
		MechaGait.pose(boss, index, crouch, walk + index * PI, swing)
		var pod := boss.j["pod%d" % index]
		pod.rotation = Vector3(-wind * 0.7 if attacking and boss.attack == 0 else 0.0, 0, 0)
	# It lifts one boot high and brings it down.
	if stomp > 0.0:
		boss.j["leg1"].rotation.x -= stomp * 1.1
		boss.j["knee1"].rotation.x += stomp * 1.5
		boss.j["ankle1"].rotation.x -= stomp * 0.4
	var charging := wind if attacking else 0.0
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["blade%d" % index].rotation.z = -side * (PortcullisBack.SPREAD + sin(t * 1.6) * 0.03 + charging * 0.2)
	boss.j["cannon"].visible = boss.striking() and boss.attack == 2 and not boss.fighting
	boss.j["cannon"].rotation.x = lerpf(0.55, 0.2, clampf((t - boss.windup()) / 1.0, 0.0, 1.0))
	for index in 3:
		var missile := boss.j["missile%d" % index]
		var since := t - boss.windup() - index * 0.2
		missile.visible = not boss.fighting and attacking and boss.attack == 0 and since > 0.0 and since < 0.9
		var side := -1.0 if index == 1 else 1.0
		missile.position = Vector3(side * 1.73, 5.2 + since * 2.4 - since * since * 8.0, 0.5 + since * 5.0)
		missile.rotation.x = 0.4 + since * 2.8
	var climb: Array[Vector3] = [Vector3(-0.9, 0.7, 0.9), Vector3(0.9, 1.9, 0.9), Vector3(-0.4, 3.1, 1.1), Vector3(1.4, 4.4, 0.8), Vector3(0, 5.3, 1.1)]
	for cue in climb.size():
		if boss.once(cue, 0.35 + cue * 0.3):
			boss.pop(climb[cue], 1.5)
	boss.palette.set_alert(wind)
	boss.palette.set_power(absf(sin(t * 22.0)) if boss.state == EnemyVisual.State.DEATH else 1.0)
