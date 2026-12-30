extends Node3D
## Gallery of models and their animations: one model in an orbiting view, its animations at the
## bottom, arrows to step through the models and a roster to pick any of them.

## Animations of each model that is built. A model without an entry is shown as not available.
const ANIMATIONS := {
	"hope": ["Idle", "Run", "Jump", "Dash", "Wall slide", "Shoot", "Charged shot"],
	"worker": ENEMY_ANIMATIONS, "watcher": ENEMY_ANIMATIONS, "turret": ENEMY_ANIMATIONS,
	"landcrusher": BOSS_ANIMATIONS,
	"capsule_25": ITEM_ANIMATIONS, "capsule_50": ITEM_ANIMATIONS, "capsule_75": ITEM_ANIMATIONS,
	"capsule_100": ITEM_ANIMATIONS, "extra_life": ITEM_ANIMATIONS,
}
const ITEM_ANIMATIONS: Array[String] = ["Float", "Collect"]
const BOSS_ANIMATIONS: Array[String] = ["Idle", "Move", "Hook", "Charge", "Leap", "Death"]
## In the order of EnemyVisual.State.
const ENEMY_ANIMATIONS: Array[String] = ["Idle", "Move", "Attack", "Hurt", "Death"]
## Pause before an attack, hit or death is shown again.
const REPLAY_DELAY := 0.8
var _model: Node3D
var _charge: ChargeEffect
var _focus_height: float = 0.8
var _camera := Camera3D.new()
var _hud := Control.new()
var _name := ViewerWidgets.label("", 28)
var _role := ViewerWidgets.label("", 18, ViewerWidgets.DIM)
var _change: Button
var _roster: ModelRoster
var _animations := HBoxContainer.new()
var _selected := ""
var _animation := ""
var _time: float
var _yaw: float = 0.0
var _zoom: float = 5.6


func _ready() -> void:
	_build_stage()
	_build_interface()
	_show_model(_built_models()[0])
	_change.grab_focus()


func _process(delta: float) -> void:
	_camera.position = Vector3(0, _focus_height, 0) + Vector3(sin(_yaw), 0, cos(_yaw)) * _zoom
	_camera.rotation.y = _yaw
	if _model != null:
		if _model is HopeVisual:
			_play_hope(_model, delta)
		elif _model is ItemVisual:
			_play_item(_model, delta)
		else:
			_play_enemy(_model, delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("back"):
		if _roster.visible:
			_close_roster()
		else:
			SceneRouter.go_to_title()
	elif _roster.visible:
		return
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_yaw -= event.relative.x * 0.01
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_move_closer(0.3)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_move_closer(-0.3)


func _move_closer(distance: float) -> void:
	_zoom = clampf(_zoom - distance, 1.6, 10.0)


func _built_models() -> Array[Dictionary]:
	return ConfigService.viewer_models.filter(func(entry: Dictionary) -> bool: return ANIMATIONS.has(entry["id"]))


## Moves to the previous or next built model, wrapping around.
func _step(direction: int) -> void:
	var models := _built_models()
	var index := models.find_custom(func(entry: Dictionary) -> bool: return entry["id"] == _selected)
	_show_model(models[wrapi(index + direction, 0, models.size())])


func _open_roster() -> void:
	_hud.hide()
	_roster.open(_selected)


func _close_roster() -> void:
	_roster.hide()
	_hud.show()
	_change.grab_focus()


func _choose(entry: Dictionary) -> void:
	_show_model(entry)
	_close_roster()


func _show_model(entry: Dictionary) -> void:
	if _selected == entry["id"]:
		return
	_selected = entry["id"]
	_name.text = entry["name"]
	_role.text = entry["role"]
	if _model != null:
		_model.queue_free()
	if _charge != null:
		_charge.queue_free()
		_charge = null
	_model = _create(_selected)
	# Animated every rendered frame, so it must not be interpolated between physics ticks.
	_model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_model)
	if _model is HopeVisual:
		_charge = ChargeEffect.new()
		_charge.visual = _model
		_charge.play_sound = false
		add_child(_charge)
	_yaw = 0.0
	for child in _animations.get_children():
		child.queue_free()
	var group := ButtonGroup.new()
	for animation: String in ANIMATIONS[_selected]:
		var button := ViewerWidgets.button(animation, _start.bind(animation), group)
		button.button_pressed = _animations.get_child_count() == 0
		_animations.add_child(button)
	_start(ANIMATIONS[_selected][0])


## Also frames the camera for the size of the model.
func _create(id: String) -> Node3D:
	_focus_height = 0.8
	_zoom = 5.6
	match id:
		"worker":
			return WorkerVisual.new()
		"watcher":
			# Frames both the hover point and the floor it falls to.
			_focus_height = ConfigService.watcher.hover_height * 0.5
			_zoom = maxf(5.6, ConfigService.watcher.hover_height * 2.8)
			return WatcherVisual.new()
		"turret":
			_focus_height = 0.4
			_zoom = 3.6
			return TurretVisual.new()
		"landcrusher":
			_focus_height = 1.55
			_zoom = 10.0
			return LandcrusherVisual.new()
		"capsule_25", "capsule_50", "capsule_75", "capsule_100":
			# One distance for all, so their sizes can be compared.
			_zoom = 2.6
			return HealthCapsuleVisual.new(ConfigService.health_capsules[id])
		"extra_life":
			_zoom = 2.6
			return ExtraLifeVisual.new()
	return HopeVisual.new()


