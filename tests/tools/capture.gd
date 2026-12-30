extends Node
## Saves screenshots of the title and the stage to the folder given after `--`.


func _ready() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	for path: String in [SceneRouter.TITLE, SceneRouter.STAGE_00]:
		var scene: Node = load(path).instantiate()
		add_child(scene)
		if path == SceneRouter.STAGE_00:
			Input.action_press("move_right")
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join(path.get_file().get_basename() + ".png"))
		scene.queue_free()
		await get_tree().process_frame
	get_tree().quit()
