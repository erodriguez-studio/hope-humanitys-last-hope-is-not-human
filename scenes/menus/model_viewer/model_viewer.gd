extends Node3D
## Gallery of models and their animations: one model in an orbiting view, its animations at the
## bottom, arrows to step through the models and a roster to pick any of them.

## Animations of each model that is built. A model without an entry is shown as not available.
const ANIMATIONS := {
	"hope": ["Idle", "Run", "Jump", "Dash", "Wall slide", "Shoot", "Charged shot", "Victory", "Held", "Thrown"],
	"worker": ENEMY_ANIMATIONS, "watcher": ENEMY_ANIMATIONS, "turret": ENEMY_ANIMATIONS,
	"ripper": RIPPER_ANIMATIONS, "blaster": ENEMY_ANIMATIONS,
	"mortar": ENEMY_ANIMATIONS,
	"warden": WARDEN_ANIMATIONS,
	"dynamo": ENEMY_ANIMATIONS,
	"spinner": ENEMY_ANIMATIONS,
	"landcrusher": BOSS_ANIMATIONS,
	"bulwark": BULWARK_ANIMATIONS,
	"capsule_25": ITEM_ANIMATIONS, "capsule_50": ITEM_ANIMATIONS, "capsule_75": ITEM_ANIMATIONS,
	"capsule_100": ITEM_ANIMATIONS, "extra_life": ITEM_ANIMATIONS,
}
## Bosses that only have their model so far, loaded when picked. They name their own attacks.
const BOSS_MODELS: PackedStringArray = ["relay", "arclight", "stockpile", "switchman", "foreman",
	"archivist", "custodian", "portcullis", "despair", "chorus",
	"chorus_final"]
const ITEM_ANIMATIONS: Array[String] = ["Float", "Collect"]
const BOSS_ANIMATIONS: Array[String] = ["Idle", "Move", "Hook", "Charge", "Leap", "Death"]
const BULWARK_ANIMATIONS: Array[String] = ["Idle", "Move", "Bash", "Charge", "Mortar", "Death"]
const RIPPER_ANIMATIONS: Array[String] = ["Idle", "Move", "Slash", "Slide", "Hurt", "Death"]
const WARDEN_ANIMATIONS: Array[String] = ["Idle", "Move", "Burst", "Flame", "Hurt", "Death"]
## In the order of EnemyVisual.State.
const ENEMY_ANIMATIONS: Array[String] = ["Idle", "Move", "Attack", "Hurt", "Death"]
## Pause before an attack, hit or death is shown again.
const REPLAY_DELAY := 0.8
## The camera stands this much further back than each model's framing and the wheel's zoom.
const PULL_BACK := 1.15
const VictoryFlare := preload("res://src/player/victory/victory_flare.gd")
## Seconds before Hope's victory is shown again.
const VICTORY_TIME := 3.8
## Off the floor while something holds H.O.P.E, and the flight of a throw: seconds and height.
const HELD_HEIGHT := 0.15
const THROWN_FLIGHT := 0.35
const THROWN_HEIGHT := 0.3
## The normal of the surface each climbing animation is shown on.
const SURFACES := {"Climb": Vector3.LEFT, "Ceiling": Vector3.DOWN}
var _model: Node3D
var _charge: ChargeEffect
var _flare: VictoryFlare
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
	_camera.position = Vector3(0, _focus_height, 0) + Vector3(sin(_yaw), 0, cos(_yaw)) * _zoom * PULL_BACK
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
	_zoom = clampf(_zoom - distance, 1.6, 20.0)


func _built_models() -> Array[Dictionary]:
	return ConfigService.viewer_models.filter(func(entry: Dictionary) -> bool: return ANIMATIONS.has(entry["id"]) or BOSS_MODELS.has(entry["id"]))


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
	if _flare != null:
		_flare.queue_free()
		_flare = null
	_model = _create(_selected)
	# Animated every rendered frame, so it must not be interpolated between physics ticks.
	_model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_model)
	if BOSS_MODELS.has(_selected):
		# Only once it is in the tree: a boss loads its size when it is ready.
		_frame(_model.call(&"viewer_framing"))
	if _model is HopeVisual:
		_charge = ChargeEffect.new()
		_charge.visual = _model
		_charge.play_sound = false
		add_child(_charge)
		_flare = VictoryFlare.new()
		_flare.play_sound = false
		add_child(_flare)
	_yaw = 0.0
	for child in _animations.get_children():
		child.queue_free()
	var group := ButtonGroup.new()
	var animations := _animations_of(_model)
	for animation: String in animations:
		var button := ViewerWidgets.button(animation, _start.bind(animation), group)
		button.button_pressed = animation == animations[0]
		_animations.add_child(button)
	_start(animations[0])


