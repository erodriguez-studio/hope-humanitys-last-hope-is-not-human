class_name ChipPicker
extends VBoxContainer
## A switch for each Upgrade Chip, to try it without its boss, under one that turns them all on or off.

## Width of each of the two columns of chips.
const COLUMN := 430.0

var first: CheckButton

var _all := CheckButton.new()
var _switches: Dictionary[String, CheckButton] = {}
var _player: Player


func _init(player: Player) -> void:
	_player = player
	add_theme_constant_override("separation", 12)
	_all.text = "Enable all"
	_all.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_all.toggled.connect(func(on: bool) -> void:
		_apply(_switches.keys(), on))
	add_child(_all)
	first = _all
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	add_child(grid)
	for chip: ChipDefinition in ConfigService.chips:
		var button := CheckButton.new()
		button.text = "%s\n%s" % [chip.name, chip.description]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.x = COLUMN
		button.add_theme_color_override("font_pressed_color", chip.color)
		button.add_theme_color_override("font_hover_pressed_color", chip.color)
		button.set_pressed_no_signal(ChipLoadout.has(chip.id))
		button.toggled.connect(func(on: bool) -> void:
			_apply([chip.id], on))
		grid.add_child(button)
		_switches[chip.id] = button
	_sync_all()


func _apply(ids: Array, on: bool) -> void:
	var before := ChipLoadout.max_health()
	for id: String in ids:
		ChipLoadout.set_active(id, on)
		_switches[id].set_pressed_no_signal(on)
	# The health a chip adds is given at once, and taken back with it.
	_player.refresh_chips(before)
	_sync_all()


## The top switch shows on only while every chip is.
func _sync_all() -> void:
	_all.set_pressed_no_signal(_switches.keys().all(ChipLoadout.has))


static func add_to(menu: DebugMenu, player: Player) -> void:
	var picker := ChipPicker.new(player)
	menu.add_tab("Chips", picker, picker.first)
