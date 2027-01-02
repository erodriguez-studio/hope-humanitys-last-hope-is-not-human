extends Node3D
## Title screen with Hope on display.

var _hope := HopeVisual.new()


func _ready() -> void:
	_build_stage()
	_build_menu()
	StageMusic.start(self, preload("res://scenes/menus/title/music.ogg"), ConfigService.title_music_db)


func _process(delta: float) -> void:
	_hope.animate(HopeVisual.State.IDLE, 0.3, delta)


func _build_stage() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CANVAS
	environment.background_canvas_max_layer = -1
	add_child(preload("res://scenes/menus/title/background/afternoon.gd").new())
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.4, 0.4, 0.55)
	environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation = Vector3(-0.5, 0.6, 0)
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation = Vector3(-0.3, -2.5, 0)
	rim.light_color = Color(1.0, 0.45, 0.2)
	add_child(rim)
	_hope.position = Vector3(1.2, 0, 0)
	# Animated every rendered frame, so it must not be interpolated between physics ticks.
	_hope.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_hope)
	var camera := Camera3D.new()
	camera.fov = 30.0
	camera.position = Vector3(0, 1.0, 4.6)
	add_child(camera)


func _build_menu() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var menu := VBoxContainer.new()
	# Centered vertically, so it stays on screen however many buttons it has.
	menu.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	menu.offset_left = 110
	menu.grow_vertical = Control.GROW_DIRECTION_BOTH
	menu.add_theme_constant_override("separation", 14)
	layer.add_child(menu)
	menu.add_child(_label("H.O.P.E", 120, Color(0.95, 0.93, 0.88)))
	menu.add_child(_label("Humanity's last hope is not human.", 22, Color(1.0, 0.6, 0.25)))
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 30
	menu.add_child(spacer)
	var new_game := _button("NEW GAME", SceneRouter.new_game)
	menu.add_child(new_game)
	menu.add_child(_button("MODELS", SceneRouter.show_models))
	if OS.is_debug_build():
		menu.add_child(_button("LAB", SceneRouter.show_lab))
	menu.add_child(_button("QUIT", SceneRouter.quit))
	new_game.grab_focus()
	var version := _label(ProjectSettings.get_setting("application/config/version"), 18, Color(0.5, 0.5, 0.55))
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	version.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer.add_child(version)
	if not ConfigService.errors.is_empty():
		new_game.disabled = true
		menu.add_child(_label("CONFIGURATION ERROR\n" + "\n".join(ConfigService.errors), 16, Color.RED))


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(280, 52)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.add_theme_font_size_override("font_size", 24)
	button.pressed.connect(action)
	return button
