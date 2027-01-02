class_name BarrierFlash
## The barrier the Defense chip throws up as a hit lands: a lattice of hexagons wrapped round Hope's body
## that spreads from her chest, on the side struck, over all of her. It only shows, and is gone in a moment.

const SHADER := preload("res://src/player/chips/barrier/barrier_flash.gdshader")
const TIME := 0.5
## How far the front of the lattice travels in that time: past her feet, with room to fade behind it.
const REACH := 2.6


## Round the limbs of `visual`, which belongs to `body`. `side` is where the hit came from: 1 right, -1 left.
static func spawn(body: Node3D, visual: HopeVisual, side: float, color: Color) -> void:
	# The chest, or the same height on her back when that is where the blow came from.
	var chest := visual.core.global_position - body.global_position
	var origin := Vector3(side * absf(chest.x), chest.y, chest.z)
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("tint", color)
	material.set_shader_parameter("origin", origin)
	material.set_shader_parameter("anchor", body.global_position)
	var shells: Array[MeshInstance3D] = []
	for segment in visual.body_segments():
		shells.append(_wrap(segment, material))
	var tween := body.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(func(front: float) -> void:
		material.set_shader_parameter("front", front)
		material.set_shader_parameter("anchor", body.global_position),
		0.0, REACH, TIME)
	tween.tween_callback(func() -> void:
		for shell in shells:
			if is_instance_valid(shell):
				shell.queue_free())


## A smooth capsule round one limb, riding its joint so it keeps the pose.
static func _wrap(segment: Array, material: Material) -> MeshInstance3D:
	var joint: Node3D = segment[0]
	var start: Vector3 = segment[1]
	var end := joint.to_local((segment[2] as Node3D).to_global(segment[3]))
	var capsule := CapsuleMesh.new()
	capsule.radius = segment[4]
	capsule.height = start.distance_to(end) + capsule.radius * 2.0
	var shell := Shapes.add(joint, capsule, (start + end) * 0.5, material)
	# A capsule reads the same from either end, so it only ever has to tip toward the upper one.
	var along := (end - start).normalized()
	shell.quaternion = Quaternion(Vector3.UP, along if along.y >= 0.0 else -along)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shell.reset_physics_interpolation()
	return shell
