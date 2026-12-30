extends Node
## Exercise real inputs on the first stage. Optional argument: a folder for visual review.

var _stage: Node3D
var _player: Player
var _failed := false


func _ready() -> void:
	_stage = load(SceneRouter.STAGE_00).instantiate()
	_stage.set("play_intro", false)
	add_child(_stage)
	_player = _stage._player
	var effect := _player._cannon._effect
	await _wait(24)
	for level in 3:
		_player.facing = -1.0 if level == 1 else 1.0
		Input.action_press("shoot")
		await _wait(2 + ceili(ConfigService.shots[level].charge_time * Engine.physics_ticks_per_second))
		_check(effect._orb.visible == (level > 0), "Unexpected orb state at level %d" % level)
		_check_scan(effect, level > 0)
		if level > 0:
			var gap := effect._orb.global_position - _player.visual.muzzle.global_position
			_check(is_equal_approx(gap.x * _player.facing, ChargeEffect.ORB_GAP), "Orb missed muzzle")
			_capture("charge_%d" % level)
			await _wait(1)
		Input.action_release("shoot")
		await _wait(1)
		_check(not effect._orb.visible, "Orb stayed visible after release")
		_check_scan(effect, false)
		var shots := _shots()
		_check(shots.size() == 1, "Expected one projectile for level %d" % level)
		if shots.size() == 1:
			var shot: Shot = shots[0]
			_check(shot.definition.level == level, "Wrong charge level")
			_check(shot.direction == _player.facing, "Wrong direction")
			_check(absf(shot.global_position.y - _player.visual.muzzle.global_position.y) < 0.01, "Shot missed muzzle height")
			_check(is_zero_approx(shot.global_position.z), "Shot left the play plane")
		await _wait(4)
		_capture("fire_%d" % level)
		await _wait(80)
		_check(_shots().is_empty(), "Shot did not expire")
	# The barrel crosses the wall, but the projectile must stop on its near face.
	_player.respawn(Vector3(-5.61, 0, 0))
	_player.facing = -1.0
	await _wait(15)
	Input.action_press("shoot")
	await _wait(2)
	Input.action_release("shoot")
	await _wait(3)
	_check(_shots().is_empty(), "Point-blank shot crossed the wall")
	_capture("impact")
	await _wait(25)
	for action in ["jump", "dash"]:
		_player.respawn(Vector3.ZERO)
		_player.facing = 1.0
		await _wait(30)
		Input.action_press(action)
		await _wait(8)
		Input.action_press("shoot")
		await _wait(2)
		Input.action_release("shoot")
		await _wait(1)
		var shots := _shots()
		_check(shots.size() == 1, "Missing shot during " + action)
		if shots.size() == 1:
			var muzzle := _player.visual.muzzle.global_position
			_check(shots[0].global_position.distance_to(Vector3(muzzle.x, muzzle.y, 0)) < 0.01, "Wrong launch point during " + action)
		Input.action_release(action)
		await _wait(80)
	if not _failed:
		print("PASS: charge orb, arm scan, levels, direction, muzzle alignment, expiry and wall collision")
	get_tree().quit(1 if _failed else 0)


func _check_scan(effect: ChargeEffect, active: bool) -> void:
	for mesh: MeshInstance3D in _player.visual.find_children("*", "MeshInstance3D", true, false):
		var expected := active and _player.visual.shoulder.is_ancestor_of(mesh)
		_check((mesh.material_overlay == effect._scan) == expected, "Unexpected arm scan on " + str(mesh.get_path()))


func _shots() -> Array:
	return _stage.get_children().filter(func(node: Node) -> bool: return node is Shot)


func _check(ok: bool, message: String) -> void:
	if not ok:
		_failed = true
		push_error(message)


func _wait(frames: int) -> void:
	for frame in frames:
		await get_tree().physics_frame


func _capture(file: String) -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name() == "headless":
		return
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png(args[0].path_join(file + ".png"))
