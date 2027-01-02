class_name WarningBanner
extends Control
## The alarm before a boss drops in: hazard rails slide shut across the screen, WARNING slams down
## letter by letter and the unit is named under it. Driven by the encounter clock.

const SIGNAL := Color("#ff3b2a")
const AMBER := Color("#ffb23e")
const CREAM := Color("#fff4dc")
const DEEP := Color("#4a0b12")
const INK := Color("#100b10")

const TEXT := "WARNING"
const HEIGHT := 104.0
const HALF := 132.0
const RAIL := 16.0
## Seconds between the hits of the alarm, so everything pulses with it.
const BEAT := 0.5
const EXIT_TIME := 0.22

var _unit: String
var _duration: float
var _time := 0.0
var _small := FontVariation.new()


func _init(unit: String, duration: float) -> void:
	_unit = unit.to_upper()
	_duration = duration
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_small.base_font = ThemeDB.fallback_font
	_small.variation_embolden = 0.9
	_small.spacing_glyph = 5


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func advance(time: float) -> void:
	_time = clampf(time, 0.0, _duration)
	queue_redraw()


func _draw() -> void:
	var leaving := clampf((_time - _duration + EXIT_TIME) / EXIT_TIME, 0.0, 1.0)
	var opened := 1.0 - pow(1.0 - clampf(_time / 0.16, 0.0, 1.0), 3.0)
	var open := opened * (1.0 - smoothstep(0.0, 1.0, leaving))
	if open <= 0.0:
		return
	var beat := exp(-fposmod(_time, BEAT) * 8.0)
	_draw_vignette(open * (0.25 + 0.3 * beat))
	if _time < 0.14:
		draw_rect(Rect2(Vector2.ZERO, size), Color(SIGNAL, 0.4 * (1.0 - _time / 0.14)))

	var center := Vector2(size.x * 0.5, size.y * 0.42)
	draw_set_transform(center)
	var half := HALF * open
	_draw_band(center.x, half, beat)
	_draw_rail(center.x, -half, 1.0)
	_draw_rail(center.x, half - RAIL, -1.0)
	# The words only show while there is room for them.
	if open < 0.96:
		return
	_draw_ticker(center.x, -94.0, "DANGER", 70.0)
	_draw_ticker(center.x, 109.0, "HEAVY UNIT APPROACHING", -70.0)
	_draw_emblems(beat)
	_draw_word(beat)
	_draw_plate()


## Red closing in from the edges of the screen.
func _draw_vignette(strength: float) -> void:
	var outer := [Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]
	var deep := 190.0
	var inner := [Vector2(deep, deep), Vector2(size.x - deep, deep), size - Vector2(deep, deep), Vector2(deep, size.y - deep)]
	var colors := PackedColorArray([Color(SIGNAL, strength), Color(SIGNAL, strength), Color(SIGNAL, 0), Color(SIGNAL, 0)])
	for i in 4:
		var j := (i + 1) % 4
		draw_polygon(PackedVector2Array([outer[i], outer[j], inner[j], inner[i]]), colors)


func _draw_band(reach: float, half: float, beat: float) -> void:
	draw_rect(Rect2(-reach, -half, reach * 2.0, half * 2.0), Color(INK, 0.93))
	var glow := Color(DEEP.lerp(SIGNAL, beat * 0.35), 0.95)
	var clear := Color(DEEP, 0.0)
	for edge: float in [-half, half]:
		draw_polygon(PackedVector2Array([Vector2(-reach, edge), Vector2(reach, edge), Vector2(reach, 0), Vector2(-reach, 0)]),
				PackedColorArray([glow, glow, clear, clear]))
	var y := -half
	while y < half:
		draw_rect(Rect2(-reach, y, reach * 2.0, 1.0), Color(0, 0, 0, 0.28))
		y += 4.0


## Hazard stripes that slide in from one side and keep running.
func _draw_rail(reach: float, y: float, direction: float) -> void:
	var from_side := pow(1.0 - clampf(_time / 0.22, 0.0, 1.0), 2.0) * reach * 2.0 * -direction
	var left := -reach + from_side
	draw_rect(Rect2(left, y, reach * 2.0, RAIL), INK)
	var x := left - 40.0 + fposmod(_time * 120.0 * direction, 40.0)
	while x < left + reach * 2.0:
		draw_colored_polygon(PackedVector2Array([Vector2(x, y + RAIL), Vector2(x + 20, y + RAIL),
			Vector2(x + 20 + RAIL, y), Vector2(x + RAIL, y)]), AMBER)
		x += 40.0
	for line: float in [y - 3.0, y + RAIL + 1.0]:
		draw_rect(Rect2(left, line, reach * 2.0, 2.0), SIGNAL)


