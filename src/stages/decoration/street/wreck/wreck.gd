class_name Wreck
## An abandoned vehicle, side on: sedan, hatchback, van or pickup, some burnt out or up on bricks.
## Local Y is 0 on the road and +Z faces the camera.

const PAINTS: Array[Color] = [
	Color(0.27, 0.12, 0.12), Color(0.13, 0.2, 0.36), Color(0.22, 0.25, 0.31), Color(0.27, 0.2, 0.09), Color(0.1, 0.22, 0.23),
]
const CHAR := Color(0.075, 0.07, 0.09)
const RUBBER := Color(0.022, 0.025, 0.045)
const STEEL := Color(0.19, 0.22, 0.33)
const GLASS := Color(0.028, 0.05, 0.11)
const GLINT := Color(0.16, 0.24, 0.42)
const BRICK := Color(0.23, 0.11, 0.1)
const BODY_DEPTH := 1.25
const CAB_DEPTH := 1.1
## Front of the glass, a touch proud of the cab.
const PANE_Z := CAB_DEPTH / 2.0 + 0.012


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var kind: String = ["sedan", "hatch", "van", "pickup"][random.randi_range(0, 3)]
	var burnt := random.randf() < 0.25
	var paint: Color = CHAR if burnt else PAINTS[random.randi_range(0, PAINTS.size() - 1)]
	var radius := height * 0.23
	var axle := width * 0.31
	# Which wheel is gone: -1 rear, 1 front, 0 none.
	var missing := 0 if random.randf() < 0.55 else (1 if random.randf() < 0.5 else -1)
	var drop := radius * 0.5 if missing != 0 else 0.0

	ContactShadow.add(root, Vector2(width * 1.2, 2.0), Vector3.ZERO)
	var car := Node3D.new()
	car.rotation.y = random.randf_range(-0.12, 0.12)
	# Tipped about the wheel that is still there.
	car.rotation.z = -missing * atan(drop / (axle * 2.0))
	car.position.y = -drop / 2.0
	root.add_child(car)

	var body := Sculpt.new()
	body.rust = 0.4 if burnt else random.randf_range(0.14, 0.34)
	_lower(body, paint, width, height, radius, axle)
	_cab(body, paint, kind, width, height)
	_glazing(body, kind, width, height, burnt, random)
	body.rust = 0.0
	_trim(body, kind, width, height, random)
	for side: float in [-1.0, 1.0]:
		var at := Vector3(side * axle, radius, 0)
		if int(side) == missing:
			continue
		for face: float in [-1.0, 1.0]:
			_wheel(body, at + Vector3(0, 0, face * 0.57), radius, burnt)
	body.commit(car, root.position.y)

	if missing != 0:
		var stack := Sculpt.new()
		var y := 0.0
		for course in 3:
			var brick := Vector3(0.42 - course * 0.04, 0.085, 0.3)
			stack.box(BRICK.darkened(random.randf() * 0.3), brick, Vector3(missing * axle * 0.9, y + 0.045, 0.45), Vector3(0, random.randf_range(-0.25, 0.25), 0))
			y += 0.09
		stack.commit(root, root.position.y)


## Bumpers to beltline, with the wheel arches cut out of it.
static func _lower(body: Sculpt, paint: Color, width: float, height: float, radius: float, axle: float) -> void:
	var sill := height * 0.2
	var belt := height * 0.62
	var points := PackedVector2Array([
		Vector2(-0.5 * width, sill + 0.06), Vector2(-0.5 * width, belt * 0.9), Vector2(-0.47 * width, belt),
		Vector2(0.24 * width, belt), Vector2(0.45 * width, belt * 0.9), Vector2(0.495 * width, belt * 0.74),
		Vector2(0.5 * width, sill + 0.08), Vector2(0.47 * width, sill),
	])
	var reach := radius * 1.2
	var from := asin(clampf((sill - radius) / reach, -1.0, 1.0))
	for side: float in [1.0, -1.0]:
		for step in 9:
			var angle := from + (PI - from * 2.0) * step / 8.0
			points.append(Vector2(side * axle + cos(angle) * reach, radius + sin(angle) * reach))
	points.append(Vector2(-0.47 * width, sill))
	body.slab(paint, points, BODY_DEPTH, Vector3.ZERO, Vector3.ZERO, 0.035)
	# Wheel arch lips.
	for side: float in [-1.0, 1.0]:
		var lip := PackedVector3Array()
		for step in 9:
			var angle := from + (PI - from * 2.0) * step / 8.0
			lip.append(Vector3(side * axle + cos(angle) * reach, radius + sin(angle) * reach, BODY_DEPTH / 2.0))
		body.path(paint.lightened(0.12), lip, 0.028)


