extends Node
## Use the real damage path on a standing, a flying and a mounted enemy.
## With a folder argument, record at 30 fps. Without one, check the transitions headlessly.

func _ready() -> void:
	var stage: Node3D = load(SceneRouter.STAGE_00).instantiate()
	stage.set("play_intro", false)
	add_child(stage)
	stage.set_physics_process(false)
	stage.set_process_unhandled_input(false)
	var turret: Turret = stage.find_children("*", "Turret", true, false)[0]
	var worker := Worker.new()
	worker.target = turret.target
	worker.position = turret.position + Vector3(-2.0, -turret.position.y, 0)
	stage.add_child(worker)
	var watcher := Watcher.new()
	watcher.target = turret.target
	watcher.position = turret.position + Vector3(2.7, 1.55, 0)
	stage.add_child(watcher)
	var enemies: Array[Enemy] = [worker, watcher, turret]
	var camera := get_viewport().get_camera_3d()
	camera.position = Vector3(turret.position.x + 0.25, 1.8, 6.95)
	camera.reset_physics_interpolation()
	var args := OS.get_cmdline_user_args()
	var frame := 0
	for level in ConfigService.damage_smoke:
		for enemy in enemies:
			enemy.take_damage(enemy.health - enemy.visual.definition.health * level["health"])
			if enemy._signs.stage_id != level["id"] or not enemy._signs.smoke.emitting:
				push_error("Wrong smoke level for %s." % enemy.name)
				get_tree().quit(1)
				return
		var discharge := false
		for step in 60:
			if args.is_empty():
				await get_tree().physics_frame
			else:
				await RenderingServer.frame_post_draw
				var path := args[0].path_join("damage_%03d.png" % frame)
				if get_viewport().get_texture().get_image().save_png(path) != OK:
					get_tree().quit(1)
					return
			if turret._signs.circuit.get_child_count() > 0:
				discharge = true
				if not args.is_empty():
					print("Arc at frame ", frame)
			frame += 1
		if discharge != (level["arcs"] > 0):
			push_error("Unexpected discharge state at %s." % level["id"])
			get_tree().quit(1)
			return
		print("PASS: ", level["id"])
	for enemy in enemies:
		var plume := enemy._signs.smoke
		enemy.take_damage(enemy.health)
		if plume.emitting or enemy._signs.smoke != null:
			push_error("Damage smoke still emitting after death.")
			get_tree().quit(1)
			return
	await get_tree().process_frame
	await get_tree().process_frame
	for enemy in enemies:
		if enemy._signs.circuit.get_child_count() > 0:
			push_error("Arc still visible after death.")
			get_tree().quit(1)
			return
	print("PASS: damage effects stop on death")
	get_tree().quit()
