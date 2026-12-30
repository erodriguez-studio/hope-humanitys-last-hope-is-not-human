extends Node
## A bot holds right and jumps at walls and pits; fails if it cannot reach the goal
## or if it can get past either end of the stage.


func _ready() -> void:
	var stage: Node3D = load(SceneRouter.STAGE_00).instantiate()
	stage.set("play_intro", false)
	add_child(stage)
	var player: Player = stage._player
	# This checks the route; fighting is covered by tests/enemies/behavior.
	player.invulnerable = true
	var furthest := 0.0
	var held := 0
	Input.action_press("move_right")
	for frame in 60 * 90:
		await get_tree().physics_frame
		furthest = maxf(furthest, player.position.x)
		held += 1
		if Input.is_action_pressed("jump"):
			# Hold a few frames so the jump has started before it can be released.
			if held > 4 and player.velocity.y <= 0.0:
				Input.action_release("jump")
		elif player.is_on_wall() or (player.is_on_floor() and _pit_ahead(player)):
			Input.action_press("jump")
			held = 0
		if player.position.x > stage.GOAL_X:
			print("PASS: goal reached in %.1f s" % (frame / 60.0))
			var right := await _escapes(player, "move_right", stage.BOUNDARIES[1].position.x)
			player.respawn(stage.SPAWN)
			var left := await _escapes(player, "move_left", stage.BOUNDARIES[0].end.x)
			if right or left:
				print("FAIL: left the stage (right: %s, left: %s)" % [right, left])
			else:
				print("PASS: both ends hold")
			get_tree().quit(1 if right or left else 0)
			return
	print("FAIL: furthest x = %.1f" % furthest)
	get_tree().quit(1)


## True when spamming jump and dash against an end gets past it.
func _escapes(player: Player, action: String, limit: float) -> bool:
	Input.action_release("move_right")
	Input.action_press(action)
	for frame in 60 * 8:
		if frame % 20 == 0:
			Input.action_press("jump")
			Input.action_press("dash")
		elif frame % 20 == 15:
			Input.action_release("jump")
			Input.action_release("dash")
		await get_tree().physics_frame
		if (player.position.x - limit) * (1.0 if action == "move_right" else -1.0) > 0.0:
			return true
	Input.action_release(action)
	return false


## True when there is nothing to land on just ahead. Drops with a floor below are walked off.
func _pit_ahead(player: Player) -> bool:
	var from := player.global_position + Vector3(0.6, 0.2, 0)
	var ray := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 12.0, 1, [player.get_rid()])
	return player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
