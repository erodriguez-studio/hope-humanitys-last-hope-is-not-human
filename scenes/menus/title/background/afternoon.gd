extends CanvasLayer
## Painted skyline behind the title's live 3D model.

func _ready() -> void:
	layer = -1
	var art := TextureRect.new()
	art.texture = preload("res://scenes/menus/title/background/afternoon.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var settings := CsvTableLoader.load_values("res://gamedata/menus/title/background/afternoon.csv", [
		ColumnSpec.number("menu_shade"), ColumnSpec.number("menu_gray"), ColumnSpec.number("ground_shade"),
		ColumnSpec.number("left_boot"), ColumnSpec.number("right_boot"), ColumnSpec.number("sole_height"),
		ColumnSpec.number("zoom_peak", 1.0), ColumnSpec.number("zoom_seconds", 0.1)
	], ConfigService.errors)
	if settings.is_empty():
		return
	var peak: float = settings["zoom_peak"]
	var half_cycle: float = settings["zoom_seconds"] / 2.0
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scenes/menus/title/background/afternoon.gdshader")
	for key in ["menu_shade", "menu_gray", "ground_shade", "left_boot", "right_boot", "sole_height"]:
		paint.set_shader_parameter(key, settings[key])
	art.material = paint
	add_child(preload("res://scenes/menus/title/background/dust/motes.gd").new(settings["zoom_seconds"]))
	if peak > 1.0:
		var zoom := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var set_zoom := func(scale: float) -> void: paint.set_shader_parameter("zoom", scale)
		zoom.tween_method(set_zoom, 1.0, peak, half_cycle)
		zoom.tween_method(set_zoom, peak, 1.0, half_cycle)
