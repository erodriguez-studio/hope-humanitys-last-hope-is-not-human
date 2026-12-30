extends Node
## Saves the projectiles of the three shot levels, flying both ways, on Stage 00.
## Usage: --fixed-fps 60 res://tests/player/weapon/bolt/capture.tscn -- <existing folder>

const Pulse := preload("res://src/player/weapon/effects/pulse.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or not DirAccess.dir_exists_absolute(args[0]):
		push_error("Pass an existing screenshot folder after --.")
		get_tree().quit(1)
		return
	var stage: Node3D = load(SceneRouter.STAGE_00).instantiate()
	stage.set("play_intro", false)
	add_child(stage)
	stage.set_physics_process(false)
	stage.set_process_unhandled_input(false)
	var camera := get_viewport().get_camera_3d()
	var framing := ConfigService.camera
	var center := Vector3(34.0, 0, 0)
	camera.position = Vector3(center.x, framing.height_offset, framing.distance)
	camera.reset_physics_interpolation()
	await get_tree().create_timer(0.6).timeout
	for level in 3:
		for side: float in [-1.0, 1.0]:
			var holder := Node3D.new()
			holder.position = center + Vector3(side * 2.8, 2.9 - level * 1.0, 0)
			stage.add_child(holder)
			holder.reset_physics_interpolation()
			Pulse.bolt(holder, ConfigService.shots[level], side)
	for index in 2:
		await get_tree().create_timer(0.4 + index * 0.07).timeout
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png(args[0].path_join("bolt_%d.png" % index))
	print("PASS: projectile pictures saved")
	get_tree().quit()
