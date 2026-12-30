class_name MetroWall
## What the far wall of the metro station holds: name boards, posters, service doors, lamps and
## vents. Everything is fixed to the wall or, for a door, stands on the far platform.

const NAME := "CENTRAL LINE"
const FACE := BackWall.Z + 0.05
## Where the lamps throw their light, on the far platform across the track.
const POOL_Z := BackWall.Z + 0.55

const FRAME := Color(0.17, 0.2, 0.32)
const PANEL := Color(0.035, 0.05, 0.11)
const STEEL := Color(0.14, 0.17, 0.29)
const DARK := Color(0.015, 0.02, 0.045)
const LINE := Color(0.5, 0.33, 0.04)
const EXIT_GREEN := Color(0.4, 0.95, 0.62)
const LAMP := Color(0.72, 0.86, 1.0)
const PRINT := Color(0.82, 0.86, 0.95)
const POSTERS: Array[String] = ["metro_01", "metro_02"]


## Laid out in the bays between the wall's ribs, one kind per bay in turn.
static func details(parent: Node3D, wall: WallDefinition) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = hash(wall.from_x)
	# The first bay is clear of the open end of the wall.
	var x := ceilf((wall.from_x + 2.0) / 6.0) * 6.0
	var bay := 0
	while x + 3.0 < wall.to_x:
		var root := Node3D.new()
		root.position = Vector3(x, wall.floor_y, 0)
		parent.add_child(root)
		var piece := Sculpt.new(0.6)
		piece.rust = 0.05
		# Doors fall on bays with floor under them; boards and posters may hang over a pit.
		match bay % 3:
			0:
				_door(root, piece)
			1:
				_board(root, piece)
			2:
				_posters(root, piece, random)
		_lamp(root, piece, random.randf() < 0.65)
		_vent(piece, 2.1)
		piece.commit(root, wall.floor_y)
		x += 6.0
		bay += 1


static func _board(root: Node3D, piece: Sculpt) -> void:
	var at := Vector3(0, 3.3, FACE + 0.06)
	piece.box(FRAME, Vector3(3.5, 0.8, 0.08), at)
	piece.box(PANEL, Vector3(3.32, 0.62, 0.1), at)
	piece.box(LINE, Vector3(3.32, 0.07, 0.11), at + Vector3(0, -0.26, 0))
	for edge: float in [-1.6, 1.6]:
		piece.disc(FRAME.lightened(0.3), 0.03, 0.04, at + Vector3(edge, 0.34, 0.05), 6)
	_label(root, NAME, at + Vector3(0, 0.03, 0.062), 96, 0.004)


## Two frames of notices, one torn.
static func _posters(root: Node3D, piece: Sculpt, random: RandomNumberGenerator) -> void:
	for index in 2:
		var poster: PosterDefinition = ConfigService.stage_00_posters[POSTERS[index]]
		var at := Vector3(-0.85 + index * 1.7, 2.3, FACE + 0.04)
		piece.box(FRAME, Vector3(1.36, 1.8, 0.06), at)
		piece.box(PANEL, Vector3(1.2, 1.64, 0.07), at)
		var paper := PackedVector2Array([Vector2(-0.56, -0.78), Vector2(-0.56, 0.78), Vector2(0.56, 0.78), Vector2(0.56, -0.5)])
		if index == 0:
			paper.append_array([Vector2(0.3, -0.56), Vector2(0.22, -0.78)])
		else:
			paper.append(Vector2(0.56, -0.78))
		piece.slab(poster.paper, paper, 0.01, at + Vector3(0, 0, 0.04), Vector3.ZERO, 0.002)
		# An android's head, struck through.
		piece.box(poster.paper.lightened(0.35), Vector3(0.42, 0.36, 0.012), at + Vector3(0, -0.14, 0.046), Vector3.ZERO, 0.004)
		for eye: float in [-0.09, 0.09]:
			piece.box(DARK, Vector3(0.09, 0.05, 0.012), at + Vector3(eye, -0.12, 0.052), Vector3.ZERO, 0.002)
		piece.box(Color(0.5, 0.08, 0.07), Vector3(0.62, 0.05, 0.012), at + Vector3(0, -0.14, 0.058), Vector3(0, 0, 0.7), 0.002)
		for scrap in 2:
			var from := Vector3(random.randf_range(-0.45, 0.2), -0.8, 0.06)
			piece.slab(poster.paper.darkened(0.2), PackedVector2Array([Vector2(0, 0), Vector2(random.randf_range(0.12, 0.28), 0.02), Vector2(0.05, -random.randf_range(0.14, 0.34))]), 0.008, at + from, Vector3.ZERO, 0.002)
		_fitted(root, poster.headline, at + Vector3(0, 0.46, 0.055), 1.04, 0.54)
		_fitted(root, poster.line, at + Vector3(0, -0.56, 0.055), 1.0, 0.26)


