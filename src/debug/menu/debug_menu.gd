class_name DebugMenu
extends CanvasLayer
## Modal of development tools, one tab per group. F1 opens it and pauses the game; F1, Esc or a
## click outside closes it. Only answers in debug builds.

signal opened

const PANEL := Color("#0b1120")
const EDGE := Color("#4f7fae")
const ACCENT := Color("#75e6ff")
const TEXT := Color("#e4f4ff")

var _root := Control.new()
var _tabs := TabContainer.new()
## Control to focus when a tab is shown, by tab.
var _focus: Dictionary[Control, Control] = {}


func _init() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = _theme()
	_root.visible = false
	add_child(_root)
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.05, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			close())
	_root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "DEBUG"
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var hint := Label.new()
	hint.text = "Arrows + Enter or click   ·   L1 / R1 tabs   ·   F1 / Esc to close"
	hint.add_theme_color_override("font_color", Color("#8a9bb0"))
	header.add_child(hint)
	# The dialog keeps the size of its biggest tab, whichever one is shown.
	_tabs.use_hidden_tabs_for_min_size = true
	column.add_child(_tabs)


## Adds a group of tools as a tab. `focus` receives the keyboard when the modal opens.
func add_tab(title: String, content: Control, focus: Control) -> void:
	content.name = title
	_tabs.add_child(content)
	_focus[content] = focus


func is_open() -> bool:
	return _root.visible


func open() -> void:
	_root.visible = true
	get_tree().paused = true
	var content := _tabs.get_current_tab_control()
	if content != null:
		_focus[content].grab_focus()
	opened.emit()


func close() -> void:
	_root.visible = false
	get_tree().paused = false


func _input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not event.is_pressed() or event.is_echo():
		return
	if event.is_action("debug_menu"):
		if is_open():
			close()
		# Not over the pause menu: closing this one would unpause under it.
		elif not get_tree().paused:
			open()
		get_viewport().set_input_as_handled()
	elif is_open() and event.is_action("back"):
		close()
		get_viewport().set_input_as_handled()
	elif is_open() and event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index in [
			JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
		var step := 1 if (event as InputEventJoypadButton).button_index == JOY_BUTTON_RIGHT_SHOULDER else -1
		_tabs.current_tab = posmod(_tabs.current_tab + step, _tabs.get_tab_count())
		_focus[_tabs.get_current_tab_control()].grab_focus()
		get_viewport().set_input_as_handled()


func _theme() -> Theme:
	var theme := Theme.new()
	theme.set_color("font_color", "Label", TEXT)
	theme.set_stylebox("panel", "PanelContainer", _box(PANEL, EDGE, 2, 24))
	theme.set_stylebox("panel", "TabContainer", _box(Color.TRANSPARENT, Color.TRANSPARENT, 0, 12))
	var tabs := {"tab_selected": _box(Color("#26384e"), ACCENT, 1, 10), "tab_unselected": _box(PANEL, EDGE, 1, 10),
		"tab_hovered": _box(Color("#1b2942"), EDGE, 1, 10)}
	for state: String in tabs:
		var tab: StyleBoxFlat = tabs[state]
		tab.set_corner_radius_all(0)
		theme.set_stylebox(state, "TabContainer", tab)
	theme.set_constant("tab_separation", "TabContainer", 6)
	theme.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	theme.set_color("font_selected_color", "TabContainer", ACCENT)
	theme.set_stylebox("normal", "Button", _box(Color("#131c2f"), Color("#26384e"), 2, 8))
	theme.set_stylebox("hover", "Button", _box(Color("#1b2942"), EDGE, 2, 8))
	theme.set_stylebox("pressed", "Button", _box(Color("#26384e"), ACCENT, 2, 8))
	theme.set_stylebox("focus", "Button", _box(Color.TRANSPARENT, ACCENT, 3, 8))
	return theme


static func _box(fill: Color, border: Color, width: int, margin: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(width)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(margin)
	return box
