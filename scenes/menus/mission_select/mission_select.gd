extends Control
## Stage select: four missions above and four below, and between them Hope, a map of the surface and
## a preview of the chosen one. They are played in any order.

const ROW := 4
const GAP := 16
const MIDDLE := 300.0
const HOPE_WIDTH := 220.0
const PREVIEW_WIDTH := 400.0
const TITLE_HEIGHT := 24.0
## Seconds of the flash that confirms a mission.
const FLASH := 0.45
const MUSIC := preload("res://scenes/menus/title/music.ogg")

var _tiles: Array[MissionTile] = []
var _map: MapPanel
var _preview := PreviewPanel.new()
var _flash := ColorRect.new()
var _chosen: MissionTile
var _leaving := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = PauseStyle.theme()
	_build_background()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", GAP)
	center.add_child(column)
	for mission in ConfigService.missions:
		var tile := MissionTile.new(mission)
		tile.focus_entered.connect(_describe.bind(tile))
		tile.pressed.connect(_choose.bind(tile))
		_tiles.append(tile)
	column.add_child(_row(0))
	column.add_child(_middle())
	column.add_child(_row(ROW))
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_flash)
	_link_tiles()
	StageMusic.start(self, MUSIC, ConfigService.title_music_db)
	if not _tiles.is_empty():
		_tiles[0].grab_focus()
	_build_debug_menu()


## F1 here too, to get back to a stage.
func _build_debug_menu() -> void:
	var menu := DebugMenu.new()
	StagePicker.add_to(menu)
	# Closing it hands the keyboard back to the tiles.
	menu.closed.connect(func() -> void:
		if _chosen != null:
			_chosen.grab_focus())
	add_child(menu)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and not _leaving:
		get_viewport().set_input_as_handled()
		SceneRouter.go_to_title()


func _build_background() -> void:
	add_child(preload("res://scenes/menus/mission_select/background/workshop.gd").new())


func _row(first: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for tile in _tiles.slice(first, first + ROW):
		row.add_child(tile)
	return row


func _middle() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.custom_minimum_size = Vector2(MissionTile.SIZE.x * ROW + GAP * (ROW - 1), MIDDLE)
	var stand := HopeStand.new()
	stand.custom_minimum_size.x = HOPE_WIDTH
	row.add_child(stand)
	var board := VBoxContainer.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.add_theme_constant_override("separation", 8)
	row.add_child(board)
	board.add_child(_heading())
	_map = MapPanel.new(ConfigService.missions)
	_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.add_child(_map)
	_preview.custom_minimum_size.x = PREVIEW_WIDTH
	row.add_child(_preview)
	return row


func _heading() -> Control:
	var heading := Control.new()
	heading.custom_minimum_size.y = TITLE_HEIGHT
	heading.draw.connect(func() -> void:
		var text := "STAGE SELECT"
		var at := Vector2((heading.size.x - BlockLettering.width(text, TITLE_HEIGHT)) / 2.0, 0)
		BlockLettering.draw_text(heading, text, at, TITLE_HEIGHT, PauseStyle.TEXT, PauseStyle.ACCENT))
	return heading


## Left and right go round a row; up and down change rows.
func _link_tiles() -> void:
	for i in _tiles.size():
		var tile := _tiles[i]
		var row_start := i - i % ROW
		var count := mini(ROW, _tiles.size() - row_start)
		var other := _tiles[(i + ROW) % _tiles.size()]
		tile.focus_neighbor_left = tile.get_path_to(_tiles[row_start + posmod(i - row_start - 1, count)])
		tile.focus_neighbor_right = tile.get_path_to(_tiles[row_start + (i - row_start + 1) % count])
		tile.focus_neighbor_top = tile.get_path_to(other)
		tile.focus_neighbor_bottom = tile.get_path_to(other)


func _describe(tile: MissionTile) -> void:
	_chosen = tile
	_map.show_mission(tile.mission)
	_preview.show_mission(tile.mission, tile.art)


## Flashes the screen and opens the stage.
func _choose(tile: MissionTile) -> void:
	if _leaving:
		return
	if not tile.mission.built():
		_preview.notify("UNDER CONSTRUCTION")
		return
	_leaving = true
	var tween := create_tween()
	for i in 2:
		tween.tween_property(_flash, "color:a", 0.8, FLASH / 4.0)
		tween.tween_property(_flash, "color:a", 0.0, FLASH / 4.0)
	tween.tween_callback(SceneRouter.go_to.bind(tile.mission.scene))
