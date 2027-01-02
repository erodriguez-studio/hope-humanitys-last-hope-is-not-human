extends "../../shared/motion/decor_motion.gd"
## What moves in the control hall of the power station and what runs on its current: the arcs that jump
## between broken conductors, the lamps and the lines of the board. Values in
## gamedata/stages/arena/decor/power.csv.

const VALUES := "res://gamedata/stages/arena/decor/power.csv"
const KEYS: Array[String] = ["cable_sway", "panel_sway", "spark_seconds", "arc_seconds", "door_angle"]
## Color of every spark and arc of the room, warm so none reads as one of ARCLIGHT's.
const ARC := Color(1.0, 0.74, 0.36)
## Seconds an arc holds, and how far apart its strands stray.
const HOLDS := 0.45
const STRAY := 0.2
## Share of its light a line of the board keeps without current.
const DARK := 0.05


class Arc:
	var from: Vector3
	var to: Vector3
	var bolts: Lightning
	var lamp: OmniLight3D
	var spray: CPUParticles3D
	var wait := 0.0
	var left := 0.0


var _arcs: Array[Arc] = []
## Each: light, its energy, the glowing material and its energy.
var _lamps: Array[Array] = []
## Each: material, its energy and the share of power it comes on at.
var _circuits: Array[Array] = []


func _init() -> void:
	super(VALUES, KEYS)


## A steady lamp of the room.
func lamp(light: OmniLight3D, energy: float, glass: ShaderMaterial, glow: float) -> void:
	_lamps.append([light, energy, glass, glow])


## A material that lights up as the power of the room goes past `at`.
func circuit(color: Color, energy: float, at: float) -> ShaderMaterial:
	var material := CelMaterials.glow(color, energy * DARK)
	_circuits.append([material, energy, at])
	return material


## Lightning that jumps every `arc_seconds` or so between two points in the space of `kit`.
func arc(kit: DressKit, from: Vector3, to: Vector3) -> void:
	var result := Arc.new()
	result.from = kit.piece.frame * from
	result.to = kit.piece.frame * to
	result.wait = 0.4 + _arcs.size() * 0.55
	result.bolts = Lightning.new(ARC, 1.7)
	add_child(result.bolts)
	result.lamp = OmniLight3D.new()
	result.lamp.position = (result.from + result.to) / 2.0 + Vector3(0, 0, 0.7)
	result.lamp.light_color = ARC
	result.lamp.light_energy = 0.0
	result.lamp.light_specular = 0.0
	result.lamp.omni_range = 5.0
	add_child(result.lamp)
	result.spray = DressKit.new(self, RandomNumberGenerator.new(), null, 0.0).sparks(result.to, ARC)
	result.spray.emitting = false
	result.spray.one_shot = true
	result.spray.amount = 34
	result.spray.initial_velocity_max = 4.2
	result.spray.scale_amount_max = 1.7
	_arcs.append(result)


func _move(delta: float) -> void:
	super(delta)
	# A lamp without current gives a dying glimmer; with it, all its light.
	for index in _lamps.size():
		var row := _lamps[index]
		var glimmer := 0.5 + 0.5 * sin(_time * 7.0 + index * 2.0) * sin(_time * 2.3 + index * 4.0)
		var given := lerpf(FAINT * 2.0 * glimmer, 1.0, power)
		(row[0] as OmniLight3D).light_energy = row[1] * given
		(row[2] as ShaderMaterial).set_shader_parameter("energy", row[3] * lerpf(maxf(given, 0.2), 1.0, minf(power, 1.0)))
	for row in _circuits:
		var on := smoothstep(row[2], row[2] + 0.06, power)
		(row[0] as ShaderMaterial).set_shader_parameter("energy", row[1] * lerpf(DARK, 1.0, on))
	for one in _arcs:
		_jump(one, delta)


func _jump(one: Arc, delta: float) -> void:
	if one.left <= 0.0:
		one.wait -= delta
		if one.wait > 0.0:
			return
		one.wait = values["arc_seconds"] * randf_range(0.5, 1.7)
		one.left = HOLDS * randf_range(0.6, 1.4)
		one.spray.restart()
	one.left -= delta
	if one.left <= 0.0:
		one.bolts.douse()
		one.lamp.light_energy = 0.0
		return
	one.lamp.light_energy = randf_range(2.6, 5.0)
	if not one.bolts.due(delta):
		return
	var base := global_transform
	for strand in 2:
		one.bolts.thread(base * one.from, base * one.to, 0.085, STRAY, 3)
	one.bolts.flash()