static func _cab(body: Sculpt, paint: Color, kind: String, width: float, height: float) -> void:
	var belt := height * 0.62 - 0.02
	var outline: Array
	match kind:
		"sedan": outline = [-0.36, belt, -0.26, height * 0.96, -0.2, height, 0.07, height, 0.12, height * 0.96, 0.25, belt]
		"hatch": outline = [-0.48, belt, -0.45, height * 0.95, -0.39, height, 0.07, height, 0.12, height * 0.96, 0.25, belt]
		"van": outline = [-0.5, belt, -0.5, height * 1.2, -0.46, height * 1.26, 0.12, height * 1.26, 0.19, height * 1.2, 0.34, belt]
		_: outline = [-0.1, belt, -0.07, height * 1.02, -0.02, height * 1.06, 0.17, height * 1.06, 0.29, belt]
	var points := PackedVector2Array()
	for index in range(0, outline.size(), 2):
		points.append(Vector2(outline[index] * width, outline[index + 1]))
	body.slab(paint.darkened(0.12), points, CAB_DEPTH, Vector3.ZERO, Vector3.ZERO, 0.05)
	if kind == "pickup":
		# Bed walls and what was left in it.
		body.box(paint, Vector3(width * 0.4, height * 0.16, 0.08), Vector3(-width * 0.29, height * 0.68, BODY_DEPTH / 2.0 - 0.05))
		body.box(paint.lightened(0.1), Vector3(width * 0.41, 0.045, 0.1), Vector3(-width * 0.29, height * 0.77, BODY_DEPTH / 2.0 - 0.05))
		body.box(Color(0.22, 0.16, 0.1), Vector3(0.5, 0.34, 0.6), Vector3(-width * 0.33, height * 0.74, -0.1), Vector3(0, 0.3, 0.08))


static func _glazing(body: Sculpt, kind: String, width: float, height: float, burnt: bool, random: RandomNumberGenerator) -> void:
	var low := height * 0.66
	var panes: Array
	match kind:
		"sedan": panes = [[-0.29, -0.22, -0.09, -0.09], [-0.055, -0.055, 0.075, 0.19]]
		"hatch": panes = [[-0.43, -0.4, -0.09, -0.09], [-0.055, -0.055, 0.075, 0.19]]
		"van": panes = [[0.06, 0.06, 0.15, 0.27]]
		_: panes = [[-0.055, -0.035, 0.14, 0.23]]
	var top := height * (1.14 if kind == "van" else (0.96 if kind == "pickup" else 0.9))
	for pane: Array in panes:
		var points := PackedVector2Array([
			Vector2(pane[0] * width, low), Vector2(pane[1] * width, top), Vector2(pane[2] * width, top), Vector2(pane[3] * width, low)])
		body.slab(STEEL.darkened(0.4), _grow(points, 0.035), 0.012, Vector3(0, 0, PANE_Z - 0.008), Vector3.ZERO, 0.004)
		body.slab(RUBBER if burnt else GLASS, points, 0.014, Vector3(0, 0, PANE_Z), Vector3.ZERO, 0.004)
		var middle := (points[0] + points[1] + points[2] + points[3]) / 4.0
		if not burnt and random.randf() < 0.5:
			# A star of broken glass.
			for ray in 6:
				var angle := ray * TAU / 6.0 + random.randf()
				var end := middle + Vector2.from_angle(angle) * random.randf_range(0.08, 0.2)
				body.rod(GLINT, Vector3(middle.x, middle.y, PANE_Z + 0.014), Vector3(end.x, end.y, PANE_Z + 0.014), 0.006, 3)
		elif not burnt:
			body.rod(GLINT, Vector3(middle.x - 0.12, low + 0.04, PANE_Z + 0.012), Vector3(middle.x + 0.02, top - 0.04, PANE_Z + 0.012), 0.012, 3)
	if kind == "van":
		# The livery of a courier that no longer delivers.
		body.box(Color(0.4, 0.42, 0.5), Vector3(width * 0.45, height * 0.13, 0.014), Vector3(-width * 0.24, height * 0.83, PANE_Z))
		body.box(Color(0.5, 0.33, 0.06), Vector3(width * 0.45, 0.05, 0.016), Vector3(-width * 0.24, height * 0.72, PANE_Z))


