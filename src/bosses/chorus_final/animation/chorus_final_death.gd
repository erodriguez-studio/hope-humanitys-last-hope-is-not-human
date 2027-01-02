class_name ChorusFinalDeath
## Its end: the blow throws it back, its light lifts it off the floor and arches it, the orbs whirl in
## and burst one by one, and rings and rays of light break out of the gem until it comes apart.

## When each orb bursts.
const ORB_BURSTS: PackedFloat32Array = [1.5, 1.95, 2.4]


static func pose(boss: ChorusFinalVisual, frame: Dictionary) -> Dictionary:
	var t := boss.time
	boss.yaw = lerpf(ChorusFinalVisual.YAW, 0.25, boss.dying(0.6, 1.8))
	frame = ChorusFinalPoses.mix(frame, ChorusFinalPoses.REEL, boss.dying(0.0, 0.25) * (1.0 - boss.dying(0.7, 1.4)))
	frame = ChorusFinalPoses.mix(frame, ChorusFinalPoses.RAPTURE, boss.dying(0.7, 1.9))
	# It shakes harder and harder.
	var shake := boss.dying(0.4, boss.blast_at()) * 0.05
	frame["root"] += Vector3(sin(t * 53.0) * shake * 0.6, sin(t * 67.0) * shake * 0.5, 0)
	frame["chest"] += Vector3(sin(t * 41.0) * shake, sin(t * 29.0) * shake, 0)
	frame["head"] += Vector3(sin(t * 37.0) * shake * 2.0, 0, sin(t * 59.0) * shake * 2.0)
	for index in ORB_BURSTS.size():
		boss.j["orb%d" % index].visible = t < ORB_BURSTS[index]
		if boss.once(index, ORB_BURSTS[index]):
			boss.halos.pop(boss, index, boss.to_local(boss.j["orb%d" % index].global_position))
			boss.effect.boom()
	# Its own glow goes with the burst: it is not thrown with the plates.
	boss.j["gem_halo"].visible = t < boss.blast_at() - 0.05
	return frame


## Where orb `index`, waiting at `place`, is flung as it dies.
static func orbit(boss: ChorusFinalVisual, index: int, place: Vector3) -> Vector3:
	var t := boss.time
	var pull := boss.dying(0.15, 1.1)
	var angle := TAU * index / ChorusFinalOrbs.COUNT + t * t * 2.2
	var radius := lerpf(1.25, 0.8, boss.dying(0.9, 2.4))
	var around := Vector3(cos(angle) * radius, 2.75 + sin(angle * 1.3) * 0.5, sin(angle) * radius * 0.6)
	return place.lerp(around, pull)
