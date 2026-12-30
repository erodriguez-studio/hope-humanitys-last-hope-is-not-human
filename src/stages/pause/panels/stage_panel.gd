class_name PauseStagePanel
extends PanelContainer
## Mission briefing and live route telemetry.

var _area := PauseStyle.label("", 16)
var _progress := PauseStyle.label("", 16, PauseStyle.WARM)
var _hostiles := PauseStyle.label("", 16)
var _route := ProgressBar.new()


func _init(stage: PauseStageDefinition) -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	var title := PauseStyle.label(stage.name.to_upper(), 28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	heading.add_child(PauseStyle.label("%s   /   %s" % [stage.code, stage.location.to_upper()], 15, PauseStyle.ACCENT))
	column.add_child(_paragraph(stage.briefing, PauseStyle.MUTED))
	var data := GridContainer.new()
	data.columns = 2
	data.add_theme_constant_override("h_separation", 20)
	column.add_child(data)
	data.add_child(PauseStyle.label("OBJECTIVE", 14, PauseStyle.WARM))
	data.add_child(_paragraph(stage.objective, PauseStyle.TEXT))
	data.add_child(PauseStyle.label("THREAT", 14, PauseStyle.WARM))
	data.add_child(_paragraph(stage.threat, PauseStyle.TEXT))
	_route.show_percentage = false
	_route.max_value = 1
	_route.step = 0.001
	_route.custom_minimum_size.y = 6
	_route.add_theme_stylebox_override("background", PauseStyle.box(PauseStyle.GUNMETAL, PauseStyle.PANEL, 0, 0))
	_route.add_theme_stylebox_override("fill", PauseStyle.box(PauseStyle.ACCENT, PauseStyle.ACCENT, 0, 0))
	column.add_child(_route)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 12)
	column.add_child(stats)
	stats.add_child(PauseStyle.label("AREA", 13, PauseStyle.MUTED))
	_area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(_area)
	stats.add_child(PauseStyle.label("HOSTILES DESTROYED", 13, PauseStyle.MUTED))
	stats.add_child(_hostiles)
	stats.add_child(PauseStyle.label("  ROUTE", 13, PauseStyle.MUTED))
	stats.add_child(_progress)


func refresh(area: String, progress: float, destroyed: int, total: int) -> void:
	_area.text = area
	_route.value = progress
	_progress.text = "%d%%" % floori(clampf(progress, 0.0, 1.0) * 100.0)
	_hostiles.text = "%d / %d" % [destroyed, total]


func _paragraph(text: String, color: Color) -> Label:
	var label := PauseStyle.label(text, 15, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label
