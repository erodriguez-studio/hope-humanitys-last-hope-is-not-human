class_name PauseStyle
extends RefCounted
## Colors, boxes and labels shared by the parts of the pause menu; the palette of the HUD.

const PANEL := Color("#0b1120")
const SLOT := Color("#131c2f")
const GUNMETAL := Color("#26384e")
const EDGE := Color("#4f7fae")
const ACCENT := Color("#f5ac59")
const WARM := Color("#ffbf70")
const TEXT := Color("#e4f4ff")
const MUTED := Color("#a6b5c7")


static func box(fill: Color, border: Color, width: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(3)
	style.corner_radius_bottom_right = 12
	style.set_content_margin_all(margin)
	return style


static func label(text: String, size: int, color := TEXT) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	if size >= 24:
		var face := FontVariation.new()
		face.base_font = ThemeDB.fallback_font
		face.variation_embolden = 0.9
		face.spacing_glyph = 2
		node.add_theme_font_override("font", face)
	return node


static func theme() -> Theme:
	var result := Theme.new()
	result.set_stylebox("panel", "PanelContainer", box(SLOT, GUNMETAL, 1, 16))
	result.set_stylebox("normal", "Button", box(PANEL, GUNMETAL, 1, 10))
	result.set_stylebox("hover", "Button", box(GUNMETAL, WARM, 1, 10))
	result.set_stylebox("pressed", "Button", box(GUNMETAL, ACCENT, 2, 10))
	result.set_stylebox("focus", "Button", box(Color.TRANSPARENT, ACCENT, 2, 10))
	result.set_color("font_focus_color", "Button", WARM)
	result.set_color("font_hover_color", "Button", WARM)
	result.set_color("font_color", "Button", TEXT)
	return result
