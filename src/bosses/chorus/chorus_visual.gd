class_name ChorusVisual
extends BossVisual
## CHORUS: a giant, corrupted copy of Hope's head set into the floor and wired to its power source, with
## a gem of corrupted energy on its brow. It fights through holograms of the stage bosses.

## Rows of holograms.csv, in the order of its attacks.
var rows: Array[Dictionary] = ChorusHolograms.load_rows()
var holograms: ChorusHolograms
## Cables that carry the power, as bezier curves of four points.
var conduits: Array[PackedVector3Array] = []
## The gem and what it radiates, which take the color of the hologram being cast.
var gem_materials: Array[ShaderMaterial] = []
## Flash and shockwave of its end.
var blast_materials: Array[ShaderMaterial] = []
## Lit materials for the deck and the skin of the cables; the rest are in the palette.
var floor_material: ShaderMaterial
var rubber_material: ShaderMaterial
## The eye it has left, which stutters.
var eye_material: ShaderMaterial
## The light the gem casts on the face.
var gem_lamp: OmniLight3D


func kind() -> String:
	return "chorus"


## One hologram each, named after its boss.
func attack_names() -> Array[String]:
	var result: Array[String] = []
	for row in rows:
		result.append(String(row["boss"]).capitalize())
	return result


func moves() -> bool:
	return false


## The color of the hologram of the current attack.
func cast_color() -> Color:
	return ChipLoadout.color(rows[attack]["chip"])


func blast_at() -> float:
	return 1.8


func portrait_point() -> Vector3:
	return j["head"].global_position + Vector3(0, 1.75, 0)


func portrait_framing() -> float:
	return 4.0


func viewer_framing() -> Vector2:
	return Vector2(2.35, 20.0)


func _build() -> void:
	ChorusMaterials.apply(self)
	ChorusModel.build(self)
	holograms = ChorusHolograms.new()
	add_child(holograms)


func _animate(_delta: float) -> void:
	ChorusAnimator.pose(self)


func _pose(delta: float) -> void:
	super(delta)
	# The whole machine stands turned on the ground toward the side it faces, Hope's.
	rotation.y = heading * v("turn")
	ChorusAnimator.burst(self)
	holograms.pose(self)


func _shatter() -> EnemyWreck:
	return ChorusBlast.new(self, body, ChorusModel.CENTRE)


func _blast() -> void:
	for blast: Array in [[ChorusModel.CENTRE, 5.0], [ChorusModel.SOURCE + Vector3(0, 2.0, 0), 4.0],
			[Vector3(2.4, 1.2, 1.2), 3.0], [Vector3(-2.0, 4.2, -0.8), 3.0], [Vector3(1.8, 4.0, -0.8), 3.0],
			[Vector3(0, 0.7, 2.2), 3.5]]:
		effect.explode(blast[0], blast[1], palette.frame)
	effect.boom()
