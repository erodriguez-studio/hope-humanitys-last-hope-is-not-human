extends Node
## Walks Hope out of the sewers and saves screenshots of the boss's entrance to the folder given
## after `--`.

const SHOTS := {"gate": 0.45, "warning": 2.0, "arrival": 4.0, "fight": 6.5}


func _ready() -> void:
	var folder := OS.get_cmdline_user_args()[0]
	var stage: Node3D = load(SceneRouter.STAGE_00).instantiate()
	stage.set("play_intro", false)
	add_child(stage)
	var player: Player = stage._player
	player.position = Vector3(341.0, 0.1, 0)
	player.reset_physics_interpolation()
	stage._camera.position = stage._camera_goal()
	var elapsed := 0.0
	for shot: String in SHOTS:
		await get_tree().create_timer(SHOTS[shot] - elapsed).timeout
		elapsed = SHOTS[shot]
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(folder.path_join(shot + ".png"))
	get_tree().quit()