static func _trim(body: Sculpt, kind: String, width: float, height: float, random: RandomNumberGenerator) -> void:
	var front := BODY_DEPTH / 2.0 + 0.008
	var belt := height * 0.6
	for x: float in [-0.21, 0.015, 0.2]:
		body.box(RUBBER, Vector3(0.014, height * 0.36, 0.012), Vector3(x * width, height * 0.42, front))
	for x: float in [-0.14, 0.09]:
		body.box(STEEL, Vector3(0.14, 0.035, 0.025), Vector3(x * width, height * 0.52, front))
	body.box(RUBBER, Vector3(width * 0.3, 0.045, 0.012), Vector3(0, height * 0.3, front))
	for side: float in [-1.0, 1.0]:
		var sag := random.randf_range(-0.16, 0.16) if random.randf() < 0.3 else 0.0
		body.box(STEEL.darkened(0.35), Vector3(0.2, height * 0.13, BODY_DEPTH + 0.08), Vector3(side * width * 0.485, height * 0.24, 0), Vector3(0, 0, sag))
	body.box(Color(0.5, 0.52, 0.58), Vector3(0.09, 0.1, 0.03), Vector3(width * 0.47, height * 0.45, front))
	body.box(Color(0.32, 0.04, 0.05), Vector3(0.07, 0.13, 0.03), Vector3(-width * 0.475, height * 0.47, front))
	var mirror := 0.25 if kind != "van" else 0.34
	body.rod(RUBBER, Vector3(width * mirror, belt, front), Vector3(width * mirror + 0.09, belt + 0.07, front + 0.14), 0.018)
	body.box(STEEL, Vector3(0.09, 0.11, 0.05), Vector3(width * mirror + 0.11, belt + 0.09, front + 0.15))


static func _wheel(body: Sculpt, at: Vector3, radius: float, bare: bool) -> void:
	var face := signf(at.z)
	if bare:
		# Burnt down to the rim, which now rests lower.
		body.disc(STEEL.darkened(0.45), radius * 0.66, 0.2, at + Vector3(0, -radius * 0.34, 0))
		body.disc(RUBBER, radius * 0.3, 0.22, at + Vector3(0, -radius * 0.34, 0))
		return
	body.disc(RUBBER, radius, 0.22, at)
	body.disc(RUBBER.lightened(0.07), radius * 0.78, 0.04, at + Vector3(0, 0, face * 0.11))
	body.disc(STEEL, radius * 0.56, 0.04, at + Vector3(0, 0, face * 0.125))
	for spoke in 5:
		var angle := spoke * TAU / 5.0 + at.x
		var out := Vector3(cos(angle), sin(angle), 0) * radius * 0.48
		body.rod(RUBBER, at + Vector3(0, 0, face * 0.15), at + out + Vector3(0, 0, face * 0.15), 0.022, 4)
	body.disc(STEEL.lightened(0.2), radius * 0.16, 0.05, at + Vector3(0, 0, face * 0.15), 8)


## The outline pushed `by` out from its middle.
static func _grow(points: PackedVector2Array, by: float) -> PackedVector2Array:
	var middle := Vector2.ZERO
	for point in points:
		middle += point / points.size()
	var result := PackedVector2Array()
	for point in points:
		result.append(point + (point - middle).normalized() * by)
	return result