static func _door(root: Node3D, piece: Sculpt) -> void:
	var at := Vector3(0, 0, FACE)
	piece.box(FRAME, Vector3(1.66, 2.52, 0.1), at + Vector3(0, 1.26, 0.03))
	piece.box(DARK, Vector3(1.4, 2.36, 0.12), at + Vector3(0, 1.18, 0.03))
	for side: float in [-0.345, 0.345]:
		piece.box(STEEL, Vector3(0.66, 2.3, 0.06), at + Vector3(side, 1.16, 0.11))
		piece.box(DARK, Vector3(0.3, 0.34, 0.02), at + Vector3(side, 1.78, 0.145))
		piece.box(STEEL.lightened(0.2), Vector3(0.5, 0.07, 0.05), at + Vector3(side, 1.05, 0.165))
		for slat in 4:
			piece.box(DARK, Vector3(0.44, 0.035, 0.02), at + Vector3(side, 0.34 + slat * 0.1, 0.145))
	piece.box(LINE, Vector3(1.66, 0.12, 0.13), at + Vector3(0, 2.46, 0.03))
	piece.box(DARK, Vector3(0.9, 0.3, 0.1), at + Vector3(0, 2.76, 0.05))
	piece.glow(EXIT_GREEN, Vector3(0.06, 0.06, 0.02), at + Vector3(-0.39, 2.76, 0.11), Vector3.ZERO, 0.9)
	_label(root, "STAFF ONLY", at + Vector3(0.05, 2.76, 0.11), 72, 0.0017)


static func _lamp(root: Node3D, piece: Sculpt, lit: bool) -> void:
	var at := Vector3(0, 4.25, FACE + 0.1)
	piece.box(DARK, Vector3(2.3, 0.24, 0.18), at)
	for edge: float in [-1.08, 1.08]:
		piece.box(STEEL, Vector3(0.14, 0.28, 0.22), at + Vector3(edge, 0, 0))
	if not lit:
		# The tube hangs from one end.
		piece.rod(STEEL.lightened(0.2), at + Vector3(-1.0, -0.12, 0.1), at + Vector3(0.5, -0.75, 0.12), 0.035, 6)
		return
	piece.glow(LAMP, Vector3(2.0, 0.09, 0.04), at + Vector3(0, -0.04, 0.1))
	var light := OmniLight3D.new()
	light.position = at + Vector3(0, -0.5, 0.9)
	light.light_color = LAMP
	light.light_energy = 1.6
	light.omni_range = 5.0
	root.add_child(light)
	LightPool.add(root, Vector2(4.0, 1.3), Vector3(0, 0, POOL_Z), LAMP, ConfigService.stage_00_scenery.pool_strength)


static func _vent(piece: Sculpt, x: float) -> void:
	var at := Vector3(x, 0.5, FACE + 0.03)
	piece.box(FRAME, Vector3(0.94, 0.54, 0.06), at)
	piece.box(DARK, Vector3(0.8, 0.42, 0.07), at)
	for slat in 4:
		piece.box(STEEL, Vector3(0.8, 0.045, 0.09), at + Vector3(0, -0.15 + slat * 0.1, 0))


static func _label(root: Node3D, text: String, at: Vector3, size: int, pixel: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = pixel
	label.outline_size = 0
	label.modulate = PRINT
	label.position = at
	root.add_child(label)


## Notice lettering, a word or two per line, fitted inside `wide` by `tall`.
static func _fitted(root: Node3D, text: String, at: Vector3, wide: float, tall: float) -> void:
	var words := text.split(" ")
	var half := ceili(words.size() / 2.0)
	var lines := [" ".join(words.slice(0, half))]
	if half < words.size():
		lines.append(" ".join(words.slice(half)))
	var longest := 0.0
	for line: String in lines:
		longest = maxf(longest, ThemeDB.fallback_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x)
	_label(root, "\n".join(PackedStringArray(lines)), at, 96, minf(wide / longest, tall / (lines.size() * 96.0 * 1.3)))
