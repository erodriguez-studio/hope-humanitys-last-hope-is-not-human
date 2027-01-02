extends VBoxContainer
## Bosses tab of the lab's menu: every boss that is built, each with a list to choose what it fights with:
## all its attacks or only one. The name lit is the boss in the room.

## A fight was picked; `attack` is the only one it uses, as its visual numbers them, or -1 for all.
signal picked(unit: Dictionary, stage: String, attack: int)
## The list of the boss in the room changed: it goes on fighting, with this attack.
signal attack_changed(attack: int)

const COLUMNS := 2
const COLUMN := 430.0
## Width of the list of attacks, inside the button.
const ATTACKS := 160.0
const HEIGHT := 40.0

## The button that takes the keyboard when the tab is shown.
var first: Button

var _grid := GridContainer.new()
## One for all the bosses: a single fight is on at a time.
var _group := ButtonGroup.new()


func _init() -> void:
	add_theme_constant_override("separation", 8)
	add_child(DebugMenu.section("Fight a boss"))
	_grid.columns = COLUMNS
	_grid.add_theme_constant_override("h_separation", 16)
	_grid.add_theme_constant_override("v_separation", 8)
	add_child(_grid)
	_add_boss(BossCatalog.STAGE_00["name"], BossCatalog.STAGE_00, "00")
	var seen: PackedStringArray = []
	for index in range(1, 12):
		var stage := "%02d" % index
		var unit := BossCatalog.unit_of(stage)
		if unit.is_empty() or unit["unit"] in seen:
			continue
		seen.append(unit["unit"])
		_add_boss(unit["name"], unit, stage)
	_add_boss("CHORUS FINAL", BossCatalog.FINAL_FORM, "11")


## No boss in the room: nothing is lit.
func clear() -> void:
	var lit := _group.get_pressed_button()
	if lit != null:
		lit.set_pressed_no_signal(false)


func _add_boss(title: String, unit: Dictionary, stage: String) -> void:
	var fight := Button.new()
	fight.text = "%s   %s" % [stage, title]
	fight.toggle_mode = true
	fight.button_group = _group
	fight.custom_minimum_size = Vector2(COLUMN, HEIGHT)
	fight.alignment = HORIZONTAL_ALIGNMENT_LEFT
	fight.add_theme_color_override("font_pressed_color", DebugMenu.ACCENT)
	fight.add_theme_color_override("font_hover_pressed_color", DebugMenu.ACCENT)
	_grid.add_child(fight)
	var attacks := _attack_list(unit["unit"])
	fight.add_child(attacks)
	fight.focus_neighbor_right = ^"Attacks"
	attacks.focus_neighbor_left = ^".."
	# The first of the list is all of them.
	fight.pressed.connect(func() -> void: picked.emit(unit, stage, attacks.selected - 1))
	attacks.item_selected.connect(func(index: int) -> void:
		if fight.button_pressed:
			attack_changed.emit(index - 1))
	if first == null:
		first = fight


## The list at the right end of a boss's button, with no box of its own. It only chooses: the button
## starts the fight, unless that boss is already in the room.
func _attack_list(unit: String) -> OptionButton:
	var list := OptionButton.new()
	list.name = "Attacks"
	list.fit_to_longest_item = false
	list.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	list.offset_left = -ATTACKS
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		list.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	# With no box, its color tells it is the one under the mouse or the keyboard.
	for state: String in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		list.add_theme_color_override(state, DebugMenu.ACCENT)
	list.add_item("Normal")
	for attack in BossCatalog.attack_names(unit):
		list.add_item(attack)
	return list
