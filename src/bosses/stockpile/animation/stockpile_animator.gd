class_name StockpileAnimator
## Poses of STOCKPILE: idling engine, its heavy walk, hurling a container, the ram with its tines
## forward, the uplift and its death, where the load spills and it keels over.

const LOAD: Array[Vector3] = [Vector3(0, 0.42, -0.98), Vector3(0, 0.94, -0.96), Vector3(0, 1.46, -0.94)]


static func pose(boss: StockpileVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var tip := boss.dying(1.0, 1.9)
	var walk := boss.stride() * 4.2
	var swing := 0.3 if walk > 0.0 else 0.0
	var ramming := attacking and boss.attack == 1
	if ramming and boss.striking():
		walk = t * 13.0
		swing = 0.5
	var lean := 0.08
	var crouch := 0.22
	var arms := [Vector2(-0.12, -0.3), Vector2(-0.12, -0.3)]
	if attacking:
		match boss.attack:
			0:
				lean += -wind * 0.25 + act * 0.55
				arms[1] = Vector2(-wind * 2.9 + act * 2.0, -wind * 0.6 + act * 0.3)
				arms[0] = Vector2(wind * 0.3, -0.5)
			1:
				lean += wind * 0.42
				crouch += wind * 0.25
				for index in 2:
					arms[index] = Vector2(-wind * 0.85, -wind * 0.75)
			2:
				crouch += wind * 0.3 - act * 0.45
				lean += wind * 0.25 - act * 0.4
				for index in 2:
					arms[index] = Vector2(wind * 0.25 - act * 2.3, -0.3 - act * 0.6)
	boss.j["hips"].position.y = (StockpileModel.HIPS + sin(t * 24.0) * 0.006
		- MechaGait.drop(StockpileModel.THIGH + 0.04, crouch, walk, swing))
	boss.j["torso"].rotation = Vector3(lean, sin(walk) * 0.08, 0)
	boss.j["head"].rotation.y = sin(t * 0.8) * 0.25 if boss.state == EnemyVisual.State.IDLE else 0.0
	boss.body.rotation.z = tip * 1.0
	boss.body.position.y = tip * 0.75
	var spin := t * (20.0 if ramming and boss.striking() else walk)
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		var limp := boss.dying(0.2, 0.7)
		boss.j["arm%d" % index].rotation = Vector3(arms[index].x + sin(walk) * 0.25 * side * (0.0 if ramming else 1.0), 0,
			side * (0.08 + limp * 0.5))
		boss.j["elbow%d" % index].rotation.x = lerpf(arms[index].y, -0.1, limp)
		boss.j["wheel%d" % index].rotation.x = spin
		MechaGait.pose(boss, index, crouch, walk + index * PI, swing)
	boss.j["mast"].rotation.x = -boss.dying(0.4, 1.0) * 0.5
	for index in 3:
		var crate := boss.j["crate%d" % index]
		var spill := boss.dying(0.2 + index * 0.25, 0.9 + index * 0.25)
		var side := -1.0 if index == 1 else 1.0
		crate.position = LOAD[index] + Vector3(side * spill * 1.6, -spill * spill * (LOAD[index].y + 1.0), -spill * (0.4 + index * 0.3))
		crate.rotation = Vector3(spill * 2.4, 0, side * spill * 1.6)
	# The top one leaves the stack to be thrown, and flies ahead.
	var top := boss.j["crate2"]
	var flight := (t - boss.windup()) / 0.6 if attacking and boss.attack == 0 else -1.0
	top.visible = flight < (0.0 if boss.fighting else 1.0)
	if attacking and boss.attack == 0 and wind > 0.0:
		var held := Vector3(0.9, 2.0, 0.3)
		top.position = LOAD[2].lerp(held, clampf(wind * 1.2, 0.0, 1.0))
		if flight > 0.0:
			top.position = held + Vector3(-0.9 * flight, sin(flight * PI) * 0.6 - flight * 2.4, flight * 4.0)
			top.rotation.x = flight * 7.0
	boss.palette.set_alert(wind)
	boss.palette.set_power(absf(sin(t * 30.0)) if boss.state == EnemyVisual.State.DEATH else 1.0)
