extends VBoxContainer
## Enemies tab of the lab's menu: which ones are in the room.

signal enemy_added(kind: String)
signal mix_requested
signal respawn_requested
signal clear_requested
signal play_requested
signal exit_requested

## Least size of an enemy button; a row of them fills the width.
const ENEMY := Vector2(160, 40)
const COLUMNS := 5

## The button that takes the keyboard when the menu opens.
var first: Button

var _summary := Label.new()


func _init() -> void:
	add_theme_constant_override("separation", 12)
	add_child(_enemies())
	# Leaving and playing stay at the bottom of the dialog.
	var space := Control.new()
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(space)
	add_child(HSeparator.new())
	var footer := HBoxContainer.new()
	add_child(footer)
	footer.add_child(_button("Exit lab", exit_requested.emit))
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(gap)
	var play := _button("Play", play_requested.emit)
	play.custom_minimum_size.x = ENEMY.x
	DebugMenu.highlight(play)
	footer.add_child(play)
	show_roster([])


## Adding enemies, and what is in the room now.
func _enemies() -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	column.add_child(DebugMenu.section("Add enemies"))
	first = _button("4 mixed enemies", mix_requested.emit)
	column.add_child(first)
	var kinds := GridContainer.new()
	kinds.columns = COLUMNS
	kinds.add_theme_constant_override("h_separation", 6)
	kinds.add_theme_constant_override("v_separation", 6)
	for kind in EnemyPlacement.KINDS:
		var button := _button("+ " + kind.capitalize(), enemy_added.emit.bind(kind))
		button.custom_minimum_size = ENEMY
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kinds.add_child(button)
	column.add_child(kinds)
	column.add_child(HSeparator.new())
	column.add_child(DebugMenu.section("In the room"))
	# Two lines are held, so a full room does not push the buttons down.
	_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_summary.custom_minimum_size = Vector2(ENEMY.x * 3.0, 48)
	column.add_child(_summary)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	actions.add_child(_button("Respawn all", respawn_requested.emit))
	actions.add_child(_button("Clear", clear_requested.emit))
	column.add_child(actions)
	return column


func show_roster(roster: Array[String]) -> void:
	var names: PackedStringArray = []
	for kind in EnemyPlacement.KINDS:
		var count := roster.count(kind)
		if count > 0:
			names.append("%s × %d" % [kind.capitalize(), count])
	_summary.text = "No enemies" if names.is_empty() else ", ".join(names)


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(130, 40)
	button.pressed.connect(action)
	return button
