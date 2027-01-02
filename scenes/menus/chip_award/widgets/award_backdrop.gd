extends Control
## Dark field with slanted bands in the chip's color sliding behind Hope.

const BANDS := 5
const SLANT := 150.0

var color := Color.WHITE


func _init(tint: Color) -> void:
	color = tint
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var top := PauseStyle.PANEL
	var low := top.lerp(color, 0.16)
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([top, top, low, low]))
	var time := Time.get_ticks_msec() * 0.001
	var middle := size.x * 0.5 - 350.0
	_band(middle, 330.0, Color(color, 0.16))
	for i in BANDS:
		var sway := sin(time * 0.5 + i * 1.7) * 14.0
		_band(middle + (i - 2) * 105.0 + sway, 10.0 + i % 3 * 12.0, Color(color, 0.14))


func _band(x: float, width: float, tint: Color) -> void:
	var half := width * 0.5
	var lean := SLANT * 0.5
	draw_colored_polygon(PackedVector2Array([Vector2(x - half + lean, 0), Vector2(x + half + lean, 0),
		Vector2(x + half - lean, size.y), Vector2(x - half - lean, size.y)]), tint)
