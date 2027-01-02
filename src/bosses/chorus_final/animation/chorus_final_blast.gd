class_name ChorusFinalBlast
extends EnemyWreck
## Its last burst: every plate thrown outward from the gem.


func _init(owner: Node3D, body: Node3D, from: Vector3) -> void:
	# Where the gem is by now: it has been lifted off its rest.
	var core := body.to_local((owner as ChorusFinalVisual).j["gem"].global_position) if owner.is_inside_tree() else from
	super(owner, body, true, true)
	var random := RandomNumberGenerator.new()
	random.seed = 47
	for part in _parts:
		var center := part.start * part.pivot
		part.velocity = ((center - core).normalized() * random.randf_range(3.0, 7.5)
			+ Vector3(0, random.randf_range(0.5, 4.5), random.randf_range(-1.0, 2.0)))
		part.spin *= 1.6
		part.land = (part.velocity.y + sqrt(part.velocity.y ** 2 + 2.0 * GRAVITY * maxf(center.y, 0.0))) / GRAVITY
