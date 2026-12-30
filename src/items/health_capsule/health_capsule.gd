class_name HealthCapsule
extends Item
## Restores part of Hope's health. Left in place while her health is full.

var definition: HealthCapsuleDefinition


func _init(id: String) -> void:
	definition = ConfigService.health_capsules[id]


func _create_visual() -> ItemVisual:
	return HealthCapsuleVisual.new(definition)


func _apply(player: Player) -> bool:
	return player.heal(definition.amount(ConfigService.max_health))
