class_name ChorusBlast
extends EnemyWreck
## CHORUS coming apart in its blast: every part thrown hard away from the head.


func _init(owner: Node3D, body: Node3D, from: Vector3) -> void:
	super(owner, body, true, true)
	var random := RandomNumberGenerator.new()
	random.seed = 29
	for part in _parts:
		var center := part.start * part.pivot
		part.velocity = ((center - from).normalized() * random.randf_range(4.0, 9.0)
			+ Vector3(0, random.randf_range(1.0, 5.0), random.randf_range(-1.0, 2.0)))
		part.spin *= 1.8
		part.land = (part.velocity.y + sqrt(part.velocity.y ** 2 + 2.0 * GRAVITY * maxf(center.y, 0.0))) / GRAVITY
