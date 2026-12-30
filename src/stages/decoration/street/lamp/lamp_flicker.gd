class_name LampFlicker
extends Node
## A lamp on a failing supply: mostly on, with stutters and short blackouts.

var light: OmniLight3D
var glowing: Array[Node3D] = []

var _time := 0.0
var _full := 0.0


func _ready() -> void:
	_full = light.light_energy


func _process(delta: float) -> void:
	_time += delta
	var cycle := fmod(_time, 4.3)
	var on := not (cycle > 3.1 and fmod(_time * 11.0, 1.0) < 0.55) and not (cycle > 3.75 and cycle < 4.05)
	light.light_energy = _full if on else 0.0
	for node in glowing:
		node.visible = on
