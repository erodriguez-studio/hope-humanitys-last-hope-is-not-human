class_name DynamoAnimator
## Poses of the Dynamo: hovering with its rings turning, charging with the shells apart, throwing,
## flinch and dropping.

## Yaw when looking sideways along the play plane.
const TURN := 1.2
## Where the ball forms, ahead of the sphere.
const MOUTH := 0.95


static func pose(dynamo: DynamoVisual) -> void:
	var values := ConfigService.dynamo
	var t := dynamo.time
	var moving := dynamo.state == EnemyVisual.State.MOVE
	var charge := 0.0
	var recoil := 0.0
	var orb_size := 0.0
	var fall := 0.0
	if dynamo.state == EnemyVisual.State.ATTACK:
		var after := t - values.charge_windup
		if after < 0.0:
			charge = smoothstep(0.0, values.charge_windup * 0.7, t)
			orb_size = smoothstep(values.charge_windup * 0.15, values.charge_windup, t)
		else:
			charge = 1.0 - smoothstep(0.0, 0.45, after)
			recoil = 1.0 - smoothstep(0.0, 0.35, after)
	elif dynamo.state == EnemyVisual.State.DEATH:
		fall = smoothstep(0.0, DynamoVisual.BLAST_AT, t)
	var hit := dynamo.flinch()

	dynamo.rotation.y = dynamo.heading * TURN
	var height := values.hover_height + sin(t * 2.2) * 0.07
	dynamo.body.position = Vector3(0, lerpf(height, 0.7, fall * fall), -recoil * 0.3 - hit * 0.12)
	dynamo.body.rotation = Vector3((0.18 if moving else 0.0) - recoil * 0.25 - hit * 0.3, 0, fall * 0.9)
	dynamo.parts.top.position.y = charge * 0.11 + fall * 0.08
	dynamo.parts.bottom.position.y = -charge * 0.11 - fall * 0.08
	# The petals breathe while it drifts and open wide to charge.
	var open := 0.012 + sin(t * 3.1) * 0.012 + charge * 0.13 + hit * 0.06 + fall * 0.1
	for index in dynamo.parts.petals.size():
		dynamo.parts.petals[index].position = dynamo.parts.outward[index] * open
	dynamo.arcs.position = dynamo.body.position
	dynamo.arcs.crackle(maxf(charge, hit), t)
	# The rings spin faster as it charges and settle flat around the path of the ball.
	var spin := t * 1.6 + charge * charge * 6.0
	dynamo.parts.rings[0].basis = Basis(Vector3.UP, spin) * Basis(Vector3.RIGHT, lerpf(0.5, PI / 2.0, charge))
	dynamo.parts.rings[1].basis = Basis(Vector3.BACK, lerpf(spin * 0.8, 0.0, charge)) * Basis(Vector3.RIGHT, lerpf(-0.7, PI / 2.0, charge))
	var elevation := atan2(dynamo.aim.y, absf(dynamo.aim.x))
	var forward := Vector3(0, sin(elevation), cos(elevation))
	dynamo.orb.position = Vector3(0, height, 0) + forward * MOUTH
	dynamo.orb.update(orb_size, t)
	dynamo.palette.set_alert(charge)
	dynamo.palette.set_power(1.0 if hit <= 0.0 else 0.3 + absf(sin(t * 50.0)))
