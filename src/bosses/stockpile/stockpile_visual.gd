class_name StockpileVisual
extends BossVisual
## STOCKPILE: a corrupted forklift stood up as a heavy mecha, with fork tines on its arms and a load on its back.


func kind() -> String:
	return "stockpile"


func attack_names() -> Array[String]:
	return ["Throw", "Ram", "Fork"]


func blast_at() -> float:
	return 2.0


func portrait_point() -> Vector3:
	return j["head"].global_position


func portrait_framing() -> float:
	return super() * v("size")


func viewer_framing() -> Vector2:
	return Vector2(1.7, 11.0) * v("size")


func _build() -> void:
	scale = Vector3.ONE * v("size")
	StockpileModel.build(self)


func _animate(_delta: float) -> void:
	StockpileAnimator.pose(self)
