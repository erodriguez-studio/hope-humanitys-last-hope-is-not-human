extends "../../shared/motion/decor_motion.gd"
## Everything that still moves in the control room. Values in gamedata/stages/arena/decor/comms.csv.

const VALUES := "res://gamedata/stages/arena/decor/comms.csv"
const SCREEN := preload("comms_screen.gdshader")
const KEYS: Array[String] = ["sweep_seconds", "dish_angle", "dish_seconds", "reel_rpm", "cable_sway", "chair_angle", "scope_light", "panel_sway", "spark_seconds"]

## Each: node and its rest rotation.
var _hunting: Array[Array] = []
## Each: node and share of the speed.
var _reels: Array[Array] = []
## Each: node and its rest position.
var _cones: Array[Array] = []
var _labels: Array[Label3D] = []
var _scope_light: OmniLight3D


func _init() -> void:
	super(VALUES, KEYS)


func screen(kit: DressKit, at: Vector3, size: Vector2, mode: int, ink: Color, idle := Color.BLACK) -> void:
	var quad := QuadMesh.new()
	quad.size = size
	var material := ShaderMaterial.new()
	material.shader = SCREEN
	material.set_shader_parameter("mode", mode)
	material.set_shader_parameter("ink", ink)
	material.set_shader_parameter("idle", idle)
	material.set_shader_parameter("sweep_seconds", values.get("sweep_seconds", 3.0))
	var result := Shapes.add(self, quad, Vector3.ZERO, material)
	result.transform = kit.piece.frame * Transform3D(Basis.IDENTITY, at)
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Turns, stops to listen and turns back.
func hunt(node: Node3D) -> void:
	_hunting.append([node, node.basis])


func reel(node: Node3D, share: float) -> void:
	_reels.append([node, share])


func cone(node: Node3D) -> void:
	_cones.append([node, node.position])


func flicker(label: Label3D) -> void:
	_labels.append(label)


## The green the scope throws over the desk.
func scope_light(at: Vector3, color: Color) -> void:
	_scope_light = OmniLight3D.new()
	_scope_light.position = at
	_scope_light.light_color = color
	_scope_light.omni_range = 3.4
	add_child(_scope_light)


func _move(delta: float) -> void:
	super(delta)
	for row in _hunting:
		var way := clampf(sin(_time * TAU / values["dish_seconds"]) * 1.7, -1.0, 1.0)
		var shiver := sin(_time * 31.0) * 0.004 * (1.0 - absf(way))
		(row[0] as Node3D).basis = row[1] * Basis(Vector3.UP, smoothstep(-1.0, 1.0, way) * 2.0 * values["dish_angle"] - values["dish_angle"] + shiver)
	# The tape drags: it runs, slows down and catches again.
	var drag := 0.25 + 0.75 * smoothstep(-0.5, 0.3, sin(_time * 1.1))
	for row in _reels:
		(row[0] as Node3D).rotate_object_local(Vector3.BACK, -delta * TAU * values["reel_rpm"] / 60.0 * row[1] * drag)
	# The horns crackle in short calls nobody answers.
	var call := (1.0 if sin(_time * 0.9) >= 0.55 else 0.0) * (0.5 + 0.5 * sin(_time * 70.0)) * absf(sin(_time * 9.0))
	for row in _cones:
		var node := row[0] as Node3D
		node.position = row[1] + node.basis.z * call * 0.06
	for label in _labels:
		var bad := fposmod(_time, 5.3) < 0.5 and sin(_time * 60.0) > 0.0
		label.modulate.a = 0.25 if bad else 1.0
	if _scope_light != null:
		var turn := fposmod(_time / values["sweep_seconds"], 1.0)
		_scope_light.light_energy = values["scope_light"] * (0.65 + 0.35 * cos(turn * TAU))