func _draw_ticker(reach: float, baseline: float, words: String, speed: float) -> void:
	var step := _small.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 70.0
	var x := -reach - step + fposmod(_time * speed, step)
	while x < reach:
		draw_string(_small, Vector2(x, baseline), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(SIGNAL.lightened(0.25), 0.8))
		var mark := Vector2(x + step - 35.0, baseline - 5.0)
		draw_colored_polygon(PackedVector2Array([mark + Vector2(-7, 5), mark + Vector2(0, -7), mark + Vector2(7, 5)]),
				Color(SIGNAL, 0.8))
		x += step


func _draw_word(beat: float) -> void:
	var wide := BlockLettering.width(TEXT, HEIGHT)
	var offsets := BlockLettering.lefts(TEXT, HEIGHT)
	for i in TEXT.length():
		var landed := clampf((_time - 0.12 - i * 0.05) / 0.15, 0.0, 1.0)
		if landed <= 0.0:
			continue
		# Each letter falls toward the screen and lands on its place.
		var grown := 1.0 + pow(1.0 - landed, 2.0) * 1.2
		var half := Vector2(BlockLettering.advance(TEXT[i]) + BlockLettering.LEAN * 10.0, 10.0) * HEIGHT / 20.0
		var at := Vector2(-wide * 0.5 + offsets[i], -68.0) + half - half * grown
		var tall := HEIGHT * grown
		var side := 1.0 if i % 2 == 0 else -1.0
		var jolt := side * beat * beat * 9.0
		var ink := Color(INK, landed)
		if beat > 0.05:
			for ghost: float in [-1.0, 1.0]:
				var faint := Color(SIGNAL, beat * 0.45 * landed)
				BlockLettering.draw_letter(self, TEXT[i], at + Vector2(ghost * beat * 14.0, 0), tall, faint, faint)
		var shadow := Color(SIGNAL.darkened(0.15), landed)
		BlockLettering.draw_letter(self, TEXT[i], at + Vector2(0, 8), tall, shadow, shadow, ink, 6.0, jolt)
		var flash := 1.0 - clampf((_time - 0.27 - i * 0.05) / 0.18, 0.0, 1.0)
		BlockLettering.draw_letter(self, TEXT[i], at, tall, Color(Color.WHITE, landed),
				Color(AMBER.lerp(Color.WHITE, flash), landed), ink, 3.0, jolt)


## A hazard triangle on each side of the word.
func _draw_emblems(beat: float) -> void:
	var shown := clampf((_time - 0.3) / 0.18, 0.0, 1.0)
	if shown <= 0.0:
		return
	var away := BlockLettering.width(TEXT, HEIGHT) * 0.5 + 92.0 + (1.0 - shown) * 80.0
	var swell := 1.0 + beat * 0.12
	for side: float in [-1.0, 1.0]:
		var at := Vector2(side * away, -16.0)
		var outer := PackedVector2Array([Vector2(-8, -48), Vector2(8, -48), Vector2(55, 34), Vector2(47, 46),
			Vector2(-47, 46), Vector2(-55, 34)])
		for i in outer.size():
			outer[i] = at + outer[i] * swell
		draw_colored_polygon(outer, Color(AMBER.lerp(SIGNAL, beat), shown))
		var inner := PackedVector2Array([at + Vector2(0, -34) * swell, at + Vector2(42, 37) * swell,
			at + Vector2(-42, 37) * swell])
		draw_colored_polygon(inner, Color(INK, shown))
		var tall := 42.0 * swell
		BlockLettering.draw_letter(self, "!", at + Vector2(-BlockLettering.width("!", tall) * 0.5, -13.0 * swell),
				tall, Color(CREAM, shown), Color(AMBER, shown))
		outer.append(outer[0])
		draw_polyline(outer, Color(INK, shown), 2.0, true)


## The unit's name, on a leaning plate that wipes open from the middle.
func _draw_plate() -> void:
	var wiped := smoothstep(0.5, 0.72, _time)
	if wiped <= 0.0:
		return
	var tall := 26.0
	var wide := BlockLettering.width(_unit, tall, 2.4)
	var half := (wide * 0.5 + 34.0) * wiped
	var top := 52.0
	var bottom := 88.0
	var plate := PackedVector2Array([Vector2(-half + 8, top), Vector2(half + 8, top),
		Vector2(half - 8, bottom), Vector2(-half - 8, bottom)])
	draw_colored_polygon(plate, SIGNAL)
	plate.append(plate[0])
	draw_polyline(plate, INK, 2.0, true)
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var x := side * (half + 18.0 + i * 13.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x + 4, top), Vector2(x + 10, top),
				Vector2(x - 4, bottom), Vector2(x - 10, bottom)]), Color(SIGNAL, 0.8 - i * 0.25))
	var offsets := BlockLettering.lefts(_unit, tall, 2.4)
	var typed := int((_time - 0.66) / 0.035)
	for i in mini(typed, _unit.length()):
		BlockLettering.draw_letter(self, _unit[i], Vector2(-wide * 0.5 + offsets[i], top + 5.0), tall,
				CREAM, CREAM, INK, 2.0)