func _start(animation: String) -> void:
	_animation = animation
	_time = 0.0
	_model.position = Vector3.ZERO
	if _model is HopeVisual:
		_charge.reset()
		return
	if _model is ItemVisual:
		var item := _model as ItemVisual
		item.position.y = _focus_height
		item.restore()
		return
	if _model is WatcherVisual:
		_model.position.y = ConfigService.watcher.hover_height
	if _model is LandcrusherVisual:
		(_model as LandcrusherVisual).attack = maxi(["Hook", "Charge", "Leap"].find(animation), 0) as LandcrusherVisual.Attack
	(_model as EnemyVisual).play(_enemy_state(animation))


func _enemy_state(animation: String) -> EnemyVisual.State:
	if animation in ["Hook", "Charge", "Leap"]:
		return EnemyVisual.State.ATTACK
	return ENEMY_ANIMATIONS.find(animation) as EnemyVisual.State


## Attacks, hits and deaths are repeated for as long as they are selected.
func _play_enemy(enemy: EnemyVisual, delta: float) -> void:
	enemy.advance(delta)
	var wanted := _enemy_state(_animation)
	var finished := enemy.state == EnemyVisual.State.IDLE and wanted != EnemyVisual.State.IDLE and enemy.time > REPLAY_DELAY
	if wanted == EnemyVisual.State.DEATH:
		finished = enemy.time > enemy.definition.death_time + enemy.definition.smoke_time
	if finished:
		enemy.play(wanted)


## The pickup flash repeats while Collect is selected.
func _play_item(item: ItemVisual, delta: float) -> void:
	item.advance(delta)
	if _animation != "Collect":
		return
	_time += delta
	if not item.is_collected() and _time > REPLAY_DELAY:
		_time = 0.0
		item.collect()
	elif item.is_gone() and _time > ConfigService.item.collect_time + REPLAY_DELAY:
		_time = 0.0
		item.restore()


## Drives Hope the way the player body would in each situation.
func _play_hope(hope: HopeVisual, delta: float) -> void:
	var state := HopeVisual.State.IDLE
	var held := 0.0
	var before := _time
	_time += delta
	match _animation:
		"Run":
			state = HopeVisual.State.RUN
		"Jump":
			# A full jump every 1.6 s: rise, fall and landing.
			var definition := ConfigService.player
			var air := fmod(_time, 1.6)
			var apex := definition.time_to_apex
			if air < apex * 2.0:
				state = HopeVisual.State.AIR
				# Lower than in the game, to stay in frame.
				hope.position.y = 0.3 * (1.0 - pow(air / apex - 1.0, 2.0))
			else:
				hope.position.y = 0.0
		"Dash":
			state = HopeVisual.State.DASH
		"Wall slide":
			state = HopeVisual.State.WALL
		"Shoot":
			if int(_time / 0.8) != int(before / 0.8) or before == 0.0:
				hope.shoot(1.0, 0.45, 0.36)
		"Charged shot":
			var full := ConfigService.shots[2].charge_time
			var release := full + 0.35
			var period := release + REPLAY_DELAY
			var cycle := fmod(_time, period)
			if cycle < release:
				hope.shoot(1.0, 0.05)
				held = cycle
			elif fmod(before, period) < release:
				_charge.reset()
				hope.shoot(1.0, 0.5, 1.0)
	hope.animate(state, 1.0, delta)
	if held > 0.0:
		_charge.animate(held, delta)


func _build_stage() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.36, 0.36, 0.37), Color(0.17, 0.17, 0.18), Color(0.04, 0.04, 0.045)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.45)
	texture.fill_to = Vector2(0.0, 0.9)
	texture.width = 640
	texture.height = 360
	var back := CanvasLayer.new()
	back.layer = -1
	add_child(back)
	var picture := TextureRect.new()
	picture.texture = texture
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(picture)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CANVAS
	environment.background_canvas_max_layer = -1
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.55, 0.58)
	environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	for light: Array in [[Vector3(-0.6, 0.6, 0), 1.0], [Vector3(-0.3, -2.5, 0), 0.7]]:
		var sun := DirectionalLight3D.new()
		sun.rotation = light[0]
		sun.light_energy = light[1]
		add_child(sun)
	_camera.fov = 30.0
	_camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_camera)


func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Lets drags and the wheel through to the model.
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_hud)

	var panel := VBoxContainer.new()
	panel.position = Vector2(64, 48)
	panel.custom_minimum_size.x = 300
	panel.add_theme_constant_override("separation", 8)
	_hud.add_child(panel)
	panel.add_child(ViewerWidgets.label("MODELS", 40))
	var rule := ColorRect.new()
	rule.color = ViewerWidgets.ACCENT
	rule.custom_minimum_size.y = 2
	panel.add_child(rule)
	panel.add_child(_name)
	panel.add_child(_role)
	var picker := HBoxContainer.new()
	picker.add_theme_constant_override("separation", 6)
	panel.add_child(picker)
	_change = ViewerWidgets.button("Change model", _open_roster)
	_change.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_change.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for child: Button in [ViewerWidgets.button("<", _step.bind(-1)), _change, ViewerWidgets.button(">", _step.bind(1))]:
		picker.add_child(child)

	var back := ViewerWidgets.button("Back to title", SceneRouter.go_to_title)
	back.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	back.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	back.offset_top = 48
	back.offset_right = -32
	_hud.add_child(back)

	_animations.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_animations.offset_left = 32
	_animations.offset_right = -32
	_animations.offset_top = -76
	_animations.offset_bottom = -32
	_animations.alignment = BoxContainer.ALIGNMENT_CENTER
	_animations.add_theme_constant_override("separation", 6)
	_hud.add_child(_animations)

	_roster = ModelRoster.new(ConfigService.viewer_models, ANIMATIONS.keys())
	_roster.model_chosen.connect(_choose)
	_roster.closed.connect(_close_roster)
	_roster.hide()
	layer.add_child(_roster)
