extends Node
## Starts the free camera from the debug menu, moves it in both views and returns to the game. Given a
## folder after `--`, saves a screenshot of each view there.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var stage: Node3D = load("res://scenes/stages/stage_00/stage_00.tscn").instantiate()
	stage.play_intro = false
	stage.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(stage)
	for frame in 30:
		await get_tree().physics_frame
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP)
	var menu: DebugMenu = stage.find_children("*", "DebugMenu", false, false)[0]
	var free: FreeCamera = stage.find_children("*", "FreeCamera", false, false)[0]
	var panel: FreeCameraPanel = menu.find_children("*", "FreeCameraPanel", true, false)[0]
	var game_camera := get_viewport().get_camera_3d()
	var hope_at := player.position
	var failures := 0
	menu.open()
	panel.button.pressed.emit()
	await get_tree().process_frame
	failures += _check("starts frozen", free.is_active() and not menu.is_open() and get_tree().paused
			and get_viewport().get_camera_3d() == free.camera)
	var from := free.camera.position
	await _hold(KEY_D)
	failures += _check("moves in the side view", free.camera.position.x > from.x and player.position == hope_at)
	await _shot("free_side.png")
	await _press(KEY_V)
	var turned := free.camera.rotation.y
	await _hold(KEY_A)
	failures += _check("A turns in first person", free.camera.rotation.y > turned)
	await _hold(KEY_D)
	from = free.camera.position
	await _hold(KEY_W)
	failures += _check("first person stays on Z = 0", free.first_person and free.camera.position.z == 0.0
			and free.camera.position.x > from.x)
	await _shot("free_first_person.png")
	await _press(KEY_V)
	failures += _check("back to the side view", not free.first_person and free.camera.position.z > 1.0)
	await _press(KEY_F1)
	failures += _check("F1 returns to the game", not free.is_active() and not menu.is_open() and not get_tree().paused
			and get_viewport().get_camera_3d() == game_camera and player.visual.visible)
	print("FAILED: %d" % failures if failures else "PASSED")
	get_tree().quit(1 if failures else 0)


func _shot(file: String) -> void:
	if OS.get_cmdline_user_args().is_empty():
		return
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join(file))


func _hold(key: Key) -> void:
	_send(key, true)
	for frame in 20:
		await get_tree().process_frame
	_send(key, false)
	await get_tree().process_frame


func _press(key: Key) -> void:
	for pressed in [true, false]:
		_send(key, pressed)
		await get_tree().process_frame


func _send(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _check(what: String, ok: bool) -> int:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	return 0 if ok else 1
