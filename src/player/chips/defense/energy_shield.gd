class_name EnergyShield
extends Node
## The Defense chip's holographic shield: it takes most of one hit, then recharges.

var _cooldown: float


func update(delta: float) -> void:
	_cooldown = ChipLoadout.cool(_cooldown, delta)


func reset() -> void:
	_cooldown = 0.0


func ready_to_block() -> bool:
	return ChipLoadout.has("defense") and _cooldown <= 0.0


## Raises the shield round `visual` on `side` and returns what is left of `amount`.
func absorb(amount: float, body: Node3D, visual: HopeVisual, side: float) -> float:
	var values: Dictionary = ConfigService.chip_values["defense"]
	_cooldown = values["shield_cooldown"]
	BarrierFlash.spawn(body, visual, side, ChipLoadout.color("defense"))
	return amount * (1.0 - float(values["shield_absorb"]))
