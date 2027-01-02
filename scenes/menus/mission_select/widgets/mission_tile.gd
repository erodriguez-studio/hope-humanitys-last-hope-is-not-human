class_name MissionTile
extends Button
## One mission in the top or bottom row: its panorama and number in a metal frame, which blinks
## while it is the chosen one.

const SIZE := Vector2(248, 132)
const PLATE := 30.0
## Blinks a second of the chosen tile's frame.
const BLINK := 5.0
const CURSOR := Color("#7dff8a")

var mission: MissionDefinition
var art: Texture2D
var _time := 0.0


func _init(definition: MissionDefinition) -> void:
	mission = definition
	art = load(definition.art_path)
	custom_minimum_size = SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for style: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(style, StyleBoxEmpty.new())
	focus_entered.connect(func() -> void:
		_time = 0.0
		queue_redraw())
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(grab_focus)


func _process(delta: float) -> void:
	if has_focus():
		_time += delta
		queue_redraw()


func _draw() -> void:
	var chosen := has_focus()
	var lit := fmod(_time * BLINK, 1.0) < 0.5
	SelectFrame.draw(self, size, (CURSOR if lit else PauseStyle.TEXT) if chosen else PlayerHud.GUNMETAL)
	SelectFrame.picture(self, size, art, Color.WHITE if chosen else Color(0.6, 0.62, 0.72))
	var inner := Rect2(Vector2.ONE * SelectFrame.WIDTH, size - Vector2.ONE * SelectFrame.WIDTH * 2)
	var number := mission.code.get_slice(" ", 1)
	BlockLettering.draw_text(self, number, inner.position + Vector2(14, 10), 34, PauseStyle.TEXT, mission.color, PauseStyle.PANEL, 3.0)
	# Stops short of the cut corner.
	var plate := Rect2(inner.position.x, inner.end.y - PLATE, inner.size.x - SelectFrame.CUT, PLATE)
	draw_rect(plate, Color(PauseStyle.PANEL, 0.88))
	draw_rect(Rect2(plate.position, Vector2(plate.size.x, 2)), mission.color)
	draw_string(get_theme_default_font(), plate.position + Vector2(10, 21), mission.name.to_upper(),
		HORIZONTAL_ALIGNMENT_LEFT, plate.size.x - 20, 15, PauseStyle.WARM if chosen else PauseStyle.TEXT)
