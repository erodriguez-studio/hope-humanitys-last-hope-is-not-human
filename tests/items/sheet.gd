extends Node
## Saves the model viewer showing each item to the folder given after `--`.


func _ready() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	var viewer: Node = load("res://scenes/menus/model_viewer/model_viewer.tscn").instantiate()
	add_child(viewer)
	for entry in ConfigService.viewer_models:
		if not viewer.ANIMATIONS.has(entry["id"]):
			continue
		viewer._show_model(entry)
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join(entry["id"] + ".png"))
		if viewer._model is ItemVisual:
			viewer._model.collect()
			var passed := 0.0
			for at: float in [0.3, 0.45, 0.65]:
				await get_tree().create_timer(at - passed).timeout
				passed = at
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png(folder.path_join("%s_collect_%d.png" % [entry["id"], at * 100]))
	get_tree().quit()
