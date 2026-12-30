extends Node3D
## Renders Hope large for art review, into the folder given after `--`: a close up in the angle of the
## concept art, the model from several sides, the action poses and the run cycle.

const STEP := 1.0 / 60.0

var _camera := Camera3D.new()
var _folder: String


func _ready() -> void:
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

	var idle := HopeVisual.State.IDLE
	var run := HopeVisual.State.RUN
	var air := HopeVisual.State.AIR
	await _sheet("hero", [{"state": idle, "facing": 0.4}])
	await _sheet("model", [
		{"state": idle, "facing": 0.0}, {"state": idle, "facing": 0.4}, {"state": idle, "facing": 1.0},
		{"state": idle, "facing": -1.0}, {"state": idle, "facing": 2.62},
	])
	await _sheet("poses", [
		{"state": idle, "facing": 1.0, "aim": 1.0}, {"state": air, "facing": 1.0, "rise": 8.0},
		{"state": air, "facing": 1.0, "rise": -8.0}, {"state": HopeVisual.State.DASH, "facing": 1.0},
		{"state": HopeVisual.State.WALL, "facing": 1.0}, {"state": idle, "facing": -1.0, "aim": -1.0},
	])
	var cycle := []
	for frame in 8:
		cycle.append({"state": run, "facing": 1.0, "frame": frame})
	await _sheet("run", cycle)
	get_tree().quit()


func _sheet(file: String, entries: Array) -> void:
	var spacing := 1.25
	var models: Array[HopeVisual] = []
	for index in entries.size():
		var entry: Dictionary = entries[index]
		var model := HopeVisual.new()
		model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(model)
		var x := (index - (entries.size() - 1) / 2.0) * spacing
		model.position.x = x
		_pose(model, entry)
		model.position = Vector3(x, 0, 0)
		models.append(model)
	_camera.size = maxf(2.15, entries.size() * spacing * 9.0 / 16.0)
	_camera.position = Vector3(0, 0.95, 8.0)
	_camera.reset_physics_interpolation()
	for frame in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_folder.path_join(file + ".png"))
	for model in models:
		model.free()


func _pose(model: HopeVisual, entry: Dictionary) -> void:
	var delta := STEP
	var steps := 90
	if entry.has("frame"):
		# A whole number of steps per cycle, so each model stops at an exact eighth of it.
		delta = 1.0 / ConfigService.animation.run_cadence / 64.0
		steps = 128 + entry["frame"] * 8
	for step in steps:
		model.position.y += entry.get("rise", 0.0) * delta
		if entry.has("aim"):
			model.shoot(entry["aim"], 0.05)
		model.animate(entry["state"], entry["facing"], delta)
