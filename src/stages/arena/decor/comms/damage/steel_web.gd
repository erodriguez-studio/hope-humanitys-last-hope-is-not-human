## Webs of steel cable, as the ones RELAY spits, strung across the corners of the room.

const STRAND := Color(0.6, 0.63, 0.68)


static func build(kit: DressKit, width: float, height: float) -> void:
	# Over the recorders, from the roof to the pillar.
	_web(kit, Vector3(0.95, height - 0.15, -3.6), [Vector3(3.5, height - 0.1, -3.5), Vector3(3.0, height - 0.95, -3.55), Vector3(2.25, height - 1.75, -3.6),
		Vector3(1.5, height - 2.4, -3.7), Vector3(0.85, height - 2.7, -3.75)], 5)
	# From the mast to the far wall, over the dish.
	_web(kit, Vector3(width - 0.35, height - 0.15, -3.3), [Vector3(width - 0.3, height - 2.5, -3.4), Vector3(width - 1.1, height - 2.2, -3.5), Vector3(width - 1.9, height - 1.5, -3.5),
		Vector3(width - 2.6, height - 0.8, -3.4), Vector3(width - 2.9, height - 0.1, -3.3)], 5)
	# A low one between the cabinet and the floor.
	_web(kit, Vector3(4.05, 0.05, -3.45), [Vector3(4.03, 1.55, -3.5), Vector3(4.5, 1.1, -3.45), Vector3(4.95, 0.6, -3.4), Vector3(5.15, 0.03, -3.35)], 4)


## Spokes from `hub` to `ends`, tied by sagging threads; one here and there has snapped.
static func _web(kit: DressKit, hub: Vector3, ends: Array[Vector3], turns: int) -> void:
	for end in ends:
		kit.fine.rod(STRAND, hub, end, 0.011, 4)
	for turn in range(1, turns + 1):
		var share := (turn - 0.25) / turns
		for index in ends.size() - 1:
			if kit.random.randf() < 0.14:
				continue
			var from := hub.lerp(ends[index], share)
			var to := hub.lerp(ends[index + 1], share)
			# Pulled in toward the hub, as a web is.
			var middle := ((from + to) / 2.0).lerp(hub, 0.1)
			kit.fine.path(STRAND.darkened(0.12), PackedVector3Array([from, middle, to]), 0.007, 4)
