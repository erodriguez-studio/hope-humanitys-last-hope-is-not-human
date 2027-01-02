extends Node3D
## Checks the enemy configuration and renders the enemies for art review into the folder given after
## `--`: each one from several angles, the turret on every kind of surface and a lineup with Hope.

const STEP := 1.0 / 60.0

var _camera := Camera3D.new()
var _folder: String
var _shown: Array[Node3D] = []


func _ready() -> void:
	assert(ConfigService.errors.is_empty())
	_folder = OS.get_cmdline_user_args()[0]
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.17, 0.17, 0.19)
	environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(_camera)

	var views := [
		[0.0, EnemyVisual.State.IDLE, 0.0], [0.4, EnemyVisual.State.IDLE, 0.0], [1.0, EnemyVisual.State.IDLE, 0.0],
		[1.0, EnemyVisual.State.MOVE, 0.2], [-1.0, EnemyVisual.State.ATTACK, 0.46]]
	for index in views.size():
		var view: Array = views[index]
		var worker := _add(WorkerVisual.new(), Vector3((index - 2) * 1.2, 0, 0)) as WorkerVisual
		worker.facing = view[0]
		_run(worker, view[1], view[2])
	await _shot("worker", 0.95, 3.4)

	views = [
		[0.0, EnemyVisual.State.IDLE, 0.0], [0.6, EnemyVisual.State.IDLE, 0.0], [1.0, EnemyVisual.State.MOVE, 0.3],
		[-1.0, EnemyVisual.State.ATTACK, 0.5]]
	for index in views.size():
		var view: Array = views[index]
		var watcher := _add(WatcherVisual.new(), Vector3((index - 1.5) * 1.4, 0, 0)) as WatcherVisual
		watcher.facing = view[0]
		watcher.aim = Vector2(view[0] + 0.1, -1)
		_run(watcher, view[1], view[2])
	await _shot("watcher", 0.0, 3.2)

	# Surface normal, aim and position: floor, ceiling, both walls and a slope. +Y is up.
	var mounts := [
		[Vector2(0, 1), Vector2(1, 0.6), Vector3(-2.4, -0.7, 0)],
		[Vector2(0, -1), Vector2(-0.6, -1), Vector3(-1.2, 0.8, 0)],
		[Vector2(1, 0), Vector2(1, -0.4), Vector3(-0.3, -0.2, 0)],
		[Vector2(-1, 0), Vector2(-1, 0.5), Vector3(1.4, 0.2, 0)],
		[Vector2(-1, 1).normalized(), Vector2(0, 1), Vector3(2.6, -0.6, 0)],
	]
	var wall := Shapes.material(Color(0.36, 0.37, 0.43))
	wall.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for entry: Array in mounts:
		var normal: Vector2 = entry[0]
		var at: Vector3 = entry[2]
		var turret := _add(TurretVisual.new(), at) as TurretVisual
		turret.mount(normal)
		turret.aim = entry[1]
		turret.head.rotation.z = turret.aim_angle()
		var slab := _add(Node3D.new(), at - Vector3(normal.x, normal.y, 0) * 0.08)
		slab.rotation.z = turret.rotation.z
		Shapes.box(slab, Vector3(0.9, 0.16, 0.5), Vector3.ZERO, wall)
	await _shot("turret", 0.0, 3.6)

	(_add(HopeVisual.new(), Vector3(-1.8, 0, 0)) as HopeVisual).animate(HopeVisual.State.IDLE, 1.0, 0.0)
	var other := _add(WorkerVisual.new(), Vector3(-0.4, 0, 0)) as WorkerVisual
	other.facing = -1.0
	_run(other, EnemyVisual.State.IDLE, 0.0)
	var drone := _add(WatcherVisual.new(), Vector3(0.9, 1.6, 0)) as WatcherVisual
	drone.facing = -0.6
	_run(drone, EnemyVisual.State.IDLE, 0.0)
	var gun := _add(TurretVisual.new(), Vector3(2.0, 0, 0)) as TurretVisual
	gun.head.rotation.z = 1.25
	await _shot("lineup", 1.0, 2.8)
	views = [0.0, 1.0, -2.0]
	for index in views.size():
		var boss := _add(LandcrusherVisual.new(), Vector3((index - 1) * 4.6, 0, 0)) as LandcrusherVisual
		boss.facing = views[index]
		_run(boss, EnemyVisual.State.IDLE, 0.0)
	await _shot("landcrusher", 1.6, 8.0)
	_check_strikes()
	await _strips()
	await _boss_strips()
	get_tree().quit()


func _add(node: Node3D, at: Vector3) -> Node3D:
	node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	node.position = at
	add_child(node)
	_shown.append(node)
	return node


