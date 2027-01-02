extends TextureRect
## The workshop is a single plate behind the live stage selection controls.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture = preload("res://scenes/menus/mission_select/background/workshop.png")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var settings := CsvTableLoader.load_values("res://gamedata/menus/mission_select/background/workshop.csv", [
		ColumnSpec.number("brightness"), ColumnSpec.number("lamp_dip"),
		ColumnSpec.number("fan_rpm"), ColumnSpec.number("dust_seconds", 0.1)
	], ConfigService.errors)
	if settings.is_empty():
		return
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scenes/menus/mission_select/background/workshop.gdshader")
	for key in ["brightness", "lamp_dip", "fan_rpm"]:
		paint.set_shader_parameter(key, settings[key])
	material = paint
	add_child(preload("res://scenes/menus/title/background/dust/motes.gd").new(settings["dust_seconds"]))
