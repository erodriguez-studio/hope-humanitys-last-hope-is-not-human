extends VBoxContainer
## Options tab of the lab's menu: how the test is run.

## Width of each of the two columns, as in the chips tab.
const COLUMN := 430.0

var attack := CheckButton.new()
var invulnerable := CheckButton.new()
var no_cooldown := CheckButton.new()


func _init() -> void:
	add_theme_constant_override("separation", 8)
	add_child(DebugMenu.section("Options"))
	# Filled row by row: a new option goes at the end of the list.
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	add_child(grid)
	attack.text = "Enemies attack\nOff: they stand still, harmless"
	invulnerable.text = "Hope cannot be hurt\nHits do no damage"
	no_cooldown.text = "Remove cooldown\nEvery ability, at once"
	for option: CheckButton in [attack, invulnerable, no_cooldown]:
		option.alignment = HORIZONTAL_ALIGNMENT_LEFT
		option.custom_minimum_size.x = COLUMN
		grid.add_child(option)
