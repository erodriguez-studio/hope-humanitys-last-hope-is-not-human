## Stone and splinters of plate that came down.


static func heap(kit: DressKit, at: Vector3, count: int) -> void:
	var random := kit.random
	for index in count:
		var spot := at + Vector3(random.randf_range(-1.1, 1.1), 0, random.randf_range(-0.45, 0.45))
		var big := random.randf_range(0.1, 0.3)
		kit.piece.rock(kit.zone.base.lightened(random.randf_range(0.0, 0.12)), Vector3(big * 1.5, big * 0.7, big), spot, random)
	# Splinters of plate among the stone.
	for index in 4:
		kit.fine.box(kit.zone.trim.darkened(random.randf_range(0.0, 0.3)), Vector3(random.randf_range(0.15, 0.4), 0.02, 0.09),
			at + Vector3(random.randf_range(-1.3, 1.3), 0.03, random.randf_range(-0.4, 0.5)), Vector3(0, random.randf() * TAU, random.randf_range(-0.15, 0.15)), 0.004)
