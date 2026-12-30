extends Node
## Render the title without loading a stage. Pass an existing output folder after --.

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0]):
		push_error("Expected an existing output folder.")
		get_tree().quit(1)
		return
	var title := preload("res://scenes/menus/title/title.tscn").instantiate()
	add_child(title)
	await RenderingServer.frame_post_draw
	var art := title.find_children("*", "TextureRect", true, false)
	if not ConfigService.errors.is_empty() or art.is_empty() or art[0].size != get_viewport().get_visible_rect().size:
		push_error("Check title configuration and background coverage.")
		get_tree().quit(1)
		return
	# An optional frame count records a sequence for reviewing the loop at fixed FPS.
	var frames := args[1].to_int() if args.size() > 1 else 1
	if frames < 1:
		push_error("Expected a positive frame count.")
		get_tree().quit(1)
		return
	for frame in frames:
		if frame > 0:
			await RenderingServer.frame_post_draw
		var file := "title.png" if frames == 1 else "title_%04d.png" % frame
		var result := get_viewport().get_texture().get_image().save_png(args[0].path_join(file))
		if result != OK:
			get_tree().quit(result)
			return
	get_tree().quit()
