class_name PortcullisVisual
extends BossVisual
## PORTCULLIS: the perimeter's fortress mech, half again as tall as Hope: stepped feet, missile batteries on its
## shoulders, a barred gate over the cannon in its chest and two boosters and two red tipped wings on its back.

## The light grey of its feet.
var steel: ShaderMaterial


func kind() -> String:
	return "portcullis"


func attack_names() -> Array[String]:
	return ["Missiles", "Stomp", "Cannon"]


func blast_at() -> float:
	return 3.0


func portrait_point() -> Vector3:
	return j["head"].global_position + Vector3(0, 0.1, 0)


func portrait_framing() -> float:
	return 1.3 * v("size")


func viewer_framing() -> Vector2:
	return Vector2(3.2, 20.0) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	steel = paint("steel", "steel")
	PortcullisModel.build(self)


func _animate(_delta: float) -> void:
	PortcullisAnimator.pose(self)


func _blast() -> void:
	effect.explode(Vector3(0, 3.8, 0), 4.6, palette.armor)
	effect.explode(Vector3(0, 1.6, 0.9), 2.8, palette.accent)
	effect.boom()
