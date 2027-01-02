class_name ArchivistAnimator
## Poses of ARCHIVIST: hovering, gliding, splitting into copies, the light sweep, the teleport and its
## death: its data crashes, the shell bursts open and everything folds into a point of light.


static func pose(boss: ArchivistVisual) -> void:
	var t := boss.time
	var wind := boss.wind()
	var act := boss.act()
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var dead := boss.state == EnemyVisual.State.DEATH
	var open := boss.dying(0.2, 1.4)
	var fold := boss.dying(1.6, 2.4)
	var vanish := 1.0
	if attacking and boss.attack == 2:
		vanish = absf(clampf((t - boss.windup()) * 3.5, -1.0, 1.0))
	var core := boss.j["core"]
	core.position = Vector3(0, ArchivistModel.HOVER + sin(t * 1.8) * 0.12 + open * 0.3, 0)
	core.rotation = Vector3(0.22 if boss.stride() > 0.0 else 0.0, 0, 0)
	core.scale = Vector3.ONE * maxf(vanish * (1.0 - fold), 0.001)
	var look := sin(t * 0.7) * 0.25 if boss.state == EnemyVisual.State.IDLE else 0.0
	# The shell breathes, and opens on its memory to attack. The copies turn as it does but stay shut:
	# they are of the sphere.
	var breath := 0.05 + sin(t * 2.1) * 0.025
	for sphere in ArchivistModel.SPHERES:
		var gap := breath + (wind * 0.38 + open * 1.0 if sphere.is_empty() else 0.0)
		boss.j[sphere + "head"].rotation.y = look
		for index in 2:
			var way := 1.0 if index == 0 else -1.0
			var dome := boss.j["%sdome%d" % [sphere, index]]
			dome.position = Vector3(0, way * gap, 0)
			dome.rotation = Vector3(way * open * 0.45, way * (t * 0.2 + wind * 1.2), 0)
	for index in ArchivistMemory.HEIGHTS.size():
		var turn := (1.0 if index % 2 == 0 else -1.0) * (0.6 + index * 0.17)
		boss.j["disc%d" % index].rotation.y = t * turn * (1.0 + wind * 4.0 + open * 6.0)
	var split := act if attacking and boss.attack == 0 else 0.0
	# The windows face the camera however it is turned, and are drawn in as it dies. They go away while
	# the copies are out, which would otherwise be behind them.
	boss.j["windows"].visible = split <= 0.01
	boss.j["windows"].rotation.y = -boss.rotation.y
	for index in ArchivistWindows.WINDOWS.size():
		var home: Vector3 = ArchivistWindows.WINDOWS[index][0]
		var window := boss.j["window%d" % index]
		window.position = home * (1.0 + wind * 0.1 - fold) + Vector3(0, sin(t * 1.4 + index * 1.7) * 0.08, 0)
		window.scale = Vector3.ONE * (1.0 + wind * 0.15)
		window.visible = not dead or sin(t * 31.0 + index * 2.3) > open * 1.6 - 1.0
	for index in 2:
		var copy := boss.j["copy%d" % index]
		copy.visible = split > 0.01
		var bob := Vector3(0, ArchivistModel.HOVER + sin(t * 2.0 + index * 2.0) * 0.2, 0)
		if boss.fighting:
			# Where the fight puts them, sliding out of the real one.
			copy.global_position = boss.global_position + bob * boss.scale.y + Vector3(boss.copy_offsets[index] * split, 0, 0)
		else:
			copy.position = bob + Vector3(0, 0, (index * 2 - 1) * split * 2.9)
	boss.j["sweep"].visible = boss.striking() and boss.attack == 1 and not boss.fighting
	boss.j["sweep"].rotation.x = lerpf(-0.2, 1.1, clampf((t - boss.windup()) / 0.9, 0.0, 1.0))
	if boss.once(0, 2.4):
		boss.effect.explode(Vector3(0, ArchivistModel.HOVER + 0.3, 0), 2.4, boss.shine("energy"))
		boss.effect.boom()
	var power := absf(sin(t * 26.0)) if dead else 1.0
	for material in boss.screens:
		material.set_shader_parameter("alert", maxf(wind, open))
		material.set_shader_parameter("power", power)
	boss.palette.set_alert(wind)
	boss.palette.set_power(power)
