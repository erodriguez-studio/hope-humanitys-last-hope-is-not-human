extends Node
## Saves overlapping views of Stage 00 to the existing folder given after `--`.
## Optionally pass a stop ID after the folder to resume at that frame.

const STOPS := "res://gamedata/stages/tour/stage_00.csv"


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0]):
		push_error("Pass an existing screenshot folder after --.")
		get_tree().quit(1)
		return
	var errors := PackedStringArray()
	var stops := CsvTableLoader.load_table(STOPS, [
		ColumnSpec.id("id"), ColumnSpec.number("x", -INF), ColumnSpec.number("y", -INF)
	], errors)
	if not errors.is_empty():
		push_error("\n".join(errors))
		get_tree().quit(1)
		return
	if args.size() > 1:
		var first := stops.find_custom(func(stop: Dictionary) -> bool: return stop["id"] == args[1])
		if first < 0:
			push_error("Unknown tour stop '%s'." % args[1])
			get_tree().quit(1)
			return
		stops = stops.slice(first)
	var stage: Node3D = load(SceneRouter.STAGE_00).instantiate()
	stage.set("play_intro", false)
	add_child(stage)
	stage.set_physics_process(false)
	# Returning to the title would unload the tour before the last capture.
	stage.set_process_unhandled_input(false)
	var camera := get_viewport().get_camera_3d()
	var framing := ConfigService.camera
	for stop in stops:
		camera.position = Vector3(stop["x"], stop["y"] + framing.height_offset, framing.distance)
		camera.reset_physics_interpolation()
		await get_tree().create_timer(0.3).timeout
		# Forced, because a covered window stops drawing and its frame signal never comes.
		RenderingServer.force_draw(false)
		var path := args[0].path_join(stop["id"] + ".png")
		var result := get_viewport().get_texture().get_image().save_png(path)
		if result != OK:
			push_error("Cannot save %s (%s)." % [path, error_string(result)])
			get_tree().quit(1)
			return
	get_tree().quit()
