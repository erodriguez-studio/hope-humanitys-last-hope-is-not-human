class_name PauseMenu
extends CanvasLayer
## Pause screen of a stage: Hope, the stage and the Upgrade Chips. Esc or Start opens and closes it.
## It does not open while something else already holds the game paused.

signal opened

var hope: PauseHopePanel
var _screen := MarginContainer.new()
var _opening: Tween
var _seconds: float
var stage: PauseStagePanel
var chips: PauseChipsPanel
var _root := Control.new()
var _resume := Button.new()


func _init(definition: PauseStageDefinition, chip_list: Array[ChipDefinition]) -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	var settings := CsvTableLoader.load_values("res://gamedata/stages/pause/diagnostics/display.csv", [
		ColumnSpec.number("opening_seconds"), ColumnSpec.number("scan_seconds", 0.1),
		ColumnSpec.number("blur_lod"), ColumnSpec.number("brightness")
	], ConfigService.errors)
	_seconds = settings["opening_seconds"]
	hope = PauseHopePanel.new(settings["scan_seconds"])
	stage = PauseStagePanel.new(definition)
	chips = PauseChipsPanel.new(chip_list)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = PauseStyle.theme()
	_root.theme.set_stylebox("panel", "PanelContainer", PauseStyle.box(
			Color("#101923cf"), Color("#796c60"), 1, 14))
	_root.visible = false
	add_child(_root)
	var shade := ColorRect.new()
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://scenes/stages/pause/diagnostics/glass.gdshader")
	glass.set_shader_parameter("brightness", settings["brightness"])
	glass.set_shader_parameter("blur_lod", settings["blur_lod"])
	shade.material = glass
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "top", "right", "bottom"]:
		_screen.add_theme_constant_override("margin_" + side, 44)
	_root.add_child(_screen)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	_screen.add_child(layout)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	var heading := PauseStyle.label("II   PAUSED", 28, PauseStyle.ACCENT)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(heading)
	_resume.text = "RESUME"
	_resume.pressed.connect(close)
	var title := Button.new()
	title.text = "QUIT TO TITLE"
	title.pressed.connect(func() -> void:
		close()
		SceneRouter.go_to_title())
	for button: Button in [_resume, title]:
		button.custom_minimum_size.x = 180
		actions.add_child(button)
	# Hope stands down the left side; the stage and the chips lie across the rest.
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(columns)
	columns.add_child(hope)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 16)
	columns.add_child(rows)
	rows.add_child(stage)
	rows.add_child(chips)
	layout.add_child(actions)
	var frame := NinePatchRect.new()
	frame.texture = preload("res://scenes/stages/pause/diagnostics/frame.png")
	frame.draw_center = false
	frame.patch_margin_left = 404
	frame.patch_margin_right = 404
	frame.patch_margin_top = 230
	frame.patch_margin_bottom = 230
	frame.scale = Vector2.ONE * 0.42
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(frame)
	var fit := func() -> void: frame.size = _root.size / frame.scale
	_root.resized.connect(fit)
	fit.call()


func is_open() -> bool:
	return _root.visible


func open() -> void:
	if is_open() or get_tree().paused:
		return
	get_tree().paused = true
	_root.visible = true
	_screen.pivot_offset = _root.size * 0.5
	_screen.scale = Vector2(1.0, 0.8)
	_screen.modulate.a = 0.0
	_opening = create_tween().set_parallel().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_opening.set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	_opening.tween_property(_screen, "scale", Vector2.ONE, _seconds)
	_opening.tween_property(_screen, "modulate:a", 1.0, _seconds)
	chips.refresh()
	_resume.grab_focus()
	opened.emit()


func close() -> void:
	if not is_open():
		return
	_opening.kill()
	_root.visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("back"):
		return
	if is_open():
		close()
	else:
		open()
	get_viewport().set_input_as_handled()
