class_name BossHealthBar
extends Control
## A boss's portrait, name and health in the top right corner, filled from the portrait.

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
const RED := Color("#ff4a4f")
const TRACE := Color("#a8434c")
const EMPTY := Color("#3a2530")

var boss_name: String
## Which boss, for its portrait.
var unit: String
## Health left, 0 to 1.
var share := 0.0:
	set(value):
		share = clampf(value, 0.0, 1.0)
		queue_redraw()

var _portrait: Texture2D


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -20.0
	offset_right = -20.0
	offset_top = 20.0
	offset_bottom = 20.0
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := BossPortrait.new()
	picture.unit = unit
	add_child(picture)
	_portrait = picture.get_texture()


func _draw() -> void:
	var flip := Vector2(-1, 1)
	draw_set_transform(Vector2.ZERO, 0.0, flip)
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
	var title_width := font.get_string_size(boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	# The name is never mirrored, only moved to the other side.
	draw_set_transform(Vector2.ZERO)
	draw_string(font, Vector2(-left - title_width, 38), boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	draw_set_transform(Vector2.ZERO, 0.0, flip)
	var line_start := left + title_width + 12
	var trace_end := right - 4
	if line_start < trace_end - 16:
		var trace := PackedVector2Array([
			Vector2(line_start, 32), Vector2(trace_end - 12, 32),
			Vector2(trace_end - 6, 26), Vector2(trace_end, 26),
		])
		draw_polyline(trace, TRACE, 1.5, true)
		draw_circle(trace[-1], 2, RED)
	# Rounded up, so any health left keeps a segment lit.
	var lit := ceili(share * SEGMENTS)
	for index in SEGMENTS:
		var at := Vector2(left + index * (SEGMENT.x + GAP), 48)
		_stripe(at, SEGMENT, LEAN, RED if index < lit else EMPTY)
		if index < lit:
			_stripe(at + Vector2(6, 0), Vector2(SEGMENT.x, 5), 2, RED.lightened(0.48))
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
	draw_colored_polygon(picture, Color.WHITE, uvs, _portrait)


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
