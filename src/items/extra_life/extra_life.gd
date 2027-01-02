class_name ExtraLife
extends Item
## Gives Hope one more life. Left in place while she has the most she can carry.


func _create_visual() -> ItemVisual:
	return ExtraLifeVisual.new()


func _wanted(player: Player) -> bool:
	return player.lives < ConfigService.lives


func _apply(player: Player) -> bool:
	return player.add_life()


func _pitches() -> PackedFloat32Array:
	return PackedFloat32Array([523.0, 659.0, 784.0, 1047.0, 784.0, 1047.0])
