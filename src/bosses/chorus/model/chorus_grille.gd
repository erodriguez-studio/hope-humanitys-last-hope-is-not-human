class_name ChorusGrille
## The grille behind the head: an arch of bars on a heavy plinth, with corrupted light bleeding through.

const HALF := 3.15
const SPRING := 3.6
const TOP := 5.75
## Top of the plinth.
const FOOT := 0.75


static func height_at(x: float) -> float:
	return SPRING + sqrt(maxf(1.0 - pow(x / HALF, 2.0), 0.0)) * (TOP - SPRING)


static func half_at(y: float) -> float:
	if y <= SPRING:
		return HALF
	return HALF * sqrt(maxf(1.0 - pow((y - SPRING) / (TOP - SPRING), 2.0), 0.0))


static func build(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var z := ChorusModel.GRILLE
	_plinth(b, boss)
	# The frame: two posts and an arch, in segments.
	for side: float in [-1.0, 1.0]:
		for step in 3:
			var low := FOOT + step * (SPRING - FOOT) / 3.0
			var high := low + (SPRING - FOOT) / 3.0
			b.rod(p.frame, Vector3(side * HALF, low, z), Vector3(side * HALF, high, z), 0.2, 6)
			b.cylinder(p.metal, 0.25, 0.11, MeshBuilder.place(side * HALF, high, z), 8)
			b.build(boss.body)
		MechaParts.front(b, p.frame, [2.8, 3.7, 3.5, 4.9, 3.0, 4.5, 2.8, 4.7], 0.16, MeshBuilder.place(0, 0, z), side, 0.04)
		b.build(boss.body)
	for index in 10:
		var from := _on_arch(PI * index / 10.0)
		var to := _on_arch(PI * (index + 1) / 10.0)
		b.rod(p.frame, from, to, 0.2, 6)
		if index < 9:
			b.ball(p.metal, 0.22, Transform3D(Basis.IDENTITY, to))
		b.build(boss.body)
	# The bars.
	for index in 9:
		var x := (index - 4) * 0.62
		var top := height_at(x)
		var middle := (FOOT + top) / 2.0
		for ends: Vector2 in [Vector2(FOOT, middle), Vector2(middle, top)]:
			b.rod(p.trim, Vector3(x, ends.x, z), Vector3(x, ends.y, z), 0.06, 6)
			b.build(boss.body)
	for index in 8:
		var y := 1.15 + index * 0.57
		var half := half_at(y)
		for side: float in [-1.0, 1.0]:
			b.rod(p.trim, Vector3(0, y, z + 0.03), Vector3(side * half, y, z + 0.03), 0.048, 6)
			for stud: int in [1, 3]:
				if stud * 0.62 < half - 0.2:
					b.box(p.metal, Vector3(0.14, 0.14, 0.12), MeshBuilder.place(side * stud * 0.62, y, z + 0.05), 0.03)
			b.build(boss.body)
	var mist := boss.joint(boss.body, Vector3(0, 2.6, z - 0.35))
	var haze := CelMaterials.beam(boss.tone("energy"), 0.01)
	haze.set_shader_parameter("energy", 0.22)
	Shapes.sphere(mist, 2.7, Vector3.ZERO, haze).scale = Vector3(1.0, 1.0, 0.2)
	boss.j["mist"] = mist


static func _on_arch(angle: float) -> Vector3:
	return Vector3(cos(angle) * HALF, SPRING + sin(angle) * (TOP - SPRING), ChorusModel.GRILLE)


static func _plinth(b: MeshBuilder, boss: ChorusVisual) -> void:
	var p := boss.palette
	var z := ChorusModel.GRILLE + 0.1
	for index in 3:
		var x := (index - 1) * 2.35
		b.box(p.frame, Vector3(2.3, FOOT, 0.9), MeshBuilder.place(x, FOOT / 2.0, z), 0.1)
		b.box(p.metal, Vector3(2.32, 0.08, 0.94), MeshBuilder.place(x, FOOT - 0.1, z), 0.02)
		EnemyParts.vent(b, p, MeshBuilder.place(x, 0.34, z + 0.46), Vector2(1.2, 0.32), 4)
		b.build(boss.body)
