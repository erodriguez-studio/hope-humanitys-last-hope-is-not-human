extends Control
## The chip up close, in its color, seated in a glowing cut frame.

const SIDE := 176.0
const ICON := 128.0
const CUT := 30.0

var _chip: ChipDefinition
var _icon: Texture2D


func _init(chip: ChipDefinition) -> void:
	_chip = chip
	_icon = load(chip.icon_path)
	custom_minimum_size = Vector2(SIDE, SIDE)
	size = custom_minimum_size
	pivot_offset = size * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var pulse := 0.8 + 0.2 * sin(Time.get_ticks_msec() * 0.004)
	var edge := PackedVector2Array([Vector2(CUT, 0), Vector2(SIDE - CUT, 0), Vector2(SIDE, CUT), Vector2(SIDE, SIDE - CUT),
		Vector2(SIDE - CUT, SIDE), Vector2(CUT, SIDE), Vector2(0, SIDE - CUT), Vector2(0, CUT)])
	draw_colored_polygon(edge, Color("#05080c"))
	edge.append(edge[0])
	for glow: Vector2 in [Vector2(22, 0.08), Vector2(13, 0.16), Vector2(7, 0.3)]:
		draw_polyline(edge, Color(_chip.color, glow.y * pulse), glow.x, true)
	draw_polyline(edge, _chip.color.lightened(0.3), 2.5, true)
	draw_texture_rect(_icon, Rect2(Vector2.ONE * (SIDE - ICON) * 0.5, Vector2.ONE * ICON), false, _chip.color)
