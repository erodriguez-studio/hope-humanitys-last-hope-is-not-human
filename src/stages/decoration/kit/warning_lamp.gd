class_name WarningLamp
extends Node3D
## A blinking road lamp: a glowing lens that lights its surroundings while on.

const PERIOD := 1.1

var color := PropKit.AMBER
## Fraction of the period this lamp is ahead of the others.
var phase := 0.0

var _time := 0.0
var _lens := StandardMaterial3D.new()
var _light := OmniLight3D.new()


func _ready() -> void:
	_lens.albedo_color = color
	_lens.emission_enabled = true
	_lens.emission = color
	_lens.disable_fog = true
	Shapes.sphere(self, 0.11, Vector3.ZERO, _lens)
	_light.light_color = color
	_light.omni_range = 2.6
	add_child(_light)


func _process(delta: float) -> void:
	_time += delta
	var on := fmod(_time / PERIOD + phase, 1.0) < 0.5
	_lens.emission_energy_multiplier = 3.0 if on else 0.15
	_light.light_energy = 1.3 if on else 0.0
