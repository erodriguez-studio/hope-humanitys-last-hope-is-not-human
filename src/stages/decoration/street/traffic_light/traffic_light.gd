class_name TrafficLight
## A leaning signal with hooded lenses; one still lit or blinking amber.

const POLE := Color(0.13, 0.16, 0.27)
const CASE := Color(0.07, 0.085, 0.14)
const RIM := Color(0.42, 0.3, 0.07)
const LENSES: Array[Color] = [Color(1.0, 0.16, 0.2), Color(1.0, 0.66, 0.2), Color(0.55, 0.95, 0.68)]


static func build(root: Node3D, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(0.8, 0.8), Vector3.ZERO)
	var lean := Node3D.new()
	lean.rotation.z = random.randf_range(-0.1, 0.1)
	root.add_child(lean)
	var signal_post := Sculpt.new()
	signal_post.cylinder(CASE, 0.17, 0.16, Vector3(0, 0.08, 0))
	signal_post.cylinder(POLE, 0.075, height - 0.5, Vector3(0, (height - 0.5) / 2.0, 0), Vector3.ZERO, 9)
	signal_post.box(CASE, Vector3(0.22, 0.32, 0.16), Vector3(0, 1.15, 0.05))
	var middle := height
	signal_post.box(RIM, Vector3(0.52, 1.14, 0.05), Vector3(0, middle, -0.02))
	signal_post.box(CASE, Vector3(0.45, 1.07, 0.06), Vector3(0, middle, 0.0))
	signal_post.box(CASE.lightened(0.08), Vector3(0.34, 0.98, 0.22), Vector3(0, middle, 0.08))
	var lit := random.randi_range(0, 2)
	var blinking := lit == 1
	for index in 3:
		var y := middle + 0.31 - index * 0.31
		signal_post.disc(CASE.darkened(0.4), 0.125, 0.03, Vector3(0, y, 0.2))
		var lens := PackedVector2Array()
		for step in 10:
			lens.append(Vector2.from_angle(step * TAU / 10.0) * 0.095)
		if index == lit and not blinking:
			signal_post.glow(LENSES[index], Vector3(0.15, 0.15, 0.02), Vector3(0, y, 0.22))
		else:
			signal_post.slab(LENSES[index].darkened(0.82), lens, 0.02, Vector3(0, y, 0.22), Vector3.ZERO, 0.004)
		var hood := PackedVector3Array()
		for step in 7:
			var angle := PI * step / 6.0
			hood.append(Vector3(cos(angle) * 0.14, y + sin(angle) * 0.14, 0.27))
		signal_post.path(CASE, hood, 0.024, 4)
	signal_post.commit(lean, root.position.y)
	if blinking:
		var lamp := WarningLamp.new()
		lamp.position = Vector3(0, middle, 0.2)
		lamp.phase = random.randf()
		lean.add_child(lamp)
