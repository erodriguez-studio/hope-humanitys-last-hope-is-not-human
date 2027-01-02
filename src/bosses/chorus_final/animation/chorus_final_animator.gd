class_name ChorusFinalAnimator
## How CHORUS's final form moves: it breathes on its guard with its orbs circling, glides, strikes its
## seven ways and, dying, is lifted and torn open by its own light.

## How far it turns for a blow along the stage, near its profile.
const PROFILE := 1.36


static func pose(boss: ChorusFinalVisual, delta: float) -> void:
	var t := boss.time
	var dying := boss.state == EnemyVisual.State.DEATH
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var frame := ChorusFinalPoses.stance()
	boss.yaw = ChorusFinalVisual.YAW
	boss.gone = 0.0
	if boss.state == EnemyVisual.State.MOVE:
		frame = ChorusFinalPoses.mix(frame, ChorusFinalPoses.GLIDE, smoothstep(0.0, 0.2, t))
		frame["lift"] += sin(t * 5.0) * 0.03
	elif attacking:
		frame = ChorusFinalAttacks.pose(boss, frame)
	elif dying:
		frame = ChorusFinalDeath.pose(boss, frame)
	if not dying:
		_breathe(frame, t, 0.35 if attacking else 1.0)
	_apply(boss, frame)
	_orbs(boss, delta)
	_lights(boss)


static func _breathe(frame: Dictionary, t: float, share: float) -> void:
	var slow := sin(t * 1.9) * share
	var late := sin(t * 1.9 - 0.9) * share
	frame["chest"] += Vector3(slow * 0.022, 0, 0)
	frame["head"] += Vector3(-slow * 0.018, sin(t * 0.7) * 0.05 * share, 0)
	frame["arm0"] += Vector3(late * 0.025, 0, slow * 0.028)
	frame["arm1"] += Vector3(-late * 0.03, 0, slow * 0.028)
	frame["grip"] += Vector3(late * 0.04, 0, 0)
	frame["flare"] += late * 0.02


static func _apply(boss: ChorusFinalVisual, frame: Dictionary) -> void:
	var j := boss.j
	var root := j["root"]
	root.position = frame["root"]
	root.rotation = frame["lean"]
	for joint: String in ["hips", "spine", "chest", "neck", "head"]:
		j[joint].rotation = frame[joint]
	for index in 2:
		var x := ChorusFinalModel.side(index)
		var arm: Vector3 = frame["arm%d" % index]
		var elbow: Vector3 = frame["elbow%d" % index]
		j["shoulder%d" % index].rotation = Vector3(arm.x, arm.y * x, arm.z * x)
		j["elbow%d" % index].rotation = Vector3(elbow.x, elbow.y * x, elbow.z * x)
		# The pauldron follows part of the way.
		j["pauldron%d" % index].rotation = Vector3(clampf(arm.x * 0.22, -0.5, 0.3), 0, x * clampf(arm.z - 0.3, -0.2, 0.6) * 0.55)
		var thigh: Vector3 = frame["thigh%d" % index]
		var knee: Vector3 = frame["knee%d" % index]
		j["thigh%d" % index].rotation = Vector3(thigh.x, 0, thigh.z * x)
		j["knee%d" % index].rotation = Vector3(knee.x, 0, knee.z * x)
		# Flat on the floor, or the toes pointed once off it.
		var flat: float = -(thigh.x + knee.x + frame["hips"].x + frame["lean"].x)
		j["ankle%d" % index].rotation = Vector3(lerpf(0.42, flat, frame["plant"]), x * 0.22, -(thigh.z + knee.z) * x * frame["plant"])
	j["wrist1"].rotation = frame["wrist1"]
	j["grip"].rotation = frame["grip"]
	_stand(boss, frame["plant"], frame["lift"])
	for index in ChorusFinalSkirt.COUNT:
		var sway := sin(boss.time * 2.3 + index * 1.4) * 0.018
		# The front blades part round a leg that swings forward.
		var leg := 0 if index < 4 else 1
		var kick: float = maxf(-frame["thigh%d" % leg].x, 0.0) * (0.75 if index % 4 == 0 else 0.35 if index % 4 == 1 else 0.0)
		j["skirt%d" % index].basis = ChorusFinalSkirt.hang(index, frame["flare"] * (0.7 + (index % 4) * 0.22) + kick + sway)
	var saber := j["saber"]
	var length: float = frame["saber"]
	var hum := 1.0 + sin(boss.time * 31.0) * 0.04 + sin(boss.time * 13.0) * 0.03
	saber.scale = Vector3(hum * 0.9, maxf(length, 0.001), hum * 0.9)
	saber.visible = length > 0.02
	var gone := boss.gone
	root.scale = Vector3(1.0 - gone * 0.92, 1.0 + gone * 0.35, 1.0 - gone * 0.92)
	root.visible = gone < 0.97


