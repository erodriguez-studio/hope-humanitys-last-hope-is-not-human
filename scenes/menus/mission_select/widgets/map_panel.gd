class_name MapPanel
extends Control
## Hologram of the surface: where each mission is, with the chosen one called out.

const HOLO := Color("#46e87a")
const BACK := Color("#04140f")
const CELL := 24.0
## Abstract landmasses, 0 to 1 across the map.
const LANDS: Array = [
	[0.06, 0.20, 0.20, 0.10, 0.38, 0.12, 0.42, 0.30, 0.30, 0.38, 0.33, 0.52, 0.22, 0.60, 0.09, 0.48],
	[0.17, 0.64, 0.30, 0.56, 0.50, 0.42, 0.55, 0.60, 0.40, 0.70, 0.34, 0.86, 0.20, 0.82],
	[0.50, 0.20, 0.64, 0.12, 0.76, 0.24, 0.92, 0.22, 0.95, 0.44, 0.80, 0.48, 0.70, 0.36, 0.58, 0.40],
	[0.60, 0.60, 0.74, 0.54, 0.80, 0.66, 0.95, 0.64, 0.93, 0.86, 0.72, 0.88, 0.62, 0.78],
]

var _missions: Array[MissionDefinition]
var _chosen: MissionDefinition
var _time := 0.0


func _init(missions: Array[MissionDefinition]) -> void:
	_missions = missions
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_mission(mission: MissionDefinition) -> void:
	_chosen = mission
	_time = 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	SelectFrame.draw(self, size, PlayerHud.STEEL)
	draw_colored_polygon(SelectFrame.outline(size, SelectFrame.WIDTH), BACK)
	var area := Rect2(Vector2.ONE * SelectFrame.WIDTH, size - Vector2.ONE * SelectFrame.WIDTH * 2)
	for i in range(1, ceili(area.size.x / CELL)):
		var x := area.position.x + i * CELL
		draw_line(Vector2(x, area.position.y), Vector2(x, area.end.y), Color(HOLO, 0.14))
	for i in range(1, ceili(area.size.y / CELL)):
		var y := area.position.y + i * CELL
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), Color(HOLO, 0.14))
	var map := area.grow(-10)
	for land: Array in LANDS:
		var points := PackedVector2Array()
		for i in range(0, land.size(), 2):
			points.append(map.position + Vector2(land[i], land[i + 1]) * map.size)
		draw_colored_polygon(points, Color(HOLO, 0.22))
		points.append(points[0])
		draw_polyline(points, Color(HOLO, 0.8), 1.5, true)
	# A scan line sweeping down.
	var scan := area.position.y + fmod(_time * 60.0, area.size.y)
	draw_rect(Rect2(area.position.x, scan, area.size.x, 2), Color(HOLO, 0.25))
	var font := get_theme_default_font()
	for mission in _missions:
		var at := map.position + mission.map_position * map.size
		var chosen := mission == _chosen
		var color := mission.color if chosen else HOLO
		draw_circle(at, 6.0 if chosen else 4.0, color)
		if chosen:
			draw_arc(at, 9.0 + fmod(_time * 22.0, 12.0), 0, TAU, 32, color, 2.0, true)
		# Its number in a callout box above it.
		var box := Rect2(at + Vector2(10, -30), Vector2(34, 20))
		draw_line(at, box.position + Vector2(0, box.size.y), Color(color, 0.9), 1.0, true)
		draw_rect(box, color if chosen else BACK)
		draw_rect(box, color, false, 1.5)
		draw_string(font, box.position + Vector2(0, 15), mission.code.get_slice(" ", 1), HORIZONTAL_ALIGNMENT_CENTER,
			box.size.x, 14, BACK if chosen else HOLO)
