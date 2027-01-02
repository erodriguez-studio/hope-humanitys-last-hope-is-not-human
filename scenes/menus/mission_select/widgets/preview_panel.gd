class_name PreviewPanel
extends Control
## The chosen mission up close: its panorama, name, phase and objective.

const TEXT_HEIGHT := 116.0

var _mission: MissionDefinition
var _art: Texture2D
var _notice := ""
var _objective := PauseStyle.label("", 15)


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objective.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_objective.offset_left = 18
	_objective.offset_right = -18
	_objective.offset_top = -76
	_objective.offset_bottom = -14
	add_child(_objective)


func show_mission(mission: MissionDefinition, art: Texture2D) -> void:
	_mission = mission
	_art = art
	_notice = ""
	_objective.text = mission.objective
	queue_redraw()


## Replaces the phase line with a warning.
func notify(text: String) -> void:
	_notice = text
	queue_redraw()


func _draw() -> void:
	if _mission == null:
		return
	SelectFrame.draw(self, size, PlayerHud.STEEL)
	SelectFrame.picture(self, size, _art)
	var top := size.y - TEXT_HEIGHT
	draw_rect(Rect2(SelectFrame.WIDTH, top, size.x - SelectFrame.WIDTH * 2, TEXT_HEIGHT - SelectFrame.CUT), Color(PauseStyle.PANEL, 0.9))
	draw_rect(Rect2(SelectFrame.WIDTH, size.y - SelectFrame.CUT, size.x - SelectFrame.WIDTH - SelectFrame.CUT, SelectFrame.CUT - SelectFrame.WIDTH),
		Color(PauseStyle.PANEL, 0.9))
	draw_rect(Rect2(SelectFrame.WIDTH, top, size.x - SelectFrame.WIDTH * 2, 2), _mission.color)
	# The name, shrunk to fit the panel.
	var title := _mission.name.to_upper()
	var height := minf(24.0, 24.0 * (size.x - 36) / BlockLettering.width(title, 24.0))
	var at := Vector2((size.x - BlockLettering.width(title, height)) / 2.0, top - height - 8)
	BlockLettering.draw_text(self, title, at, height, PauseStyle.TEXT, _mission.color, PauseStyle.PANEL, 4.0)
	var line := _notice if _notice else "%s  -  %s PHASE" % [_mission.code, _mission.phase.to_upper()]
	draw_string(get_theme_default_font(), Vector2(0, top + 24), line, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14,
		PlayerHud.LOW if _notice else _mission.color)
