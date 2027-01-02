class_name ChorusHarness
## The cables plugged into the back of CHORUS's head: thick ones that go down into ports in the deck,
## thinner ones up into the grille, and the ribbed hose torn from its respirator.


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var head := ChorusModel.HEAD
	for side: float in [-1.0, 1.0]:
		# (start on the head, handle, handle, port on the deck, radius)
		for run: Array in [
				[Vector3(0.9, 3.0, -1.35), Vector3(2.9, 4.3, -1.9), Vector3(3.4, 2.0, -1.9), Vector3(2.95, 0.0, -1.45), 0.19],
				[Vector3(1.4, 2.1, -1.05), Vector3(3.2, 2.9, -0.8), Vector3(3.8, 1.3, -0.5), Vector3(3.35, 0.0, -0.45), 0.155],
				[Vector3(1.25, 1.1, -0.95), Vector3(2.5, 1.5, -1.2), Vector3(2.4, 0.6, -2.0), Vector3(2.0, 0.0, -1.95), 0.13],
				[Vector3(0.5, 0.55, -1.0), Vector3(1.2, 0.8, -1.9), Vector3(1.3, 0.4, -2.0), Vector3(0.85, 0.0, -1.7), 0.11]]:
			var flip := Vector3(side, 1, 1)
			var port: Vector3 = run[3] * flip + Vector3(0, ChorusSocket.DECK, 0)
			var curve := PackedVector3Array([head + run[0] * flip, head + run[1] * flip,
				run[2] * flip + Vector3(0, 0.2, 0), port + Vector3(0, 0.12, 0)])
			ChorusCables.lay(b, boss.body, boss.rubber_material, p.metal if run[4] > 0.14 else p.accent, curve, run[4], 12)
			_port(b, boss, port, run[4])
		b.build(boss.body)
		# Up into the grille.
		for run: Array in [[Vector3(0.6, 3.55, -0.9), Vector3(1.9, 5.3, ChorusModel.GRILLE), 0.1],
				[Vector3(0.25, 3.75, -0.7), Vector3(0.55, 5.55, ChorusModel.GRILLE), 0.08]]:
			var from: Vector3 = head + run[0] * Vector3(side, 1, 1)
			var to: Vector3 = run[1] * Vector3(side, 1, 1)
			ChorusCables.lay(b, boss.body, boss.rubber_material, p.metal, PackedVector3Array([from,
				from + Vector3(side * 0.3, 1.0, -0.5), to + Vector3(0, -0.2, 0.9), to]), run[2], 9)
			b.cylinder(p.metal, run[2] * 1.7, 0.18, Transform3D(Basis(Vector3.RIGHT, PI / 2.0), to), 10)
			b.build(boss.body)
	# The hose torn from the respirator, lying out across the deck.
	var mouth := head + Vector3(0.064, 0.012, 0.085) * ChorusHead.K
	var end := Vector3(3.05, ChorusSocket.DECK + 0.14, 1.85)
	ChorusCables.lay(b, boss.body, p.trim, boss.rubber_material, PackedVector3Array([mouth, mouth + Vector3(0.9, -0.1, 1.1),
		end + Vector3(-0.3, 0.6, 0.7), end]), 0.14, 14)
	_port(b, boss, Vector3(end.x, ChorusSocket.DECK, end.z), 0.14)
	b.build(boss.body)


static func _port(b: MeshBuilder, boss: ChorusVisual, at: Vector3, radius: float) -> void:
	var p := boss.palette
	b.cylinder(p.frame, radius * 1.9, 0.12, MeshBuilder.place(at.x, at.y + 0.04, at.z), 14)
	b.cylinder(p.metal, radius * 1.4, 0.2, MeshBuilder.place(at.x, at.y + 0.08, at.z), 14)
	for index in 6:
		var turn := TAU * index / 6.0
		b.cylinder(p.metal, 0.035, 0.06, MeshBuilder.place(at.x + cos(turn) * radius * 1.65, at.y + 0.12,
			at.z + sin(turn) * radius * 1.65), 6)
