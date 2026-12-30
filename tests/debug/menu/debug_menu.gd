extends Node
## Opens the debug modal with F1 and picks every checkpoint. Given a folder after `--`, saves a
## screenshot of the modal there.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var stage: Node3D = load("res://scenes/stages/stage_00/stage_00.tscn").instantiate()
	stage.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(stage)
	await get_tree().physics_frame
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP)
	player.invulnerable = true
	var menu: DebugMenu = stage.find_children("*", "DebugMenu", false, false)[0]
	var picker: CheckpointPicker = menu.find_children("*", "CheckpointPicker", true, false)[0]
	var failures := 0
	await _press(KEY_F1)
	failures += _check("F1 opens it and pauses", menu.is_open() and get_tree().paused)
	if not OS.get_cmdline_user_args().is_empty():
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_cmdline_user_args()[0].path_join("debug_menu.png"))
	await _press(KEY_ESCAPE)
	failures += _check("Esc closes it", not menu.is_open() and not get_tree().paused)
	var checkpoints := ConfigService.stage_00_checkpoints
	for i in range(checkpoints.size() - 1, -1, -1):
		await _press(KEY_F1)
		picker.cards[i].grab_focus()
		await _press(KEY_ENTER)
		for frame in 30:
			await get_tree().physics_frame
		failures += _check(checkpoints[i].name, not menu.is_open() and stage._checkpoint == i
				and player.position.distance_to(checkpoints[i].position) < 1.0 and player.is_physics_processing())
	print("FAILED: %d" % failures if failures else "PASSED")
	get_tree().quit(1 if failures else 0)


func _press(key: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame


func _check(what: String, ok: bool) -> int:
	print("%s  %s" % ["ok  " if ok else "FAIL", what])
	return 0 if ok else 1
