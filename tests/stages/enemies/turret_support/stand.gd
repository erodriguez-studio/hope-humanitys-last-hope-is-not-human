extends Node
## Capture each Stage 00 turret in context and the first ground support in detail.

func _ready() -> void:
	var stage: Node3D = load(SceneRouter.STAGE_00).instantiate()
	stage.set("play_intro", false)
	add_child(stage)
	stage.set_physics_process(false)
	stage.set_process_unhandled_input(false)
	if not _check_stands(stage):
		push_error("Expected one non-colliding stand from floor to deck per ground turret.")
		get_tree().quit(1)
		return
	print("PASS: ground mounts, deck heights and collision-free stands")
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		get_tree().quit()
		return
	var camera := get_viewport().get_camera_3d()
	var detail := true
	for placement in ConfigService.stage_00_enemies:
		if placement.kind != "turret":
			continue
		var at := Vector3(placement.position.x, placement.position.y, 0)
		var framing := ConfigService.camera
		camera.position = at + Vector3(0, framing.height_offset, framing.distance)
		await _save(camera, args[0].path_join("x%03d.png" % int(at.x)))
		if detail and placement.mount == "ground":
			camera.position = at + Vector3(0, ConfigService.turret.post_height, framing.distance / 4.0)
			await _save(camera, args[0].path_join("detail.png"))
			detail = false
	get_tree().quit()


func _check_stands(stage: Node3D) -> bool:
	var expected: Array[Vector3] = []
	for placement in ConfigService.stage_00_enemies:
		if placement.kind == "turret" and placement.mount == "ground":
			expected.append(Vector3(placement.position.x, placement.position.y, TurretSupport.SETBACK))
	if expected.is_empty() or not ConfigService.errors.is_empty():
		return false
	for node in stage.get_children():
		if node.scene_file_path != TurretSupport.STAND.resource_path:
			continue
		var stand := node as Node3D
		if not expected.has(stand.position) or not stand.find_children("*", "CollisionObject3D", true, false).is_empty():
			return false
		expected.erase(stand.position)
		var meshes := stand.find_children("*", "MeshInstance3D", true, false)
		if meshes.size() != 1:
			return false
		var model := meshes[0] as MeshInstance3D
		var bounds := model.global_transform * model.get_aabb()
		if not is_equal_approx(bounds.position.y, stand.global_position.y) or bounds.end.z >= 0.0:
			return false
		if not is_equal_approx(bounds.size.y, ConfigService.turret.post_height):
			return false
	return expected.is_empty()


func _save(camera: Camera3D, path: String) -> void:
	camera.reset_physics_interpolation()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var result := get_viewport().get_texture().get_image().save_png(path)
	if result != OK:
		push_error(error_string(result))
		get_tree().quit(1)
