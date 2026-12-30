extends Node
## Saves the shot impacts of the three shot levels and of a wall hit, a few frames apart, on Stage 00.
## Usage: --fixed-fps 60 res://tests/player/weapon/impact/capture.tscn -- <existing folder>

const Pulse := preload("res://src/player/weapon/effects/pulse.gd")
## Frames after the hit at which each picture is taken.
const FRAMES: Array[int] = [2, 5, 9, 15, 24]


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
	var enemy: Node3D = stage.find_children("*", "Node3D", true, false).filter(
		func(node: Node) -> bool: return node is Enemy)[0]
	var camera := get_viewport().get_camera_3d()
	var framing := ConfigService.camera
	var center := Vector3(enemy.global_position.x, enemy.global_position.y, 0)
	camera.position = Vector3(center.x, center.y + framing.height_offset, framing.distance)
	camera.reset_physics_interpolation()
	await get_tree().create_timer(0.6).timeout
	var taken := 0
	for frame in FRAMES:
		# A fresh set each time, so every picture starts from the same moment.
		await get_tree().create_timer(0.6).timeout
		Pulse.hit(stage, center + Vector3(-0.35, 1.0, 0), ConfigService.shots[0])
		Pulse.hit(stage, center + Vector3(2.0, 1.0, 0), ConfigService.shots[1])
		Pulse.hit(stage, center + Vector3(4.6, 1.2, 0), ConfigService.shots[2])
		Pulse.burst(stage, center + Vector3(-2.6, 1.0, 0), ConfigService.shots[0], -1.0, true)
		for step in frame:
			await get_tree().process_frame
		RenderingServer.force_draw(false)
		get_viewport().get_texture().get_image().save_png(args[0].path_join("impact_%02d.png" % frame))
		taken += 1
	print("PASS: %d impact pictures saved" % taken)
	get_tree().quit()
