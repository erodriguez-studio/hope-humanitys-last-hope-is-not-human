extends Node3D
## Everything that still moves in the control room. What moves is built apart from the merged scenery by
## `part` and handed to one of the motions here. Values in gamedata/stages/arena/decor/comms.csv.

const VALUES := "res://gamedata/stages/arena/decor/comms.csv"
const SCREEN := preload("comms_screen.gdshader")
const KEYS: Array[String] = ["sweep_seconds", "dish_angle", "dish_seconds", "reel_rpm", "cable_sway", "chair_angle", "scope_light", "panel_sway", "spark_seconds"]

var values := {}
var _time := 0.0
## Each: node, its rest rotation, axis, reach in radians, seconds and phase.
var _swaying: Array[Array] = []
var _hunting: Array[Array] = []
## Each: node, rest angle, reach and phase.
var _needles: Array[Array] = []
## Each: node and share of the speed.
var _reels: Array[Array] = []
## Each: node and its rest position.
var _cones: Array[Array] = []
var _labels: Array[Label3D] = []
var _scope_light: OmniLight3D
## Each: spray, its flash and the time left to the next one.
var _wires: Array[Array] = []
## Each: light, its energy, the glowing material and its energy.
var _failing: Array[Array] = []


func _init() -> void:
	# Moved every rendered frame.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var schema: Array[ColumnSpec] = []
	for key in KEYS:
		schema.append(ColumnSpec.number(key, 0.1 if key.ends_with("seconds") else 0.0))
	var errors: PackedStringArray = []
	values = CsvTableLoader.load_values(VALUES, schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)


## A piece of its own with its origin at `at`; `parts` builds it with the kit it is given.
func part(kit: DressKit, at: Vector3, parts: Callable, ink := 0.7) -> Node3D:
	var node := Node3D.new()
	node.transform = kit.piece.frame * Transform3D(Basis.IDENTITY, at)
	add_child(node)
	var own := DressKit.new(node, kit.random, kit.zone, ink)
	parts.call(own)
	own.commit(kit.root.global_position.y if kit.root.is_inside_tree() else 0.0)
	return node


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


## Back and forth, as in a draught.
func sway(node: Node3D, axis: Vector3, reach: float, seconds: float) -> void:
	_swaying.append([node, node.basis, axis, reach, seconds, _swaying.size() * 1.9])


## Turns, stops to listen and turns back.
func hunt(node: Node3D) -> void:
	_hunting.append([node, node.basis])


func reel(node: Node3D, share: float) -> void:
	_reels.append([node, share])


func cone(node: Node3D) -> void:
	_cones.append([node, node.position])


func flicker(label: Label3D) -> void:
	_labels.append(label)


## A bare end that spits sparks every `spark_seconds` or so; `at` is in the space of `node`.
func live_wire(node: Node3D, at: Vector3) -> void:
	var spray := DressKit.new(node, RandomNumberGenerator.new(), null, 0.0).sparks(at, Color(1.0, 0.72, 0.3))
	spray.emitting = false
	spray.one_shot = true
	var flash := OmniLight3D.new()
	flash.position = at + Vector3(0, 0, 0.25)
	flash.light_color = Color(1.0, 0.78, 0.45)
	flash.light_energy = 0.0
	flash.omni_range = 2.6
	node.add_child(flash)
	_wires.append([spray, flash, 0.6 + _wires.size() * 0.9])


## A lamp about to go: steady, with a stutter every few seconds.
func failing(light: OmniLight3D, energy: float, glass: ShaderMaterial, glow: float) -> void:
	_failing.append([light, energy, glass, glow])


## A dial whose needle trembles and now and then jumps.
func gauge(kit: DressKit, at: Vector3, radius: float, level: float, reach: float) -> void:
	MetalParts.gauge_face(kit, at, radius)
	var node := part(kit, at + Vector3(0, 0, 0.056), func(own: DressKit) -> void:
		own.fine.rod(Color(0.72, 0.1, 0.08), Vector3.ZERO, Vector3(radius * 0.78, 0, 0), radius * 0.05, 4))
	_needles.append([node, level, reach, _needles.size() * 2.3])


## The green the scope throws over the desk.
func scope_light(at: Vector3, color: Color) -> void:
	_scope_light = OmniLight3D.new()
	_scope_light.position = at
	_scope_light.light_color = color
	_scope_light.omni_range = 3.4
	add_child(_scope_light)


func _process(delta: float) -> void:
	if values.is_empty():
		return
	_time += delta
	for row in _swaying:
		var wave := sin(_time * TAU / row[4] + row[5]) * 0.75 + sin(_time * TAU / row[4] * 2.3 + row[5]) * 0.25
		(row[0] as Node3D).basis = row[1] * Basis(row[2], wave * row[3])
	for row in _hunting:
		var way := clampf(sin(_time * TAU / values["dish_seconds"]) * 1.7, -1.0, 1.0)
		var shiver := sin(_time * 31.0) * 0.004 * (1.0 - absf(way))
		(row[0] as Node3D).basis = row[1] * Basis(Vector3.UP, smoothstep(-1.0, 1.0, way) * 2.0 * values["dish_angle"] - values["dish_angle"] + shiver)
	for row in _needles:
		var phase: float = row[3]
		var jump := pow(maxf(sin(_time * 1.3 + phase), 0.0), 8.0)
		var level := clampf(row[1] + row[2] * (jump + 0.12 * sin(_time * 17.0 + phase) + 0.2 * sin(_time * 2.7 + phase)), 0.0, 1.0)
		(row[0] as Node3D).rotation.z = PI * 1.25 - PI * 1.5 * level
	# The tape drags: it runs, slows down and catches again.
	var drag := 0.25 + 0.75 * smoothstep(-0.5, 0.3, sin(_time * 1.1))
	for row in _reels:
		(row[0] as Node3D).rotate_object_local(Vector3.BACK, -delta * TAU * values["reel_rpm"] / 60.0 * row[1] * drag)
	# The horns crackle in short calls nobody answers.
	var call := step(0.55, sin(_time * 0.9)) * (0.5 + 0.5 * sin(_time * 70.0)) * absf(sin(_time * 9.0))
	for row in _cones:
		var node := row[0] as Node3D
		node.position = row[1] + node.basis.z * call * 0.06
	for label in _labels:
		var bad := fposmod(_time, 5.3) < 0.5 and sin(_time * 60.0) > 0.0
		label.modulate.a = 0.25 if bad else 1.0
	for row in _wires:
		var flash := row[1] as OmniLight3D
		flash.light_energy = move_toward(flash.light_energy, 0.0, delta * 14.0)
		row[2] -= delta
		if row[2] <= 0.0:
			row[2] = values["spark_seconds"] * randf_range(0.4, 1.6)
			(row[0] as CPUParticles3D).restart()
			flash.light_energy = 2.4
	for row in _failing:
		var stutter := fposmod(_time, 4.7) < 0.7 and sin(_time * 43.0) + sin(_time * 29.0) > 0.0
		var power := 0.2 if stutter else 1.0
		(row[0] as OmniLight3D).light_energy = row[1] * power
		(row[2] as ShaderMaterial).set_shader_parameter("energy", row[3] * power)
	if _scope_light != null:
		var turn := fposmod(_time / values["sweep_seconds"], 1.0)
		_scope_light.light_energy = values["scope_light"] * (0.65 + 0.35 * cos(turn * TAU))


static func step(edge: float, value: float) -> float:
	return 1.0 if value >= edge else 0.0
