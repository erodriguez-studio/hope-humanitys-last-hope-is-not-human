class_name ForemanAnimator
## Poses of FOREMAN: the cranes searching, its walk, the press, the weld, dropping workers and its
## death: its joints blow one by one and its knees give way.


static func pose(boss: ForemanVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var limp := boss.dying(0.4, 1.0)
	var fall := boss.dying(1.6, 2.2)
	var walk := boss.stride() * 4.0
	var swing := 0.32 if walk > 0.0 else 0.0
	var crouch := 0.12 + fall * 0.9
	var lean := 0.04
	var arms := [Vector2(-0.1, -0.35), Vector2(-0.1, -0.35)]
	if attacking:
		match boss.attack:
			0:
				arms[0] = Vector2(-wind * 2.9 + act * 2.0, -wind * 0.5 + act * 0.45)
				arms[1] = Vector2(wind * 0.3, -0.5)
				lean += -wind * 0.18 + act * 0.55
				crouch += act * 0.3
			1:
				arms[1] = Vector2(-wind * 1.3 + act * sin((t - boss.windup()) * 3.0) * 0.3, -0.35 * (1.0 - wind))
				arms[0] = Vector2(wind * 0.2, -0.5)
				lean += wind * 0.12
			2:
				lean += wind * 0.3
				crouch += wind * 0.2
	boss.j["hips"].position.y = (ForemanModel.HIPS + sin(t * 1.9) * 0.012
		- MechaGait.drop(ForemanModel.THIGH + ForemanModel.SHIN, crouch, walk, swing))
	boss.j["torso"].rotation = Vector3(lean + fall * 0.5, sin(walk) * 0.09, limp * 0.12)
	boss.j["head"].rotation = Vector3(limp * 0.5, sin(t * 0.8) * 0.3 if boss.state == EnemyVisual.State.IDLE else 0.0, 0)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["arm%d" % index].rotation = Vector3(lerpf(arms[index].x + sin(walk) * 0.25 * side, 0.1, limp), 0,
			side * (0.08 + limp * 0.2))
		boss.j["elbow%d" % index].rotation.x = lerpf(arms[index].y, -0.05, limp)
		MechaGait.pose(boss, index, crouch, walk + index * PI, swing)
		var reach := wind if attacking and boss.attack == 2 else 0.0
		# The cranes search, swing their grippers forward to drop a worker and fall open as it dies.
		boss.j["crane%d" % index].rotation = Vector3(reach * 0.5 - limp * 0.4, 0,
			side * (sin(t * 1.3 + index * 2.0) * 0.07 - limp * 0.45))
		boss.j["jib%d" % index].rotation = Vector3(0, -side * reach * 0.9,
			side * (sin(t * 1.9 + index * 2.0) * 0.1 - limp * 1.2))
	boss.j["weld"].visible = boss.striking() and boss.attack == 1 and not boss.fighting
	for index in 2:
		var drone := boss.j["drop%d" % index]
		var start := boss.windup() + index * 0.25
		var falling := clampf((t - start) * 1.6, 0.0, 1.0) if attacking and boss.attack == 2 else 0.0
		drone.visible = attacking and boss.attack == 2 and t > start and not boss.fighting
		var side := -1.0 if index == 0 else 1.0
		drone.position = Vector3(side * 0.75, lerpf(3.5, 0.5, falling * falling), 0.7 + falling * (1.0 + index * 0.6))
		drone.rotation.x = falling * TAU
	if boss.once(0, 0.4):
		boss.pop(Vector3(-0.9, 2.9, 0.2), 0.8)
	if boss.once(1, 0.9):
		boss.pop(Vector3(0.9, 2.2, 0.4), 0.8)
	if boss.once(2, 1.4):
		boss.pop(Vector3(0, 3.6, -0.5), 0.8)
	boss.palette.set_alert(wind)
	boss.palette.set_power(absf(sin(t * 30.0)) if boss.state == EnemyVisual.State.DEATH else 1.0)
