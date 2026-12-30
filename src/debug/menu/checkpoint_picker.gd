class_name CheckpointPicker
extends GridContainer
## Debug tab with a text row per checkpoint: its zone, its name and roughly how far into the stage it is.

signal picked(index: int)

const ROW := Vector2(560, 36)

var cards: Array[Button] = []


func _init(checkpoints: Array[CheckpointDefinition]) -> void:
	add_theme_constant_override("v_separation", 6)
	for index in checkpoints.size():
		var card := _card(checkpoints[index])
		card.pressed.connect(picked.emit.bind(index))
		add_child(card)
		cards.append(card)


## Marks the checkpoint Hope is at.
func set_current(index: int) -> void:
	for i in cards.size():
		(cards[i].get_node("Content/Zone") as Label).modulate = Color("#ffbf70") if i == index else Color("#75e6ff")
		(cards[i].get_node("Content/Here") as Label).modulate.a = 1.0 if i == index else 0.0


func _card(checkpoint: CheckpointDefinition) -> Button:
	var card := Button.new()
	card.custom_minimum_size = ROW
	var content := HBoxContainer.new()
	content.name = "Content"
	content.add_theme_constant_override("separation", 12)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 8)
	card.add_child(content)
	var zone := _label("Zone", checkpoint.zone.to_upper(), 12)
	zone.custom_minimum_size.x = 150
	content.add_child(zone)
	var title := _label("Title", checkpoint.name, 16)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(title)
	content.add_child(_label("Here", "YOU ARE HERE", 12, Color("#ffbf70")))
	var place := _label("Place", "≈ %d m" % (roundi(checkpoint.position.x / 10.0) * 10), 14, Color("#8a9bb0"))
	place.custom_minimum_size.x = 64
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	content.add_child(place)
	return card


func _label(node_name: String, text: String, font_size: int, color := Color.TRANSPARENT) -> Label:
	var label := Label.new()
	label.name = node_name
	label.text = text
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	if color.a > 0.0:
		label.add_theme_color_override("font_color", color)
	return label
