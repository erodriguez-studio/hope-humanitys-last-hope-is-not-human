class_name ArclightFloor
extends ZoneHazard
## The floor ARCLIGHT charges. The current runs from its hands to both walls and crawls there while it
## warns; then the whole floor leaps with it. It bites Hope once.

## Share of the warning in which the current reaches the walls.
const RUNS := 0.3
## Seconds its light takes to die.
const DIES := 0.25
## Depth of its light, and how far toward the camera and away from it its arcs leap.
const DEPTH := 2.4
const SPREAD := 0.8

var _bitten := false
var _from: float
var _glow: ArclightAir
var _pool: ArclightHaze
var _bolts: ArclightLightning


## `from` is the X of the hands it comes out of.
func _init(of: Rect2, warning: float, lasting: float, amount: float, tint: Color, hope: Player, from: float) -> void:
	super(of, warning, lasting, amount, tint, hope)
	_from = from


func _dress() -> void:
	var middle := area.get_center().x
	_glow = ArclightAir.new(Vector3(area.size.x, area.size.y * 2.2, DEPTH), color, true)
	add_child(_glow)
	_glow.global_position = Vector3(middle, area.position.y + area.size.y * 1.1, 0)
	_pool = ArclightHaze.new(Vector2(area.size.x, 2.6), color)
	add_child(_pool)
	_pool.global_position = Vector3(middle, area.position.y + 0.03, 0)
	_bolts = ArclightLightning.new(color, 1.5)
	add_child(_bolts)


func strike(of: Rect2) -> void:
	if _bitten:
		return
	var before := target.health
	super(of)
	_bitten = target.health < before


func _warn(share: float) -> void:
	var run := minf(share / RUNS, 1.0)
	var lit := BossHazard.blink(share)
	_glow.set_energy(run * (0.25 + 0.35 * share) * (1.0 if lit else 0.45))
	_pool.set_energy(run * (0.45 + 0.5 * share) * (1.0 if lit else 0.5))
	if not _bolts.due(get_physics_process_delta_time()):
		return
	var left := lerpf(_from, area.position.x, run)
	var right := lerpf(_from, area.end.x, run)
	if run < 1.0:
		# The two fronts, racing for the walls.
		for end: float in [left, right]:
			_bolts.thread(_point(lerpf(_from, end, 0.55), 0.05), _point(end, 0.07), 0.11, 0.14, 2)
	_crawl(left, right, 1.7, lerpf(0.05, 0.085, share), lerpf(0.1, 0.2, share), lerpf(0.5, 1.0, share))
	_bolts.flash()


func _burn(time: float) -> void:
	var left := 1.0 - maxf(time - active, 0.0) / DIES
	var flash := 1.0 + 1.2 * exp(-time * 9.0)
	_glow.set_energy(left * flash * randf_range(0.95, 1.25))
	_pool.set_energy(left * flash * 1.5)
	if not _bolts.due(get_physics_process_delta_time()):
		return
	_crawl(area.position.x, area.end.x, 1.3, 0.11 * left, 0.14, left)
	# Arcs that leap off it, as tall as what it bites.
	for leap in int(area.size.x / 1.1):
		var x := randf_range(area.position.x, area.end.x - 0.9)
		var wide := randf_range(0.5, 1.1)
		var deep := Vector3(0, 0, randf_range(-SPREAD, SPREAD) - 0.35)
		var crest := _point(x + wide / 2.0, area.size.y * randf_range(0.7, 1.25)) + deep
		_bolts.thread(_point(x, 0.03) + deep, crest, 0.1 * left, 0.14)
		_bolts.thread(crest, _point(x + wide, 0.03) + deep, 0.1 * left, 0.14)
	_bolts.flash()
	if randf() < 0.35 and time < active:
		ArclightSparks.burst(get_parent(), _point(randf_range(area.position.x, area.end.x), 0.05), color, 7, 5.0)


func _lingers() -> float:
	return DIES


## Threads end to end along the floor, `piece` long.
func _crawl(from: float, to: float, piece: float, width: float, stray: float, strength: float) -> void:
	var pieces := maxi(1, int((to - from) / piece))
	var last := _point(from, 0.05)
	for index in pieces:
		var next := _point(lerpf(from, to, (index + 1.0) / pieces), randf_range(0.03, 0.12))
		_bolts.thread(last, next, width, stray, 0, strength)
		last = next


func _point(x: float, height: float) -> Vector3:
	return Vector3(x, area.position.y + height, 0.35)
