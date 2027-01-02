class_name PauseChipsPanel
extends PanelContainer
## The eight Upgrade Chips in two rows, with what the focused one will do.

const HINT := "Defeat the eight main bosses to recover their chips."
const COMPLETE_HINT := "All chips recovered. Select one to see what it does."

var slots: Array[PauseChipSlot] = []
var _detail := PauseStyle.label(HINT, 15, PauseStyle.TEXT)
var _title := PauseStyle.label("", 14, PauseStyle.ACCENT)


func _init(chips: Array[ChipDefinition]) -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	column.add_child(_title)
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
	refresh()


## Shows which chips are on now; they can change while the stage runs.
func refresh() -> void:
	for slot in slots:
		slot.unlocked = ChipLoadout.has(slot.chip.id)
		slot.queue_redraw()
	_title.text = "UPGRADE CHIPS      %d / %d" % [_unlocked_count(), slots.size()]
	_clear_detail()


func _unlocked_count() -> int:
	return slots.filter(func(slot: PauseChipSlot) -> bool: return slot.unlocked).size()


func _describe(chip: ChipDefinition) -> void:
	var state := "ACTIVE" if ChipLoadout.has(chip.id) else "LOCKED"
	_detail.text = "%s   /   %s     %s" % [chip.name.to_upper(), state, chip.description]


func _clear_detail() -> void:
	_detail.text = COMPLETE_HINT if _unlocked_count() == slots.size() else HINT
