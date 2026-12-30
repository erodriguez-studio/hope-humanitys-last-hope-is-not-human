class_name PauseChipsPanel
extends PanelContainer
## The eight Upgrade Chips in two rows, with what the focused one will do.

const HINT := "Defeat the eight main bosses to recover their chips."

var slots: Array[PauseChipSlot] = []
var _detail := PauseStyle.label(HINT, 15, PauseStyle.TEXT)


func _init(chips: Array[ChipDefinition]) -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	column.add_child(PauseStyle.label("UPGRADE CHIPS      0 / %d" % chips.size(), 14, PauseStyle.ACCENT))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	column.add_child(grid)
	for chip in chips:
		var slot := PauseChipSlot.new(chip)
		slot.mouse_entered.connect(slot.grab_focus)
		slot.focus_entered.connect(_describe.bind(chip))
		slot.focus_exited.connect(_clear_detail)
		grid.add_child(slot)
		slots.append(slot)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_detail)


func _describe(chip: ChipDefinition) -> void:
	_detail.text = "%s   /   LOCKED     %s" % [chip.name.to_upper(), chip.description]


func _clear_detail() -> void:
	_detail.text = HINT
