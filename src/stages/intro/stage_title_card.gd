class_name StageTitleCard
extends Control
## A stage's name arriving as a transmission: a dead line wakes up, the letters lock in over it and
## the place is spelled underneath. Driven by the opening's clock.

const EXIT_TIME := 0.25

const INK := Color("#070b15")
const ICE := Color("#ffffff")
const STEEL := Color("#8db2dc")
const AMBER := Color("#ffbf70")
const RUST := Color("#b9601f")
const MUTED := Color("#c3d3e6")

const TITLE_HEIGHT := 84.0
const TITLE_TOP := 112.0
const CODE_HEIGHT := 22.0
const TRACE_Y := 224.0
const TRACE_HALF := 390.0

var _code: String
var _title: String
var _location: String
var _time := 0.0
var _leaving := 0.0
var _small := FontVariation.new()
var _shade := GradientTexture2D.new()


func _init(code: String, title: String, location: String) -> void:
	_code = code.to_upper()
	_title = title.to_upper()
	_location = location.to_upper()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_small.base_font = ThemeDB.fallback_font
	_small.variation_embolden = 0.6
	_small.spacing_glyph = 9
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.4, 0.7, 1.0])
	fade.colors = PackedColorArray([Color(INK, 0.72), Color(INK, 0.6), Color(INK, 0.28), Color(INK, 0.0)])
	_shade.gradient = fade
	_shade.fill = GradientTexture2D.FILL_RADIAL
	_shade.fill_from = Vector2(0.5, 0.5)
	_shade.fill_to = Vector2(1.0, 0.5)
	_shade.width = 256
	_shade.height = 256


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## `time` since the stage opened; `leaving` runs from 0 to 1 as the card goes.
func advance(time: float, leaving: float) -> void:
	_time = time
	_leaving = clampf(leaving, 0.0, 1.0)
	visible = _leaving < 1.0
	modulate.a = 1.0 - _leaving
	queue_redraw()


func _draw() -> void:
	var center := size.x * 0.5
	# A soft dark patch behind the words, with no edges of its own.
	draw_texture_rect(_shade, Rect2(center - 640.0, 0, 1280, 340), false, Color(1, 1, 1, smoothstep(0.0, 0.35, _time)))
	_draw_code(center)
	_draw_trace(center)
	_draw_title(center)
	_draw_location(center)


func _draw_code(center: float) -> void:
	var shown := smoothstep(0.45, 0.75, _time)
	if shown <= 0.0:
		return
	var wide := BlockLettering.width(_code, CODE_HEIGHT, 2.6)
	BlockLettering.draw_text(self, _code, Vector2(center - wide * 0.5, 74), CODE_HEIGHT,
			Color(AMBER.lightened(0.25), shown), Color(AMBER, shown), Color(INK, shown), 3.0, 2.6)
	for side: float in [-1.0, 1.0]:
		var near := center + side * (wide * 0.5 + 20.0)
		var far := near + side * 150.0 * shown
		draw_polyline_colors(PackedVector2Array([Vector2(near, 85), Vector2(far, 85)]),
				PackedColorArray([Color(AMBER, shown), Color(AMBER, 0.0)]), 2.0, true)
		draw_colored_polygon(PackedVector2Array([Vector2(near - 5, 85), Vector2(near, 80),
				Vector2(near + 5, 85), Vector2(near, 90)]), Color(AMBER, shown))


## The signal: flat while it is being found, then a burst travels along it again and again.
func _draw_trace(center: float) -> void:
	var drawn := smoothstep(0.0, 0.5, _time)
	var strength := smoothstep(0.45, 0.8, _time) * (1.0 - _leaving)
	var burst := -1.3 + fposmod((_time - 0.45) * 1.25, 2.6)
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var glow := PackedColorArray()
	for i in 241:
		var along := i / 120.0 - 1.0
		if (along + 1.0) * 0.5 > drawn:
			break
		var envelope := exp(-pow((along - burst) / 0.17, 2.0))
		var wave := sin(along * 92.0 + _time * 17.0) * 0.65 + sin(along * 171.0 - _time * 11.0) * 0.35
		points.append(Vector2(center + along * TRACE_HALF, TRACE_Y + wave * envelope * 24.0 * strength))
		var fade := 1.0 - pow(absf(along), 3.0)
		colors.append(Color(AMBER, fade))
		glow.append(Color(AMBER, fade * 0.16))
	if points.size() < 2:
		return
	draw_polyline_colors(points, glow, 8.0, true)
	draw_polyline_colors(points, colors, 2.0, true)
	if drawn < 1.0:
		draw_circle(points[-1], 4.0, ICE, true, -1.0, true)


func _draw_title(center: float) -> void:
	var height := minf(TITLE_HEIGHT, TITLE_HEIGHT * (size.x - 160.0) / BlockLettering.width(_title, TITLE_HEIGHT))
	var wide := BlockLettering.width(_title, height)
	var offsets := BlockLettering.lefts(_title, height)
	var top := TITLE_TOP + (TITLE_HEIGHT - height) * 0.5
	var sweep := -200.0 + (wide + 400.0) * clampf((_time - 1.25) / 0.6, 0.0, 1.0)
	# Now and then one letter loses the signal for an instant.
	var twitch := -1
	if _time > 1.6 and fposmod(_time, 0.9) < 0.07:
		twitch = (int(_time / 0.9) * 5) % _title.length()
	for i in _title.length():
		var arrived := clampf((_time - 0.3 - i * 0.05) / 0.24, 0.0, 1.0)
		if arrived <= 0.0:
			continue
		var apart := pow(1.0 - arrived, 3.0) + _leaving * _leaving
		var side := 1.0 if i % 2 == 0 else -1.0
		var slip := -side * apart * 90.0 + (9.0 if i == twitch else 0.0)
		var at := Vector2(center - wide * 0.5 + offsets[i] + side * apart * 46.0, top)
		# A flash as each one locks, and a glint that crosses the finished name.
		var flash := 1.0 - clampf((_time - 0.54 - i * 0.05) / 0.2, 0.0, 1.0)
		var glint := maxf(0.0, 1.0 - absf(offsets[i] - sweep) / 80.0)
		var light := maxf(flash, glint)
		var ink := Color(INK, arrived)
		BlockLettering.draw_letter(self, _title[i], at + Vector2(0, 7), height, Color(RUST, arrived),
				Color(RUST, arrived), ink, 5.0, slip)
		BlockLettering.draw_letter(self, _title[i], at, height, Color(ICE, arrived),
				Color(STEEL.lerp(ICE, light), arrived), ink, 3.0, slip)


func _draw_location(center: float) -> void:
	var shown := smoothstep(0.8, 1.15, _time)
	if shown <= 0.0:
		return
	var wide := _small.get_string_size(_location, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var at := Vector2(center - wide * 0.5, 262 + (1.0 - shown) * 8.0)
	draw_string_outline(_small, at, _location, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color(INK, shown * 0.8))
	draw_string(_small, at, _location, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(MUTED, shown))
