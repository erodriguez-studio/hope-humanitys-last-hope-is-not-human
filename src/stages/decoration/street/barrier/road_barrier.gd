class_name RoadBarrier
## Barriers left where they were dropped: poured concrete ones and light works trestles.

const CONCRETE := Color(0.22, 0.23, 0.33)
const YELLOW := Color(0.66, 0.43, 0.06)
const INK := Color(0.03, 0.035, 0.07)
const WHITE := Color(0.46, 0.48, 0.58)
const RED := Color(0.42, 0.07, 0.08)
const STEEL := Color(0.16, 0.19, 0.3)


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	if random.randf() < 0.55:
		poured(root, width, height, random)
	else:
		trestle(root, width, height, random)


static func poured(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.15, 1.0), Vector3.ZERO)
	var piece := Sculpt.new()
	_concrete(piece, width, height, random)
	piece.commit(root, root.position.y)


static func trestle(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.15, 1.0), Vector3.ZERO)
	var piece := Sculpt.new()
	_trestle(piece, width, height)
	piece.commit(root, root.position.y)
	if random.randf() < 0.6:
		var lamp := WarningLamp.new()
		lamp.position = Vector3(-width * 0.4, height + 0.1, 0)
		lamp.phase = random.randf()
		root.add_child(lamp)


## Two segments of a median barrier, knocked a little out of line.
static func _concrete(piece: Sculpt, width: float, height: float, random: RandomNumberGenerator) -> void:
	var half := width / 2.0
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * (half / 2.0 + 0.02), 0, random.randf_range(-0.08, 0.08))
		var turn := Vector3(0, random.randf_range(-0.14, 0.14), 0)
		var basis := Basis.from_euler(turn)
		var base := PackedVector2Array([
			Vector2(-half / 2.0, 0), Vector2(-half / 2.0, height * 0.26), Vector2(half / 2.0, height * 0.26), Vector2(half / 2.0, 0),
			Vector2(half * 0.3, 0), Vector2(half * 0.27, height * 0.09), Vector2(half * 0.1, height * 0.09), Vector2(half * 0.07, 0),
			Vector2(-half * 0.07, 0), Vector2(-half * 0.1, height * 0.09), Vector2(-half * 0.27, height * 0.09), Vector2(-half * 0.3, 0)])
		piece.slab(CONCRETE.darkened(0.1), base, 0.58, at, turn, 0.04)
		var top := PackedVector2Array([Vector2(-half / 2.0, height * 0.24), Vector2(-half / 2.0 + 0.02, height * 0.92),
			Vector2(-half / 2.0 + 0.08, height * 0.98), Vector2(half / 2.0 - 0.08, height * 0.98),
			Vector2(half / 2.0 - 0.02, height * 0.92), Vector2(half / 2.0, height * 0.24)])
		# A bite out of one corner of one segment.
		if side > 0.0:
			top = PackedVector2Array([Vector2(-half / 2.0, height * 0.24), Vector2(-half / 2.0 + 0.02, height * 0.92),
				Vector2(-half / 2.0 + 0.08, height * 0.98), Vector2(half * 0.18, height * 0.98), Vector2(half * 0.24, height * 0.8),
				Vector2(half * 0.34, height * 0.74), Vector2(half / 2.0 - 0.02, height * 0.58), Vector2(half / 2.0, height * 0.24)])
		piece.slab(CONCRETE, top, 0.34, at, turn, 0.045)
		var stripes := int((half - 0.2) / 0.26)
		for index in stripes:
			var x := -half / 2.0 + 0.1 + index * 0.26
			if side > 0.0 and x > half * 0.05:
				break
			var mark := PackedVector2Array([Vector2(x, height * 0.5), Vector2(x + 0.09, height * 0.78), Vector2(x + 0.22, height * 0.78), Vector2(x + 0.13, height * 0.5)])
			piece.slab(YELLOW if index % 2 == 0 else INK, mark, 0.012, at + basis * Vector3(0, 0, 0.172), turn, 0.003)
	piece.path(Color(0.3, 0.14, 0.09), PackedVector3Array([Vector3(half * 0.74, height * 0.62, 0), Vector3(half * 0.86, height * 0.82, 0.04), Vector3(half * 1.02, height * 0.84, 0.06)]), 0.014)


static func _trestle(piece: Sculpt, width: float, height: float) -> void:
	for side: float in [-0.4, 0.4]:
		var x := side * width
		for lean: float in [-1.0, 1.0]:
			piece.rod(STEEL, Vector3(x, 0.04, lean * 0.3), Vector3(x, height * 0.96, 0), 0.032)
		piece.box(INK, Vector3(0.2, 0.06, 0.72), Vector3(x, 0.03, 0))
	for level: float in [0.52, 0.85]:
		var y := height * level
		var half := height * 0.11
		piece.box(WHITE, Vector3(width, half * 2.0, 0.06), Vector3(0, y, 0.09))
		var x := -width / 2.0 + 0.08
		while x < width / 2.0 - 0.26:
			var mark := PackedVector2Array([Vector2(x, y - half * 0.85), Vector2(x + 0.12, y + half * 0.85), Vector2(x + 0.24, y + half * 0.85), Vector2(x + 0.12, y - half * 0.85)])
			piece.slab(RED, mark, 0.012, Vector3(0, 0, 0.126), Vector3.ZERO, 0.003)
			x += 0.34
