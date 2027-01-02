extends RefCounted
## Poses of RELAY's brood on the joints of a Mortar: dropping out of the hatch with its legs gathered,
## landing on them and scurrying, four legs at a time, low and fast.

const Spring := preload("res://src/bosses/shared/animation/spring.gd")
## When each leg steps, as a share of the stride: two sets of four that take turns.
const STEPS: Array[float] = [0.0, 0.5, 0.55, 0.05, 0.1, 0.6, 0.65, 0.15]
const SWING := 0.4
const REACH := 0.6
const LIFT := 0.34
## Strides a second.
const CADENCE := 6.5
## How much lower than a Mortar it carries its body.
const LOW := 0.16

var _body := Spring.new(420.0, 22.0)
var _tilt := Spring.new(300.0, 16.0)
var _run := 0.0


func land() -> void:
	_body.speed.y -= 9.0


## `leap` is how far through its drop it is, below 0 once it runs.
func pose(boss: RelayVisual, rig: MortarRig, delta: float) -> void:
	var gathered := 0.0
	var at := Vector3(0, -LOW, 0)
	var tilt := Vector3(0.1, 0, 0)
	if boss.leap >= 0.0:
		gathered = 1.0 - smoothstep(0.45, 1.0, boss.leap)
		tilt.x = lerpf(-0.5, 0.25, boss.leap)
	else:
		_run += CADENCE * delta
		at += Vector3(sin(_run * TAU) * 0.05, cos(_run * TAU * 2.0) * 0.04, 0)
		tilt += Vector3(sin(_run * TAU * 2.0) * 0.05, sin(_run * TAU) * 0.08, cos(_run * TAU) * 0.07)
	if delta <= 0.0:
		_body.rest(at)
		_tilt.rest(tilt)
	rig.torso.position = Vector3(0, MortarRig.TORSO_HEIGHT, 0) + _body.chase(at, delta)
	rig.torso.position.y = maxf(rig.torso.position.y, 0.45)
	rig.torso.rotation = _tilt.chase(tilt, delta)
	var along := Vector3(boss.facing, 0, 0).rotated(Vector3.UP, -boss.rotation.y)
	for index in MortarRig.LEGS:
		var foot: Vector3 = MortarRig.FEET[index]
		if boss.leap < 0.0:
			var step := fposmod(_run + STEPS[index], 1.0)
			if step < SWING:
				foot += along * lerpf(-REACH, REACH, step / SWING) + Vector3.UP * sin(step / SWING * PI) * LIFT
			else:
				foot += along * lerpf(REACH, -REACH, (step - SWING) / (1.0 - SWING))
		rig.stand(index, foot.lerp(foot * Vector3(0.5, 1, 0.5) + Vector3(0, 0.45, 0), gathered))
	# Its fangs never stop snapping.
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		rig.jaws[index].rotation.y = side * absf(sin(boss.time * 17.0)) * 0.35
	var turn := Basis(Vector3.UP, boss.rotation.y)
	var roll := Basis(Vector3.BACK, Vector3.UP.signed_angle_to(boss.surface, Vector3.BACK))
	boss.body.basis = turn.inverse() * roll * turn
	# It comes out of the hatch small and is whole before it lands.
	boss.body.scale = Vector3.ONE * (lerpf(0.45, 1.0, smoothstep(0.0, 0.6, boss.leap)) if boss.leap >= 0.0 else 1.0)
	boss.palette.set_alert(0.5 + 0.5 * sin(boss.time * 12.0))
