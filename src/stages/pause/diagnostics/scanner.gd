extends Control
## A separate idle model in the inspection bay. Only animate while the panel is visible.

var period: float
var _phase := 0.0
var _stand: HopeStand
var _beam: Control


func _init(seconds: float) -> void:
	period = seconds
	custom_minimum_size.y = 290
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visibility_changed.connect(_sync)


func _ready() -> void:
	_sync()


func _sync() -> void:
	var active := is_visible_in_tree()
	set_process(active)
	if active and _stand == null:
		_stand = HopeStand.new()
		add_child(_stand)
		_stand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_beam = Control.new()
		_beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_beam)
		_beam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_beam.draw.connect(_draw_beam)
	if _stand != null:
		_stand.set_process(active)


func _process(delta: float) -> void:
	_phase = fposmod(_phase + delta / period, 1.0)
	_beam.queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("091420", 0.55))
	for x in range(0, int(size.x), 24):
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(PlayerHud.STEEL, 0.09))
	for y in range(0, int(size.y), 24):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(PlayerHud.STEEL, 0.09))
		for edge: float in [0.0, size.x]:
			draw_line(Vector2(edge, y), Vector2(edge + (10 if edge == 0 else -10), y), PlayerHud.STEEL)
	draw_set_transform(Vector2(size.x * 0.5, size.y * 0.92), 0, Vector2(1, 0.18))
	var radius := minf(size.x * 0.41, size.y * 0.32)
	draw_circle(Vector2.ZERO, radius, PauseStyle.PANEL)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 80, PlayerHud.STEEL, 3, true)
	draw_arc(Vector2.ZERO, radius * 0.84, 0, TAU, 80, PauseStyle.ACCENT, 2, true)


func _draw_beam() -> void:
	var y := size.y * _phase
	var power := sin(PI * _phase)
	for i in 10:
		_beam.draw_rect(Rect2(12, y - 2 * i, size.x - 24, 2), Color(PlayerHud.FULL, power * (10 - i) * 0.014))
	_beam.draw_rect(Rect2(10, y, size.x - 20, 1), Color(PlayerHud.FULL, power * 0.85))
