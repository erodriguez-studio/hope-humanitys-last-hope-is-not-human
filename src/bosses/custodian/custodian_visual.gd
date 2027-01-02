class_name CustodianVisual
extends BossVisual
## CUSTODIAN: the keeper of containment, a tall dark and bronze machine with an amber core, claws that
## inject and the roots it was guarding grown all over it.

## Its growth: bark, leaves and moss.
var wood: ShaderMaterial
var leaf: ShaderMaterial
var moss: ShaderMaterial


func kind() -> String:
	return "custodian"


func attack_names() -> Array[String]:
	return ["Inject", "Capsule", "Roots"]


func blast_at() -> float:
	return 2.2


func portrait_point() -> Vector3:
	return j["head"].global_position


func portrait_framing() -> float:
	return super() * v("size")


func viewer_framing() -> Vector2:
	return Vector2(2.1, 12.5) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	wood = paint("wood", "organic")
	leaf = paint("leaf", "organic")
	moss = paint("moss", "organic")
	CustodianModel.build(self)


func _animate(_delta: float) -> void:
	CustodianAnimator.pose(self)


func _blast() -> void:
	effect.explode(Vector3(0, 2.0, 0), 2.4, shine("energy"))
	effect.boom()
