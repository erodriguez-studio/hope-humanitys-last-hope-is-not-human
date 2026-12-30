class_name PauseMenu
extends CanvasLayer
## Pause screen of a stage: Hope, the stage and the Upgrade Chips. Esc or Start opens and closes it.
## It does not open while something else already holds the game paused.

signal opened

var hope := PauseHopePanel.new()
var stage: PauseStagePanel
var chips: PauseChipsPanel
var _root := Control.new()
var _resume := Button.new()


func _init(definition: PauseStageDefinition, chip_list: Array[ChipDefinition]) -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	stage = PauseStagePanel.new(definition)
	chips = PauseChipsPanel.new(chip_list)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = PauseStyle.theme()
	_root.visible = false
	add_child(_root)
	var shade := ColorRect.new()
	shade.color = Color(PauseStyle.PANEL, 0.90)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)
	var screen := MarginContainer.new()
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "top", "right", "bottom"]:
		screen.add_theme_constant_override("margin_" + side, 24)
	_root.add_child(screen)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	screen.add_child(layout)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	layout.add_child(actions)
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


func is_open() -> bool:
	return _root.visible


func open() -> void:
	if is_open() or get_tree().paused:
		return
	get_tree().paused = true
	_root.visible = true
	_resume.grab_focus()
	opened.emit()


func close() -> void:
	if not is_open():
		return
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
