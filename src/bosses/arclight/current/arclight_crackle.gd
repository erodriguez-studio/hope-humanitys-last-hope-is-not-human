class_name ArclightCrackle
extends Node3D
## The electricity ARCLIGHT carries: rings climbing its coils, arcs jumping between their orbs and, in
## each attack, the way the current takes through its body.

## How charged it is while it does nothing.
const RESTING := 0.1
## Seconds between two arcs off its coils at rest, and how long each stays.
const GAP := Vector2(0.45, 1.3)
const ARC := 0.16

var _charge := 0.0
var _next := 0.0
var _arc := 0.0
var _bolts: ArclightLightning


func _init(color: Color) -> void:
	_bolts = ArclightLightning.new(color, 1.25)
	add_child(_bolts)


func pose(boss: ArclightVisual, delta: float) -> void:
	if delta <= 0.0 or boss.state == EnemyVisual.State.DEATH or boss.asleep():
		# Posed without a clock, as the holograms of CHORUS are, or asleep it carries none; its death has its own.
		_bolts.douse()
		if delta <= 0.0 or boss.asleep():
			_ring(boss, 0.0, -1.0)
		return
	_charge = move_toward(_charge, boss.charge(), delta * 4.0)
	_ring(boss, delta, _charge)
	_next -= delta
	if _next <= 0.0:
		_next = randf_range(GAP.x, GAP.y)
		_arc = ARC
	_arc -= delta
	if not _bolts.due(delta):
		return
	var tips := [boss.coil_tip(0), boss.coil_tip(1)]
	if _arc > 0.0 or _charge > 0.4:
		_bolts.thread(tips[0], tips[1], 0.035 + 0.03 * _charge, 0.1, 1 + int(_charge * 2.0))
	if boss.waking >= 0.0 and _charge > 0.5:
		_feed_roof(boss, tips)
	elif boss.state == EnemyVisual.State.ATTACK and _charge > 0.5:
		match boss.attack:
			Arclight.Attack.FLOOR:
				_feed_floor(boss, tips)
			Arclight.Attack.ORBS:
				_feed_balls(boss, tips)
			Arclight.Attack.COILS:
				_feed_roof(boss, tips)
	_bolts.flash()


func _ring(boss: ArclightVisual, delta: float, charge: float) -> void:
	for current in boss.currents:
		current.update(delta, charge)


## Down both arms, out of its hands and into the floor.
func _feed_floor(boss: ArclightVisual, tips: Array) -> void:
	for index in 2:
		if boss.fist(index).y - boss.global_position.y > 0.5:
			continue
		var elbow := boss.j["elbow%d" % index].global_position + Vector3(0, 0, 0.12)
		_bolts.thread(tips[index], elbow, 0.05, 0.12)
		_bolts.thread(elbow, boss.fist(index) + Vector3(0, 0, 0.12), 0.06, 0.1, 1)


## From both orbs into the balls growing over them.
func _feed_balls(boss: ArclightVisual, tips: Array) -> void:
	if boss.time > boss.windup():
		return
	for index in 2:
		_bolts.thread(tips[index], boss.ball_at(2), 0.045, 0.1, 1)


## Up its raised arms to its open hands.
func _feed_roof(boss: ArclightVisual, tips: Array) -> void:
	for index in 2:
		_bolts.thread(tips[index], boss.fist(index), 0.05, 0.12, 1)
	_bolts.thread(boss.fist(0), boss.fist(1), 0.04, 0.16, 1)
