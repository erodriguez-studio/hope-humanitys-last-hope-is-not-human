extends Node3D
## RELAY's eye through a sweep: light gathers in it, flares as the beam leaves and burns on until it ends.
## Out of a fight it also shows the beam, which in one is a `RelaySweep`.

const Charge := preload("res://src/enemies/watcher/animation/charge/charge.gd")
const RelayRay := preload("relay_ray.gd")
## The Watcher's charge next to its eye, which is smaller.
const SIZE := 1.7
## Seconds the flare of the shot lasts.
const FLARE := 0.25

var _charge: Charge
var _ray: RelayRay


func _init(color: Color) -> void:
	_charge = Charge.new(color)
	_charge.top_level = true
	_charge.scale = Vector3.ONE * SIZE
	add_child(_charge)
	_ray = RelayRay.new(color)
	add_child(_ray)


## Its meshes of light, which take no part in the white blink of a hit.
func lights() -> Array[MeshInstance3D]:
	var result := _ray.lights()
	for mesh: MeshInstance3D in _charge.find_children("*", "MeshInstance3D", true, false):
		result.append(mesh)
	return result


func pose(boss: RelayVisual, delta: float) -> void:
	# Seconds since it began to burn.
	var lit := boss.time - boss.windup() - boss.v("sweep_warn")
	if boss.state != EnemyVisual.State.ATTACK or boss.attack != Relay.Attack.SWEEP or lit >= boss.v("sweep_time"):
		_charge.visible = false
		_ray.rest()
		return
	var eye := boss.j["eye"]
	var at := eye.global_position
	_charge.global_position = at
	_charge.animate(boss.wind(), boss.time, lit >= 0.0, clampf(1.0 - lit / FLARE, 0.0, 1.0) if lit >= 0.0 else 0.0)
	if boss.fighting or boss.time < boss.windup():
		_ray.rest()
		return
	var way := eye.global_basis.z.normalized()
	# Down to the floor it stands on.
	var to := at + way * clampf((at.y - boss.global_position.y) / maxf(-way.y, 0.01), 0.5, 8.0)
	if lit < 0.0:
		_ray.sight(at, to, BossHazard.blink(1.0 + lit / boss.v("sweep_warn")))
	else:
		_ray.burn(at, to, boss.v("sweep_bite"), delta)