func _shot(file: String, height: float, size: float) -> void:
	_camera.size = size
	_camera.position = Vector3(0, height, 8.0)
	_camera.reset_physics_interpolation()
	for frame in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_folder.path_join(file + ".png"))
	_clear()


func _clear() -> void:
	for node in _shown:
		node.free()
	_shown.clear()


## Plays `state` for `seconds` in fixed steps.
func _run(visual: EnemyVisual, state: EnemyVisual.State, seconds: float) -> void:
	visual.play(state)
	visual.advance(0.0)
	while visual.time < seconds - 0.001 and visual.state == state:
		visual.advance(minf(STEP, seconds - visual.time))


## One attack lands one punch, one laser and three rounds, then returns to idle.
func _check_strikes() -> void:
	for entry: Array in [[WorkerVisual.new(), 1], [WatcherVisual.new(), 1], [TurretVisual.new(), 3]]:
		var visual := _add(entry[0], Vector3.ZERO) as EnemyVisual
		var strikes := [0]
		visual.struck.connect(func() -> void: strikes[0] += 1)
		visual.play(EnemyVisual.State.ATTACK)
		for step in 240:
			visual.advance(STEP)
		assert(strikes[0] == entry[1] and visual.state == EnemyVisual.State.IDLE)
		print("PASS: %s strikes %d time(s)" % [visual.get_script().get_global_name(), strikes[0]])
	_clear()
	for attack: LandcrusherVisual.Attack in LandcrusherVisual.Attack.values():
		var boss := _add(LandcrusherVisual.new(), Vector3.ZERO) as LandcrusherVisual
		var strikes := [0]
		boss.struck.connect(func() -> void: strikes[0] += 1)
		boss.attack = attack
		boss.play(EnemyVisual.State.ATTACK)
		for step in 300:
			boss.advance(STEP)
		assert(strikes[0] == 1 and boss.state == EnemyVisual.State.IDLE)
		print("PASS: LANDCRUSHER %s strikes once" % LandcrusherVisual.Attack.keys()[attack])
	_clear()


## Moments of LANDCRUSHER's attacks and death seen from the side, left to right and top to bottom.
func _boss_strips() -> void:
	var values := ConfigService.landcrusher
	var hook := values.hook_windup + values.hook_reach_time
	var charge := values.charge_windup + values.charge_time
	var sheets := {
		"hook": [0.3, values.hook_windup, hook - 0.1, hook + 0.1, hook + values.hook_hold + 0.25, hook + values.hook_hold + 0.6],
		"charge": [0.4, values.charge_windup, charge - 0.15, charge + 0.05, charge + 0.4, charge + 0.9],
		"death": [0.2, 0.9, 1.6, 1.75, 2.2, 8.0],
	}
	for sheet: String in sheets:
		for frame in 6:
			var at := Vector3((frame % 3 - 1) * 7.0 - (1.2 if sheet == "charge" else 0.0), 2.3 if frame < 3 else -2.3, 0)
			var boss := _add(LandcrusherVisual.new(), at) as LandcrusherVisual
			boss.attack = LandcrusherVisual.Attack.CHARGE if sheet == "charge" else LandcrusherVisual.Attack.HOOK
			boss.play(EnemyVisual.State.DEATH if sheet == "death" else EnemyVisual.State.ATTACK)
			# Particles run on real time, so only the pose and the parts are exact here.
			while boss.time < sheets[sheet][frame]:
				boss.advance(STEP)
		await _shot("landcrusher_" + sheet, 1.4, 10.5)


## One image per enemy and state, six moments from left to right.
func _strips() -> void:
	var names := ["idle", "move", "attack", "hurt", "death"]
	for enemy: Array in [["worker", WorkerVisual, 1.5, 0.95], ["watcher", WatcherVisual, 2.6, -1.0], ["turret", TurretVisual, 1.8, 0.3],
			["ripper", RipperVisual, 1.9, 0.95], ["blaster", BlasterVisual, 1.6, 0.95],
			["mortar", MortarVisual, 4.6, 1.2],
			["warden", WardenVisual, 3.4, 1.35],
			["dynamo", DynamoVisual, 2.4, 1.4]]:
		for state in EnemyVisual.State.values():
			for frame in 6:
				var visual := _add(enemy[1].new(), Vector3((frame - 2.5) * enemy[2], 0, 0)) as EnemyVisual
				visual.aim = Vector2(1, -0.7) if enemy[0] == "watcher" else Vector2(1, 0.35)
				var length := 1.0
				match state:
					EnemyVisual.State.ATTACK: length = visual.attack_time()
					EnemyVisual.State.HURT: length = visual.definition.hurt_time
					EnemyVisual.State.DEATH: length = visual.definition.death_time * 1.2
				_run(visual, state, length * frame / 6.0)
			await _shot("%s_%s" % [enemy[0], names[state]], enemy[3], enemy[2] * 6.0 * 9.0 / 16.0)
