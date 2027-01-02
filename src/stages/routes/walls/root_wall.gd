class_name RootWall
## A greenhouse the growth brought down: cracked panels, broken frames and roots thick as pipes.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var top := height - 0.14
	var bays := Blockade.bays(width, 2.7)
	for index in bays.size():
		var bay := bays[index]
		var mid := bay.x + bay.y / 2.0
		var panel := zone.base.lightened(r.randf_range(-0.08, 0.1))
		if index % 3 == 1 or bays.size() == 1:
			_window(kit, mid, bay.y, top)
		else:
			for half in 2:
				MetalParts.panel(kit, panel.darkened(half * 0.08), Vector2(bay.y - 0.1, top / 2.0 - 0.1), Vector3(mid, top * (0.25 + half * 0.5), front - 0.24))
		var at := Vector3(bay.x + bay.y * r.randf_range(0.2, 0.8), top, front - 0.17)
		var crack := at
		for step in 5:
			var next := crack + Vector3(r.randf_range(-0.3, 0.3), -top / 6.0, 0)
			next.x = clampf(next.x, bay.x + 0.1, bay.x + bay.y - 0.1)
			kit.fine.rod(DressKit.DARK, Vector3(crack.x, crack.y, front - 0.2), Vector3(next.x, next.y, front - 0.2), 0.016, 3)
			crack = next
	# The roots, in from above and down into the floor, forking as they go.
	var bark := Color(0.24, 0.18, 0.11)
	var x := r.randf_range(0.3, 1.2)
	while x < width - 0.3:
		var lean := r.randf_range(-1.2, 1.2)
		var points := [Vector3(x, top, front - 0.2), Vector3(clampf(x + lean * 0.3, 0.2, width - 0.2), top * 0.66, front - 0.13),
			Vector3(clampf(x + lean * 0.9, 0.2, width - 0.2), top * 0.36, front - 0.16), Vector3(clampf(x + lean, 0.2, width - 0.2), 0.05, front - 0.12)]
		kit.hose(bark.darkened(r.randf_range(0.0, 0.25)), points, r.randf_range(0.11, 0.17), 5)
		var fork: Vector3 = points[1]
		var way := -signf(lean) if lean != 0.0 else 1.0
		kit.hose(bark.lightened(0.05), [fork, Vector3(clampf(fork.x + way * 0.6, 0.2, width - 0.2), top * 0.48, front - 0.1),
				Vector3(clampf(fork.x + way * 1.1, 0.2, width - 0.2), top * r.randf_range(0.1, 0.32), front - 0.12)], 0.07, 5)
		if r.randf() < 0.75:
			LeafParts.clump(kit, Vector3(fork.x, clampf(fork.y, 0.6, top - 0.5), front - 0.14), r.randf_range(0.36, 0.52), 14)
		x += minf(r.randf_range(1.9, 3.1), width * 0.36)
	x = 0.25
	while x < width - 0.2:
		kit.vine(Vector3(x, top, front - 0.03), r.randf_range(0.5, top * 0.85), 0.032)
		x += r.randf_range(0.5, 1.3)
	x = 0.6
	while x < width - 0.5:
		for blade in 4:
			LeafParts.frond(kit, Vector3(x, 0.06, front - 0.08), r.randf_range(0.4, 0.75), lerpf(0.45, PI - 0.45, (blade + r.randf()) / 4.0), LeafParts.GREENS[r.randi() % 3])
		x += r.randf_range(1.6, 3.0)
	if bays.size() == 1:
		for part: float in [0.2, 0.55, 0.86]:
			LeafParts.clump(kit, Vector3(r.randf_range(0.5, width - 0.5), top * part, front - 0.14), r.randf_range(0.34, 0.5), 14)
	for index in maxi(2, int(width / 3.2)):
		var at := Vector3(1.4 + index * 3.2 + r.randf_range(-0.6, 0.6), r.randf_range(0.6, top - 0.5), front - 0.02)
		at.x = clampf(at.x, 0.3, width - 0.3)
		kit.ball(LabProps.FLUID.darkened(0.2), 0.085, at)
		kit.fine.glow(LabProps.FLUID, Vector3(0.05, 0.05, 0.012), at + Vector3(0, 0.01, 0.088), Vector3(0, 0, PI / 4.0), 1.3)


static func _window(kit: DressKit, mid: float, wide: float, top: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var frame := zone.trim.lightened(0.22)
	kit.fine.box(LabProps.FLUID.darkened(0.84), Vector3(wide - 0.16, top - 0.2, 0.02), Vector3(mid, top / 2.0, front - 0.27))
	for column in 4:
		var x := mid - (wide - 0.16) / 2.0 + column * (wide - 0.16) / 3.0
		kit.box(frame, Vector3(0.09, top - 0.14, 0.08), Vector3(x, top / 2.0, front - 0.23), Vector3.ZERO, 0.012)
	for row in 4:
		kit.box(frame, Vector3(wide - 0.08, 0.09, 0.08), Vector3(mid, 0.1 + row * (top - 0.2) / 3.0, front - 0.23), Vector3.ZERO, 0.012)
	for pane in 7:
		var corner := Vector2(mid - (wide - 0.3) / 2.0 + r.randi_range(0, 2) * (wide - 0.16) / 3.0, 0.16 + r.randi_range(0, 2) * (top - 0.2) / 3.0)
		kit.fine.slab(Color(0.5, 0.66, 0.66), PackedVector2Array([corner, corner + Vector2(r.randf_range(0.2, wide / 3.6), 0), corner + Vector2(0, r.randf_range(0.2, top / 4.0))]), 0.008, Vector3(0, 0, front - 0.24))
