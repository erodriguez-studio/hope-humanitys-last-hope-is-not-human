class_name CustodianAnimator
## Poses of CUSTODIAN: breathing with its growth, a measured walk, the injector lunge, lobbing a
## capsule, calling the roots up and its death: the capsule shatters, it sags and the vines wither.


static func pose(boss: CustodianVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var walk := boss.stride() * 3.4
	var swing := 0.28 if walk > 0.0 else 0.0
	var sag := boss.dying(0.7, 1.8)
	var lean := 0.02
	var crouch := 0.08 + sag * 0.95
	# Shoulder pitch and elbow bend.
	var arms := [Vector2(-0.12, -0.45), Vector2(-0.12, -0.45)]
	if attacking:
		match boss.attack:
			0:
				lean += -wind * 0.2 + act * 0.55
				crouch += act * 0.25
				for index in 2:
					arms[index] = Vector2(wind * 0.6 - act * 2.1, -wind * 1.5 + act * 1.35)
			1:
				arms[0] = Vector2(-wind * 2.8 + act * 2.0, -wind * 0.6 + act * 0.3)
				arms[1] = Vector2(-wind * 0.4, -0.6)
			2:
				lean += act * 0.3
				crouch += act * 0.3
				for index in 2:
					arms[index] = Vector2(-wind * 2.4 + act * 1.9, -0.5 * (1.0 - wind))
	boss.j["hips"].position.y = (CustodianModel.HIPS + sin(t * 1.7) * 0.022
		- MechaGait.drop(CustodianModel.THIGH + 0.08, crouch, walk, swing))
	var twitch := sin(t * 33.0) * 0.04 * boss.dying(0.0, 0.3) * (1.0 - sag)
	boss.j["torso"].rotation = Vector3(lean + sag * 0.65, sin(walk) * 0.06, twitch)
	boss.j["head"].rotation = Vector3(sag * 0.7, sin(t * 0.7) * 0.4 if boss.state == EnemyVisual.State.IDLE else 0.0, 0)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["arm%d" % index].rotation = Vector3(lerpf(arms[index].x + sin(walk) * 0.22 * side, 0.2, sag), 0,
			side * (0.1 + sag * 0.25))
		boss.j["elbow%d" % index].rotation.x = lerpf(arms[index].y, -0.05, sag)
		MechaGait.pose(boss, index, crouch, walk + index * PI, swing)
	for index in CustodianGrowth.VINES:
		var vine := boss.j["vine%d" % index]
		var out := -1.0 if index % 2 == 0 else 1.0
		# The boughs spread to threaten and the hanging roots stir.
		vine.rotation = Vector3(sin(t * 1.4 + index) * 0.04 + wind * (0.2 if index < 2 else 0.35), 0,
			out * wind * 0.22 + sin(t * 1.1 + index * 2.0) * 0.035)
		vine.scale = Vector3.ONE * maxf(1.0 - boss.dying(1.0, 2.0) * 0.8, 0.001)
	for index in 3:
		var spike := boss.j["spike%d" % index]
		var rise := clampf((t - boss.windup() - index * 0.15) * 7.0, 0.0, 1.0) * act if attacking and boss.attack == 2 and not boss.fighting else 0.0
		spike.visible = rise > 0.01
		spike.scale.y = maxf(rise, 0.001)
	var flask := boss.j["flask"]
	var flight := clampf((t - boss.windup()) / 0.8, 0.0, 1.0)
	flask.visible = not boss.fighting and attacking and boss.attack == 1 and t > boss.windup() and flight < 1.0
	flask.position = Vector3(-0.8, 3.4 * (1.0 - flight) + sin(flight * PI) * 1.4 + 0.3, 0.8 + flight * 3.2)
	flask.rotation.x = flight * 8.0
	boss.j["glass"].visible = boss.state != EnemyVisual.State.DEATH or t < 0.7
	if boss.once(0, 0.7):
		boss.effect.explode(Vector3(0, 2.9, 0.4), 1.0, boss.shine("energy"))
	boss.palette.set_alert(wind)
	boss.palette.set_power(absf(sin(t * 24.0)) if boss.state == EnemyVisual.State.DEATH else 1.0)
