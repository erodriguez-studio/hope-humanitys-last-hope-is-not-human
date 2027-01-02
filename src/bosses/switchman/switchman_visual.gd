class_name SwitchmanVisual
extends BossVisual
## SWITCHMAN: a shunting locomotive stood up as a mecha: a cab for a head, the engine's nose for a chest,
## its buffers and plough below, a drive wheel behind each shin and two heavy arms ending in claws.

## The cream band of its livery.
var stripe: ShaderMaterial
var glass: ShaderMaterial


func kind() -> String:
	return "switchman"


func attack_names() -> Array[String]:
	return ["Cross", "Couple", "Signal"]


func blast_at() -> float:
	return 2.0


func portrait_point() -> Vector3:
	return j["head"].global_position


func portrait_framing() -> float:
	return super() * v("size")


func viewer_framing() -> Vector2:
	return Vector2(2.2, 12.0) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	SwitchmanMaterials.apply(self)
	SwitchmanModel.build(self)


func _animate(_delta: float) -> void:
	SwitchmanAnimator.pose(self)


func _blast() -> void:
	effect.explode(Vector3(0, 1.4, 0.6), 2.8, palette.accent)
	effect.explode(Vector3(0, 1.8, -0.6), 1.8, palette.armor)
	effect.boom()
