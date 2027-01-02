class_name CoilDischarge
extends ZoneHazard
## What a coil of the roof lets go: lightning down the whole stretch under it, from its tip to the floor.
## The coil lights up as a warning, and its light falls on the stretch of floor it is about to strike.

const THREADS := 4
## Seconds its light takes to die.
const DIES := 0.2
## Height of the light that rises off the floor as it warns.
const SHINE := 1.3
## Depth of the light, toward the camera and away from it, and of where the lightning lands.
const DEPTH := 2.0
const SPREAD := 0.55

var _struck := false
var _column: ArclightAir
var _pool: ArclightHaze
var _shine: ArclightAir
var _bolts: ArclightLightning
var _lamp := OmniLight3D.new()


func _dress() -> void:
	var middle := area.get_center()
	_column = ArclightAir.new(Vector3(area.size.x, area.size.y, DEPTH), color, false)
	add_child(_column)
	_column.global_position = Vector3(middle.x, middle.y, 0)
	_pool = ArclightHaze.new(Vector2(area.size.x, 2.4), color)
	add_child(_pool)
	_pool.global_position = Vector3(middle.x, area.position.y + 0.03, 0)
	_shine = ArclightAir.new(Vector3(area.size.x, SHINE, DEPTH), color, true)
	add_child(_shine)
	_shine.global_position = Vector3(middle.x, area.position.y + SHINE / 2.0, 0)
	_bolts = ArclightLightning.new(color, ArclightLightning.BOLT_ENERGY)
	add_child(_bolts)
	_lamp.light_color = color
	_lamp.omni_range = 6.0
	# Or a polished floor shows it as a round spot.
	_lamp.light_specular = 0.0
	add_child(_lamp)
	_lamp.global_position = Vector3(middle.x, area.position.y + 1.2, 1.2)
	_light(0.0)


func _warn(share: float) -> void:
	var pulse := 0.85 + 0.15 * sin(_age * 60.0)
	_pool.set_energy(lerpf(1.4, 2.6, share) * pulse)
	_shine.set_energy(lerpf(1.0, 2.0, share) * pulse)
	if not _bolts.due(get_physics_process_delta_time()):
		return
	# Short arcs off the floor, more of them as it nears, some ahead of Hope and some behind.
	for arc in 2 + int(share * 4.0):
		var foot := Vector3(randf_range(area.position.x + 0.1, area.end.x - 0.1), area.position.y, randf_range(-SPREAD, SPREAD))
		_bolts.thread(foot, foot + Vector3(randf_range(-0.3, 0.3), randf_range(0.25, 0.4 + 0.5 * share), randf_range(-0.2, 0.2)),
			ArclightLightning.BOLT * 0.6, 0.1, 1)
	_bolts.flash()


func _burn(time: float) -> void:
	if not _struck:
		_struck = true
		for side: float in [-0.3, 0.0, 0.3]:
			ArclightSparks.burst(get_parent(), Vector3(area.get_center().x + side * area.size.x, area.position.y + 0.05, 0.1),
				color, 12, 7.0)
	var left := 1.0 - maxf(time - active, 0.0) / DIES
	_light(left * randf_range(0.75, 1.0))
	if not _bolts.due(get_physics_process_delta_time()):
		return
	var tip := Vector3(area.get_center().x, area.end.y, 0)
	for thread in THREADS:
		# One to each share of its width, so none of it looks safe.
		var x := area.position.x + area.size.x * (thread + randf_range(0.2, 0.8)) / THREADS
		var deep := randf_range(-SPREAD, SPREAD)
		var bend := Vector3(lerpf(tip.x, x, 0.8), lerpf(tip.y, area.position.y, randf_range(0.2, 0.35)), deep * 0.7)
		_bolts.thread(tip, bend, ArclightLightning.BOLT * left, 0.2)
		_bolts.thread(bend, Vector3(x, area.position.y, deep), ArclightLightning.BOLT * left, 0.28, ArclightLightning.BOLT_FORKS)
	_bolts.flash()


func _lingers() -> float:
	return DIES


func _light(share: float) -> void:
	_column.set_energy(share * 0.5)
	_shine.set_energy(0.0)
	_pool.set_energy(share * 1.3)
	_lamp.light_energy = share * 4.0
