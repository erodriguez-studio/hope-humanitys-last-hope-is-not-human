class_name ModelRoster
extends Control
## Full screen list of the models, grouped by category, to pick the one to view.

signal model_chosen(entry: Dictionary)
signal closed

const COLUMNS := 4

var _buttons := {}


## `available` are the ids that can be chosen; the others are listed as not built.
func _init(entries: Array[Dictionary], available: Array) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.04, 0.045, 0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var page := VBoxContainer.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.offset_left = 64
	page.offset_top = 48
	page.offset_right = -64
	page.offset_bottom = -32
	page.add_theme_constant_override("separation", 16)
	add_child(page)
	var header := HBoxContainer.new()
	var title := ViewerWidgets.label("SELECT MODEL", 40)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	header.add_child(ViewerWidgets.button("Close", closed.emit))
	page.add_child(header)
	var rule := ColorRect.new()
	rule.color = ViewerWidgets.ACCENT
	rule.custom_minimum_size.y = 2
	page.add_child(rule)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	page.add_child(scroll)
	var sections := VBoxContainer.new()
	sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sections.add_theme_constant_override("separation", 8)
	scroll.add_child(sections)
	var grids := {}
	var group := ButtonGroup.new()
	for entry in entries:
		var category: String = entry["category"]
		if not grids.has(category):
			sections.add_child(ViewerWidgets.label(category.to_upper(), 20, ViewerWidgets.ACCENT))
			var grid := GridContainer.new()
			grid.columns = COLUMNS
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			sections.add_child(grid)
			grids[category] = grid
		var built := available.has(entry["id"])
		var button := ViewerWidgets.button("%s\n%s" % [entry["name"], entry["role"] if built else "Not built yet"],
			model_chosen.emit.bind(entry), group)
		button.disabled = not built
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 72
		grids[category].add_child(button)
		_buttons[entry["id"]] = button


## Shows the list with the model being viewed marked and focused.
func open(current: String) -> void:
	show()
	_buttons[current].set_pressed_no_signal(true)
	_buttons[current].grab_focus()
