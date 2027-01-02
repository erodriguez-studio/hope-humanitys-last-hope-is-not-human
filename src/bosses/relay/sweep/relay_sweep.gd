extends BeamHazard
## The sweep as it hurts: a `BeamHazard` drawn as RELAY's own red beam, whose burnt line outlasts it.

const RelayRay := preload("relay_ray.gd")
## Seconds the line it burnt takes to go cold.
const COOLING := 0.7

var _ray: RelayRay
var _cold := 0.0


func _build() -> void:
	_ray = RelayRay.new(color)
	add_child(_ray)


func _warn(share: float) -> void:
	_ray.sight(from, start, BossHazard.blink(share))


func _burn(bites: Vector3, end: Vector3) -> void:
	_ray.burn(from, end, bites.distance_to(end), get_physics_process_delta_time())


func _fade(delta: float) -> void:
	_cold += delta
	if _cold >= COOLING:
		queue_free()
		return
	_ray.cool(1.0 - _cold / COOLING)
