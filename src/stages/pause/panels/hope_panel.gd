class_name PauseHopePanel
extends PanelContainer
## A larger portrait and the same slanted health segments as the in-stage HUD.

var _health := PauseStyle.label("", 18)
var _lives := PauseStyle.label("", 18, PauseStyle.WARM)
var _meter := Control.new()
var _share := 0.0


func _init() -> void:
	custom_minimum_size.x = 346
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	add_child(column)
	column.add_child(PauseStyle.label("H.O.P.E", 36))
	column.add_child(PauseStyle.label("Humanity's last hope", 16, PauseStyle.MUTED))
	var portrait := Control.new()
	portrait.custom_minimum_size.y = 300
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	portrait.draw.connect(_draw_portrait.bind(portrait))
	column.add_child(portrait)
	var stats := HBoxContainer.new()
	_health.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(_health)
	stats.add_child(_lives)
	column.add_child(stats)
	_meter.custom_minimum_size.y = 32
	_meter.draw.connect(_draw_meter)
	column.add_child(_meter)


func refresh(player: Player) -> void:
	_health.text = "HP   %d / %d" % [player.health, ConfigService.max_health]
	_lives.text = "LIVES   %d" % player.lives
	_share = clampf(float(player.health) / ConfigService.max_health, 0, 1)
	_meter.queue_redraw()


func _draw_meter() -> void:
	_meter.draw_rect(Rect2(Vector2.ZERO, _meter.size), PauseStyle.PANEL)
	var step := (_meter.size.x - 14) / PlayerHud.SEGMENTS
	var lit := ceili(_share * PlayerHud.SEGMENTS)
	var color := PlayerHud.LOW if _share <= 0.25 else PlayerHud.FULL
	for index in PlayerHud.SEGMENTS:
		var x := 4 + index * step
		var points := PackedVector2Array([Vector2(x + 7, 5), Vector2(x + step + 4, 5),
			Vector2(x + step - 3, 27), Vector2(x, 27)])
		_meter.draw_colored_polygon(points, color if index < lit else PlayerHud.EMPTY)


func _draw_portrait(view: Control) -> void:
	var width := minf(view.size.x, view.size.y) - 4
	var origin := ((view.size - Vector2.ONE * width) * 0.5).round()
	var uv := PackedVector2Array([Vector2(0.12, 0), Vector2(1, 0), Vector2(1, 0.88),
		Vector2(0.88, 1), Vector2(0, 1), Vector2(0, 0.12)])
	var points := PackedVector2Array()
	for point in uv:
		points.append(origin + point * width)
	view.draw_colored_polygon(points, Color.WHITE, uv, PlayerHud.AVATAR)
	points.append(points[0])
	view.draw_polyline(points, PlayerHud.STEEL, 2, true)
	for index in [2, 5]:
		view.draw_line(points[index], points[index + 1], PauseStyle.ACCENT, 4, true)
