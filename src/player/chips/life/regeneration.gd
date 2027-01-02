class_name Regeneration
extends Node3D
## The Life chip once Hope has stood still for a moment: she mends, with green particles that rise off her
## body and follow its pose.

## Seconds the particles take to come and to go.
const FADE := 0.25
## Sides of the disc a particle is drawn with, and how much wider than it the glow round it is.
const POINTS := 8
const HALO := 2.6
## Furthest a particle drifts to either side as it rises.
const SWAY := 0.03
## Share of the particles drawn over her; the rest rise behind.
const IN_FRONT := 0.25

var visual: HopeVisual
var _mesh := ImmediateMesh.new()
var _material: StandardMaterial3D
var _light := OmniLight3D.new()
## The limb each particle rises from, where on it, and how far into its climb it is.
var _motes: Array[Dictionary] = []
var _random := RandomNumberGenerator.new()
var _strength: float
var _time: float
var _owed: float
## Time she has stood able to mend without a break.
var _still: float


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	global_transform = Transform3D.IDENTITY
	_material = ChipMaterials.energy(Color.WHITE)
	var instance := MeshInstance3D.new()
	instance.mesh = _mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	_light.omni_range = 1.8
	_light.light_color = ChipLoadout.color("life")
	add_child(_light)
	for index in int(ConfigService.chip_values["life"]["particles"]):
		var mote := _new_mote()
		# Spread over their climbs, so they do not rise in step.
		mote["age"] = _random.randf() * float(mote["time"])
		_motes.append(mote)
	stop()


## The whole segments restored this tick; `resting` while she stands still with health to regain.
func update(resting: bool, max_health: int, delta: float) -> int:
	_still = _still + delta if resting else 0.0
	var mending := resting and _still >= float(ConfigService.chip_values["life"]["delay"])
	_strength = move_toward(_strength, 1.0 if mending else 0.0, delta / FADE)
	visible = _strength > 0.0
	if visible:
		_time += delta
		_draw_aura(delta)
	if not mending:
		return 0
	_owed += max_health * float(ConfigService.chip_values["life"]["regen_share"]) * delta
	var whole := int(_owed)
	_owed -= whole
	return whole


## Gone at once, for moments in which something else moves her.
func stop() -> void:
	_still = 0.0
	_strength = 0.0
	visible = false
	_mesh.clear_surfaces()


func _new_mote() -> Dictionary:
	return {
		# Where among the limbs, by their length, and where along that one.
		"limb": _random.randf(),
		"along": _random.randf(),
		# Around the edge of the limb, on either side.
		"side": (-1.0 if _random.randf() < 0.5 else 1.0) * _random.randf_range(0.6, 1.3),
		"front": _random.randf() < IN_FRONT,
		"age": 0.0,
		"time": _random.randf_range(0.5, 1.1),
		"size": _random.randf_range(0.5, 1.5),
		"sway": _random.randf() * TAU,
	}


func _draw_aura(delta: float) -> void:
	var values: Dictionary = ConfigService.chip_values["life"]
	var color := ChipLoadout.color("life")
	var beat := 0.8 + 0.2 * sin(_time * TAU / float(values["pulse_time"]))
	# Where each limb is now, and how far along all of them put end to end it reaches.
	var limbs: Array[Array] = []
	var total := 0.0
	for limb in visual.body_segments():
		var from := (limb[0] as Node3D).to_global(limb[1])
		var to := (limb[2] as Node3D).to_global(limb[3])
		total += from.distance_to(to) + float(limb[4])
		limbs.append([from, to, limb[4], total])
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material)
	for index in _motes.size():
		var mote := _motes[index]
		mote["age"] += delta
		if mote["age"] >= mote["time"]:
			mote = _new_mote()
			_motes[index] = mote
		var limb: Array = limbs.back()
		for candidate in limbs:
			if float(mote["limb"]) * total <= float(candidate[3]):
				limb = candidate
				break
		var at: Vector3 = (limb[0] as Vector3).lerp(limb[1], mote["along"])
		var radius: float = limb[2]
		var age: float = mote["age"]
		var share := age / float(mote["time"])
		at += Vector3(float(mote["side"]) * radius + sin(age * 7.0 + float(mote["sway"])) * SWAY,
				age * float(values["rise_speed"]), radius if mote["front"] else -radius)
		var alpha := sin(PI * share) * beat * _strength * float(values["intensity"]) * (0.6 if mote["front"] else 1.0)
		var size := float(values["particle_size"]) * float(mote["size"]) * (1.0 - share * 0.4)
		_disc(at, size * HALO, color, alpha * 0.22)
		_disc(at, size, color.lerp(Color.WHITE, 0.3), alpha)
	_mesh.surface_end()
	_light.global_position = visual.core.global_position + Vector3(0, 0, 0.6)
	_light.light_energy = 0.7 * beat * _strength * float(values["intensity"])


## A round of light, bright in the middle and gone at its rim.
func _disc(at: Vector3, radius: float, color: Color, alpha: float) -> void:
	for point in POINTS:
		_mesh.surface_set_color(Color(color, alpha))
		_mesh.surface_add_vertex(at)
		for next in 2:
			var edge := Vector2.from_angle(TAU * (point + next) / POINTS) * radius
			_mesh.surface_set_color(Color(color, 0.0))
			_mesh.surface_add_vertex(at + Vector3(edge.x, edge.y, 0))
