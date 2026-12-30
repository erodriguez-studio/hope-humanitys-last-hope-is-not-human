class_name WarningBanner
extends Control
## Driven by the encounter clock so the rails close just before the drop.

const SIGNAL := Color("#ff482d")
const LIGHT := Color("#fff1d7")
const INK := Color("#100e14")

var _phase := 0.0
var _unit: String
var _type := FontVariation.new()


func _init(unit: String) -> void:
	_unit = unit.to_upper()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_type.base_font = ThemeDB.fallback_font
	_type.variation_embolden = 1.25
	_type.spacing_glyph = 6


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func advance(phase: float) -> void:
	_phase = clampf(phase, 0, 1)
	queue_redraw()


func _draw() -> void:
	var aperture := smoothstep(0, 0.11, minf(_phase, 1.0 - _phase))
	if aperture <= 0:
		return
	var pulse := 0.5 - 0.5 * cos(_phase * TAU * 4)
	var center := Vector2(size.x * 0.5, size.y * 0.42)
	var half := 96.0 * aperture
	draw_set_transform(center)
	draw_rect(Rect2(-center.x, -half, size.x, half * 2), Color(INK, 0.94))
	for side in [-1.0, 1.0]:
		draw_set_transform(center, 0, Vector2(1, side))
		_rail(half, side, pulse)
	if aperture < 0.95:
		return
	draw_set_transform(center)
	# A recessed nameplate with clipped shoulders.
	var plate := PackedVector2Array([Vector2(-338, -82), Vector2(338, -82),
		Vector2(374, 0), Vector2(338, 82), Vector2(-338, 82), Vector2(-374, 0)])
	draw_colored_polygon(plate, Color("#511c1b").lerp(Color("#84211a"), pulse))
	plate.append(plate[0])
	draw_polyline(plate, SIGNAL, 2, true)
	for side in [-1.0, 1.0]:
		for i in 3:
			var x: float = side * (401 + 32 * i)
			var intensity := 0.3 + 0.7 * pow(0.5 + 0.5 * cos(_phase * TAU * 4 + i * 1.7), 2)
			draw_polyline(PackedVector2Array([Vector2(x + side * 25, -50), Vector2(x, 0),
				Vector2(x + side * 25, 50)]), Color(SIGNAL, intensity), 14, true)
	draw_string_outline(_type, Vector2(-330, 23), "WARNING", HORIZONTAL_ALIGNMENT_CENTER, 660, 91, 7, INK)
	draw_string(_type, Vector2(-330, 23), "WARNING", HORIZONTAL_ALIGNMENT_CENTER, 660, 91, LIGHT)
	draw_rect(Rect2(-267, 36, 534, 33), INK)
	draw_string(get_theme_default_font(), Vector2(-265, 59), "HEAVY UNIT APPROACHING   /   " + _unit,
			HORIZONTAL_ALIGNMENT_CENTER, 530, 18, LIGHT)


func _rail(y: float, direction: float, pulse: float) -> void:
	var left := -size.x * 0.5
	draw_rect(Rect2(left, y - 10, size.x, 23), INK)
	var x := left + fposmod(_phase * 440 * direction, 44) - 44
	while x < -left:
		draw_colored_polygon(PackedVector2Array([Vector2(x, y + 9), Vector2(x + 21, y + 9),
			Vector2(x + 32, y - 7), Vector2(x + 11, y - 7)]), SIGNAL)
		x += 44
	draw_rect(Rect2(left, y + 11, size.x, 2), SIGNAL.lerp(LIGHT, pulse * 0.6))
	for i in 6:
		draw_rect(Rect2(left, y + 13 + i * 4, size.x, 4), Color(SIGNAL, 0.035 * (6 - i) * pulse))
