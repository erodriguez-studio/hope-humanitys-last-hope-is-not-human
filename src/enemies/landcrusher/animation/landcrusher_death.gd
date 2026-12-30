class_name LandcrusherDeath
extends RefCounted
## Effects of LANDCRUSHER's death: small blasts while it buckles, then it blows apart. A boss ends its
## stage, so the pieces stay where they fall.

## Fraction of `death_time` at which it blows up.
const BLOW := 0.7
## Moment as a fraction of the way to BLOW, and where.
const BURSTS: Array = [[0.05, Vector3(-0.9, 2.5, 0.4)], [0.25, Vector3(0.6, 2.1, 0.6)], [0.45, Vector3(1.4, 2.0, 0.3)],
	[0.62, Vector3(-0.4, 1.7, 0.6)], [0.78, Vector3(0.1, 2.3, 0.7)], [0.9, Vector3(-0.7, 1.1, 0.5)]]

var _boss: LandcrusherVisual
var _wreck: EnemyWreck
var _next := 0


func _init(boss: LandcrusherVisual) -> void:
	_boss = boss


func pose() -> void:
	var until := _boss.definition.death_time * BLOW
	if _wreck == null:
		LandcrusherAnimator.pose(_boss)
		while _next < BURSTS.size() and _boss.time >= BURSTS[_next][0] * until:
			_boss.effect.explode(BURSTS[_next][1], 0.4, _boss.palette.frame)
			_next += 1
		if _boss.time < until:
			return
		_wreck = EnemyWreck.new(_boss, _boss.body, true)
		_boss.effect.explode(Vector3(0, 1.6, 0.3), 1.8, _boss.palette.armor)
		for side: float in [-1.0, 1.0]:
			_boss.effect.explode(Vector3(side * 1.1, 1.2, 0.2), 0.9, _boss.palette.armor)
	_wreck.pose(_boss.time - until, INF)
	_boss.palette.set_alert(0.0)
	_boss.palette.set_power(0.0)


func restore() -> void:
	if _wreck != null:
		_wreck.restore()
