extends Node3D
## What moves in any of the rooms: pieces built apart from the merged scenery by `part`, then handed to one of
## the motions here. Each set of pieces extends it with its own. Values in gamedata/stages/arena/decor/.

## Group of what runs on the current of the room.
const POWERED := &"arena_powered"
const SPARK := Color(1.0, 0.72, 0.3)
## Share of its light a lamp keeps while the room has no current.
const FAINT := 0.1

var values := {}
## How much of its current the room has, 0 to 1; a flash goes over it.
var power := 1.0
var _time := 0.0
## Each: node, its rest rotation, axis, reach in radians, seconds and phase.
var _swaying: Array[Array] = []
## Each: node, rest angle, reach and phase.
var _needles: Array[Array] = []
## Each: spray, its flash and the time left to the next one.
var _wires: Array[Array] = []
## Each: light, its energy, the glowing material and its energy.
var _failing: Array[Array] = []


## Every key is a number; those in seconds cannot be 0.
func _init(path: String, keys: Array[String]) -> void:
	add_to_group(POWERED)
	# Moved every rendered frame.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var schema: Array[ColumnSpec] = []
	for key in keys:
		schema.append(ColumnSpec.number(key, 0.1 if key.ends_with("seconds") else 0.0))
	var errors: PackedStringArray = []
	values = CsvTableLoader.load_values(path, schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)


## `share` of its current; the stage calls it on the whole group.
func set_power(share: float) -> void:
	power = share


## A piece of its own with its origin at `at`; `parts` builds it with the kit it is given.
func part(kit: DressKit, at: Vector3, parts: Callable, ink := 0.7) -> Node3D:
	var node := Node3D.new()
	node.transform = kit.piece.frame * Transform3D(Basis.IDENTITY, at)
	add_child(node)
	var own := DressKit.new(node, kit.random, kit.zone, ink)
	parts.call(own)
	own.commit(kit.root.global_position.y if kit.root.is_inside_tree() else 0.0)
	return node


## Back and forth, as in a draught.
func sway(node: Node3D, axis: Vector3, reach: float, seconds: float) -> void:
	_swaying.append([node, node.basis, axis, reach, seconds, _swaying.size() * 1.9])


## A bare end that spits sparks every `spark_seconds` or so; `at` is in the space of `node`. `force` makes
## them more and faster.
func live_wire(node: Node3D, at: Vector3, force := 1.0) -> void:
	var spray := DressKit.new(node, RandomNumberGenerator.new(), null, 0.0).sparks(at, SPARK)
	spray.emitting = false
	spray.one_shot = true
	spray.amount = roundi(spray.amount * force)
	spray.initial_velocity_max *= force
	spray.scale_amount_max = force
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


func _process(delta: float) -> void:
	if values.is_empty():
		return
	_time += delta
	_move(delta)


func _move(delta: float) -> void:
	for row in _swaying:
		var wave := sin(_time * TAU / row[4] + row[5]) * 0.75 + sin(_time * TAU / row[4] * 2.3 + row[5]) * 0.25
		(row[0] as Node3D).basis = row[1] * Basis(row[2], wave * row[3])
	for row in _needles:
		var phase: float = row[3]
		var jump := pow(maxf(sin(_time * 1.3 + phase), 0.0), 8.0)
		var level := clampf(row[1] + row[2] * (jump + 0.12 * sin(_time * 17.0 + phase) + 0.2 * sin(_time * 2.7 + phase)), 0.0, 1.0)
		(row[0] as Node3D).rotation.z = PI * 1.25 - PI * 1.5 * level * minf(power, 1.0)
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
		var given := (0.2 if stutter else 1.0) * lerpf(FAINT, 1.0, power)
		(row[0] as OmniLight3D).light_energy = row[1] * given
		(row[2] as ShaderMaterial).set_shader_parameter("energy", row[3] * given)
