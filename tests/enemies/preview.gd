extends Node3D
## Live preview of the enemy animations. Cycles through every state; 1 to 5 jump to one.

const HOLD := 2.5

var _enemies: Array[EnemyVisual] = []
var _label := Label.new()
var _state := 0
var _clock := 0.0


func _ready() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.17, 0.17, 0.19)
	environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 4.2
	camera.position = Vector3(0, 1.4, 8)
	add_child(camera)
	add_child(_label)
	_label.position = Vector2(24, 24)
	for entry: Array in [[WorkerVisual, Vector3(-2.8, 0, 0)], [WatcherVisual, Vector3(0, 2.2, 0)], [TurretVisual, Vector3(2.8, 0, 0)]]:
		var enemy := entry[0].new() as EnemyVisual
		enemy.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		enemy.position = entry[1]
		add_child(enemy)
		_enemies.append(enemy)
	_enemies[0].aim = Vector2.RIGHT
	_enemies[1].aim = Vector2(1, -0.9)
	_enemies[2].aim = Vector2(-1, 0.4)
	_play(0)


func _process(delta: float) -> void:
	_clock += delta
	if _clock > HOLD:
		_play((_state + 1) % EnemyVisual.State.size())
	for enemy in _enemies:
		enemy.advance(delta)
		# Attacks repeat for as long as they are shown.
		if _state == EnemyVisual.State.ATTACK and enemy.state == EnemyVisual.State.IDLE and enemy.time > 0.4:
			enemy.play(EnemyVisual.State.ATTACK)


func _unhandled_key_input(event: InputEvent) -> void:
	var index := (event as InputEventKey).keycode - KEY_1
	if event.is_pressed() and index >= 0 and index < EnemyVisual.State.size():
		_play(index)


func _play(state: int) -> void:
	_state = state
	_clock = 0.0
	_label.text = "%s   (keys 1-5)" % EnemyVisual.State.keys()[state]
	for enemy in _enemies:
		enemy.play(state)
