class_name ReadyBanner
extends Control
## READY slams in between two sets of arrows, blinks, and folds into a line as control is given.

const TEXT := "READY"
const HEIGHT := 72.0
const CENTER_Y := 240.0
const FOLD_TIME := 0.16

const INK := Color("#070b15")
const ICE := Color("#ffffff")
const AMBER := Color("#ffbf70")
const RUST := Color("#e07a2c")

var _time := 0.0
var _duration := 1.0
var _blink_rate := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func advance(time: float, duration: float, blink_rate: float) -> void:
	_time = time
	_duration = duration
	_blink_rate = blink_rate
	queue_redraw()


func _draw() -> void:
	if _time <= 0.0:
		return
	var folding := clampf((_time - _duration + FOLD_TIME) / FOLD_TIME, 0.0, 1.0)
	var slam := pow(1.0 - clampf(_time / 0.16, 0.0, 1.0), 2.0)
	var lit := int(_time * _blink_rate * 2.0) % 2 == 0
	var center := Vector2(size.x * 0.5, CENTER_Y)
	draw_set_transform(center, 0.0, Vector2(1.0 + slam * 0.5 + folding * 0.5, (1.0 + slam * 0.5) * (1.0 - folding * 0.94)))

	var wide := BlockLettering.width(TEXT, HEIGHT, 2.0)
	var reach := wide * 0.5 + 150.0
	for y: float in [-52.0, 52.0]:
		draw_polyline_colors(PackedVector2Array([Vector2(-reach, y), Vector2(0, y), Vector2(reach, y)]),
				PackedColorArray([Color(AMBER, 0.0), AMBER, Color(AMBER, 0.0)]), 2.0, true)

	var at := Vector2(-wide * 0.5, -HEIGHT * 0.5)
	BlockLettering.draw_text(self, TEXT, at + Vector2(0, 6), HEIGHT, RUST.darkened(0.35), RUST.darkened(0.35), INK, 5.0, 2.0)
	BlockLettering.draw_text(self, TEXT, at, HEIGHT, ICE if lit else AMBER.lightened(0.2), AMBER if lit else RUST, INK, 3.0, 2.0)

	# Arrows closing on the word, lit one after another.
	var closing := slam * 140.0
	for side: float in [-1.0, 1.0]:
		for i in 3:
			var x := side * (wide * 0.5 + 34.0 + i * 24.0 + closing)
			var glow := 0.25 + 0.75 * pow(0.5 + 0.5 * cos(_time * TAU * 2.5 + i * 1.8), 2.0)
			draw_polyline(PackedVector2Array([Vector2(x + side * 14, -26), Vector2(x, 0), Vector2(x + side * 14, 26)]),
					Color(AMBER, glow), 8.0, true)
	if folding > 0.0:
		draw_rect(Rect2(-reach, -5, reach * 2.0, 10), Color(ICE, folding))
