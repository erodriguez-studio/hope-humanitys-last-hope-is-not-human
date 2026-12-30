class_name Ruin
## A collapsed tower: the lower storeys still stand, above them broken floors held by columns and what
## is left of the walls. Local Y is 0 at its base.


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.9)
	var half := width / 2.0
	var base := height * 0.34
	Building.shell(piece, width, base, Vector2.ZERO, random)
	var floors := maxi(1, int((height - base) / Building.STOREY))
	var top := base + floors * Building.STOREY
	# Columns, the outer ones broken off higher than the floors.
	for index in 3:
		var x: float = [-half + 0.14, -width * 0.1, width * 0.22][index]
		var tall := floors * Building.STOREY + random.randf_range(-0.1, 0.55) - index * 0.35
		piece.box(Building.TRIM, Vector3(0.2, tall, 0.34), Vector3(x, base + tall / 2.0, 0.35))
		for bar in 3:
			var from := Vector3(x + (bar - 1) * 0.06, base + tall, 0.35)
			piece.path(Building.METAL, PackedVector3Array([from, from + Vector3((bar - 1) * 0.1 + random.randf_range(-0.08, 0.08), random.randf_range(0.12, 0.3), 0)]), 0.012, 4)
	for level in floors:
		var y := base + level * Building.STOREY
		# The walls that remain tie each floor to the one above: fewer the higher it gets.
		var reach := width * (0.78 - 0.45 * level / float(floors)) + random.randf_range(-0.2, 0.2)
		_wall(piece, -half, -half + reach, y + 0.1, Building.STOREY - 0.1, random)
		var end := random.randf_range(0.12, 0.55) * width - level * 0.12
		var slab := PackedVector2Array([Vector2(-half - 0.05, 0), Vector2(-half - 0.05, 0.15), Vector2(end, 0.15),
			Vector2(end + 0.18, 0.09), Vector2(end - 0.02, 0.05), Vector2(end + 0.1, -0.02), Vector2(end - 0.22, 0)])
		piece.slab(Building.TRIM, slab, 1.3, Vector3(0, y + Building.STOREY - 0.08, 0), Vector3.ZERO, 0.015)
		var tip := Vector3(end + 0.05, y + Building.STOREY - 0.05, 0.55)
		piece.path(Building.METAL, PackedVector3Array([tip, tip + Vector3(0.24, -0.04, 0), tip + Vector3(0.3, -0.3, 0.02)]), 0.014, 4)
		var long := random.randf_range(0.35, 0.95)
		piece.path(Building.RECESS, PackedVector3Array([tip + Vector3(-0.3, 0, 0.1), tip + Vector3(-0.16, -long * 0.6, 0.18), tip + Vector3(-0.2, -long, 0.2)]), 0.011, 4)
		for chunk in 2:
			var size := random.randf_range(0.14, 0.3)
			piece.rock(Building.WALL, Vector3(size * 1.4, size * 0.8, size), Vector3(random.randf_range(-half + 0.3, end - 0.2), y + Building.STOREY + 0.05, 0.3), random)
	# One floor fallen, propped against the one below.
	if floors > 1:
		var from := Vector3(width * 0.1, top - 0.05, 0.2)
		var to := Vector3(half - 0.05, base + 0.2, 0.2)
		var run := to - from
		piece.box(Building.TRIM, Vector3(run.length(), 0.14, 1.0), (from + to) / 2.0, Vector3(0, 0, atan2(run.y, run.x)))
	piece.commit(root, root.position.y)


## A remaining panel of wall with its window holes.
static func _wall(piece: Sculpt, from: float, to: float, low: float, tall: float, random: RandomNumberGenerator) -> void:
	var z := -0.35
	piece.box(Building.WALL, Vector3(to - from, tall * 0.28, 0.16), Vector3((from + to) / 2.0, low + tall * 0.14, z))
	piece.box(Building.WALL, Vector3(to - from, tall * 0.22, 0.16), Vector3((from + to) / 2.0, low + tall * 0.89, z))
	var x := from + 0.12
	while x < to:
		piece.box(Building.WALL, Vector3(0.22, tall, 0.18), Vector3(x, low + tall / 2.0, z))
		x += random.randf_range(0.55, 0.75)
	# Its broken end.
	var ragged := PackedVector2Array([Vector2(0, 0), Vector2(0, tall), Vector2(0.12, tall * 0.8), Vector2(0.08, tall * 0.62),
		Vector2(0.3, tall * 0.4), Vector2(0.22, tall * 0.2), Vector2(0.42, 0)])
	piece.slab(Building.WALL, ragged, 0.16, Vector3(to - 0.02, low, z), Vector3.ZERO, 0.01)
