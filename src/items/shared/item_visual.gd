class_name ItemVisual
extends Node3D
## A floating item centred on its origin. Call `advance` every frame; `collect` starts the pickup
## effect (squash, then the model comes apart into an ItemBurst) that ends with `is_gone`. Faces +Z.

## Fraction of the effect spent squashing before the burst.
const SQUASH := 0.2

## Turns and bobs.
var _pivot := Node3D.new()
var _effect: ItemBurst
var _color := Color.WHITE
var _size: float = 0.5
var _time: float
var _collected_for: float = -1.0


func _ready() -> void:
	add_child(_pivot)
	_build(_pivot)
	_effect = ItemBurst.new(_color, _size)
	add_child(_effect)


func advance(delta: float) -> void:
	var definition := ConfigService.item
	_time += delta
	_pivot.position.y = sin(_time * TAU / definition.bob_time) * definition.bob_height
	_pivot.rotation.y = _time * TAU / definition.spin_time
	_animate(_time)
	if _collected_for < 0.0:
		return
	_collected_for += delta
	_show_effect(clampf(_collected_for / definition.collect_time, 0.0, 1.0))


func _show_effect(amount: float) -> void:
	var burst := clampf((amount - SQUASH) / (1.0 - SQUASH), 0.0, 1.0)
	if amount < SQUASH:
		var press := sin(amount / SQUASH * PI / 2.0)
		_pivot.scale = Vector3(1.0 + 0.25 * press, 1.0 - 0.25 * press, 1.0 + 0.25 * press)
		return
	_pivot.scale = Vector3.ONE * (1.0 + 0.25 * maxf(1.0 - burst * 6.0, 0.0))
	_burst(burst)
	_effect.show_at(burst)


func collect() -> void:
	_collected_for = 0.0


## Back to floating, for the model viewer.
func restore() -> void:
	_collected_for = -1.0
	_pivot.scale = Vector3.ONE
	_effect.show_at(0.0)
	_burst(0.0)


func is_collected() -> bool:
	return _collected_for >= 0.0


func is_gone() -> bool:
	return _collected_for >= ConfigService.item.collect_time


## The round glow shader needs a sphere.
func _ball(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh


## Builds the model under `root` and sets `_color` and `_size`.
func _build(_root: Node3D) -> void:
	pass


func _animate(_at: float) -> void:
	pass


## How the model comes apart, 0 to 1. By default it rises and shrinks away.
func _burst(amount: float) -> void:
	_pivot.position.y += amount * _size * 0.8
	_pivot.scale *= maxf(1.0 - amount * amount, 0.01)