## Lowers the hips until the lower foot stands on the floor, or holds them `lift` over their rest.
static func _stand(boss: ChorusFinalVisual, plant: float, lift: float) -> void:
	var j := boss.j
	var hips := j["hips"]
	hips.position = ChorusFinalModel.HIPS
	var lowest := INF
	for index in 2:
		var at := (j["root"].basis * (hips.transform * (j["thigh%d" % index].transform * (j["knee%d" % index].transform
			* j["ankle%d" % index].position))))
		lowest = minf(lowest, at.y)
	var grounded := ChorusFinalModel.ANKLE - lowest - j["root"].position.y
	hips.position.y += lerpf(lift, grounded, plant)


## The orbs circle their places, follow its blows and look where it aims.
static func _orbs(boss: ChorusFinalVisual, _delta: float) -> void:
	var t := boss.time
	# Their places are given in the world's directions.
	var turn := Basis(Vector3.UP, -boss.rotation.y)
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var commanding := attacking and boss.attack == ChorusFinalVisual.Attack.ORBS
	# In their places early, so the first ray leaves from where its orb is seen.
	var called := minf(boss.wind() * 2.2, 1.0) if commanding else 0.0
	for index in ChorusFinalOrbs.COUNT:
		var home := ChorusFinalOrbs.HOMES[index]
		var bob := Vector3(sin(t * 1.3 + index * 2.1) * 0.07, sin(t * 2.1 + index * 2.1) * 0.09, 0)
		var place := home + bob
		if called > 0.0:
			# Lined up over and ahead of it, to fire one after another.
			var line := Vector3(boss.facing * (1.15 - index * 0.75), 3.35 + index * 0.36, 0.25)
			place = place.lerp(line, called)
		if boss.state == EnemyVisual.State.DEATH:
			place = ChorusFinalDeath.orbit(boss, index, place)
		var orb := boss.j["orb%d" % index]
		orb.position = turn * place
		var look := turn * Vector3(boss.aim.x * 0.6, boss.aim.y * 0.6, 0.8).normalized()
		orb.basis = Basis.looking_at(look, Vector3.UP, true)
		orb.scale = Vector3.ONE * maxf(1.0 - boss.gone, 0.001)
		var spin := t * (1.6 + index * 0.25) + called * t * 3.0
		boss.j["orbring%d" % index].basis = Basis(Vector3.RIGHT, PI / 2.0 - 0.55 + index * 0.18) * Basis(Vector3.UP, spin)
		var fired := 0.0
		if commanding:
			var since := t - boss.windup() - index * boss.timing("interval")
			fired = smoothstep(-0.3, 0.0, since) * (1.0 - smoothstep(0.08, 0.35, since))
		boss.j["orbglow%d" % index].scale = Vector3.ONE * (1.0 + sin(t * 6.0 + index) * 0.08 + called * 0.4 + fired * 1.8)


## The gem, its eyes and its cracks, brighter as it gathers power.
static func _lights(boss: ChorusFinalVisual) -> void:
	var t := boss.time
	var dying := boss.state == EnemyVisual.State.DEATH
	var wind := boss.wind()
	var cannon := boss.state == EnemyVisual.State.ATTACK and boss.attack == ChorusFinalVisual.Attack.CANNON
	var surge := boss.dying(0.3, 2.9)
	var flicker := 1.0 - (0.5 if dying and sin(t * 46.0) > 0.4 and t < boss.blast_at() else 0.0)
	var blaze := wind if cannon else 0.0
	boss.gem_material.set_shader_parameter("energy", (1.6 + sin(t * 4.0) * 0.18 + wind * 0.8 + blaze * 2.0 + surge * 3.0) * flicker)
	boss.eye_material.set_shader_parameter("energy", (2.0 + wind * 1.2 + surge * 2.0) * flicker)
	boss.crack_material.set_shader_parameter("energy", (1.15 + sin(t * 2.6) * 0.12 + wind * 0.5 + blaze + surge * 2.6) * flicker)
	boss.j["gem"].scale = Vector3.ONE * (1.0 + sin(t * 4.0) * 0.03 + blaze * 0.35 + surge * 0.5)
	boss.j["gem_halo"].scale = Vector3.ONE * (1.0 + sin(t * 4.0) * 0.1 + wind * 0.25 + blaze * 1.9 + surge * 2.4)
	boss.palette.set_alert(1.0 if dying else wind)
	var charge := boss.j["charge"]
	var shooting := boss.state == EnemyVisual.State.ATTACK and boss.attack == ChorusFinalVisual.Attack.BUSTER
	charge.visible = shooting and boss.time < boss.windup() + (boss.strikes - 1) * boss.timing("interval")
	if charge.visible:
		var since := fposmod(t - boss.windup(), boss.timing("interval"))
		var build := smoothstep(0.0, boss.windup(), t) if t < boss.windup() else smoothstep(0.0, boss.timing("interval"), since)
		charge.scale = Vector3.ONE * (0.25 + build * 0.9 + sin(t * 47.0) * 0.06)
