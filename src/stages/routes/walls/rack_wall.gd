class_name RackWall
## Server cabinets shoved together across the way, the tray of cables still on top of them.


static func build(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	var r := kit.random
	var front := Blockade.FRONT
	var high := height - 0.44
	for bay in Blockade.bays(width, 1.15):
		kit.rack(Vector3(bay.x + bay.y / 2.0, 0.0, front - 0.34), bay.y - 0.05, high)
	var steel := zone.trim.lightened(0.1)
	for y: float in [high + 0.03, height - 0.18]:
		kit.box(steel, Vector3(width, 0.07, 0.2), Vector3(width / 2.0, y, front - 0.12), Vector3.ZERO, 0.012)
	var x := 0.3
	while x < width - 0.2:
		kit.fine.box(steel.darkened(0.25), Vector3(0.06, height - 0.22 - high, 0.08), Vector3(x, (high + height - 0.16) / 2.0, front - 0.1))
		x += 0.66
	for run in 3:
		var y := high + 0.1 + run * 0.055
		var points := [Vector3(0.1, y, front - 0.04 - run * 0.02)]
		var at := 1.8
		while at < width - 0.6:
			points.append(Vector3(at, y + r.randf_range(-0.03, 0.05), front - 0.04 - run * 0.02))
			at += r.randf_range(1.4, 2.4)
		points.append(Vector3(width - 0.1, y, front - 0.04 - run * 0.02))
		kit.hose(ServerParts.LEAD[run], points, 0.028, 4)
	for index in int(width / 2.4):
		var from := 0.8 + index * 2.4 + r.randf_range(-0.4, 0.4)
		kit.hose(ServerParts.LEAD[r.randi() % 3], [Vector3(from, high + 0.12, front - 0.02), Vector3(from + 0.16, high - 0.4, front + 0.02), Vector3(from + 0.5, high - 0.62, front + 0.01), Vector3(from + 0.66, high + 0.08, front - 0.05)], 0.02)
