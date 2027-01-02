class_name ChorusAnimator
## Poses of CHORUS: it murmurs at rest while its source pumps into it, casts a hologram with the gem in
## that boss's color, and dies shaking and swelling until a great blast tears everything apart.

## When each of the lesser blasts before the big one goes off, where and how large.
const COOK_OFF: Array = [
	[0.25, Vector3(-4.5, 3.2, 0.7), 1.2], [0.6, Vector3(2.4, 4.0, -0.9), 1.2], [0.9, Vector3(-1.8, 1.0, 2.0), 1.5],
	[1.15, Vector3(1.0, 3.4, 1.8), 1.5], [1.4, Vector3(-4.5, 1.6, 0.9), 2.0], [1.6, Vector3(1.7, 0.9, 2.3), 1.8]]


static func pose(boss: ChorusVisual) -> void:
	var t := boss.time
	var dying := boss.state == EnemyVisual.State.DEATH
	var attacking := boss.state == EnemyVisual.State.ATTACK
	var wind := boss.wind()
	var charge := boss.dying(0.2, 1.75)
	var shake := boss.dying(0.0, 1.6) * 0.07
	var head := boss.j["head"]
	# It is clamped down: all it can do is strain.
	head.position = ChorusModel.HEAD + Vector3(sin(t * 47.0), sin(t * 61.0), 0) * shake
	head.rotation = Vector3(sin(t * 0.7) * 0.012 - wind * 0.045 - charge * 0.09, sin(t * 0.45) * 0.022 * (1.0 - charge),
		-0.035 + sin(t * 31.0) * shake * 0.5)
	var murmur := 0.0 if dying else maxf(sin(t * 3.1), 0.0) * maxf(sin(t * 7.7), 0.0) * 0.07
	boss.j["jaw"].rotation.x = murmur + wind * 0.13 + charge * 0.2
	# The eye it has left stutters.
	var stutter := 0.35 if fposmod(sin(floorf(t * 11.0) * 91.7) * 4375.85, 1.0) > 0.9 else 1.0
	boss.eye_material.set_shader_parameter("energy", (2.2 + wind * 1.4 + charge * 3.0) * (absf(sin(t * 30.0)) if dying else stutter))
	_gem(boss, wind, charge)
	# Its light goes out as it bursts: only solid parts are thrown.
	var burning := not (dying and t > 1.65)
	for glow_only: String in ["mist", "halo", "gem", "column"]:
		boss.j[glow_only].visible = burning
	boss.j["mist"].scale = Vector3.ONE * (1.0 + sin(t * 1.8) * 0.05 + wind * 0.1 + charge * 0.3)
	var throb := 1.0 + sin(t * 9.0) * 0.06 + charge * 0.6
	boss.j["column"].scale = Vector3(throb, 1.0, throb)
	for conduit in boss.conduits.size():
		for bead in ChorusPower.BEADS:
			var node := boss.j["bead%d" % (conduit * ChorusPower.BEADS + bead)]
			var share := fposmod(t * (0.35 + (0.5 if attacking else 0.0) + charge) + float(bead) / ChorusPower.BEADS
				+ conduit * 0.13, 1.0)
			node.position = ChorusCables.point(boss.conduits[conduit], share)
			node.basis = Basis(Quaternion(Vector3.RIGHT,
				(ChorusCables.point(boss.conduits[conduit], share + 0.02) - node.position).normalized()))
			node.visible = burning
	for index in COOK_OFF.size():
		if boss.once(index, COOK_OFF[index][0]):
			boss.effect.explode(COOK_OFF[index][1], COOK_OFF[index][2], boss.palette.frame)
	boss.palette.set_alert(1.0 if dying else wind)
	boss.palette.set_power(absf(sin(t * 30.0)) if dying else 1.0)


## The gem, taking the color of what it casts, and all it radiates.
static func _gem(boss: ChorusVisual, wind: float, charge: float) -> void:
	var t := boss.time
	var dying := boss.state == EnemyVisual.State.DEATH
	var color := boss.tone("energy")
	if boss.state == EnemyVisual.State.ATTACK:
		color = color.lerp(boss.cast_color(), wind)
	color = color.lerp(Color.WHITE, boss.dying(1.2, 1.8) * 0.8)
	for material in boss.gem_materials:
		material.set_shader_parameter("color", color)
	var pulse := sin(t * 4.0)
	var burning := not (dying and t > 1.65)
	boss.gem_lamp.light_color = color
	boss.gem_lamp.light_energy = (1.0 + pulse * 0.25 + wind * 1.4 + charge * 3.0) if burning else 0.0
	boss.j["gem"].scale = Vector3.ONE * (1.0 + pulse * 0.06 + wind * 0.12 + charge * 0.9)
	boss.j["halo"].scale = Vector3.ONE * (1.0 + pulse * 0.16 + wind * 0.1 + charge * 1.4)
	for index in ChorusGem.RINGS:
		var share := fposmod(t * (0.55 + wind * 0.9 + charge * 2.5) + float(index) / ChorusGem.RINGS, 1.0)
		# Only casting or dying does the energy ring out.
		boss.j["ring%d" % index].visible = burning and wind + charge > 0.05
		boss.j["ring%d" % index].scale = Vector3.ONE * lerpf(0.3, 1.15 + wind * 0.45 + charge, share)
		boss.gem_materials[ChorusGem.FIRST_RING + index].set_shader_parameter("energy", (1.0 - share) * 1.4)
	# The bolts jump to somewhere new many times a second.
	var beat := floorf(t * 14.0)
	for index in ChorusGem.BOLTS:
		var bolt := boss.j["bolt%d" % index]
		var roll := fposmod(sin((index * 37.0 + beat) * 12.9898) * 43758.5453, 1.0)
		bolt.rotation.z = TAU * index / ChorusGem.BOLTS + (roll - 0.5) * 0.7
		bolt.scale = Vector3.ONE * (0.6 + roll * 0.55 + wind * 0.1 + charge)
		bolt.visible = roll > 0.62 - wind * 0.3 - charge * 0.55 and burning


## The flash and shockwave of the big blast, which outlive the body.
static func burst(boss: ChorusVisual) -> void:
	var since := boss.time - boss.blast_at() if boss.state == EnemyVisual.State.DEATH else -1.0
	var flash := boss.j["flash"]
	flash.visible = since >= 0.0 and since < 0.8
	flash.scale = Vector3.ONE * (1.0 + 6.5 * sqrt(clampf(since / 0.45, 0.0, 1.0)))
	boss.blast_materials[0].set_shader_parameter("energy", 2.4 * (1.0 - clampf(since / 0.8, 0.0, 1.0)))
	var shock := boss.j["shock"]
	shock.visible = since >= 0.0 and since < 1.0
	shock.scale = Vector3.ONE * (0.5 + maxf(since, 0.0) * 12.0)
	boss.blast_materials[1].set_shader_parameter("energy", 2.0 * (1.0 - clampf(since, 0.0, 1.0)))
