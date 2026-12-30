extends Node3D
## Every enemy hurts Hope when she stands in range, and Hope's shots destroy a worker.


func _ready() -> void:
	var failed := false
	var floor_body := StaticBody3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(60, 1, 3)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	floor_body.add_child(collision)
	floor_body.position.y = -0.5
	add_child(floor_body)
	var player := Player.new()
	add_child(player)
	for kind in EnemyPlacement.KINDS:
		var placement := EnemyPlacement.new()
		placement.kind = kind
		placement.position = Vector2(7, 0)
		placement.mount = "ground"
		var enemy := placement.spawn(self, player)
		player.respawn(Vector3.ZERO)
		player.heal_full()
		for frame in 60 * 8:
			await get_tree().physics_frame
			if player.health < ConfigService.max_health:
				break
		var hit := player.health < ConfigService.max_health
		print("%s: %s hurts Hope" % ["PASS" if hit else "FAIL", kind])
		failed = failed or not hit
		enemy.queue_free()
		await get_tree().physics_frame
	player.invulnerable = true
	player.respawn(Vector3.ZERO)
	var worker := Worker.new()
	worker.target = player
	worker.position = Vector3(6, 0, 0)
	add_child(worker)
	for frame in 60 * 8:
		if frame % 20 == 0:
			Input.action_press("shoot")
		elif frame % 20 == 2:
			Input.action_release("shoot")
		await get_tree().physics_frame
		if not is_instance_valid(worker):
			break
	var dead := not is_instance_valid(worker)
	print("%s: shots destroy a worker" % ("PASS" if dead else "FAIL"))
	get_tree().quit(1 if failed or not dead else 0)
