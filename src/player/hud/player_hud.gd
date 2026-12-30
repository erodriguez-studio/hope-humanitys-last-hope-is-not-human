class_name PlayerHud
extends Control
## Top left portrait and segmented health display.

const AVATAR := preload("res://src/player/hud/hope_avatar.png")
const PORTRAIT := 88.0
const SEGMENT := Vector2(8, 20)
const GAP := 3.0
const LEAN := 8.0
const SEGMENTS := 24  # Fixed bar size; health fills it as a share of the maximum.
const FRAME := Color("#0b1120")
# Blue steel and cool edge lighting from the turret palette.
const STEEL := Color("#8a9bb0")
const RIM := Color("#b2cef9")
const GUNMETAL := Color("#3a4454")
const LIFE_MARKS := 3  # Visual only.
const BLUE := Color("#4f7fae")
const FULL := Color("#75e6ff")
const LOW := Color("#ff833b")
const EMPTY := Color("#323d50")

## Health left, 0 to 1.
var _share := 1.0


func _ready() -> void:
	position = Vector2(20, 20)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_health(amount: int) -> void:
	_share = clampf(float(amount) / ConfigService.max_health, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	var left := PORTRAIT + 10.0
	var width := SEGMENTS * (SEGMENT.x + GAP) - GAP + LEAN
	var right := left + width
	# Extend the backing behind the portrait to keep the two halves connected.
	_draw_metal(_panel(right, 0), _panel(right, 4))
	draw_polygon(_panel(right, 4), PackedColorArray([
		GUNMETAL, Color("#26384e"), FRAME, FRAME, FRAME,
	]))
	# Recessed health channel.
	draw_rect(Rect2(left - 4, 44, width + 7, 28), Color("#060c16"))
	draw_line(Vector2(left - 4, 72), Vector2(right + 1, 72), GUNMETAL)
	for x in [left + 4, right - 40]:
		draw_line(Vector2(x, 12), Vector2(x + 24, 12), Color("#e4f4ff"), 2)

	var font := get_theme_default_font()
	var title := "H.O.P.E"
	draw_string(font, Vector2(left, 38), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	var line_start := left + font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 12
	var marks_left := right - LIFE_MARKS * 10 - 2
	if line_start < marks_left - 16:
		var trace := PackedVector2Array([
			Vector2(line_start, 32), Vector2(marks_left - 18, 32),
			Vector2(marks_left - 12, 26), Vector2(marks_left - 6, 26),
		])
		draw_polyline(trace, BLUE, 1.5, true)
		draw_circle(trace[-1], 2, FULL)
	for index in LIFE_MARKS:
		var mark := Vector2(marks_left + index * 10, 24)
		_stripe(mark, Vector2(6, 14), 6, LOW)
		_stripe(mark + Vector2(4, 0), Vector2(6, 4.67), 2, Color("#ffbf70"))

	var color := LOW if _share <= 0.25 else FULL
	# Rounded up, so any health left keeps a segment lit.
	var lit := ceili(_share * SEGMENTS)
	for index in SEGMENTS:
		var at := Vector2(left + index * (SEGMENT.x + GAP), 48)
		_stripe(at, SEGMENT, LEAN, color if index < lit else EMPTY)
		if index < lit:
			_stripe(at + Vector2(6, 0), Vector2(SEGMENT.x, 5), 2, color.lightened(0.48))
	_draw_portrait()


func _panel(right: float, inset: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(60, 9 + inset), Vector2(right + 10 - inset, 9 + inset),
		Vector2(right + 10 - inset, 62 - inset * 0.25),
		Vector2(right + 1 - inset * 0.6, 79 - inset), Vector2(60, 79 - inset),
	])


func _draw_metal(outer: PackedVector2Array, inner: PackedVector2Array) -> void:
	# Each bevel catches light according to its outward normal.
	for i in outer.size():
		var j := (i + 1) % outer.size()
		var normal := (outer[j] - outer[i]).orthogonal().normalized()
		var light := normal.dot(Vector2(-0.5, -0.866))
		var face := STEEL.lerp(RIM, light) if light > 0 else STEEL.lerp(GUNMETAL, -light)
		draw_colored_polygon(PackedVector2Array([outer[i], outer[j], inner[j], inner[i]]), face)
	outer.append(outer[0])
	draw_polyline(outer, FRAME, 1.5, true)


func _draw_portrait() -> void:
	_draw_metal(_corners(0), _corners(4))
	draw_colored_polygon(_corners(4), FRAME)
	var picture := _corners(5)
	var uvs := PackedVector2Array()
	for point in picture:
		uvs.append((point - Vector2(5, 5)) / (PORTRAIT - 10))
	draw_colored_polygon(picture, Color.WHITE, uvs, AVATAR)


func _corners(inset: float) -> PackedVector2Array:
	var end := PORTRAIT - inset
	var cut := 12.0 + inset * 0.5
	return PackedVector2Array([
		Vector2(cut, inset), Vector2(end, inset), Vector2(end, PORTRAIT - cut),
		Vector2(PORTRAIT - cut, end), Vector2(inset, end), Vector2(inset, cut),
	])


func _stripe(at: Vector2, dimensions: Vector2, lean: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(lean, 0), at + Vector2(dimensions.x + lean, 0),
		at + dimensions, at + Vector2(0, dimensions.y),
	]), color)
