class_name ForemanVisual
extends BossVisual
## FOREMAN: an assembly mecha with a bay open in its chest, a press for one arm, a laser welder for the
## other and two cranes on its back, which drop workers.

var copper: ShaderMaterial


func kind() -> String:
	return "foreman"


func attack_names() -> Array[String]:
	return ["Press", "Weld", "Drop"]


func blast_at() -> float:
	return 2.2


func portrait_point() -> Vector3:
	return j["head"].global_position


func portrait_framing() -> float:
	return super() * v("size")


func viewer_framing() -> Vector2:
	return Vector2(2.5, 14.0) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	ForemanMaterials.apply(self)
	ForemanModel.build(self)


func _animate(_delta: float) -> void:
	ForemanAnimator.pose(self)
