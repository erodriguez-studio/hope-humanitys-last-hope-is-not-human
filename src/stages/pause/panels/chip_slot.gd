class_name PauseChipSlot
extends Button
## One Upgrade Chip, gray while locked; unlocked, energy of its color runs round it. Focusing it tells what it does.

const ICON_SIZE := Vector2(52, 52)
## The energy round an unlocked chip: how far from its center, its cut corners and how many points draw it.
const AURA_HALF := 32.0
const AURA_CUT := 11.0
const AURA_POINTS := 96

var chip: ChipDefinition
## An unlocked chip takes its own color and loses the lock.
var unlocked := false
var _icon: Texture2D


func _init(definition: ChipDefinition) -> void:
	chip = definition
	_icon = _grayed(load(chip.icon_path) as Texture2D)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(118, 92)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


## The energy never stands still, even with the game paused.
func _process(_delta: float) -> void:
	if unlocked and is_visible_in_tree():
		queue_redraw()


## A locked chip shows its artwork without color.
static func _grayed(texture: Texture2D) -> Texture2D:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.clear_mipmaps()
	image.convert(Image.FORMAT_LA8)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


func _icon_tint() -> Color:
	var tint := chip.color if unlocked else Color("#bdc4cc")
	return tint.lightened(0.25) if has_focus() else tint


func _draw() -> void:
	var font := get_theme_default_font()
	var tint := PauseStyle.WARM if has_focus() else PauseStyle.MUTED
	if has_focus():
		draw_rect(Rect2(10, 8, 24, 3), PauseStyle.ACCENT)
		draw_rect(Rect2(10, 8, 3, 14), PauseStyle.ACCENT)
	draw_string(font, Vector2(0, size.y - 12), chip.name.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, tint)
	var origin := ((size - Vector2(0, 24) - ICON_SIZE) * 0.5).round()
	_draw_socket(origin + ICON_SIZE * 0.5)
	if unlocked:
		_draw_aura(origin + ICON_SIZE * 0.5)
	draw_texture_rect(_icon, Rect2(origin, ICON_SIZE), false, _icon_tint())
	if unlocked:
		return
	# Keep the lock separate so the artwork can also appear on its own.
	var lock := Vector2(size.x - 17, 15)
	draw_arc(lock, 4, PI, TAU, 12, tint, 2.0, true)
	draw_rect(Rect2(lock + Vector2(-7, 0), Vector2(14, 10)), tint)
	draw_circle(lock + Vector2(0, 4), 1.5, PauseStyle.PANEL)


## A glow in the chip's color with a crackling line over it and two sparks going round.
func _draw_aura(center: Vector2) -> void:
	var time := Time.get_ticks_msec() * 0.001
	var pulse := 0.85 + 0.15 * sin(time * 4.0)
	var outline := _aura_outline(center, time, 1.0)
	for glow: Vector2 in [Vector2(11, 0.07), Vector2(7, 0.13), Vector2(4, 0.28)]:
		draw_polyline(outline, Color(chip.color, glow.y * pulse), glow.x, true)
	draw_polyline(outline, Color(chip.color, pulse), 1.6, true)
	draw_polyline(_aura_outline(center, -time * 1.4, 1.6), Color(chip.color.lightened(0.6), 0.55), 1.0, true)
	for spark in 2:
		var at := outline[int(fposmod(time * 0.45 + spark * 0.5, 1.0) * AURA_POINTS)]
		draw_circle(at, 4.0, Color(chip.color, 0.45))
		draw_circle(at, 1.8, chip.color.lightened(0.75))


## The closed octagon round the chip, shaken along its way out by two waves running against each other.
func _aura_outline(center: Vector2, time: float, strength: float) -> PackedVector2Array:
	var inner := AURA_HALF - AURA_CUT
	var corners: Array[Vector2] = [
		Vector2(-inner, -AURA_HALF), Vector2(inner, -AURA_HALF), Vector2(AURA_HALF, -inner), Vector2(AURA_HALF, inner),
		Vector2(inner, AURA_HALF), Vector2(-inner, AURA_HALF), Vector2(-AURA_HALF, inner), Vector2(-AURA_HALF, -inner),
	]
	var path := Curve2D.new()
	for corner in corners + [corners[0]]:
		path.add_point(corner)
	var length := path.get_baked_length()
	var points := PackedVector2Array()
	for i in AURA_POINTS:
		var way := float(i) / AURA_POINTS
		var point := path.sample_baked(way * length)
		var shake := sin(way * TAU * 11.0 + time * 9.0) + sin(way * TAU * 23.0 - time * 13.0)
		points.append(center + point + point.normalized() * shake * strength)
	points.append(points[0])
	return points

## Contacts route each socket to the edges of the board: copper, or the chip's color once it is unlocked.
func _draw_socket(center: Vector2) -> void:
	var metal := chip.color.darkened(0.2) if unlocked else Color("#95613f")
	var span := center.x - 43.0
	for side: float in [-1.0, 1.0]:
		for index in 3:
			var y := (index - 1) * 9.0
			var start := center + Vector2(30 * side, y)
			var elbow := start + Vector2(span * 0.4 * side, 0)
			var pad := center + Vector2((center.x - 13) * side, y * 1.6)
			var trace := PackedVector2Array([start, elbow, elbow + Vector2(absf(y) * 0.6 * side, y * 0.6), pad])
			draw_polyline(trace, metal, 1.5, true)
			draw_circle(pad, 2.6, metal)
			draw_circle(pad, 1.2, PauseStyle.PANEL)
			if unlocked:
				var t := fposmod(Time.get_ticks_msec() * 0.001 + index * 0.33, 1.0)
				var dot := start.lerp(pad, t)
				dot.y = start.y + signf(y) * clampf(span * (t - 0.4), 0, absf(y) * 0.6)
				draw_circle(dot, 2.0, chip.color.lightened(0.4))
	var seat := Rect2(center - Vector2(31, 31), Vector2(62, 62))
	draw_rect(seat, Color("#05080c"))
	draw_rect(seat, Color("#71675d"), false, 2)
	for side: float in [-1.0, 1.0]:
		var clip := center + Vector2(31 * side, 0)
		draw_rect(Rect2(clip - Vector2(3, 10), Vector2(6, 20)), Color("#bca389"))
		draw_line(clip - Vector2(0, 6), clip + Vector2(0, 6), PauseStyle.PANEL, 2)
