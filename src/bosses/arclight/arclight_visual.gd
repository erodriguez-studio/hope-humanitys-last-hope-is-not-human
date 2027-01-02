class_name ArclightVisual
extends BossVisual
## ARCLIGHT: a slim blue and grey maintenance mecha with a lit core in its chest, two Tesla coils on its
## back and three fingered hands that arc between their tips.

var ceramic: ShaderMaterial


func kind() -> String:
	return "arclight"


func attack_names() -> Array[String]:
	return ["Floor", "Arc", "Charge"]


func blast_at() -> float:
	return 2.0


func portrait_point() -> Vector3:
	return j["head"].global_position


func portrait_framing() -> float:
	return super() * v("size")


func viewer_framing() -> Vector2:
	return Vector2(2.4, 12.5) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	ArclightMaterials.apply(self)
	ArclightModel.build(self)


func _animate(_delta: float) -> void:
	ArclightAnimator.pose(self)


func _blast() -> void:
	effect.explode(Vector3(0, 1.4, 0), 2.6, shine("energy"))
	effect.boom()
