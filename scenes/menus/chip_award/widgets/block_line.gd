extends Control
## One line of the game's display face, shrunk if it would not fit its width.

var _text: String
var _height: float
var _low: Color


func _init(text: String, height: float, width: float, low: Color) -> void:
	_text = text.to_upper()
	_height = minf(height, height * width / BlockLettering.width(_text, height))
	_low = low
	custom_minimum_size = Vector2(width, _height)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	BlockLettering.draw_text(self, _text, Vector2.ZERO, _height, PauseStyle.TEXT, _low, PauseStyle.PANEL, 4.0)
