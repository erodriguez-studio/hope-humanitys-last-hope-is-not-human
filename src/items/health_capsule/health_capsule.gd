class_name HealthCapsule
extends Item
## Restores part of Hope's health. Left in place while her health is full.

var definition: HealthCapsuleDefinition


func _init(id: String) -> void:
	definition = ConfigService.health_capsules[id]


func _create_visual() -> ItemVisual:
	return HealthCapsuleVisual.new(definition)


func _wanted(player: Player) -> bool:
	return player.health < ChipLoadout.max_health()


func _apply(player: Player) -> bool:
	return player.heal(definition.amount(ChipLoadout.max_health()))
