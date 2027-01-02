extends Control
## After a main boss: Hope beside the Upgrade Chip it left, and what the chip does. The first press
## shows everything at once; the next one goes on to the stage select.

const Backdrop := preload("widgets/award_backdrop.gd")
const Emblem := preload("widgets/chip_emblem.gd")
const BlockLine := preload("widgets/block_line.gd")
const FOLDER := "res://gamedata/menus/chip_award/"
const FRAME := Vector2(1280, 720)
const TEXT_X := 590.0
const TEXT_WIDTH := 600.0

## The chip to show, set by SceneRouter before the scene opens.
static var chip_id := "phase"

var _chip: ChipDefinition
var _values := {}
var _content := Control.new()
var _reveal: Tween
var _leaving := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_chip = ConfigService.chip(chip_id)
	var schema: Array[ColumnSpec] = []
	for key: String in ["title_at", "chip_at", "name_at", "text_at", "prompt_at"]:
		schema.append(ColumnSpec.number(key))
	schema.append(ColumnSpec.number("fade_time", 0.05))
	var errors: PackedStringArray = []
	_values = CsvTableLoader.load_values(FOLDER + "chip_award.csv", schema, errors)
	var explanation := _explanation(errors)
	for message in errors:
		push_error("Configuration error: " + message)
	if _chip == null or _values.is_empty() or explanation.is_empty():
		_leave()
		return
	add_child(Backdrop.new(_chip.color))
	_content.custom_minimum_size = FRAME
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.add_child(_content)
	_build(explanation)


func _explanation(errors: PackedStringArray) -> Dictionary:
	var columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("effect"), ColumnSpec.text("use")]
	for row in CsvTableLoader.load_table(FOLDER + "explanations.csv", columns, errors):
		if row["id"] == chip_id:
			return row
	errors.append("explanations.csv: no row for '%s'." % chip_id)
	return {}


func _build(explanation: Dictionary) -> void:
	var stand := HopeStand.new()
	stand.state = HopeVisual.State.VICTORY
	stand.facing = 0.0
	stand.frame(1.08, 5.2)
	stand.position = Vector2(20, 20)
	stand.size = Vector2(540, 680)
	_content.add_child(stand)
	_reveal = create_tween().set_parallel()
	_show(BlockLine.new("Chip acquired", 30.0, TEXT_WIDTH, PauseStyle.ACCENT), Vector2(TEXT_X, 92), "title_at")
	var emblem := Emblem.new(_chip)
	_show(emblem, Vector2(TEXT_X, 158), "chip_at")
	emblem.scale = Vector2.ONE * 1.6
	_reveal.tween_property(emblem, "scale", Vector2.ONE, _values["fade_time"]).set_delay(_values["chip_at"]) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	_show(BlockLine.new(_chip.name, 58.0, TEXT_WIDTH - Emblem.SIDE - 34.0, _chip.color),
		Vector2(TEXT_X + Emblem.SIDE + 34.0, 217), "name_at")
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = TEXT_WIDTH
	column.add_theme_constant_override("separation", 8)
	_section(column, "WHAT IT DOES", explanation["effect"])
	var gap := Control.new()
	gap.custom_minimum_size.y = 10
	column.add_child(gap)
	_section(column, "HOW TO USE IT", explanation["use"])
	_show(column, Vector2(TEXT_X, 372), "text_at")
	_show(PauseStyle.label("SPACE / A   CONTINUE", 16, PauseStyle.MUTED), Vector2(TEXT_X, 638), "prompt_at")


func _section(column: VBoxContainer, heading: String, text: String) -> void:
	column.add_child(PauseStyle.label(heading, 15, _chip.color))
	var body := PauseStyle.label(text, 22)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.x = TEXT_WIDTH
	# The face of large labels is for titles.
	body.remove_theme_font_override("font")
	column.add_child(body)


## Places a part and fades it in at its moment.
func _show(part: Control, at: Vector2, moment: String) -> void:
	part.position = at
	part.modulate.a = 0.0
	_content.add_child(part)
	_reveal.tween_property(part, "modulate:a", 1.0, _values["fade_time"]).set_delay(_values[moment])


func _unhandled_input(event: InputEvent) -> void:
	if _leaving or event.is_echo():
		return
	var pressed := event is InputEventMouseButton and event.is_pressed()
	for action: StringName in [&"ui_accept", &"jump", &"shoot", &"back"]:
		pressed = pressed or event.is_action_pressed(action)
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if _reveal != null and _reveal.is_running():
		# Past the end of every fade.
		_reveal.custom_step(60.0)
	else:
		_leave()


func _leave() -> void:
	_leaving = true
	SceneRouter.show_mission_select()