func _animations_of(model: Node3D) -> Array:
	if not BOSS_MODELS.has(_selected):
		return ANIMATIONS[_selected]
	var result: Array = ["Idle"]
	if model.call(&"moves"):
		result.append("Move")
	if model.call(&"climbs"):
		result.append_array(SURFACES.keys())
	result.append_array(model.call(&"attack_names"))
	result.append("Death")
	return result


## Height to look at and distance.
func _frame(framing: Vector2) -> void:
	_focus_height = framing.x
	_zoom = framing.y


## Also frames the camera for the size of the model, except for `BOSS_MODELS`, which frame themselves.
func _create(id: String) -> Node3D:
	_focus_height = 0.8
	_zoom = 5.6
	if BOSS_MODELS.has(id):
		return (load("res://src/bosses/%s/%s_visual.gd" % [id, id]) as GDScript).new() as Node3D
	match id:
		"worker":
			return WorkerVisual.new()
		"ripper":
			return RipperVisual.new()
		"blaster":
			return BlasterVisual.new()
		"mortar":
			_focus_height = 1.1
			_zoom = 10.0
			return MortarVisual.new()
		"warden":
			_focus_height = 1.35
			_zoom = 10.0
			return WardenVisual.new()
		"dynamo":
			_focus_height = 1.3
			_zoom = 9.0
			return DynamoVisual.new()
		"spinner":
			_focus_height = ConfigService.spinner.hover_height
			_zoom = 5.0
			return SpinnerVisual.new()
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
			_frame(Vector2(1.55, 10.0) * ConfigService.landcrusher.size)
			return LandcrusherVisual.new()
		"bulwark":
			_frame(Vector2(1.4, 10.0) * ConfigService.bulwark.size)
			return BulwarkVisual.new()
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
	if BOSS_MODELS.has(_selected) and _model.call(&"climbs"):
		_show_surface(SURFACES.get(animation, Vector3.UP))
	if _model is HopeVisual:
		_charge.reset()
		(_model as HopeVisual).calm()
		return
	if _model is ItemVisual:
		var item := _model as ItemVisual
		item.position.y = _focus_height
		item.restore()
		return
	if _model is WatcherVisual:
		_model.position.y = ConfigService.watcher.hover_height
	if _model is SpinnerVisual:
		_model.position.y = ConfigService.spinner.hover_height
	if _model is LandcrusherVisual:
		(_model as LandcrusherVisual).attack = maxi(["Hook", "Charge", "Leap"].find(animation), 0) as LandcrusherVisual.Attack
	if _model is RipperVisual:
		(_model as RipperVisual).attack = maxi(["Slash", "Slide"].find(animation), 0) as RipperVisual.Attack
	if _model is WardenVisual:
		(_model as WardenVisual).attack = maxi(["Burst", "Flame"].find(animation), 0) as WardenVisual.Attack
	if _model is BulwarkVisual:
		(_model as BulwarkVisual).attack = maxi(["Bash", "Charge", "Mortar"].find(animation), 0) as BulwarkVisual.Attack
	if BOSS_MODELS.has(_selected):
		_model.set(&"attack", maxi((_model.call(&"attack_names") as Array).find(animation), 0))
	(_model as EnemyVisual).play(_enemy_state(animation))


## Puts a climbing model on a surface, raised into view unless it is the floor. The surface itself is not drawn.
func _show_surface(normal: Vector3) -> void:
	_model.call(&"mount", normal)
	if normal == Vector3.UP:
		return
	_model.position = Vector3(0, _focus_height, 0) - normal * 0.8


func _enemy_state(animation: String) -> EnemyVisual.State:
	if SURFACES.has(animation):
		return EnemyVisual.State.MOVE
	if BOSS_MODELS.has(_selected) and animation in (_model.call(&"attack_names") as Array):
		return EnemyVisual.State.ATTACK
	if animation in ["Hook", "Charge", "Leap", "Slash", "Slide", "Burst", "Flame", "Bash", "Mortar"]:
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
	var facing := 1.0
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
		"Victory":
			var at := fmod(_time, VICTORY_TIME)
			# A moment at rest between repeats, so it starts over.
			if at < VICTORY_TIME - REPLAY_DELAY:
				state = HopeVisual.State.VICTORY
				facing = 0.0
				var flare_at := ConfigService.victory.flare_at
				if at >= flare_at and fmod(before, VICTORY_TIME) < flare_at:
					_flare.fire(hope.muzzle.global_position)
		"Held":
			state = HopeVisual.State.HELD
			hope.position.y = HELD_HEIGHT
		"Thrown":
			var at := fmod(_time, THROWN_FLIGHT + ConfigService.thrown.total() + REPLAY_DELAY)
			var down := maxf(at - THROWN_FLIGHT, 0.0)
			if down < ConfigService.thrown.total():
				state = HopeVisual.State.THROWN
			hope.set_down(down)
			hope.position.y = THROWN_HEIGHT * maxf(1.0 - pow(at / THROWN_FLIGHT * 2.0 - 1.0, 2.0), 0.0)
	hope.animate(state, facing, delta)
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
