class_name ArclightShock
extends Node3D
## The current that jumps from ARCLIGHT into Hope when she touches it, and goes on crackling over her for a
## moment. Looks only.

const TIME := 0.5
## Seconds it stays joined to ARCLIGHT.
const JOINED := 0.28
const THREADS := 4

var _boss: ArclightVisual
var _hope: Player
var _age := 0.0
var _bolts: ArclightLightning
var _lamp := OmniLight3D.new()


func _init(boss: ArclightVisual, hope: Player) -> void:
	_boss = boss
	_hope = hope
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_bolts = ArclightLightning.new(boss.tone("energy"), 1.5)
	add_child(_bolts)
	_lamp.light_color = boss.tone("energy")
	_lamp.omni_range = 3.0
	add_child(_lamp)


func _ready() -> void:
	ArclightSparks.burst(self, _spot(0.0, 0.6), _boss.tone("energy"), 16, 6.0)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age > TIME:
		queue_free()
		return
	var left := 1.0 - _age / TIME
	_lamp.global_position = _spot(0.0, 0.6) + Vector3(0, 0, 0.6)
	_lamp.light_energy = left * 2.5 * randf_range(0.6, 1.0)
	if not _bolts.due(delta):
		return
	if _age < JOINED:
		var near := 0 if _boss.coil_tip(0).distance_to(_spot(0.0, 0.6)) < _boss.coil_tip(1).distance_to(_spot(0.0, 0.6)) else 1
		_bolts.thread(_boss.coil_tip(near), _spot(0.0, 0.8), 0.1, 0.2, 2)
		_bolts.thread(_boss.core_at(), _spot(0.0, 0.5), 0.1, 0.16, 1)
	for thread in THREADS:
		# From one side of her to the other, each at its own height.
		var low := (thread + randf()) / THREADS
		_bolts.thread(_spot(-1.0, low), _spot(1.0, clampf(low + randf_range(-0.3, 0.3), 0.0, 1.0)), 0.06, 0.14, 1, 0.4 + 0.6 * left)
	_bolts.flash()


## A point of her outline: `side` from -1 to 1 and `height` from her feet, 0, to her head, 1.
func _spot(side: float, height: float) -> Vector3:
	return _hope.global_position + Vector3(side * 0.3, _hope.body_height() * height, 0.35)
