class_name ArclightBurnout
extends Node3D
## ARCLIGHT burning out as it dies: arcs all over it, sparks out of one part after another, soot creeping
## over them with its edge still red, its lights failing and smoke off what is left.

## Each part: how burnt it ends up, from 0 to 1, and the second it catches.
const PARTS := {
	"coil0": Vector2(1.0, 0.1), "arm0": Vector2(1.0, 0.45), "elbow0": Vector2(1.0, 0.6), "torso": Vector2(0.66, 0.5),
	"coil1": Vector2(0.9, 0.85), "head": Vector2(0.6, 1.0), "arm1": Vector2(0.5, 1.1), "hips": Vector2(0.55, 1.2),
	"leg0": Vector2(0.8, 1.15), "knee1": Vector2(0.6, 1.3), "elbow1": Vector2(0.35, 1.35), "knee0": Vector2(0.4, 1.3),
}
## Seconds a part takes to burn.
const BURNS := 0.8
## When a part bursts into sparks, in order.
const BURSTS: Array[Array] = [[0.06, "coil0"], [0.42, "arm0"], [0.7, "torso"], [0.98, "coil1"], [1.22, "head"], [1.48, "torso"]]
## Seconds what glows at the edge of the soot takes to go cold, from when it has burnt.
const COOLS := 1.6
## How long the remains go on smoking.
const SMOKES := 1.6
const SPARK := Color(1.0, 0.72, 0.36)


class Burn:
	var mesh: MeshInstance3D
	var materials: Array[ShaderMaterial] = []
	var most: float
	var at: float


var _burns: Array[Burn] = []
var _color: Color
var _bolts: ArclightLightning
var _smoke: CPUParticles3D


func _init(color: Color) -> void:
	_color = color
	_bolts = ArclightLightning.new(color, 1.6)
	add_child(_bolts)


## Gives each part that burns materials of its own, so it can blacken by itself.
func start(boss: ArclightVisual) -> void:
	stop()
	for joint: String in PARTS:
		for node in boss.j[joint].get_children():
			if node is MeshInstance3D:
				_burns.append(_kindle(node, PARTS[joint]))
	_smoke = boss.effect.trail()


func _kindle(mesh: MeshInstance3D, part: Vector2) -> Burn:
	var burn := Burn.new()
	burn.mesh = mesh
	burn.most = part.x
	burn.at = part.y
	for index in mesh.mesh.get_surface_count():
		var material := mesh.mesh.surface_get_material(index) as ShaderMaterial
		if material != null and material.shader == Finish.SHADER:
			var own := material.duplicate() as ShaderMaterial
			mesh.set_surface_override_material(index, own)
			burn.materials.append(own)
	return burn


## As good as new, for a model shown alive again.
func stop() -> void:
	for burn in _burns:
		for index in burn.mesh.get_surface_override_material_count():
			burn.mesh.set_surface_override_material(index, null)
	_burns.clear()
	_bolts.douse()
	if is_instance_valid(_smoke):
		_smoke.emitting = false
	_smoke = null


func pose(boss: ArclightVisual, delta: float) -> void:
	var t := boss.time
	for burn in _burns:
		var burnt := smoothstep(burn.at, burn.at + BURNS, t) * burn.most
		var hot := smoothstep(burn.at, burn.at + 0.15, t) * (1.0 - smoothstep(burn.at + BURNS, burn.at + BURNS + COOLS, t))
		for material in burn.materials:
			material.set_shader_parameter("burnt", burnt)
			material.set_shader_parameter("ember", hot * (0.8 + 0.2 * sin(t * 13.0 + burn.at * 9.0)))
	boss.dim(_power(t))
	for index in BURSTS.size():
		if boss.once(index, BURSTS[index][0]):
			_burst(boss, BURSTS[index][1], index)
	if is_instance_valid(_smoke):
		_smoke.position = boss.to_local(boss.j["torso"].global_position if t < boss.blast_at() else _remains(boss))
		_smoke.emitting = t > 0.5 and t < boss.blast_at() + SMOKES
	if not _bolts.due(delta):
		return
	if t < ArclightAnimator.FAILS:
		_arc(boss)
	elif t > boss.blast_at() and t < boss.blast_at() + 0.7 and randf() < 0.3:
		# The last of its charge, over the pieces.
		var at := _remains(boss)
		_bolts.thread(at + Vector3(randf_range(-0.6, 0.0), 0.05, 0.3), at + Vector3(randf_range(0.1, 0.7), randf_range(0.0, 0.2), 0.3), 0.05, 0.12, 1)
	_bolts.flash()


## How much its lights still give: they drop out as it shorts and then fail for good.
func _power(t: float) -> float:
	if t >= ArclightAnimator.FAILS:
		# Two last flickers.
		var out := t - ArclightAnimator.FAILS
		return 0.5 if (out > 0.12 and out < 0.17) or (out > 0.28 and out < 0.31) else 0.04
	return 0.2 if sin(t * 37.0) * sin(t * 23.7) > 0.3 else 1.25


func _burst(boss: ArclightVisual, joint: String, index: int) -> void:
	var at := boss.coil_tip(int(joint.right(1))) if joint.begins_with("coil") else boss.j[joint].global_position + Vector3(0, 0.1, 0)
	at.z += 0.15
	var last := index == BURSTS.size() - 1
	ArclightSparks.burst(boss, at, SPARK, 34 if last else 18, 8.5 if last else 6.0, Vector3.UP, 180.0)
	boss.effect.puff(boss.to_local(at), 1.5 if last else 0.9)


## Three threads between parts of its body, never the same.
func _arc(boss: ArclightVisual) -> void:
	var points: Array[Vector3] = [boss.coil_tip(0), boss.coil_tip(1), boss.core_at(), boss.fist(0), boss.fist(1)]
	for joint: String in ["head", "elbow0", "elbow1", "knee0", "knee1", "hips"]:
		points.append(boss.j[joint].global_position)
	points.shuffle()
	for thread in 3:
		_bolts.thread(points[thread * 2] + Vector3(0, 0, 0.18), points[thread * 2 + 1] + Vector3(0, 0, 0.18), 0.075, 0.2, 2)


## Where its torso came to rest.
func _remains(boss: ArclightVisual) -> Vector3:
	for burn in _burns:
		if burn.at == PARTS["torso"].y and burn.mesh.is_inside_tree():
			return burn.mesh.global_transform * burn.mesh.get_aabb().get_center()
	return boss.global_position
