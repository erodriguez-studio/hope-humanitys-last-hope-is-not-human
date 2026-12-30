class_name ViewerWidgets
## Buttons and labels shared by the screens of the model viewer.

const ACCENT := Color(0.86, 0.2, 0.18)
const TEXT := Color(0.86, 0.86, 0.84)
const DIM := Color(0.45, 0.45, 0.46)


static func label(text: String, size: int, color: Color = TEXT) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_size_override("font_size", size)
	result.add_theme_color_override("font_color", color)
	return result


## Flat button with a red edge when selected, under the cursor or focused.
## A button of a `group` stays marked while it is the selected one.
static func button(text: String, action: Callable, group: ButtonGroup = null) -> Button:
	var result := Button.new()
	result.text = text
	result.custom_minimum_size.y = 44
	result.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if group != null:
		result.toggle_mode = true
		result.button_group = group
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var active := state in ["hover", "pressed", "focus"]
		var box := StyleBoxFlat.new()
		box.bg_color = Color(1, 1, 1, 0.12 if active else 0.04)
		box.draw_center = state != "focus"
		box.border_color = ACCENT
		box.border_width_left = 4 if active else 0
		box.content_margin_left = 18
		box.content_margin_right = 18
		box.content_margin_top = 8
		box.content_margin_bottom = 8
		result.add_theme_stylebox_override(state, box)
	result.add_theme_color_override("font_color", TEXT)
	result.add_theme_color_override("font_pressed_color", Color.WHITE)
	result.add_theme_color_override("font_disabled_color", DIM)
	result.add_theme_font_size_override("font_size", 18)
	result.pressed.connect(action)
	return result
